# frozen_string_literal: true

module MzoryArchitect
  # Furniture placed by the Design DNA tools (MCP tool place_furniture).
  # LOD 1: a light, correctly sized stand-in with the recognisable parts (seat, back, arms, top, base ...).
  # LOD 3 (default): the realistic piece of the same type (lifelike_furniture, or the joinery builders) in the same footprint.
  # Either way the piece is one top-level object on its standard tag, with an attribute dictionary "mzory"
  # (type, name, size, lod, style, reference image, tag and confidence), so later tools know what it is.
  module DnaFurniture
    DICT = 'mzory'
    SEATS = %w[sofa loveseat armchair chaise].freeze
    TABLES = %w[coffee_table side_table dining_table desk console].freeze
    STORAGE = %w[wardrobe bookshelf nightstand tv_unit].freeze
    TYPES = (SEATS + TABLES + STORAGE +
             %w[bed chair pouf rug floor_lamp plant chandelier pendant curtain mirror wall_art]).freeze
    TAGS = { 'rug' => :decor, 'plant' => :decor, 'curtain' => :decor, 'mirror' => :decor, 'wall_art' => :decor,
             'chandelier' => :lighting, 'pendant' => :lighting, 'floor_lamp' => :lighting }.freeze

    module_function

    def tag(type)
      TAGS[type] || :furniture
    end

    def slab(ents, x, y, z, w, d, h, r, mat, name)
      g = ents.add_group
      poly = r.positive? ? Geo.rounded_rect(x, y, w, d, [r, w / 2.0 - 1, d / 2.0 - 1].min, 6) : Geo.rect(x, y, w, d)
      Geo.extrude_up(g.entities, poly, h, z)
      Geo.style(g, name: name, material: mat)
    end

    def drum(ents, cx, cy, z, dia, h, mat, name)
      g = ents.add_group
      Geo.cylinder(g.entities, cx, cy, z, dia / 2.0, h, segments: 36)
      Geo.style(g, name: name, material: mat)
    end

    def oval(ents, z, w, d, h, mat, name)
      g = ents.add_group
      poly = (0...48).map { |i| a = 2 * Math::PI * i / 48; [w / 2.0 * Math.cos(a), d / 2.0 * Math.sin(a)] }
      Geo.extrude_up(g.entities, poly, h, z)
      Geo.style(g, name: name, material: mat)
    end

    # Local coordinates: origin = centre of the footprint on the floor, front toward +Y.
    def lod1(ents, type, w, d, h, shape, mat, accent)
      x = -w / 2.0
      y = -d / 2.0
      case type
      when *SEATS
        arm = type == 'chaise' ? 0 : [[w * 0.09, 120].max, 220].min
        back = [[d * 0.22, 160].max, 240].min
        seat = [[h * 0.56, 400].max, 450].min
        slab(ents, x, y, 60, w, d, seat - 60 - 140, 60, mat, 'Base')
        slab(ents, x + arm, y + back, seat - 140, w - 2 * arm, d - back, 140, 45, mat, 'Seat')
        slab(ents, x + arm, y, seat - 140, w - 2 * arm, back, h - seat + 140, 45, mat, 'Back')
        [x, x + w - arm].each { |ax| slab(ents, ax, y, seat - 140, arm, d, 340, 45, mat, 'Arm') } if arm.positive?
        slab(ents, x + 50, y + 50, 0, w - 100, d - 100, 60, 0, 'walnut', 'Plinth')
        cush = [[(w - 2 * arm) * 0.3, 480].min, 300].max
        (w >= 1500 ? [x + arm + 20, x + w - arm - 20 - cush] : [-cush / 2.0]).each do |cx|
          slab(ents, cx, y + back, seat, cush, 130, [h - seat - 20, 380].min, 50, accent, 'Cushion')
        end
      when *TABLES
        top = type == 'dining_table' || type == 'desk' ? 40 : [[h * 0.16, 30].max, 60].min
        if shape == 'round' || shape == 'oval'
          oval(ents, h - top, w, d, top, mat, 'Top')
          drum(ents, 0, 0, 0, [w, d].min * 0.45, h - top, accent, 'Base')
        else
          slab(ents, x, y, h - top, w, d, top, 12, mat, 'Top')
          slab(ents, x + w * 0.18, y + d * 0.18, 0, w * 0.64, d * 0.64, h - top, 8, accent, 'Base')
        end
      when 'bed'
        slab(ents, x, y + 90, 80, w, d - 90, 220, 40, mat, 'Base')
        slab(ents, x + 30, y + 100, 300, w - 60, d - 130, 230, 70, 'cotton_white', 'Mattress')
        slab(ents, x, y, 0, w, 90, h, 20, mat, 'Headboard')
        slab(ents, x + 15, y + d * 0.42, 530, w - 30, d * 0.58 - 20, 40, 60, accent, 'Throw')
        n = w >= 1400 ? 2 : 1
        pw = (w - 160.0) / n
        n.times { |i| slab(ents, x + 60 + i * (pw + 40), y + 130, 530, pw, 420, 130, 80, 'cotton_white', 'Pillow') }
      when *STORAGE
        z = type == 'tv_unit' ? 200 : 0
        slab(ents, x, y, z, w, d - 20, h - z, 0, mat, 'Carcass')
        n = [(w / 600.0).round, 1].max
        fw = w.to_f / n
        n.times { |i| slab(ents, x + i * fw + 2, y + d - 20, z + 2, fw - 4, 20, h - z - 4, 0, type == 'bookshelf' ? accent : mat, 'Front') }
      when 'chair'
        slab(ents, x, y, 430, w, d, 50, 40, mat, 'Seat')
        slab(ents, x, y, 480, w, 60, h - 480, 20, mat, 'Back')
        [[x + 20, y + 20], [x + w - 60, y + 20], [x + 20, y + d - 60], [x + w - 60, y + d - 60]].each do |lx, ly|
          slab(ents, lx, ly, 0, 40, 40, 430, 0, accent, 'Leg')
        end
      when 'rug'
        shape == 'round' ? oval(ents, 0, w, d, h, mat, 'Rug') : slab(ents, x, y, 0, w, d, h, 0, mat, 'Rug')
      when 'pouf'
        drum(ents, 0, 0, 0, w, h, mat, 'Pouf')
      when 'floor_lamp'
        drum(ents, 0, 0, 0, [w * 0.6, 220].max, 25, accent, 'Foot')
        drum(ents, 0, 0, 25, 24, h - 275, accent, 'Pole')
        drum(ents, 0, 0, h - 250, w, 250, mat, 'Shade')
      when 'plant'
        drum(ents, 0, 0, 0, w * 0.5, h * 0.28, accent, 'Pot')
        drum(ents, 0, 0, h * 0.28, 40, h * 0.3, 'walnut', 'Trunk')
        drum(ents, 0, 0, h * 0.5, w, h * 0.5, mat, 'Crown')
      when 'chandelier' # a cluster of small glass discs at different heights on thin rods
        slab(ents, x + w * 0.2, y + d * 0.2, h - 30, w * 0.6, d * 0.6, 30, 20, accent, 'Canopy')
        n = 13
        r = [w, d].min * 0.17
        n.times do |i|
          # four discs at the outer edge (they give the exact width and depth), the rest spread inside
          a = i < 4 ? i * Math::PI / 2 : i * 2.399963 # golden angle: even but irregular-looking
          q = i < 4 ? 1.0 : 0.8 * Math.sqrt((i - 3.5) / (n - 4))
          cx = (w / 2.0 - r) * q * Math.cos(a)
          cy = (d / 2.0 - r) * q * Math.sin(a)
          cz = h * (0.04 + 0.5 * ((i * 5) % n) / n)
          drum(ents, cx, cy, cz + 18, 5, h - 30 - cz - 18, accent, 'Rod')
          drum(ents, cx, cy, cz, 2 * r, 18, mat, 'Glass disc')
        end
      when 'pendant'
        drum(ents, 0, 0, h - 30, [w * 0.2, 120].max, 30, accent, 'Canopy')
        drum(ents, 0, 0, h * 0.35, 12, h * 0.65 - 30, accent, 'Rod')
        oval(ents, 0, w, d, h * 0.35, mat, 'Body')
      else # curtain, mirror, wall_art: a thin panel
        slab(ents, x, y, 0, w, d, h, 0, mat, type.capitalize)
      end
    end

    # A plain colour on something upholstered becomes a cloth of that colour; library keys and model materials stay.
    CLOTH = { 'sofa' => 'boucle', 'loveseat' => 'boucle', 'armchair' => 'velvet', 'chaise' => 'linen', 'chair' => 'velvet', 'pouf' => 'velvet',
              'bed' => 'boucle', 'curtain' => 'linen', 'rug' => 'boucle', 'floor_lamp' => 'linen' }.freeze
    ACCENT = Hash.new('base_material').merge('chair' => 'leg_material', 'wall_art' => 'leg_material', 'mirror' => 'metal', 'floor_lamp' => 'metal',
                                             'chandelier' => 'metal', 'pendant' => 'metal').freeze

    def cloth(type, mat, kind = CLOTH[type])
      kind && mat =~ /\A#?([0-9a-fA-F]{6})\z/ ? "#{kind} ##{Regexp.last_match(1).upcase}" : mat
    end

    # [builder name, its params] of the realistic version with the same footprint (centre or back centre as origin).
    def detailed(type, w, d, h, shape, mat, accent, opts)
      o = (opts || {}).transform_keys(&:to_s)
      back = [0, -d / 2.0, 0]
      spec =
        case type
        when 'tv_unit'
          ['tv_unit', { 'origin' => back, 'width' => w, 'depth' => d, 'height' => 400, 'material' => mat, 'slat_material' => accent }]
        when 'wardrobe'
          ['wardrobe', { 'origin' => back, 'width' => w, 'height' => h, 'depth' => d - 30.0, 'material' => mat }]
        when 'bookshelf'
          ['bookshelf', { 'origin' => back, 'width' => w, 'height' => h, 'depth' => d, 'material' => mat,
                          'shelves' => (h / 380.0).round.clamp(1, 10) }]
        when 'nightstand'
          ['nightstand', { 'origin' => back, 'width' => [w, 300].max, 'depth' => [d, 250].max, 'height' => h, 'material' => mat, 'lamp' => false }]
        else
          soft = SEATS.include?(type) || type == 'bed'
          key = soft || %w[plant rug pouf curtain].include?(type) ? 'accent_material' : ACCENT[type]
          ['lifelike_furniture', { 'type' => type, 'size' => [w, d, h], 'shape' => shape, 'material' => cloth(type, mat),
                                   key => soft ? cloth(type, accent, 'velvet') : accent }]
        end
      [spec[0], spec[1].merge(o)]
    end

    def definition(ctx, type, w, d, h, shape, mat, accent)
      name = format('MZ LOD1 %s %dx%dx%d %s %s/%s', type, w, d, h, shape, mat, accent)
      found = ctx.model.definitions[name]
      return found if found

      nd = ctx.model.definitions.add(name)
      lod1(nd.entities, type, w, d, h, shape, mat, accent)
      nd.set_attribute(DICT, 'type', type)
      nd.set_attribute(DICT, 'size', [w, d, h])
      nd
    end
  end

  builder('dna_furniture',
          category: 'furniture',
          description: 'One piece of furniture by its real size at a plan position, with "mzory" attributes (type, size, style, ' \
                       'reference image): lod 3 (default) = the realistic piece, lod 1 = light stand-in component for quick ' \
                       'studies. Both keep the same footprint. Position = CENTRE of the footprint, rotation 0 = ' \
                       'the front looks toward +Y. Used by the MCP tool place_furniture.',
          params: {
            type: { type: :enum, values: DnaFurniture::TYPES, default: 'sofa' },
            position: { type: :point, default: [0, 0, 0], desc: 'centre of the footprint, mm (z = floor level)' },
            rotation: { type: :number, default: 0, desc: 'deg, counter-clockwise; 0 = front toward +Y' },
            size: { type: :array, default: [2200, 950, 800], desc: '[width, depth, height] mm' },
            shape: { type: :enum, values: %w[rect round oval], default: 'rect' },
            lod: { type: :integer, default: 3, min: 1, max: 3, desc: '3 = realistic, 1 = quick box study' },
            name: { type: :string, default: '' },
            material: { type: :string, default: 'fabric_linen' },
            accent_material: { type: :string, default: 'fabric_velvet_green',
                               desc: 'seats: cushions; bed: throw; tables: base; rug: border; lamps: metal' },
            attach: { type: :boolean, default: true, desc: 'fix it to what carries it: lamps to the ceiling above (the rods adapt), ' \
                                                          'curtains, mirrors and pictures to the wall behind, the rest onto the floor or rug' },
            meta: { type: :object, default: {}, desc: 'style_key, source_image, tag, confidence ... stored in "mzory"' },
            options: { type: :object, default: {}, desc: 'extra params for the realistic builder (lod 3), e.g. channels, pillows, throw, seed' }
          }) do |p, ctx|
    k = DnaFurniture
    w, d, h = p[:size].map { |v| Float(v) }
    raise ArgumentError, 'dna_furniture.size must be [width, depth, height] > 0 in mm' unless h && [w, d, h].all?(&:positive?)

    type = p[:type]
    position = p[:position]
    if p[:attach]
      position, h, remark = Support.settle(ctx.model, type, [w, d, h], position, p[:rotation])
      ctx.warn(remark) if remark
    end
    label = p[:name].strip.empty? ? type.tr('_', ' ').capitalize : p[:name].strip
    spec = p[:lod] >= 2 ? k.detailed(type, w, d, h, p[:shape], p[:material], p[:accent_material], p[:options]) : nil
    lod = spec ? 3 : 1
    [p[:material], p[:accent_material]].each { |m| ctx.mat(m) } # unknown material: fail before drawing anything
    if spec
      piece = Geo.group(ctx.entities)
      ctx.within(piece.entities) { |sub| sub.build(spec[0], spec[1]) }
    else
      piece = ctx.entities.add_instance(k.definition(ctx, type, w, d, h, p[:shape], p[:material], p[:accent_material]),
                                        Geom::Transformation.new)
    end
    piece.name = format('%s %dx%dx%d', label, w, d, h)
    piece.layer = ctx.tag(k.tag(type))
    Geo.place(piece, position, p[:rotation])
    attrs = { 'type' => type, 'name' => label, 'width_mm' => w, 'depth_mm' => d, 'height_mm' => h, 'lod' => lod }
    (p[:meta] || {}).each { |key, v| attrs[key.to_s] = v.is_a?(String) || v.is_a?(Numeric) ? v : v.to_s }
    attrs.each { |key, v| piece.set_attribute(k::DICT, key, v) }
    ctx.track(piece)
  end
end
