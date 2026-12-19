# frozen_string_literal: true

module MzoryArchitect
  # How big and how high things go on a wall: art over a sofa or a bed, mirrors over a console, gallery walls, sconces.
  # Pure maths (no SketchUp objects). These are interior-design practice, not code requirements - the sources say so.
  module WallDecorRules
    SRC_GALLERY = 'Typical gallery practice: centre of a picture (or of a whole group) about 57 in (1450 mm) above the floor, ' \
                  'eye height; art advisors also use 60 in (1525 mm) (rule of thumb) - ' \
                  'https://www.apartmenttherapy.com/how-to-hang-artwork-properly-57-inches-above-the-floor-6174'
    SRC_ABOVE = 'Typical practice: over a sofa, bed or desk the bottom of the frame 7-10 in (180-250 mm) above the furniture ' \
                '(rule of thumb) - https://www.framebridge.com/blog/how-to-hang-your-art ; width about 2/3 of the furniture ' \
                '(designers\' rule of thumb)'
    SRC_GAP = 'Typical practice for gallery walls: 2-3 in (50-75 mm) between frames, the group hung as one piece on 57 in ' \
              '(rule of thumb) - https://www.bobvila.com/articles/how-high-to-hang-pictures/'
    SRC_SCONCE = 'Typical lighting practice: wall sconces 60-66 in (1525-1675 mm) to the centre - ' \
                 'https://www.lumens.com/wall-sconces/white-paper/ ; bedside 55-65 in (1400-1650 mm) - ' \
                 'https://www.montreallighting.com/blogs/lighting-guides/wall-sconce-height (rules of thumb)'
    SRC_NEUFERT = "Neufert, Architects' Data, 4th ed. (Wiley-Blackwell, 2012) - eye height of standing and sitting adults"

    module_function

    # Size and position of the focal piece. furniture_width 0 = free wall.
    def focal(wall_length, ceiling, furniture_width, furniture_top, kind = 'art')
      free = furniture_width.to_f <= 0
      if free
        w = (wall_length * 0.4).clamp(600.0, 1400.0)
        centre = 1500.0
      else
        hi = [2200.0, wall_length - 300].min
        w = (furniture_width * 0.66).clamp([500.0, hi].min, hi)
        centre = nil
      end
      h = case kind
          when 'mirror_round', 'plates', 'sculpture' then w = [w, 1200.0].min; w
          when 'mirror_arch' then w = [w, 1100.0].min; [w * 1.6, ceiling - (free ? 600 : furniture_top + 400)].min
          when 'gallery', 'shelves' then [w * 0.62, 1100.0].min
          when 'triptych' then w * 0.42
          else w * 0.72
          end
      bottom = free ? centre - h / 2.0 : furniture_top + 200.0
      top_room = ceiling - 250.0
      if bottom + h > top_room
        h = [top_room - bottom, 300.0].max
      end
      { width: w.round, height: h.round, bottom: bottom.round, centre_height: (bottom + h / 2.0).round }
    end

    # Gallery wall: n frames inside a w x h outline, gap mm, two rows meeting on one horizontal line (the "spine").
    # Returns [[x_left, z_bottom, width, height], ...] measured from the outline's bottom-left corner.
    def gallery(w, h, n, gap = 60, seed = 1)
      n = n.clamp(3, 9)
      top_n = (n / 2.0).ceil
      low_n = n - top_n
      spine = h * 0.52
      rows = [[top_n, spine + gap / 2.0, h - spine - gap / 2.0, :up], [low_n, 0.0, spine - gap / 2.0, :down]]
      rng = Random.new(seed)
      out = []
      rows.each do |count, z0, rh, side|
        next if count.zero?

        weights = Array.new(count) { 0.7 + rng.rand * 0.8 }
        free = w - gap * (count - 1)
        x = 0.0
        weights.each do |wt|
          fw = free * wt / weights.sum
          fh = rh * (0.62 + rng.rand * 0.38)
          z = side == :up ? z0 : z0 + rh - fh # every frame touches the spine: that line holds the group together
          out << [x.round, z.round, fw.round, fh.round]
          x += fw + gap
        end
      end
      out
    end

    # x of a pair of sconces either side of a piece centred on 0, and their mount height.
    def sconces(piece_width, furniture_width, furniture_top, bedside)
      half = [piece_width / 2.0 + 250, furniture_width / 2.0 + (bedside ? 150 : 0)].max
      height = if bedside then 1450.0
               elsif furniture_top.positive? then [furniture_top + 700.0, 1650.0].max
               else 1650.0
               end
      { x: half.round, mount_height: height.round }
    end
  end

  calculator('wall_decor_layout',
             category: 'interior',
             description: 'Sizes and positions wall decor like an interior designer: the focal piece (art, mirror, gallery, ' \
                          'shelves) at about 2/3 of the furniture width with its bottom 150-250 mm above it, or centred at ' \
                          '1450-1525 mm on a free wall; gallery-wall frames on one spine with 50-75 mm gaps; sconce pair ' \
                          'positions and heights. Typical practice, with checks.',
             params: {
               wall_length: { type: :number, default: 4000, min: 600 },
               ceiling_height: { type: :number, default: 2800, min: 2200 },
               furniture_width: { type: :number, default: 2400, min: 0, desc: '0 = free wall' },
               furniture_top: { type: :number, default: 850, min: 0, desc: 'top of the sofa back / console / headboard' },
               focal: { type: :enum, values: %w[art art_pair triptych gallery mirror_round mirror_arch plates shelves sculpture],
                        default: 'art' },
               frames: { type: :integer, default: 6, min: 3, max: 9, desc: 'gallery only' },
               bedside: { type: :boolean, default: false, desc: 'sconces beside a bed' },
               seed: { type: :integer, default: 1 }
             }) do |p|
    f = WallDecorRules.focal(p[:wall_length], p[:ceiling_height], p[:furniture_width], p[:furniture_top], p[:focal])
    frames = p[:focal] == 'gallery' ? WallDecorRules.gallery(f[:width], f[:height], p[:frames], 60, p[:seed]) : []
    sc = WallDecorRules.sconces(f[:width], p[:furniture_width], p[:furniture_top], p[:bedside])
    ratio = p[:furniture_width].positive? ? (100.0 * f[:width] / p[:furniture_width]).round : nil
    above = p[:furniture_width].positive? ? f[:bottom] - p[:furniture_top] : nil
    checks = []
    checks << { rule: 'Width vs furniture', value: "#{ratio} %", limit: '60-75 %', ok: ratio.between?(55, 80), source: WallDecorRules::SRC_ABOVE } if ratio
    checks << { rule: 'Gap above furniture', value: above, limit: '150-250 mm', ok: above.between?(150, 250), source: WallDecorRules::SRC_ABOVE } if above
    if p[:furniture_width].zero?
      checks << { rule: 'Centre height', value: f[:centre_height], limit: '1450-1525 mm', ok: f[:centre_height].between?(1450, 1525),
                  source: WallDecorRules::SRC_GALLERY }
    end
    checks << { rule: 'Room below ceiling', value: p[:ceiling_height] - f[:bottom] - f[:height], limit: '>= 250 mm',
                ok: p[:ceiling_height] - f[:bottom] - f[:height] >= 249, source: 'rule of thumb' }
    { inputs: p, result: f.merge(frames: frames, sconce_offset: sc[:x], sconce_height: sc[:mount_height]),
      checks: checks,
      notes: ['Hang the group as one piece: its outer outline follows these rules, not each frame.',
              'Fix to masonry with plugs and screws or a French cleat; heavy mirrors (> 15 kg) need two fixings into solid wall.'],
      sources: [WallDecorRules::SRC_GALLERY, WallDecorRules::SRC_ABOVE, WallDecorRules::SRC_GAP, WallDecorRules::SRC_SCONCE,
                WallDecorRules::SRC_NEUFERT] }
  end
end
