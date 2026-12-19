# frozen_string_literal: true

module MzoryArchitect
  # A library of realistic architectural materials.
  #
  # SketchUp 2022 has no PBR materials (those arrived in SketchUp 2025), so
  # realism comes from: a correct base colour, a seamless texture at its REAL
  # physical size (a 600 mm tile repeats every 600 mm), and transparency for
  # glass. The textures in assets/textures are generated procedurally by
  # scripts/generate_textures.py, so they carry no third-party licence.
  #
  # Builders ask for materials by key ("concrete", "oak", "marble_carrara" ...).
  # A key that is not in the library may also be:
  #   * the exact name of a material that already exists in the model, or
  #   * a hex colour such as "#C8B89A" (a plain colour material is created).
  module Materials
    TEXTURE_DIR = File.join(File.dirname(__FILE__), '..', 'assets', 'textures')

    # color: base RGB, texture: file in assets/textures, size: [w, h] in mm of
    # one texture tile in the real world, alpha: 0 (invisible) .. 1 (opaque)
    LIBRARY = {
      # --- structure / concrete -------------------------------------------
      'concrete'           => { color: [168, 166, 160], texture: 'concrete.png', size: [1200, 1200], cat: 'structure' },
      'concrete_fair_face' => { color: [184, 182, 176], texture: 'concrete_smooth.png', size: [2400, 1200], cat: 'structure' },
      'concrete_lean'      => { color: [140, 137, 130], texture: 'concrete.png', size: [800, 800], cat: 'structure' },
      'rebar_steel'        => { color: [92, 72, 58], cat: 'structure' },
      'steel_structural'   => { color: [74, 78, 84], cat: 'structure' },
      'polyethylene_sheet' => { color: [40, 46, 52], alpha: 0.85, cat: 'structure' },
      'waterproofing'      => { color: [32, 32, 34], cat: 'structure' },
      'insulation_xps'     => { color: [120, 170, 205], cat: 'structure' },
      'insulation_rockwool' => { color: [205, 180, 120], cat: 'structure' },
      'screed'             => { color: [176, 170, 160], texture: 'concrete.png', size: [1500, 1500], cat: 'structure' },
      'soil'               => { color: [118, 92, 66], texture: 'soil.png', size: [2000, 2000], cat: 'site' },
      'gravel'             => { color: [158, 150, 138], texture: 'gravel.png', size: [800, 800], cat: 'site' },
      # --- masonry -------------------------------------------------------
      'block_concrete'     => { color: [150, 148, 142], texture: 'block.png', size: [800, 400], cat: 'masonry' },
      'brick_red'          => { color: [150, 72, 52], texture: 'brick.png', size: [1000, 600], cat: 'masonry' },
      'brick_yellow'       => { color: [196, 164, 112], texture: 'brick_yellow.png', size: [1000, 600], cat: 'masonry' },
      'stone_limestone'    => { color: [214, 198, 168], texture: 'limestone.png', size: [1200, 600], cat: 'masonry' },
      'stone_travertine'   => { color: [222, 206, 178], texture: 'travertine.png', size: [1200, 600], cat: 'masonry' },
      'stone_rubble'       => { color: [160, 146, 124], texture: 'rubble.png', size: [1500, 1000], cat: 'masonry' },
      # --- plaster, paint, gypsum ----------------------------------------
      'plaster_white'      => { color: [238, 236, 230], texture: 'plaster.png', size: [1500, 1500], cat: 'finish' },
      'plaster_cement'     => { color: [196, 192, 184], texture: 'plaster.png', size: [1500, 1500], cat: 'finish' },
      'paint_warm_white'   => { color: [244, 239, 228], cat: 'finish' },
      'paint_greige'       => { color: [204, 194, 178], cat: 'finish' },
      'paint_sage'         => { color: [168, 180, 158], cat: 'finish' },
      'paint_navy'         => { color: [44, 58, 84], cat: 'finish' },
      'paint_terracotta'   => { color: [186, 108, 78], cat: 'finish' },
      'gypsum_board'       => { color: [246, 246, 242], cat: 'finish' },
      'stucco_ornament'    => { color: [240, 234, 220], cat: 'finish' },
      'gold_leaf'          => { color: [201, 164, 82], cat: 'finish' },
      # --- stone & tiles for floors / counters ---------------------------
      'marble_carrara'     => { color: [236, 236, 234], texture: 'marble_white.png', size: [1200, 1200], cat: 'stone' },
      'marble_nero'        => { color: [30, 30, 32], texture: 'marble_black.png', size: [1200, 1200], cat: 'stone' },
      'marble_beige'       => { color: [226, 210, 186], texture: 'marble_beige.png', size: [1200, 1200], cat: 'stone' },
      'granite_black'      => { color: [36, 36, 38], texture: 'granite.png', size: [600, 600], cat: 'stone' },
      'quartz_white'       => { color: [242, 241, 238], texture: 'quartz.png', size: [800, 800], cat: 'stone' },
      'porcelain_600'      => { color: [214, 208, 198], texture: 'tile_600.png', size: [1200, 1200], cat: 'tile' },
      'porcelain_grey_600' => { color: [150, 148, 144], texture: 'tile_600_grey.png', size: [1200, 1200], cat: 'tile' },
      'ceramic_wall_white' => { color: [240, 240, 238], texture: 'tile_300x600.png', size: [600, 600], cat: 'tile' },
      'mosaic_blue'        => { color: [64, 130, 168], texture: 'mosaic.png', size: [300, 300], cat: 'tile' },
      'terrazzo'           => { color: [218, 212, 202], texture: 'terrazzo.png', size: [800, 800], cat: 'tile' },
      # --- wood ---------------------------------------------------------
      'oak'                => { color: [186, 148, 104], texture: 'oak.png', size: [1200, 200], cat: 'wood' },
      'oak_light'          => { color: [214, 186, 146], texture: 'oak_light.png', size: [1200, 200], cat: 'wood' },
      'walnut'             => { color: [104, 70, 46], texture: 'walnut.png', size: [1200, 200], cat: 'wood' },
      'oak_floor'          => { color: [182, 144, 100], texture: 'oak_floor.png', size: [2400, 800], cat: 'wood' },
      'parquet_basketweave' => { color: [176, 134, 92], texture: 'basketweave.png', size: [600, 600], cat: 'wood' },
      'wood_painted_white' => { color: [242, 240, 234], cat: 'wood' },
      'mdf_lacquer_white'  => { color: [246, 245, 242], cat: 'wood' },
      'mdf_lacquer_sage'   => { color: [150, 164, 140], cat: 'wood' },
      'mdf_lacquer_navy'   => { color: [40, 52, 76], cat: 'wood' },
      # --- metals --------------------------------------------------------
      'aluminium_dark'     => { color: [56, 58, 62], cat: 'metal' },
      'aluminium_silver'   => { color: [186, 188, 190], cat: 'metal' },
      'steel_black'        => { color: [28, 28, 30], cat: 'metal' },
      'stainless'          => { color: [196, 198, 200], cat: 'metal' },
      'brass_brushed'      => { color: [182, 150, 92], cat: 'metal' },
      'bronze_antique'     => { color: [118, 96, 60], cat: 'metal' },
      'gilt_antique'       => { color: [176, 140, 74], cat: 'finish' },
      'chrome'             => { color: [214, 216, 220], cat: 'metal' },
      'wrought_iron'       => { color: [40, 38, 36], cat: 'metal' },
      # --- glass ---------------------------------------------------------
      'glass_clear'        => { color: [170, 200, 214], alpha: 0.25, cat: 'glass' },
      'glass_tinted'       => { color: [90, 110, 120], alpha: 0.45, cat: 'glass' },
      'glass_frosted'      => { color: [228, 234, 236], alpha: 0.7, cat: 'glass' },
      'mirror'             => { color: [200, 210, 214], cat: 'glass' },
      # --- fabrics & leather --------------------------------------------
      'fabric_linen'       => { color: [214, 204, 186], texture: 'cloth_linen.png', size: [240, 240], tint: true, cat: 'fabric' },
      'fabric_boucle'      => { color: [236, 230, 218], texture: 'cloth_boucle.png', size: [260, 260], tint: true, cat: 'fabric' },
      'fabric_velvet_green' => { color: [52, 84, 68], texture: 'cloth_velvet.png', size: [700, 700], tint: true, cat: 'fabric' },
      'fabric_velvet_blue' => { color: [42, 62, 100], texture: 'cloth_velvet.png', size: [700, 700], tint: true, cat: 'fabric' },
      'leather_cognac'     => { color: [146, 84, 46], texture: 'cloth_leather.png', size: [320, 320], tint: true, cat: 'fabric' },
      'rug_wool'           => { color: [196, 182, 160], texture: 'rug.png', size: [1000, 1000], cat: 'fabric' },
      # --- roof ---------------------------------------------------------
      'roof_tile_terracotta' => { color: [168, 86, 58], texture: 'roof_tile.png', size: [900, 900], cat: 'roof' },
      'roof_tile_grey'     => { color: [96, 98, 102], texture: 'roof_tile_grey.png', size: [900, 900], cat: 'roof' },
      'roof_tiles_flat'    => { color: [196, 186, 170], texture: 'tile_600.png', size: [1200, 1200], cat: 'roof' },
      # --- site ---------------------------------------------------------
      'grass'              => { color: [96, 138, 64], texture: 'grass.png', size: [2000, 2000], cat: 'site' },
      'asphalt'            => { color: [58, 58, 60], texture: 'asphalt.png', size: [2000, 2000], cat: 'site' },
      'paver_concrete'     => { color: [176, 168, 156], texture: 'paver.png', size: [1200, 1200], cat: 'site' },
      'water_pool'         => { color: [70, 160, 196], alpha: 0.6, cat: 'site' },
      'foliage'            => { color: [64, 102, 52], cat: 'site' },
      'bark'               => { color: [88, 66, 48], cat: 'site' },
      # --- light & misc --------------------------------------------------
      'light_emitter'      => { color: [255, 250, 232], cat: 'light' },
      'light_warm_glow'    => { color: [255, 214, 150], alpha: 0.9, cat: 'light' },
      'appliance_black'    => { color: [24, 24, 26], cat: 'misc' },
      'porcelain_sanitary' => { color: [248, 248, 246], cat: 'misc' },
      'plastic_white'      => { color: [236, 236, 236], cat: 'misc' },
      'sand'               => { color: [214, 196, 156], cat: 'earth' },
      'upvc_grey'          => { color: [154, 158, 163], cat: 'misc' },
      'steel_white'        => { color: [232, 232, 228], cat: 'metal' },
      'granite_grey'       => { color: [128, 128, 126], texture: 'granite.png', size: [600, 600], cat: 'stone' },
      'fabric_sheer'       => { color: [244, 241, 234], alpha: 0.45, cat: 'fabric' },
      'cotton_white'       => { color: [242, 239, 232], texture: 'cloth_cotton.png', size: [900, 900], tint: true, cat: 'fabric' },
      'felt_black'         => { color: [43, 43, 43], cat: 'fabric' },
      'rubber_black'       => { color: [20, 20, 20], cat: 'misc' }
    }.freeze

    module_function

    # Neutral cloths that take any colour: material 'velvet #2F4F3F', 'boucle #EDE6DA' ...
    CLOTHS = {
      'velvet' => { texture: 'cloth_velvet.png', size: [700, 700] }, 'boucle' => { texture: 'cloth_boucle.png', size: [260, 260] },
      'linen' => { texture: 'cloth_linen.png', size: [240, 240] }, 'cotton' => { texture: 'cloth_cotton.png', size: [900, 900] },
      'leather' => { texture: 'cloth_leather.png', size: [320, 320] }, 'knit' => { texture: 'cloth_knit.png', size: [260, 260] }
    }.freeze
    CLOTH_NAME = /\A(velvet|boucle|linen|cotton|leather|knit)[\s:_-]*#?([0-9a-fA-F]{6})\z/i.freeze

    def keys
      LIBRARY.keys
    end

    def catalogue
      LIBRARY.map do |k, v|
        { key: k, category: v[:cat], color: v[:color], textured: !v[:texture].nil?,
          tile_mm: v[:size], alpha: v[:alpha] || 1.0 }
      end
    end

    # Returns a Sketchup::Material (creating it on first use) or nil.
    def get(model, key)
      return nil if key.nil? || key.to_s.strip.empty?
      return key if key.is_a?(Sketchup::Material)

      name = key.to_s
      existing = model.materials[name]
      return existing if existing

      spec = LIBRARY[name]
      return create(model, name, spec) if spec

      if name =~ /\A#?([0-9a-fA-F]{6})\z/
        hex = Regexp.last_match(1)
        return create(model, "##{hex.upcase}", color: hex.scan(/../).map { |c| c.to_i(16) })
      end

      if name =~ CLOTH_NAME
        cloth = Regexp.last_match(1).downcase
        hex = Regexp.last_match(2).upcase
        tidy = "#{cloth} ##{hex}"
        return model.materials[tidy] ||
               create(model, tidy, CLOTHS[cloth].merge(color: hex.scan(/../).map { |c| c.to_i(16) }, tint: true))
      end

      raise ArgumentError, "Unknown material '#{name}'. Use a library key (see list_materials), " \
                           'an existing model material name, a hex colour like #C8B89A, or a cloth with a colour like ' \
                           "'velvet #2F4F3F' (#{CLOTHS.keys.join(', ')})."
    end

    def create(model, name, spec)
      mat = model.materials.add(name)
      file = spec[:texture] ? File.join(TEXTURE_DIR, spec[:texture]) : nil
      if file && File.exist?(file)
        # Most textures already carry the right colours; setting .color after one colourises (tints) the image,
        # which is wanted only for the neutral cloths (tint: true).
        mat.texture = file
        w, h = spec[:size] || [1000, 1000]
        mat.texture.size = [Units.mm(w), Units.mm(h)] if mat.texture
        mat.color = Sketchup::Color.new(*spec[:color]) if spec[:tint]
      else
        mat.color = Sketchup::Color.new(*spec[:color])
      end
      mat.alpha = spec[:alpha].to_f if spec[:alpha]
      mat
    end

    # Create or update a custom material from MCP parameters.
    def define(model, name:, color: nil, texture_path: nil, tile_mm: nil, alpha: nil)
      mat = model.materials[name] || model.materials.add(name)
      mat.color = Sketchup::Color.new(*parse_color(color)) if color
      if texture_path && !texture_path.to_s.empty?
        raise ArgumentError, "texture file not found: #{texture_path}" unless File.exist?(texture_path)

        mat.texture = texture_path
        if tile_mm && mat.texture
          mat.texture.size = [Units.mm(tile_mm[0]), Units.mm(tile_mm[1] || tile_mm[0])]
        end
      end
      mat.alpha = alpha.to_f if alpha
      mat
    end

    def parse_color(c)
      case c
      when Array then c.first(3).map(&:to_i)
      when /\A#?([0-9a-fA-F]{6})\z/ then Regexp.last_match(1).scan(/../).map { |x| x.to_i(16) }
      else raise ArgumentError, "colour must be [r,g,b] or '#RRGGBB' (got #{c.inspect})"
      end
    end
  end
end
