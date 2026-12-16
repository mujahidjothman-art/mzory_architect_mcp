# frozen_string_literal: true

module MzoryArchitect
  # Site & landscape: boundary walls, gates, paving, parking, lawn, trees,
  # shrubs, hedges, planters, swimming pool and pergola. Plants are low-poly
  # but correctly sized/shaped components so they read realistically in
  # elevations and renders and stay light in the model.
  module ClassicKit
    module_function

    STRIPE_WHITE = '#F2F2EE'

    # Unit blob (radius 1000) for crowns: revolved half-ellipse, 10 segments.
    def blob_def(model, color)
      # 18 x 10 facets, smoothed: reads as a soft rounded crown, not a faceted low-poly ball.
      definition(model, format('MZ Crown blob v2 %s', color)) do |e|
        prof = [[0, -1000]] + (1..9).map do |i|
          a = -90 + 180.0 * i / 10
          [1000 * Math.cos(a * Math::PI / 180), 1000 * Math.sin(a * Math::PI / 180)]
        end + [[0, 1000]]
        sub(e, 'Foliage', color) do |g|
          Geo.revolve(g, dedupe(prof.map { |r, z| [r.round(2), z.round(2)] }), 0, 0, segments: 18)
          soften(g, 50)
        end
      end
    end

    def blob(ents, bdef, x, y, z, rx, ry, rz, rot = 0)
      ents.add_instance(bdef, tr(x, y, z) * rz(rot) * sc(rx / 1000.0, ry / 1000.0, rz / 1000.0))
    end

    def trunk(ents, a, b, r0, r1 = nil)
      r1 ||= r0 * 0.7
      sub(ents, 'Trunk', 'bark') do |g|
        rings = [[a, r0], [b, r1]].map do |c, r|
          circle_pts(r, 8).map { |x, y| [c[0] + x, c[1] + y, c[2]] }
        end
        if (a[0] - b[0]).abs < 1e-6 && (a[1] - b[1]).abs < 1e-6
          loft(g, rings, closed: true, caps: true)
        else
          Geo.rod(g, a, b, (r0 + r1) / 2.0, segments: 8)
        end
        soften(g, 50)
      end
    end

    # One tree per species at its nominal size (Site::TREES), origin at the root.
    def tree_def(model, species)
      t = Site::TREES[species]
      h = t[:height].to_f
      c = t[:crown].to_f
      col = t[:color]
      bd = blob_def(model, col)
      definition(model, format('MZ Tree %s', species)) do |e|
        case species
        when 'cypress'
          trunk(e, [0, 0, 0], [0, 0, 900], 120, 100)
          prof = [[0, 600], [0.32, 900], [0.48, 2200], [0.5, 3800], [0.44, 5600], [0.3, 7300], [0.14, 8400], [0, h]]
          sub(e, 'Crown (columnar)', col) do |g|
            Geo.revolve(g, prof.map { |r, z| [r * c, z] }, 0, 0, segments: 10)
            soften(g, 50)
          end
          [[0.1, 0.05, 3000, 0.35], [-0.08, -0.1, 5200, 0.3]].each do |dx, dy, z, s|
            blob(e, bd, dx * c, dy * c, z, s * c, s * c, 900)
          end
        when 'palm'
          sub(e, 'Ringed trunk', 'bark') do |g|
            rings = []
            n = 14
            (0..n).each do |i|
              z = (h - 700) * i / n
              r = (i.even? ? 200 : 185) - 40.0 * i / n
              rings << circle_pts(r, 10).map { |x, y| [x + 120 * Math.sin(i * 0.25), y, z] }
            end
            loft(g, rings, closed: true, caps: true)
            soften(g, 50)
          end
          top = [120 * Math.sin(14 * 0.25), 0, h - 700]
          sub(e, 'Fronds', col) do |g|
            18.times do |k|
              a = k * 20.0 + (k.odd? ? 10 : 0)
              tilt = k.odd? ? 25 : 55
              len = c / 2.0 * (k.odd? ? 0.85 : 1.0)
              pts = (0..4).map do |i|
                s = len * i / 4.0
                droop = (tilt * Math::PI / 180) - 0.9 * (i / 4.0)**2
                [s * Math.cos(droop), 0, s * Math.sin(droop)]
              end
              widths = [120, 420, 380, 260, 60]
              fr = sub(g, 'Frond') do |fe|
                pts.each_cons(2).with_index do |(p0, p1), i|
                  bar(fe, p0, p1, widths[i], 18)
                end
              end
              fr.transform!(tr(*top) * rz(a))
            end
          end
          sub(e, 'Date cluster', '#B5762E') { |g| Geo.revolve(g, [[0, -500], [180, -350], [160, -100], [0, 0]], top[0], 0, segments: 8) }
        when 'olive'
          stems = [[-300, 150, 25], [250, 200, -20], [50, -300, 10]]
          stems.each do |dx, dy, _|
            trunk(e, [0, 0, 0], [dx, dy, 1800], 130, 90)
          end
          trunk(e, [0, 0, 0], [0, 0, 400], 240, 200)
          [[0, 0, 3300, 0.5, 0.5, 0.33], [-0.25, 0.15, 2900, 0.33, 0.3, 0.25], [0.27, 0.12, 3000, 0.32, 0.3, 0.24],
           [0.05, -0.28, 2800, 0.3, 0.3, 0.22], [0.0, 0.1, 3900, 0.32, 0.3, 0.2]].each_with_index do |(dx, dy, z, sx, sy, sz), i|
            blob(e, bd, dx * c, dy * c, z * h / 5000, sx * c, sy * c, sz * c, i * 37)
          end
        when 'pine'
          trunk(e, [0, 0, 0], [0, 0, h * 0.62], 260, 160)
          trunk(e, [0, 0, h * 0.5], [c * 0.22, 0, h * 0.72], 110, 70)
          trunk(e, [0, 0, h * 0.55], [-c * 0.2, c * 0.08, h * 0.75], 110, 70)
          [[0, 0, 0.8, 0.5, 0.45, 0.14], [0.25, 0.05, 0.74, 0.3, 0.28, 0.1], [-0.24, 0.1, 0.76, 0.3, 0.27, 0.1],
           [0.02, 0, 0.9, 0.32, 0.3, 0.09], [0.05, -0.25, 0.72, 0.25, 0.25, 0.08]].each_with_index do |(dx, dy, z, sx, sy, sz), i|
            blob(e, bd, dx * c, dy * c, z * h, sx * c, sy * c, sz * c * 2, i * 23)
          end
        else # deciduous / fruit: trunk + scaffold branches + clustered round crown
          bh = species == 'fruit' ? 0.25 : 0.33
          trunk(e, [0, 0, 0], [0, 0, h * bh + 300], species == 'fruit' ? 140 : 220)
          3.times do |k|
            a = (k * 120 + 15) * Math::PI / 180
            trunk(e, [0, 0, h * bh], [c * 0.22 * Math.cos(a), c * 0.22 * Math.sin(a), h * 0.6], 90, 60)
          end
          cz = h - c * 0.45
          [[0, 0, 0, 0.42, 0.42, 0.36], [0.22, 0.05, -0.06, 0.3, 0.3, 0.26], [-0.2, 0.12, -0.05, 0.3, 0.28, 0.26],
           [0.02, -0.24, -0.08, 0.28, 0.3, 0.24], [0.05, 0.02, 0.18, 0.3, 0.3, 0.22]].each_with_index do |(dx, dy, dz, sx, sy, sz), i|
            blob(e, bd, dx * c, dy * c, cz + dz * c, sx * c, sy * c, sz * c, i * 41)
          end
        end
      end
    end

    # Ball finial for gate piers / wall pillars.
    def ball_finial(ents, x, y, z, d, material)
      r = d / 2.0
      prof = [[0, 0], [r * 0.7, 0], [r * 0.7, r * 0.15], [r * 0.35, r * 0.3], [r * 0.3, r * 0.45]] +
             (1..6).map { |i| a = -60 + 150.0 * i / 6; [r * Math.cos(a * Math::PI / 180), r * 1.45 + r * Math.sin(a * Math::PI / 180)] } +
             [[0, r * 2.45]]
      revolve_part(ents, dedupe(prof.map { |a, b| [a.round(2), b.round(2)] }), name: 'Ball finial', material: material,
                                                                              segments: 16, cx: x, cy: y).transform!(tr(0, 0, z))
    end

    # Square pier with base, shaft, moulded cap and ball finial, centred at (x, y).
    def pier(ents, x, y, size, height, material, finial: true)
      s = size.to_f
      sub(ents, 'Pier', material) do |g|
        box_part(g, x - s / 2 - 30, y - s / 2 - 30, 0, s + 60, s + 60, 250, name: 'Pier base', material: material)
        box_part(g, x - s / 2, y - s / 2, 250, s, s, height - 450, name: 'Pier shaft', material: material)
        box_part(g, x - s / 2 - 20, y - s / 2 - 20, height - 200, s + 40, s + 40, 60, name: 'Cap neck', material: material)
        box_part(g, x - s / 2 - 50, y - s / 2 - 50, height - 140, s + 100, s + 100, 90, name: 'Cap slab', material: material)
        box_part(g, x - s / 2 - 30, y - s / 2 - 30, height - 50, s + 60, s + 60, 50, name: 'Cap top', material: material)
        ball_finial(g, x, y, height, s * 0.75, material) if finial
      end
    end

    # Iron railing panel between two plan points: rails + square bars + spear tips.
    def railing_panel(ents, a, b, z0, z1, bar_pitch = 115, sq = 16)
      len = Geo.dist2(a, b)
      return if len < 2 * sq

      dx = (b[0] - a[0]) / len
      dy = (b[1] - a[1]) / len
      sub(ents, 'Iron railing', 'wrought_iron') do |g|
        bar(g, [a[0], a[1], z0], [b[0], b[1], z0], 40, 12)
        bar(g, [a[0], a[1], z1 - 120], [b[0], b[1], z1 - 120], 40, 12)
        n = [(len / bar_pitch).floor, 1].max
        n.times do |i|
          s = (i + 0.5) * len / n
          x = a[0] + dx * s
          y = a[1] + dy * s
          Geo.raw_box(g, x - sq / 2.0, y - sq / 2.0, z0 + 12, sq, sq, z1 - z0 - 12 - 40)
          tip = [[x - 18, y - 18], [x + 18, y - 18], [x + 18, y + 18], [x - 18, y + 18]]
          f = Geo.hface(g, tip, z1 - 40, up: false)
          apex = pt(x, y, z1 + 50)
          tip.each_with_index do |p, k|
            q = tip[(k + 1) % 4]
            add_face_safe(g, [pt(p[0], p[1], z1 - 40), pt(q[0], q[1], z1 - 40), apex])
          end
          f
        end
      end
    end
  end

  builder('boundary_wall',
          category: 'site',
          description: 'Classical villa boundary wall (سور) along a plan polyline: plinth course, rendered or stone ' \
                       'wall, moulded coping, piers with caps and ball finials at intervals, optional wrought-iron ' \
                       'railing panels above a low solid wall.',
          params: {
            path: { type: :array, default: [[0, 0], [12_000, 0]], desc: 'plan points [[x,y],...] mm, wall centre line' },
            height: { type: :number, default: 2200, min: 600, desc: 'top of coping / railing, mm' },
            thickness: { type: :number, default: 250, min: 150 },
            style: { type: :enum, values: %w[solid railing], default: 'railing' },
            solid_height: { type: :number, default: 900, min: 300, desc: 'solid part when style = railing' },
            pier_spacing: { type: :number, default: 3000, min: 1500 },
            pier_size: { type: :number, default: 450, min: 250 },
            finials: { type: :boolean, default: true },
            material: { type: :string, default: 'stone_travertine' },
            z: { type: :number, default: 0 }
          }) do |p, ctx|
    path = p[:path].map { |q| [q[0].to_f, q[1].to_f] }
    raise ArgumentError, 'path needs at least 2 points' if path.size < 2

    t = p[:thickness]
    wh = p[:style] == 'railing' ? p[:solid_height] : p[:height]
    piers = 0
    g = Geo.group(ctx.entities, name: format('Boundary wall %s H%d', p[:style], p[:height].round), tag: :site) do |e|
      sec = [[-t / 2.0, 0], [t / 2.0, 0], [t / 2.0, wh - 80], [-t / 2.0, wh - 80]]
      coping = [[-t / 2.0 - 40, wh - 80], [t / 2.0 + 40, wh - 80], [t / 2.0 + 40, wh - 30], [t / 2.0 + 10, wh],
                [-t / 2.0 - 10, wh], [-t / 2.0 - 40, wh - 30]]
      plinth = [[-t / 2.0 - 30, 0], [t / 2.0 + 30, 0], [t / 2.0 + 30, 300], [-t / 2.0 - 30, 300]]
      pier_pts = []
      path.each_cons(2) do |a, b|
        len = Geo.dist2(a, b)
        n = [(len / p[:pier_spacing]).ceil, 1].max
        n.times do |i|
          s0 = len * i / n
          s1 = len * (i + 1) / n
          pa = [a[0] + (b[0] - a[0]) * s0 / len, a[1] + (b[1] - a[1]) * s0 / len]
          pb = [a[0] + (b[0] - a[0]) * s1 / len, a[1] + (b[1] - a[1]) * s1 / len]
          pier_pts << pa
          ClassicKit.seg_extrude(e, plinth, pa + [0], pb + [0], name: 'Plinth course', material: p[:material])
          ClassicKit.seg_extrude(e, sec, pa + [0], pb + [0], name: 'Wall', material: 'stucco_ornament')
          ClassicKit.seg_extrude(e, coping, pa + [0], pb + [0], name: 'Coping', material: p[:material])
          ClassicKit.railing_panel(e, pa, pb, wh, p[:height] - 60) if p[:style] == 'railing'
        end
      end
      pier_pts << path.last
      pier_pts.uniq.each do |x, y|
        ClassicKit.pier(e, x, y, p[:pier_size], p[:height] + 250, p[:material], finial: p[:finials])
        piers += 1
      end
    end
    g.transform!(ClassicKit.tr(0, 0, p[:z])) unless p[:z].zero?
    ctx.note(format('%d piers at <= %d mm, %s wall %d mm high.', piers, p[:pier_spacing].round, p[:style], p[:height].round))
    ctx.note('Railing bars at 115 mm pitch (~100 mm clear) so a 100 mm sphere cannot pass - child-safe rule of thumb.') if p[:style] == 'railing'
    ctx.warn('Check local planning rules for the maximum boundary-wall height facing the street.') if p[:height] > 2500
    ctx.track(g)
    { piers: piers }
  end

  builder('gate',
          category: 'site',
          description: 'Wrought-iron villa gate between two stone piers: swing (1 or 2 leaves) or sliding, square ' \
                       'bars with spear finials, top/mid/bottom rails, optional arched (crowned) top and ball finials.',
          params: {
            origin: { type: :point, default: [0, 0, 0], desc: 'centre of the opening at ground level, mm' },
            width: { type: :number, default: 4000, min: 900, desc: 'clear opening between piers' },
            height: { type: :number, default: 2000, min: 1000, desc: 'gate leaf height at the sides' },
            type: { type: :enum, values: %w[swing sliding], default: 'swing' },
            leaves: { type: :integer, default: 2, min: 1, max: 2 },
            arched: { type: :boolean, default: true },
            piers: { type: :boolean, default: true },
            pier_size: { type: :number, default: 550 },
            material: { type: :string, default: 'wrought_iron' },
            pier_material: { type: :string, default: 'stone_travertine' },
            rotation: { type: :number, default: 0 }
          }) do |p, ctx|
    w = p[:width]
    h = p[:height]
    rise = p[:arched] ? [w * 0.08, 400].min : 0
    nl = p[:type] == 'sliding' ? 1 : p[:leaves]
    g = Geo.group(ctx.entities, name: format('Gate %s %dx%d', p[:type], w.round, h.round), tag: :site) do |e|
      if p[:piers]
        [-1, 1].each { |sgn| ClassicKit.pier(e, sgn * (w / 2.0 + p[:pier_size] / 2.0), 0, p[:pier_size], h + rise + 400, p[:pier_material]) }
      end
      lw = (w - 20 * (nl + 1)) / nl
      nl.times do |k|
        x0 = -w / 2.0 + 20 + k * (lw + 20)
        top = ->(x) { rise.zero? ? h : h + rise * Math.sqrt([1 - ((x / (w / 2.0))**2), 0].max) }
        ClassicKit.sub(e, format('Gate leaf %d', k + 1), p[:material]) do |le|
          [[0, 60], [h * 0.45, 40], [h - 300, 40]].each do |z, rh|
            ClassicKit.bar(le, [x0, 0, 100 + z], [x0 + lw, 0, 100 + z], 40, rh)
          end
          [x0, x0 + lw - 50].each { |x| Geo.raw_box(le, x, -25, 100, 50, 50, h - 100) }
          n = (lw / 115).floor
          n.times do |i|
            x = x0 + (i + 0.5) * lw / n
            zt = top.call(x) - 40
            Geo.raw_box(le, x - 9, -9, 100, 18, 18, zt - 100)
            tip = [[x - 20, -20], [x + 20, -20], [x + 20, 20], [x - 20, 20]]
            Geo.hface(le, tip, zt, up: false)
            ap = ClassicKit.pt(x, 0, zt + 110)
            tip.each_with_index do |q, j|
              r = tip[(j + 1) % 4]
              ClassicKit.add_face_safe(le, [ClassicKit.pt(q[0], q[1], zt), ClassicKit.pt(r[0], r[1], zt), ap])
            end
          end
          # scroll band (C-scrolls approximated by circles of bar) under the top rail
          cx = x0 + lw / 2.0
          [-1, 1].each do |sgn|
            arc = (0..8).map { |i| a = Math::PI * i / 8; [cx + sgn * (120 + 110 * Math.cos(a)), 0, h - 100 + 110 * Math.sin(a)] }
            arc.each_cons(2) { |a, b| ClassicKit.bar(le, a, b, 16, 16) }
          end
        end
      end
      if p[:type] == 'sliding'
        ClassicKit.sub(e, 'Floor track', 'steel_black') { |tg| Geo.raw_box(tg, -w / 2.0, -20, -5, w * 2, 40, 15) }
      end
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.note(format('%s gate, clear opening %d mm (>= 3000 mm for a car, 3500-4000 comfortable - typical practice).', p[:type], w.round))
    ctx.warn('Sliding gate needs a clear run of the same width beside the opening.') if p[:type] == 'sliding'
    ctx.track(g)
  end

  builder('paving',
          category: 'site',
          description: 'Paved area (driveway, terrace, path) from a plan polygon: slab of given thickness with ' \
                       'material (paver_concrete, stone_travertine, asphalt, gravel...) and optional edge kerbs.',
          params: {
            points: { type: :array, default: [[0, 0], [6000, 0], [6000, 4000], [0, 4000]], desc: 'plan polygon, mm' },
            thickness: { type: :number, default: 80, min: 10 },
            z: { type: :number, default: 0, desc: 'top of paving, mm' },
            material: { type: :string, default: 'paver_concrete' },
            kerb: { type: :boolean, default: true },
            kerb_material: { type: :string, default: 'stone_travertine' }
          }) do |p, ctx|
    poly = p[:points].map { |q| [q[0].to_f, q[1].to_f] }
    raise ArgumentError, 'points needs at least 3 points' if poly.size < 3

    g = Geo.group(ctx.entities, name: format('Paving %s', p[:material]), tag: :site) do |e|
      ClassicKit.sub(e, 'Paving slab', p[:material]) { |s| Geo.extrude_up(s, poly, p[:thickness], p[:z] - p[:thickness]) }
      if p[:kerb]
        ring = ClassicKit.signed_area(poly).positive? ? poly.reverse : poly
        (ring + [ring.first]).each_cons(2) do |a, b|
          ClassicKit.seg_extrude(e, [[-150, -200], [0, -200], [0, 30], [-150, 30]], a + [p[:z]], b + [p[:z]],
                                 name: 'Kerb', material: p[:kerb_material])
        end
      end
    end
    area = ClassicKit.signed_area(poly).abs / 1e6
    ctx.note(format('Paved area %.1f m2; fall 1.5-2 %% away from buildings for drainage (rule of thumb).', area))
    ctx.track(g)
    { area_m2: area.round(2) }
  end

  builder('lawn',
          category: 'landscape',
          description: 'Lawn or planting bed from a plan polygon: thin grass (or soil/gravel) surface solid.',
          params: {
            points: { type: :array, default: [[0, 0], [8000, 0], [8000, 6000], [0, 6000]] },
            z: { type: :number, default: 0 },
            thickness: { type: :number, default: 30, min: 5 },
            material: { type: :string, default: 'grass' }
          }) do |p, ctx|
    poly = p[:points].map { |q| [q[0].to_f, q[1].to_f] }
    g = Geo.group(ctx.entities, name: format('Lawn %s', p[:material]), tag: :landscape, material: p[:material]) do |e|
      Geo.extrude_up(e, poly, p[:thickness], p[:z] - p[:thickness] + 10)
    end
    area = ClassicKit.signed_area(poly).abs / 1e6
    ctx.note(format('Lawn %.1f m2. In Duhok summers a lawn needs ~5-6 l/m2/day; consider drought-tolerant ground cover.', area))
    ctx.track(g)
    { area_m2: area.round(2) }
  end

  builder('tree',
          category: 'landscape',
          description: 'Realistic low-poly tree by species (olive, cypress, palm, pine, deciduous, fruit) at its ' \
                       'typical mature size, as a component; plant one or a row (positions).',
          params: {
            species: { type: :enum, values: Site::TREES.keys, default: 'olive' },
            origin: { type: :point, default: [0, 0, 0] },
            positions: { type: :array, default: [], desc: 'optional list of [x,y,z] points to plant several' },
            height: { type: :number, default: 0, min: 0, desc: '0 = typical mature height of the species' },
            vary: { type: :boolean, default: true, desc: 'random rotation and +-10 % size per tree' }
          }) do |p, ctx|
    t = Site::TREES[p[:species]]
    defn = ClassicKit.tree_def(ctx.model, p[:species])
    pos = p[:positions].empty? ? [p[:origin]] : p[:positions]
    base = p[:height].positive? ? p[:height] / t[:height].to_f : 1.0
    rng = Random.new(pos.size * 7919 + p[:species].length)
    g = Geo.group(ctx.entities, name: format('Tree %s x%d', p[:species], pos.size), tag: :landscape) do |e|
      pos.each do |q|
        s = base * (p[:vary] ? 0.9 + 0.2 * rng.rand : 1.0)
        rot = p[:vary] ? rng.rand * 360 : 0
        e.add_instance(defn, ClassicKit.tr(q[0], q[1], q[2] || 0) * ClassicKit.rz(rot) * ClassicKit.sc(s))
      end
    end
    ctx.note(format('%s: ~%.1f m high, crown ~%.1f m, water %s. %s', p[:species], t[:height] * base / 1000.0,
                    t[:crown] * base / 1000.0, t[:water], t[:note]))
    ctx.note('Plant >= half the crown width from walls and >= 3-5 m from foundations/pool shells for large species (rule of thumb).')
    ctx.track(g)
    { count: pos.size, height_mm: (t[:height] * base).round, crown_mm: (t[:crown] * base).round }
  end

  builder('shrub',
          category: 'landscape',
          description: 'Rounded shrub (box, oleander, rosemary...) made of 3-4 overlapping foliage blobs; one or many.',
          params: {
            origin: { type: :point, default: [0, 0, 0] },
            positions: { type: :array, default: [] },
            diameter: { type: :number, default: 1000, min: 200 },
            height: { type: :number, default: 800, min: 200 },
            color: { type: :string, default: '#4E6E3A' }
          }) do |p, ctx|
    bd = ClassicKit.blob_def(ctx.model, p[:color])
    pos = p[:positions].empty? ? [p[:origin]] : p[:positions]
    d = p[:diameter] / 2.0
    hh = p[:height]
    g = Geo.group(ctx.entities, name: format('Shrub D%d x%d', p[:diameter].round, pos.size), tag: :landscape) do |e|
      pos.each_with_index do |q, k|
        x, y, z = q[0], q[1], q[2] || 0
        ClassicKit.blob(e, bd, x, y, z + hh * 0.45, d, d, hh * 0.45, k * 31)
        ClassicKit.blob(e, bd, x + d * 0.35, y + d * 0.1, z + hh * 0.4, d * 0.6, d * 0.6, hh * 0.38, k * 17)
        ClassicKit.blob(e, bd, x - d * 0.3, y - d * 0.2, z + hh * 0.42, d * 0.6, d * 0.55, hh * 0.4, k * 53)
        ClassicKit.blob(e, bd, x, y, z + hh * 0.7, d * 0.55, d * 0.55, hh * 0.3, k * 7)
      end
    end
    ctx.track(g)
    { count: pos.size }
  end

  builder('hedge',
          category: 'landscape',
          description: 'Clipped formal hedge along a plan polyline (slightly battered sides, narrower top, as ' \
                       'gardeners clip it so the base gets light).',
          params: {
            path: { type: :array, default: [[0, 0], [6000, 0]] },
            height: { type: :number, default: 1200, min: 300 },
            width: { type: :number, default: 600, min: 200 },
            z: { type: :number, default: 0 },
            color: { type: :string, default: '#3F5E30' }
          }) do |p, ctx|
    w = p[:width] / 2.0
    tw = w * 0.8
    h = p[:height]
    sec = [[-w, 0], [w, 0], [tw, h - 60], [tw - 60, h], [-tw + 60, h], [-tw, h - 60]]
    g = Geo.group(ctx.entities, name: format('Hedge H%d', h.round), tag: :landscape) do |e|
      p[:path].each_cons(2) do |a, b|
        ClassicKit.seg_extrude(e, sec, [a[0], a[1], p[:z]], [b[0], b[1], p[:z]], name: 'Hedge', material: p[:color])
      end
    end
    ctx.track(g)
  end

  builder('planter',
          category: 'landscape',
          description: 'Classical planter: Versailles-style box or turned stone urn (vase on a square plinth) with ' \
                       'soil and a shrub/topiary ball.',
          params: {
            origin: { type: :point, default: [0, 0, 0] },
            type: { type: :enum, values: %w[urn box], default: 'urn' },
            size: { type: :number, default: 700, min: 300, desc: 'urn diameter / box width, mm' },
            material: { type: :string, default: 'stone_limestone' },
            plant: { type: :boolean, default: true }
          }) do |p, ctx|
    s = p[:size]
    bd = ClassicKit.blob_def(ctx.model, '#3F5E30')
    g = Geo.group(ctx.entities, name: format('Planter %s %d', p[:type], s.round), tag: :landscape) do |e|
      top = 0
      if p[:type] == 'urn'
        r = s / 2.0
        ClassicKit.box_part(e, -r * 0.75, -r * 0.75, 0, r * 1.5, r * 1.5, s * 0.5, name: 'Plinth', material: p[:material])
        prof = [[0, 0], [r * 0.55, 0], [r * 0.55, 0.06 * s], [r * 0.3, 0.12 * s], [r * 0.25, 0.2 * s], [r * 0.5, 0.26 * s],
                [r * 0.85, 0.42 * s], [r * 0.95, 0.62 * s], [r * 1.05, 0.7 * s], [r * 1.05, 0.76 * s], [r * 0.9, 0.76 * s],
                [r * 0.9, 0.7 * s], [0, 0.7 * s]]
        ClassicKit.revolve_part(e, prof, name: 'Urn', material: p[:material], segments: 24).transform!(ClassicKit.tr(0, 0, s * 0.5))
        top = s * 1.2
        ClassicKit.sub(e, 'Soil', 'soil') { |sg| Geo.cylinder(sg, 0, 0, top - 60, r * 0.88, 20, segments: 24) }
      else
        ClassicKit.box_part(e, -s / 2, -s / 2, 100, s, s, s * 0.85, name: 'Box', material: 'wood_painted_white')
        [[-1, -1], [1, -1], [1, 1], [-1, 1]].each do |sx, sy|
          ClassicKit.box_part(e, sx * s / 2 - 40, sy * s / 2 - 40, 0, 80, 80, s * 0.95 + 100, name: 'Corner post', material: 'wood_painted_white')
          ClassicKit.ball_finial(e, sx * s / 2, sy * s / 2, s * 0.95 + 100, 70, 'wood_painted_white')
        end
        top = s * 0.95
        ClassicKit.sub(e, 'Soil', 'soil') { |sg| Geo.raw_box(sg, -s / 2 + 20, -s / 2 + 20, top - 40, s - 40, s - 40, 20) }
      end
      ClassicKit.blob(e, bd, 0, 0, top + s * 0.45, s * 0.5, s * 0.5, s * 0.5) if p[:plant]
    end
    Geo.place(g, p[:origin], 0)
    ctx.track(g)
  end

  builder('swimming_pool',
          category: 'site',
          description: 'In-ground residential pool: concrete shell, blue mosaic lining, sloping floor (shallow to ' \
                       'deep), travertine bull-nose coping, water surface 150 mm below coping, entry steps and ' \
                       'surrounding deck; sized with swimming_pool_design.',
          params: {
            origin: { type: :point, default: [0, 0, 0], desc: 'inner min corner of the pool at coping (deck) level, mm' },
            length: { type: :number, default: 10_000, min: 2000 },
            width: { type: :number, default: 4000, min: 1500 },
            shallow_depth: { type: :number, default: 1200, min: 600 },
            deep_depth: { type: :number, default: 1800, min: 600 },
            wall: { type: :number, default: 250, min: 150 },
            coping: { type: :number, default: 350, min: 200 },
            steps: { type: :boolean, default: true },
            deck: { type: :number, default: 1500, min: 0, desc: 'deck width around the pool, 0 = none' },
            deck_material: { type: :string, default: 'stone_travertine' },
            rotation: { type: :number, default: 0 }
          }) do |p, ctx|
    c = ctx.calc('swimming_pool_design', length: p[:length], width: p[:width], shallow_depth: p[:shallow_depth],
                                         deep_depth: p[:deep_depth])[:result]
    l = p[:length]
    w = p[:width]
    t = p[:wall]
    sd = p[:shallow_depth]
    dd = [p[:deep_depth], sd].max
    slab = 200
    g = Geo.group(ctx.entities, name: format('Swimming pool %dx%d', l.round, w.round), tag: :site) do |e|
      ClassicKit.sub(e, 'Pool shell', 'concrete') do |s|
        Geo.raw_box(s, -t, -t, -dd - slab, t, w + 2 * t, dd + slab - 60)
        Geo.raw_box(s, l, -t, -dd - slab, t, w + 2 * t, dd + slab - 60)
        Geo.raw_box(s, 0, -t, -dd - slab, l, t, dd + slab - 60)
        Geo.raw_box(s, 0, w, -dd - slab, l, t, dd + slab - 60)
      end
      ClassicKit.sub(e, 'Mosaic floor (sloped)', 'mosaic_blue') do |s|
        prof = [[0, -sd], [0, -sd - slab], [l, -dd - slab], [l, -dd]]
        prof = [[0, -sd - slab], [l * 0.4, -sd - slab], [l * 0.75, -dd - slab], [l, -dd - slab], [l, -dd], [l * 0.75, -dd],
                [l * 0.4, -sd], [0, -sd]] if dd > sd
        Geo.xz_extrude(s, prof, w, 0)
      end
      ClassicKit.sub(e, 'Mosaic wall lining', 'mosaic_blue') do |s|
        Geo.raw_box(s, 0, 0, -sd, 8, w, sd - 60)
        Geo.raw_box(s, l - 8, 0, -dd, 8, w, dd - 60)
        Geo.raw_box(s, 8, 0, -dd, l - 16, 8, dd - 60)
        Geo.raw_box(s, 8, w - 8, -dd, l - 16, 8, dd - 60)
      end
      ClassicKit.sub(e, 'Water line tiles', '#1F5D8C') do |s|
        Geo.raw_box(s, 8, 8, -210, l - 16, 2, 150)
        Geo.raw_box(s, 8, w - 10, -210, l - 16, 2, 150)
        Geo.raw_box(s, 8, 10, -210, 2, w - 20, 150)
        Geo.raw_box(s, l - 10, 10, -210, 2, w - 20, 150)
      end
      cp = p[:coping]
      ClassicKit.sub(e, 'Coping (bull-nose)', 'stone_travertine') do |s|
        Geo.raw_box(s, -cp + 30, -cp + 30, -60, l + 2 * cp - 60, cp, 60)
        Geo.raw_box(s, -cp + 30, w - 30, -60, l + 2 * cp - 60, cp, 60)
        Geo.raw_box(s, -cp + 30, 0, -60, cp, w - 30, 60)
        Geo.raw_box(s, l - 30, 0, -60, cp, w - 30, 60)
      end
      if p[:steps]
        n = ((sd - 150) / 250.0).ceil
        rh = (sd - 0.0) / (n + 1)
        sw = [w * 0.45, 1800].min
        ClassicKit.sub(e, 'Entry steps', 'mosaic_blue') do |s|
          n.times do |i|
            Geo.raw_box(s, 8, 8, -sd, 300 * (n - i), sw, rh * (i + 1))
          end
        end
        ClassicKit.sub(e, 'Step nosing tiles', '#E8E4DA') do |s|
          n.times { |i| Geo.raw_box(s, 300 * (n - i) - 30, 8, -sd + rh * (i + 1), 30, sw, 2) }
        end
      end
      ClassicKit.sub(e, 'Water surface', 'water_pool') do |s|
        Geo.hface(s, Geo.rect(8, 8, l - 16, w - 16), -c[:water_level_below_coping])
      end
      if p[:deck].positive?
        dk = p[:deck]
        o = cp - 30
        ClassicKit.sub(e, 'Pool deck', p[:deck_material]) do |s|
          Geo.raw_box(s, -o - dk, -o - dk, -60, l + 2 * (o + dk), dk, 60)
          Geo.raw_box(s, -o - dk, w + o, -60, l + 2 * (o + dk), dk, 60)
          Geo.raw_box(s, -o - dk, -o, -60, dk, w + 2 * o, 60)
          Geo.raw_box(s, l + o, -o, -60, dk, w + 2 * o, 60)
        end
      end
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.note(format('Pool %.1f m3, pump %.1f m3/h (%d h turnover), filter %.2f m2, floor slope %.3f.', c[:volume_m3],
                    c[:pump_flow_m3_h], 6, c[:filter_area_m2], c[:floor_slope]))
    ctx.note('A pool needs a barrier/fence with a self-closing gate where children may be present (typical safety practice).')
    ctx.track(g)
    { calculation: c }
  end

  builder('classical_pergola',
          category: 'landscape',
          description: 'Classical garden pergola (plain timber/steel one: pergola): Tuscan columns (Vignola) or ' \
                       'square piers carrying timber ' \
                       'beams and closely spaced rafters with shaped ends, for shade on a terrace or by the pool.',
          params: {
            origin: { type: :point, default: [0, 0, 0], desc: 'min corner of the column grid at ground, mm' },
            length: { type: :number, default: 4800, min: 1500 },
            width: { type: :number, default: 3000, min: 1500 },
            height: { type: :number, default: 2700, min: 2100, desc: 'column height (underside of beams)' },
            posts: { type: :enum, values: %w[tuscan square], default: 'tuscan' },
            bays: { type: :integer, default: 2, min: 1 },
            rafter_spacing: { type: :number, default: 450, min: 200 },
            material: { type: :string, default: 'stone_limestone' },
            timber: { type: :string, default: 'oak' },
            rotation: { type: :number, default: 0 }
          }) do |p, ctx|
    l = p[:length]
    w = p[:width]
    h = p[:height]
    m = h / Classical.order('tuscan')[:col].to_f
    xs = (0..p[:bays]).map { |i| l * i / p[:bays].to_f }
    pdef = if p[:posts] == 'tuscan'
             ClassicKit.definition(ctx.model, format('MZ Column tuscan D%d %s', (2 * m).round, p[:material])) do |de|
               ClassicKit.build_column(ctx, de, 'tuscan', m, pedestal: false, fluted: false, entasis: true, material: p[:material])
             end
           else
             ClassicKit.definition(ctx.model, format('MZ Pier %d %s', h.round, p[:material])) do |de|
               ClassicKit.box_part(de, -150, -150, 0, 300, 300, h, name: 'Pier', material: p[:material])
             end
           end
    rafters = 0
    g = Geo.group(ctx.entities, name: format('Pergola %dx%d', l.round, w.round), tag: :landscape) do |e|
      [0, w].each { |y| xs.each { |x| e.add_instance(pdef, ClassicKit.tr(x, y, 0)) } }
      ov = 300
      [0, w].each do |y|
        ClassicKit.sub(e, 'Beam', p[:timber]) do |s|
          sec = [[-0, 0], [l + 2 * ov, 0], [l + 2 * ov, 160], [l + 2 * ov - 120, 260], [l + 2 * ov - 120, 300],
                 [120, 300], [120, 260], [0, 160]]
          Geo.xz_extrude(s, sec.map { |x, z| [x - ov, z + h] }, 100, y - 50)
        end
      end
      n = (l + 2 * ov) / p[:rafter_spacing]
      n.floor.times do |i|
        x = -ov + p[:rafter_spacing] * (i + 0.5)
        ClassicKit.sub(e, 'Rafter', p[:timber]) do |s|
          sec = [[-ov, 0], [w + ov, 0], [w + ov, 120], [w + ov - 60, 200], [-ov + 60, 200], [-ov, 120]]
          Geo.yz_extrude(s, sec.map { |y, z| [y, z + h + 300] }, 60, x - 30)
        end
        rafters += 1
      end
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.note(format('Tuscan columns D%d mm (height 14 M, Vignola); %d rafters at %d mm.', (2 * m).round, rafters, p[:rafter_spacing].round)) if p[:posts] == 'tuscan'
    ctx.note('Run rafters east-west (beams north-south) so they block the high summer sun and admit low winter sun (rule of thumb).')
    ctx.track(g)
    { rafters: rafters, column_diameter: (2 * m).round }
  end

  builder('parking_bays',
          category: 'site',
          description: 'Car parking bays from parking_dimensions: asphalt or paver slab with 100 mm white stripes, ' \
                       'wheel stops, for 90/60/45 deg or parallel parking, one or two rows.',
          params: {
            origin: { type: :point, default: [0, 0, 0], desc: 'min corner of the bay row at the kerb line, mm' },
            cars: { type: :integer, default: 3, min: 1 },
            angle: { type: :integer, default: 90, min: 0, max: 90 },
            stall_width: { type: :number, default: 2500, min: 2000 },
            stall_length: { type: :number, default: 5000, min: 4000 },
            include_aisle: { type: :boolean, default: false },
            material: { type: :string, default: 'asphalt' },
            rotation: { type: :number, default: 0 }
          }) do |p, ctx|
    c = ctx.calc('parking_dimensions', angle: p[:angle], stall_width: p[:stall_width], stall_length: p[:stall_length],
                                       cars: p[:cars])[:result]
    ang = c[:angle_used]
    cl = c[:curb_length_per_car]
    dep = c[:stall_depth]
    run = c[:row_length]
    total_d = dep + (p[:include_aisle] ? c[:aisle_width] : 0)
    g = Geo.group(ctx.entities, name: format('Parking %d cars @%d deg', p[:cars], ang), tag: :site) do |e|
      ClassicKit.sub(e, 'Parking slab', p[:material]) { |s| Geo.raw_box(s, 0, 0, -100, run, total_d, 100) }
      ClassicKit.sub(e, 'Bay stripes', ClassicKit::STRIPE_WHITE) do |s|
        a = ang * Math::PI / 180
        (p[:cars] + 1).times do |i|
          x0 = i * cl
          if ang.zero?
            Geo.raw_box(s, x0 - 50, dep - 100, 0, 100, 100, 2) if i <= p[:cars]
          else
            sl = p[:stall_length]
            x1 = x0 + sl * Math.cos(a)
            y1 = sl * Math.sin(a)
            ln = [[x0 - 50, 0], [x0 + 50, 0], [x1 + 50, y1], [x1 - 50, y1]]
            ln = [[x0 - 50, 0], [x0 + 50, 0], [x0 + 50, dep], [x0 - 50, dep]] if ang == 90
            Geo.extrude_up(s, ln, 2, 0)
          end
        end
        Geo.raw_box(s, 0, 0, 0, run, 100, 2) if ang.zero?
      end
      if ang == 90
        ClassicKit.sub(e, 'Wheel stops', 'concrete') do |s|
          p[:cars].times { |i| Geo.raw_box(s, i * cl + cl / 2.0 - 900, 600, 0, 1800, 150, 100) }
        end
      end
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.note(format('%d bays at %d deg: stall depth %d, kerb length/car %d, aisle %d mm (row %d mm).', p[:cars], ang, dep,
                    cl, c[:aisle_width], run))
    ctx.track(g)
    { calculation: c }
  end
end
