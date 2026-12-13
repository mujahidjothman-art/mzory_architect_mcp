# frozen_string_literal: true

module MzoryArchitect
  # Structural frame: RC columns, beams, suspended slabs and ground-bearing slabs.
  # Helpers live in StructKit (builders/10_foundations.rb).

  # ===========================================================================
  # Column
  # ===========================================================================
  builder('column',
          category: 'structure',
          description: 'Reinforced-concrete column, rectangular (with optional 20 mm chamfered arrises) or ' \
                       'circular, from a base level to a top level; optional visible longitudinal bars and ' \
                       'ties/hoops with closer spacing at both ends (typical seismic detailing).',
          params: {
            origin: { type: :point, default: [0, 0, 0], desc: 'column centre (x, y) and base level z (top of slab/neck), mm' },
            height: { type: :number, default: 3000, min: 300, desc: 'mm (base to underside of beam/top of slab)' },
            shape: { type: :enum, values: %w[rectangular circular], default: 'rectangular' },
            size: { type: :array, default: [300, 400], desc: '[x, y] mm (rectangular)' },
            diameter: { type: :number, default: 400, min: 150, desc: 'mm (circular)' },
            chamfer: { type: :number, default: 20, min: 0, max: 60, desc: 'arris chamfer, mm (rectangular)' },
            rotation: { type: :number, default: 0 },
            material: { type: :string, default: 'concrete_fair_face' },
            show_rebar: { type: :boolean, default: false },
            bars: { type: :integer, default: 8, min: 4, max: 32 },
            bar_dia: { type: :number, default: 16, min: 10, max: 40 },
            tie_dia: { type: :number, default: 10, min: 6 },
            tie_spacing: { type: :number, default: 150, min: 50 },
            cover: { type: :number, default: 40, min: 20, desc: 'clear cover to ties, mm (ACI 318-19 Table 20.5.1.3.1: 40 mm columns)' },
            lap_above: { type: :boolean, default: false, desc: 'extend bars above the top by the lap length (50 db)' },
            mark: { type: :string, default: 'C1' }
          }) do |p, ctx|
    sk = StructKit
    h = p[:height]
    circ = p[:shape] == 'circular'
    sx, sy = circ ? [p[:diameter], p[:diameter]] : p[:size].map(&:to_f)
    sy ||= sx
    c = p[:cover]
    d = p[:bar_dia]
    td = p[:tie_dia]
    kg = 0.0
    label = circ ? "Ø#{p[:diameter].round}" : "#{sx.round}x#{sy.round}"
    name = "Column #{p[:mark]} #{label}"
    g = Geo.group(ctx.entities, name: name, tag: :structure) do |e|
      cg = e.add_group
      if circ
        Geo.cylinder(cg.entities, 0, 0, 0, sx / 2.0, h, segments: 32)
      else
        ch = [p[:chamfer], [sx, sy].min / 4.0].min
        poly = if ch > 0.5
                 [[-sx / 2 + ch, -sy / 2], [sx / 2 - ch, -sy / 2], [sx / 2, -sy / 2 + ch], [sx / 2, sy / 2 - ch],
                  [sx / 2 - ch, sy / 2], [-sx / 2 + ch, sy / 2], [-sx / 2, sy / 2 - ch], [-sx / 2, -sy / 2 + ch]]
               else
                 Geo.rect(-sx / 2, -sy / 2, sx, sy)
               end
        Geo.extrude_up(cg.entities, poly, h)
      end
      Geo.style(cg, name: "Concrete #{label}", material: p[:material])
      if p[:show_rebar]
        rg = e.add_group
        rg.name = 'Reinforcement'
        re = rg.entities
        top = h + (p[:lap_above] ? 50 * d : -c)
        inset = c + td + d / 2.0
        pts = if circ
                rr = sx / 2.0 - inset
                n = [p[:bars], 6].max
                (0...n).map { |i| [rr * Math.cos(2 * Math::PI * i / n), rr * Math.sin(2 * Math::PI * i / n)] }
              else
                sk.perimeter_bars(sx - 2 * inset, sy - 2 * inset, p[:bars])
              end
        pts.each do |x, y|
          sk.bar(re, [x, y, c], [x, y, top], d)
          kg += sk.kg(d, top - c)
        end
        tdef = if circ
                 sk.hoop_def(sx - 2 * (c + td / 2.0), td)
               else
                 sk.tie_def(sy - 2 * c - td, sx - 2 * c - td, td)
               end
        lo = [h / 6.0, [sx, sy].max, 450].max
        zs = []
        z = 50.0
        while z < h - 50
          zs << z
          z += (z < lo || z > h - lo) ? p[:tie_spacing] / 2.0 : p[:tie_spacing]
        end
        zs.each do |zz|
          sk.place_def(re, tdef, [0, 0, zz], [0, 0, zz + 10])
          kg += sk.kg(td, circ ? Math::PI * sx : 2 * (sx + sy))
        end
      end
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.track(g)
    ctx.note("#{name}: base #{p[:origin][2].round} mm, height #{h.round} mm" +
             (p[:show_rebar] ? ", #{p[:bars]} T#{d.round}, ties T#{td.round}@#{p[:tie_spacing].round} (½ spacing at ends)" : ''))
    if [sx, sy].min < 300
      ctx.warn('Column side < 300 mm: below the ACI 318-19 §18.7.2.1 minimum for special moment frames ' \
               '(Kurdistan is seismic; engineer to confirm the system).')
    end
    { mark: p[:mark], size: [sx, sy, h], concrete_m3: ((circ ? Math::PI * sx**2 / 4 : sx * sy) * h / 1e9).round(3),
      rebar_kg: kg.round(1), id: g.persistent_id }
  end

  # ===========================================================================
  # Beam
  # ===========================================================================
  builder('beam',
          category: 'structure',
          description: 'RC floor/roof beam between two plan points with its TOP at a level (usually the top ' \
                       'of slab). Depth auto from ACI 318-19 Table 9.3.1.1 when depth = 0. Optional bars ' \
                       'and stirrups; trims stop it at column faces.',
          params: {
            start: { type: :point, default: [0, 0, 0], desc: 'start (x, y), mm' },
            end: { type: :point, default: [5000, 0, 0], desc: 'end (x, y), mm' },
            top_z: { type: :number, default: 3200, desc: 'top of beam (= top of slab), mm' },
            width: { type: :number, default: 250, min: 150 },
            depth: { type: :number, default: 0, min: 0, desc: 'total depth incl. slab, mm (0 = from beam_depth)' },
            support: { type: :enum, values: %w[simply_supported one_end_continuous both_ends_continuous cantilever],
                       default: 'one_end_continuous', desc: 'for auto depth' },
            trim_start: { type: :number, default: 0, min: 0, desc: 'e.g. half the column size, mm' },
            trim_end: { type: :number, default: 0, min: 0 },
            material: { type: :string, default: 'concrete_fair_face' },
            cover: { type: :number, default: 40, min: 20 },
            show_rebar: { type: :boolean, default: false },
            top_bars: { type: :integer, default: 2, min: 2, max: 8 },
            bottom_bars: { type: :integer, default: 3, min: 2, max: 8 },
            bar_dia: { type: :number, default: 16, min: 10 },
            stirrup_dia: { type: :number, default: 10, min: 6 },
            stirrup_spacing: { type: :number, default: 150, min: 50 },
            mark: { type: :string, default: 'B1' }
          }) do |p, ctx|
    q = p.dup
    if q[:depth].to_f <= 0
      span = Geo.dist2(p[:start], p[:end])
      r = ctx.calc('beam_depth', span: [span, 500].max, support: p[:support], wall_thickness: p[:width])
      q[:depth] = r[:result][:depth]
      ctx.note("Beam depth #{q[:depth]} mm from ACI 318-19 Table 9.3.1.1 (#{r[:result][:rule]}).")
    end
    q[:blinding] = 0
    StructKit.linear_member(q, ctx, 'Beam', :structure)
  end

  # ===========================================================================
  # Suspended slab
  # ===========================================================================
  builder('slab',
          category: 'structure',
          description: 'RC suspended slab over a rectangle or polygon at a top level, with openings ' \
                       '(stairs, shafts) as true holes, optional drop panels, optional plaster soffit and ' \
                       'visible bottom/top meshes clipped around openings. Thickness auto from ACI 318-19 ' \
                       'Tables 7.3.1.1 / 8.3.1.1 when 0.',
          params: {
            points: { type: :array, default: [], desc: 'plan polygon [[x,y],...] mm; empty = rectangle' },
            origin: { type: :point, default: [0, 0, 0], desc: 'rectangle min corner (x, y), mm' },
            length: { type: :number, default: 6000, min: 300 },
            width: { type: :number, default: 5000, min: 300 },
            top_z: { type: :number, default: 3200, desc: 'top of structural slab, mm' },
            thickness: { type: :number, default: 150, min: 0, desc: 'mm (0 = auto)' },
            system: { type: :enum, values: %w[one_way two_way_flat two_way_beams], default: 'two_way_beams',
                      desc: 'for auto thickness' },
            span: { type: :number, default: 0, min: 0, desc: 'span for auto thickness, mm (0 = shorter side)' },
            openings: { type: :array, default: [], desc: '[[x, y, w, d], ...] rectangular holes (plan, mm)' },
            drop_panels: { type: :array, default: [], desc: '[[x, y], ...] column centres for drop panels' },
            drop_size: { type: :number, default: 1800, min: 600 },
            drop_depth: { type: :number, default: 100, min: 50, desc: 'below the slab soffit, mm' },
            material: { type: :string, default: 'concrete' },
            soffit_plaster: { type: :number, default: 0, min: 0, desc: 'plaster under the slab, mm (0 = none)' },
            show_rebar: { type: :boolean, default: false },
            bar_dia: { type: :number, default: 12, min: 8 },
            bar_spacing: { type: :number, default: 200, min: 75 },
            top_mesh: { type: :boolean, default: true, desc: 'top mesh as well (with show_rebar)' },
            cover: { type: :number, default: 20, min: 15, desc: 'mm (ACI 318-19 Table 20.5.1.3.1: 20 mm slabs not exposed)' },
            mark: { type: :string, default: 'S1' }
          }) do |p, ctx|
    sk = StructKit
    poly = if p[:points].is_a?(Array) && p[:points].size >= 3
             sk.ccw(p[:points])
           else
             o = p[:origin]
             Geo.rect(o[0], o[1], p[:length], p[:width])
           end
    x0, y0, x1, y1 = sk.bbox2(poly)
    t = p[:thickness]
    if t <= 0
      span = p[:span].positive? ? p[:span] : [x1 - x0, y1 - y0].min
      r = ctx.calc('slab_thickness', span: span, system: p[:system],
                                     support: 'both_ends_continuous', drop_panels: !p[:drop_panels].empty?)
      t = r[:result][:recommended]
      ctx.note("Slab thickness #{t} mm from #{r[:checks].first[:source]} (#{r[:result][:rule]}).")
    end
    holes = p[:openings].map do |op|
      raise ArgumentError, "slab: opening must be [x, y, w, d], got #{op.inspect}" unless op.is_a?(Array) && op.size == 4

      sk.ccw(Geo.rect(*op.map(&:to_f)))
    end
    z0 = p[:top_z] - t
    kg = 0.0
    area = sk.signed_area(poly).abs - holes.sum { |hl| sk.signed_area(hl).abs }
    g = Geo.group(ctx.entities, name: "Slab #{p[:mark]} t=#{t.round}", tag: :structure) do |e|
      sk.slab_part(e, poly, z0, t, p[:material], "RC slab #{t.round}", holes)
      p[:drop_panels].each_with_index do |(cx, cy), i|
        ds = p[:drop_size]
        sk.part(e, cx - ds / 2.0, cy - ds / 2.0, z0 - p[:drop_depth], ds, ds, p[:drop_depth], p[:material], "Drop panel #{i + 1}")
      end
      if p[:soffit_plaster].positive?
        sk.slab_part(e, poly, z0 - p[:soffit_plaster], p[:soffit_plaster], 'plaster_white', 'Soffit plaster', holes)
      end
      if p[:show_rebar]
        rg = e.add_group
        rg.name = 'Reinforcement'
        re = rg.entities
        d = p[:bar_dia]
        c = p[:cover]
        clip = [sk.inset(poly, c)] + holes.map { |hl| sk.offset_closed(hl, -c) }
        layers = [[z0 + c + d / 2.0, 0], [z0 + c + 1.5 * d, 1]]
        layers += [[p[:top_z] - c - 1.5 * d, 1], [p[:top_z] - c - d / 2.0, 0]] if p[:top_mesh] && t >= 120
        layers.each do |z, axis|
          lo, hi = axis.zero? ? [y0 + c, y1 - c] : [x0 + c, x1 - c]
          n = ((hi - lo) / p[:bar_spacing]).floor + 1
          Geo.distribute(hi - lo, n).each do |s|
            cc = [[lo + s, lo + 1].max, hi - 1].min
            sk.scan(clip, cc, axis).each do |u0, u1|
              a = axis.zero? ? [u0, cc, z] : [cc, u0, z]
              b = axis.zero? ? [u1, cc, z] : [cc, u1, z]
              sk.bar(re, a, b, d)
              kg += sk.kg(d, u1 - u0)
            end
          end
        end
      end
    end
    ctx.track(g)
    ctx.note("Slab #{p[:mark]}: #{(area / 1e6).round(2)} m² net, #{t.round} mm, top #{p[:top_z].round} mm, " \
             "#{holes.size} opening(s).")
    ctx.warn('Trim openings > 300 mm with extra bars around the hole (engineer\'s detail).') unless holes.empty?
    { mark: p[:mark], thickness: t, area_m2: (area / 1e6).round(2), concrete_m3: (area * t / 1e9).round(3),
      rebar_kg: kg.round(1), id: g.persistent_id }
  end

  # ===========================================================================
  # Ground-bearing floor slab
  # ===========================================================================
  builder('ground_floor_slab',
          category: 'structure',
          description: 'Ground-bearing floor build-up exactly as built: compacted hardcore/gravel sub-base, ' \
                       'sand blinding, polyethylene DPM, optional XPS, RC slab with mesh, optional screed; ' \
                       'over a rectangle or polygon, top of slab just below FFL to leave room for finishes.',
          params: {
            points: { type: :array, default: [], desc: 'plan polygon [[x,y],...] mm; empty = rectangle' },
            origin: { type: :point, default: [0, 0, 0] },
            length: { type: :number, default: 10_000, min: 500 },
            width: { type: :number, default: 8000, min: 500 },
            top_z: { type: :number, default: -100, desc: 'top of concrete slab, mm (FFL 0 minus screed + tiles)' },
            slab: { type: :number, default: 120, min: 75 },
            hardcore: { type: :number, default: 200, min: 0, desc: 'compacted gravel/hardcore, mm' },
            sand: { type: :number, default: 50, min: 0, desc: 'sand blinding, mm' },
            dpm: { type: :boolean, default: true, desc: 'polyethylene 0.25 mm (drawn 2 mm)' },
            insulation: { type: :number, default: 0, min: 0, desc: 'XPS, mm' },
            screed: { type: :number, default: 0, min: 0, desc: 'cement screed on top, mm' },
            show_mesh: { type: :boolean, default: false, desc: 'T8@200 mesh 40 mm below top' },
            mark: { type: :string, default: 'GS1' }
          }) do |p, ctx|
    sk = StructKit
    poly = if p[:points].is_a?(Array) && p[:points].size >= 3
             sk.ccw(p[:points])
           else
             o = p[:origin]
             Geo.rect(o[0], o[1], p[:length], p[:width])
           end
    area = sk.signed_area(poly).abs
    zs = p[:top_z] - p[:slab]
    layers = []
    g = Geo.group(ctx.entities, name: "Ground floor slab #{p[:mark]}", tag: :structure) do |e|
      z = zs
      if p[:insulation].positive?
        z -= p[:insulation]
        sk.slab_part(e, poly, z, p[:insulation], 'insulation_xps', "XPS #{p[:insulation].round}")
        layers << "XPS #{p[:insulation].round}"
      end
      if p[:dpm]
        z -= 2
        sk.slab_part(e, poly, z, 2, 'polyethylene_sheet', 'DPM polyethylene')
        layers << 'polyethylene DPM'
      end
      if p[:sand].positive?
        z -= p[:sand]
        sk.slab_part(e, poly, z, p[:sand], 'sand', "Sand blinding #{p[:sand].round}")
        layers << "sand #{p[:sand].round}"
      end
      if p[:hardcore].positive?
        z -= p[:hardcore]
        sk.slab_part(e, poly, z, p[:hardcore], 'gravel', "Compacted hardcore #{p[:hardcore].round}")
        layers << "hardcore #{p[:hardcore].round}"
      end
      sk.slab_part(e, poly, zs, p[:slab], 'concrete', "Ground slab #{p[:slab].round}")
      if p[:screed].positive?
        sk.slab_part(e, poly, p[:top_z], p[:screed], 'screed', "Screed #{p[:screed].round}")
      end
      if p[:show_mesh]
        rg = e.add_group
        rg.name = 'Mesh T8@200'
        clip = [sk.inset(poly, 40)]
        x0, y0, x1, y1 = sk.bbox2(clip[0])
        [[p[:top_z] - 40 - 4, 0], [p[:top_z] - 40 - 12, 1]].each do |zz, axis|
          lo, hi = axis.zero? ? [y0, y1] : [x0, x1]
          Geo.distribute(hi - lo, ((hi - lo) / 200).floor + 1).each do |s|
            cc = [[lo + s, lo + 1].max, hi - 1].min
            sk.scan(clip, cc, axis).each do |u0, u1|
              a = axis.zero? ? [u0, cc, zz] : [cc, u0, zz]
              b = axis.zero? ? [u1, cc, zz] : [cc, u1, zz]
              sk.bar(rg.entities, a, b, 8)
            end
          end
        end
      end
    end
    ctx.track(g)
    ctx.note("Ground slab #{p[:mark]} (top→bottom): #{p[:screed].positive? ? "screed #{p[:screed].round}, " : ''}" \
             "RC #{p[:slab].round}, #{layers.join(', ')}; top of slab #{p[:top_z].round} mm.")
    { mark: p[:mark], area_m2: (area / 1e6).round(2), concrete_m3: (area * p[:slab] / 1e9).round(3),
      hardcore_m3: (area * p[:hardcore] / 1e9).round(3), id: g.persistent_id }
  end
end
