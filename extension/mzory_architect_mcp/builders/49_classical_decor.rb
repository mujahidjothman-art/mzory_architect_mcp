# frozen_string_literal: true

module MzoryArchitect
  # Classical decoration: inlaid marble floor medallions, curtain pelmets and
  # swags, framed mirrors and paintings hung at gallery height, and tiered
  # garden fountains.
  module DecorKit
    module_function

    def sub(ents, name, mat = nil)
      g = ents.add_group
      yield g.entities
      Geo.style(g, name: name, material: mat)
    end

    def box(ents, x, y, z, w, d, h, mat, name)
      return nil unless w > 0.5 && d > 0.5 && h > 0.5

      Geo.part(ents, x, y, z, w, d, h, material: mat, name: name)
    end

    def star(points, r_out, r_in, rot = 0)
      (0...(2 * points)).map do |i|
        a = Math::PI * i / points + rot
        r = i.even? ? r_out : r_in
        [r * Math.sin(a), r * Math.cos(a)]
      end
    end
  end

  builder('floor_medallion',
          category: 'floors',
          description: 'Inlaid marble floor medallion (rosone) for an entrance hall or under a chandelier: concentric ' \
                       'rings in contrasting marbles and an optional compass star, laid flush on the floor finish ' \
                       '(each layer 1 mm proud so it never z-fights).',
          params: {
            origin: { type: :point, default: [0, 0, 0], desc: 'centre, at the top of the floor finish, mm' },
            diameter: { type: :number, default: 1800, min: 400 },
            rings: { type: :array, default: %w[marble_nero marble_beige marble_carrara],
                     desc: 'materials from the outside in' },
            ring_width: { type: :number, default: 120, min: 20, desc: 'width of each outer ring, mm' },
            star_points: { type: :integer, default: 8, min: 0, max: 32, desc: '0 = no star' },
            star_material: { type: :string, default: 'marble_nero' },
            accent_material: { type: :string, default: 'gold_leaf', desc: 'thin brass/gold divider ring' },
            rotation: { type: :number, default: 0 }
          }) do |p, ctx|
    r = p[:diameter] / 2.0
    rings = p[:rings].map(&:to_s)
    rings = ['marble_nero'] if rings.empty?
    z = 0
    g = Geo.group(ctx.entities, name: format('Floor medallion D%d', p[:diameter].round), tag: :floors) do |e|
      rr = r
      h = 1.0
      rings.each_with_index do |m, i|
        DecorKit.sub(e, "Ring #{i + 1}", m) { |s| Geo.cylinder(s, 0, 0, z, rr, h, segments: 48) }
        h += 1
        break if i == rings.size - 1 || rr - p[:ring_width] < p[:ring_width]

        if i.zero? && p[:accent_material].to_s != ''
          DecorKit.sub(e, 'Brass divider', p[:accent_material]) { |s| Geo.cylinder(s, 0, 0, z, rr - p[:ring_width] + 6, h - 0.5, segments: 48) }
        end
        rr -= p[:ring_width]
      end
      top = h
      if p[:star_points].positive?
        inner = [rr, r * 0.35].max
        pts = DecorKit.star(p[:star_points], inner * 0.95, inner * 0.38)
        DecorKit.sub(e, "Compass star #{p[:star_points]}", p[:star_material]) { |s| Geo.extrude_up(s, pts, top + 1, z) }
      end
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.note(format('Medallion D%d mm, %d rings%s. Centre it under the chandelier and on the room axes.',
                    p[:diameter].round, rings.size, p[:star_points].positive? ? ", #{p[:star_points]}-point star" : ''))
    ctx.track(g)
  end

  builder('curtain_pelmet',
          category: 'interior',
          description: 'Classical window dressing above curtains: a fabric-covered box pelmet, a shaped (scalloped) ' \
                       'pelmet, or a pelmet with draped swags and tails, with a gold fringe; sized to the window ' \
                       '(width + returns, depth over the curtain track, height ~ 1/6 of the curtain drop).',
          params: {
            origin: { type: :point, default: [0, 0, 0], desc: 'wall face at floor level, window centre, mm' },
            rotation: { type: :number, default: 0, desc: 'deg; 0 = room on the -Y side' },
            window_width: { type: :number, default: 1600, min: 400 },
            extension: { type: :number, default: 250, min: 0, desc: 'past each side of the window, mm' },
            top_z: { type: :number, default: 2900, min: 1500, desc: 'top of the pelmet (near the ceiling), mm' },
            height: { type: :number, default: 0, min: 0, desc: '0 = 1/6 of the drop' },
            depth: { type: :number, default: 200, min: 100, desc: 'projection to clear curtains and sheers, mm' },
            style: { type: :enum, values: %w[box shaped swag], default: 'swag' },
            swags: { type: :integer, default: 0, min: 0, max: 7, desc: '0 = automatic (~ one per 700 mm)' },
            fabric: { type: :string, default: 'fabric_velvet_green' },
            trim: { type: :string, default: 'gold_leaf' }
          }) do |p, ctx|
    w = p[:window_width] + 2 * p[:extension]
    h = p[:height].positive? ? p[:height] : (p[:top_z] / 6.0).clamp(250, 600)
    d = p[:depth]
    zt = p[:top_z]
    zb = zt - h
    x0 = -w / 2.0
    g = Geo.group(ctx.entities, name: format('Pelmet %s %dx%d', p[:style], w.round, h.round), tag: :decor) do |e|
      if p[:style] == 'shaped'
        n = [(w / 400.0).round, 3].max
        n += 1 if n.even?
        prof = [[0, zt], [w, zt], [w, zb]]
        n.times do |i|
          xa = w - i * w / n
          xb = w - (i + 1) * w / n
          8.times { |k| prof << [xa - (xa - xb) * (k + 1) / 8.0, zb + 0.18 * h * Math.sin(Math::PI * (k + 1) / 8.0)] }
        end
        prof << [0, zb]
        DecorKit.sub(e, 'Shaped pelmet face', p[:fabric]) do |s|
          Geo.xz_extrude(s, prof.uniq.map { |x, z| [x0 + x, z] }, 25, -d)
        end
      else
        DecorKit.box(e, x0, -d, zb, w, 25, h, p[:fabric], 'Pelmet face')
      end
      DecorKit.box(e, x0, -d, zb, 25, d, h, p[:fabric], 'Return L')
      DecorKit.box(e, x0 + w - 25, -d, zb, 25, d, h, p[:fabric], 'Return R')
      DecorKit.box(e, x0, -d, zt - 20, w, d, 20, p[:fabric], 'Dust board')
      DecorKit.box(e, x0, -d - 8, zb, w, 8, 30, p[:trim], 'Fringe') unless p[:style] == 'shaped'
      if p[:style] == 'swag'
        n = p[:swags].positive? ? p[:swags] : [(p[:window_width] / 700.0).round, 1].max
        sw = w / n
        n.times do |i|
          xa = x0 + i * sw
          pts = (0..12).map do |k|
            t = k / 12.0
            [xa + t * sw, -d - 30 - 25 * Math.sin(Math::PI * t), zb + 40 - 0.35 * h * Math.sin(Math::PI * t)]
          end
          DecorKit.sub(e, "Swag #{i + 1}", p[:fabric]) do |s|
            pts.each_cons(2) { |a, b| Geo.rod(s, a, b, 35, segments: 10) }
          end
        end
        [x0 + 60, x0 + w - 60].each_with_index do |tx, i|
          DecorKit.sub(e, "Tail #{i + 1}", p[:fabric]) { |s| Geo.rod(s, [tx, -d - 30, zb + 30], [tx, -d - 40, zb - 1.6 * h], 45, segments: 10) }
        end
      end
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.note(format('Pelmet %s %d mm wide, %d mm high (top at %d), %d mm deep. Build the curtains (curtains builder) ' \
                    'with rod_height just under %d.', p[:style], w.round, h.round, zt.round, d.round, zb.round))
    ctx.track(g)
  end

  builder('wall_frame_art',
          category: 'interior',
          description: 'Framed mirror or painting with a moulded gilt (or wood) frame, hung at gallery height (centre ' \
                       '~1500 mm) or a set distance above furniture; pairs and groups line up on the furniture axis.',
          params: {
            origin: { type: :point, default: [0, 0, 0], desc: 'wall face at floor level, centre of the piece, mm' },
            rotation: { type: :number, default: 0, desc: 'deg; 0 = room on the -Y side' },
            kind: { type: :enum, values: %w[mirror painting], default: 'painting' },
            width: { type: :number, default: 900, min: 100 },
            height: { type: :number, default: 1200, min: 100 },
            centre_height: { type: :number, default: 1500, min: 300, desc: 'centre above the floor (gallery 1450-1525)' },
            above: { type: :number, default: 0, min: 0, desc: 'if > 0: bottom of the frame this far above "base_top"' },
            base_top: { type: :number, default: 0, min: 0, desc: 'top of the furniture below (console, sofa back), mm' },
            frame_width: { type: :number, default: 90, min: 20 },
            frame_depth: { type: :number, default: 45, min: 10 },
            frame_material: { type: :string, default: 'gold_leaf' },
            canvas: { type: :string, default: '#7A6A55', desc: 'painting colour or material (use define_material for an image)' }
          }) do |p, ctx|
    w = p[:width]
    h = p[:height]
    fw = p[:frame_width]
    fd = p[:frame_depth]
    zc = p[:above].positive? ? p[:base_top] + p[:above] + h / 2.0 : p[:centre_height]
    zb = zc - h / 2.0
    x0 = -w / 2.0
    g = Geo.group(ctx.entities, name: format('%s %dx%d @%d', p[:kind].capitalize, w.round, h.round, zc.round), tag: :decor) do |e|
      m = p[:frame_material]
      DecorKit.box(e, x0, -fd, zb, w, fd, fw, m, 'Frame bottom')
      DecorKit.box(e, x0, -fd, zb + h - fw, w, fd, fw, m, 'Frame top')
      DecorKit.box(e, x0, -fd, zb + fw, fw, fd, h - 2 * fw, m, 'Frame left')
      DecorKit.box(e, x0 + w - fw, -fd, zb + fw, fw, fd, h - 2 * fw, m, 'Frame right')
      DecorKit.box(e, x0 + fw * 0.35, -fd - 8, zb + fw * 0.35, w - fw * 0.7, 8, fw * 0.3, m, 'Bead bottom')
      DecorKit.box(e, x0 + fw * 0.35, -fd - 8, zb + h - fw * 0.65, w - fw * 0.7, 8, fw * 0.3, m, 'Bead top')
      inner = p[:kind] == 'mirror' ? 'mirror' : p[:canvas]
      DecorKit.box(e, x0 + fw, -fd * 0.6, zb + fw, w - 2 * fw, 6, h - 2 * fw, inner, p[:kind] == 'mirror' ? 'Mirror glass' : 'Canvas')
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.note(format('%s centre at %d mm (bottom %d, top %d).', p[:kind].capitalize, zc.round, zb.round, (zb + h).round))
    ctx.warn('Bottom edge less than 150 mm above the furniture: looks crushed (rule of thumb 150-250 mm).') if p[:above].positive? && p[:above] < 150
    ctx.track(g)
  end

  builder('fountain',
          category: 'landscape',
          description: 'Classical tiered garden fountain on the axis of the facade: a moulded stone basin with a ' \
                       'water surface, a central pedestal with one to three bowls and a finial, all turned (revolved) ' \
                       'like real cast stone.',
          params: {
            origin: { type: :point, default: [0, 0, 0], desc: 'centre, at ground level, mm' },
            basin_diameter: { type: :number, default: 3000, min: 1000 },
            basin_height: { type: :number, default: 450, min: 250, desc: 'rim above the ground, mm' },
            tiers: { type: :integer, default: 2, min: 0, max: 3 },
            height: { type: :number, default: 2200, min: 800, desc: 'top of the finial, mm' },
            material: { type: :string, default: 'stone_limestone' },
            water: { type: :string, default: 'water_pool' }
          }) do |p, ctx|
    rb = p[:basin_diameter] / 2.0
    hb = p[:basin_height]
    t = 180.0
    g = Geo.group(ctx.entities, name: format('Fountain D%d %d tiers', p[:basin_diameter].round, p[:tiers]), tag: :landscape) do |e|
      DecorKit.sub(e, 'Basin wall', p[:material]) do |s|
        Geo.revolve(s, [[rb - t, 0], [rb, 0], [rb + 30, 60], [rb, 90], [rb, hb - 60], [rb + 50, hb - 30], [rb + 50, hb],
                        [rb - t - 20, hb], [rb - t - 20, hb - 40], [rb - t, hb - 60]], 0, 0, segments: 48)
      end
      DecorKit.sub(e, 'Basin floor', p[:material]) { |s| Geo.cylinder(s, 0, 0, 0, rb - t, 80, segments: 48) }
      DecorKit.sub(e, 'Water', p[:water]) { |s| Geo.cylinder(s, 0, 0, hb - 140, rb - t - 2, 10, segments: 48) }
      top = p[:height]
      ped_r = [rb * 0.09, 90].max
      DecorKit.sub(e, 'Pedestal', p[:material]) do |s|
        Geo.revolve(s, [[0, 80], [ped_r * 1.8, 80], [ped_r * 1.8, 200], [ped_r, 280], [ped_r * 0.8, top - 250],
                        [ped_r * 1.3, top - 200], [0, top - 200]], 0, 0, segments: 24)
      end
      p[:tiers].times do |i|
        f = (i + 1).to_f / (p[:tiers] + 1)
        zb = hb + (top - 350 - hb) * f
        rr = rb * (0.55 - 0.15 * i)
        DecorKit.sub(e, "Bowl #{i + 1}", p[:material]) do |s|
          Geo.revolve(s, [[ped_r * 0.8, zb - 120], [rr * 0.35, zb - 100], [rr, zb], [rr, zb + 60], [rr - 40, zb + 60],
                          [rr * 0.4, zb - 30], [ped_r * 0.8, zb - 30]], 0, 0, segments: 40)
        end
        DecorKit.sub(e, "Bowl #{i + 1} water", p[:water]) { |s| Geo.cylinder(s, 0, 0, zb + 20, rr - 45, 8, segments: 40) }
      end
      DecorKit.sub(e, 'Finial', p[:material]) do |s|
        Geo.revolve(s, [[0, top - 200], [ped_r * 1.1, top - 190], [ped_r * 0.5, top - 120], [ped_r * 0.9, top - 60], [0, top]],
                    0, 0, segments: 20)
      end
    end
    Geo.place(g, p[:origin], 0)
    vol = Math::PI * (rb - t)**2 * (hb - 140 - 80) / 1.0e9
    ctx.note(format('Fountain D%d, rim %d mm, %d tiers, %.1f m3 of water (pump sized to recirculate it).', p[:basin_diameter].round,
                    hb.round, p[:tiers], vol))
    ctx.warn('Water deeper than ~450 mm in a basin children can reach: keep it shallow or fence it.') if hb - 220 > 450
    ctx.track(g)
  end
end
