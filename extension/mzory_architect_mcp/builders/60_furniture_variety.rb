# frozen_string_literal: true

require 'json'
require 'fileutils'

module MzoryArchitect
  # No two rooms and no two projects with the same furniture.
  #
  # Why everything looked the same: `lifelike_furniture` caches one ComponentDefinition per set of parameters, and
  # its defaults (boucle #E9E1D3, seed 7, walnut legs ...) are identical in every call. So every sofa of every room
  # and every villa was the very same component.
  #
  # Variety keeps a log in the model (attribute dictionary 'mzory_variety') and a small history file shared by all
  # projects (~/.mzory_architect/furniture_history.json). For each new piece it scores every design family, cloth,
  # colour and leg finish against what is already used, and takes the least used one:
  #   * same type in ANOTHER room of this model     -> another family (shape, arms, legs, cloth) and another colour
  #   * same type in the SAME room (match: true)    -> the same piece again: pairs of armchairs, dining chairs, the
  #                                                    two bedside lamps must match - that is design, not repetition
  #   * designs used in earlier projects (history)  -> avoided as well, so the next villa is not the last villa
  # Colours come from the active house palette (house_palette, built from the user's own reference images).
  module Variety
    DICT = 'mzory_variety'
    HISTORY_LIMIT = 400

    # Design families per type. size = typical size of that family (mm, [w, d, h]); cloth = cloth kinds it is made in;
    # legs = leg/base finishes. styles: where the family belongs (modern, classic, japandi, majlis, organic, minimal).
    # Sizes are typical practice (Neufert, Architects' Data 4th ed., seating and sleeping chapters).
    FAMILIES = {
      'sofa' => [
        { id: 'track_arm', ar: 'قنفة مستقيمة بذراع رفيع', styles: %w[modern minimal japandi], shape: 'rect', size: [2300, 950, 790],
          piping: false, channels: false, cloth: %w[linen boucle cotton], legs: %w[steel_black oak_light] },
        { id: 'piped_classic', ar: 'قنفة كلاسيكية بحواف مخيّطة', styles: %w[classic majlis], shape: 'rect', size: [2250, 1000, 860],
          piping: true, channels: false, cloth: %w[velvet linen], legs: %w[walnut gilt_antique] },
        { id: 'deep_lounge', ar: 'قنفة عميقة منخفضة', styles: %w[modern organic minimal], shape: 'rect', size: [2800, 1080, 720],
          piping: false, channels: false, cloth: %w[boucle linen knit], legs: %w[oak walnut] },
        { id: 'curved_channel', ar: 'قنفة منحنية بخطوط عمودية', styles: %w[modern organic classic], shape: 'round', size: [3000, 1300, 780],
          piping: false, channels: true, cloth: %w[boucle velvet], legs: %w[brass_brushed walnut] },
        { id: 'curved_plain', ar: 'قنفة منحنية ناعمة', styles: %w[organic modern japandi], shape: 'round', size: [2800, 1250, 760],
          piping: true, channels: false, cloth: %w[linen boucle], legs: %w[oak_light oak] },
        { id: 'majlis_long', ar: 'قنفة مجلس طويلة', styles: %w[majlis classic], shape: 'rect', size: [3200, 950, 840],
          piping: true, channels: false, cloth: %w[velvet linen leather], legs: %w[walnut bronze_antique] }
      ],
      'loveseat' => [
        { id: 'track_two', ar: 'قنفة مقعدين مستقيمة', styles: %w[modern minimal japandi], shape: 'rect', size: [1700, 900, 790],
          piping: false, channels: false, cloth: %w[linen boucle], legs: %w[steel_black oak_light] },
        { id: 'piped_two', ar: 'قنفة مقعدين كلاسيكية', styles: %w[classic majlis], shape: 'rect', size: [1650, 950, 850],
          piping: true, channels: false, cloth: %w[velvet linen], legs: %w[walnut gilt_antique] },
        { id: 'round_two', ar: 'قنفة مقعدين منحنية', styles: %w[organic modern], shape: 'round', size: [1900, 1150, 770],
          piping: false, channels: true, cloth: %w[boucle velvet], legs: %w[brass_brushed oak] }
      ],
      'armchair' => [
        { id: 'box_arm', ar: 'كرسي بذراعين مستقيم', styles: %w[modern minimal japandi], shape: 'rect', size: [820, 860, 780],
          piping: false, channels: false, cloth: %w[linen boucle leather], legs: %w[oak_light steel_black] },
        { id: 'barrel_channel', ar: 'كرسي برميلي بخطوط', styles: %w[modern organic classic], shape: 'round', size: [850, 850, 760],
          piping: false, channels: true, cloth: %w[velvet boucle], legs: %w[brass_brushed walnut] },
        { id: 'barrel_smooth', ar: 'كرسي برميلي ناعم', styles: %w[organic japandi modern], shape: 'round', size: [800, 800, 740],
          piping: true, channels: false, cloth: %w[boucle linen], legs: %w[oak walnut] },
        { id: 'club_piped', ar: 'كرسي نادي كلاسيكي', styles: %w[classic majlis], shape: 'rect', size: [900, 920, 820],
          piping: true, channels: false, cloth: %w[velvet leather], legs: %w[walnut bronze_antique] }
      ],
      'chaise' => [
        { id: 'chaise_plain', ar: 'شيزلونغ بسيط', styles: %w[modern minimal organic japandi], shape: 'rect', size: [1600, 780, 780],
          piping: false, channels: false, cloth: %w[linen boucle], legs: %w[oak_light steel_black] },
        { id: 'chaise_piped', ar: 'شيزلونغ كلاسيكي', styles: %w[classic majlis], shape: 'rect', size: [1700, 760, 800],
          piping: true, channels: false, cloth: %w[velvet], legs: %w[walnut gilt_antique] }
      ],
      'pouf' => [
        { id: 'pouf_round', ar: 'بوف دائري', styles: %w[modern organic japandi minimal], shape: 'round', size: [600, 600, 420],
          piping: true, channels: false, cloth: %w[boucle knit leather], legs: %w[oak] },
        { id: 'pouf_channel', ar: 'بوف بخطوط', styles: %w[classic majlis modern], shape: 'round', size: [650, 650, 430],
          piping: false, channels: true, cloth: %w[velvet], legs: %w[brass_brushed] }
      ],
      'chair' => [
        { id: 'chair_square', ar: 'كرسي طعام مستقيم', styles: %w[modern minimal japandi], shape: 'rect', size: [500, 560, 820],
          piping: false, channels: false, cloth: %w[linen boucle leather], legs: %w[oak_light oak walnut] },
        { id: 'chair_wrap', ar: 'كرسي طعام بظهر ملتف', styles: %w[organic modern classic], shape: 'round', size: [540, 580, 800],
          piping: true, channels: false, cloth: %w[boucle velvet], legs: %w[walnut brass_brushed] },
        { id: 'chair_tall_piped', ar: 'كرسي طعام كلاسيكي عالٍ', styles: %w[classic majlis], shape: 'rect', size: [520, 600, 980],
          piping: true, channels: false, cloth: %w[velvet linen], legs: %w[walnut gilt_antique] }
      ],
      'bed' => [
        { id: 'bed_low', ar: 'سرير منخفض بظهر بسيط', styles: %w[modern minimal japandi], shape: 'rect', size: [1960, 2200, 1050],
          piping: false, channels: false, cloth: %w[linen cotton], legs: %w[oak_light] },
        { id: 'bed_tall_piped', ar: 'سرير بظهر عالٍ مخيّط', styles: %w[classic majlis modern], shape: 'rect', size: [2000, 2250, 1350],
          piping: true, channels: false, cloth: %w[velvet linen], legs: %w[walnut] },
        { id: 'bed_soft', ar: 'سرير بظهر منفوخ', styles: %w[organic modern], shape: 'rect', size: [2000, 2250, 1200],
          piping: true, channels: false, cloth: %w[boucle linen], legs: %w[oak] }
      ],
      'coffee_table' => [
        { id: 'round_stone', ar: 'طاولة وسط دائرية حجر', styles: %w[modern organic classic], shape: 'round', size: [1000, 1000, 380],
          top: %w[stone_travertine marble_carrara], legs: %w[walnut stone_travertine] },
        { id: 'oval_wood', ar: 'طاولة وسط بيضوية خشب', styles: %w[japandi organic modern], shape: 'oval', size: [1300, 750, 360],
          top: %w[oak walnut], legs: %w[oak walnut] },
        { id: 'rect_marble', ar: 'طاولة وسط مستطيلة رخام', styles: %w[classic majlis modern], shape: 'rect', size: [1300, 700, 400],
          top: %w[marble_nero marble_beige marble_carrara], legs: %w[brass_brushed gilt_antique] }
      ],
      'side_table' => [
        { id: 'side_round', ar: 'طاولة جانبية دائرية', styles: %w[modern organic japandi], shape: 'round', size: [480, 480, 550],
          top: %w[oak walnut stone_travertine], legs: %w[walnut oak] },
        { id: 'side_square', ar: 'طاولة جانبية مربعة', styles: %w[classic majlis minimal], shape: 'rect', size: [520, 520, 580],
          top: %w[marble_carrara marble_nero], legs: %w[brass_brushed steel_black] }
      ],
      'dining_table' => [
        { id: 'dining_boat', ar: 'طاولة طعام زورقية', styles: %w[modern classic majlis], shape: 'rect', size: [2400, 1050, 750],
          top: %w[marble_carrara walnut], legs: %w[walnut] },
        { id: 'dining_round', ar: 'طاولة طعام دائرية', styles: %w[organic modern japandi], shape: 'round', size: [1400, 1400, 750],
          top: %w[oak stone_travertine], legs: %w[oak] },
        { id: 'dining_oval', ar: 'طاولة طعام بيضوية', styles: %w[organic classic modern], shape: 'oval', size: [2200, 1100, 750],
          top: %w[walnut marble_beige], legs: %w[walnut brass_brushed] }
      ],
      'console' => [
        { id: 'console_stone', ar: 'كونسول حجر', styles: %w[modern organic], shape: 'rect', size: [1400, 380, 800],
          top: %w[stone_travertine marble_beige], legs: %w[walnut] },
        { id: 'console_gilt', ar: 'كونسول كلاسيكي', styles: %w[classic majlis], shape: 'rect', size: [1300, 420, 820],
          top: %w[marble_carrara marble_nero], legs: %w[gilt_antique brass_brushed] }
      ],
      'desk' => [
        { id: 'desk_wood', ar: 'مكتب خشبي', styles: %w[modern japandi minimal organic classic majlis], shape: 'rect', size: [1500, 700, 750],
          top: %w[oak walnut], legs: %w[steel_black walnut] }
      ],
      'floor_lamp' => [
        { id: 'lamp_slim', ar: 'إنارة أرضية نحيفة', styles: %w[modern minimal japandi], shape: 'rect', size: [380, 380, 1600],
          cloth: %w[linen cotton], legs: %w[steel_black brass_brushed] },
        { id: 'lamp_round', ar: 'إنارة أرضية بغطاء دائري', styles: %w[organic classic majlis modern], shape: 'round', size: [480, 480, 1700],
          cloth: %w[linen], legs: %w[brass_brushed bronze_antique] }
      ],
      'rug' => [
        { id: 'rug_rect', ar: 'سجادة مستطيلة', styles: %w[modern minimal japandi classic majlis organic], shape: 'rect', size: [2600, 1800, 14],
          cloth: %w[knit linen] },
        { id: 'rug_round', ar: 'سجادة دائرية', styles: %w[organic modern], shape: 'round', size: [2400, 2400, 14], cloth: %w[knit] },
        { id: 'rug_oval', ar: 'سجادة بيضوية', styles: %w[organic classic], shape: 'oval', size: [3000, 2000, 14], cloth: %w[knit] }
      ],
      'curtain' => [
        { id: 'curtain_linen', ar: 'ستارة كتان', styles: %w[modern minimal japandi organic], shape: 'rect', size: [2800, 180, 2700],
          cloth: %w[linen cotton], legs: %w[steel_black brass_brushed] },
        { id: 'curtain_velvet', ar: 'ستارة مخمل', styles: %w[classic majlis], shape: 'rect', size: [2800, 200, 2800],
          cloth: %w[velvet], legs: %w[brass_brushed gilt_antique] }
      ]
    }.freeze

    # Built-in palettes for a model without a house palette (from the house colour system, docs/
    # interior-color-design-system-v1.md). upholstery = main cloths, deep = second cloth, accent = pillows/art.
    DEFAULT_FAMILIES = [
      { 'id' => 'modern_luxury', 'walls' => ['#F2EDE4'], 'upholstery' => %w[#D4C4AE #E6DDD0 #C9BBA6], 'deep' => %w[#88796B #49392D],
        'accent' => %w[#B08D57 #343434], 'wood' => ['#49392D'], 'metal' => 'brass_brushed' },
      { 'id' => 'modern_minimal', 'walls' => ['#F7F5F0'], 'upholstery' => %w[#E2DED5 #D3CEC4 #B9B3A8], 'deep' => %w[#56534E #8B857B],
        'accent' => %w[#56534E #A58B6F], 'wood' => ['#A58B6F'], 'metal' => 'steel_black' },
      { 'id' => 'classic_luxury', 'walls' => ['#F0E5D3'], 'upholstery' => %w[#E3D3BB #C8AE8B #EADFCB], 'deep' => %w[#6A2936 #674A38],
        'accent' => %w[#B99A59 #6A2936], 'wood' => ['#674A38'], 'metal' => 'gilt_antique' },
      { 'id' => 'natural_organic', 'walls' => ['#F1EDE4'], 'upholstery' => %w[#D5C9B7 #E4DCCD #C6B9A5], 'deep' => %w[#68735B #92765D],
        'accent' => %w[#A2A88D #68735B], 'wood' => ['#92765D'], 'metal' => 'bronze_antique' },
      { 'id' => 'dark_luxury', 'walls' => ['#C5C0B8'], 'upholstery' => %w[#776B61 #9A8F84 #C5C0B8], 'deep' => %w[#343638 #4A352B],
        'accent' => %w[#98734D #F1EBDD], 'wood' => ['#4A352B'], 'metal' => 'bronze_antique' }
    ].freeze

    WOODS = [['oak_light', 165], ['oak', 125], ['walnut', 80]].freeze # material key, typical luminance 0-255

    module_function

    def families(type, style)
      list = FAMILIES[type] || []
      return list if style.to_s.empty? || style == 'any'

      own = list.select { |f| f[:styles].include?(style) }
      own.empty? ? list : own
    end

    # ---------------------------------------------------------------- model log and shared history
    def log(model)
      JSON.parse(model.get_attribute(DICT, 'log', '[]').to_s)
    rescue JSON::ParserError
      []
    end

    def save_log(model, list)
      model.set_attribute(DICT, 'log', JSON.generate(list))
    end

    def project_id(model)
      id = model.get_attribute(DICT, 'project_id', nil)
      return id if id

      id = format('P%08X', rand(0xFFFFFFFF))
      model.set_attribute(DICT, 'project_id', id)
      id
    end

    def history_path
      ENV['MZORY_VARIETY_HISTORY'] || File.join(Dir.home, '.mzory_architect', 'furniture_history.json')
    end

    # Entries of earlier projects: [{ 'project', 'type', 'family', 'cloth', 'colour' }, ...]. Never fails a build.
    def history
      path = history_path
      File.file?(path) ? Array(JSON.parse(File.read(path))) : []
    rescue StandardError
      []
    end

    def remember(entry)
      path = history_path
      list = history.reject { |e| e['project'] == entry['project'] && e['sig'] == entry['sig'] }
      list << entry
      FileUtils.mkdir_p(File.dirname(path))
      File.write(path, JSON.generate(list.last(HISTORY_LIMIT)))
      true
    rescue StandardError
      false
    end

    # ---------------------------------------------------------------- palette
    def stringify(h)
      return h unless h.is_a?(Hash)

      h.each_with_object({}) { |(k, v), o| o[k.to_s] = v.is_a?(Hash) ? stringify(v) : v }
    end

    # The house palette of this model: the family chosen in house_palette, or a built-in one that changes per project.
    def palette(model)
      saved = model.get_attribute(DICT, 'palette', nil)
      return JSON.parse(saved) if saved

      used = history.map { |e| e['palette'] }.compact
      fam = DEFAULT_FAMILIES.min_by { |f| [used.count(f['id']), DEFAULT_FAMILIES.index(f)] }
      model.set_attribute(DICT, 'palette', JSON.generate(fam))
      fam
    rescue JSON::ParserError
      DEFAULT_FAMILIES[0]
    end

    def colours(pal, key)
      Array(pal[key]).map(&:to_s).select { |c| c =~ /\A#\h{6}\z/ }
    end

    def luminance(hex)
      r, g, b = [1, 3, 5].map { |i| hex[i, 2].to_i(16) }
      0.2126 * r + 0.7152 * g + 0.0722 * b
    end

    # A wood colour of the palette -> the textured wood key closest to it (textures read real; flat hex looks plastic).
    def wood_key(hex)
      return 'walnut' unless hex =~ /\A#\h{6}\z/

      l = luminance(hex)
      WOODS.min_by { |_k, v| (v - l).abs }[0]
    end

    # ---------------------------------------------------------------- the choice
    def signature(type, fam, cloth, colour, leg)
      [type, fam[:id], cloth, colour, leg].join('|')
    end

    # Every candidate with its score (lower = fresher). Returns the chosen Hash.
    # only: a family id the caller insists on.
    def choose(model, type, room, style, size, match, use_history, only = nil)
      entries = log(model)
      same_room = entries.reverse.find { |e| e['type'] == type && e['room'] == room && (only.nil? || e['family'] == only) }
      return same_room.merge('matched' => true) if match && same_room

      pal = palette(model)
      fams = only ? [family(type, only)].compact : families(type, style)
      raise ArgumentError, "varied_furniture: no design families for type '#{type}'. Types: #{FAMILIES.keys.join(', ')}" if fams.empty?

      mine = entries.select { |e| e['type'] == type }
      past = use_history ? history.select { |e| e['type'] == type && e['project'] != project_id(model) } : []
      main = colours(pal, 'upholstery')
      main = colours(DEFAULT_FAMILIES[0], 'upholstery') if main.empty?
      best = nil
      fams.each_with_index do |fam, fi|
        cloths = fam[:cloth] || fam[:top] || ['plain']
        cloths.each_with_index do |cloth, ci|
          (fam[:top] ? ['-'] : main).each_with_index do |colour, mi|
            Array(fam[:legs] || ['walnut']).each_with_index do |leg, li|
              score = 100 * mine.count { |e| e['family'] == fam[:id] }
              score += 40 * mine.count { |e| e['colour'] == colour }
              score += 25 * mine.count { |e| e['cloth'] == cloth }
              score += 15 * mine.count { |e| e['leg'] == leg }
              score += 30 * past.count { |e| e['family'] == fam[:id] && e['cloth'] == cloth && e['colour'] == colour }
              score += 8 * past.count { |e| e['family'] == fam[:id] }
              score += fi + ci + mi + li # stable order: the family list is already sorted by how typical it is
              best = [score, fam, cloth, colour, leg] if best.nil? || score < best[0]
            end
          end
        end
      end
      _score, fam, cloth, colour, leg = best
      { 'type' => type, 'room' => room, 'family' => fam[:id], 'cloth' => cloth, 'colour' => colour, 'leg' => leg,
        'size' => (size.nil? || size.empty? ? fam[:size] : size).map { |v| Float(v).round },
        'seed' => 101 + 37 * entries.size + (signature(type, fam, cloth, colour, leg).sum(16) % 997),
        'palette' => pal['id'], 'project' => project_id(model), 'sig' => signature(type, fam, cloth, colour, leg) }
    end

    def family(type, id)
      (FAMILIES[type] || []).find { |f| f[:id] == id }
    end

    # The lifelike_furniture parameters for a chosen entry.
    def params(entry, pal, origin, rotation, extra)
      type = entry['type']
      fam = family(type, entry['family'])
      deep = colours(pal, 'deep')
      accent = colours(pal, 'accent')
      wood = wood_key(colours(pal, 'wood')[0])
      seat = fam[:cloth] && !%w[floor_lamp rug curtain].include?(type)
      p = { 'type' => type, 'origin' => origin, 'rotation' => rotation, 'size' => entry['size'], 'shape' => fam[:shape],
            'seed' => entry['seed'] }
      if fam[:top]
        p['material'] = entry['cloth'] # table top
        p['base_material'] = entry['leg']
        p['leg_material'] = entry['leg']
      else
        p['material'] = "#{entry['cloth']} #{entry['colour']}"
        p['leg_material'] = %w[oak oak_light walnut].include?(entry['leg']) ? wood : entry['leg']
        p['base_material'] = p['leg_material']
      end
      p['metal'] = (pal['metal'].to_s.empty? ? 'brass_brushed' : pal['metal']) if seat || fam[:top]
      p['piping'] = fam[:piping] unless fam[:piping].nil?
      p['channels'] = fam[:channels] unless fam[:channels].nil?
      unless deep.empty? && accent.empty?
        a1 = accent[entry['seed'] % [accent.size, 1].max] || deep[0]
        a2 = deep[entry['seed'] % [deep.size, 1].max] || a1
        p['accent_material'] = type == 'rug' ? "knit #{a2}" : "velvet #{a1}"
        p['accent2_material'] = "linen #{a2}"
        p['throw_material'] = "knit #{a2}"
      end
      p.merge(stringify(extra || {}))
    end
  end

  builder('house_palette',
          category: 'furniture',
          description: 'Sets the colour family of this model for varied_furniture and wall_decor: one family of the colour system ' \
                       'built from the user\'s own reference images (MCP tool build_color_system), a built-in one by id, or auto ' \
                       '(the family least used in earlier projects). Stored in the model; returns the active palette.',
          params: {
            palette: { type: :object, default: {}, desc: 'output of build_color_system (with "families") or one family object' },
            family: { type: :string, default: '', desc: 'family id to use; empty = the least used one in earlier projects' }
          }) do |p, ctx|
    src = Variety.stringify(p[:palette])
    list = src['families'].is_a?(Array) ? src['families'] : (src.empty? ? Variety::DEFAULT_FAMILIES : [src])
    raise ArgumentError, 'house_palette.palette: no families found' if list.empty?

    fam = list.find { |f| f['id'] == p[:family] } unless p[:family].empty?
    raise ArgumentError, "house_palette.family '#{p[:family]}' not found. Families: #{list.map { |f| f['id'] }.join(', ')}" if fam.nil? && !p[:family].empty?

    if fam.nil?
      used = Variety.history.map { |e| e['palette'] }
      fam = list.min_by { |f| [used.count(f['id']), list.index(f)] }
    end
    %w[upholstery accent].each do |k|
      raise ArgumentError, "house_palette: family '#{fam['id']}' has no '#{k}' colours (#RRGGBB list)" if Variety.colours(fam, k).empty?
    end
    ctx.model.set_attribute(Variety::DICT, 'palette', JSON.generate(fam))
    ctx.note("Active colour family: #{fam['id']} - walls #{Variety.colours(fam, 'walls').join(' ')}, cloths " \
             "#{Variety.colours(fam, 'upholstery').join(' ')}, accents #{Variety.colours(fam, 'accent').join(' ')}.")
    { palette: fam, families: list.map { |f| f['id'] } }
  end

  builder('varied_furniture',
          category: 'furniture',
          description: 'Realistic furniture that is never the same piece in two rooms or two projects: picks a design family ' \
                       '(track-arm, piped classic, curved channel, barrel, majlis ...), cloth, colour of the house palette and leg ' \
                       'finish that this model and earlier projects have used least, then builds it with lifelike_furniture. ' \
                       'Pieces of the same type in the SAME room match (pairs, dining chairs) unless match is false.',
          params: {
            type: { type: :enum, values: Variety::FAMILIES.keys, default: 'sofa' },
            room: { type: :string, default: 'room', desc: 'room name, e.g. "majlis", "family hall", "master bedroom"' },
            origin: { type: :point, default: [0, 0, 0], desc: 'centre of the footprint on the floor' },
            rotation: { type: :number, default: 0, desc: 'deg CCW; 0 = front toward +Y' },
            style: { type: :enum, values: %w[any modern minimal japandi organic classic majlis], default: 'any' },
            size: { type: :array, default: [], desc: '[w, d, h] mm; empty = the typical size of the chosen family' },
            match: { type: :boolean, default: true, desc: 'same type in the same room = the same piece (matching set)' },
            history: { type: :boolean, default: true, desc: 'also avoid designs used in earlier projects' },
            family: { type: :string, default: '', desc: 'force one family id (see the skill furniture-variety)' },
            options: { type: :object, default: {}, desc: 'extra lifelike_furniture params: pillows, throw, decor, closed, attach ...' }
          }) do |p, ctx|
    type = p[:type]
    room = p[:room].strip.downcase
    style = p[:style]
    style = 'majlis' if style == 'any' && room =~ /majlis|diwan|مجلس|ديوان|ديوەخان/
    unless p[:family].empty? || Variety.family(type, p[:family])
      raise ArgumentError, "varied_furniture.family '#{p[:family]}' is not a #{type} family: " \
                           "#{Variety::FAMILIES[type].map { |f| f[:id] }.join(', ')}"
    end

    entry = Variety.choose(ctx.model, type, room, style, p[:size], p[:match], p[:history], p[:family].empty? ? nil : p[:family])
    pal = Variety.palette(ctx.model)
    params = Variety.params(entry, pal, p[:origin], p[:rotation], p[:options])
    piece = ctx.build('lifelike_furniture', params)
    matched = entry.delete('matched')
    unless matched
      list = Variety.log(ctx.model)
      list << entry
      Variety.save_log(ctx.model, list)
      Variety.remember(entry.merge('at' => Time.now.strftime('%Y-%m-%d'))) if p[:history]
    end
    fam = Variety.family(type, entry['family'])
    ctx.note(format('%s in "%s": %s (%s) - %s%s, legs %s, %s mm%s.', type, room, entry['family'], fam[:ar], entry['cloth'],
                    entry['colour'] == '-' ? '' : " #{entry['colour']}",
                    entry['leg'], entry['size'].join('x'), matched ? ', matching the piece already in this room' : ''))
    ctx.track(piece)
    piece
  end

  builder('variety_audit',
          category: 'furniture',
          description: 'Read-only check that no furniture repeats between rooms: lists every piece placed with varied_furniture by ' \
                       'room, flags the same family or the same cloth + colour used in two rooms, and counts lifelike pieces ' \
                       'placed directly (same component in several places). Changes nothing.',
          params: {}) do |_p, ctx|
    list = Variety.log(ctx.model)
    repeats = []
    list.group_by { |e| [e['type'], e['family']] }.each do |(type, fam), es|
      rooms = es.map { |e| e['room'] }.uniq
      repeats << { type: type, family: fam, rooms: rooms } if rooms.size > 1
    end
    list.group_by { |e| [e['type'], e['cloth'], e['colour']] }.each do |(type, cloth, colour), es|
      rooms = es.map { |e| e['room'] }.uniq
      repeats << { type: type, cloth: "#{cloth} #{colour}", rooms: rooms } if rooms.size > 1
    end
    copies = []
    ctx.model.definitions.each do |d|
      next unless d.name.start_with?('MZ ')

      n = d.respond_to?(:count_instances) ? d.count_instances : 0
      copies << { component: d.name, copies: n } if n > 1
    end
    if repeats.empty?
      ctx.note("#{list.size} varied pieces in #{list.map { |e| e['room'] }.uniq.size} rooms: no design repeats between rooms.")
    else
      ctx.warn("#{repeats.size} repeat(s) between rooms - rebuild those pieces with varied_furniture (match: false) or another family.")
    end
    ctx.note("#{copies.size} lifelike component(s) used more than once: fine inside one room (pairs, chairs), a repeat if in two rooms.") unless copies.empty?
    { pieces: list.map { |e| e.slice('room', 'type', 'family', 'cloth', 'colour', 'leg') }, repeats: repeats, shared_components: copies,
      palette: Variety.palette(ctx.model)['id'] }
  end
end
