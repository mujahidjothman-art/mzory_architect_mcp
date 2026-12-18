# frozen_string_literal: true

module MzoryArchitect
  # Envelope geometry kit shared by 20_walls, 21_openings and 22_facade.
  #
  # Wall local axes: +X along the wall from its start point, +Y = to the LEFT of
  # travel, +Z up. Layers are listed from the EXTERIOR (right side, -Y) to the
  # interior (left side, +Y): walk a building perimeter counter-clockwise (seen
  # from above) and the exterior is outside. Openings are cut by drawing faces
  # with holes before push/pull (no Pro solid tools).
  module EnvelopeGeo
    FRAME_DEPTH = { 'fixed' => 60, 'casement' => 65, 'tilt_turn' => 70, 'sliding' => 90 }.freeze
    DOOR_FRAMED = %w[sliding_glass pivot].freeze
    DOOR_FRAME_DEPTH = { 'sliding_glass' => 100, 'pivot' => 120 }.freeze
    OPENING_KEYS = %i[type offset width height sill name style frame_position frame_offset lintel segment].freeze

    module_function

    def sym(h)
      return {} unless h.is_a?(Hash)

      h.each_with_object({}) { |(k, v), o| o[k.to_sym] = v }
    end

    def num(v, d)
      v.nil? ? d.to_f : Float(v)
    end

    # ------------------------------------------------------------------
    # solids
    # ------------------------------------------------------------------

    # Solid from a rectangle minus rectangular holes, drawn in the XZ plane at
    # depth y and pushed +Y by t. Handles holes touching the edges (door
    # notches) and merged lintel+opening shapes. Returns the number of faces.
    def xz_region(ents, x0, x1, z0, z1, holes, t, y)
      return 0 if t.to_f <= 0.01 || x1 - x0 <= 0.5 || z1 - z0 <= 0.5

      faces = EnvelopeMath.faces_from_loops(EnvelopeMath.region_loops(x0, x1, z0, z1, holes))
      faces.each do |outer, hs|
        f = ents.add_face(outer.map { |x, z| Geo.pt(x, y, z) })
        hs.each do |hl|
          hf = ents.add_face(hl.map { |x, z| Geo.pt(x, y, z) })
          hf.erase! if hf && hf.valid? && !hf.equal?(f)
        end
        next unless f && f.valid?

        Geo.orient(f, Geo::Y_AXIS)
        f.pushpull(Geo.mm(t))
      end
      Geo.clean_stray_edges(ents)
      faces.size
    end

    # Same, inside its own named sub-group. nil if nothing was left.
    def region_part(ents, x0, x1, z0, z1, holes, t, y, name: nil, material: nil)
      g = ents.add_group
      n = xz_region(g.entities, x0, x1, z0, z1, holes, t, y)
      if n.zero?
        g.erase!
        return nil
      end
      Geo.style(g, name: name, material: material)
    end

    # Polygon in XZ ([[x,z],...]) pushed +Y, in its own sub-group.
    def xz_poly_part(ents, poly, t, y, name: nil, material: nil)
      return nil if t.to_f <= 0.01

      g = ents.add_group
      Geo.xz_extrude(g.entities, poly, t, y)
      Geo.style(g, name: name, material: material)
    end

    def box(ents, x, y, z, w, d, h, material: nil, name: nil)
      return nil if w <= 0.01 || d <= 0.01 || h <= 0.01

      Geo.part(ents, x, y, z, w, d, h, material: material, name: name)
    end

    # Semicircular-arch spandrels: the two corner pieces between a rectangle of
    # half-width rad (top at zs + rad) and the arch of radius rad.
    def arch_spandrels(ents, cx, zs, rad, t, y, material, name)
      left = Geo.arc(cx, zs, rad, 180, 90, 12) + [[cx - rad, zs + rad]]
      right = Geo.arc(cx, zs, rad, 90, 0, 12) + [[cx + rad, zs + rad]]
      [xz_poly_part(ents, left, t, y, name: "#{name} spandrel L", material: material),
       xz_poly_part(ents, right, t, y, name: "#{name} spandrel R", material: material)]
    end

    # Half annulus between radii r_in and r_out above the springing line zs.
    def arch_ring_poly(cx, zs, r_in, r_out, n = 16)
      Geo.arc(cx, zs, r_out, 180, 0, n) + Geo.arc(cx, zs, r_in, 0, 180, n)
    end

    def definition(model, name)
      model.definitions[name] || begin
        d = model.definitions.add(name)
        yield d.entities
        d
      end
    end

    def instance(ents, defn, x, y, z, material: nil, name: nil)
      i = ents.add_instance(defn, Geom::Transformation.translation(Geom::Vector3d.new(Geo.mm(x), Geo.mm(y), Geo.mm(z))))
      Geo.style(i, material: material, name: name)
    end

    # ------------------------------------------------------------------
    # stone cladding with real joints (panels in front of a mortar bed)
    # ------------------------------------------------------------------
    # Panels are drawn in XZ at depth y..y+t. Full panels are ComponentInstances
    # (one definition per size), cut panels are groups. pattern: running|stack|ashlar
    def stone_panels(ents, x0, x1, z0, z1, holes, t, y, len, course, joint, pattern, material)
      model = Sketchup.active_model
      pw = len - joint
      ph = course - joint
      raise ArgumentError, 'stone panel smaller than its joint' if pw <= 1 || ph <= 1

      defn = definition(model, "Stone panel #{len.round}x#{course.round}x#{t.round}") do |e|
        Geo.raw_box(e, 0, 0, 0, pw, t, ph)
      end
      count = 0
      cut = 0
      row = 0
      z = z0
      while z < z1 - 1
        h = [ph, z1 - z].min
        seq = ashlar_lengths(len, row, pattern)
        x = x0 - (pattern == 'running' && row.odd? ? len / 2.0 : 0)
        k = 0
        while x < x1 - 1
          l = seq[k % seq.size]
          k += 1
          a = [x, x0].max
          b = [x + l - joint, x1].min
          x += l
          next if b - a < 5

          touch = holes.any? { |hx, hz, hw, hh| a < hx + hw && b > hx && z < hz + hh && z + h > hz }
          count += 1
          raise ArgumentError, 'stone cladding would need > 4000 panels: use larger panels' if count > 4000

          if !touch && (b - a - pw).abs < 0.5 && (h - ph).abs < 0.5
            instance(ents, defn, a, y, z, material: material)
          elsif touch
            cut += 1 if region_part(ents, a, b, z, z + h, holes, t, y, name: 'Stone panel (cut)', material: material)
          else
            cut += 1 if box(ents, a, y, z, b - a, t, h, material: material, name: 'Stone panel (cut)')
          end
        end
        z += course
        row += 1
      end
      { panels: count, cut_panels: cut }
    end

    # Deterministic varying lengths for an ashlar look (no randomness: reproducible).
    def ashlar_lengths(len, row, pattern)
      return [len] unless pattern == 'ashlar'

      base = [1.0, 0.75, 1.25, 0.5, 1.0, 1.5, 0.75]
      rot = row * 3 % base.size
      (base.rotate(rot)).map { |f| (len * f).round }
    end

    # ------------------------------------------------------------------
    # wall build-up
    # ------------------------------------------------------------------
    WALL_PARAMS = {
      height: { type: :number, default: 3000, min: 100, desc: 'wall height from its base, mm (to slab soffit)' },
      base_z: { type: :number, default: 0, desc: 'level of the wall base, mm (0 = FFL)' },
      thickness: { type: :number, default: 200, min: 50, max: 600, desc: 'CORE (block) thickness, mm: 200 external, 150/100 partitions' },
      core_material: { type: :string, default: 'block_concrete', desc: 'block_concrete | brick_red | brick_yellow | concrete | stone_limestone ...' },
      exterior_finish: { type: :enum, values: %w[plaster stone none], default: 'plaster',
                         desc: 'right-hand (exterior) face: cement plaster, stone cladding with joints, or none' },
      exterior_material: { type: :string, default: nil, desc: 'override: plaster_cement / stone_limestone / stone_travertine ...' },
      exterior_plaster_thickness: { type: :number, default: 20, min: 0 },
      interior_finish: { type: :enum, values: %w[plaster none], default: 'plaster' },
      interior_material: { type: :string, default: 'plaster_white' },
      interior_plaster_thickness: { type: :number, default: 15, min: 0 },
      insulation_thickness: { type: :number, default: 0, min: 0, desc: 'external insulation (XPS/rock wool) outside the core, mm' },
      insulation_material: { type: :string, default: 'insulation_xps' },
      stone_thickness: { type: :number, default: 30, min: 10 },
      stone_bed: { type: :number, default: 20, min: 0, desc: 'mortar bed behind the stone, mm (visible in the joints)' },
      stone_length: { type: :number, default: 600, min: 100, desc: 'stone panel length incl. joint, mm' },
      stone_course: { type: :number, default: 300, min: 50, desc: 'stone course height incl. joint, mm' },
      stone_joint: { type: :number, default: 6, min: 1 },
      stone_pattern: { type: :enum, values: %w[running stack ashlar], default: 'running' },
      reveal_thickness: { type: :number, default: 20, min: 5, desc: 'plaster/stone return lining the reveals, mm' },
      lintel_height: { type: :number, default: 200, min: 100, desc: 'concrete lintel depth, mm (one block course)' },
      lintel_bearing: { type: :number, default: 150, min: 50, desc: 'lintel bearing each side, mm (>=150 typical)' },
      location_line: { type: :enum, values: %w[core_center exterior_face interior_face wall_center], default: 'core_center',
                       desc: 'which line of the wall the given points describe' },
      join: { type: :boolean, default: true,
              desc: 'meet the walls already there: clean mitred corners, T-junctions stop at the face, free ends are ' \
                    'plastered (the block core never shows)' }
    }.freeze

    # Layer stack from the exterior face (y = 0) inward.
    def wall_layers(p)
      list = []
      core_mat = p[:core_material]
      case p[:exterior_finish]
      when 'stone'
        list << { key: 'Stone cladding', kind: :cladding, t: p[:stone_thickness],
                  mat: p[:exterior_material] || 'stone_limestone' }
        list << { key: 'Mortar bed', kind: :zone, t: p[:stone_bed], mat: 'plaster_cement' } if p[:stone_bed].positive?
      when 'plaster'
        list << { key: 'Exterior plaster', kind: :finish, t: p[:exterior_plaster_thickness],
                  mat: p[:exterior_material] || 'plaster_cement' }
      end
      if p[:insulation_thickness].positive?
        list << { key: 'Insulation', kind: :zone, t: p[:insulation_thickness], mat: p[:insulation_material] }
      end
      list << { key: 'Core', kind: :core, t: p[:thickness], mat: core_mat }
      if p[:interior_finish] == 'plaster'
        list << { key: 'Interior plaster', kind: :finish, t: p[:interior_plaster_thickness], mat: p[:interior_material] }
      end
      list.reject! { |l| l[:t].to_f <= 0.01 }
      y = 0.0
      list.each do |l|
        l[:y0] = y
        y += l[:t]
        l[:y1] = y
      end
      list
    end

    def total_thickness(layers)
      layers.last[:y1]
    end

    def core(layers)
      layers.find { |l| l[:kind] == :core }
    end

    def location_shift(layers, mode)
      c = core(layers)
      case mode
      when 'exterior_face' then 0.0
      when 'interior_face' then total_thickness(layers)
      when 'wall_center' then total_thickness(layers) / 2.0
      else (c[:y0] + c[:y1]) / 2.0
      end
    end

    def ext_reveal_material(p, layers)
      case p[:exterior_finish]
      when 'stone' then p[:exterior_material] || 'stone_limestone'
      when 'plaster' then p[:exterior_material] || 'plaster_cement'
      else core(layers)[:mat]
      end
    end

    def int_reveal_material(p, layers)
      p[:interior_finish] == 'plaster' ? p[:interior_material] : core(layers)[:mat]
    end

    # ------------------------------------------------------------------
    # openings: geometry of the holes, sills, lintels
    # ------------------------------------------------------------------
    def resolve_openings(list, layers, p, wall_h)
      t_all = total_thickness(layers)
      c = core(layers)
      zone_y0 = layers.find { |l| %i[zone core].include?(l[:kind]) }[:y0]
      r = p[:reveal_thickness]
      counters = Hash.new(0)
      list.map do |raw|
        o = sym(raw)
        type = (o[:type] || 'window').to_s
        unless %w[window door opening garage].include?(type)
          raise ArgumentError, "opening type must be window, door, opening or garage (got #{type})"
        end
        raise ArgumentError, "#{type} opening needs an 'offset' (mm from the wall start)" if o[:offset].nil?

        defaults = { 'window' => [1200, 1500, 900, 'casement'], 'door' => [900, 2100, 0, 'panel6'],
                     'opening' => [1200, 2400, 0, nil], 'garage' => [2700, 2250, 0, nil] }[type]
        w = num(o[:width], defaults[0])
        h = num(o[:height], defaults[1])
        sill = num(o[:sill], defaults[2])
        style = (o[:style] || defaults[3]).to_s
        off = num(o[:offset], 0)
        raise ArgumentError, "#{type} width/height must be > 0" unless w.positive? && h.positive?
        raise ArgumentError, "#{type} at offset #{off}: sill #{sill} + height #{h} exceeds wall height #{wall_h}" if sill + h > wall_h - 1
        raise ArgumentError, "#{type} sill must be >= 0" if sill.negative?

        counters[type] += 1
        prefix = { 'window' => 'W', 'door' => 'D', 'opening' => 'O', 'garage' => 'G' }[type]
        label = (o[:name] || "#{prefix}#{counters[type]}").to_s
        arched = o[:arched] ? true : false
        raise ArgumentError, "#{label}: arched head needs height >= width/2 + 300" if arched && h < w / 2.0 + 300

        lined = type == 'door' && !DOOR_FRAMED.include?(style)
        reveal = !lined
        sill_mat = (o[:sill_material] || 'marble_beige').to_s
        has_sill = type == 'window' && sill.positive? && sill_mat != 'none'
        fd = if type == 'window'
               num(o[:frame_depth], FRAME_DEPTH[style] || 65)
             elsif type == 'door' && !lined
               num(o[:frame_depth], DOOR_FRAME_DEPTH[style] || 100)
             else
               0.0
             end
        fd = FRAME_DEPTH[style] || 65 if fd <= 0 && type == 'window'
        frame_y = if o[:frame_offset]
                    num(o[:frame_offset], 0)
                  else
                    case (o[:frame_position] || (p[:insulation_thickness].positive? ? 'exterior' : 'center')).to_s
                    when 'exterior' then c[:y0]
                    when 'interior' then c[:y1] - fd
                    else (c[:y0] + c[:y1]) / 2.0 - fd / 2.0
                    end
                  end
        frame_y = [[frame_y, 0].max, [t_all - fd, 0].max].min
        ts = num(o[:sill_thickness], 30)
        ears = num(o[:sill_ears], r + 30)
        ears = r + 5 if ears < r + 5
        top = sill + h
        rr = reveal ? r : 0.0
        sill_b = if has_sill then sill - ts
                 elsif reveal && sill.positive? then sill - r
                 else sill
                 end
        fin = [off, sill, w, h]
        enl = [off - rr, sill_b, w + 2 * rr, top + rr - sill_b]
        sill_rect = has_sill ? [off - ears, sill - ts, w + 2 * ears, ts] : nil
        lin = o.key?(:lintel) && !o[:lintel] ? nil : [off - rr - p[:lintel_bearing], top + rr, w + 2 * rr + 2 * p[:lintel_bearing]]
        {
          type: type, style: style, name: label, raw: o, w: w, h: h, sill: sill, off: off, top: top,
          arched: arched, lined: lined, reveal: reveal, has_sill: has_sill, fd: fd, frame_y: frame_y,
          ts: ts, ears: ears, fin: fin, enl: enl, sill_rect: sill_rect, lintel: lin, rr: rr,
          split_y: (type == 'opening' ? (zone_y0 + c[:y1]) / 2.0 : frame_y + fd / 2.0)
        }
      end
    end

    # Merges lintels that overlap or leave less than one 200 mm block between them.
    def merge_lintels(ops, p, wall_h, ctx, label)
      list = ops.map { |o| o[:lintel] ? [o[:lintel][0], o[:lintel][0] + o[:lintel][2], o[:lintel][1]] : nil }.compact
      list.sort_by!(&:first)
      merged = []
      list.each do |a, b, zb|
        if merged.any? && a <= merged.last[1] + 200
          merged.last[1] = [merged.last[1], b].max
          merged.last[2] = [merged.last[2], zb].max
          merged.last[3] = true
        else
          merged << [a, b, zb, false]
        end
      end
      merged.map do |a, b, zb, joined|
        room = wall_h - zb
        lh = p[:lintel_height]
        if room <= 1
          ctx.note("#{label}: opening head reaches the slab/beam - no lintel needed (beam acts as lintel)")
          next nil
        end
        to_top = room < lh + 100
        lh = room if to_top
        ctx.note("#{label}: lintel at #{zb.round}-#{(zb + lh).round} mm continues to the slab/ring beam") if to_top
        ctx.note("#{label}: openings close together share one continuous lintel #{(b - a).round} mm long") if joined
        [a, b, zb, lh]
      end.compact
    end

    # Builds every layer of one straight wall segment into `ents` (local axes).
    # ranges: per layer [x_lo, x_hi]; shift = location-line offset.
    def build_body(ctx, ents, layers, ranges, ops, wall_h, p, shift, label)
      c = core(layers)
      lintels = merge_lintels(ops, p, wall_h, ctx, label)
      ext_mat = ext_reveal_material(p, layers)
      int_mat = int_reveal_material(p, layers)
      stats = {}
      layers.each_with_index do |l, k|
        holes = ops.flat_map do |o|
          hs = [l[:kind] == :finish || l[:kind] == :cladding ? o[:fin] : o[:enl]]
          hs << o[:sill_rect] if o[:sill_rect]
          hs
        end
        if l[:kind] == :core
          lintels.each { |a, b, zb, lh| holes << [a, zb, b - a, lh] }
        end
        x0, x1 = ranges[k]
        y = l[:y0] - shift
        if l[:kind] == :cladding
          lg = ents.add_group
          stats[:stone] = stone_panels(lg.entities, x0, x1, 0, wall_h, holes, l[:t], y, p[:stone_length],
                                       p[:stone_course], p[:stone_joint], p[:stone_pattern], l[:mat])
          Geo.style(lg, name: l[:key])
        else
          region_part(ents, x0, x1, 0, wall_h, holes, l[:t], y, name: l[:key], material: l[:mat])
        end
        ops.select { |o| o[:arched] }.each do |o|
          rad = l[:kind] == :finish || l[:kind] == :cladding ? o[:w] / 2.0 : o[:w] / 2.0 + o[:rr]
          zs = o[:top] - o[:w] / 2.0
          arch_spandrels(ents, o[:off] + o[:w] / 2.0, zs, rad, l[:t], y, l[:mat], "#{o[:name]} #{l[:key]}")
        end
      end
      lintels.each_with_index do |(a, b, zb, lh), i|
        box(ents, a, c[:y0] - shift, zb, b - a, c[:t], lh, material: 'concrete', name: "Lintel L#{i + 1} #{(b - a).round}x#{lh.round}")
      end
      ops.each { |o| reveal_linings(ents, o, layers, shift, ext_mat, int_mat) if o[:reveal] }
      stats
    end

    # Plaster/stone returns lining the jambs, soffit (and the bottom when no sill),
    # split where the frame sits: outside part in the exterior finish, inside part
    # in interior plaster.
    def reveal_linings(ents, o, layers, shift, ext_mat, int_mat)
      zone = layers.select { |l| %i[zone core].include?(l[:kind]) }
      ya = zone.first[:y0]
      yb = zone.last[:y1]
      ys = [[o[:split_y], ya].max, yb].min
      r = o[:rr]
      x = o[:off]
      w = o[:w]
      zb = o[:has_sill] || o[:sill] <= 0 ? o[:sill] : o[:sill] - r
      zt = o[:arched] ? o[:top] - w / 2.0 : o[:top]
      pieces = [[x - r, zb, r, zt - zb, 'jamb L'], [x + w, zb, r, zt - zb, 'jamb R']]
      pieces << [x - r, zt, w + 2 * r, r, 'soffit'] unless o[:arched]
      pieces << [x, o[:sill] - r, w, r, 'bottom'] if !o[:has_sill] && o[:sill].positive?
      [[ya, ys, ext_mat, 'ext'], [ys, yb, int_mat, 'int']].each do |y0, y1, mat, side|
        next if y1 - y0 < 0.5

        pieces.each do |px, pz, pw, ph, nm|
          box(ents, px, y0 - shift, pz, pw, y1 - y0, ph, material: mat, name: "#{o[:name]} reveal #{nm} #{side}")
        end
        next unless o[:arched]

        poly = arch_ring_poly(x + w / 2.0, zt, w / 2.0, w / 2.0 + r)
        xz_poly_part(ents, poly, y1 - y0, y0 - shift, name: "#{o[:name]} reveal arch #{side}", material: mat)
      end
    end

    # Inserts the window / door / garage door builder into the wall group.
    def insert_openings(ctx, ents, ops, layers, shift)
      t_all = total_thickness(layers)
      ops.map do |o|
        extra = o[:raw].reject { |k, _| OPENING_KEYS.include?(k) || k == :arched }
        case o[:type]
        when 'window'
          prm = { 'name' => o[:name], 'type' => o[:style], 'width' => o[:w], 'height' => o[:h],
                  'origin' => [o[:off], o[:frame_y] - shift, o[:sill]], 'frame_depth' => o[:fd],
                  'reveal_ext' => o[:frame_y], 'reveal_int' => [t_all - o[:frame_y] - o[:fd], 0].max,
                  'sill_thickness' => o[:ts], 'sill_ears' => o[:ears], 'arched' => o[:arched] }
          prm['sill_material'] = 'none' unless o[:has_sill]
          ctx.within(ents) { |c| c.build('window', stringify(extra).merge(prm)) }
        when 'door'
          prm = { 'name' => o[:name], 'type' => o[:style], 'width' => o[:w], 'height' => o[:h] }
          if o[:lined]
            prm['origin'] = [o[:off], -shift, o[:sill]]
            prm['wall_thickness'] = t_all
          else
            prm['origin'] = [o[:off], o[:frame_y] - shift, o[:sill]]
            prm['frame_depth'] = o[:fd]
            prm['wall_thickness'] = o[:fd]
          end
          ctx.within(ents) { |c| c.build('door', stringify(extra).merge(prm)) }
        when 'garage'
          prm = { 'name' => o[:name], 'width' => o[:w], 'height' => o[:h], 'origin' => [o[:off], t_all - shift, o[:sill]] }
          ctx.within(ents) { |c| c.build('garage_door', stringify(extra).merge(prm)) }
        end
        { name: o[:name], type: o[:type], style: o[:style], offset: o[:off].round, width: o[:w].round,
          height: o[:h].round, sill: o[:sill].round, head: o[:top].round }
      end
    end

    def stringify(h)
      h.each_with_object({}) { |(k, v), o| o[k.to_s] = v }
    end

    # ------------------------------------------------------------------
    # wall runs with mitred corners
    # ------------------------------------------------------------------
    # pts: [[x,y],...] location line; returns data hash, tracks one group per segment.
    # only: build just that segment (the others are neighbours that shape its ends); into: refill this group.
    # butt: { start: true, end: true } = that end stops against another wall, so it gets no plaster cap.
    def build_run(ctx, pts, closed, p, openings, name, tag: :walls, only: nil, into: nil, butt: {})
      pts = pts.map { |q| [Float(q[0]), Float(q[1])] }
      raise ArgumentError, 'a wall needs at least 2 points' if pts.size < 2

      pts.pop if closed && pts.size > 2 && Geo.dist2(pts.last, pts.first) < 1
      raise ArgumentError, 'a closed wall run needs at least 3 points' if closed && pts.size < 3

      layers = wall_layers(p)
      shift = location_shift(layers, p[:location_line])
      bands = layers.map { |l| [l[:y0] - shift, l[:y1] - shift] }
      n = closed ? pts.size : pts.size - 1
      segs = (0...n).map { |i| [pts[i], pts[(i + 1) % pts.size]] }
      by_seg = Hash.new { |h, k| h[k] = [] }
      openings.each { |o| by_seg[(sym(o)[:segment] || 0).to_i] << o }
      unknown = by_seg.keys - (0...n).to_a
      raise ArgumentError, "openings reference segment(s) #{unknown.join(', ')} but the run has #{n}" unless unknown.empty?

      data = { name: name, segments: [], layers: layers.map { |l| { layer: l[:key], thickness: l[:t], material: l[:mat] } },
               total_thickness: total_thickness(layers) }
      segs.each_with_index do |(a, b), i|
        next if only && i != only

        ux, uy, len = EnvelopeMath.unit(a, b)
        prev = i.positive? || closed ? segs[(i - 1) % n] : nil
        nxt = i < n - 1 || closed ? segs[(i + 1) % n] : nil
        cap_t = p[:join] ? end_cap_thickness(layers) : 0.0
        cap_lo = prev || butt[:start] ? 0.0 : cap_t
        cap_hi = nxt || butt[:end] ? 0.0 : cap_t
        ranges = bands.map do |ya, yb|
          lo = prev ? [ya, yb].map { |y| EnvelopeMath.mitre_offsets(prev[0], a, b, y)[1] }.max : cap_lo
          hi = nxt ? [ya, yb].map { |y| EnvelopeMath.mitre_offsets(a, b, nxt[1], y)[0] }.min : len - cap_hi
          [lo, hi]
        end
        label = n > 1 && only.nil? ? "#{name}-#{i + 1}" : name
        ops = resolve_openings(by_seg[i], layers, p, p[:height])
        lo_all = ranges.map(&:first).max
        hi_all = ranges.map(&:last).min
        ops.each do |o|
          x0 = o[:sill_rect] ? o[:sill_rect][0] : o[:enl][0]
          x1 = o[:sill_rect] ? o[:sill_rect][0] + o[:sill_rect][2] : o[:enl][0] + o[:enl][2]
          if x0 < lo_all - 0.5 || x1 > hi_all + 0.5
            raise ArgumentError, "#{label}: #{o[:name]} (offset #{o[:off].round}, width #{o[:w].round}) runs past the wall " \
                                 "(usable #{lo_all.round}..#{hi_all.round} mm along the location line)"
          end
          if o[:lintel] && (o[:lintel][0] < lo_all || o[:lintel][0] + o[:lintel][2] > hi_all)
            ctx.warn("#{label}: #{o[:name]} is too close to the wall end for a #{p[:lintel_bearing].round} mm lintel bearing")
          end
          o[:lintel][0] = [o[:lintel][0], lo_all].max if o[:lintel]
          if o[:lintel]
            o[:lintel][2] = [o[:lintel][2], hi_all - o[:lintel][0]].min
          end
        end
        if into
          g = into
          g.make_unique if g.respond_to?(:make_unique) # a copied wall shares its geometry with the original
          g.entities.clear!
          g.transformation = Geom::Transformation.new
        else
          g = ctx.entities.add_group
        end
        stats = build_body(ctx, g.entities, layers, ranges, ops, p[:height], p, shift, label)
        if nxt
          layers.each_with_index do |l, k|
            corner_piece(g.entities, a, b, nxt[1], bands[k], ranges[k][1], l, p[:height], len)
          end
        end
        ext_mat = ext_reveal_material(p, layers)
        box(g.entities, 0, -shift, 0, cap_lo, total_thickness(layers), p[:height], material: ext_mat, name: 'End finish') if cap_lo.positive?
        box(g.entities, len - cap_hi, -shift, 0, cap_hi, total_thickness(layers), p[:height], material: ext_mat, name: 'End finish') if cap_hi.positive?
        op_data = insert_openings(ctx, g.entities, ops, layers, shift)
        Geo.style(g, name: "Wall #{label} #{len.round}x#{total_thickness(layers).round}x#{p[:height].round}", tag: tag)
        Geo.place(g, [a[0], a[1], p[:base_z]], Math.atan2(uy, ux) * 180.0 / Math::PI)
        WallJoin.remember(g, a, b, p, by_seg[i], label, prev && prev[0], nxt && nxt[1], butt) if tag == :walls
        ctx.track(g) unless into
        nx = -uy
        ny = ux
        ef = -shift
        data[:segments] << {
          name: label, start: a, end: b, length: len.round(1), openings: op_data,
          exterior_face: [[a[0] + nx * ef, a[1] + ny * ef], [b[0] + nx * ef, b[1] + ny * ef]].map { |q| q.map { |v| v.round(1) } },
          interior_face: [[a[0] + nx * (ef + total_thickness(layers)), a[1] + ny * (ef + total_thickness(layers))],
                          [b[0] + nx * (ef + total_thickness(layers)), b[1] + ny * (ef + total_thickness(layers))]].map { |q| q.map { |v| v.round(1) } },
          stone: stats[:stone]
        }.compact
      end
      data
    end

    # Plaster on the end face of a wall that stops in the open (0 when the wall has no plaster at all).
    def end_cap_thickness(layers)
      f = layers.select { |l| l[:kind] == :finish }
      f.empty? ? 0.0 : f.map { |l| l[:t] }.max
    end

    # Mitre corner block of one layer between segment A (a0->a1) and B (a1->b1),
    # drawn in A's local axes, full wall height.
    def corner_piece(ents, a0, a1, b1, band, x_end_rect, layer, height, len_a)
      ya, yb = band
      ua = EnvelopeMath.unit(a0, a1)
      ub = EnvelopeMath.unit(a1, b1)
      na = [-ua[1], ua[0]]
      nb = [-ub[1], ub[0]]
      ma = EnvelopeMath.mitre_offsets(a0, a1, b1, ya)
      mb = EnvelopeMath.mitre_offsets(a0, a1, b1, yb)
      return nil if (ma[1].abs < 0.01 && mb[1].abs < 0.01 && (ma[0] - len_a).abs < 0.01 && (mb[0] - len_a).abs < 0.01)

      b_start = [ma[1], mb[1]].max
      wa = ->(x, y) { [a0[0] + ua[0] * x + na[0] * y, a0[1] + ua[1] * x + na[1] * y] }
      wb = ->(x, y) { [a1[0] + ub[0] * x + nb[0] * y, a1[1] + ub[1] * x + nb[1] * y] }
      world = [wa.call(x_end_rect, ya), wa.call(ma[0], ya), wb.call(b_start, ya), wb.call(b_start, yb),
               wa.call(mb[0], yb), wa.call(x_end_rect, yb)]
      local = world.map do |q|
        dx = q[0] - a0[0]
        dy = q[1] - a0[1]
        [dx * ua[0] + dy * ua[1], dx * na[0] + dy * na[1]]
      end
      poly = []
      local.each { |q| poly << q unless poly.any? && Geo.dist2(poly.last, q) < 0.5 }
      poly.pop while poly.size > 1 && Geo.dist2(poly.last, poly.first) < 0.5
      poly = EnvelopeMath.simplify_loop(poly)
      return nil if poly.size < 3 || EnvelopeMath.signed_area(poly).abs < 25

      Geo.prism(ents, poly, height, name: "#{layer[:key]} corner", material: layer[:mat])
    end
  end

  # Walls drawn one by one still meet like one run. Every wall remembers how it was built (attribute dictionary
  # "mzory_wall"); a new wall looks for the walls its ends touch and
  #   * at a corner both walls are rebuilt with mitred layers;
  #   * at a T-junction the new wall stops at the finished face of the other one;
  #   * a wall that was moved or edited by hand is never rebuilt: the new wall then runs past the corner
  #     with a plastered end, which also hides the block core.
  module WallJoin
    DICT = 'mzory_wall'
    Spec = Struct.new(:group, :a, :b, :p, :openings, :name, :before, :after, :butt)

    module_function

    def remember(group, a, b, p, openings, name, before, after, butt)
      spec = { a: a, b: b, p: p, openings: openings, name: name, before: before, after: after, butt: butt }
      group.set_attribute(DICT, 'spec', JSON.generate(spec))
      group.set_attribute(DICT, 'parts', group.entities.length)
    end

    # The recorded wall, or nil when the group has no record or is no longer where it was built.
    def read(group)
      raw = group.get_attribute(DICT, 'spec')
      return nil unless raw

      h = JSON.parse(raw)
      a, b = h['a'], h['b']
      ux, uy, = EnvelopeMath.unit(a, b)
      t = group.transformation
      o = t.origin
      x = t.xaxis
      p = h['p'].each_with_object({}) { |(k, v), q| q[k.to_sym] = v }
      still = (Units.to_mm(o.x) - a[0]).abs < 1 && (Units.to_mm(o.y) - a[1]).abs < 1 &&
              (Units.to_mm(o.z) - p[:base_z]).abs < 1 && (x.x - ux).abs < 0.001 && (x.y - uy).abs < 0.001
      return nil unless still

      butt = (h['butt'] || {}).each_with_object({}) { |(k, v), q| q[k.to_sym] = v }
      Spec.new(group, a, b, p, h['openings'], h['name'], h['before'], h['after'], butt)
    rescue JSON::ParserError
      nil
    end

    def untouched?(spec)
      spec.group.get_attribute(DICT, 'parts') == spec.group.entities.length
    end

    def cross(u, v)
      u[0] * v[1] - u[1] * v[0]
    end

    # Where the line through a (direction u) meets the line through c (direction v): distance along u from a.
    def meet(a, u, c, v)
      d = cross(u, v)
      return nil if d.abs < 0.087 # under 5 degrees: the same line or nearly parallel

      cross([c[0] - a[0], c[1] - a[1]], v) / d
    end

    def at(a, u, t)
      [a[0] + u[0] * t, a[1] + u[1] * t]
    end

    def shifted(openings, by)
      return openings if by.abs < 0.01

      openings.map { |o| EnvelopeGeo.stringify(o).merge('offset' => EnvelopeGeo.num(EnvelopeGeo.sym(o)[:offset], 0) + by) }
    end

    def faces(p)
      layers = EnvelopeGeo.wall_layers(p)
      s = EnvelopeGeo.location_shift(layers, p[:location_line])
      [-s, EnvelopeGeo.total_thickness(layers) - s]
    end

    def same_build?(p, q)
      f = ->(h) { EnvelopeGeo.wall_layers(h).map { |l| [l[:key], l[:t].round(1)] } + [h[:location_line], h[:height].round] }
      f.call(p) == f.call(q)
    end

    # Builds wall a->b, joined to the walls it touches.
    def build(ctx, a, b, p, openings, name)
      a = [Float(a[0]), Float(a[1])]
      b = [Float(b[0]), Float(b[1])]
      others = ctx.entities.grep(Sketchup::Group).map { |g| read(g) }.compact.select { |o| (o.p[:base_z] - p[:base_z]).abs < 5 }
      ux, uy, len = EnvelopeMath.unit(a, b)
      u = [ux, uy]
      ends = { start: [a, 0.0], end: [b, len] }.map do |side, (pt, t0)|
        [side, find_end(side, pt, t0, a, u, others, p)]
      end.to_h
      t_a = ends[:start] ? ends[:start][:t] : 0.0
      t_b = ends[:end] ? ends[:end][:t] : len
      na = at(a, u, t_a)
      nb = at(a, u, t_b)
      ops = shifted(openings, -t_a)
      before = ends[:start] && ends[:start][:neighbour]
      after = ends[:end] && ends[:end][:neighbour]
      butt = { start: ends[:start] ? ends[:start][:butt] : false, end: ends[:end] ? ends[:end][:butt] : false }
      pts = [before, na, nb, after].compact
      idx = before ? 1 : 0
      d = EnvelopeGeo.build_run(ctx, pts, false, p, ops.map { |o| EnvelopeGeo.stringify(o).merge('segment' => idx) }, name,
                                only: idx, butt: butt)
      ends.each_value { |e| rebuild(ctx, e, na, nb) if e && e[:other] }
      joined = ends.values.compact
      ctx.note("Wall #{name}: joined to #{joined.map { |e| e[:with] }.join(' and ')}.") if joined.any?
      d
    end

    # What the end of the new wall touches: {t: new position along it, neighbour: far end of the other wall
    # (mitred corner), butt:, other: wall to rebuild, other_end:} or nil for a free end.
    def find_end(side, pt, t0, a, u, others, p)
      near, far = faces(p)
      best = nil
      others.each do |o|
        vx, vy, olen = EnvelopeMath.unit(o.a, o.b)
        v = [vx, vy]
        on, off = faces(o.p)
        reach = (off - on) + 50
        t = meet(a, u, o.a, v)
        if t.nil? # in line with another wall: the two ends simply touch
          touch = [o.a, o.b].any? { |q| Geo.dist2(q, pt) < 5 }
          best ||= { t: t0, butt: true, with: o.name } if touch
          next
        end
        next if (t - t0).abs > reach

        x = at(a, u, t)
        s = (x[0] - o.a[0]) * v[0] + (x[1] - o.a[1]) * v[1]
        slack = (far - near) + 50
        next if s < -slack || s > olen + slack

        o_end = if s.abs <= slack then :start
                elsif (s - olen).abs <= slack then :end
                end
        free = o_end && (o_end == :start ? o.before : o.after).nil?
        chain = o_end && o_end != side # end of one meets the start of the other: the exteriors agree
        cand = if free && chain && same_build?(p, o.p) && untouched?(o)
                 { t: t, neighbour: o_end == :end ? o.a : o.b, butt: false, other: o, other_end: o_end, with: o.name }
               elsif free
                 run_past(t, side, u, v, on, off, o)
               else
                 stop_at_face(t, t0, side, a, u, v, on, off, o)
               end
        best = cand if best.nil? || (cand[:t] - t0).abs < (best[:t] - t0).abs || (cand[:other] && !best[:other])
      end
      best
    end

    # The new wall covers the whole corner; its end face is plastered.
    def run_past(t, side, u, v, on, off, other)
      sin = cross(v, u).abs
      reach = [on.abs, off.abs].max / sin
      { t: t + (side == :end ? reach : -reach), butt: false, with: other.name }
    end

    # T-junction: stop at the finished face of the other wall.
    def stop_at_face(t, t0, side, _a, u, v, on, off, other)
      sin = cross(v, u) # offset to the left of the other wall gained per mm along u
      hits = [on, off].map { |y| t + y / sin }
      pick = side == :end ? hits.min : hits.max
      { t: pick, butt: true, with: other.name }
    end

    def rebuild(ctx, e, na, nb)
      o = e[:other]
      ux, uy, = EnvelopeMath.unit(o.a, o.b)
      corner = e[:other_end] == :end ? na : nb
      far = e[:other_end] == :end ? nb : na
      a = o.a
      b = o.b
      ops = o.openings
      if e[:other_end] == :end
        b = corner
        after = far
        before = o.before
      else
        by = (corner[0] - a[0]) * ux + (corner[1] - a[1]) * uy
        ops = shifted(ops, -by)
        a = corner
        before = far
        after = o.after
      end
      pts = [before, a, b, after].compact
      idx = before ? 1 : 0
      EnvelopeGeo.build_run(ctx, pts, false, o.p, ops.map { |q| EnvelopeGeo.stringify(q).merge('segment' => idx) }, o.name,
                            only: idx, into: o.group, butt: o.butt)
    end
  end

  # ======================================================================
  # Builders
  # ======================================================================

  OPENINGS_DESC = 'list of {type: window|door|opening|garage, offset (mm from wall start along the location line to the ' \
                  'left edge of the finished opening), width, height, sill, style (window: fixed|casement|sliding|tilt_turn; ' \
                  'door: flush|panel4|panel6|glazed|double|sliding_glass|pivot), name, arched, frame_position ' \
                  '(center|exterior|interior), lintel (false = none), plus any window/door builder parameter}'

  builder('wall',
          category: 'envelope',
          description: 'Realistic layered wall between two plan points: block/brick core, cement plaster outside, ' \
                       'gypsum plaster inside, optional external insulation and limestone/travertine cladding with real ' \
                       'joints. Openings are cut (no Pro tools), with concrete lintels (150 mm bearing), plaster/stone ' \
                       'reveal returns, marble sills, and the matching window/door builders inserted automatically. ' \
                       'Walls built one after another join by themselves: mitred corners, T-junctions, plastered free ends.',
          params: {
            start: { type: :point, default: [0, 0], desc: 'start of the location line, mm' },
            end: { type: :point, default: [5000, 0], desc: 'end point, mm. Exterior is on the RIGHT of start->end' },
            openings: { type: :array, default: [], desc: OPENINGS_DESC,
                        example: [{ 'type' => 'window', 'offset' => 1500, 'width' => 1500, 'height' => 1500, 'sill' => 900 }] },
            name: { type: :string, default: 'W1' }
          }.merge(EnvelopeGeo::WALL_PARAMS)) do |p, ctx|
    a = p[:start]
    b = p[:end]
    d = if p[:join]
          WallJoin.build(ctx, a, b, p, p[:openings], p[:name])
        else
          EnvelopeGeo.build_run(ctx, [[a[0], a[1]], [b[0], b[1]]], false, p, p[:openings], p[:name])
        end
    s = d[:segments].first
    ctx.note("Wall #{p[:name]}: #{s[:length].round} mm long, #{d[:total_thickness].round} mm finished " \
             "(#{d[:layers].map { |l| "#{l[:layer]} #{l[:thickness].round}" }.join(' + ')}), #{p[:height].round} high.")
    ctx.note('Exterior face is on the right of start->end; draw building perimeters counter-clockwise.')
    d
  end

  builder('wall_run',
          category: 'envelope',
          description: 'A polyline of layered walls with clean mitred corners (every layer wraps the corner), open or ' \
                       'closed. Same build-up options as `wall`; each opening names its `segment` (0-based).',
          params: {
            points: { type: :array, required: true, example: [[0, 0], [8000, 0], [8000, 6000], [0, 6000]],
                      desc: '[[x,y],...] mm along the location line; counter-clockwise puts the exterior outside' },
            closed: { type: :boolean, default: true },
            openings: { type: :array, default: [], desc: "#{OPENINGS_DESC}; add segment: index" },
            name: { type: :string, default: 'EW' }
          }.merge(EnvelopeGeo::WALL_PARAMS)) do |p, ctx|
    d = EnvelopeGeo.build_run(ctx, p[:points], p[:closed], p, p[:openings], p[:name])
    ctx.note("Wall run #{p[:name]}: #{d[:segments].size} walls, perimeter #{d[:segments].sum { |s| s[:length] }.round} mm " \
             "on the #{p[:location_line]} line, #{d[:total_thickness].round} mm finished thickness.")
    d
  end

  builder('room_walls',
          category: 'envelope',
          description: 'Four walls around a rectangular room given its INTERIOR (finished) size: walls are drawn ' \
                       'outward from the interior faces with mitred corners; doors/windows per side.',
          params: {
            origin: { type: :point, default: [0, 0, 0], desc: 'interior south-west corner (finished face), mm; z = wall base' },
            length: { type: :number, default: 4000, min: 500, desc: 'interior length along X, mm' },
            width: { type: :number, default: 3500, min: 500, desc: 'interior width along Y, mm' },
            sides: { type: :object, default: { 'south' => [{ 'type' => 'door', 'offset' => 300, 'width' => 900 }],
                                               'north' => [{ 'type' => 'window', 'offset' => 1250, 'width' => 1500 }] },
                     desc: '{south|east|north|west: [opening,...]}; offsets measured from the west end (south/north ' \
                           'walls) or the south end (east/west walls) of the interior face' },
            name: { type: :string, default: 'Room' }
          }.merge(EnvelopeGeo::WALL_PARAMS.reject { |k, _| %i[location_line base_z].include?(k) })) do |p, ctx|
    o = p[:origin]
    l = p[:length]
    w = p[:width]
    p = p.merge(location_line: 'interior_face', base_z: o[2])
    pts = [[o[0], o[1]], [o[0] + l, o[1]], [o[0] + l, o[1] + w], [o[0], o[1] + w]]
    sides = p[:sides] || {}
    unknown = sides.keys.map(&:to_s) - %w[south east north west]
    raise ArgumentError, "room_walls.sides: unknown side(s) #{unknown.join(', ')}" unless unknown.empty?

    ops = []
    { 'south' => [0, l, false], 'east' => [1, w, false], 'north' => [2, l, true], 'west' => [3, w, true] }.each do |side, (seg, len, flip)|
      (sides[side.to_sym] || sides[side] || []).each do |raw|
        s = EnvelopeGeo.sym(raw)
        dflt = s[:type].to_s == 'door' ? 900 : 1200
        width = EnvelopeGeo.num(s[:width], dflt)
        off = EnvelopeGeo.num(s[:offset], (len - width) / 2.0)
        off = len - off - width if flip
        ops << s.merge(segment: seg, offset: off)
      end
    end
    d = EnvelopeGeo.build_run(ctx, pts, true, p, ops, p[:name])
    ctx.note("#{p[:name]}: interior #{l.round} x #{w.round} mm = #{(l * w / 1e6).round(2)} m2; walls " \
             "#{d[:total_thickness].round} mm finished.")
    d
  end

  builder('partition',
          category: 'envelope',
          description: 'Interior partition between two points: gypsum board on 75 mm studs (12.5 board both sides, ' \
                       'rock-wool infill, 100 mm total) or 100/150 mm block plastered both sides; doors via `openings`.',
          params: {
            start: { type: :point, default: [0, 0] },
            end: { type: :point, default: [4000, 0] },
            system: { type: :enum, values: %w[gypsum_75 gypsum_100 block_100 block_150], default: 'gypsum_75' },
            height: { type: :number, default: 3000, min: 100 },
            base_z: { type: :number, default: 0 },
            openings: { type: :array, default: [], desc: OPENINGS_DESC },
            name: { type: :string, default: 'P1' }
          }) do |p, ctx|
    q = EnvelopeGeo::WALL_PARAMS.each_with_object({}) { |(k, s), h| h[k] = s[:default] }
    q.merge!(height: p[:height], base_z: p[:base_z], location_line: 'wall_center', lintel_height: 150, reveal_thickness: 12.5)
    if p[:system].start_with?('gypsum')
      stud = p[:system] == 'gypsum_75' ? 75 : 100
      q.merge!(thickness: stud, core_material: 'insulation_rockwool', exterior_finish: 'plaster',
               exterior_material: 'gypsum_board', exterior_plaster_thickness: 12.5, interior_material: 'gypsum_board',
               interior_plaster_thickness: 12.5)
    else
      q.merge!(thickness: p[:system] == 'block_100' ? 100 : 150, exterior_material: 'plaster_white',
               exterior_plaster_thickness: 15)
    end
    ops = p[:openings].map { |o| EnvelopeGeo.sym(o).merge(lintel: p[:system].start_with?('block')) }
    a = p[:start]
    b = p[:end]
    d = WallJoin.build(ctx, a, b, q, ops, p[:name])
    if p[:system].start_with?('gypsum')
      ctx.note("#{p[:name]}: #{d[:total_thickness]} mm gypsum partition (C-studs at 600 mm c/c with rock wool, " \
               'typical drywall practice); the stud cavity is drawn as one rock-wool layer.')
    end
    d
  end

  builder('parapet_wall',
          category: 'envelope',
          description: 'Roof parapet along a path: block wall plastered both sides with a sloped stone/concrete coping ' \
                       'that overhangs 40 mm each side with drip grooves. Default 1100 mm (guard >= 1070 mm reference).',
          params: {
            points: { type: :array, required: true, example: [[0, 0], [10_000, 0], [10_000, 8000], [0, 8000]],
                      desc: 'parapet centre line [[x,y],...] mm' },
            closed: { type: :boolean, default: true },
            z: { type: :number, default: 6600, desc: 'top of roof slab (parapet base), mm' },
            height: { type: :number, default: 1100, min: 200, desc: 'to top of coping, mm' },
            thickness: { type: :number, default: 200, min: 100, desc: 'block core, mm' },
            exterior_finish: { type: :enum, values: %w[plaster stone none], default: 'plaster' },
            exterior_material: { type: :string, default: nil },
            coping_material: { type: :string, default: 'stone_limestone' },
            coping_thickness: { type: :number, default: 50, min: 20 },
            coping_overhang: { type: :number, default: 40, min: 0 },
            name: { type: :string, default: 'Parapet' }
          }) do |p, ctx|
    q = EnvelopeGeo::WALL_PARAMS.each_with_object({}) { |(k, s), h| h[k] = s[:default] }
    wall_h = p[:height] - p[:coping_thickness]
    raise ArgumentError, 'parapet height must exceed the coping thickness' if wall_h < 50

    q.merge!(height: wall_h, base_z: p[:z], thickness: p[:thickness], exterior_finish: p[:exterior_finish],
             exterior_material: p[:exterior_material], interior_material: 'plaster_cement',
             interior_plaster_thickness: 20, location_line: 'core_center')
    d = EnvelopeGeo.build_run(ctx, p[:points], p[:closed], q, [], p[:name])
    layers = EnvelopeGeo.wall_layers(q)
    shift = EnvelopeGeo.location_shift(layers, 'core_center')
    t_all = EnvelopeGeo.total_thickness(layers)
    # coping: u = right of travel (= exterior). Sloped top falls inward, drips both sides.
    ue = shift + p[:coping_overhang]
    ui = -(t_all - shift) - p[:coping_overhang]
    ct = p[:coping_thickness]
    prof = [[ui, 0], [ui + 25, 0], [ui + 25, 6], [ui + 33, 6], [ui + 33, 0],
            [ue - 33, 0], [ue - 33, 6], [ue - 25, 6], [ue - 25, 0], [ue, 0], [ue, ct], [ui, ct - 15]]
    pts = p[:points].map { |q2| [Float(q2[0]), Float(q2[1]), p[:z] + wall_h] }
    path = if p[:closed]
             m = [(pts[0][0] + pts[1][0]) / 2.0, (pts[0][1] + pts[1][1]) / 2.0, pts[0][2]]
             [m] + pts[1..-1] + [pts[0], m]
           else
             pts
           end
    cg = Geo.group(ctx.entities, name: "#{p[:name]} coping #{ct.round} mm", tag: :walls,
                                 material: p[:coping_material]) do |e|
      Geo.sweep(e, prof, path)
    end
    ctx.track(cg)
    ctx.note("Parapet #{p[:height].round} mm to top of coping. Guard height references: IRC 2021 R312.1.2 >= 914 mm; " \
             'IBC 2021 §1015.3 >= 1067 mm. Local Iraqi/KRG codes govern.')
    ctx.note('Coping slopes toward the roof so water does not stain the facade; drip grooves both sides.')
    d
  end
end
