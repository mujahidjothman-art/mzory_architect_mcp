# frozen_string_literal: true

module MzoryArchitect
  # Soft, rounded geometry for realistic furniture: boxes with rounded edges
  # and corners (tabletops, upholstered blocks, cushions with a pillow puff),
  # made as one smoothed polygon mesh. Technique (rounded mesh + soften by
  # angle) adapted from the furniture generator of 2ez4gcx/sketchup-mcp (MIT).
  module SoftKit
    module_function

    # Sample positions along one axis from -h to +h, dense inside the rounded
    # band of radius r at both ends.
    def samples(h, r, m, inner = 3)
      band = (0..m).map { |k| -h + r * (1 - Math.cos(Math::PI / 2 * k / m)) }
      flat = (1...(inner + 1)).map { |k| -(h - r) + 2 * (h - r) * k / (inner + 1) }
      (band + flat + band.reverse.map { |v| -v }).uniq { |v| v.round(6) }
    end

    # Push a point of the half-size cube (hx, hy, hz) onto the rounded box.
    def round_point(v, half, r)
      q = v.each_with_index.map { |c, i| c.clamp(-(half[i] - r), half[i] - r) }
      d = v.each_with_index.map { |c, i| c - q[i] }
      len = Math.sqrt(d.sum { |c| c * c })
      return v if len < 1e-9

      q.each_with_index.map { |c, i| c + d[i] / len * r }
    end

    # Vertices and quads ([[x,y,z]...], [[i,j,k,l]...]) of a rounded box centred on 0.
    def rounded_box(hx, hy, hz, r, m, bulge = 0.0)
      half = [hx, hy, hz]
      ax = [samples(hx, r, m), samples(hy, r, m), samples(hz, r, m)]
      verts = []
      quads = []
      key = {}
      add = lambda do |p|
        k = p.map { |c| c.round(4) }
        key[k] ||= (verts << p; verts.size - 1)
      end
      [0, 1, 2].each do |n|
        u, w = [0, 1, 2] - [n]
        [-1, 1].each do |sgn|
          grid = ax[u].map do |a|
            ax[w].map do |b|
              p = [0, 0, 0]
              p[n] = sgn * half[n]
              p[u] = a
              p[w] = b
              q = round_point(p, half, r)
              if n == 2 && bulge.positive?
                f = (1 - (a / hx)**2) * (1 - (b / hy)**2)
                q[2] += sgn * bulge * hz * [f, 0].max
              end
              add.call(q)
            end
          end
          (grid.size - 1).times do |i|
            (grid[0].size - 1).times do |j|
              a = grid[i][j]
              b = grid[i + 1][j]
              c = grid[i + 1][j + 1]
              d = grid[i][j + 1]
              # outward winding: flip on the negative side and for the y-normal faces
              quad = (sgn.positive? ^ (n == 1)) ? [a, b, c, d] : [a, d, c, b]
              quads << quad unless quad.uniq.size < 3
            end
          end
        end
      end
      [verts, quads]
    end
  end

  builder('rounded_box',
          category: 'furniture',
          description: 'A box with truly rounded edges and corners as one smooth mesh - for upholstered sofa blocks, ' \
                       'seat and back cushions (with an optional pillow puff), rounded table tops, ottomans and ' \
                       'mattresses - so soft furniture stops looking like sharp boxes. origin = min corner.',
          params: {
            origin: { type: :point, default: [0, 0, 0], desc: 'min corner, mm' },
            size: { type: :array, default: [800, 800, 180], desc: '[width x, depth y, height z] mm' },
            radius: { type: :number, default: 40, min: 2, desc: 'edge radius, mm (cushions 30-60, tops 3-10)' },
            segments: { type: :integer, default: 4, min: 1, max: 8, desc: 'steps across each rounded edge' },
            bulge: { type: :number, default: 0, min: 0, max: 0.5, desc: 'pillow puff of top and bottom (0.1-0.25 cushions)' },
            rotation: { type: :number, default: 0 },
            material: { type: :string, default: 'fabric_linen' },
            tag: { type: :string, default: 'furniture' },
            name: { type: :string, default: 'Rounded box' }
          }) do |p, ctx|
    w, d, h = p[:size].map(&:to_f)
    raise ArgumentError, 'size needs three positive numbers' unless [w, d, h].all?(&:positive?)

    r = [p[:radius], w / 2.0 - 1, d / 2.0 - 1, h / 2.0 - 1].min
    ctx.warn("radius reduced to #{r.round} mm to fit the box") if r < p[:radius] - 0.5
    verts, quads = SoftKit.rounded_box(w / 2.0, d / 2.0, h / 2.0, r, p[:segments], p[:bulge])
    tag = Tags::STANDARD.key?(p[:tag].to_sym) ? p[:tag].to_sym : p[:tag]
    g = Geo.group(ctx.entities, name: format('%s %dx%dx%d r%d', p[:name], w.round, d.round, h.round, r.round), tag: tag) do |e|
      pm = Geom::PolygonMesh.new(verts.size, quads.size * 2)
      idx = verts.map { |v| pm.add_point(Units.pt(v[0] + w / 2.0, v[1] + d / 2.0, v[2] + h / 2.0)) }
      quads.each do |a, b, c, q|
        pm.add_polygon(idx[a], idx[b], idx[c])
        pm.add_polygon(idx[a], idx[c], idx[q])
      end
      e.add_faces_from_mesh(pm, 12) # 12 = soften + smooth the mesh edges; faces take the group material
      e.grep(Sketchup::Edge).each do |ed|
        fs = ed.faces
        next unless fs.size == 2 && fs[0].normal.angle_between(fs[1].normal) < 50 * Math::PI / 180

        ed.soft = true
        ed.smooth = true
      end
    end
    Geo.style(g, material: p[:material])
    Geo.place(g, p[:origin], p[:rotation])
    ctx.note(format('%s %dx%dx%d mm, edge radius %d, %d faces%s.', p[:name], w.round, d.round, h.round, r.round,
                    quads.size * 2, p[:bulge].positive? ? ", puff #{(p[:bulge] * 100).round} %" : ''))
    ctx.track(g)
  end
end
