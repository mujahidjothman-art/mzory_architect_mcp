# frozen_string_literal: true

module MzoryArchitect
  # General-purpose builders used at the start of every project.

  builder('setup_project',
          category: 'general',
          description: 'Prepares a new model the way an architect expects: millimetre units, the ' \
                       'standard tag set (foundations, walls, openings ... landscape), and sun/shadow ' \
                       'location (default Duhok, 36.87N 42.99E, UTC+3). Run once at the start.',
          params: {
            unit: { type: :enum, values: %w[mm cm m], default: 'mm', desc: 'display unit of the model' },
            latitude: { type: :number, default: 36.867, desc: 'site latitude (deg)' },
            longitude: { type: :number, default: 42.988, desc: 'site longitude (deg)' },
            tz_offset: { type: :number, default: 3, desc: 'UTC offset in hours' },
            create_tags: { type: :boolean, default: true, desc: 'create the standard tags' }
          }) do |p, ctx|
    Dispatcher.cmd_set_units('unit' => p[:unit])
    Tags::STANDARD.each_value { |n| ctx.model.layers.add(n) } if p[:create_tags]
    si = ctx.model.shadow_info
    si['Latitude'] = p[:latitude]
    si['Longitude'] = p[:longitude]
    si['TZOffset'] = p[:tz_offset]
    ctx.note("Units set to #{p[:unit]}; #{Tags::STANDARD.size} standard tags; sun at " \
             "#{p[:latitude]}, #{p[:longitude]}.")
    { tags: Tags::STANDARD.values }
  end

  builder('generic_box',
          category: 'general',
          description: 'A rectangular solid in its own group (min corner at origin). For quick massing, ' \
                       'placeholders and anything the specialised builders do not cover.',
          params: {
            origin: { type: :point, default: [0, 0, 0], desc: 'min corner, mm' },
            size: { type: :array, default: [1000, 1000, 1000], desc: '[length X, depth Y, height Z] mm' },
            rotation: { type: :number, default: 0, desc: 'degrees about Z through origin' },
            material: { type: :string, default: 'concrete', desc: 'material key' },
            tag: { type: :string, default: 'reference', desc: 'tag key or name' },
            name: { type: :string, default: 'Box' }
          }) do |p, ctx|
    ctx.track Geo.box(ctx.entities, p[:origin], p[:size], name: p[:name], tag: p[:tag],
                                                          material: p[:material], rot: p[:rotation])
  end

  builder('extrude_polygon',
          category: 'general',
          description: 'Extrudes any plan polygon (list of [x, y] mm points) to a height. Use for slabs of ' \
                       'irregular shape, plinths, terraces, built-in furniture, massing.',
          params: {
            points: { type: :array, required: true, desc: '[[x,y], ...] mm, counter-clockwise' },
            height: { type: :number, default: 200, min: 1, desc: 'mm' },
            z: { type: :number, default: 0, desc: 'base level mm' },
            material: { type: :string, default: 'concrete' },
            tag: { type: :string, default: 'reference' },
            name: { type: :string, default: 'Extrusion' }
          }) do |p, ctx|
    raise ArgumentError, 'points needs at least 3 [x,y] pairs' if p[:points].size < 3

    ctx.track Geo.prism(ctx.entities, p[:points], p[:height], z: p[:z], name: p[:name],
                                                              tag: p[:tag], material: p[:material])
  end

  builder('ground_plane',
          category: 'general',
          description: 'Site ground: a thin slab of soil/grass around the building footprint, top at z.',
          params: {
            origin: { type: :point, default: [-5000, -5000, 0], desc: 'min corner mm' },
            length: { type: :number, default: 30_000, min: 1000 },
            width: { type: :number, default: 30_000, min: 1000 },
            thickness: { type: :number, default: 300, min: 10 },
            z: { type: :number, default: 0, desc: 'top of ground (natural ground level) mm' },
            material: { type: :string, default: 'grass' }
          }) do |p, ctx|
    o = p[:origin]
    ctx.track Geo.box(ctx.entities, [o[0], o[1], p[:z] - p[:thickness]], [p[:length], p[:width], p[:thickness]],
                      name: 'Ground', tag: :site, material: p[:material])
  end

  builder('text_label',
          category: 'general',
          description: 'Places a leader text / label in the model (room names, notes).',
          params: {
            text: { type: :string, required: true },
            position: { type: :point, default: [0, 0, 0], desc: 'mm' }
          }) do |p, ctx|
    t = ctx.entities.add_text(p[:text], Units.pt(*p[:position]))
    t.layer = ctx.tag(:annotation)
    ctx.track t
  end
end
