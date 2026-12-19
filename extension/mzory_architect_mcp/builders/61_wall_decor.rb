# frozen_string_literal: true

module MzoryArchitect
  # Wall decor composed like a designer does it: one wall treatment (boiserie, fluted panel, timber slats, wave slats,
  # framed plaster panels, travertine cladding, an arched feature) plus one focal piece on the furniture axis (art,
  # pair, triptych, gallery wall, round or arched mirror, ceramic plates, shelves, layered sculpture) and a sconce pair.
  # Local frame: origin = left end of the wall FACE at floor level, the wall runs along +X, the room is on the -Y side
  # (the convention of wall_frame_art, wall_sconce and floating_shelves). Different rooms get different compositions
  # through the same log as varied_furniture.
  module WallDecorKit
    TREATMENTS = {
      'modern' => %w[fluted plaster_panels stone wave slats], 'minimal' => %w[plaster_panels slats none],
      'japandi' => %w[slats plaster_panels fluted], 'organic' => %w[arch plaster_panels wave fluted],
      'classic' => %w[boiserie arch plaster_panels], 'majlis' => %w[boiserie stone arch fluted]
    }.freeze
    FOCALS = {
      'modern' => %w[art triptych mirror_round gallery sculpture], 'minimal' => %w[art mirror_round triptych],
      'japandi' => %w[art shelves plates], 'organic' => %w[mirror_arch plates sculpture art],
      'classic' => %w[art art_pair mirror_arch gallery], 'majlis' => %w[mirror_arch art plates art_pair]
    }.freeze
    ALL_TREATMENTS = %w[none boiserie fluted slats wave plaster_panels stone arch].freeze
    ALL_FOCALS = %w[none art art_pair triptych gallery mirror_round mirror_arch plates shelves sculpture].freeze

    module_function

    # World position of a point given in the wall's local frame (x along the wall, y toward the wall face).
    def world_point(p, x, y)
      a = p[:rotation] * Math::PI / 180
      o = p[:origin]
      [o[0] + x * Math.cos(a) - y * Math.sin(a), o[1] + x * Math.sin(a) + y * Math.cos(a), o[2]]
    end

    # Mixes a hex colour toward another (t = 0 keeps a, 1 gives b).
    def mix(a, b, t)
      ra = Colour.hex_to_rgb(a)
      rb = Colour.hex_to_rgb(b)
      Colour.rgb_to_hex(ra.zip(rb).map { |x, y| x + (y - x) * t })
    end

    def part(e, x, y, z, w, d, h, mat, name)
      Geo.part(e, x, y, z, w, d, h, material: mat, name: name)
    end

    # A flat piece with any outline in the wall plane: front face at y = -front, back at y = -front + t.
    def plate(e, poly_xz, front, t, mat, name)
      g = e.add_group
      Geo.xz_extrude(g.entities, poly_xz, t, -front)
      Geo.style(g, name: name, material: mat)
    end

    def circle(cx, cz, r, n = 32)
      (0...n).map { |i| a = 2 * Math::PI * i / n; [cx + r * Math.cos(a), cz + r * Math.sin(a)] }
    end

    # Arch outline: straight sides up to the springing line, a half circle on top.
    def arch(x0, z0, w, h, n = 16)
      r = w / 2.0
      spring = z0 + h - r
      pts = [[x0, z0], [x0 + w, z0], [x0 + w, spring]]
      (1...n).each { |i| a = Math::PI * i / n; pts << [x0 + r + r * Math.cos(a), spring + r * Math.sin(a)] }
      pts << [x0, spring]
      pts
    end

    def clear?(x1, x2, openings)
      openings.none? { |ox, ow, _s, _h| x2 > ox && x1 < ox + ow }
    end

    # -------------------------------------------------------------- treatments (drawn in local wall coordinates)
    def fluted(ctx, e, x1, x2, h, mat, openings)
      r = 15.0
      pitch = 2 * r
      part(e, x1, -18, 0, x2 - x1, 18, h, mat, 'MDF backing 18')
      name = format('Flute R%d H%d %s', r, h, mat)
      dn = ctx.model.definitions[name] || begin
        d = ctx.model.definitions.add(name)
        half = (0..10).map { |i| a = Math::PI + Math::PI * i / 10; [r * Math.cos(a), r * Math.sin(a)] }
        Geo.extrude_up(d.entities, half, h, 0)
        d
      end
      n = 0
      x = x1 + r
      while x + r <= x2
        if clear?(x - r, x + r, openings)
          i = e.add_instance(dn, Geom::Transformation.new(Units.pt(x, -18, 0)))
          i.material = ctx.mat(mat)
          n += 1
        end
        x += pitch
      end
      "fluted MDF panel, #{n} half-round flutes R#{r.round} at #{pitch.round} mm"
    end

    def wave(e, x1, x2, h, mat, backing, openings, seed)
      w = 40.0
      gap = 15.0
      part(e, x1, -9, 0, x2 - x1, 9, h, backing, 'Acoustic felt 9')
      lam = 1800.0 + (seed % 5) * 200
      n = 0
      x = x1
      while x + w <= x2
        if clear?(x, x + w, openings)
          depth = 25 + 45 * (1 + Math.sin(2 * Math::PI * (x - x1) / lam)) / 2.0
          part(e, x, -9 - depth, 0, w, depth, h, mat, 'Wave slat')
          n += 1
        end
        x += w + gap
      end
      "wave wall: #{n} slats 40 mm, depth 25-70 mm on a #{lam.round} mm wave"
    end

    def plaster_panels(e, x1, x2, h, paint, accent, trim, openings)
      count = [((x2 - x1) / 1300.0).round, 1].max
      bay = (x2 - x1) / count
      made = 0
      count.times do |i|
        a = x1 + i * bay + 60
        b = x1 + (i + 1) * bay - 60
        next unless clear?(a, b, openings)

        z0 = 150.0
        z1 = h - 120.0
        part(e, a, -10, z0, b - a, 10, z1 - z0, accent, 'Limewash panel')
        [[a - 12, z0 - 12, b - a + 24, 12], [a - 12, z1, b - a + 24, 12]].each { |px, pz, pw, ph| part(e, px, -16, pz, pw, 16, ph, trim, 'Trim') }
        [[a - 12, z0, 12, z1 - z0], [b, z0, 12, z1 - z0]].each { |px, pz, pw, ph| part(e, px, -16, pz, pw, 16, ph, trim, 'Trim') }
        made += 1
      end
      part(e, x1, -14, 0, x2 - x1, 14, 120, paint, 'Skirting 120')
      "#{made} limewash panels in #{trim} trims, skirting 120"
    end

    def stone(e, x1, x2, h, mat, openings)
      sw = 600.0
      sh = 1200.0
      joint = 3.0
      n = 0
      x = x1
      while x < x2 - 1
        w = [sw, x2 - x].min
        if clear?(x, x + w, openings)
          z = 0.0
          while z < h - 1
            hh = [sh, h - z].min
            part(e, x + joint / 2, -20, z + joint / 2, w - joint, 20, hh - joint, mat, 'Stone slab 20')
            n += 1
            z += sh
          end
        end
        x += sw
      end
      "#{n} slabs 600x1200x20 with 3 mm joints (book-matched look: rotate every other slab in the render)"
    end

    def arch_feature(e, xc, w, h, accent, frame, light)
      x0 = xc - w / 2.0
      plate(e, arch(x0 - 90, 0, w + 180, h + 90), 40, 40, frame, 'Arch surround')
      plate(e, arch(x0, 0, w, h), 15, 15, accent, 'Arch panel (limewash)')
      part(e, x0 + 30, -40, h - w / 2.0 - 30, w - 60, 25, 8, light, 'Hidden LED') if light
      "arched feature #{w.round}x#{h.round}, 90 mm surround standing 25 mm proud of the limewash panel"
    end

    # -------------------------------------------------------------- focal pieces
    def canvas_composition(e, x0, z0, w, h, front, colours, seed)
      rng = Random.new(seed)
      bg, c1, c2 = colours
      part(e, x0, -front, z0, w, 4, h, bg, 'Canvas')
      case seed % 3
      when 0 # two soft arcs
        plate(e, circle(x0 + w * (0.35 + rng.rand * 0.2), z0 + h * 0.35, [w, h].min * 0.28, 24), front + 1.5, 1.5, c1, 'Paint shape')
        plate(e, circle(x0 + w * 0.68, z0 + h * 0.66, [w, h].min * 0.16, 24), front + 3, 1.5, c2, 'Paint shape')
      when 1 # colour field with a horizon
        part(e, x0 + w * 0.06, -front - 1.5, z0 + h * 0.06, w * 0.88, 1.5, h * (0.38 + rng.rand * 0.12), c1, 'Paint field')
        part(e, x0 + w * 0.06, -front - 3, z0 + h * 0.52, w * 0.88, 1.5, h * 0.03, c2, 'Paint line')
      else # arch shape
        aw = w * 0.5
        plate(e, arch(x0 + (w - aw) / 2, z0 + h * 0.12, aw, h * 0.72), front + 1.5, 1.5, c1, 'Paint arch')
      end
    end

    def frame(e, x0, z0, w, h, fw, fd, mat)
      part(e, x0, -fd, z0, w, fd, fw, mat, 'Frame bottom')
      part(e, x0, -fd, z0 + h - fw, w, fd, fw, mat, 'Frame top')
      part(e, x0, -fd, z0 + fw, fw, fd, h - 2 * fw, mat, 'Frame left')
      part(e, x0 + w - fw, -fd, z0 + fw, fw, fd, h - 2 * fw, mat, 'Frame right')
    end

    def framed_art(e, x0, z0, w, h, classic, wood, colours, seed)
      fw = classic ? 70.0 : 22.0
      fd = classic ? 45.0 : 35.0
      fmat = classic ? 'gilt_antique' : wood
      frame(e, x0, z0, w, h, fw, fd, fmat)
      mat_w = classic ? 0 : [w, h].min * 0.07 # white passe-partout on modern frames
      part(e, x0 + fw, -fd * 0.6, z0 + fw, w - 2 * fw, 3, h - 2 * fw, '#F3EFE7', 'Mount board') if mat_w.positive?
      canvas_composition(e, x0 + fw + mat_w, z0 + fw + mat_w, w - 2 * (fw + mat_w), h - 2 * (fw + mat_w), fd * 0.6 + 4, colours, seed)
    end

    def round_mirror(e, xc, zc, d, metal)
      plate(e, circle(xc, zc, d / 2.0, 48), 30, 28, metal, 'Mirror frame')
      plate(e, circle(xc, zc, d / 2.0 - 22, 48), 32, 4, 'mirror', 'Mirror glass')
      "round mirror D#{d.round} in a 22 mm #{metal} rim"
    end

    def arch_mirror(e, xc, z0, w, h, metal)
      plate(e, arch(xc - w / 2.0, z0, w, h, 20), 30, 28, metal, 'Mirror frame')
      plate(e, arch(xc - w / 2.0 + 25, z0 + 25, w - 50, h - 50, 20), 32, 4, 'mirror', 'Mirror glass')
      "arched mirror #{w.round}x#{h.round}"
    end

    def plates(e, xc, zc, w, colours, seed)
      rng = Random.new(seed)
      spots = [[0, 0, 0.34], [-0.36, 0.18, 0.22], [0.34, 0.22, 0.24], [-0.3, -0.26, 0.2], [0.3, -0.24, 0.18], [0.02, 0.4, 0.16],
               [0.04, -0.42, 0.15]]
      spots.each_with_index do |(u, v, r), i|
        rad = w * r / 2.0 * (0.92 + rng.rand * 0.16)
        cx = xc + u * w
        cz = zc + v * w
        col = colours[i % colours.size]
        plate(e, circle(cx, cz, rad, 36), 14, 12, col, 'Ceramic plate')
        plate(e, circle(cx, cz, rad * 0.62, 36), 16, 2, mix(col, '#FFFFFF', 0.25), 'Plate well glaze')
      end
      "#{spots.size} ceramic plates, D#{(w * 0.15).round}-#{(w * 0.35).round}, hung on disc hangers"
    end

    def sculpture(e, xc, zc, w, metal, colours)
      plate(e, circle(xc - w * 0.12, zc + w * 0.05, w * 0.34, 40), 20, 18, colours[0], 'Plaster disc')
      plate(e, circle(xc + w * 0.16, zc - w * 0.08, w * 0.24, 40), 45, 25, metal, 'Brass disc')
      plate(e, circle(xc + w * 0.02, zc + w * 0.18, w * 0.12, 32), 60, 15, colours[1], 'Ceramic disc')
      'layered wall sculpture of three discs (plaster, brass, ceramic) at 20, 45 and 60 mm'
    end

    def shelf_props(e, x0, top, len, wood, colours, seed)
      rng = Random.new(seed)
      x = x0 + len * 0.1
      3.times do |k|
        hh = 190 + rng.rand * 50
        part(e, x + k * 32, -230, top, 28, 180, hh, colours[k % colours.size], 'Book')
      end
      vx = x0 + len * 0.62
      g = e.add_group
      Geo.revolve(g.entities, [[0, 0], [55, 0], [70, 60], [62, 160], [30, 220], [34, 260], [0, 260]], vx, -130, segments: 24)
      Geo.style(g, name: 'Vase', material: colours[-1])
      part(e, x0 + len * 0.82, -200, top, 140, 140, 40, wood, 'Wood block')
    end
  end

  builder('wall_decor',
          category: 'decor',
          description: 'Decorates one wall like an interior designer: a wall treatment (boiserie, fluted panel, timber slats, ' \
                       'wave slats, framed limewash panels, travertine slabs, arched feature) plus a focal piece on the ' \
                       'furniture axis (abstract art, pair, triptych, gallery wall, round or arched mirror, ceramic plates, ' \
                       'shelves, layered sculpture) and a sconce pair, in the house palette. auto = a composition not used in ' \
                       'other rooms. Origin = left end of the wall face at floor; wall along +X; room on the -Y side.',
          params: {
            origin: { type: :point, default: [0, 0, 0] },
            rotation: { type: :number, default: 0 },
            length: { type: :number, default: 4000, min: 600, desc: 'wall length, mm' },
            ceiling_height: { type: :number, default: 2800, min: 2200 },
            room: { type: :string, default: 'room' },
            style: { type: :enum, values: WallDecorKit::TREATMENTS.keys, default: 'modern' },
            treatment: { type: :enum, values: ['auto'] + WallDecorKit::ALL_TREATMENTS, default: 'auto' },
            focal: { type: :enum, values: ['auto'] + WallDecorKit::ALL_FOCALS, default: 'auto' },
            zone: { type: :enum, values: %w[auto feature full], default: 'auto',
                    desc: 'treatment over the whole wall or a feature zone behind the furniture' },
            furniture_width: { type: :number, default: 0, min: 0, desc: 'sofa / bed / console against this wall; 0 = free wall' },
            furniture_top: { type: :number, default: 0, min: 0, desc: 'top of that furniture (sofa back ~850, headboard ~1200)' },
            centre: { type: :number, default: -1, desc: 'x of the furniture axis along the wall; -1 = middle' },
            sconces: { type: :enum, values: %w[auto none pair], default: 'auto' },
            bedside: { type: :boolean, default: false, desc: 'bed wall: sconces lower, beside the headboard' },
            openings: { type: :array, default: [], desc: '[[x, width, sill, head], ...] windows/doors on this wall to keep clear' },
            seed: { type: :integer, default: 0, desc: '0 = from the room name' }
          }) do |p, ctx|
    k = WallDecorKit
    len = p[:length]
    ceil = p[:ceiling_height]
    room = p[:room].strip.downcase
    style = p[:style]
    seed = p[:seed].zero? ? (room.sum(16) + 7) : p[:seed]
    openings = p[:openings].map { |o| o.map { |v| Float(v) } }
    xc = p[:centre].negative? ? len / 2.0 : p[:centre]
    pal = Variety.palette(ctx.model)
    walls = Variety.colours(pal, 'walls')
    accent = Variety.colours(pal, 'accent')
    deep = Variety.colours(pal, 'deep')
    uph = Variety.colours(pal, 'upholstery')
    paint = walls[0] || '#EDE8DF'
    metal = pal['metal'].to_s.empty? ? 'brass_brushed' : pal['metal']
    wood = Variety.wood_key(Variety.colours(pal, 'wood')[0])
    classic = %w[classic majlis].include?(style)

    # ---- choose what this wall gets: the least used treatment and focal of this style in the model
    log = Variety.log(ctx.model)
    walls_done = log.select { |e| e['type'] == 'wall' }
    pick = lambda do |list, key, given|
      return given unless given == 'auto'

      list.min_by { |v| [walls_done.count { |e| e[key] == v }, (list.index(v) + seed) % list.size] }
    end
    treatment = pick.call(k::TREATMENTS[style], 'treatment', p[:treatment])
    focal = pick.call(k::FOCALS[style], 'focal', p[:focal])
    focal = 'none' if focal == 'shelves' && p[:furniture_width].positive? && p[:furniture_top] > 1100 # no shelves over a headboard

    lay = ctx.calc('wall_decor_layout', { wall_length: len, ceiling_height: ceil, furniture_width: p[:furniture_width],
                                          furniture_top: p[:furniture_top], focal: focal == 'none' ? 'art' : focal,
                                          bedside: p[:bedside], seed: seed })[:result]
    fw = lay[:width]
    fh = lay[:height]
    zb = lay[:bottom]
    if focal != 'none' && !k.clear?(xc - fw / 2.0, xc + fw / 2.0, openings)
      ctx.warn('The focal piece would overlap a window or door: it was left out. Move "centre" to a solid stretch of wall.')
      focal = 'none'
    end
    zone = p[:zone] == 'auto' ? (p[:furniture_width].positive? && %w[fluted stone wave arch].include?(treatment) ? 'feature' : 'full') : p[:zone]
    if zone == 'feature'
      half = [[p[:furniture_width], fw].max / 2.0 + 450, 900].max
      x1 = [xc - half, 0].max
      x2 = [xc + half, len].min
    else
      x1 = 0.0
      x2 = len
    end
    did = []
    accent_paint = k.mix(deep[0] || '#8A8178', paint, 0.55)
    g = Geo.group(ctx.entities, name: format('Wall decor %s %s+%s %d', room, treatment, focal, len.round), tag: :decor)
    e = g.entities
    front = 0.0 # how far the treatment stands out: the focal piece hangs on it
    case treatment
    when 'boiserie'
      ctx.build('wall_panelling', { origin: k.world_point(p, len, 0),
                                    rotation: p[:rotation] + 180, length: len, height: ceil - 20, style: 'boiserie',
                                    material: paint, accent_material: classic ? 'gilt_antique' : paint })
      did << "boiserie #{len.round} mm, mouldings #{classic ? 'gilded' : 'in the wall colour'}"
      front = 20
    when 'fluted'
      did << k.fluted(ctx, e, x1, x2, ceil - 20, uph[0] ? k.mix(uph[0], paint, 0.4) : paint, openings)
      front = 33
    when 'slats'
      ctx.build('wall_panelling', { origin: k.world_point(p, x2, 0), rotation: p[:rotation] + 180, length: x2 - x1, height: ceil - 20,
                                    style: 'slats', material: wood })
      did << "#{wood} slats on black felt, #{(x2 - x1).round} mm"
      front = 29
    when 'wave'
      did << k.wave(e, x1, x2, ceil - 20, wood, 'felt_black', openings, seed)
      front = 80
    when 'plaster_panels'
      did << k.plaster_panels(e, x1, x2, ceil, paint, accent_paint, classic ? 'gilt_antique' : (metal == 'steel_black' ? 'steel_black' : 'bronze_antique'), openings)
      front = 16
    when 'stone'
      did << k.stone(e, x1, x2, ceil - 20, 'stone_travertine', openings)
      front = 20
    when 'arch'
      hi = [len - 300, 2400].min
      aw = [[p[:furniture_width] * 0.75, fw + 300].max, 900].max.clamp([900, hi].min, hi)
      ah = ceil - 300
      did << k.arch_feature(e, xc, aw, ah, accent_paint, paint, 'light_warm_glow')
      front = 40
    end

    f = e.add_group # every focal piece hangs on the treatment's face: drawn on the wall, then moved out by "front"
    f.name = "Focal #{focal}"
    fe = f.entities
    colours = [k.mix(uph[0] || '#E9E1D3', '#FFFFFF', 0.3), accent[0] || '#B08D57', deep[0] || '#49392D']
    case focal
    when 'art'
      k.framed_art(fe, xc - fw / 2.0, zb, fw, fh, classic, wood, colours, seed)
      did << "abstract painting #{fw}x#{fh}, bottom at #{zb}"
    when 'art_pair'
      w2 = (fw - 80) / 2.0
      [xc - fw / 2.0, xc + 40].each_with_index { |x, i| k.framed_art(fe, x, zb, w2, fh, classic, wood, colours.rotate(i), seed + i) }
      did << "pair of paintings #{w2.round}x#{fh}, 80 mm apart"
    when 'triptych'
      w3 = (fw - 120) / 3.0
      3.times { |i| k.framed_art(fe, xc - fw / 2.0 + i * (w3 + 60), zb, w3, fh, classic, wood, colours.rotate(i), seed + i) }
      did << "triptych 3 x #{w3.round}x#{fh}, 60 mm gaps"
    when 'gallery'
      lay[:frames].each_with_index do |(x, z, w, h), i|
        k.framed_art(fe, xc - fw / 2.0 + x, zb + z, w, h, classic, i.even? ? wood : 'steel_black', colours.rotate(i % 3), seed + i)
      end
      did << "gallery wall of #{lay[:frames].size} frames inside #{fw}x#{fh}, 60 mm gaps on one spine"
    when 'mirror_round'
      did << k.round_mirror(fe, xc, zb + fh / 2.0, fw, metal)
    when 'mirror_arch'
      did << k.arch_mirror(fe, xc, zb, fw, fh, classic ? 'gilt_antique' : metal)
    when 'plates'
      did << k.plates(fe, xc, zb + fh / 2.0, fw, [paint, colours[0], accent[0] || '#B08D57', k.mix(deep[0] || '#68735B', paint, 0.3)], seed)
    when 'sculpture'
      did << k.sculpture(fe, xc, zb + fh / 2.0, fw, metal, colours)
    when 'shelves'
      sl = [fw, 600].max
      ctx.build('floating_shelves', { origin: k.world_point(p, xc - sl / 2.0, -front), rotation: p[:rotation], length: sl, count: 2,
                                      first_height: zb + 40, spacing: 380, material: wood })
      2.times { |i| k.shelf_props(fe, xc - sl / 2.0, zb + 40 + i * 380, sl, wood, colours, seed + i) }
      did << "two floating #{wood} shelves #{sl.round} mm with books, a vase and a wood block"
    end
    f.transform!(Geom::Transformation.new(Units.pt(0, -front, 0))) if front.positive?

    want_sconces = p[:sconces] == 'pair' || (p[:sconces] == 'auto' && style != 'minimal' && (p[:furniture_width].positive? || classic))
    if want_sconces && focal != 'none'
      sc = WallDecorRules.sconces(fw, p[:furniture_width], p[:furniture_top], p[:bedside])
      xs = [xc - sc[:x], xc + sc[:x]].select { |x| x > 150 && x < len - 150 && k.clear?(x - 100, x + 100, openings) }
      n = walls_done.size # another room, another sconce: arms and finish move on with every decorated wall
      finish = ([metal] + %w[bronze_antique steel_black brass_brushed gilt_antique] - [metal]).uniq[n % 4]
      finish = metal if n.zero?
      xs.each do |x|
        ctx.build('wall_sconce', { origin: k.world_point(p, x, -front), rotation: p[:rotation], mount_height: sc[:mount_height],
                                   style: classic ? 'candle' : 'shade', arms: classic ? [2, 1, 3][n % 3] : 1, finish: finish })
      end
      did << "#{xs.size} sconces at #{sc[:mount_height]} mm, #{(2 * sc[:x]).round} mm apart" unless xs.empty?
    end

    Geo.place(g, p[:origin], p[:rotation])
    ctx.track(g)
    log << { 'type' => 'wall', 'room' => room, 'treatment' => treatment, 'focal' => focal, 'style' => style }
    Variety.save_log(ctx.model, log)
    ctx.note("Wall of #{room}: #{did.join('; ')}.")
    ctx.note('Painting colours come from the house palette; for a real artwork use define_material with its image on the Canvas.') if focal.start_with?('art', 'triptych', 'gallery')
    ctx.warn('Treatment over a window or door zone was skipped there; check the openings list.') unless openings.empty?
    { treatment: treatment, focal: focal, zone: zone, focal_size: [fw, fh], focal_bottom: zb, palette: pal['id'] }
  end

end
