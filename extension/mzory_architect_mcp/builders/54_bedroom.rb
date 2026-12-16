# frozen_string_literal: true

module MzoryArchitect
  # Realistic bedroom (and styling) pieces built like real joinery: eased 2-4 mm edges, 3 mm shadow gaps between
  # drawer fronts, tops overhanging 10 mm, tapered legs, soft upholstery, and styling props at real size.
  # Wall-backed pieces: origin = wall face at the piece centre, floor level; the piece projects +Y.
  module BedroomKit
    module_function

    K = InteriorKit
    R = RealKit

    # Joinery part with eased edges (r mm) - never a sharp box.
    def eased(e, name, mat, x, y, z, w, d, h, r = 2.5)
      return nil unless w > 1 && d > 1 && h > 1

      R.soft_block(e, name, mat, [x + w / 2.0, y + d / 2.0, z + h / 2.0], [w, d, h], [r, w / 3.0, d / 3.0, h / 3.0].min, seg: 2)
    end

    # Drawer chest: carcass, overhanging eased top, drawer grid with 3 mm gaps (taller drawers at the bottom),
    # handles, and tapered legs / recessed plinth / nothing (floating). x0 = left, y0 = wall, z0 = carcass bottom.
    def chest(e, o)
      x0 = o[:x0]
      y0 = o[:y0]
      w = o[:w]
      d = o[:d]
      h = o[:h]
      z0 = o[:z0]
      top_t = o[:top_t] || 25.0
      body_top = h - top_t
      eased(e, 'Carcass', o[:mat], x0, y0, z0, w, d - 20, body_top - z0, 3)
      eased(e, 'Top', o[:top_mat], x0 - 10, y0, body_top, w + 20, d + 10, top_t, o[:top_r] || 4)
      rows = o[:rows]
      cols = o[:cols]
      weights = (1..rows).map { |i| 1.0 + 0.12 * (rows - i) } # bottom drawer deepest
      tot = weights.sum
      avail = body_top - z0 - 3
      fy = y0 + d - 20
      z = z0 + 3
      cw = (w - 3.0) / cols
      fronts = 0
      weights.each do |wt|
        rh = avail * wt / tot
        cols.times do |c|
          x = x0 + 3 + c * cw
          eased(e, 'Drawer front', o[:front_mat] || o[:mat], x, fy, z, cw - 3, 19, rh - 3, 2)
          hz = z + rh / 2.0
          hx = x + (cw - 3) / 2.0
          case o[:handle]
          when 'bar' then K.handle(e, 'bar', hx, fy + 19, hz, [[cw * 0.35, 96].max, 192].min, :h, o[:metal])
          when 'knob' then K.handle(e, 'knob', hx, fy + 19, hz, 0, :h, o[:metal])
          else K.box(e, hx - 60, fy + 1, z + rh - 6, 120, 18, 2, 'felt_black', 'Finger-pull shadow')
          end
          fronts += 1
        end
        z += rh
      end
      case o[:base]
      when 'legs'
        inset = 40
        [[x0 + inset, y0 + inset], [x0 + w - inset, y0 + inset], [x0 + w - inset, y0 + d - inset - 20],
         [x0 + inset, y0 + d - inset - 20]].each do |lx, ly|
          sx = lx < x0 + w / 2.0 ? -8 : 8
          sy = ly < y0 + d / 2.0 ? -6 : 6
          R.leg(e, 'Tapered leg', o[:leg_mat] || o[:mat], lx, ly, 0, z0, 22, 34, [sx, sy])
        end
      when 'plinth'
        K.box(e, x0 + 40, y0 + 20, 0, w - 80, d - 80, z0, 'felt_black', 'Recessed plinth (shadow)')
      end
      fronts
    end

    # ---------------- styling props (real sizes) ----------------
    def sphere(e, name, mat, cx, cy, z, r, seg = 16)
      prof = (0..8).map { |i| a = -Math::PI / 2 + Math::PI * i / 8; [r * Math.cos(a), z + r + r * Math.sin(a)] }
      prof[0] = [0, z]
      prof[-1] = [0, z + 2 * r]
      K.turned(e, prof, cx, cy, mat, name, seg: seg)
    end

    def books(e, x, y, z, n, palette)
      h = 0.0
      n.times do |i|
        bw = [240, 225, 210, 200][i % 4]
        bd = [170, 160, 150, 145][i % 4]
        t = [32, 22, 40, 26][i % 4]
        eased(e, 'Book', palette[i % palette.size], x - bw / 2.0 + (i.odd? ? 6 : -4), y - bd / 2.0, z + h, bw, bd, t, 3)
        h += t
      end
      h
    end

    def vase(e, x, y, z, h, mat, stems: true)
      r = h * 0.28
      K.turned(e, [[0, z], [r * 0.7, z], [r, z + h * 0.35], [r * 0.85, z + h * 0.7], [r * 0.45, z + h * 0.92],
                   [r * 0.5, z + h], [0, z + h]], x, y, mat, 'Vase', seg: 32)
      return unless stems

      [[-1, 0.9], [1, 1.25], [0.3, 1.05]].each_with_index do |(s, k), i|
        top = [x + s * h * 0.35, y + (i - 1) * 25, z + h * (1 + k * 0.6)]
        K.rod(e, [x, y, z + h * 0.9], top, 2.5, 'bark', 'Branch stem', 6)
        R.soft_block(e, 'Leaf cluster', 'foliage', top, [70, 45, 50], 20, bulge: 0.2)
      end
    end

    def bowl(e, x, y, z, dia, mat, fruit)
      r = dia / 2.0
      K.turned(e, [[0, z], [r * 0.45, z], [r * 0.9, z + dia * 0.18], [r, z + dia * 0.3], [r - 6, z + dia * 0.3],
                   [r * 0.85, z + dia * 0.2], [0, z + 8]], x, y, mat, 'Bowl', seg: 36)
      fruit.each_with_index do |m, i|
        a = i * 2.4
        sphere(e, 'Fruit', m, x + Math.cos(a) * r * 0.35, y + Math.sin(a) * r * 0.35, z + 10 + (i > 2 ? 35 : 0), 38)
      end
    end

    def tray(e, x, y, z, w, d, mat)
      K.rslab(e, x - w / 2.0, y - d / 2.0, z, w, d, 6, 20, mat, 'Tray base')
      K.plate(e, K.rrect(x, y, w, d, 20, 3), [K.rrect(x, y, w - 12, d - 12, 14, 3)], z + 6, 22, mat, 'Tray rim')
    end

    def plant(e, x, y, z, h, pot_mat)
      pr = h * 0.18
      K.turned(e, [[0, z], [pr * 0.8, z], [pr, z + h * 0.35], [pr - 5, z + h * 0.35], [0, z + h * 0.33]], x, y, pot_mat,
               'Plant pot', seg: 28)
      [[0, 0, 0.55, 0.30], [-0.25, 0.1, 0.45, 0.22], [0.22, -0.12, 0.5, 0.24], [0.05, 0.2, 0.7, 0.2]].each do |dx, dy, hz, rr|
        R.soft_block(e, 'Foliage', 'foliage', [x + dx * h, y + dy * h, z + h * hz], [h * rr * 2, h * rr * 1.8, h * rr * 1.6],
                     h * rr * 0.8, bulge: 0.25)
      end
    end

    def kettle(e, x, y, z, mat)
      K.turned(e, [[0, z], [85, z], [95, z + 60], [80, z + 170], [45, z + 205], [12, z + 215], [0, z + 215]], x, y, mat,
               'Kettle body', seg: 32)
      K.rod(e, [x + 70, y, z + 120], [x + 135, y, z + 185], 9, mat, 'Kettle spout', 10)
      K.rod(e, [x - 80, y, z + 175], [x - 105, y, z + 110], 10, 'rubber_black', 'Kettle handle', 10)
      K.rod(e, [x - 40, y, z + 225], [x - 80, y, z + 175], 10, 'rubber_black', 'Kettle handle', 10)
    end

    def canisters(e, x, y, z, mat, lid)
      [[0, 200], [125, 160], [240, 120]].each do |dx, h|
        K.turned(e, [[0, z], [55, z], [55, z + h], [0, z + h]], x + dx, y, mat, 'Canister', seg: 28)
        K.turned(e, [[0, z + h], [58, z + h], [58, z + h + 18], [20, z + h + 22], [0, z + h + 22]], x + dx, y, lid,
                 'Canister lid', seg: 28)
      end
    end

    def board(e, x, y, z, w, d, mat)
      eased(e, 'Cutting board', mat, x - w / 2.0, y - d / 2.0, z, w, d, 28, 6)
    end

    def candle(e, x, y, z, h)
      K.disc(e, x, y, z, 35, h, 'plastic_white', 'Candle', 20)
      K.disc(e, x, y, z + h, 3, 18, 'light_warm_glow', 'Candle flame', 6)
    end

    BOOKS = ['#8C7B6B', '#D9CFC1', '#4F5A4F', '#B5A48C', '#2F3437'].freeze
  end

  # ------------------------------------------------------------------------------------------------------------
  builder('nightstand',
          category: 'furniture',
          description: 'Realistic bedside table: drawers (3 mm shadow gaps, eased edges, top overhanging 10 mm), ' \
                       'drawer + open shelf, or round pedestal (turned stem, bullnose top). Tapered splayed legs, ' \
                       'recessed plinth or wall-floating. Top height matched to the mattress (within 50 mm). ' \
                       'Optional table lamp. Origin = wall face at the centre, floor; projects +Y.',
          params: {
            origin: { type: :point, default: [0, 0, 0] },
            rotation: { type: :number, default: 0 },
            style: { type: :enum, values: %w[drawers drawer_shelf round_pedestal], default: 'drawers' },
            width: { type: :number, default: 500, min: 300 },
            depth: { type: :number, default: 400, min: 250 },
            height: { type: :number, default: 0, min: 0, desc: '0 = mattress_top - 20' },
            mattress_top: { type: :number, default: 630, desc: 'top of the mattress beside it, mm' },
            base: { type: :enum, values: %w[legs plinth floating], default: 'legs' },
            material: { type: :string, default: 'walnut' },
            top_material: { type: :string, default: '', desc: 'empty = same; e.g. marble_beige' },
            handle: { type: :enum, values: %w[bar knob pull], default: 'knob' },
            metal: { type: :string, default: 'brass_brushed' },
            lamp: { type: :boolean, default: true },
            lamp_shade: { type: :string, default: 'fabric_linen' }
          }) do |p, ctx|
    w = p[:width]
    d = p[:depth]
    h = p[:height].positive? ? p[:height] : p[:mattress_top] - 20
    top_mat = p[:top_material].to_s.empty? ? p[:material] : p[:top_material]
    g = Geo.group(ctx.entities, name: format('Nightstand %s %dx%d h%d', p[:style], w.round, d.round, h.round), tag: :furniture)
    e = g.entities
    if p[:style] == 'round_pedestal'
      r = w / 2.0
      RealKit.round_top(e, 'Round top (bullnose)', top_mat, 0, r, h - 28, r, 28, 12)
      InteriorKit.turned(e, [[0, 0], [r * 0.55, 0], [r * 0.55, 18], [r * 0.2, 40], [r * 0.14, h * 0.45], [r * 0.2, h - 60],
                             [r * 0.3, h - 28], [0, h - 28]], 0, r, p[:material], 'Turned pedestal', seg: 36)
      ctx.note('Round pedestal: depth = width; the top is centred one radius off the wall.')
    else
      z0 = { 'legs' => 160.0, 'plinth' => 60.0, 'floating' => h - 300.0 }[p[:base]]
      z0 = [z0, 0].max
      rows = p[:style] == 'drawer_shelf' ? 1 : 2
      if p[:style] == 'drawer_shelf'
        # carcass sides + bottom shelf, one drawer under the top
        dh = 160.0
        BedroomKit.eased(e, 'Side L', p[:material], -w / 2.0, 0, z0, 20, d - 20, h - 25 - z0, 2)
        BedroomKit.eased(e, 'Side R', p[:material], w / 2.0 - 20, 0, z0, 20, d - 20, h - 25 - z0, 2)
        BedroomKit.eased(e, 'Bottom shelf', p[:material], -w / 2.0 + 20, 0, z0, w - 40, d - 20, 20, 2)
        BedroomKit.eased(e, 'Back', p[:material], -w / 2.0 + 20, 0, z0 + 20, w - 40, 10, h - 45 - z0, 1)
        BedroomKit.chest(e, x0: -w / 2.0, y0: 0, w: w, d: d, h: h, z0: h - 25 - dh, rows: 1, cols: 1, mat: p[:material],
                            top_mat: top_mat, handle: p[:handle], metal: p[:metal], base: 'none')
        if p[:base] == 'legs'
          [[-1, 0], [1, 0], [1, 1], [-1, 1]].each do |sx, sy|
            RealKit.leg(e, 'Tapered leg', p[:material], sx * (w / 2.0 - 30), 40 + sy * (d - 100), 0, z0, 22, 32, [sx * 8, 0])
          end
        end
        BedroomKit.books(e, 0, d / 2.0, z0 + 20, 3, BedroomKit::BOOKS)
      else
        BedroomKit.chest(e, x0: -w / 2.0, y0: 0, w: w, d: d, h: h, z0: z0, rows: rows, cols: 1, mat: p[:material],
                            top_mat: top_mat, handle: p[:handle], metal: p[:metal], base: p[:base])
      end
      ctx.note('Floating: fix to the wall with a French cleat or concealed brackets into solid wall.') if p[:base] == 'floating'
    end
    if p[:lamp]
      cy = p[:style] == 'round_pedestal' ? w / 2.0 : d / 2.0 - 30
      FurnKit.lamp(e, p[:style] == 'round_pedestal' ? 0 : -w * 0.12, cy, h, p[:lamp_shade])
      BedroomKit.books(e, w * 0.22, cy + 30, h, 2, BedroomKit::BOOKS) if w >= 450 && p[:style] != 'round_pedestal'
    end
    if (h - p[:mattress_top]).abs > 50
      ctx.warn("Nightstand top #{h.round} mm vs mattress #{p[:mattress_top].round} mm: keep within 50 mm (typical practice).")
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.track(g)
  end

  builder('dresser',
          category: 'furniture',
          description: 'Realistic chest of drawers / dresser: carcass, eased overhanging top, drawer grid with 3 mm ' \
                       'shadow gaps and graduated drawer heights (deepest at the bottom), handles, tapered legs or ' \
                       'recessed plinth, optional framed wall mirror (round / arched / rectangular) and styling props ' \
                       '(tray, vase with branches, books, candle). Origin = wall face at the centre, floor; projects +Y.',
          params: {
            origin: { type: :point, default: [0, 0, 0] },
            rotation: { type: :number, default: 0 },
            width: { type: :number, default: 1200, min: 400 },
            depth: { type: :number, default: 480, min: 300 },
            height: { type: :number, default: 800, min: 400 },
            rows: { type: :integer, default: 3, min: 1, max: 6 },
            cols: { type: :integer, default: 2, min: 1, max: 4 },
            base: { type: :enum, values: %w[legs plinth], default: 'legs' },
            material: { type: :string, default: 'walnut' },
            front_material: { type: :string, default: '', desc: 'empty = same (e.g. mdf_lacquer_sage fronts)' },
            top_material: { type: :string, default: '', desc: 'empty = same; marble_beige / stone_travertine' },
            handle: { type: :enum, values: %w[bar knob pull], default: 'bar' },
            metal: { type: :string, default: 'brass_brushed' },
            mirror: { type: :enum, values: %w[none round arched rect], default: 'round' },
            styling: { type: :boolean, default: true }
          }) do |p, ctx|
    w = p[:width]
    d = p[:depth]
    h = p[:height]
    top_mat = p[:top_material].to_s.empty? ? p[:material] : p[:top_material]
    front = p[:front_material].to_s.empty? ? p[:material] : p[:front_material]
    g = Geo.group(ctx.entities, name: format('Dresser %dx%dx%d', w.round, d.round, h.round), tag: :furniture)
    e = g.entities
    z0 = p[:base] == 'legs' ? 160.0 : 70.0
    n = BedroomKit.chest(e, x0: -w / 2.0, y0: 0, w: w, d: d, h: h, z0: z0, rows: p[:rows], cols: p[:cols], mat: p[:material],
                            front_mat: front, top_mat: top_mat, handle: p[:handle], metal: p[:metal], base: p[:base])
    mw = [w * 0.6, 1000].min
    case p[:mirror]
    when 'round'
      mr = mw / 2.0
      mz = h + 200 + mr
      ring = InteriorKit.sub(e, 'Mirror frame', p[:metal])
      Geo.cylinder(ring.entities, 0, 0, 0, mr, 22, segments: 64)
      ring.transform!(Geom::Transformation.rotation(Geo::ORIGIN, Geo::X_AXIS, Units.deg(-90)))
      ring.transform!(Geom::Transformation.translation(Geom::Vector3d.new(0, Units.mm(0), Units.mm(mz))))
      glass = InteriorKit.sub(e, 'Mirror glass', 'mirror')
      Geo.cylinder(glass.entities, 0, 0, 0, mr - 18, 3, segments: 64)
      glass.transform!(Geom::Transformation.rotation(Geo::ORIGIN, Geo::X_AXIS, Units.deg(-90)))
      glass.transform!(Geom::Transformation.translation(Geom::Vector3d.new(0, Units.mm(22), Units.mm(mz))))
    when 'arched', 'rect'
      mh = p[:mirror] == 'arched' ? mw * 1.5 : mw * 0.75
      outline = if p[:mirror] == 'arched'
                  Geo.arc(0, mh - mw / 2.0, mw / 2.0, 0, 180, 24) + [[-mw / 2.0, 0], [mw / 2.0, 0]]
                else
                  Geo.rect(-mw / 2.0, 0, mw, mh)
                end
      fz = h + 200
      fr = InteriorKit.sub(e, 'Mirror frame', p[:metal])
      Geo.xz_extrude(fr.entities, outline.map { |x, z| [x, z + fz] }, 22, 0)
      inner = if p[:mirror] == 'arched'
                Geo.arc(0, mh - mw / 2.0, mw / 2.0 - 25, 0, 180, 24) + [[-mw / 2.0 + 25, 25], [mw / 2.0 - 25, 25]]
              else
                Geo.rect(-mw / 2.0 + 25, 25, mw - 50, mh - 50)
              end
      gl = InteriorKit.sub(e, 'Mirror glass', 'mirror')
      Geo.xz_extrude(gl.entities, inner.map { |x, z| [x, z + fz] }, 3, 22)
    end
    if p[:styling]
      top = h
      BedroomKit.tray(e, -w * 0.28, d / 2.0, top, 300, 200, p[:metal])
      BedroomKit.candle(e, -w * 0.28 - 60, d / 2.0, top + 6, 90)
      BedroomKit.vase(e, w * 0.3, d / 2.0 - 40, top, 260, 'stone_travertine')
      BedroomKit.books(e, w * 0.05, d / 2.0, top, 2, BedroomKit::BOOKS)
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.note("#{n} drawers with 3 mm shadow gaps; top #{h.round} mm. Mirror bottom ~200 mm above the top; " \
             'keep 900 mm free in front to open the drawers (typical practice).')
    ctx.track(g)
  end

  builder('bed_bench',
          category: 'furniture',
          description: 'Upholstered bench for the foot of the bed: soft rounded seat (plain or channel-tufted) on an ' \
                       'eased timber frame with tapered legs, 420-460 high, 300 mm narrower than the bed. Origin = ' \
                       'centre on the floor; long side along X.',
          params: {
            origin: { type: :point, default: [0, 0, 0] },
            rotation: { type: :number, default: 0 },
            width: { type: :number, default: 1300, min: 500 },
            depth: { type: :number, default: 420, min: 300 },
            height: { type: :number, default: 450, min: 300 },
            seat: { type: :enum, values: %w[plain channel], default: 'channel' },
            fabric: { type: :string, default: 'fabric_boucle' },
            wood: { type: :string, default: 'walnut' }
          }) do |p, ctx|
    w = p[:width]
    d = p[:depth]
    h = p[:height]
    g = Geo.group(ctx.entities, name: format('Bed bench %dx%d', w.round, d.round), tag: :furniture)
    e = g.entities
    ct = 110.0
    frame_z = h - ct - 40
    BedroomKit.eased(e, 'Frame rail', p[:wood], -w / 2.0, -d / 2.0, frame_z, w, d, 40, 4)
    if p[:seat] == 'channel'
      n = [(w / 180.0).round, 3].max
      cw = w / n
      n.times do |i|
        RealKit.soft_block(e, 'Seat channel', p[:fabric], [-w / 2.0 + cw * (i + 0.5), 0, h - ct / 2.0], [cw + 2, d, ct], 40,
                           bulge: 0.14)
      end
    else
      RealKit.soft_block(e, 'Seat cushion', p[:fabric], [0, 0, h - ct / 2.0], [w, d, ct], 40, bulge: 0.12)
    end
    [[-1, -1], [1, -1], [1, 1], [-1, 1]].each do |sx, sy|
      RealKit.leg(e, 'Tapered leg', p[:wood], sx * (w / 2.0 - 45), sy * (d / 2.0 - 45), 0, frame_z, 24, 36, [sx * 10, sy * 6])
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.track(g)
  end

  builder('styling_props',
          category: 'decor',
          description: 'Real-size styling props that make a render look lived-in, grouped in threes with a high-mid-low ' \
                       'triangle and one third of the surface left empty: kitchen_counter (cutting board, fruit bowl, ' \
                       'kettle, canisters, plant), bedside (books, candle, small vase), dresser / console (tray, vase with ' \
                       'branches, books), coffee_table (tray, books, bowl, candle), shelf (books, vase, plant). Origin = ' \
                       'back-centre of the surface at its TOP (z = surface height); +Y towards the front.',
          params: {
            origin: { type: :point, default: [0, 0, 900] },
            rotation: { type: :number, default: 0 },
            set: { type: :enum, values: %w[kitchen_counter bedside dresser coffee_table shelf], default: 'kitchen_counter' },
            length: { type: :number, default: 1800, min: 300, desc: 'free surface length along X, mm' },
            depth: { type: :number, default: 600, min: 150 },
            wood: { type: :string, default: 'oak' },
            metal: { type: :string, default: 'brass_brushed' },
            ceramic: { type: :string, default: '#E9E3D8', desc: 'vases, bowls, canisters' },
            accent: { type: :string, default: '#68735B', desc: 'one accent colour (books, pot)' }
          }) do |p, ctx|
    k = BedroomKit
    l = p[:length]
    d = p[:depth]
    g = Geo.group(ctx.entities, name: "Styling #{p[:set]}", tag: :decor)
    e = g.entities
    books = [p[:accent], '#D9CFC1', '#8C7B6B', '#2F3437']
    fruit = ['#C9A23A', '#B4532A', '#8FA33B', '#C9A23A', '#B4532A']
    my = d * 0.45
    case p[:set]
    when 'kitchen_counter'
      k.board(e, -l * 0.33, my - 60, 0, 420, 280, p[:wood])
      k.bowl(e, -l * 0.33 + 80, my - 40, 28, 260, p[:ceramic], fruit)
      k.kettle(e, l * 0.05, my - 60, 0, p[:metal]) if l >= 900
      k.canisters(e, l * 0.22, my - 120, 0, p[:ceramic], p[:wood]) if l >= 1200
      k.plant(e, l * 0.43, my - 100, 0, 320, p[:ceramic]) if l >= 1500
    when 'bedside'
      t = k.books(e, 0, my, 0, 2, books)
      k.candle(e, 0, my, t, 70)
      k.vase(e, l * 0.3, my - 30, 0, 160, p[:ceramic], stems: false) if l >= 400
    when 'dresser'
      k.tray(e, -l * 0.28, my, 0, 300, 200, p[:metal])
      k.candle(e, -l * 0.28 - 60, my, 6, 90)
      k.vase(e, l * 0.3, my - 40, 0, 280, p[:ceramic])
      k.books(e, l * 0.02, my, 0, 2, books)
    when 'coffee_table'
      k.tray(e, -l * 0.22, my, 0, 360, 240, p[:metal])
      k.candle(e, -l * 0.22 - 80, my, 6, 100)
      k.vase(e, -l * 0.22 + 70, my, 6, 150, p[:ceramic], stems: false)
      k.books(e, l * 0.22, my, 0, 3, books)
      k.bowl(e, l * 0.22 - 20, my, 98, 200, p[:ceramic], [])
    when 'shelf'
      x = -l / 2.0 + 30
      8.times do |i|
        bh = [240, 260, 220, 250, 230, 210, 245, 235][i]
        bt = [30, 38, 26, 42, 28, 34, 30, 36][i]
        k.eased(e, 'Book (upright)', books[i % 4], x, my - 80, 0, bt, 170, bh, 2)
        x += bt + 1
      end
      k.vase(e, l * 0.1, my, 0, 220, p[:ceramic], stems: false)
      k.plant(e, l * 0.35, my, 0, 240, p[:accent]) if l >= 600
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.note('Props set: odd groups, high-mid-low, one natural element, one reflective; leave about a third of the surface empty.')
    ctx.track(g)
  end

  # Coordinated colour schemes for a whole bedroom (from the house colour system: master_bedroom recipe + the five
  # master palettes). Hex = painted / fabric colours, other values = library material keys with real textures.
  BEDROOM_SCHEMES = {
    'warm_neutral' => { walls: '#EDE1CD', feature: '#A99A88', headboard: '#D5CEC2', bedding: '#F7F4EE', throw: '#88796B',
                        cushion: '#A99A88', rug: '#DCCBB4', curtains: '#DCCBB4', trim: '#F7F4EE', wood: 'walnut',
                        metal: 'brass_brushed', floor: 'oak_floor', treatment: 'paint', ceramic: '#E9E3D8' },
    'modern_minimal' => { walls: '#F7F5F0', feature: '#E2DED5', headboard: '#B9B3A8', bedding: '#F7F5F0', throw: '#56534E',
                          cushion: '#A58B6F', rug: '#E2DED5', curtains: '#E2DED5', trim: '#F7F5F0', wood: 'oak_light',
                          metal: 'steel_black', floor: 'oak_floor', treatment: 'paint', ceramic: '#F0EEE9' },
    'modern_luxury' => { walls: '#F2EDE4', feature: '#88796B', headboard: '#D4C4AE', bedding: '#F7F4EE', throw: '#88796B',
                         cushion: '#B08D57', rug: '#D4C4AE', curtains: '#D4C4AE', trim: '#F2EDE4', wood: 'walnut',
                         metal: 'brass_brushed', floor: 'oak_floor', treatment: 'slats', ceramic: '#E9E3D8' },
    'classic_luxury' => { walls: '#F0E5D3', feature: '#F0E5D3', headboard: '#C8AE8B', bedding: '#F7F4EE', throw: '#6A2936',
                          cushion: '#6A2936', rug: '#C8AE8B', curtains: '#C8AE8B', trim: '#F0E5D3', wood: 'walnut',
                          metal: 'brass_brushed', floor: 'parquet_basketweave', treatment: 'boiserie', ceramic: '#EFE6D6' },
    'natural_organic' => { walls: '#F1EDE4', feature: '#A2A88D', headboard: '#D5C9B7', bedding: '#F7F4EE', throw: '#68735B',
                           cushion: '#A2A88D', rug: '#C6B9A5', curtains: '#D5C9B7', trim: '#F1EDE4', wood: 'oak',
                           metal: 'steel_black', floor: 'oak_floor', treatment: 'paint', ceramic: '#E4DDD0' },
    'dark_luxury' => { walls: '#C5C0B8', feature: '#343638', headboard: '#776B61', bedding: '#F1EBDD', throw: '#98734D',
                       cushion: '#343638', rug: '#776B61', curtains: '#776B61', trim: '#C5C0B8', wood: 'walnut',
                       metal: 'brass_brushed', floor: 'oak_floor', treatment: 'paint', ceramic: '#D8D2C8' }
  }.freeze

  builder('bedroom_room',
          category: 'furniture',
          description: 'Complete, coordinated bedroom in a rectangular room: painted walls (feature wall behind the bed: ' \
                       'paint, timber slats or classical boiserie), floor with skirting, bed with upholstered headboard ' \
                       'and full bedding, realistic nightstands with lamps, built-in wardrobe on the west wall (clear of ' \
                       'the door), bench at the foot, dresser with mirror on the south wall when the walkway allows, rug ' \
                       'sized to the bed, curtains hung high and wide, styling props - every part in ONE colour scheme ' \
                       '(named materials BR <role> you can re-texture with make_texture). Checked with bedroom_check. ' \
                       'Origin = inside SW corner; door on the south wall; headboard on the north wall.',
          params: {
            origin: { type: :point, default: [0, 0, 0] },
            rotation: { type: :number, default: 0 },
            room: { type: :array, default: [4200, 4500], desc: '[L (x, headboard wall), W (y)] inside size, mm' },
            ceiling_height: { type: :number, default: 2800 },
            bed_size: { type: :enum, values: Bedroom::BEDS.keys, default: 'queen' },
            scheme: { type: :enum, values: BEDROOM_SCHEMES.keys, default: 'warm_neutral' },
            door_offset: { type: :number, default: 250, desc: 'door opening from the west wall on the south wall, mm' },
            door_width: { type: :number, default: 900 },
            window_wall: { type: :enum, values: %w[east north none], default: 'east' },
            window_width: { type: :number, default: 1600 },
            window_sill: { type: :number, default: 900 },
            window_head: { type: :number, default: 2400 },
            wardrobe: { type: :boolean, default: true },
            dresser: { type: :boolean, default: true },
            bench: { type: :boolean, default: true },
            rug: { type: :boolean, default: true },
            paint_walls: { type: :boolean, default: true },
            floor: { type: :boolean, default: true }
          }) do |p, ctx|
    l, w = p[:room].map(&:to_f)
    raise ArgumentError, 'bedroom_room: room must be at least 2400 x 2400 mm' if l < 2400 || w < 2400

    s = BEDROOM_SCHEMES[p[:scheme]]
    model = ctx.model
    # One named material per role -> the whole room recolours / re-textures from one place.
    m = {}
    %i[walls feature headboard bedding throw cushion rug curtains trim ceramic].each do |role|
      name = "BR #{role}"
      Materials.define(model, name: name, color: s[role])
      m[role] = name
    end
    bw = Bedroom::BEDS[p[:bed_size]].to_f
    bl = 2000.0
    ch = p[:ceiling_height]
    parent = Geo.group(ctx.entities, name: "Bedroom #{l.round}x#{w.round} #{p[:scheme]}", tag: :furniture)
    pe = parent.entities
    wd_w = 0.0
    gaps = ctx.within(pe) do |c|
      # walls (paint skins 2 mm inside the plaster), door and window left open
      if p[:paint_walls]
        skins = InteriorKit.sub(pe, 'Paint skins')
        se = skins.entities
        d0 = p[:door_offset]
        d1 = d0 + p[:door_width]
        InteriorKit.box(se, 0, 0, 0, d0, 2, ch, m[:walls], 'South wall paint')
        InteriorKit.box(se, d0, 0, 2100, p[:door_width], 2, ch - 2100, m[:walls], 'South wall paint over door')
        InteriorKit.box(se, d1, 0, 0, l - d1, 2, ch, m[:walls], 'South wall paint')
        InteriorKit.box(se, 0, 2, 0, 2, w - 4, ch, m[:walls], 'West wall paint')
        north_mat = s[:treatment] == 'paint' ? m[:feature] : m[:walls]
        InteriorKit.box(se, 0, w - 2, 0, l, 2, ch, north_mat, 'North (bed) wall paint')
        if p[:window_wall] == 'east'
          wy0 = w / 2.0 - p[:window_width] / 2.0
          wy1 = wy0 + p[:window_width]
          InteriorKit.box(se, l - 2, 2, 0, 2, wy0 - 2, ch, m[:walls], 'East wall paint')
          InteriorKit.box(se, l - 2, wy0, 0, 2, p[:window_width], p[:window_sill], m[:walls], 'East wall paint under sill')
          InteriorKit.box(se, l - 2, wy0, p[:window_head], 2, p[:window_width], ch - p[:window_head], m[:walls], 'East wall paint over window')
          InteriorKit.box(se, l - 2, wy1, 0, 2, w - 2 - wy1, ch, m[:walls], 'East wall paint')
        else
          InteriorKit.box(se, l - 2, 2, 0, 2, w - 4, ch, m[:walls], 'East wall paint')
        end
      end
      if p[:floor]
        c.build('floor_finish', 'points' => [[0, 0], [l, 0], [l, w], [0, w]], 'material' => s[:floor], 'thickness' => 15,
                                'pattern' => 'straight', 'skirting' => true, 'skirting_height' => 120, 'skirting_material' => m[:trim],
                                'door_gaps' => [[p[:door_offset], 0, p[:door_width]]], 'name' => 'Bedroom floor')
      end
      # wardrobe on the west wall, clear of the door swing
      ward_front = 0.0
      if p[:wardrobe]
        y_start = p[:door_offset] < 650 ? p[:door_width] + 150 : 50
        wd_w = [((w - y_start - 50) / 500.0).floor * 500.0, 2500].min
        if wd_w >= 1000
          c.build('wardrobe', 'origin' => [0, y_start + wd_w / 2.0, 0], 'rotation' => -90, 'width' => wd_w, 'height' => [ch - 200, 2400].min,
                              'type' => 'hinged', 'handle' => 'bar', 'material' => m[:trim], 'handle_material' => s[:metal])
          ward_front = 600.0
        else
          c.warn("No room for a wardrobe on the west wall (#{(w - y_start - 50).round} mm free).")
          wd_w = 0.0
        end
      end
      # bed centred on the free part of the north wall
      bx = ward_front + (l - ward_front) / 2.0
      left_gap = bx - (bw + 60) / 2.0 - ward_front
      right_gap = l - (bx + (bw + 60) / 2.0)
      c.build('bed', 'origin' => [bx, w, 0], 'rotation' => 180, 'size' => p[:bed_size], 'length' => bl, 'headboard' => 'channel',
                     'fabric' => m[:headboard], 'bedding_material' => m[:bedding], 'throw_material' => m[:throw],
                     'wood_material' => s[:wood], 'nightstands' => false, 'metal_material' => s[:metal])
      hw = bw + 160
      nsw = bw >= 1600 ? 500.0 : 450.0
      [-1, 1].each do |sx|
        nx = bx + sx * (hw / 2.0 + 30 + nsw / 2.0)
        next if nx - nsw / 2.0 < ward_front + 20 || nx + nsw / 2.0 > l - 20

        c.build('nightstand', 'origin' => [nx, w, 0], 'rotation' => 180, 'width' => nsw, 'material' => s[:wood],
                              'metal' => s[:metal], 'lamp_shade' => m[:trim], 'handle' => 'knob')
      end
      # feature wall behind the bed
      fw_len = hw + 2 * (nsw + 30) + 200
      case s[:treatment]
      when 'slats'
        c.build('wall_panelling', 'origin' => [bx + fw_len / 2.0, w - 2, 0], 'rotation' => 180, 'length' => fw_len,
                                  'height' => ch, 'style' => 'slats', 'material' => s[:wood])
      when 'boiserie'
        c.build('wall_panelling', 'origin' => [l, w - 2, 0], 'rotation' => 180, 'length' => l, 'height' => ch,
                                  'style' => 'boiserie', 'material' => m[:feature])
      end
      foot_y = w - (90 + 5 + 30 + bl + 40) # outer face of the duvet foot drop
      dresser_d = 480.0
      walkway = foot_y - (p[:dresser] ? dresser_d : 0)
      bench = p[:bench] && walkway - 420 - 60 >= 900
      c.build('bed_bench', 'origin' => [bx, foot_y - 60 - 210, 0], 'width' => bw - 300, 'fabric' => m[:cushion], 'wood' => s[:wood]) if bench
      c.note('Bench left out: the walkway at the foot would drop under 900 mm.') if p[:bench] && !bench
      free_after_bench = foot_y - (bench ? 480 : 0)
      if p[:dresser]
        span0 = p[:door_offset] + p[:door_width] + 100
        span0 = [span0, ward_front + 100].max
        span = l - 100 - span0
        dw = [[span, 1400].min, 0].max
        if dw >= 800 && free_after_bench - dresser_d >= 900
          c.build('dresser', 'origin' => [span0 + dw / 2.0, 0, 0], 'width' => dw, 'material' => s[:wood], 'metal' => s[:metal],
                             'mirror' => p[:scheme] == 'classic_luxury' ? 'arched' : 'round', 'cols' => dw >= 1000 ? 2 : 1)
        else
          c.note('Dresser left out: no 800 mm wall run clear of the door with a 900 mm walkway in front.')
        end
      end
      if p[:rug]
        rug_w = Bedroom.snap_rug(bw + 1200)
        rug_w = [rug_w, l - ward_front - 200].min
        y_top = w - 95 - 700
        y_bot = [foot_y - 600, 300].max
        c.build('rug', 'origin' => [bx, (y_top + y_bot) / 2.0, 0], 'size' => [rug_w, y_top - y_bot], 'material' => m[:rug],
                       'border_width' => 0)
      end
      if p[:window_wall] == 'east'
        c.build('curtains', 'origin' => [l, w / 2.0, 0], 'rotation' => 90, 'window_width' => p[:window_width],
                            'rod_height' => ch - 120, 'fabric' => m[:curtains], 'rod_material' => s[:metal])
      elsif p[:window_wall] == 'north'
        c.warn('Window on the bed wall: the headboard sits under it (draughts, glare). Prefer a side wall.')
      end
      { left: left_gap, right: right_gap, foot: free_after_bench }
    end
    begin
      need_left = wd_w.positive? ? 900 : 600
      ctx.warn("Walkway beside the bed (wardrobe side) #{gaps[:left].round} mm < #{need_left} mm.") if gaps[:left] < need_left - 1
      ctx.warn("Walkway beside the bed (window side) #{gaps[:right].round} mm < 600 mm.") if gaps[:right] < 599
      chk = ctx.calc('bedroom_check', 'room' => [l, w], 'bed_size' => p[:bed_size],
                                      'wardrobe' => wd_w.positive? ? 'side' : 'none')
      ctx.note("Largest bed with 700 mm walkways: #{chk[:result][:largest_bed_comfortable]}.")
      vals = %i[walls feature headboard bedding throw rug].map { |r| [r, Colour.lrv(s[r]).round] }
      light = vals.count { |_, v| v >= 60 }
      dark = vals.count { |_, v| v < 20 }
      ctx.note('Value map (LRV): ' + vals.map { |r, v| "#{r} #{v}" }.join(', ') +
               " -> #{light} light / #{vals.size - light - dark} mid / #{dark} dark.")
      ctx.warn('No dark anchor (LRV < 20): the room will look flat - darken the throw or a cushion.') if dark.zero? && vals.map(&:last).min > 25
    end
    Geo.place(parent, p[:origin], p[:rotation])
    ctx.note("Scheme #{p[:scheme]}: materials 'BR walls', 'BR headboard', 'BR bedding' ... - give them real texture with " \
             "make_texture (e.g. kind boucle, name 'BR headboard', base = its colour).")
    ctx.track(parent)
  end
end
