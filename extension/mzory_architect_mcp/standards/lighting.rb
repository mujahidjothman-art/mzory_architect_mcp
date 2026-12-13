# frozen_string_literal: true

module MzoryArchitect
  # Lighting (lumen method), illuminance targets and building-services points
  # (sockets, switches, plumbing stubs). Pure maths, no SketchUp objects.
  module Lighting
    SRC_EN12464 = 'EN 12464-1:2021 Light and lighting - Lighting of work places - Part 1: Indoor work places ' \
                  '(workplaces only; dwellings are outside its scope) - https://www.evs.ee/en/evs-en-12464-1-2021'
    SRC_SLL = 'CIBSE/SLL Code for Lighting (2022) - https://cibse.org/knowledge-research/knowledge-portal/sll-code-for-lighting-2022'
    SRC_IES_RP11 = 'ANSI/IES RP-11 Lighting for Interior and Exterior Residential Environments - ' \
                   'https://webstore.ansi.org/standards/iesna/ansiiesalarp1126'
    SRC_ADA308 = '2010 ADA Standards §308 Reach ranges (15-48 in = 380-1220 mm) - ' \
                 'https://www.access-board.gov/ada/guides/chapter-3-operable-parts/'
    SRC_NEC = 'NFPA 70 (NEC) §210.52 dwelling receptacle spacing (used here as a spacing yardstick)'
    SRC_IEC701 = 'IEC 60364-7-701 Locations containing a bath or shower (zones 0-2)'

    # lux: design value used; range: typical band; basis: where it comes from.
    TARGETS = {
      'living' => { lux: 150, range: '100-300', plane: 750, basis: 'typical residential design value (SLL/IES RP-11 ranges)' },
      'reception' => { lux: 200, range: '150-300', plane: 750, basis: 'typical design value for a guest/majlis room' },
      'bedroom' => { lux: 100, range: '50-150', plane: 750, basis: 'typical residential design value; bedside reading 300 lx task' },
      'kitchen' => { lux: 300, range: '150-300', plane: 900, basis: 'typical residential design value (general)' },
      'kitchen_worktop' => { lux: 500, range: '300-500', plane: 900, basis: 'typical task value on worktop (under-cabinet light)' },
      'bathroom' => { lux: 150, range: '100-200', plane: 750, basis: 'typical residential design value (general)' },
      'bathroom_mirror' => { lux: 400, range: '300-500', plane: 1600, basis: 'typical vertical illuminance at the face' },
      'dining' => { lux: 200, range: '150-300', plane: 750, basis: 'typical design value on the table' },
      'corridor' => { lux: 100, range: '50-100', plane: 0, basis: 'EN 12464-1 circulation areas 100 lx (workplace value used as upper bound)' },
      'stairs' => { lux: 150, range: '100-150', plane: 0, basis: 'EN 12464-1 stairs 150 lx (workplace value used as upper bound)' },
      'office' => { lux: 500, range: '300-500', plane: 750, basis: 'EN 12464-1 writing, reading, data processing 500 lx' },
      'garage' => { lux: 75, range: '50-150', plane: 0, basis: 'EN 12464-1 parking areas 75 lx (car park value)' },
      'exterior_entrance' => { lux: 30, range: '20-50', plane: 0, basis: 'typical residential entrance value (EN 12464-2 is the outdoor standard)' }
    }.freeze

    # Utilisation factor of a typical wide-beam recessed LED downlight vs room
    # index K, ceiling/wall/floor reflectance 0.7/0.5/0.2. Representative values
    # (replace with the manufacturer's UF table when you have it).
    UF_LIGHT = [[0.6, 0.40], [0.8, 0.47], [1.0, 0.52], [1.25, 0.57], [1.5, 0.61], [2.0, 0.66],
                [2.5, 0.69], [3.0, 0.72], [4.0, 0.75], [5.0, 0.77]].freeze
    REFLECTANCE = { 'light' => [1.0, '0.7/0.5/0.2'], 'medium' => [0.88, '0.5/0.3/0.2'],
                    'dark' => [0.78, '0.3/0.1/0.1'] }.freeze

    SOCKETS_TYPICAL = { 'living' => 5, 'reception' => 6, 'bedroom' => 4, 'kitchen' => 6, 'kitchen_worktop' => 4,
                        'bathroom' => 1, 'bathroom_mirror' => 1, 'dining' => 2, 'corridor' => 1, 'stairs' => 0,
                        'office' => 4, 'garage' => 2, 'exterior_entrance' => 1 }.freeze

    module_function

    def target(room)
      TARGETS.fetch(room.to_s) { raise ArgumentError, "room_type must be one of #{TARGETS.keys.join(', ')}" }
    end

    def room_index(l, w, hm)
      raise ArgumentError, 'mounting height above work plane must be > 0' unless hm.positive?

      l * w / (hm * (l + w))
    end

    def uf(k, reflectance = 'light')
      f = REFLECTANCE.fetch(reflectance.to_s, REFLECTANCE['light'])[0]
      t = UF_LIGHT
      return t.first[1] * f if k <= t.first[0]
      return t.last[1] * f if k >= t.last[0]

      t.each_cons(2) do |(k0, u0), (k1, u1)|
        return (u0 + (u1 - u0) * (k - k0) / (k1 - k0)) * f if k <= k1
      end
      t.last[1] * f
    end

    # Smallest rows x cols grid >= n_min with spacing <= shr * hm, near-square cells.
    def grid(n_min, l, w, smax)
      best = nil
      min_cols = (l / smax).ceil
      min_rows = (w / smax).ceil
      (1..40).each do |rows|
        next if rows < min_rows

        cols = [(n_min.to_f / rows).ceil, min_cols, 1].max
        sx = l / cols
        sy = w / rows
        key = [rows * cols, (sx - sy).abs]
        best = [key, rows, cols] if best.nil? || (key <=> best[0]) < 0
      end
      [best[1], best[2]]
    end
  end

  calculator('lighting_targets',
             category: 'lighting',
             description: 'Recommended maintained illuminance (lux) per room type for dwellings and their work ' \
                          'areas, with source/label (code value vs typical design value), CCT, CRI and glare advice.',
             params: {
               room_type: { type: :enum, values: Lighting::TARGETS.keys + ['all'], default: 'all' }
             }) do |p|
    rows = p[:room_type] == 'all' ? Lighting::TARGETS : { p[:room_type] => Lighting.target(p[:room_type]) }
    {
      inputs: p,
      result: { targets: rows.map { |k, v| { room: k, lux: v[:lux], range: v[:range], work_plane_mm: v[:plane], basis: v[:basis] } } },
      checks: [],
      notes: ['EN 12464-1 covers workplaces; residential values here are design recommendations, not code minima.',
              'Layer the light: ambient (downlights/cove) + task (worktop, mirror, reading) + accent (art, niches, facade).',
              'Colour temperature 2700-3000 K in living spaces; 3000-4000 K in kitchens/studies; CRI >= 90 for ' \
              'skin tones and marble (rule of thumb; EN 12464-1 asks Ra >= 80 in most work interiors).',
              'Glare: use deep-recessed or low-UGR downlights, never place a downlight directly over a bed head, ' \
              'sofa back or in front of a mirror.'],
      sources: [Lighting::SRC_EN12464, Lighting::SRC_SLL, Lighting::SRC_IES_RP11]
    }
  end

  calculator('lighting_lumen_method',
             category: 'lighting',
             description: 'Lumen method for a rectangular room: target lux, room index K = L*W/(Hm*(L+W)), ' \
                          'utilisation factor, N = E*A/(phi*UF*MF), downlight grid (rows x cols) with ' \
                          'spacing-to-height check, achieved lux and power density W/m2.',
             params: {
               length: { type: :number, default: 5000, min: 500, desc: 'room length (X), mm' },
               width: { type: :number, default: 4000, min: 500, desc: 'room width (Y), mm' },
               ceiling_height: { type: :number, default: 2800, min: 2000 },
               work_plane: { type: :number, default: -1, desc: 'mm above floor; -1 = default for the room type' },
               room_type: { type: :enum, values: Lighting::TARGETS.keys, default: 'living' },
               target_lux: { type: :number, default: 0, min: 0, desc: '0 = from lighting_targets' },
               luminaire_lumens: { type: :number, default: 800, min: 50, desc: 'luminaire (not lamp) lumens' },
               luminaire_watts: { type: :number, default: 9, min: 0.5 },
               reflectance: { type: :enum, values: Lighting::REFLECTANCE.keys, default: 'light' },
               maintenance_factor: { type: :number, default: 0.8, min: 0.3, max: 1.0 },
               max_shr: { type: :number, default: 1.5, min: 0.5, max: 3.0, desc: 'max spacing / mounting height' },
               suspension: { type: :number, default: 0, min: 0, desc: 'luminaire drop below ceiling, mm' }
             }) do |p|
    t = Lighting.target(p[:room_type])
    e = p[:target_lux].positive? ? p[:target_lux] : t[:lux].to_f
    wp = p[:work_plane] >= 0 ? p[:work_plane] : t[:plane]
    l = p[:length] / 1000.0
    w = p[:width] / 1000.0
    a = l * w
    hm = (p[:ceiling_height] - p[:suspension] - wp) / 1000.0
    k = Lighting.room_index(l, w, hm)
    uf = Lighting.uf(k, p[:reflectance])
    mf = p[:maintenance_factor]
    n_exact = e * a / (p[:luminaire_lumens] * uf * mf)
    n_min = [n_exact.ceil, 1].max
    smax = p[:max_shr] * hm
    rows, cols = Lighting.grid(n_min, l, w, smax)
    n = rows * cols
    sx = l / cols
    sy = w / rows
    achieved = n * p[:luminaire_lumens] * uf * mf / a
    lpd = n * p[:luminaire_watts] / a
    {
      inputs: p.merge(target_lux: e, work_plane: wp),
      result: {
        area_m2: a.round(2), mounting_height_m: hm.round(3), room_index: k.round(3), uf: uf.round(3), mf: mf,
        n_exact: n_exact.round(2), n_min: n_min, fixtures: n, rows: rows, cols: cols,
        spacing_x_mm: (sx * 1000).round, spacing_y_mm: (sy * 1000).round,
        wall_offset_x_mm: (sx * 500).round, wall_offset_y_mm: (sy * 500).round,
        achieved_lux: achieved.round(1), power_w: (n * p[:luminaire_watts]).round(1), power_density_w_m2: lpd.round(2),
        reflectances: Lighting::REFLECTANCE[p[:reflectance]][1]
      },
      checks: [
        { rule: 'Achieved >= target', value: achieved.round, limit: ">= #{e.round} lx", ok: achieved >= e - 0.5,
          source: t[:basis] },
        { rule: 'Spacing / mounting height', value: ([sx, sy].max / hm).round(2), limit: "<= #{p[:max_shr]}",
          ok: [sx, sy].max <= smax + 1e-6, source: 'luminaire SHR (manufacturer data; 1.0-1.5 typical for downlights)' },
        { rule: 'Over-lighting', value: (achieved / e).round(2), limit: '<= 1.5 x target', ok: achieved <= 1.5 * e,
          source: 'design judgement (energy, glare)' }
      ],
      notes: ["N = E*A/(phi*UF*MF) = #{e.round}*#{a.round(2)}/(#{p[:luminaire_lumens]}*#{uf.round(3)}*#{mf}) = " \
              "#{n_exact.round(2)} -> #{n} luminaires in #{rows} x #{cols}.",
              'UF is representative of a wide-beam recessed LED downlight; use the manufacturer\'s UF/photometric ' \
              'file (or DIALux/Relux) for the final design.',
              'First and last rows sit half a spacing from the walls.'],
      sources: [Lighting::SRC_SLL, Lighting::SRC_EN12464, Lighting::SRC_IES_RP11]
    }
  end

  calculator('chandelier_size',
             category: 'lighting',
             description: 'Rule-of-thumb chandelier diameter, height and hanging height from the room size, ' \
                          'ceiling height and whether it hangs over a table.',
             params: {
               room_length: { type: :number, default: 5000, min: 1000 },
               room_width: { type: :number, default: 4500, min: 1000 },
               ceiling_height: { type: :number, default: 3200, min: 2200 },
               over_table: { type: :boolean, default: false },
               table_width: { type: :number, default: 1000, min: 0 }
             }) do |p|
    dia = (p[:room_length] + p[:room_width]) / 1000.0 * 83.3
    dia = [dia, p[:table_width] - 300].min if p[:over_table] && p[:table_width] > 600
    hgt = p[:ceiling_height] / 1000.0 * 230
    bottom = p[:over_table] ? 750 + 800 : 2150
    bottom = [bottom, p[:ceiling_height] - hgt - 100].min
    {
      inputs: p,
      result: { diameter: dia.round(-1), height: hgt.round(-1), bottom_height: bottom.round, drop: (p[:ceiling_height] - bottom).round },
      checks: [{ rule: 'Head clearance (walk-under)', value: bottom.round, limit: '>= 2100 mm unless over a table',
                 ok: p[:over_table] || bottom >= 2100, source: 'rule of thumb' }],
      notes: ['Diameter (inches) ~ room length + width (feet) => ~83 mm per metre of L+W; height ~ 2.5-3 in per ' \
              'foot of ceiling (~230 mm per metre) - common designer rules of thumb.',
              'Over a dining table: bottom 760-860 mm above the table top, diameter at least 300 mm narrower than the table.'],
      sources: [Lighting::SRC_IES_RP11]
    }
  end

  calculator('electrical_points',
             category: 'electrical',
             description: 'Socket outlets, switches, TV/data and AC points for a room by type and size, with ' \
                          'mounting heights (sockets 300, switches 1100-1200, worktop sockets 1100, AC 2200 mm).',
             params: {
               room_type: { type: :enum, values: Lighting::TARGETS.keys, default: 'living' },
               length: { type: :number, default: 5000, min: 500 },
               width: { type: :number, default: 4000, min: 500 },
               doors: { type: :integer, default: 1, min: 0 },
               accessible: { type: :boolean, default: false, desc: 'raise sockets to 450 mm (accessible dwellings)' }
             }) do |p|
    perim = 2 * (p[:length] + p[:width]) / 1000.0
    usable = [perim - 0.9 * p[:doors], 1].max
    nec_min = (usable / 3.6).ceil
    typical = Lighting::SOCKETS_TYPICAL[p[:room_type]]
    sockets = [nec_min, typical].max
    sockets = typical if %w[bathroom bathroom_mirror stairs corridor].include?(p[:room_type])
    socket_h = p[:accessible] ? 450 : 300
    data = case p[:room_type]
           when 'living', 'reception', 'bedroom' then { tv: 1, data: 1 }
           when 'office' then { tv: 0, data: 2 }
           else { tv: 0, data: 0 }
           end
    ac = %w[living reception bedroom office dining kitchen].include?(p[:room_type]) ? 1 : 0
    heights = {
      socket: socket_h, switch: 1200, worktop_socket: 1100, tv_point: 300, tv_wall_mount: 1150, data: socket_h,
      ac_point: 2200, water_heater: 1800, bathroom_shaver: 1500, cooker_switch: 1200
    }
    {
      inputs: p,
      result: { double_sockets: sockets, switches: [p[:doors], 1].max, tv_points: data[:tv], data_points: data[:data],
                ac_points: ac, perimeter_m: perim.round(2), heights_mm: heights,
                switch_offset_from_door_mm: 150 },
      checks: [
        { rule: 'Switch height within reach range', value: heights[:switch], limit: '380-1220 mm',
          ok: heights[:switch].between?(380, 1220), source: Lighting::SRC_ADA308 },
        { rule: 'Socket spacing (no wall point > 1.8 m from a socket)', value: (usable / sockets).round(2),
          limit: '<= 3.6 m between outlets', ok: %w[bathroom bathroom_mirror stairs corridor].include?(p[:room_type]) || usable / sockets <= 3.6,
          source: Lighting::SRC_NEC }
      ],
      notes: ['Heights are typical practice in Iraq/Kurdistan Region dwellings (BS 1363 13 A sockets are common); ' \
              'local electricity authority rules govern.',
              'Kitchen: a socket every ~1.2 m of worktop at 1100 mm (150-200 above a 900 worktop) + dedicated ' \
              'circuits for oven, hob, dishwasher, fridge, washing machine.',
              'Bathroom: no sockets inside zones 0-2 (0.6 m from bath/shower); use a shaver unit or RCD-protected ' \
              'socket outside zone 2 (' + Lighting::SRC_IEC701 + ').',
              'Switches 150 mm from the door frame on the latch side; AC split-unit point at ~2200 mm near the unit.'],
      sources: [Lighting::SRC_ADA308, Lighting::SRC_NEC, Lighting::SRC_IEC701]
    }
  end

  calculator('plumbing_points',
             category: 'plumbing',
             description: 'Supply (hot/cold) and drain stub-out heights for a sanitary fixture or appliance ' \
                          '(basin, WC, sink, shower, bath, washing machine, bidet), typical practice.',
             params: {
               fixture: { type: :enum, values: %w[basin wc sink shower bath washing_machine bidet dishwasher], default: 'basin' }
             }) do |p|
    t = {
      'basin' => { cold: 550, hot: 550, spread: 200, drain: 450, drain_dia: 40 },
      'wc' => { cold: 200, hot: nil, spread: 0, drain: 0, drain_dia: 110 },
      'sink' => { cold: 500, hot: 500, spread: 200, drain: 450, drain_dia: 50 },
      'shower' => { cold: 1050, hot: 1050, spread: 150, drain: 0, drain_dia: 50, head: 2100 },
      'bath' => { cold: 750, hot: 750, spread: 150, drain: 0, drain_dia: 50 },
      'washing_machine' => { cold: 1000, hot: nil, spread: 0, drain: 750, drain_dia: 50 },
      'bidet' => { cold: 250, hot: 250, spread: 150, drain: 150, drain_dia: 40 },
      'dishwasher' => { cold: 450, hot: nil, spread: 0, drain: 450, drain_dia: 40 }
    }[p[:fixture]]
    {
      inputs: p,
      result: t,
      checks: [],
      notes: ['Typical practice; always follow the fixture manufacturer\'s rough-in sheet.',
              'Hot on the LEFT, cold on the RIGHT (facing the fixture). Floor drains / WC outlets at 0 = in the slab.',
              'Fall on drains 1:40-1:100 depending on diameter (rule of thumb).'],
      sources: ['Typical practice (manufacturer rough-in data); local plumbing code governs']
    }
  end
end
