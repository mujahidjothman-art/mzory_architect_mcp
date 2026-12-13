# frozen_string_literal: true

module MzoryArchitect
  # Facade & exterior elements. Elements fixed to a wall face use the wall's
  # local axes: origin ON the exterior face, +X along the facade, the element
  # projects toward -Y (outside), +Z up. Use the same rotation as the wall and
  # the `exterior_face` points returned by the wall builders.
  module FacadeGeo
    PROFILES = {
      # u = projection from the wall face, v = up (mm)
      'string_course' => [[0, 0], [28, 0], [28, 8], [36, 8], [36, 0], [60, 0], [60, 140], [0, 170]],
      'band' => [[0, 0], [40, 0], [40, 200], [0, 200]],
      'plinth' => [[0, 0], [40, 0], [40, 250], [28, 262], [20, 280], [0, 280]],
      'cornice' => nil # built by classical_cornice
    }.freeze

    module_function

    # Classical crown cornice ~300 projection x 360 high: fillet, bed-mould zone
    # (dentils), corona with drip, cyma recta, fillet, weathered top.
    def classical_cornice(scale = 1.0)
      pts = [[0, 0], [40, 0], [40, 30], [45, 30]]
      pts += Geo.arc(45, 60, 30, -90, 0, 6).drop(1)  # ovolo
      pts += [[75, 100], [230, 100], [230, 108], [244, 108], [244, 100], [260, 100], [260, 200]]
      # cyma recta: concave then convex from (260,200) to (300,290)
      pts += Geo.arc(260, 245, 20, -90, 0, 5).drop(1).map { |u, v| [u, v] }
      pts += Geo.arc(300, 265, 20, 180, 90, 5).drop(1).map { |u, v| [u, v] }
      pts += [[300, 300], [310, 300], [310, 330], [0, 360]]
      clean = []
      pts.each { |q| clean << q unless clean.any? && Geo.dist2(clean.last, q) < 0.5 }
      clean.map { |u, v| [u * scale, v * scale] }
    end

    def sweep_path(points, z, closed)
      pts = points.map { |q| [Float(q[0]), Float(q[1]), z] }
      return pts unless closed

      m = [(pts[0][0] + pts[1][0]) / 2.0, (pts[0][1] + pts[1][1]) / 2.0, z]
      [m] + pts[1..-1] + [pts[0], m]
    end

    # Boxes along an axis-aligned run in balcony local coords.
    # s along the run, t across (+t = left of travel), z up.
    def run_box(ents, a, b, s, t, z, ls, lt, lz, mat, name)
      dx = b[0] - a[0]
      dy = b[1] - a[1]
      len = Math.hypot(dx, dy)
      ux = dx / len
      uy = dy / len
      cx = a[0] + ux * s - uy * t
      cy = a[1] + uy * s + ux * t
      # extents in x/y for an axis-aligned run
      if ux.abs > 0.5
        x0 = ux.positive? ? cx : cx - ls
        y0 = ux.positive? ? cy : cy - lt
        EnvelopeGeo.box(ents, x0, y0, z, ls, lt, lz, material: mat, name: name)
      else
        x0 = uy.positive? ? cx - lt : cx
        y0 = uy.positive? ? cy : cy - ls
        EnvelopeGeo.box(ents, x0, y0, z, lt, ls, lz, material: mat, name: name)
      end
    end

    def run_point(a, b, s)
      len = Geo.dist2(a, b)
      [a[0] + (b[0] - a[0]) * s / len, a[1] + (b[1] - a[1]) * s / len]
    end

    BALUSTER = [[0, 0], [70, 0], [70, 40], [55, 55], [45, 80], [40, 110], [62, 230], [80, 330], [72, 420],
                [45, 500], [35, 560], [55, 590], [70, 610], [70, 650], [0, 650]].freeze
  end

  builder('window_surround',
          category: 'facade',
          description: 'Classical stone surround (architrave) around a facade opening: projecting band with a ' \
                       'mitred inner bead, optional keystone, crossette ears, quoined jambs, cornice hood or ' \
                       'pediment, and a projecting sill on corbels.',
          params: {
            origin: { type: :point, default: [0, 0, 900], desc: 'bottom-left of the OPENING on the exterior wall face, mm' },
            rotation: { type: :number, default: 0, desc: 'same as the wall (exterior = local -Y)' },
            width: { type: :number, default: 1200, min: 300, desc: 'opening width, mm' },
            height: { type: :number, default: 1500, min: 300, desc: 'opening height, mm' },
            band: { type: :number, default: 150, min: 60, desc: 'surround face width, mm (1/6-1/8 of opening width)' },
            projection: { type: :number, default: 40, min: 10, desc: 'from the wall face, mm' },
            style: { type: :enum, values: %w[plain eared quoined], default: 'plain' },
            keystone: { type: :boolean, default: true },
            head: { type: :enum, values: %w[none cornice pediment], default: 'cornice' },
            sill: { type: :boolean, default: false, desc: 'projecting stone sill + corbels (build the window with sill_material none)' },
            material: { type: :string, default: 'stone_limestone' },
            name: { type: :string, default: 'WS1' }
          }) do |p, ctx|
    w = p[:width]
    h = p[:height]
    b = p[:band]
    pr = p[:projection]
    mat = p[:material]
    label = "Window surround #{p[:name]} #{w.round}x#{h.round}"
    g = Geo.group(ctx.entities, name: label, tag: :facade) do |e|
      kw = [w * 0.12, 110].max
      key_hole = p[:keystone] ? [[w / 2.0 - kw / 2.0, h, kw, b]] : []
      if p[:style] == 'quoined'
        EnvelopeGeo.region_part(e, -b, w + b, h, h + b, key_hole, pr, -pr, name: 'Head band', material: mat)
        z = 0.0
        i = 0
        while z < h - 20
          bh = [250.0, h - z].min
          ext = i.even? ? 100.0 : 0.0
          EnvelopeGeo.box(e, -b - ext, -pr, z, b + ext, pr, bh - 6, material: mat, name: "Quoin L#{i + 1}")
          EnvelopeGeo.box(e, w, -pr, z, b + ext, pr, bh - 6, material: mat, name: "Quoin R#{i + 1}")
          z += 250.0
          i += 1
        end
      else
        EnvelopeGeo.region_part(e, -b, w + b, 0, h + b, [[0, -1, w, h + 1]] + key_hole, pr, -pr,
                                name: 'Surround band', material: mat)
        bead = [[0, 0], [-6, 0], [-12, -8], [-12, -32], [-6, -40], [0, -40]]
        Geo.group(e, name: 'Inner bead', material: mat) do |s|
          Geo.sweep(s, bead, [[0, -pr, 0], [0, -pr, h], [w, -pr, h], [w, -pr, 0]])
        end
      end
      if p[:style] == 'eared'
        [[-b - 60, 'L'], [w + b, 'R']].each do |x, s|
          EnvelopeGeo.box(e, x, -pr, h + b - 200, 60, pr, 200, material: mat, name: "Crossette ear #{s}")
        end
      end
      if p[:keystone]
        kt = kw * 1.35
        poly = [[w / 2.0 - kw / 2.0, h - 30], [w / 2.0 + kw / 2.0, h - 30], [w / 2.0 + kt / 2.0, h + b + 40],
                [w / 2.0 - kt / 2.0, h + b + 40]]
        EnvelopeGeo.xz_poly_part(e, poly, pr + 15, -(pr + 15), name: 'Keystone', material: mat)
      end
      top = h + b + (p[:keystone] ? 40 : 0)
      ext = p[:style] == 'eared' ? b + 60 : b
      case p[:head]
      when 'cornice'
        prof = FacadeGeo.classical_cornice(0.45)
        Geo.group(e, name: 'Cornice hood', material: mat) do |s|
          Geo.sweep(s, prof, [[-ext - 60, 0, top], [w + ext + 60, 0, top]])
        end
      when 'pediment'
        span = w + 2 * ext + 120
        rise = span * 0.22
        tri = [[-ext - 60, top], [w + ext + 60, top], [w / 2.0, top + rise]]
        EnvelopeGeo.xz_poly_part(e, tri, pr + 50, -(pr + 50), name: 'Pediment', material: mat)
      end
      if p[:sill]
        EnvelopeGeo.box(e, -b - 30, -pr - 40, -70, w + 2 * b + 60, pr + 40, 70, material: mat, name: 'Projecting sill')
        [-b / 2.0 - 50, w + b / 2.0 - 50].each_with_index do |x, i|
          EnvelopeGeo.box(e, x, -pr - 10, -230, 100, pr + 10, 160, material: mat, name: "Corbel #{i + 1}")
        end
      end
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.note("#{label}: band #{b.round} mm (#{(w / b).round(1)}:1 opening/band), projection #{pr.round} mm, #{p[:style]}" \
             "#{p[:keystone] ? ' with keystone' : ''}, head #{p[:head]}.")
    ctx.warn("#{label}: band narrower than 1/10 of the opening looks thin (rule of thumb 1/6-1/8)") if b < w / 10.0
    ctx.track(g)
  end

  builder('stone_cladding',
          category: 'facade',
          description: 'Natural stone cladding (Duhok/Mosul limestone, travertine) on a wall face with real 6 mm ' \
                       'joints over a mortar bed: running bond, stack bond or ashlar coursing, panels cut around ' \
                       'openings; full panels are components.',
          params: {
            origin: { type: :point, default: [0, 0, 0], desc: 'bottom-left ON the wall exterior face, mm' },
            rotation: { type: :number, default: 0 },
            length: { type: :number, default: 5000, min: 100 },
            height: { type: :number, default: 3000, min: 100 },
            holes: { type: :array, default: [], desc: 'openings to leave clear: [[x, z, w, h], ...] mm from origin' },
            pattern: { type: :enum, values: %w[running stack ashlar], default: 'running' },
            panel_length: { type: :number, default: 600, min: 100, desc: 'incl. joint, mm' },
            course_height: { type: :number, default: 300, min: 50, desc: 'incl. joint, mm' },
            joint: { type: :number, default: 6, min: 1 },
            thickness: { type: :number, default: 30, min: 10, desc: 'stone thickness, mm (20-40 adhered, 30-50 anchored)' },
            bed: { type: :number, default: 20, min: 0, desc: 'mortar bed, mm' },
            material: { type: :string, default: 'stone_limestone' },
            bed_material: { type: :string, default: 'plaster_cement' },
            name: { type: :string, default: 'SC1' }
          }) do |p, ctx|
    holes = p[:holes].map { |q| q.map(&:to_f) }
    l = p[:length]
    h = p[:height]
    stats = nil
    label = "Stone cladding #{p[:name]} #{l.round}x#{h.round}"
    g = Geo.group(ctx.entities, name: label, tag: :facade) do |e|
      if p[:bed].positive?
        EnvelopeGeo.region_part(e, 0, l, 0, h, holes, p[:bed], -p[:bed], name: 'Mortar bed', material: p[:bed_material])
      end
      sg = e.add_group
      stats = EnvelopeGeo.stone_panels(sg.entities, 0, l, 0, h, holes, p[:thickness], -p[:bed] - p[:thickness],
                                       p[:panel_length], p[:course_height], p[:joint], p[:pattern], p[:material])
      Geo.style(sg, name: 'Stone panels')
    end
    Geo.place(g, p[:origin], p[:rotation])
    area = EnvelopeMath.region_area(0, l, 0, h, holes) / 1e6
    ctx.note("#{label}: #{area.round(2)} m2 net, #{stats[:panels]} panels (#{stats[:cut_panels]} cut), " \
             "#{p[:pattern]} bond #{(p[:panel_length] - p[:joint]).round}x#{(p[:course_height] - p[:joint]).round} mm, " \
             "#{p[:thickness].round} mm thick.")
    ctx.note('Above ~3 m height or on stone > 30 mm use stainless anchors/dowels as well as mortar (typical practice).')
    ctx.track(g)
    { panels: stats[:panels], cut_panels: stats[:cut_panels], net_area_m2: area.round(2) }
  end

  builder('cornice_band',
          category: 'facade',
          description: 'Moulding swept along a facade path with Follow Me: classical crown cornice (with optional ' \
                       'dentils), string course with weathered top and drip groove, flat band, or plinth/base course. ' \
                       'Walk the exterior face counter-clockwise so the profile projects outward.',
          params: {
            path: { type: :array, required: true, example: [[0, 0], [10_000, 0], [10_000, 8000], [0, 8000]],
                    desc: 'exterior face line [[x,y],...] mm, counter-clockwise' },
            closed: { type: :boolean, default: true },
            z: { type: :number, default: 6300, desc: 'bottom of the profile, mm' },
            profile: { type: :enum, values: %w[cornice string_course band plinth], default: 'cornice' },
            scale: { type: :number, default: 1.0, min: 0.3, max: 3, desc: 'cornice scale (1 = 310 x 360 mm)' },
            dentils: { type: :boolean, default: true, desc: 'cornice only' },
            material: { type: :string, default: 'stone_limestone' },
            name: { type: :string, default: 'Cornice' }
          }) do |p, ctx|
    raise ArgumentError, 'cornice_band.path needs at least 2 points' if p[:path].size < 2

    prof = p[:profile] == 'cornice' ? FacadeGeo.classical_cornice(p[:scale]) : FacadeGeo::PROFILES[p[:profile]]
    path = FacadeGeo.sweep_path(p[:path], p[:z], p[:closed])
    proj = prof.map(&:first).max
    ht = prof.map(&:last).max
    label = "#{p[:name]} #{p[:profile]} #{proj.round}x#{ht.round}"
    count = 0
    g = Geo.group(ctx.entities, name: label, tag: :facade) do |e|
      Geo.group(e, name: 'Moulding', material: p[:material]) { |s| Geo.sweep(s, prof, path) }
      if p[:profile] == 'cornice' && p[:dentils]
        sc = p[:scale]
        dw = 55 * sc
        dp = 60 * sc
        dh = 58 * sc
        pitch = 110 * sc
        defn = EnvelopeGeo.definition(Sketchup.active_model, "Dentil #{dw.round}x#{dp.round}x#{dh.round}") do |de|
          Geo.raw_box(de, 0, 0, 0, dw, dp, dh)
        end
        pts = p[:path].map { |q| [Float(q[0]), Float(q[1])] }
        segs = pts.each_cons(2).to_a
        segs << [pts.last, pts.first] if p[:closed]
        dg = e.add_group
        segs.each do |a, b|
          len = Geo.dist2(a, b)
          ux = (b[0] - a[0]) / len
          uy = (b[1] - a[1]) / len
          n = ((len - 2 * dp - dw) / pitch).floor
          next if n < 1

          s0 = (len - n * pitch + pitch - dw) / 2.0
          n.times do |i|
            s = s0 + i * pitch
            # dentil local: x along the run, y outward (right of travel), z DOWN from its top
            # (right-handed axes); it sits on the bed-mould face at u = 75 under the corona soffit.
            o = [a[0] + ux * s + uy * 75 * sc, a[1] + uy * s - ux * 75 * sc, p[:z] + 98 * sc]
            t = Geom::Transformation.axes(Geo.pt(*o), Geom::Vector3d.new(ux, uy, 0), Geom::Vector3d.new(uy, -ux, 0),
                                          Geom::Vector3d.new(0, 0, -1))
            inst = dg.entities.add_instance(defn, t)
            Geo.style(inst, material: p[:material])
            count += 1
          end
        end
        raise ArgumentError, 'too many dentils (> 3000): raise scale or shorten the path' if count > 3000

        Geo.style(dg, name: "Dentils (#{count})")
      end
    end
    ctx.note("#{label}: profile projects #{proj.round} mm, #{ht.round} mm high at z=#{p[:z].round}" \
             "#{count.positive? ? ", #{count} dentils" : ''}. Top is weathered (sloped) to shed rain.")
    ctx.track(g)
  end

  builder('balcony',
          category: 'facade',
          description: 'Cantilever balcony on a facade: RC slab with drip groove, tiled floor with marble nosing, and ' \
                       'a guard: frameless laminated glass in a base shoe with handrail cap, metal balusters ' \
                       '(<100 mm gaps), or classical stone balustrade with turned balusters and pedestals.',
          params: {
            origin: { type: :point, default: [0, 0, 3300], desc: 'left end ON the wall exterior face at balcony floor level, mm' },
            rotation: { type: :number, default: 0 },
            length: { type: :number, default: 3000, min: 600 },
            depth: { type: :number, default: 1400, min: 400, desc: 'projection from the wall, mm' },
            slab_thickness: { type: :number, default: 150, min: 100 },
            finish_thickness: { type: :number, default: 30, min: 0 },
            finish_material: { type: :string, default: 'porcelain_600' },
            railing: { type: :enum, values: %w[glass metal classical none], default: 'glass' },
            sides: { type: :enum, values: %w[three front], default: 'three' },
            rail_height: { type: :number, default: 1100, min: 600, desc: 'top of guard above finished floor, mm' },
            railing_material: { type: :string, default: nil },
            name: { type: :string, default: 'B1' }
          }) do |p, ctx|
    l = p[:length]
    d = p[:depth]
    st = p[:slab_thickness]
    ft = p[:finish_thickness]
    rh = p[:rail_height]
    label = "Balcony #{p[:name]} #{l.round}x#{d.round}"
    inset = p[:railing] == 'classical' ? 150.0 : 60.0
    yr = -d + inset
    runs = if p[:sides] == 'three'
             [[[inset, 0], [inset, yr]], [[inset, yr], [l - inset, yr]], [[l - inset, yr], [l - inset, 0]]]
           else
             [[[0, yr], [l, yr]]]
           end
    g = Geo.group(ctx.entities, name: label, tag: :facade) do |e|
      zt = -ft
      zb = -ft - st
      prof = [[0, zb], [-d + 45, zb], [-d + 45, zb + 10], [-d + 30, zb + 10], [-d + 30, zb], [-d, zb], [-d, zt], [0, zt]]
      OpeningGeo.sub(e, "Slab #{st.round} mm", 'concrete') { |s| Geo.yz_extrude(s, prof, l, 0) }
      if ft.positive?
        EnvelopeGeo.box(e, 0, -d + 80, -ft, l, d - 80, ft, material: p[:finish_material], name: 'Floor finish')
        EnvelopeGeo.box(e, -20, -d - 20, -ft, l + 40, 100, ft, material: 'marble_beige', name: 'Marble edge nosing')
      end
      rmat = p[:railing_material]
      case p[:railing]
      when 'glass'
        rmat ||= 'stainless'
        OpeningGeo.sub(e, 'Glass balustrade') do |s|
          runs.each do |a, b|
            len = Geo.dist2(a, b)
            FacadeGeo.run_box(s, a, b, 0, -40, 0, len, 80, 110, 'aluminium_dark', 'Base shoe')
            n = (len / 1200.0).ceil
            pw = (len - (n - 1) * 20) / n
            n.times do |i|
              FacadeGeo.run_box(s, a, b, i * (pw + 20), -11, 110, pw, 22, rh - 110 - 40, 'glass_clear',
                                'Laminated glass 10+10')
            end
            FacadeGeo.run_box(s, a, b, 0, -25, rh - 40, len, 50, 40, rmat, 'Handrail cap')
          end
        end
      when 'metal'
        rmat ||= 'steel_black'
        OpeningGeo.sub(e, 'Metal balustrade', rmat) do |s|
          bal_h = rh - 50 - 100
          defn = EnvelopeGeo.definition(Sketchup.active_model, "Baluster 16x16x#{bal_h.round}") do |de|
            Geo.raw_box(de, 0, 0, 0, 16, 16, bal_h)
          end
          runs.each do |a, b|
            len = Geo.dist2(a, b)
            FacadeGeo.run_box(s, a, b, 0, -25, rh - 50, len, 50, 50, nil, 'Handrail 50x50')
            FacadeGeo.run_box(s, a, b, 0, -20, 80, len, 40, 20, nil, 'Bottom rail')
            posts = [(len / 1500.0).ceil, 1].max
            (0..posts).each { |i| FacadeGeo.run_box(s, a, b, [i * len / posts - 25, 0].max.clamp(0, len - 50), -25, 0, 50, 50, rh - 50, nil, 'Post') }
            n = ((len - 50) / 110.0).floor
            n.times do |i|
              q = FacadeGeo.run_point(a, b, 25 + 55 + i * 110)
              EnvelopeGeo.instance(s, defn, q[0] - 8, q[1] - 8, 100)
            end
          end
        end
      when 'classical'
        rmat ||= 'stone_limestone'
        OpeningGeo.sub(e, 'Stone balustrade', rmat) do |s|
          bal_h = rh - 150 - 120
          sc = bal_h / 650.0
          defn = EnvelopeGeo.definition(Sketchup.active_model, "Stone baluster #{bal_h.round}") do |de|
            Geo.revolve(de, FacadeGeo::BALUSTER.map { |r, z| [r * [sc, 1.2].min, z * sc] }, 0, 0, segments: 16)
          end
          runs.each do |a, b|
            len = Geo.dist2(a, b)
            FacadeGeo.run_box(s, a, b, 0, -110, 0, len, 220, 150, nil, 'Plinth')
            FacadeGeo.run_box(s, a, b, 0, -125, rh - 120, len, 250, 120, nil, 'Handrail')
            [0, len - 300].each { |sp| FacadeGeo.run_box(s, a, b, sp, -150, 150, 300, 300, rh - 270, nil, 'Pedestal') }
            usable = len - 600
            n = (usable / 280.0).floor
            n.times do |i|
              q = FacadeGeo.run_point(a, b, 300 + (usable - (n - 1) * 280) / 2.0 + i * 280)
              EnvelopeGeo.instance(s, defn, q[0], q[1], 150)
            end
          end
        end
      end
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.note("#{label}: slab #{st.round} mm with drip groove 30 mm from the edge; guard #{rh.round} mm " \
             '(IRC 2021 R312.1.2 >= 914 mm; IBC 2021 §1015.3 >= 1067 mm; 1100 typical). Cantilever and ' \
             'back-span reinforcement by the structural engineer.')
    if rh < 1070
      ctx.warn("#{label}: guard #{rh.round} mm is below the 1067 mm (42 in) IBC 2021 §1015.3 reference")
    end
    if p[:railing] == 'classical'
      ctx.warn("#{label}: turned stone balusters at 280 mm centres leave gaps > 100 mm at the necks; check the " \
               '100 mm (4 in) sphere rule (IRC 2021 R312.1.3) or add a glass/mesh infill for children.')
    end
    ctx.track(g)
  end

  builder('canopy',
          category: 'facade',
          description: 'Entrance canopy fixed to a wall face: RC cantilever slab with drip, laminated glass on ' \
                       'stainless tie rods and a wall channel, or a steel-framed metal canopy with fascia.',
          params: {
            origin: { type: :point, default: [0, 0, 2600], desc: 'left end ON the wall face at canopy UNDERSIDE level, mm' },
            rotation: { type: :number, default: 0 },
            length: { type: :number, default: 2400, min: 300 },
            depth: { type: :number, default: 1200, min: 200 },
            type: { type: :enum, values: %w[slab glass metal], default: 'glass' },
            thickness: { type: :number, default: 0, min: 0, desc: '0 = 150 slab / 21.5 glass / 120 metal' },
            material: { type: :string, default: nil },
            name: { type: :string, default: 'C1' }
          }) do |p, ctx|
    l = p[:length]
    d = p[:depth]
    label = "Canopy #{p[:name]} #{l.round}x#{d.round}"
    g = Geo.group(ctx.entities, name: label, tag: :facade) do |e|
      case p[:type]
      when 'slab'
        t = p[:thickness].positive? ? p[:thickness] : 150.0
        prof = [[0, 0], [-d + 45, 0], [-d + 45, 10], [-d + 30, 10], [-d + 30, 0], [-d, 0], [-d, t - 20], [0, t]]
        OpeningGeo.sub(e, 'Canopy slab', p[:material] || 'concrete_fair_face') { |s| Geo.yz_extrude(s, prof, l, 0) }
      when 'glass'
        t = p[:thickness].positive? ? p[:thickness] : 21.5
        mat = p[:material] || 'stainless'
        EnvelopeGeo.box(e, 0, -d, 0, l, d - 20, t, material: 'glass_clear', name: 'Laminated glass 10+10 (+1.5 PVB)')
        EnvelopeGeo.box(e, 0, -60, -40, l, 60, 40, material: mat, name: 'Wall channel')
        OpeningGeo.sub(e, 'Tie rods and fittings', mat) do |s|
          xs = l > 2000 ? [150, l / 2.0, l - 150] : [150, l - 150]
          xs.each do |x|
            Geo.rod(s, [x, -10, 650], [x, -d + 100, t + 30], 9)
            Geo.rod(s, [x, -d + 100, t], [x, -d + 100, t + 40], 25)
            Geo.rod(s, [x, 0, 650], [x, -40, 650], 30)
          end
        end
      else
        t = p[:thickness].positive? ? p[:thickness] : 120.0
        mat = p[:material] || 'aluminium_dark'
        OpeningGeo.sub(e, 'Steel frame', 'steel_black') do |s|
          EnvelopeGeo.box(s, 0, -d, 0, 50, d, t - 30, name: 'Side L')
          EnvelopeGeo.box(s, l - 50, -d, 0, 50, d, t - 30, name: 'Side R')
          EnvelopeGeo.box(s, 50, -d, 0, l - 100, 50, t - 30, name: 'Front')
          EnvelopeGeo.box(s, 50, -50, 0, l - 100, 50, t - 30, name: 'Back')
        end
        EnvelopeGeo.box(e, -10, -d - 10, t - 30, l + 20, d + 10, 30, material: mat, name: 'Composite panel roof')
        EnvelopeGeo.box(e, -10, -d - 20, -30, l + 20, 10, t + 30, material: mat, name: 'Fascia')
      end
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.note("#{label}: #{p[:type]} canopy at #{p[:origin][2].round} mm underside (>= 2400 typical over a door). " \
             'Fixings and glass make-up by the facade/structural engineer; fall 1-2% away from the wall.')
    ctx.track(g)
  end

  builder('pergola',
          category: 'facade',
          description: 'Timber or steel pergola: posts with base plates, two main beams, rafters at 400-600 c/c ' \
                       'with overhangs, optional top slats and polycarbonate/glass roof; free-standing or attached ' \
                       'to a wall with a ledger.',
          params: {
            origin: { type: :point, default: [0, 0, 0], desc: 'outer corner (min x,y) at ground, mm' },
            rotation: { type: :number, default: 0 },
            length: { type: :number, default: 4000, min: 1000, desc: 'along X (beams), mm' },
            width: { type: :number, default: 3000, min: 1000, desc: 'along Y (rafters), mm' },
            height: { type: :number, default: 2700, min: 2100, desc: 'clear height to underside of beams, mm' },
            material: { type: :string, default: 'oak', desc: 'oak / walnut (timber) or steel_black / aluminium_dark' },
            post_size: { type: :number, default: 150, min: 60 },
            rafter_spacing: { type: :number, default: 450, min: 150 },
            attached: { type: :boolean, default: false, desc: 'back (max Y) edge fixed to a wall with a ledger' },
            slats: { type: :boolean, default: true },
            roof: { type: :enum, values: %w[none polycarbonate glass], default: 'none' },
            name: { type: :string, default: 'PG1' }
          }) do |p, ctx|
    l = p[:length]
    w = p[:width]
    h = p[:height]
    ps = p[:post_size]
    mat = p[:material]
    steel = mat.to_s.start_with?('steel', 'alumin')
    bh = steel ? 200.0 : 250.0
    bw = steel ? 100.0 : 75.0
    rw = steel ? 60.0 : 50.0
    rhh = steel ? 120.0 : 200.0
    ov = 300.0
    label = "Pergola #{p[:name]} #{l.round}x#{w.round}"
    nr = 0
    g = Geo.group(ctx.entities, name: label, tag: :facade) do |e|
      bays = [(l / 3500.0).ceil, 1].max
      xs = (0..bays).map { |i| i * (l - ps) / bays }
      ys = p[:attached] ? [0.0] : [0.0, w - ps]
      OpeningGeo.sub(e, 'Posts', mat) do |s|
        xs.each { |x| ys.each { |y| EnvelopeGeo.box(s, x, y, 0, ps, ps, h, name: 'Post') } }
      end
      OpeningGeo.sub(e, 'Base plates', 'steel_black') do |s|
        xs.each { |x| ys.each { |y| EnvelopeGeo.box(s, x - 50, y - 50, -10, ps + 100, ps + 100, 10, name: 'Plate') } }
      end
      OpeningGeo.sub(e, 'Beams', mat) do |s|
        ys.each { |y| EnvelopeGeo.box(s, -ov, y + ps / 2.0 - bw / 2.0, h, l + 2 * ov, bw, bh, name: 'Beam') }
        EnvelopeGeo.box(s, 0, w - 50, h + bh - rhh, l, 50, rhh, name: 'Wall ledger') if p[:attached]
      end
      ry0 = -ov
      ry1 = p[:attached] ? w - 50 : w + ov
      defn = EnvelopeGeo.definition(Sketchup.active_model, "Rafter #{rw.round}x#{rhh.round}x#{(ry1 - ry0).round} #{mat}") do |de|
        Geo.raw_box(de, 0, 0, 0, rw, ry1 - ry0, rhh)
      end
      rg = e.add_group
      nr = ((l + 2 * ov - rw) / p[:rafter_spacing]).floor + 1
      step = (l + 2 * ov - rw) / (nr - 1)
      nr.times { |i| EnvelopeGeo.instance(rg.entities, defn, -ov + i * step, ry0, h + bh, material: mat) }
      Geo.style(rg, name: "Rafters (#{nr})")
      ztop = h + bh + rhh
      if p[:slats] && p[:roof] == 'none'
        sdef = EnvelopeGeo.definition(Sketchup.active_model, "Slat 40x40x#{(l + 2 * ov).round} #{mat}") do |de|
          Geo.raw_box(de, 0, 0, 0, l + 2 * ov, 40, 40)
        end
        sg = e.add_group
        ns = ((ry1 - ry0 - 40) / 150.0).floor + 1
        ns.times { |i| EnvelopeGeo.instance(sg.entities, sdef, -ov, ry0 + i * 150, ztop, material: mat) }
        Geo.style(sg, name: "Top slats (#{ns})")
      end
      if p[:roof] != 'none'
        EnvelopeGeo.box(e, -ov, ry0, ztop, l + 2 * ov, ry1 - ry0, p[:roof] == 'glass' ? 12 : 16,
                        material: p[:roof] == 'glass' ? 'glass_clear' : 'glass_frosted', name: "#{p[:roof]} roof")
      end
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.note("#{label}: #{nr} rafters at ~#{p[:rafter_spacing].round} mm, clear height #{h.round} mm. Rafter/beam " \
             'sizes are typical for timber spans up to ~3.5 m; confirm with the structural engineer.')
    ctx.track(g)
  end
end
