# frozen_string_literal: true

module MzoryArchitect
  # Realistic furniture made like the real piece: soft rounded upholstery, tapered and splayed legs, eased or
  # bullnose table edges, turned pedestals - every part a separate smoothed group at real dimensions.
  module RealKit
    module_function

    def smooth(ents, deg = 50)
      ents.grep(Sketchup::Edge).each do |ed|
        fs = ed.faces
        next unless fs.size == 2 && fs[0].normal.angle_between(fs[1].normal) < deg * Math::PI / 180

        ed.soft = true
        ed.smooth = true
      end
    end

    def mesh(ents, name, mat, verts, quads, smooth_it: true)
      g = ents.add_group
      pm = Geom::PolygonMesh.new(verts.size, quads.size * 2)
      idx = verts.map { |v| pm.add_point(Units.pt(*v)) }
      quads.each do |q|
        pm.add_polygon(idx[q[0]], idx[q[1]], idx[q[2]])
        pm.add_polygon(idx[q[0]], idx[q[2]], idx[q[3]]) if q.size > 3
      end
      g.entities.add_faces_from_mesh(pm, smooth_it ? 12 : 0)
      smooth(g.entities) if smooth_it
      Geo.style(g, name: name, material: mat)
    end

    # Rounded, optionally puffed block centred at c, tilted about X by tilt deg (backs lean back).
    def soft_block(ents, name, mat, c, size, r, tilt: 0, bulge: 0.0, seg: 3)
      w, d, h = size
      r = [r, w / 2.0 - 1, d / 2.0 - 1, h / 2.0 - 1].min
      verts, quads = SoftKit.rounded_box(w / 2.0, d / 2.0, h / 2.0, r, seg, bulge)
      a = tilt * Math::PI / 180
      ca = Math.cos(a)
      sa = Math.sin(a)
      pts = verts.map { |x, y, z| [c[0] + x, c[1] + y * ca - z * sa, c[2] + y * sa + z * ca] }
      mesh(ents, name, mat, pts, quads)
    end

    # Square tapered leg from (x, y, z0) up to z1, wb wide at the bottom, wt at the top; the foot may be
    # pushed out by splay [dx, dy] (mm) for splayed legs.
    def leg(ents, name, mat, x, y, z0, z1, wb, wt, splay = [0, 0], lean = [0, 0])
      b = wb / 2.0
      t = wt / 2.0
      bx = x + splay[0]
      by = y + splay[1]
      tx = x + lean[0]
      ty = y + lean[1]
      v = [[bx - b, by - b, z0], [bx + b, by - b, z0], [bx + b, by + b, z0], [bx - b, by + b, z0],
           [tx - t, ty - t, z1], [tx + t, ty - t, z1], [tx + t, ty + t, z1], [tx - t, ty + t, z1]]
      q = [[0, 3, 2, 1], [4, 5, 6, 7], [0, 1, 5, 4], [1, 2, 6, 5], [2, 3, 7, 6], [3, 0, 4, 7]]
      mesh(ents, name, mat, v, q, smooth_it: false)
    end

    # Round top with a rounded edge (radius rr) as a turned profile.
    def round_top(ents, name, mat, cx, cy, z0, radius, thick, rr)
      rr = [rr, thick / 2.0, radius / 4.0].min
      prof = [[0, z0], [radius - rr, z0]]
      (1..6).each do |k|
        a = -Math::PI / 2 + Math::PI / 2 * k / 6
        prof << [radius - rr + rr * Math.cos(a), z0 + rr + rr * Math.sin(a)]
      end
      prof << [radius, z0 + thick - rr] if thick > 2 * rr
      (1..6).each do |k|
        a = Math::PI / 2 * k / 6
        prof << [radius - rr + rr * Math.cos(a), z0 + thick - rr + rr * Math.sin(a)]
      end
      prof << [0, z0 + thick]
      g = ents.add_group
      Geo.revolve(g.entities, prof.uniq, cx, cy, segments: 64)
      smooth(g.entities)
      Geo.style(g, name: name, material: mat)
    end

    EDGE = { 'sharp' => [1, 1], 'eased' => [3, 2], 'bevel' => [10, 1], 'bullnose' => [nil, 4] }.freeze
  end

  builder('chair',
          category: 'furniture',
          description: 'Realistic chair at real dimensions: upholstered dining chair (soft rounded seat and reclined ' \
                       'back on tapered wood legs), solid-wood dining chair (eased seat, curved back rail) or bar stool ' \
                       '(rounded seat, splayed legs, footrest). Every part is a smoothed separate group, no sharp boxes. ' \
                       'origin = centre of the seat front edge on the floor; the sitter faces -Y.',
          params: {
            origin: { type: :point, default: [0, 0, 0] },
            rotation: { type: :number, default: 0 },
            style: { type: :enum, values: %w[upholstered wood bar_stool], default: 'upholstered' },
            seat_height: { type: :number, default: 0, min: 0, desc: '0 = 470 dining, 760 bar stool (900 counter)' },
            width: { type: :number, default: 480, min: 350 },
            depth: { type: :number, default: 540, min: 350 },
            back_height: { type: :number, default: 900, min: 0, desc: 'top of the back above the floor (0 = no back)' },
            recline: { type: :number, default: 10, min: 0, max: 25, desc: 'back tilt, deg' },
            fabric: { type: :string, default: 'fabric_boucle' },
            wood: { type: :string, default: 'walnut' },
            metal: { type: :string, default: 'brass_brushed', desc: 'bar stool footrest / legs if metal' }
          }) do |p, ctx|
    k = RealKit
    w = p[:width]
    d = p[:depth]
    style = p[:style]
    sh = p[:seat_height].positive? ? p[:seat_height] : (style == 'bar_stool' ? 760 : 470)
    g = Geo.group(ctx.entities, name: format('Chair %s %dx%d seat %d', style, w.round, d.round, sh.round), tag: :furniture) do |e|
      case style
      when 'upholstered'
        ct = 90
        k.soft_block(e, 'Seat cushion', p[:fabric], [0, d / 2.0, sh - ct / 2.0], [w, d - 40, ct], 35, bulge: 0.12)
        k.soft_block(e, 'Seat base', p[:fabric], [0, d / 2.0, sh - ct - 30], [w - 30, d - 70, 60], 15)
        [[-1, 0], [1, 0]].each_with_index do |(sx, _), i|
          k.leg(e, "Front leg #{i + 1}", p[:wood], sx * (w / 2.0 - 45), 55, 0, sh - ct - 60, 26, 38, [sx * 8, -8])
          k.leg(e, "Rear leg #{i + 1}", p[:wood], sx * (w / 2.0 - 45), d - 55, 0, sh - ct - 60, 26, 38, [sx * 8, 14])
        end
        if p[:back_height] > sh + 150
          bh = p[:back_height] - sh - 40
          a = p[:recline] * Math::PI / 180
          k.soft_block(e, 'Back', p[:fabric], [0, d - 35 + bh / 2.0 * Math.sin(a), sh + 20 + bh / 2.0 * Math.cos(a)],
                       [w - 10, 70, bh], 30, tilt: -p[:recline], bulge: 0.05)
        end
      when 'wood'
        k.soft_block(e, 'Seat', p[:wood], [0, d / 2.0, sh - 15], [w, d, 30], 6, seg: 2)
        [[-1, 55], [1, 55]].each_with_index do |(sx, y), i|
          k.leg(e, "Front leg #{i + 1}", p[:wood], sx * (w / 2.0 - 40), y, 0, sh - 30, 28, 36, [sx * 6, -6])
        end
        top = [p[:back_height], sh + 200].max
        lean = (top - sh) * Math.tan(p[:recline] * Math::PI / 180)
        [-1, 1].each_with_index do |sx, i|
          k.leg(e, "Rear leg and post #{i + 1}", p[:wood], sx * (w / 2.0 - 40), d - 40, 0, top, 30, 26, [sx * 6, 20],
                [0, lean])
        end
        k.soft_block(e, 'Back rail (curved)', p[:wood], [0, d - 40 + lean * 0.85, top - 90], [w - 40, 24, 120], 8,
                     tilt: -p[:recline], bulge: 0.0, seg: 2)
        k.soft_block(e, 'Seat rail', p[:wood], [0, d - 45, sh - 75], [w - 90, 22, 60], 4, seg: 1)
      else # bar stool
        k.round_top(e, 'Seat', p[:fabric], 0, d / 2.0, sh - 70, w / 2.0, 70, 30)
        sp = w / 2.0 - 60
        foot = 110
        [[-1, -1], [1, -1], [1, 1], [-1, 1]].each_with_index do |(sx, sy), i|
          k.leg(e, "Leg #{i + 1}", p[:wood], sx * sp * 0.6, d / 2.0 + sy * sp * 0.6, 0, sh - 70, 30, 34,
                [sx * foot, sy * foot])
        end
        fz = 300
        r_ring = sp * 0.6 + foot * (1 - fz / (sh - 70.0)) + 10
        ring = e.add_group
        24.times do |i|
          a0 = 2 * Math::PI * i / 24
          a1 = 2 * Math::PI * (i + 1) / 24
          Geo.rod(ring.entities, [r_ring * Math.cos(a0), d / 2.0 + r_ring * Math.sin(a0), fz],
                  [r_ring * Math.cos(a1), d / 2.0 + r_ring * Math.sin(a1), fz], 9, segments: 8)
        end
        Geo.style(ring, name: 'Footrest ring', material: p[:metal])
      end
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.note(format('%s chair: seat %d mm high, %dx%d mm%s.', style, sh.round, w.round, d.round,
                    p[:back_height] > sh + 150 && style != 'bar_stool' ? ", back to #{p[:back_height].round} at #{p[:recline]} deg" : ''))
    ctx.warn('Dining seat height outside 430-490 mm.') if style != 'bar_stool' && !sh.between?(430, 490)
    ctx.track(g)
  end

  builder('table',
          category: 'furniture',
          description: 'Realistic table: rectangular or round top with a real edge (eased 3 mm, bevel, or bullnose), ' \
                       'tapered legs with an apron, or a turned pedestal; dining, coffee, side or console proportions. ' \
                       'origin = centre of the table on the floor.',
          params: {
            origin: { type: :point, default: [0, 0, 0] },
            rotation: { type: :number, default: 0 },
            shape: { type: :enum, values: %w[rect round], default: 'rect' },
            length: { type: :number, default: 1800, min: 300, desc: 'rect: along X; round: diameter' },
            width: { type: :number, default: 900, min: 300 },
            height: { type: :number, default: 750, min: 250, desc: '750 dining, 420 coffee, 550 side, 800 console' },
            top_thickness: { type: :number, default: 40, min: 12 },
            edge: { type: :enum, values: %w[sharp eased bevel bullnose], default: 'eased' },
            base: { type: :enum, values: %w[legs pedestal], default: 'legs' },
            top_material: { type: :string, default: 'oak' },
            base_material: { type: :string, default: 'oak' }
          }) do |p, ctx|
    k = RealKit
    l = p[:length]
    w = p[:shape] == 'round' ? l : p[:width]
    t = p[:top_thickness]
    h = p[:height]
    er, eseg = RealKit::EDGE[p[:edge]]
    er ||= t / 2.0 - 0.5
    g = Geo.group(ctx.entities, name: format('Table %s %dx%d h%d', p[:shape], l.round, w.round, h.round), tag: :furniture) do |e|
      if p[:shape] == 'round'
        k.round_top(e, "Top (#{p[:edge]})", p[:top_material], 0, 0, h - t, l / 2.0, t, [er, 1].max)
      else
        k.soft_block(e, "Top (#{p[:edge]})", p[:top_material], [0, 0, h - t / 2.0], [l, w, t], er, seg: eseg)
      end
      if p[:base] == 'pedestal'
        r = [l, w].min * 0.18
        g2 = e.add_group
        Geo.revolve(g2.entities, [[0, 0], [r * 1.6, 0], [r * 1.6, 25], [r * 0.9, 60], [r * 0.45, 160], [r * 0.35, h - t - 80],
                                  [r * 0.6, h - t - 20], [r * 0.8, h - t], [0, h - t]], 0, 0, segments: 48)
        RealKit.smooth(g2.entities)
        Geo.style(g2, name: 'Turned pedestal', material: p[:base_material])
      else
        inset = [70, [l, w].min * 0.08].max
        apron = [h * 0.11, 70].min
        legw = [45, h * 0.07].max
        [[-1, -1], [1, -1], [1, 1], [-1, 1]].each_with_index do |(sx, sy), i|
          x = sx * (l / 2.0 - inset)
          y = sy * (w / 2.0 - inset)
          k.leg(e, "Leg #{i + 1}", p[:base_material], x, y, 0, h - t, legw * 0.65, legw)
        end
        if p[:shape] == 'rect' && h > 500
          ax = l - 2 * inset
          ay = w - 2 * inset
          k.soft_block(e, 'Apron front', p[:base_material], [0, -(w / 2.0 - inset), h - t - apron / 2.0], [ax, 20, apron], 3, seg: 1)
          k.soft_block(e, 'Apron back', p[:base_material], [0, w / 2.0 - inset, h - t - apron / 2.0], [ax, 20, apron], 3, seg: 1)
          k.soft_block(e, 'Apron left', p[:base_material], [-(l / 2.0 - inset), 0, h - t - apron / 2.0], [20, ay, apron], 3, seg: 1)
          k.soft_block(e, 'Apron right', p[:base_material], [l / 2.0 - inset, 0, h - t - apron / 2.0], [20, ay, apron], 3, seg: 1)
        end
      end
    end
    Geo.place(g, p[:origin], p[:rotation])
    seats = p[:shape] == 'round' ? (Math::PI * l / 650).floor : 2 * (l / 650).floor + (w >= 850 ? 2 : 0)
    ctx.note(format('Table %s %dx%d, h %d, %d mm %s edge%s.', p[:shape], l.round, w.round, h.round, t.round, p[:edge],
                    h >= 700 ? "; seats about #{seats} (650 mm per person)" : ''))
    ctx.warn('Knee clearance: apron underside below 610 mm at a 750 mm table.') if p[:base] == 'legs' && h.between?(700, 800) && h - t - [h * 0.11, 70].min < 610
    ctx.track(g)
  end
end
