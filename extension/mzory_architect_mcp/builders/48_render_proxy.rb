# frozen_string_literal: true

module MzoryArchitect
  # Render proxies: a light stand-in with the EXACT bounding size of a heavy
  # asset (sofa, tree, car, chandelier ...). SketchUp stays fast; the Blender
  # importer swaps every proxy for the full-detail asset of the same name at
  # the same position, rotation and scale.
  builder('render_proxy',
          category: 'render',
          description: 'Light stand-in box (a shared component named "MZ PROXY <asset>") with the exact size of a ' \
                       'heavy model; Blender replaces every instance with the full-detail asset of that name from ' \
                       'the asset library. Keeps SketchUp fast without losing any detail in the render.',
          params: {
            asset: { type: :string, required: true, example: 'sofa_chesterfield_3s',
                     desc: 'asset name = object/collection name in the Blender asset library' },
            origin: { type: :point, default: [0, 0, 0], desc: 'min corner of the bounding box, mm' },
            rotation: { type: :number, default: 0, desc: 'deg about the vertical axis' },
            size: { type: :array, default: [2200, 950, 800], desc: '[width, depth, height] of the real asset, mm' },
            tag: { type: :string, default: 'furniture', desc: 'standard tag key (furniture, landscape, lighting ...)' },
            color: { type: :string, default: '#A9BCD0' }
          }) do |p, ctx|
    w, d, h = p[:size].map(&:to_f)
    raise ArgumentError, 'size must be three positive numbers [w, d, h] in mm' unless [w, d, h].all?(&:positive?)

    asset = p[:asset].to_s.strip
    raise ArgumentError, 'asset name is empty' if asset.empty?

    dname = "MZ PROXY #{asset}"
    defn = ctx.model.definitions[dname]
    if defn && defn.respond_to?(:get_attribute) && defn.get_attribute('mzory', 'size') != [w, d, h]
      ctx.warn("A proxy '#{asset}' already exists with another size; this one reuses it. Use a new asset name for a new size.")
    end
    defn ||= begin
      nd = ctx.model.definitions.add(dname)
      Geo.raw_box(nd.entities, 0, 0, 0, w, d, h)
      Geo.part(nd.entities, w * 0.1, -20, h * 0.45, w * 0.8, 20, h * 0.1, name: 'Front marker') # shows which way it faces
      nd.set_attribute('mzory', 'proxy', asset) if nd.respond_to?(:set_attribute)
      nd.set_attribute('mzory', 'size', [w, d, h]) if nd.respond_to?(:set_attribute)
      nd
    end
    g = Geo.group(ctx.entities, name: "Proxy #{asset}", tag: p[:tag].to_sym, material: p[:color]) do |e|
      e.add_instance(defn, Geom::Transformation.new)
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.note(format('Proxy "%s" %dx%dx%d mm: Blender swaps it for the asset of the same name (front = the side ' \
                    'with the marker strip, -Y).', asset, w, d, h))
    ctx.track(g)
  end
end
