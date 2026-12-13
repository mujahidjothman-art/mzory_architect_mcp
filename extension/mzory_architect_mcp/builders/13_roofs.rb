# frozen_string_literal: true

module MzoryArchitect
  # Roofs: flat roof build-ups (screed to falls, membrane, insulation, tiles,
  # parapet with coping and drips, outlets/scuppers) and pitched gable/hip roofs.
  module RoofKit
    module_function

    def mid(a, b)
      [(a[0] + b[0]) / 2.0, (a[1] + b[1]) / 2.0]
    end

    # Sweep path along a closed polygon starting mid-way along the first edge
    # (a closed Follow-Me started at a corner leaves an un-mitred seam).
    def closed_path(poly, z)
      m = mid(poly[0], poly[1])
      ([m] + poly[1..-1] + [poly[0]]).map { |x, y| [x, y, z] }
    end

    def inside?(loops, x, y)
      StructKit.scan(loops, y, 0).any? { |a, b| x > a && x < b }
    end

    # Half-round gutter profile (u, v), outer radius ro, wall thickness 3 mm.
    def gutter_profile(ro)
      ri = ro - 3
      outer = (0..8).map { |i| a = Math::PI + Math::PI * i / 8; [ro * Math.cos(a), ro * Math.sin(a)] }
      inner = (0..8).map { |i| a = 2 * Math::PI - Math::PI * i / 8; [ri * Math.cos(a), ri * Math.sin(a)] }
      outer + inner
    end

    # Downpipe from a gutter point back to the wall with a 45° swan neck.
    def downpipe(ents, gp, wp, zg, ground, mat)
      dx = Geo.dist2(gp, wp)
      z1 = zg - 150
      z2 = z1 - dx
      pts = [[gp[0], gp[1], zg], [gp[0], gp[1], z1], [wp[0], wp[1], z2], [wp[0], wp[1], ground + 100]]
      pts.each_cons(2) do |a, b|
        next if StructKit.vlen(StructKit.vsub(b, a)) < 5

        StructKit.rod_part(ents, a, b, 40, mat, 12)
      end
      StructKit.rod_part(ents, [wp[0], wp[1], ground + 100], [wp[0] + 0, wp[1], ground + 30], 45, mat, 12)
    end
  end

  # ===========================================================================
  # Flat roof
  # ===========================================================================
  builder('flat_roof',
          category: 'roofs',
          description: 'Flat roof build-up on an RC roof slab, every layer a solid: screed laid to falls ' \
                       '(one-way or four-way to a central outlet), bituminous waterproofing membrane with ' \
                       'upstand, XPS insulation (inverted or conventional), protection screed, roof tiles or ' \
                       'gravel; parapet with sloped coping and drip grooves; outlets or scuppers with ' \
                       'downpipes. Falls per BS 6229:2018 / IBC 2021 §1507.',
          params: {
            points: { type: :array, default: [], desc: 'roof outline (outer face of parapet) [[x,y],...] mm; empty = rectangle' },
            origin: { type: :point, default: [0, 0, 0] },
            length: { type: :number, default: 12_000, min: 1000 },
            width: { type: :number, default: 10_000, min: 1000 },
            slab_top_z: { type: :number, default: 3200, desc: 'top of structural roof slab, mm' },
            include_slab: { type: :boolean, default: false, desc: 'also draw the RC roof slab' },
            slab_thickness: { type: :number, default: 150, min: 100 },
            system: { type: :enum, values: %w[inverted conventional], default: 'inverted',
                      desc: 'inverted: insulation above the membrane (protects it from Duhok summer heat/UV)' },
            fall_direction: { type: :enum, values: %w[x- x+ y- y+ four_way], default: 'y-',
                              desc: 'edge the water flows to, or four_way to a central outlet' },
            slope_pct: { type: :number, default: 2.0, min: 0.5, max: 10 },
            screed_min: { type: :number, default: 40, min: 20, desc: 'screed at the low point, mm' },
            membrane: { type: :number, default: 4, min: 1, desc: 'bitumen membrane (2 x 2 mm or 1 x 4 mm), mm' },
            insulation: { type: :number, default: 50, min: 0, desc: 'XPS, mm (0 = none)' },
            protection: { type: :number, default: 30, min: 0, desc: 'protection screed over geotextile, mm' },
            finish: { type: :enum, values: %w[tiles gravel none], default: 'tiles' },
            finish_thickness: { type: :number, default: 25, min: 5 },
            parapet: { type: :boolean, default: true },
            parapet_height: { type: :number, default: 1200, min: 200, desc: 'above slab top incl. coping, mm' },
            parapet_thickness: { type: :number, default: 200, min: 100 },
            parapet_material: { type: :string, default: 'plaster_white' },
            coping_material: { type: :string, default: 'stone_limestone' },
            coping_overhang: { type: :number, default: 50, min: 0 },
            upstand: { type: :number, default: 150, min: 100, desc: 'membrane upturn above the finished roof, mm' },
            drain_type: { type: :enum, values: %w[outlet scupper none], default: 'scupper' },
            drains: { type: :integer, default: 0, min: 0, max: 20, desc: '0 = auto (>= 2, ~15 m apart)' },
            ground_z: { type: :number, default: 0, desc: 'ground level for scupper downpipes, mm' },
            mark: { type: :string, default: 'R1' }
          }) do |p, ctx|
    sk = StructKit
    rk = RoofKit
    outline = if p[:points].is_a?(Array) && p[:points].size >= 3
                sk.ccw(p[:points])
              else
                o = p[:origin]
                Geo.rect(o[0], o[1], p[:length], p[:width])
              end
    rect = !(p[:points].is_a?(Array) && p[:points].size >= 3)
    zs = p[:slab_top_z]
    pt_ = p[:parapet] ? p[:parapet_thickness] : 0
    up_t = p[:parapet] ? 4.0 : 0.0
    region = pt_.positive? ? sk.inset(outline, pt_ + up_t) : outline
    x0, y0, x1, y1 = sk.bbox2(region)
    s = p[:slope_pct] / 100.0
    fall = p[:fall_direction]
    if fall == 'four_way' && !rect
      ctx.warn('four_way falls need a rectangle: using y- (one-way) for this polygon.')
      fall = 'y-'
    end
    tmin = p[:screed_min]
    centre = [(x0 + x1) / 2.0, (y0 + y1) / 2.0]
    if fall == 'four_way'
      hmax = tmin + s * [(x1 - x0) / 2.0, (y1 - y0) / 2.0].max
      sfn = lambda do |x, y|
        (x - centre[0]).abs < 1e-6 && (y - centre[1]).abs < 1e-6 ? tmin : hmax
      end
      facets = region.each_with_index.map { |a, i| [a, region[(i + 1) % region.size], centre] }
    else
      sfn = lambda do |x, y|
        dist = case fall
               when 'x-' then x - x0
               when 'x+' then x1 - x
               when 'y+' then y1 - y
               else y - y0
               end
        tmin + s * dist
      end
      facets = [region]
      hmax = tmin + s * (%w[x- x+].include?(fall) ? x1 - x0 : y1 - y0)
    end
    layers = [['Screed to falls', 'screed', nil]]
    if p[:system] == 'inverted'
      layers << ["Waterproofing membrane #{p[:membrane].round} mm", 'waterproofing', p[:membrane]]
      layers << ["XPS insulation #{p[:insulation].round}", 'insulation_xps', p[:insulation]] if p[:insulation].positive?
    else
      layers << ["XPS insulation #{p[:insulation].round}", 'insulation_xps', p[:insulation]] if p[:insulation].positive?
      layers << ["Waterproofing membrane #{p[:membrane].round} mm", 'waterproofing', p[:membrane]]
    end
    layers << ["Protection screed #{p[:protection].round}", 'screed', p[:protection]] if p[:protection].positive?
    case p[:finish]
    when 'tiles' then layers << ["Roof tiles #{p[:finish_thickness].round}", 'roof_tiles_flat', p[:finish_thickness]]
    when 'gravel' then layers << ["Gravel ballast #{p[:finish_thickness].round}", 'gravel', p[:finish_thickness]]
    end
    build_up = layers[1..-1].sum { |l| l[2] }
    top_low = zs + tmin + build_up
    top_high = zs + hmax + build_up
    area = sk.signed_area(region).abs
    n_drains = 0
    g = Geo.group(ctx.entities, name: "Flat roof #{p[:mark]} (#{p[:system]}, falls #{p[:slope_pct]}%)", tag: :roof) do |e|
      if p[:include_slab]
        sk.slab_part(e, outline, zs - p[:slab_thickness], p[:slab_thickness], 'concrete', "RC roof slab #{p[:slab_thickness].round}")
      end
      below = ->(_x, _y) { zs }
      layers.each do |label, mat, th|
        prev = below
        top = th.nil? ? ->(x, y) { zs + sfn.call(x, y) } : ->(x, y) { prev.call(x, y) + th }
        lg = e.add_group
        sk.layer_solid(lg.entities, facets, region, prev, top)
        Geo.style(lg, name: label, material: mat)
        below = top
      end
      if p[:parapet]
        inner_face = sk.inset(outline, pt_)
        wall_h = p[:parapet_height] - 60
        sk.slab_part(e, outline, zs, wall_h, p[:parapet_material], "Parapet #{pt_.round} (block, plastered)", [inner_face])
        sk.slab_part(e, inner_face, zs, hmax + build_up + p[:upstand], 'waterproofing', 'Membrane upstand',
                     [sk.inset(outline, pt_ + up_t)])
        half = pt_ / 2.0 + p[:coping_overhang]
        prof = [[-half, 0], [-half + 15, 0], [-half + 15, 10], [-half + 25, 10], [-half + 25, 0],
                [half - 25, 0], [half - 25, 10], [half - 15, 10], [half - 15, 0], [half, 0], [half, 60], [-half, 45]]
        cg = e.add_group
        centre_line = sk.inset(outline, pt_ / 2.0)
        Geo.sweep(cg.entities, prof, rk.closed_path(centre_line, zs + wall_h), closed: true)
        Geo.style(cg, name: 'Coping with drip grooves (falls inward)', material: p[:coping_material])
      end
      # drains
      dg = e.add_group
      dg.name = 'Roof drainage'
      de = dg.entities
      pts = []
      if fall == 'four_way'
        pts << [centre[0], centre[1], nil]
      elsif p[:drain_type] != 'none'
        along = %w[x- x+].include?(fall) ? [y0, y1] : [x0, x1]
        n = p[:drains].positive? ? p[:drains] : [2, ((along[1] - along[0]) / 15_000.0).ceil + 1].max
        n = 1 if along[1] - along[0] < 4000 && p[:drains].zero?
        Geo.distribute(along[1] - along[0], n, n > 1 ? 600 : 0).each do |u|
          c = along[0] + u
          q = case fall
              when 'x-' then [x0 + 250, c, :w]
              when 'x+' then [x1 - 250, c, :e]
              when 'y+' then [c, y1 - 250, :n]
              else [c, y0 + 250, :s]
              end
          pts << q if rk.inside?([region], q[0], q[1])
        end
      end
      pts.each do |x, y, side|
        ztop = zs + sfn.call(x, y) + build_up
        use_scupper = p[:drain_type] == 'scupper' && side && p[:parapet]
        if use_scupper
          dir = { w: [-1, 0], e: [1, 0], n: [0, 1], s: [0, -1] }[side]
          perp = [-dir[1], dir[0]]
          edge = [x + dir[0] * 250, y + dir[1] * 250] # inner face of parapet/upstand
          len = pt_ + up_t + 150
          a = [edge[0] - perp[0] * 75, edge[1] - perp[1] * 75]
          b = [a[0] + dir[0] * len + perp[0] * 150, a[1] + dir[1] * len + perp[1] * 150]
          bx = [[a[0], b[0]].min, [a[1], b[1]].min, (a[0] - b[0]).abs, (a[1] - b[1]).abs]
          sk.part(de, bx[0], bx[1], ztop - 20, bx[2], bx[3], 100, 'aluminium_dark', 'Scupper spout 150x100')
          tip = [edge[0] + dir[0] * (len - 40), edge[1] + dir[1] * (len - 40)]
          wallp = [edge[0] + dir[0] * (pt_ + up_t + 60), edge[1] + dir[1] * (pt_ + up_t + 60)]
          sk.part(de, tip[0] - 90, tip[1] - 90, ztop - 260, 180, 180, 220, 'aluminium_dark', 'Rainwater hopper head')
          rk.downpipe(de, tip, wallp, ztop - 260, p[:ground_z], 'aluminium_dark')
        else
          gg = de.add_group
          Geo.cylinder(gg.entities, x, y, ztop, 100, 8, segments: 24)
          Geo.style(gg, name: 'Outlet grating Ø200', material: 'stainless')
          dome = de.add_group
          Geo.revolve(dome.entities, [[0, ztop + 8], [70, ztop + 8], [60, ztop + 50], [35, ztop + 75], [0, ztop + 82]], x, y, segments: 16)
          Geo.style(dome, name: 'Dome strainer', material: 'aluminium_dark')
          pg = de.add_group
          Geo.cylinder(pg.entities, x, y, zs - (p[:include_slab] ? p[:slab_thickness] : 150) - 400, 55, ztop - zs + 550, segments: 16)
          Geo.style(pg, name: 'Rainwater pipe Ø110 uPVC (stub)', material: 'upvc_grey')
        end
        n_drains += 1
      end
    end
    ctx.track(g)
    guard = p[:parapet] ? (zs + p[:parapet_height] - top_high).round : 0
    ctx.note("Flat roof #{p[:mark]} (#{p[:system]}): screed #{tmin.round}–#{hmax.round} mm at #{p[:slope_pct]}% (" \
             "#{fall}), build-up over screed #{build_up.round} mm, finished roof #{top_low.round}–#{top_high.round} mm, " \
             "#{n_drains} #{p[:drain_type]}(s), area #{(area / 1e6).round(1)} m².")
    if p[:slope_pct] < 2.0
      ctx.warn("Fall #{p[:slope_pct]}% < 2 % (IBC 2021 §1507 for membranes; BS 6229 design 1:40).")
    end
    if p[:parapet] && guard < 1067
      ctx.warn("Parapet only #{guard} mm above the highest finished roof: an accessible roof needs a 1067 mm guard " \
               '(IBC 2021 §1015.3); 900–1100 mm is common local practice. Raise parapet_height if the roof is used.')
    end
    ctx.warn('Provide an overflow (secondary) scupper for every roof area enclosed by parapets (IPC 2021 §1108).') if p[:parapet]
    { mark: p[:mark], area_m2: (area / 1e6).round(2), screed_m3: (area * (tmin + hmax) / 2 / 1e9).round(2),
      finished_level_low: top_low.round, finished_level_high: top_high.round, drains: n_drains,
      parapet_height_above_finish: guard, id: g.persistent_id }
  end

  # ===========================================================================
  # Pitched roof (gable / hip)
  # ===========================================================================
  builder('pitched_roof',
          category: 'roofs',
          description: 'Gable or hip roof over a rectangle: inclined RC slab or timber rafters + deck, clay ' \
                       'tile covering, eaves and verge overhangs, ridge and hip cap tiles, fascia/barge ' \
                       'boards, half-round gutters with swan-neck downpipes, gable-end walls.',
          params: {
            origin: { type: :point, default: [0, 0, 3200], desc: 'min corner of the outer wall face, z = wall plate / eave level, mm' },
            length: { type: :number, default: 10_000, min: 1000, desc: 'X, mm' },
            width: { type: :number, default: 8000, min: 1000, desc: 'Y, mm' },
            type: { type: :enum, values: %w[gable hip], default: 'gable' },
            pitch: { type: :number, default: 30, min: 10, max: 60, desc: 'degrees' },
            ridge_axis: { type: :enum, values: %w[auto x y], default: 'auto', desc: 'auto = along the longer side' },
            overhang: { type: :number, default: 600, min: 0, desc: 'eaves overhang, mm' },
            verge_overhang: { type: :number, default: 300, min: 0, desc: 'gable-end overhang, mm' },
            structure: { type: :enum, values: %w[rc_slab timber_rafters], default: 'rc_slab' },
            slab_thickness: { type: :number, default: 150, min: 100 },
            rafter: { type: :array, default: [50, 175], desc: '[width, depth] mm' },
            rafter_spacing: { type: :number, default: 600, min: 300 },
            covering: { type: :string, default: 'roof_tile_terracotta' },
            covering_thickness: { type: :number, default: 50, min: 10, desc: 'tiles + battens, mm' },
            ridge_cap: { type: :boolean, default: true },
            fascia: { type: :boolean, default: true },
            gutters: { type: :boolean, default: true },
            gable_walls: { type: :boolean, default: true },
            wall_thickness: { type: :number, default: 200, min: 100 },
            wall_material: { type: :string, default: 'plaster_white' },
            ground_z: { type: :number, default: 0 },
            mark: { type: :string, default: 'PR1' }
          }) do |p, ctx|
    sk = StructKit
    rk = RoofKit
    along_y = p[:ridge_axis] == 'y' || (p[:ridge_axis] == 'auto' && p[:width] > p[:length])
    l, w = along_y ? [p[:width], p[:length]] : [p[:length], p[:width]]
    gable = p[:type] == 'gable'
    tan = Math.tan(Units.deg(p[:pitch]))
    cos = Math.cos(Units.deg(p[:pitch]))
    oe = p[:overhang]
    ox = gable ? p[:verge_overhang] : oe
    xa = -ox
    xb = l + ox
    ya = -oe
    yb = w + oe
    ym = w / 2.0
    ze = 0.0 # local: wall plate
    zref = if gable
             ->(_x, y) { ze + tan * [y, w - y].min }
           else
             ->(x, y) { ze + tan * [x, l - x, y, w - y].min }
           end
    if gable
      facets = [[[xa, ya], [xb, ya], [xb, ym], [xa, ym]], [[xa, ym], [xb, ym], [xb, yb], [xa, yb]]]
      per = [[xa, ya], [xb, ya], [xb, ym], [xb, yb], [xa, yb], [xa, ym]]
    else
      r1 = [w / 2.0, ym]
      r2 = [l - w / 2.0, ym]
      dd = lambda do |poly|
        poly.each_with_index.reject { |q, i| i.positive? && Geo.dist2(q, poly[i - 1]) < 1e-6 }.map(&:first)
      end
      facets = [dd.call([[xa, ya], [xb, ya], r2, r1]), dd.call([[xb, yb], [xa, yb], r1, r2]),
                [[xa, yb], [xa, ya], r1], [[xb, ya], [xb, yb], r2]].reject { |f| f.uniq.size < 3 }
      per = [[xa, ya], [xb, ya], [xb, yb], [xa, yb]]
    end
    timber = p[:structure] == 'timber_rafters'
    rw, rh = p[:rafter].map(&:to_f)
    rh ||= 175
    t_struct = timber ? 22.0 : p[:slab_thickness] # deck or slab, measured normal to slope
    base_off = timber ? rh / cos : 0.0           # deck sits on the rafters
    z_s0 = ->(x, y) { zref.call(x, y) + base_off }
    z_s1 = ->(x, y) { z_s0.call(x, y) + t_struct / cos }
    z_c1 = ->(x, y) { z_s1.call(x, y) + p[:covering_thickness] / cos }
    rise = tan * w / 2.0
    count_rafters = 0
    name = "#{gable ? 'Gable' : 'Hip'} roof #{p[:mark]} #{p[:pitch]}° #{p[:length].round}x#{p[:width].round}"
    g = Geo.group(ctx.entities, name: name, tag: :roof) do |e|
      sg = e.add_group
      sk.layer_solid(sg.entities, facets, per, z_s0, z_s1)
      Geo.style(sg, name: timber ? 'Roof deck 22 mm' : "RC inclined slab #{p[:slab_thickness].round}",
                    material: timber ? 'oak_light' : 'concrete')
      cg = e.add_group
      sk.layer_solid(cg.entities, facets, per, z_s1, z_c1)
      Geo.style(cg, name: "Roof covering (#{p[:covering]})", material: p[:covering])
      if timber
        tg = e.add_group
        tg.name = "Rafters #{rw.round}x#{rh.round} @ #{p[:rafter_spacing].round}"
        te = tg.entities
        ridge_top = zref.call(l / 2.0, ym) + rh / cos
        rb = te.add_group
        rx0 = gable ? xa : w / 2.0
        rx1 = gable ? xb : l - w / 2.0
        if rx1 - rx0 > 10
          Geo.raw_box(rb.entities, rx0, ym - 25, ridge_top - 250, rx1 - rx0, 50, 250)
          Geo.style(rb, name: 'Ridge beam 50x250', material: 'oak')
        end
        rafter = lambda do |a2, b2|
          a3 = [a2[0], a2[1], zref.call(*a2) + rh / cos]
          b3 = [b2[0], b2[1], zref.call(*b2) + rh / cos]
          len = StructKit.vlen(StructKit.vsub(b3, a3))
          next if len < 150

          d = StructKit.defn("Rafter #{rw.round}x#{rh.round} L#{len.round}") do |de|
            Geo.raw_box(de, 0, -rw / 2.0, -rh, len.round, rw, rh)
          end
          StructKit.place_def(te, d, a3, b3, nil, 'oak')
          count_rafters += 1
        end
        n = ((xb - xa) / p[:rafter_spacing]).floor
        (0..n).each do |i|
          x = xa + i * (xb - xa) / n.to_f
          x = [[x, xa + rw / 2].max, xb - rw / 2].min
          if gable
            rafter.call([x, ya], [x, ym - 25])
            rafter.call([x, yb], [x, ym + 25])
          else
            lim = [x - xa, xb - x, ym - ya].min
            rafter.call([x, ya], [x, ya + lim - 10])
            rafter.call([x, yb], [x, yb - lim + 10])
          end
        end
        unless gable
          m = ((yb - ya) / p[:rafter_spacing]).floor
          (1...m).each do |j|
            y = ya + j * (yb - ya) / m.to_f
            lim = [y - ya, yb - y].min
            rafter.call([xa, y], [xa + lim - 10, y])
            rafter.call([xb, y], [xb - lim + 10, y])
          end
          [[xa, ya], [xb, ya], [xb, yb], [xa, yb]].each_with_index do |cpt, i|
            tgt = i.zero? || i == 3 ? r1 : r2
            hd = StructKit.vsub([tgt[0], tgt[1], zref.call(*tgt) + rh / cos], [cpt[0], cpt[1], zref.call(*cpt) + rh / cos])
            hl = StructKit.vlen(hd)
            hdef = StructKit.defn("Hip rafter 50x225 L#{hl.round}") { |de| Geo.raw_box(de, 0, -25, -225, hl.round, 50, 225) }
            StructKit.place_def(te, hdef, [cpt[0], cpt[1], zref.call(*cpt) + rh / cos],
                                [tgt[0], tgt[1], zref.call(*tgt) + rh / cos], nil, 'oak')
          end
        end
      end
      if p[:ridge_cap]
        rcg = e.add_group
        rcg.name = 'Ridge / hip cap tiles'
        lines = if gable
                  [[[xa, ym], [xb, ym]]]
                else
                  ls = [[[xa, ya], r1], [[xa, yb], r1], [[xb, ya], r2], [[xb, yb], r2]]
                  ls << [r1, r2] if Geo.dist2(r1, r2) > 10
                  ls
                end
        lines.each do |a2, b2|
          a3 = [a2[0], a2[1], z_c1.call(*a2) - 40]
          b3 = [b2[0], b2[1], z_c1.call(*b2) - 40]
          StructKit.rod_part(rcg.entities, a3, b3, 110, p[:covering], 16)
        end
      end
      eave_lines = if gable
                     [[[xa, ya], [xb, ya]], [[xb, yb], [xa, yb]]]
                   else
                     [[[xa, ya], [xb, ya]], [[xb, ya], [xb, yb]], [[xb, yb], [xa, yb]], [[xa, yb], [xa, ya]]]
                   end
      if p[:fascia]
        fg = e.add_group
        fg.name = 'Fascia and barge boards'
        fmat = timber ? 'wood_painted_white' : 'concrete_fair_face'
        eave_lines.each do |a2, b2|
          zb = z_s0.call(*a2) - (timber ? 0 : 60)
          zt = z_s1.call(*a2)
          d = [b2[0] - a2[0], b2[1] - a2[1]]
          ln = Math.hypot(*d)
          u = [d[0] / ln, d[1] / ln]
          outn = [u[1], -u[0]]
          q = [[a2[0] - u[0] * 25, a2[1] - u[1] * 25], [b2[0] + u[0] * 25, b2[1] + u[1] * 25]]
          q += [[q[1][0] + outn[0] * 25, q[1][1] + outn[1] * 25], [q[0][0] + outn[0] * 25, q[0][1] + outn[1] * 25]]
          sk.slab_part(fg.entities, sk.ccw(q), zb - (timber ? 40 : 0), zt - zb + (timber ? 40 : 0), fmat, 'Fascia')
        end
        if gable
          [[xa - 25, 'west'], [xb, 'east']].each do |xx, side|
            poly = [[ya, z_s0.call(xa, ya) - 60], [ym, z_s0.call(xa, ym) - 60], [yb, z_s0.call(xa, yb) - 60],
                    [yb, z_s1.call(xa, yb)], [ym, z_s1.call(xa, ym)], [ya, z_s1.call(xa, ya)]]
            bg = fg.entities.add_group
            Geo.yz_extrude(bg.entities, poly, 25, xx)
            Geo.style(bg, name: "Barge board #{side}", material: fmat)
          end
        end
      end
      if p[:gutters]
        gg = e.add_group
        gg.name = 'Gutters and downpipes'
        prof = rk.gutter_profile(62)
        zg = z_s0.call(xa, ya) - (timber ? 30 : 70)
        off = 25 + 62
        if gable
          [[ya - off, -1], [yb + off, 1]].each do |yy, sgn|
            gs = gg.entities.add_group
            Geo.sweep(gs.entities, prof, [[xa, yy, zg], [xb, yy, zg]])
            Geo.style(gs, name: 'Half-round gutter Ø125', material: 'aluminium_dark')
            [[xa + 150, 0 + 60], [xb - 150, l - 60]].each do |gx, wx|
              rk.downpipe(gg.entities, [gx, yy], [wx, sgn.negative? ? -60 : w + 60], zg - 40, p[:ground_z] - p[:origin][2], 'aluminium_dark')
            end
          end
        else
          ring = sk.offset_closed(sk.ccw(per), -off)
          gs = gg.entities.add_group
          Geo.sweep(gs.entities, prof, rk.closed_path(ring, zg), closed: true)
          Geo.style(gs, name: 'Half-round gutter Ø125', material: 'aluminium_dark')
          ring.zip([[-60, -60], [l + 60, -60], [l + 60, w + 60], [-60, w + 60]]).each do |gp, wp|
            inward = [gp[0] + (wp[0] <=> gp[0]) * 150, gp[1]]
            rk.downpipe(gg.entities, inward, wp, zg - 40, p[:ground_z] - p[:origin][2], 'aluminium_dark')
          end
        end
      end
      if gable && p[:gable_walls]
        tw = p[:wall_thickness]
        tri = [[0, ze], [w, ze], [w / 2.0, ze + rise]]
        [0, l - tw].each_with_index do |xx, i|
          wg = e.add_group
          Geo.yz_extrude(wg.entities, tri, tw, xx)
          Geo.style(wg, name: "Gable wall #{i.zero? ? 'start' : 'end'}", material: p[:wall_material])
        end
      end
    end
    if along_y
      Geo.place(g, [p[:origin][0] + p[:length], p[:origin][1], p[:origin][2]], 90)
    else
      Geo.place(g, p[:origin], 0)
    end
    ctx.track(g)
    ridge_z = p[:origin][2] + rise + (base_off + t_struct / cos + p[:covering_thickness] / cos)
    ctx.note("#{name}: rise #{rise.round} mm, ridge top ≈ #{ridge_z.round} mm, overhang #{oe.round} mm, " \
             "#{timber ? "#{count_rafters} rafters" : "RC slab #{p[:slab_thickness].round}"}, covering #{p[:covering]}.")
    if p[:pitch] < 17.5 && p[:covering].to_s.include?('tile')
      ctx.warn('Clay/concrete interlocking tiles usually need >= 17.5–22.5° pitch (check the tile maker); ' \
               'IBC 2021 §1507.3.2 sets 2.5:12 minimum with underlayment.')
    end
    { mark: p[:mark], rise: rise.round, ridge_level: ridge_z.round,
      roof_area_m2: ((xb - xa) * (yb - ya) / cos / 1e6).round(2), rafters: count_rafters, id: g.persistent_id }
  end
end
