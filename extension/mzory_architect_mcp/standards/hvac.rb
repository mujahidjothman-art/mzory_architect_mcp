# frozen_string_literal: true

module MzoryArchitect
  # Air conditioning (split units) - first-pass cooling capacity and the
  # installation rules that decide where the indoor and outdoor units go.
  # Pure maths: no SketchUp objects here.
  module Hvac
    module_function

    SRC_ESTAR = 'ENERGY STAR - Room AC sizing chart and adjustments – ' \
                'https://www.energystar.gov/most-efficient/me-certified-room-ac'
    SRC_LG = 'LG split-type installation manuals (indoor unit > 2.3 m above the floor; outdoor rear > 300, ' \
             'front > 700 mm) – https://www.manualslib.com/manual/846681/Lg-Sj122cd.html?page=9'
    SRC_MI = 'Xiaomi Mijia split AC installation FAQ (>= 150 mm from the ceiling) – ' \
             'https://www.mi.com/global/support/faq/details/KA-577703/'

    # ENERGY STAR chart: upper limit of the area band (sq ft) => BTU/h.
    # Bands are for an 8 ft (2.44 m) ceiling.
    ESTAR = [[150, 5000], [250, 6000], [300, 7000], [350, 8000], [400, 9000], [450, 10_000], [550, 12_000],
             [700, 14_000], [1000, 18_000], [1200, 21_000], [1400, 23_000], [1500, 24_000], [2000, 30_000],
             [2500, 34_000]].freeze

    # Common wall-split sizes sold in Iraq / Kurdistan (BTU/h): 1, 1.5, 2, 2.5 ton.
    SPLIT_SIZES = [9000, 12_000, 18_000, 24_000, 30_000].freeze

    # Typical body sizes (mm, W x D x H) - catalogue averages, check the chosen model.
    INDOOR_DIMS = { 9000 => [800, 200, 290], 12_000 => [850, 210, 295], 18_000 => [970, 225, 310],
                    24_000 => [1080, 240, 330], 30_000 => [1180, 250, 340] }.freeze
    OUTDOOR_DIMS = { 9000 => [780, 290, 540], 12_000 => [800, 300, 560], 18_000 => [860, 320, 640],
                     24_000 => [900, 340, 720], 30_000 => [950, 380, 830] }.freeze

    # Typical refrigerant pipe sizes (liquid / gas, inch) for R32/R410A wall splits.
    PIPES = { 9000 => ['1/4', '3/8'], 12_000 => ['1/4', '3/8'], 18_000 => ['1/4', '1/2'],
              24_000 => ['3/8', '5/8'], 30_000 => ['3/8', '5/8'] }.freeze

    # Rule-of-thumb multiplier for the climate (the ENERGY STAR chart is a US
    # chart). Duhok summer peaks above 40 C.
    CLIMATE = { 'duhok' => 1.3, 'baghdad_basra' => 1.5, 'temperate' => 1.0 }.freeze

    ROOM_TYPES = %w[bedroom living reception dining kitchen office].freeze

    def estar_btu(area_sqft)
      return 5000 if area_sqft <= 100

      band = ESTAR.find { |lim, _| area_sqft <= lim }
      return band[1] if band

      # beyond the chart: scale the last band (about 13.6 BTU/sq ft)
      (34_000.0 * area_sqft / 2500).round
    end

    # Smallest standard size that covers the load; above the largest, split
    # the load over several equal units.
    def select_units(load)
      max = SPLIT_SIZES.last
      n = (load / max.to_f).ceil
      n = 1 if n < 1
      per = load / n.to_f
      size = SPLIT_SIZES.find { |s| s >= per } || max
      [n, size]
    end
  end

  calculator('ac_cooling_load',
             category: 'hvac',
             description: 'First-pass cooling capacity for a room and the split-unit size to buy: ENERGY STAR area ' \
                          'chart corrected for ceiling height, sun, people, kitchen, a top-floor roof and the ' \
                          'Duhok climate; gives BTU/h, kW, tons, unit count/size, pipe sizes and mounting heights.',
             params: {
               length: { type: :number, default: 5000, min: 1000, desc: 'room length, mm' },
               width: { type: :number, default: 4000, min: 1000, desc: 'room width, mm' },
               ceiling_height: { type: :number, default: 3000, min: 2200, desc: 'finished ceiling height, mm' },
               room_type: { type: :enum, values: Hvac::ROOM_TYPES, default: 'bedroom' },
               occupants: { type: :integer, default: 2, min: 0, desc: 'people regularly in the room' },
               sun: { type: :enum, values: %w[shaded normal sunny], default: 'normal',
                      desc: 'sunny = big west/south glazing; shaded = heavy shade' },
               top_floor: { type: :boolean, default: false, desc: 'room under the roof (exposed slab)' },
               climate: { type: :enum, values: Hvac::CLIMATE.keys, default: 'duhok' }
             }) do |p|
    area_m2 = p[:length] * p[:width] / 1.0e6
    sqft = area_m2 * 10.7639
    base = Hvac.estar_btu(sqft)
    h_factor = [p[:ceiling_height] / 2438.4, 1.0].max
    load = base * h_factor
    load *= { 'shaded' => 0.9, 'normal' => 1.0, 'sunny' => 1.1 }[p[:sun]]
    load += 600 * [p[:occupants] - 2, 0].max
    load += 4000 if p[:room_type] == 'kitchen'
    load *= 1.15 if p[:top_floor]
    load *= Hvac::CLIMATE[p[:climate]]
    load = load.round
    n, size = Hvac.select_units(load)
    per_m2 = (load / area_m2).round
    dims = Hvac::INDOOR_DIMS[size]
    bottom = p[:ceiling_height] - 150 - dims[2]
    {
      inputs: p,
      result: {
        area_m2: area_m2.round(2), area_sqft: sqft.round, chart_btu: base, ceiling_factor: h_factor.round(3),
        cooling_load_btu_h: load, cooling_load_kw: (load / 3412.14).round(2), tons: (load / 12_000.0).round(2),
        units: n, unit_size_btu_h: size, unit_tons: size / 12_000.0, installed_btu_h: n * size,
        btu_per_m2: per_m2,
        refrigerant_pipes_in: { liquid: Hvac::PIPES[size][0], gas: Hvac::PIPES[size][1] },
        indoor_unit_mm: { width: dims[0], depth: dims[1], height: dims[2], top_gap_to_ceiling: 150,
                          bottom_above_floor: bottom, side_gap: 150 },
        outdoor_clearances_mm: { rear: 300, front: 700, sides: 300, service_side: 600 },
        condensate_fall: '>= 1:100, trap if connected to a drain',
        ac_power_point_height_mm: 2200
      },
      checks: [
        { rule: 'Indoor unit bottom above floor', value: bottom, limit: '>= 2300 mm',
          ok: bottom >= 2300, source: Hvac::SRC_LG },
        { rule: 'Gap from unit top to ceiling', value: 150, limit: '>= 150 mm', ok: true, source: Hvac::SRC_MI },
        { rule: 'Unit not oversized (installed / load)', value: (n * size / load.to_f).round(2),
          limit: '<= 1.6 (oversized units short-cycle and leave the room damp)',
          ok: n * size <= 1.6 * load || size == Hvac::SPLIT_SIZES.first, source: Hvac::SRC_ESTAR }
      ],
      notes: [
        'ESTIMATE for early design: ENERGY STAR chart (8 ft ceiling) scaled by ceiling height, +/-10 % sun, ' \
        '+600 BTU/h per person above two, +4000 BTU/h for kitchens (all ENERGY STAR); +15 % top floor and the ' \
        "climate factor #{Hvac::CLIMATE[p[:climate]]} are rules of thumb, not code values.",
        'Final sizing: an HVAC engineer using a room-by-room load method (ASHRAE / Manual J / HAP), ' \
        'especially for big glazing, high ceilings and west-facing rooms.',
        'Throw the air along the long side of the room; never blow straight onto a bed, sofa or desk.',
        'Indoor/outdoor body sizes and pipe sizes are typical catalogue values: use the chosen model\'s data sheet.'
      ],
      sources: [Hvac::SRC_ESTAR, Hvac::SRC_LG, Hvac::SRC_MI]
    }
  end
end
