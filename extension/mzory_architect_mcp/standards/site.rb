# frozen_string_literal: true

module MzoryArchitect
  # Site works: parking geometry, ramps, swimming pool hydraulics, plant data.
  module Site
    SRC_NEUFERT = "Neufert, Architects' Data, 4th ed. (Wiley-Blackwell 2012, ISBN 978-1-4051-9253-8) - parking chapter"
    SRC_ADA502 = '2010 ADA Standards §502 Parking spaces (car 2440 mm + 1525 mm access aisle; van 3350 mm) - ' \
                 'https://archive.ada.gov/regs2010/2010ADAStandards/2010ADAstandards.htm'

    # Aisle width (two-way for 90 deg; one-way for angled) - typical practice.
    AISLE = { 90 => 6000, 75 => 5500, 60 => 4500, 45 => 3500, 30 => 3000, 0 => 3500 }.freeze

    # Trees: height, crown diameter, foliage colour; drought-tolerant for Duhok's hot dry summers.
    TREES = {
      'olive' => { height: 5000, crown: 4500, color: '#7C8A5C', trunk: 'gnarled multi-stem', water: 'low',
                   note: 'Olea europaea: evergreen, very drought tolerant, silver-green; ideal in Duhok gardens.' },
      'cypress' => { height: 9000, crown: 1400, color: '#2F4A2C', trunk: 'single', water: 'low',
                     note: 'Cupressus sempervirens: columnar, windbreaks and formal axes; classical villa signature.' },
      'palm' => { height: 7000, crown: 5000, color: '#5E7D3A', trunk: 'single ringed', water: 'medium',
                  note: 'Phoenix dactylifera (date palm): grows in the plains (Mosul/Erbil); frost-sensitive in Duhok winters.' },
      'pine' => { height: 10_000, crown: 6000, color: '#3E5B34', trunk: 'single', water: 'low',
                  note: 'Pinus brutia (Turkish/Calabrian pine): native to the Kurdistan foothills; shade and windbreak.' },
      'deciduous' => { height: 8000, crown: 6500, color: '#5F8A45', trunk: 'single, branched', water: 'medium',
                       note: 'e.g. Platanus orientalis (Oriental plane, native along rivers) or Melia azedarach: ' \
                             'summer shade, winter sun.' },
      'fruit' => { height: 4000, crown: 3500, color: '#5A8A3E', trunk: 'short single', water: 'medium',
                   note: 'pomegranate, fig, apricot, walnut (Kurdistan orchards).' }
    }.freeze

    module_function

    def stall(angle, w, l)
      a = angle.to_f * Math::PI / 180
      if angle.to_i.zero?
        { depth: w, curb_length: l + 750 }
      else
        { depth: l * Math.sin(a) + w * Math.cos(a), curb_length: w / Math.sin(a) }
      end
    end
  end

  calculator('parking_dimensions',
             category: 'site',
             description: 'Car parking geometry: stall width/length, stall depth and curb length for 90/75/60/45/30 ' \
                          'deg or parallel parking, aisle width, module width, accessible bays and ramp slopes.',
             params: {
               angle: { type: :integer, default: 90, min: 0, max: 90, desc: '90, 75, 60, 45, 30 or 0 (parallel)' },
               stall_width: { type: :number, default: 2500, min: 2000 },
               stall_length: { type: :number, default: 5000, min: 4000 },
               cars: { type: :integer, default: 4, min: 1 },
               two_sided: { type: :boolean, default: false, desc: 'stalls on both sides of the aisle' },
               ramp_rise: { type: :number, default: 0, min: 0, desc: 'level difference for a driveway ramp, mm' }
             }) do |p|
    ang = Site::AISLE.keys.min_by { |k| (k - p[:angle]).abs }
    s = Site.stall(ang, p[:stall_width], p[:stall_length])
    aisle = Site::AISLE[ang]
    sides = p[:two_sided] ? 2 : 1
    per_side = (p[:cars] / sides.to_f).ceil
    run = per_side * s[:curb_length] + (ang.zero? ? 0 : s[:depth] * Math.cos(ang * Math::PI / 180))
    ramp = {}
    if p[:ramp_rise].positive?
      max_slope = 0.15
      main = p[:ramp_rise] / max_slope
      ramp = { max_slope_pct: 15, preferred_slope_pct: 12, transitions_pct: 7.5, transition_length: 3500,
               ramp_length_at_15pct: main.round, total_with_transitions: (main + 2 * 3500 * 0.5).round }
    end
    {
      inputs: p,
      result: { angle_used: ang, stall_depth: s[:depth].round, curb_length_per_car: s[:curb_length].round,
                aisle_width: aisle, module_width: (sides * s[:depth] + aisle).round, row_length: run.round,
                accessible_bay: { width: 2440, aisle: 1525, van_width: 3350, typical_combined: 3600 },
                ramp: ramp, area_per_car_m2: ((sides * s[:depth] + aisle) * s[:curb_length] / sides / 1e6).round(1) },
      checks: [
        { rule: 'Stall width', value: p[:stall_width], limit: '>= 2300 (2500 comfortable)', ok: p[:stall_width] >= 2300,
          source: Site::SRC_NEUFERT },
        { rule: 'Ramp slope', value: ramp.empty? ? 0 : 15, limit: '<= 15 % with 7.5 % transitions', ok: true,
          source: 'typical practice (Neufert; German garage regulations)' }
      ],
      notes: ['Stall 2.50 x 5.00 m and 6.00 m two-way aisle for 90 deg parking is typical European practice.',
              'Ramps: <= 15 % (1:6.7), preferably 12 % (1:8), with half-slope transitions ~3.5 m long at top and ' \
              'bottom so bumpers do not scrape (typical practice).',
              'Accessible bay per ADA §502: 2440 mm + 1525 mm access aisle (van 3350 mm).'],
      sources: [Site::SRC_NEUFERT, Site::SRC_ADA502]
    }
  end

  calculator('swimming_pool_design',
             category: 'site',
             description: 'Residential pool: surface, volume, perimeter, turnover flow (pump m3/h), filter area, ' \
                          'and depth/slope sanity checks.',
             params: {
               length: { type: :number, default: 10_000, min: 2000 },
               width: { type: :number, default: 4000, min: 1500 },
               shallow_depth: { type: :number, default: 1200, min: 600 },
               deep_depth: { type: :number, default: 1800, min: 600 },
               turnover_hours: { type: :number, default: 6, min: 2, max: 12 },
               filter_rate: { type: :number, default: 30, min: 10, max: 50, desc: 'sand filter m3/h per m2' }
             }) do |p|
    l = p[:length] / 1000.0
    w = p[:width] / 1000.0
    avg = (p[:shallow_depth] + p[:deep_depth]) / 2000.0
    vol = l * w * avg
    flow = vol / p[:turnover_hours]
    slope = (p[:deep_depth] - p[:shallow_depth]) / (p[:length] * 0.6)
    {
      inputs: p,
      result: { surface_m2: (l * w).round(2), volume_m3: vol.round(1), perimeter_m: (2 * (l + w)).round(2),
                pump_flow_m3_h: flow.round(1), filter_area_m2: (flow / p[:filter_rate]).round(2),
                floor_slope: slope.round(3), water_level_below_coping: 150 },
      checks: [
        { rule: 'No diving board', value: p[:deep_depth], limit: 'diving needs > 2500 mm and a defined envelope',
          ok: true, source: 'typical practice' },
        { rule: 'Floor slope in the shallow zone', value: slope.round(3), limit: '<= ~0.1 (1:10)', ok: slope <= 0.101,
          source: 'typical practice' }
      ],
      notes: ['Turnover 4-6 h for private pools is typical practice; size the pump at the filter\'s rated flow.',
              'Water level ~150 mm below coping (skimmer mouth). Steps 250-300 mm treads, <= 250 mm risers.',
              'Duhok: shade the pool area from the west in summer; pergola or deciduous trees on the south-west side.'],
      sources: ['Typical practice; local regulations govern']
    }
  end

  calculator('planting_palette',
             category: 'site',
             description: 'Drought-tolerant / native tree and shrub palette for Duhok (semi-arid, hot dry summers, ' \
                          'cool wet winters) with mature sizes, water needs and placement advice.',
             params: {
               species: { type: :enum, values: Site::TREES.keys + ['all'], default: 'all' }
             }) do |p|
    rows = p[:species] == 'all' ? Site::TREES : { p[:species] => Site::TREES[p[:species]] }
    {
      inputs: p,
      result: { trees: rows.map { |k, v| v.merge(species: k) },
                shrubs: %w[rosemary lavender oleander pomegranate myrtle bay_laurel jasmine bougainvillea] },
      checks: [],
      notes: ['Plant shade trees on the south-west/west of terraces and the pool (low afternoon sun in summer).',
              'Keep large trees >= crown radius + 2 m from foundations and pools; pines drop needles into pools.',
              'Use drip irrigation; group plants by water need (hydrozoning).'],
      sources: ['Rule of thumb / horticultural practice; species native ranges per standard flora references']
    }
  end
end
