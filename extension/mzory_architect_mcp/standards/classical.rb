# frozen_string_literal: true

module MzoryArchitect
  # Classical orders, colonnades, balustrades and interior trim proportions.
  #
  # All maths is in MODULES (M) where 1 M = the LOWER RADIUS of the column shaft
  # (half the lower diameter D), as in Vignola's Regola delli cinque ordini (1562)
  # and W. R. Ware's The American Vignola. Results are converted to mm.
  module Classical
    SRC_VIGNOLA = 'Vignola, Regola delli cinque ordini d\'architettura (1562) - ' \
                  'https://openlibrary.org/works/OL17009939W'
    SRC_WARE = 'W. R. Ware, The American Vignola (1903; Dover reprint ISBN 978-0-486-28310-4)'
    SRC_CYCLO = 'Cyclopedia of Carpentry and Building, "The Roman Orders" (Vignola module tables) - ' \
                'https://chestofbooks.com/architecture/Cyclopedia-Carpentry-Building-7-10/The-Roman-Orders.html'
    SRC_VITRUVIUS_33 = 'Vitruvius, De architectura III.3 (intercolumniations) - https://lexundria.com/vitr/3.3/cf'
    SRC_VITRUVIUS_35 = 'Vitruvius, De architectura III.5.11-12 (dentils; tympanum = 1/9 of corona length) - ' \
                       'https://lexundria.com/vitr/3.5/cf'

    # Heights/projections in modules. col = base + shaft + capital.
    # Pedestal parts: ped_base + ped_die + ped_cap. Entablature = arch + frieze + cornice.
    ORDERS = {
      'tuscan' => { col: 14.0, base: 1.0, cap: 1.0, arch: 1.0, frieze: 7.0 / 6, cornice: 4.0 / 3,
                    cornice_proj: 4.0 / 3, ped_base: 0.5, ped_die: 11.0 / 3, ped_cap: 0.5,
                    plinth: 8.0 / 3, abacus: 2.5, flutes: 0, fillet: 0.0 },
      'doric' => { col: 16.0, base: 1.0, cap: 1.0, arch: 1.0, frieze: 1.5, cornice: 1.5,
                   cornice_proj: 2.0, ped_base: 5.0 / 6, ped_die: 4.0, ped_cap: 0.5,
                   plinth: 2.75, abacus: 2.6, flutes: 20, fillet: 0.0 },
      'ionic' => { col: 18.0, base: 1.0, cap: 2.0 / 3, arch: 1.25, frieze: 1.5, cornice: 1.75,
                   cornice_proj: 1.0 + 13.0 / 18, ped_base: 0.5, ped_die: 5.0, ped_cap: 0.5,
                   plinth: 2.75, abacus: 2.2, flutes: 24, fillet: 0.25 },
      'corinthian' => { col: 20.0, base: 1.0, cap: 7.0 / 3, arch: 1.5, frieze: 1.5, cornice: 2.0,
                        cornice_proj: 2.0 + 2.0 / 18, ped_base: 2.0 / 3, ped_die: 5.0 + 10.0 / 18,
                        ped_cap: 7.0 / 9, plinth: 2.75, abacus: 2.83, flutes: 24, fillet: 0.25 },
      'composite' => { col: 20.0, base: 1.0, cap: 7.0 / 3, arch: 1.5, frieze: 1.5, cornice: 2.0,
                       cornice_proj: 2.0 + 2.0 / 18, ped_base: 2.0 / 3, ped_die: 5.0 + 10.0 / 18,
                       ped_cap: 7.0 / 9, plinth: 2.75, abacus: 2.83, flutes: 24, fillet: 0.25 }
    }.freeze

    # Clear space between shafts in lower diameters (Vitruvius III.3).
    INTERCOLUMNIATION = {
      'pycnostyle' => 1.5, 'systyle' => 2.0, 'eustyle' => 2.25, 'diastyle' => 3.0, 'araeostyle' => 4.0
    }.freeze

    UPPER_DIAMETER_RATIO = 5.0 / 6 # diminution, from 1/3 of the shaft height upward

    module_function

    def order(name)
      ORDERS.fetch(name.to_s) { raise ArgumentError, "order must be one of #{ORDERS.keys.join(', ')}" }
    end

    def pedestal_modules(o)
      o[:ped_base] + o[:ped_die] + o[:ped_cap]
    end

    def entablature_modules(o)
      o[:arch] + o[:frieze] + o[:cornice]
    end

    # Module (mm) from whatever the user gave. Priority: total_height, column_height, diameter.
    def module_from(o, column_height: 0, lower_diameter: 0, total_height: 0, pedestal: false)
      if total_height.to_f.positive?
        mods = o[:col] + entablature_modules(o) + (pedestal ? pedestal_modules(o) : 0)
        total_height.to_f / mods
      elsif column_height.to_f.positive?
        column_height.to_f / o[:col]
      elsif lower_diameter.to_f.positive?
        lower_diameter.to_f / 2.0
      else
        250.0
      end
    end

    # Full table of the order in mm for module m.
    def dims(order_name, m, pedestal: false)
      o = order(order_name)
      r = ->(v) { (v * m).round(1) }
      ped = pedestal ? pedestal_modules(o) : 0.0
      shaft = o[:col] - o[:base] - o[:cap]
      {
        order: order_name.to_s, module_mm: m.round(2), lower_diameter: r.call(2.0),
        upper_diameter: r.call(2.0 * UPPER_DIAMETER_RATIO),
        pedestal: { total: r.call(ped), base: pedestal ? r.call(o[:ped_base]) : 0,
                    die: pedestal ? r.call(o[:ped_die]) : 0, cap: pedestal ? r.call(o[:ped_cap]) : 0,
                    die_width: r.call(o[:plinth]) },
        column: { total: r.call(o[:col]), base: r.call(o[:base]), shaft: r.call(shaft),
                  capital: r.call(o[:cap]), modules: o[:col], d_ratio: (o[:col] / 2.0) },
        entablature: { total: r.call(entablature_modules(o)), architrave: r.call(o[:arch]),
                       frieze: r.call(o[:frieze]), cornice: r.call(o[:cornice]),
                       cornice_projection: r.call(o[:cornice_proj]) },
        plinth_width: r.call(o[:plinth]), abacus_width: r.call(o[:abacus]),
        flutes: o[:flutes],
        order_height: r.call(ped + o[:col] + entablature_modules(o)),
        dentils: { height: r.call(o[:cornice] * 0.25), width: r.call(o[:cornice] * 0.125),
                   interval: r.call(o[:cornice] * 0.125 * 2.0 / 3) }
      }
    end

    def intercolumniation_table(d)
      INTERCOLUMNIATION.map do |k, f|
        { name: k, clear_diameters: f, clear_mm: (f * d).round(0), axis_mm: ((f + 1) * d).round(0) }
      end
    end
  end

  calculator('classical_order_proportions',
             category: 'classical',
             description: 'Vignola proportions of a classical order (Tuscan, Doric, Ionic, Corinthian, ' \
                          'Composite) from the column height, the lower diameter or the storey height: module, ' \
                          'every part (pedestal, base, shaft, capital, architrave, frieze, cornice), projections, ' \
                          'flutes and Vitruvian intercolumniations.',
             params: {
               order: { type: :enum, values: Classical::ORDERS.keys, default: 'ionic' },
               column_height: { type: :number, default: 0, min: 0, desc: 'base+shaft+capital, mm (0 = use diameter)' },
               lower_diameter: { type: :number, default: 500, min: 0, desc: 'shaft diameter at the base, mm' },
               total_height: { type: :number, default: 0, min: 0,
                               desc: 'storey/order height to fit (pedestal?+column+entablature), mm; wins if > 0' },
               pedestal: { type: :boolean, default: false },
               intercolumniation: { type: :enum, values: Classical::INTERCOLUMNIATION.keys, default: 'eustyle' }
             }) do |p|
    o = Classical.order(p[:order])
    m = Classical.module_from(o, column_height: p[:column_height], lower_diameter: p[:lower_diameter],
                                 total_height: p[:total_height], pedestal: p[:pedestal])
    d = Classical.dims(p[:order], m, pedestal: p[:pedestal])
    dia = 2 * m
    ic = Classical::INTERCOLUMNIATION[p[:intercolumniation]]
    checks = [
      { rule: 'Column height in modules', value: o[:col], limit: "#{o[:col].round} M (#{(o[:col] / 2).round(1)} D)",
        ok: true, source: Classical::SRC_VIGNOLA },
      { rule: 'Entablature = 1/4 of column', value: (Classical.entablature_modules(o) / o[:col]).round(3),
        limit: '0.25', ok: (Classical.entablature_modules(o) / o[:col] - 0.25).abs < 0.01, source: Classical::SRC_WARE }
    ]
    if p[:pedestal]
      checks << { rule: 'Pedestal ~ 1/3 of column', value: (Classical.pedestal_modules(o) / o[:col]).round(3),
                  limit: '0.333 (Vignola Corinthian/Composite 7 M = 0.35)', ok: true, source: Classical::SRC_CYCLO }
    end
    checks << { rule: 'Lower diameter practical minimum', value: dia.round, limit: '>= 150 mm', ok: dia >= 150,
                source: 'rule of thumb (below this, capitals cannot be carved/cast legibly)' }
    {
      inputs: p,
      result: d.merge(intercolumniation: { chosen: p[:intercolumniation], clear_mm: (ic * dia).round,
                                           axis_mm: ((ic + 1) * dia).round },
                      intercolumniations: Classical.intercolumniation_table(dia)),
      checks: checks,
      notes: [
        "Module M = lower radius = #{m.round(1)} mm. Shaft is straight for its lower third, then " \
        'diminishes to 5/6 of the lower diameter (entasis) - usual Vignola/Ware practice.',
        'Never mix orders in one storey. Superimpose them heavier below, lighter above ' \
        '(Tuscan/Doric -> Ionic -> Corinthian), each upper lower diameter = the upper diameter below.',
        'Doric bays must be a whole number of triglyph pitches (1 M triglyph + 1.5 M metope = 2.5 M).',
        'Araeostyle has no figure in Vitruvius ("wider than it should be"); 4 D is the later convention.',
        'Vitruvius III.5.11: dentil width = 1/2 its height, interval = 2/3 of the width, projection = height.'
      ],
      sources: [Classical::SRC_VIGNOLA, Classical::SRC_WARE, Classical::SRC_CYCLO, Classical::SRC_VITRUVIUS_33,
                Classical::SRC_VITRUVIUS_35]
    }
  end

  calculator('colonnade_layout',
             category: 'classical',
             description: 'Fits a colonnade/portico into a facade length: number of columns, real axis spacing ' \
                          'and which Vitruvian intercolumniation it corresponds to; Doric bays snapped to triglyph pitch.',
             params: {
               length: { type: :number, default: 8000, min: 500, desc: 'distance between the OUTER column axes, mm' },
               order: { type: :enum, values: Classical::ORDERS.keys, default: 'ionic' },
               lower_diameter: { type: :number, default: 500, min: 100 },
               intercolumniation: { type: :enum, values: Classical::INTERCOLUMNIATION.keys, default: 'eustyle' }
             }) do |p|
    dia = p[:lower_diameter]
    m = dia / 2.0
    ideal = (Classical::INTERCOLUMNIATION[p[:intercolumniation]] + 1) * dia
    ideal = (ideal / (2.5 * m)).round * 2.5 * m if p[:order] == 'doric'
    bays = [(p[:length] / ideal).round, 1].max
    axis = p[:length] / bays
    clear_d = (axis - dia) / dia
    nearest = Classical::INTERCOLUMNIATION.min_by { |_k, f| (f - clear_d).abs }.first
    count = bays + 1
    checks = [
      { rule: 'Clear intercolumniation', value: clear_d.round(2), limit: '1.5 D (pycnostyle) .. 4 D (araeostyle)',
        ok: clear_d >= 1.4 && clear_d <= 4.2, source: Classical::SRC_VITRUVIUS_33 },
      { rule: 'Even number of columns (a bay on the central axis)', value: count, limit: 'even',
        ok: count.even?, source: 'classical composition rule (central entrance bay)' }
    ]
    {
      inputs: p,
      result: { columns: count, bays: bays, axis_spacing: axis.round(1), clear_spacing: (axis - dia).round(1),
                clear_in_diameters: clear_d.round(2), nearest_type: nearest, ideal_axis: ideal.round(1) },
      checks: checks,
      notes: ['Vitruvius recommends the eustyle (2.25 D) as the best balance of use and beauty, with a ' \
              'wider (3 D) central bay.', 'Spacing above ~3 D needs timber or steel lintels, not stone.'],
      sources: [Classical::SRC_VITRUVIUS_33, Classical::SRC_VIGNOLA]
    }
  end

  calculator('balustrade_layout',
             category: 'classical',
             description: 'Classical balustrade sizing: rail/plinth/baluster heights, baluster diameter, pitch and ' \
                          'count for a run, with the guard-height and 100 mm sphere checks.',
             params: {
               length: { type: :number, default: 3000, min: 300, desc: 'clear run between posts, mm' },
               height: { type: :number, default: 1000, min: 500, desc: 'finished top of rail above walking surface' },
               style: { type: :enum, values: %w[vase double tuscan], default: 'vase' },
               child_safe: { type: :boolean, default: true, desc: 'enforce the 100 mm sphere rule' },
               use: { type: :enum, values: %w[residential public], default: 'residential' }
             }) do |p|
    h = p[:height]
    plinth = (0.15 * h).round
    rail = (0.12 * h).round
    bal_h = h - plinth - rail
    dmax = (bal_h * 0.27).round
    d_eff = { 'vase' => 0.65, 'double' => 0.6, 'tuscan' => 0.7 }[p[:style]] * dmax
    pitch = 1.5 * dmax
    pitch = [pitch, d_eff + 99].min if p[:child_safe]
    pitch = [pitch, dmax * 1.05].max
    n = [((p[:length] - dmax) / pitch).ceil + 1, 1].max # ceil: the real pitch never exceeds the rule
    real_pitch = n > 1 ? (p[:length] - dmax) / (n - 1).to_f : 0
    gap_eff = real_pitch.positive? ? real_pitch - d_eff : 0
    guard = p[:use] == 'public' ? 1067 : 914
    {
      inputs: p,
      result: { plinth_height: plinth, top_rail_height: rail, baluster_height: bal_h, baluster_diameter: dmax,
                baluster_count: n, pitch: real_pitch.round(1), clear_gap_at_belly: (real_pitch - dmax).round(1),
                effective_gap: gap_eff.round(1), max_post_spacing: 3000 },
      checks: [
        { rule: 'Guard height', value: h, limit: ">= #{guard} mm", ok: h >= guard,
          source: p[:use] == 'public' ? 'IBC 2021 §1015.3 (42 in)' : 'IRC 2021 §R312.1.2 (36 in)' },
        { rule: '4 in (102 mm) sphere', value: gap_eff.round, limit: '< 102 mm', ok: !p[:child_safe] || gap_eff < 102,
          source: 'IRC 2021 §R312.1.3 (approximate: effective baluster width estimated from the profile)' }
      ],
      notes: ['Classic proportion: plinth ~1/6, baluster ~2/3, rail ~1/6 of the height; clear space ~1/2 ' \
              'baluster diameter (typical practice).',
              'Posts/pedestals at every corner and at <= 3 m (rule of thumb; check the rail fixing).',
              'Check the real baluster with a 100 mm sphere; Iraqi/Kurdistan Region codes govern.'],
      sources: ['IRC 2021 Chapter 3 - https://codes.iccsafe.org/content/IRC2021P2/chapter-3-building-planning',
                'IBC 2021 §1015 Guards (International Code Council)',
                Classical::SRC_WARE]
    }
  end

  calculator('interior_trim_proportions',
             category: 'classical',
             description: 'Classical interior trim scaled to the room: cornice/crown drop and projection, chair ' \
                          'rail and dado height, baseboard height and door/window casing width.',
             params: {
               ceiling_height: { type: :number, default: 3000, min: 2200 },
               opening_width: { type: :number, default: 900, min: 400, desc: 'door or window clear width, mm' }
             }) do |p|
    h = p[:ceiling_height]
    crown = (h / 17.0).round
    {
      inputs: p,
      result: { crown_drop: crown, crown_projection: (crown * 1.0).round,
                crown_range: [(h / 20.0).round, (h / 14.0).round],
                chair_rail_height: (h * 0.3).clamp(800, 1000).round, dado_height: (h * 0.3).clamp(800, 1000).round,
                baseboard_height: (h * 0.055).clamp(100, 250).round,
                casing_width: (p[:opening_width] / 6.0).clamp(70, 220).round,
                casing_projection: 22, plinth_block_height: 200 },
      checks: [],
      notes: ['Rules of thumb from classical practice (the wall read as a pedestal + column + entablature): ' \
              'cornice ~1/20-1/14 of wall height, dado/chair rail ~0.3 H, casing ~1/6 of opening width.',
              'Keep one family of profiles per room; the cornice is always the largest moulding.'],
      sources: [Classical::SRC_WARE]
    }
  end
end
