# frozen_string_literal: true

module MzoryArchitect
  # Furniture and interior decor. Wall-backed pieces (sofa, bed, wardrobe,
  # TV unit, bookshelf, panelling, curtains): origin = wall face at the piece's
  # centre (or left end for panelling) at floor level, the piece projects +Y.
  # Free-standing pieces (coffee table, dining set, rug): origin = centre.
  module FurnKit
    module_function

    K = InteriorKit

    # Upholstered seating (sofa / armchair). n seats, optional chaise side.
    def seating(ents, n, o)
      sw = o[:seat_width]
      arm = o[:arm_width]
      dep = o[:depth]
      sh = o[:seat_height]
      bh = o[:back_height]
      leg_h = o[:legs] == 'plinth' ? 0.0 : 110.0
      cush = 140.0
      wtot = n * sw + 2 * arm
      x0 = -wtot / 2.0
      fab = o[:fabric]
      chaise = o[:chaise]
      cd = o[:chaise_depth]
      base_z = leg_h
      base_h = sh - cush - leg_h
      K.soft_box(ents, x0 + arm - 5, 0, base_z, n * sw + 10, dep, base_h, fab, 'Seat base', r: 25, bulge: 12)
      if chaise
        cx = chaise == 'right' ? x0 + arm + (n - 1) * sw : x0 + arm
        K.soft_box(ents, cx, dep - 40, base_z, sw, cd - dep + 40, base_h, fab, 'Chaise base', r: 25, bulge: 12)
      end
      K.soft_box(ents, x0 + arm - 5, 0, base_z, n * sw + 10, 210, bh - 60 - base_z, fab, 'Back frame', r: 40, bulge: 18)
      arm_h = sh + 190
      [[x0, chaise == 'left' ? cd : dep], [x0 + wtot - arm, chaise == 'right' ? cd : dep]].each do |ax, ad|
        K.soft_box(ents, ax, 0, base_z, arm, ad, arm_h - base_z, fab, 'Arm', r: [arm / 2.5, 60].min, bulge: 20)
      end
      n.times do |i|
        sx = x0 + arm + i * sw
        long = chaise && ((chaise == 'right' && i == n - 1) || (chaise == 'left' && i.zero?))
        K.soft_box(ents, sx + 3, 205, sh - cush, sw - 6, (long ? cd : dep) - 215, cush + 15, fab, long ? 'Chaise cushion' : 'Seat cushion',
                   r: 50, bulge: 28)
        bc = K.soft_box(ents, sx + 8, 190, sh, sw - 16, 190, bh - sh - 20, fab, 'Back cushion', r: 55, bulge: 35)
        bc.transform!(Geom::Transformation.rotation(K.pt(0, 380, sh), Geo::X_AXIS, Units.deg(9)))
      end
      if o[:legs] == 'plinth'
        K.box(ents, x0 + 60, 60, 0, wtot - 120, dep - 120, 15, 'steel_black', 'Recessed plinth')
      else
        lx = [x0 + 60, x0 + wtot - 60]
        lx += [0.0] if wtot > 2000
        ly = [60, dep - 60]
        lx.product(ly).each do |x, y|
          if o[:legs] == 'metal'
            K.leg(ents, x, y, 0, leg_h, 9, 9, 'steel_black', 'Metal leg')
          else
            K.leg(ents, x, y, 0, leg_h, 16, 24, o[:leg_material], 'Tapered leg')
          end
        end
        if chaise
          cx = chaise == 'right' ? x0 + wtot - 60 : x0 + 60
          K.leg(ents, cx, cd - 60, 0, leg_h, 16, 24, o[:legs] == 'metal' ? 'steel_black' : o[:leg_material], 'Chaise leg')
        end
      end
      o[:pillows].to_i.times do |i|
        px = i.even? ? x0 + arm + 40 + (i / 2) * 420 : x0 + wtot - arm - 490 - (i / 2) * 420
        pg = K.soft_box(ents, px, 400, sh + 5, 450, 140, 440, o[:pillow_fabric], 'Throw pillow', r: 60, bulge: 32)
        pg.transform!(Geom::Transformation.rotation(K.pt(0, 540, sh + 5), Geo::X_AXIS, Units.deg(14)))
      end
      wtot
    end

    def chair_definition(model, fabric, wood)
      # Upholstered dining chair made like the real piece (RealKit: smoothed, puffed, tapered splayed legs).
      # Local frame: seat centre at the origin, the sitter faces +Y (the table), the back is at -Y.
      K.definition(model, "Dining chair #{fabric}/#{wood} v4") do |e|
        k = RealKit
        sh = 470
        k.soft_block(e, 'Seat cushion', fabric, [0, 10, sh - 45], [470, 470, 90], 35, bulge: 0.14)
        k.soft_block(e, 'Seat frame', wood, [0, 10, sh - 105], [440, 430, 40], 6, seg: 2)
        [[-1, 1], [1, 1]].each_with_index do |(sx, _), i|
          k.leg(e, "Front leg #{i + 1}", wood, sx * 190, 190, 0, sh - 125, 26, 36, [sx * 8, 10])
        end
        top = 900
        lean = (top - sh) * Math.tan(10 * Math::PI / 180)
        [-1, 1].each_with_index do |sx, i|
          k.leg(e, "Rear leg and post #{i + 1}", wood, sx * 190, -190, 0, top - 90, 30, 28, [sx * 8, -18], [0, -lean * (top - 90) / (top - 30.0)])
        end
        bh = top - sh - 60
        k.soft_block(e, 'Upholstered back', fabric, [0, -205 - lean * 0.55, sh + 40 + bh / 2.0], [460, 60, bh], 28,
                     tilt: 10, bulge: 0.0)
      end
    end

    def lamp(ents, cx, cy, z, shade = 'fabric_linen')
      g = K.sub(ents, 'Table lamp')
      e = g.entities
      K.turned(e, [[0, z], [60, z], [70, z + 40], [75, z + 140], [40, z + 250], [12, z + 270], [0, z + 270]], cx, cy,
               'stone_travertine', 'Lamp base', seg: 24)
      K.turned(e, [[120, z + 290], [135, z + 290], [100, z + 500], [86, z + 500]], cx, cy, shade, 'Lamp shade', seg: 32)
      K.disc(e, cx, cy, z + 300, 60, 150, 'light_warm_glow', 'Lamp glow', 16)
      g
    end

    def nightstand(ents, cx, y, mat, handle_mat, width = 500)
      g = K.sub(ents, 'Nightstand')
      e = g.entities
      hw = width / 2.0
      K.box(e, cx - hw, y, 150, width, 400, 400, mat, 'Nightstand body')
      K.box(e, cx - hw + 5, y + 400, 360, width - 10, 18, 180, mat, 'Drawer front')
      K.box(e, cx - hw + 5, y + 400, 160, width - 10, 18, 190, mat, 'Drawer front')
      bar = width >= 400 ? 128 : 96
      [360 + 160, 160 + 165].each { |hz| K.handle(e, 'bar', cx, y + 418, hz, bar, :h, handle_mat) }
      lx = hw - 30
      [[-lx, 30], [lx, 30], [lx, 370], [-lx, 370]].each { |dx, dy| K.leg(e, cx + dx, y + dy, 0, 150, 10, 13, handle_mat, 'Nightstand leg') }
      lamp(e, cx, y + 200, 550)
      g
    end

    # Thin wavy (S-fold) fabric curtain in plan, extruded up.
    def wave_panel(ents, x0, x1, yc, amp, pitch, z0, z1, mat, name, thick = 3.0)
      len = x1 - x0
      waves = [(len / pitch).round, 1].max
      step = len / (waves * 8.0)
      top = (0..(waves * 8)).map { |i| x = x0 + i * step; [x, yc + amp * Math.sin(2 * Math::PI * (x - x0) / (len / waves))] }
      poly = top + top.reverse.map { |x, y| [x, y + thick] }
      g = K.sub(ents, name, mat)
      Geo.extrude_up(g.entities, poly, z1 - z0, z0)
      # Smooth the folds: without it every vertical facet edge draws as a black line (a "barcode").
      RealKit.smooth(g.entities, 60) if defined?(RealKit)
      g
    end
  end

  SEATING_PARAMS = {
    origin: { type: :point, default: [0, 0, 0], desc: 'centre of the back at floor level, mm' },
    rotation: { type: :number, default: 0 },
    seat_width: { type: :number, default: 650, desc: 'per seat cushion, mm' },
    arm_width: { type: :number, default: 180 },
    depth: { type: :number, default: 950 },
    seat_height: { type: :number, default: 430 },
    back_height: { type: :number, default: 820 },
    fabric: { type: :string, default: 'fabric_boucle', desc: 'fabric_linen, fabric_velvet_green, leather_cognac ...' },
    pillow_fabric: { type: :string, default: 'fabric_velvet_green' },
    legs: { type: :enum, values: %w[wood metal plinth], default: 'wood' },
    leg_material: { type: :string, default: 'walnut' }
  }.freeze

  builder('sofa',
          category: 'furniture',
          description: 'Upholstered sofa (2 or 3 seats, or L with chaise left/right): soft seat and leaning ' \
                       'back cushions with rounded edges, arms, base, tapered wood / metal legs or plinth, throw ' \
                       'pillows. Seat 430 mm, depth 950 mm (typical). Origin = back centre at floor.',
          params: SEATING_PARAMS.merge(
            type: { type: :enum, values: %w[2_seat 3_seat l_left l_right], default: '3_seat' },
            chaise_depth: { type: :number, default: 1600 },
            pillows: { type: :integer, default: 2, min: 0, max: 6 }
          )) do |p, ctx|
    n = p[:type] == '2_seat' ? 2 : 3
    chaise = { 'l_left' => 'left', 'l_right' => 'right' }[p[:type]]
    g = Geo.group(ctx.entities, name: "Sofa #{p[:type]}", tag: :furniture)
    w = FurnKit.seating(g.entities, n, p.merge(chaise: chaise))
    g.name = "Sofa #{p[:type]} #{w.round}x#{(chaise ? p[:chaise_depth] : p[:depth]).round}"
    Geo.place(g, p[:origin], p[:rotation])
    ctx.note("Sofa #{w.round} mm wide; keep 400-450 mm to the coffee table and >= 900 mm walkways (typical practice).")
    ctx.track(g)
  end

  builder('armchair',
          category: 'furniture',
          description: 'Armchair: modern lounge chair or classic wing chair (high back with wings), soft ' \
                       'cushions, tapered legs. Origin = back centre at floor.',
          params: SEATING_PARAMS.merge(
            style: { type: :enum, values: %w[modern wing], default: 'modern' },
            seat_width: { type: :number, default: 600 },
            arm_width: { type: :number, default: 150 },
            depth: { type: :number, default: 850 },
            fabric: { type: :string, default: 'fabric_velvet_blue' },
            pillows: { type: :integer, default: 0, min: 0, max: 1 }
          )) do |p, ctx|
    o = p.merge(chaise: nil)
    o[:back_height] = 1050 if p[:style] == 'wing' && p[:back_height] < 1000
    g = Geo.group(ctx.entities, name: "Armchair #{p[:style]}", tag: :furniture)
    w = FurnKit.seating(g.entities, 1, o)
    if p[:style] == 'wing'
      [-w / 2.0, w / 2.0 - p[:arm_width]].each do |x|
        InteriorKit.soft_box(g.entities, x, 0, p[:seat_height] + 150, p[:arm_width], 380, o[:back_height] - p[:seat_height] - 150,
                             p[:fabric], 'Wing', r: 50, bulge: 20)
      end
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.track(g)
  end

  builder('coffee_table',
          category: 'furniture',
          description: 'Coffee table: rectangular, round or oval top (marble, wood or glass) with bevelled ' \
                       'edge on tapered legs, a turned pedestal or a black steel frame with lower shelf. ' \
                       'Origin = centre at floor. Keep 400-450 mm to the sofa.',
          params: {
            origin: { type: :point, default: [0, 0, 0] },
            rotation: { type: :number, default: 0 },
            shape: { type: :enum, values: %w[rect round oval], default: 'rect' },
            size: { type: :array, default: [1200, 600], desc: '[length, width] (round: [diameter])' },
            height: { type: :number, default: 420 },
            top_material: { type: :string, default: 'marble_carrara' },
            base: { type: :enum, values: %w[legs pedestal frame], default: 'legs' },
            base_material: { type: :string, default: 'walnut' }
          }) do |p, ctx|
    l = p[:size][0].to_f
    w = (p[:size][1] || l).to_f
    w = l if p[:shape] == 'round'
    h = p[:height]
    t = p[:top_material].to_s.start_with?('glass') ? 10.0 : 25.0
    g = Geo.group(ctx.entities, name: "Coffee table #{p[:shape]} #{l.round}x#{w.round}", tag: :furniture)
    e = g.entities
    if p[:shape] == 'rect'
      InteriorKit.loft(InteriorKit.sub(e, 'Table top', p[:top_material]).entities,
                       [[InteriorKit.rrect(0, 0, l - 8, w - 8, 20, 3), h - t],
                        [InteriorKit.rrect(0, 0, l, w, 24, 3), h - t * 0.7],
                        [InteriorKit.rrect(0, 0, l, w, 24, 3), h - t * 0.2],
                        [InteriorKit.rrect(0, 0, l - 6, w - 6, 21, 3), h]])
    else
      r = w / 2.0
      InteriorKit.turned(e, [[0, h - t], [r - 8, h - t], [r, h - t * 0.7], [r, h - t * 0.2], [r - 4, h], [0, h]], 0, 0,
                         p[:top_material], 'Table top', sx: l / w, sy: 1.0, seg: 40)
    end
    case p[:base]
    when 'pedestal'
      InteriorKit.turned(e, [[0, 0], [[w, l].min * 0.3, 0], [[w, l].min * 0.3, 15], [70, 80], [55, h - t - 30],
                             [120, h - t], [0, h - t]], 0, 0, p[:base_material], 'Pedestal base', sx: l / w, seg: 32)
    when 'frame'
      fl = l - 80
      fw = w - 80
      [[-fl / 2, -fw / 2], [fl / 2, -fw / 2], [fl / 2, fw / 2], [-fl / 2, fw / 2]].each do |x, y|
        InteriorKit.box(e, x - 10, y - 10, 0, 20, 20, h - t, 'steel_black', 'Frame leg')
      end
      InteriorKit.box(e, -fl / 2, -fw / 2, 100, fl, fw, 18, p[:base_material], 'Lower shelf')
      InteriorKit.box(e, -fl / 2, -fw / 2 - 10, h - t - 20, fl, 20, 20, 'steel_black', 'Frame rail')
      InteriorKit.box(e, -fl / 2, fw / 2 - 10, h - t - 20, fl, 20, 20, 'steel_black', 'Frame rail')
    else
      ins = 90
      [[-l / 2 + ins, -w / 2 + ins], [l / 2 - ins, -w / 2 + ins], [l / 2 - ins, w / 2 - ins], [-l / 2 + ins, w / 2 - ins]].each do |x, y|
        InteriorKit.leg(e, x, y, 0, h - t, 14, 22, p[:base_material], 'Tapered leg')
      end
      InteriorKit.box(e, -l / 2 + ins, -w / 2 + ins - 10, h - t - 60, l - 2 * ins, 20, 60, p[:base_material], 'Apron')
      InteriorKit.box(e, -l / 2 + ins, w / 2 - ins - 10, h - t - 60, l - 2 * ins, 20, 60, p[:base_material], 'Apron')
    end
    InteriorKit.box(e, l * 0.1, -w * 0.15, h, 220, 160, 35, 'walnut', 'Coffee-table books') if l > 800
    Geo.place(g, p[:origin], p[:rotation])
    ctx.track(g)
  end

  builder('dining_set',
          category: 'furniture',
          description: 'Dining table (rectangular or round, 750 mm high, bevelled solid top) with n ' \
                       'upholstered chairs (component instances) placed at 600 mm per diner, ends used for 6+ ' \
                       'seats. Origin = table centre at floor. Leave 900-1100 mm from table edge to walls.',
          params: {
            origin: { type: :point, default: [0, 0, 0] },
            rotation: { type: :number, default: 0 },
            shape: { type: :enum, values: %w[rect round], default: 'rect' },
            length: { type: :number, default: 1800 },
            width: { type: :number, default: 900, desc: 'round: diameter = length' },
            height: { type: :number, default: 750 },
            chairs: { type: :integer, default: 6, min: 0, max: 12 },
            top_material: { type: :string, default: 'walnut' },
            leg_material: { type: :string, default: 'walnut' },
            chair_fabric: { type: :string, default: 'fabric_linen' }
          }) do |p, ctx|
    l = p[:length]
    w = p[:shape] == 'round' ? l : p[:width]
    h = p[:height]
    g = Geo.group(ctx.entities, name: "Dining set #{p[:shape]} #{l.round}x#{w.round} + #{p[:chairs]} chairs", tag: :furniture)
    e = g.entities
    if p[:shape] == 'round'
      r = l / 2.0
      InteriorKit.turned(e, [[0, h - 40], [r - 10, h - 40], [r, h - 28], [r, h - 4], [r - 4, h], [0, h]], 0, 0,
                         p[:top_material], 'Table top', seg: 48)
      InteriorKit.turned(e, [[0, 0], [r * 0.45, 0], [r * 0.45, 20], [90, 90], [70, h - 120], [r * 0.35, h - 40], [0, h - 40]],
                         0, 0, p[:leg_material], 'Pedestal', seg: 32)
    else
      # Solid top with an eased 4 mm edge, tapered legs and a recessed apron on all four sides.
      k = RealKit
      k.soft_block(e, 'Table top 40 mm (eased edge)', p[:top_material], [0, 0, h - 20], [l, w, 40], 4, seg: 3)
      ins = 110
      [[-1, -1], [1, -1], [1, 1], [-1, 1]].each_with_index do |(sx, sy), i|
        k.leg(e, "Table leg #{i + 1}", p[:leg_material], sx * (l / 2.0 - ins), sy * (w / 2.0 - ins), 0, h - 40, 45, 70)
      end
      ax = l - 2 * ins
      ay = w - 2 * ins
      [[0, -(w / 2.0 - ins), ax, 22], [0, w / 2.0 - ins, ax, 22]].each do |cx, cy, sx, sy|
        k.soft_block(e, 'Apron', p[:leg_material], [cx, cy, h - 40 - 45], [sx, sy, 90], 3, seg: 1)
      end
      [[-(l / 2.0 - ins), 0], [l / 2.0 - ins, 0]].each do |cx, cy|
        k.soft_block(e, 'Apron', p[:leg_material], [cx, cy, h - 40 - 45], [22, ay, 90], 3, seg: 1)
      end
    end
    n = p[:chairs]
    if n.positive?
      cdef = FurnKit.chair_definition(ctx.model, p[:chair_fabric], p[:leg_material])
      places = []
      if p[:shape] == 'round'
        n.times do |i|
          a = 360.0 * i / n - 90
          rr = l / 2.0 + 180
          places << [rr * Math.cos(Units.deg(a)), rr * Math.sin(Units.deg(a)), a + 90]
        end
      else
        ends = n >= 6 && l >= 1500 ? 2 : 0
        side = n - ends
        top_n = (side / 2.0).ceil
        bot_n = side - top_n
        Geo.distribute(l, bot_n, l / (2.0 * [bot_n, 1].max)).each { |x| places << [x - l / 2.0, -w / 2.0 - 180, 0] }
        Geo.distribute(l, top_n, l / (2.0 * [top_n, 1].max)).each { |x| places << [x - l / 2.0, w / 2.0 + 180, 180] }
        if ends == 2
          places << [-l / 2.0 - 180, 0, -90]
          places << [l / 2.0 + 180, 0, 90]
        end
        per = l / [top_n, 1].max
        ctx.warn("Only #{per.round} mm per diner along the table (600 mm typical)") if per < 580
      end
      places.each { |x, y, rot| InteriorKit.instance(e, cdef, x, y, 0, rot) }
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.note('Allow 900 mm from table edge to wall for chairs, 1100 mm where people pass behind (typical practice).')
    ctx.track(g)
  end

  BED_SIZES = { 'single' => 900, 'double' => 1400, 'queen' => 1600, 'king' => 1800, 'super_king' => 2000 }.freeze

  builder('bed',
          category: 'furniture',
          description: 'Bed with channel-tufted upholstered (or wooden) headboard, base on legs, 250 mm ' \
                       'mattress, duvet with folded top and side drop, pillows, throw across the foot, and ' \
                       'nightstands with drawers and table lamps. Sizes single 900 / double 1400 / queen 1600 / ' \
                       'king 1800 / super-king 2000 x 2000. Origin = wall face at the bed centreline.',
          params: {
            origin: { type: :point, default: [0, 0, 0] },
            rotation: { type: :number, default: 0 },
            size: { type: :enum, values: BED_SIZES.keys, default: 'queen' },
            length: { type: :number, default: 2000 },
            headboard: { type: :enum, values: %w[channel panel wood], default: 'channel' },
            headboard_height: { type: :number, default: 1200 },
            fabric: { type: :string, default: 'fabric_linen' },
            bedding_material: { type: :string, default: 'cotton_white', desc: 'duvet / sheets (white cotton)' },
            throw_material: { type: :string, default: 'fabric_velvet_green' },
            wood_material: { type: :string, default: 'walnut' },
            nightstands: { type: :boolean, default: true },
            nightstand_width: { type: :number, default: 500, min: 300, max: 700,
                                desc: 'width of each nightstand, mm (narrow rooms: 350-400)' },
            metal_material: { type: :string, default: 'brass_brushed' }
          }) do |p, ctx|
    # Every soft part is a smoothed RealKit mesh (no visible facets), the parts never share a plane
    # (no z-fighting), channels bulge forward like real piped tufting, and pillows lean on the headboard.
    bw = BED_SIZES[p[:size]].to_f
    bl = p[:length]
    hh = p[:headboard_height].to_f
    hb = 90.0
    g = Geo.group(ctx.entities, name: "Bed #{p[:size]} #{bw.round}x#{bl.round}", tag: :furniture)
    e = g.entities
    hw = bw + 160
    soft = ->(name, mat, c, size, r, tilt: 0, bulge: 0.0) { RealKit.soft_block(e, name, mat, c, size, r, tilt: tilt, bulge: bulge, seg: 4) }
    case p[:headboard]
    when 'channel'
      # Back panel, then vertical channels sewn side by side that puff forward; tops flush, no gaps.
      soft.call('Headboard back', p[:fabric], [0, 25, (250 + hh) / 2.0], [hw, 50, hh - 250], 12)
      n = [(hw / 170.0).round, 5].max
      cw = hw / n
      n.times do |i|
        soft.call('Headboard channel', p[:fabric], [-hw / 2.0 + cw * (i + 0.5), 70, (270 + hh - 10) / 2.0],
                  [cw + 1, hh - 270 - 10, 50], [cw / 2.0 - 3, 22].min, tilt: -90, bulge: 0.35)
      end
    when 'panel'
      soft.call('Headboard panel', p[:fabric], [0, hb / 2.0, (250 + hh) / 2.0], [hw, hh - 250, hb], 35, tilt: -90, bulge: 0.25)
    else
      InteriorKit.box(e, -hw / 2.0, 0, 0, hw, 40, hh, p[:wood_material], 'Wooden headboard')
      hb = 40.0
    end
    y0 = hb + 5
    soft.call('Upholstered base', p[:fabric], [0, y0 + (bl + 60) / 2.0, 90 + 145], [bw + 60, bl + 60, 290], 28, bulge: 0.04)
    [[-1, 0.06], [1, 0.06], [1, 0.97], [-1, 0.97]].each do |sx, fy|
      InteriorKit.leg(e, sx * (bw / 2.0 - 30), y0 + (bl + 60) * fy, 0, 90, 14, 18, p[:wood_material], 'Bed leg')
    end
    mz = 385.0
    soft.call('Mattress 250 (fitted sheet)', p[:bedding_material], [0, y0 + 30 + bl / 2.0, mz + 125], [bw, bl, 250], 45, bulge: 0.06)
    top = mz + 250
    # Sleeping pillows propped on the headboard (60 deg), decorative cushions in front of them.
    np = bw >= 1400 ? 2 : 1
    pw = np == 2 ? [bw / 2.0 - 50, 720].min : 680.0
    xs = Geo.distribute(bw, np, bw / (2.0 * np)).map { |x| x - bw / 2.0 }
    xs.each do |x|
      soft.call('Pillow', p[:bedding_material], [x, y0 + 30 + 200, top + 215], [pw, 480, 170], 70, tilt: -60, bulge: 0.35)
      soft.call('Decorative cushion', p[:throw_material], [x, y0 + 30 + 400, top + 190], [[pw - 200, 480].min, 450, 150], 60,
                tilt: -72, bulge: 0.4)
    end
    # Duvet: a soft slab over the top that drapes down both sides and the foot, folded back at the head.
    dy = y0 + 30 + 560
    dl = bl - 560 + 35
    soft.call('Duvet', p[:bedding_material], [0, dy + dl / 2.0, top + 36], [bw + 70, dl, 60], 30, bulge: 0.25)
    [-1, 1].each do |sx|
      soft.call('Duvet side drop', p[:bedding_material], [sx * (bw / 2.0 + 28), dy + dl / 2.0, top - 95], [22, dl - 10, 230], 10)
    end
    soft.call('Duvet foot drop', p[:bedding_material], [0, y0 + 30 + bl + 28, top - 95], [bw + 60, 22, 230], 10)
    soft.call('Duvet fold', p[:bedding_material], [0, dy + 120, top + 78], [bw + 72, 300, 55], 25, bulge: 0.3)
    # Throw across the foot with short drops.
    ty = y0 + 30 + bl - 330
    soft.call('Throw', p[:throw_material], [0, ty, top + 80], [bw + 120, 460, 18], 8, bulge: 0.1)
    [-1, 1].each do |sx|
      soft.call('Throw drop', p[:throw_material], [sx * (bw / 2.0 + 52), ty, top - 60], [16, 440, 250], 6)
    end
    if p[:nightstands]
      nsw = p[:nightstand_width]
      [-1, 1].each do |sx|
        FurnKit.nightstand(e, sx * (hw / 2.0 + 50 + nsw / 2.0), 0, p[:wood_material], p[:metal_material], nsw)
      end
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.note("Bed #{bw.round}x#{bl.round}, top of mattress #{top.round} mm. Keep 600-700 mm at the sides and " \
             '700-900 mm at the foot (typical practice).')
    ctx.track(g)
  end

  builder('wardrobe',
          category: 'furniture',
          description: 'Built-in wardrobe: carcass 600 deep, plinth, hinged doors (~450-500 mm each) with long ' \
                       'bar handles or handleless, or sliding doors (2-3 overlapping panels on aluminium ' \
                       'tracks, optional mirror panel). Interior hanging rail and shelf. Origin = wall face at ' \
                       'the wardrobe centre.',
          params: {
            origin: { type: :point, default: [0, 0, 0] },
            rotation: { type: :number, default: 0 },
            width: { type: :number, default: 2400 },
            height: { type: :number, default: 2400 },
            depth: { type: :number, default: 600 },
            type: { type: :enum, values: %w[hinged sliding], default: 'hinged' },
            handle: { type: :enum, values: %w[bar knob handleless], default: 'bar' },
            material: { type: :string, default: 'mdf_lacquer_white' },
            handle_material: { type: :string, default: 'brass_brushed' },
            mirror_panel: { type: :boolean, default: false }
          }) do |p, ctx|
    w = p[:width]
    h = p[:height]
    d = p[:depth]
    g = Geo.group(ctx.entities, name: "Wardrobe #{p[:type]} #{w.round}x#{h.round}", tag: :furniture)
    e = g.entities
    x0 = -w / 2.0
    pl = 80.0
    InteriorKit.box(e, x0 + 40, d - 80, 0, w - 80, 18, pl, p[:material], 'Plinth')
    InteriorKit.box(e, x0, 0, pl, 18, d - 22, h - pl, p[:material], 'Side panel L')
    InteriorKit.box(e, x0 + w - 18, 0, pl, 18, d - 22, h - pl, p[:material], 'Side panel R')
    InteriorKit.box(e, x0 + 18, 0, pl, w - 36, d - 22, 18, p[:material], 'Bottom')
    InteriorKit.box(e, x0 + 18, 0, h - 18, w - 36, d - 22, 18, p[:material], 'Top')
    InteriorKit.box(e, x0 + 18, 0, pl + 18, w - 36, 8, h - pl - 36, p[:material], 'Back panel')
    InteriorKit.box(e, x0 + 18, 8, h - 400, w - 36, d - 60, 18, p[:material], 'Hat shelf')
    InteriorKit.rod(e, [x0 + 18, d / 2.0 - 20, h - 460], [x0 + w - 18, d / 2.0 - 20, h - 460], 12, 'chrome', 'Hanging rail')
    fz = pl
    fh = h - pl
    if p[:type] == 'hinged'
      n = [(w / 500.0).round, 1].max
      dw = w / n
      n.times do |i|
        x = x0 + i * dw
        InteriorKit.box(e, x + 1.5, d - 20, fz, dw - 3, 19, fh - 3, p[:material], 'Wardrobe door')
        hx = i.even? ? x + dw - 50 : x + 50
        if p[:handle] == 'handleless'
          InteriorKit.box(e, hx - 10, d - 1, fz + fh / 2.0 - 300, 20, 2, 600, 'aluminium_dark', 'Recessed grip')
        else
          InteriorKit.handle(e, p[:handle], hx, d - 1, fz + 1050, p[:handle] == 'bar' ? 600 : 0, :v, p[:handle_material])
        end
      end
    else
      n = w > 2600 ? 3 : 2
      pw = w / n + 40
      n.times do |i|
        x = x0 + i * (w - pw) / (n - 1).to_f
        y = i.even? ? d - 20 : d - 45
        mat = p[:mirror_panel] && i == n / 2 ? 'mirror' : p[:material]
        InteriorKit.box(e, x, y, fz + 10, pw, 19, fh - 50, mat, 'Sliding door panel')
        InteriorKit.box(e, x + 4, y + 19, fz + 10, 18, 4, fh - 50, 'aluminium_silver', 'Door edge profile')
      end
      InteriorKit.box(e, x0 + 18, d - 50, h - 40, w - 36, 50, 40, 'aluminium_silver', 'Top track')
      InteriorKit.box(e, x0 + 18, d - 50, fz, w - 36, 50, 10, 'aluminium_silver', 'Bottom track')
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.note('Keep >= 900 mm in front of hinged doors (typical practice); sliding doors need ~650 mm usable depth.')
    ctx.track(g)
  end

  builder('tv_unit',
          category: 'furniture',
          description: 'Media wall: floating low cabinet with flap fronts, timber slat feature panel and a ' \
                       'wall-mounted 16:9 TV (screen centre ~1000-1100 mm for seated viewing, typical), ' \
                       'optional soundbar and LED back-glow. Origin = wall face at the centre, floor.',
          params: {
            origin: { type: :point, default: [0, 0, 0] },
            rotation: { type: :number, default: 0 },
            width: { type: :number, default: 2000 },
            height: { type: :number, default: 400 },
            depth: { type: :number, default: 420 },
            bottom: { type: :number, default: 250, desc: 'floating height above floor' },
            tv_size_in: { type: :number, default: 65 },
            tv_centre: { type: :number, default: 1100 },
            slat_panel: { type: :boolean, default: true },
            panel_height: { type: :number, default: 2400 },
            material: { type: :string, default: 'walnut' },
            slat_material: { type: :string, default: 'oak' }
          }) do |p, ctx|
    w = p[:width]
    g = Geo.group(ctx.entities, name: "TV unit #{w.round} + #{p[:tv_size_in].round}in TV", tag: :furniture)
    e = g.entities
    y0 = 0.0
    if p[:slat_panel]
      pw = w + 400
      InteriorKit.box(e, -pw / 2.0, 0, 0, pw, 12, p[:panel_height], 'felt_black', 'Acoustic felt backing')
      sdef = InteriorKit.definition(ctx.model, "Slat 40x20x#{p[:panel_height].round}") do |se|
        InteriorKit.box(se, 0, 0, 0, 40, 20, p[:panel_height], p[:slat_material], 'Slat')
      end
      n = (pw / 60.0).floor
      n.times { |i| InteriorKit.instance(e, sdef, -pw / 2.0 + 10 + i * 60, 12, 0) }
      y0 = 32.0
    end
    b = p[:bottom]
    InteriorKit.box(e, -w / 2.0, y0, b, w, p[:depth] - 20, p[:height], p[:material], 'TV cabinet carcass')
    n = [(w / 600.0).round, 2].max
    fw = w / n
    n.times do |i|
      InteriorKit.box(e, -w / 2.0 + i * fw + 1.5, y0 + p[:depth] - 20, b, fw - 3, 19, p[:height] - 3, p[:material], 'Flap front')
    end
    InteriorKit.box(e, -w / 2.0 + 20, y0 + 40, b - 4, w - 40, 10, 4, 'light_warm_glow', 'LED glow under cabinet')
    diag = p[:tv_size_in] * 25.4
    tw = diag * 0.8716
    th = diag * 0.4903
    tz = p[:tv_centre] - th / 2.0
    tv = InteriorKit.sub(e, "TV #{p[:tv_size_in].round} in")
    InteriorKit.box(tv.entities, -tw / 2.0, y0 + 30, tz, tw, 28, th, 'appliance_black', 'TV body')
    InteriorKit.box(tv.entities, -tw / 2.0 + 6, y0 + 58, tz + 6, tw - 12, 1, th - 12, 'glass_tinted', 'Screen')
    InteriorKit.box(tv.entities, -250, y0, tz + th / 2.0 - 200, 500, 30, 400, 'steel_black', 'Wall bracket')
    InteriorKit.box(e, -tw * 0.35, y0 + 30, tz - 110, tw * 0.7, 90, 70, 'appliance_black', 'Soundbar')
    Geo.place(g, p[:origin], p[:rotation])
    ctx.note("TV #{p[:tv_size_in].round} in (#{tw.round}x#{th.round} mm): viewing distance ~#{(diag * 1.2).round}-" \
             "#{(diag * 2.5).round} mm (typical 1.2-2.5 x diagonal).")
    ctx.track(g)
  end

  builder('bookshelf',
          category: 'furniture',
          description: 'Bookshelf / shelving unit with sides, shelves, plinth and back, filled with book ' \
                       'clusters (component instances in varied heights and colours) and a few decor objects. ' \
                       'Origin = wall face at the centre, floor.',
          params: {
            origin: { type: :point, default: [0, 0, 0] },
            rotation: { type: :number, default: 0 },
            width: { type: :number, default: 1000 },
            height: { type: :number, default: 2100 },
            depth: { type: :number, default: 350 },
            shelves: { type: :integer, default: 5, min: 1, max: 10 },
            material: { type: :string, default: 'oak' },
            books: { type: :boolean, default: true }
          }) do |p, ctx|
    w = p[:width]
    h = p[:height]
    d = p[:depth]
    t = 22.0
    g = Geo.group(ctx.entities, name: "Bookshelf #{w.round}x#{h.round}", tag: :furniture)
    e = g.entities
    x0 = -w / 2.0
    InteriorKit.box(e, x0, 0, 0, t, d, h, p[:material], 'Side L')
    InteriorKit.box(e, x0 + w - t, 0, 0, t, d, h, p[:material], 'Side R')
    InteriorKit.box(e, x0 + t, 0, h - t, w - 2 * t, d, t, p[:material], 'Top')
    InteriorKit.box(e, x0 + t, 0, 0, w - 2 * t, d - 30, 80, p[:material], 'Plinth')
    InteriorKit.box(e, x0 + t, 0, 80, w - 2 * t, 6, h - 80 - t, p[:material], 'Back')
    pitch = (h - 80 - t) / (p[:shelves] + 1).to_f
    levels = (0..p[:shelves]).map { |i| 80 + i * pitch }
    levels.each_with_index do |z, i|
      InteriorKit.box(e, x0 + t, 6, z, w - 2 * t, d - 6, t, p[:material], i.zero? ? 'Bottom shelf' : 'Shelf')
    end
    if p[:books]
      colors = %w[#7A2E2E #2E4A6B #C9B48A #3E5A44 #D8D2C4 #5A4636 #8C8C8C #B5643C]
      defs = 3.times.map do |k|
        InteriorKit.definition(ctx.model, "Book cluster #{k + 1}") do |be|
          x = 0.0
          (6 + k * 2).times do |i|
            bt = 22 + ((i * 7 + k * 5) % 4) * 8
            bh = 200 + ((i * 13 + k * 11) % 5) * 22
            InteriorKit.box(be, x, 0, 0, bt, 160 + ((i + k) % 3) * 20, bh, colors[(i + k * 3) % colors.size], 'Book')
            x += bt + 1
          end
        end
      end
      levels.each_with_index do |z, i|
        next if z + t + 260 > h - t

        bx = x0 + t + 20 + (i % 2) * 120
        InteriorKit.instance(e, defs[i % 3], bx, 40, z + t)
        InteriorKit.turned(e, [[0, z + t], [45, z + t], [60, z + t + 80], [35, z + t + 200], [20, z + t + 210], [0, z + t + 210]],
                           x0 + w - t - 120 - (i % 2) * 80, d / 2.0, i.even? ? 'stone_travertine' : 'paint_terracotta', 'Vase', seg: 24)
      end
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.track(g)
  end

  builder('rug',
          category: 'decor',
          description: 'Area rug (rectangular or round) of real pile thickness with an inset contrast border. ' \
                       'Origin = centre on the floor. Size it so the front legs of the sofa / chairs sit on it.',
          params: {
            origin: { type: :point, default: [0, 0, 0] },
            rotation: { type: :number, default: 0 },
            shape: { type: :enum, values: %w[rect round], default: 'rect' },
            size: { type: :array, default: [2400, 1700], desc: '[length, width] or [diameter]' },
            thickness: { type: :number, default: 12 },
            material: { type: :string, default: 'rug_wool' },
            border_material: { type: :string, default: '#6B5A48' },
            border_width: { type: :number, default: 80, desc: '0 = none' }
          }) do |p, ctx|
    l = p[:size][0].to_f
    w = p[:shape] == 'round' ? l : (p[:size][1] || l).to_f
    t = p[:thickness]
    g = Geo.group(ctx.entities, name: "Rug #{p[:shape]} #{l.round}x#{w.round}", tag: :decor)
    e = g.entities
    if p[:shape] == 'round'
      InteriorKit.turned(e, [[0, 0], [l / 2.0 - 3, 0], [l / 2.0, t - 3], [l / 2.0 - 3, t], [0, t]], 0, 0, p[:material], 'Rug pile', seg: 48)
    else
      InteriorKit.loft(InteriorKit.sub(e, 'Rug pile', p[:material]).entities,
                       [[InteriorKit.rrect(0, 0, l, w, 15, 2), 0], [InteriorKit.rrect(0, 0, l - 6, w - 6, 12, 2), t]])
    end
    bwid = p[:border_width]
    if bwid.positive?
      outer = p[:shape] == 'round' ? Geo.arc(0, 0, l / 2.0 - 60, 0, 354, 59) : Geo.rect(-l / 2.0 + 60, -w / 2.0 + 60, l - 120, w - 120)
      inner = p[:shape] == 'round' ? Geo.arc(0, 0, l / 2.0 - 60 - bwid, 0, 354, 59) : Geo.rect(-l / 2.0 + 60 + bwid, -w / 2.0 + 60 + bwid, l - 120 - 2 * bwid, w - 120 - 2 * bwid)
      InteriorKit.plate(e, outer, [inner], t, 1, p[:border_material], 'Rug border')
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.track(g)
  end

  builder('curtains',
          category: 'decor',
          description: 'Curtains on a rod: wave-heading (S-fold) blackout/linen panels and a sheer layer, ' \
                       'open (stacked beside the window) or closed, rod with brackets and finials, 200-300 mm ' \
                       'past the window each side and hung high. Origin = wall face below the window centre, floor.',
          params: {
            origin: { type: :point, default: [0, 0, 0] },
            rotation: { type: :number, default: 0 },
            window_width: { type: :number, default: 1500 },
            rod_height: { type: :number, default: 2600, desc: 'rod centre above floor (hang high, near ceiling)' },
            extension: { type: :number, default: 250, desc: 'rod past the window each side' },
            state: { type: :enum, values: %w[open closed], default: 'open' },
            fabric: { type: :string, default: 'fabric_linen' },
            sheer: { type: :boolean, default: true },
            sheer_material: { type: :string, default: 'fabric_sheer', desc: 'translucent voile' },
            rod_material: { type: :string, default: 'brass_brushed' }
          }) do |p, ctx|
    half = p[:window_width] / 2.0 + p[:extension]
    rz = p[:rod_height]
    g = Geo.group(ctx.entities, name: "Curtains #{p[:window_width].round} #{p[:state]}", tag: :decor)
    e = g.entities
    InteriorKit.rod(e, [-half - 60, 140, rz], [half + 60, 140, rz], 14, p[:rod_material], 'Curtain rod 28 mm', 16)
    [-half - 60, half + 60].each do |x|
      InteriorKit.turned(e, [[0, rz - 30], [18, rz - 25], [30, rz], [18, rz + 25], [0, rz + 30]], x + (x.negative? ? -30 : 30), 140,
                         p[:rod_material], 'Finial', seg: 16)
    end
    [-half + 40, half - 40].each do |x|
      InteriorKit.rod(e, [x, 0, rz], [x, 140, rz], 8, p[:rod_material], 'Bracket')
      InteriorKit.rod(e, [x, 0, rz], [x, 6, rz], 30, p[:rod_material], 'Bracket rose', 16)
    end
    z0 = 10.0
    z1 = rz - 35
    if p[:state] == 'closed'
      FurnKit.wave_panel(e, -half, -3, 175, 40, 110, z0, z1, p[:fabric], 'Curtain panel L')
      FurnKit.wave_panel(e, 3, half, 175, 40, 110, z0, z1, p[:fabric], 'Curtain panel R')
    else
      st = [p[:window_width] * 0.16, 260].max
      FurnKit.wave_panel(e, -half, -half + st, 175, 65, 55, z0, z1, p[:fabric], 'Curtain stack L')
      FurnKit.wave_panel(e, half - st, half, 175, 65, 55, z0, z1, p[:fabric], 'Curtain stack R')
    end
    FurnKit.wave_panel(e, -half + 20, half - 20, 100, 25, 90, z0, z1, p[:sheer_material], 'Sheer voile') if p[:sheer]
    InteriorKit.rod(e, [-half, 100, rz - 40], [half, 100, rz - 40], 6, p[:rod_material], 'Sheer track') if p[:sheer]
    Geo.place(g, p[:origin], p[:rotation])
    ctx.note('Rod 150-250 mm above the window head (or just under the ceiling) and 200-300 mm past each side; ' \
             'fullness 2-2.5x; curtains 10 mm above the floor (typical practice).')
    ctx.track(g)
  end

  builder('wall_panelling',
          category: 'decor',
          description: 'Wall panelling on a wall face: vertical timber slats on black acoustic felt (component ' \
                       'instances), or classic boiserie (painted panel with swept moulding rectangles, chair ' \
                       'rail and skirting). Origin = left end of the wall face at floor; panelling along +X, ' \
                       'projecting +Y.',
          params: {
            origin: { type: :point, default: [0, 0, 0] },
            rotation: { type: :number, default: 0 },
            length: { type: :number, default: 3000 },
            height: { type: :number, default: 2700 },
            style: { type: :enum, values: %w[slats boiserie], default: 'slats' },
            slat_width: { type: :number, default: 40 },
            slat_gap: { type: :number, default: 20 },
            slat_depth: { type: :number, default: 20 },
            material: { type: :string, default: 'oak', desc: 'slats: oak/walnut; boiserie: paint_warm_white' },
            backing_material: { type: :string, default: 'felt_black' },
            panel_width: { type: :number, default: 700, desc: 'boiserie panel module width' },
            chair_rail: { type: :number, default: 900, desc: 'boiserie chair-rail height' },
            accent_material: { type: :string, default: '', desc: 'boiserie moulding colour (e.g. gold_leaf), empty = same' }
          }) do |p, ctx|
    l = p[:length]
    h = p[:height]
    g = Geo.group(ctx.entities, name: "Wall panelling #{p[:style]} #{l.round}x#{h.round}", tag: :decor)
    e = g.entities
    if p[:style] == 'slats'
      InteriorKit.box(e, 0, 0, 0, l, 9, h, p[:backing_material], 'Acoustic felt 9 mm')
      sw = p[:slat_width]
      pitch = sw + p[:slat_gap]
      n = ((l - sw) / pitch).floor + 1
      sdef = InteriorKit.definition(ctx.model, "Slat #{sw.round}x#{p[:slat_depth].round}x#{h.round} #{p[:material]}") do |se|
        InteriorKit.box(se, 0, 0, 0, sw, p[:slat_depth], h, p[:material], 'Slat')
      end
      start = (l - ((n - 1) * pitch + sw)) / 2.0
      n.times { |i| InteriorKit.instance(e, sdef, start + i * pitch, 9, 0) }
      ctx.note("#{n} slats #{sw.round} mm at #{pitch.round} mm pitch on felt; fix with adhesive + pins to battens.")
    else
      paint = p[:material] == 'oak' ? 'paint_warm_white' : p[:material]
      acc = p[:accent_material].to_s.empty? ? paint : p[:accent_material]
      InteriorKit.box(e, 0, 0, 0, l, 6, h, paint, 'MDF panel 6 mm (painted)')
      InteriorKit.box(e, 0, 6, 0, l, 14, 150, paint, 'Skirting 150')
      InteriorKit.box(e, 0, 6, 146, l, 18, 8, paint, 'Skirting top bead')
      cr = p[:chair_rail]
      InteriorKit.box(e, 0, 6, cr - 30, l, 22, 60, paint, 'Chair rail')
      n = [(l / p[:panel_width]).round, 1].max
      pw = l / n
      prof = [[0, -20], [0, 20], [-8, 20], [-18, 8], [-14, -6], [-6, -20]]
      rows = [[230, cr - 100], [cr + 110, h - 180]]
      n.times do |i|
        rows.each do |za, zb|
          next if zb - za < 200

          x1 = i * pw + 90
          x2 = (i + 1) * pw - 90
          mid = (x1 + x2) / 2.0
          path = [[mid, 6, za], [x2, 6, za], [x2, 6, zb], [x1, 6, zb], [x1, 6, za]]
          mg = InteriorKit.sub(e, 'Panel moulding', acc)
          Geo.sweep(mg.entities, prof, path, closed: true)
        end
      end
      InteriorKit.box(e, 0, 6, h - 60, l, 30, 60, paint, 'Top rail')
      ctx.note("Boiserie: #{n} bays of #{pw.round} mm, chair rail at #{cr.round} mm, mouldings 40 mm.")
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.track(g)
  end

  builder('floor_finish',
          category: 'floors',
          description: 'Floor finish over a room polygon: porcelain / marble / terrazzo tiles, parquet or ' \
                       'laminate as a layer of real thickness with its top at FFL (z), optional contrasting ' \
                       'border band and swept skirting (with door gaps). Reports area, perimeter and tile ' \
                       'quantities (tile_quantities).',
          params: {
            points: { type: :array, default: [[0, 0], [4000, 0], [4000, 3500], [0, 3500]], desc: '[[x,y],...] room, mm' },
            z: { type: :number, default: 0, desc: 'top of finish (FFL), mm' },
            thickness: { type: :number, default: 20, desc: 'finish + bed: tiles 20, marble 30, parquet 15, mm' },
            material: { type: :string, default: 'porcelain_600',
                        desc: 'porcelain_600, porcelain_grey_600, marble_carrara, marble_beige, terrazzo, oak_floor, parquet_basketweave' },
            tile_size: { type: :array, default: [600, 600], desc: 'for quantities, mm' },
            pattern: { type: :enum, values: %w[straight brick diagonal herringbone], default: 'straight' },
            border_width: { type: :number, default: 0, desc: 'contrast border band, 0 = none' },
            border_material: { type: :string, default: 'marble_nero' },
            skirting: { type: :boolean, default: true },
            skirting_height: { type: :number, default: 100 },
            skirting_material: { type: :string, default: '', desc: 'empty = same as floor (tiles) / paint for wood' },
            door_gaps: { type: :array, default: [], desc: '[[x, y, width], ...] door openings on the perimeter' },
            name: { type: :string, default: 'Floor finish' }
          }) do |p, ctx|
    poly = Interiors.ccw(p[:points])
    t = p[:thickness]
    z = p[:z]
    g = Geo.group(ctx.entities, name: "#{p[:name]} #{p[:material]}", tag: :floors)
    e = g.entities
    bw = p[:border_width]
    if bw.positive?
      inner = Interiors.inset(poly, bw)
      InteriorKit.plate(e, poly, [inner], z - t, t, p[:border_material], "Border band #{bw.round}")
      InteriorKit.plate(e, inner, [], z - t, t, p[:material], 'Field')
    else
      InteriorKit.plate(e, poly, [], z - t, t, p[:material], 'Finish layer')
    end
    area = Interiors.signed_area(poly) / 1e6
    per = Interiors.perimeter(poly) / 1000.0
    if p[:material].to_s =~ /oak|parquet|walnut|wood/
      ctx.note("Floor #{area.round(2)} m2, perimeter #{per.round(2)} m: order #{(area * (p[:pattern] == 'straight' ? 1.08 : 1.15)).round(1)} m2 " \
               'of boards (8 % straight / 15 % herringbone waste, rule of thumb) + underlay; 10 mm expansion gap under skirting.')
    else
      q = ctx.calc('tile_quantities', 'area_m2' => area, 'tile' => p[:tile_size], 'pattern' => p[:pattern])
      ctx.note("Floor #{area.round(2)} m2, perimeter #{per.round(2)} m: #{q[:result][:tiles]} tiles " \
               "#{p[:tile_size].join('x')} (#{q[:result][:waste_pct]} % waste) = #{q[:result][:boxes]} boxes, " \
               "grout ~#{q[:result][:grout_kg]} kg, adhesive ~#{q[:result][:adhesive_kg]} kg.")
    end
    if p[:skirting]
      mat = p[:skirting_material].to_s
      mat = p[:material].to_s =~ /oak|parquet|walnut/ ? 'paint_warm_white' : p[:material] if mat.empty?
      cw = poly.reverse.map { |x, y| [x, y] }
      if p[:door_gaps].empty?
        ctx.build('skirting', 'path' => cw, 'closed' => true, 'z' => z, 'height' => p[:skirting_height],
                              'material' => mat, 'profile' => mat.start_with?('paint') ? 'bevel' : 'flat')
      else
        gaps = p[:door_gaps].map do |gx, gy, gw|
          s = Interiors.loop_param(cw, [gx.to_f, gy.to_f])
          [s - gw.to_f / 2.0, s + gw.to_f / 2.0]
        end
        Interiors.loop_runs(cw, gaps).each do |run|
          ctx.build('skirting', 'path' => run, 'closed' => false, 'z' => z, 'height' => p[:skirting_height],
                                'material' => mat, 'profile' => mat.start_with?('paint') ? 'bevel' : 'flat')
        end
      end
    end
    ctx.track(g)
  end

  builder('skirting',
          category: 'floors',
          description: 'Skirting / baseboard swept along a wall path (mitred corners via Follow Me): flat ' \
                       'tile skirting, bevelled MDF or classic ogee. Walk the room CLOCKWISE (room on the right ' \
                       'of travel).',
          params: {
            path: { type: :array, default: [[0, 0], [0, 3500], [4000, 3500], [4000, 0]], desc: '[[x,y],...] wall faces, clockwise' },
            closed: { type: :boolean, default: true },
            z: { type: :number, default: 0 },
            height: { type: :number, default: 100 },
            thickness: { type: :number, default: 12 },
            profile: { type: :enum, values: %w[flat bevel classic], default: 'bevel' },
            material: { type: :string, default: 'paint_warm_white' }
          }) do |p, ctx|
    pts = p[:path].map { |q| Interiors.xy(q) }
    raise ArgumentError, 'skirting: path needs at least 2 points' if pts.size < 2

    h = p[:height]
    t = p[:thickness]
    prof = case p[:profile]
           when 'flat' then [[0, 0], [t, 0], [t, h], [0, h]]
           when 'classic' then [[0, 0], [t, 0], [t, h * 0.55], [t * 0.65, h * 0.68], [t * 0.65, h * 0.85], [t * 0.3, h], [0, h]]
           else [[0, 0], [t, 0], [t, h - 8], [t - 5, h], [0, h]]
           end
    if p[:closed] && pts.size > 2
      i = (0...pts.size).max_by { |k| Geo.dist2(pts[k], pts[(k + 1) % pts.size]) }
      a = pts[i]
      b = pts[(i + 1) % pts.size]
      mid = [(a[0] + b[0]) / 2.0, (a[1] + b[1]) / 2.0]
      pts = [mid] + pts[(i + 1)..-1] + pts[0..i]
    end
    path = pts.map { |x, y| [x, y, p[:z]] }
    len = Interiors.perimeter(pts) - (p[:closed] ? 0 : Geo.dist2(pts.last, pts.first))
    g = Geo.group(ctx.entities, name: "Skirting #{h.round} (#{(len / 1000.0).round(1)} m)", tag: :floors, material: p[:material])
    Geo.sweep(g.entities, prof, path, closed: p[:closed])
    ctx.track(g)
  end
end
