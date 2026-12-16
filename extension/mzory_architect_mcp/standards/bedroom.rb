# frozen_string_literal: true

module MzoryArchitect
  # Bedroom planning: will this bed fit this room with real walkways, what rug size, what nightstand height.
  # Pure maths: no SketchUp objects.
  module Bedroom
    module_function

    # European mattress widths (length 2000), mm.
    BEDS = { 'single' => 900, 'double' => 1400, 'queen' => 1600, 'king' => 1800, 'super_king' => 2000 }.freeze
    # Bed builder: base 30 mm proud each side; headboard 90 + duvet foot drop -> total length length + 165.
    BASE_EXTRA = 60
    LENGTH_EXTRA = 165
    MATTRESS_TOP = 630
    RUGS = [1200, 1400, 1600, 1700, 2000, 2300, 2400, 2500, 2700, 3000, 3500, 4000].freeze

    SRC_IRC = 'IRC 2021 R304.1-R304.2 (habitable room >= 70 sq ft / 6.5 m2, no side < 7 ft / 2134 mm) and R310 ' \
              '(sleeping rooms need an emergency escape opening: net 5.7 sq ft / 0.53 m2, sill <= 44 in / 1118 mm) - ' \
              'https://codes.iccsafe.org/content/IRC2021P2/chapter-3-building-planning'
    SRC_PRACTICE = 'Typical practice (Neufert, Architects\' Data; Panero & Zelnik, Human Dimension & Interior Space): ' \
                   '600-700 mm beside the bed, 750-900 mm at the foot, 900 mm in front of hinged wardrobe doors'

    def snap_rug(v)
      RUGS.find { |r| r >= v - 50 } || RUGS.last
    end

    # Space along the headboard wall and from the headboard wall for a bed of width bw.
    def need(bw, length, side, foot, nightstand)
      across = bw + BASE_EXTRA + 2 * [side, nightstand + 30].max
      along = length + LENGTH_EXTRA + foot
      [across, along]
    end
  end

  calculator('bedroom_check',
             category: 'interior',
             description: 'Bedroom fit check: does the bed fit the room with 600-700 mm side walkways and 750-900 mm at ' \
                          'the foot (more in front of a wardrobe), the largest bed that fits, the right rug size (bed ' \
                          'width + 600 each side, from under the nightstands line to 600 past the foot), nightstand top ' \
                          'height matched to the mattress, and the IRC minimum room size and escape window.',
             params: {
               room: { type: :array, default: [4000, 3600], desc: '[headboard-wall length, room depth from it], mm' },
               bed_size: { type: :enum, values: Bedroom::BEDS.keys, default: 'queen' },
               bed_length: { type: :number, default: 2000 },
               wardrobe: { type: :enum, values: %w[none side foot], default: 'side',
                           desc: 'built-in wardrobe beside the bed (on a side wall) or opposite the foot' },
               wardrobe_depth: { type: :number, default: 600 },
               nightstand_width: { type: :number, default: 500 },
               mattress_top: { type: :number, default: Bedroom::MATTRESS_TOP },
               window_area: { type: :number, default: 0, desc: 'clear openable window area, m2 (0 = not checked)' },
               sill_height: { type: :number, default: 0, desc: 'mm above floor (0 = not checked)' }
             }) do |p|
    b = Bedroom
    across, depth = p[:room].map(&:to_f)
    wd = p[:wardrobe] == 'none' ? 0.0 : p[:wardrobe_depth]
    foot_need = p[:wardrobe] == 'foot' ? 900 : 750
    # space needed for bed width w with side walkway s and foot walkway f (900 in front of a side wardrobe)
    req = lambda do |w, s, f|
      a, d = b.need(w, p[:bed_length], s, f, p[:nightstand_width])
      a += wd + [900 - s, 0].max if p[:wardrobe] == 'side'
      d += wd if p[:wardrobe] == 'foot'
      [a, d]
    end
    fits = ->(w, s, f) { req.call(w, s, f).zip([across, depth]).all? { |n, have| n <= have + 1 } }
    bw = b::BEDS[p[:bed_size]]
    across_need, depth_need = req.call(bw, 600, foot_need)
    best = b::BEDS.select { |_, w| fits.call(w, 700, foot_need + 150) }.keys.last
    best_min = b::BEDS.select { |_, w| fits.call(w, 600, foot_need) }.keys.last
    rug_w = b.snap_rug(bw + 1200)
    rug_l = b.snap_rug(p[:bed_length] - 700 + b::LENGTH_EXTRA + 600)
    area = across * depth / 1e6
    checks = [
      { rule: 'Habitable room floor area (IRC R304.1)', value: area.round(2), limit: 6.5, ok: area >= 6.5, source: b::SRC_IRC },
      { rule: 'Smallest room side (IRC R304.2)', value: [across, depth].min.round, limit: 2134,
        ok: [across, depth].min >= 2134, source: b::SRC_IRC },
      { rule: "Length along the headboard wall for a #{p[:bed_size]} bed + walkways", value: across.round,
        limit: across_need.round, ok: across >= across_need - 1, source: b::SRC_PRACTICE },
      { rule: 'Depth from the headboard wall (bed + foot walkway)', value: depth.round, limit: depth_need.round,
        ok: depth >= depth_need - 1, source: b::SRC_PRACTICE }
    ]
    if p[:window_area].positive?
      checks << { rule: 'Escape window net clear opening, m2 (IRC R310.2.1)', value: p[:window_area], limit: 0.53,
                  ok: p[:window_area] >= 0.53, source: b::SRC_IRC }
    end
    if p[:sill_height].positive?
      checks << { rule: 'Escape window sill height, mm (IRC R310.2.2)', value: p[:sill_height], limit: 1118,
                  ok: p[:sill_height] <= 1118, source: b::SRC_IRC }
    end
    ns_lo = p[:mattress_top] - 50
    ns_hi = p[:mattress_top] + 50
    {
      inputs: p,
      result: {
        bed_fits: checks[2][:ok] && checks[3][:ok],
        largest_bed_comfortable: best || 'none (700 mm walkways)',
        largest_bed_minimum: best_min || 'none (600 mm walkways)',
        rug_mm: [rug_w, rug_l],
        rug_rule: 'rug runs 600 mm past each side and the foot, starting just in front of the nightstands',
        nightstand_top_mm: [ns_lo, ns_hi],
        nightstand_width_mm: bw >= 1600 ? [500, 600] : [400, 500],
        bench_width_mm: [bw - 300, bw].map(&:round)
      },
      checks: checks,
      notes: ['Headboard on a solid wall, not under the window and not on the wall shared with a bathroom (noise, pipes).',
              'From the door you should see the bed side-on or the foot, never walk into the bed side.',
              'Lamps: shade bottom about at eye level of someone sitting up in bed (~ 400-500 mm above the mattress).'],
      sources: [b::SRC_IRC, b::SRC_PRACTICE]
    }
  end
end
