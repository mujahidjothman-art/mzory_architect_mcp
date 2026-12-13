# frozen_string_literal: true

module MzoryArchitect
  # Luminaires and lighting layouts. Every luminaire has a visible emitting
  # surface (light_emitter / light_warm_glow) so renders and views read as lit.
  module ClassicKit
    module_function

    def downlight_def(model, dia, trim_mat)
      definition(model, format('MZ Downlight D%d %s', dia.round, trim_mat)) do |e|
        r = dia / 2.0
        sub(e, 'Trim ring', trim_mat) { |g| Geo.cylinder(g, 0, 0, -6, r, 6, segments: 24) }
        sub(e, 'Reflector', 'aluminium_silver') { |g| Geo.cylinder(g, 0, 0, -6.5, r * 0.78, 0.5, segments: 24) }
        sub(e, 'Lens (emitter)', 'light_emitter') { |g| Geo.cylinder(g, 0, 0, -8, r * 0.55, 2, segments: 24) }
        sub(e, 'Housing (above ceiling)', 'aluminium_dark') { |g| Geo.cylinder(g, 0, 0, 0, r * 0.8, dia * 0.8, segments: 16) }
      end
    end

    # Small flame/bulb: revolved teardrop with a glowing material.
    def flame_def(model, h, r)
      definition(model, format('MZ Flame bulb %dx%d', r.round, h.round)) do |e|
        prof = (0..8).map do |i|
          a = -90 + 180.0 * i / 8
          rr = r * Math.cos(a * Math::PI / 180) * (1 - 0.35 * (i / 8.0))
          [[rr, 0].max, h * 0.5 + h * 0.5 * Math.sin(a * Math::PI / 180)]
        end
        sub(e, 'Flame bulb (emitter)', 'light_warm_glow') { |g| Geo.revolve(g, dedupe(prof), 0, 0, segments: 10) }
      end
    end

    def crystal_def(model, h)
      definition(model, format('MZ Crystal drop %d', h.round)) do |e|
        r = h * 0.28
        prof = [[0, 0], [r, h * 0.35], [r * 0.7, h * 0.8], [0, h]]
        sub(e, 'Crystal', 'glass_clear') { |g| Geo.revolve(g, prof, 0, 0, segments: 6) }
      end
    end

    # Candle cup on a bobeche: drip pan + sleeve + flame bulb, base at z = 0.
    def candle(ents, model, x, y, z, finish, scale = 1.0)
      sub(ents, 'Bobeche', finish) { |g| Geo.cylinder(g, x, y, z, 34 * scale, 8 * scale, segments: 16) }
      sub(ents, 'Candle sleeve', 'paint_warm_white') { |g| Geo.cylinder(g, x, y, z + 8 * scale, 12 * scale, 100 * scale, segments: 12) }
      ents.add_instance(flame_def(model, 42 * scale, 13 * scale), tr(x, y, z + 108 * scale))
    end
  end

  builder('downlight',
          category: 'lighting',
          description: 'Recessed LED downlight (trim ring, reflector, glowing lens, housing above the ceiling) as a ' \
                       'component at a point on the ceiling. Use lighting_layout to place a calculated grid.',
          params: {
            origin: { type: :point, default: [0, 0, 2800], desc: 'centre on the ceiling underside, mm' },
            diameter: { type: :number, default: 90, min: 40, max: 300 },
            trim: { type: :string, default: 'plastic_white', desc: 'trim material (plastic_white, steel_black, brass_brushed)' }
          }) do |p, ctx|
    d = ClassicKit.downlight_def(ctx.model, p[:diameter], p[:trim])
    i = ClassicKit.inst(ctx.entities, d, ClassicKit.tr(*p[:origin]), format('Downlight D%d', p[:diameter].round))
    i.layer = ctx.tag(:lighting)
    ctx.track(i)
  end

  builder('lighting_layout',
          category: 'lighting',
          description: 'Engineered downlight layout for a rectangular room: runs lighting_lumen_method (target lux by ' \
                       'room type, room index, UF, MF 0.8) and places the calculated rows x cols grid of downlights on ' \
                       'the ceiling with half-spacing at the walls. Returns the calculation.',
          params: {
            origin: { type: :point, default: [0, 0, 0], desc: 'room min corner at floor level, mm' },
            length: { type: :number, default: 5000, min: 500 },
            width: { type: :number, default: 4000, min: 500 },
            ceiling_height: { type: :number, default: 2800, min: 2000 },
            room_type: { type: :enum, values: Lighting::TARGETS.keys, default: 'living' },
            target_lux: { type: :number, default: 0, min: 0 },
            luminaire_lumens: { type: :number, default: 800, min: 50 },
            luminaire_watts: { type: :number, default: 9, min: 0.5 },
            reflectance: { type: :enum, values: Lighting::REFLECTANCE.keys, default: 'light' },
            diameter: { type: :number, default: 90, min: 40 },
            trim: { type: :string, default: 'plastic_white' }
          }) do |p, ctx|
    c = ctx.calc('lighting_lumen_method', length: p[:length], width: p[:width], ceiling_height: p[:ceiling_height],
                                          room_type: p[:room_type], target_lux: p[:target_lux],
                                          luminaire_lumens: p[:luminaire_lumens], luminaire_watts: p[:luminaire_watts],
                                          reflectance: p[:reflectance])
    r = c[:result]
    sx = p[:length] / r[:cols].to_f
    sy = p[:width] / r[:rows].to_f
    o = p[:origin]
    zc = o[2] + p[:ceiling_height]
    d = ClassicKit.downlight_def(ctx.model, p[:diameter], p[:trim])
    placed = 0
    g = Geo.group(ctx.entities, name: format('Lighting layout %s %dx%d (%d lx)', p[:room_type], r[:rows], r[:cols],
                                             r[:achieved_lux].round), tag: :lighting) do |e|
      r[:rows].times do |j|
        r[:cols].times do |i|
          e.add_instance(d, ClassicKit.tr(o[0] + sx * (i + 0.5), o[1] + sy * (j + 0.5), zc))
          placed += 1
        end
      end
    end
    ctx.note(c[:notes].first)
    ctx.note(format('%d downlights (%d lm, %s W) at %d x %d mm spacing: %.0f lx achieved vs %.0f target, %.1f W/m2.',
                    placed, p[:luminaire_lumens].round, p[:luminaire_watts], sx.round, sy.round, r[:achieved_lux],
                    c[:inputs][:target_lux], r[:power_density_w_m2]))
    c[:checks].reject { |k| k[:ok] }.each { |k| ctx.warn("#{k[:rule]}: #{k[:value]} (limit #{k[:limit]})") }
    ctx.track(g)
    { calculation: r, placed: placed, target_lux: c[:inputs][:target_lux] }
  end

  builder('pendant',
          category: 'lighting',
          description: 'Pendant light: ceiling canopy, cord, shade (dome, drum or opal globe) and a glowing ' \
                       'diffuser/bulb. Typical: bottom 760-860 mm above a dining table top.',
          params: {
            origin: { type: :point, default: [0, 0, 0], desc: 'plan position [x,y] and FLOOR level z, mm' },
            ceiling_height: { type: :number, default: 3000, min: 2000 },
            bottom_height: { type: :number, default: 1550, min: 300, desc: 'underside of shade above floor' },
            shade: { type: :enum, values: %w[dome drum globe], default: 'dome' },
            diameter: { type: :number, default: 400, min: 100 },
            finish: { type: :string, default: 'brass_brushed' },
            shade_material: { type: :string, default: '' }
          }) do |p, ctx|
    o = p[:origin]
    zb = o[2] + p[:bottom_height]
    zc = o[2] + p[:ceiling_height]
    r = p[:diameter] / 2.0
    hs = p[:shade] == 'drum' ? r * 0.75 : (p[:shade] == 'globe' ? 2 * r : r)
    raise ArgumentError, 'pendant: shade does not fit under the ceiling' if zb + hs + 50 > zc

    g = Geo.group(ctx.entities, name: format('Pendant %s D%d', p[:shade], p[:diameter].round), tag: :lighting) do |e|
      ClassicKit.sub(e, 'Canopy', p[:finish]) { |s| Geo.cylinder(s, 0, 0, zc - 25, 60, 25, segments: 20) }
      ClassicKit.sub(e, 'Cord', 'rubber_black') { |s| Geo.rod(s, [0, 0, zb + hs], [0, 0, zc - 25], 3, segments: 8) }
      case p[:shade]
      when 'globe'
        prof = (0..12).map { |i| a = -90 + 180.0 * i / 12; [r * Math.cos(a * Math::PI / 180), zb + r + r * Math.sin(a * Math::PI / 180)] }
        ClassicKit.revolve_part(e, ClassicKit.dedupe(prof.map { |x, z| [[x, 0].max, z] }), name: 'Opal globe (emitter)',
                                                                                            material: 'light_warm_glow', segments: 24)
        ClassicKit.sub(e, 'Gallery', p[:finish]) { |s| Geo.cylinder(s, 0, 0, zb + 2 * r - 10, 45, 30, segments: 16) }
      when 'drum'
        mat = p[:shade_material].empty? ? 'fabric_linen' : p[:shade_material]
        ClassicKit.revolve_part(e, [[r * 0.9, zb + 2], [r, zb + 2], [r, zb + hs], [r * 0.9, zb + hs]], name: 'Drum shade',
                                                                                                    material: mat, segments: 32)
        ClassicKit.sub(e, 'Diffuser (emitter)', 'light_warm_glow') { |s| Geo.cylinder(s, 0, 0, zb, r * 0.9, 4, segments: 32) }
      else
        mat = p[:shade_material].empty? ? p[:finish] : p[:shade_material]
        prof = [[r, zb], [r * 0.97, zb + hs * 0.25], [r * 0.85, zb + hs * 0.55], [r * 0.6, zb + hs * 0.85],
                [r * 0.15, zb + hs], [0, zb + hs], [0, zb + hs * 0.1], [r * 0.9, zb + 2]]
        ClassicKit.revolve_part(e, prof, name: 'Dome shade', material: mat, segments: 32)
        ClassicKit.sub(e, 'Diffuser (emitter)', 'light_emitter') { |s| Geo.cylinder(s, 0, 0, zb + 3, r * 0.82, 3, segments: 32) }
      end
    end
    Geo.place(g, [o[0], o[1], 0], 0)
    ctx.note(format('Pendant bottom at %d mm (over a 750 mm table this leaves %d mm; 760-860 is the usual rule of thumb).',
                    p[:bottom_height].round, (p[:bottom_height] - 750).round))
    ctx.track(g)
  end

  builder('chandelier',
          category: 'lighting',
          description: 'Classical candle chandelier sized by rule of thumb from the room (diameter ~ L+W, height ~ ' \
                       'ceiling): turned central stem, 1-3 tiers of S-curved arms with bobeches, candle sleeves and ' \
                       'glowing flame bulbs, crystal drops and bead swags, canopy and chain.',
          params: {
            origin: { type: :point, default: [2500, 2250, 0], desc: 'plan centre [x,y], z = floor level, mm' },
            ceiling_height: { type: :number, default: 3200, min: 2400 },
            room_length: { type: :number, default: 5000, min: 1000 },
            room_width: { type: :number, default: 4500, min: 1000 },
            diameter: { type: :number, default: 0, min: 0, desc: '0 = rule of thumb' },
            tiers: { type: :integer, default: 2, min: 1, max: 3 },
            arms: { type: :integer, default: 8, min: 3, max: 16, desc: 'arms in the lowest tier' },
            over_table: { type: :boolean, default: false },
            crystals: { type: :boolean, default: true },
            finish: { type: :string, default: 'brass_brushed' }
          }) do |p, ctx|
    sz = ctx.calc('chandelier_size', room_length: p[:room_length], room_width: p[:room_width],
                                     ceiling_height: p[:ceiling_height], over_table: p[:over_table])[:result]
    dia = p[:diameter].positive? ? p[:diameter] : sz[:diameter]
    hgt = [sz[:height], dia * 1.1].min
    o = p[:origin]
    zb = o[2] + sz[:bottom_height]
    zc = o[2] + p[:ceiling_height]
    hgt = [hgt, zc - zb - 150].min
    raise ArgumentError, 'chandelier: ceiling too low for this size' if hgt < 250

    model = ctx.model
    fin = p[:finish]
    big_r = dia / 2.0
    arm_r = [dia / 90.0, 6].max
    n_cr = 0
    g = Geo.group(ctx.entities, name: format('Chandelier %d-tier D%d', p[:tiers], dia.round), tag: :lighting) do |e|
      ClassicKit.sub(e, 'Canopy', fin) { |s| Geo.cylinder(s, 0, 0, zc - 40, 70, 40, segments: 20) }
      ClassicKit.sub(e, 'Chain', fin) { |s| Geo.rod(s, [0, 0, zb + hgt], [0, 0, zc - 40], 6, segments: 8) }
      stem = [[0.03, 0.0], [0.06, 0.05], [0.04, 0.12], [0.09, 0.22], [0.13, 0.30], [0.09, 0.38], [0.05, 0.45],
              [0.05, 0.62], [0.08, 0.68], [0.05, 0.74], [0.04, 0.9], [0.06, 0.95], [0.03, 1.0]]
      prof = [[0, zb]] + stem.map { |a, b| [a * dia * 0.5, zb + b * hgt] } + [[0, zb + hgt]]
      ClassicKit.revolve_part(e, ClassicKit.dedupe(prof), name: 'Turned stem', material: fin, segments: 20)
      crys = ClassicKit.crystal_def(model, [dia / 22.0, 25].max) if p[:crystals]
      p[:tiers].times do |t|
        rr = big_r * (1 - 0.32 * t)
        zt = zb + hgt * (0.22 + 0.27 * t)
        n = [p[:arms] - 2 * t, 3].max
        adef = ClassicKit.definition(model, format('MZ Chandelier arm R%d h%d d%d %s', rr.round, hgt.round, dia.round, fin)) do |ae|
          pts = [[dia * 0.05, 0, -hgt * 0.06], [rr * 0.35, 0, -hgt * 0.16], [rr * 0.72, 0, -hgt * 0.13],
                 [rr * 0.95, 0, -hgt * 0.05], [rr, 0, 0]]
          ClassicKit.sub(ae, 'Arm', fin) { |s| pts.each_cons(2) { |a, b| Geo.rod(s, a, b, arm_r, segments: 8) } }
          ClassicKit.candle(ae, model, rr, 0, 0, fin, [dia / 900.0, 0.6].max)
        end
        ClassicKit.sub(e, "Tier #{t + 1} (#{n} arms)") do |s|
          n.times do |i|
            a = 360.0 * i / n + (t.odd? ? 180.0 / n : 0)
            s.add_instance(adef, ClassicKit.tr(0, 0, zt) * ClassicKit.rz(a))
            next unless crys

            ca = Math.cos(a * Math::PI / 180)
            sa = Math.sin(a * Math::PI / 180)
            cl = crys.bounds.depth.to_f
            s.add_instance(crys, ClassicKit.tr(rr * 0.72 * ca, rr * 0.72 * sa, zt - hgt * 0.13 - 30 - Units.to_mm(cl)))
            n_cr += 1
            a2 = a + 180.0 / n
            6.times do |k|
              f = (k + 0.5) / 6.0
              ang = (a + (a2 - a) * f) * Math::PI / 180
              rk = rr * 0.92
              sag = Math.sin(Math::PI * f) * hgt * 0.08
              s.add_instance(crys, ClassicKit.tr(rk * Math.cos(ang), rk * Math.sin(ang), zt - 20 - sag) * ClassicKit.sc(0.5))
              n_cr += 1
            end
          end
        end
      end
      ClassicKit.revolve_part(e, [[0, zb - 60], [12, zb - 40], [25, zb - 10], [18, zb], [0, zb]], name: 'Finial', material: fin, segments: 12)
    end
    Geo.place(g, [o[0], o[1], 0], 0)
    ctx.note(format('Chandelier D%d x H%d, bottom at %d mm above floor (%s), %d tiers, %d crystals. Rule of thumb: ' \
                    'D(mm) ~ 83 x (L+W in m), H ~ 230 mm per m of ceiling.', dia.round, hgt.round, sz[:bottom_height],
                    p[:over_table] ? 'over a table' : '>= 2100 walk-under', p[:tiers], n_cr))
    ctx.note('Use 2700 K, CRI >= 90 candle lamps on a dimmer; fix to the slab with a hook rated for the weight.')
    ctx.track(g)
  end

  builder('wall_sconce',
          category: 'lighting',
          description: 'Wall sconce on a wall face (y=0, room toward -Y): classical 1- or 2-arm candle sconce or a ' \
                       'shaded sconce, with glowing bulbs; typical mounting ~1650 mm to centre.',
          params: {
            origin: { type: :point, default: [0, 0, 0], desc: 'position on the wall face at FLOOR level, mm' },
            mount_height: { type: :number, default: 1650, min: 300 },
            style: { type: :enum, values: %w[candle shade], default: 'candle' },
            arms: { type: :integer, default: 2, min: 1, max: 3 },
            finish: { type: :string, default: 'brass_brushed' },
            rotation: { type: :number, default: 0 }
          }) do |p, ctx|
    z = p[:mount_height]
    fin = p[:finish]
    g = Geo.group(ctx.entities, name: format('Wall sconce %s', p[:style]), tag: :lighting) do |e|
      ClassicKit.sub(e, 'Back plate', fin) { |s| Geo.rod(s, [0, 0, z - 40], [0, -14, z - 40], 55, segments: 20) }
      xs = p[:arms] == 1 ? [0] : (p[:arms] == 2 ? [-110, 110] : [-140, 0, 140])
      xs.each do |x|
        pts = [[0, -14, z - 60], [x * 0.5, -90, z - 110], [x, -150, z - 60], [x, -160, z]]
        ClassicKit.sub(e, 'Arm', fin) { |s| pts.each_cons(2) { |a, b| Geo.rod(s, a, b, 6, segments: 8) } }
        if p[:style] == 'candle'
          ClassicKit.candle(e, ctx.model, x, -160, z, fin, 0.8)
        else
          ClassicKit.revolve_part(e, [[60, z + 20], [70, z + 20], [55, z + 170], [45, z + 170]].map { |r, zz| [r, zz] },
                                  name: 'Shade', material: 'fabric_linen', segments: 24, cx: x, cy: -160)
          ClassicKit.sub(e, 'Bulb (emitter)', 'light_warm_glow') { |s| Geo.cylinder(s, x, -160, z + 30, 22, 80, segments: 12) }
        end
      end
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.track(g)
  end

  builder('led_strip',
          category: 'lighting',
          description: 'LED strip in an aluminium channel along a path (cove uplight, under-cabinet, stair or niche ' \
                       'light) with a glowing diffuser facing up or down; reports length and lumens.',
          params: {
            path: { type: :array, default: [[0, 0, 2700], [4000, 0, 2700]], desc: '[[x,y,z],...] mm' },
            facing: { type: :enum, values: %w[up down], default: 'up' },
            width: { type: :number, default: 16, min: 5 },
            lumens_per_m: { type: :number, default: 1000, min: 50 },
            warm: { type: :boolean, default: true, desc: 'light_warm_glow (2700-3000 K look) vs light_emitter' }
          }) do |p, ctx|
    raise ArgumentError, 'path needs at least 2 points' if p[:path].size < 2

    pts = p[:path].map { |q| [q[0].to_f, q[1].to_f, (q[2] || 0).to_f] }
    total = 0.0
    glow = p[:warm] ? 'light_warm_glow' : 'light_emitter'
    w = p[:width]
    g = Geo.group(ctx.entities, name: 'LED strip', tag: :lighting) do |e|
      pts.each_cons(2) do |a, b|
        len = Math.sqrt((b[0] - a[0])**2 + (b[1] - a[1])**2 + (b[2] - a[2])**2)
        next if len < 1

        total += len
        if p[:facing] == 'up'
          ClassicKit.bar(e, a, b, w, 10, name: 'Channel', material: 'aluminium_silver')
          ClassicKit.bar(e, a, b, w * 0.8, 2, name: 'Diffuser (emitter)', material: glow, zoff: 10)
        else
          ClassicKit.bar(e, a, b, w, 10, name: 'Channel', material: 'aluminium_silver', zoff: -10)
          ClassicKit.bar(e, a, b, w * 0.8, 2, name: 'Diffuser (emitter)', material: glow, zoff: -12)
        end
      end
    end
    lm = total / 1000.0 * p[:lumens_per_m]
    ctx.note(format('LED strip %.2f m, ~%d lm (%d lm/m). Cove: keep the strip >= 150 mm below the ceiling and ' \
                    'hide it behind the cove lip to avoid hot-spots (rule of thumb).', total / 1000.0, lm.round,
                    p[:lumens_per_m].round))
    ctx.track(g)
  end

  builder('floor_lamp',
          category: 'lighting',
          description: 'Classical floor lamp: turned base, slender stem, drum shade with glowing top and bottom ' \
                       'diffusers (reading/accent layer).',
          params: {
            origin: { type: :point, default: [0, 0, 0] },
            height: { type: :number, default: 1600, min: 800 },
            shade_diameter: { type: :number, default: 450, min: 150 },
            finish: { type: :string, default: 'brass_brushed' },
            shade_material: { type: :string, default: 'fabric_linen' }
          }) do |p, ctx|
    h = p[:height]
    r = p[:shade_diameter] / 2.0
    hs = r * 0.75
    g = Geo.group(ctx.entities, name: format('Floor lamp H%d', h.round), tag: :lighting) do |e|
      ClassicKit.revolve_part(e, [[0, 0], [150, 0], [150, 12], [120, 30], [60, 45], [25, 70], [0, 70]],
                              name: 'Base', material: p[:finish], segments: 24)
      ClassicKit.sub(e, 'Stem', p[:finish]) { |s| Geo.cylinder(s, 0, 0, 70, 10, h - hs - 70, segments: 12) }
      ClassicKit.revolve_part(e, [[r * 0.98, h - hs], [r, h - hs], [r * 0.72, h], [r * 0.7, h]], name: 'Drum shade',
                                                                                              material: p[:shade_material], segments: 32)
      ClassicKit.sub(e, 'Bottom diffuser (emitter)', 'light_warm_glow') { |s| Geo.cylinder(s, 0, 0, h - hs + 5, r * 0.9, 3, segments: 32) }
      ClassicKit.sub(e, 'Top diffuser (emitter)', 'light_warm_glow') { |s| Geo.cylinder(s, 0, 0, h - 8, r * 0.66, 3, segments: 32) }
    end
    Geo.place(g, p[:origin], 0)
    ctx.track(g)
  end

  builder('outdoor_bollard',
          category: 'lighting',
          description: 'Garden/path bollard light (modern cylinder with a glowing louvre band, or classical turned ' \
                       'cast-iron post with lantern head). Typical 600-1000 mm high, spaced 3-5 m along paths.',
          params: {
            origin: { type: :point, default: [0, 0, 0] },
            height: { type: :number, default: 800, min: 300 },
            diameter: { type: :number, default: 160, min: 60 },
            style: { type: :enum, values: %w[modern classical], default: 'modern' }
          }) do |p, ctx|
    h = p[:height]
    r = p[:diameter] / 2.0
    g = Geo.group(ctx.entities, name: format('Bollard %s H%d', p[:style], h.round), tag: :lighting) do |e|
      if p[:style] == 'modern'
        ClassicKit.sub(e, 'Body', 'aluminium_dark') { |s| Geo.cylinder(s, 0, 0, 0, r, h - 160, segments: 24) }
        ClassicKit.sub(e, 'Louvre band (emitter)', 'light_warm_glow') { |s| Geo.cylinder(s, 0, 0, h - 160, r * 0.92, 110, segments: 24) }
        ClassicKit.sub(e, 'Cap', 'aluminium_dark') { |s| Geo.cylinder(s, 0, 0, h - 50, r, 50, segments: 24) }
      else
        prof = [[0, 0], [r * 1.3, 0], [r * 1.3, 40], [r, 80], [r * 0.7, 140], [r * 0.6, h * 0.7], [r * 0.85, h * 0.72],
                [r * 0.6, h * 0.75], [0, h * 0.75]]
        ClassicKit.revolve_part(e, prof, name: 'Cast iron post', material: 'wrought_iron', segments: 16)
        ClassicKit.sub(e, 'Lantern glass (emitter)', 'light_warm_glow') { |s| Geo.cylinder(s, 0, 0, h * 0.75, r * 0.7, h * 0.18, segments: 8) }
        ClassicKit.revolve_part(e, [[0, h * 0.93], [r * 0.95, h * 0.93], [r * 0.2, h], [0, h]], name: 'Lantern roof',
                                                                                         material: 'wrought_iron', segments: 8)
      end
    end
    Geo.place(g, p[:origin], 0)
    ctx.note('Exterior: IP65+ luminaires, 2700-3000 K, shielded to avoid glare and light spill (rule of thumb).')
    ctx.track(g)
  end

  builder('garden_lantern_post',
          category: 'lighting',
          description: 'Classical villa lamp post: moulded base, fluted cast-iron column, cross collar and a four-sided ' \
                       'tapered glass lantern with glowing core, pyramidal roof and finial.',
          params: {
            origin: { type: :point, default: [0, 0, 0] },
            height: { type: :number, default: 2600, min: 1200 },
            finish: { type: :string, default: 'wrought_iron' }
          }) do |p, ctx|
    h = p[:height]
    lh = [h * 0.22, 420].min
    zl = h - lh - 60
    fin = p[:finish]
    g = Geo.group(ctx.entities, name: format('Lantern post H%d', h.round), tag: :lighting) do |e|
      ClassicKit.revolve_part(e, [[0, 0], [130, 0], [130, 60], [100, 90], [100, 180], [75, 220], [55, 260], [0, 260]],
                              name: 'Base', material: fin, segments: 16)
      ClassicKit.sub(e, 'Fluted column', fin) do |s|
        ring = ClassicKit.fluted_pts(45, 8, fillet: 0.3, depth: 0.6, seg: 4)
        ClassicKit.loft(s, [ring.map { |x, y| [x, y, 260] }, ring.map { |x, y| [x * 0.8, y * 0.8, zl - 80] }])
        ClassicKit.soften(s, 40)
      end
      ClassicKit.revolve_part(e, [[0, zl - 80], [42, zl - 80], [70, zl - 40], [90, zl], [0, zl]], name: 'Collar', material: fin, segments: 16)
      w0 = lh * 0.42
      w1 = lh * 0.55
      ClassicKit.sub(e, 'Lantern frame', fin) do |s|
        [[-1, -1], [1, -1], [1, 1], [-1, 1]].each do |sx, sy|
          Geo.rod(s, [sx * w0 / 2, sy * w0 / 2, zl], [sx * w1 / 2, sy * w1 / 2, zl + lh], 6, segments: 6)
        end
      end
      ClassicKit.sub(e, 'Glass panes', 'glass_frosted') do |s|
        ClassicKit.loft(s, [[[-w0 / 2, -w0 / 2, zl], [w0 / 2, -w0 / 2, zl], [w0 / 2, w0 / 2, zl], [-w0 / 2, w0 / 2, zl]],
                            [[-w1 / 2, -w1 / 2, zl + lh], [w1 / 2, -w1 / 2, zl + lh], [w1 / 2, w1 / 2, zl + lh], [-w1 / 2, w1 / 2, zl + lh]]],
                        caps: false)
      end
      ClassicKit.sub(e, 'Lamp (emitter)', 'light_warm_glow') { |s| Geo.cylinder(s, 0, 0, zl + lh * 0.2, w0 * 0.22, lh * 0.5, segments: 12) }
      ClassicKit.revolve_part(e, [[0, zl + lh], [w1 * 0.75, zl + lh], [w1 * 0.1, zl + lh + 60 + w1 * 0.3], [0, zl + lh + 60 + w1 * 0.3]],
                              name: 'Pyramid roof', material: fin, segments: 4)
    end
    Geo.place(g, p[:origin], 0)
    ctx.note('Space villa lamp posts ~8-12 m along drives/paths; 2700 K lamps (rule of thumb).')
    ctx.track(g)
  end
end
