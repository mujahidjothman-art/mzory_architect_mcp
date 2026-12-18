# frozen_string_literal: true

module MzoryArchitect
  # Shared geometry kit for classical ornament, lighting, services and site builders
  # (files 40-44). Everything in millimetres; SketchUp 2022 API only; no solid tools.
  module ClassicKit
    Z = Geom::Vector3d.new(0, 0, 1)
    X = Geom::Vector3d.new(1, 0, 0)
    Y = Geom::Vector3d.new(0, 1, 0)
    O = Geom::Point3d.new(0, 0, 0)

    # ------------------------------------------------------------------
    # Moulding profile DSL. Builds a 2D chain [[u, v], ...]: v goes up, u goes
    # outward (projection). close(back) returns a simple closed polygon.
    # ------------------------------------------------------------------
    class Prof
      attr_reader :pts

      def initialize(u, v)
        @pts = [[u.to_f, v.to_f]]
      end

      def u
        @pts.last[0]
      end

      def v
        @pts.last[1]
      end

      def to(nu, nv)
        nu = nu.to_f
        nv = nv.to_f
        @pts << [nu, nv] unless (nu - u).abs < 0.05 && (nv - v).abs < 0.05
        self
      end

      def up(h)
        to(u, v + h)
      end

      def out(d)
        to(u + d, v)
      end

      def back(d)
        to(u - d, v)
      end

      # Quarter/half ellipses. a in degrees, centre (cu, cv), radii (ru, rv).
      def arc(cu, cv, ru, rv, a0, a1, n = 6)
        (1..n).each do |i|
          a = (a0 + (a1 - a0) * i.to_f / n) * Math::PI / 180
          to(cu + ru * Math.cos(a), cv + rv * Math.sin(a))
        end
        self
      end

      # Semicircular bulge outward, height h (torus, astragal, bead).
      def torus(h, n = 8)
        arc(u, v + h / 2.0, h / 2.0, h / 2.0, -90, 90, n)
      end

      # Convex quarter round rising and projecting p.
      def ovolo(h, p, n = 6)
        arc(u, v + h, p, h, -90, 0, n)
      end

      # Concave quarter rising and projecting p.
      def cavetto(h, p, n = 6)
        arc(u + p, v, p, h, 180, 90, n)
      end

      # Cyma recta: convex below, concave above (crowning sima).
      def cyma_recta(h, p, n = 4)
        ovolo(h / 2.0, p / 2.0, n)
        cavetto(h / 2.0, p / 2.0, n)
      end

      # Cyma reversa (ogee): concave below, convex above (bed mouldings, caps).
      def cyma_reversa(h, p, n = 4)
        cavetto(h / 2.0, p / 2.0, n)
        ovolo(h / 2.0, p / 2.0, n)
      end

      # Scotia: concave hollow going in by d and back out.
      def scotia(h, d, n = 8)
        arc(u, v + h / 2.0, d, h / 2.0, -90, -270, n)
      end

      def close(back_u)
        first = @pts.first
        last = @pts.last
        poly = @pts.dup
        poly << [back_u.to_f, last[1]] unless (last[0] - back_u).abs < 0.05
        poly << [back_u.to_f, first[1]] unless (first[0] - back_u).abs < 0.05
        ClassicKit.dedupe(poly)
      end
    end

    module_function

    def mm(v)
      Units.mm(v)
    end

    def pt(x, y, z = 0)
      Units.pt(x, y, z)
    end

    def dedupe(poly)
      out = []
      poly.each { |p| out << p unless out.last && (out.last[0] - p[0]).abs < 0.05 && (out.last[1] - p[1]).abs < 0.05 }
      out.pop while out.size > 3 && (out.last[0] - out.first[0]).abs < 0.05 && (out.last[1] - out.first[1]).abs < 0.05
      out
    end

    # Profile from a list of ops with relative heights/projections that are
    # normalised to total height h and projection p. Returns [chain, zones].
    # ops: [:up, hf] [:out, pf] [:back, pf] [:ovolo|:cavetto|:cyma_recta|:cyma_reversa, hf, pf]
    #      [:torus, hf] [:scotia, hf, pf(depth)] [:dentil, hf, pf] [:modillion, hf, pf]
    def profile_ops(ops, h, p, u0: 0.0, v0: 0.0)
      hs = ops.sum { |o| %i[out back].include?(o[0]) ? 0 : o[1].to_f }
      ps = ops.sum do |o|
        case o[0]
        when :out, :back then (o[0] == :out ? 1 : -1) * o[1].to_f
        when :ovolo, :cavetto, :cyma_recta, :cyma_reversa, :dentil, :modillion then o[2].to_f
        else 0
        end
      end
      hs = 1.0 if hs <= 0
      ps = 1.0 if ps <= 0
      kh = h / hs
      kp = p / ps
      pr = Prof.new(u0, v0)
      zones = []
      ops.each do |o|
        case o[0]
        when :up then pr.up(o[1] * kh)
        when :out then pr.out(o[1] * kp)
        when :back then pr.back(o[1] * kp)
        when :torus then pr.torus(o[1] * kh)
        when :scotia then pr.scotia(o[1] * kh, o[2] * kp)
        when :dentil, :modillion
          zones << { kind: o[0], u: pr.u, v0: pr.v, v1: pr.v + o[1] * kh, proj: o[2] * kp }
          pr.up(o[1] * kh)
          pr.out(o[2] * kp)
        else pr.send(o[0], o[1] * kh, o[2] * kp)
        end
      end
      [pr, zones]
    end

    # ------------------------------------------------------------------
    # 2D rings
    # ------------------------------------------------------------------
    def circle_pts(r, n = 32, a0 = 0.0)
      (0...n).map do |i|
        a = (a0 + 360.0 * i / n) * Math::PI / 180
        [r * Math.cos(a), r * Math.sin(a)]
      end
    end

    # Fluted shaft section (counter-clockwise). fillet = fraction of the flute
    # pitch left as a flat fillet (0 = Doric sharp arris); depth = flute depth /
    # flute half-width (1 = semicircular Ionic/Corinthian, ~0.45 Doric).
    def fluted_pts(r, flutes, fillet: 0.25, depth: 1.0, seg: 6)
      pitch = 2 * Math::PI / flutes
      half = (pitch * (1 - fillet)) / 2.0
      rf = r * Math.sin(half)
      dd = rf * depth
      pts = []
      flutes.times do |k|
        th = k * pitch
        ux = Math.cos(th)
        uy = Math.sin(th)
        vx = -uy
        vy = ux
        cx = r * Math.cos(half) * ux
        cy = r * Math.cos(half) * uy
        last = fillet <= 0.001 ? seg - 1 : seg
        (0..last).each do |i|
          phi = Math::PI * i / seg
          pts << [cx - rf * Math.cos(phi) * vx - dd * Math.sin(phi) * ux,
                  cy - rf * Math.cos(phi) * vy - dd * Math.sin(phi) * uy]
        end
      end
      pts
    end

    # Projects every point of a ring onto a circle of radius r (same count).
    def project_ring(ring, r)
      ring.map do |x, y|
        l = Math.hypot(x, y)
        l < 1e-9 ? [r, 0] : [x / l * r, y / l * r]
      end
    end

    # ------------------------------------------------------------------
    # meshes
    # ------------------------------------------------------------------
    # Skins consecutive rings of 3D points (mm arrays, equal counts) with planar
    # quads (or two triangles when not planar). caps: add end faces.
    def loft(ents, rings, closed: true, caps: true)
      pr = rings.map { |r| r.map { |p| pt(*p) } }
      pr.each_cons(2) do |a, b|
        n = a.size
        lim = closed ? n : n - 1
        lim.times do |i|
          j = (i + 1) % n
          quad(ents, a[i], a[j], b[j], b[i])
        end
      end
      if caps && closed
        f0 = add_face_safe(ents, pr.first)
        f1 = add_face_safe(ents, pr.last)
        if f0 && f1
          d = pr.last.first - pr.first.first
          d = Z if d.length < 1e-9
          Geo.orient(f0, d.reverse)
          Geo.orient(f1, d)
        end
      end
      ents
    end

    def quad(ents, a, b, c, d)
      pts = [a, b, c, d]
      uniq = []
      pts.each { |p| uniq << p unless uniq.any? { |q| q.distance(p) < 1e-4 } }
      return if uniq.size < 3
      return add_face_safe(ents, uniq) if uniq.size == 3

      n = (b - a).cross(c - a)
      if n.length < 1e-9
        add_face_safe(ents, [a, c, d])
        return
      end
      n = n.normalize
      if (d - a).dot(n).abs < 1e-4
        add_face_safe(ents, uniq)
      else
        add_face_safe(ents, [a, b, c])
        add_face_safe(ents, [a, c, d])
      end
    end

    def add_face_safe(ents, pts)
      ents.add_face(pts)
    rescue ArgumentError
      nil
    end

    # Softens/smooths edges between faces meeting at less than max_deg.
    def soften(ents, max_deg = 38)
      lim = Math.cos(max_deg * Math::PI / 180)
      ents.grep(Sketchup::Edge).each do |e|
        fs = e.faces
        next unless fs.size == 2
        next unless fs[0].normal.dot(fs[1].normal) > lim

        e.soft = true
        e.smooth = true
      end
    end

    # ------------------------------------------------------------------
    # groups & parts
    # ------------------------------------------------------------------
    def sub(ents, name, material = nil)
      g = ents.add_group
      yield g.entities if block_given?
      Geo.style(g, name: name, material: material)
      g
    end

    # Lathe part: profile [[r, z]] closed against the axis.
    def revolve_part(ents, profile, name:, material: nil, segments: 32, cx: 0, cy: 0)
      sub(ents, name, material) do |e|
        Geo.revolve(e, profile, cx, cy, segments: segments)
        soften(e)
      end
    end

    def box_part(ents, x, y, z, w, d, h, name:, material: nil)
      Geo.part(ents, x, y, z, w, d, h, material: material, name: name)
    end

    # Follow-Me with an explicit starting frame: the profile [[u, v]] is drawn at
    # path[0] in the plane spanned by u_vec and v_vec (world vectors, must be
    # perpendicular to the first segment).
    def sweep_frame(ents, profile, path, u_vec, v_vec, closed: false)
      p0 = pt(*path[0])
      uv = Geom::Vector3d.new(u_vec).normalize
      vv = Geom::Vector3d.new(v_vec).normalize
      face = ents.add_face(profile.map { |u, v| p0.offset(uv, mm(u)).offset(vv, mm(v)) })
      dir = pt(*path[1]) - p0
      Geo.orient(face, dir)
      pts = path.map { |q| pt(*q) }
      pts << pts.first if closed
      edges = ents.add_edges(pts)
      face.followme(edges)
      edges.each { |e| e.erase! if e.valid? && e.faces.empty? }
      soften(ents, 30)
      face
    end

    # Sweep a profile around a rectangle centred on (0,0) (counter-clockwise, so
    # u > 0 projects OUTWARD from the block faces). v is up from z.
    def ring_sweep(ents, half_x, half_y, z, profile)
      path = [[0, -half_y, z], [half_x, -half_y, z], [half_x, half_y, z], [-half_x, half_y, z], [-half_x, -half_y, z]]
      Geo.sweep(ents, profile, path, closed: true)
      soften(ents, 30)
    end

    # Pilaster/U-shaped sweep on a wall at y = 0 projecting toward -Y.
    def u_sweep(ents, half_w, proj, z, profile)
      path = [[-half_w, 0, z], [-half_w, -proj, z], [half_w, -proj, z], [half_w, 0, z]]
      Geo.sweep(ents, profile, path, closed: false)
      soften(ents, 30)
    end

    # Extrudes a section profile [[y, z]] (y = LEFT of travel) along a straight
    # segment a->b (3D mm points) in its own group.
    def seg_extrude(ents, profile_yz, a, b, name: nil, material: nil)
      pa = pt(*a)
      pb = pt(*b)
      dv = pb - pa
      len = Units.to_mm(dv.length)
      return nil if len < 1

      g = sub(ents, name, material) { |e| Geo.yz_extrude(e, profile_yz, len) }
      d = dv.normalize
      up = d.parallel?(Z) ? X : Z
      left = up.cross(d).normalize
      zz = d.cross(left).normalize
      g.transform!(Geom::Transformation.axes(pa, d, left, zz))
      g
    end

    # Box between two points: width (across), height (up from the line).
    def bar(ents, a, b, w, h, name: nil, material: nil, zoff: 0)
      seg_extrude(ents, [[-w / 2.0, zoff], [w / 2.0, zoff], [w / 2.0, zoff + h], [-w / 2.0, zoff + h]],
                  a, b, name: name, material: material)
    end

    # ------------------------------------------------------------------
    # components & transformations
    # ------------------------------------------------------------------
    def definition(model, name)
      d = model.definitions[name]
      return d if d && d.entities.length.positive?

      d = model.definitions.add(name)
      yield d.entities
      d
    end

    def tr(x, y, z)
      Geom::Transformation.translation(Geom::Vector3d.new(mm(x), mm(y), mm(z)))
    end

    def rz(deg)
      Geom::Transformation.rotation(O, Z, deg.to_f * Math::PI / 180)
    end

    def rx(deg)
      Geom::Transformation.rotation(O, X, deg.to_f * Math::PI / 180)
    end

    def ry(deg)
      Geom::Transformation.rotation(O, Y, deg.to_f * Math::PI / 180)
    end

    def sc(sx, sy = sx, sz = sx)
      Geom::Transformation.scaling(O, sx.to_f, sy.to_f, sz.to_f)
    end

    def inst(ents, defn, t, name = nil)
      i = ents.add_instance(defn, t)
      i.name = name if name
      i
    end

    # Instances of defn along a polyline (local -Y of the component = right of
    # travel). Returns the count. margin keeps clear of corners.
    def along(ents, defn, path, pitch, margin: 0, u: 0, z: 0, start: nil)
      n = 0
      path.each_cons(2) do |a, b|
        len = Geo.dist2(a, b)
        next if len < 2 * margin + 1

        dx = (b[0] - a[0]) / len
        dy = (b[1] - a[1]) / len
        rx_ = dy
        ry_ = -dx
        usable = len - 2 * margin
        cnt = [(usable / pitch).floor + 1, 1].max
        off = start || margin + (usable - (cnt - 1) * pitch) / 2.0
        cnt.times do |i|
          s = off + i * pitch
          break if s > len - margin + 1e-6

          x = a[0] + dx * s + rx_ * u
          y = a[1] + dy * s + ry_ * u
          za = (a[2] || 0).to_f + z
          t = Geom::Transformation.axes(pt(x, y, za), Geom::Vector3d.new(dx, dy, 0),
                                        Geom::Vector3d.new(-rx_, -ry_, 0), Z)
          ents.add_instance(defn, t)
          n += 1
        end
      end
      n
    end

    # Signed area of a 2D polygon (> 0 = counter-clockwise).
    def signed_area(poly)
      s = 0.0
      poly.each_with_index do |p, i|
        q = poly[(i + 1) % poly.size]
        s += p[0] * q[1] - q[0] * p[1]
      end
      s / 2.0
    end

    # ------------------------------------------------------------------
    # ornament components (shared by columns, pilasters, chandeliers ...)
    # ------------------------------------------------------------------

    # Ionic volute: back disc + raised spiral fillet + eye, facing local -Y,
    # origin at the eye centre. r0 = outer radius (mm).
    # Carved as ONE smooth relief surface, the way a stone carver cuts it: a raised rounded fillet that
    # winds 2.75 turns inward (its width shrinks with the turn), a concave channel (canalis) between the
    # turns, a domed eye, and a rim that rolls into the face - no flat disc, no ribbon, no cut at the start.
    def volute_def(model, r0, material)
      name = format('MZ Ionic volute v4 r%d', r0.round)
      definition(model, name) do |e|
        t = [r0 * 0.18, 6].max       # depth of the stone behind the face (+Y)
        hb = [r0 * 0.14, 3].max      # fillet projection (-Y)
        hc = r0 * 0.13               # channel depth (+Y)
        th_end = 2.75 * 2 * Math::PI
        r_eye = r0 * 0.16
        k = Math.log(r0 / r_eye) / th_end
        w = 0.2                      # fillet share of each turn
        two_pi = 2 * Math::PI
        height = lambda do |r, phi|
          if r <= r_eye
            -hb * 1.25 * Math.sqrt([1 - (r / r_eye)**2, 0].max)
          else
            th0 = (Math::PI / 2 - phi) % two_pi
            x = (Math.log(r0 / r) / k - th0) / two_pi
            f = x - x.floor
            y = if f < w
                  -hb * [Math.sin(Math::PI * f / w) * 1.8, 1].min # flat-topped fillet, crisp sides
                else
                  hc * Math.sin(Math::PI * (f - w) / (1 - w))
                end
            y *= [(r - r_eye) / (r_eye * 0.6), 1].min # ease into the eye
            y *= [(r0 - r) / (r0 * 0.08), 1].min      # roll into the rim
            y
          end
        end
        # Rings: a few across the eye, then logarithmic so every turn of the spiral gets the same
        # number of rings (inner turns are much narrower than the outer one).
        ne = 6
        nl = 96
        radii = (1..ne).map { |i| r_eye * i / ne.to_f } +
                (1..nl).map { |m| r_eye * Math.exp(Math.log(r0 / r_eye) * m / nl.to_f) }
        nr = radii.size
        na = 160
        verts = [[0, height.call(0, 0), 0]]
        radii.each do |r|
          na.times do |j|
            phi = two_pi * j / na
            verts << [r * Math.cos(phi), height.call(r, phi), r * Math.sin(phi)]
          end
        end
        idx = ->(i, j) { 1 + (i - 1) * na + (j % na) }
        quads = []
        na.times { |j| quads << [0, idx.call(1, j), idx.call(1, j + 1)] }
        (1...nr).each { |i| na.times { |j| quads << [idx.call(i, j), idx.call(i + 1, j), idx.call(i + 1, j + 1), idx.call(i, j + 1)] } }
        b0 = verts.size
        na.times { |j| phi = two_pi * j / na; verts << [r0 * Math.cos(phi), t, r0 * Math.sin(phi)] }
        bc = verts.size
        verts << [0, t, 0]
        na.times { |j| quads << [idx.call(nr, j), b0 + j, b0 + (j + 1) % na, idx.call(nr, j + 1)] }
        na.times { |j| quads << [bc, b0 + (j + 1) % na, b0 + j] }
        RealKit.mesh(e, 'Volute (carved relief)', material, verts, quads)
      end
    end

    # Stylised acanthus leaf for Corinthian/Composite capitals, standing on z=0,
    # face toward local -Y, height h, width w. Three bent lobed plates + midrib.
    def acanthus_def(model, h, w, material)
      name = format('MZ Acanthus leaf %dx%d', w.round, h.round)
      definition(model, name) do |e|
        t = [w * 0.05, 3].max
        h1 = h * 0.55
        h2 = h * 0.33
        h3 = h * 0.22
        lean = 22.0
        curl = 115.0
        seg1 = lobed_outline(w * 0.55, w, h1, 3, 0.10)
        seg2 = lobed_outline(w, w * 0.62, h2, 2, 0.12)
        seg3 = [[-w * 0.31, 0], [w * 0.31, 0], [w * 0.12, h3 * 0.6], [0, h3], [-w * 0.12, h3 * 0.6]]
        sub(e, 'Leaf lower', material) { |g| Geo.xz_extrude(g, seg1, t) }
        sub(e, 'Leaf lower rib', material) do |g|
          Geo.xz_extrude(g, [[-w * 0.04, 0], [w * 0.04, 0], [w * 0.05, h1], [-w * 0.05, h1]], t * 0.8, -t * 0.8)
        end
        g2 = sub(e, 'Leaf upper', material) do |g|
          sub(g, 'Blade') { |b| Geo.xz_extrude(b, seg2, t) }
          sub(g, 'Rib') { |b| Geo.xz_extrude(b, [[-w * 0.05, 0], [w * 0.05, 0], [w * 0.03, h2], [-w * 0.03, h2]], t * 0.8, -t * 0.8) }
        end
        g2.transform!(ClassicKit.tr(0, 0, h1) * ClassicKit.rx(lean))
        a = lean * Math::PI / 180
        g3 = sub(e, 'Leaf tip', material) { |g| Geo.xz_extrude(g, seg3, t) }
        g3.transform!(ClassicKit.tr(0, -h2 * Math.sin(a), h1 + h2 * Math.cos(a)) * ClassicKit.rx(curl))
      end
    end

    # Leaf outline from bottom width wb to top width wt with serrated lobes.
    def lobed_outline(wb, wt, h, lobes, amp)
      n = lobes * 2
      right = (0..n).map do |i|
        f = i.to_f / n
        hw = (wb + (wt - wb) * f) / 2.0
        hw *= (1 + (i.odd? ? amp : -amp * 0.3))
        [hw, h * f]
      end
      left = right.reverse.map { |x, z| [-x, z] }
      ClassicKit.dedupe(right + left)
    end

    # Flat rosette (flower) facing +Z, diameter d.
    def rosette_def(model, d, material)
      definition(model, format('MZ Rosette d%d', d.round)) do |e|
        r = d / 2.0
        pr = Prof.new(r, 0).ovolo(r * 0.18, -r * 0.2).to(r * 0.55, r * 0.22).torus(r * 0.12).to(r * 0.28, r * 0.36)
                 .ovolo(r * 0.16, -r * 0.2)
        sub(e, 'Rosette', material) { |g| Geo.revolve(g, pr.close(0), 0, 0, segments: 16) }
        8.times do |i|
          a = i * 45.0
          petal = [[0, 0], [r * 0.16, r * 0.35], [0, r * 0.95], [-r * 0.16, r * 0.35]]
          pg = sub(e, 'Petal', material) { |g| Geo.extrude_up(g, petal, r * 0.12, r * 0.02) }
          pg.transform!(ClassicKit.rz(a))
        end
      end
    end

    # Egg of an egg-and-dart (revolved ovoid standing on z = 0).
    def egg_def(model, h, w, material)
      definition(model, format('MZ Egg %dx%d', w.round, h.round)) do |e|
        prof = (0..8).map do |i|
          a = -90 + 180.0 * i / 8
          [w / 2.0 * Math.cos(a * Math::PI / 180), h / 2.0 + h / 2.0 * Math.sin(a * Math::PI / 180)]
        end
        prof = prof.map { |r, z| [[r, 0.0].max, z] }
        sub(e, 'Egg', material) { |g| Geo.revolve(g, ClassicKit.dedupe(prof), 0, 0, segments: 10) }
      end
    end

    # ------------------------------------------------------------------
    # column parts (used by column, colonnade)
    # ------------------------------------------------------------------
    def column_base_profile(order, m)
      if order == 'tuscan'
        Prof.new(1.146 * m, 0.5 * m).torus(0.375 * m).to(1.05 * m, 0.875 * m).up(0.083 * m).to(m, m).close(0)
      else
        Prof.new(1.2 * m, m / 3.0).torus(0.25 * m).back(0.08 * m).up(0.03 * m).scotia(0.137 * m, 0.08 * m)
            .up(0.025 * m).to(1.06 * m, 0.775 * m).torus(0.18 * m).to(1.02 * m, 0.955 * m).up(0.025 * m)
            .to(m, m).close(0)
      end
    end

    # Shaft rings with entasis; flutes optional. Returns ring list (3D mm).
    def shaft_rings(m, hs, z0, flutes, fillet, entasis)
      rb = m
      rt = m * Classical::UPPER_DIAMETER_RATIO
      radius = lambda do |zz|
        f = zz / hs
        if !entasis || f <= 1.0 / 3
          entasis ? rb : rb - (rb - rt) * f
        else
          t = (f - 1.0 / 3) / (2.0 / 3)
          rb - (rb - rt) * t**1.6
        end
      end
      levels = [0.0, 1.0 / 3, 0.5, 0.65, 0.8, 0.92, 1.0].map { |f| f * hs }
      if flutes.positive?
        base = fluted_pts(m, flutes, fillet: fillet, depth: fillet.positive? ? 1.0 : 0.45)
        plain = project_ring(base, m)
        stop_lo = 0.14 * m
        stop_hi = hs - 0.30 * m
        zs = [0.0, stop_lo, stop_lo + 0.1 * m] + levels.select { |zz| zz > stop_lo + 0.1 * m && zz < stop_hi - 0.1 * m } +
             [stop_hi - 0.1 * m, stop_hi, hs]
        zs.map do |zz|
          s = radius.call(zz) / m
          ring = (zz <= stop_lo + 1e-6 || zz >= stop_hi - 1e-6) ? plain : base
          ring.map { |x, y| [x * s, y * s, z0 + zz] }
        end
      else
        base = circle_pts(m, 32)
        levels.map do |zz|
          s = radius.call(zz) / m
          base.map { |x, y| [x * s, y * s, z0 + zz] }
        end
      end
    end

    # Builds a complete column into ents (local origin = axis at the bottom).
    # Returns hash of heights.
    def build_column(ctx, ents, order, m, pedestal:, fluted:, entasis:, material:)
      o = Classical.order(order)
      model = ctx.model
      z = 0.0
      if pedestal
        pb = o[:ped_base] * m
        pd = o[:ped_die] * m
        pc = o[:ped_cap] * m
        hw = o[:plinth] * m / 2.0
        sub(ents, 'Pedestal', material) do |pe|
          box_part(pe, -hw - 0.2 * m, -hw - 0.2 * m, 0, 2 * hw + 0.4 * m, 2 * hw + 0.4 * m, pb * 0.55, name: 'Pedestal plinth')
          sub(pe, 'Pedestal base moulding') do |g|
            prof = Prof.new(0.2 * m, 0).cyma_reversa(pb * 0.45, -0.18 * m).close(-0.02 * m)
            ring_sweep(g, hw, hw, pb * 0.55, prof)
          end
          box_part(pe, -hw, -hw, pb * 0.55, 2 * hw, 2 * hw, pd + pb * 0.45, name: 'Pedestal die')
          sub(pe, 'Pedestal cap moulding') do |g|
            prof = Prof.new(0, 0).cavetto(pc * 0.35, 0.1 * m).ovolo(pc * 0.25, 0.08 * m).close(-0.02 * m)
            ring_sweep(g, hw, hw, pb + pd, prof)
          end
          box_part(pe, -hw - 0.2 * m, -hw - 0.2 * m, pb + pd + pc * 0.6, 2 * hw + 0.4 * m, 2 * hw + 0.4 * m, pc * 0.4,
                   name: 'Pedestal corona')
        end
        z = pb + pd + pc
      end
      zb = z
      base_h = o[:base] * m
      cap_h = o[:cap] * m
      shaft_h = (o[:col] * m) - base_h - cap_h
      plinth_h = order == 'tuscan' ? 0.5 * m : m / 3.0
      hp = o[:plinth] * m / 2.0
      sub(ents, 'Base', material) do |be|
        box_part(be, -hp, -hp, zb, 2 * hp, 2 * hp, plinth_h, name: 'Plinth')
        prof = column_base_profile(order, m).map { |r, zz| [r, zz + zb] }
        revolve_part(be, prof, name: order == 'tuscan' ? 'Torus' : 'Attic base tori & scotia', segments: 32)
      end
      zs = zb + base_h
      flutes = fluted ? o[:flutes] : 0
      flutes = 24 if fluted && flutes.zero?
      rt = m * Classical::UPPER_DIAMETER_RATIO
      sub(ents, 'Shaft', material) do |se|
        sub(se, fluted ? "Fluted shaft (#{flutes} flutes)" : 'Shaft') do |g|
          loft(g, shaft_rings(m, shaft_h, zs, flutes, o[:fillet], entasis))
          soften(g, 40)
        end
        zt = zs + shaft_h
        astr = Prof.new(rt * 0.9, zt - 0.2 * m).out(rt * 0.1 + 0.02 * m).up(0.05 * m).torus(0.13 * m).up(0.02 * m).close(0)
        revolve_part(se, astr, name: 'Astragal', segments: 32)
      end
      zc = zs + shaft_h
      sub(ents, "Capital #{order}", material) do |ce|
        build_capital(model, ce, order, m, rt, zc, material)
      end
      { pedestal: zb, base: base_h, shaft: shaft_h, capital: cap_h, top: zc + cap_h, rt: rt }
    end

    def build_capital(model, ce, order, m, rt, z0, material)
      o = Classical.order(order)
      case order
      when 'tuscan', 'doric'
        prof = Prof.new(rt * 0.95, z0).out(rt * 0.05).up(m / 3.0)
        if order == 'doric'
          3.times { prof.out(0.03 * m).up(0.04 * m) }
          prof.ovolo(0.213 * m, 0.3 * m)
        else
          prof.out(0.06 * m).up(0.083 * m).ovolo(0.25 * m, 0.32 * m)
        end
        top = prof.v
        revolve_part(ce, prof.close(0), name: order == 'doric' ? 'Necking, annulets & echinus' : 'Necking & echinus')
        ha = o[:abacus] * m / 2.0
        ab_h = z0 + o[:cap] * m - top
        if order == 'doric'
          box_part(ce, -ha, -ha, top, 2 * ha, 2 * ha, ab_h * 0.72, name: 'Abacus')
          sub(ce, 'Abacus crown (cyma reversa)') do |g|
            ring_sweep(g, ha, ha, top + ab_h * 0.72, Prof.new(0, 0).cyma_reversa(ab_h * 0.2, 0.06 * m).up(ab_h * 0.08).close(-0.02 * m))
          end
        else
          box_part(ce, -ha, -ha, top, 2 * ha, 2 * ha, ab_h, name: 'Abacus')
        end
      when 'ionic'
        ionic_capital(model, ce, m, rt, z0, material, o)
      else
        corinthian_capital(model, ce, order, m, rt, z0, material, o)
      end
    end

    def ionic_capital(model, ce, m, rt, z0, material, o)
      ech_h = 0.33 * m
      revolve_part(ce, Prof.new(rt * 0.95, z0).out(rt * 0.05).ovolo(ech_h, 0.22 * m).close(0), name: 'Echinus')
      egg = egg_def(model, 0.22 * m, 0.13 * m, material)
      sub(ce, 'Egg-and-dart') do |g|
        16.times do |i|
          a = i * 22.5
          rr = rt + 0.1 * m
          t = tr(rr * Math.cos(a * Math::PI / 180), rr * Math.sin(a * Math::PI / 180), z0 + 0.06 * m)
          g.add_instance(egg, t)
        end
      end
      ex = 1.12 * m
      fy = 0.95 * m
      top = z0 + o[:cap] * m
      ab_h = 0.167 * m
      box_part(ce, -ex - 0.05 * m, -fy, z0 + ech_h, 2 * (ex + 0.05 * m), 2 * fy, top - ab_h - z0 - ech_h,
               name: 'Canalis cushion')
      r0 = 0.45 * m
      ze = top - ab_h - r0 * 0.95
      vol = volute_def(model, r0, material)
      t_disc = [r0 * 0.18, 6].max
      sub(ce, 'Volutes') do |g|
        [-1, 1].each do |sx|
          [-1, 1].each do |front|
            rot = front.negative? ? 0 : 180
            y = front * (fy + t_disc)
            mirror = (sx * (front.negative? ? 1 : -1)).negative? ? sc(-1, 1, 1) : sc(1)
            g.add_instance(vol, tr(sx * ex, y, ze) * rz(rot) * mirror)
          end
        end
      end
      sub(ce, 'Bolsters (pulvini)') do |g|
        [-1, 1].each do |sx|
          sub(g, 'Bolster', material) { |b| Geo.rod(b, [sx * ex, -fy, ze], [sx * ex, fy, ze], r0 * 0.82, segments: 20) }
          sub(g, 'Balteus belt', material) do |b|
            Geo.rod(b, [sx * ex, -0.12 * m, ze], [sx * ex, 0.12 * m, ze], r0 * 0.9, segments: 20)
          end
        end
      end
      ha = o[:abacus] * m / 2.0
      box_part(ce, -ha, -ha, top - ab_h, 2 * ha, 2 * ha, ab_h * 0.6, name: 'Abacus')
      sub(ce, 'Abacus ovolo') do |g|
        ring_sweep(g, ha, ha, top - ab_h * 0.4, Prof.new(0, 0).ovolo(ab_h * 0.4, 0.04 * m).close(-0.02 * m))
      end
    end

    # Concave-sided Corinthian abacus outline, half size a, sag s, corner chamfer c.
    def abacus_outline(a, s, c, n = 6)
      side = (0..n).map do |i|
        f = i.to_f / n
        [-(a - c) + 2 * (a - c) * f, -a + s * Math.sin(Math::PI * f)]
      end
      pts = []
      4.times do |k|
        r = k * Math::PI / 2
        side.each { |x, y| pts << [x * Math.cos(r) - y * Math.sin(r), x * Math.sin(r) + y * Math.cos(r)] }
      end
      ClassicKit.dedupe(pts)
    end

    def corinthian_capital(model, ce, order, m, rt, z0, material, o)
      cap = o[:cap] * m
      ab_h = m / 3.0
      bell_h = cap - ab_h
      bell = Prof.new(rt * 0.96, z0).out(rt * 0.04).up(bell_h * 0.55).to(rt + 0.05 * m, z0 + bell_h * 0.78)
                 .to(rt + 0.16 * m, z0 + bell_h * 0.93).out(0.05 * m).up(bell_h * 0.07)
      revolve_part(ce, bell.close(0), name: 'Bell (calathus)')
      w = 2 * Math::PI * rt / 8 * 0.98
      leaf1 = acanthus_def(model, 0.8 * m, w, material)
      leaf2 = acanthus_def(model, 1.4 * m, w * 0.95, material)
      sub(ce, 'Acanthus leaves - lower row') do |g|
        8.times do |i|
          a = 22.5 + i * 45
          r = rt + 0.02 * m
          g.add_instance(leaf1, tr(r * Math.cos(a * Math::PI / 180), r * Math.sin(a * Math::PI / 180), z0) * rz(a + 90))
        end
      end
      sub(ce, 'Acanthus leaves - upper row') do |g|
        8.times do |i|
          a = i * 45
          r = rt - 0.01 * m
          g.add_instance(leaf2, tr(r * Math.cos(a * Math::PI / 180), r * Math.sin(a * Math::PI / 180), z0 + 0.04 * m) * rz(a + 90))
        end
      end
      top = z0 + cap
      if order == 'composite'
        ez = z0 + 1.4 * m
        revolve_part(ce, Prof.new(rt + 0.02 * m, ez).ovolo(0.3 * m, 0.2 * m).up(0.03 * m).close(0), name: 'Echinus (composite)')
        egg = egg_def(model, 0.2 * m, 0.12 * m, material)
        sub(ce, 'Egg-and-dart') do |g|
          16.times do |i|
            a = i * 22.5 * Math::PI / 180
            rr = rt + 0.12 * m
            g.add_instance(egg, tr(rr * Math.cos(a), rr * Math.sin(a), ez + 0.05 * m))
          end
        end
        vol = volute_def(model, 0.36 * m, material)
        sub(ce, 'Diagonal volutes') do |g|
          4.times do |k|
            a = 45 + k * 90
            r = 1.22 * m
            g.add_instance(vol, tr(r * Math.cos(a * Math::PI / 180), r * Math.sin(a * Math::PI / 180), top - ab_h - 0.3 * m) * rz(a + 90))
          end
        end
      else
        vol = volute_def(model, 0.2 * m, material)
        helix = volute_def(model, 0.12 * m, material)
        sub(ce, 'Corner volutes & helices') do |g|
          4.times do |k|
            a = 45 + k * 90
            r = 1.3 * m
            g.add_instance(vol, tr(r * Math.cos(a * Math::PI / 180), r * Math.sin(a * Math::PI / 180), top - ab_h - 0.2 * m) * rz(a + 90))
            f = k * 90 - 90
            [-1, 1].each do |sd|
              mir = sd.negative? ? sc(-1, 1, 1) : sc(1)
              g.add_instance(helix, rz(f + 90) * tr(sd * 0.2 * m, -(rt + 0.18 * m), top - ab_h - 0.16 * m) * mir)
            end
          end
        end
        sub(ce, 'Caulicoli') do |g|
          8.times do |k|
            a = (22.5 + k * 45) * Math::PI / 180
            r0 = rt + 0.05 * m
            r1 = rt + 0.3 * m
            sub(g, 'Caulicolus', material) do |c|
              Geo.rod(c, [r0 * Math.cos(a), r0 * Math.sin(a), z0 + 1.15 * m],
                      [r1 * Math.cos(a), r1 * Math.sin(a), z0 + 1.65 * m], 0.05 * m, segments: 8)
            end
          end
        end
      end
      a = o[:abacus] * m / 2.0
      outline = abacus_outline(a, 0.2 * m, 0.08 * m)
      sub(ce, 'Abacus (concave sides)', material) do |g|
        Geo.extrude_up(g, outline, ab_h * 0.55, top - ab_h)
      end
      sub(ce, 'Abacus crown', material) do |g|
        Geo.extrude_up(g, outline.map { |x, y| [x * 1.035, y * 1.035] }, ab_h * 0.45, top - ab_h * 0.45)
      end
      ros = rosette_def(model, 0.36 * m, material)
      sub(ce, 'Abacus flowers (fleurons)') do |g|
        4.times do |k|
          f = k * 90.0
          g.add_instance(ros, rz(f) * tr(0, -(a - 0.2 * m) - 0.03 * m, top - ab_h / 2.0) * rx(90))
        end
      end
    end
  end

  # ======================================================================
  # Builders
  # ======================================================================

  CLASSICAL_ORDER_PARAMS = {
    order: { type: :enum, values: Classical::ORDERS.keys, default: 'corinthian' },
    diameter: { type: :number, default: 500, min: 120, desc: 'lower shaft diameter, mm (2 modules)' },
    height: { type: :number, default: 0, min: 0, desc: 'column height base+shaft+capital, mm; overrides diameter if > 0' }
  }.freeze

  builder('classical_column',
          category: 'classical',
          description: 'Free-standing classical column (Tuscan, Doric, Ionic, Corinthian, Composite) to Vignola ' \
                       'proportions: optional pedestal, attic/Tuscan base, fluted shaft with entasis, astragal and a ' \
                       'detailed capital (echinus, Ionic volutes, two rows of acanthus, concave abacus). Sub-groups ' \
                       'Pedestal/Base/Shaft/Capital.',
          params: CLASSICAL_ORDER_PARAMS.merge(
            origin: { type: :point, default: [0, 0, 0], desc: 'axis at the bottom (top of floor / stylobate), mm' },
            pedestal: { type: :boolean, default: false },
            fluted: { type: :boolean, default: true, desc: 'flutes (Doric 20 sharp arrises, Ionic/Corinthian 24 with fillets; Tuscan is never fluted)' },
            entasis: { type: :boolean, default: true },
            material: { type: :string, default: 'stone_limestone' },
            rotation: { type: :number, default: 0 }
          )) do |p, ctx|
    o = Classical.order(p[:order])
    m = p[:height].positive? ? p[:height] / o[:col] : p[:diameter] / 2.0
    fluted = p[:fluted] && p[:order] != 'tuscan'
    info = nil
    g = Geo.group(ctx.entities, name: format('Column %s D%d H%d', p[:order].capitalize, (2 * m).round, (o[:col] * m).round),
                                tag: :facade) do |e|
      info = ClassicKit.build_column(ctx, e, p[:order], m, pedestal: p[:pedestal], fluted: fluted,
                                                           entasis: p[:entasis], material: p[:material])
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.note(format('%s column: module %.1f mm, D %d, height %d (%d M = %.1f D)%s. Base %d, shaft %d, capital %d mm ' \
                    '(Vignola). Upper diameter %d (5/6 D), entasis from 1/3 height.',
                    p[:order].capitalize, m, (2 * m).round, (o[:col] * m).round, o[:col], o[:col] / 2.0,
                    p[:pedestal] ? format(' + pedestal %d', info[:pedestal].round) : '',
                    info[:base].round, info[:shaft].round, info[:capital].round, (2 * info[:rt]).round))
    ctx.warn('A stone/GRC column is decorative unless the structural engineer designs it; hide a steel or RC core inside.') if m > 150
    ctx.track(g)
  end

  builder('pilaster',
          category: 'classical',
          description: 'Flat classical pilaster engaged on a wall (wall face at local y=0, projecting toward -Y): ' \
                       'base mouldings, plain or fluted (7 flutes) shaft, order capital (volutes/acanthus), Vignola heights.',
          params: CLASSICAL_ORDER_PARAMS.merge(
            origin: { type: :point, default: [0, 0, 0], desc: 'centre of the pilaster foot on the wall face, mm' },
            rotation: { type: :number, default: 0, desc: 'deg; 0 = pilaster faces -Y (south)' },
            projection: { type: :number, default: 0, min: 0, desc: 'mm in front of the wall; 0 = width/4' },
            fluted: { type: :boolean, default: true },
            material: { type: :string, default: 'stone_limestone' }
          )) do |p, ctx|
    o = Classical.order(p[:order])
    m = p[:height].positive? ? p[:height] / o[:col] : p[:diameter] / 2.0
    hw = m
    pj = p[:projection].positive? ? p[:projection] : 0.5 * m
    mat = p[:material]
    model = ctx.model
    base_h = o[:base] * m
    cap_h = o[:cap] * m
    shaft_h = o[:col] * m - base_h - cap_h
    g = Geo.group(ctx.entities, name: format('Pilaster %s W%d H%d', p[:order].capitalize, (2 * m).round, (o[:col] * m).round),
                                tag: :facade) do |e|
      ClassicKit.sub(e, 'Base', mat) do |be|
        ph = p[:order] == 'tuscan' ? 0.5 * m : m / 3.0
        ClassicKit.box_part(be, -1.375 * m, -pj - 0.375 * m, 0, 2.75 * m, pj + 0.375 * m, ph, name: 'Plinth')
        prof = ClassicKit.column_base_profile(p[:order] == 'tuscan' ? 'tuscan' : 'ionic', m)
                         .map { |r, zz| [r - m, zz] }.select { |u, _| u >= -m * 0.5 }
        prof = ClassicKit.dedupe(prof + [[-0.02 * m, prof.last[1]], [-0.02 * m, prof.first[1]]])
        ClassicKit.sub(be, 'Base mouldings') { |g2| ClassicKit.u_sweep(g2, hw, pj, 0, prof) }
      end
      ClassicKit.sub(e, 'Shaft', mat) do |se|
        if p[:fluted] && p[:order] != 'tuscan'
          n = 7
          fw = 2 * hw / (n + (n + 1) * 0.33)
          fil = fw * 0.33
          front = [[-hw, 0]]
          front << [-hw, -pj]
          x = -hw + fil
          n.times do
            8.times { |i| front << [x + fw / 2.0 - fw / 2.0 * Math.cos(Math::PI * i / 7), -pj + fw / 2.0 * Math.sin(Math::PI * i / 7)] }
            x += fw + fil
          end
          front << [hw, -pj]
          front << [hw, 0]
          Geo.extrude_up(se, ClassicKit.dedupe(front.reverse), shaft_h - 0.5 * m, base_h + 0.15 * m)
          Geo.extrude_up(se, Geo.rect(-hw, -pj, 2 * hw, pj), 0.15 * m, base_h)
          Geo.extrude_up(se, Geo.rect(-hw, -pj, 2 * hw, pj), 0.35 * m, base_h + shaft_h - 0.35 * m)
        else
          Geo.extrude_up(se, Geo.rect(-hw, -pj, 2 * hw, pj), shaft_h, base_h)
        end
      end
      zc = base_h + shaft_h
      ClassicKit.sub(e, "Capital #{p[:order]}", mat) do |ce|
        astr = ClassicKit::Prof.new(0, 0).torus(0.12 * m).up(0.03 * m).close(-0.02 * m)
        ClassicKit.sub(ce, 'Astragal') { |g2| ClassicKit.u_sweep(g2, hw, pj, zc - 0.15 * m, astr) }
        case p[:order]
        when 'tuscan', 'doric'
          ech = ClassicKit::Prof.new(0, 0).up(0.35 * m).ovolo(0.3 * m, 0.25 * m).close(-0.02 * m)
          ClassicKit.sub(ce, 'Echinus') { |g2| ClassicKit.u_sweep(g2, hw, pj, zc, ech) }
          ClassicKit.box_part(ce, -hw - 0.3 * m, -pj - 0.3 * m, zc + 0.65 * m, 2 * hw + 0.6 * m, pj + 0.3 * m, 0.35 * m, name: 'Abacus')
        when 'ionic'
          ech = ClassicKit::Prof.new(0, 0).ovolo(0.3 * m, 0.15 * m).close(-0.02 * m)
          ClassicKit.sub(ce, 'Echinus') { |g2| ClassicKit.u_sweep(g2, hw, pj, zc, ech) }
          ClassicKit.box_part(ce, -hw - 0.12 * m, -pj - 0.15 * m, zc + 0.3 * m, 2 * hw + 0.24 * m, pj + 0.15 * m, 0.2 * m, name: 'Canalis')
          vol = ClassicKit.volute_def(model, 0.4 * m, mat)
          [-1, 1].each do |sx|
            t = ClassicKit.tr(sx * (hw + 0.02 * m), -pj - 0.15 * m - [0.4 * m * 0.18, 6].max, zc + 0.12 * m)
            t *= ClassicKit.sc(-1, 1, 1) if sx.negative?
            ce.add_instance(vol, t)
          end
          ClassicKit.box_part(ce, -hw - 0.15 * m, -pj - 0.2 * m, zc + cap_h - 0.17 * m, 2 * hw + 0.3 * m, pj + 0.2 * m, 0.17 * m, name: 'Abacus')
        else
          bell_h = cap_h - m / 3.0
          ClassicKit.box_part(ce, -hw, -pj, zc, 2 * hw, pj, bell_h, name: 'Bell')
          l1 = ClassicKit.acanthus_def(model, 0.8 * m, 0.62 * m, mat)
          l2 = ClassicKit.acanthus_def(model, 1.4 * m, 0.6 * m, mat)
          [-0.62, 0, 0.62].each { |fx| ce.add_instance(l1, ClassicKit.tr(fx * m, -pj, zc)) }
          [-0.31, 0.31].each { |fx| ce.add_instance(l2, ClassicKit.tr(fx * m, -pj + 0.02 * m, zc + 0.04 * m)) }
          vol = ClassicKit.volute_def(model, 0.22 * m, mat)
          [-1, 1].each do |sx|
            t = ClassicKit.tr(sx * (hw + 0.05 * m), -pj - 0.06 * m, zc + bell_h - 0.25 * m)
            t *= ClassicKit.sc(-1, 1, 1) if sx.negative?
            ce.add_instance(vol, t)
          end
          ClassicKit.box_part(ce, -hw - 0.3 * m, -pj - 0.3 * m, zc + bell_h, 2 * hw + 0.6 * m, pj + 0.3 * m, m / 3.0, name: 'Abacus')
        end
      end
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.note(format('Pilaster width %d mm (= column D), projection %d mm, height %d (%d M).', (2 * m).round, pj.round,
                    (o[:col] * m).round, o[:col]))
    ctx.track(g)
  end

  # Entablature profile [[u, v]] (closed) + zones for dentils/modillions/triglyphs.
  module ClassicKit
    module_function

    def entablature_profile(order, m, depth, dentils: nil, modillions: nil)
      o = Classical.order(order)
      dentils = %w[ionic corinthian composite].include?(order) if dentils.nil?
      modillions = order == 'corinthian' if modillions.nil?
      ha = o[:arch] * m
      hf = o[:frieze] * m
      hc = o[:cornice] * m
      pc = o[:cornice_proj] * m
      pr = Prof.new(0, 0)
      case order
      when 'tuscan', 'doric'
        pr.up(ha * 0.86).out(0.06 * m).up(ha * 0.14)
        pr.back(0.06 * m)
      else
        n = order == 'composite' ? 2 : 3
        fh = ha * 0.78 / n
        n.times do |i|
          pr.up(fh)
          pr.out(0.03 * m) if i < n - 1
          pr.torus(0.04 * m) if order == 'corinthian' && i < n - 1
        end
        pr.cyma_reversa(ha * 0.14, 0.08 * m).up(ha * 0.08 - (order == 'corinthian' ? 0.08 * m : 0))
        pr.back(pr.u)
      end
      pr.up(hf)
      v_frieze_top = pr.v
      ops = case order
            when 'tuscan'
              [[:cavetto, 0.18, 0.12], [:out, 0.03], [:up, 0.04], [:ovolo, 0.18, 0.15], [:out, 0.45], [:up, 0.30],
               [:out, 0.03], [:up, 0.04], [:ovolo, 0.18, 0.22], [:up, 0.04]]
            when 'doric'
              [[:up, 0.06], [:out, 0.05], [:cyma_reversa, 0.12, 0.08], [:out, 0.02], [:up, 0.12], [:out, 0.40],
               [:up, 0.22], [:cyma_reversa, 0.08, 0.05], [:out, 0.02], [:up, 0.03], [:cyma_recta, 0.22, 0.22],
               [:out, 0.02], [:up, 0.05]]
            when 'ionic'
              z = [[:up, 0.04], [:cyma_reversa, 0.1, 0.06], [:out, 0.02]]
              z << (dentils ? [:dentil, 0.2, 0.12] : [:ovolo, 0.2, 0.12])
              z + [[:up, 0.03], [:ovolo, 0.12, 0.1], [:out, 0.38], [:up, 0.18], [:cyma_reversa, 0.06, 0.04],
                   [:out, 0.02], [:up, 0.02], [:cyma_recta, 0.2, 0.24], [:out, 0.02], [:up, 0.05]]
            else
              z = [[:up, 0.03], [:cyma_reversa, 0.08, 0.05], [:out, 0.02]]
              z << (dentils ? [:dentil, 0.14, 0.1] : [:ovolo, 0.14, 0.1])
              z += [[:up, 0.02], [:ovolo, 0.08, 0.07], [:out, 0.02]]
              z << (modillions ? [:modillion, 0.16, 0.36] : [:cyma_reversa, 0.16, 0.36])
              z + [[:up, 0.15], [:cyma_reversa, 0.05, 0.04], [:out, 0.02], [:up, 0.02], [:cyma_recta, 0.18, 0.2],
                   [:out, 0.02], [:up, 0.05]]
            end
      cp, zones = profile_ops(ops, hc, pc, u0: pr.u, v0: pr.v)
      chain = pr.pts + cp.pts[1..-1]
      poly = dedupe(chain + [[-depth, chain.last[1]], [-depth, 0]])
      { poly: poly, zones: zones, frieze: [ha, v_frieze_top], height: ha + hf + hc, projection: pc, dentils: dentils,
        modillions: modillions, taenia: ha * 0.14 }
    end

    def dentil_def(model, w, h, d, material)
      definition(model, format('MZ Dentil %dx%dx%d', w.round, h.round, d.round)) do |e|
        sub(e, 'Dentil', material) { |g| Geo.raw_box(g, -w / 2.0, -d, 0, w, d, h) }
      end
    end

    def modillion_def(model, w, h, l, material)
      definition(model, format('MZ Modillion %dx%dx%d', w.round, h.round, l.round)) do |e|
        n = 10
        under = (0..n).map do |i|
          f = i.to_f / n
          zz = h * 0.45 * (1 - (3 * f * f - 2 * f * f * f)) + h * 0.12 * Math.sin(Math::PI * f)
          [-l * (1 - f), [zz, 0].max]
        end
        poly = ClassicKit.dedupe([[0, h], [-l, h]] + under + [[0, 0]])
        sub(e, 'Modillion', material) { |g| Geo.yz_extrude(g, poly, w, -w / 2.0) }
        sub(e, 'Modillion scroll', material) do |g|
          Geo.rod(g, [-w * 0.5, -l + h * 0.2, h * 0.62], [w * 0.5, -l + h * 0.2, h * 0.62], h * 0.17, segments: 12)
        end
      end
    end

    def triglyph_def(model, m, hf, material)
      definition(model, format('MZ Triglyph m%d h%d', m.round, hf.round)) do |e|
        sub(e, 'Triglyph field', material) { |g| Geo.raw_box(g, -m / 2.0, -0.03 * m, 0, m, 0.03 * m, hf - m / 12.0) }
        [-1, 0, 1].each do |k|
          cx = k * m / 3.0
          sub(e, 'Femur', material) { |g| Geo.raw_box(g, cx - m / 12.0, -0.07 * m, 0, m / 6.0, 0.07 * m, hf - m / 12.0) }
        end
        sub(e, 'Triglyph capital', material) { |g| Geo.raw_box(g, -m / 2.0 - 0.02 * m, -0.09 * m, hf - m / 12.0, m + 0.04 * m, 0.09 * m, m / 12.0) }
      end
    end

    def guttae_def(model, m, material)
      definition(model, format('MZ Regula guttae m%d', m.round)) do |e|
        sub(e, 'Regula', material) { |g| Geo.raw_box(g, -m / 2.0, -0.08 * m, -m / 12.0, m, 0.08 * m, m / 12.0) }
        6.times do |i|
          x = -m / 2.0 + m / 12.0 + i * m / 6.0
          sub(e, 'Gutta', material) { |g| Geo.cylinder(g, x, -0.045 * m, -m / 12.0 - 0.07 * m, m / 26.0, 0.07 * m, segments: 8) }
        end
      end
    end

    # Builds an entablature along path (2D/3D points) at base level z into ents.
    def build_entablature(ctx, ents, path, z, order, m, depth, material, closed: false, dentils: nil,
                          modillions: nil, triglyph_start: nil, triglyph_pitch: nil)
      model = ctx.model
      prof = entablature_profile(order, m, depth, dentils: dentils, modillions: modillions)
      p3 = path.map { |q| [q[0], q[1], z] }
      if closed && p3.size >= 3
        a = p3[0]
        b = p3[1]
        mid = [(a[0] + b[0]) / 2.0, (a[1] + b[1]) / 2.0, z]
        p3 = [mid] + p3[1..-1] + [a]
      end
      sub(ents, 'Entablature body (architrave, frieze, cornice)', material) do |g|
        Geo.sweep(g, prof[:poly], p3, closed: closed)
        soften(g, 30)
      end
      base3 = path.map { |q| [q[0], q[1], z] }
      loop_path = closed ? (base3 + [base3.first]) : base3
      counts = {}
      prof[:zones].each do |zn|
        if zn[:kind] == :dentil
          hgt = zn[:v1] - zn[:v0]
          wd = hgt * 0.5
          dd = dentil_def(model, wd, hgt, zn[:proj], material)
          sub(ents, 'Dentils') do |g|
            counts[:dentils] = along(g, dd, loop_path, wd * (1 + 2.0 / 3), margin: zn[:proj] + prof[:projection] * 0.6,
                                                                            u: zn[:u], z: zn[:v0])
          end
        else
          hgt = zn[:v1] - zn[:v0]
          md = modillion_def(model, 0.45 * m, hgt, zn[:proj], material)
          sub(ents, 'Modillions') do |g|
            counts[:modillions] = along(g, md, loop_path, 2.0 * m, margin: prof[:projection] + 0.5 * m, u: zn[:u], z: zn[:v0])
          end
        end
      end
      if order == 'doric'
        tg = triglyph_def(model, m, prof[:frieze][1] - prof[:frieze][0], material)
        gu = guttae_def(model, m, material)
        pitch = triglyph_pitch || 2.5 * m
        sub(ents, 'Triglyphs & guttae') do |g|
          counts[:triglyphs] = along(g, tg, loop_path, pitch, margin: 0.5 * m, z: prof[:frieze][0], start: triglyph_start)
          along(g, gu, loop_path, pitch, margin: 0.5 * m, z: prof[:frieze][0] - prof[:taenia], start: triglyph_start)
        end
      end
      prof.merge(counts: counts)
    end
  end

  builder('entablature',
          category: 'classical',
          description: 'Classical entablature swept along a straight or polyline path: architrave with fasciae, ' \
                       'frieze (Doric triglyphs + guttae), cornice with bed mouldings, dentils and modillions, corona ' \
                       'and cyma recta, all to Vignola proportions. Walk the path counter-clockwise (seen from above) ' \
                       'so the cornice projects outward (right of travel).',
          params: {
            path: { type: :array, default: [[0, 0], [6000, 0]], desc: '[[x,y],...] mm along the ARCHITRAVE FACE' },
            z: { type: :number, default: 4000, desc: 'underside of architrave (top of capitals), mm' },
            order: { type: :enum, values: Classical::ORDERS.keys, default: 'ionic' },
            diameter: { type: :number, default: 500, min: 120, desc: 'lower diameter of the columns it sits on' },
            depth: { type: :number, default: 0, min: 0, desc: 'depth behind the architrave face, mm; 0 = 1 upper diameter' },
            closed: { type: :boolean, default: false },
            dentils: { type: :boolean, default: true, desc: 'Ionic/Corinthian/Composite only' },
            modillions: { type: :boolean, default: true, desc: 'Corinthian only' },
            material: { type: :string, default: 'stone_limestone' }
          }) do |p, ctx|
    raise ArgumentError, 'path needs at least 2 points' if p[:path].size < 2

    m = p[:diameter] / 2.0
    depth = p[:depth].positive? ? p[:depth] : 2 * m * Classical::UPPER_DIAMETER_RATIO
    info = nil
    g = Geo.group(ctx.entities, name: "Entablature #{p[:order].capitalize}", tag: :facade) do |e|
      info = ClassicKit.build_entablature(ctx, e, p[:path], p[:z], p[:order], m, depth, p[:material], closed: p[:closed],
                                                                                                      dentils: p[:dentils] && p[:order] != 'tuscan' && p[:order] != 'doric',
                                                                                                      modillions: p[:modillions] && p[:order] == 'corinthian')
    end
    ctx.note(format('Entablature %s: height %d mm (architrave %d, frieze %d, cornice %d), cornice projection %d mm. %s',
                    p[:order], info[:height].round, (Classical.order(p[:order])[:arch] * m).round,
                    (Classical.order(p[:order])[:frieze] * m).round, (Classical.order(p[:order])[:cornice] * m).round,
                    info[:projection].round, info[:counts].map { |k, v| "#{v} #{k}" }.join(', ')))
    ctx.track(g)
  end

  builder('colonnade',
          category: 'classical',
          description: 'Colonnade or portico: n columns at a Vitruvian intercolumniation (or custom axis spacing) ' \
                       'carrying a full entablature, optional pedestals, stylobate steps, a second row (portico) and a ' \
                       'triangular pediment with raking cornices (tympanum height = 1/9 of the corona per Vitruvius).',
          params: CLASSICAL_ORDER_PARAMS.merge(
            origin: { type: :point, default: [0, 0, 0], desc: 'axis of the first (west) column at its foot, mm' },
            count: { type: :integer, default: 4, min: 2, max: 16 },
            intercolumniation: { type: :enum, values: Classical::INTERCOLUMNIATION.keys, default: 'eustyle' },
            axis_spacing: { type: :number, default: 0, min: 0, desc: 'override axis-to-axis spacing, mm' },
            axis_positions: { type: :array, default: [],
                              desc: 'free column axes along the row, mm from the first column, e.g. [0, 600, 3200, ' \
                                    '3800] for paired (2+2) columns; overrides count / intercolumniation / axis_spacing' },
            pedestal: { type: :boolean, default: false },
            rows: { type: :integer, default: 1, min: 1, max: 2, desc: '2 = portico with a back row' },
            portico_depth: { type: :number, default: 0, min: 0, desc: 'axis distance between rows, mm (0 = 3 axis spacings / 2)' },
            pediment: { type: :boolean, default: true },
            pediment_pitch: { type: :number, default: 0, min: 0, max: 40, desc: 'deg; 0 = Vitruvian (1/9 rule ~ 12.5 deg)' },
            stylobate_steps: { type: :integer, default: 0, min: 0, max: 5 },
            rotation: { type: :number, default: 0 },
            material: { type: :string, default: 'stone_limestone' }
          )) do |p, ctx|
    o = Classical.order(p[:order])
    m = p[:height].positive? ? p[:height] / o[:col] : p[:diameter] / 2.0
    dia = 2 * m
    axis = p[:axis_spacing].positive? ? p[:axis_spacing] : (Classical::INTERCOLUMNIATION[p[:intercolumniation]] + 1) * dia
    xs = Array(p[:axis_positions]).map { |v| Float(v) }.sort
    if xs.size >= 2
      xs = xs.map { |v| v - xs.first }
      min_gap = xs.each_cons(2).map { |a, b| b - a }.min
      raise ArgumentError, format('colonnade: axis_positions closer than one diameter (%d < %d mm)', min_gap.round, dia.round) if min_gap < dia

      axis = xs.last / (xs.size - 1)
      ctx.note(format('Free column axes %s mm (mean spacing %d mm).', xs.map(&:round).inspect, axis.round))
    elsif p[:order] == 'doric'
      snapped = [(axis / (2.5 * m)).round, 2].max * 2.5 * m
      ctx.note(format('Doric axis spacing snapped from %d to %d mm (multiple of the 2.5 M triglyph pitch).', axis.round, snapped.round)) if (snapped - axis).abs > 1
      axis = snapped
    end
    xs = (0...p[:count]).map { |i| i * axis } if xs.size < 2
    n = xs.size
    span = xs.last
    rt = m * Classical::UPPER_DIAMETER_RATIO
    ped_h = p[:pedestal] ? Classical.pedestal_modules(o) * m : 0
    step_h = 160.0
    step_t = 350.0
    st_h = p[:stylobate_steps] * step_h
    z_cap = st_h + ped_h + o[:col] * m
    depth_rows = p[:portico_depth].positive? ? p[:portico_depth] : 1.5 * axis
    ov = o[:abacus] * m / 2.0 + 0.1 * m
    info = nil
    g = Geo.group(ctx.entities, name: format('Colonnade %s %dx D%d', p[:order].capitalize, n, dia.round), tag: :facade) do |e|
      if p[:stylobate_steps].positive?
        ClassicKit.sub(e, 'Stylobate & steps', 'stone_travertine') do |se|
          back = p[:rows] == 2 ? depth_rows : 0
          p[:stylobate_steps].times do |i|
            grow = (p[:stylobate_steps] - 1 - i) * step_t
            ClassicKit.box_part(se, -ov - 300 - grow, -ov - 300 - grow, i * step_h, span + 2 * (ov + 300 + grow),
                                back + 2 * (ov + 300 + grow), step_h, name: "Step #{i + 1}")
          end
        end
      end
      yrows = p[:rows] == 2 ? [0, depth_rows] : [0]
      cdef = ClassicKit.definition(ctx.model, format('MZ Column %s D%d%s %s', p[:order], dia.round,
                                                     p[:pedestal] ? ' ped' : '', p[:material])) do |de|
        ClassicKit.build_column(ctx, de, p[:order], m, pedestal: p[:pedestal], fluted: p[:order] != 'tuscan',
                                                      entasis: true, material: p[:material])
      end
      yrows.each_with_index do |yy, ri|
        xs.each_with_index do |x, i|
          ClassicKit.inst(e, cdef, ClassicKit.tr(x, yy, st_h), format('Column %s%d', ri.zero? ? 'C' : 'B', i + 1))
        end
      end
      if p[:rows] == 2
        path = [[-ov, -rt], [span + ov, -rt], [span + ov, depth_rows + rt], [-ov, depth_rows + rt]]
        ent_depth = 2 * rt
        info = ClassicKit.build_entablature(ctx, e, path, z_cap, p[:order], m, ent_depth, p[:material], closed: true,
                                                                                                         triglyph_start: ov)
      else
        info = ClassicKit.build_entablature(ctx, e, [[-ov, -rt], [span + ov, -rt]], z_cap, p[:order], m, 2 * rt,
                                            p[:material], triglyph_start: ov, triglyph_pitch: axis / [(axis / (2.5 * m)).round, 1].max)
      end
      if p[:pediment]
        pitch = p[:pediment_pitch].positive? ? p[:pediment_pitch] : Math.atan(2.0 / 9) * 180 / Math::PI
        z_top = z_cap + info[:height]
        x0 = -ov - info[:projection]
        x1 = span + ov + info[:projection]
        half = (x1 - x0) / 2.0
        rise = half * Math.tan(pitch * Math::PI / 180)
        xm = (x0 + x1) / 2.0
        hc = o[:cornice] * m * 0.8
        ClassicKit.sub(e, 'Pediment', p[:material]) do |pe|
          ty = -rt + 0.04 * m
          tri = [[-ov, z_top], [span + ov, z_top], [xm, z_top + rise * (half - info[:projection]) / half]]
          ClassicKit.sub(pe, 'Tympanum') { |tg| Geo.xz_extrude(tg, tri, 2 * rt + (p[:rows] == 2 ? depth_rows : 0), ty) }
          rak = ClassicKit::Prof.new(0, 0).cyma_reversa(hc * 0.15, info[:projection] * 0.15).up(hc * 0.4)
                                  .out(info[:projection] * 0.55).up(hc * 0.2).cyma_recta(hc * 0.25, info[:projection] * 0.3)
                                  .up(hc * 0.05).close(-2 * rt)
          lw = [-ov, -rt, z_top]
          ap = [xm, -rt, z_top + rise * (half - info[:projection]) / half]
          rw = [span + ov, -rt, z_top]
          ClassicKit.sub(pe, 'Raking cornice') do |rg|
            Geo.sweep(rg, rak, [lw, ap, rw], closed: false)
            ClassicKit.soften(rg, 30)
          end
        end
        ctx.note(format('Pediment pitch %.1f deg (Vitruvius III.5.12: tympanum = 1/9 of the corona length ~ 12.5 deg).', pitch))
      end
    end
    Geo.place(g, p[:origin], p[:rotation])
    clear = axis - dia
    ctx.note(format('%d %s columns D%d at %d mm axis spacing (clear %.2f D, %s), order height %d mm to top of cornice.',
                    n * p[:rows], p[:order], dia.round, axis.round, clear / dia, p[:intercolumniation], (z_cap + info[:height]).round))
    ctx.warn('Intercolumniation wider than 3 D: stone architraves cannot span this; use a concealed RC/steel beam.') if clear > 3.05 * dia
    ctx.warn('Odd column count puts a column on the central axis - classical practice uses an even number.') if n.odd?
    ctx.track(g)
  end

  # ----------------------------------------------------------------------
  # arches, balustrades, quoins, niches
  # ----------------------------------------------------------------------
  module ClassicKit
    module_function

    # Intrados of an arch, springing at z = 0, centred on x = 0. Returns a
    # lambda s (0..1, left springing -> right springing) -> [x, z, nx, nz].
    def arch_curve(type, span, rise)
      r = span / 2.0
      case type
      when 'segmental'
        h = rise.positive? ? [rise, r].min : span / 4.0
        big = (span**2 / 4.0 + h**2) / (2 * h)
        zc = h - big
        al = Math.asin(r / big)
        lambda do |s|
          th = Math::PI / 2 + al - 2 * al * s
          [big * Math.cos(th), zc + big * Math.sin(th), Math.cos(th), Math.sin(th)]
        end
      when 'pointed'
        big = span
        cx = -r + big
        tha = Math.acos(-cx / big)
        left = lambda do |t|
          th = Math::PI + (tha - Math::PI) * t
          [cx + big * Math.cos(th), big * Math.sin(th), Math.cos(th), Math.sin(th)]
        end
        lambda do |s|
          if s <= 0.5
            left.call(s / 0.5)
          else
            x, z, nx, nz = left.call((1 - s) / 0.5)
            [-x, z, -nx, nz]
          end
        end
      else
        lambda do |s|
          th = Math::PI * (1 - s)
          [r * Math.cos(th), r * Math.sin(th), Math.cos(th), Math.sin(th)]
        end
      end
    end

    def arch_length(cf, n = 64)
      (0...n).sum do |i|
        a = cf.call(i.to_f / n)
        b = cf.call((i + 1).to_f / n)
        Math.hypot(b[0] - a[0], b[1] - a[1])
      end
    end

    # Ring sector polygon [[x, z]] between s0..s1 and radial offsets d0..d1.
    def arch_band(cf, s0, s1, d0, d1, n = 4, zoff = 0)
      inner = (0..n).map do |i|
        x, z, nx, nz = cf.call(s0 + (s1 - s0) * i.to_f / n)
        [x + nx * d0, zoff + z + nz * d0]
      end
      outer = (0..n).map do |i|
        x, z, nx, nz = cf.call(s0 + (s1 - s0) * i.to_f / n)
        [x + nx * d1, zoff + z + nz * d1]
      end
      dedupe(inner + outer.reverse)
    end

    BALUSTER_PROFILES = {
      'vase' => [[0.42, 0.10], [0.48, 0.12], [0.48, 0.14], [0.40, 0.16], [0.75, 0.25], [0.95, 0.36], [1.0, 0.42],
                 [0.95, 0.48], [0.75, 0.56], [0.5, 0.64], [0.33, 0.70], [0.30, 0.74], [0.36, 0.78], [0.5, 0.80],
                 [0.5, 0.84], [0.38, 0.86], [0.42, 0.90], [0.5, 0.92]],
      'double' => [[0.4, 0.10], [0.7, 0.16], [0.95, 0.24], [0.9, 0.32], [0.6, 0.40], [0.42, 0.46], [0.55, 0.49],
                   [0.55, 0.53], [0.42, 0.56], [0.6, 0.62], [0.9, 0.70], [0.95, 0.78], [0.7, 0.86], [0.4, 0.92]],
      'tuscan' => [[0.6, 0.10], [0.6, 0.14], [0.5, 0.16], [0.9, 0.35], [1.0, 0.45], [0.9, 0.55], [0.5, 0.75],
                   [0.42, 0.82], [0.55, 0.86], [0.55, 0.90], [0.45, 0.92]]
    }.freeze

    def baluster_def(model, style, hb, d, material)
      definition(model, format('MZ Baluster %s %dx%d', style, d.round, hb.round)) do |e|
        rr = d / 2.0
        prof = BALUSTER_PROFILES[style].map { |r, z| [r * rr, z * hb] }
        prof = [[0, prof.first[1]]] + prof + [[0, prof.last[1]]]
        sub(e, 'Baluster turned body', material) do |g|
          Geo.revolve(g, dedupe(prof), 0, 0, segments: 16)
          soften(g, 40)
        end
        sub(e, 'Baluster base block', material) { |g| Geo.raw_box(g, -rr * 0.9, -rr * 0.9, 0, rr * 1.8, rr * 1.8, 0.1 * hb) }
        sub(e, 'Baluster top block', material) { |g| Geo.raw_box(g, -rr * 0.9, -rr * 0.9, 0.92 * hb, rr * 1.8, rr * 1.8, 0.08 * hb) }
      end
    end
  end

  builder('arch',
          category: 'classical',
          description: 'Masonry arch in a wall face (front at local y=0, wall toward +Y): semicircular, segmental or ' \
                       'pointed, built from individual voussoirs with mortar joints, projecting keystone, moulded ' \
                       'imposts, piers/jambs and a stepped archivolt.',
          params: {
            origin: { type: :point, default: [0, 0, 0], desc: 'centre of the opening at floor level on the wall face, mm' },
            span: { type: :number, default: 1500, min: 300, desc: 'clear width at the springing, mm' },
            spring_height: { type: :number, default: 2200, min: 0, desc: 'floor to springing line, mm' },
            type: { type: :enum, values: %w[semicircular segmental pointed], default: 'semicircular' },
            rise: { type: :number, default: 0, min: 0, desc: 'segmental only; 0 = span/4' },
            ring_depth: { type: :number, default: 0, min: 0, desc: 'voussoir radial depth; 0 = span/7 (220-600)' },
            thickness: { type: :number, default: 300, min: 50, desc: 'wall depth covered, mm' },
            voussoirs: { type: :integer, default: 0, min: 0, desc: 'odd count; 0 = auto (~220 mm stones)' },
            keystone: { type: :boolean, default: true },
            keystone_projection: { type: :number, default: 40, min: 0 },
            imposts: { type: :boolean, default: true },
            piers: { type: :boolean, default: true },
            pier_width: { type: :number, default: 450, min: 100 },
            archivolt: { type: :boolean, default: true },
            joint: { type: :number, default: 5, min: 0, max: 20, desc: 'mortar joint, mm' },
            material: { type: :string, default: 'stone_limestone' },
            rotation: { type: :number, default: 0 }
          }) do |p, ctx|
    span = p[:span]
    cf = ClassicKit.arch_curve(p[:type], span, p[:rise])
    ring = p[:ring_depth].positive? ? p[:ring_depth] : (span / 7.0).clamp(220, 600)
    len = ClassicKit.arch_length(cf)
    n = p[:voussoirs].positive? ? p[:voussoirs] : (len / 220.0).round
    n += 1 if n.even?
    n = [n, 3].max
    gap = p[:joint] / len
    zs = p[:spring_height]
    imp_h = p[:imposts] ? [ring * 0.6, 120].max : 0
    th = p[:thickness]
    mat = p[:material]
    rise_top = cf.call(0.5)[1]
    g = Geo.group(ctx.entities, name: format('Arch %s %d', p[:type], span.round), tag: :facade) do |e|
      ClassicKit.sub(e, 'Voussoirs', mat) do |ve|
        n.times do |i|
          s0 = i.to_f / n + (i.zero? ? 0 : gap / 2)
          s1 = (i + 1).to_f / n - (i == n - 1 ? 0 : gap / 2)
          key = p[:keystone] && i == n / 2
          d1 = key ? ring * 1.22 : ring
          poly = ClassicKit.arch_band(cf, s0, s1, 0, d1, 4, zs)
          if key
            kp = p[:keystone_projection]
            ClassicKit.sub(ve, 'Keystone') { |kg| Geo.xz_extrude(kg, poly, th + kp, -kp) }
          else
            ClassicKit.sub(ve, "Voussoir #{i + 1}") { |vg| Geo.xz_extrude(vg, poly, th) }
          end
        end
      end
      if p[:archivolt]
        ClassicKit.sub(e, 'Archivolt fasciae', mat) do |ae|
          ClassicKit.sub(ae, 'Inner fascia') { |a| Geo.xz_extrude(a, ClassicKit.arch_band(cf, 0, 1, ring * 0.5, ring * 0.74, 40, zs), 14, -14) }
          ClassicKit.sub(ae, 'Outer fascia') { |a| Geo.xz_extrude(a, ClassicKit.arch_band(cf, 0, 1, ring * 0.76, ring, 40, zs), 26, -26) }
        end
      end
      r = span / 2.0
      pw = p[:pier_width]
      if p[:piers]
        ClassicKit.sub(e, 'Piers', mat) do |pe|
          [-1, 1].each do |sd|
            x0 = sd.negative? ? -r - pw : r
            ClassicKit.box_part(pe, x0, 0, 0, pw, th, zs - imp_h, name: sd.negative? ? 'Pier left' : 'Pier right')
          end
        end
      end
      if p[:imposts]
        ClassicKit.sub(e, 'Imposts', mat) do |ie|
          [-1, 1].each do |sd|
            x0 = sd.negative? ? -r - pw : r
            ClassicKit.box_part(ie, x0 - 30, -40, zs - imp_h * 0.45, pw + 30, th + 40, imp_h * 0.45, name: 'Impost slab')
            ClassicKit.box_part(ie, x0 - 15, -22, zs - imp_h * 0.75, pw + 15, th + 22, imp_h * 0.3, name: 'Impost ovolo band')
            ClassicKit.box_part(ie, x0, -8, zs - imp_h, pw, th + 8, imp_h * 0.25, name: 'Impost fillet')
          end
        end
      end
      ctx.note(format('%s arch span %d, rise %d, %d voussoirs (ring %d mm, joints %d mm), crown at %d mm above floor.',
                      p[:type].capitalize, span.round, rise_top.round, n, ring.round, p[:joint].round,
                      (zs + rise_top + ring).round))
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.warn('Cut the wall opening to the arch extrados; a masonry arch needs abutment (pier width >= span/4 rule of thumb) ' \
             'or a concealed RC lintel - confirm with the structural engineer.') if p[:pier_width] < span / 4.0
    ctx.track(g)
  end

  builder('balustrade',
          category: 'classical',
          description: 'Classical balustrade along a path: turned balusters (vase, double-bellied or Tuscan) as ' \
                       'components, bottom plinth rail, moulded top rail and square posts/pedestals at every corner ' \
                       'and at <= 3 m, spacing checked against the 100 mm sphere rule.',
          params: {
            path: { type: :array, default: [[0, 0], [4000, 0]], desc: '[[x,y],...] mm, centre line of the rail' },
            z: { type: :number, default: 0, desc: 'walking surface level, mm' },
            height: { type: :number, default: 1000, min: 600, desc: 'top of rail above walking surface' },
            style: { type: :enum, values: %w[vase double tuscan], default: 'vase' },
            post_spacing: { type: :number, default: 3000, min: 800 },
            child_safe: { type: :boolean, default: true },
            material: { type: :string, default: 'stone_limestone' }
          }) do |p, ctx|
    raise ArgumentError, 'path needs at least 2 points' if p[:path].size < 2

    lay = ctx.calc('balustrade_layout', length: 1000, height: p[:height], style: p[:style], child_safe: p[:child_safe])[:result]
    hb = lay[:baluster_height]
    d = lay[:baluster_diameter]
    plinth_h = lay[:plinth_height]
    rail_h = lay[:top_rail_height]
    ps = [d * 1.6, 200].max
    z0 = p[:z]
    mat = p[:material]
    bdef = ClassicKit.baluster_def(ctx.model, p[:style], hb, d, mat)
    total = 0
    posts = []
    g = Geo.group(ctx.entities, name: format('Balustrade %s H%d', p[:style], p[:height].round), tag: :facade) do |e|
      bal_g = ClassicKit.sub(e, 'Balusters')
      p[:path].each_cons(2) do |a, b|
        len = Geo.dist2(a, b)
        next if len < ps + d

        nsub = (len / p[:post_spacing]).ceil
        dx = (b[0] - a[0]) / len
        dy = (b[1] - a[1]) / len
        nsub.times do |k|
          s0 = len * k / nsub
          s1 = len * (k + 1) / nsub
          pa = [a[0] + dx * (s0 + ps / 2.0), a[1] + dy * (s0 + ps / 2.0), z0]
          pb = [a[0] + dx * (s1 - ps / 2.0), a[1] + dy * (s1 - ps / 2.0), z0]
          posts << [a[0] + dx * s0, a[1] + dy * s0]
          ClassicKit.bar(e, pa, pb, d * 1.15, plinth_h, name: 'Bottom rail (plinth)', material: mat)
          rw = d * 1.3
          rail = [[0.38, 0], [0.38, 0.12], [0.5, 0.28], [0.5, 0.7], [0.44, 0.85], [0.3, 1.0]].map { |y, zz| [y * rw, zz * rail_h] }
          rail_poly = ClassicKit.dedupe(rail + rail.reverse.map { |y, zz| [-y, zz] })
          ClassicKit.seg_extrude(e, rail_poly, [pa[0], pa[1], z0 + plinth_h + hb], [pb[0], pb[1], z0 + plinth_h + hb],
                                 name: 'Top rail', material: mat)
          clear = s1 - s0 - ps
          lay2 = ctx.calc('balustrade_layout', length: clear, height: p[:height], style: p[:style], child_safe: p[:child_safe])[:result]
          cnt = lay2[:baluster_count]
          pitch = cnt > 1 ? (clear - d) / (cnt - 1) : 0
          cnt.times do |i|
            s = s0 + ps / 2.0 + d / 2.0 + (cnt > 1 ? i * pitch : (clear - d) / 2.0)
            t = Geom::Transformation.axes(Units.pt(a[0] + dx * s, a[1] + dy * s, z0 + plinth_h),
                                          Geom::Vector3d.new(dx, dy, 0), Geom::Vector3d.new(-dy, dx, 0), ClassicKit::Z)
            bal_g.entities.add_instance(bdef, t)
            total += 1
          end
        end
      end
      posts << p[:path].last
      ClassicKit.sub(e, 'Posts (pedestals)', mat) do |pe|
        posts.each_with_index do |(x, y), i|
          ClassicKit.sub(pe, "Post #{i + 1}") do |po|
            ClassicKit.box_part(po, x - ps / 2.0 - 15, y - ps / 2.0 - 15, z0, ps + 30, ps + 30, plinth_h, name: 'Post base')
            ClassicKit.box_part(po, x - ps / 2.0, y - ps / 2.0, z0 + plinth_h, ps, ps, p[:height] - plinth_h - 50, name: 'Post die')
            ClassicKit.box_part(po, x - ps / 2.0 - 25, y - ps / 2.0 - 25, z0 + p[:height] - 50, ps + 50, ps + 50, 70, name: 'Post cap')
          end
        end
      end
    end
    ctx.note(format('%d balusters %s (D%d, H%d), %d posts %dx%d, rail top %d mm. Pitch ~%d mm. %s',
                    total, p[:style], d, hb, posts.size, ps.round, ps.round, p[:height].round, lay[:pitch].round,
                    p[:child_safe] ? 'Spacing set for the 100 mm sphere rule (IRC R312.1.3).' : 'Classical spacing (not child-safe).'))
    ctx.warn('Guard below 914 mm (IRC R312.1.2) - only acceptable as a low decorative parapet.') if p[:height] < 914
    ctx.track(g)
  end

  builder('quoins',
          category: 'classical',
          description: 'Rusticated corner stones (quoins) on an external building corner: alternating long and short ' \
                       'L-shaped stones, raised from the wall with recessed joints. Default corner = south-west ' \
                       '(building toward +X and +Y); rotate for other corners.',
          params: {
            origin: { type: :point, default: [0, 0, 0], desc: 'outer corner of the wall at the bottom of the quoins, mm' },
            height: { type: :number, default: 6000, min: 300 },
            course: { type: :number, default: 350, min: 150, desc: 'course height incl. joint' },
            long: { type: :number, default: 600, min: 150 },
            short: { type: :number, default: 350, min: 100 },
            projection: { type: :number, default: 25, min: 5, max: 100 },
            joint: { type: :number, default: 12, min: 0, max: 40 },
            rotation: { type: :number, default: 0, desc: '0 SW corner, 90 SE, 180 NE, 270 NW' },
            material: { type: :string, default: 'stone_limestone' }
          }) do |p, ctx|
    n = (p[:height] / p[:course]).floor
    pj = p[:projection]
    g = Geo.group(ctx.entities, name: format('Quoins %d courses', n), tag: :facade, material: p[:material]) do |e|
      n.times do |i|
        a, b = i.even? ? [p[:long], p[:short]] : [p[:short], p[:long]]
        poly = [[-pj, -pj], [a, -pj], [a, 0], [0, 0], [0, b], [-pj, b]]
        ClassicKit.sub(e, "Quoin #{i + 1}") { |q| Geo.extrude_up(q, poly, p[:course] - p[:joint], i * p[:course] + p[:joint] / 2.0) }
      end
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.note(format('%d quoin courses of %d mm, long %d / short %d, projection %d, joints %d mm (rule of thumb: ' \
                    'long = 2 x short, course = 1-1.5 brick/block courses).', n, p[:course].round, p[:long].round,
                    p[:short].round, pj.round, p[:joint].round))
    ctx.track(g)
  end

  builder('niche',
          category: 'classical',
          description: 'Classical round-headed niche lining for statues/vases: half-cylinder back, quarter-sphere ' \
                       'conch head, projecting sill and moulded surround with keystone. Cut a matching recess in the wall.',
          params: {
            origin: { type: :point, default: [0, 0, 0], desc: 'centre of the niche bottom on the wall face, mm' },
            width: { type: :number, default: 700, min: 200 },
            height: { type: :number, default: 1500, min: 300, desc: 'sill to crown of the head' },
            depth: { type: :number, default: 0, min: 0, desc: '0 = width/2 (true half-cylinder)' },
            sill_height: { type: :number, default: 900, min: 0, desc: 'floor to niche bottom' },
            surround: { type: :boolean, default: true },
            rotation: { type: :number, default: 0 },
            material: { type: :string, default: 'stucco_ornament' }
          }) do |p, ctx|
    r = p[:width] / 2.0
    dep = p[:depth].positive? ? p[:depth] : r
    ky = dep / r
    zs = p[:sill_height]
    spring = zs + [p[:height] - r, 50].max
    nseg = 12
    g = Geo.group(ctx.entities, name: format('Niche %dx%d', p[:width].round, p[:height].round), tag: :decor) do |e|
      ClassicKit.sub(e, 'Niche back (half cylinder)', p[:material]) do |be|
        ring = ->(zz) { (0..nseg).map { |j| t = Math::PI * j / nseg; [-r * Math.cos(t), r * Math.sin(t) * ky, zz] } }
        ClassicKit.loft(be, [ring.call(zs), ring.call(spring)], closed: false, caps: false)
        ClassicKit.soften(be, 40)
      end
      ClassicKit.sub(e, 'Conch (quarter sphere)', p[:material]) do |ce|
        rings = (0..6).map do |k|
          ph = Math::PI / 2 * k / 6
          rr = r * Math.cos(ph)
          (0..nseg).map { |j| t = Math::PI * j / nseg; [-rr * Math.cos(t), rr * Math.sin(t) * ky, spring + r * Math.sin(ph)] }
        end
        ClassicKit.loft(ce, rings, closed: false, caps: false)
        ClassicKit.soften(ce, 40)
      end
      ClassicKit.sub(e, 'Niche sill', 'stone_limestone') do |se|
        half = (0..nseg).map { |j| t = Math::PI * j / nseg; [-(r + 10) * Math.cos(t), (r + 10) * Math.sin(t) * ky] }
        Geo.extrude_up(se, ClassicKit.dedupe(half + [[r + 60, -50], [-(r + 60), -50]]), 50, zs - 50)
      end
      if p[:surround]
        cf = ClassicKit.arch_curve('semicircular', 2 * r, 0)
        ClassicKit.sub(e, 'Surround', p[:material]) do |su|
          ClassicKit.sub(su, 'Archivolt') { |a| Geo.xz_extrude(a, ClassicKit.arch_band(cf, 0, 1, 0, 90, 24, spring), 25, -25) }
          [-1, 1].each do |sd|
            x0 = sd.negative? ? -r - 90 : r
            ClassicKit.box_part(su, x0, -25, zs, 90, 25, spring - zs, name: 'Jamb band')
          end
          ClassicKit.sub(su, 'Keystone') { |k| Geo.xz_extrude(k, ClassicKit.arch_band(cf, 0.46, 0.54, 0, 130, 2, spring), 45, -45) }
        end
      end
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.note(format('Niche %dx%d, depth %d, sill at %d mm. Recess the wall by %d mm (or build it out as an aedicule).',
                    p[:width].round, p[:height].round, dep.round, zs.round, dep.round))
    ctx.track(g)
  end
end
