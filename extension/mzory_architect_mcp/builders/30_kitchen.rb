# frozen_string_literal: true

module MzoryArchitect
  # ======================================================================
  # InteriorKit – geometry helpers shared by the interior builders
  # (30_kitchen, 31_bathroom, 32_interior, 33_ceilings). Millimetres, local
  # axes: +X along the element, +Y = depth (away from the wall it backs onto),
  # +Z up. Every distinct solid goes into its own sub-group.
  # ======================================================================
  module InteriorKit
    module_function

    def mm(v)
      Units.mm(v)
    end

    def pt(x, y, z = 0)
      Units.pt(x, y, z)
    end

    # Empty named sub-group (optionally with material).
    def sub(ents, name, material = nil)
      g = ents.add_group
      Geo.style(g, name: name, material: material)
      g
    end

    # Box in its own sub-group (local coordinates of ents).
    def box(ents, x, y, z, w, d, h, mat, name = nil)
      return nil unless w > 0.5 && d > 0.5 && h > 0.5

      Geo.part(ents, x, y, z, w, d, h, material: mat, name: name)
    end

    # Rounded rectangle centred on (cx, cy) with a FIXED point count
    # 4*(n+1), so rings of the same n can be lofted together.
    def rrect(cx, cy, w, d, r, n = 4)
      r = [[r.to_f, 1.0].max, w / 2.0 - 0.5, d / 2.0 - 0.5].min
      r = [r, 0.6].max
      x = cx - w / 2.0
      y = cy - d / 2.0
      Geo.arc(x + w - r, y + r, r, -90, 0, n) +
        Geo.arc(x + w - r, y + d - r, r, 0, 90, n) +
        Geo.arc(x + r, y + d - r, r, 90, 180, n) +
        Geo.arc(x + r, y + r, r, 180, 270, n)
    end

    # Closed solid through horizontal rings [[pts2d, z], ...] (same point count,
    # corresponding edges parallel). Draws into ents (no group).
    def loft(ents, rings)
      cnt = rings.first[0].size
      raise ArgumentError, 'loft rings need the same point count' unless rings.all? { |p, _| p.size == cnt }

      cx = rings.first[0].sum { |p| p[0] } / cnt
      cy = rings.first[0].sum { |p| p[1] } / cnt
      first = rings.first
      last = rings.last
      Geo.orient(ents.add_face(first[0].map { |p| pt(p[0], p[1], first[1]) }), Geo::Z_AXIS.reverse)
      rings.each_cons(2) do |(pa, za), (pb, zb)|
        cnt.times do |i|
          j = (i + 1) % cnt
          a = pa[i]
          b = pa[j]
          c = pb[j]
          d = pb[i]
          quad = [[a[0], a[1], za], [b[0], b[1], za], [c[0], c[1], zb], [d[0], d[1], zb]]
          quad = quad.each_with_index.reject do |q, k|
            r = quad[k - 1]
            Math.sqrt((q[0] - r[0])**2 + (q[1] - r[1])**2 + (q[2] - r[2])**2) < 0.05
          end.map(&:first)
          next if quad.size < 3

          f = ents.add_face(quad.map { |q| pt(*q) })
          next unless f

          mx = (a[0] + b[0] + c[0] + d[0]) / 4.0 - cx
          my = (a[1] + b[1] + c[1] + d[1]) / 4.0 - cy
          mx, my = [b[1] - a[1], -(b[0] - a[0])] if Math.hypot(mx, my) < 1e-6
          Geo.orient(f, Geom::Vector3d.new(mx, my, 0))
        end
      end
      Geo.orient(ents.add_face(last[0].map { |p| pt(p[0], p[1], last[1]) }), Geo::Z_AXIS)
    end

    # Joinery part with eased edges (r mm, 1.5-3 on lacquer fronts and stone) instead of a razor-sharp box.
    def eased_box(ents, x, y, z, w, d, h, mat, name, r = 1.5)
      return nil unless w > 0.5 && d > 0.5 && h > 0.5
      return box(ents, x, y, z, w, d, h, mat, name) unless defined?(RealKit) && [w, d, h].min > 3 * r

      RealKit.soft_block(ents, name, mat, [x + w / 2.0, y + d / 2.0, z + h / 2.0], [w, d, h], r, seg: 2)
    end

    # Upholstered / soft solid (cushion, mattress, pillow): rounded plan,
    # rounded top and bottom edges. (x, y, z) = min corner.
    # Uses RealKit's smoothed rounded mesh (puffed top and bottom, soft edges, no visible facets) when
    # it is loaded; the older ring loft below showed every facet line and read as stacked rings.
    def soft_box(ents, x, y, z, w, d, h, mat, name, r: 60, bulge: nil)
      if defined?(RealKit) && [w, d, h].min > 8
        b = bulge || [[h * 0.22, 25.0].min, w / 6.0, d / 6.0].min
        rr = [[r.to_f, 4.0].max, w / 2.0 - 1, d / 2.0 - 1, h / 2.0 - 1].min
        frac = [b.to_f / (h / 2.0), 0.45].min * 0.6
        return RealKit.soft_block(ents, name, mat, [x + w / 2.0, y + d / 2.0, z + h / 2.0], [w, d, h], rr,
                                  bulge: frac, seg: 4)
      end

      b = bulge || [[h * 0.22, 25.0].min, w / 6.0, d / 6.0].min
      r = [r.to_f, b + 3, 4.0].max
      r = [r, w / 2.0 - 1, d / 2.0 - 1].min
      b = [b, r - 2].min
      cx = x + w / 2.0
      cy = y + d / 2.0
      steps = [[0.0, b], [0.18, b * 0.25], [0.5, 0.0], [0.82, b * 0.25], [1.0, b]]
      g = sub(ents, name, mat)
      rings = steps.map { |f, k| [rrect(cx, cy, w - 2 * k, d - 2 * k, r - k, 3), z + h * f] }
      loft(g.entities, rings)
      g
    end

    # Horizontal slab with rounded plan corners in its own sub-group.
    def rslab(ents, x, y, z, w, d, h, r, mat, name)
      g = sub(ents, name, mat)
      Geo.extrude_up(g.entities, Geo.rounded_rect(x, y, w, d, r, 4), h, z)
      g
    end

    # Plan ring (outer polygon with inner hole(s)) extruded up by h from z.
    def plate(ents, outer, holes, z, h, mat, name)
      g = sub(ents, name, mat)
      e = g.entities
      f = e.add_face(outer.map { |p| pt(p[0], p[1], z) })
      holes.each do |hole|
        inner = e.add_face(hole.map { |p| pt(p[0], p[1], z) })
        inner.erase! if inner && inner.valid?
      end
      f = e.grep(Sketchup::Face).max_by(&:area) unless f && f.valid?
      Geo.orient(f, Geo::Z_AXIS)
      f.pushpull(mm(h))
      Geo.clean_stray_edges(e)
      g
    end

    # Vertical panel with rounded corners in the XZ plane, pushed +Y by t.
    def xz_rpanel(ents, x, z, w, h, r, y, t, mat, name)
      g = sub(ents, name, mat)
      Geo.xz_extrude(g.entities, Geo.rounded_rect(x, z, w, h, r, 4), t, y)
      g
    end

    # Cylinder between two points in its own sub-group.
    def rod(ents, a, b, r, mat, name = nil, seg = 12)
      g = sub(ents, name, mat)
      Geo.rod(g.entities, a, b, r, segments: seg)
      g
    end

    def disc(ents, cx, cy, z, r, h, mat, name = nil, seg = 24)
      g = sub(ents, name, mat)
      Geo.cylinder(g.entities, cx, cy, z, r, h, segments: seg)
      g
    end

    # Lathe-turned part in its own group, optionally scaled in plan (ovals).
    def turned(ents, profile, cx, cy, mat, name, sx: 1.0, sy: 1.0, seg: 32)
      g = sub(ents, name, mat)
      Geo.revolve(g.entities, profile, 0, 0, segments: seg)
      unless sx == 1.0 && sy == 1.0
        g.transform!(Geom::Transformation.scaling(Geo::ORIGIN, sx, sy, 1.0))
      end
      g.transform!(Geom::Transformation.translation(Geom::Vector3d.new(mm(cx), mm(cy), 0)))
      g
    end

    # Tapered round leg (wood or metal) from z up to z + h.
    def leg(ents, x, y, z, h, r_bot, r_top, mat, name = 'Leg')
      turned(ents, [[0, z], [r_bot, z], [r_top, z + h], [0, z + h]], x, y, mat, name, seg: 16)
    end

    # Cabinet handle on a front whose outer face is at plane y (handle sticks to +Y).
    # dir :h or :v; (x, z) = handle centre.
    def handle(ents, style, x, y, z, len, dir, mat)
      case style
      when 'bar'
        g = sub(ents, 'Handle', mat)
        e = g.entities
        a = dir == :h ? [x - len / 2.0, y + 32, z] : [x, y + 32, z - len / 2.0]
        b = dir == :h ? [x + len / 2.0, y + 32, z] : [x, y + 32, z + len / 2.0]
        bar = sub(e, 'Bar', mat)
        Geo.rod(bar.entities, a, b, 6, segments: 12)
        off = [len / 2.0 - 15, 10].max
        [-off, off].each do |o|
          p0 = dir == :h ? [x + o, y, z] : [x, y, z + o]
          p1 = dir == :h ? [x + o, y + 30, z] : [x, y + 30, z + o]
          post = sub(e, 'Post', mat)
          Geo.rod(post.entities, p0, p1, 4.5, segments: 10)
        end
        g
      when 'knob'
        g = sub(ents, 'Knob', mat)
        Geo.rod(g.entities, [x, y, z], [x, y + 8, z], 7, segments: 12)
        cap = sub(g.entities, 'Knob cap', mat)
        Geo.rod(cap.entities, [x, y + 8, z], [x, y + 26, z], 15, segments: 16)
        g
      when 'edge'
        box(ents, x - len / 2.0, y - 19, z - 2, len, 25, 4, mat, 'Edge pull')
      end
    end

    # Component definition for repeated parts (books, slats, hangers).
    def definition(model, name)
      d = model.definitions.add(name)
      yield d.entities
      d
    end

    def instance(ents, defn, x, y, z, rot = 0)
      t = Geom::Transformation.translation(Geom::Vector3d.new(mm(x), mm(y), mm(z)))
      t *= Geom::Transformation.rotation(Geo::ORIGIN, Geo::Z_AXIS, Units.deg(rot)) unless rot.to_f.zero?
      ents.add_instance(defn, t)
    end

    # Material helper: nil/'' -> fallback.
    def m(v, fallback)
      v.nil? || v.to_s.strip.empty? ? fallback : v
    end
  end

  # ======================================================================
  # Kitchen geometry (modules, appliances). Drawn in a run's local frame:
  # back of the run at y = 0 (wall face), run along +X, fronts face +Y.
  # ======================================================================
  module KitchenKit
    module_function

    K = InteriorKit

    def opts_defaults
      {
        depth: 600, counter_height: 900, plinth: 150, top: 30, overhang: 25, front_t: 19,
        front: 'mdf_lacquer_white', carcass: 'mdf_lacquer_white', counter: 'quartz_white',
        handle_style: 'bar', handle_mat: 'stainless', plinth_mat: nil, appliance: 'stainless',
        cooktop_type: 'gas', backsplash: 'upstand', backsplash_mat: nil,
        wall_cabinets: true, wall_height: 720, wall_depth: 350, wall_gap: 550, wall_glass: false,
        hood: 'chimney', hood_height: 700, ceiling_height: 2800, led: true, crown: false,
        end_panels: [true, true], counter_from: nil, counter_to: nil, wall_from: 0, wall_skip: [],
        faucet_mat: 'chrome', sink_mat: 'stainless'
      }
    end

    def tall_top(o)
      o[:counter_height] + o[:wall_gap] + o[:wall_height]
    end

    # Draws a whole run into ents. Returns info hash.
    def draw_run(ents, mods, o)
      o = opts_defaults.merge(o)
      len = mods.sum { |mm| mm[:width] }
      carcass_d = o[:depth] - o[:front_t] - 1
      ch = o[:counter_height] - o[:top] - o[:plinth]
      raise ArgumentError, "counter_height too low for plinth #{o[:plinth]} + top #{o[:top]}" if ch < 400

      info = { length: len, sink_x: [], cooktop_x: [], fridge_x: [], tall_top: tall_top(o) }
      draw_plinths(ents, mods, o)
      mods.each do |md|
        x0 = md[:x0]
        w = md[:width]
        case md[:type]
        when 'void' then next
        when 'filler'
          K.box(ents, x0, carcass_d, o[:plinth], w, o[:front_t] + 1, ch, o[:front], 'Filler panel')
        when 'fridge'
          info[:fridge_x] << x0 + w / 2.0
          fridge_freestanding(ents, x0, w, o)
        when 'oven_tower', 'fridge_tower', 'tall'
          info[:fridge_x] << x0 + w / 2.0 if md[:type] == 'fridge_tower'
          tall_unit(ents, md, o, carcass_d)
        else
          base_unit(ents, md, o, carcass_d, ch, info)
        end
      end
      countertops(ents, mods, o, info)
      backsplash(ents, mods, o) unless o[:backsplash] == 'none'
      wall_units(ents, mods, o) if o[:wall_cabinets]
      hoods(ents, mods, o)
      end_panels(ents, mods, o, len)
      info
    end

    # ---- plinth (continuous, recessed 60 mm toe-kick) -----------------
    def draw_plinths(ents, mods, o)
      segs = []
      mods.each do |md|
        stand = !%w[void fridge].include?(md[:type])
        if stand && segs.last && (segs.last[1] - md[:x0]).abs < 0.5
          segs.last[1] = md[:x1]
        elsif stand
          segs << [md[:x0], md[:x1]]
        end
      end
      segs.each do |a, b|
        K.box(ents, a, o[:depth] - 60 - 16, 0, b - a, 16, o[:plinth] - 2, K.m(o[:plinth_mat], o[:front]),
              'Plinth (toe-kick 60 mm)')
        K.box(ents, a, o[:depth] - 60, 0, b - a, 2, 6, 'rubber_black', 'Plinth seal')
      end
    end

    # ---- fronts ----------------------------------------------------------
    def door(ents, x, z, w, h, o, hinge: :left, wall: false, glass: false, handle: true)
      y = o[:depth] - o[:front_t]
      y = o[:wall_depth] - o[:front_t] if wall
      g = K.sub(ents, wall ? 'Wall door' : 'Door')
      if glass
        frame = K.sub(g.entities, 'Door frame', o[:front])
        Geo.xz_plate_with_holes(frame.entities, w, h, o[:front_t], [[60, 60, w - 120, h - 120]], 0)
        frame.transform!(Geom::Transformation.translation(Geom::Vector3d.new(K.mm(x), K.mm(y), K.mm(z))))
        K.box(g.entities, x + 55, y + 8, z + 55, w - 110, 4, h - 110, 'glass_frosted', 'Door glass')
      else
        K.eased_box(g.entities, x, y, z, w, o[:front_t], h, o[:front], 'Door leaf')
      end
      if handle && %w[bar knob].include?(o[:handle_style])
        hx = hinge == :left ? x + w - 40 : x + 40
        len = h > 1000 ? 320 : 160
        hz = wall ? z + 40 + len / 2.0 : z + h - 50 - len / 2.0
        hz = z + h / 2.0 if h > 1000
        K.handle(g.entities, o[:handle_style], hx, y + o[:front_t], hz, len, :v, o[:handle_mat])
      end
      g
    end

    def drawer(ents, x, z, w, h, o)
      y = o[:depth] - o[:front_t]
      g = K.sub(ents, 'Drawer front')
      K.eased_box(g.entities, x, y, z, w, o[:front_t], h, o[:front], 'Drawer leaf')
      if %w[bar knob].include?(o[:handle_style])
        len = w > 550 ? 320 : 160
        K.handle(g.entities, o[:handle_style], x + w / 2.0, y + o[:front_t], z + h - [45, h / 2.0].min, len, :h,
                 o[:handle_mat])
      end
      g
    end

    # Handleless J-groove: recessed dark channel at top of each front.
    def groove(ents, x, z, w, o)
      K.box(ents, x, o[:depth] - o[:front_t] - 22, z, w, 22, 30, 'aluminium_dark', 'Handleless groove')
    end

    def doors_for(ents, x0, w, z, h, o, wall: false, glass: false)
      n = w > 650 ? 2 : 1
      dw = w / n.to_f
      n.times do |i|
        hinge = n == 2 && i.positive? ? :right : :left
        door(ents, x0 + i * dw + 1.5, z, dw - 3, h, o, hinge: hinge, wall: wall, glass: glass)
      end
    end

    # ---- base units ------------------------------------------------------
    def base_unit(ents, md, o, carcass_d, ch, info)
      x0 = md[:x0]
      w = md[:width]
      z0 = o[:plinth]
      hl = o[:handle_style] == 'handleless'
      top_gap = hl ? 33 : 3
      fh = ch - top_gap
      K.box(ents, x0 + 0.5, 0, z0, w - 1, carcass_d, ch, o[:carcass], "Carcass #{md[:type]} #{w.round}")
      groove(ents, x0, z0 + ch - 30, w, o) if hl
      case md[:type]
      when 'drawer'
        heights = [0.25, 0.33, 0.42].map { |f| fh * f }
        z = z0 + fh
        heights.each_with_index do |h, i|
          gap = hl && i.positive? ? 30 : 3
          z -= h
          drawer(ents, x0 + 1.5, z, w - 3, h - gap, o)
          groove(ents, x0, z + h - 30, w, o) if hl && i.positive?
        end
      when 'sink'
        info[:sink_x] << x0 + w / 2.0
        doors_for(ents, x0, w, z0, fh, o)
      when 'cooktop'
        info[:cooktop_x] << x0 + w / 2.0
        oven = md.key?(:oven) ? md[:oven] : w <= 700
        if oven
          ow = [w - 3, 595].min
          ox = x0 + (w - ow) / 2.0
          oz = z0 + fh - 595
          built_in_oven(ents, ox, oz, ow, o)
          drawer(ents, x0 + 1.5, z0, w - 3, oz - z0 - 3, o) if oz - z0 > 60
          K.box(ents, x0 + 1.5, o[:depth] - o[:front_t], oz, (w - ow) / 2.0 - 1.5, o[:front_t], 595, o[:front],
                'Oven side filler') if w - ow > 10
          K.box(ents, ox + ow, o[:depth] - o[:front_t], oz, (w - ow) / 2.0 - 1.5, o[:front_t], 595, o[:front],
                'Oven side filler') if w - ow > 10
        else
          [0.4, 0.6].each_with_index do |f, i|
            h = fh * f
            z = i.zero? ? z0 + fh * 0.6 : z0
            drawer(ents, x0 + 1.5, z, w - 3, h - 3, o)
          end
        end
      when 'dishwasher'
        if md[:panel] == false
          dishwasher_steel(ents, x0, w, z0, fh, o)
        else
          g = K.sub(ents, 'Dishwasher (integrated panel)')
          K.box(g.entities, x0 + 1.5, o[:depth] - o[:front_t], z0, w - 3, o[:front_t], fh, o[:front], 'DW panel')
          if %w[bar knob].include?(o[:handle_style])
            K.handle(g.entities, o[:handle_style], x0 + w / 2.0, o[:depth], z0 + fh - 45, 320, :h, o[:handle_mat])
          end
          K.box(g.entities, x0 + 20, 20, z0 + 10, w - 40, carcass_d - 30, fh - 20, 'stainless', 'DW tub')
        end
      when 'corner'
        blind = o[:depth] + 50
        open_w = w - blind
        if md[:blind] == 'start'
          K.box(ents, x0, o[:depth] - o[:front_t], z0, blind - 1.5, o[:front_t], fh, o[:front], 'Blind corner panel')
          doors_for(ents, x0 + blind, open_w, z0, fh, o) if open_w > 150
        else
          doors_for(ents, x0, open_w, z0, fh, o) if open_w > 150
          K.box(ents, x0 + open_w + 1.5, o[:depth] - o[:front_t], z0, blind - 1.5, o[:front_t], fh, o[:front],
                'Blind corner panel')
        end
      else # base
        doors_for(ents, x0, w, z0, fh, o)
      end
    end

    # ---- tall units -------------------------------------------------------
    def tall_unit(ents, md, o, carcass_d)
      x0 = md[:x0]
      w = md[:width]
      top = tall_top(o)
      z0 = o[:plinth]
      K.box(ents, x0 + 0.5, 0, z0, w - 1, carcass_d, top - z0, o[:carcass], "Tall carcass #{md[:type]}")
      case md[:type]
      when 'oven_tower'
        oz = [md[:oven_z] || 850, z0 + 300].max
        drawer(ents, x0 + 1.5, z0, w - 3, (oz - z0) / 2.0 - 3, o)
        drawer(ents, x0 + 1.5, z0 + (oz - z0) / 2.0, w - 3, (oz - z0) / 2.0 - 3, o)
        built_in_oven(ents, x0 + (w - 595) / 2.0, oz, [w - 3, 595].min, o)
        mz = oz + 598
        microwave(ents, x0 + (w - 595) / 2.0, mz, [w - 3, 595].min, o)
        dz = mz + 383
        doors_for(ents, x0, w, dz, top - dz, o) if top - dz > 120
      when 'fridge_tower'
        fz = z0 + 700
        door(ents, x0 + 1.5, z0, w - 3, 697, o, hinge: :left)
        door(ents, x0 + 1.5, fz, w - 3, 1100 - 3, o, hinge: :left)
        dz = fz + 1100
        doors_for(ents, x0, w, dz, top - dz, o) if top - dz > 120
      else
        mid = z0 + (top - z0) * 0.55
        doors_for(ents, x0, w, z0, mid - z0 - 3, o)
        doors_for(ents, x0, w, mid, top - mid, o)
      end
    end

    # ---- appliances ------------------------------------------------------
    def built_in_oven(ents, x, z, w, o)
      y = o[:depth] - o[:front_t]
      g = K.sub(ents, 'Built-in oven 60 cm')
      e = g.entities
      K.box(e, x, 30, z, w, y - 30, 595, 'steel_black', 'Oven body')
      K.box(e, x, y, z + 485, w, 22, 110, o[:appliance], 'Oven control panel')
      K.box(e, x, y, z, w, 24, 480, 'appliance_black', 'Oven door (black glass)')
      K.box(e, x + 70, y + 24, z + 90, w - 140, 1, 250, 'glass_tinted', 'Oven window')
      K.handle(e, 'bar', x + w / 2.0, y + 24, z + 440, w - 120, :h, o[:appliance] == 'stainless' ? 'stainless' : 'aluminium_dark')
      [x + 90, x + w - 90].each do |kx|
        K.rod(e, [kx, y + 22, z + 540], [kx, y + 42, z + 540], 17, 'aluminium_dark', 'Oven knob', 16)
      end
      K.box(e, x + w / 2.0 - 50, y + 22, z + 525, 100, 1, 30, 'light_emitter', 'Oven display')
      g
    end

    def microwave(ents, x, z, w, o)
      y = o[:depth] - o[:front_t]
      g = K.sub(ents, 'Built-in microwave')
      e = g.entities
      K.box(e, x, 30, z, w, y - 30, 380, 'steel_black', 'Microwave body')
      K.box(e, x, y, z, w - 120, 20, 380, 'appliance_black', 'Microwave door')
      K.box(e, x + 40, y + 20, z + 60, w - 220, 1, 260, 'glass_tinted', 'Microwave window')
      K.box(e, x + w - 120, y, z, 120, 20, 380, o[:appliance], 'Microwave controls')
      K.box(e, x + w - 95, y + 20, z + 300, 70, 1, 25, 'light_emitter', 'Microwave display')
      g
    end

    def dishwasher_steel(ents, x0, w, z0, fh, o)
      y = o[:depth] - o[:front_t]
      g = K.sub(ents, 'Dishwasher 60 cm (stainless)')
      e = g.entities
      K.box(e, x0 + 1.5, y, z0 + fh - 100, w - 3, o[:front_t], 100, 'appliance_black', 'DW control strip')
      K.box(e, x0 + 1.5, y, z0, w - 3, o[:front_t], fh - 103, 'stainless', 'DW door')
      K.handle(e, 'bar', x0 + w / 2.0, y + o[:front_t], z0 + fh - 140, 400, :h, 'stainless')
      g
    end

    def fridge_freestanding(ents, x0, w, o)
      fw = w - 40
      x = x0 + 20
      d = 700
      h = 1780
      g = K.sub(ents, "Fridge freezer French door #{w.round}")
      e = g.entities
      K.box(e, x, 30, 30, fw, d - 70 - 30, h - 30, 'steel_black', 'Fridge cabinet')
      K.box(e, x + 20, 50, 0, fw - 40, d - 120, 30, 'rubber_black', 'Fridge feet / grille')
      dy = d - 70
      half = fw / 2.0
      K.box(e, x, dy, 760, half - 2, 60, h - 760, o[:appliance], 'Fridge door L')
      K.box(e, x + half + 2, dy, 760, half - 2, 60, h - 760, o[:appliance], 'Fridge door R')
      K.box(e, x, dy, 40, fw, 60, 330, o[:appliance], 'Freezer drawer 1')
      K.box(e, x, dy, 374, fw, 60, 380, o[:appliance], 'Freezer drawer 2')
      [x + half - 30, x + half + 30].each do |hx|
        K.handle(e, 'bar', hx, dy + 60, 760 + (h - 760) / 2.0, 600, :v, 'stainless')
      end
      [214, 564].each { |hz| K.handle(e, 'bar', x + half, dy + 60, hz + 120, fw - 200, :h, 'stainless') }
      K.box(e, x + half - 45, dy + 60, 1250, 90, 2, 140, 'appliance_black', 'Ice / water dispenser')
      g
    end

    def cooktop(ents, cx, z, o, w)
      hw = [w - 40, 860].min
      hd = 510
      y0 = (o[:depth] + o[:overhang]) / 2.0 - hd / 2.0
      x0 = cx - hw / 2.0
      if o[:cooktop_type] == 'induction'
        g = K.sub(ents, 'Induction hob')
        e = g.entities
        K.rslab(e, x0, y0, z, hw, hd, 6, 4, 'appliance_black', 'Ceramic glass')
        zones = hw > 700 ? [[-0.3, -0.2, 110], [-0.3, 0.22, 90], [0.0, 0.0, 140], [0.3, -0.2, 110], [0.3, 0.22, 90]] :
                           [[-0.25, -0.2, 105], [-0.25, 0.22, 85], [0.25, -0.2, 105], [0.25, 0.22, 85]]
        zones.each do |fx, fy, rr|
          K.disc(e, cx + fx * hw, y0 + hd / 2.0 - fy * hd, z + 6, rr, 0.6, '#3A3A3E', 'Cooking zone', 32)
        end
        K.box(e, cx - 120, y0 + hd - 50, z + 6, 240, 30, 0.6, '#5A5A60', 'Touch control strip')
      else
        g = K.sub(ents, 'Gas hob')
        e = g.entities
        K.rslab(e, x0, y0, z, hw, hd, 8, 6, o[:appliance] == 'stainless' ? 'stainless' : 'appliance_black', 'Hob plate')
        burners = hw > 700 ? [[-0.32, -0.2, 40], [-0.32, 0.2, 32], [0.0, 0.0, 55], [0.32, -0.2, 40], [0.32, 0.2, 32]] :
                             [[-0.25, -0.2, 40], [-0.25, 0.2, 32], [0.25, -0.2, 45], [0.25, 0.2, 32]]
        burners.each do |fx, fy, rr|
          bx = cx + fx * hw
          by = y0 + hd / 2.0 - fy * hd
          K.disc(e, bx, by, z + 8, rr + 14, 10, 'aluminium_silver', 'Burner crown', 24)
          K.disc(e, bx, by, z + 18, rr, 8, 'steel_black', 'Burner cap', 24)
        end
        # cast-iron grates: two pan supports
        [[x0 + 10, hw / 2.0 - 15], [x0 + hw / 2.0 + 5, hw / 2.0 - 15]].each do |gx, gw|
          gr = K.sub(e, 'Cast-iron grate', 'steel_black')
          ge = gr.entities
          gz = z + 34
          [[gx, y0 + 15], [gx + gw, y0 + 15], [gx + gw, y0 + hd - 15], [gx, y0 + hd - 15]].each_cons(2) do |a, b|
            Geo.rod(K.sub(ge, 'Grate bar').entities, [a[0], a[1], gz], [b[0], b[1], gz], 5, segments: 8)
          end
          Geo.rod(K.sub(ge, 'Grate bar').entities, [gx, y0 + hd - 15, gz], [gx, y0 + 15, gz], 5, segments: 8)
          [0.33, 0.66].each do |f|
            Geo.rod(K.sub(ge, 'Grate bar').entities, [gx + gw * f, y0 + 15, gz], [gx + gw * f, y0 + hd - 15, gz], 5,
                    segments: 8)
          end
          [[gx, y0 + 15], [gx + gw, y0 + 15], [gx + gw, y0 + hd - 15], [gx, y0 + hd - 15]].each do |fx, fy|
            Geo.rod(K.sub(ge, 'Grate foot').entities, [fx, fy, z + 8], [fx, fy, gz], 5, segments: 8)
          end
        end
        knobs = burners.size
        Geo.distribute(hw - 160, knobs).each do |kx|
          K.disc(e, x0 + 80 + kx, y0 + hd - 30, z + 8, 16, 22, 'aluminium_dark', 'Gas knob', 16)
        end
      end
      g
    end

    def sink(ents, cx, o, counter_z, w)
      bw = [w - 160, 760].min
      bd = 420
      cy = (o[:depth] + o[:overhang]) / 2.0 + 10
      g = K.sub(ents, "Undermount sink #{bw.round}x#{bd}")
      e = g.entities
      hole = K.rrect(cx, cy, bw, bd, 18, 3)
      outer = K.rrect(cx, cy, bw + 6, bd + 6, 21, 3)
      K.plate(e, outer, [hole], counter_z - 200, 200, o[:sink_mat], 'Sink bowl walls')
      K.plate(e, outer, [], counter_z - 203, 3, o[:sink_mat], 'Sink bowl bottom')
      K.disc(e, cx + bw / 4.0, cy, counter_z - 200, 45, 2, 'chrome', 'Basket strainer', 24)
      faucet(e, cx, cy - bd / 2.0 - 55, counter_z, o[:faucet_mat], 220)
      g
    end

    # Deck-mounted gooseneck faucet whose spout reaches +Y by `reach`.
    def faucet(ents, fx, fy, z, mat, reach = 200, height = 260)
      g = K.sub(ents, 'Faucet (gooseneck mixer)', mat)
      e = g.entities
      K.turned(e, [[0, z], [28, z], [28, z + 8], [20, z + 14], [17, z + 60], [0, z + 60]], fx, fy, mat, 'Faucet base', seg: 24)
      K.rod(e, [fx, fy, z + 60], [fx, fy, z + height], 14, mat, 'Faucet column')
      rr = reach / 2.0
      pts = (0..6).map do |i|
        a = Math::PI - Math::PI * i / 6.0
        [fx, fy + rr + rr * Math.cos(a), z + height + rr * Math.sin(a)]
      end
      pts.each_cons(2) { |a, b| K.rod(e, a, b, 12, mat, 'Spout segment') }
      tip = pts.last
      K.rod(e, tip, [tip[0], tip[1], tip[2] - 45], 14, mat, 'Spray head')
      K.rod(e, [fx + 14, fy, z + 120], [fx + 75, fy - 10, z + 140], 6, mat, 'Mixer lever')
      g
    end

    # ---- countertops -------------------------------------------------------
    def counter_segments(mods)
      segs = []
      mods.each do |md|
        next unless Interiors::COUNTER.include?(md[:type])

        if segs.last && (segs.last[:x1] - md[:x0]).abs < 0.5
          segs.last[:x1] = md[:x1]
          segs.last[:mods] << md
        else
          segs << { x0: md[:x0], x1: md[:x1], mods: [md] }
        end
      end
      segs
    end

    def countertops(ents, mods, o, info)
      len = mods.sum { |mm| mm[:width] }
      zc = o[:counter_height] - o[:top]
      dd = o[:depth] + o[:overhang]
      counter_segments(mods).each do |s|
        a = s[:x0]
        b = s[:x1]
        a = [a, o[:counter_from]].max if o[:counter_from]
        b = [b, len - o[:counter_to]].min if o[:counter_to]
        next if b - a < 50

        sinks = s[:mods].select { |md| md[:type] == 'sink' }
        holes = sinks.map do |md|
          cx = md[:x0] + md[:width] / 2.0
          K.rrect(cx, dd / 2.0 + 10, [md[:width] - 160, 760].min, 420, 18, 3)
        end
        # slab + a separate eased front nosing (3 mm radius) catching the light like a real stone edge
        K.plate(ents, Geo.rect(a, 0, b - a, dd - 10), holes, zc, o[:top], o[:counter], "Countertop #{(b - a).round}")
        K.eased_box(ents, a, dd - 10, zc, b - a, 10, o[:top], o[:counter], 'Countertop eased front edge', 3)
        sinks.each { |md| sink(ents, md[:x0] + md[:width] / 2.0, o, zc, md[:width]) }
        s[:mods].select { |md| md[:type] == 'cooktop' }.each do |md|
          cooktop(ents, md[:x0] + md[:width] / 2.0, o[:counter_height], o, md[:width])
        end
        info[:counter] ||= []
        info[:counter] << [a.round, b.round]
      end
    end

    def backsplash(ents, mods, o)
      len = mods.sum { |mm| mm[:width] }
      mat = K.m(o[:backsplash_mat], o[:counter])
      counter_segments(mods).each do |s|
        a = [s[:x0], o[:counter_from] || -1e9].max
        b = [s[:x1], len - (o[:counter_to] || -1e9)].min
        next if b - a < 50

        if o[:backsplash] == 'upstand'
          K.box(ents, a, 0, o[:counter_height], b - a, 20, 100, mat, 'Upstand 100')
        else
          top = o[:wall_cabinets] ? o[:counter_height] + o[:wall_gap] : o[:counter_height] + 600
          K.box(ents, a, 0, o[:counter_height], b - a, 12, top - o[:counter_height], mat, 'Backsplash (full height)')
          s[:mods].select { |md| md[:type] == 'cooktop' && %w[chimney box].include?(o[:hood]) }.each do |md|
            hb = o[:counter_height] + o[:hood_height]
            K.box(ents, md[:x0], 0, top, md[:width], 12, hb - top, mat, 'Backsplash behind hood') if hb - top > 10
          end
        end
      end
    end

    # ---- wall cabinets ----------------------------------------------------
    def wall_units(ents, mods, o)
      zb = o[:counter_height] + o[:wall_gap]
      h = o[:wall_height]
      d = o[:wall_depth]
      mods.each_with_index do |md, idx|
        next if %w[oven_tower fridge_tower tall].include?(md[:type])
        next if md[:type] == 'filler' && idx.positive? && mods[idx - 1][:type] == 'void'

        a = [md[:x0], o[:wall_from].to_f].max
        b = md[:x1]
        b = mods[idx + 1][:x1] if md[:type] == 'void' && mods[idx + 1] && mods[idx + 1][:type] == 'filler'
        o[:wall_skip].each do |sa, sb|
          next unless sa && sb

          if sa <= a && sb >= b
            a = b
          elsif sa <= a && sb > a
            a = sb
          elsif sb >= b && sa < b
            b = sa
          end
        end
        w = b - a
        next if w < 150

        if md[:type] == 'fridge'
          bz = 1780 + 40
          K.box(ents, a + 0.5, 0, bz, w - 1, o[:depth] - o[:front_t] - 1, tall_top(o) - bz, o[:carcass], 'Bridge carcass over fridge')
          deep = o.merge(wall_depth: o[:depth])
          doors_for(ents, a, w, bz, tall_top(o) - bz, deep, wall: true)
          next
        end
        if md[:type] == 'cooktop' && %w[chimney box].include?(o[:hood])
          next
        end

        if md[:type] == 'cooktop' && o[:hood] == 'integrated'
          hood_integrated(ents, a, w, zb, o)
          K.box(ents, a + 0.5, 0, zb + 180, w - 1, d - o[:front_t] - 1, h - 180, o[:carcass], 'Wall carcass over hood')
          doors_for(ents, a, w, zb + 180, h - 180, o, wall: true)
          next
        end
        K.box(ents, a + 0.5, 0, zb, w - 1, d - o[:front_t] - 1, h, o[:carcass], "Wall carcass #{w.round}")
        doors_for(ents, a, w, zb - (o[:handle_style] == 'handleless' ? 20 : 0), h + (o[:handle_style] == 'handleless' ? 20 : 0),
                  o, wall: true, glass: o[:wall_glass])
        if o[:led]
          K.box(ents, a + 10, d - 80, zb - 8, w - 20, 16, 8, 'aluminium_silver', 'LED profile')
          K.box(ents, a + 12, d - 78, zb - 9, w - 24, 12, 1, 'light_emitter', 'LED strip (under-cabinet)')
        end
        K.box(ents, a, 0, zb + h, w, d, 40, o[:front], 'Crown / top filler') if o[:crown]
      end
    end

    def hood_integrated(ents, a, w, zb, o)
      g = K.sub(ents, 'Integrated hood (slide-out)')
      K.box(g.entities, a + 1, 0, zb, w - 2, o[:wall_depth] - 40, 175, 'steel_black', 'Hood body')
      K.box(g.entities, a + 1, o[:wall_depth] - 40, zb, w - 2, 40, 40, o[:appliance], 'Hood visor')
      g
    end

    def hoods(ents, mods, o)
      return unless %w[chimney box].include?(o[:hood])

      mods.select { |md| md[:type] == 'cooktop' }.each do |md|
        w = [md[:width], 600].max
        cx = md[:x0] + md[:width] / 2.0
        zb = o[:counter_height] + o[:hood_height]
        ceil = o[:ceiling_height]
        mat = o[:appliance] == 'stainless' ? 'stainless' : 'appliance_black'
        g = K.sub(ents, "Cooker hood #{o[:hood]} #{w.round}")
        e = g.entities
        hd = 500
        if o[:hood] == 'chimney'
          cg = K.sub(e, 'Hood canopy', mat)
          r1 = Geo.rect(cx - w / 2.0, 0, w, hd)
          r2 = Geo.rect(cx - 150, 0, 300, 260)
          K.loft(cg.entities, [[r1, zb], [r1, zb + 70], [r2, zb + 320]])
          K.box(e, cx - 150, 0, zb + 320, 300, 260, [ceil - zb - 320, 50].max, mat, 'Hood chimney')
        else
          K.box(e, cx - w / 2.0, 0, zb, w, hd, 60, mat, 'Hood canopy (T-box)')
          K.box(e, cx - 150, 0, zb + 60, 300, 260, [ceil - zb - 60, 50].max, mat, 'Hood chimney')
        end
        K.box(e, cx - w / 2.0 + 30, 30, zb - 1, w - 60, hd - 120, 1, 'aluminium_dark', 'Grease filters')
        [-0.3, 0.3].each { |f| K.disc(e, cx + f * w, hd - 60, zb - 2, 25, 1, 'light_emitter', 'Hood LED', 16) }
        K.box(e, cx + w / 2.0 - 160, hd - 1, zb + 20, 120, 2, 20, 'appliance_black', 'Hood controls')
      end
    end

    def end_panels(ents, mods, o, len)
      ends = [[mods.first, 0, o[:end_panels][0]], [mods.last, len, o[:end_panels][1]]]
      ends.each_with_index do |(md, x, on), i|
        next unless on && md && !%w[void fridge].include?(md[:type])

        tall = %w[oven_tower fridge_tower tall].include?(md[:type])
        h = tall ? tall_top(o) : o[:counter_height] - o[:top]
        px = i.zero? ? x - 19 : x
        K.box(ents, px, 0, 0, 19, o[:depth], h, o[:front], 'End panel')
      end
    end
  end

  # ======================================================================
  # builders
  # ======================================================================

  KITCHEN_COMMON = {
    counter_height: { type: :number, default: 900, min: 700, max: 1100, desc: 'finished worktop height, mm' },
    depth: { type: :number, default: 600, min: 450, max: 750, desc: 'base unit depth incl. doors, mm' },
    plinth: { type: :number, default: 150, min: 60, max: 200, desc: 'plinth / toe-kick height, mm' },
    worktop_thickness: { type: :number, default: 30, min: 12, max: 80 },
    front_material: { type: :string, default: 'mdf_lacquer_white' },
    carcass_material: { type: :string, default: 'mdf_lacquer_white' },
    counter_material: { type: :string, default: 'quartz_white', desc: 'quartz_white, granite_black, marble_carrara ...' },
    handle: { type: :enum, values: %w[bar knob handleless none], default: 'bar' },
    handle_material: { type: :string, default: 'stainless', desc: 'stainless, brass_brushed, steel_black ...' },
    appliance_finish: { type: :enum, values: %w[stainless black], default: 'stainless' },
    cooktop_type: { type: :enum, values: %w[gas induction], default: 'gas' },
    backsplash: { type: :enum, values: %w[upstand full none], default: 'upstand' },
    backsplash_material: { type: :string, default: '', desc: 'empty = same as counter (e.g. ceramic_wall_white)' },
    wall_cabinets: { type: :boolean, default: true },
    wall_height: { type: :number, default: 720, min: 300, max: 1200 },
    wall_depth: { type: :number, default: 350, min: 250, max: 450 },
    wall_gap: { type: :number, default: 550, min: 380, max: 800, desc: 'worktop to underside of wall units, mm' },
    wall_glass: { type: :boolean, default: false, desc: 'frosted-glass wall doors' },
    hood: { type: :enum, values: %w[chimney box integrated none], default: 'chimney' },
    hood_height: { type: :number, default: 700, desc: 'hob to underside of hood, mm' },
    ceiling_height: { type: :number, default: 2800, desc: 'room ceiling (chimney stops here), mm' },
    led_strip: { type: :boolean, default: true, desc: 'LED strip under wall units' },
    crown: { type: :boolean, default: false, desc: '40 mm top filler / crown on wall units' }
  }.freeze

  module KitchenKit
    module_function

    def opts_from(p)
      {
        depth: p[:depth], counter_height: p[:counter_height], plinth: p[:plinth], top: p[:worktop_thickness],
        front: p[:front_material], carcass: p[:carcass_material], counter: p[:counter_material],
        handle_style: p[:handle], handle_mat: p[:handle_material],
        appliance: p[:appliance_finish] == 'black' ? 'appliance_black' : 'stainless', cooktop_type: p[:cooktop_type],
        backsplash: p[:backsplash], backsplash_mat: p[:backsplash_material].to_s.empty? ? nil : p[:backsplash_material],
        wall_cabinets: p[:wall_cabinets], wall_height: p[:wall_height], wall_depth: p[:wall_depth],
        wall_gap: p[:wall_gap], wall_glass: p[:wall_glass], hood: p[:hood], hood_height: p[:hood_height],
        ceiling_height: p[:ceiling_height], led: p[:led_strip], crown: p[:crown]
      }
    end

    def check_warnings(ctx, mods, o, p)
      codes = mods.reject { |md| md[:type] == 'void' }.map { |md| "#{md[:type]}:#{md[:width]}" }
      return if codes.empty?

      r = ctx.calc('kitchen_layout_check', 'modules' => codes, 'counter_height' => o[:counter_height],
                                           'wall_gap' => o[:wall_gap], 'hood_height' => o[:hood_height],
                                           'cooktop_type' => p[:cooktop_type])
      r[:checks].reject { |c| c[:ok] }.each do |c|
        next if c[:rule] == 'Total countertop frontage' # often satisfied by other runs / island

        ctx.warn("#{c[:rule]}: #{c[:value]} (#{c[:limit]}, #{c[:source]})")
      end
    end
  end

  builder('kitchen_run',
          category: 'kitchen',
          description: 'Straight kitchen run along a wall to real cabinet standards: recessed plinth, 19 mm ' \
                       'carcasses/fronts with 3 mm reveals, handles (bar/knob/handleless J-groove), worktop ' \
                       'with overhang and undermount sink cut-out, faucet, gas/induction hob, built-in oven, ' \
                       'dishwasher, tall oven/fridge towers, wall units with LED strip, chimney/box/integrated ' \
                       'hood, upstand or full backsplash. Back of the run on the wall line at local y=0, ' \
                       'modules listed along +X, fronts face +Y. Checks NKBA landing areas.',
          params: {
            origin: { type: :point, default: [0, 0, 0], desc: 'back corner of the first module on the wall face, mm' },
            rotation: { type: :number, default: 0, desc: '0: wall to the south, room north; 180: north wall; ' \
                                                         '90: east wall; -90: west wall' },
            modules: { type: :array,
                       default: ['fridge_tower:600', 'drawer:600', 'sink:800', 'dishwasher:600', 'base:400',
                                 'cooktop:600', 'drawer:600'],
                       desc: 'run order: "type:width" or {type, width, oven(bool), panel(bool), blind}. Types: ' \
                             'base drawer sink cooktop dishwasher corner filler void oven_tower fridge_tower tall fridge' },
            end_panels: { type: :enum, values: %w[both start end none], default: 'both',
                          desc: '19 mm end panels outside the run (use none between two walls)' },
            counter_from: { type: :number, default: 0, desc: 'worktop starts at this local x (corner joints), mm' },
            wall_from: { type: :number, default: 0, desc: 'wall units start at this local x (corner joints), mm' },
            wall_skip: { type: :array, default: [], desc: '[[x_from, x_to], ...] local mm with no wall units (window)' },
            name: { type: :string, default: 'Kitchen run' }
          }.merge(KITCHEN_COMMON)) do |p, ctx|
    mods = Interiors.parse_modules(p[:modules])
    raise ArgumentError, 'kitchen_run: modules list is empty' if mods.empty?

    o = KitchenKit.opts_from(p)
    o[:end_panels] = [%w[both start].include?(p[:end_panels]), %w[both end].include?(p[:end_panels])]
    o[:wall_skip] = p[:wall_skip]
    o[:counter_from] = p[:counter_from] if p[:counter_from].positive?
    o[:wall_from] = p[:wall_from]
    len = mods.sum { |md| md[:width] }
    g = Geo.group(ctx.entities, name: "#{p[:name]} #{len.round} mm", tag: :kitchen)
    info = KitchenKit.draw_run(g.entities, mods, o)
    Geo.place(g, p[:origin], p[:rotation])
    KitchenKit.check_warnings(ctx, mods, o, p)
    ctx.note("Run #{len.round} mm: worktop #{p[:counter_height]} mm (plinth #{p[:plinth]} + carcass " \
             "#{(p[:counter_height] - p[:plinth] - p[:worktop_thickness]).round} + top #{p[:worktop_thickness]}), " \
             "depth #{p[:depth]} + #{25} overhang; wall units #{p[:counter_height] + p[:wall_gap]}-" \
             "#{KitchenKit.tall_top(o)} mm.")
    ctx.track(g)
  end

  builder('kitchen_layout',
          category: 'kitchen',
          description: 'Complete fitted kitchen in a rectangular room: straight, L, U, galley or any of them ' \
                       'with an island. Composes kitchen_run segments with correct blind-corner handling ' \
                       '(corner unit + void + 50 mm filler, continuous worktop) and checks the NKBA work ' \
                       'triangle and aisle widths. Room origin = inside south-west corner at floor level.',
          params: {
            origin: { type: :point, default: [0, 0, 0], desc: 'inside SW corner of the room, mm' },
            rotation: { type: :number, default: 0 },
            room: { type: :array, default: [4000, 3200], desc: '[L (x), W (y)] inside room size, mm' },
            shape: { type: :enum, values: %w[straight l u galley], default: 'l' },
            run_a: { type: :array, default: ['drawer:600', 'sink:800', 'dishwasher:600'],
                     desc: 'south wall, listed west->east; for L/U it ends in the SE corner' },
            run_b: { type: :array, default: ['drawer:400', 'cooktop:900', 'drawer:500', 'fridge_tower:600'],
                     desc: 'L/U: east wall listed south->north from the corner' },
            run_c: { type: :array, default: ['base:600', 'oven_tower:600'],
                     desc: 'U: north wall listed east->west from the NE corner; galley: north wall west->east' },
            start_offset: { type: :number, default: 0, desc: 'straight/galley: distance of run A from west wall' },
            corner_width: { type: :number, default: 1100, min: 900, desc: 'blind corner base unit width' },
            island: { type: :boolean, default: false },
            island_length: { type: :number, default: 2400 },
            auto_fit: { type: :boolean, default: true,
                        desc: 'when a run is longer than its wall, drop the widest non-appliance unit (then the ' \
                              'first unit) until it fits, with a warning per removed unit; false = raise an error' },
            name: { type: :string, default: 'Kitchen' }
          }.merge(KITCHEN_COMMON)) do |p, ctx|
    l, w = p[:room].map(&:to_f)
    raise ArgumentError, 'kitchen_layout: room must be [L, W] > 1500 mm' unless l > 1500 && w > 1500

    base = KITCHEN_COMMON.keys.each_with_object({}) { |k, h| h[k.to_s] = p[k] }
    d = p[:depth]
    cw = p[:corner_width]
    void = [{ 'type' => 'void', 'width' => d }, { 'type' => 'filler', 'width' => 50 }]
    corner = { 'type' => 'corner', 'width' => cw }
    widths = ->(list) { Interiors.parse_modules(list).sum { |md| md[:width] } }
    # auto_fit: shorten a run that is too long for its wall instead of failing. Appliances and the
    # sink are kept as long as possible; plain drawers / bases go first, widest first.
    appliances = %w[sink cooktop hob fridge_tower oven_tower dishwasher fridge oven]
    fit = lambda do |list, extra, limit, label|
      list = Array(list).dup
      return list unless p[:auto_fit]

      while !list.empty? && widths.call(list) + extra > limit + 0.5
        mods = Interiors.parse_modules(list)
        idx = mods.each_index.reject { |i| appliances.include?(mods[i][:type]) }.max_by { |i| mods[i][:width] } || 0
        ctx.warn("auto_fit: #{label} did not fit the room - removed #{mods[idx][:type]} #{mods[idx][:width].round} mm")
        list.delete_at(idx)
      end
      list
    end
    run_a = p[:run_a]
    run_b = p[:run_b]
    if %w[l u].include?(p[:shape])
      run_a = fit.call(run_a, cw, l, 'run A')
      run_b = fit.call(run_b, d + 50 + (p[:shape] == 'u' ? cw : 0), w, 'run B')
    elsif p[:shape] == 'straight'
      run_a = fit.call(run_a, p[:start_offset], l, 'run A')
    end
    parent = Geo.group(ctx.entities, name: "#{p[:name]} #{p[:shape].upcase} #{l.round}x#{w.round}", tag: :kitchen)
    runs = {}
    ctx.within(parent.entities) do |sub|
      case p[:shape]
      when 'straight'
        a = run_a
        runs[:a] = sub.build('kitchen_run', base.merge('modules' => a, 'origin' => [p[:start_offset], 0, 0],
                                                       'name' => 'Run A'))
      when 'galley'
        runs[:a] = sub.build('kitchen_run', base.merge('modules' => p[:run_a], 'origin' => [p[:start_offset], 0, 0],
                                                       'name' => 'Run A'))
        lc = widths.call(p[:run_c])
        runs[:c] = sub.build('kitchen_run', base.merge('modules' => p[:run_c].reverse,
                                                       'origin' => [p[:start_offset] + lc, w, 0], 'rotation' => 180,
                                                       'name' => 'Run C'))
        aisle = w - 2 * d
        sub.warn("Galley aisle #{aisle.round} mm < 1219 mm (NKBA Guideline 6, two cooks)") if aisle < 1219
        sub.warn("Galley aisle #{aisle.round} mm < 1067 mm (NKBA Guideline 6, one cook)") if aisle < 1067
      else
        a = run_a + [corner]
        la = widths.call(a)
        raise ArgumentError, "run A (#{la.round} mm incl. corner) is longer than the room (#{l.round})" if la > l + 0.5

        runs[:a] = sub.build('kitchen_run', base.merge('modules' => a, 'origin' => [l - la, 0, 0],
                                                       'end_panels' => la < l - 1 ? 'start' : 'none', 'name' => 'Run A'))
        b = void + run_b
        lb0 = widths.call(b)
        raise ArgumentError, "run B (#{lb0.round} mm incl. corner void) is longer than the room (#{w.round})" if lb0 > w + 0.5

        if p[:shape] == 'u'
          lb = widths.call(b) + cw
          raise ArgumentError, "run B (#{lb.round} mm) is longer than the room (#{w.round})" if lb > w + 0.5

          gap = w - lb
          if gap >= 300
            b += [{ 'type' => 'base', 'width' => gap }]
          elsif gap > 0.5
            b += [{ 'type' => 'filler', 'width' => gap }]
          end
          b += [corner]
        end
        join = { 'counter_from' => d + 25, 'wall_from' => p[:wall_depth] }
        bo = base.merge(join).merge('modules' => b, 'origin' => [l, 0, 0], 'rotation' => 90, 'name' => 'Run B',
                        'end_panels' => p[:shape] == 'u' ? 'none' : 'end')
        runs[:b] = sub.build('kitchen_run', bo)
        if p[:shape] == 'u'
          c = void + p[:run_c]
          runs[:c] = sub.build('kitchen_run', base.merge(join).merge('modules' => c, 'origin' => [l, w, 0], 'rotation' => 180,
                                                         'end_panels' => 'end', 'name' => 'Run C'))
          aisle = l - 2 * d
          sub.warn("U-kitchen arms #{aisle.round} mm apart < 1524 mm (NKBA Guideline 6)") if aisle < 1524
        end
      end
      if p[:island]
        il = p[:island_length]
        x_lo = p[:shape] == 'u' ? d : 0.0
        x_hi = %w[l u].include?(p[:shape]) ? l - d : l
        ix = (x_lo + x_hi) / 2.0
        half = (d + 25 + 19 + 400) / 2.0
        iy = d + 1100 + half
        keys = %w[counter_height depth plinth worktop_thickness front_material carcass_material counter_material
                  handle handle_material ceiling_height]
        sub.build('kitchen_island', base.select { |k, _| keys.include?(k) }
                                     .merge('origin' => [ix, iy, 0], 'length' => il))
        side = (x_hi - x_lo - il) / 2.0
        sub.warn("Island side aisle #{side.round} mm < 1067 mm (NKBA Guideline 6)") if side < 1067 && x_hi < l
        back = w - (iy + half) - (p[:shape] == 'u' ? d : 0)
        sub.warn("Space behind island seating #{back.round} mm < 915 mm (NKBA Guideline 7/8)") if back < 915
      end
    end
    tri = KitchenKit.triangle_points(p.merge(run_a: run_a, run_b: run_b), l, w, d, cw)
    if tri
      t = ctx.calc('kitchen_work_triangle', 'sink' => tri[:sink], 'cooktop' => tri[:cooktop], 'fridge' => tri[:fridge])
      ctx.note("Work triangle legs #{t[:result][:legs_mm].values.join(' / ')} mm, total #{t[:result][:total_mm]} mm " \
               '(NKBA Guideline 3: 1219-2743 each, <= 7925 total).')
      t[:checks].reject { |c| c[:ok] }.each { |c| ctx.warn("#{c[:rule]}: #{c[:value]} (#{c[:limit]}, #{c[:source]})") }
    end
    ctx.note("Kitchen #{p[:shape]} in a #{l.round} x #{w.round} room. Blind corners: corner unit #{cw.round} + " \
             "#{d.round} void + 50 filler so doors and handles clear.") unless %w[straight galley].include?(p[:shape])
    Geo.place(parent, p[:origin], p[:rotation])
    ctx.track(parent)
  end

  module KitchenKit
    module_function

    # World (room) positions of the centre-front of sink, hob and fridge for a layout.
    def triangle_points(p, l, w, d, cw)
      pts = {}
      add = lambda do |list, &tf|
        Interiors.parse_modules(list).each do |md|
          key = { 'sink' => :sink, 'cooktop' => :cooktop, 'fridge' => :fridge, 'fridge_tower' => :fridge }[md[:type]]
          pts[key] ||= tf.call(md[:x0] + md[:width] / 2.0) if key
        end
      end
      void = [{ 'type' => 'void', 'width' => d }, { 'type' => 'filler', 'width' => 50 }]
      corner = { 'type' => 'corner', 'width' => cw }
      case p[:shape]
      when 'straight', 'galley'
        add.call(p[:run_a]) { |x| [p[:start_offset] + x, d] }
        if p[:shape] == 'galley'
          lc = Interiors.parse_modules(p[:run_c]).sum { |md| md[:width] }
          add.call(p[:run_c].reverse) { |x| [p[:start_offset] + lc - x, w - d] }
        end
      else
        a = p[:run_a] + [corner]
        la = Interiors.parse_modules(a).sum { |md| md[:width] }
        add.call(a) { |x| [l - la + x, d] }
        add.call(void + p[:run_b]) { |x| [l - d, x] }
        add.call(void + p[:run_c]) { |x| [l - x, w - d] } if p[:shape] == 'u'
      end
      pts.size == 3 ? pts : nil
    end
  end

  builder('kitchen_island',
          category: 'kitchen',
          description: 'Kitchen island: working-side base units (drawers, optional sink/hob) facing -Y, ' \
                       'finished back panel, worktop with seating overhang on +Y, optional waterfall ends, bar ' \
                       'stools at 600 mm per seat (NKBA Guideline 9 knee space) and pendant lights. Origin = ' \
                       'centre of the island at floor level.',
          params: {
            origin: { type: :point, default: [0, 0, 0] },
            rotation: { type: :number, default: 0 },
            length: { type: :number, default: 2400, min: 900 },
            modules: { type: :array, default: [], desc: 'working side, empty = drawers/base filling the length' },
            seating: { type: :boolean, default: true },
            seat_overhang: { type: :number, default: 400, desc: 'knee space, NKBA Guideline 9: 15 in (381) at 36 in counters' },
            waterfall: { type: :boolean, default: true, desc: 'worktop material down both ends' },
            pendants: { type: :boolean, default: true },
            counter_height: { type: :number, default: 900 },
            depth: { type: :number, default: 600 },
            plinth: { type: :number, default: 150 },
            worktop_thickness: { type: :number, default: 30 },
            front_material: { type: :string, default: 'mdf_lacquer_white' },
            carcass_material: { type: :string, default: 'mdf_lacquer_white' },
            counter_material: { type: :string, default: 'marble_carrara' },
            handle: { type: :enum, values: %w[bar knob handleless none], default: 'bar' },
            handle_material: { type: :string, default: 'stainless' },
            stool_material: { type: :string, default: 'leather_cognac' },
            ceiling_height: { type: :number, default: 2800 }
          }) do |p, ctx|
    il = p[:length]
    wf = p[:waterfall] ? p[:worktop_thickness] : 0
    cab_len = il - 2 * wf
    mods = if p[:modules].empty?
             n = (cab_len / 600.0).round.clamp(1, 8)
             Array.new(n) { |i| { 'type' => i.even? ? 'drawer' : 'base', 'width' => cab_len / n } }
           else
             p[:modules]
           end
    mods = Interiors.parse_modules(mods)
    run_len = mods.sum { |md| md[:width] }
    o = KitchenKit.opts_defaults.merge(
      depth: p[:depth], counter_height: p[:counter_height], plinth: p[:plinth], top: p[:worktop_thickness],
      front: p[:front_material], carcass: p[:carcass_material], counter: p[:counter_material],
      handle_style: p[:handle], handle_mat: p[:handle_material], wall_cabinets: false, hood: 'none',
      backsplash: 'none', end_panels: [false, false]
    )
    ov = p[:seating] ? p[:seat_overhang] : 25
    back = 19
    y_front = -(p[:depth] + 25)
    y_back = back + ov
    shift = -(y_front + y_back) / 2.0
    g = Geo.group(ctx.entities, name: "Kitchen island #{il.round}", tag: :kitchen)
    e = g.entities
    cab = InteriorKit.sub(e, 'Island cabinets')
    info = KitchenKit.draw_run(cab.entities, mods, o.merge(counter_from: 1e9))
    Geo.place(cab, [run_len / 2.0, shift, 0], 180)
    ch = p[:counter_height]
    t = p[:worktop_thickness]
    InteriorKit.box(e, -run_len / 2.0, shift, 0, run_len, back, ch - t, p[:front_material], 'Island back panel')
    sinks = mods.select { |md| md[:type] == 'sink' }
    holes = sinks.map do |md|
      cx = run_len / 2.0 - (md[:x0] + md[:width] / 2.0)
      InteriorKit.rrect(cx, shift - (p[:depth] + 25) / 2.0 - 10, [md[:width] - 160, 760].min, 420, 18, 3)
    end
    InteriorKit.plate(e, Geo.rect(-il / 2.0, y_front + shift, il, y_back - y_front), holes, ch - t, t,
                      p[:counter_material], "Island worktop #{il.round}x#{(y_back - y_front).round}")
    if p[:waterfall]
      [-il / 2.0, il / 2.0 - t].each do |x|
        InteriorKit.box(e, x, y_front + shift, 0, t, y_back - y_front, ch - t, p[:counter_material], 'Waterfall end')
      end
    end
    oi = o.merge(depth: p[:depth])
    sinks.each do |md|
      sg = InteriorKit.sub(e, 'Island sink')
      KitchenKit.sink(sg.entities, md[:x0] + md[:width] / 2.0, oi, ch - t, md[:width])
      Geo.place(sg, [run_len / 2.0, shift, 0], 180)
    end
    mods.select { |md| md[:type] == 'cooktop' }.each do |md|
      hg = InteriorKit.sub(e, 'Island hob')
      KitchenKit.cooktop(hg.entities, md[:x0] + md[:width] / 2.0, ch, oi, md[:width])
      Geo.place(hg, [run_len / 2.0, shift, 0], 180)
    end
    if p[:seating]
      n = [(il / 600.0).floor, 1].max
      Geo.distribute(il, n, il / (2.0 * n)).each do |sx|
        InteriorKit.bar_stool(e, sx - il / 2.0, y_back + shift + 80, ch - 250, p[:stool_material])
      end
      ctx.warn("Seating overhang #{ov.round} mm < 381 mm (15 in) knee space for 36 in counters (NKBA Guideline 9)") if ov < 381
    end
    if p[:pendants]
      Geo.distribute(il, il > 2000 ? 3 : 2, il / 6.0).each do |px|
        InteriorKit.pendant(e, px - il / 2.0, 0, ch + 750, p[:ceiling_height])
      end
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.note("Island #{il.round} x #{(y_back - y_front).round} mm, worktop #{ch} mm; keep >= 1067 mm (42 in) " \
             'aisles all round, 1219 mm for two cooks (NKBA Guideline 6).')
    info[:island] = true
    ctx.track(g)
  end

  module InteriorKit
    module_function

    # Counter-height bar stool: upholstered seat, 4 splayed legs, foot ring.
    def bar_stool(ents, cx, cy, seat_z, mat)
      g = sub(ents, 'Bar stool')
      e = g.entities
      soft_box(e, cx - 210, cy - 200, seat_z - 70, 420, 400, 70, mat, 'Stool seat', r: 120)
      soft_box(e, cx - 190, cy + 140, seat_z + 20, 380, 70, 220, mat, 'Stool back', r: 30, bulge: 10)
      [[-1, -1], [1, -1], [1, 1], [-1, 1]].each do |sx, sy|
        rod(e, [cx + sx * 150, cy + sy * 140, seat_z - 70], [cx + sx * 190, cy + sy * 180, 0], 12, 'steel_black', 'Stool leg')
      end
      rr = [[-170, -160], [170, -160], [170, 160], [-170, 160], [-170, -160]]
      rr.each_cons(2) { |a, b| rod(e, [cx + a[0], cy + a[1], 300], [cx + b[0], cy + b[1], 300], 9, 'steel_black', 'Foot rest') }
      g
    end

    # Pendant light: cable from the ceiling, shade with warm glow underneath.
    def pendant(ents, cx, cy, bottom_z, ceiling_z)
      g = sub(ents, 'Pendant light')
      e = g.entities
      shade_h = 220
      rod(e, [cx, cy, bottom_z + shade_h], [cx, cy, ceiling_z], 2, 'steel_black', 'Pendant cable', 8)
      disc(e, cx, cy, ceiling_z - 25, 60, 25, 'steel_black', 'Ceiling canopy')
      turned(e, [[20, bottom_z + shade_h], [40, bottom_z + shade_h], [150, bottom_z + 15], [150, bottom_z],
                 [142, bottom_z], [20, bottom_z + shade_h - 12]], cx, cy, 'brass_brushed', 'Pendant shade', seg: 24)
      disc(e, cx, cy, bottom_z + 30, 45, 40, 'light_warm_glow', 'Pendant bulb glow', 16)
      g
    end
  end

  builder('kitchen_appliance',
          category: 'kitchen',
          description: 'A single kitchen appliance or fitting as its own group: French-door fridge, built-in ' \
                       'oven, microwave, gas/induction hob, chimney or box hood, undermount sink with faucet, ' \
                       'dishwasher. Origin = back-left corner on the floor (or worktop level for hob/sink), ' \
                       'front faces +Y.',
          params: {
            type: { type: :enum, values: %w[fridge oven microwave cooktop hood sink dishwasher], default: 'fridge' },
            origin: { type: :point, default: [0, 0, 0] },
            rotation: { type: :number, default: 0 },
            width: { type: :number, default: 0, desc: '0 = standard (fridge 900, others 600)' },
            finish: { type: :enum, values: %w[stainless black], default: 'stainless' },
            cooktop_type: { type: :enum, values: %w[gas induction], default: 'gas' },
            hood_style: { type: :enum, values: %w[chimney box], default: 'chimney' },
            ceiling_height: { type: :number, default: 2800, desc: 'for the hood chimney (relative to origin z)' }
          }) do |p, ctx|
    w = p[:width].to_f.positive? ? p[:width].to_f : (p[:type] == 'fridge' ? 900 : 600)
    o = KitchenKit.opts_defaults.merge(appliance: p[:finish] == 'black' ? 'appliance_black' : 'stainless',
                                       cooktop_type: p[:cooktop_type], hood: p[:hood_style],
                                       ceiling_height: p[:ceiling_height], counter_height: 0, hood_height: 0)
    g = Geo.group(ctx.entities, name: "#{p[:type].capitalize} #{w.round}", tag: :kitchen)
    e = g.entities
    case p[:type]
    when 'fridge' then KitchenKit.fridge_freestanding(e, 0, w, o)
    when 'oven' then KitchenKit.built_in_oven(e, 0, 0, w, o)
    when 'microwave' then KitchenKit.microwave(e, 0, 0, w, o)
    when 'cooktop' then KitchenKit.cooktop(e, w / 2.0, 0, o, w)
    when 'sink' then KitchenKit.sink(e, w / 2.0, o, 0, w + 160)
    when 'dishwasher'
      InteriorKit.box(e, 0, 20, 0, w, 560, 820, 'steel_black', 'Dishwasher body')
      KitchenKit.dishwasher_steel(e, 0, w, 0, 820, o)
    when 'hood'
      mods = Interiors.parse_modules(["cooktop:#{w}"])
      KitchenKit.hoods(e, mods, o)
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.track(g)
  end
end
