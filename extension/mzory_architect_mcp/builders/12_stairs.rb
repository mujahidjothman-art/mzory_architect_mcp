# frozen_string_literal: true

module MzoryArchitect
  # RC staircases with stone finishes and balustrades, sized by the
  # stair_design calculator (IRC 2021 R311.7 / IBC 2021 §1011).
  module StairKit
    module_function

    def tr(x, y, z, rot_deg = 0)
      t = Geom::Transformation.translation(Geom::Vector3d.new(Geo.mm(x), Geo.mm(y), Geo.mm(z)))
      t *= Geom::Transformation.rotation(Geo::ORIGIN, Geo::Z_AXIS, Units.deg(rot_deg)) unless rot_deg.to_f.zero?
      t
    end

    def put(ents, definition, x, y, z, mat = nil, rot_deg = 0)
      i = ents.add_instance(definition, tr(x, y, z, rot_deg))
      Geo.style(i, material: mat) if mat
      i
    end

    # flight-local (u, v, z) -> stair frame, for a flight placed at o rotated rot.
    def map(o, rot, u, v, z = 0)
      a = Units.deg(rot)
      [o[0] + u * Math.cos(a) - v * Math.sin(a), o[1] + u * Math.sin(a) + v * Math.cos(a), o[2] + z]
    end

    # XZ profile of the RC flight (waist slab + structural steps) at structural
    # level: finished treads tf thick and risers rf thick are added on top.
    def flight_profile(m, r, g, rf, tf, t)
      tan = r / g
      cos = g / Math.hypot(r, g)
      zs = ->(x) { (x - rf) * tan - tf - t / cos }
      pts = [[rf, zs.call(rf)]]
      (1..m).each do |k|
        xk = (k - 1) * g + rf
        pts << [xk, (k - 1) * r - tf] unless k == 1
        pts << [xk, k * r - tf]
      end
      xm = (m - 1) * g + rf
      pts << [xm, zs.call(xm)]
      pts
    end

    def tread_def(depth, width, tf)
      StructKit.defn("Stair tread #{depth.round}x#{width.round}x#{tf.round}") do |e|
        rr = [4.0, tf / 4.0].min
        Geo.xz_extrude(e, [[0, rr], [rr, 0], [depth, 0], [depth, tf], [rr, tf], [0, tf - rr]], width, 0)
      end
    end

    def riser_def(rf, width, h)
      StructKit.defn("Stair riser #{rf.round}x#{width.round}x#{h.round}") do |e|
        Geo.raw_box(e, 0, 0, 0, rf, width, h)
      end
    end

    def bar_baluster_def(len)
      StructKit.defn("Baluster bar 16x16 L#{len.round}") do |e|
        Geo.raw_box(e, -8, -8, 0, 16, 16, len)
      end
    end

    # Turned (classical) baluster: square plinth block, vase body, top block.
    def turned_baluster_def(len)
      StructKit.defn("Baluster turned L#{len.round}") do |e|
        body = [[len - 100, 620].min, 250].max
        hb = [len - body - 40, 20].max
        sq = e.add_group
        Geo.raw_box(sq.entities, -25, -25, 0, 50, 50, hb)
        prof = [[0, 0], [22, 0], [22, 0.05], [16, 0.08], [14, 0.12], [24, 0.35], [26, 0.45], [18, 0.6],
                [11, 0.75], [14, 0.8], [18, 0.84], [18, 0.88], [13, 0.9], [13, 0.95], [20, 0.97], [20, 1.0], [0, 1.0]]
        tb = e.add_group
        Geo.revolve(tb.entities, prof.map { |r, f| [r, hb + f * body] }, 0, 0, segments: 16)
        top = e.add_group
        Geo.raw_box(top.entities, -25, -25, hb + body, 50, 50, [len - hb - body, 10].max)
      end
    end

    def newel_def(style, h)
      StructKit.defn("Newel #{style} H#{h.round}") do |e|
        if style == 'classical'
          a = e.add_group
          Geo.raw_box(a.entities, -75, -75, 0, 150, 150, h - 40)
          c = e.add_group
          Geo.raw_box(c.entities, -95, -95, h - 40, 190, 190, 40)
          f = e.add_group
          Geo.revolve(f.entities, [[0, h], [30, h], [30, h + 15], [20, h + 25], [55, h + 70], [40, h + 110],
                                   [0, h + 125]], 0, 0, segments: 16)
        else
          Geo.raw_box(e, -25, -25, 0, 50, 50, h)
        end
      end
    end

    # Balustrade along one flight side, in flight-local coordinates.
    # ys = centre line of the balustrade; guard_y_out = outward direction (+1/-1).
    def flight_balustrade(e, m, r, g, ys, out, style, h, sphere, mats)
      xl = (m - 1) * g
      zn = ->(x) { r * (x / g) + r }
      zr = ->(x) { zn.call(x) + h }
      count = 0
      case style
      when 'modern_glass'
        gy = ys + out * 21
        gy0 = gy - 6
        xc = [g * ((210.0) / r - 1), 0].max
        bot = ->(x) { [zn.call(x) - 200, 10].max }
        poly = [[0, 10]]
        poly << [xc, 10] if xc > 1 && xc < xl
        poly += [[xl, bot.call(xl)], [xl, zr.call(xl) - 30], [0, zr.call(0) - 30]]
        gg = e.add_group
        Geo.xz_extrude(gg.entities, poly, 12, gy0)
        Geo.style(gg, name: 'Glass balustrade 12 mm toughened laminated', material: 'glass_clear')
        rail = e.add_group
        Geo.rod(rail.entities, [0, gy, zr.call(0) - 5], [xl, gy, zr.call(xl) - 5], 25, segments: 16)
        Geo.style(rail, name: 'Handrail Ø50 stainless', material: 'stainless')
        n = [(xl / 600.0).ceil, 1].max
        Geo.distribute(xl, n + 1, 100).each do |x|
          so = e.add_group
          zz = [zn.call(x) - 120, 40].max
          Geo.rod(so.entities, [x, ys + out * 0, zz], [x, gy0 + (out.positive? ? 0 : 12), zz], 25, segments: 12)
          Geo.style(so, name: 'Glass standoff', material: 'stainless')
        end
      else
        classical = style == 'classical'
        xa = -60
        xb = xl + 60
        if classical
          rg = e.add_group
          prof = [[-35, 0], [35, 0], [35, 30], [30, 45], [20, 55], [0, 62], [-20, 55], [-30, 45], [-35, 30]]
          Geo.sweep(rg.entities, prof, [[xa, ys, zr.call(xa) - 62], [xb, ys, zr.call(xb) - 62]])
          Geo.style(rg, name: 'Moulded handrail', material: mats[:rail])
          hv = 62 * Math.hypot(r, g) / g
        else
          hv = 40 * Math.hypot(r, g) / g
          rg = e.add_group
          Geo.xz_extrude(rg.entities, [[xa, zr.call(xa) - hv], [xb, zr.call(xb) - hv], [xb, zr.call(xb)], [xa, zr.call(xa)]],
                         50, ys - 25)
          Geo.style(rg, name: 'Handrail 50x40', material: mats[:rail])
        end
        neck = classical ? 22 : 16
        per = [(g / (sphere + neck - 5.0)).ceil, 1].max
        (1...m).each do |k|
          per.times do |i|
            x = (k - 1) * g + (i + 0.5) * g / per
            z0 = k * r
            len = zr.call(x) - hv - z0
            next if len < 150

            d = classical ? turned_baluster_def(len) : bar_baluster_def(len)
            put(e, d, x, ys, z0, mats[:baluster])
            count += 1
          end
        end
      end
      count
    end

    # Horizontal guard between two plan points (stair frame) on a floor z.
    def level_guard(e, a, b, zf, style, h, sphere, mats)
      len = Geo.dist2(a, b)
      return if len < 150

      g = e.add_group
      ge = g.entities
      if style == 'modern_glass'
        gl = ge.add_group
        Geo.raw_box(gl.entities, 0, -6, 10, len, 12, h - 40)
        Geo.style(gl, name: 'Glass guard', material: 'glass_clear')
        rl = ge.add_group
        Geo.rod(rl.entities, [0, 0, h - 5], [len, 0, h - 5], 25, segments: 16)
        Geo.style(rl, name: 'Handrail Ø50', material: 'stainless')
      else
        rl = ge.add_group
        Geo.raw_box(rl.entities, 0, -25, h - 50, len, 50, 50)
        Geo.style(rl, name: 'Handrail', material: mats[:rail])
        neck = style == 'classical' ? 22 : 16
        n = (len / (sphere + neck - 5.0)).ceil
        Geo.distribute(len, n + 1).each_with_index do |x, i|
          next if i.zero? || i == n

          d = style == 'classical' ? turned_baluster_def(h - 50) : bar_baluster_def(h - 50)
          put(ge, d, x, 0, 0, mats[:baluster])
        end
      end
      g.name = 'Landing guard'
      Geo.place(g, [a[0], a[1], zf], Geo.angle2(a, b))
    end
  end

  builder('staircase',
          category: 'stairs',
          description: 'Complete RC staircase sized with stair_design (IRC 2021 R311.7 / IBC 2021 §1011): ' \
                       'straight, L-shaped (quarter landing) or U-shaped dog-leg (half landing); RC waist ' \
                       'slab with structural steps, landings, stone treads with pencil-round nosing and ' \
                       'risers, and a modern bar / glass or classical turned balustrade with newels.',
          params: {
            origin: { type: :point, default: [0, 0, 0], desc: 'face of the FIRST riser at the RIGHT edge of flight 1, z = lower FFL, mm' },
            rotation: { type: :number, default: 0, desc: 'direction of travel of flight 1 (0 = +X), deg' },
            layout: { type: :enum, values: %w[straight l_shaped u_shaped], default: 'u_shaped' },
            turn: { type: :enum, values: %w[left right], default: 'left', desc: 'turning direction at the landing' },
            floor_to_floor: { type: :number, default: 3200, min: 300, desc: 'FFL to FFL, mm' },
            width: { type: :number, default: 1100, min: 600, desc: 'flight width, mm' },
            building_type: { type: :enum, values: %w[residential commercial], default: 'residential' },
            risers: { type: :integer, default: 0, min: 0, desc: '0 = auto' },
            going: { type: :number, default: 0, min: 0, desc: '0 = auto (Blondel)' },
            first_flight_risers: { type: :integer, default: 0, min: 0, desc: 'L/U: risers in flight 1 (0 = half)' },
            landing_depth: { type: :number, default: 0, min: 0, desc: 'mm (0 = flight width)' },
            well_gap: { type: :number, default: 150, min: 0, desc: 'U-shaped gap between flights, mm' },
            waist: { type: :number, default: 0, min: 0, desc: 'RC waist / landing thickness, mm (0 = auto)' },
            structure_material: { type: :string, default: 'concrete' },
            finish: { type: :string, default: 'marble_beige', desc: "tread/riser material or 'none'" },
            tread_thickness: { type: :number, default: 30, min: 10 },
            riser_thickness: { type: :number, default: 20, min: 5 },
            nosing: { type: :number, default: 25, min: 0, max: 40, desc: 'projection, mm (IRC R311.7.5.3: 19–32 mm)' },
            balustrade: { type: :enum, values: %w[none modern_bars modern_glass classical], default: 'modern_bars' },
            handrail_side: { type: :enum, values: %w[inside outside both left right none], default: 'inside' },
            handrail_height: { type: :number, default: 900, min: 700, desc: 'above the nosing line, mm' },
            rail_material: { type: :string, default: '', desc: "'' = by style" },
            baluster_material: { type: :string, default: '', desc: "'' = by style" },
            mark: { type: :string, default: 'ST1' }
          }) do |p, ctx|
    sk = StairKit
    des = ctx.calc('stair_design', floor_to_floor: p[:floor_to_floor], building_type: p[:building_type],
                                   layout: p[:layout], width: p[:width], risers: p[:risers], going: p[:going],
                                   handrail_height: p[:handrail_height], landing_depth: p[:landing_depth])
    res = des[:result]
    n = res[:risers]
    r = p[:floor_to_floor] / n.to_f
    g = res[:going].to_f
    w = p[:width]
    per = res[:risers_per_flight].dup
    if p[:layout] != 'straight' && p[:first_flight_risers].positive?
      f1 = [[p[:first_flight_risers], 2].max, n - 2].min
      per = [f1, n - f1]
    end
    raise ArgumentError, "staircase: every flight needs >= 2 risers (got #{per.inspect})" if per.min < 2

    ld = p[:landing_depth].positive? ? p[:landing_depth] : w
    t = p[:waist].positive? ? p[:waist] : res[:waist_thickness]
    fin = p[:finish].to_s.strip.downcase != 'none' && !p[:finish].to_s.strip.empty?
    tf = fin ? p[:tread_thickness] : 0.0
    rf = fin ? p[:riser_thickness] : 0.0
    nose = fin ? p[:nosing] : 0.0
    left = p[:turn] == 'left'
    sgn = left ? 1 : -1
    gap = p[:well_gap]
    style = p[:balustrade]
    mats = {
      rail: p[:rail_material].empty? ? { 'classical' => 'walnut', 'modern_bars' => 'oak' }.fetch(style, 'stainless') : p[:rail_material],
      baluster: p[:baluster_material].empty? ? (style == 'classical' ? 'wood_painted_white' : 'steel_black') : p[:baluster_material],
      newel: p[:rail_material].empty? ? (style == 'classical' ? 'walnut' : 'steel_black') : p[:rail_material]
    }
    # flights: [origin(x,y,z) in stair frame, rotation, risers]
    flights = []
    landings = [] # [x0, y0, x1, y1, z_top, kind]
    x1 = (per[0] - 1) * g
    zl = per[0] * r
    flights << [[0, 0, 0], 0, per[0]]
    case p[:layout]
    when 'straight'
      z = 0
      xo = 0
      per.each_with_index do |m, i|
        next if i.zero?

        xe = xo + (per[i - 1] - 1) * g
        z += per[i - 1] * r
        landings << [xe - nose, 0, xe + ld + rf, w, z, xe + rf]
        xo = xe + ld
        flights << [[xo, 0, z], 0, m]
      end
    when 'l_shaped'
      if left
        landings << [x1 - nose, 0, x1 + w, w + rf, zl, x1 + rf]
        flights << [[x1 + w, w, zl], 90, per[1]]
      else
        landings << [x1 - nose, -rf, x1 + w, w, zl, x1 + rf]
        flights << [[x1, 0, zl], -90, per[1]]
      end
    else
      if left
        landings << [x1 - nose, 0, x1 + ld, 2 * w + gap, zl, x1 - rf]
        flights << [[x1, 2 * w + gap, zl], 180, per[1]]
      else
        landings << [x1 - nose, -(w + gap), x1 + ld, w, zl, x1 - rf]
        flights << [[x1, -gap, zl], 180, per[1]]
      end
    end
    sides = case p[:handrail_side]
            when 'none' then []
            when 'both' then %i[left right]
            when 'left' then [:left]
            when 'right' then [:right]
            when 'inside' then [left ? :left : :right]
            else [left ? :right : :left]
            end
    sides = [] if style == 'none'
    baluster_count = 0
    newels = []
    sphere = res[:baluster_sphere_mm]
    h_rail = p[:handrail_height]
    name = "Staircase #{p[:mark]} #{p[:layout]} #{n}R x #{r.round(1)} / G #{g.round}"
    grp = Geo.group(ctx.entities, name: name, tag: :stairs) do |e|
      flights.each_with_index do |(o, rot, m), fi|
        fg = e.add_group
        fe = fg.entities
        sg = fe.add_group
        Geo.xz_extrude(sg.entities, sk.flight_profile(m, r, g, rf, tf, t), w, 0)
        Geo.style(sg, name: "RC flight #{fi + 1} waist #{t.round}", material: p[:structure_material])
        if fin
          td = sk.tread_def(g + nose + rf, w, tf)
          rd = sk.riser_def(rf, w, r - tf)
          (1..m).each do |k|
            sk.put(fe, rd, (k - 1) * g, 0, (k - 1) * r, p[:finish])
            sk.put(fe, td, (k - 1) * g - nose, 0, k * r - tf, p[:finish]) if k < m
          end
        end
        sides.each do |sd|
          ys = sd == :left ? w - 40 : 40
          out = sd == :left ? 1 : -1
          ys = sd == :left ? w : 0 if style == 'modern_glass'
          bg = fe.add_group
          bg.name = "Balustrade flight #{fi + 1} (#{sd})"
          baluster_count += sk.flight_balustrade(bg.entities, m, r, g, ys, out, style, h_rail, sphere, mats)
          next if style == 'modern_glass'

          newels << sk.map(o, rot, -60, ys, 0)
          newels << sk.map(o, rot, (m - 1) * g + 60, ys, m * r)
        end
        fg.name = "Flight #{fi + 1}: #{m} risers"
        Geo.place(fg, o, rot)
      end
      landings.each_with_index do |(lx0, ly0, lx1, ly1, lz, sx0), li|
        sk_x0 = [sx0, lx0].max
        StructKit.part(e, sk_x0, ly0, lz - tf - t, lx1 - sk_x0, ly1 - ly0, t, p[:structure_material], "RC landing #{li + 1}")
        StructKit.part(e, lx0, ly0, lz - tf, lx1 - lx0, ly1 - ly0, tf, p[:finish], "Landing finish #{li + 1}") if fin
      end
      # newels (deduplicated) and the U-stair well guard
      uniq = []
      newels.each { |q| uniq << q unless uniq.any? { |u| Geo.dist2(u, q) < 120 && (u[2] - q[2]).abs < 1 } }
      uniq.each do |x, y, z|
        hgt = r * 1 + h_rail + 60
        nd = sk.newel_def(style, hgt)
        sk.put(e, nd, x, y, z, mats[:newel])
      end
      if p[:layout] == 'u_shaped' && sides.include?(left ? :left : :right) && gap > 100
        lsd = left ? :left : :right
        ys = lsd == :left ? w - 40 : 40
        ys = (lsd == :left ? w : 0) if style == 'modern_glass'
        a = sk.map(flights[0][0], 0, x1 + 60, ys, 0)
        b = sk.map(flights[1][0], 180, -60, ys, 0)
        guard_h = [h_rail, res[:guard_height_min]].max
        sk.level_guard(e, a, b, zl, style, guard_h, sphere, mats)
      end
    end
    Geo.place(grp, p[:origin], p[:rotation])
    ctx.track(grp)
    # slab opening for headroom on the top flight (stair frame, along its travel)
    fl = flights.last
    m_last = fl[2]
    slab_t = 200
    zbase = fl[0][2]
    x_clear = g * ((p[:floor_to_floor] - slab_t - 2032 - zbase) / r - 1)
    x_clear = [[x_clear, 0].max, (m_last - 1) * g].min
    ctx.note("#{name}: #{per.join(' + ')} risers, riser #{r.round(1)} mm, going #{g.round} mm, 2R+G #{(2 * r + g).round}, " \
             "pitch #{res[:pitch_deg]}°, waist #{t.round} mm, width #{w.round} mm (#{res[:code]}).")
    ctx.note("Upper-floor slab opening must start at least #{((m_last - 1) * g - x_clear).round} mm before the top " \
             'riser of the last flight (measured back along its travel) to keep 2032 mm headroom with a 200 mm slab.')
    des[:checks].reject { |c| c[:ok] }.each { |c| ctx.warn("#{c[:rule]}: #{c[:value]} vs #{c[:limit]} (#{c[:source]})") }
    ctx.warn('Waist and landing reinforcement are the structural engineer\'s design.')
    { mark: p[:mark], design: res.merge(risers_per_flight: per, waist_thickness: t), balusters: baluster_count,
      checks: des[:checks], id: grp.persistent_id }
  end

  # ===========================================================================
  # Spiral staircase
  # ===========================================================================
  builder('spiral_staircase',
          category: 'stairs',
          description: 'Spiral stair around a central steel column: identical wedge treads (component), ' \
                       'riser and walkline tread checked against IRC 2021 R311.7.10.1, outer balusters and ' \
                       'a helical handrail.',
          params: {
            origin: { type: :point, default: [0, 0, 0], desc: 'centre of the column, z = lower FFL, mm' },
            floor_to_floor: { type: :number, default: 2900, min: 500 },
            diameter: { type: :number, default: 1800, min: 1200, desc: 'outside diameter, mm' },
            column_diameter: { type: :number, default: 140, min: 60 },
            risers: { type: :integer, default: 0, min: 0, desc: '0 = auto (riser <= 220 mm)' },
            total_angle: { type: :number, default: 0, min: 0, desc: 'plan rotation of the whole stair, deg (0 = auto)' },
            start_angle: { type: :number, default: 0 },
            direction: { type: :enum, values: %w[ccw cw], default: 'ccw' },
            tread_material: { type: :string, default: 'oak' },
            tread_thickness: { type: :number, default: 40, min: 10 },
            handrail_height: { type: :number, default: 900, min: 700 },
            mark: { type: :string, default: 'SP1' }
          }) do |p, ctx|
    sk = StairKit
    h = p[:floor_to_floor]
    n = p[:risers].positive? ? p[:risers] : (h / 220.0).ceil
    r = h / n.to_f
    ro = p[:diameter] / 2.0
    rc = p[:column_diameter] / 2.0
    treads = n - 1
    walk = rc + 305 # IRC walkline: 12 in from the narrow edge
    alpha = if p[:total_angle].positive?
              p[:total_angle] / treads.to_f
            else
              [190.0 / walk * 180 / Math::PI, 300.0 / treads].max
            end
    dirs = p[:direction] == 'ccw' ? 1 : -1
    tread_at_walk = walk * Units.deg(alpha)
    tf = p[:tread_thickness]
    rail_r = ro - 40
    grp = Geo.group(ctx.entities, name: "Spiral stair #{p[:mark]} Ø#{p[:diameter].round} #{n}R", tag: :stairs) do |e|
      cg = e.add_group
      Geo.cylinder(cg.entities, 0, 0, 0, rc, h + p[:handrail_height], segments: 24)
      Geo.style(cg, name: "Column Ø#{p[:column_diameter].round}", material: 'steel_black')
      over = 4.0 # deg overlap between treads
      a1 = alpha + over
      poly = Geo.arc(0, 0, rc, 0, a1 * dirs, 4) + Geo.arc(0, 0, ro, a1 * dirs, 0, 12)
      poly = poly.reverse if dirs.negative?
      td = StructKit.defn("Spiral tread R#{ro.round} a#{a1.round(1)}#{dirs.negative? ? 'cw' : ''}") do |te|
        Geo.extrude_up(te, poly, tf, 0)
      end
      bd = sk.bar_baluster_def(p[:handrail_height] - 20)
      (1..treads).each do |k|
        ang = p[:start_angle] + dirs * (k - 1) * alpha
        sk.put(e, td, 0, 0, k * r - tf, p[:tread_material], ang)
        [0.3, 0.75].each do |f|
          a = Units.deg(ang + dirs * f * alpha)
          sk.put(e, bd, rail_r * Math.cos(a), rail_r * Math.sin(a), k * r, 'steel_black')
        end
      end
      # helical handrail: straight rods between tread mid-angles
      pts = (1..treads).map do |k|
        a = Units.deg(p[:start_angle] + dirs * (k - 0.5) * alpha)
        [rail_r * Math.cos(a), rail_r * Math.sin(a), k * r + p[:handrail_height]]
      end
      pts.each_cons(2) do |q0, q1|
        hg = e.add_group
        Geo.rod(hg.entities, q0, q1, 22, segments: 12)
        Geo.style(hg, name: 'Helical handrail', material: 'steel_black')
      end
    end
    Geo.place(grp, p[:origin], 0)
    ctx.track(grp)
    width = ro - rc
    checks = [
      { rule: 'Clear width', value: width.round, limit: '>= 660 mm', ok: width >= 660, source: 'IRC 2021 R311.7.10.1' },
      { rule: 'Riser', value: r.round(1), limit: '<= 241 mm', ok: r <= 241.3, source: 'IRC 2021 R311.7.10.1' },
      { rule: 'Tread at walkline (305 mm from narrow edge)', value: tread_at_walk.round, limit: '>= 171 mm',
        ok: tread_at_walk >= 171, source: 'IRC 2021 R311.7.10.1' },
      { rule: 'Headroom', value: '(check slab opening)', limit: '>= 1982 mm', ok: true, source: 'IRC 2021 R311.7.10.1' }
    ]
    checks.reject { |c| c[:ok] }.each { |c| ctx.warn("#{c[:rule]}: #{c[:value]} vs #{c[:limit]} (#{c[:source]})") }
    ctx.note("Spiral stair: #{n} risers of #{r.round(1)} mm, #{alpha.round(1)}° per tread, total " \
             "#{(alpha * treads).round}°, walkline tread #{tread_at_walk.round} mm. Spiral stairs suit secondary " \
             'access only (IRC dwellings); not a commercial means of egress.')
    { mark: p[:mark], risers: n, riser: r.round(1), angle_per_tread: alpha.round(2), checks: checks, id: grp.persistent_id }
  end
end
