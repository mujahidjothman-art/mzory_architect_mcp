# frozen_string_literal: true

module MzoryArchitect
  # Soft, lived-in shapes for furniture: crowned cushions with piping, pinched scatter pillows, draped throws and
  # duvets with folds, curved and channelled backs, turned and fluted bases. Everything is computed here (no model
  # files, no extension needed). Millimetres; each piece stands on z = 0, centred on its footprint, front toward +Y.
  module SoftForm
    TAU = 2 * Math::PI
    R = RealKit

    # Small irregular waves: what keeps cloth from looking like plastic. Same seed, same cushion.
    class Ripple
      def initialize(rng, wave, amp, count = 5)
        @amp = amp / Math.sqrt(count)
        @waves = Array.new(count) do
          a = rng.rand * TAU
          k = TAU / (wave * (0.7 + rng.rand * 0.9))
          [Math.cos(a) * k, Math.sin(a) * k, rng.rand * TAU]
        end
      end

      def at(x, y)
        @amp * @waves.sum { |kx, ky, f| Math.sin(kx * x + ky * y + f) }
      end
    end

    module_function

    # One welded mesh. smooth: :all for cloth, or the largest angle (degrees) that is still shaded as one surface.
    # uv: one [along, across] in mm per vertex; without it SketchUp projects the image on every facet separately.
    def skin(ents, name, mat, verts, polys, smooth: :all, uv: nil)
      g = ents.add_group
      pm = Geom::PolygonMesh.new(verts.size, polys.size * 2)
      idx = verts.map { |v| pm.add_point(Units.pt(*v)) }
      image = uv && cloth_of(ents, mat)
      uv.each_with_index { |(a, b), i| pm.set_uv(idx[i], Geom::Point3d.new(Units.mm(a) / image[1], Units.mm(b) / image[2], 1), true) } if image
      polys.each do |q|
        i = q.map { |k| idx[k] }.uniq
        next if i.size < 3

        if i.size == 4
          pm.add_polygon(i[0], i[1], i[2])
          pm.add_polygon(i[0], i[2], i[3])
        else
          pm.add_polygon(*i)
        end
      end
      image ? g.entities.add_faces_from_mesh(pm, smooth == :all ? 12 : 0, image[0]) : g.entities.add_faces_from_mesh(pm, smooth == :all ? 12 : 0)
      R.smooth(g.entities, smooth) unless smooth == :all
      Geo.style(g, name: name, material: mat)
    end

    # [material, tile width, tile height] when the material has an image.
    def cloth_of(ents, mat)
      m = Materials.get(ents.model, mat)
      m && m.texture ? [m, m.texture.width.to_f, m.texture.height.to_f] : nil
    end

    # Unrolls a tube-like stack of rings: across = half-way round and back (no seam), along = distance between rings.
    def unroll(list, up: false)
      n = list[0].size
      along = [0.0]
      list.each_cons(2) { |a, b| along << along[-1] + (0...n).step([n / 6, 1].max).map { |i| dist(a[i], b[i]) }.max }
      round = [0.0]
      wide = list.max_by { |l| dist(l[0], l[n / 2]) }
      (1...n).each { |i| round << round[-1] + dist(wide[i], wide[i - 1]) }
      total = round[-1] + dist(wide[0], wide[-1])
      list.each_index.flat_map { |r| round.map { |q| c = q > total / 2 ? total - q : q; up ? [along[r], c] : [c, along[r]] } }
    end

    def dist(a, b)
      Math.sqrt((a[0] - b[0])**2 + (a[1] - b[1])**2 + (a[2] - b[2])**2)
    end

    # Closed skin through rings of equally many points; the ends are closed to a point (fan) or with one flat face.
    def rings(ents, name, mat, list, smooth: :all, caps: :fan, uv: nil)
      n = list[0].size
      verts = list.flatten(1)
      polys = []
      (list.size - 1).times do |r|
        n.times do |i|
          j = (i + 1) % n
          polys << [r * n + i, r * n + j, (r + 1) * n + j, (r + 1) * n + i]
        end
      end
      last = (list.size - 1) * n
      if caps == :flat
        polys << (0...n).to_a.reverse << (last...last + n).to_a
      elsif caps == :fan
        [[0, list[0]], [last, list[-1]]].each_with_index do |(at, ring), e|
          c = verts.size
          verts << mean(ring)
          uv << (0..1).map { |k| uv[at, n].sum { |q| q[k] } / n.to_f } if uv
          n.times { |i| polys << (e.zero? ? [at + (i + 1) % n, at + i, c] : [at + i, at + (i + 1) % n, c]) }
        end
      end
      skin(ents, name, mat, verts, polys, smooth: smooth, uv: uv)
    end

    def mean(pts)
      (0..2).map { |k| pts.sum { |q| q[k] } / pts.size.to_f }
    end

    # Rounded rectangle centred on 0, counter-clockwise, always the same number of points for the same counts.
    def outline(w, d, r, nx = 8, ny = 6, na = 5)
      hw = w / 2.0
      hd = d / 2.0
      r = [[r, hw - 0.5, hd - 0.5].min, 0.5].max
      cs = [[hw - r, hd - r, 0.0], [-hw + r, hd - r, 90.0], [-hw + r, -hd + r, 180.0], [hw - r, -hd + r, 270.0]]
      out = []
      cs.each_with_index do |(cx, cy, a0), i|
        (0..na).each { |k| a = (a0 + 90.0 * k / na) * Math::PI / 180; out << [cx + r * Math.cos(a), cy + r * Math.sin(a)] }
        nxt = cs[(i + 1) % 4]
        a1 = nxt[2] * Math::PI / 180
        from = out[-1]
        to = [nxt[0] + r * Math.cos(a1), nxt[1] + r * Math.sin(a1)]
        m = i.even? ? nx : ny
        (1...m).each { |k| t = k / m.to_f; out << [from[0] + (to[0] - from[0]) * t, from[1] + (to[1] - from[1]) * t] }
      end
      out
    end

    # Placing: lean back about X, turn in its own plane, turn about Z, then move.
    def pose(at, lean: 0, spin: 0, turn: 0)
      a, s, t = [lean, spin, turn].map { |v| v * Math::PI / 180 }
      lambda do |q|
        x, y, z = q
        x, y = x * Math.cos(s) - y * Math.sin(s), x * Math.sin(s) + y * Math.cos(s)
        y, z = y * Math.cos(a) - z * Math.sin(a), y * Math.sin(a) + z * Math.cos(a)
        x, y = x * Math.cos(t) - y * Math.sin(t), x * Math.sin(t) + y * Math.cos(t)
        [x + at[0], y + at[1], z + at[2]]
      end
    end

    # Box cushion lying flat (bottom at z = 0): rounded edges, bulging sides, crowned top, light creases.
    def cushion(ents, name, mat, w, d, h, at: [0, 0, 0], r: 45, edge: 35, crown: 18, belly: 6, crease: 3, seed: 1, piping: nil,
                pose_by: nil, under: 0)
      put = pose_by || pose(at)
      e = [edge, h / 2.0 - 1, w / 3.0, d / 3.0].min
      rip = Ripple.new(Random.new(seed), [w, d].min * 0.55, crease.to_f)
      nx = [(w / 90.0).round, 4].max
      ny = [(d / 90.0).round, 4].max
      half = [w, d].min / 2.0
      ring = lambda do |inset, z, top|
        rr = [r - inset, 4].max
        outline(w - 2 * inset, d - 2 * inset, rr, nx, ny).map do |x, y|
          f = [(1 - (2 * x / w)**2) * (1 - (2 * y / d)**2), 0].max
          lift = case top
                 when :top then crown * f**0.55 + rip.at(x, y) * [f * 3, 1].min
                 when :bottom then -under * f**0.55
                 else 0
                 end
          [x, y, z + lift]
        end
      end
      flat = [] # the same rings unfolded: the cover runs over the edge without a break
      deep = e * Math::PI / 2
      tall = [h - 2 * e, 0].max
      unfold = ->(out) { flat << outline(w - 2 * e + 2 * out, d - 2 * e + 2 * out, [r - e + out, 4].max, nx, ny) }
      [0.82, 0.45].each { |k| unfold.call(2 * deep + tall + (half - e) * k) }
      (0..4).each { |k| unfold.call(2 * deep + tall - deep * k / 4) }
      [0.25, 0.5, 0.75].each { |t| unfold.call(deep + tall * (1 - t)) } if h - 2 * e > 12
      (0..4).each { |k| unfold.call(deep * (1 - k / 4.0)) }
      [0.12, 0.28, 0.5, 0.74].each { |k| unfold.call(-(half - e) * k) }
      list = [0.82, 0.45].map { |k| ring.call(e + (half - e) * k, 0, :bottom) }
      list += (0..4).map { |k| a = Math::PI / 2 * k / 4; ring.call(e * (1 - Math.sin(a)), e * (1 - Math.cos(a)), k.zero? ? :bottom : nil) }
      list += [0.25, 0.5, 0.75].map { |t| ring.call(-belly * Math.sin(Math::PI * t), e + (h - 2 * e) * t, nil) } if h - 2 * e > 12
      list += (0..4).map { |k| a = Math::PI / 2 * k / 4; ring.call(e * (1 - Math.cos(a)), h - e * (1 - Math.sin(a)), k == 4 ? :top : nil) }
      list += [0.12, 0.28, 0.5, 0.74].map { |k| ring.call(e + (half - e) * k, h, :top) }
      rings(ents, name, mat, list.map { |l| l.map { |q| put.call(q) } }, uv: flat.flatten(1))
      return if piping.nil?

      off = e * (1 - Math.cos(Math::PI / 4)) - 2
      [h - off, off].each do |z|
        loop_pts = outline(w - 2 * off, d - 2 * off, [r - off, 6].max, nx, ny).map { |x, y| put.call([x, y, z]) }
        tube(ents, "#{name} piping", piping, loop_pts, 4.5, closed: true, sides: 6)
      end
    end

    # Scatter pillow standing in the XZ plane, bottom at z = 0, front toward +Y: pinched corners, a soft dent on top.
    def pillow(ents, name, mat, w, h, t, put, seed: 1, piping: nil, chop: 0.0, n: 14)
      rng = Random.new(seed)
      rip = Ripple.new(rng, w * 0.4, t * 0.03)
      tilt = (rng.rand - 0.5) * 0.12
      edge = lambda do |u, v| # the seam line: sides bow in, corners stay pointed
        [w / 2.0 * u * (1 - 0.055 * (1 - v * v)), h / 2.0 * v * (1 - 0.055 * (1 - u * u))]
      end
      drop = lambda { |u, v| chop * h * Math.exp(-((u - tilt) / 0.33)**2) * [(v + 0.1) / 1.1, 0].max**2 }
      surf = lambda do |u, v, s|
        x, z = edge.call(u, v)
        f = [(1 - u * u) * (1 - v * v), 0].max
        fat = t / 2.0 * f**0.42 * (1 + 0.18 * (1 - v) * 0.5)
        fat *= 1 - 0.30 * Math.exp(-((u - tilt) / 0.16)**2) * [(v + 0.2) / 1.2, 0].max if chop.positive?
        near = [u.abs, v.abs].min # creases run from the corners inward
        a = Math.atan2(1.02 - v.abs, 1.02 - u.abs)
        fat += t * 0.035 * Math.sin(a * 9 + seed) * near**3 * f**0.25
        [x, s * (fat + rip.at(x * s, z) * f), z + h / 2.0 - drop.call(u, v)]
      end
      us = (0..n).map { |i| -Math.cos(Math::PI * i / n) * 0.35 + (2.0 * i / n - 1) * 0.65 }
      verts = []
      uv = []
      id = {}
      [1, -1].each do |s|
        us.each_with_index do |v, j|
          us.each_with_index do |u, i|
            rim = i.zero? || j.zero? || i == n || j == n
            if s == -1 && rim then id[[s, i, j]] = id[[1, i, j]]
            else
              id[[s, i, j]] = verts.size
              verts << put.call(surf.call(u, v, s))
              uv << edge.call(u, v)
            end
          end
        end
      end
      polys = []
      n.times do |j|
        n.times do |i|
          q = [[i, j], [i + 1, j], [i + 1, j + 1], [i, j + 1]]
          polys << q.map { |a, b| id[[1, a, b]] }.reverse << q.map { |a, b| id[[-1, a, b]] }
        end
      end
      skin(ents, name, mat, verts, polys, uv: uv)
      return if piping.nil?

      rim = (0...n).map { |i| [us[i], -1.0] } + (0...n).map { |i| [1.0, us[i]] } +
            (0...n).map { |i| [-us[i], 1.0] } + (0...n).map { |i| [-1.0, -us[i]] }
      tube(ents, "#{name} piping", piping, rim.map { |u, v| put.call(surf.call(u, v, 1)) }, 4.0, closed: true, sides: 6)
    end

    # Round tube along points; r may be one radius or [first, last].
    def tube(ents, name, mat, path, r, closed: false, sides: 10, smooth: :all)
      r0, r1 = Array(r).size > 1 ? r : [r, r]
      n = path.size
      dirs = path.each_index.map do |i|
        a = closed ? path[(i - 1) % n] : path[[i - 1, 0].max]
        b = closed ? path[(i + 1) % n] : path[[i + 1, n - 1].min]
        unit(sub(b, a))
      end
      up = dirs[0][2].abs > 0.9 ? [1.0, 0.0, 0.0] : [0.0, 0.0, 1.0]
      list = path.each_with_index.map do |q, i|
        side = unit(cross(up, dirs[i]))
        up = unit(cross(dirs[i], side))
        rad = r0 + (r1 - r0) * i / [n - 1, 1].max
        (0...sides).map do |k|
          a = TAU * k / sides
          (0..2).map { |c| q[c] + rad * (side[c] * Math.cos(a) + up[c] * Math.sin(a)) }
        end
      end
      return rings(ents, name, mat, list, smooth: smooth, caps: :flat) unless closed

      verts = list.flatten(1)
      polys = []
      n.times do |i|
        sides.times do |k|
          a = i * sides + k
          b = i * sides + (k + 1) % sides
          c = ((i + 1) % n) * sides + (k + 1) % sides
          d = ((i + 1) % n) * sides + k
          polys << [a, b, c, d]
        end
      end
      skin(ents, name, mat, verts, polys, smooth: smooth)
    end

    def sub(a, b)
      [a[0] - b[0], a[1] - b[1], a[2] - b[2]]
    end

    def cross(a, b)
      [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]]
    end

    def unit(v)
      l = Math.sqrt(v.sum { |c| c * c })
      l < 1e-9 ? [0.0, 0.0, 1.0] : v.map { |c| c / l }
    end

    # Cloth with a real thickness over a grid: the block gives the outer surface for u, v in 0..1.
    def cloth(ents, name, mat, nu, nv, thick)
      g = (0..nv).map { |j| (0..nu).map { |i| yield(i / nu.to_f, j / nv.to_f) } }
      low = g.each_index.map do |j|
        g[j].each_index.map do |i|
          du = sub(g[j][[i + 1, nu].min], g[j][[i - 1, 0].max])
          dv = sub(g[[j + 1, nv].min][i], g[[j - 1, 0].max][i])
          m = unit(cross(du, dv))
          (0..2).map { |c| g[j][i][c] - m[c] * thick }
        end
      end
      m = nu + 1
      verts = g.flatten(1) + low.flatten(1)
      o = m * (nv + 1)
      at = ->(i, j) { j * m + i }
      polys = []
      nv.times do |j|
        nu.times do |i|
          q = [at[i, j], at[i + 1, j], at[i + 1, j + 1], at[i, j + 1]]
          polys << q << q.map { |k| k + o }.reverse
        end
      end
      rim = (0...nu).map { |i| [at[i, 0], at[i + 1, 0]] } + (0...nv).map { |j| [at[nu, j], at[nu, j + 1]] } +
            (0...nu).map { |i| [at[nu - i, nv], at[nu - i - 1, nv]] } + (0...nv).map { |j| [at[0, nv - j], at[0, nv - j - 1]] }
      rim.each { |a, b| polys << [a, a + o, b + o, b] }
      us = [0.0]
      (1..nu).each { |i| us << us[-1] + dist(g[nv / 2][i], g[nv / 2][i - 1]) }
      vs = [0.0]
      (1..nv).each { |j| vs << vs[-1] + dist(g[j][nu / 2], g[j - 1][nu / 2]) }
      flat = vs.flat_map { |b| us.map { |a| [a, b] } }
      skin(ents, name, mat, verts, polys, uv: flat + flat)
    end

    # Turned piece from [[radius, z], ...] (bottom to top), shaded smooth except at real corners.
    def turned(ents, name, mat, profile, at = [0, 0], sides = 48, smooth: 35)
      list = profile.map do |r, z|
        (0...sides).map { |k| a = TAU * k / sides; [at[0] + [r, 0.05].max * Math.cos(a), at[1] + [r, 0.05].max * Math.sin(a), z] }
      end
      rings(ents, name, mat, list, smooth: smooth, caps: :flat, uv: unroll(list, up: true))
    end

    # Upright column with half-round flutes; radius may change from bottom to top. stretch: [x, y] factors (oval).
    def fluted(ents, name, mat, r0, r1, z0, z1, count: 28, depth: nil, at: [0, 0], stretch: [1, 1])
      dep = depth || [r0, r1].max * Math::PI / count * 0.75
      ring = lambda do |r, z|
        (0...count * 6).map do |k|
          q = r - dep + dep * Math.sin(Math::PI * (k % 6) / 6.0)
          a = TAU * k / (count * 6)
          [at[0] + q * Math.cos(a) * stretch[0], at[1] + q * Math.sin(a) * stretch[1], z]
        end
      end
      list = (0..4).map { |i| t = i / 4.0; ring.call(r0 + (r1 - r0) * t, z0 + (z1 - z0) * t) }
      rings(ents, name, mat, list, smooth: 45, caps: :flat, uv: unroll(list, up: true))
    end

    # Flat top of any outline with softly rounded edges. shape: lambda(inset) -> points.
    def slab(ents, name, mat, shape, z, t, ease = 4)
      e = [ease, t / 2.0 - 0.5].min
      list = (0..3).map { |k| a = Math::PI / 2 * k / 3; shape.call(e * (1 - Math.sin(a))).map { |x, y| [x, y, z + e * (1 - Math.cos(a))] } }
      list += (0..3).map { |k| a = Math::PI / 2 * k / 3; shape.call(e * (1 - Math.cos(a))).map { |x, y| [x, y, z + t - e * (1 - Math.sin(a))] } }
      rings(ents, name, mat, list, smooth: 40, caps: :flat)
    end

    def ellipse(w, d, n = 72)
      ->(i) { (0...n).map { |k| a = TAU * k / n; [(w / 2.0 - i) * Math.cos(a), (d / 2.0 - i) * Math.sin(a)] } }
    end

    def rect(w, d, r)
      ->(i) { outline(w - 2 * i, d - 2 * i, [r - i, 1].max, 2, 2, 8) }
    end

    # Bar bent around a vertical axis. The block gives, for t in 0..1 along the arc, [r_in, r_out, z0, z1, corner, crown].
    def bent(ents, name, mat, centre, a0, a1, round, steps: 24, nx: 5, ny: 4)
      list = []
      loop_at = lambda do |t, push, shrink|
        ri, ro, z0, z1, c, crown = yield(t)
        k = [shrink, (ro - ri) / 2.0 - 1, (z1 - z0) / 2.0 - 1].min
        mid = (ri + ro) / 2.0
        a = a0 + (a1 - a0) * t + push / mid
        hw = (ro - ri) / 2.0
        outline(ro - ri - 2 * k, z1 - z0 - 2 * k, [c - k, 2].max, nx, ny).map do |u, v|
          lift = v.positive? ? crown.to_f * [1 - (u / hw)**2, 0].max * [v / ((z1 - z0) / 2.0), 0].max**4 : 0
          rad = mid + u
          [centre[0] + rad * Math.cos(a), centre[1] + rad * Math.sin(a), (z0 + z1) / 2.0 + v + lift]
        end
      end
      way = a1 > a0 ? 1 : -1
      ends = (0..4).map { |k| q = Math::PI / 2 * k / 5; [round * (1 - Math.cos(q)), round * (1 - Math.sin(q))] }
      ends.each { |push, shrink| list << loop_at.call(0.0, way * push, shrink) }
      ri, ro = yield(0.5)
      long = (a1 - a0).abs * (ri + ro) / 2
      (1...steps).each { |k| list << loop_at.call(k / steps.to_f, 0, 0) if (long * k / steps).between?(round, long - round) }
      ends.reverse_each { |push, shrink| list << loop_at.call(1.0, -way * push, shrink) }
      list.reverse! if way.positive?
      rings(ents, name, mat, list, uv: unroll(list))
    end

    # Short threads along a hem: [[point, direction], ...]
    def fringe(ents, mat, roots, len = 45)
      verts = []
      polys = []
      roots.each_with_index do |(q, dir), i|
        tip = (0..2).map { |c| q[c] + dir[c] * len * (0.85 + 0.15 * Math.sin(i * 2.3)) }
        tip[0] += 5 * Math.sin(i * 1.7)
        b = verts.size
        [[q, 3.2], [tip, 2.0]].each { |c, r| 3.times { |k| a = TAU * k / 3; verts << [c[0] + r * Math.cos(a), c[1] + r * Math.sin(a), c[2] + (dir[2].abs > 0.7 ? 0 : r * Math.sin(a))] } }
        3.times { |k| polys << [b + k, b + (k + 1) % 3, b + 3 + (k + 1) % 3, b + 3 + k] }
        polys << [b + 5, b + 4, b + 3]
      end
      skin(ents, 'Fringe', mat, verts, polys)
    end

    # Scales everything drawn so the piece has exactly the ordered size (only a few per cent).
    def fit(ents, w, d, h)
      b = Geom::BoundingBox.new
      ents.each { |e| b.add(e.bounds) }
      size = [b.max.x - b.min.x, b.max.y - b.min.y, b.max.z - b.min.z].map { |v| Units.to_mm(v) }
      want = [w, d, h]
      f = want.each_index.map { |i| want[i] && size[i] > 1 ? want[i] / size[i] : 1.0 }
      mid = [Units.to_mm(b.min.x) + size[0] / 2, Units.to_mm(b.min.y) + size[1] / 2, Units.to_mm(b.min.z)]
      t = Geom::Transformation.scaling(f[0], f[1], f[2]) * Geom::Transformation.translation(Geom::Vector3d.new(*mid.map { |v| Units.mm(-v) }))
      ents.transform_entities(t, ents.to_a)
      f
    end
  end

  # The pieces themselves.
  module Lifelike
    S = SoftForm
    LEG = 'walnut'
    METAL = 'brass_brushed'
    TYPES = %w[sofa loveseat armchair chaise pouf chair bed coffee_table side_table dining_table console desk
               floor_lamp plant chandelier pendant curtain mirror wall_art rug].freeze

    module_function

    # Draws the piece into ents. o: accent, seed, legs, metal, decor (true = things on the table), piping (true).
    def draw(ents, type, w, d, h, shape, mat, o)
      rng = Random.new(o[:seed])
      case type
      when 'sofa', 'loveseat', 'chaise'
        shape == 'rect' ? sofa(ents, w, d, h, mat, o, rng, type) : curved_sofa(ents, w, d, h, mat, o, rng)
      when 'armchair' then shape == 'rect' ? sofa(ents, w, d, h, mat, o, rng, type) : tub_chair(ents, w, d, h, mat, o, rng)
      when 'bed' then bed(ents, w, d, h, mat, o, rng)
      when 'curtain' then curtain(ents, w, d, h, mat, o, rng)
      else send(type, ents, w, d, h, shape, mat, o, rng)
      end
      S.fit(ents, w, d, type == 'bed' ? nil : h)
    end

    def trim(mat, o)
      o[:piping] ? mat : nil
    end

    # ---------------------------------------------------------------- seats

    def sofa(ents, w, d, h, mat, o, rng, type)
      arm = type == 'chaise' ? 0 : (w * 0.085).clamp(120, 215)
      seat = (h * 0.54).clamp(390, 450)
      foot = 95
      yb = -d / 2.0
      back = (d * 0.17).clamp(130, 175)
      inner = w - 2 * arm
      n = [(inner / 780.0).round, 1].max
      sw = inner / n
      S.cushion(ents, 'Base', mat, w - 24, d - 40, seat - 150 - foot, at: [0, -6, foot], r: 50, edge: 22, crown: 0, belly: 3, crease: 0)
      S.cushion(ents, 'Back frame', mat, w - 2 * arm + 30, back, h * 0.88 - foot - 40, at: [0, yb + back / 2, foot + 40], r: 45, edge: 55,
                crown: 8, crease: 1, seed: o[:seed] + 5)
      if arm.positive?
        [-1, 1].each do |s|
          S.cushion(ents, 'Arm', mat, arm, d - 8, h * 0.76 - foot + 12, at: [s * (w - arm) / 2.0, 0, foot - 12], r: arm * 0.42, edge: arm * 0.40,
                    crown: 10, belly: 7, crease: 2, seed: o[:seed] + 7 + s, piping: nil)
        end
      end
      deep = d - back - 34
      n.times do |i|
        x = -inner / 2.0 + sw * (i + 0.5)
        S.cushion(ents, 'Seat cushion', mat, sw - 5, deep, 165, at: [x, yb + back + 18 + deep / 2.0, seat - 160], r: 55, edge: 34, crown: 26,
                  belly: 9, crease: 5, seed: o[:seed] + 20 + i, piping: trim(mat, o))
        bh = h - seat + 25
        lean = 13 + rng.rand * 3
        put = S.pose([x + (rng.rand - 0.5) * 10, yb + back - 6, seat + 4 + bh / 2.0], lean: lean - 90, turn: (rng.rand - 0.5) * 3)
        S.cushion(ents, 'Back cushion', mat, sw - 14, bh, 120, r: 75, edge: 55, crown: 48, belly: 8, crease: 8, under: 6,
                  seed: o[:seed] + 40 + i, piping: trim(mat, o), pose_by: put)
      end
      scatter(ents, inner, yb + back + 250, seat + 16, h - seat, o, rng) if o[:pillows]
      feet(ents, w - 2 * 90, d - 2 * 90, foot + 14, o)
      throw_over_arm(ents, w, d, h * 0.76, arm, seat, o, rng) if o[:throw] && arm.positive?
    end

    def feet(ents, w, d, z, o)
      [[-1, -1], [1, -1], [1, 1], [-1, 1]].each do |sx, sy|
        S.tube(ents, 'Leg', o[:legs], [[sx * (w / 2.0 + 14), sy * (d / 2.0 + 14), 0], [sx * w / 2.0, sy * d / 2.0, z]], [11, 21], sides: 14)
      end
    end

    # Scatter pillows: bigger ones behind, smaller in front, none of them straight.
    def scatter(ents, inner, y, z, room, o, rng)
      big = [[room + 60, 480].min, 340].max
      list = if inner < 900 then [[0, 0.86, 0]]
             else [[-1, 1.0, 0], [-1, 0.80, 1], [1, 1.0, 2]] + (inner > 1900 ? [[1, 0.72, 3]] : [])
             end
      mats = [o[:accent], o[:accent2], o[:accent], o[:accent2]]
      list.each_with_index do |(side, k, m), i|
        s = big * k
        front = i.odd? ? 95 : 0
        x = side * (inner / 2.0 - s / 2.0 - 18 - (i.odd? ? 190 : 0))
        put = S.pose([x, y + front, z], lean: -(17 + rng.rand * 8), turn: -side * (8 + rng.rand * 12))
        S.pillow(ents, 'Scatter pillow', mats[m], s, s * (i == 3 ? 0.68 : 1.0), s * 0.36, put, seed: o[:seed] + 60 + i,
                 piping: o[:piping] ? mats[m] : nil, chop: i == 3 ? 0 : 0.05)
      end
    end

    def throw_over_arm(ents, w, d, top, arm, seat, o, rng)
      x0 = w / 2.0
      r = arm * 0.42
      path = [[x0 + 5, top - 330], [x0 + 6, top - 120], [x0 + 4, top - r]] +
             (1..5).map { |k| a = Math::PI / 2 * k / 5; [x0 - r + (r + 5) * Math.cos(a), top - r + (r + 8) * Math.sin(a)] } +
             (0..5).map { |k| a = Math::PI / 2 * (1 + k / 5.0); [x0 - arm + r + (r + 5) * Math.cos(a), top - r + (r + 8) * Math.sin(a)] } +
             [[x0 - arm - 5, seat + 60], [x0 - arm - 45, seat + 42], [x0 - arm - 150, seat + 45], [x0 - arm - 290, seat + 44]]
      dist = [0.0]
      path.each_cons(2) { |a, b| dist << dist[-1] + Math.hypot(b[0] - a[0], b[1] - a[1]) }
      rip = S::Ripple.new(rng, 150, 7)
      y0 = -d * 0.06
      wide = 430
      at = lambda do |t|
        s = t * dist[-1]
        i = [(dist.index { |v| v >= s } || dist.size - 1) - 1, 0].max
        q = (s - dist[i]) / [dist[i + 1] - dist[i], 1e-6].max
        (0..1).map { |c| path[i][c] + (path[i + 1][c] - path[i][c]) * q }
      end
      spot = lambda do |u, v|
        x, z = at.call(u)
        a = at.call([u + 0.02, 1].min)
        b = at.call([u - 0.02, 0].max)
        l = [Math.hypot(a[0] - b[0], a[1] - b[1]), 1e-6].max
        nx = (a[1] - b[1]) / l
        nz = -(a[0] - b[0]) / l
        off = 7 + (9 * (0.5 + 0.5 * Math.sin(v * 15 + u * 2)) + rip.at(u * 900, v * wide)).clamp(0, 22)
        [x + nx * off, y0 + (v - 0.5) * wide * (1 + 0.05 * Math.sin(u * 5)) + 14 * Math.sin(u * 4), z + nz * off]
      end
      S.cloth(ents, 'Throw', o[:throw_mat], 46, 30, 6) { |u, v| spot.call(u, v) }
      roots = (0..34).map { |k| [spot.call(0.0, 0.01 + 0.98 * k / 34.0), [0, 0, -1]] }
      S.fringe(ents, o[:throw_mat], roots, 55)
    end

    # Arc with the seats on its hollow side; chord = width, sagitta + seat = depth.
    def curve_for(w, d, s)
      lo = 0.12
      hi = 1.5
      40.times do
        a = (lo + hi) / 2
        r = w / (2 * Math.sin(a))
        (r - (r - s) * Math.cos(a)) > d ? hi = a : lo = a
      end
      [w / (2 * Math.sin(lo)), lo]
    end

    def curved_sofa(ents, w, d, h, mat, o, rng)
      s = [d * 0.80, 860].min
      r, half = curve_for(w, d, s)
      c = [0, -d / 2.0 + r]
      mid = -Math::PI / 2
      seat = (h * 0.55).clamp(390, 450)
      back = (s * 0.25).clamp(150, 230)
      low = h * 0.70
      st = [(half * r / 45).round, 24].max
      S.bent(ents, 'Plinth', o[:legs], c, mid - half * 0.94, mid + half * 0.94, 30, steps: st) { [r - s + 70, r - 60, 0, 70, 6, 0] }
      S.bent(ents, 'Base', mat, c, mid - half, mid + half, 90, steps: st) { [r - s + 18, r - 12, 60, seat - 130, 45, 0] }
      n = [(half * 2 * (r - s / 2) / 900).round, 1].max
      gap = 5.0 / (r - s / 2)
      n.times do |i|
        a0 = mid - half + 2 * half * i / n + gap / 2
        a1 = mid - half + 2 * half * (i + 1) / n - gap / 2
        S.bent(ents, 'Seat cushion', mat, c, a0, a1, i.zero? || i == n - 1 ? 70 : 38, steps: [st / n, 8].max, nx: 8) do |t|
          puff = 22 * Math.sin(Math::PI * t)**0.5
          [r - s, r - back + 30, seat - 140, seat - 14, 48, puff]
        end
      end
      rolls = o[:channels] ? [(half * 2 * r / 170).round, 5].max : 0
      steps = rolls.positive? ? rolls * 6 : st
      S.bent(ents, 'Back', mat, c, mid - half * 0.995, mid + half * 0.995, 85, steps: steps) do |t|
        e = Math.sin(Math::PI * t)**0.45
        puff = rolls.positive? ? 20 * Math.sin(Math::PI * ((t * rolls) % 1))**0.6 : 0
        [r - back - puff, r, 70, low + (h - low) * e, back * 0.46, 0]
      end
      return unless o[:pillows]

      [[-0.62, 1.0, 0], [-0.40, 0.74, 1], [0.66, 0.96, 0]].each_with_index do |(q, k, m), i|
        a = mid + half * q
        size = 440 * k
        rad = r - back - 95 - (i == 1 ? 70 : 0)
        put = S.pose([c[0] + rad * Math.cos(a), c[1] + rad * Math.sin(a), seat + 4], lean: -(16 + rng.rand * 6),
                                                                                  turn: (a - mid) * 180 / Math::PI + (rng.rand - 0.5) * 14)
        S.pillow(ents, 'Scatter pillow', [o[:accent], o[:accent2]][m], size, size, size * 0.36, put, seed: o[:seed] + 60 + i,
                                                                                                     piping: o[:piping] ? [o[:accent], o[:accent2]][m] : nil, chop: 0.05)
      end
    end

    # Barrel chair: one shell wraps round the seat.
    def tub_chair(ents, w, d, h, mat, o, rng)
      r = [w, d].min / 2.0
      wall = (r * 0.27).clamp(80, 120)
      seat = (h * 0.56).clamp(390, 440)
      S.turned(ents, 'Swivel foot', o[:metal], [[r * 0.62, 0], [r * 0.64, 6], [r * 0.62, 14], [r * 0.16, 24], [r * 0.14, 70]])
      open = 0.80 # radians left open on each side of the front
      rolls = o[:channels] ? 13 : 0
      steps = rolls.positive? ? rolls * 6 : 48
      S.bent(ents, 'Shell', mat, [0, 0], Math::PI / 2 + open, Math::PI * 2.5 - open, 55, steps: steps) do |t|
        e = Math.sin(Math::PI * t)**0.8
        puff = rolls.positive? ? 16 * Math.sin(Math::PI * ((t * rolls) % 1))**0.6 : 0
        [r - wall - puff, r, 70, seat + 130 + (h - seat - 130) * e, wall * 0.48, 0]
      end
      round_seat(ents, 'Seat base', mat, round_cushion((r - wall * 0.55) * 2, seat - 190, 70, 20, 0, o[:seed]))
      round_seat(ents, 'Seat cushion', mat, round_cushion((r - wall * 0.72) * 2, 140, seat - 125, 45, 26, o[:seed], 18))
      return unless o[:pillows]

      size = r * 1.0
      put = S.pose([0, -r + wall + 95, seat + 18], lean: -20, turn: (rng.rand - 0.5) * 10)
      S.pillow(ents, 'Scatter pillow', o[:accent], size, size * 0.62, size * 0.34, put, seed: o[:seed], piping: o[:piping] ? o[:accent] : nil)
    end

    def round_cushion(dia, h, z, edge, crown, seed, forward = 0)
      r = dia / 2.0
      e = [edge, h / 2.0 - 1].min
      rip = S::Ripple.new(Random.new(seed), r, crown * 0.12)
      prof = [[r - e - r * 0.5, 0], [r - e, 0]] + (1..4).map { |k| a = Math::PI / 2 * k / 4; [r - e + e * Math.sin(a), e * (1 - Math.cos(a))] } +
             [[r + 4, h / 2.0]] + (0..4).map { |k| a = Math::PI / 2 * k / 4; [r - e + e * Math.cos(a), h - e * (1 - Math.sin(a))] }
      list = prof.map { |q, y| (0...44).map { |k| a = S::TAU * k / 44; [q * Math.cos(a), q * Math.sin(a) + forward, z + y] } }
      list + [0.8, 0.55, 0.3, 0.1].map do |f|
        q = (r - e) * f
        (0...44).map { |k| a = S::TAU * k / 44; x = q * Math.cos(a); y = q * Math.sin(a); [x, y + forward, z + h + crown * (1 - f * f) + rip.at(x, y)] }
      end
    end

    def round_seat(ents, name, mat, list)
      reach = [0.0]
      list.reverse.each_cons(2) { |a, b| reach << reach[-1] + S.dist(a[0], b[0]) }
      flat = reach.reverse.flat_map { |q| (0...44).map { |k| a = S::TAU * k / 44; [(q + 20) * Math.cos(a), (q + 20) * Math.sin(a)] } }
      S.rings(ents, name, mat, list, uv: flat)
    end

    def pouf(ents, w, d, h, _shape, mat, o, _rng)
      S.turned(ents, 'Plinth', o[:legs], [[w * 0.40, 0], [w * 0.40, 40]])
      if o[:channels]
        S.fluted(ents, 'Channelled side', mat, w / 2.0, w / 2.0, 35, h - 60, count: 22, stretch: [1, d / w.to_f])
        round_seat(ents, 'Seat', mat, round_cushion(w + 4, 90, h - 100, 40, 14, o[:seed]))
      else
        round_seat(ents, 'Seat', mat, round_cushion(w, h - 55, 35, 60, 18, o[:seed]))
        S.tube(ents, 'Piping', mat, (0...44).map { |k| a = S::TAU * k / 44; [(w / 2.0 - 16) * Math.cos(a), (w / 2.0 - 16) * Math.sin(a), h - 34] }, 5, closed: true, sides: 6)
      end
    end

    # Dining chair: bowed padded back, crowned seat, splayed round legs.
    def chair(ents, w, d, h, shape, mat, o, _rng)
      seat = (h * 0.56).clamp(430, 480)
      S.cushion(ents, 'Seat', mat, w - 16, d - 60, 85, at: [0, 22, seat - 85], r: shape == 'rect' ? 70 : (d - 60) / 2.0, edge: 34, crown: 14, belly: 4,
                                                        crease: 2, seed: o[:seed], piping: trim(mat, o))
      r = w * 0.72
      c = [0, -d / 2.0 + r]
      half = Math.asin([(w / 2.0 - 4) / r, 1].min) * 0.98
      mid = -Math::PI / 2
      wrap = shape == 'rect' ? 0.0 : 0.30
      S.bent(ents, 'Back', mat, c, mid - half - wrap, mid + half + wrap, 30, steps: 28) do |t|
        e = Math.sin(Math::PI * t)**0.55
        [r - 52 - 6 * e, r, seat + 40 + 60 * (1 - e), h - 70 * (1 - e), 25, 0]
      end
      legs = [[-1, 1], [1, 1], [-1, -1], [1, -1]]
      legs.each do |sx, sy|
        top = [sx * (w / 2.0 - 70), sy.positive? ? d / 2.0 - 75 : -d / 2.0 + 85, seat - 60]
        foot = [sx * (w / 2.0 - 26), sy.positive? ? d / 2.0 - 32 : -d / 2.0 + 18, 0]
        S.tube(ents, 'Leg', o[:legs], [foot, top], [10, 18], sides: 14)
        next if sy.positive?

        a = mid + sx * half * 0.72
        S.tube(ents, 'Back post', o[:legs], [[top[0], top[1], seat - 40], [c[0] + (r - 26) * Math.cos(a), c[1] + (r - 26) * Math.sin(a), seat + 110]], [13, 11], sides: 12)
      end
    end

    # ---------------------------------------------------------------- bed

    def bed(ents, w, d, h, mat, o, rng)
      yb = -d / 2.0
      hb = 110
      top = [h * 0.5, 560].min.clamp(480, 620)
      base = 300
      rolls = [(w / 165.0).round, 6].max
      rw = w / rolls.to_f
      S.cushion(ents, 'Headboard back', mat, w, 55, h, at: [0, yb + 27, 0], r: 20, edge: 18, crown: 0, belly: 0, crease: 0)
      rolls.times do |i| # upholstered channels, crowned toward the room
        put = S.pose([-w / 2.0 + rw * (i + 0.5), yb + 48, (h - 12) / 2.0 + 130], lean: -90)
        S.cushion(ents, 'Headboard channel', mat, rw - 2, h - 270, 62, r: 30, edge: 28, crown: 12, belly: 2, crease: 1, seed: o[:seed] + i, pose_by: put)
      end
      len = d - hb
      S.cushion(ents, 'Bed base', mat, w - 10, len - 10, base - 60, at: [0, yb + hb + len / 2.0, 60], r: 40, edge: 22, crown: 0, belly: 2, crease: 0)
      S.slab(ents, 'Plinth', o[:legs], S.rect(w - 160, len - 160, 30), 0, 66, 3)
      mw = w - 60
      ml = len - 50
      my = yb + hb + 10 + ml / 2.0
      S.cushion(ents, 'Mattress', 'cotton_white', mw, ml, top - base + 8, at: [0, my, base - 8], r: 70, edge: 45, crown: 8, belly: 4, crease: 2, piping: 'cotton_white')
      duvet(ents, mw, ml, my, top, base, o, rng)
      pillows(ents, w, yb + hb, top, h, o, rng)
    end

    # Cloth lying on a box: whatever passes the edge falls with folds. reach: how far it hangs; foot: hangs at the end too.
    def lay(ents, name, mat, hx, y0, y1, yf, top, reach, o, puff:, thick:, foot:, nu: 46, nv: 46, lift: 0, fold: 1.0)
      rng = Random.new(o[:seed]) # every layer follows the same waves, so the lower one never shows through
      rip = S::Ripple.new(rng, 420, 11, 6)
      fine = S::Ripple.new(rng, 150, 4, 6)
      k1 = S::TAU / (190 + rng.rand * 60)
      phase = rng.rand * S::TAU
      len = y1 - y0 + (foot ? reach : 0)
      at = lambda do |u, v|
        x = (u - 0.5) * 2 * (hx + reach)
        y = y0 + v * len
        ox = [x.abs - hx, 0].max
        oy = foot ? [y - yf, 0].max : 0
        q = [ox, oy].max
        bx = x.clamp(-hx, hx)
        by = foot ? [y, yf].min : y
        e = [1 - (bx / hx)**2, 0].max**0.35
        wave = rip.at(bx, by) + fine.at(bx, by)
        if q < 1e-6
          hump = puff * e * (0.75 + 0.25 * Math.cos((by - y0) / 260.0)) + wave * [e * 1.5, 1].min
          [bx, by, top + lift + thick + [hump, -thick * 0.5].max]
        else
          dir = S.unit([ox * (x <=> 0), oy, 0])
          rr = 48.0 # the cloth turns over the mattress edge on this radius
          turn = [q / rr, Math::PI / 2].min
          out = rr * Math.sin(turn) * 0.62
          down = rr * (1 - Math.cos(turn)) + [q - rr * Math::PI / 2, 0].max
          along = ox > oy ? by : bx
          deep = [q / reach, 1].min
          folds = (14 * Math.sin(along * k1 + phase) + 9 * Math.sin(along * k1 * 2.3 + phase * 2)) * deep * fold
          push = out + 10 * deep + folds + thick + lift
          [bx + dir[0] * push, by + dir[1] * push, top + lift + thick - down + 6 * Math.sin(along * k1 * 0.5 + phase) * deep]
        end
      end
      S.cloth(ents, name, mat, nu, nv, thick) { |u, v| at.call(u, v) }
      at
    end

    def duvet(ents, mw, ml, my, top, base, o, _rng)
      y0 = my - ml / 2.0 + [ml * 0.30, 620].min
      yf = my + ml / 2.0 - 8
      reach = [top - base + 60, 300].min
      lay(ents, 'Duvet', o[:linen], mw / 2.0 - 6, y0, yf, yf, top, reach, o, puff: 42, thick: 22, foot: true)
      # the top of the duvet is folded back and shows its other side
      lay(ents, 'Duvet fold', o[:linen2], mw / 2.0 - 2, y0 - 30, y0 + 330, yf, top, reach - 30, o, puff: 44, thick: 26, foot: false, lift: 24, nv: 14, fold: 0.6)
      return unless o[:throw]

      a = my + ml * 0.14
      at = lay(ents, 'Throw', o[:throw_mat], mw / 2.0 + 2, a, a + 560, yf, top, reach + 40, o, puff: 42, thick: 8, foot: false, lift: 30, nu: 60, nv: 22, fold: 0.8)
      roots = [0.0, 1.0].flat_map { |u| (0..40).map { |k| [at.call(u, 0.01 + 0.98 * k / 40.0), [0, 0, -1]] } }
      S.fringe(ents, o[:throw_mat], roots, 50)
    end

    def pillows(ents, w, y, top, h, o, rng)
      n = w >= 1300 ? 2 : 1
      pw = [(w - 120.0) / n, 760].min
      n.times do |i|
        x = (i - (n - 1) / 2.0) * (pw + 20)
        [[o[:linen], pw, 480, 190, 118, 32], [o[:linen2], pw * 0.96, 450, 180, 262, 30]].each_with_index do |(m, pww, ph, pt, dy, lean), j|
          put = S.pose([x + (rng.rand - 0.5) * 14, y + dy, top + 6], lean: -lean - rng.rand * 5, turn: (rng.rand - 0.5) * 5)
          S.pillow(ents, 'Sleeping pillow', m, pww, [ph, h - top + 150].min, pt, put, seed: o[:seed] + 80 + i * 3 + j, chop: 0.03, n: 16)
        end
      end
      return unless o[:pillows]

      list = w >= 1300 ? [[-0.5, 450, 1.0, :accent], [0.5, 450, 1.0, :accent], [0, 560, 0.55, :accent2]] : [[0, 420, 1.0, :accent]]
      list.each_with_index do |(q, s, k, m), i|
        put = S.pose([q * 620, y + 405 + (k < 1 ? 95 : 0), top + 40], lean: -(33 + rng.rand * 6), turn: (rng.rand - 0.5) * 14)
        S.pillow(ents, 'Accent pillow', o[m], s, s * k, s * 0.34, put, seed: o[:seed] + 95 + i, piping: o[:piping] ? o[m] : nil, chop: k < 1 ? 0 : 0.05)
      end
    end

    # ---------------------------------------------------------------- tables

    def coffee_table(ents, w, d, h, shape, mat, o, rng)
      top = (h * 0.09).clamp(28, 45)
      if shape == 'rect'
        S.slab(ents, 'Top', mat, S.rect(w, d, 60), h - top, top, 9)
        [-1, 1].each { |s| S.fluted(ents, 'Fluted base', o[:base], d * 0.30, d * 0.30, 0, h - top, count: 26, at: [s * w * 0.27, 0]) }
      else
        S.slab(ents, 'Top', mat, S.ellipse(w, d), h - top, top, 10)
        S.fluted(ents, 'Fluted drum', o[:base], w * 0.40, w * 0.40, 22, h - top, count: 40, stretch: [1, d / w.to_f])
        S.slab(ents, 'Foot', o[:metal], S.ellipse(w * 0.74, d * 0.74), 0, 24, 4)
      end
      table_things(ents, [w, d].min * 0.5, h, o, rng) if o[:decor]
    end

    # Tray with a vase, books and a small bowl.
    def table_things(ents, room, z, o, _rng)
      k = [room / 420.0, 1.15].min
      S.slab(ents, 'Tray', o[:metal], S.rect(430 * k, 290 * k, 40), z, 14, 5)
      pale = ['#8C7B6B', '#D9CFC1', '#4F5A4F']
      hz = z + 14
      [[220, 160, 30, 4], [200, 145, 24, -7]].each_with_index do |(bw, bd, t, a), i|
        put = S.pose([-85 * k, 10, hz], turn: a)
        pages = S.outline((bw - 8) * k, (bd - 8) * k, 2, 2, 2, 2)
        cover = S.outline(bw * k, bd * k, 3, 2, 2, 2)
        S.rings(ents, 'Book pages', '#EFE9DC', [3, t - 3].map { |q| pages.map { |x, y| put.call([x, y, q]) } }, smooth: 30, caps: :flat)
        [0, t - 3].each { |q| S.rings(ents, 'Book cover', pale[i], [q, q + 3].map { |c| cover.map { |x, y| put.call([x, y, c]) } }, smooth: 30, caps: :flat) }
        hz += t
      end
      vase(ents, [105 * k, 25 * k], z + 14, 210 * k, '#E9E3D8', o)
      S.turned(ents, 'Bowl', '#68735B', [[18, z + 14], [26, z + 18], [52, z + 40], [56, z + 52], [53, z + 52], [40, z + 34], [0, z + 26]].map { |r, q| [r * k, q] }, [95 * k, -85 * k], 36)
    end

    def vase(ents, at, z, h, mat, o, stems: 7)
      prof = (0..16).map do |i|
        t = i / 16.0
        r = h * (0.17 + 0.17 * Math.sin(Math::PI * (t * 0.92 + 0.06))**1.4 - 0.15 * [t - 0.72, 0].max * 2)
        [r, z + h * t]
      end
      lip = prof[-1][0]
      S.turned(ents, 'Vase', mat, prof + [[lip - 5, z + h], [lip - 8, z + h * 0.9], [0, z + h * 0.88]], at, 36)
      rng = Random.new(o[:seed] + 3)
      stems.times do |i|
        a = i * 2.4
        lean = h * (0.28 + 0.3 * rng.rand)
        tip = [at[0] + lean * Math.cos(a), at[1] + lean * Math.sin(a), z + h * (1.9 + 0.5 * rng.rand)]
        path = (0..6).map { |k| t = k / 6.0; [at[0] + (tip[0] - at[0]) * t**1.8, at[1] + (tip[1] - at[1]) * t**1.8, z + h * 0.85 + (tip[2] - z - h * 0.85) * t] }
        S.tube(ents, 'Stem', '#7A6A4C', path, [1.8, 1.0], sides: 5)
        path[2..-1].each_with_index do |q, j|
          2.times { |s| leaf(ents, q, a + s * Math::PI + j * 1.1, 34 + 8 * rng.rand, 15, 0.35, '#6F7F5C') }
        end
      end
    end

    # One curved leaf from its root; a component, so hundreds of them stay light.
    def leaf(ents, root, heading, len, wide, rise, mat)
      defs = ents.model.definitions
      name = "MZ Leaf #{mat}"
      dn = defs[name]
      if dn.nil?
        dn = defs.add(name)
        rows = (0..7).map do |i|
          t = i / 7.0
          half = 0.5 * Math.sin(Math::PI * t**0.8)**0.8
          [-1, -0.5, 0, 0.5, 1].map { |s| [t, s * half, 0.16 * Math.sin(Math::PI * t) - 0.25 * t * t + 0.10 * (s * half * 2).abs] }
        end
        verts = rows.flatten(1).map { |x, y, z| [x * 100, y * 100, z * 100] }
        polys = (0...7).flat_map { |i| (0...4).map { |j| [i * 5 + j, (i + 1) * 5 + j, (i + 1) * 5 + j + 1, i * 5 + j + 1] } }
        S.skin(dn.entities, 'Leaf', mat, verts, polys)
      end
      t = Geom::Transformation.translation(Geom::Vector3d.new(*root.map { |v| Units.mm(v) })) *
          Geom::Transformation.rotation(Geom::Point3d.new(0, 0, 0), Geom::Vector3d.new(0, 0, 1), heading) *
          Geom::Transformation.rotation(Geom::Point3d.new(0, 0, 0), Geom::Vector3d.new(0, 1, 0), -rise) *
          Geom::Transformation.scaling(len / 100.0, wide / 100.0, len / 100.0)
      ents.add_instance(dn, t)
    end

    def side_table(ents, w, d, h, shape, mat, o, rng)
      top = 24
      S.slab(ents, 'Top', mat, shape == 'rect' ? S.rect(w, d, 30) : S.ellipse(w, d), h - top, top, 7)
      r = [w, d].min / 2.0
      S.turned(ents, 'Turned base', o[:base], [[r * 0.72, 0], [r * 0.74, 10], [r * 0.66, 34], [r * 0.30, h * 0.20], [r * 0.17, h * 0.42], [r * 0.15, h * 0.62], [r * 0.24, h * 0.82],
                                               [r * 0.46, h - top - 8], [r * 0.46, h - top]], [0, 0], 48)
      vase(ents, [r * 0.25, 0], h, 170, '#E9E3D8', o, stems: 5) if o[:decor] && rng
    end

    def dining_table(ents, w, d, h, shape, mat, o, _rng)
      top = 38
      if shape == 'rect'
        boat = lambda do |i| # long sides swell slightly toward the middle
          S.outline(w - 2 * i, d - 2 * i, [120 - i, 2].max, 14, 4, 8).map { |x, y| [x, y * (1 - 0.06 * (2 * x / w)**2)] }
        end
        S.slab(ents, 'Top', mat, boat, h - top, top, 14)
        [-1, 1].each do |s|
          S.fluted(ents, 'Fluted pedestal', o[:base], d * 0.27, d * 0.20, 26, h - top, count: 24, at: [s * w * 0.27, 0], stretch: [0.8, 1.15])
          S.slab(ents, 'Foot', o[:base], ->(i) { S.ellipse(d * 0.52, d * 0.68).call(i).map { |x, y| [x + s * w * 0.27, y] } }, 0, 28, 8)
        end
      else
        S.slab(ents, 'Top', mat, S.ellipse(w, d, 96), h - top, top, 14)
        S.fluted(ents, 'Fluted pedestal', o[:base], w * 0.24, w * 0.15, 28, h - top, count: 32, stretch: [1, d / w.to_f])
        S.slab(ents, 'Foot', o[:base], S.ellipse(w * 0.56, d * 0.56), 0, 30, 10)
      end
      return unless o[:decor]

      vase(ents, [0, 0], h, 230, '#E9E3D8', o, stems: 9)
    end

    def console(ents, w, d, h, _shape, mat, o, _rng)
      top = 32
      S.slab(ents, 'Top', mat, S.rect(w, d, [d / 2.0 - 2, 120].min), h - top, top, 8)
      r = d * 0.36
      [-1, 1].each { |s| S.fluted(ents, 'Fluted leg', o[:base], r, r, 0, h - top, count: 20, at: [s * (w / 2.0 - r - 70), 0]) }
      return unless o[:decor]

      vase(ents, [-w * 0.28, 0], h, 260, '#E9E3D8', o)
      S.turned(ents, 'Sculpture', o[:metal], [[40, h], [42, h + 12], [12, h + 26], [10, h + 60], [58, h + 110], [70, h + 160], [52, h + 215], [0, h + 232]], [w * 0.26, 0], 32)
    end

    def desk(ents, w, d, h, _shape, mat, o, _rng)
      top = 30
      S.slab(ents, 'Top', mat, S.rect(w, d, 25), h - top, top, 6)
      pw = [w * 0.28, 420].min
      x = w / 2.0 - pw / 2.0 - 30
      S.slab(ents, 'Drawer unit', mat, ->(i) { S.outline(pw - 2 * i, d - 90 - 2 * i, 8, 2, 2, 3).map { |a, b| [a + x, b] } }, 120, h - top - 120, 3)
      dh = (h - top - 120) / 3.0
      3.times do |i|
        z = 120 + dh * i + 4
        front = [[x - pw / 2 + 5, z], [x + pw / 2 - 5, z], [x + pw / 2 - 5, z + dh - 8], [x - pw / 2 + 5, z + dh - 8]]
        S.rings(ents, 'Drawer front', mat, [(d - 90) / 2.0, (d - 90) / 2.0 + 18].map { |y| front.map { |a, b| [a, y, b] } }.reverse, smooth: 20, caps: :flat)
        S.tube(ents, 'Handle', o[:metal], [[x - 60, (d - 90) / 2.0 + 40, z + dh - 45], [x + 60, (d - 90) / 2.0 + 40, z + dh - 45]], 5)
        [-50, 50].each { |q| S.tube(ents, 'Handle post', o[:metal], [[x + q, (d - 90) / 2.0 + 16, z + dh - 45], [x + q, (d - 90) / 2.0 + 42, z + dh - 45]], 4) }
      end
      [[-1, 1], [-1, -1]].each { |sx, sy| S.tube(ents, 'Leg', o[:legs], [[sx * (w / 2.0 - 40), sy * (d / 2.0 - 45), 0], [sx * (w / 2.0 - 70), sy * (d / 2.0 - 70), h - top]], [13, 22], sides: 14) }
      [-1, 1].each { |sy| S.tube(ents, 'Unit leg', o[:legs], [[x, sy * (d / 2.0 - 90), 0], [x, sy * (d / 2.0 - 90), 124]], [14, 20], sides: 14) }
    end

    # ---------------------------------------------------------------- lamps, plant, textiles, wall

    def floor_lamp(ents, w, _d, h, _shape, mat, o, _rng)
      r = w / 2.0
      S.turned(ents, 'Foot', o[:metal], [[r * 0.62, 0], [r * 0.64, 5], [r * 0.60, 16], [r * 0.10, 30], [12, 60]], [0, 0], 48)
      S.tube(ents, 'Stem', o[:metal], [[0, 0, 30], [0, 0, h - 150]], 10, sides: 16)
      hs = [h * 0.19, 330].min
      shade(ents, mat, r, r * 0.78, h - hs, h, o)
    end

    def shade(ents, mat, r0, r1, z0, z1, _o)
      S.turned(ents, 'Shade', mat, [[r0 - 3, z0], [r0, z0], [r1, z1], [r1 - 3, z1], [r0 - 3, z0 + 1]], [0, 0], 56)
      [[r0, z0], [r1, z1]].each { |r, z| S.tube(ents, 'Shade trim', mat, (0...48).map { |k| a = S::TAU * k / 48; [r * Math.cos(a), r * Math.sin(a), z] }, 3.5, closed: true, sides: 6) }
      S.turned(ents, 'Bulb', 'light_warm_glow', (0..10).map { |i| a = Math::PI * i / 10; [32 * Math.sin(a), (z0 + z1) / 2 - 32 * Math.cos(a)] }, [0, 0], 20)
    end

    # Fiddle-leaf fig: crooked stems, big leaves spiralling up, woven-look pot.
    def plant(ents, w, _d, h, _shape, mat, o, rng)
      ph = (h * 0.24).clamp(160, 420)
      pr = [w * 0.27, ph * 0.62].min
      S.fluted(ents, 'Pot', o[:accent], pr * 0.82, pr, 0, ph, count: 26, depth: 5)
      S.turned(ents, 'Pot rim', o[:accent], [[pr - 4, ph - 36], [pr + 3, ph - 4], [pr + 5, ph + 8], [pr - 8, ph + 8], [pr - 10, ph - 30], [0, ph - 30]], [0, 0], 40)
      S.turned(ents, 'Soil', 'soil', [[0, ph - 26], [pr - 12, ph - 24], [pr * 0.5, ph - 12], [0, ph - 10]], [0, 0], 24)
      3.times do |s|
        a0 = s * 2.1 + 0.4
        tall = (h - ph) * [0.96, 0.78, 0.62][s]
        sway = w * [0.07, 0.17, 0.19][s]
        path = (0..9).map do |k|
          t = k / 9.0
          [sway * t * Math.cos(a0) + 12 * Math.sin(t * 7 + s), sway * t * Math.sin(a0) + 12 * Math.cos(t * 6 + s), ph - 25 + tall * t]
        end
        S.tube(ents, 'Stem', 'bark', path, [13 - 2 * s, 5], sides: 8)
        count = [20, 15, 12][s]
        count.times do |i|
          t = 0.26 + 0.74 * i / count.to_f
          q = path[[(t * 9).floor, 8].min]
          q2 = path[[(t * 9).floor + 1, 9].min]
          f = (t * 9) % 1
          root = (0..2).map { |c| q[c] + (q2[c] - q[c]) * f }
          len = w * (0.40 - 0.13 * t) * (0.85 + 0.3 * rng.rand)
          leaf(ents, root, i * 2.39996 + a0, len, len * 0.62, 0.25 + 0.75 * t + 0.2 * rng.rand, mat)
        end
      end
    end

    # Cluster of mouth-blown glass discs on thin rods.
    def chandelier(ents, w, d, h, _shape, mat, o, _rng)
      S.slab(ents, 'Canopy', o[:metal], S.ellipse(w * 0.74, d * 0.74), h - 26, 26, 6)
      n = 15
      r = [w, d].min * 0.16
      n.times do |i|
        a = i < 4 ? i * Math::PI / 2 : i * 2.399963
        q = i < 4 ? 1.0 : 0.82 * Math.sqrt((i - 3.5) / (n - 4))
        x = (w / 2.0 - r) * q * Math.cos(a)
        y = (d / 2.0 - r) * q * Math.sin(a)
        z = h * (0.03 + 0.55 * ((i * 7) % n) / n)
        S.tube(ents, 'Rod', o[:metal], [[x, y, z + 22], [x, y, h - 24]], 2.2, sides: 6)
        S.turned(ents, 'Glass disc', mat, [[0, z + 4], [r * 0.5, z + 1], [r * 0.9, z + 3], [r, z + 11], [r * 0.92, z + 18], [r * 0.5, z + 12], [r * 0.16, z + 14], [0, z + 16]], [x, y], 32)
        S.turned(ents, 'Cap', o[:metal], [[14, z + 12], [14, z + 24], [4, z + 34], [0, z + 34]], [x, y], 16)
      end
    end

    def pendant(ents, w, _d, h, _shape, mat, o, _rng)
      r = w / 2.0
      hs = [h * 0.45, r * 1.1].min
      S.turned(ents, 'Canopy', o[:metal], [[55, h - 22], [58, h - 10], [58, h], [0, h]], [0, 0], 32)
      S.tube(ents, 'Cord', 'rubber_black', [[0, 0, hs + 40], [0, 0, h - 20]], 3, sides: 8)
      dome = (0..12).map { |i| a = Math::PI / 2 * i / 12; [r * Math.cos(a)**0.8, hs * Math.sin(a)] }
      inner = dome.reverse.map { |q, z| [[q - 4, 0].max, [z - 4, 0].max] }
      S.turned(ents, 'Shade', mat, dome + inner[1..-1], [0, 0], 64)
      S.turned(ents, 'Neck', o[:metal], [[26, hs - 6], [26, hs + 24], [12, hs + 44], [0, hs + 44]], [0, 0], 24)
      S.turned(ents, 'Bulb', 'light_warm_glow', (0..10).map { |i| a = Math::PI * i / 10; [38 * Math.sin(a), hs * 0.42 - 38 * Math.cos(a)] }, [0, 0], 24)
    end

    # Two panels with uneven pleats. They really hang: wall plates and arms carry the rail, rings run on the rail and a
    # clip under every ring holds the heading of the cloth.
    def curtain(ents, w, d, h, mat, o, rng)
      wall = -d / 2.0
      zr = h - 40
      S.tube(ents, 'Rail', o[:metal], [[-w / 2.0 + 25, 0, zr], [w / 2.0 - 25, 0, zr]], 12, sides: 16)
      [-1, 1].each { |s| S.turned(ents, 'Finial', o[:metal], (0..8).map { |i| a = Math::PI * i / 8; [24 * Math.sin(a), zr - 24 * Math.cos(a)] }, [s * (w / 2.0 - 24), 0], 20) }
      spans = [(w / 1600.0).ceil, 1].max
      (0..spans).each { |i| bracket(ents, -w / 2.0 + 70 + (w - 140) * i / spans, wall, zr, o[:metal]) }
      open = o[:closed] ? 0.5 : 0.30
      amp = d * 0.34
      top = zr - 30
      [-1, 1].each do |s|
        pw = w * open - 30
        n = [(pw / 95.0).round, 3].max
        jit = Array.new(n * 2 + 3) { (rng.rand - 0.5) * 0.55 }
        rip = S::Ripple.new(rng, 700, 10)
        across = ->(q, v) { s * (w / 2.0 - 30 - q / n.to_f * pw * (0.94 + 0.06 * v) - 9 * Math.sin(q * 2.2 + 1) * v) }
        S.cloth(ents, 'Curtain', mat, n * 10, 14, 2) do |u, v|
          u = 1 - u if s.positive? # same face of the cloth toward the room on both sides
          q = u * n
          j = jit[q.floor] + (jit[q.floor + 1] - jit[q.floor]) * (q % 1)
          y = amp * (0.45 + 0.55 * v**0.4) * Math.sin(S::TAU * (q + j * v)) * (0.8 + 0.2 * Math.sin(q * 1.3)) + rip.at(u * pw, v * h) * v
          [across.call(q, v), y, top - v * (top - 8)]
        end
        (0..n).each { |k| ring_and_clip(ents, across.call(k, 0), zr, top, o[:metal]) }
      end
    end

    def bracket(ents, x, wall, zr, mat)
      plate = ->(y, r) { (0...24).map { |k| a = S::TAU * k / 24; [x + r * Math.cos(a), y, zr + r * Math.sin(a)] } }
      S.rings(ents, 'Wall plate', mat, [plate.call(wall, 30), plate.call(wall + 5, 30), plate.call(wall + 8, 26)].reverse, smooth: 35, caps: :flat)
      S.tube(ents, 'Bracket arm', mat, [[x, wall + 4, zr], [x, 0, zr]], 8, sides: 12)
      S.tube(ents, 'Bracket cup', mat, [[x - 9, 0, zr], [x + 9, 0, zr]], 17, sides: 16)
    end

    # The ring lies on top of the rail (radius 12); its clip grips the cloth.
    def ring_and_clip(ents, x, zr, top, mat)
      r = 18.0
      c = zr + 12 - (r - 2.2)
      S.tube(ents, 'Ring', mat, (0...20).map { |k| a = S::TAU * k / 20; [x, r * Math.cos(a), c + r * Math.sin(a)] }, 2.2, closed: true, sides: 6)
      S.tube(ents, 'Clip', mat, [[x, 0, c - r + 1], [x, 0, top - 14]], 3.2, sides: 6)
    end

    def mirror(ents, w, d, h, shape, _mat, o, _rng)
      face = lambda do |i| # arched top, or the plain outline
        if shape == 'rect'
          hw = w / 2.0 - i
          spring = h - w / 2.0
          [[hw, i]] + (0..28).map { |k| a = Math::PI * k / 28; [hw * Math.cos(a), spring + hw * Math.sin(a)] } + [[-hw, i]]
        else S.ellipse(w, h).call(i).map { |x, z| [x, z + h / 2.0] }
        end
      end
      up = ->(y, i) { face.call(i).map { |x, z| [x, y, z] } }
      S.rings(ents, 'Frame', o[:metal], [up.call(-d / 2.0, 26), up.call(-d / 2.0, 0), up.call(d / 2.0 - 5, 0), up.call(d / 2.0, 5), up.call(d / 2.0, 18), up.call(d / 2.0 - 8, 26)].reverse, smooth: 35, caps: :none)
      S.rings(ents, 'Glass', 'mirror', [up.call(-d / 2.0 + 2, 24), up.call(d / 2.0 - 9, 24)].reverse, smooth: 30, caps: :flat)
    end

    # Framed abstract: overlapping soft shapes on paper behind a wide mount.
    def wall_art(ents, w, d, h, _shape, mat, o, rng)
      box = ->(y, i) { [[w / 2.0 - i, i], [w / 2.0 - i, h - i], [-w / 2.0 + i, h - i], [-w / 2.0 + i, i]].map { |x, z| [x, y, z] } }
      S.rings(ents, 'Frame', o[:legs], [box.call(-d / 2.0, 20), box.call(-d / 2.0, 0), box.call(d / 2.0 - 2, 0), box.call(d / 2.0, 2), box.call(d / 2.0, 20), box.call(d / 2.0 - 10, 22)].reverse, smooth: 20, caps: :none)
      S.rings(ents, 'Mount', '#F4F0E6', [box.call(-d / 2.0 + 2, 20), box.call(d / 2.0 - 12, 20)].reverse, smooth: 20, caps: :flat)
      m = [w, h].min
      tones = [mat, o[:accent], '#D8C3A5', '#3B3F45']
      [[-0.10, 0.60, 0.27], [0.13, 0.46, 0.22], [-0.04, 0.34, 0.17], [0.17, 0.68, 0.08]].each_with_index do |(cx, cz, r), i|
        f = Array.new(3) { rng.rand * 6 }
        blob = (0...56).map do |k|
          a = S::TAU * k / 56
          q = m * r * (1 + 0.16 * Math.sin(2 * a + f[0]) + 0.09 * Math.sin(3 * a + f[1]))
          [cx * w + q * Math.cos(a), cz * h + q * 1.15 * Math.sin(a)]
        end
        y = d / 2.0 - 11.5 + i * 0.6
        S.rings(ents, 'Painted shape', tones[i], [y, y + 0.5].map { |c| blob.map { |x, z| [x, c, z] } }.reverse, smooth: 20, caps: :flat)
      end
    end

    # Thick pile with a soft edge, an inset band and fringed ends.
    def rug(ents, w, d, h, shape, mat, o, _rng)
      t = [h, 10].max
      outer = shape == 'rect' ? S.rect(w, d, 12) : S.ellipse(w, d, 96)
      S.slab(ents, 'Pile', mat, outer, 0, t, t * 0.45)
      band = [[w, d].min * 0.06, 60].max
      ring = ->(i) { outer.call(band + i) }
      S.slab(ents, 'Band', o[:accent], ring, t - 1, 2.2, 1)
      S.slab(ents, 'Field', mat, ->(i) { outer.call(band * 1.35 + i) }, t, 2.4, 1)
      return unless shape == 'rect'

      n = (d / 26).floor
      roots = [-1, 1].flat_map { |s| (0..n).map { |k| [[s * (w / 2.0 - 8), (k / n.to_f - 0.5) * (d - 30), t * 0.4], [s, 0, -0.06]] } }
      S.fringe(ents, o[:fringe], roots, 60)
    end
  end

  builder('lifelike_furniture',
          category: 'furniture',
          description: 'Realistic, computed furniture: soft crowned cushions with piping, pinched scatter pillows, draped throws and duvets with ' \
                       'folds, curved and channelled backs, fluted and turned bases, real leaves. shape round = curved sofa, barrel armchair, ' \
                       'round table; rect = straight. Position = centre of the footprint, rotation 0 = front toward +Y. Cloth colours: ' \
                       "materials like 'velvet #2F4F3F', 'boucle #EDE6DA', 'linen #D8CDBA', 'leather #8A5A3C', 'knit #C9B79C'.",
          params: {
            type: { type: :enum, values: Lifelike::TYPES, default: 'sofa' },
            origin: { type: :point, default: [0, 0, 0], desc: 'centre of the footprint on the floor' },
            rotation: { type: :number, default: 0, desc: 'deg CCW; 0 = front toward +Y' },
            size: { type: :array, default: [2400, 980, 800], desc: '[width, depth, height] mm' },
            shape: { type: :enum, values: %w[rect round oval], default: 'rect' },
            material: { type: :string, default: 'boucle #E9E1D3', desc: 'main cloth, top or leaf colour' },
            accent_material: { type: :string, default: 'velvet #6E7B5E', desc: 'first pillow colour, pot, rug band' },
            accent2_material: { type: :string, default: 'linen #C7A27C', desc: 'second pillow colour' },
            throw_material: { type: :string, default: 'knit #C9B79C' },
            base_material: { type: :string, default: 'walnut', desc: 'table base' },
            leg_material: { type: :string, default: 'walnut' },
            metal: { type: :string, default: 'brass_brushed' },
            channels: { type: :boolean, default: false, desc: 'channel-tufted back (curved sofa, barrel chair, pouf)' },
            piping: { type: :boolean, default: true },
            pillows: { type: :boolean, default: true },
            throw: { type: :boolean, default: true, desc: 'folded blanket on sofa arm or bed' },
            decor: { type: :boolean, default: true, desc: 'vase, books and tray on tables' },
            closed: { type: :boolean, default: false, desc: 'curtain: closed' },
            attach: { type: :boolean, default: true, desc: 'lamps reach up to the ceiling, curtains, mirrors and pictures move to ' \
                                                          'the wall behind, the rest stands on the floor or rug below' },
            seed: { type: :integer, default: 7, desc: 'another number = other folds and pillow angles' }
          }) do |p, ctx|
    w, d, h = p[:size].map { |v| Float(v) }
    raise ArgumentError, 'lifelike_furniture.size must be [width, depth, height] > 0 in mm' unless h && [w, d, h].all?(&:positive?)

    origin = p[:origin]
    if p[:attach] && ctx.entities == ctx.model.active_entities # inside another piece the caller has already placed it
      origin, h, remark = Support.settle(ctx.model, p[:type], [w, d, h], origin, p[:rotation])
      ctx.warn(remark) if remark
    end
    mats = { accent: p[:accent_material], accent2: p[:accent2_material], throw_mat: p[:throw_material], base: p[:base_material],
             legs: p[:leg_material], metal: p[:metal] }
    ([p[:material]] + mats.values).each { |m| ctx.mat(m) } # unknown material: fail before drawing anything
    o = mats.merge(seed: p[:seed], channels: p[:channels], piping: p[:piping], pillows: p[:pillows], throw: p[:throw], decor: p[:decor],
                   closed: p[:closed], linen: 'cotton #F3F0E9', linen2: 'cotton #E4DACB', fringe: 'cotton #E8DFCF')
    key = [p[:type], w.round, d.round, h.round, p[:shape], p[:material], o].inspect.sum(32)
    name = format('MZ %s %dx%dx%d %08X', p[:type], w, d, h, key & 0xFFFFFFFF)
    dn = ctx.model.definitions[name]
    if dn.nil?
      dn = ctx.model.definitions.add(name)
      Lifelike.draw(dn.entities, p[:type], w, d, h, p[:shape], p[:material], o)
    end
    piece = ctx.entities.add_instance(dn, Geom::Transformation.new)
    piece.name = format('%s %dx%dx%d', p[:type].tr('_', ' ').capitalize, w, d, h)
    piece.layer = ctx.tag(DnaFurniture.tag(p[:type]))
    Geo.place(piece, origin, p[:rotation])
    ctx.track(piece)
  end
end
