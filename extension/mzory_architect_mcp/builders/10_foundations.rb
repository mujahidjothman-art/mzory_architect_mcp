# frozen_string_literal: true

module MzoryArchitect
  # Helpers shared by the structural builders (10_foundations .. 13_roofs).
  # Plain-array vector maths (mm) is used on purpose: in the SketchUp API
  # Vector3d#* is the cross product, not a scalar multiply.
  module StructKit
    module_function

    # ---------------- vector maths on [x, y, z] arrays (mm) -----------------
    def vsub(a, b)
      [a[0] - b[0], a[1] - b[1], (a[2] || 0) - (b[2] || 0)]
    end

    def vadd(a, b)
      [a[0] + b[0], a[1] + b[1], (a[2] || 0) + (b[2] || 0)]
    end

    def vmul(a, s)
      [a[0] * s, a[1] * s, (a[2] || 0) * s]
    end

    def vdot(a, b)
      a[0] * b[0] + a[1] * b[1] + (a[2] || 0) * (b[2] || 0)
    end

    def vcross(a, b)
      [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]]
    end

    def vlen(a)
      Math.sqrt(vdot(a, a))
    end

    def vnorm(a)
      l = vlen(a)
      raise ArgumentError, 'zero-length vector' if l < 1e-9

      vmul(a, 1.0 / l)
    end

    def v3(a)
      Geom::Vector3d.new(a[0].to_f, a[1].to_f, (a[2] || 0).to_f)
    end

    # ---------------- 2D polygons -------------------------------------------
    def signed_area(poly)
      s = 0.0
      poly.each_with_index do |p, i|
        q = poly[(i + 1) % poly.size]
        s += p[0] * q[1] - q[0] * p[1]
      end
      s / 2.0
    end

    def ccw(poly)
      pl = poly.map { |p| [p[0].to_f, p[1].to_f] }
      signed_area(pl).negative? ? pl.reverse : pl
    end

    def centroid(poly)
      [poly.sum { |p| p[0] } / poly.size.to_f, poly.sum { |p| p[1] } / poly.size.to_f]
    end

    def left_normal(a, b)
      dx = b[0] - a[0]
      dy = b[1] - a[1]
      l = Math.hypot(dx, dy)
      raise ArgumentError, 'path has two identical consecutive points' if l < 1e-6

      [-dy / l, dx / l]
    end

    def miter(v, na, nb, d)
      m = [na[0] + nb[0], na[1] + nb[1]]
      k = 1.0 + na[0] * nb[0] + na[1] * nb[1]
      k = 0.2 if k < 0.2 # very sharp corners: limit the miter
      [v[0] + m[0] * d / k, v[1] + m[1] * d / k]
    end

    # Offsets an open polyline to its LEFT by d (negative = right), mitred joints.
    def offset_open(path, d)
      n = path.size
      norms = (0...n - 1).map { |i| left_normal(path[i], path[i + 1]) }
      (0...n).map do |i|
        if i.zero?
          [path[0][0] + norms[0][0] * d, path[0][1] + norms[0][1] * d]
        elsif i == n - 1
          [path[i][0] + norms[i - 1][0] * d, path[i][1] + norms[i - 1][1] * d]
        else
          miter(path[i], norms[i - 1], norms[i], d)
        end
      end
    end

    # Offsets a closed polygon to its LEFT by d (for a CCW polygon: inward).
    def offset_closed(poly, d)
      n = poly.size
      norms = (0...n).map { |i| left_normal(poly[i], poly[(i + 1) % n]) }
      (0...n).map { |i| miter(poly[i], norms[i - 1], norms[i], d) }
    end

    def inset(poly, d)
      offset_closed(ccw(poly), d)
    end

    # Segments [[a, b], ...] where the line coord2 = c crosses the polygon loops
    # (even-odd rule, so holes are skipped). axis 0: line along X at y = c.
    def scan(loops, c, axis = 0)
      u = axis.zero? ? 0 : 1
      v = 1 - u
      xs = []
      loops.each do |lp|
        lp.each_with_index do |p, i|
          q = lp[(i + 1) % lp.size]
          next if (p[v] > c) == (q[v] > c)

          t = (c - p[v]) / (q[v] - p[v])
          xs << p[u] + t * (q[u] - p[u])
        end
      end
      xs.sort.each_slice(2).select { |s| s.size == 2 && s[1] - s[0] > 1 }
    end

    def bbox2(poly)
      xs = poly.map { |p| p[0] }
      ys = poly.map { |p| p[1] }
      [xs.min, ys.min, xs.max, ys.max]
    end

    # ---------------- solids ------------------------------------------------
    # Face from mm points, oriented along dir (array).
    def face(ents, pts, dir)
      f = ents.add_face(pts.map { |p| Geo.pt(p[0], p[1], p[2] || 0) })
      Geo.orient(f, v3(dir)) if f
      f
    end

    # Plan polygon with holes extruded up by h from z (holes = [[pts], ...]).
    def prism_with_holes(ents, outer, holes, h, z = 0)
      f = ents.add_face(outer.map { |p| Geo.pt(p[0], p[1], z) })
      holes.each do |hl|
        inner = ents.add_face(hl.map { |p| Geo.pt(p[0], p[1], z) })
        inner.erase! if inner && inner.valid?
      end
      f = ents.grep(Sketchup::Face).max_by(&:area) unless f && f.valid?
      Geo.orient(f, Geo::Z_AXIS)
      f.pushpull(Geo.mm(h))
      Geo.clean_stray_edges(ents)
      f
    end

    # Closed solid between two surfaces over a plan region. facets: plan
    # polygons tiling the region, each planar under zb/zt (lambdas (x,y)->z).
    # perimeter: the region outline incl. every facet vertex on the boundary.
    def layer_solid(ents, facets, perimeter, zb, zt)
      facets.each do |fc|
        face(ents, fc.map { |x, y| [x, y, zb.call(x, y)] }, [0, 0, -1])
        face(ents, fc.map { |x, y| [x, y, zt.call(x, y)] }, [0, 0, 1])
      end
      per = ccw(perimeter)
      per.each_with_index do |a, i|
        b = per[(i + 1) % per.size]
        out = [b[1] - a[1], -(b[0] - a[0]), 0]
        face(ents, [[a[0], a[1], zb.call(*a)], [b[0], b[1], zb.call(*b)],
                    [b[0], b[1], zt.call(*b)], [a[0], a[1], zt.call(*a)]], out)
      end
      ents
    end

    # Frustum (truncated pyramid) between two axis-aligned rectangles
    # [x0, y0, x1, y1] at zb and zt. Used for sloped footings.
    def frustum(ents, rb, zb, rt, zt)
      b = [[rb[0], rb[1]], [rb[2], rb[1]], [rb[2], rb[3]], [rb[0], rb[3]]]
      t = [[rt[0], rt[1]], [rt[2], rt[1]], [rt[2], rt[3]], [rt[0], rt[3]]]
      c = [(rb[0] + rb[2]) / 2.0, (rb[1] + rb[3]) / 2.0, (zb + zt) / 2.0]
      face(ents, b.map { |x, y| [x, y, zb] }, [0, 0, -1])
      face(ents, t.map { |x, y| [x, y, zt] }, [0, 0, 1])
      4.times do |i|
        q = [b[i] + [zb], b[(i + 1) % 4] + [zb], t[(i + 1) % 4] + [zt], t[i] + [zt]]
        mid = [q.sum { |p| p[0] } / 4.0, q.sum { |p| p[1] } / 4.0, (zb + zt) / 2.0]
        face(ents, q, vsub(mid, c))
      end
      ents
    end

    # Box sub-group from min corner + size, with material and name.
    def part(ents, x, y, z, w, d, h, mat, name)
      Geo.part(ents, x, y, z, w, d, h, material: mat, name: name)
    end

    # Prism sub-group from a plan polygon.
    def slab_part(ents, poly, z, h, mat, name, holes = [])
      g = ents.add_group
      if holes.empty?
        Geo.extrude_up(g.entities, poly, h, z)
      else
        prism_with_holes(g.entities, poly, holes, h, z)
      end
      Geo.style(g, name: name, material: mat)
    end

    # ---------------- component definitions (rebar, ties, balusters) -------
    def model
      Sketchup.active_model
    end

    # Reuses a definition by name, or creates it and yields its entities.
    def defn(name)
      d = model.definitions[name]
      return d if d && (!d.respond_to?(:valid?) || d.valid?) && d.entities.count.positive?

      d = model.definitions.add(name)
      yield d.entities
      d
    end

    # Rod sub-group inside ents (separate solid).
    def rod_part(ents, a, b, r, mat = 'rebar_steel', segs = 8)
      g = ents.add_group
      Geo.rod(g.entities, a, b, r, segments: segs)
      Geo.style(g, material: mat)
    end

    # Straight bar along local +X (0..len), radius d/2; optional 90° hooks of
    # length hook in local +Z at the start and/or end.
    def bar_def(dia, len, hook: 0, ends: :both)
      len = len.round
      hook = hook.round
      name = "Rebar T#{dia.round} L#{len}#{hook.positive? ? " H#{hook}#{ends == :both ? '' : '-1'}" : ''}"
      defn(name) do |e|
        r = dia / 2.0
        rod_part(e, [0, 0, 0], [len, 0, 0], r)
        if hook.positive?
          rod_part(e, [r * 0, 0, -r], [0, 0, hook], r)
          rod_part(e, [len, 0, -r], [len, 0, hook], r) if ends == :both
        end
      end
    end

    # Transformation whose local X runs a->b, local Z is `hint` made
    # perpendicular to X (default world up). Points in mm.
    def frame(a, b, hint = nil)
      d = vnorm(vsub(b, a))
      hint ||= [0, 0, 1]
      up = vsub(hint, vmul(d, vdot(hint, d)))
      if vlen(up) < 1e-6
        alt = d[2].abs > 0.9 ? [1, 0, 0] : [0, 0, 1]
        up = vsub(alt, vmul(d, vdot(alt, d)))
      end
      up = vnorm(up)
      y = vcross(up, d)
      Geom::Transformation.axes(Geo.pt(*a), v3(d), v3(y), v3(up))
    end

    def place_def(ents, definition, a, b, hint = nil, mat = nil)
      inst = ents.add_instance(definition, frame(a, b, hint))
      Geo.style(inst, material: mat) if mat
      inst
    end

    # Places a (hooked) bar from a to b; hooks point along hint.
    def bar(ents, a, b, dia, hook: 0, ends: :both, hint: nil)
      len = vlen(vsub(b, a))
      return nil if len < 1

      place_def(ents, bar_def(dia, len, hook: hook, ends: ends), a, b, hint)
    end

    # Rectangular tie/stirrup in local YZ (centred), w along Y, h along Z.
    def tie_def(w, h, dia)
      w = w.round
      h = h.round
      defn("Tie T#{dia.round} #{w}x#{h}") do |e|
        r = dia / 2.0
        y0 = -w / 2.0
        y1 = w / 2.0
        z0 = -h / 2.0
        z1 = h / 2.0
        rod_part(e, [0, y0 - r, z0], [0, y1 + r, z0], r)
        rod_part(e, [0, y1, z0 - r], [0, y1, z1 + r], r)
        rod_part(e, [0, y1 + r, z1], [0, y0 - r, z1], r)
        rod_part(e, [0, y0, z1 + r], [0, y0, z0 - r], r)
        # 135° hook legs (seismic hooks) at one corner
        rod_part(e, [0, y0, z1], [0, y0 + 6 * dia, z1 - 6 * dia], r)
        rod_part(e, [0, y0, z1], [0, y0 + 6 * dia * 0.7, z1 - 6 * dia * 1.2], r)
      end
    end

    # Circular hoop of diameter dm in local YZ.
    def hoop_def(dm, dia, segs = 12)
      dm = dm.round
      defn("Hoop T#{dia.round} D#{dm}") do |e|
        r = dia / 2.0
        pts = (0..segs).map do |i|
          a = 2 * Math::PI * i / segs
          [0, dm / 2.0 * Math.cos(a), dm / 2.0 * Math.sin(a)]
        end
        pts.each_cons(2) { |p, q| rod_part(e, p, q, r) }
      end
    end

    # Bar positions around a rectangular column core (centre 0,0):
    # n bars (even, >= 4) on the perimeter of an inner w x d rectangle.
    def perimeter_bars(w, d, n)
      n = [n.to_i, 4].max
      n += 1 if n.odd?
      extra = n - 4
      # share extra bars between the two directions by side length
      ex = ((extra / 2) * w / (w + d)).round
      ey = extra / 2 - ex
      pts = []
      xs = Geo.distribute(w, ex + 2).map { |v| v - w / 2.0 }
      ys = Geo.distribute(d, ey + 2).map { |v| v - d / 2.0 }
      xs.each { |x| pts << [x, -d / 2.0] << [x, d / 2.0] }
      ys[1..-2].each { |y| pts << [-w / 2.0, y] << [w / 2.0, y] }
      pts
    end

    # RC beam between two plan points (tie beams, ground beams, floor beams).
    # p keys: start end top_z width depth trim_start trim_end blinding cover top_bars
    # bottom_bars bar_dia stirrup_dia stirrup_spacing show_rebar mark (+ material).
    def linear_member(p, ctx, label, tag)
      sk = self
      a = p[:start]
      b = p[:end]
      len = Geo.dist2(a, b)
      raise ArgumentError, "#{label}: start and end are the same point" if len < 10

      w = p[:width]
      h = p[:depth]
      x0 = p[:trim_start]
      x1 = len - p[:trim_end]
      raise ArgumentError, "#{label}: trims are longer than the beam" if x1 - x0 < 50

      c = p[:cover]
      kg = 0.0
      name = "#{label} #{p[:mark]} #{w.round}x#{h.round}"
      g = Geo.group(ctx.entities, name: name, tag: tag) do |e|
        if p[:blinding].to_f.positive?
          sk.part(e, x0, -w / 2 - 50, -h - p[:blinding], x1 - x0, w + 100, p[:blinding], 'concrete_lean', 'Blinding')
        end
        sk.part(e, x0, -w / 2, -h, x1 - x0, w, h, p[:material] || 'concrete', name)
        if p[:show_rebar]
          rg = e.add_group
          rg.name = 'Reinforcement'
          re = rg.entities
          d = p[:bar_dia]
          sd = p[:stirrup_dia]
          ext = [p[:trim_start], p[:trim_end]].min.positive? ? 40 * d : 0 # anchorage into the neck
          bx0 = x0 - [ext, p[:trim_start]].min + c
          bx1 = x1 + [ext, p[:trim_end]].min - c
          inner = w - 2 * (c + sd) - d
          [[p[:bottom_bars], -h + c + sd + d / 2.0], [p[:top_bars], -c - sd - d / 2.0]].each do |n, z|
            Geo.distribute(inner, n).each do |y|
              yy = y - inner / 2.0
              sk.bar(re, [bx0, yy, z], [bx1, yy, z], d)
              kg += sk.kg(d, bx1 - bx0)
            end
          end
          sw = w - 2 * c - sd
          shh = h - 2 * c - sd
          tdef = sk.tie_def(sw, shh, sd)
          n = ((x1 - x0 - 100) / p[:stirrup_spacing]).floor + 1
          Geo.distribute(x1 - x0 - 100, n).each do |s|
            x = x0 + 50 + s
            sk.place_def(re, tdef, [x, 0, -h / 2.0], [x + 10, 0, -h / 2.0])
            kg += sk.kg(sd, 2 * (sw + shh) + 20 * sd)
          end
        end
      end
      Geo.place(g, [a[0], a[1], p[:top_z]], Geo.angle2(a, b))
      ctx.track(g)
      ctx.note("#{name}: top #{p[:top_z].round} mm, #{p[:top_bars]}+#{p[:bottom_bars]} T#{p[:bar_dia].round}, " \
               "stirrups T#{p[:stirrup_dia].round}@#{p[:stirrup_spacing].round}.")
      { mark: p[:mark], length: (x1 - x0).round, concrete_m3: ((x1 - x0) * w * h / 1e9).round(3),
        rebar_kg: kg.round(1), id: g.persistent_id }
    end

    # Weight helper (kg) from diameter and total length (mm).
    def kg(dia, total_len)
      StructCalc.bar_kg_m(dia) * total_len / 1000.0
    end

    # Edges-only polyline (outline/excavation) in mm.
    def outline(ents, pts, closed: true)
      pp = pts.map { |p| Geo.pt(p[0], p[1], p[2] || 0) }
      pp << pp.first if closed
      ents.add_edges(pp)
    end
  end

  # ===========================================================================
  # Isolated (pad) footing
  # ===========================================================================
  builder('isolated_footing',
          category: 'foundations',
          description: 'RC isolated pad footing exactly as built on site: lean-concrete blinding with ' \
                       'projection, plain / stepped / sloped footing, neck (pedestal) up to the tie-beam ' \
                       'level, bottom mesh both ways with 90° hooks, L-shaped column starter bars and ties, ' \
                       '75 mm cover (ACI 318-19 Table 20.5.1.3.1), optional excavation outline. If ' \
                       'service_load_kn > 0 the size comes from the footing_size calculator.',
          params: {
            origin: { type: :point, default: [0, 0, -1500], desc: 'column centre (x, y) and UNDERSIDE of footing z (founding level), mm' },
            length: { type: :number, default: 1800, min: 500, desc: 'X size, mm' },
            width: { type: :number, default: 0, min: 0, desc: 'Y size, mm (0 = same as length)' },
            depth: { type: :number, default: 500, min: 250, desc: 'footing thickness, mm' },
            style: { type: :enum, values: %w[plain stepped sloped], default: 'plain' },
            service_load_kn: { type: :number, default: 0, min: 0, desc: '> 0: size from footing_size calculator' },
            bearing_kpa: { type: :number, default: 150, min: 25, desc: 'allowable bearing for auto sizing' },
            column: { type: :array, default: [400, 400], desc: '[cx, cy] column size, mm' },
            neck_offset: { type: :number, default: 50, min: 0, desc: 'neck bigger than column on each side, mm' },
            neck_top_z: { type: :number, default: -300, desc: 'top of neck (usually top of tie beams), mm' },
            blinding: { type: :number, default: 100, min: 0, desc: 'lean concrete thickness, mm (0 = none)' },
            blinding_projection: { type: :number, default: 100, min: 0, desc: 'mm each side' },
            cover: { type: :number, default: 75, min: 40 },
            bar_dia: { type: :number, default: 14, min: 8, max: 32, desc: 'mesh bar, mm' },
            bar_spacing: { type: :number, default: 150, min: 75, max: 300, desc: 'mm' },
            starter_bars: { type: :integer, default: 8, min: 0, max: 24, desc: 'column starter bars (0 = none)' },
            starter_dia: { type: :number, default: 16, min: 10, max: 32 },
            show_rebar: { type: :boolean, default: true },
            excavation: { type: :boolean, default: false, desc: 'draw excavation outline (edges)' },
            working_space: { type: :number, default: 500, min: 0, desc: 'excavation working space, mm' },
            ground_z: { type: :number, default: -150, desc: 'natural ground level for the excavation outline, mm' },
            rotation: { type: :number, default: 0 },
            mark: { type: :string, default: 'F1' }
          }) do |p, ctx|
    sk = StructKit
    l = p[:length]
    b = p[:width].positive? ? p[:width] : l
    h = p[:depth]
    dia = p[:bar_dia]
    sp = p[:bar_spacing]
    calc = nil
    if p[:service_load_kn].positive?
      calc = ctx.calc('footing_size', service_load_kn: p[:service_load_kn], allowable_bearing_kpa: p[:bearing_kpa],
                                      column: p[:column], cover: p[:cover])
      r = calc[:result]
      l = r[:length]
      b = r[:width]
      h = r[:depth]
      dia = r[:bar_dia]
      sp = r[:bar_spacing]
    end
    cx, cy = p[:column].map(&:to_f)
    cy ||= cx
    nx = cx + 2 * p[:neck_offset]
    ny = cy + 2 * p[:neck_offset]
    oz = p[:origin][2]
    neck_h = p[:neck_top_z] - (oz + h)
    c = p[:cover]
    kg = 0.0
    name = "Footing #{p[:mark]} #{l.round}x#{b.round}x#{h.round}"
    g = Geo.group(ctx.entities, name: name, tag: :foundation) do |e|
      # blinding
      if p[:blinding].positive?
        pr = p[:blinding_projection]
        sk.part(e, -l / 2 - pr, -b / 2 - pr, -p[:blinding], l + 2 * pr, b + 2 * pr, p[:blinding], 'concrete_lean',
                'Blinding (lean concrete)')
      end
      # footing body
      case p[:style]
      when 'stepped'
        h1 = (h * 0.55).round
        off = [[(l - nx) / 4.0, (b - ny) / 4.0].min, 300].min
        sk.part(e, -l / 2, -b / 2, 0, l, b, h1, 'concrete', 'Footing lower step')
        sk.part(e, -l / 2 + off, -b / 2 + off, h1, l - 2 * off, b - 2 * off, h - h1, 'concrete', 'Footing upper step')
      when 'sloped'
        he = [[(h / 3.0).round, 250].max, h - 100].min
        sk.part(e, -l / 2, -b / 2, 0, l, b, he, 'concrete', 'Footing base')
        sg = e.add_group
        pad = 75
        sk.frustum(sg.entities, [-l / 2, -b / 2, l / 2, b / 2], he,
                   [-nx / 2 - pad, -ny / 2 - pad, nx / 2 + pad, ny / 2 + pad], h)
        Geo.style(sg, name: 'Footing sloped top', material: 'concrete')
      else
        sk.part(e, -l / 2, -b / 2, 0, l, b, h, 'concrete', 'Footing')
      end
      # neck / pedestal
      if neck_h > 1
        sk.part(e, -nx / 2, -ny / 2, h, nx, ny, neck_h, 'concrete', "Neck #{nx.round}x#{ny.round}")
      end
      if p[:show_rebar]
        rg = e.add_group
        rg.name = 'Reinforcement'
        re = rg.entities
        hook = [12 * dia, h - 2 * c].min
        z1 = c + dia / 2.0
        z2 = c + 1.5 * dia
        Geo.distribute(b - 2 * c, ((b - 2 * c) / sp).floor + 1).each do |y|
          yy = y - b / 2 + c
          sk.bar(re, [-l / 2 + c, yy, z1], [l / 2 - c, yy, z1], dia, hook: hook)
          kg += sk.kg(dia, l - 2 * c + 2 * hook)
        end
        Geo.distribute(l - 2 * c, ((l - 2 * c) / sp).floor + 1).each do |x|
          xx = x - l / 2 + c
          sk.bar(re, [xx, -b / 2 + c, z2], [xx, b / 2 - c, z2], dia, hook: hook)
          kg += sk.kg(dia, b - 2 * c + 2 * hook)
        end
        if p[:starter_bars].positive?
          sd = p[:starter_dia]
          ccov = 40 + 10 + sd / 2.0
          zb = c + 2 * dia + sd / 2.0
          zt = (neck_h > 1 ? h + neck_h : h) + 50 * sd
          foot = [12 * sd, 250].max
          sk.perimeter_bars(cx - 2 * ccov, cy - 2 * ccov, p[:starter_bars]).each do |x, y|
            out = [x, y, 0]
            out = [1, 0, 0] if sk.vlen(out) < 1
            sk.place_def(re, sk.bar_def(sd, zt - zb, hook: foot, ends: :start), [x, y, zb], [x, y, zt], out)
            kg += sk.kg(sd, zt - zb + foot)
          end
          # ties: 2 in the footing + at 150 mm in the neck
          tw = cx - 2 * (40 + 5)
          td = cy - 2 * (40 + 5)
          tdef = sk.tie_def(td, tw, 10)
          levels = [h - c - 50, h - c - 250]
          levels += (1..(neck_h / 150.0).floor).map { |i| h + i * 150 - 75 } if neck_h > 150
          levels.select { |z| z > zb + 50 }.each do |z|
            sk.place_def(re, tdef, [0, 0, z], [0, 0, z + 10])
            kg += sk.kg(10, 2 * (tw + td) + 150)
          end
        end
      end
      if p[:excavation]
        xg = e.add_group
        xg.name = 'Excavation outline'
        ws = p[:working_space] + (p[:blinding].positive? ? p[:blinding_projection] : 0)
        zb = -p[:blinding]
        dz = p[:ground_z] - oz - zb
        bat = dz.positive? ? dz * 0.5 : 0 # 1H:2V batter (typical for stiff soil; trench support per site)
        x0 = -l / 2 - ws
        y0 = -b / 2 - ws
        bot = [[x0, y0, zb], [-x0, y0, zb], [-x0, -y0, zb], [x0, -y0, zb]]
        top = bot.map { |x, y, _| [x + (x <=> 0) * bat, y + (y <=> 0) * bat, zb + dz] }
        sk.outline(xg.entities, bot)
        if dz.positive?
          sk.outline(xg.entities, top)
          4.times { |i| sk.outline(xg.entities, [bot[i], top[i]], closed: false) }
        end
      end
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.track(g)
    vol = l * b * h / 1e9
    ctx.note("#{name}: founding level #{oz.round} mm, neck #{nx.round}x#{ny.round} to #{p[:neck_top_z].round} mm, " \
             "mesh T#{dia.round}@#{sp.round} both ways, cover #{c.round} mm (ACI 318-19 Table 20.5.1.3.1).")
    ctx.warn('Neck top is below the footing top: no neck drawn.') unless neck_h > 1
    ctx.warn("Cover #{c} mm < 75 mm for concrete cast against earth (ACI 318-19 Table 20.5.1.3.1).") if c < 75
    if calc
      ctx.note("Auto-sized for #{p[:service_load_kn]} kN at #{p[:bearing_kpa]} kPa (preliminary).")
      calc[:checks].reject { |k| k[:ok] }.each { |k| ctx.warn("#{k[:rule]}: #{k[:value]} vs #{k[:limit]} (#{k[:source]})") }
    end
    ctx.warn('Allowable bearing and founding level must come from the soil report; structural engineer governs.')
    { mark: p[:mark], size: [l, b, h], concrete_m3: vol.round(3),
      blinding_m3: p[:blinding].positive? ? ((l + 2 * p[:blinding_projection]) * (b + 2 * p[:blinding_projection]) * p[:blinding] / 1e9).round(3) : 0,
      rebar_kg: kg.round(1), id: g.persistent_id }
  end

  # ===========================================================================
  # Strip footing along a polyline
  # ===========================================================================
  builder('strip_footing',
          category: 'foundations',
          description: 'Continuous RC strip (wall) footing along a polyline under walls: blinding, footing ' \
                       'with mitred corners, optional stem wall (concrete or block) up to plinth level, ' \
                       'transverse main bars with hooks and longitudinal distribution bars, 75 mm cover.',
          params: {
            path: { type: :array, required: true, example: [[0, 0], [6000, 0], [6000, 4000]],
                    desc: 'wall centreline [[x,y], ...] mm' },
            closed: { type: :boolean, default: false, desc: 'join last point to first' },
            width: { type: :number, default: 800, min: 300 },
            depth: { type: :number, default: 350, min: 200 },
            bottom_z: { type: :number, default: -1200, desc: 'underside of footing (founding level), mm' },
            blinding: { type: :number, default: 100, min: 0 },
            blinding_projection: { type: :number, default: 100, min: 0 },
            stem: { type: :enum, values: %w[none concrete block], default: 'concrete', desc: 'foundation wall on the footing' },
            stem_width: { type: :number, default: 250, min: 100 },
            stem_top_z: { type: :number, default: -100, desc: 'top of stem wall (under DPC / plinth beam), mm' },
            cover: { type: :number, default: 75, min: 40 },
            bar_dia: { type: :number, default: 12, min: 8 },
            bar_spacing: { type: :number, default: 200, min: 75 },
            long_bars: { type: :integer, default: 4, min: 2, max: 12 },
            long_dia: { type: :number, default: 12, min: 8 },
            show_rebar: { type: :boolean, default: true },
            mark: { type: :string, default: 'SF1' }
          }) do |p, ctx|
    sk = StructKit
    path = p[:path].map { |q| [q[0].to_f, q[1].to_f] }
    raise ArgumentError, 'strip_footing: path needs at least 2 points' if path.size < 2
    raise ArgumentError, 'strip_footing: a closed path needs at least 3 points' if p[:closed] && path.size < 3

    path = sk.ccw(path) if p[:closed]
    w = p[:width]
    z0 = p[:bottom_z]
    h = p[:depth]
    c = p[:cover]
    band = lambda do |half|
      if p[:closed]
        a = sk.offset_closed(path, half)
        bb = sk.offset_closed(path, -half)
        [bb, [a]] # outer (right of CCW), hole
      else
        [sk.offset_open(path, half) + sk.offset_open(path, -half).reverse, []]
      end
    end
    kg = 0.0
    length = 0.0
    segs = p[:closed] ? path.each_with_index.map { |q, i| [q, path[(i + 1) % path.size]] } : path.each_cons(2).to_a
    segs.each { |a, b| length += Geo.dist2(a, b) }
    name = "Strip footing #{p[:mark]} #{w.round}x#{h.round} L=#{(length / 1000).round(2)}m"
    g = Geo.group(ctx.entities, name: name, tag: :foundation) do |e|
      if p[:blinding].positive?
        o, holes = band.call(w / 2 + p[:blinding_projection])
        sk.slab_part(e, o, z0 - p[:blinding], p[:blinding], 'concrete_lean', 'Blinding (lean concrete)', holes)
      end
      o, holes = band.call(w / 2)
      sk.slab_part(e, o, z0, h, 'concrete', 'Strip footing', holes)
      if p[:stem] != 'none' && p[:stem_top_z] > z0 + h + 1
        o, holes = band.call(p[:stem_width] / 2)
        sk.slab_part(e, o, z0 + h, p[:stem_top_z] - z0 - h, p[:stem] == 'block' ? 'block_concrete' : 'concrete',
                     "Stem wall (#{p[:stem]})", holes)
      end
      if p[:show_rebar]
        rg = e.add_group
        rg.name = 'Reinforcement'
        re = rg.entities
        d = p[:bar_dia]
        hook = [12 * d, h - 2 * c].min
        zt = z0 + c + d / 2.0
        segs.each do |a, b|
          len = Geo.dist2(a, b)
          dir = [(b[0] - a[0]) / len, (b[1] - a[1]) / len]
          nrm = [-dir[1], dir[0]]
          n = ((len - 2 * c) / p[:bar_spacing]).floor + 1
          Geo.distribute(len - 2 * c, n).each do |s|
            m = [a[0] + dir[0] * (s + c), a[1] + dir[1] * (s + c)]
            pa = [m[0] - nrm[0] * (w / 2 - c), m[1] - nrm[1] * (w / 2 - c), zt]
            pb = [m[0] + nrm[0] * (w / 2 - c), m[1] + nrm[1] * (w / 2 - c), zt]
            sk.bar(re, pa, pb, d, hook: hook)
            kg += sk.kg(d, w - 2 * c + 2 * hook)
          end
        end
        ld = p[:long_dia]
        zl = zt + d / 2.0 + ld / 2.0
        Geo.distribute(w - 2 * c - d, p[:long_bars]).each do |s|
          off = s - (w - 2 * c - d) / 2.0
          line = p[:closed] ? sk.offset_closed(path, off) : sk.offset_open(path, off)
          pairs = p[:closed] ? line.each_with_index.map { |q, i| [q, line[(i + 1) % line.size]] } : line.each_cons(2).to_a
          pairs.each do |a, b|
            if p[:closed]
              sk.bar(re, [a[0], a[1], zl], [b[0], b[1], zl], ld)
              kg += sk.kg(ld, Geo.dist2(a, b))
            else
              ln = Geo.dist2(a, b)
              u = [(b[0] - a[0]) / ln, (b[1] - a[1]) / ln]
              a2 = a == line.first ? [a[0] + u[0] * c, a[1] + u[1] * c] : a
              b2 = b == line.last ? [b[0] - u[0] * c, b[1] - u[1] * c] : b
              sk.bar(re, [a2[0], a2[1], zl], [b2[0], b2[1], zl], ld)
              kg += sk.kg(ld, Geo.dist2(a2, b2))
            end
          end
        end
      end
    end
    ctx.track(g)
    ctx.note("#{name}: underside #{z0.round} mm, transverse T#{p[:bar_dia].round}@#{p[:bar_spacing].round}, " \
             "#{p[:long_bars]} T#{p[:long_dia].round} longitudinal, cover #{c.round} mm.")
    ctx.warn('Width from wall load / allowable bearing: confirm with the soil report and the structural engineer.')
    { mark: p[:mark], length_m: (length / 1000).round(2), concrete_m3: (length * w * h / 1e9).round(3),
      rebar_kg: kg.round(1), id: g.persistent_id }
  end

  # ===========================================================================
  # Raft (mat) foundation
  # ===========================================================================
  builder('raft_foundation',
          category: 'foundations',
          description: 'RC raft (mat) over a rectangle or any polygon: blinding, polyethylene DPM, optional ' \
                       'XPS insulation, raft slab with perimeter edge thickening (downstand), top and ' \
                       'bottom meshes clipped to the outline, 75 mm bottom cover.',
          params: {
            points: { type: :array, default: [], desc: 'plan polygon [[x,y],...] mm; empty = rectangle from origin/length/width' },
            origin: { type: :point, default: [0, 0, 0], desc: 'rectangle min corner (x, y), mm' },
            length: { type: :number, default: 12_000, min: 1000 },
            width: { type: :number, default: 10_000, min: 1000 },
            thickness: { type: :number, default: 500, min: 200 },
            top_z: { type: :number, default: -150, desc: 'top of raft, mm' },
            edge_thickening: { type: :boolean, default: true },
            edge_width: { type: :number, default: 600, min: 200 },
            edge_depth: { type: :number, default: 300, min: 50, desc: 'extra depth below the raft soffit, mm' },
            blinding: { type: :number, default: 100, min: 0 },
            blinding_projection: { type: :number, default: 150, min: 0 },
            dpm: { type: :boolean, default: true, desc: 'polyethylene damp-proof membrane (drawn 2 mm)' },
            insulation: { type: :number, default: 0, min: 0, desc: 'XPS under the raft, mm (0 = none)' },
            cover: { type: :number, default: 75, min: 40 },
            bar_dia: { type: :number, default: 16, min: 10 },
            bar_spacing: { type: :number, default: 200, min: 100 },
            show_rebar: { type: :boolean, default: true },
            mark: { type: :string, default: 'RF1' }
          }) do |p, ctx|
    sk = StructKit
    poly = if p[:points].is_a?(Array) && p[:points].size >= 3
             sk.ccw(p[:points])
           else
             o = p[:origin]
             Geo.rect(o[0], o[1], p[:length], p[:width])
           end
    t = p[:thickness]
    z0 = p[:top_z] - t
    edge = p[:edge_thickening] ? p[:edge_depth] : 0
    inner = sk.inset(poly, p[:edge_width])
    kg = 0.0
    area = sk.signed_area(poly).abs
    g = Geo.group(ctx.entities, name: "Raft #{p[:mark]} t=#{t.round}", tag: :foundation) do |e|
      # layers under the main raft and under the edge downstand
      stack = lambda do |region_outer, holes, ztop, label|
        z = ztop
        if p[:insulation].positive?
          z -= p[:insulation]
          sk.slab_part(e, region_outer, z, p[:insulation], 'insulation_xps', "XPS insulation #{label}", holes)
        end
        if p[:dpm]
          z -= 2
          sk.slab_part(e, region_outer, z, 2, 'polyethylene_sheet', "DPM polyethylene #{label}", holes)
        end
        if p[:blinding].positive?
          z -= p[:blinding]
          sk.slab_part(e, region_outer, z, p[:blinding], 'concrete_lean', "Blinding #{label}", holes)
        end
      end
      if edge.positive?
        stack.call(inner, [], z0, '(raft)')
        bp = sk.offset_closed(poly, -p[:blinding_projection])
        stack.call(bp, [inner], z0 - edge, '(edge)')
        sk.slab_part(e, poly, z0 - edge, edge, 'concrete', 'Raft edge thickening', [inner])
      else
        stack.call(sk.offset_closed(poly, -p[:blinding_projection]), [], z0, '(raft)')
      end
      sk.slab_part(e, poly, z0, t, 'concrete', "Raft slab #{t.round}")
      if p[:show_rebar]
        rg = e.add_group
        rg.name = 'Reinforcement (top + bottom mesh)'
        re = rg.entities
        d = p[:bar_dia]
        c = p[:cover]
        clip = sk.inset(poly, 50)
        x0, y0, x1, y1 = sk.bbox2(clip)
        layers = [[z0 + c + d / 2.0, 0], [z0 + c + 1.5 * d, 1],
                  [p[:top_z] - 50 - 1.5 * d, 1], [p[:top_z] - 50 - d / 2.0, 0]]
        layers.each do |z, axis|
          lo, hi = axis.zero? ? [y0, y1] : [x0, x1]
          n = ((hi - lo) / p[:bar_spacing]).floor + 1
          Geo.distribute(hi - lo, n, 0).each do |s|
            cc = lo + s
            cc = [[cc, lo + 1].max, hi - 1].min
            sk.scan([clip], cc, axis).each do |u0, u1|
              a = axis.zero? ? [u0, cc, z] : [cc, u0, z]
              b = axis.zero? ? [u1, cc, z] : [cc, u1, z]
              sk.bar(re, a, b, d)
              kg += sk.kg(d, u1 - u0)
            end
          end
        end
      end
    end
    ctx.track(g)
    vol = area * t / 1e9
    vol += (area - sk.signed_area(inner).abs) * edge / 1e9 if edge.positive?
    ctx.note("Raft #{p[:mark]}: #{(area / 1e6).round(1)} m², #{t.round} mm, top #{p[:top_z].round} mm, " \
             "T#{p[:bar_dia].round}@#{p[:bar_spacing].round} top & bottom both ways.")
    ctx.warn('Raft thickness and reinforcement are the structural engineer\'s design (punching under columns, ' \
             'subgrade modulus); these are modelling defaults.')
    { mark: p[:mark], area_m2: (area / 1e6).round(2), concrete_m3: vol.round(2), rebar_kg: kg.round(1),
      id: g.persistent_id }
  end

  # ===========================================================================
  # Tie beam / ground beam
  # ===========================================================================
  tb_params = lambda do |w, h, top, mark|
    {
      start: { type: :point, default: [0, 0, 0], desc: 'first column centre (x, y), mm' },
      end: { type: :point, default: [5000, 0, 0], desc: 'second column centre (x, y), mm' },
      top_z: { type: :number, default: top, desc: 'top of beam, mm' },
      width: { type: :number, default: w, min: 150 },
      depth: { type: :number, default: h, min: 200 },
      trim_start: { type: :number, default: 0, min: 0, desc: 'stop short of start point (half neck size), mm' },
      trim_end: { type: :number, default: 0, min: 0 },
      blinding: { type: :number, default: 100, min: 0 },
      cover: { type: :number, default: 50, min: 25, desc: 'mm (formed, exposed to earth: ACI 318-19 Table 20.5.1.3.1)' },
      top_bars: { type: :integer, default: 3, min: 2, max: 8 },
      bottom_bars: { type: :integer, default: 3, min: 2, max: 8 },
      bar_dia: { type: :number, default: 16, min: 10 },
      stirrup_dia: { type: :number, default: 10, min: 6 },
      stirrup_spacing: { type: :number, default: 200, min: 50 },
      show_rebar: { type: :boolean, default: true },
      mark: { type: :string, default: mark }
    }
  end

  builder('tie_beam',
          category: 'foundations',
          description: 'RC tie beam between two column/neck centres at the neck-top level: ties the ' \
                       'footings together against differential movement and seismic spreading; blinding, ' \
                       'top/bottom bars anchored into the necks and closed stirrups with 135° hooks.',
          params: tb_params.call(250, 500, -300, 'TB1')) do |p, ctx|
    StructKit.linear_member(p, ctx, 'Tie beam', :foundation)
  end

  builder('ground_beam',
          category: 'foundations',
          description: 'RC ground (plinth) beam between two points carrying ground-floor walls: same ' \
                       'construction as tie_beam but deeper/wider defaults and top just below the DPC level.',
          params: tb_params.call(300, 600, -100, 'GB1')) do |p, ctx|
    StructKit.linear_member(p, ctx, 'Ground beam', :foundation)
  end

  # ===========================================================================
  # Foundation grid (footings at a column grid + tie beams)
  # ===========================================================================
  builder('foundation_grid',
          category: 'foundations',
          description: 'Convenience: isolated footings at every intersection of a column grid (grid ' \
                       'numbers along X, letters along Y) plus tie beams between neighbouring necks, all ' \
                       'at the same founding level. Footing/tie-beam options pass through.',
          params: {
            origin: { type: :point, default: [0, 0, 0], desc: 'grid A1 position (x, y), mm' },
            x_spacings: { type: :array, default: [4000, 4500], desc: 'bay widths along X, mm' },
            y_spacings: { type: :array, default: [3500, 4000], desc: 'bay widths along Y, mm' },
            bottom_z: { type: :number, default: -1500, desc: 'founding level (underside of footings), mm' },
            neck_top_z: { type: :number, default: -300 },
            footing: { type: :object, default: {}, desc: 'extra isolated_footing params, e.g. {"length":1600,"depth":450}' },
            corner_footing: { type: :object, default: {}, desc: 'overrides for the 4 corner footings (lighter load)' },
            tie_beams: { type: :boolean, default: true },
            tie_beam: { type: :object, default: {}, desc: 'extra tie_beam params, e.g. {"width":250,"depth":500}' },
            column: { type: :array, default: [400, 400] }
          }) do |p, ctx|
    xs = [0.0] + p[:x_spacings].map(&:to_f)
    ys = [0.0] + p[:y_spacings].map(&:to_f)
    xs = xs.each_with_index.map { |_, i| xs[0..i].sum + p[:origin][0] }
    ys = ys.each_with_index.map { |_, i| ys[0..i].sum + p[:origin][1] }
    letters = ('A'..'Z').to_a
    neck = p[:column].map { |v| v.to_f + 2 * (p[:footing][:neck_offset] || 50).to_f }
    results = []
    ys.each_with_index do |y, j|
      xs.each_with_index do |x, i|
        corner = (i.zero? || i == xs.size - 1) && (j.zero? || j == ys.size - 1)
        fp = { 'origin' => [x, y, p[:bottom_z]], 'neck_top_z' => p[:neck_top_z], 'column' => p[:column],
               'mark' => "F-#{letters[j % 26]}#{i + 1}" }
        p[:footing].each { |k, v| fp[k.to_s] = v }
        p[:corner_footing].each { |k, v| fp[k.to_s] = v } if corner
        results << ctx.build('isolated_footing', fp)
      end
    end
    beams = []
    if p[:tie_beams]
      add = lambda do |a, b, trim, mark|
        tp = { 'start' => a, 'end' => b, 'top_z' => p[:neck_top_z], 'trim_start' => trim, 'trim_end' => trim,
               'mark' => mark }
        p[:tie_beam].each { |k, v| tp[k.to_s] = v }
        beams << ctx.build('tie_beam', tp)
      end
      ys.each_with_index do |y, j|
        xs.each_cons(2).with_index { |(x0, x1), i| add.call([x0, y], [x1, y], neck[0] / 2, "TB-#{letters[j % 26]}#{i + 1}#{i + 2}") }
      end
      xs.each_with_index do |x, i|
        ys.each_cons(2).with_index { |(y0, y1), j| add.call([x, y0], [x, y1], neck[1] / 2, "TB-#{i + 1}#{letters[j % 26]}#{letters[(j + 1) % 26]}") }
      end
    end
    ctx.note("Foundation grid: #{results.size} footings, #{beams.size} tie beams, founding level #{p[:bottom_z].round} mm.")
    { footings: results.map { |r| r[:mark] }, tie_beams: beams.map { |r| r[:mark] },
      concrete_m3: (results.sum { |r| r[:concrete_m3] } + beams.sum { |r| r[:concrete_m3] }).round(2),
      rebar_kg: (results.sum { |r| r[:rebar_kg] } + beams.sum { |r| r[:rebar_kg] }).round(1) }
  end
end
