# frozen_string_literal: true

module MzoryArchitect
  # Bathroom fixtures and a complete bathroom composer. Fixture local axes:
  # the wall the fixture backs onto is at y = 0, the fixture projects to +Y,
  # +Z up. Sanitary ware is lathe-turned (Geo.revolve) and scaled into ovals.
  module BathKit
    module_function

    K = InteriorKit

    # Hollow bowl profile (r, z) for WC pans and basins: outer skin, rim, inner well.
    def bowl_profile(r_out, z0, h, foot, well = 40)
      [[foot, z0], [foot + (r_out - foot) * 0.25, z0 + h * 0.3], [r_out - 10, z0 + h * 0.78], [r_out, z0 + h],
       [r_out - 26, z0 + h], [r_out - 38, z0 + h - 30], [r_out * 0.55, z0 + h * 0.45], [well, z0 + h * 0.25],
       [foot - 12, z0]]
    end

    def wc_pan(ents, cy, rim_z, height, sy, mat, foot: 105)
      r = 180
      g = K.turned(ents, bowl_profile(r, rim_z - height, height, foot), 0, 0, mat, 'WC pan', sy: sy, seg: 32)
      g.transform!(Geom::Transformation.translation(Geom::Vector3d.new(0, K.mm(cy), 0)))
      K.disc(ents, 0, cy, rim_z - height * 0.62, 75, 1, '#DCE6EA', 'Water surface', 24)
      g
    end

    def wc_seat(ents, cy, rim_z, sy, lid_open, mat)
      r = 182
      seat = K.turned(ents, [[r - 48, rim_z], [r + 2, rim_z], [r + 2, rim_z + 10], [r - 8, rim_z + 20],
                             [r - 48, rim_z + 18]], 0, cy, mat, 'WC seat', sy: sy, seg: 32)
      if lid_open
        K.xz_rpanel(ents, -r, rim_z + 20, 2 * r, r * sy * 1.7, 150, cy - r * sy - 25, 18, mat, 'WC lid (open)')
      else
        K.turned(ents, [[0, rim_z + 20], [r + 2, rim_z + 20], [r - 6, rim_z + 36], [0, rim_z + 40]], 0, cy, mat,
                 'WC lid (closed, soft-close)', sy: sy, seg: 32)
      end
      [-110, 110].each do |hx|
        K.rod(ents, [hx, cy - r * sy - 5, rim_z + 12], [hx, cy - r * sy + 25, rim_z + 12], 9, 'chrome', 'Seat hinge')
      end
      seat
    end

    # Concealed-cistern boxing (tiled duct) with steel frame inside and flush plate.
    def concealed(ents, width, depth, height, tile, plate_mat)
      K.box(ents, -width / 2.0, 0, 0, width, depth, height, tile, "Concealed cistern boxing #{height.round}")
      K.box(ents, -width / 2.0, 0, height, width, depth + 20, 20, 'marble_carrara', 'Boxing shelf')
      fr = K.sub(ents, 'Installation frame (inside boxing)', 'steel_structural')
      [-220, 220].each { |x| Geo.rod(K.sub(fr.entities, 'Frame upright').entities, [x, depth / 2.0, 0], [x, depth / 2.0, 1120], 15) }
      Geo.rod(K.sub(fr.entities, 'Frame rail').entities, [-220, depth / 2.0, 420], [220, depth / 2.0, 420], 15)
      K.box(fr.entities, -190, 20, 700, 380, 90, 380, 'plastic_white', 'Cistern tank (concealed)')
      g = K.sub(ents, 'Flush plate (dual flush)')
      K.box(g.entities, -125, depth, 960, 250, 8, 160, plate_mat, 'Plate')
      K.box(g.entities, -115, depth + 8, 970, 140, 3, 140, plate_mat, 'Full flush')
      K.box(g.entities, 30, depth + 8, 970, 85, 3, 140, plate_mat, 'Half flush')
      g
    end

    def mixer_plate(ents, x, y, z, mat, name = 'Thermostatic mixer')
      g = K.sub(ents, name, mat)
      K.rod(g.entities, [x, y, z], [x, y + 8, z], 80, mat, 'Escutcheon', 32)
      K.rod(g.entities, [x, y + 8, z], [x, y + 45, z], 22, mat, 'Mixer spindle', 16)
      K.rod(g.entities, [x, y + 45, z], [x + 90, y + 50, z], 9, mat, 'Mixer lever', 12)
      g
    end

    def wall_spout(ents, x, z, reach, mat)
      g = K.sub(ents, 'Wall spout', mat)
      K.rod(g.entities, [x, 0, z], [x, 6, z], 32, mat, 'Spout rose', 24)
      K.rod(g.entities, [x, 6, z], [x, reach, z], 13, mat, 'Spout', 16)
      g
    end
  end

  builder('toilet',
          category: 'bathroom',
          description: 'Water closet (WC): wall-hung pan on a concealed-cistern frame with tiled boxing and ' \
                       'dual-flush plate, or floor-standing with close-coupled or concealed cistern. Oval ' \
                       'lathe-turned pan, soft-close seat and lid. Origin = wall face on the WC centreline at ' \
                       'floor level; keep 381 mm (15 in) centreline to side and 533 mm (21 in) clear in front ' \
                       '(IRC 2021 R307.1/P2705.1).',
          params: {
            origin: { type: :point, default: [0, 0, 0] },
            rotation: { type: :number, default: 0 },
            type: { type: :enum, values: %w[wall_hung floor], default: 'wall_hung' },
            cistern: { type: :enum, values: %w[concealed close_coupled], default: 'concealed' },
            seat_height: { type: :number, default: 420, min: 380, max: 500,
                           desc: 'top of seat; ADA 604.4: 432-483 mm (17-19 in)' },
            lid_open: { type: :boolean, default: false },
            boxing_width: { type: :number, default: 900, desc: 'width of the tiled duct, mm' },
            boxing_height: { type: :number, default: 1150 },
            boxing_material: { type: :string, default: 'ceramic_wall_white' },
            flush_plate_material: { type: :string, default: 'chrome' },
            material: { type: :string, default: 'porcelain_sanitary' }
          }) do |p, ctx|
    concealed = p[:type] == 'wall_hung' || p[:cistern] == 'concealed'
    g = Geo.group(ctx.entities, name: "WC #{p[:type]}#{concealed ? ' concealed cistern' : ''}", tag: :bathroom)
    e = g.entities
    y0 = 0.0
    if concealed
      y0 = 200.0
      BathKit.concealed(e, p[:boxing_width], y0, p[:boxing_height], p[:boxing_material], p[:flush_plate_material])
    end
    rim = p[:seat_height] - 22
    sy = 1.42
    proj = p[:type] == 'wall_hung' ? 540.0 : 640.0
    cy = y0 + proj - 180 * sy
    height = p[:type] == 'wall_hung' ? 300.0 : rim
    foot = p[:type] == 'wall_hung' ? 95 : 120
    BathKit.wc_pan(e, cy, rim, height, sy, p[:material], foot: foot)
    InteriorKit.soft_box(e, -150, y0, rim - height + (p[:type] == 'wall_hung' ? 40 : 0), 300, cy - y0,
                         height - (p[:type] == 'wall_hung' ? 40 : 0) - 2, p[:material], 'WC rear body', r: 60, bulge: 14)
    unless concealed
      InteriorKit.soft_box(e, -190, 15, rim - 10, 380, 175, 390, p[:material], 'Close-coupled cistern', r: 30, bulge: 10)
      InteriorKit.disc(e, 0, 100, rim + 380, 22, 6, 'chrome', 'Flush button', 16)
    end
    BathKit.wc_seat(e, cy, rim, sy, p[:lid_open], 'plastic_white')
    Geo.place(g, p[:origin], p[:rotation])
    ctx.note("WC projects #{(y0 + proj).round} mm from the wall, seat at #{p[:seat_height]} mm. Keep >= 381 mm " \
             '(15 in) centreline to side and >= 533 mm (21 in) clear in front (IRC 2021 R307.1/P2705.1); ' \
             'comfortable: 450 mm and 700-800 mm.')
    ctx.track(g)
  end

  builder('basin_vanity',
          category: 'bathroom',
          description: 'Bathroom vanity: floating (wall-hung) or floor-standing drawer unit, stone/quartz top, ' \
                       'vessel or undermount basin (single/double), deck or wall-mounted mixer, mirror with ' \
                       'LED back-glow. Origin = wall face at the vanity centre, floor level. Rim 850 mm ' \
                       '(typical); ADA 606.3 max 864 mm (34 in).',
          params: {
            origin: { type: :point, default: [0, 0, 0] },
            rotation: { type: :number, default: 0 },
            width: { type: :number, default: 800, min: 400, max: 2400 },
            depth: { type: :number, default: 500, min: 350, max: 600 },
            height: { type: :number, default: 850, desc: 'top of counter, mm' },
            style: { type: :enum, values: %w[floating floor], default: 'floating' },
            basin: { type: :enum, values: %w[vessel undermount], default: 'vessel' },
            double: { type: :boolean, default: false, desc: 'two basins (width >= 1200)' },
            faucet: { type: :enum, values: %w[deck wall], default: 'deck' },
            mirror: { type: :boolean, default: true },
            counter_material: { type: :string, default: 'marble_carrara' },
            front_material: { type: :string, default: 'oak' },
            metal_material: { type: :string, default: 'chrome', desc: 'taps, handles: chrome, brass_brushed, steel_black' },
            basin_material: { type: :string, default: 'porcelain_sanitary' }
          }) do |p, ctx|
    w = p[:width]
    d = p[:depth]
    top = p[:height]
    kt = 20
    g = Geo.group(ctx.entities, name: "Vanity #{w.round}#{p[:double] ? ' double' : ''}", tag: :bathroom)
    e = g.entities
    cab_h = p[:style] == 'floating' ? 480.0 : top - kt - 100
    cab_z = top - kt - cab_h
    InteriorKit.box(e, -w / 2.0 + 2, 0, cab_z, w - 4, d - 40, cab_h, p[:front_material], 'Vanity carcass')
    n = w > 1000 ? 2 : 1
    dw = (w - 4) / n
    n.times do |i|
      x = -w / 2.0 + 2 + i * dw
      [[cab_z + cab_h * 0.45, cab_h * 0.55 - 3], [cab_z, cab_h * 0.45 - 3]].each do |z, h|
        InteriorKit.box(e, x + 1.5, d - 40, z, dw - 3, 19, h, p[:front_material], 'Vanity drawer front')
        InteriorKit.handle(e, 'edge', x + dw / 2.0, d - 21, z + h, [dw * 0.5, 300].min, :h, p[:metal_material])
      end
    end
    if p[:style] == 'floor'
      InteriorKit.box(e, -w / 2.0 + 40, 40, 0, w - 80, d - 140, 100, 'aluminium_dark', 'Recessed plinth')
    end
    count = p[:double] && w >= 1200 ? 2 : 1
    xs = count == 2 ? [-w / 4.0, w / 4.0] : [0.0]
    by = d / 2.0 + 10
    holes = p[:basin] == 'undermount' ? xs.map { |x| InteriorKit.rrect(x, by, 420, 320, 140, 4) } : []
    InteriorKit.plate(e, Geo.rect(-w / 2.0, 0, w, d), holes, top - kt, kt, p[:counter_material], 'Vanity top')
    InteriorKit.box(e, -w / 2.0, 0, top, w, 20, 100, p[:counter_material], 'Vanity upstand')
    xs.each do |x|
      if p[:basin] == 'vessel'
        prof = [[110, top], [150, top + 25], [200, top + 105], [205, top + 120], [194, top + 120],
                [180, top + 70], [120, top + 22], [25, top + 15], [25, top + 5], [100, top]]
        InteriorKit.turned(e, prof, x, by, p[:basin_material], 'Vessel basin', sx: 1.25, sy: 0.9, seg: 32)
        InteriorKit.disc(e, x, by, top + 12, 30, 4, p[:metal_material], 'Click-clack waste', 16)
      else
        InteriorKit.plate(e, InteriorKit.rrect(x, by, 430, 330, 145, 4), [InteriorKit.rrect(x, by, 420, 320, 140, 4)],
                          top - kt - 160, 160, p[:basin_material], 'Undermount basin walls')
        InteriorKit.rslab(e, x - 215, by - 165, top - kt - 165, 430, 330, 5, 140, p[:basin_material], 'Undermount basin floor')
      end
      if p[:faucet] == 'wall'
        BathKit.wall_spout(e, x, top + 300, 190, p[:metal_material])
        BathKit.mixer_plate(e, x + 140, 0, top + 300, p[:metal_material], 'Wall mixer')
      else
        fz = p[:basin] == 'vessel' ? top : top
        h = p[:basin] == 'vessel' ? 300 : 160
        KitchenKit.faucet(e, x, by - 175, fz, p[:metal_material], 150, h)
      end
    end
    if p[:mirror]
      mw = count == 2 ? w - 100 : [w - 100, 800].min
      mz = top + 280
      mh = 800
      InteriorKit.xz_rpanel(e, -mw / 2.0 - 15, mz - 15, mw + 30, mh + 30, 60, 1, 1, 'light_warm_glow', 'Mirror LED back-glow')
      InteriorKit.box(e, -mw / 2.0 + 40, 2, mz + 40, mw - 80, 22, mh - 80, 'aluminium_dark', 'Mirror stand-off')
      InteriorKit.xz_rpanel(e, -mw / 2.0, mz, mw, mh, 50, 24, 6, 'mirror', 'Mirror 6 mm')
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.warn("Basin rim #{top.round} mm > 864 mm (ADA 606.3 max for accessible use)") if top > 864
    ctx.note("Vanity #{w.round}x#{d.round}, top at #{top.round} mm; 533 mm (21 in) clear in front (IRC Figure R307.1), " \
             '700+ comfortable.')
    ctx.track(g)
  end

  builder('shower',
          category: 'bathroom',
          description: 'Shower: low-profile tray or tiled walk-in floor with linear drain, 8 mm toughened ' \
                       'glass (walk-in panel with stabiliser bar, alcove door, or corner enclosure) with metal ' \
                       'profiles and hinges, ceiling/wall rain head, thermostatic mixer and hand shower on a ' \
                       'rail. Origin = corner with walls at local y=0 (back) and x=0 (left). IRC P2708.1: ' \
                       '>= 900 sq in and >= 30 in.',
          params: {
            origin: { type: :point, default: [0, 0, 0] },
            rotation: { type: :number, default: 0 },
            width: { type: :number, default: 900, min: 700, desc: 'along the back wall (x), mm' },
            depth: { type: :number, default: 900, min: 700, desc: 'away from the back wall (y), mm' },
            base: { type: :enum, values: %w[tray linear_drain], default: 'tray' },
            enclosure: { type: :enum, values: %w[walk_in alcove_door corner_door none], default: 'walk_in' },
            glass_height: { type: :number, default: 2000 },
            glass_material: { type: :string, default: 'glass_clear' },
            metal_material: { type: :string, default: 'chrome', desc: 'chrome, steel_black, brass_brushed' },
            floor_material: { type: :string, default: 'mosaic_blue', desc: 'walk-in floor tiles' },
            head: { type: :enum, values: %w[ceiling_rain wall_rain], default: 'wall_rain' },
            head_height: { type: :number, default: 2150, desc: 'rain head underside, mm' }
          }) do |p, ctx|
    w = p[:width]
    d = p[:depth]
    mt = p[:metal_material]
    g = Geo.group(ctx.entities, name: "Shower #{w.round}x#{d.round} #{p[:enclosure]}", tag: :bathroom)
    e = g.entities
    z0 = 0.0
    if p[:base] == 'tray'
      z0 = 40.0
      InteriorKit.rslab(e, 0, 0, 0, w, d, 40, 8, 'porcelain_sanitary', 'Shower tray (stone resin, 40 mm)')
      InteriorKit.box(e, w / 2.0 - 60, d / 2.0 - 60, 40, 120, 120, 1, mt, 'Tray drain cover')
    else
      z0 = 2.0
      InteriorKit.box(e, 0, 0, 0, w, d, 2, p[:floor_material], 'Walk-in floor tiles (laid to fall 1-2 %)')
      InteriorKit.box(e, 60, 40, 2, w - 120, 70, 0.8, 'stainless', 'Linear drain grate')
    end
    gh = p[:glass_height]
    t = 8.0
    case p[:enclosure]
    when 'walk_in'
      InteriorKit.box(e, w - t, 0, z0, t, d, gh, p[:glass_material], 'Fixed glass panel 8 mm')
      InteriorKit.box(e, w - t - 6, 0, z0, t + 12, 20, gh, mt, 'Wall profile')
      InteriorKit.rod(e, [w - t / 2.0, d * 0.7, z0 + gh - 40], [0, d * 0.7, z0 + gh - 40], 9, mt, 'Stabiliser bar')
      ctx.note("Walk-in: opening #{w.round} mm on the front; keep >= 600 mm entry (typical).")
    when 'alcove_door', 'corner_door'
      side = p[:enclosure] == 'corner_door'
      dw = [[w * 0.6, 700].min, w - 200].min
      fx = w - dw
      InteriorKit.box(e, 0, d - t, z0, fx, t, gh, p[:glass_material], 'Fixed front panel')
      InteriorKit.box(e, fx + 3, d - t, z0, dw - 3, t, gh, p[:glass_material], 'Hinged glass door')
      InteriorKit.rod(e, [fx + dw - 60, d, z0 + 900], [fx + dw - 60, d, z0 + 1300], 10, mt, 'Door handle')
      [z0 + 250, z0 + gh - 250].each { |hz| InteriorKit.box(e, fx - 20, d - t - 6, hz, 40, t + 12, 90, mt, 'Glass hinge') }
      InteriorKit.box(e, -6, d - t - 6, z0, 20, t + 12, gh, mt, 'Wall profile')
      if side
        InteriorKit.box(e, w - t, 0, z0, t, d - t, gh, p[:glass_material], 'Fixed side panel')
        InteriorKit.box(e, w - t - 6, 0, z0, t + 12, 20, gh, mt, 'Wall profile')
      else
        InteriorKit.box(e, w - 14, d - t - 6, z0, 20, t + 12, gh, mt, 'Wall profile')
      end
    end
    hx = w / 2.0
    if p[:head] == 'ceiling_rain'
      InteriorKit.rod(e, [hx, d / 2.0, p[:head_height] + 10], [hx, d / 2.0, p[:head_height] + 400], 10, mt, 'Ceiling arm')
      InteriorKit.rslab(e, hx - 150, d / 2.0 - 150, p[:head_height], 300, 300, 10, 20, mt, 'Rain head 300')
    else
      InteriorKit.rod(e, [hx, 0, p[:head_height] + 120], [hx, 380, p[:head_height] + 120], 11, mt, 'Shower arm')
      InteriorKit.rod(e, [hx, 380, p[:head_height] + 120], [hx, 380, p[:head_height] + 10], 9, mt, 'Arm drop')
      InteriorKit.disc(e, hx, 380, p[:head_height], 125, 10, mt, 'Rain head 250', 32)
    end
    BathKit.mixer_plate(e, hx, 0, 1050, mt)
    rx = [hx + 250, w - 80].min
    InteriorKit.rod(e, [rx, 20, 1100], [rx, 20, 1800], 11, mt, 'Slide rail')
    [1100, 1800].each { |z| InteriorKit.rod(e, [rx, 0, z], [rx, 20, z], 14, mt, 'Rail bracket') }
    InteriorKit.rod(e, [rx, 25, 1550], [rx, 70, 1600], 13, mt, 'Hand shower handle')
    InteriorKit.disc(e, rx, 85, 1600, 50, 20, mt, 'Hand shower head', 24)
    Geo.place(g, p[:origin], p[:rotation])
    area_in2 = w * d / (25.4 * 25.4)
    ctx.warn("Shower #{w.round}x#{d.round} below IRC P2708.1 (>= 762 mm and 900 sq in)") if [w, d].min < 762 || area_in2 < 900
    ctx.note('Use 8-10 mm toughened safety glass; keep 610 mm (24 in) clear in front of the opening (IRC Figure R307.1).')
    ctx.track(g)
  end

  builder('bathtub',
          category: 'bathroom',
          description: 'Bathtub: built-in acrylic tub with tiled apron and wall spout, or freestanding oval ' \
                       'tub (lathe-turned, scaled) with floor-standing mixer. Origin = back-left corner at floor; ' \
                       'length along +X, width along +Y.',
          params: {
            origin: { type: :point, default: [0, 0, 0] },
            rotation: { type: :number, default: 0 },
            type: { type: :enum, values: %w[built_in freestanding], default: 'built_in' },
            length: { type: :number, default: 1700, min: 1200, max: 2000 },
            width: { type: :number, default: 750, min: 650, max: 1000 },
            rim_height: { type: :number, default: 560 },
            apron_material: { type: :string, default: 'ceramic_wall_white' },
            material: { type: :string, default: 'porcelain_sanitary' },
            metal_material: { type: :string, default: 'chrome' }
          }) do |p, ctx|
    l = p[:length]
    w = p[:width]
    rh = p[:rim_height]
    g = Geo.group(ctx.entities, name: "Bathtub #{p[:type]} #{l.round}x#{w.round}", tag: :bathroom)
    e = g.entities
    if p[:type] == 'built_in'
      floor_z = rh - 420
      InteriorKit.box(e, 0, 0, 0, l, w, floor_z, p[:apron_material], 'Tub support / apron base')
      inner = InteriorKit.rrect(l / 2.0 + 40, w / 2.0, l - 200, w - 130, 120, 4)
      InteriorKit.plate(e, Geo.rect(0, 0, l, w), [inner], floor_z, 420, p[:material], 'Tub shell (acrylic)')
      InteriorKit.loft(InteriorKit.sub(e, 'Tub floor', p[:material]).entities,
                       [[InteriorKit.rrect(l / 2.0 + 40, w / 2.0, l - 200, w - 130, 120, 4), floor_z],
                        [InteriorKit.rrect(l / 2.0 + 40, w / 2.0, l - 200, w - 130, 120, 4), floor_z + 25]])
      InteriorKit.box(e, 0, w, 0, l, 10, rh - 5, p[:apron_material], 'Tiled apron')
      InteriorKit.disc(e, 220, w / 2.0, floor_z + 25, 35, 2, p[:metal_material], 'Waste', 16)
      InteriorKit.rod(e, [110, w / 2.0, floor_z + 330], [125, w / 2.0, floor_z + 330], 35, p[:metal_material], 'Overflow', 16)
      BathKit.wall_spout(e, 200, rh + 200, 160, p[:metal_material])
      BathKit.mixer_plate(e, 420, 0, rh + 200, p[:metal_material], 'Bath mixer')
    else
      prof = [[0, 0], [300, 0], [345, 60], [385, 300], [400, rh], [372, rh], [350, 300], [300, 90], [0, 80]]
      sx = l / (2.0 * 400)
      sy = w / (2.0 * 400)
      InteriorKit.turned(e, prof, l / 2.0, w / 2.0 + 100, p[:material], 'Freestanding tub (cast stone)', sx: sx, sy: sy, seg: 40)
      fx = l + 120
      InteriorKit.rod(e, [fx, w / 2.0 + 100, 0], [fx, w / 2.0 + 100, rh + 300], 16, p[:metal_material], 'Floor mixer column')
      InteriorKit.rod(e, [fx, w / 2.0 + 100, rh + 300], [fx - 180, w / 2.0 + 100, rh + 300], 11, p[:metal_material], 'Spout')
      InteriorKit.rod(e, [fx, w / 2.0 + 100, rh + 150], [fx, w / 2.0 + 160, rh + 230], 12, p[:metal_material], 'Hand shower')
      ctx.note('Freestanding tub: keep >= 150 mm to walls for cleaning; floor-mounted mixer needs a floor riser.')
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.track(g)
  end

  builder('towel_rail',
          category: 'bathroom',
          description: 'Towel rail: heated ladder radiator (2 uprights + horizontal bars), single bar, or ring, ' \
                       'on wall brackets. Origin = wall face at the rail centre, floor level.',
          params: {
            origin: { type: :point, default: [0, 0, 0] },
            rotation: { type: :number, default: 0 },
            type: { type: :enum, values: %w[ladder bar ring], default: 'ladder' },
            width: { type: :number, default: 500 },
            height: { type: :number, default: 1200, desc: 'ladder height, mm' },
            bottom: { type: :number, default: 300, desc: 'ladder bottom / bar height above floor, mm' },
            material: { type: :string, default: 'chrome' }
          }) do |p, ctx|
    w = p[:width]
    m = p[:material]
    g = Geo.group(ctx.entities, name: "Towel rail #{p[:type]} #{w.round}", tag: :bathroom)
    e = g.entities
    case p[:type]
    when 'ladder'
      z0 = p[:bottom]
      z1 = z0 + p[:height]
      [-w / 2.0, w / 2.0].each do |x|
        InteriorKit.rod(e, [x, 60, z0], [x, 60, z1], 14, m, 'Upright 28 mm')
        [z0 + 100, z1 - 100].each { |z| InteriorKit.rod(e, [x, 0, z], [x, 60, z], 10, m, 'Wall bracket') }
      end
      n = (p[:height] / 90.0).floor
      Geo.distribute(p[:height] - 80, n, 0).each do |zz|
        InteriorKit.rod(e, [-w / 2.0, 60, z0 + 40 + zz], [w / 2.0, 60, z0 + 40 + zz], 10, m, 'Rail bar 20 mm')
      end
      ctx.note("Heated ladder #{w.round}x#{p[:height].round}: #{n} bars; needs a fused spur / flow-return pipes.")
    when 'bar'
      z = p[:bottom] < 600 ? 1100 : p[:bottom]
      InteriorKit.rod(e, [-w / 2.0, 70, z], [w / 2.0, 70, z], 10, m, 'Towel bar')
      [-w / 2.0 + 20, w / 2.0 - 20].each do |x|
        InteriorKit.rod(e, [x, 0, z], [x, 70, z], 9, m, 'Bracket')
        InteriorKit.rod(e, [x, 0, z], [x, 4, z], 25, m, 'Rose', 16)
      end
    else
      z = p[:bottom] < 600 ? 1200 : p[:bottom]
      InteriorKit.rod(e, [0, 0, z], [0, 5, z], 28, m, 'Rose', 16)
      InteriorKit.rod(e, [0, 5, z], [0, 50, z], 8, m, 'Arm')
      pts = Geo.arc(0, 0, 90, 0, 360, 16).map { |a, b| [a, 60, z - 90 + b] }
      pts.each_cons(2) { |a, b| InteriorKit.rod(e, a, b, 6, m, 'Ring segment', 8) }
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.track(g)
  end

  builder('bathroom_room',
          category: 'bathroom',
          description: 'Complete bathroom in a rectangular room: floor tiles, wall tiling (full height or ' \
                       'wainscot) with a feature wall and door opening, shower or bathtub in the NE corner, ' \
                       'WC, vanity with mirror and towel rail, laid out on the north wall and checked against ' \
                       'IRC R307.1 / P2708.1 clearances (bathroom_clearance_check). Origin = inside SW corner ' \
                       '(plastered faces); door on the south wall.',
          params: {
            origin: { type: :point, default: [0, 0, 0] },
            rotation: { type: :number, default: 0 },
            room: { type: :array, default: [2700, 1900], desc: '[L (x), W (y)] plastered inside size, mm' },
            wet: { type: :enum, values: %w[shower bathtub], default: 'shower' },
            shower_size: { type: :array, default: [900, 900] },
            shower_base: { type: :enum, values: %w[tray linear_drain], default: 'linear_drain' },
            toilet_type: { type: :enum, values: %w[wall_hung floor], default: 'wall_hung' },
            vanity_width: { type: :number, default: 0, desc: '0 = auto (fit the space, max 1200)' },
            door_offset: { type: :number, default: 150, desc: 'door opening from the west wall, mm' },
            door_width: { type: :number, default: 800 },
            door_height: { type: :number, default: 2100 },
            tile_height: { type: :number, default: 2400, desc: 'wall tiling height (1200 = wainscot)' },
            tile_thickness: { type: :number, default: 10, desc: 'tile + adhesive, mm' },
            wall_tile: { type: :string, default: 'ceramic_wall_white' },
            feature_tile: { type: :string, default: 'marble_carrara', desc: 'north (fixture) wall' },
            floor_tile: { type: :string, default: 'porcelain_grey_600' },
            metal_material: { type: :string, default: 'chrome' },
            vanity_front: { type: :string, default: 'oak' }
          }) do |p, ctx|
    l, w = p[:room].map(&:to_f)
    raise ArgumentError, 'bathroom_room: room must be at least 1200 x 1200 mm' if l < 1200 || w < 1200

    t = p[:tile_thickness]
    th = p[:tile_height]
    parent = Geo.group(ctx.entities, name: "Bathroom #{l.round}x#{w.round}", tag: :bathroom)
    pe = parent.entities
    fl = l - 2 * t
    fw = w - 2 * t
    # wall tiling (inside the plastered faces)
    tiles = InteriorKit.sub(pe, 'Wall tiling')
    te = tiles.entities
    south = InteriorKit.sub(te, "South wall tiles h#{th.round}", p[:wall_tile])
    dz = [p[:door_height], th - 1].min
    holes = p[:door_offset] + p[:door_width] <= l ? [[p[:door_offset], 0, p[:door_width], dz]] : []
    Geo.xz_plate_with_holes(south.entities, l, th, t, holes, 0)
    InteriorKit.box(te, 0, w - t, 0, l, t, th, p[:feature_tile], "North feature wall h#{th.round}")
    InteriorKit.box(te, 0, t, 0, t, w - 2 * t, th, p[:wall_tile], 'West wall tiles')
    InteriorKit.box(te, l - t, t, 0, t, w - 2 * t, [th, 2100].max, p[:wall_tile], 'East wall tiles (wet zone)')
    ctx.within(pe) do |sub|
      sub.build('floor_finish', 'points' => [[t, t], [l - t, t], [l - t, w - t], [t, w - t]],
                                'material' => p[:floor_tile], 'thickness' => 12, 'skirting' => false,
                                'name' => 'Bathroom floor tiles')
      xr = l - t # east tile face
      yn = w - t # north tile face
      if p[:wet] == 'shower'
        sw, sd = p[:shower_size].map(&:to_f)
        wet_w = sw
        sub.build('shower', 'origin' => [xr, yn, 0], 'rotation' => 180, 'width' => sw, 'depth' => sd,
                            'base' => p[:shower_base], 'enclosure' => 'walk_in', 'metal_material' => p[:metal_material])
        wet_d = sd
      else
        wet_w = [fl - 1300, 1700].min
        raise ArgumentError, 'bathroom_room: room too short for a bathtub + WC (needs ~3000 mm)' if wet_w < 1400

        sub.build('bathtub', 'origin' => [xr, yn, 0], 'rotation' => 180, 'length' => wet_w, 'width' => 750,
                             'metal_material' => p[:metal_material])
        wet_d = 760
      end
      wc_x = xr - wet_w - 450
      wc_proj = p[:toilet_type] == 'wall_hung' ? 740 : 840
      sub.build('toilet', 'origin' => [wc_x, yn, 0], 'rotation' => 180, 'type' => p[:toilet_type],
                          'boxing_width' => [900, (wc_x - t) * 2 - 50].min, 'flush_plate_material' => p[:metal_material])
      span = wc_x - 450 - t
      vw = p[:vanity_width].to_f.positive? ? p[:vanity_width].to_f : [(span - 100) / 50.0 * 50, 1200].min.floor
      vx = nil
      if vw >= 450 && span >= vw
        vx = t + span / 2.0
        sub.build('basin_vanity', 'origin' => [vx, yn, 0], 'rotation' => 180, 'width' => vw,
                                  'metal_material' => p[:metal_material], 'front_material' => p[:vanity_front])
      elsif fw >= 1400
        vw = [600, fw - 700].min
        sub.build('basin_vanity', 'origin' => [t, t + 200 + vw / 2.0, 0], 'rotation' => -90, 'width' => vw,
                                  'depth' => 450, 'metal_material' => p[:metal_material], 'front_material' => p[:vanity_front])
        sub.warn('Vanity moved to the west wall (not enough length on the fixture wall).')
      else
        sub.warn('No room for a vanity: lengthen the room or use a smaller shower.')
      end
      rail_x = [xr - 350, p[:door_offset] + p[:door_width] + 350].max
      if rail_x < xr - 250
        sub.build('towel_rail', 'origin' => [rail_x, t, 0], 'material' => p[:metal_material])
      end
      left = vx ? wc_x - (vx + vw / 2.0) : wc_x - t
      chk = sub.calc('bathroom_clearance_check',
                     'wc_to_side_left' => left, 'wc_to_side_right' => xr - wet_w - wc_x,
                     'wc_front_clear' => fw - wc_proj, 'basin_front_clear' => fw - 500,
                     'shower_size' => p[:wet] == 'shower' ? p[:shower_size] : [900, 900],
                     'shower_front_clear' => fw - wet_d)
      chk[:checks].reject { |c| c[:ok] }.each { |c| sub.warn("#{c[:rule]}: #{c[:value]} (#{c[:limit]}, #{c[:source]})") }
      sub.note("Layout (east->west on the north wall): #{p[:wet]} #{wet_w.round}, WC at x=#{wc_x.round} " \
               "(#{(xr - wet_w - wc_x).round} to the wet zone), vanity #{vx ? vw.round : 'on west wall'}. " \
               "Clear in front of WC #{(fw - wc_proj).round} mm.")
    end
    ctx.note("Tiles: walls #{p[:wall_tile]} to #{th.round} mm, feature wall #{p[:feature_tile]}, floor " \
             "#{p[:floor_tile]}. Waterproof (tanking) floor + 150 mm up walls, full height in the shower.")
    Geo.place(parent, p[:origin], p[:rotation])
    ctx.track(parent)
  end
end
