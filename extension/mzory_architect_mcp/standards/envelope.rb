# frozen_string_literal: true

module MzoryArchitect
  # Building envelope: walls, doors & windows, facades.
  #
  # Pure maths only (no Sketchup calls) so everything here is unit-testable:
  #   * EnvelopeMath - shared helpers: rectilinear wall-elevation regions with
  #     openings (used by the wall builders to cut holes without solid tools),
  #     mitred wall-run corners, thermal data.
  #   * calculators: daylight_ventilation_check, egress_window_check,
  #     door_size_guide, wall_u_value, masonry_quantities, window_wall_ratio.
  module EnvelopeMath
    IRC_R303 = 'IRC 2021 R303.1 - https://codes.iccsafe.org/content/IRC2021P2/chapter-3-building-planning'
    IRC_R310 = 'IRC 2021 R310.2 - https://codes.iccsafe.org/content/IRC2021P2/chapter-3-building-planning'
    IRC_R311 = 'IRC 2021 R311.2 - https://codes.iccsafe.org/content/IRC2021P2/chapter-3-building-planning'
    ADA_404  = 'ADA 2010 Standards §404.2.3 - https://www.access-board.gov/ada/#ada-404'
    ISO_6946 = 'ISO 6946:2017 (surface resistances Rsi 0.13 / Rse 0.04 m2K/W, horizontal heat flow) - ' \
               'https://www.iso.org/standard/65708.html'
    ISO_10456 = 'ISO 10456:2007 Building materials - tabulated design thermal values - ' \
                'https://www.iso.org/standard/40966.html'
    ASHRAE_901 = 'ASHRAE 90.1-2019 §5.5.4.2.1 (vertical fenestration <= 40% of gross wall area, prescriptive path)'

    # Typical design thermal conductivities, W/(m.K). Values are the usual
    # design values for these material classes (ISO 10456 tabulates the same
    # classes by density); always prefer the manufacturer's declared value.
    LAMBDA = {
      'cement_plaster'      => { lambda: 1.00, note: 'cement/sand plaster or render ~1800 kg/m3' },
      'gypsum_plaster'      => { lambda: 0.40, note: 'gypsum plaster ~1000 kg/m3' },
      'gypsum_board'        => { lambda: 0.25, note: 'gypsum plasterboard ~900 kg/m3' },
      'concrete_dense'      => { lambda: 2.00, note: 'plain concrete ~2400 kg/m3' },
      'concrete_reinforced' => { lambda: 2.30, note: 'reinforced concrete (1% steel) ~2300 kg/m3' },
      'block_solid_dense'   => { lambda: 1.35, note: 'solid dense concrete block ~2000 kg/m3' },
      'block_hollow_200'    => { r_value: 0.20, note: '200 mm hollow concrete block, 2-3 cells: equivalent R ~0.18-0.25 m2K/W (typical, manufacturer data governs)' },
      'block_hollow_150'    => { r_value: 0.17, note: '150 mm hollow concrete block: equivalent R ~0.15-0.20 m2K/W (typical)' },
      'block_hollow_100'    => { r_value: 0.13, note: '100 mm hollow concrete block (typical)' },
      'brick_clay'          => { lambda: 0.77, note: 'fired clay brick ~1700 kg/m3, outer leaf (typical)' },
      'limestone_soft'      => { lambda: 1.10, note: 'soft limestone ~1800 kg/m3 (Mosul/Duhok "farshi" cladding)' },
      'limestone_hard'      => { lambda: 1.70, note: 'hard limestone ~2200 kg/m3' },
      'travertine'          => { lambda: 1.70, note: 'travertine ~2200-2400 kg/m3 (treat as hard limestone)' },
      'marble'              => { lambda: 3.50, note: 'marble ~2800 kg/m3' },
      'granite'             => { lambda: 2.80, note: 'granite ~2600 kg/m3' },
      'mortar_bed'          => { lambda: 1.00, note: 'cement mortar setting bed behind stone' },
      'eps'                 => { lambda: 0.038, note: 'expanded polystyrene board (typical declared value 0.032-0.040)' },
      'xps'                 => { lambda: 0.034, note: 'extruded polystyrene board (typical declared value 0.030-0.036)' },
      'mineral_wool'        => { lambda: 0.036, note: 'rock/glass mineral wool slab (typical declared value 0.032-0.040)' },
      'air_gap_25'          => { r_value: 0.18, note: 'unventilated vertical air gap 25 mm (ISO 6946 table value)' }
    }.freeze

    module_function

    def r(v, n = 2)
      v.to_f.round(n)
    end

    def check(rule, value, limit, ok, source)
      { rule: rule, value: value, limit: limit, ok: ok ? true : false, source: source }
    end

    def hget(h, k)
      return nil unless h.is_a?(Hash)

      h.key?(k.to_s) ? h[k.to_s] : h[k.to_sym]
    end

    # ------------------------------------------------------------------
    # Rectilinear regions: a rectangle [x0,x1]x[z0,z1] minus rectangular holes
    # [[x, z, w, h], ...]. Returns loops [[x, z], ...] - outer loops are
    # counter-clockwise, holes clockwise. This is what lets a builder cut door
    # notches (holes touching the wall base) and merged lintel/opening shapes
    # with plain faces, i.e. without SketchUp Pro solid tools.
    # ------------------------------------------------------------------
    def region_loops(x0, x1, z0, z1, holes)
      eps = 0.01
      clip = holes.map do |hx, hz, hw, hh|
        a = [hx.to_f, x0].max
        b = [hx.to_f + hw.to_f, x1].min
        c = [hz.to_f, z0].max
        d = [hz.to_f + hh.to_f, z1].min
        b - a > eps && d - c > eps ? [a, c, b, d] : nil
      end.compact
      xs = ([x0, x1] + clip.flat_map { |a, _, b, _| [a, b] }).map { |v| v.to_f.round(2) }.uniq.sort
      zs = ([z0, z1] + clip.flat_map { |_, c, _, d| [c, d] }).map { |v| v.to_f.round(2) }.uniq.sort
      nx = xs.size - 1
      nz = zs.size - 1
      solid = Array.new(nx) { Array.new(nz, true) }
      nx.times do |i|
        xm = (xs[i] + xs[i + 1]) / 2.0
        nz.times do |j|
          zm = (zs[j] + zs[j + 1]) / 2.0
          solid[i][j] = clip.none? { |a, c, b, d| xm > a && xm < b && zm > c && zm < d }
        end
      end
      sol = lambda { |i, j| i >= 0 && j >= 0 && i < nx && j < nz && solid[i][j] }
      edges = []
      nx.times do |i|
        nz.times do |j|
          next unless solid[i][j]

          xa = xs[i]
          xb = xs[i + 1]
          za = zs[j]
          zb = zs[j + 1]
          edges << [[xa, za], [xb, za]] unless sol.call(i, j - 1)
          edges << [[xb, za], [xb, zb]] unless sol.call(i + 1, j)
          edges << [[xb, zb], [xa, zb]] unless sol.call(i, j + 1)
          edges << [[xa, zb], [xa, za]] unless sol.call(i - 1, j)
        end
      end
      chain_loops(edges)
    end

    def chain_loops(edges)
      by_start = Hash.new { |h, k| h[k] = [] }
      edges.each_with_index { |e, i| by_start[e[0]] << i }
      used = Array.new(edges.size, false)
      loops = []
      edges.each_index do |s|
        next if used[s]

        loop_pts = []
        cur = s
        guard = 0
        while cur && !used[cur] && guard < 100_000
          guard += 1
          used[cur] = true
          a, b = edges[cur]
          loop_pts << a
          cands = by_start[b].reject { |k| used[k] }
          cur = pick_left(edges[cur], cands.map { |k| [k, edges[k]] })
        end
        loops << simplify_loop(loop_pts)
      end
      loops.reject { |l| l.size < 3 }
    end

    # At a pinch vertex prefer the sharpest left turn so separate solids stay separate.
    def pick_left(edge, cands)
      return nil if cands.empty?
      return cands[0][0] if cands.size == 1

      dx = edge[1][0] - edge[0][0]
      dz = edge[1][1] - edge[0][1]
      cands.max_by do |_, e|
        ex = e[1][0] - e[0][0]
        ez = e[1][1] - e[0][1]
        dx * ez - dz * ex
      end[0]
    end

    def simplify_loop(pts)
      out = pts.dup
      changed = true
      while changed && out.size > 3
        changed = false
        out.each_index do |i|
          a = out[i - 1]
          b = out[i]
          c = out[(i + 1) % out.size]
          cross = (b[0] - a[0]) * (c[1] - b[1]) - (b[1] - a[1]) * (c[0] - b[0])
          next unless cross.abs < 1e-6

          out.delete_at(i)
          changed = true
          break
        end
      end
      out
    end

    def signed_area(loop)
      s = 0.0
      loop.each_with_index do |p, i|
        q = loop[(i + 1) % loop.size]
        s += p[0] * q[1] - q[0] * p[1]
      end
      s / 2.0
    end

    def point_in_poly?(pt, poly)
      x, y = pt
      inside = false
      j = poly.size - 1
      poly.each_with_index do |pi, i|
        pj = poly[j]
        if (pi[1] > y) != (pj[1] > y)
          xi = (pj[0] - pi[0]) * (y - pi[1]) / (pj[1] - pi[1]) + pi[0]
          inside = !inside if x < xi
        end
        j = i
      end
      inside
    end

    # Groups loops into [[outer, [holes...]], ...].
    def faces_from_loops(loops)
      outers = loops.select { |l| signed_area(l) > 0 }
      holes = loops.select { |l| signed_area(l) < 0 }
      outers.map do |o|
        mine = holes.select do |h|
          # test a point just inside the hole edge (centre of its first edge, nudged)
          a = h[0]
          b = h[1]
          mx = (a[0] + b[0]) / 2.0
          mz = (a[1] + b[1]) / 2.0
          # holes are clockwise: the solid lies to the LEFT of the edge
          lx = -(b[1] - a[1])
          lz = b[0] - a[0]
          l = Math.hypot(lx, lz)
          l = 1.0 if l < 1e-9
          point_in_poly?([mx + lx / l * 0.5, mz + lz / l * 0.5], o)
        end
        [o, mine]
      end
    end

    def region_area(x0, x1, z0, z1, holes)
      region_loops(x0, x1, z0, z1, holes).sum { |l| signed_area(l) }
    end

    # ------------------------------------------------------------------
    # Wall runs: offsets & mitres (plan, mm)
    # ------------------------------------------------------------------

    def unit(a, b)
      dx = b[0] - a[0]
      dy = b[1] - a[1]
      l = Math.hypot(dx, dy)
      raise ArgumentError, "wall segment has zero length at #{a.inspect}" if l < 1

      [dx / l, dy / l, l]
    end

    # Intersection of line p + t*d with q + s*e (2D). nil if parallel.
    def line_x(p, d, q, e)
      den = d[0] * e[1] - d[1] * e[0]
      return nil if den.abs < 1e-9

      t = ((q[0] - p[0]) * e[1] - (q[1] - p[1]) * e[0]) / den
      [p[0] + d[0] * t, p[1] + d[1] * t]
    end

    # For a corner between segment A (a0->a1) and B (b0=a1->b1), and a layer
    # band offset y (left of travel positive), returns the mitre point and its
    # distance along A from a0 and along B from b0.
    def mitre_offsets(a0, a1, b1, y)
      ua = unit(a0, a1)
      ub = unit(a1, b1)
      na = [-ua[1], ua[0]]
      nb = [-ub[1], ub[0]]
      pa = [a0[0] + na[0] * y, a0[1] + na[1] * y]
      pb = [a1[0] + nb[0] * y, a1[1] + nb[1] * y]
      x = line_x(pa, ua, pb, ub)
      return [ua[2], 0.0] if x.nil? # straight continuation

      along_a = (x[0] - a0[0]) * ua[0] + (x[1] - a0[1]) * ua[1]
      along_b = (x[0] - a1[0]) * ub[0] + (x[1] - a1[1]) * ub[1]
      [along_a, along_b]
    end

    # ------------------------------------------------------------------
    # Thermal
    # ------------------------------------------------------------------
    def layer_r(layer)
      mat = hget(layer, :material).to_s
      t = hget(layer, :thickness).to_f
      rv = hget(layer, :r_value)
      lam = hget(layer, :lambda)
      lib = LAMBDA[mat]
      if rv
        [rv.to_f, nil, 'R given']
      elsif lam
        raise ArgumentError, "layer #{mat}: lambda must be > 0" unless lam.to_f.positive?

        [t / 1000.0 / lam.to_f, lam.to_f, 'lambda given']
      elsif lib && lib[:r_value]
        [lib[:r_value], nil, lib[:note]]
      elsif lib
        [t / 1000.0 / lib[:lambda], lib[:lambda], lib[:note]]
      else
        raise ArgumentError, "wall_u_value: unknown material '#{mat}'. Give lambda or r_value, or one of: " \
                             "#{LAMBDA.keys.join(', ')}"
      end
    end

    # Blocks per m2 for a face size and joint (mm).
    def blocks_per_m2(bl, bh, joint)
      1e6 / ((bl + joint) * (bh + joint))
    end
  end

  # ======================================================================
  # Calculators
  # ======================================================================

  calculator('daylight_ventilation_check',
             category: 'envelope',
             description: 'Natural light and ventilation of a habitable room: aggregate glazing >= 8% and openable ' \
                          'area >= 4% of the floor area (IRC 2021 R303.1). Give areas directly or a list of windows ' \
                          '(glass area estimated from the frame type).',
             params: {
               floor_area_m2: { type: :number, default: 16, min: 0.1, desc: 'room floor area, m2' },
               glazing_area_m2: { type: :number, default: nil, min: 0, desc: 'total glass area, m2 (optional)' },
               openable_area_m2: { type: :number, default: nil, min: 0, desc: 'total openable area, m2 (optional)' },
               windows: { type: :array, default: [{ 'width' => 1500, 'height' => 1500, 'type' => 'sliding' }],
                          desc: '[{width, height (mm), type: fixed|casement|sliding|tilt_turn, count}] used when areas are not given' }
             }) do |p|
    fa = p[:floor_area_m2]
    # glass / frame-opening ratio and openable share by window type (rule of thumb for aluminium frames)
    ratios = { 'fixed' => [0.85, 0.0], 'casement' => [0.72, 1.0], 'tilt_turn' => [0.72, 1.0],
               'sliding' => [0.75, 0.5], 'awning' => [0.72, 1.0] }
    rows = []
    gl = p[:glazing_area_m2]
    op = p[:openable_area_m2]
    if gl.nil? || op.nil?
      g_sum = 0.0
      o_sum = 0.0
      p[:windows].each do |w|
        wd = EnvelopeMath.hget(w, :width).to_f
        ht = EnvelopeMath.hget(w, :height).to_f
        n = (EnvelopeMath.hget(w, :count) || 1).to_i
        t = (EnvelopeMath.hget(w, :type) || 'casement').to_s
        gr, orat = ratios[t] || ratios['casement']
        a = wd * ht / 1e6 * n
        g_sum += a * gr
        o_sum += a * orat
        rows << { size: "#{wd.round}x#{ht.round}", type: t, count: n, opening_m2: EnvelopeMath.r(a),
                  glass_m2: EnvelopeMath.r(a * gr), openable_m2: EnvelopeMath.r(a * orat) }
      end
      gl ||= g_sum
      op ||= o_sum
    end
    need_g = 0.08 * fa
    need_o = 0.04 * fa
    {
      inputs: p,
      result: { glazing_m2: EnvelopeMath.r(gl), openable_m2: EnvelopeMath.r(op),
                glazing_pct: EnvelopeMath.r(gl / fa * 100, 1), openable_pct: EnvelopeMath.r(op / fa * 100, 1),
                min_glazing_m2: EnvelopeMath.r(need_g), min_openable_m2: EnvelopeMath.r(need_o),
                recommended_glazing_m2: EnvelopeMath.r(0.12 * fa), windows: rows },
      checks: [
        EnvelopeMath.check('Glazing area >= 8% of floor', EnvelopeMath.r(gl / fa * 100, 1), '>= 8 %', gl >= need_g - 1e-9,
                           'IRC 2021 R303.1'),
        EnvelopeMath.check('Openable area >= 4% of floor', EnvelopeMath.r(op / fa * 100, 1), '>= 4 %', op >= need_o - 1e-9,
                           'IRC 2021 R303.1')
      ],
      notes: ['The code minimum gives a dim room: 10-15% glazing of floor area is the usual design target ' \
              '(rule of thumb); in Duhok shade it (overhangs south, fins/shutters east-west).',
              'Glass share of a window opening is ~70-85% depending on frame/sash sightlines (rule of thumb); a ' \
              'sliding window opens only about half its area.',
              'IRC R303.1 allows mechanical ventilation / artificial light instead (exceptions); local Iraqi/KRG ' \
              'codes govern.'],
      sources: [EnvelopeMath::IRC_R303]
    }
  end

  calculator('egress_window_check',
             category: 'envelope',
             description: 'Emergency escape and rescue window of a sleeping room (IRC 2021 R310.2): net clear ' \
                          'opening >= 0.530 m2 (0.465 m2 at grade), clear height >= 610 mm, clear width >= 508 mm, ' \
                          'sill <= 1118 mm above floor. Give the clear opening, or the frame size and type to estimate it.',
             params: {
               clear_width: { type: :number, default: nil, min: 0, desc: 'net clear opening width when open, mm' },
               clear_height: { type: :number, default: nil, min: 0, desc: 'net clear opening height, mm' },
               window_width: { type: :number, default: 1200, min: 100, desc: 'frame outer width, mm (used if clear size not given)' },
               window_height: { type: :number, default: 1400, min: 100, desc: 'frame outer height, mm' },
               type: { type: :enum, values: %w[casement tilt_turn sliding hung fixed], default: 'casement' },
               sashes: { type: :integer, default: 2, min: 1, max: 4 },
               sill_height: { type: :number, default: 900, min: 0, desc: 'floor to bottom of clear opening, mm' },
               at_grade: { type: :boolean, default: false, desc: 'grade-floor or below-grade opening (5.0 sq ft rule)' }
             }) do |p|
    est = false
    cw = p[:clear_width]
    ch = p[:clear_height]
    if cw.nil? || ch.nil?
      est = true
      frame = 50.0
      sash = 60.0
      w = p[:window_width]
      h = p[:window_height]
      n = p[:sashes]
      case p[:type]
      when 'sliding'
        cw ||= (w - 2 * frame) / 2.0 - 2 * sash
        ch ||= h - 2 * frame - 2 * sash
      when 'hung'
        cw ||= w - 2 * frame - 2 * sash
        ch ||= (h - 2 * frame) / 2.0 - 2 * sash
      when 'fixed'
        cw ||= 0.0
        ch ||= 0.0
      else
        mull = n > 1 ? (n - 1) * 60.0 : 0.0
        cw ||= (w - 2 * frame - mull) / n - 2 * sash
        ch ||= h - 2 * frame - 2 * sash
      end
    end
    cw = [cw, 0].max
    ch = [ch, 0].max
    area = cw * ch / 1e6
    need = p[:at_grade] ? 0.465 : 0.530
    checks = [
      EnvelopeMath.check('Net clear opening area', EnvelopeMath.r(area, 3), ">= #{need} m2", area >= need, 'IRC 2021 R310.2.1'),
      EnvelopeMath.check('Net clear opening height', ch.round, '>= 610 mm', ch >= 610, 'IRC 2021 R310.2.1'),
      EnvelopeMath.check('Net clear opening width', cw.round, '>= 508 mm', cw >= 508, 'IRC 2021 R310.2.1'),
      EnvelopeMath.check('Sill height above floor', p[:sill_height].round, '<= 1118 mm', p[:sill_height] <= 1118,
                         'IRC 2021 R310.2.2')
    ]
    notes = []
    notes << 'Clear opening ESTIMATED from frame 50 mm + sash 60 mm sightlines (typical aluminium); measure the real sash.' if est
    notes << 'A fixed window is never an escape opening.' if p[:type] == 'fixed'
    notes << 'Sliding windows open only half the width: they often fail egress - use a casement/tilt-turn sash ' \
             '>= 600 mm clear wide in bedrooms.'
    notes << 'Security grilles (حماية) on bedroom windows must be openable from inside without keys or tools ' \
             'or the escape opening is lost (IRC R310.4 bars, grilles and covers).'
    notes << 'IRC is a reference here: Iraqi / Kurdistan Region civil-defence rules govern.'
    {
      inputs: p,
      result: { clear_width: cw.round, clear_height: ch.round, clear_area_m2: EnvelopeMath.r(area, 3),
                required_area_m2: need, estimated: est, ok: checks.all? { |c| c[:ok] } },
      checks: checks, notes: notes, sources: [EnvelopeMath::IRC_R310]
    }
  end

  calculator('door_size_guide',
             category: 'envelope',
             description: 'Standard door sizes by use (entrance, interior, bathroom, kitchen, double, garage, ' \
                          'accessible) with clear-width checks: ADA 2010 §404.2.3 (815 mm clear) and IRC 2021 R311.2 ' \
                          'egress door (813 mm clear, 1981 mm clear height).',
             params: {
               use: { type: :enum, default: 'interior',
                      values: %w[entrance interior bedroom bathroom kitchen storage double_entrance balcony garage accessible],
                      desc: 'door use' },
               leaf_width: { type: :number, default: nil, min: 300, desc: 'proposed leaf width, mm (optional)' },
               leaf_height: { type: :number, default: nil, min: 1500, desc: 'proposed leaf height, mm (optional)' },
               leaf_thickness: { type: :number, default: 40, min: 20 },
               stop_width: { type: :number, default: 12, min: 0, desc: 'door stop projection, mm' }
             }) do |p|
    # [leaf width range, typical leaf, height, frame outer width, note] - typical practice (Neufert / local)
    t = {
      'entrance' => [[1000, 1200], 1000, 2200, 'Main villa entrance; 1200-1600 pivot or 1000+400 leaf-and-half for grand entrances.'],
      'interior' => [[800, 900], 900, 2100, 'Living rooms, corridors; 900 leaf is the comfortable standard.'],
      'bedroom' => [[800, 900], 900, 2100, 'Bedrooms: 900 to move furniture; 800 is the minimum.'],
      'bathroom' => [[700, 800], 800, 2100, 'Bathroom/WC: 700 minimum, 800 preferred; opens OUT or slides if the room is small.'],
      'kitchen' => [[800, 900], 900, 2100, 'Kitchen: 900 for appliances (fridge 700-750 deep).'],
      'storage' => [[600, 800], 700, 2100, 'Store/laundry.'],
      'double_entrance' => [[1400, 1800], 1600, 2400, 'Two leaves 700-900 each; classic villas often 1600-1800 x 2400-2700.'],
      'balcony' => [[800, 900], 900, 2200, 'Single glazed door; sliding 1800-2400 wide is common.'],
      'garage' => [[2500, 5000], 2700, 2250, 'Single car 2500-3000 wide, double 4800-5400; clear height 2100-2400.'],
      'accessible' => [[900, 1000], 1000, 2100, 'Leaf 900-1000 gives >= 815 mm clear with a 40 mm leaf and stop.']
    }
    rng, typ, hgt, note = t[p[:use]]
    lw = p[:leaf_width] || typ
    lh = p[:leaf_height] || hgt
    # clear width with the door open 90 deg: between leaf face and the stop on the latch side
    clear = lw - p[:leaf_thickness] - p[:stop_width] - 5
    clear_h = lh - 10
    frame_outer = lw + 2 * 40 + 6
    checks = []
    unless p[:use] == 'garage'
      checks << EnvelopeMath.check('Accessible clear width (door open 90 deg)', clear.round, '>= 815 mm',
                                   clear >= 815, 'ADA 2010 §404.2.3')
      if %w[entrance double_entrance].include?(p[:use])
        checks << EnvelopeMath.check('Egress door clear width', clear.round, '>= 813 mm', clear >= 813, 'IRC 2021 R311.2')
        checks << EnvelopeMath.check('Egress door clear height', clear_h.round, '>= 1981 mm', clear_h >= 1981, 'IRC 2021 R311.2')
      end
    end
    checks << EnvelopeMath.check("Leaf width in typical range for #{p[:use]}", lw.round, "#{rng[0]}-#{rng[1]} mm",
                                 lw >= rng[0] && lw <= rng[1], 'typical practice (Neufert Architects\' Data, 4th ed.)')
    {
      inputs: p,
      result: { use: p[:use], typical_leaf: "#{typ} x #{hgt}", leaf_range_mm: rng, leaf_width: lw, leaf_height: lh,
                clear_width_open_90: clear.round, frame_outer_width_approx: frame_outer.round,
                rough_opening_width_approx: (frame_outer + 20).round, head_height: lh + 40,
                table: t.map { |k, v| { use: k, leaf_range: v[0], typical: "#{v[1]}x#{v[2]}" } } },
      checks: checks,
      notes: [note,
              'Clear width = leaf - leaf thickness - stop - ~5 mm hinge offset (approximation).',
              'Keep door heads aligned with window heads (typically 2100-2200 mm above FFL) on each floor.',
              'Accessibility checks are for reference; Iraqi / KRG codes govern.'],
      sources: [EnvelopeMath::ADA_404, EnvelopeMath::IRC_R311, 'Neufert, Architects\' Data, 4th ed. (door sizes, typical practice)']
    }
  end

  calculator('wall_u_value',
             category: 'envelope',
             description: 'Thermal transmittance (U-value) of a wall build-up: R = Rsi + sum(d/lambda) + Rse with ' \
                          'ISO 6946:2017 surface resistances. Layers use library lambda values (ISO 10456 classes) ' \
                          'or your own lambda / R.',
             params: {
               layers: { type: :array,
                         default: [{ 'material' => 'cement_plaster', 'thickness' => 20 },
                                   { 'material' => 'block_hollow_200', 'thickness' => 200 },
                                   { 'material' => 'gypsum_plaster', 'thickness' => 15 }],
                         desc: 'outside -> inside: [{material, thickness mm, lambda?, r_value?}]' },
               rsi: { type: :number, default: 0.13, min: 0, desc: 'internal surface resistance m2K/W' },
               rse: { type: :number, default: 0.04, min: 0, desc: 'external surface resistance m2K/W' },
               target_u: { type: :number, default: nil, min: 0.05, desc: 'optional target U, W/m2K' }
             }) do |p|
    raise ArgumentError, 'wall_u_value: give at least one layer' if p[:layers].empty?

    rows = p[:layers].map do |l|
      rv, lam, note = EnvelopeMath.layer_r(l)
      { material: EnvelopeMath.hget(l, :material).to_s, thickness: EnvelopeMath.hget(l, :thickness).to_f,
        lambda: lam, r: EnvelopeMath.r(rv, 4), r_exact: rv, note: note }
    end
    rt = p[:rsi] + p[:rse] + rows.sum { |x| x.delete(:r_exact) }
    u = 1.0 / rt
    checks = []
    if p[:target_u]
      checks << EnvelopeMath.check('U-value meets target', EnvelopeMath.r(u, 3), "<= #{p[:target_u]} W/m2K",
                                   u <= p[:target_u], 'project target / local energy code')
    end
    ins = 0.035
    need_ins = p[:target_u] && u > p[:target_u] ? ((1.0 / p[:target_u] - rt) * ins * 1000).ceil : 0
    {
      inputs: p,
      result: { layers: rows, r_total: EnvelopeMath.r(rt, 4), u_value: EnvelopeMath.r(u, 3),
                total_thickness_mm: rows.sum { |x| x[:thickness] }.round,
                extra_insulation_mm_at_0_035: need_ins },
      checks: checks,
      notes: ['Typical results: plastered 200 hollow block ~2.0-2.4 W/m2K; + 50 mm XPS/EPS ~0.5-0.6; ' \
              '+ 75 mm ~0.4 (calculated with these defaults).',
              'In Duhok (hot dry summers > 40 C, cold winters) external insulation with stone or render outside ' \
              'cuts cooling load and keeps the block mass inside; use a vapour-open mineral wool behind ventilated stone.',
              'Thermal bridges (columns, beams, lintels) are not included: insulate them too.',
              'Lambda values are typical design values; the manufacturer\'s declared value governs. Iraqi / KRG ' \
              'energy requirements govern targets.'],
      sources: [EnvelopeMath::ISO_6946, EnvelopeMath::ISO_10456,
                'CIBSE Guide A: Environmental design (2015), section 3 - thermal properties of building structures']
    }
  end

  calculator('masonry_quantities',
             category: 'envelope',
             description: 'Blockwork + plaster take-off for a wall: net area after openings, 400x200 blocks with ' \
                          '10 mm joints (11.6 /m2), mortar, lintels, plaster m2 both sides incl. reveals, cement bags ' \
                          '(typical practice).',
             params: {
               length: { type: :number, default: 5000, min: 1, desc: 'wall length, mm' },
               height: { type: :number, default: 3000, min: 1, desc: 'mm' },
               thickness: { type: :number, default: 200, min: 50, desc: 'block thickness, mm' },
               openings: { type: :array, default: [[1200, 1500]], desc: '[[w,h], ...] or [{width,height}], mm' },
               block_length: { type: :number, default: 400, min: 50 },
               block_height: { type: :number, default: 200, min: 50 },
               joint: { type: :number, default: 10, min: 0 },
               waste_pct: { type: :number, default: 5, min: 0 },
               plaster_sides: { type: :integer, default: 2, min: 0, max: 2 },
               plaster_thickness: { type: :number, default: 20, min: 0 },
               lintel_bearing: { type: :number, default: 150, min: 0, desc: 'each side, mm' },
               lintel_height: { type: :number, default: 200, min: 50 },
               hollow: { type: :boolean, default: true, desc: 'hollow blocks (shell bedding)' }
             }) do |p|
    ops = p[:openings].map do |o|
      o.is_a?(Hash) ? [EnvelopeMath.hget(o, :width).to_f, EnvelopeMath.hget(o, :height).to_f] : [o[0].to_f, o[1].to_f]
    end
    gross = p[:length] * p[:height] / 1e6
    open_a = ops.sum { |w, h| w * h / 1e6 }
    lint_a = ops.sum { |w, _| (w + 2 * p[:lintel_bearing]) * p[:lintel_height] / 1e6 }
    net = gross - open_a
    block_net = net - lint_a
    raise ArgumentError, 'masonry_quantities: openings larger than the wall' if block_net <= 0

    per = EnvelopeMath.blocks_per_m2(p[:block_length], p[:block_height], p[:joint])
    blocks = block_net * per
    vol_wall = block_net * p[:thickness] / 1000.0
    vol_blocks = blocks * p[:block_length] * p[:block_height] * p[:thickness] / 1e9
    mortar = (vol_wall - vol_blocks) * (p[:hollow] ? 1.25 : 1.0)
    reveals = ops.sum { |w, h| (2 * h + w) * p[:thickness] / 1e6 }
    plaster_face = net * p[:plaster_sides]
    plaster_total = plaster_face + (p[:plaster_sides] > 0 ? reveals : 0)
    plaster_vol = plaster_total * p[:plaster_thickness] / 1000.0
    # dry volume x1.30, 1:4 cement:sand for mortar, 1:3 plaster; cement 1440 kg/m3; 50 kg bags (rule of thumb)
    cem_mortar = mortar * 1.30 / 5.0 * 1440 / 50.0
    cem_plaster = plaster_vol * 1.30 / 4.0 * 1440 / 50.0
    {
      inputs: p,
      result: { gross_m2: EnvelopeMath.r(gross), openings_m2: EnvelopeMath.r(open_a), net_m2: EnvelopeMath.r(net),
                lintel_face_m2: EnvelopeMath.r(lint_a), blockwork_m2: EnvelopeMath.r(block_net),
                blocks_per_m2: EnvelopeMath.r(per), blocks: blocks.ceil,
                blocks_with_waste: (blocks * (1 + p[:waste_pct] / 100.0)).ceil,
                mortar_m3: EnvelopeMath.r(mortar, 3), lintels: ops.size,
                lintel_concrete_m3: EnvelopeMath.r(lint_a * p[:thickness] / 1000.0, 3),
                plaster_m2: EnvelopeMath.r(plaster_total), plaster_reveals_m2: EnvelopeMath.r(reveals),
                plaster_m3: EnvelopeMath.r(plaster_vol, 3),
                cement_bags_50kg: (cem_mortar + cem_plaster).ceil },
      checks: [],
      notes: ["#{p[:block_length].round}x#{p[:block_height].round} blocks + #{p[:joint].round} mm joints = " \
              "#{EnvelopeMath.r(per)} blocks/m2 (before waste).",
              'Mortar for hollow blocks +25% for shell bedding and cell filling at bed joints (rule of thumb).',
              'Cement: mortar 1:4, plaster 1:3 by volume, dry-volume factor 1.30, cement 1440 kg/m3 (rule of thumb).',
              'Lintel concrete and reinforcement per the structural engineer; bearing >= 150 mm each side (typical).'],
      sources: ['Estimating practice (rule of thumb); cross-check with qto_blockwork and local market block sizes']
    }
  end

  calculator('window_wall_ratio',
             category: 'envelope',
             description: 'Window-to-wall ratio of a facade with orientation advice for Duhok\'s hot summers, and the ' \
                          'ASHRAE 90.1-2019 40% prescriptive limit as an upper reference.',
             params: {
               facade_length: { type: :number, default: 12_000, min: 1, desc: 'mm' },
               facade_height: { type: :number, default: 6600, min: 1, desc: 'mm' },
               window_area_m2: { type: :number, default: nil, min: 0, desc: 'total window (frame) area, m2' },
               windows: { type: :array, default: [[1500, 1500], [1500, 1500], [1500, 1500], [1500, 1500]],
                          desc: '[[w,h],...] mm, used if window_area_m2 is not given' },
               orientation: { type: :enum, values: %w[south north east west], default: 'south' }
             }) do |p|
    wall = p[:facade_length] * p[:facade_height] / 1e6
    wa = p[:window_area_m2] || p[:windows].sum { |w| w[0].to_f * w[1].to_f / 1e6 }
    wwr = wa / wall * 100
    rec = { 'south' => [20, 35, 'Horizontal overhang/balcony over every south window (see overhang_design).'],
            'north' => [15, 30, 'Even daylight, little sun: good for studios and kitchens.'],
            'east' => [10, 20, 'Low morning sun: vertical fins, shutters or deep reveals.'],
            'west' => [10, 15, 'Worst orientation in Duhok summers (low hot afternoon sun): small, deep-set, ' \
                                'external shutters (كيپنك) or louvres.'] }[p[:orientation]]
    {
      inputs: p,
      result: { wall_m2: EnvelopeMath.r(wall), window_m2: EnvelopeMath.r(wa), wwr_pct: EnvelopeMath.r(wwr, 1),
                recommended_pct: rec[0..1] },
      checks: [
        EnvelopeMath.check('WWR within typical range for orientation', EnvelopeMath.r(wwr, 1), "#{rec[0]}-#{rec[1]} %",
                           wwr >= rec[0] && wwr <= rec[1], 'rule of thumb, hot-dry climate'),
        EnvelopeMath.check('WWR <= 40% (prescriptive reference)', EnvelopeMath.r(wwr, 1), '<= 40 %', wwr <= 40,
                           'ASHRAE 90.1-2019 §5.5.4.2.1')
      ],
      notes: [rec[2], 'Classical facades: windows 1:1.6-1:2 (w:h), piers >= window width, heads aligned per floor.',
              'Local Iraqi / KRG codes govern; ASHRAE is a reference.'],
      sources: [EnvelopeMath::ASHRAE_901]
    }
  end
end
