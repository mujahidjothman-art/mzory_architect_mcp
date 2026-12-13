# frozen_string_literal: true

module MzoryArchitect
  # Doors & windows. Local axes of every opening element:
  #   +X along the width (0 = left jamb seen from OUTSIDE), +Y into the
  #   building (y = 0 is the exterior face of the frame/lining), +Z up (0 = sill
  #   or threshold level). Exterior parts (sill nose, grille, shutter) sit at y < 0.
  module OpeningGeo
    FRAME_MATS = { 'aluminium_dark' => 'aluminium_dark', 'aluminium_silver' => 'aluminium_silver',
                   'wood' => 'walnut', 'upvc_white' => 'plastic_white' }.freeze

    module_function

    def box(ents, x, y, z, w, d, h, mat, name = nil)
      EnvelopeGeo.box(ents, x, y, z, w, d, h, material: mat, name: name)
    end

    def sub(ents, name, mat = nil)
      g = ents.add_group
      yield g.entities
      Geo.style(g, name: name, material: mat)
    end

    # Glass pane + interior glazing bead ring inside a rectangular hole.
    def glazed_pane(ents, x, z, w, h, y, gt, glass, bead_d, bead_mat)
      return if w < 5 || h < 5

      box(ents, x, y, z, w, gt, h, glass, 'Glass')
      bw = [18, w / 4.0, h / 4.0].min
      return unless bead_d > 2

      EnvelopeGeo.region_part(ents, x, x + w, z, z + h, [[x + bw, z + bw, w - 2 * bw, h - 2 * bw]], bead_d, y + gt,
                              name: 'Glazing bead', material: bead_mat)
    end

    # An opening sash: ring + glass + bead + (optional) handle on the latch side.
    def sash(ents, bx, bz, bw, bh, fd, sw, gt, glass, mat, handle_side, handle_mat, label)
      sd = fd - 8
      y0 = 4
      sub(ents, label) do |e|
        EnvelopeGeo.region_part(e, bx, bx + bw, bz, bz + bh, [[bx + sw, bz + sw, bw - 2 * sw, bh - 2 * sw]], sd, y0,
                                name: 'Sash frame', material: mat)
        gy = y0 + sd / 2.0 - gt / 2.0
        glazed_pane(e, bx + sw, bz + sw, bw - 2 * sw, bh - 2 * sw, gy, gt, glass, [y0 + sd - gy - gt, 16].min, mat)
        if handle_side
          hx = handle_side == :right ? bx + bw - sw / 2.0 : bx + sw / 2.0
          window_handle(e, hx, y0 + sd, bz + bh / 2.0, handle_mat)
        end
      end
    end

    # Espagnolette handle on the interior face (y = face), lever pointing down.
    def window_handle(ents, cx, face, cz, mat)
      sub(ents, 'Handle', mat) do |e|
        box(e, cx - 16, face, cz - 40, 32, 10, 80, nil, 'Handle rose')
        Geo.rod(e, [cx, face + 10, cz + 20], [cx, face + 32, cz + 20], 8)
        box(e, cx - 10, face + 24, cz - 95, 20, 16, 125, nil, 'Handle lever')
      end
    end

    def pull_handle(ents, cx, face, cz, len, mat, dir = 1)
      sub(ents, 'Pull handle', mat) do |e|
        y = dir.positive? ? face : face - 22
        box(e, cx - 10, y, cz - len / 2.0, 20, 22, len, nil, 'Pull')
      end
    end

    # Horizontal sliding panels in a rectangular bay (two or three tracks).
    def sliding_panels(ents, bx, bz, bw, bh, fd, n, gt, glass, mat, handle_mat, label)
      ov = 40.0
      pw = (bw + (n - 1) * ov) / n
      pd = [(fd - 24) / 2.0, 20].max
      rail = 8.0
      # bottom track rails (two)
      [12 + pd / 2.0, fd - 12 - pd / 2.0].each_with_index do |ty, i|
        box(ents, bx, ty - 3, bz, bw, 6, rail, mat, "Track rail #{i + 1}")
      end
      ph = bh - rail - 6
      (0...n).map do |i|
        px = bx + i * (pw - ov)
        track_y = i.even? ? 12 : fd - 12 - pd
        sub(ents, "#{label} sliding panel #{i + 1}") do |e|
          st = 70.0
          EnvelopeGeo.region_part(e, px, px + pw, bz + rail, bz + rail + ph,
                                  [[px + st, bz + rail + 80, pw - 2 * st, ph - 80 - 60]], pd, track_y,
                                  name: 'Panel frame', material: mat)
          gy = track_y + pd / 2.0 - gt / 2.0
          box(e, px + st, gy, bz + rail + 80, pw - 2 * st, gt, ph - 140, glass, 'Glass')
          hx = i.zero? ? px + st / 2.0 : (i == n - 1 ? px + pw - st / 2.0 : px + st / 2.0)
          pull_handle(e, hx, track_y + pd, bz + rail + ph / 2.0, 180, handle_mat)
        end
      end
    end

    # Exterior marble/stone sill with fall and drip groove + interior window board.
    def sills(ents, w, fd, p)
      return if p[:sill_material] == 'none'

      ts = p[:sill_thickness]
      ears = p[:sill_ears]
      yf = -(p[:reveal_ext] + p[:sill_projection])
      yb = fd / 2.0
      fall = [8, ts / 3.0].min
      prof = if yf + 30 < 0
               [[yb, 0], [0, 0], [yf, -fall], [yf, -ts], [yf + 15, -ts], [yf + 15, -ts + 6],
                [yf + 23, -ts + 6], [yf + 23, -ts], [yb, -ts]]
             else
               [[yb, 0], [yf, 0], [yf, -ts], [yb, -ts]]
             end
      sub(ents, "Sill exterior #{(w + 2 * ears).round}x#{(yb - yf).round}x#{ts.round}", p[:sill_material]) do |e|
        Geo.yz_extrude(e, prof, w + 2 * ears, -ears)
      end
      d_int = fd + p[:reveal_int] + (p[:reveal_int] > 5 ? 20 : 0) - yb
      return if d_int <= 1

      box(ents, -ears, yb, -ts, w + 2 * ears, d_int, ts, p[:interior_sill_material] || p[:sill_material],
          'Sill interior (window board)')
    end

    # Wrought-iron security grille (حماية) in the reveal.
    def grille(ents, w, h, y, mat)
      sub(ents, 'Security grille', mat) do |e|
        f = 40.0
        d = 10.0
        box(e, 0, y, 0, w, d, f, nil, 'Grille frame bottom')
        box(e, 0, y, h - f, w, d, f, nil, 'Grille frame top')
        box(e, 0, y, f, f, d, h - 2 * f, nil, 'Grille frame L')
        box(e, w - f, y, f, f, d, h - 2 * f, nil, 'Grille frame R')
        inner = w - 2 * f
        n = (inner / 120.0).ceil - 1
        n = 1 if n < 1
        step = inner / (n + 1)
        n.times do |i|
          bx = f + step * (i + 1) - 8
          box(e, bx, y - 3, f, 16, 16, h - 2 * f, nil, 'Bar')
        end
        [1, 2].each { |k| box(e, f, y + 3, h * k / 3.0 - 20, inner, 6, 40, nil, 'Flat bar') }
      end
    end

    # Aluminium roller shutter (كيپنك): head box, side guides and slat curtain.
    def roller_shutter(ents, w, h, reveal, closed, mat)
      box_d = [reveal - 5, 180].min
      return nil if box_d < 50

      box_h = 180.0
      sub(ents, 'Roller shutter', mat) do |e|
        box(e, 0, -box_d, h - box_h, w, box_d, box_h, nil, 'Shutter box')
        box(e, 0, -50, 0, 25, 45, h - box_h, nil, 'Guide L')
        box(e, w - 25, -50, 0, 25, 45, h - box_h, nil, 'Guide R')
        run = (h - box_h) * closed
        n = (run / 39.0).floor
        next if n < 1

        sw = w - 50
        defn = EnvelopeGeo.definition(Sketchup.active_model, "Shutter slat #{sw.round}") { |de| Geo.raw_box(de, 0, 0, 0, sw, 9, 37) }
        n.times { |i| EnvelopeGeo.instance(e, defn, 25, -38, h - box_h - (i + 1) * 39) }
        box(e, 25, -42, h - box_h - n * 39 - 30, sw, 16, 30, nil, 'Bottom bar')
      end
    end

    # --------------------------------------------------------------
    # doors
    # --------------------------------------------------------------

    # Leaf body by style, drawn at absolute local coords.
    def leaf_body(ents, x0, y0, z0, lw, lt, lh, style, mat, glass, grooves)
      case style
      when 'panel4', 'panel6'
        st = [120, lw * 0.16].min
        mu = 100.0
        top = 120.0
        bot = 220.0
        lock = 200.0
        lock_z = [[1000 - z0 - lock / 2.0, bot + 300].max, lh - top - 500].min
        rows = if style == 'panel4'
                 [[bot, lock_z], [lock_z + lock, lh - top]]
               else
                 fr = [lh - top - 380, lock_z + lock + 600].max
                 [[bot, lock_z], [lock_z + lock, fr], [fr + 100, lh - top]]
               end
        cw = (lw - 2 * st - mu) / 2.0
        holes = rows.flat_map do |za, zb|
          [[x0 + st, z0 + za, cw, zb - za], [x0 + st + cw + mu, z0 + za, cw, zb - za]]
        end
        EnvelopeGeo.region_part(ents, x0, x0 + lw, z0, z0 + lh, holes, lt, y0, name: 'Stiles and rails', material: mat)
        holes.each_with_index do |(hx, hz, hw, hh), i|
          sub(ents, "Raised panel #{i + 1}", mat) do |e|
            box(e, hx, y0 + lt / 2.0 - 6, hz, hw, 12, hh, nil, 'Panel board')
            ins = [45, hw / 4.0, hh / 4.0].min
            box(e, hx + ins, y0 + lt / 2.0 - 13, hz + ins, hw - 2 * ins, 26, hh - 2 * ins, nil, 'Raised field')
          end
        end
      when 'glazed'
        st = [120, lw * 0.16].min
        hole = [x0 + st, z0 + 250, lw - 2 * st, lh - 250 - 120]
        EnvelopeGeo.region_part(ents, x0, x0 + lw, z0, z0 + lh, [hole], lt, y0, name: 'Stiles and rails', material: mat)
        box(ents, hole[0], y0 + lt / 2.0 - 5, hole[1], hole[2], 10, hole[3], glass, 'Glass (toughened)')
        [y0, y0 + lt / 2.0 + 5].each_with_index do |by, i|
          EnvelopeGeo.region_part(ents, hole[0], hole[0] + hole[2], hole[1], hole[1] + hole[3],
                                  [[hole[0] + 15, hole[1] + 15, hole[2] - 30, hole[3] - 30]], lt / 2.0 - 5, by,
                                  name: "Glazing bead #{i + 1}", material: mat)
        end
      else # flush (with optional horizontal grooves)
        if grooves.to_i <= 0
          box(ents, x0, y0, z0, lw, lt, lh, mat, 'Flush leaf')
        else
          sk = 3.0
          gap = 6.0
          box(ents, x0, y0 + sk, z0, lw, lt - 2 * sk, lh, mat, 'Leaf core')
          n = grooves.to_i + 1
          ph = (lh - gap * (n - 1)) / n
          n.times do |i|
            z = z0 + i * (ph + gap)
            box(ents, x0, y0, z, lw, sk, ph, mat, "Skin ext #{i + 1}")
            box(ents, x0, y0 + lt - sk, z, lw, sk, ph, mat, "Skin int #{i + 1}")
          end
        end
      end
    end

    # Lever handle pair + key escutcheons. hinge_dir: -1 hinge on the left (lever points left).
    def lever_pair(ents, x, y_front, y_back, z, hinge_dir, mat)
      sub(ents, 'Lever handles', mat) do |e|
        [[y_front, -1], [y_back, 1]].each do |face, dir|
          Geo.rod(e, [x, face, z], [x, face + dir * 10, z], 26, segments: 16)
          Geo.rod(e, [x, face + dir * 10, z], [x, face + dir * 52, z], 9)
          ly = dir.positive? ? face + 44 : face - 60
          lx = hinge_dir.negative? ? x - 125 : x - 8
          box(e, lx, ly, z - 9, 133, 16, 18, nil, 'Lever')
          Geo.rod(e, [x, face, z - 72], [x, face + dir * 8, z - 72], 17, segments: 16)
        end
      end
    end

    def hinges(ents, hx, hy, z0, lh, mat)
      sub(ents, 'Hinges', mat) do |e|
        [z0 + 250, z0 + lh / 2.0 - 50, z0 + lh - 300].each { |z| Geo.cylinder(e, hx, hy, z, 7, 100, segments: 12) }
      end
    end

    # One leaf in its own group, rotated open about its hinge.
    def door_leaf(ents, x0, y0, z0, lw, lt, lh, p, hinge, label, astragal: false)
      g = ents.add_group
      e = g.entities
      leaf_body(e, x0, y0, z0, lw, lt, lh, p[:leaf_style], p[:leaf_material], p[:glass], p[:grooves])
      hinge_left = hinge == 'left'
      hx = hinge_left ? x0 : x0 + lw
      swing_in = p[:opens] == 'in'
      hy = swing_in ? y0 + lt : y0
      hinges(e, hx, hy, z0, lh, p[:hardware_material])
      handle_x = hinge_left ? x0 + lw - 65 : x0 + 65
      lever_pair(e, handle_x, y0, y0 + lt, 1000.0, hinge_left ? -1 : 1, p[:hardware_material])
      if astragal
        ax = hinge_left ? x0 + lw - 15 : x0 - 15
        ay = swing_in ? y0 - 12 : y0 + lt
        box(e, ax, ay, z0, 30, 12, lh, p[:leaf_material], 'Astragal')
      end
      Geo.style(g, name: "#{label} leaf #{lw.round}x#{lh.round}x#{lt.round}")
      ang = p[:open_angle].to_f
      unless ang.zero?
        sign = (hinge_left ? 1 : -1) * (swing_in ? 1 : -1)
        g.transform!(Geom::Transformation.rotation(Geo.pt(hx, hy, 0), Geo::Z_AXIS, Units.deg(sign * ang)))
      end
      g
    end

    ARCHITRAVE = [[0, 0], [10, 0], [10, -4], [16, -8], [20, -16], [20, -58], [17, -65], [12, -70], [0, -70]].freeze

    # Moulded architrave swept around the opening (mitred corners by Follow Me).
    def architrave(ents, w, h, xi, y, outward, aw, mat, label)
      scale = aw / 70.0
      prof = ARCHITRAVE.map { |u, v| [u * outward, v * scale] }
      zt = h
      path = [[xi, y, 0], [xi, y, zt], [w - xi, y, zt], [w - xi, y, 0]]
      g = Geo.group(ents, name: label, material: mat) { |e| Geo.sweep(e, prof, path) }
      g
    end
  end

  WINDOW_TYPES = %w[fixed casement sliding tilt_turn].freeze

  builder('window',
          category: 'envelope',
          description: 'Realistic window to manufacturer-like profiles: aluminium/wood/uPVC frame (50 mm sightline, ' \
                       '60-90 mm deep), mullions, opening sashes or sliding panels, double glazing set back in the ' \
                       'frame with glazing beads, handles, optional top-light or semicircular arched head, marble sill ' \
                       'with fall + drip groove + 40 mm projection, interior window board, grille or roller shutter.',
          params: {
            origin: { type: :point, default: [0, 0, 900], desc: 'outer bottom-left corner of the frame (exterior face), mm' },
            rotation: { type: :number, default: 0, desc: 'deg about Z; exterior faces local -Y' },
            name: { type: :string, default: 'W1' },
            type: { type: :enum, values: WINDOW_TYPES, default: 'casement' },
            width: { type: :number, default: 1200, min: 200, desc: 'frame outer width = finished opening, mm' },
            height: { type: :number, default: 1500, min: 200, desc: 'frame outer height, mm' },
            sashes: { type: :integer, default: 2, min: 1, max: 3, desc: 'casement/tilt-turn sashes (3: middle fixed)' },
            panels: { type: :integer, default: 2, min: 2, max: 4, desc: 'sliding panels' },
            columns: { type: :integer, default: 1, min: 1, max: 8, desc: 'fixed window: vertical divisions' },
            rows: { type: :integer, default: 1, min: 1, max: 6, desc: 'fixed window: horizontal divisions' },
            transom_height: { type: :number, default: 0, min: 0, desc: 'fixed top-light height above a transom, mm (0 = none)' },
            arched: { type: :boolean, default: false, desc: 'semicircular arched head (radius = width/2)' },
            hinge: { type: :enum, values: %w[left right], default: 'left', desc: 'single-sash hinge side seen from outside' },
            frame_material: { type: :enum, values: OpeningGeo::FRAME_MATS.keys, default: 'aluminium_dark' },
            glass: { type: :string, default: 'glass_clear' },
            glazing: { type: :enum, values: %w[double single triple], default: 'double' },
            frame_depth: { type: :number, default: 0, min: 0, desc: '0 = typical for the type (60-90 mm)' },
            frame_width: { type: :number, default: 0, min: 0, desc: 'frame sightline, 0 = 50 aluminium / 70 wood' },
            handle_material: { type: :string, default: 'aluminium_silver' },
            sill_material: { type: :string, default: 'marble_beige', desc: "'none' for no sills" },
            interior_sill_material: { type: :string, default: nil },
            sill_thickness: { type: :number, default: 30, min: 15 },
            sill_projection: { type: :number, default: 40, min: 0, desc: 'beyond the wall face, mm (30-50 typical)' },
            sill_ears: { type: :number, default: 50, min: 0, desc: 'sill extension past each jamb, mm' },
            reveal_ext: { type: :number, default: 100, min: 0, desc: 'frame exterior face to wall exterior face, mm' },
            reveal_int: { type: :number, default: 100, min: 0, desc: 'frame interior face to wall interior face, mm' },
            grille: { type: :boolean, default: false, desc: 'wrought-iron security grille' },
            grille_material: { type: :string, default: 'wrought_iron' },
            shutter: { type: :enum, values: %w[none roller], default: 'none' },
            shutter_closed: { type: :number, default: 0.3, min: 0, max: 1, desc: 'fraction lowered' }
          }) do |p, ctx|
    w = p[:width]
    h = p[:height]
    wood = p[:frame_material] == 'wood'
    mat = OpeningGeo::FRAME_MATS[p[:frame_material]]
    fd = p[:frame_depth].positive? ? p[:frame_depth] : (wood ? 68.0 : EnvelopeGeo::FRAME_DEPTH[p[:type]].to_f)
    fw = p[:frame_width].positive? ? p[:frame_width] : (wood ? 70.0 : 50.0)
    sw = wood ? 70.0 : 62.0
    mw = wood ? 80.0 : 60.0
    gt = { 'double' => 24.0, 'single' => 6.0, 'triple' => 40.0 }[p[:glazing]]
    gt = [gt, fd - 20].min
    raise ArgumentError, "window #{w}x#{h} is too small for its frame" if w < 2 * fw + 100 || h < 2 * fw + 100

    label = "Window #{p[:name]} #{w.round}x#{h.round}"
    gy = fd / 2.0 - gt / 2.0
    g = Geo.group(ctx.entities, name: label, tag: :openings) do |e|
      iw = w - 2 * fw
      # lower (main) bay and fixed top-lights
      tops = []
      tb = mw
      if p[:arched]
        zs = h - w / 2.0
        raise ArgumentError, 'arched window needs height >= width/2 + 300' if zs < 300

        lower = [fw, fw, iw, zs - tb - fw]
        tops << [:arch, w / 2.0, zs, w / 2.0 - fw]
      elsif p[:transom_height].positive?
        th = p[:transom_height]
        raise ArgumentError, 'transom_height leaves no room for the main bay' if h - 2 * fw - th - tb < 200

        lower = [fw, fw, iw, h - 2 * fw - th - tb]
        tops << [:rect, fw, h - fw - th, iw, th]
      else
        lower = [fw, fw, iw, h - 2 * fw]
      end
      lx, lz, lw, lh = lower
      bays = []
      case p[:type]
      when 'fixed'
        cw = (lw - (p[:columns] - 1) * mw) / p[:columns]
        rh = (lh - (p[:rows] - 1) * mw) / p[:rows]
        p[:columns].times do |c|
          p[:rows].times { |r| bays << [lx + c * (cw + mw), lz + r * (rh + mw), cw, rh, :fixed] }
        end
      when 'sliding'
        bays << [lx, lz, lw, lh, :sliding]
      else
        n = p[:sashes]
        cw = (lw - (n - 1) * mw) / n
        n.times do |c|
          kind = n == 3 && c == 1 ? :fixed : :sash
          side = if n == 1 then (p[:hinge] == 'left' ? :left : :right)
                 elsif c.zero? then :left
                 else :right
                 end
          bays << [lx + c * (cw + mw), lz, cw, lh, kind, side]
        end
      end
      holes = bays.map { |b| b[0, 4] } + tops.select { |t| t[0] == :rect }.map { |t| t[1, 4] }
      fz1 = p[:arched] ? h - w / 2.0 : h
      fr = EnvelopeGeo.region_part(e, 0, w, 0, fz1, holes, fd, 0, name: "Frame #{w.round}x#{h.round}x#{fd.round}",
                                                               material: mat)
      if p[:arched]
        t = tops.first
        EnvelopeGeo.xz_poly_part(fr.entities, EnvelopeGeo.arch_ring_poly(t[1], t[2], t[3], w / 2.0), fd, 0,
                                 name: 'Arched head frame', material: mat)
      end
      bead_d = [fd - gy - gt, 16].min
      bays.each_with_index do |(bx, bz, bw, bh, kind, side), i|
        case kind
        when :fixed
          OpeningGeo.sub(e, "Fixed light #{i + 1}") do |s|
            OpeningGeo.glazed_pane(s, bx, bz, bw, bh, gy, gt, p[:glass], bead_d, mat)
          end
        when :sash
          handle = side == :left ? :right : :left
          OpeningGeo.sash(e, bx, bz, bw, bh, fd, sw, gt, p[:glass], mat, handle, p[:handle_material], "Sash #{i + 1}")
        when :sliding
          OpeningGeo.sliding_panels(e, bx, bz, bw, bh, fd, p[:panels], [gt, 20].min, p[:glass], mat,
                                    p[:handle_material], label)
        end
      end
      tops.each do |t|
        if t[0] == :rect
          OpeningGeo.sub(e, 'Top-light') { |s| OpeningGeo.glazed_pane(s, t[1], t[2], t[3], t[4], gy, gt, p[:glass], bead_d, mat) }
        else
          poly = Geo.arc(t[1], t[2], t[3], 0, 180, 16)
          EnvelopeGeo.xz_poly_part(e, poly, gt, gy, name: 'Fanlight glass', material: p[:glass])
        end
      end
      OpeningGeo.sills(e, w, fd, p)
      if p[:shutter] == 'roller'
        sh = OpeningGeo.roller_shutter(e, w, h, p[:reveal_ext], p[:shutter_closed], 'aluminium_silver')
        ctx.warn("#{label}: reveal_ext #{p[:reveal_ext].round} mm is too shallow for a roller shutter box") unless sh
      end
      if p[:grille]
        if p[:reveal_ext] >= 45 && p[:shutter] == 'none'
          OpeningGeo.grille(e, w, p[:arched] ? h - w / 2.0 : h, -32, p[:grille_material])
        else
          OpeningGeo.grille(e, w, p[:arched] ? h - w / 2.0 : h, fd + 50, p[:grille_material])
        end
      end
    end
    Geo.place(g, p[:origin], p[:rotation])
    glass_m2 = (w - 2 * fw) * (h - 2 * fw) / 1e6
    ctx.note("#{label}: #{p[:type]} #{p[:frame_material]} frame #{fw.round}x#{fd.round} mm, #{p[:glazing]} glazing " \
             "#{gt.round} mm set back #{gy.round} mm from the frame face; glass area ~#{(glass_m2 * 0.85).round(2)} m2.")
    if p[:origin][2] < 850 && p[:origin][2] > 1
      ctx.warn("#{label}: sill #{p[:origin][2].round} mm above floor - below ~850 mm add a guard rail or safety " \
               'glass (typical practice; see IRC 2021 R312.2 window fall protection for openings < 610 mm above ' \
               'the floor and R308.4.3 for panes whose bottom edge is < 457 mm above the floor).')
    end
    ctx.track(g)
  end

  DOOR_TYPES = %w[flush panel4 panel6 glazed double sliding_glass pivot].freeze

  builder('door',
          category: 'envelope',
          description: 'Realistic door set: lined timber doors (flush with grooves, 4/6 raised-panel classic, glazed, ' \
                       'double with astragal) with full-depth jamb lining, stops, moulded architraves both faces, 3 ' \
                       'hinges, lever handles at 1000 mm with escutcheons and a marble threshold; or framed aluminium ' \
                       'sliding glass doors and pivot entrance doors with long pull handles. Leaves can be shown open.',
          params: {
            origin: { type: :point, default: [0, 0, 0], desc: 'outer bottom-left of the frame/lining at the exterior face, mm' },
            rotation: { type: :number, default: 0 },
            name: { type: :string, default: 'D1' },
            type: { type: :enum, values: DOOR_TYPES, default: 'panel6' },
            leaf_style: { type: :enum, values: %w[flush panel4 panel6 glazed], default: nil,
                          desc: 'for double doors (default panel6); otherwise follows type' },
            width: { type: :number, default: 900, min: 500, desc: 'frame/lining outer width = finished opening, mm' },
            height: { type: :number, default: 2100, min: 1800, desc: 'to underside of head lining, mm' },
            wall_thickness: { type: :number, default: 250, min: 60, desc: 'finished wall thickness = lining depth, mm' },
            frame_depth: { type: :number, default: 0, min: 0, desc: 'framed doors only, 0 = auto' },
            swing: { type: :enum, values: %w[left right], default: 'left', desc: 'hinge side seen from outside (-Y)' },
            opens: { type: :enum, values: %w[in out], default: 'in', desc: 'in = toward +Y (interior)' },
            open_angle: { type: :number, default: 0, min: 0, max: 120, desc: 'show the leaf open, degrees' },
            leaf_thickness: { type: :number, default: 0, min: 0, desc: '0 = 40 (interior) / 55 (double) / 70 (pivot)' },
            leaf_material: { type: :string, default: nil, desc: 'walnut, oak, oak_light, mdf_lacquer_white, wood_painted_white ...' },
            frame_material: { type: :string, default: nil },
            glass: { type: :string, default: 'glass_frosted' },
            hardware_material: { type: :string, default: 'brass_brushed' },
            grooves: { type: :integer, default: 3, min: 0, max: 12, desc: 'flush leaf: horizontal grooves' },
            panels: { type: :integer, default: 2, min: 2, max: 4, desc: 'sliding glass door panels' },
            architrave: { type: :boolean, default: true },
            architrave_width: { type: :number, default: 70, min: 30 },
            threshold: { type: :boolean, default: true },
            threshold_material: { type: :string, default: 'marble_beige' }
          }) do |p, ctx|
    w = p[:width]
    h = p[:height]
    type = p[:type]
    label = "Door #{p[:name]} #{w.round}x#{h.round}"
    framed = EnvelopeGeo::DOOR_FRAMED.include?(type)
    p[:leaf_style] ||= type == 'double' ? 'panel6' : (%w[flush panel4 panel6 glazed].include?(type) ? type : 'flush')
    p[:leaf_material] ||= case p[:leaf_style]
                          when 'flush' then 'oak_light'
                          when 'glazed' then 'wood_painted_white'
                          else 'walnut'
                          end
    p[:leaf_material] = 'walnut' if type == 'pivot' && p[:leaf_material] == 'oak_light' && !p[:frame_material]
    out = {}
    g = Geo.group(ctx.entities, name: label, tag: :openings) do |e|
      if framed
        fd = p[:frame_depth].positive? ? p[:frame_depth] : EnvelopeGeo::DOOR_FRAME_DEPTH[type].to_f
        fmat = p[:frame_material] || 'aluminium_dark'
        if type == 'sliding_glass'
          fw = 50.0
          sill_h = 30.0
          EnvelopeGeo.region_part(e, 0, w, 0, h, [[fw, sill_h, w - 2 * fw, h - fw - sill_h]], fd, 0,
                                  name: "Frame #{w.round}x#{h.round}x#{fd.round}", material: fmat)
          OpeningGeo.sliding_panels(e, fw, sill_h, w - 2 * fw, h - fw - sill_h, fd, p[:panels], 24, 'glass_clear', fmat,
                                    p[:hardware_material] == 'brass_brushed' ? 'stainless' : p[:hardware_material], label)
          out[:clear_width] = ((w - 2 * fw) / p[:panels]).round
        else # pivot
          fw = 50.0
          EnvelopeGeo.region_part(e, 0, w, 0, h, [[fw, 0, w - 2 * fw, h - fw]], fd, 0,
                                  name: "Frame #{w.round}x#{h.round}x#{fd.round}", material: fmat)
          lt = p[:leaf_thickness].positive? ? p[:leaf_thickness] : 70.0
          lw = w - 2 * fw - 8
          lh = h - fw - 4 - 10
          y0 = fd / 2.0 - lt / 2.0
          x0 = fw + 4
          lg = e.add_group
          OpeningGeo.leaf_body(lg.entities, x0, y0, 10, lw, lt, lh, 'flush', p[:leaf_material], nil, p[:grooves])
          px = p[:swing] == 'left' ? x0 + lw / 5.0 : x0 + lw * 0.8
          hx = p[:swing] == 'left' ? x0 + lw - 110 : x0 + 110
          OpeningGeo.sub(lg.entities, 'Long pull handles', p[:hardware_material] == 'brass_brushed' ? 'stainless' : p[:hardware_material]) do |s|
            [[y0, -1], [y0 + lt, 1]].each do |face, dir|
              off = face + dir * 70
              Geo.rod(s, [hx, off, 450], [hx, off, 1750], 16)
              [600, 1600].each { |z| Geo.rod(s, [hx, face, z], [hx, off, z], 10) }
            end
          end
          OpeningGeo.sub(lg.entities, 'Pivot hardware', 'stainless') do |s|
            Geo.cylinder(s, px, fd / 2.0, 0, 20, 10, segments: 16)
            Geo.cylinder(s, px, fd / 2.0, h - fw - 4, 20, 4, segments: 16)
          end
          Geo.style(lg, name: "Pivot leaf #{lw.round}x#{lh.round}x#{lt.round}")
          unless p[:open_angle].zero?
            sign = p[:opens] == 'in' ? 1 : -1
            sign = -sign if p[:swing] == 'right'
            lg.transform!(Geom::Transformation.rotation(Geo.pt(px, fd / 2.0, 0), Geo::Z_AXIS, Units.deg(sign * p[:open_angle])))
          end
          out[:clear_width] = (lw * 0.8 - lt).round
        end
        OpeningGeo.box(e, 0, 0, -20, w, fd, 20, p[:threshold_material], 'Threshold') if p[:threshold]
      else
        d = p[:wall_thickness]
        jt = 30.0
        lt = p[:leaf_thickness].positive? ? p[:leaf_thickness] : (type == 'double' ? 55.0 : 40.0)
        raise ArgumentError, "#{label}: wall_thickness #{d} must exceed leaf thickness + stop" if d < lt + 20

        fmat = p[:frame_material] || p[:leaf_material]
        OpeningGeo.sub(e, "Frame lining #{w.round}x#{h.round}x#{d.round}", fmat) do |s|
          OpeningGeo.box(s, 0, 0, 0, jt, d, h - jt, nil, 'Jamb L')
          OpeningGeo.box(s, w - jt, 0, 0, jt, d, h - jt, nil, 'Jamb R')
          OpeningGeo.box(s, 0, 0, h - jt, w, d, jt, nil, 'Head')
        end
        swing_in = p[:opens] == 'in'
        ly0 = swing_in ? d - lt : 0
        sy = swing_in ? ly0 - 30 : lt
        OpeningGeo.sub(e, 'Door stops', fmat) do |s|
          OpeningGeo.box(s, jt, sy, 0, 12, 30, h - jt - 12, nil, 'Stop L')
          OpeningGeo.box(s, w - jt - 12, sy, 0, 12, 30, h - jt - 12, nil, 'Stop R')
          OpeningGeo.box(s, jt, sy, h - jt - 12, w - 2 * jt, 30, 12, nil, 'Stop head')
        end
        gap = 3.0
        lh = h - jt - gap - 8
        if type == 'double'
          lw = (w - 2 * jt - 3 * gap) / 2.0
          OpeningGeo.door_leaf(e, jt + gap, ly0, 8, lw, lt, lh, p, 'left', "#{label} L")
          OpeningGeo.door_leaf(e, jt + 2 * gap + lw, ly0, 8, lw, lt, lh, p, 'right', "#{label} R", astragal: true)
          out[:clear_width] = (2 * lw - 2 * lt).round
        else
          lw = w - 2 * jt - 2 * gap
          OpeningGeo.door_leaf(e, jt + gap, ly0, 8, lw, lt, lh, p, p[:swing], label)
          out[:clear_width] = (lw - lt - 12 - 5).round
        end
        if p[:architrave]
          xi = jt - 6
          OpeningGeo.architrave(e, w, h - jt + 6, xi, 0, -1, p[:architrave_width], fmat, 'Architrave exterior side')
          OpeningGeo.architrave(e, w, h - jt + 6, xi, d, 1, p[:architrave_width], fmat, 'Architrave interior side')
        end
        OpeningGeo.box(e, 0, 0, -20, w, d, 20, p[:threshold_material], 'Threshold') if p[:threshold]
      end
    end
    Geo.place(g, p[:origin], p[:rotation])
    cw = out[:clear_width]
    ctx.note("#{label}: #{type} (#{p[:leaf_style]} leaf, #{p[:leaf_material]}), clear width ~#{cw} mm.")
    if cw && cw < 815 && !%w[sliding_glass].include?(type)
      ctx.warn("#{label}: clear width ~#{cw} mm < 815 mm accessible minimum (ADA 2010 §404.2.3) - fine for a " \
               'bathroom/store, not for an accessible route.')
    end
    ctx.track(g)
  end

  builder('garage_door',
          category: 'envelope',
          description: 'Sectional overhead garage door: 4-5 insulated 40 mm sections with ribs or flush/wood-look ' \
                       'faces, optional window row, side and ceiling tracks, spring shaft. Mounted behind the opening ' \
                       'on the inner wall face (origin = inner face, opening bottom-left).',
          params: {
            origin: { type: :point, default: [0, 0, 0], desc: 'opening bottom-left on the INNER wall face, mm' },
            rotation: { type: :number, default: 0 },
            name: { type: :string, default: 'G1' },
            width: { type: :number, default: 2700, min: 1800, desc: 'clear opening width, mm (single 2400-3000, double 4800-5400)' },
            height: { type: :number, default: 2250, min: 1800, desc: 'clear opening height, mm' },
            sections: { type: :integer, default: 0, min: 0, max: 8, desc: '0 = auto (~500-610 mm each)' },
            style: { type: :enum, values: %w[ribbed flush wood], default: 'ribbed' },
            material: { type: :string, default: 'steel_white', desc: 'panel colour/material (wood style uses oak)' },
            windows: { type: :boolean, default: false, desc: 'glazed top section' },
            tracks: { type: :boolean, default: true }
          }) do |p, ctx|
    w = p[:width]
    h = p[:height]
    n = p[:sections].positive? ? p[:sections] : [[(h / 560.0).round, 4].max, 6].min
    mat = p[:style] == 'wood' ? 'oak' : p[:material]
    cw = w + 120
    ch = h + 60
    sh = ch / n
    label = "Garage door #{p[:name]} #{w.round}x#{h.round}"
    g = Geo.group(ctx.entities, name: label, tag: :openings) do |e|
      OpeningGeo.sub(e, 'Door curtain') do |c|
        n.times do |i|
          z = i * sh
          OpeningGeo.sub(c, "Section #{i + 1}", mat) do |s|
            if p[:windows] && i == n - 1
              wn = [(cw / 700.0).floor, 2].max
              ww = 450.0
              gapx = (cw - wn * ww) / (wn + 1)
              holes = (0...wn).map { |k| [-60 + gapx + k * (ww + gapx), z + 120, ww, sh - 240] }
              EnvelopeGeo.xz_region(s, -60, cw - 60, z + 2, z + sh - 2, holes, 40, 10)
              holes.each { |hx, hz, hw, hh| OpeningGeo.box(c, hx, 26, hz, hw, 8, hh, 'glass_tinted', 'Section window') }
            else
              Geo.raw_box(s, -60, 10, z + 2, cw, 40, sh - 4)
            end
          end
          next unless p[:style] == 'ribbed'

          [sh / 3.0, 2 * sh / 3.0].each { |rz| OpeningGeo.box(c, -60, 4, z + rz - 10, cw, 6, 20, mat, 'Rib') }
        end
        OpeningGeo.box(c, w / 2.0 - 100, -30, 150, 200, 40, 30, 'aluminium_dark', 'Lift handle')
      end
      if p[:tracks]
        OpeningGeo.sub(e, 'Tracks and shaft', 'steel_structural') do |s|
          [-60 - 50, cw - 60 + 10].each do |tx|
            OpeningGeo.box(s, tx, 10, 0, 40, 60, h + 300, nil, 'Vertical track')
            OpeningGeo.box(s, tx, 10, h + 300, 40, h + 600, 40, nil, 'Horizontal track')
          end
          Geo.rod(s, [-110, 120, h + 420], [cw - 10, 120, h + 420], 25)
        end
      end
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.note("#{label}: #{n} sections x #{sh.round} mm, curtain #{cw.round} x #{ch.round} mm overlapping 60 mm " \
             "behind the jambs and head; needs ~#{(h + 450).round} mm headroom and ~#{(h + 600).round} mm depth for the tracks.")
    ctx.track(g)
  end

  builder('curtain_wall',
          category: 'envelope',
          description: 'Stick-system aluminium curtain wall: mullions 65x150 at a module, transoms at given heights, ' \
                       'pressure caps outside, double-glazed vision panes and optional opaque spandrel panels at the ' \
                       'slab zones.',
          params: {
            origin: { type: :point, default: [0, 0, 0], desc: 'bottom-left of the exterior face, mm' },
            rotation: { type: :number, default: 0 },
            length: { type: :number, default: 6000, min: 500 },
            height: { type: :number, default: 6600, min: 500 },
            module: { type: :number, default: 1500, min: 400, desc: 'mullion spacing target, mm (1200-1500 typical)' },
            transoms: { type: :array, default: [3200, 3500], desc: 'transom heights from the bottom, mm' },
            spandrel_rows: { type: :array, default: [1], desc: 'row indices (0 = bottom) drawn as opaque spandrel panels' },
            mullion_width: { type: :number, default: 65, min: 40 },
            mullion_depth: { type: :number, default: 150, min: 50 },
            frame_material: { type: :string, default: 'aluminium_dark' },
            glass: { type: :string, default: 'glass_tinted' },
            spandrel_material: { type: :string, default: 'aluminium_dark' },
            name: { type: :string, default: 'CW1' }
          }) do |p, ctx|
    l = p[:length]
    h = p[:height]
    mw = p[:mullion_width]
    md = p[:mullion_depth]
    cap = 20.0
    gt = 28.0
    cols = [(l / p[:module]).round, 1].max
    xs = (0..cols).map { |i| mw / 2.0 + i * (l - mw) / cols }
    zs = ([mw / 2.0] + p[:transoms].map(&:to_f).select { |z| z > mw && z < h - mw }.sort + [h - mw / 2.0]).uniq
    label = "Curtain wall #{p[:name]} #{l.round}x#{h.round}"
    panes = 0
    g = Geo.group(ctx.entities, name: label, tag: :facade) do |e|
      OpeningGeo.sub(e, 'Mullions', p[:frame_material]) do |s|
        xs.each_with_index do |x, i|
          OpeningGeo.box(s, x - mw / 2.0, cap + gt, 0, mw, md, h, nil, "Mullion #{i + 1}")
          OpeningGeo.box(s, x - mw / 2.0, 0, 0, mw, cap, h, nil, "Mullion cap #{i + 1}")
        end
      end
      OpeningGeo.sub(e, 'Transoms', p[:frame_material]) do |s|
        xs.each_cons(2) do |a, b|
          zs.each do |z|
            OpeningGeo.box(s, a + mw / 2.0, cap + gt, z - mw / 2.0, b - a - mw, md * 0.8, mw, nil, 'Transom')
            OpeningGeo.box(s, a + mw / 2.0, 0, z - mw / 2.0, b - a - mw, cap, mw, nil, 'Transom cap')
          end
        end
      end
      rows = p[:spandrel_rows].map(&:to_i)
      OpeningGeo.sub(e, 'Glazing') do |s|
        xs.each_cons(2) do |a, b|
          zs.each_cons(2).with_index do |(z0, z1), r|
            spandrel = rows.include?(r)
            OpeningGeo.box(s, a + mw / 2.0 - 15, cap, z0 + mw / 2.0 - 15, b - a - mw + 30, gt, z1 - z0 - mw + 30,
                           spandrel ? p[:spandrel_material] : p[:glass], spandrel ? 'Spandrel panel' : 'Vision glass')
            panes += 1
          end
        end
      end
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.note("#{label}: #{cols} bays of #{((l - mw) / cols).round} mm, #{zs.size - 1} rows, #{panes} panes; " \
             "mullions #{mw.round}x#{md.round} mm (structural size by the facade engineer for wind load).")
    ctx.track(g)
  end
end
