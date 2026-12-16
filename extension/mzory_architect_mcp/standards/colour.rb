# frozen_string_literal: true

module MzoryArchitect
  # Interior colour maths: hex <-> HSL, light reflectance value (LRV) from the
  # sRGB relative luminance, colour harmonies, the 60-30-10 roles, and contrast
  # between adjacent surfaces. Pure maths: no SketchUp objects.
  module Colour
    module_function

    SRC_BS8300 = 'BS 8300-2:2018 Design of an accessible and inclusive built environment - Buildings (visual ' \
                 'contrast: a difference of at least 30 LRV points between adjacent surfaces)'
    SRC_WCAG = 'W3C WCAG 2.1 - relative luminance and contrast ratio – https://www.w3.org/TR/WCAG21/#dfn-relative-luminance'

    def hex_to_rgb(hex)
      h = hex.to_s.delete('#').strip
      h = h.chars.map { |c| c * 2 }.join if h.size == 3
      raise ArgumentError, "not a hex colour: #{hex}" unless h =~ /\A\h{6}\z/

      [h[0, 2], h[2, 2], h[4, 2]].map { |x| x.to_i(16) }
    end

    def rgb_to_hex(rgb)
      format('#%02X%02X%02X', *rgb.map { |v| v.round.clamp(0, 255) })
    end

    def rgb_to_hsl(rgb)
      r, g, b = rgb.map { |v| v / 255.0 }
      mx = [r, g, b].max
      mn = [r, g, b].min
      l = (mx + mn) / 2
      return [0.0, 0.0, l * 100] if (mx - mn).abs < 1e-9

      d = mx - mn
      s = l > 0.5 ? d / (2 - mx - mn) : d / (mx + mn)
      h = if mx == r then ((g - b) / d + (g < b ? 6 : 0))
          elsif mx == g then ((b - r) / d + 2)
          else ((r - g) / d + 4)
          end
      [h * 60, s * 100, l * 100]
    end

    def hsl_to_rgb(hsl)
      h, s, l = hsl
      h = (h % 360) / 360.0
      s /= 100.0
      l /= 100.0
      return [l * 255] * 3 if s.zero?

      q = l < 0.5 ? l * (1 + s) : l + s - l * s
      p = 2 * l - q
      [h + 1.0 / 3, h, h - 1.0 / 3].map do |t|
        t += 1 if t.negative?
        t -= 1 if t > 1
        v = if t < 1.0 / 6 then p + (q - p) * 6 * t
            elsif t < 0.5 then q
            elsif t < 2.0 / 3 then p + (q - p) * (2.0 / 3 - t) * 6
            else p
            end
        v * 255
      end
    end

    # Relative luminance Y (0-1) of an sRGB colour (WCAG / IEC 61966-2-1).
    def luminance(rgb)
      r, g, b = rgb.map do |v|
        c = v / 255.0
        c <= 0.04045 ? c / 12.92 : ((c + 0.055) / 1.055)**2.4
      end
      0.2126 * r + 0.7152 * g + 0.0722 * b
    end

    # Light reflectance value 0 (black) - 100 (perfect white), approximated as Y x 100.
    def lrv(hex)
      (luminance(hex_to_rgb(hex)) * 100).round(1)
    end

    def contrast_ratio(a, b)
      la = luminance(hex_to_rgb(a))
      lb = luminance(hex_to_rgb(b))
      ((([la, lb].max + 0.05) / ([la, lb].min + 0.05))).round(2)
    end

    def temperature(hsl)
      h, s, = hsl
      return 'neutral' if s < 12

      h < 75 || h >= 330 ? 'warm' : (h.between?(75, 160) ? 'neutral-green' : 'cool')
    end

    # HSL lightness that gives the target LRV for this hue and saturation (LRV rises with L).
    def l_for_lrv(h, s, target)
      lo = 0.0
      hi = 100.0
      30.times do
        mid = (lo + hi) / 2
        (luminance(hsl_to_rgb([h, s, mid])) * 100 < target ? lo = mid : hi = mid)
      end
      (lo + hi) / 2
    end

    def with(hex, dh: 0, s: nil, l: nil)
      h0, s0, l0 = rgb_to_hsl(hex_to_rgb(hex))
      rgb_to_hex(hsl_to_rgb([h0 + dh, s || s0, l || l0]))
    end
  end

  calculator('color_scheme',
             category: 'interior',
             description: 'Builds an interior colour scheme from one base colour: monochrome, analogous, complementary, ' \
                          'split-complementary or triadic, given 60-30-10 roles (dominant walls, secondary furniture/' \
                          'floor, accent) plus a ceiling white and a trim colour, each with HSL, LRV (light reflectance) ' \
                          'and warm/cool; checks that the walls are light enough for the room and the accent stands out.',
             params: {
               base: { type: :string, default: '#8A9A7B', desc: 'base colour hex, e.g. sage #8A9A7B' },
               scheme: { type: :enum, values: %w[monochrome analogous complementary split_complementary triadic],
                         default: 'analogous' },
               mood: { type: :enum, values: %w[calm balanced bold], default: 'balanced',
                       desc: 'calm = soft muted walls; bold = deeper walls and a saturated accent' },
               room_light: { type: :enum, values: %w[bright normal dim], default: 'normal',
                             desc: 'dim = north-facing or small windows' }
             }) do |p|
    base = p[:base]
    h, s, l = Colour.rgb_to_hsl(Colour.hex_to_rgb(base))
    target = { 'calm' => 75, 'balanced' => 65, 'bold' => 45 }[p[:mood]]
    target = [target, 60].max if p[:room_light] == 'dim'
    wall_s = [[s * 0.35, 6].max, 18].min
    wall_l = Colour.l_for_lrv(h, wall_s, target + 0.6) # + margin for hex rounding
    off = case p[:scheme]
          when 'monochrome' then [0, 0]
          when 'analogous' then [30, -30]
          when 'complementary' then [180, 180]
          when 'split_complementary' then [150, 210]
          else [120, 240]
          end
    sec = Colour.rgb_to_hex(Colour.hsl_to_rgb([h + off[0] * (p[:scheme] == 'complementary' ? 0 : 1), [s * 0.5, 30].min,
                                               [l, 45].max.clamp(35, 60)]))
    sec = Colour.with(base, s: [s * 0.6, 35].min, l: 42) if %w[monochrome complementary].include?(p[:scheme])
    acc_s = p[:mood] == 'calm' ? [s, 45].min : [[s * 1.3, 55].max, 80].min
    acc = Colour.rgb_to_hex(Colour.hsl_to_rgb([h + off[1], acc_s, p[:mood] == 'bold' ? 40 : 45]))
    acc = Colour.with(base, s: acc_s, l: 30) if p[:scheme] == 'monochrome'
    ah, as, = Colour.rgb_to_hsl(Colour.hex_to_rgb(acc))
    acc = Colour.rgb_to_hex(Colour.hsl_to_rgb([ah, as, Colour.l_for_lrv(ah, as, [target - 32, 5].max)])) if (Colour.lrv(acc) - target).abs < 30
    roles = {
      dominant_60: Colour.rgb_to_hex(Colour.hsl_to_rgb([h, wall_s, wall_l])),
      secondary_30: sec,
      accent_10: acc,
      ceiling: Colour.rgb_to_hex(Colour.hsl_to_rgb([h, 4, 95])),
      trim: Colour.rgb_to_hex(Colour.hsl_to_rgb([h, 5, 91]))
    }
    palette = roles.map do |k, hex|
      hsl = Colour.rgb_to_hsl(Colour.hex_to_rgb(hex))
      [k, { hex: hex, hsl: hsl.map { |v| v.round }, lrv: Colour.lrv(hex), temperature: Colour.temperature(hsl) }]
    end.to_h
    wall_lrv = palette[:dominant_60][:lrv]
    min_wall = p[:room_light] == 'dim' ? 60 : 40
    acc_diff = (Colour.lrv(acc) - wall_lrv).abs
    {
      inputs: p,
      result: { base: { hex: Colour.hex_to_rgb(base) && base.upcase, lrv: Colour.lrv(base), hsl: [h, s, l].map(&:round) },
                palette: palette },
      checks: [
        { rule: 'Wall LRV for the room light', value: wall_lrv, limit: ">= #{min_wall}", ok: wall_lrv >= min_wall,
          source: 'typical practice (LRV and daylight)' },
        { rule: 'Ceiling LRV (bounces light back)', value: palette[:ceiling][:lrv], limit: '>= 80',
          ok: palette[:ceiling][:lrv] >= 80, source: 'typical practice; see lighting_lumen_method reflectance' },
        { rule: 'Accent stands out from the walls', value: acc_diff.round(1), limit: '>= 30 LRV points',
          ok: acc_diff >= 30, source: Colour::SRC_BS8300 }
      ],
      notes: ['60 % dominant (walls, large surfaces), 30 % secondary (floor, big furniture, joinery), 10 % accent ' \
              '(cushions, art, one chair, a niche) - a design rule of thumb.',
              'LRV here = relative luminance x 100 of the screen colour; real paint LRVs are on the maker\'s card - ' \
              'check them, and always test a 1 m2 sample on two walls in daylight and at night.',
              'Make a paint: define_material {name, color: hex}; then set_material on the walls.'],
      sources: [Colour::SRC_WCAG, Colour::SRC_BS8300]
    }
  end

  calculator('color_contrast_check',
             category: 'interior',
             description: 'Checks colour contrast between surfaces that must be told apart - wall/floor, wall/door, ' \
                          'door/frame, stair nosing/tread, worktop/front, switch/wall: LRV of each, the LRV difference ' \
                          '(>= 30 points, BS 8300) and the WCAG contrast ratio.',
             params: {
               pairs: { type: :array, required: true,
                        example: [['Wall', '#EDE8DF', 'Floor', '#8B6B4A'], ['Wall', '#EDE8DF', 'Door', '#F2EFE8']],
                        desc: '[[name A, hex A, name B, hex B], ...]' }
             }) do |p|
    rows = p[:pairs].map do |a, ha, b, hb|
      la = Colour.lrv(ha)
      lb = Colour.lrv(hb)
      d = (la - lb).abs.round(1)
      { a: a, a_hex: ha, a_lrv: la, b: b, b_hex: hb, b_lrv: lb, lrv_difference: d,
        contrast_ratio: Colour.contrast_ratio(ha, hb), ok: d >= 30 }
    end
    {
      inputs: p,
      result: { pairs: rows, failing: rows.reject { |r| r[:ok] }.map { |r| "#{r[:a]} / #{r[:b]}" } },
      checks: rows.map do |r|
        { rule: "#{r[:a]} vs #{r[:b]}", value: r[:lrv_difference], limit: '>= 30 LRV points', ok: r[:ok],
          source: Colour::SRC_BS8300 }
      end,
      notes: ['Contrast matters most where people must see an edge: floor vs wall, door vs wall, stair nosings, ' \
              'switches and handles, worktop vs floor. Tone-on-tone is fine for decorative surfaces.',
              'LRV is computed from the hex colour (screen sRGB); use the paint or tile maker\'s LRV for the final check.'],
      sources: [Colour::SRC_BS8300, Colour::SRC_WCAG]
    }
  end
end

module MzoryArchitect
  # Named palettes and room recipes from the user's "Interior Color Design System v1.0" (provided by the user),
  # with corrections: ceilings use a warm off-white (#F7F4EE) instead of pure #FFFFFF next to warm walls (its own
  # undertone rule), stairs get a contrasting nosing, and floor colours were added where the recipe had none
  # (living/family/minimal kitchen #C8BBA7 or #C6B9A5, bedroom oak #A58B6F, corridor = stair stone) so the
  # wall/floor contrast can be checked.
  module ColourLibrary
    PALETTES = {
      'modern_luxury' => { primary: '#F2EDE4', secondary: '#D4C4AE', tertiary: '#88796B', wood: '#49392D',
                           accent: '#B08D57', contrast: '#343434' },
      'modern_minimal' => { primary: '#F7F5F0', secondary: '#E2DED5', tertiary: '#B9B3A8', wood: '#A58B6F',
                            accent: '#56534E' },
      'classic_luxury' => { primary: '#F0E5D3', secondary: '#C8AE8B', wood: '#674A38', accent: '#6A2936',
                            metal: '#B99A59', contrast: '#3D3028' },
      'natural_organic' => { primary: '#F1EDE4', secondary: '#D5C9B7', green: '#A2A88D', deep_green: '#68735B',
                             wood: '#92765D', stone: '#C6B9A5' },
      'dark_luxury' => { primary: '#C5C0B8', secondary: '#776B61', deep: '#343638', wood: '#4A352B',
                         accent: '#98734D', light_contrast: '#F1EBDD' }
    }.freeze

    ROOMS = {
      'entrance' => { walls: '#F2EDE4', ceiling: '#F7F4EE', floor: '#C8BBA7', console: '#654735', metal: '#B08D57',
                      accents: '#343434' },
      'living' => { walls: '#F2EDE4', secondary_walls: '#D4C4AE', sofa: '#A99A88', accent_chairs: '#777B4E',
                    coffee_table: '#654735', carpet: '#DCCBB4', curtains: '#EDE1CD', metal: '#B08D57', floor: '#C8BBA7' },
      'family' => { walls: '#F4F1EA', sofa: '#B9AA97', furniture: '#92765D', cushions: '#A5AD91', carpet: '#D5CEC2',
                    details: '#343434', floor: '#C8BBA7' },
      'kitchen_warm' => { upper_cabinets: '#F2EDE4', lower_cabinets: '#654735', island: '#D5CEC2', countertop: '#E8E2D8',
                          backsplash: '#EDE1CD', handles: '#B08D57', appliances: '#343434', floor: '#C6B9A5', walls: '#F2EDE4' },
      'kitchen_minimal' => { cabinets: '#F7F5F0', island: '#B9B3A8', wood: '#A58B6F', countertop: '#E7E5E0',
                             metal: '#56534E', walls: '#F7F5F0', floor: '#C6B9A5' },
      'master_bedroom' => { walls: '#EDE1CD', headboard_wall: '#A99A88', bed: '#D5CEC2', bedding: '#F7F4EE',
                            curtains: '#DCCBB4', bedside: '#654735', accent: '#B08D57', floor: '#A58B6F' },
      'bathroom_light' => { marble: '#F1EBDD', stone: '#D5CEC2', vanity: '#654735', metal: '#B08D57', floor: '#C8BBA7',
                            walls: '#F1EBDD' },
      'bathroom_dark' => { stone: '#77736D', secondary_stone: '#343638', vanity: '#49392D', metal: '#B08D57',
                           light_contrast: '#F1EBDD', walls: '#77736D', floor: '#343638' },
      'corridor_stair' => { walls: '#F4F1EA', ceiling: '#F7F4EE', stair_stone: '#D5CEC2', stair_nosing: '#654735',
                            handrail: '#49392D', metal: '#B08D57', panels: '#D4C4AE', floor: '#D5CEC2' }
    }.freeze

    # Pairs that must be told apart (safety); others may be tone-on-tone on purpose.
    SAFETY = [%i[walls floor], %i[stair_stone stair_nosing], %i[walls handrail], %i[floor lower_cabinets],
              %i[floor island], %i[walls door]].freeze
  end

  calculator('color_palette_library',
             category: 'interior',
             description: 'Ready palettes from the house colour system: 5 master palettes (modern_luxury, modern_minimal, ' \
                          'classic_luxury, natural_organic, dark_luxury) or a room recipe (entrance, living, family, ' \
                          'kitchen_warm, kitchen_minimal, master_bedroom, bathroom_light, bathroom_dark, corridor_stair) ' \
                          'with every colour\'s LRV and warm/cool, the safety contrasts checked, and material names ready ' \
                          'for define_material (CATEGORY_MATERIAL_COLOUR_FINISH).',
             params: {
               palette: { type: :enum, values: ColourLibrary::PALETTES.keys + ColourLibrary::ROOMS.keys,
                          default: 'modern_luxury' }
             }) do |p|
    src = ColourLibrary::PALETTES[p[:palette]] || ColourLibrary::ROOMS[p[:palette]]
    rows = src.map do |role, hex|
      hsl = Colour.rgb_to_hsl(Colour.hex_to_rgb(hex))
      [role, { hex: hex, lrv: Colour.lrv(hex), temperature: Colour.temperature(hsl),
               material_name: "#{role.to_s.upcase}_#{hex.delete('#')}_#{%w[metal handles].include?(role.to_s) ? 'BRUSHED' : 'MATTE'}" }]
    end.to_h
    checks = ColourLibrary::SAFETY.filter_map do |a, b|
      next unless src[a] && src[b]

      d = (Colour.lrv(src[a]) - Colour.lrv(src[b])).abs.round(1)
      { rule: "#{a} vs #{b}", value: d, limit: '>= 30 LRV points', ok: d >= 30, source: Colour::SRC_BS8300 }
    end
    temps = rows.values.map { |r| r[:temperature] }.uniq - ['neutral']
    checks << { rule: 'Undertones agree', value: temps.join(', '), limit: 'one family (warm or cool)',
                ok: !(temps.include?('warm') && temps.include?('cool')), source: 'colour system rule 01' }
    {
      inputs: p,
      result: { palette: p[:palette], colours: rows },
      checks: checks,
      notes: ['Hex values are visual references: real wood, stone, metal and fabric differ - match physical samples.',
              'Make materials with define_material {name: material_name, color: hex}; one material per colour and finish, ' \
              'reused in every connected room (no near-duplicates).',
              'Approve one sample room (daylight and night, 2700-3000 K) before applying the palette to the whole house.'],
      sources: ['User-supplied "Interior Color Design System v1.0" (palettes and room recipes)', Colour::SRC_BS8300]
    }
  end
end

module MzoryArchitect
  calculator('room_value_map',
             category: 'interior',
             description: 'Aesthetic check of a whole room\'s colours: sorts every surface into light / mid / dark by LRV, ' \
                          'gives the area shares against the 60-30-10 value map, and checks that the room has a dark ' \
                          'anchor (depth), at least 3 textures, accents repeated about 3 times, one undertone family and ' \
                          'a signature element - with concrete fixes when the room is flat, too dark or too busy.',
             params: {
               surfaces: { type: :array, required: true,
                           example: [['Walls', '#F2EDE4', 38, 'lime plaster', 'base'], ['Floor', '#C8BBA7', 24, 'honed stone', 'base'],
                                     ['Sofa', '#A99A88', 6, 'boucle', 'secondary'], ['Rug', '#DCCBB4', 8, 'wool', 'secondary'],
                                     ['Coffee table', '#49392D', 1.5, 'walnut', 'dark'], ['Cushions', '#777B4E', 0.6, 'velvet', 'accent'],
                                     ['Art', '#777B4E', 1.2, 'canvas', 'accent'], ['Chair', '#777B4E', 1, 'velvet', 'accent'],
                                     ['Lamp and frames', '#171717', 0.5, 'matte metal', 'dark']],
                           desc: '[[name, hex, visible area m2, texture, role (base/secondary/accent/dark/signature)], ...]' }
             }) do |p|
    rows = p[:surfaces].map do |name, hex, area, texture, role|
      l = Colour.lrv(hex)
      band = l >= 60 ? 'light' : (l >= 20 ? 'mid' : 'dark')
      { name: name, hex: hex, area: area.to_f, texture: texture.to_s.downcase.strip, role: role.to_s, lrv: l, band: band,
        temperature: Colour.temperature(Colour.rgb_to_hsl(Colour.hex_to_rgb(hex))) }
    end
    total = rows.sum { |r| r[:area] }
    raise ArgumentError, 'give each surface a visible area > 0' unless total.positive?

    share = %w[light mid dark].map { |b| [b, (rows.select { |r| r[:band] == b }.sum { |r| r[:area] } / total * 100).round(1)] }.to_h
    textures = rows.map { |r| r[:texture] }.reject(&:empty?).uniq
    accents = rows.select { |r| r[:role] == 'accent' }
    acc_groups = accents.group_by { |r| r[:hex].upcase }.transform_values(&:size)
    temps = rows.map { |r| r[:temperature] }.uniq - ['neutral', 'neutral-green']
    signature = rows.any? { |r| r[:role] == 'signature' }
    fixes = []
    fixes << 'Too flat (no depth): add a dark anchor - a walnut or black piece, dark frames, a deep rug border or lamp bases.' if share['dark'] < 5
    fixes << 'Too dark for a living space: lighten the largest dark surface or add light textiles.' if share['dark'] > 20
    fixes << 'Light surfaces under 45 %: the room will feel heavy - lighten walls or ceiling.' if share['light'] < 45
    fixes << 'Almost no mid tones: add wood, linen or stone in the middle range to link light and dark.' if share['mid'] < 15
    fixes << 'Fewer than 3 textures: mix rough (plaster, boucle, wool), smooth (lacquer, marble) and soft (velvet, linen).' if textures.size < 3
    acc_groups.each { |hex, n| fixes << "Accent #{hex} appears #{n}x: repeat it about 3 times (e.g. cushion, art, vase)." if n < 3 }
    fixes << 'More than two accent colours: keep one, two at most.' if acc_groups.size > 2
    fixes << 'Warm and cool undertones mixed: move the odd ones into the same family.' if temps.include?('warm') && temps.include?('cool')
    fixes << 'No signature: give the house one memorable element (a walnut wall, a deep green kitchen, a marble bath) in 2-3 places.' unless signature
    {
      inputs: p,
      result: { value_map_pct: share, target_pct: { light: '50-70', mid: '20-40', dark: '5-15' }, textures: textures,
                accent_repeats: acc_groups, undertones: temps, surfaces: rows },
      checks: [
        { rule: 'Light share', value: share['light'], limit: '50-70 %', ok: share['light'].between?(50, 70), source: 'design rule of thumb' },
        { rule: 'Mid share', value: share['mid'], limit: '20-40 %', ok: share['mid'].between?(20, 40), source: 'design rule of thumb' },
        { rule: 'Dark anchor', value: share['dark'], limit: '5-15 %', ok: share['dark'].between?(5, 15), source: 'design rule of thumb' },
        { rule: 'Textures', value: textures.size, limit: '>= 3', ok: textures.size >= 3, source: 'design rule of thumb' },
        { rule: 'Accents repeated', value: acc_groups.values.min || 0, limit: '~3 times each', ok: acc_groups.empty? || acc_groups.values.min >= 3,
          source: 'design rule of thumb' },
        { rule: 'One undertone family', value: temps.join(', '), limit: 'warm or cool', ok: !(temps.include?('warm') && temps.include?('cool')),
          source: 'colour system rule 01' }
      ],
      notes: fixes.empty? ? ['Balanced room: light base, linking mid tones, a dark anchor, repeated accents and varied textures.'] : fixes,
      sources: ['Value map 60/30/10 by lightness, texture and repetition rules: professional rules of thumb, not standards.',
                Colour::SRC_WCAG]
    }
  end
end
