# frozen_string_literal: true

module MzoryArchitect
  # Places a relief mesh made by the Architectural Ornamentation Engine (MCP tool ornament_generate) in the model:
  # one component definition per ornament (so repeats cost nothing), soft / smooth edges, on a wall, ceiling or
  # column, optionally repeated as a frieze. Vertices are [x, y, z] mm with the relief toward -Y.
  module ReliefMeshKit
    module_function

    def definition(model, name, verts, tris, mat)
      old = model.definitions[name]
      return old if old && old.entities.length.positive?

      d = old || model.definitions.add(name)
      pm = Geom::PolygonMesh.new(verts.size, tris.size)
      idx = verts.map { |v| pm.add_point(Units.pt(v[0].to_f, v[1].to_f, v[2].to_f)) }
      tris.each do |t|
        a, b, c = t.map(&:to_i)
        next if [a, b, c].uniq.size < 3 || [a, b, c].max >= idx.size

        pm.add_polygon(idx[a], idx[b], idx[c])
      end
      d.entities.add_faces_from_mesh(pm, 12, mat)
      d
    end
  end

  AO_TAGS = { 'facade' => :facade, 'ceiling' => :ceilings, 'interior' => :decor, 'column' => :facade }.freeze

  builder('relief_mesh',
          category: 'facade',
          description: 'Place a relief made by the ornament engine (MCP tool ornament_generate fills `vertices` and ' \
                       '`triangles`; you normally call ornament_generate, not this). One component per ornament, smooth ' \
                       'edges, on a wall (relief toward -Y), a ceiling (hangs down from z) or a column shaft, optional ' \
                       'frieze repeat. Origin = ornament centre on the surface.',
          params: {
            component_id: { type: :string, default: 'AO-RELIEF' },
            vertices: { type: :array, default: [], desc: '[[x, y, z], ...] mm' },
            triangles: { type: :array, default: [], desc: '[[a, b, c], ...] vertex indices' },
            material: { type: :string, default: 'stucco_ornament' },
            surface: { type: :enum, values: %w[wall ceiling column], default: 'wall' },
            column_diameter: { type: :number, default: 400, min: 50 },
            origin: { type: :point, default: [0, 0, 2400] },
            rotation: { type: :number, default: 0 },
            repeat: { type: :array, default: [1, 0], desc: '[count, spacing mm] along X' },
            tag: { type: :enum, values: AO_TAGS.keys, default: 'facade' }
          }) do |p, ctx|
    verts = p[:vertices]
    tris = p[:triangles]
    if verts.size < 3 || tris.empty?
      ctx.warn('relief_mesh: no mesh given - call the MCP tool ornament_generate, it fills vertices and triangles.')
      next({ placed: 0 })
    end
    raise ArgumentError, 'relief_mesh: more than 120000 triangles - lower the detail' if tris.size > 120_000

    xs = verts.map { |v| v[0].to_f }
    zs = verts.map { |v| v[2].to_f }
    cx = (xs.min + xs.max) / 2.0
    cz = (zs.min + zs.max) / 2.0
    centred = verts.map { |v| [v[0].to_f - cx, v[1].to_f, v[2].to_f - cz] }
    model = ctx.model
    name = "AO #{p[:component_id]}"
    defn = ReliefMeshKit.definition(model, name, centred, tris, ctx.mat(p[:material]))
    n = [p[:repeat][0].to_i, 1].max
    gap = p[:repeat][1].to_f.positive? ? p[:repeat][1].to_f : (xs.max - xs.min) * 1.5
    g = Geo.group(ctx.entities, name: "#{p[:component_id]}#{n > 1 ? " x#{n}" : ''}", tag: AO_TAGS[p[:tag]])
    x0 = -(n - 1) * gap / 2.0
    n.times do |i|
      inst = g.entities.add_instance(defn, Geom::Transformation.translation(Geom::Vector3d.new(Units.mm(x0 + i * gap), 0, 0)))
      Geo.style(inst, material: p[:material])
    end
    case p[:surface]
    when 'ceiling'
      g.transform!(Geom::Transformation.rotation(Geo::ORIGIN, Geo::X_AXIS, Units.deg(90)))
    when 'column'
      g.transform!(Geom::Transformation.translation(Geom::Vector3d.new(0, Units.mm(-p[:column_diameter] / 2.0), 0)))
      w = xs.max - xs.min
      ctx.warn("#{w.round} mm flat relief on a #{p[:column_diameter].round} mm shaft: keep <= 60 % of the diameter.") if w > 0.6 * p[:column_diameter]
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.note(format('%s: %d triangles in one component, %d placed; %.0f x %.0f mm.', name, tris.size, n,
                    xs.max - xs.min, zs.max - zs.min))
    ctx.track(g)
  end
end
