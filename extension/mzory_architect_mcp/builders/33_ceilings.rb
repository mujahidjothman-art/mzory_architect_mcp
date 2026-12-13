# frozen_string_literal: true

module MzoryArchitect
  # Gypsum-board false ceilings, coffered ceilings and cornices.
  # Levels are absolute heights above FFL (mm). Room outlines are plan polygons.
  module CeilKit
    module_function

    K = InteriorKit
    BOARD = 12.5

    # Region between inset a and inset b of the room polygon, from z up by h.
    def ring(ents, poly, a, b, z, h, mat, name)
      outer = a.zero? ? Interiors.ccw(poly) : Interiors.inset(poly, a)
      inner = Interiors.inset(poly, b)
      K.plate(ents, outer, [inner], z, h, mat, name)
    end

    def field(ents, poly, a, z, h, mat, name)
      pts = a.zero? ? Interiors.ccw(poly) : Interiors.inset(poly, a)
      K.plate(ents, pts, [], z, h, mat, name)
    end

    # Points every ~spacing along the inset(off) loop, keeping clear of corners.
    def along(poly, off, spacing)
      loop = Interiors.inset(poly, off)
      pts = []
      loop.each_with_index do |a, i|
        b = loop[(i + 1) % loop.size]
        len = Geo.dist2(a, b)
        next if len < 300

        n = [(len / spacing).round, 1].max
        Geo.distribute(len, n, len / (2.0 * n)).each do |s|
          f = s / len
          pts << [a[0] + (b[0] - a[0]) * f, a[1] + (b[1] - a[1]) * f]
        end
      end
      pts
    end

    # Grid of points inside inset(margin) of the polygon.
    def grid(poly, margin, spacing)
      area = Interiors.inset(poly, margin)
      test = margin > 5 ? Interiors.inset(poly, margin - 5) : poly # tolerance: grid ends lie on the inset edge
      xs = area.map(&:first)
      ys = area.map(&:last)
      nx = [((xs.max - xs.min) / spacing).round, 0].max + 1
      ny = [((ys.max - ys.min) / spacing).round, 0].max + 1
      out = []
      Geo.distribute(xs.max - xs.min, nx).each do |gx|
        Geo.distribute(ys.max - ys.min, ny).each do |gy|
          q = [xs.min + gx, ys.min + gy]
          out << q if Interiors.inside?(q, test)
        end
      end
      out
    end

    def downlight_def(model, trim)
      K.definition(model, "Downlight 90 mm #{trim}") do |e|
        K.disc(e, 0, 0, -2, 46, 2, trim, 'Trim ring', 24)
        K.disc(e, 0, 0, -3, 34, 1, 'light_emitter', 'LED lens', 24)
        K.disc(e, 0, 0, 0, 40, 70, 'aluminium_silver', 'Heat-sink body', 16)
      end
    end

    def hanger_def(model, len)
      K.definition(model, "Ceiling hanger #{len.round}") do |e|
        K.rod(e, [0, 0, 0], [0, 0, len], 3, 'steel_structural', 'Hanger rod', 8)
      end
    end
  end

  builder('gypsum_ceiling',
          category: 'ceilings',
          description: 'Gypsum-board (12.5 mm) false ceiling over a room polygon: flat with shadow gap, ' \
                       'perimeter bulkhead, perimeter cove with hidden LED strip and warm glow, double tray, or ' \
                       'floating panel. Real drops, 15 mm shadow-gap trim at walls, cove lip, LED strip, ' \
                       'recessed downlights (components) and optional hangers. Checks plenum and clear height ' \
                       '(ceiling_drop_guide).',
          params: {
            points: { type: :array, default: [[0, 0], [4500, 0], [4500, 3800], [0, 3800]], desc: '[[x,y],...] room (wall faces), mm' },
            style: { type: :enum, values: %w[flat bulkhead cove double_tray floating_panel], default: 'cove' },
            field_height: { type: :number, default: 3000, desc: 'main (highest) ceiling field, mm above FFL' },
            band_height: { type: :number, default: 2750, desc: 'underside of the perimeter band / floating panel' },
            band_width: { type: :number, default: 600, min: 250 },
            cove_depth: { type: :number, default: 150, desc: 'how far the field overhangs the LED recess' },
            cove_opening: { type: :number, default: 120, desc: 'clear height of the cove slot' },
            shadow_gap: { type: :number, default: 15, min: 0, max: 40 },
            tray_inset: { type: :number, default: 600, desc: 'double_tray: inner tray from the band edge' },
            tray_rise: { type: :number, default: 100 },
            slab_height: { type: :number, default: 3250, desc: 'structural slab soffit, for plenum checks' },
            led: { type: :boolean, default: true },
            downlights: { type: :boolean, default: true },
            downlight_spacing: { type: :number, default: 1100 },
            hangers: { type: :boolean, default: false, desc: 'show hanger rods at 1200 mm grid' },
            material: { type: :string, default: 'gypsum_board' },
            trim_material: { type: :string, default: 'aluminium_dark' },
            name: { type: :string, default: 'Gypsum ceiling' }
          }) do |p, ctx|
    poly = Interiors.ccw(p[:points])
    zf = p[:field_height]
    zb = p[:band_height]
    bw = p[:band_width]
    sg = p[:shadow_gap]
    cd = p[:cove_depth]
    mat = p[:material]
    st = p[:style]
    b = CeilKit::BOARD
    g = Geo.group(ctx.entities, name: "#{p[:name]} #{st} +#{zf.round}", tag: :ceilings)
    e = g.entities
    ring = ->(a, bb, z, h, m, n) { CeilKit.ring(e, poly, a, bb, z, h, m, n) }
    trim_z = st == 'flat' || st == 'floating_panel' ? zf : zb
    ring.call(0, sg, trim_z + 15, 10, p[:trim_material], 'Shadow-gap trim 15 mm') if sg.positive?
    low = zf
    case st
    when 'flat'
      CeilKit.field(e, poly, sg, zf, b, mat, 'Ceiling board 12.5 mm')
    when 'bulkhead'
      raise ArgumentError, 'gypsum_ceiling: band_height must be below field_height' unless zb < zf - 20

      ring.call(sg, bw, zb, zf - zb + b, mat, "Perimeter bulkhead #{bw.round} drop #{(zf - zb).round}")
      CeilKit.field(e, poly, bw, zf, b, mat, 'Central field')
      low = zb
    when 'cove', 'double_tray'
      op = p[:cove_opening]
      bt = zf - zb - op
      raise ArgumentError, "gypsum_ceiling: field - band (#{(zf - zb).round}) must exceed cove_opening + 50" if bt < 50
      raise ArgumentError, 'gypsum_ceiling: band_width must exceed cove_depth + shadow gap + 40' if bw - cd - b <= sg + 25

      ring.call(sg, bw, zb, bt, mat, "Perimeter band #{bw.round} (fascia #{bt.round})")
      ring.call(bw - b, bw, zb + bt, 45, mat, 'Cove lip 45 (hides LED)')
      ring.call(bw - cd - b, bw - cd, zb + bt, op + b, mat, 'Cove back')
      ring.call(bw - cd, bw, zf - 1, 1, 'light_warm_glow', 'Cove light wash') if p[:led]
      if p[:led]
        ring.call(bw - cd + 15, bw - cd + 27, zb + bt, 6, 'light_emitter', 'LED strip 12 mm (2700-3000 K)')
      end
      if st == 'double_tray'
        ti = p[:tray_inset]
        tr = p[:tray_rise]
        ring.call(bw - cd, bw + ti, zf, b, mat, 'Ceiling field')
        ring.call(bw + ti - b, bw + ti, zf, tr + b, mat, 'Tray fascia')
        CeilKit.field(e, poly, bw + ti, zf + tr, b, mat, "Inner tray +#{tr.round}")
        ring.call(bw + ti, bw + ti + 40, zf + tr - 1, 1, 'light_warm_glow', 'Tray edge glow') if p[:led]
      else
        CeilKit.field(e, poly, bw - cd, zf, b, mat, 'Central field (over cove)')
      end
      low = zb
    when 'floating_panel'
      CeilKit.field(e, poly, sg, zf, b, mat, 'Ceiling board 12.5 mm')
      raise ArgumentError, 'gypsum_ceiling: floating panel needs band_height < field_height - 150' if zb > zf - 150

      CeilKit.field(e, poly, bw, zb, 100, mat, "Floating panel (drop #{(zf - zb).round})")
      if p[:led]
        ring.call(bw + 40, bw + 52, zb + 100, 6, 'light_emitter', 'LED strip on panel top')
        ring.call(bw - 150, bw + 60, zf - 1, 1, 'light_warm_glow', 'Ceiling light wash')
      end
      Interiors.inset(poly, bw + 300).each do |q|
        InteriorKit.rod(e, [q[0], q[1], zb + 100], [q[0], q[1], zf], 4, 'steel_structural', 'Panel hanger')
      end
      low = zb
    end
    if p[:downlights]
      dl = CeilKit.downlight_def(ctx.model, 'plastic_white')
      pts = case st
            when 'flat' then CeilKit.grid(poly, 600, p[:downlight_spacing] * 1.2)
            when 'floating_panel' then CeilKit.grid(Interiors.inset(poly, bw), 400, p[:downlight_spacing])
            else CeilKit.along(poly, (sg + bw - cd) / 2.0, p[:downlight_spacing])
            end
      z = %w[flat].include?(st) ? zf : zb
      pts.each { |x, y| InteriorKit.instance(e, dl, x, y, z) }
      ctx.note("#{pts.size} recessed downlights (90 mm cut-out) at ~#{p[:downlight_spacing].round} mm.")
    end
    if p[:hangers]
      top = p[:slab_height]
      len = top - zf - b
      if len > 20
        hd = CeilKit.hanger_def(ctx.model, len)
        hp = CeilKit.grid(poly, 300, 1200)
        hp.each { |x, y| InteriorKit.instance(e, hd, x, y, zf + b) }
        ctx.note("#{hp.size} hangers at <= 1200 mm c/c (typical; follow the board system's tables).")
      end
    end
    r = ctx.calc('ceiling_drop_guide', 'slab_height' => p[:slab_height], 'field_height' => zf, 'band_height' => low)
    r[:checks].reject { |c| c[:ok] }.each do |c|
      next if st == 'flat' && c[:rule].start_with?('Step')

      ctx.warn("#{c[:rule]}: #{c[:value]} (#{c[:limit]}, #{c[:source]})")
    end
    area = Interiors.signed_area(poly) / 1e6
    ctx.note("Ceiling #{st}: field +#{zf.round}, lowest +#{low.round}, board area ~#{(area * (st == 'flat' ? 1.05 : 1.35)).round(1)} m2 " \
             '(incl. fascias, rule of thumb). Use moisture-resistant board in wet rooms.')
    ctx.track(g)
  end

  builder('coffered_ceiling',
          category: 'ceilings',
          description: 'Coffered ceiling (classic or modern): perimeter frame and a grid of beams under a flat ' \
                       'ceiling, each coffer with a stepped inner moulding and optional gold accent bead. ' \
                       'Origin = SW inside corner of the room at floor level; size [L, W].',
          params: {
            origin: { type: :point, default: [0, 0, 0] },
            rotation: { type: :number, default: 0 },
            size: { type: :array, default: [4800, 4000], desc: '[L, W] mm' },
            ceiling_height: { type: :number, default: 3000, desc: 'flat ceiling (coffer top) above FFL' },
            beam_depth: { type: :number, default: 180 },
            beam_width: { type: :number, default: 180 },
            bay: { type: :number, default: 1200, desc: 'target coffer spacing' },
            material: { type: :string, default: 'gypsum_board', desc: 'gypsum_board, wood_painted_white, walnut' },
            accent_material: { type: :string, default: '', desc: 'e.g. gold_leaf for the inner bead; empty = none' }
          }) do |p, ctx|
    l, w = p[:size].map(&:to_f)
    h = p[:ceiling_height]
    bd = p[:beam_depth]
    bwd = p[:beam_width]
    mat = p[:material]
    g = Geo.group(ctx.entities, name: "Coffered ceiling #{l.round}x#{w.round}", tag: :ceilings)
    e = g.entities
    InteriorKit.box(e, 0, 0, h, l, w, CeilKit::BOARD, mat, 'Ceiling board')
    nx = [(l / p[:bay]).round, 1].max
    ny = [(w / p[:bay]).round, 1].max
    fx = bwd / 2.0
    InteriorKit.box(e, 0, 0, h - bd, l, fx, bd, mat, 'Frame S')
    InteriorKit.box(e, 0, w - fx, h - bd, l, fx, bd, mat, 'Frame N')
    InteriorKit.box(e, 0, fx, h - bd, fx, w - 2 * fx, bd, mat, 'Frame W')
    InteriorKit.box(e, l - fx, fx, h - bd, fx, w - 2 * fx, bd, mat, 'Frame E')
    sx = (l - bwd) / nx
    sy = (w - bwd) / ny
    (1...nx).each { |i| InteriorKit.box(e, fx + i * sx - bwd / 2.0, fx, h - bd, bwd, w - 2 * fx, bd, mat, 'Beam Y') }
    (1...ny).each do |j|
      (0...nx).each do |i|
        x0 = i.zero? ? fx : fx + i * sx + fx
        x1 = i == nx - 1 ? l - fx : fx + (i + 1) * sx - fx
        InteriorKit.box(e, x0, fx + j * sy - bwd / 2.0, h - bd, x1 - x0, bwd, bd, mat, 'Beam X')
      end
    end
    nx.times do |i|
      ny.times do |j|
        cx0 = fx + i * sx + (i.zero? ? 0 : fx)
        cx1 = fx + (i + 1) * sx - (i == nx - 1 ? 0 : fx)
        cy0 = fx + j * sy + (j.zero? ? 0 : fx)
        cy1 = fx + (j + 1) * sy - (j == ny - 1 ? 0 : fx)
        outer = Geo.rect(cx0, cy0, cx1 - cx0, cy1 - cy0)
        inner = Geo.rect(cx0 + 40, cy0 + 40, cx1 - cx0 - 80, cy1 - cy0 - 80)
        next if cx1 - cx0 < 200 || cy1 - cy0 < 200

        InteriorKit.plate(e, outer, [inner], h - 40, 40, mat, 'Coffer step moulding')
        unless p[:accent_material].to_s.empty?
          InteriorKit.plate(e, inner, [Geo.rect(cx0 + 52, cy0 + 52, cx1 - cx0 - 104, cy1 - cy0 - 104)], h - 8, 8,
                            p[:accent_material], 'Accent bead')
        end
      end
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.note("#{nx} x #{ny} coffers, beams #{bwd.round}x#{bd.round}; underside of beams at #{(h - bd).round} mm.")
    ctx.warn("Beams leave #{(h - bd).round} mm clear (< 2400 typical)") if h - bd < 2400
    ctx.track(g)
  end

  builder('ceiling_cornice',
          category: 'ceilings',
          description: 'Gypsum cornice swept along the wall/ceiling junction of a room polygon (Follow Me, ' \
                       'mitred corners): cove, classic ogee with fillets, or modern step. Also use it inside a ' \
                       'bulkhead by giving the band outline and band height.',
          params: {
            points: { type: :array, default: [[0, 0], [4500, 0], [4500, 3800], [0, 3800]], desc: '[[x,y],...] room, mm' },
            height: { type: :number, default: 3000, desc: 'ceiling level where the cornice is fixed' },
            profile: { type: :enum, values: %w[cove classic step], default: 'classic' },
            projection: { type: :number, default: 120, desc: 'onto the ceiling, mm' },
            drop: { type: :number, default: 120, desc: 'down the wall, mm' },
            material: { type: :string, default: 'stucco_ornament' }
          }) do |p, ctx|
    poly = Interiors.ccw(p[:points])
    pr = p[:projection]
    dr = p[:drop]
    prof = case p[:profile]
           when 'cove'
             [[0, 0], [0, -dr]] + (1..9).map do |i|
               a = Units.deg(180 - 10 * i)
               [pr + pr * Math.cos(a), -dr + dr * Math.sin(a)]
             end
           when 'step'
             [[0, 0], [0, -dr], [pr * 0.35, -dr], [pr * 0.35, -dr * 0.55], [pr * 0.7, -dr * 0.55], [pr * 0.7, -dr * 0.25],
              [pr, -dr * 0.25], [pr, 0]]
           else
             curve = (0..8).map do |i|
               t = i / 8.0
               [pr * (0.18 + 0.64 * t), -dr * 0.82 + dr * 0.64 * (1 - Math.cos(Math::PI * t)) / 2.0 + dr * 0.06 * Math.sin(2 * Math::PI * t)]
             end
             [[0, 0], [0, -dr], [pr * 0.08, -dr], [pr * 0.08, -dr * 0.9], [pr * 0.18, -dr * 0.9]] + curve +
               [[pr * 0.9, -dr * 0.18], [pr * 0.9, -dr * 0.1], [pr, -dr * 0.1], [pr, 0]]
           end
    cw = poly.reverse
    i = (0...cw.size).max_by { |k| Geo.dist2(cw[k], cw[(k + 1) % cw.size]) }
    a = cw[i]
    b = cw[(i + 1) % cw.size]
    mid = [(a[0] + b[0]) / 2.0, (a[1] + b[1]) / 2.0]
    loop = [mid] + cw[(i + 1)..-1] + cw[0..i]
    path = loop.map { |x, y| [x, y, p[:height]] }
    len = Interiors.perimeter(poly) / 1000.0
    g = Geo.group(ctx.entities, name: "Cornice #{p[:profile]} #{pr.round}x#{dr.round} (#{len.round(1)} m)", tag: :ceilings,
                                material: p[:material])
    Geo.sweep(g.entities, prof, path, closed: true)
    ctx.note("Cornice #{len.round(1)} m (+10 % for mitres/waste, rule of thumb); fix with gypsum adhesive, fill joints.")
    ctx.track(g)
  end
end
