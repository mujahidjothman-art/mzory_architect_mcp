# frozen_string_literal: true

module MzoryArchitect
  # Interior & exterior trim: cornices, skirting, dado, panelling, casings,
  # pediments over windows, ceiling roses. Uses ClassicKit (40_classical.rb).
  module ClassicKit
    module_function

    CROWN_STYLES = {
      'cove' => [[:up, 0.12], [:out, 0.06], [:cavetto, 0.70, 0.82], [:out, 0.12], [:up, 0.18]],
      'ogee' => [[:up, 0.10], [:out, 0.05], [:cyma_reversa, 0.25, 0.20], [:out, 0.03], [:up, 0.05],
                 [:cyma_recta, 0.50, 0.62], [:out, 0.10], [:up, 0.10]],
      'classic' => [[:up, 0.06], [:out, 0.04], [:cyma_reversa, 0.18, 0.12], [:out, 0.03], [:up, 0.04],
                    [:ovolo, 0.16, 0.16], [:out, 0.25], [:up, 0.22], [:out, 0.03], [:up, 0.04],
                    [:cyma_recta, 0.26, 0.33], [:up, 0.04]],
      'dentil' => [[:up, 0.06], [:out, 0.03], [:cyma_reversa, 0.14, 0.10], [:out, 0.02], [:dentil, 0.22, 0.16],
                   [:ovolo, 0.14, 0.13], [:out, 0.25], [:up, 0.18], [:out, 0.03], [:cyma_recta, 0.22, 0.28],
                   [:up, 0.04]],
      'modern_step' => [[:up, 0.3], [:out, 0.3], [:up, 0.3], [:out, 0.3], [:up, 0.4], [:out, 0.4]]
    }.freeze

    # Clockwise room loop (u = right of travel = into the room).
    def room_loop(origin, length, width, points)
      if points.is_a?(Array) && points.size >= 3
        pts = points.map { |q| [q[0].to_f, q[1].to_f] }
        pts.reverse! if signed_area(pts).positive?
        pts
      else
        x0 = origin[0]
        y0 = origin[1]
        [[x0, y0], [x0, y0 + width], [x0 + length, y0 + width], [x0 + length, y0]]
      end
    end

    # Returns a list of [path3d, closed] runs around the loop at height z, leaving
    # gaps [[distance_from_first_corner, width], ...] (e.g. door openings).
    def loop_runs(loop, z, gaps)
      ring = loop + [loop.first]
      cum = [0.0]
      ring.each_cons(2) { |a, b| cum << cum.last + Geo.dist2(a, b) }
      per = cum.last
      if gaps.nil? || gaps.empty?
        a = ring[0]
        b = ring[1]
        mid = [(a[0] + b[0]) / 2.0, (a[1] + b[1]) / 2.0]
        return [[([mid] + loop[1..-1] + [a]).map { |q| [q[0], q[1], z] }, true]]
      end
      cuts = gaps.map { |s, w| [s.to_f.clamp(0, per), (s.to_f + w.to_f).clamp(0, per)] }.sort
      keep = []
      cur = 0.0
      cuts.each do |s, e|
        keep << [cur, s] if s - cur > 20
        cur = [cur, e].max
      end
      keep << [cur, per] if per - cur > 20
      if keep.size > 1 && keep.first[0] < 1e-6 && (keep.last[1] - per).abs < 1e-6
        last = keep.pop
        keep[0] = [last[0] - per, keep[0][1]]
      end
      keep.map { |a, b| [poly_between(ring, cum, a, b).map { |q| [q[0], q[1], z] }, false] }
    end

    def point_at(ring, cum, d)
      per = cum.last
      d += per while d.negative?
      d -= per while d > per
      i = (0...(cum.size - 1)).find { |k| d <= cum[k + 1] + 1e-9 } || (cum.size - 2)
      seg = cum[i + 1] - cum[i]
      f = seg.positive? ? (d - cum[i]) / seg : 0
      a = ring[i]
      b = ring[i + 1]
      [a[0] + (b[0] - a[0]) * f, a[1] + (b[1] - a[1]) * f]
    end

    def poly_between(ring, cum, a, b)
      per = cum.last
      pts = [point_at(ring, cum, a)]
      ([0] + cum[1..-2] + cum[1..-2].map { |c| c + per } + cum[1..-2].map { |c| c - per }).sort.each do |c|
        pts << point_at(ring, cum, c) if c > a + 1 && c < b - 1
      end
      pts << point_at(ring, cum, b)
      dedupe(pts)
    end

    def casing_profile(style, cw, pj)
      case style
      when 'flat'
        [[0, 0], [pj * 0.8, 0], [pj, cw * 0.15], [pj, cw], [0, cw]]
      when 'ogee'
        pr = Prof.new(0, 0).out(pj * 0.55).up(cw * 0.55).cyma_reversa(cw * 0.3, pj * 0.35).up(cw * 0.1)
                 .to(pj * 0.85, cw).to(0, cw)
        dedupe(pr.pts)
      else # classical architrave: two fasciae + cyma reversa + backband
        pr = Prof.new(0, 0).out(pj * 0.42).up(cw * 0.32).out(pj * 0.12).up(cw * 0.3).cyma_reversa(cw * 0.12, pj * 0.2)
                 .up(cw * 0.06).out(pj * 0.26).up(cw * 0.12).ovolo(cw * 0.08, -pj * 0.2).to(0, cw)
        dedupe(pr.pts)
      end
    end

    def small_cornice(hc, pc, back)
      Prof.new(0, 0).cyma_reversa(hc * 0.22, pc * 0.18).up(hc * 0.06).ovolo(hc * 0.14, pc * 0.14).out(pc * 0.38)
          .up(hc * 0.28).cyma_recta(hc * 0.25, pc * 0.3).up(hc * 0.05).close(-back)
    end

    # Opening trim: jambs + head (mitred, or with corner rosettes), plinths,
    # optional overdoor cornice. Opening centred on x = 0, from z = zb to zt, wall face y = 0.
    def opening_trim(ctx, e, w, zb, zt, cw, pj, style, plinth_h, rosettes, head, material)
      hw = w / 2.0
      prof = casing_profile(style, cw, pj)
      zj = zb + plinth_h
      if rosettes
        sub(e, 'Casing left jamb', material) { |g| sweep_frame(g, prof, [[-hw, 0, zj], [-hw, 0, zt]], [0, -1, 0], [-1, 0, 0]) }
        sub(e, 'Casing right jamb', material) { |g| sweep_frame(g, prof, [[hw, 0, zj], [hw, 0, zt]], [0, -1, 0], [1, 0, 0]) }
        sub(e, 'Casing head', material) { |g| sweep_frame(g, prof, [[-hw, 0, zt], [hw, 0, zt]], [0, -1, 0], [0, 0, 1]) }
        ros = rosette_def(ctx.model, cw * 0.72, material)
        [-1, 1].each do |sd|
          x0 = sd.negative? ? -hw - cw : hw
          sub(e, 'Corner block', material) do |g|
            Geo.raw_box(g, x0, -pj - 3, zt, cw, pj + 3, cw)
          end
          e.add_instance(ros, tr(x0 + cw / 2.0, -pj - 3, zt + cw / 2.0) * rx(90))
        end
      else
        sub(e, 'Casing (mitred)', material) do |g|
          sweep_frame(g, prof, [[-hw, 0, zj], [-hw, 0, zt], [hw, 0, zt], [hw, 0, zj]], [0, -1, 0], [-1, 0, 0])
        end
      end
      if plinth_h.positive?
        [-1, 1].each do |sd|
          x0 = sd.negative? ? -hw - cw - 6 : hw
          box_part(e, x0, -pj - 6, zb, cw + 6, pj + 6, plinth_h, name: 'Plinth block', material: material)
        end
      end
      return unless head == 'cornice'

      zf = zt + cw
      fh = cw * 0.9
      box_part(e, -hw - cw, -pj * 0.6, zf, w + 2 * cw, pj * 0.6, fh, name: 'Overdoor frieze', material: material)
      sub(e, 'Overdoor cornice', material) do |g|
        u_sweep(g, hw + cw, pj * 0.6, zf + fh, small_cornice(cw * 0.9, cw * 0.8, pj * 0.6))
      end
    end
  end

  ROOM_TRIM_PARAMS = {
    origin: { type: :point, default: [0, 0, 0], desc: 'room min corner (inside face of walls), z = floor level, mm' },
    length: { type: :number, default: 5000, min: 500, desc: 'room inside length (X)' },
    width: { type: :number, default: 4000, min: 500, desc: 'room inside width (Y)' },
    points: { type: :array, default: [], desc: 'optional room outline [[x,y],...] (inside faces) instead of length/width' }
  }.freeze

  builder('crown_moulding',
          category: 'mouldings',
          description: 'Interior cornice / crown moulding swept around a room at the ceiling (cove, ogee, classic ' \
                       'cornice, dentil cornice or modern stepped profile), mitred at every corner, with dentil ' \
                       'components for the dentil style. Size defaults to ~1/17 of the ceiling height.',
          params: ROOM_TRIM_PARAMS.merge(
            ceiling_height: { type: :number, default: 3000, min: 2000 },
            style: { type: :enum, values: ClassicKit::CROWN_STYLES.keys, default: 'classic' },
            drop: { type: :number, default: 0, min: 0, desc: 'height on the wall, mm; 0 = auto' },
            projection: { type: :number, default: 0, min: 0, desc: 'onto the ceiling, mm; 0 = auto' },
            material: { type: :string, default: 'stucco_ornament' }
          )) do |p, ctx|
    trim = ctx.calc('interior_trim_proportions', ceiling_height: p[:ceiling_height])[:result]
    d = p[:drop].positive? ? p[:drop] : trim[:crown_drop]
    pj = p[:projection].positive? ? p[:projection] : (p[:style] == 'cove' ? d * 1.1 : d * 0.95)
    loop_pts = ClassicKit.room_loop(p[:origin], p[:length], p[:width], p[:points])
    zc = p[:origin][2] + p[:ceiling_height]
    pr, zones = ClassicKit.profile_ops(ClassicKit::CROWN_STYLES[p[:style]], d, pj, u0: 0, v0: -d)
    poly = pr.close(0)
    n_d = 0
    g = Geo.group(ctx.entities, name: format('Crown moulding %s %dx%d', p[:style], d.round, pj.round), tag: :decor) do |e|
      ClassicKit.loop_runs(loop_pts, zc, []).each do |path, closed|
        ClassicKit.sub(e, 'Cornice run', p[:material]) do |s|
          Geo.sweep(s, poly, path, closed: closed)
          ClassicKit.soften(s, 30)
        end
      end
      zones.each do |zn|
        hgt = zn[:v1] - zn[:v0]
        dd = ClassicKit.dentil_def(ctx.model, hgt * 0.55, hgt, zn[:proj], p[:material])
        ClassicKit.sub(e, 'Dentils') do |s|
          n_d = ClassicKit.along(s, dd, loop_pts.map { |q| [q[0], q[1], zc] } + [[loop_pts[0][0], loop_pts[0][1], zc]],
                                 hgt * 0.55 * (1 + 2.0 / 3), margin: pj, u: zn[:u], z: zn[:v0])
        end
      end
    end
    ctx.note(format('Cornice %s: drop %d mm x projection %d mm (rule of thumb %d-%d for a %d mm ceiling)%s.',
                    p[:style], d.round, pj.round, trim[:crown_range][0], trim[:crown_range][1], p[:ceiling_height].round,
                    n_d.positive? ? format(', %d dentils', n_d) : ''))
    ctx.track(g)
  end

  builder('baseboard',
          category: 'mouldings',
          description: 'Skirting/baseboard swept around a room at floor level (classical ogee top, bullnose or modern), ' \
                       'mitred at corners, with gaps for door openings measured along the perimeter.',
          params: ROOM_TRIM_PARAMS.merge(
            height: { type: :number, default: 0, min: 0, desc: 'mm; 0 = ~5.5 % of ceiling height (100-250)' },
            ceiling_height: { type: :number, default: 3000, min: 2000 },
            thickness: { type: :number, default: 20, min: 8, max: 60 },
            style: { type: :enum, values: %w[classical bullnose modern], default: 'classical' },
            openings: { type: :array, default: [], desc: '[[distance from the first corner along the clockwise perimeter, width], ...] mm' },
            material: { type: :string, default: 'wood_painted_white' }
          )) do |p, ctx|
    h = p[:height].positive? ? p[:height] : ctx.calc('interior_trim_proportions', ceiling_height: p[:ceiling_height])[:result][:baseboard_height]
    t = p[:thickness]
    prof = case p[:style]
           when 'modern' then ClassicKit::Prof.new(0, 0).out(t).up(h).close(0)
           when 'bullnose' then ClassicKit::Prof.new(0, 0).out(t).up(h - t).ovolo(t, -t * 0.99).close(0)
           else ClassicKit::Prof.new(0, 0).out(t).up(h * 0.12).back(t * 0.15).up(h * 0.52).cyma_reversa(h * 0.24, -t * 0.45)
                                .up(h * 0.12).close(0)
           end
    loop_pts = ClassicKit.room_loop(p[:origin], p[:length], p[:width], p[:points])
    runs = ClassicKit.loop_runs(loop_pts, p[:origin][2], p[:openings])
    g = Geo.group(ctx.entities, name: format('Baseboard %s H%d', p[:style], h.round), tag: :decor) do |e|
      runs.each do |path, closed|
        next if path.size < 2

        ClassicKit.sub(e, 'Baseboard run', p[:material]) { |s| Geo.sweep(s, prof, path, closed: closed) }
      end
    end
    ctx.note(format('Baseboard %d x %d mm, %d run(s); %d opening(s) left clear.', h.round, t.round, runs.size, p[:openings].size))
    ctx.track(g)
  end

  builder('chair_rail',
          category: 'mouldings',
          description: 'Chair/dado rail swept around a room at ~0.3 of the wall height (850-1000 mm) with a classical ' \
                       'cavetto-ovolo profile; gaps for openings like baseboard.',
          params: ROOM_TRIM_PARAMS.merge(
            height: { type: :number, default: 900, min: 300, desc: 'bottom of rail above floor, mm' },
            rail_height: { type: :number, default: 65, min: 20 },
            projection: { type: :number, default: 28, min: 8 },
            openings: { type: :array, default: [], desc: '[[distance along perimeter, width], ...]' },
            material: { type: :string, default: 'wood_painted_white' }
          )) do |p, ctx|
    h = p[:rail_height]
    t = p[:projection]
    prof = ClassicKit::Prof.new(0, 0).out(t * 0.3).cavetto(h * 0.25, t * 0.3).up(h * 0.1).ovolo(h * 0.35, t * 0.4)
                           .up(h * 0.1).to(t * 0.55, h).close(0)
    loop_pts = ClassicKit.room_loop(p[:origin], p[:length], p[:width], p[:points])
    runs = ClassicKit.loop_runs(loop_pts, p[:origin][2] + p[:height], p[:openings])
    g = Geo.group(ctx.entities, name: format('Chair rail @%d', p[:height].round), tag: :decor) do |e|
      runs.each do |path, closed|
        ClassicKit.sub(e, 'Chair rail run', p[:material]) { |s| Geo.sweep(s, prof, path, closed: closed) }
      end
    end
    ctx.track(g)
  end

  builder('wainscoting',
          category: 'mouldings',
          description: 'Wall panelling (dado wainscot or full-height boiserie) on one wall: backing board, stiles and ' \
                       'rails, raised or flat panels with applied frame mouldings, cap rail and base. Wall face at ' \
                       'local y=0, room toward -Y.',
          params: {
            origin: { type: :point, default: [0, 0, 0], desc: 'start of the run on the wall face at floor level, mm' },
            length: { type: :number, default: 3600, min: 400 },
            height: { type: :number, default: 1000, min: 400, desc: 'top of cap rail; ~2400+ for boiserie' },
            panels: { type: :integer, default: 0, min: 0, desc: '0 = auto (~600-800 mm wide)' },
            stile: { type: :number, default: 90, min: 30 },
            panel_style: { type: :enum, values: %w[raised flat moulded], default: 'raised' },
            rotation: { type: :number, default: 0 },
            material: { type: :string, default: 'wood_painted_white' }
          }) do |p, ctx|
    l = p[:length]
    hgt = p[:height]
    n = p[:panels].positive? ? p[:panels] : [(l / 700.0).round, 1].max
    sw = p[:stile]
    base_h = [hgt * 0.13, 150].min
    cap_h = 50
    br = sw * 1.3
    tr_ = sw * 1.1
    pw = (l - (n + 1) * sw) / n
    ph = hgt - base_h - br - tr_ - cap_h
    raise ArgumentError, 'wainscoting: panels too small - reduce count or stile width' if pw < 80 || ph < 80

    mat = p[:material]
    g = Geo.group(ctx.entities, name: format('Wainscoting %dx%d %d panels', l.round, hgt.round, n), tag: :decor) do |e|
      ClassicKit.box_part(e, 0, -12, 0, l, 12, hgt - cap_h, name: 'Backing board', material: mat)
      ClassicKit.sub(e, 'Stiles & rails', mat) do |sr|
        ClassicKit.box_part(sr, 0, -32, base_h, l, 20, br, name: 'Bottom rail')
        ClassicKit.box_part(sr, 0, -32, hgt - cap_h - tr_, l, 20, tr_, name: 'Top rail')
        (n + 1).times do |i|
          ClassicKit.box_part(sr, i * (pw + sw), -32, base_h + br, sw, 20, ph, name: "Stile #{i + 1}")
        end
      end
      frame = [[0, 0], [18, 0], [18, 4], [13, 12], [7, 22], [0, 24]]
      ClassicKit.sub(e, 'Panels', mat) do |pe|
        n.times do |i|
          x0 = sw + i * (pw + sw)
          z0 = base_h + br
          x1 = x0 + pw
          z1 = z0 + ph
          xm = (x0 + x1) / 2.0
          unless p[:panel_style] == 'flat'
            ClassicKit.sub(pe, "Panel mould #{i + 1}") do |s|
              ClassicKit.sweep_frame(s, frame, [[xm, -12, z0], [x1, -12, z0], [x1, -12, z1], [x0, -12, z1], [x0, -12, z0]],
                                     [0, -1, 0], [0, 0, 1], closed: true)
            end
          end
          next unless p[:panel_style] == 'raised'

          ClassicKit.sub(pe, "Raised field #{i + 1}") do |s|
            a = [[x0 + 30, -12, z0 + 30], [x1 - 30, -12, z0 + 30], [x1 - 30, -12, z1 - 30], [x0 + 30, -12, z1 - 30]]
            b = [[x0 + 70, -26, z0 + 70], [x1 - 70, -26, z0 + 70], [x1 - 70, -26, z1 - 70], [x0 + 70, -26, z1 - 70]]
            ClassicKit.loft(s, [a, b])
          end
        end
      end
      cap = [[0, 0], [-22, 0], [-28, 10], [-32, 25], [-32, 38], [-24, 50], [0, 50]]
      ClassicKit.seg_extrude(e, cap, [0, 0, hgt - cap_h], [l, 0, hgt - cap_h], name: 'Cap rail', material: mat)
      base = [[0, 0], [-20, 0], [-20, base_h * 0.65], [-14, base_h * 0.85], [-8, base_h], [0, base_h]]
      ClassicKit.seg_extrude(e, base, [0, 0, 0], [l, 0, 0], name: 'Base', material: mat)
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.note(format('%d %s panels %dx%d mm, stiles %d mm, cap at %d mm (dado ~0.3 of wall height is the classical rule of thumb).',
                    n, p[:panel_style], pw.round, ph.round, sw.round, hgt.round))
    ctx.track(g)
  end

  OPENING_TRIM_PARAMS = {
    origin: { type: :point, default: [0, 0, 0], desc: 'centre of the opening at FLOOR level on the wall face, mm' },
    width: { type: :number, default: 900, min: 300, desc: 'clear opening width, mm' },
    casing_width: { type: :number, default: 0, min: 0, desc: '0 = width/6 (70-220)' },
    projection: { type: :number, default: 24, min: 8, max: 80 },
    profile: { type: :enum, values: %w[classical ogee flat], default: 'classical' },
    rosettes: { type: :boolean, default: false, desc: 'square corner blocks with rosettes instead of mitres' },
    head: { type: :enum, values: %w[none cornice], default: 'none', desc: 'overdoor/overwindow frieze + cornice' },
    rotation: { type: :number, default: 0 },
    material: { type: :string, default: 'wood_painted_white' }
  }.freeze

  builder('door_casing',
          category: 'mouldings',
          description: 'Moulded door architrave/casing around an opening (wall face y=0, room toward -Y): mitred or ' \
                       'rosette corner blocks, plinth blocks, optional overdoor frieze and cornice.',
          params: OPENING_TRIM_PARAMS.merge(
            height: { type: :number, default: 2100, min: 1000, desc: 'clear opening height' },
            plinth_blocks: { type: :boolean, default: true }
          )) do |p, ctx|
    cw = p[:casing_width].positive? ? p[:casing_width] : (p[:width] / 6.0).clamp(70, 220)
    g = Geo.group(ctx.entities, name: format('Door casing %dx%d', p[:width].round, p[:height].round), tag: :decor) do |e|
      ClassicKit.opening_trim(ctx, e, p[:width], 0, p[:height], cw, p[:projection], p[:profile],
                              p[:plinth_blocks] ? 200 : 0, p[:rosettes], p[:head], p[:material])
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.note(format('Casing %d mm wide (~1/6 of the %d mm opening), projection %d mm%s.', cw.round, p[:width].round,
                    p[:projection].round, p[:plinth_blocks] ? ', 200 mm plinth blocks (taller than the baseboard)' : ''))
    ctx.track(g)
  end

  builder('window_architrave',
          category: 'mouldings',
          description: 'Moulded window architrave (interior casing or exterior stone surround) with stool/sill and ' \
                       'apron, mitred or rosette corners and optional cornice head. Wall face y=0, room toward -Y.',
          params: OPENING_TRIM_PARAMS.merge(
            width: { type: :number, default: 1200, min: 300 },
            height: { type: :number, default: 1500, min: 300, desc: 'clear opening height' },
            sill_height: { type: :number, default: 900, min: 0, desc: 'floor to bottom of opening' },
            stool: { type: :boolean, default: true },
            material: { type: :string, default: 'wood_painted_white' }
          )) do |p, ctx|
    cw = p[:casing_width].positive? ? p[:casing_width] : (p[:width] / 6.0).clamp(70, 220)
    zb = p[:sill_height]
    pj = p[:projection]
    g = Geo.group(ctx.entities, name: format('Window architrave %dx%d', p[:width].round, p[:height].round), tag: :decor) do |e|
      ClassicKit.opening_trim(ctx, e, p[:width], zb, zb + p[:height], cw, pj, p[:profile], 0, p[:rosettes], p[:head], p[:material])
      if p[:stool]
        hw = p[:width] / 2.0
        ClassicKit.box_part(e, -hw - cw - 40, -pj - 45, zb - 28, p[:width] + 2 * cw + 80, pj + 45, 28,
                            name: 'Stool / sill board', material: p[:material])
        ClassicKit.sub(e, 'Apron', p[:material]) do |a|
          ClassicKit.sweep_frame(a, ClassicKit.casing_profile(p[:profile], cw * 0.8, pj * 0.8),
                                 [[-hw - cw, 0, zb - 28], [hw + cw, 0, zb - 28]], [0, -1, 0], [0, 0, -1])
        end
      end
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.track(g)
  end

  builder('window_pediment',
          category: 'mouldings',
          description: 'Classical pediment over a window or door (triangular or segmental): frieze, horizontal cornice ' \
                       'with returns, raking/segmental cornice and tympanum. Origin = centre of the top of the casing.',
          params: {
            origin: { type: :point, default: [0, 0, 2400], desc: 'centre of the top of the surround on the wall face, mm' },
            width: { type: :number, default: 1500, min: 400, desc: 'overall width of the surround below' },
            type: { type: :enum, values: %w[triangular segmental], default: 'triangular' },
            pitch: { type: :number, default: 22.5, min: 10, max: 35, desc: 'deg for triangular' },
            rotation: { type: :number, default: 0 },
            material: { type: :string, default: 'stone_limestone' }
          }) do |p, ctx|
    w = p[:width]
    md = w / 12.0
    hf = md
    hc = md * 1.1
    pc = md * 1.0
    fp = md * 0.35
    hw = w / 2.0
    zt = hf + hc
    rise = 0
    g = Geo.group(ctx.entities, name: format('Window pediment %s W%d', p[:type], w.round), tag: :facade) do |e|
      ClassicKit.box_part(e, -hw, -fp, 0, w, fp, hf, name: 'Frieze', material: p[:material])
      ClassicKit.sub(e, 'Horizontal cornice', p[:material]) do |s|
        ClassicKit.u_sweep(s, hw, fp, hf, ClassicKit.small_cornice(hc, pc, 0))
      end
      rak = ClassicKit.small_cornice(hc * 0.75, pc * 0.8, fp)
      if p[:type] == 'triangular'
        rise = hw * Math.tan(p[:pitch] * Math::PI / 180)
        ClassicKit.sub(e, 'Tympanum', p[:material]) do |s|
          Geo.xz_extrude(s, [[-hw, zt], [hw, zt], [0, zt + rise * 0.92]], fp, -fp)
        end
        ClassicKit.sub(e, 'Raking cornice', p[:material]) do |s|
          Geo.sweep(s, rak, [[-hw, -fp, zt], [0, -fp, zt + rise], [hw, -fp, zt]])
          ClassicKit.soften(s, 30)
        end
      else
        rise = w / 6.0
        big = (w**2 / 4.0 + rise**2) / (2 * rise)
        zc = zt + rise - big
        al = Math.asin(hw / big)
        arc = (0..16).map do |i|
          th = Math::PI / 2 + al - 2 * al * i / 16.0
          [big * Math.cos(th), zc + big * Math.sin(th)]
        end
        ClassicKit.sub(e, 'Tympanum', p[:material]) { |s| Geo.xz_extrude(s, ClassicKit.dedupe(arc), fp, -fp) }
        ClassicKit.sub(e, 'Segmental cornice', p[:material]) do |s|
          Geo.sweep(s, rak, arc.map { |x, z| [x, -fp, z] })
          ClassicKit.soften(s, 30)
        end
      end
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.note(format('%s pediment: frieze %d, cornice %d mm, rise %d mm (module = width/12, rule of thumb).',
                    p[:type].capitalize, hf.round, hc.round, rise.round))
    ctx.track(g)
  end

  builder('ceiling_medallion',
          category: 'mouldings',
          description: 'Ceiling rose / medallion (revolved plaster rosette with a ring of acanthus leaves and a ' \
                       'central boss for a chandelier). Origin = centre on the ceiling surface.',
          params: {
            origin: { type: :point, default: [2500, 2000, 3000], desc: 'centre on the ceiling, mm' },
            diameter: { type: :number, default: 700, min: 200, desc: 'rule of thumb ~1/10-1/8 of the room width' },
            depth: { type: :number, default: 0, min: 0, desc: '0 = diameter/10' },
            leaves: { type: :integer, default: 12, min: 0, max: 32 },
            material: { type: :string, default: 'stucco_ornament' }
          }) do |p, ctx|
    r = p[:diameter] / 2.0
    dep = p[:depth].positive? ? p[:depth] : p[:diameter] / 10.0
    pts = [[0.10, -1.0], [0.18, -0.95], [0.22, -0.80], [0.30, -0.72], [0.36, -0.74], [0.42, -0.70], [0.46, -0.60],
           [0.60, -0.55], [0.75, -0.45], [0.82, -0.42], [0.86, -0.32], [0.90, -0.30], [0.96, -0.22], [1.0, -0.12],
           [1.0, 0.0]].map { |a, b| [a * r, b * dep] }
    prof = ClassicKit.dedupe(pts + [[0, 0], [0, -dep]])
    g = Geo.group(ctx.entities, name: format('Ceiling medallion D%d', p[:diameter].round), tag: :decor) do |e|
      ClassicKit.revolve_part(e, prof, name: 'Rosette body', material: p[:material], segments: 48)
      if p[:leaves].positive?
        lw = 2 * Math::PI * 0.55 * r / p[:leaves] * 1.05
        leaf = ClassicKit.acanthus_def(ctx.model, 0.42 * r, lw, p[:material])
        ClassicKit.sub(e, 'Acanthus ring') do |s|
          p[:leaves].times do |i|
            a = 360.0 * i / p[:leaves]
            rin = 0.34 * r
            t = ClassicKit.tr(rin * Math.cos(a * Math::PI / 180), rin * Math.sin(a * Math::PI / 180), -dep * 0.55) *
                ClassicKit.rz(a + 90) * ClassicKit.rx(90)
            s.add_instance(leaf, t)
          end
        end
      end
    end
    Geo.place(g, p[:origin], 0)
    ctx.note(format('Medallion D%d x %d mm with %d leaves; hang the chandelier from a fixing in the slab, not the plaster.',
                    p[:diameter].round, dep.round, p[:leaves]))
    ctx.track(g)
  end
end
