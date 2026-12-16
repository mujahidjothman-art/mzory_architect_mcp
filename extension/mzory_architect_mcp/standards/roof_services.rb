# frozen_string_literal: true

module MzoryArchitect
  # Roof services typical of houses in the Kurdistan Region: storage water tanks
  # on steel stands (intermittent mains supply), rooftop solar PV for the power
  # cuts and evacuated-tube solar water heaters. Pure maths.
  module RoofServices
    module_function

    DUHOK_LAT = 36.867

    SRC_PROFILE = 'Profile Solar - Solar PV analysis of Duhok (kWh/day per kWp by season, best fixed tilt 31 deg S) – ' \
                  'https://profilesolar.com/locations/Iraq/Duhok/'
    SRC_KJAR = 'Optimization of Tilt Angle of a PV System to Get Maximum Generated Power: a Case Study (50 kWp, DPU ' \
               'campus, Duhok), Kurdistan Journal of Applied Research 2020 – https://kjar.spu.edu.iq/index.php/kjar/article/view/542'
    SRC_WATER = 'ANND Iraq report: domestic use 392 L/person/day vs a 200 L/person/day global average (Iraq Energy ' \
                'Institute 2018) – https://annd.org/uploads/publications/Iraq_Report_(EN).pdf'
    SRC_ASCE = 'ASCE/SEI 7-22 Table 4.3-1 - ordinary flat roof live load 20 psf (0.96 kN/m2)'
    SRC_NOAA = 'NOAA GML - General Solar Position Calculations – https://gml.noaa.gov/grad/solcalc/solareqns.PDF'

    # Vertical polyethylene tanks: litres => [outer diameter, height] mm, empty kg.
    # Typical catalogue sizes; check the supplier.
    TANKS = { 500 => [800, 1100, 18], 1000 => [1050, 1350, 32], 1500 => [1200, 1500, 45],
              2000 => [1300, 1700, 58], 3000 => [1500, 1850, 85], 5000 => [1800, 2150, 140] }.freeze

    # kWh per day per kWp for Duhok (Profile Solar, fixed 31 deg south).
    PV_YIELD = { 'winter' => 3.26, 'spring' => 6.73, 'summer' => 8.58, 'autumn' => 4.99 }.freeze
    PV_YIELD_ANNUAL = (PV_YIELD.values.sum / 4.0).round(2)

    INVERTERS = [3, 5, 6, 8, 10, 12, 15, 20].freeze
    SWH_TANKS = [150, 200, 250, 300, 360].freeze

    def snap_tank(litres)
      TANKS.keys.min_by { |k| (k - litres.to_f).abs }
    end

    def rad(d)
      d * Math::PI / 180.0
    end

    def deg(r)
      r * 180.0 / Math::PI
    end

    # Sun altitude and azimuth from south (deg) for a declination and an hour
    # angle (deg, 15 deg per hour from solar noon).
    def sun(lat, decl, hour_angle)
      sa = Math.sin(rad(lat)) * Math.sin(rad(decl)) + Math.cos(rad(lat)) * Math.cos(rad(decl)) * Math.cos(rad(hour_angle))
      alt = Math.asin(sa)
      saz = Math.cos(rad(decl)) * Math.sin(rad(hour_angle)) / Math.cos(alt)
      [deg(alt), deg(Math.asin([[saz, 1.0].min, -1.0].max))]
    end

    # Row pitch (front edge to front edge) so a row does not shade the next one
    # at the winter solstice between solar noon -/+ hours.
    def row_spacing(slope_len, tilt, lat, hours)
      alt, az = sun(lat, -23.44, hours * 15.0)
      h = slope_len * Math.sin(rad(tilt))
      depth = slope_len * Math.cos(rad(tilt))
      shadow = alt.positive? ? h / Math.tan(rad(alt)) * Math.cos(rad(az)) : Float::INFINITY
      { alt: alt, az: az, rise: h, depth: depth, gap: shadow, pitch: depth + shadow }
    end
  end

  calculator('water_tank_size',
             category: 'roof-services',
             description: 'Roof storage tanks for a house with intermittent mains water: litres for the family and ' \
                          'the days of storage, number of standard tanks, full weight and the load it puts on the ' \
                          'roof slab, and the gravity pressure at the highest outlet for the chosen stand height.',
             params: {
               occupants: { type: :integer, default: 6, min: 1 },
               litres_per_person_day: { type: :number, default: 200, min: 50,
                                        desc: '200 = global average; Iraqi households often use far more' },
               storage_days: { type: :number, default: 1.0, min: 0.25, desc: 'days the house must run without mains' },
               tank_litres: { type: :integer, default: 2000, desc: '500, 1000, 1500, 2000, 3000 or 5000' },
               stand_height: { type: :number, default: 2000, min: 0, desc: 'tank base above the roof slab, mm' },
               outlet_below_roof: { type: :number, default: 1300, min: 0,
                                    desc: 'highest outlet (top-floor shower head) below the roof slab top, mm' }
             }) do |p|
    size = RoofServices.snap_tank(p[:tank_litres])
    dia, hgt, empty = RoofServices::TANKS[size]
    need = (p[:occupants] * p[:litres_per_person_day] * p[:storage_days]).round
    n = (need / size.to_f).ceil
    n = 1 if n < 1
    full_kg = size + empty
    foot_m2 = Math::PI * (dia / 1000.0)**2 / 4
    pressure_kpa = full_kg * 9.81 / 1000 / foot_m2
    head_m = (p[:stand_height] + p[:outlet_below_roof]) / 1000.0
    bar = (head_m * 9.81 / 100).round(2)
    {
      inputs: p,
      result: {
        litres_needed: need, tank_litres: size, tanks: n, stored_litres: n * size,
        tank_mm: { diameter: dia, height: hgt }, full_weight_kg_each: full_kg,
        total_weight_kn: (n * full_kg * 9.81 / 1000).round(1),
        load_under_one_tank_kn_m2: pressure_kpa.round(1), static_head_m: head_m.round(2),
        pressure_at_highest_outlet_bar: bar
      },
      checks: [
        { rule: 'Tank load vs ordinary roof live load', value: pressure_kpa.round(1), limit: '0.96 kN/m2 ordinary roof',
          ok: pressure_kpa <= 0.96, source: RoofServices::SRC_ASCE },
        { rule: 'Gravity pressure at the highest outlet', value: bar, limit: '>= 0.3 bar for a usable shower',
          ok: bar >= 0.3, source: 'typical practice (1 m head = 0.098 bar)' }
      ],
      notes: [
        'A full tank is a concentrated load many times the ordinary roof live load: put the stand legs over ' \
        'beams or columns and have the structural engineer check the slab and beams.',
        'Typical rooftop stand 1.5-2.5 m; if the pressure is low use a booster pump with a pressure vessel ' \
        'instead of raising the stand further (wind and seismic load on a tall stand).',
        'Keep tanks opaque and shaded (algae, summer water temperature); add overflow and drain valves.',
        'Tank sizes and weights are typical catalogue values; check the supplier.'
      ],
      sources: [RoofServices::SRC_WATER, RoofServices::SRC_ASCE]
    }
  end

  calculator('pv_row_spacing',
             category: 'roof-services',
             description: 'Spacing between rows of tilted solar panels on a flat roof so that no row shades the next ' \
                          'one at the winter solstice between solar noon -/+ N hours (Duhok latitude by default).',
             params: {
               tilt: { type: :number, default: 31, min: 0, max: 60, desc: 'panel tilt, deg (31 = best fixed tilt for Duhok)' },
               slope_length: { type: :number, default: 2278, min: 300,
                               desc: 'panel length up the slope, mm (2278 = 550 W panel in portrait)' },
               latitude: { type: :number, default: RoofServices::DUHOK_LAT },
               hours_from_noon: { type: :number, default: 3, min: 0, max: 4,
                                  desc: '3 = no shading 09:00-15:00 solar time on 21 Dec' }
             }) do |p|
    s = RoofServices.row_spacing(p[:slope_length], p[:tilt], p[:latitude], p[:hours_from_noon])
    noon = RoofServices.row_spacing(p[:slope_length], p[:tilt], p[:latitude], 0)
    {
      inputs: p,
      result: {
        sun_altitude_deg: s[:alt].round(1), sun_azimuth_from_south_deg: s[:az].round(1),
        row_rise_mm: s[:rise].round, row_depth_mm: s[:depth].round, clear_gap_mm: s[:gap].round,
        row_pitch_mm: s[:pitch].round, ground_cover_ratio: (p[:slope_length] / s[:pitch]).round(2),
        noon_only_pitch_mm: noon[:pitch].round
      },
      checks: [
        { rule: 'Sun above the horizon in the design window', value: s[:alt].round(1), limit: '> 0 deg',
          ok: s[:alt].positive?, source: RoofServices::SRC_NOAA }
      ],
      notes: [
        'Pitch = row depth in plan + shadow of the row top (height / tan(altitude) x cos(azimuth)).',
        'Tight roof? Use landscape panels (shorter slope), a lower tilt (20-25 deg loses little energy in ' \
        'Duhok) or accept shading before 10:00 and after 14:00 (hours_from_noon = 2).',
        'Keep panels clear of the parapet shadow and leave a 600 mm walkway for cleaning (dust).'
      ],
      sources: [RoofServices::SRC_NOAA, RoofServices::SRC_PROFILE]
    }
  end

  calculator('solar_pv_size',
             category: 'roof-services',
             description: 'Rooftop solar PV for a Duhok house: kWp from daily kWh and the season you design for ' \
                          '(Duhok yields), number of panels, battery kWh for the night share, inverter size, the ' \
                          'output in every season and the roof area with non-shading row spacing.',
             params: {
               daily_kwh: { type: :number, default: 12, min: 0.5, desc: 'energy to cover per day, kWh' },
               design_season: { type: :enum, values: %w[annual winter spring summer autumn], default: 'annual' },
               peak_load_kw: { type: :number, default: 5, min: 0.5, desc: 'largest load running at once, kW' },
               night_fraction: { type: :number, default: 0.5, min: 0, max: 1, desc: 'share of daily kWh used without sun' },
               battery_dod: { type: :number, default: 0.9, min: 0.3, max: 1, desc: 'usable depth of discharge (LiFePO4 ~0.9)' },
               panel_watt: { type: :number, default: 550, min: 100 },
               panel_length: { type: :number, default: 2278, min: 500, desc: 'mm' },
               panel_width: { type: :number, default: 1134, min: 300, desc: 'mm' },
               derate: { type: :number, default: 1.15, min: 1.0, desc: 'extra for dust and summer heat (rule of thumb)' },
               tilt: { type: :number, default: 31, min: 0, max: 60 }
             }) do |p|
    y = p[:design_season] == 'annual' ? RoofServices::PV_YIELD_ANNUAL : RoofServices::PV_YIELD[p[:design_season]]
    kwp_need = p[:daily_kwh] * p[:derate] / y
    n = (kwp_need * 1000 / p[:panel_watt]).ceil
    kwp = (n * p[:panel_watt] / 1000.0).round(2)
    batt = (p[:daily_kwh] * p[:night_fraction] / p[:battery_dod]).round(1)
    inv_need = p[:peak_load_kw] * 1.25
    inv = RoofServices::INVERTERS.find { |k| k >= inv_need } || inv_need.ceil
    rs = RoofServices.row_spacing(p[:panel_length], p[:tilt], RoofServices::DUHOK_LAT, 3)
    area = (n * p[:panel_width] * rs[:pitch] / 1.0e6).round(1)
    by_season = RoofServices::PV_YIELD.map { |k, v| [k, (kwp * v / p[:derate]).round(1)] }.to_h
    {
      inputs: p,
      result: {
        yield_kwh_per_kwp_day: y, kwp_needed: kwp_need.round(2), panels: n, installed_kwp: kwp,
        battery_kwh_usable_need: (p[:daily_kwh] * p[:night_fraction]).round(1), battery_kwh_nominal: batt,
        inverter_kw: inv, row_pitch_mm: rs[:pitch].round, roof_area_m2: area,
        daily_output_kwh_by_season: by_season
      },
      checks: [
        { rule: 'Winter output covers the daily need', value: by_season['winter'], limit: ">= #{p[:daily_kwh]} kWh",
          ok: by_season['winter'] >= p[:daily_kwh], source: RoofServices::SRC_PROFILE },
        { rule: 'Inverter covers peak load x 1.25', value: inv, limit: ">= #{inv_need.round(1)} kW",
          ok: inv >= inv_need, source: 'typical practice' }
      ],
      notes: [
        "Duhok yields per kWp: winter #{RoofServices::PV_YIELD['winter']}, spring #{RoofServices::PV_YIELD['spring']}, " \
        "summer #{RoofServices::PV_YIELD['summer']}, autumn #{RoofServices::PV_YIELD['autumn']} kWh/day (Profile Solar).",
        'Designing for "annual" leaves a winter shortfall: cover it with the grid/generator, or design for winter.',
        'Panels face due south at ~31 deg (studies for Duhok give 25-35 deg); never shade them with tanks, ' \
        'stair rooms or parapets.',
        'Roof area counts the panel rows only: add walkways, edges and the tank zone. The derate, the 1.25 ' \
        'inverter margin and the panel size are rules of thumb / typical catalogue values. A licensed installer ' \
        'and the KRG electricity rules decide the wiring and grid connection.'
      ],
      sources: [RoofServices::SRC_PROFILE, RoofServices::SRC_KJAR]
    }
  end

  calculator('solar_water_heater_size',
             category: 'roof-services',
             description: 'Evacuated-tube solar water heater for a family: tank litres (~50 L hot water per person), ' \
                          'number of 58x1800 mm tubes and the full weight on the roof.',
             params: {
               occupants: { type: :integer, default: 6, min: 1 },
               litres_per_person: { type: :number, default: 50, min: 20, desc: 'hot water per person per day' }
             }) do |p|
    need = p[:occupants] * p[:litres_per_person]
    tank = RoofServices::SWH_TANKS.find { |t| t >= need } || RoofServices::SWH_TANKS.last
    units = (need / tank.to_f).ceil
    tubes = (tank / 10.0).ceil
    {
      inputs: p,
      result: { litres_needed: need.round, tank_litres: tank, units: units, tubes_per_unit: tubes,
                tube_mm: { diameter: 58, length: 1800 }, full_weight_kg_each: (tank + 60 + tubes * 2).round,
                tilt_deg: 45 },
      checks: [],
      notes: [
        'Rules of thumb (typical practice): ~50 L of hot water per person per day and ~10 L per 58x1800 mm tube.',
        'Face south; a steeper tilt (~45 deg) favours winter, when hot water matters most in Duhok.',
        'Put it on the warm side of the roof near the bathrooms (short pipes) and over a beam.'
      ],
      sources: []
    }
  end
end
