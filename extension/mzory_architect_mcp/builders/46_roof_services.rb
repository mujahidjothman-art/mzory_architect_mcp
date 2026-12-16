# frozen_string_literal: true

module MzoryArchitect
  # Roof services: polyethylene water tanks on a steel stand, tilted solar PV
  # rows with their frames and ballast, and evacuated-tube solar water heaters.
  module RoofKit
    module_function

    TAG = 'M02-Roof-Services'
    CELL = '#1B2A4A'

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

    # Parallelogram (rectangle tilted about X) in the YZ plane: lower edge at
    # (y, z), rising toward +Y at `tilt`, `len` up the slope, `t` thick along
    # the normal. Returns [[y, z], ...].
    def tilted_rect(y, z, len, t, tilt)
      c = Math.cos(tilt * Math::PI / 180)
      s = Math.sin(tilt * Math::PI / 180)
      a = [y, z]
      b = [y + len * c, z + len * s]
      [a, b, [b[0] - t * s, b[1] + t * c], [a[0] - t * s, a[1] + t * c]]
    end

    # One PV module: aluminium frame body + dark cell layer on top. Local:
    # lower (south) edge along X at y = 0, z = 0, rising toward +Y.
    def panel_def(model, w, l, tilt)
      definition(model, format('MZ PV module %dx%d @%d', w.round, l.round, tilt.round)) do |e|
        sub(e, 'Frame', 'aluminium_silver') { |g| Geo.yz_extrude(g, tilted_rect(0, 0, l, 35, tilt), w, 0) }
        s = Math.sin(tilt * Math::PI / 180)
        c = Math.cos(tilt * Math::PI / 180)
        y0 = 15 * c - 35 * s
        z0 = 15 * s + 35 * c
        sub(e, 'Cells and glass', CELL) { |g| Geo.yz_extrude(g, tilted_rect(y0, z0, l - 30, 2, tilt), w - 30, 15) }
      end
    end
  end

  builder('water_tank',
          category: 'roof-services',
          description: 'Vertical polyethylene water tank(s) at catalogue size (500-5000 L) with ribs, lid and ' \
                       'outlet/overflow pipes, on a galvanised steel stand of the height you set (gravity pressure); ' \
                       'several tanks stand in a row on one frame. Use water_tank_size first.',
          params: {
            origin: { type: :point, default: [0, 0, 0], desc: 'roof slab top, centre of the first tank, mm' },
            rotation: { type: :number, default: 0, desc: 'deg; the row of tanks runs along local +X' },
            capacity: { type: :integer, default: 2000, desc: 'litres per tank: 500, 1000, 1500, 2000, 3000, 5000' },
            count: { type: :integer, default: 1, min: 1, max: 6 },
            gap: { type: :number, default: 300, min: 100, desc: 'between tanks, mm' },
            stand_height: { type: :number, default: 2000, min: 0, desc: '0 = on a plinth on the slab' },
            color: { type: :string, default: '#E6E1D3', desc: 'tank colour (hex or material key)' }
          }) do |p, ctx|
    size = RoofServices.snap_tank(p[:capacity])
    dia, hgt, = RoofServices::TANKS[size]
    r = dia / 2.0
    pitch = dia + p[:gap]
    run = (p[:count] - 1) * pitch
    sh = p[:stand_height]
    deck = sh.positive? ? sh : 150
    g = Geo.group(ctx.entities, name: format('Water tanks %dx%d L', p[:count], size), tag: RoofKit::TAG) do |e|
      # stand / plinth
      x0 = -r - 100
      len = run + dia + 200
      if sh.positive?
        RoofKit.box(e, x0, -r - 100, sh - 10, len, dia + 200, 10, 'steel_structural', 'Stand deck plate')
        legs_x = [x0, x0 + len - 60]
        legs_x.insert(1, *(1...p[:count]).map { |k| k * pitch - pitch / 2.0 - 30 }) if p[:count] > 1
        legs_x.each_with_index do |lx, i|
          [-r - 100, r + 40].each_with_index do |ly, j|
            RoofKit.box(e, lx, ly, 0, 60, 60, sh - 10, 'steel_structural', "Stand leg #{i + 1}#{j.zero? ? 'S' : 'N'}")
            RoofKit.box(e, lx - 70, ly - 70, 0, 200, 200, 10, 'steel_structural', "Base plate #{i + 1}#{j.zero? ? 'S' : 'N'}")
          end
          RoofKit.sub(e, "Cross brace #{i + 1}", 'steel_structural') do |s|
            Geo.rod(s, [lx + 30, -r - 70, 150], [lx + 30, r + 70, sh - 120], 12, segments: 8)
          end
        end
        RoofKit.box(e, x0, -r - 100, sh - 110, len, 60, 100, 'steel_structural', 'Stand beam S')
        RoofKit.box(e, x0, r + 40, sh - 110, len, 60, 100, 'steel_structural', 'Stand beam N')
      else
        RoofKit.box(e, x0, -r - 100, 0, len, dia + 200, 150, 'concrete', 'Concrete plinth')
      end
      p[:count].times do |k|
        cx = k * pitch
        RoofKit.sub(e, format('Tank %d %d L', k + 1, size), p[:color]) do |t|
          Geo.cylinder(t, cx, 0, deck, r, hgt - 60, segments: 32)
        end
        [0.25, 0.5, 0.75].each_with_index do |f, i|
          RoofKit.sub(e, "Tank #{k + 1} rib #{i + 1}", p[:color]) do |t|
            Geo.cylinder(t, cx, 0, deck + (hgt - 60) * f - 20, r + 12, 40, segments: 32)
          end
        end
        RoofKit.sub(e, "Tank #{k + 1} shoulder", p[:color]) { |t| Geo.cylinder(t, cx, 0, deck + hgt - 60, r * 0.7, 40, segments: 32) }
        RoofKit.sub(e, "Tank #{k + 1} lid", 'plastic_white') { |t| Geo.cylinder(t, cx, 0, deck + hgt - 20, r * 0.35, 20, segments: 24) }
        RoofKit.sub(e, "Tank #{k + 1} outlet 1in", 'upvc_grey') do |t|
          Geo.rod(t, [cx, -r, deck + 60], [cx, -r - 150, deck + 60], 17, segments: 12)
        end
        RoofKit.sub(e, "Tank #{k + 1} outlet drop", 'upvc_grey') do |t|
          Geo.rod(t, [cx, -r - 150, deck + 60], [cx, -r - 150, 0], 17, segments: 12)
        end
        RoofKit.sub(e, "Tank #{k + 1} overflow", 'upvc_grey') do |t|
          Geo.rod(t, [cx + r * 0.7, 0, deck + hgt - 150], [cx + r + 100, 0, deck + hgt - 150], 20, segments: 12)
        end
      end
    end
    Geo.place(g, p[:origin], p[:rotation])
    c = ctx.calc('water_tank_size', occupants: 1, tank_litres: size, stand_height: sh)[:result]
    ctx.note(format('%d x %d L tanks (Ø%d x %d mm), %d kg each when full, %.1f kN in total; static head to a ' \
                    'top-floor shower ~%.2f bar.', p[:count], size, dia, hgt, c[:full_weight_kg_each],
                    p[:count] * c[:full_weight_kg_each] * 9.81 / 1000, c[:pressure_at_highest_outlet_bar]))
    ctx.warn('Stand legs must bear on beams or columns: a full tank is far above the 0.96 kN/m2 roof live load.')
    ctx.warn("Stand #{sh.round} mm is tall: check wind/seismic bracing and anchorage.") if sh > 3000
    ctx.track(g)
  end

  builder('solar_panel_array',
          category: 'roof-services',
          description: 'Rows of tilted solar PV modules on a flat roof (portrait or landscape, Duhok best tilt 31 deg), ' \
                       'facing south, with aluminium posts and concrete ballast blocks; row pitch is automatic so no ' \
                       'row shades the next at the winter solstice 09:00-15:00 (pv_row_spacing).',
          params: {
            origin: { type: :point, default: [0, 0, 0], desc: 'roof top, south-west corner of the first row, mm' },
            rotation: { type: :number, default: 0, desc: 'deg; 0 = panels face south (-Y)' },
            rows: { type: :integer, default: 2, min: 1, max: 20 },
            columns: { type: :integer, default: 6, min: 1, max: 40, desc: 'modules per row' },
            tilt: { type: :number, default: 31, min: 5, max: 60 },
            orientation: { type: :enum, values: %w[portrait landscape], default: 'portrait' },
            panel_length: { type: :number, default: 2278, min: 500 },
            panel_width: { type: :number, default: 1134, min: 300 },
            panel_watt: { type: :number, default: 550, min: 100 },
            row_pitch: { type: :number, default: 0, min: 0, desc: '0 = automatic (no winter shading 09-15 h)' },
            front_height: { type: :number, default: 400, min: 100, desc: 'lower edge above the roof, mm' },
            module_gap: { type: :number, default: 20, min: 0 }
          }) do |p, ctx|
    l, w = p[:orientation] == 'portrait' ? [p[:panel_length], p[:panel_width]] : [p[:panel_width], p[:panel_length]]
    t = p[:tilt]
    sp = ctx.calc('pv_row_spacing', tilt: t, slope_length: l)[:result]
    pitch = p[:row_pitch].positive? ? p[:row_pitch] : sp[:row_pitch_mm]
    c = Math.cos(t * Math::PI / 180)
    s = Math.sin(t * Math::PI / 180)
    fh = p[:front_height]
    mod = RoofKit.panel_def(ctx.model, w, l, t)
    step = w + p[:module_gap]
    row_len = p[:columns] * step - p[:module_gap]
    rear_y = l * c * 0.85
    rear_h = fh + l * s * 0.85
    leg = RoofKit.definition(ctx.model, format('MZ PV support %d/%d', fh.round, rear_h.round)) do |e|
      RoofKit.sub(e, 'Front post', 'aluminium_silver') { |g| Geo.raw_box(g, -20, 0, 150, 40, 40, fh - 150) }
      RoofKit.sub(e, 'Rear post', 'aluminium_silver') { |g| Geo.raw_box(g, -20, rear_y - 40, 150, 40, 40, rear_h - 150) }
      RoofKit.sub(e, 'Ballast block', 'concrete') { |g| Geo.raw_box(g, -150, -100, 0, 300, rear_y + 140, 150) }
    end
    n = 0
    g = Geo.group(ctx.entities, name: format('Solar PV %dx%d %s @%d', p[:rows], p[:columns], p[:orientation], t.round),
                                tag: RoofKit::TAG) do |e|
      p[:rows].times do |r|
        y = r * pitch
        p[:columns].times do |k|
          e.add_instance(mod, RoofKit.tr(k * step, y, fh))
          n += 1
        end
        legs = [0] + (1...p[:columns]).map { |k| k * step - p[:module_gap] / 2.0 } + [row_len]
        legs.each { |lx| e.add_instance(leg, RoofKit.tr(lx, y, 0)) }
        RoofKit.box(e, 0, y + l * c * 0.15 - 20, fh + l * s * 0.15 - 40, row_len, 40, 40, 'aluminium_silver',
                    "Rail low row #{r + 1}")
        RoofKit.box(e, 0, y + l * c * 0.80 - 20, fh + l * s * 0.80 - 40, row_len, 40, 40, 'aluminium_silver',
                    "Rail high row #{r + 1}")
      end
    end
    Geo.place(g, p[:origin], p[:rotation])
    kwp = n * p[:panel_watt] / 1000.0
    depth = (p[:rows] - 1) * pitch + l * c
    ctx.note(format('%d modules = %.2f kWp; row pitch %d mm (gap %d mm); array %d x %d mm; ~%.1f kWh/day winter, ' \
                    '%.1f kWh/day summer in Duhok (after a 15 %% dust/heat derate).', n, kwp, pitch.round, (pitch - l * c).round, row_len.round,
                    depth.round, kwp * RoofServices::PV_YIELD['winter'] / 1.15, kwp * RoofServices::PV_YIELD['summer'] / 1.15))
    if p[:row_pitch].positive? && p[:row_pitch] < sp[:row_pitch_mm]
      ctx.warn("Row pitch #{p[:row_pitch].round} mm < #{sp[:row_pitch_mm]} mm: rows shade each other on winter mornings/afternoons.")
    end
    ctx.warn('Check the frames against wind uplift and fix or ballast them as the installer specifies.')
    ctx.track(g)
  end

  builder('solar_water_heater',
          category: 'roof-services',
          description: 'Evacuated-tube solar water heater: insulated horizontal tank on top, a row of 58x1800 mm ' \
                       'glass tubes tilted toward the south, reflector-free steel frame with feet; size it with ' \
                       'solar_water_heater_size.',
          params: {
            origin: { type: :point, default: [0, 0, 0], desc: 'roof top, centre of the front (south) foot rail, mm' },
            rotation: { type: :number, default: 0, desc: 'deg; 0 = tubes face south (-Y)' },
            tank_litres: { type: :integer, default: 200, min: 80 },
            tubes: { type: :integer, default: 20, min: 6, max: 36 },
            tilt: { type: :number, default: 45, min: 20, max: 65 }
          }) do |p, ctx|
    tl = 1800.0
    pitch = 75.0
    width = p[:tubes] * pitch
    tr = 235.0 # tank outer radius
    tank_len = [p[:tank_litres] / 1000.0 / (Math::PI * 0.18**2) * 1000 + 100, width + 150].max
    c = Math.cos(p[:tilt] * Math::PI / 180)
    s = Math.sin(p[:tilt] * Math::PI / 180)
    y_top = tl * c
    z_top = 150 + tl * s
    g = Geo.group(ctx.entities, name: format('Solar water heater %d L %d tubes', p[:tank_litres], p[:tubes]),
                                tag: RoofKit::TAG) do |e|
      x0 = -width / 2.0
      p[:tubes].times do |k|
        cx = x0 + (k + 0.5) * pitch
        RoofKit.sub(e, "Tube #{k + 1}", 'glass_tinted') { |t| Geo.rod(t, [cx, 0, 150], [cx, y_top, z_top], 29, segments: 12) }
      end
      tz = z_top + tr - 60
      ty = y_top + 60
      RoofKit.sub(e, "Tank #{p[:tank_litres]} L", 'stainless') do |t|
        Geo.rod(t, [-tank_len / 2.0, ty, tz], [tank_len / 2.0, ty, tz], tr, segments: 32)
      end
      RoofKit.box(e, x0 - 40, -60, 60, width + 80, 80, 60, 'steel_white', 'Tube foot rail')
      [x0 - 40, -x0].each_with_index do |fx, i|
        RoofKit.sub(e, "Side rail #{i + 1}", 'steel_white') { |t| Geo.rod(t, [fx + 20, -20, 60], [fx + 20, y_top, z_top - 40], 18, segments: 8) }
        RoofKit.box(e, fx, ty - 20, 0, 40, 40, tz - tr + 20, 'steel_white', "Rear leg #{i + 1}")
        RoofKit.box(e, fx, -60, 0, 40, ty + 20, 40, 'steel_white', "Base rail #{i + 1}")
      end
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.note(format('%d L tank, %d tubes at %d deg; frame ~%d x %d mm in plan, top ~%d mm above the roof.',
                    p[:tank_litres], p[:tubes], p[:tilt].round, tank_len.round, (y_top + tr + 100).round,
                    (z_top + 2 * tr).round))
    ctx.warn('Tubes per tank look low (~10 L per tube).') if p[:tubes] * 10 < p[:tank_litres] * 0.8
    ctx.track(g)
  end
end
