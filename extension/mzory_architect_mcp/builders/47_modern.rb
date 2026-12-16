# frozen_string_literal: true

module MzoryArchitect
  # Modern-villa facade elements: vertical / horizontal fins and slat screens,
  # protruding "picture frame" boxes around openings, and deep slab-edge
  # fascias with a soffit LED line. Facade-local axes like the wall devices:
  # the facade face is the plane y = 0, the OUTSIDE is -Y, x runs along the
  # facade, z is up from the origin.
  module ModernKit
    module_function

    def sub(ents, name, mat = nil)
      g = ents.add_group
      yield g.entities
      Geo.style(g, name: name, material: mat)
    end

    def box(ents, x, y, z, w, d, h, mat, name)
      return nil unless w > 0.5 && d > 0.5 && h > 0.5

      Geo.part(ents, x, y, z, w, d, h, material: mat, name: name)
    end

    def tr(x, y, z)
      Geom::Transformation.translation(Geom::Vector3d.new(Geo.mm(x), Geo.mm(y), Geo.mm(z)))
    end

    def definition(model, name)
      model.definitions[name] || begin
        d = model.definitions.add(name)
        yield d.entities
        d
      end
    end

    # Signed area of a 2D polygon (> 0 = counter-clockwise seen from above).
    def signed_area(pts)
      s = 0.0
      pts.each_with_index do |a, i|
        b = pts[(i + 1) % pts.size]
        s += a[0] * b[1] - b[0] * a[1]
      end
      s / 2.0
    end
  end

  builder('facade_fins',
          category: 'facade',
          description: 'Modern fins and slat screens on a facade: vertical fins (sun control on east/west, rhythm on ' \
                       'the facade) or horizontal louvres, in aluminium or timber, at a set spacing with an optional ' \
                       'stand-off from the wall and top/bottom rails; fins are components, so long screens stay light.',
          params: {
            origin: { type: :point, default: [0, 0, 0], desc: 'facade face, start of the screen, at its bottom, mm' },
            rotation: { type: :number, default: 0, desc: 'deg; 0 = facade along +X, outside on -Y' },
            length: { type: :number, default: 3000, min: 200, desc: 'screen length along the facade, mm' },
            height: { type: :number, default: 3000, min: 200, desc: 'screen height, mm' },
            orientation: { type: :enum, values: %w[vertical horizontal], default: 'vertical' },
            spacing: { type: :number, default: 300, min: 40, desc: 'centre to centre, mm' },
            fin_thickness: { type: :number, default: 40, min: 10 },
            fin_depth: { type: :number, default: 250, min: 20, desc: 'projection of each fin, mm' },
            standoff: { type: :number, default: 0, min: 0, desc: 'gap between wall and fins, mm (screens: 100-150)' },
            rails: { type: :boolean, default: false, desc: 'top and bottom rails (needed when standoff > 0)' },
            material: { type: :string, default: 'aluminium_dark', desc: 'aluminium_dark, oak, walnut, steel_black ...' },
            name: { type: :string, default: 'Fins' }
          }) do |p, ctx|
    l = p[:length]
    h = p[:height]
    t = p[:fin_thickness]
    fd = p[:fin_depth]
    y0 = -p[:standoff] - fd
    vertical = p[:orientation] == 'vertical'
    span = vertical ? l : h
    n = [((span - t) / p[:spacing]).floor + 1, 1].max
    gap = n > 1 ? (span - t) / (n - 1).to_f : 0
    fin = ModernKit.definition(ctx.model, format('MZ fin %s %dx%dx%d %s', p[:orientation], t.round, fd.round,
                                                 (vertical ? h : l).round, p[:material])) do |e|
      if vertical
        ModernKit.box(e, 0, 0, 0, t, fd, h, p[:material], 'Fin')
      else
        ModernKit.box(e, 0, 0, 0, l, fd, t, p[:material], 'Louvre')
      end
    end
    g = Geo.group(ctx.entities, name: format('%s %s x%d @%d', p[:name], p[:orientation], n, gap.round), tag: :facade) do |e|
      n.times do |i|
        off = i * gap
        e.add_instance(fin, vertical ? ModernKit.tr(off, y0, 0) : ModernKit.tr(0, y0, off))
      end
      if p[:rails] || p[:standoff].positive?
        ModernKit.box(e, 0, y0, -50, l, fd + p[:standoff], 50, p[:material], 'Bottom rail')
        ModernKit.box(e, 0, y0, h, l, fd + p[:standoff], 50, p[:material], 'Top rail')
      end
    end
    Geo.place(g, p[:origin], p[:rotation])
    open = gap.positive? ? ((gap - t) / gap * 100).round : 0
    ctx.note(format('%d %s fins %dx%d mm at %d mm centres (%d %% open); %d x %d mm screen.', n, p[:orientation], t.round,
                    fd.round, gap.round, open, l.round, h.round))
    ctx.warn('Fins deeper than their spacing block the view; typical depth 0.6-1.0 x spacing.') if fd > 1.2 * p[:spacing]
    ctx.track(g)
  end

  builder('frame_box',
          category: 'facade',
          description: 'Protruding "picture frame" box around a window, a glazed corner or a whole floor - the ' \
                       'signature of modern villas: four (or three) deep plates in aluminium, fair-face concrete, ' \
                       'stone or render, projecting from the facade, with an optional drip groove and LED line under ' \
                       'the head. origin = bottom-left corner of the opening on the facade face.',
          params: {
            origin: { type: :point, default: [0, 0, 900], desc: 'bottom-left of the opening, on the facade face, mm' },
            rotation: { type: :number, default: 0, desc: 'deg; 0 = facade along +X, outside on -Y' },
            width: { type: :number, default: 2400, min: 300, desc: 'clear opening width, mm' },
            height: { type: :number, default: 2400, min: 300, desc: 'clear opening height, mm' },
            band: { type: :number, default: 200, min: 30, desc: 'frame face width, mm' },
            projection: { type: :number, default: 450, min: 50, desc: 'how far the box stands out, mm' },
            sides: { type: :enum, values: %w[all u_shape top_sides head_only], default: 'all',
                     desc: 'u_shape = top + sides + no sill band (door/floor-length glass)' },
            material: { type: :string, default: 'aluminium_dark' },
            led: { type: :boolean, default: false, desc: 'warm LED line in the head soffit' },
            name: { type: :string, default: 'Frame box' }
          }) do |p, ctx|
    w = p[:width]
    h = p[:height]
    b = p[:band]
    pr = p[:projection]
    m = p[:material]
    g = Geo.group(ctx.entities, name: format('%s %dx%d +%d', p[:name], w.round, h.round, pr.round), tag: :facade) do |e|
      ModernKit.box(e, -b, -pr, h, w + 2 * b, pr, b, m, 'Head')
      unless p[:sides] == 'head_only'
        ModernKit.box(e, -b, -pr, p[:sides] == 'all' ? -b : 0, b, pr, h + (p[:sides] == 'all' ? b : 0), m, 'Left side')
        ModernKit.box(e, w, -pr, p[:sides] == 'all' ? -b : 0, b, pr, h + (p[:sides] == 'all' ? b : 0), m, 'Right side')
      end
      ModernKit.box(e, -b, -pr, -b, w + 2 * b, pr, b, m, 'Sill band') if p[:sides] == 'all'
      ModernKit.box(e, 0, -pr + 25, h - 1, w, 10, 1, 'rubber_black', 'Drip groove') if pr >= 150
      if p[:led]
        ModernKit.box(e, 20, -pr + 60, h - 3, w - 40, 16, 3, 'light_warm_glow', 'LED line (soffit)')
      end
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.note(format('Frame box %s: opening %dx%d, band %d, projection %d mm (%s).', p[:sides], w.round, h.round, b.round,
                    pr.round, m))
    ctx.warn('Projection over 600 mm: the head needs a steel or concrete bracket from the slab (structural engineer).') if pr > 600
    ctx.track(g)
  end

  builder('slab_edge_fascia',
          category: 'facade',
          description: 'Deep modern fascia along a slab or roof edge (the thick white or dark band of modern villas): ' \
                       'an L-shaped band - front plate plus soffit - swept around the edge outline, standing out ' \
                       'from the wall line, with an optional LED line in the soffit. Works on any closed or open outline.',
          params: {
            points: { type: :array, required: true, example: [[0, 0], [12000, 0], [12000, 9000], [0, 9000]],
                      desc: 'edge outline on the wall line [[x,y],...] mm' },
            closed: { type: :boolean, default: true },
            z_top: { type: :number, default: 3600, desc: 'top of the band, mm' },
            height: { type: :number, default: 600, min: 100, desc: 'band height, mm' },
            projection: { type: :number, default: 300, min: 30, desc: 'from the wall line outward, mm' },
            thickness: { type: :number, default: 40, min: 10, desc: 'plate thickness (ACP/aluminium 4-40, GRC 40) mm' },
            material: { type: :string, default: 'plaster_white', desc: 'plaster_white, aluminium_dark, concrete_fair_face ...' },
            led: { type: :boolean, default: false },
            name: { type: :string, default: 'Fascia' }
          }) do |p, ctx|
    pts = p[:points].map { |q| [q[0].to_f, q[1].to_f] }
    raise ArgumentError, 'points need at least 2 corners' if pts.size < 2

    pts = pts.reverse if p[:closed] && ModernKit.signed_area(pts) < 0 # counter-clockwise: right of travel = outside
    pr = p[:projection]
    t = [p[:thickness], p[:height] / 2.0, pr / 2.0].min
    hh = p[:height]
    zb = p[:z_top] - hh
    sign = p[:closed] ? 1 : -1 # open runs: outside on the left (walk with the building on your right)
    prof = [[0, 0], [pr, 0], [pr, hh], [pr - t, hh], [pr - t, t], [0, t]].map { |u, v| [u * sign, v] }
    prof = prof.reverse if sign.negative?
    path = pts.map { |q| [q[0], q[1], zb] }
    g = Geo.group(ctx.entities, name: format('%s %dx%d', p[:name], hh.round, pr.round), tag: :facade, material: p[:material]) do |e|
      Geo.sweep(e, prof, path, closed: p[:closed])
    end
    if p[:led]
      led_path = pts.map { |q| [q[0], q[1], zb - 5] } # wall-washer line under the soffit
      led_path << led_path.first if p[:closed]
      ctx.build('led_strip', 'path' => led_path, 'facing' => 'down', 'width' => 16)
    end
    run = pts.each_cons(2).sum { |a, b| Geo.dist2(a, b) } + (p[:closed] ? Geo.dist2(pts.last, pts.first) : 0)
    ctx.note(format('Fascia %d mm high, %d mm out, %.1f m long (%.1f m2 of cladding).', hh.round, pr.round, run / 1000.0,
                    run * (hh + pr) / 1.0e6))
    ctx.track(g)
  end
end
