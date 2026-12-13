# frozen_string_literal: true

module MzoryArchitect
  # Structural pre-design calculators: footings, slabs, beams, columns, rebar,
  # stairs and roof falls. PURE maths (no Sketchup calls) so they are unit tested.
  #
  # These are PRELIMINARY sizes for modelling and early design. The Iraqi / KRG
  # codes in force and the project's structural engineer always govern.
  module StructCalc
    ACI = 'ACI 318-19 (SI) Building Code Requirements for Structural Concrete – ' \
          'https://www.concrete.org/store/productdetail.aspx?ItemID=318U19'
    IRC = 'IRC 2021 Chapter 3 (R311.7 Stairways, R312 Guards) – ' \
          'https://codes.iccsafe.org/content/IRC2021P1/chapter-3-building-planning'
    IBC = 'IBC 2021 Chapter 10 (§1011 Stairways, §1014 Handrails, §1015 Guards) – ' \
          'https://codes.iccsafe.org/content/IBC2021P1/chapter-10-means-of-egress'
    IBC15 = 'IBC 2021 Chapter 15 Roof Assemblies (§1507 minimum slopes) – ' \
            'https://codes.iccsafe.org/content/IBC2021P1/chapter-15-roof-assemblies-and-rooftop-structures'
    BS6229 = 'BS 6229:2018 Flat roofs with continuously supported flexible waterproof coverings ' \
             '(1:80 finished / 1:40 design fall) – summary: https://ikogroup.co.uk/news-advice/what-is-the-minimum-drainage-falls-for-a-single-ply-flat-roof/'
    LOCAL = 'Local Iraqi / Kurdistan Region codes and the project structural engineer govern; ' \
            'these are preliminary sizes for modelling.'

    BAR_SIZES = [8, 10, 12, 14, 16, 18, 20, 22, 25, 28, 32].freeze

    module_function

    # Mass of a deformed bar in kg/m: d^2/162 (from 7850 kg/m3 * pi d^2/4).
    def bar_kg_m(d)
      d.to_f**2 / 162.0
    end

    def bar_area(d)
      Math::PI * d.to_f**2 / 4.0
    end

    def ceil_to(v, step)
      (v.to_f / step).ceil * step
    end

    def floor_to(v, step)
      (v.to_f / step).floor * step
    end

    # Size effect factor λs (ACI 318-19 §22.5.5.1.3), d in mm.
    def lambda_s(d)
      [Math.sqrt(2.0 / (1.0 + 0.004 * d)), 1.0].min
    end

    # Picks a bar diameter/spacing that gives at least `as_per_m` mm2/m with a
    # practical spacing between s_min and s_max (rule of thumb).
    def pick_bars(as_per_m, s_min: 125, s_max: 250, dmin: 12)
      BAR_SIZES.select { |d| d >= dmin }.each do |d|
        s = floor_to(bar_area(d) * 1000.0 / as_per_m, 25)
        s = [s, s_max].min
        return { dia: d, spacing: s, as_provided: (bar_area(d) * 1000.0 / s).round } if s >= s_min
      end
      d = BAR_SIZES.last
      { dia: d, spacing: s_min, as_provided: (bar_area(d) * 1000.0 / s_min).round }
    end

    # Riser/tread limits per building type (mm), from IRC 2021 / IBC 2021.
    def stair_limits(type)
      if type.to_s == 'commercial'
        { code: 'IBC 2021', riser_max: 178, riser_min: 102, tread_min: 279, width_min: 1118,
          headroom: 2032, flight_rise_max: 3658, handrail: [864, 965], guard: 1067, sphere: 102,
          landing_max_needed: 1219, src: { riser: 'IBC 2021 §1011.5.2', tread: 'IBC 2021 §1011.5.2',
                                           width: 'IBC 2021 §1011.2', headroom: 'IBC 2021 §1011.3',
                                           rise: 'IBC 2021 §1011.8', landing: 'IBC 2021 §1011.6',
                                           handrail: 'IBC 2021 §1014.2', guard: 'IBC 2021 §1015.3 / §1015.4' } }
      else
        { code: 'IRC 2021', riser_max: 196, riser_min: 0, tread_min: 254, width_min: 914,
          headroom: 2032, flight_rise_max: 3835, handrail: [864, 965], guard: 864, sphere: 111,
          landing_max_needed: 914, src: { riser: 'IRC 2021 R311.7.5.1', tread: 'IRC 2021 R311.7.5.2',
                                          width: 'IRC 2021 R311.7.1', headroom: 'IRC 2021 R311.7.2',
                                          rise: 'IRC 2021 R311.7.3', landing: 'IRC 2021 R311.7.6',
                                          handrail: 'IRC 2021 R311.7.8.1', guard: 'IRC 2021 R312.1.2 / R312.1.3' } }
      end
    end
  end

  # ---------------------------------------------------------------------------
  calculator('footing_size',
             category: 'structure',
             description: 'Preliminary isolated (pad) footing: plan size from service load and allowable ' \
                          'bearing pressure, depth from ACI 318-19 minimum (§13.3.1.2) and a two-way ' \
                          '(punching) + one-way shear check, bottom bars from flexure and As,min.',
             params: {
               service_load_kn: { type: :number, default: 800, min: 10, desc: 'unfactored column load D+L, kN' },
               allowable_bearing_kpa: { type: :number, default: 150, min: 25, desc: 'net allowable soil pressure from the soil report, kPa' },
               self_weight_pct: { type: :number, default: 10, min: 0, max: 40, desc: 'allowance for footing + backfill weight, % of load' },
               column: { type: :array, default: [400, 400], desc: '[cx, cy] column (or neck) size, mm' },
               shape: { type: :enum, values: %w[square rectangular], default: 'square' },
               aspect: { type: :number, default: 1.5, min: 1.0, max: 3.0, desc: 'L/B for rectangular footings' },
               load_factor: { type: :number, default: 1.5, min: 1.2, max: 1.7, desc: 'average factor service→ultimate (1.2D+1.6L ≈ 1.4–1.5)' },
               fc_mpa: { type: :number, default: 25, min: 17, desc: "concrete f'c MPa" },
               fy_mpa: { type: :number, default: 420, min: 280, desc: 'rebar yield MPa' },
               cover: { type: :number, default: 75, min: 50, desc: 'cover to bottom bars, mm (ACI 318-19 Table 20.5.1.3.1: 75 mm cast against earth)' }
             }) do |p|
    sc = StructCalc
    cx, cy = p[:column].map(&:to_f)
    cy ||= cx
    p_srv = p[:service_load_kn]
    area_req = p_srv * (1 + p[:self_weight_pct] / 100.0) / p[:allowable_bearing_kpa] # m2
    if p[:shape] == 'square'
      b = sc.ceil_to(Math.sqrt(area_req) * 1000, 50)
      l = b
    else
      b = sc.ceil_to(Math.sqrt(area_req / p[:aspect]) * 1000, 50)
      l = sc.ceil_to(area_req * 1e6 / b, 50)
    end
    b = [b, 1000].max
    l = [l, b].max
    pu = p_srv * p[:load_factor] # kN
    qu = pu / (l * b / 1e6)      # kPa (net, factored)
    fc = p[:fc_mpa]
    db = 16.0
    # depth: ACI 318-19 §13.3.1.2: at least 150 mm above bottom reinforcement
    h_min = sc.ceil_to(150 + p[:cover] + 2 * db, 50)
    h = [h_min, 300].max
    punching = nil
    oneway = nil
    loop do
      d = h - p[:cover] - db
      ls = sc.lambda_s(d)
      # two-way shear (ACI 318-19 Table 22.6.5.2, square-ish column: 0.33 λs λ √f'c governs)
      b0 = 2 * ((cx + d) + (cy + d))
      vu2 = pu * 1000 * (1 - ((cx + d) * (cy + d)) / (l * b)) # N
      phi_vc2 = 0.75 * 0.33 * ls * Math.sqrt(fc) * b0 * d     # N
      # one-way shear at d from the face (Table 22.5.5.1(c) without stirrups, rho_w ~ 0.0025)
      cant = (l - cx) / 2.0 - d
      vu1 = cant.positive? ? qu * 1e-3 * cant * b : 0.0 # N (kPa = 1e-3 N/mm2)
      phi_vc1 = 0.75 * 0.66 * ls * (0.0025**(1.0 / 3)) * Math.sqrt(fc) * b * d
      punching = { vu_kn: (vu2 / 1000).round(1), phi_vc_kn: (phi_vc2 / 1000).round(1), d: d.round }
      oneway = { vu_kn: (vu1 / 1000).round(1), phi_vc_kn: (phi_vc1 / 1000).round(1) }
      break if (vu2 <= phi_vc2 && vu1 <= phi_vc1) || h >= 1500

      h += 50
    end
    d = h - p[:cover] - db
    # flexure at the column face, long direction (per metre width)
    arm = (l - cx) / 2.0 / 1000.0                    # m
    mu = qu * arm**2 / 2.0                           # kNm per m
    as_flex = mu * 1e6 / (0.9 * p[:fy_mpa] * 0.9 * d) # mm2/m (jd ≈ 0.9d, φ = 0.9)
    as_min = 0.0018 * 1000 * h                      # ACI 318-19 Table 7.6.1.1 / §13.3.4 (fy = 420)
    as_req = [as_flex, as_min].max
    bars = sc.pick_bars(as_req, s_min: 125, s_max: 250, dmin: 12)
    n_long = ((b - 2 * p[:cover]) / bars[:spacing]).floor + 1
    n_short = ((l - 2 * p[:cover]) / bars[:spacing]).floor + 1
    hook = 12 * bars[:dia]
    len_long = l - 2 * p[:cover] + 2 * hook
    len_short = b - 2 * p[:cover] + 2 * hook
    kg = sc.bar_kg_m(bars[:dia]) * (n_long * len_long + n_short * len_short) / 1000.0
    q_actual = p_srv * (1 + p[:self_weight_pct] / 100.0) / (l * b / 1e6)
    {
      inputs: p,
      result: {
        length: l, width: b, depth: h, effective_depth: d.round, area_m2: (l * b / 1e6).round(2),
        bearing_pressure_kpa: q_actual.round(1),
        bars: "T#{bars[:dia]} @ #{bars[:spacing]} mm both ways (bottom), 90° hooks 12db",
        bar_dia: bars[:dia], bar_spacing: bars[:spacing], as_required_mm2_m: as_req.round,
        as_provided_mm2_m: bars[:as_provided], rebar_kg: kg.round(1),
        concrete_m3: (l * b * h / 1e9).round(2), blinding_m3: ((l + 200) * (b + 200) * 100 / 1e9).round(2),
        punching_shear: punching, one_way_shear: oneway
      },
      checks: [
        { rule: 'Bearing pressure', value: q_actual.round(1), limit: "<= #{p[:allowable_bearing_kpa]} kPa",
          ok: q_actual <= p[:allowable_bearing_kpa] + 0.01, source: 'Soil report (allowable bearing)' },
        { rule: 'Depth above bottom bars', value: (h - p[:cover] - db).round, limit: '>= 150 mm',
          ok: h - p[:cover] - db >= 150, source: 'ACI 318-19 §13.3.1.2' },
        { rule: 'Two-way (punching) shear', value: punching[:vu_kn], limit: "<= φVc #{punching[:phi_vc_kn]} kN",
          ok: punching[:vu_kn] <= punching[:phi_vc_kn], source: 'ACI 318-19 §22.6.5.2, φ = 0.75 (Table 21.2.1)' },
        { rule: 'One-way shear', value: oneway[:vu_kn], limit: "<= φVc #{oneway[:phi_vc_kn]} kN",
          ok: oneway[:vu_kn] <= oneway[:phi_vc_kn], source: 'ACI 318-19 Table 22.5.5.1 (no stirrups)' },
        { rule: 'Cover to bottom bars', value: p[:cover], limit: '>= 75 mm (cast against earth)',
          ok: p[:cover] >= 75, source: 'ACI 318-19 Table 20.5.1.3.1' }
      ],
      notes: [
        'Plan size uses SERVICE load and NET allowable pressure; shear and flexure use factored load ' \
        "(service × #{p[:load_factor]}).",
        'Found below disturbed/fill soil and below the seasonal moisture zone: typical practice in Duhok ' \
        'is 1.2–2.0 m below natural ground; follow the soil report.',
        'Footings of similar pressure under all columns reduce differential settlement (typical practice).',
        StructCalc::LOCAL
      ],
      sources: [StructCalc::ACI]
    }
  end

  # ---------------------------------------------------------------------------
  calculator('slab_thickness',
             category: 'structure',
             description: 'Minimum RC slab thickness for deflection control without calculation: ' \
                          'one-way (ACI 318-19 Table 7.3.1.1), two-way flat plate/flat slab ' \
                          '(Table 8.3.1.1), two-way with beams (Table 8.3.1.2).',
             params: {
               span: { type: :number, default: 4500, min: 500, desc: 'one-way: span l (c/c); two-way: longer clear span ln, mm' },
               system: { type: :enum, values: %w[one_way two_way_flat two_way_beams], default: 'one_way' },
               support: { type: :enum, values: %w[simply_supported one_end_continuous both_ends_continuous cantilever],
                          default: 'one_end_continuous', desc: 'one-way only' },
               panel: { type: :enum, values: %w[exterior_no_edge_beam exterior_edge_beam interior], default: 'exterior_edge_beam',
                        desc: 'two_way_flat only' },
               drop_panels: { type: :boolean, default: false, desc: 'two_way_flat only' },
               alpha_fm: { type: :number, default: 2.5, min: 0, desc: 'two_way_beams: average beam/slab stiffness ratio' },
               beta: { type: :number, default: 1.2, min: 1.0, max: 2.0, desc: 'two_way_beams: long/short clear span' },
               fy_mpa: { type: :number, default: 420, min: 280 }
             }) do |p|
    fy = p[:fy_mpa]
    l = p[:span]
    src = ''
    case p[:system]
    when 'one_way'
      div = { 'simply_supported' => 20, 'one_end_continuous' => 24, 'both_ends_continuous' => 28, 'cantilever' => 10 }[p[:support]]
      h = l / div.to_f * (0.4 + fy / 700.0)
      rule = "l/#{div} × (0.4 + fy/700)"
      src = 'ACI 318-19 Table 7.3.1.1 (and footnote for fy ≠ 420)'
      hmin_abs = 0
    when 'two_way_flat'
      # ACI 318-19 Table 8.3.1.1: divisors for fy = 280 / 420 / 520 MPa (interpolate between)
      tbl = if p[:drop_panels]
              { 'exterior_no_edge_beam' => [36, 33, 31], 'exterior_edge_beam' => [40, 36, 34], 'interior' => [40, 36, 34] }
            else
              { 'exterior_no_edge_beam' => [33, 30, 28], 'exterior_edge_beam' => [36, 33, 31], 'interior' => [36, 33, 31] }
            end
      d280, d420, d520 = tbl[p[:panel]]
      div = if fy <= 280 then d280
            elsif fy <= 420 then d280 + (d420 - d280) * (fy - 280) / 140.0
            elsif fy <= 520 then d420 + (d520 - d420) * (fy - 420) / 100.0
            else d520
            end
      h = l / div.to_f
      rule = "ln/#{div.round(1)} (fy = #{fy.round} MPa)"
      hmin_abs = p[:drop_panels] ? 100 : 125
      src = 'ACI 318-19 Table 8.3.1.1 (min 125 mm without / 100 mm with drop panels)'
    else
      a = p[:alpha_fm]
      if a <= 0.2
        h = l / 30.0
        hmin_abs = 125
        rule = 'alpha_fm <= 0.2: use Table 8.3.1.1 (ln/30)'
      elsif a <= 2.0
        h = l * (0.8 + fy / 1400.0) / (36 + 5 * p[:beta] * (a - 0.2))
        hmin_abs = 125
        rule = 'ln(0.8 + fy/1400) / (36 + 5β(αfm − 0.2)), >= 125 mm'
      else
        h = l * (0.8 + fy / 1400.0) / (36 + 9 * p[:beta])
        hmin_abs = 90
        rule = 'ln(0.8 + fy/1400) / (36 + 9β), >= 90 mm'
      end
      src = 'ACI 318-19 Table 8.3.1.2'
    end
    h_code = [h, hmin_abs].max
    h_round = StructCalc.ceil_to(h_code, 10)
    practical = [h_round, 120].max
    {
      inputs: p,
      result: { min_thickness: h_code.round(1), rounded: h_round, recommended: practical, rule: rule },
      checks: [{ rule: 'Deflection-control minimum thickness', value: practical, limit: ">= #{h_code.round} mm",
                 ok: practical >= h_code, source: src }],
      notes: [
        'Minimum thicknesses apply to members not supporting partitions likely to be damaged by deflection; ' \
        'otherwise calculate deflections.',
        'Rule of thumb: 120 mm practical minimum for floors (fire separation, conduit cover); 150–200 mm ' \
        'common for Iraqi RC houses. Ribbed (hollow block, "hordi") slabs are typically 250–300 mm total.',
        StructCalc::LOCAL
      ],
      sources: [StructCalc::ACI]
    }
  end

  # ---------------------------------------------------------------------------
  calculator('beam_depth',
             category: 'structure',
             description: 'Minimum depth of a non-prestressed RC beam for deflection control (ACI 318-19 ' \
                          'Table 9.3.1.1) with a practical width suggestion.',
             params: {
               span: { type: :number, default: 5000, min: 500, desc: 'span l (centre to centre), mm' },
               support: { type: :enum, values: %w[simply_supported one_end_continuous both_ends_continuous cantilever],
                          default: 'one_end_continuous' },
               fy_mpa: { type: :number, default: 420, min: 280 },
               wall_thickness: { type: :number, default: 200, min: 0, desc: 'wall the beam carries (beam width often = wall), mm' }
             }) do |p|
    div = { 'simply_supported' => 16.0, 'one_end_continuous' => 18.5, 'both_ends_continuous' => 21.0,
            'cantilever' => 8.0 }[p[:support]]
    h = p[:span] / div * (0.4 + p[:fy_mpa] / 700.0)
    h_round = [StructCalc.ceil_to(h, 50), 300].max
    b = [[StructCalc.ceil_to(0.5 * h_round, 50), 200].max, [p[:wall_thickness], 200].max].max
    b = [b, h_round].min
    {
      inputs: p,
      result: { min_depth: h.round(1), depth: h_round, width: b, rule: "l/#{div} × (0.4 + fy/700)" },
      checks: [{ rule: 'Deflection-control minimum depth', value: h_round, limit: ">= #{h.round} mm", ok: true,
                 source: 'ACI 318-19 Table 9.3.1.1' }],
      notes: ['Width: rule of thumb b ≈ 0.4–0.6 h, not less than 200 mm and usually equal to the wall above.',
              'Hidden (flat) beams within the slab depth need checking for deflection and shear by the engineer.',
              StructCalc::LOCAL],
      sources: [StructCalc::ACI]
    }
  end

  # ---------------------------------------------------------------------------
  calculator('column_size',
             category: 'structure',
             description: 'Preliminary tied RC column size for an axial load (ACI 318-19 §22.4.2, φ = 0.65, ' \
                          '0.80 Po) with 1–8 % steel (§10.6.1.1) and the bar arrangement.',
             params: {
               service_load_kn: { type: :number, default: 1200, min: 10, desc: 'unfactored axial load, kN' },
               load_factor: { type: :number, default: 1.5, min: 1.2, max: 1.7 },
               fc_mpa: { type: :number, default: 25, min: 17 },
               fy_mpa: { type: :number, default: 420, min: 280 },
               rho_pct: { type: :number, default: 1.5, min: 1.0, max: 8.0, desc: 'steel ratio %' },
               min_size: { type: :number, default: 300, min: 200, desc: 'minimum side, mm (300 for seismic frames, ACI 318-19 §18.7.2.1)' },
               moment_allowance_pct: { type: :number, default: 20, min: 0, max: 100, desc: 'extra area for moments (rule of thumb)' }
             }) do |p|
    pu = p[:service_load_kn] * p[:load_factor] * 1000 * (1 + p[:moment_allowance_pct] / 100.0)
    rho = p[:rho_pct] / 100.0
    unit = 0.65 * 0.80 * (0.85 * p[:fc_mpa] * (1 - rho) + p[:fy_mpa] * rho) # N/mm2 of Ag
    ag = pu / unit
    side = [StructCalc.ceil_to(Math.sqrt(ag), 50), p[:min_size]].max
    ast = rho * side * side
    dia = [16, 18, 20, 22, 25].find { |d| (ast / StructCalc.bar_area(d)).ceil <= 12 } || 25
    n = [(ast / StructCalc.bar_area(dia)).ceil, 4].max
    n += 1 if n.odd?
    {
      inputs: p,
      result: { size: [side, side], ag_mm2: ag.round, bars: n, bar_dia: dia, arrangement: "#{n} T#{dia}",
                ties: "T10 @ #{[16 * dia, 48 * 10, side].min.floor(-1)} mm (min of 16db, 48 tie db, least dimension)" },
      checks: [
        { rule: 'Steel ratio', value: p[:rho_pct], limit: '1 % – 8 %', ok: rho >= 0.01 && rho <= 0.08,
          source: 'ACI 318-19 §10.6.1.1' },
        { rule: 'Tie spacing', value: [16 * dia, 480, side].min, limit: 'min(16db, 48 dtie, least dim)', ok: true,
          source: 'ACI 318-19 §25.7.2.1' }
      ],
      notes: ['Axial capacity φPn,max = 0.65 × 0.80 [0.85 f\'c (Ag − Ast) + fy Ast] (ACI 318-19 §22.4.2.1).',
              'Moments, slenderness and seismic detailing (Kurdistan is seismically active) are for the engineer.',
              StructCalc::LOCAL],
      sources: [StructCalc::ACI]
    }
  end

  # ---------------------------------------------------------------------------
  calculator('rebar_schedule',
             category: 'structure',
             description: 'Bar bending schedule weights: mass per metre d²/162 kg/m, area, and totals for a ' \
                          'list of bar marks [[diameter, length mm, count], ...].',
             params: {
               items: { type: :array, default: [[16, 2100, 14], [12, 3000, 20]],
                        desc: '[[dia mm, length mm, count], ...] or [{dia, length, count, mark}]' },
               waste_pct: { type: :number, default: 5, min: 0, max: 20, desc: 'cutting waste allowance %' }
             }) do |p|
    rows = p[:items].each_with_index.map do |item, i|
      if item.is_a?(Hash)
        h = item.each_with_object({}) { |(k, v), o| o[k.to_s] = v }
        d = h['dia'].to_f
        len = h['length'].to_f
        n = h['count'].to_i
        mark = h['mark'] || "M#{i + 1}"
      else
        d, len, n = item
        d = d.to_f
        len = len.to_f
        n = n.to_i
        mark = "M#{i + 1}"
      end
      raise ArgumentError, "rebar_schedule: bad item #{item.inspect}" unless d.positive? && len.positive? && n.positive?

      kgm = StructCalc.bar_kg_m(d)
      { mark: mark, dia: d, kg_per_m: kgm.round(3), area_mm2: StructCalc.bar_area(d).round(1), length: len,
        count: n, total_m: (len * n / 1000.0).round(2), kg: (kgm * len * n / 1000.0).round(2) }
    end
    total = rows.sum { |r| r[:kg] }
    by_dia = rows.group_by { |r| r[:dia] }.map { |d, rs| [d, rs.sum { |r| r[:kg] }.round(2)] }.to_h
    {
      inputs: p,
      result: { rows: rows, total_kg: total.round(2), total_with_waste_kg: (total * (1 + p[:waste_pct] / 100.0)).round(2),
                kg_by_diameter: by_dia },
      checks: [],
      notes: ['kg/m = d²/162 is the standard steel-density formula (7850 kg/m³): T10 0.617, T12 0.888, ' \
              'T16 1.58, T20 2.47 kg/m.'],
      sources: ['Steel density 7850 kg/m³ → π/4 × d² × 7850 / 10⁶ = d²/162 (rule of thumb used in BBS practice)']
    }
  end

  # ---------------------------------------------------------------------------
  calculator('stair_design',
             category: 'stairs',
             description: 'Designs a stair from the floor-to-floor height: number of risers, riser, going, ' \
                          'Blondel 2R+G, flights/landings, width, headroom and handrail checks against ' \
                          'IRC 2021 R311.7 (residential) or IBC 2021 §1011 (commercial).',
             params: {
               floor_to_floor: { type: :number, default: 3200, min: 300, desc: 'finished floor to finished floor, mm' },
               building_type: { type: :enum, values: %w[residential commercial], default: 'residential' },
               layout: { type: :enum, values: %w[straight l_shaped u_shaped], default: 'straight' },
               available_run: { type: :number, default: 0, min: 0, desc: 'max horizontal run of ONE flight, mm (0 = free)' },
               width: { type: :number, default: 1100, min: 500, desc: 'clear stair width, mm' },
               risers: { type: :integer, default: 0, min: 0, desc: 'force a number of risers (0 = auto)' },
               going: { type: :number, default: 0, min: 0, desc: 'force the going (tread run), mm (0 = auto)' },
               headroom: { type: :number, default: 0, min: 0, desc: 'available headroom to check, mm (0 = skip)' },
               handrail_height: { type: :number, default: 900, min: 0, desc: 'above nosing line, mm' },
               landing_depth: { type: :number, default: 0, min: 0, desc: 'mm (0 = stair width)' }
             }) do |p|
    lim = StructCalc.stair_limits(p[:building_type])
    h = p[:floor_to_floor]
    pref = p[:building_type] == 'commercial' ? 165.0 : 170.0
    n_min = (h / lim[:riser_max].to_f).ceil
    n = p[:risers].positive? ? p[:risers] : [n_min, (h / pref).round].max
    r = h / n.to_f
    if p[:going].positive?
      g = p[:going]
    else
      g = 630 - 2 * r # Blondel ideal ~630
      g = [[g, lim[:tread_min] + 15].max, 320].min
      g = (g / 5.0).round * 5
    end
    # flights
    flights = case p[:layout]
              when 'straight' then 1
              else 2
              end
    flights = [flights, (h / lim[:flight_rise_max].to_f).ceil].max
    per = Array.new(flights) { n / flights }
    (n % flights).times { |i| per[i] += 1 }
    # If the run is limited, re-split or tighten the going
    if p[:available_run].positive? && !p[:going].positive?
      max_t = per.max - 1
      g_fit = max_t.positive? ? (p[:available_run] / max_t.to_f).floor : g
      g = [g, g_fit].min
    end
    landing = p[:landing_depth].positive? ? p[:landing_depth] : p[:width]
    runs = per.map { |m| (m - 1) * g }
    blondel = 2 * r + g
    pitch = Math.atan2(r, g) * 180 / Math::PI
    checks = [
      { rule: 'Riser height', value: r.round(1), limit: "<= #{lim[:riser_max]} mm", ok: r <= lim[:riser_max] + 0.01,
        source: lim[:src][:riser] },
      { rule: 'Tread depth (going)', value: g.round(1), limit: ">= #{lim[:tread_min]} mm", ok: g >= lim[:tread_min] - 0.01,
        source: lim[:src][:tread] },
      { rule: 'Blondel 2R+G', value: blondel.round(1), limit: '600–650 mm', ok: blondel >= 600 && blondel <= 650,
        source: 'Blondel comfort rule (rule of thumb; Neufert Architects\' Data)' },
      { rule: 'Clear width', value: p[:width], limit: ">= #{lim[:width_min]} mm", ok: p[:width] >= lim[:width_min],
        source: lim[:src][:width] },
      { rule: 'Rise of one flight', value: (per.max * r).round, limit: "<= #{lim[:flight_rise_max]} mm",
        ok: per.max * r <= lim[:flight_rise_max], source: lim[:src][:rise] },
      { rule: 'Landing depth', value: landing, limit: ">= min(width, #{lim[:landing_max_needed]}) mm",
        ok: landing >= [p[:width], lim[:landing_max_needed]].min, source: lim[:src][:landing] },
      { rule: 'Handrail height', value: p[:handrail_height], limit: "#{lim[:handrail].join('–')} mm",
        ok: p[:handrail_height].between?(*lim[:handrail]), source: lim[:src][:handrail] },
      { rule: 'Pitch', value: pitch.round(1), limit: '<= 42° (comfort, rule of thumb)', ok: pitch <= 42.0,
        source: 'Typical practice' }
    ]
    if p[:building_type] == 'commercial'
      checks << { rule: 'Riser minimum', value: r.round(1), limit: '>= 102 mm', ok: r >= 102, source: 'IBC 2021 §1011.5.2' }
    end
    if p[:available_run].positive?
      checks << { rule: 'Flight fits available run', value: runs.max.round, limit: "<= #{p[:available_run]} mm",
                  ok: runs.max <= p[:available_run] + 0.5, source: 'Project geometry' }
    end
    if p[:headroom].positive?
      checks << { rule: 'Headroom', value: p[:headroom], limit: ">= #{lim[:headroom]} mm", ok: p[:headroom] >= lim[:headroom],
                  source: lim[:src][:headroom] }
    end
    waist = [StructCalc.ceil_to((runs.max + landing) / 25.0, 10), 150].max
    {
      inputs: p,
      result: {
        risers: n, riser: r.round(1), going: g.round(1), treads: n - flights, flights: flights,
        risers_per_flight: per, run_per_flight: runs.map(&:round), landing_depth: landing,
        pitch_deg: pitch.round(1), blondel: blondel.round(1), waist_thickness: waist,
        total_rise: h, code: lim[:code], guard_height_min: lim[:guard], baluster_sphere_mm: lim[:sphere]
      },
      checks: checks,
      notes: [
        'Each flight ends with its top riser at the landing/floor, so a flight of m risers has m − 1 treads.',
        'Keep risers equal within 9.5 mm (3/8 in) in a flight (IRC R311.7.5.1 / IBC §1011.5.4).',
        'Waist slab ≈ span/25, min 150 mm (rule of thumb); the engineer designs the reinforcement.',
        'Comfort targets (typical practice): riser 150–175 mm, going 280–300 mm.',
        StructCalc::LOCAL
      ],
      sources: [StructCalc::IRC, StructCalc::IBC, 'Neufert, Architects\' Data, 4th ed. (Blondel 2R+G = 600–650 mm)']
    }
  end

  # ---------------------------------------------------------------------------
  calculator('roof_falls',
             category: 'structure',
             description: 'Flat-roof falls: screed-to-falls thickness (min at outlet, max at high point), ' \
                          'volume and rain flow, against BS 6229:2018 (1:80 finished / 1:40 design) and ' \
                          'IBC 2021 §1507 (2 % for membranes).',
             params: {
               drainage_length: { type: :number, default: 6000, min: 500, desc: 'distance high point → outlet, mm' },
               slope_pct: { type: :number, default: 2.0, min: 0.5, max: 10, desc: 'design fall %' },
               min_thickness: { type: :number, default: 40, min: 20, desc: 'screed at the outlet, mm' },
               roof_area_m2: { type: :number, default: 100, min: 1 },
               rain_intensity_mm_h: { type: :number, default: 75, min: 10, desc: 'design rainfall intensity (local data), mm/h' }
             }) do |p|
    rise = p[:drainage_length] * p[:slope_pct] / 100.0
    tmax = p[:min_thickness] + rise
    tavg = (p[:min_thickness] + tmax) / 2.0
    flow = p[:roof_area_m2] * p[:rain_intensity_mm_h] / 3600.0 # L/s
    {
      inputs: p,
      result: { rise: rise.round(1), max_thickness: tmax.round(1), avg_thickness: tavg.round(1),
                screed_m3: (p[:roof_area_m2] * tavg / 1000.0).round(2), fall_ratio: "1:#{(100 / p[:slope_pct]).round}",
                rain_flow_l_s: flow.round(2), outlets_min: [2, (p[:roof_area_m2] / 150.0).ceil].max },
      checks: [
        { rule: 'Design fall', value: p[:slope_pct], limit: '>= 2 % (1:50) for membranes; 1:40 design',
          ok: p[:slope_pct] >= 2.0, source: 'IBC 2021 §1507.10.1–1507.13.1; BS 6229:2018' },
        { rule: 'Finished fall', value: p[:slope_pct], limit: '>= 1.25 % (1:80)', ok: p[:slope_pct] >= 1.25,
          source: 'BS 6229:2018' }
      ],
      notes: [
        'Duhok: hot dry summers and heavy winter rain → fall every roof to outlets, never rely on a level roof.',
        'Lightweight (foam/perlite) screed reduces dead load on long falls (typical practice).',
        'Provide at least two outlets or an outlet + overflow scupper per roof area (IPC 2021 §1108 ' \
        'secondary drainage); outlet spacing ≤ ~15–20 m (rule of thumb).',
        StructCalc::LOCAL
      ],
      sources: [StructCalc::BS6229, StructCalc::IBC15,
                'IPC 2021 §1108 Secondary (emergency overflow) roof drains – https://codes.iccsafe.org/content/IPC2021P1']
    }
  end
end
