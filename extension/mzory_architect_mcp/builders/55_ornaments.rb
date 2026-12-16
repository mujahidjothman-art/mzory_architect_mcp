# frozen_string_literal: true

module MzoryArchitect
  # Facade / ceiling / column ornament:
  #   * ORN_PROFILES - a library of moulding profiles (EPS / GRC / gypsum / stone), u = projection from the wall,
  #     v = height (or width for frames), mm at scale 1.
  #   * sweep_moulding - Follow Me of any profile along a facade path, around rectangular / arched / round /
  #     elliptical openings (frames), or as a ring round a column.
  #   * relief_ornament - carved-looking bas-relief motifs (rosette, bird, wings, acanthus, shell, scroll,
  #     garland, laurel wreath, cartouche, fleur-de-lis, 8-point star, keystone): every petal, feather and leaf is
  #     its own pillow-shaped smooth mesh rising from the wall, layered so the inner parts stand proud.
  module OrnamentKit
    module_function

    def arc(cx, cz, r, a0, a1, n)
      Geo.arc(cx, cz, r, a0, a1, n)
    end

    # S-curve (cyma) from p to q: concave then convex (or the reverse).
    def cyma(p, q, n = 6, recta: true)
      (1..2 * n).map do |i|
        t = i.to_f / (2 * n)
        s = recta ? (1 - Math.cos(Math::PI * t)) / 2 : t + 0.18 * Math.sin(2 * Math::PI * t)
        [p[0] + (q[0] - p[0]) * s, p[1] + (q[1] - p[1]) * t]
      end
    end

    def clean(pts)
      out = []
      pts.each { |q| out << q unless out.any? && Geo.dist2(out.last, q) < 0.5 }
      out.pop if out.size > 2 && Geo.dist2(out.first, out.last) < 0.5
      out
    end

    def profiles
      @profiles ||= {
        'crown_cornice' => FacadeGeo.classical_cornice(1.0),
        'step_cornice' => [[0, 0], [40, 0], [40, 60], [80, 60], [80, 120], [130, 120], [130, 180], [0, 180]],
        'ogee' => clean([[0, 0], [20, 0], [20, 15]] + cyma([20, 15], [120, 135]) + [[120, 150], [0, 150]]),
        'cyma_reversa' => clean([[0, 0], [100, 0], [100, 15]] + cyma([100, 15], [20, 120], recta: true) + [[20, 135], [0, 135]]),
        'cove' => clean([[0, 0], [10, 0]] + arc(100, 0, 90, 180, 90, 8).drop(1) + [[100, 100], [0, 100]]),
        'ovolo' => clean([[0, 0], [70, 0]] + arc(0, 0, 70, 0, 90, 8).drop(1)),
        'torus' => clean([[0, 0], [10, 0]] + arc(10, 30, 30, -90, 90, 10).drop(1) + [[0, 60]]),
        'astragal' => clean([[0, 0], [8, 0], [8, 4]] + arc(8, 16, 12, -90, 90, 8).drop(1) + [[8, 32], [0, 32]]),
        'window_architrave' => [[0, 0], [30, 0], [30, 50], [38, 50], [38, 100], [46, 100], [46, 135], [55, 140], [60, 150],
                                [60, 160], [0, 160]],
        'flat_frame' => [[0, 0], [40, 0], [40, 110], [30, 120], [0, 120]],
        'sill' => [[0, 0], [60, 0], [60, 6], [66, 6], [66, 0], [85, 0], [85, 50], [0, 70]],
        'string_course' => FacadeGeo::PROFILES['string_course'],
        'band' => FacadeGeo::PROFILES['band'],
        'plinth' => FacadeGeo::PROFILES['plinth']
      }
    end

    # Opening outline walked counter-clockwise as seen from outside, starting at the bottom centre heading +X.
    # Facade local: x along, z up, y = 0 the wall face. w x h opening, bottom centre at (0, 0).
    def opening_path(shape, w, h, seg = 48)
      hw = w / 2.0
      case shape
      when 'rect'
        [[0, 0], [hw, 0], [hw, h], [-hw, h], [-hw, 0]]
      when 'arch'
        spring = [h - hw, 0].max
        [[0, 0], [hw, 0], [hw, spring]] + arc(0, spring, hw, 0, 180, seg / 2).drop(1) + [[-hw, 0]]
      when 'circle'
        arc(0, hw, hw, -90, 270, seg)[0..-2]
      when 'ellipse'
        (0...seg).map { |i| a = -Math::PI / 2 + 2 * Math::PI * i / seg; [hw * Math.cos(a), h / 2.0 + h / 2.0 * Math.sin(a)] }
      end
    end

    def area(poly)
      s = 0.0
      poly.each_with_index { |a, i| b = poly[(i + 1) % poly.size]; s += a[0] * b[1] - b[0] * a[1] }
      s / 2.0
    end

    def perimeter(poly)
      poly.each_with_index.sum { |a, i| Geo.dist2(a, poly[(i + 1) % poly.size]) }
    end

    # ---------------- relief lobes ----------------
    PILLOW = [[1.0, 0.0], [0.94, 0.36], [0.8, 0.64], [0.58, 0.85], [0.3, 0.97]].freeze
    FACET = [[1.0, 0.0]].freeze

    def near_seg(p, a, b)
      dx = b[0] - a[0]
      dz = b[1] - a[1]
      l2 = dx * dx + dz * dz
      return a if l2 < 1e-9

      t = [[((p[0] - a[0]) * dx + (p[1] - a[1]) * dz) / l2, 0.0].max, 1.0].min
      [a[0] + dx * t, a[1] + dz * t]
    end

    # Blade (petal / feather / leaf) of length len along +z from (0,0), width wid; p moves the widest point
    # (p < 1 nearer the base), q < 1 rounds the shoulders. Pointed at both ends.
    def blade(len, wid, p: 0.8, q: 0.7, n: 9)
      right = (0..n).map do |k|
        t = k.to_f / n
        [wid / 2.0 * Math.sin(Math::PI * t**p)**q, t * len]
      end
      left = right[1..-2].reverse.map { |x, z| [-x, z] }
      right + left
    end

    def ellipse(cx, cz, rx, rz, n = 16)
      (0...n).map { |i| a = 2 * Math::PI * i / n; [cx + rx * Math.cos(a), cz + rz * Math.sin(a)] }
    end

    # Move a blade: rotate so +z points at angle ang (deg from +x), base at (bx, bz).
    def place(pts, bx, bz, ang)
      a = (ang - 90) * Math::PI / 180
      c = Math.cos(a)
      s = Math.sin(a)
      pts.map { |x, z| [bx + x * c - z * s, bz + x * s + z * c] }
    end

    # One lobe hash; spine = ridge line (leaf midrib / feather shaft) or a point (dome).
    def lobe(outline, spine, base, depth, rings: PILLOW, smooth: true)
      outline = outline.reverse if area(outline).negative?
      { outline: outline, spine: spine, base: base, depth: depth, rings: rings, smooth: smooth }
    end

    def blade_lobe(len, wid, bx, bz, ang, base, depth, p: 0.8, q: 0.7)
      pts = place(blade(len, wid, p: p, q: q), bx, bz, ang)
      spine = place([[0, len * 0.12], [0, len * 0.88]], bx, bz, ang)
      lobe(pts, spine, base, depth)
    end

    def dome(cx, cz, rx, rz, base, depth, n = 16)
      lobe(ellipse(cx, cz, rx, rz, n), [[cx, cz], [cx, cz]], base, depth)
    end

    # Pillow mesh of a lobe in the facade plane, rising toward -Y from y = -base*d.
    def build_lobe(ents, l, d, mat)
      verts, tris = lobe_mesh(l, d)
      RealKit.mesh(ents, 'Relief lobe', mat, verts, tris, smooth_it: l[:smooth])
    end

    def lobe_mesh(l, d)
      out = l[:outline]
      n = out.size
      a, b = l[:spine]
      tgt = out.map { |p| near_seg(p, a, b) }
      y0 = l[:base] * d
      dep = l[:depth] * d
      verts = out.map { |q| [q[0], 0.0, q[1]] } # grounded on the wall: sides rise from y = 0 to the base
      l[:rings].each do |s, h|
        out.each_with_index { |p, i| t = tgt[i]; verts << [t[0] + (p[0] - t[0]) * s, -(y0 + dep * h), t[1] + (p[1] - t[1]) * s] }
      end
      tgt.each { |t| verts << [t[0], -(y0 + dep), t[1]] }
      tris = []
      (l[:rings].size + 1).times do |r|
        n.times do |i|
          j = (i + 1) % n
          q0 = r * n + i
          q1 = r * n + j
          q2 = (r + 1) * n + j
          q3 = (r + 1) * n + i
          tris << [q0, q1, q2] << [q0, q2, q3]
        end
      end
      cx = out.sum { |p| p[0] } / n
      cz = out.sum { |p| p[1] } / n
      c = verts.size
      verts << [cx, 0.0, cz]
      n.times { |i| tris << [c, (i + 1) % n, i] }
      tris = tris.reject do |t|
        t.combination(2).any? { |u, v| (0..2).sum { |k| (verts[u][k] - verts[v][k])**2 } < 1e-4 }
      end
      [verts, tris]
    end

    # ---------------- motifs: lists of lobes, local (x, z), size = overall width ----------------
    def rosette(s)
      r = s / 2.0
      l = [dome(0, 0, r * 0.96, r * 0.96, 0.0, 0.12, 24)]
      8.times { |k| a = 22.5 + 45 * k; c = [Math.cos(a * Math::PI / 180), Math.sin(a * Math::PI / 180)]; l << blade_lobe(r * 0.62, r * 0.42, c[0] * r * 0.3, c[1] * r * 0.3, a, 0.1, 0.5, p: 0.75, q: 0.55) }
      8.times { |k| a = 45 * k; c = [Math.cos(a * Math::PI / 180), Math.sin(a * Math::PI / 180)]; l << blade_lobe(r * 0.45, r * 0.36, c[0] * r * 0.12, c[1] * r * 0.12, a, 0.3, 0.45, p: 0.75, q: 0.55) }
      l << dome(0, 0, r * 0.18, r * 0.18, 0.55, 0.45)
    end

    def wing(s, side = 1)
      l = []
      wrist = [0.26 * s, 0.17 * s]
      root = [0.04 * s, 0.0]
      9.times do |i|
        t = i / 8.0
        b = [wrist[0] + (0.16 * s - wrist[0]) * t, wrist[1] + (0.04 * s - wrist[1]) * t]
        l << blade_lobe(s * (0.30 - 0.012 * i), 0.05 * s, b[0], b[1], 35 - 9 * i, 0.0 + 0.01 * i, 0.32, p: 0.55, q: 0.7)
      end
      7.times do |i|
        t = i / 6.0
        b = [0.16 * s + (0.05 * s - 0.16 * s) * t, 0.04 * s + (-0.01 * s - 0.04 * s) * t]
        l << blade_lobe(s * (0.17 - 0.008 * i), 0.055 * s, b[0], b[1], -40 - 6 * i, 0.15, 0.33, p: 0.55, q: 0.65)
      end
      [[0.35, 0.08, -65, 0.075], [0.55, 0.06, -70, 0.055]].each do |base, wd, ang, ln|
        8.times do |i|
          t = (i + 0.5) / 8.0
          b = [root[0] + (wrist[0] - root[0]) * t, root[1] + 0.03 * s + (wrist[1] - root[1]) * t]
          l << blade_lobe(ln * s, wd * s * 0.8, b[0], b[1], ang, base, 0.28, p: 0.9, q: 0.45)
        end
      end
      arm = place(blade(Geo.dist2(root, wrist) * 1.1, 0.05 * s, p: 1.0, q: 0.5), root[0], root[1] + 0.02 * s,
                  Math.atan2(wrist[1] - root[1], wrist[0] - root[0]) * 180 / Math::PI)
      l << lobe(arm, [root, wrist], 0.6, 0.38)
      side.positive? ? l : l.map { |o| mirror(o) }
    end

    def mirror(o)
      o.merge(outline: o[:outline].map { |x, z| [-x, z] }.reverse, spine: o[:spine].map { |x, z| [-x, z] })
    end

    def wings(s, center)
      l = wing(s, 1) + wing(s, -1)
      case center
      when 'rosette' then l += rosette(0.22 * s).map { |o| o.merge(base: o[:base] * 0.5 + 0.45, depth: o[:depth] * 0.6) }
      when 'shield' then l << dome(0, 0.05 * s, 0.07 * s, 0.1 * s, 0.4, 0.55, 20)
      end
      l
    end

    def bird(s)
      l = []
      5.times { |i| l << blade_lobe(0.2 * s, 0.055 * s, -0.17 * s, -0.01 * s, 165 + 7.5 * i, 0.1, 0.3, p: 0.5, q: 0.6) }
      5.times { |i| l << blade_lobe(s * (0.22 - 0.015 * i), 0.055 * s, 0.0, 0.04 * s, 62 + 5 * i, 0.0, 0.25, p: 0.55, q: 0.7) }
      l << lobe(ellipse(0, 0, 0.22 * s, 0.085 * s, 20), [[-0.12 * s, 0], [0.12 * s, 0]], 0.2, 0.6)
      l << dome(0.23 * s, 0.06 * s, 0.065 * s, 0.06 * s, 0.35, 0.55)
      l << blade_lobe(0.05 * s, 0.028 * s, 0.285 * s, 0.055 * s, -5, 0.45, 0.25, p: 0.3, q: 0.8)
      7.times { |i| l << blade_lobe(s * (0.34 - 0.02 * i), 0.06 * s, 0.03 * s - 0.012 * s * i, 0.05 * s, 78 + 7 * i, 0.5 + 0.02 * i, 0.32, p: 0.55, q: 0.7) }
      l << lobe(ellipse(0.02 * s, 0.07 * s, 0.09 * s, 0.05 * s, 16), [[-0.04 * s, 0.07 * s], [0.08 * s, 0.07 * s]], 0.62, 0.3)
      l << dome(0.245 * s, 0.075 * s, 0.012 * s, 0.012 * s, 0.85, 0.12, 10)
    end

    def acanthus(s)
      l = [blade_lobe(0.92 * s, 0.08 * s, 0, 0, 90, 0.45, 0.5, p: 1.0, q: 0.6)]
      [0.12, 0.38, 0.6].each_with_index do |hz, k|
        [-1, 1].each do |sd|
          3.times do |f|
            ang = 90 - sd * (35 + 18 * f - 6 * k)
            l << blade_lobe(s * (0.3 - 0.07 * k - 0.04 * f), 0.07 * s, sd * 0.03 * s, hz * s, ang, 0.1 + 0.05 * f, 0.45, p: 0.9, q: 0.6)
          end
        end
      end
      3.times { |f| l << blade_lobe(0.16 * s, 0.06 * s, 0, 0.8 * s, 90 + (f - 1) * 25, 0.4, 0.45, p: 0.8, q: 0.6) }
      l
    end

    def shell(s)
      l = []
      9.times do |i|
        ang = 18 + i * 18
        l << blade_lobe(0.52 * s, 0.17 * s, 0, 0, ang, 0.08, i.even? ? 0.62 : 0.5, p: 0.95, q: 0.45)
      end
      [-1, 1].each { |sd| l << dome(sd * 0.12 * s, 0.02 * s, 0.08 * s, 0.045 * s, 0.0, 0.3) }
      l << dome(0, 0, 0.06 * s, 0.05 * s, 0.4, 0.4)
    end

    def scroll(s)
      l = []
      th = 0.0
      while th < 3.3 * Math::PI
        r = 0.42 * s * Math.exp(-0.15 * th)
        rb = 0.085 * s * Math.exp(-0.075 * th)
        l << dome(r * Math.cos(th), r * Math.sin(th), rb, rb, 0.05 + 0.01 * th, 0.5, 14)
        th += 0.9 * rb / [r, 1].max
      end
      l << dome(0, 0, 0.06 * s, 0.06 * s, 0.4, 0.5)
      l << blade_lobe(0.5 * s, 0.13 * s, 0.42 * s, 0.02 * s, -100, 0.0, 0.45, p: 0.8, q: 0.6)
    end

    def garland(s)
      l = []
      sag = 0.25 * s
      n = 26
      at = ->(x) { -sag * (1 - (2 * x / s)**2) }
      n.times do |i|
        t = (i + 0.5) / n
        x = -s / 2.0 + 0.04 * s + t * 0.92 * s
        z = at.call(x)
        tang = Math.atan2(sag * 8 * x / s**2, 1) * 180 / Math::PI
        big = 1 - (2 * t - 1).abs
        [1, -1].each do |sd|
          l << blade_lobe(s * (0.09 + 0.07 * big), s * (0.05 + 0.03 * big), x, z, tang + 90 + sd * 50 + (i.even? ? 8 : -8),
                          0.05, 0.42, p: 0.85, q: 0.6)
        end
      end
      [0.0, -0.3, 0.3].each { |fx| x = fx * s; l << dome(x, at.call(x) - 0.01 * s, 0.065 * s, 0.065 * s, 0.35, 0.55) }
      [-0.15, 0.15].each { |fx| x = fx * s; l += rosette(0.1 * s).map { |o| o.merge(outline: o[:outline].map { |a, b| [a + x, b + at.call(x)] }, spine: o[:spine].map { |a, b| [a + x, b + at.call(x)] }, base: 0.3 + o[:base] * 0.3, depth: o[:depth] * 0.5) } }
      [-1, 1].each do |sd|
        hx = sd * s / 2.0
        l << dome(hx, 0.02 * s, 0.045 * s, 0.045 * s, 0.4, 0.5)
        [-10, 10].each { |da| l << blade_lobe(0.24 * s, 0.045 * s, hx, 0.02 * s, -90 + da, 0.0, 0.3, p: 0.9, q: 0.6) }
      end
      l
    end

    def wreath(s)
      l = []
      r = 0.38 * s
      20.times do |i|
        a = -62 + i * 16.2
        ar = a * Math::PI / 180
        x = r * Math.cos(ar)
        z = r * Math.sin(ar)
        l << blade_lobe(0.17 * s, 0.07 * s, x, z, a + 90 + 28, 0.1, 0.42, p: 0.8, q: 0.6)
        l << blade_lobe(0.15 * s, 0.065 * s, x, z, a + 90 + 180 - 28, 0.05, 0.38, p: 0.8, q: 0.6)
        l << dome(x * 0.9, z * 0.9, 0.018 * s, 0.018 * s, 0.4, 0.3, 8) if i.odd?
      end
      [-1, 1].each { |sd| l << blade_lobe(0.26 * s, 0.05 * s, 0, -r, -90 + sd * 25, 0.3, 0.3, p: 0.9, q: 0.6) }
      l << dome(0, -r, 0.05 * s, 0.04 * s, 0.5, 0.4)
    end

    def cartouche(s)
      l = [lobe(ellipse(0, 0, 0.33 * s, 0.43 * s, 28), [[0, -0.2 * s], [0, 0.2 * s]], 0.0, 0.22)]
      28.times do |i|
        a = 2 * Math::PI * i / 28
        l << dome(0.4 * s * Math.cos(a), 0.5 * s * Math.sin(a), 0.045 * s, 0.045 * s, 0.2, 0.45, 10)
      end
      [[0, 0.55, 90], [0, -0.55, -90]].each { |x, z, a| l << blade_lobe(0.18 * s, 0.22 * s, x * s, z * s * 0.92, a, 0.2, 0.5, p: 0.8, q: 0.5) }
      [-1, 1].each { |sd| l << blade_lobe(0.2 * s, 0.12 * s, sd * 0.4 * s, 0, 90 - sd * 90, 0.15, 0.5, p: 0.7, q: 0.6) }
      l
    end

    def fleur(s)
      l = [blade_lobe(0.62 * s, 0.26 * s, 0, 0.25 * s, 90, 0.2, 0.6, p: 0.65, q: 0.6)]
      [-1, 1].each do |sd|
        l << blade_lobe(0.44 * s, 0.17 * s, sd * 0.06 * s, 0.3 * s, 90 - sd * 50, 0.1, 0.5, p: 0.55, q: 0.65)
        tip = [sd * (0.06 + 0.44 * Math.cos(40 * Math::PI / 180)) * s, (0.3 + 0.44 * Math.sin(40 * Math::PI / 180)) * s]
        l << blade_lobe(0.2 * s, 0.1 * s, tip[0] - sd * 0.03 * s, tip[1], -90 + sd * 25, 0.15, 0.45, p: 0.5, q: 0.7)
        l << blade_lobe(0.18 * s, 0.09 * s, sd * 0.05 * s, 0.22 * s, -90 - sd * 40, 0.1, 0.4, p: 0.7, q: 0.6)
      end
      l << blade_lobe(0.22 * s, 0.12 * s, 0, 0.22 * s, -90, 0.1, 0.4, p: 0.7, q: 0.6)
      l << lobe(ellipse(0, 0.25 * s, 0.22 * s, 0.05 * s, 18), [[-0.18 * s, 0.25 * s], [0.18 * s, 0.25 * s]], 0.5, 0.45)
    end

    def star8(s)
      r = s / 2.0
      pts = (0...16).map { |i| a = Math::PI / 2 + Math::PI * i / 8; rr = i.even? ? r : r * 0.765; [rr * Math.cos(a), rr * Math.sin(a)] }
      [lobe(pts, [[0, 0], [0, 0]], 0.0, 0.55, rings: FACET, smooth: false)] +
        rosette(0.42 * s).map { |o| o.merge(base: 0.45 + o[:base] * 0.4, depth: o[:depth] * 0.5) }
    end

    def keystone(s, inner)
      pts = [[-0.375 * s, -0.7 * s], [0.375 * s, -0.7 * s], [0.5 * s, 0.7 * s], [-0.5 * s, 0.7 * s]]
      l = [lobe(pts, [[0, -0.5 * s], [0, 0.5 * s]], 0.0, 0.7, rings: [[1.0, 0.0], [0.97, 0.9]], smooth: false)]
      return l if inner == 'none'

      sub = inner == 'shell' ? shell(0.6 * s) : rosette(0.55 * s)
      l + sub.map { |o| o.merge(base: 0.72 + o[:base] * 0.3, depth: o[:depth] * 0.35) }
    end

    MOTIFS = %w[rosette bird wings acanthus shell scroll garland laurel_wreath cartouche fleur_de_lis star8 keystone].freeze

    def motif(name, s, opts = {})
      case name
      when 'rosette' then rosette(s)
      when 'bird' then bird(s)
      when 'wings' then wings(s, opts[:center] || 'none')
      when 'acanthus' then acanthus(s)
      when 'shell' then shell(s)
      when 'scroll' then scroll(s)
      when 'garland' then garland(s)
      when 'laurel_wreath' then wreath(s)
      when 'cartouche' then cartouche(s)
      when 'fleur_de_lis' then fleur(s)
      when 'star8' then star8(s)
      when 'keystone' then keystone(s, opts[:keystone_motif] || 'rosette')
      end
    end
  end

  builder('sweep_moulding',
          category: 'facade',
          description: 'Follow Me (sweep) of a moulding profile from a library (crown_cornice, step_cornice, ogee, ' \
                       'cyma_reversa, cove, ovolo, torus, astragal, window_architrave, flat_frame, sill, string_course, ' \
                       'band, plinth) or your own profile: along a facade path (cornices, bands), AROUND an opening as a ' \
                       'frame (rect, arch, circle / oculus, ellipse), or as a RING round a column (necking astragal, base ' \
                       'torus). For EPS foam (coated with mesh + polymer-cement), GRC, gypsum or stone. Frames: origin = ' \
                       'bottom centre of the opening on the wall face, frame grows outward from the opening edge; ring: ' \
                       'origin = column axis on the floor.',
          params: {
            shape: { type: :enum, values: %w[path rect arch circle ellipse ring], default: 'rect' },
            profile: { type: :enum, values: %w[crown_cornice step_cornice ogee cyma_reversa cove ovolo torus astragal
                                               window_architrave flat_frame sill string_course band plinth],
                       default: 'window_architrave' },
            custom_profile: { type: :array, default: [], desc: '[[u, v], ...] mm, u = projection, v = up / width; overrides profile' },
            scale: { type: :number, default: 1.0, min: 0.2, max: 4 },
            origin: { type: :point, default: [0, 0, 0] },
            rotation: { type: :number, default: 0 },
            opening: { type: :array, default: [1200, 1800], desc: '[width, height] (circle: [diameter]) of the opening, mm' },
            path: { type: :array, default: [[0, 0], [6000, 0]], desc: 'shape path: [[x,y], ...] counter-clockwise on plan, at z' },
            closed: { type: :boolean, default: false },
            z: { type: :number, default: 3000, desc: 'path: bottom of profile; ring: height of the ring, mm' },
            radius: { type: :number, default: 200, desc: 'ring: column radius at that height, mm' },
            segments: { type: :integer, default: 48, min: 12, max: 128 },
            material: { type: :string, default: 'stucco_ornament' },
            name: { type: :string, default: 'Moulding' }
          }) do |p, ctx|
    k = OrnamentKit
    prof = p[:custom_profile].empty? ? k.profiles[p[:profile]] : p[:custom_profile].map { |a| [Float(a[0]), Float(a[1])] }
    raise ArgumentError, 'sweep_moulding: the profile needs at least 3 points' if prof.size < 3

    prof = prof.map { |u, v| [u * p[:scale], v * p[:scale]] }
    proj = prof.map(&:first).max.round
    wid = (prof.map(&:last).max - prof.map(&:last).min).round
    shape = p[:shape]
    case shape
    when 'path'
      raise ArgumentError, 'sweep_moulding.path needs at least 2 points' if p[:path].size < 2

      path = FacadeGeo.sweep_path(p[:path], p[:z], p[:closed])
      sprof = prof
      len = path.each_cons(2).sum { |a, b| Geo.dist2(a, b) }
    when 'ring'
      r = p[:radius]
      path = (0..p[:segments]).map { |i| a = 2 * Math::PI * i / p[:segments] - Math::PI / 2; [r * Math.cos(a), r * Math.sin(a), p[:z]] }
      path[-1] = path[0].dup
      sprof = prof
      len = 2 * Math::PI * r
    else
      w = p[:opening][0].to_f
      h = (p[:opening][1] || w).to_f
      ring = k.opening_path(shape, w, h, p[:segments])
      path = ring.map { |x, zz| [x, 0.0, zz] } + [[ring[0][0], 0.0, ring[0][1]]]
      sprof = prof.map { |u, v| [u, -v] } # frame grows away from the opening
      len = k.perimeter(ring)
    end
    g = Geo.group(ctx.entities, name: "#{p[:name]} #{p[:profile]} #{shape} #{proj}x#{wid}", tag: :facade) do |e|
      Geo.group(e, name: 'Swept profile', material: p[:material]) { |s| Geo.sweep(s, sprof, path) }
    end
    Geo.place(g, p[:origin], p[:rotation]) unless shape == 'path'
    area = k.area(prof).abs / 1e6
    ctx.note(format('%s: projects %d mm, %d mm wide, %.2f m run; section %.4f m2 (EPS volume %.3f m3).',
                    p[:profile], proj, wid, len / 1000.0, area, area * len / 1000.0))
    ctx.warn("Projection #{proj} mm: EPS pieces over ~150 mm need mechanical anchors, over ~300 mm a steel bracket or " \
             'support angle (eps_moulding_check).') if proj > 150
    ctx.track(g)
  end

  builder('relief_ornament',
          category: 'facade',
          description: 'Carved-looking bas-relief ornament for facades, column shafts and ceilings: rosette, bird (dove ' \
                       'in flight), wings (spread pair, optional central rosette / shield), acanthus leaf, scallop shell, ' \
                       'C-scroll, garland (swag of leaves with ribbons), laurel wreath, cartouche, fleur-de-lis, 8-point ' \
                       'star, keystone (with rosette / shell). Each petal, feather and leaf is a separate smooth pillow-' \
                       'shaped solid, layered so inner parts stand proud and cast real shadows. One component definition, ' \
                       'optional repeat as a frieze. Origin = motif centre on the surface; wall: projects -Y; ceiling: ' \
                       'hangs down from z; column: on the -Y side of a shaft of the given diameter.',
          params: {
            motif: { type: :enum, values: OrnamentKit::MOTIFS, default: 'rosette' },
            size: { type: :number, default: 400, min: 40, desc: 'overall width, mm (keystone: top width)' },
            depth: { type: :number, default: 0, min: 0, desc: 'relief depth, mm (0 = size / 10, 12-90)' },
            surface: { type: :enum, values: %w[wall ceiling column], default: 'wall' },
            column_diameter: { type: :number, default: 400, min: 100 },
            origin: { type: :point, default: [0, 0, 2400] },
            rotation: { type: :number, default: 0 },
            mirror: { type: :boolean, default: false, desc: 'bird / scroll facing the other way' },
            center: { type: :enum, values: %w[none rosette shield], default: 'rosette', desc: 'wings only' },
            keystone_motif: { type: :enum, values: %w[rosette shell none], default: 'rosette' },
            repeat: { type: :array, default: [1, 0], desc: '[count, spacing mm] frieze along X' },
            viewing_distance: { type: :number, default: 0, desc: 'm, 0 = no check' },
            material: { type: :string, default: 'stucco_ornament' }
          }) do |p, ctx|
    k = OrnamentKit
    s = p[:size]
    d = p[:depth].positive? ? p[:depth] : [[s / 10.0, 12].max, 90].min
    lobes = k.motif(p[:motif], s, center: p[:center], keystone_motif: p[:keystone_motif])
    lobes = lobes.map { |o| k.mirror(o) } if p[:mirror]
    xs = lobes.flat_map { |o| o[:outline].map(&:first) }
    zs = lobes.flat_map { |o| o[:outline].map(&:last) }
    cx = (xs.min + xs.max) / 2.0
    cz = (zs.min + zs.max) / 2.0
    lobes = lobes.map do |o|
      o.merge(outline: o[:outline].map { |x, z| [x - cx, z - cz] }, spine: o[:spine].map { |x, z| [x - cx, z - cz] })
    end
    k0 = s / (xs.max - xs.min) # scale so the motif is exactly `size` wide
    lobes = lobes.map do |o|
      o.merge(outline: o[:outline].map { |x, z| [x * k0, z * k0] }, spine: o[:spine].map { |x, z| [x * k0, z * k0] })
    end
    bw = s
    bh = (zs.max - zs.min) * k0
    model = ctx.model
    dname = format('MZ Relief %s %d d%d%s%s', p[:motif], s.round, d.round, p[:mirror] ? ' m' : '',
                   p[:motif] == 'wings' ? " #{p[:center]}" : '')
    defn = model.definitions[dname] || InteriorKit.definition(model, dname) do |de|
      lobes.each { |o| k.build_lobe(de, o, d, p[:material]) }
    end
    n, gap = p[:repeat]
    n = [n.to_i, 1].max
    gap = gap.to_f.positive? ? gap.to_f : bw * 1.5
    g = Geo.group(ctx.entities, name: format('Relief %s %dx%d d%d%s', p[:motif], bw.round, bh.round, d.round,
                                             n > 1 ? " x#{n}" : ''), tag: :facade)
    x0 = -(n - 1) * gap / 2.0
    n.times do |i|
      t = Geom::Transformation.translation(Geom::Vector3d.new(Units.mm(x0 + i * gap), 0, 0))
      inst = g.entities.add_instance(defn, t)
      Geo.style(inst, material: p[:material])
    end
    case p[:surface]
    when 'ceiling'
      g.transform!(Geom::Transformation.rotation(Geo::ORIGIN, Geo::X_AXIS, Units.deg(90)))
    when 'column'
      r = p[:column_diameter] / 2.0
      g.transform!(Geom::Transformation.translation(Geom::Vector3d.new(0, Units.mm(-r), 0)))
      if bw > 0.6 * p[:column_diameter]
        ctx.warn("A flat #{bw.round} mm relief on a #{p[:column_diameter].round} mm shaft gaps at its edges: keep it " \
                 "<= #{(0.6 * p[:column_diameter]).round} mm wide or put it on the capital / a flat pilaster.")
      end
    end
    Geo.place(g, p[:origin], p[:rotation])
    parts = defn.entities.grep(Sketchup::Group).size
    ctx.note(format('%s %dx%d mm, relief %d mm, %d carved parts%s. EPS: cut by CNC hot-wire / router, then ' \
                    'mesh + 2-3 mm polymer-cement coat; GRC / gypsum: cast from a mould of this model.',
                    p[:motif], bw.round, bh.round, d.round, parts, n > 1 ? ", repeated #{n} x @ #{gap.round} mm" : ''))
    if p[:viewing_distance].positive?
      need = p[:viewing_distance] * 1.45 * 1.5
      if d < need
        ctx.warn(format('At %.0f m the relief should be >= %d mm deep to cast a readable shadow (estimate: ~5 ' \
                        'arcminutes x 1.5); now %d mm.', p[:viewing_distance], need.round, d.round))
      end
    end
    ctx.warn('Very large relief: consider casting it as one GRC piece with steel fixings.') if s > 2000
    ctx.track(g)
  end
end
