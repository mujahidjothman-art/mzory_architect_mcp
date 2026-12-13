# frozen_string_literal: true

module MzoryArchitect
  # Electrical outlets/switches and plumbing stub-outs, drawn on a wall face
  # (wall face at local y = 0, room toward -Y) at real sizes so they read in
  # elevations and can be counted (components).
  module ClassicKit
    module_function

    PIPE_HOT = '#B8432F'
    PIPE_COLD = '#2F68B5'
    PIPE_DRAIN = '#8A8F96'

    def plate(e, w, h, material)
      sub(e, 'Faceplate', material) { |g| Geo.raw_box(g, -w / 2.0, -10, -h / 2.0, w, 10, h) }
    end

    # BS 1363 (UK type G, common in Iraq) or Schuko socket outlet, 1 or 2 gang.
    def socket_def(model, gang, kind, material)
      definition(model, format('MZ Socket %s %dG %s', kind, gang, material)) do |e|
        w = gang == 2 ? 146 : 86
        plate(e, w, 86, material)
        xs = gang == 2 ? [-36, 36] : [0]
        xs.each do |cx|
          if kind == 'schuko'
            sub(e, 'Socket recess ring', 'plastic_white') { |g| Geo.rod(g, [cx, -10, 0], [cx, -13, 0], 20, segments: 16) }
            [-9.5, 9.5].each { |dx| sub(e, 'Pin hole', 'rubber_black') { |g| Geo.rod(g, [cx + dx, -13, 0], [cx + dx, -13.5, 0], 2.4, segments: 8) } }
          else
            sub(e, 'Earth slot', 'rubber_black') { |g| Geo.raw_box(g, cx - 2, -10.6, 8, 4, 0.6, 8) }
            [-11, 11].each { |dx| sub(e, 'Pin slot', 'rubber_black') { |g| Geo.raw_box(g, cx + dx - 3, -10.6, -12, 6, 0.6, 4) } }
            sub(e, 'Switch rocker', 'plastic_white') { |g| Geo.raw_box(g, cx + (gang == 2 ? 26 * (cx.negative? ? -1 : 1) : 28) - 5, -14, 18, 10, 4, 14) }
          end
        end
      end
    end

    def switch_def(model, gangs, material)
      definition(model, format('MZ Switch %dG %s', gangs, material)) do |e|
        w = gangs <= 2 ? 86 : 146
        plate(e, w, 86, material)
        cols = gangs <= 2 ? gangs : (gangs + 1) / 2
        rows = gangs <= 2 ? 1 : 2
        k = 0
        rows.times do |r|
          cols.times do |c|
            break if k >= gangs

            pitch = (w - 20) / cols.to_f
            x = -w / 2.0 + 10 + pitch * (c + 0.5)
            z = rows == 1 ? 0 : (r.zero? ? 18 : -18)
            hh = rows == 1 ? 50 : 26
            sub(e, 'Rocker', material) { |g| Geo.raw_box(g, x - pitch * 0.4, -14, z - hh / 2.0, pitch * 0.8, 4, hh) }
            k += 1
          end
        end
      end
    end

    def data_def(model, material)
      definition(model, format('MZ TV-data outlet %s', material)) do |e|
        plate(e, 86, 86, material)
        sub(e, 'Coax (TV)', 'chrome') { |g| Geo.rod(g, [-18, -10, 0], [-18, -22, 0], 5, segments: 12) }
        sub(e, 'RJ45 (data)', 'rubber_black') { |g| Geo.raw_box(g, 10, -10.6, -6, 16, 0.6, 13) }
      end
    end

    # Transformation for a wall device: wall run a->b (2D), distance s, height z,
    # facing the right of travel (into a clockwise room).
    def wall_frame(a, b, s, z)
      len = Geo.dist2(a, b)
      dx = (b[0] - a[0]) / len
      dy = (b[1] - a[1]) / len
      Geom::Transformation.axes(pt(a[0] + dx * s, a[1] + dy * s, z), Geom::Vector3d.new(dx, dy, 0),
                                Geom::Vector3d.new(-dy, dx, 0), Z)
    end
  end

  WALL_DEVICE_PARAMS = {
    origin: { type: :point, default: [0, 0, 0], desc: 'point on the wall face at FLOOR level, mm' },
    rotation: { type: :number, default: 0, desc: 'deg; 0 = device faces -Y' },
    material: { type: :string, default: 'plastic_white', desc: 'plate: plastic_white, brass_brushed, steel_black, chrome' }
  }.freeze

  builder('power_socket',
          category: 'electrical',
          description: 'Wall socket outlet (BS 1363 type G as used in Iraq, or Schuko), single or double, at a real ' \
                       'size on the wall face. Typical centre heights: 300 mm, worktop 1100 mm, accessible 450 mm.',
          params: WALL_DEVICE_PARAMS.merge(
            height: { type: :number, default: 300, min: 0, desc: 'centre above floor, mm' },
            gang: { type: :integer, default: 2, min: 1, max: 2 },
            kind: { type: :enum, values: %w[bs1363 schuko], default: 'bs1363' }
          )) do |p, ctx|
    d = ClassicKit.socket_def(ctx.model, p[:gang], p[:kind], p[:material])
    g = Geo.group(ctx.entities, name: format('Socket %dG @%d', p[:gang], p[:height].round), tag: :electrical) do |e|
      e.add_instance(d, ClassicKit.tr(0, 0, p[:height]))
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.track(g)
  end

  builder('light_switch',
          category: 'electrical',
          description: 'Light switch plate with 1-4 rockers on the wall face; typical centre 1100-1200 mm (within the ' \
                       '380-1220 mm ADA reach range), 150 mm from the door frame on the latch side.',
          params: WALL_DEVICE_PARAMS.merge(
            height: { type: :number, default: 1200, min: 300 },
            gangs: { type: :integer, default: 1, min: 1, max: 4 }
          )) do |p, ctx|
    d = ClassicKit.switch_def(ctx.model, p[:gangs], p[:material])
    g = Geo.group(ctx.entities, name: format('Switch %dG @%d', p[:gangs], p[:height].round), tag: :electrical) do |e|
      e.add_instance(d, ClassicKit.tr(0, 0, p[:height]))
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.warn('Switch above the 1220 mm ADA reach limit.') if p[:height] > 1220
    ctx.track(g)
  end

  builder('data_tv_point',
          category: 'electrical',
          description: 'TV (coax) + data (RJ45) outlet plate on the wall face; 300 mm behind a TV unit or ~1150 mm ' \
                       'behind a wall-mounted TV.',
          params: WALL_DEVICE_PARAMS.merge(height: { type: :number, default: 300, min: 0 })) do |p, ctx|
    d = ClassicKit.data_def(ctx.model, p[:material])
    g = Geo.group(ctx.entities, name: format('TV-data point @%d', p[:height].round), tag: :electrical) do |e|
      e.add_instance(d, ClassicKit.tr(0, 0, p[:height]))
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.track(g)
  end

  builder('electrical_points_room',
          category: 'electrical',
          description: 'Places all wall points of a rectangular room from the electrical_points calculator: double ' \
                       'sockets spread around the perimeter (clear of the door and corners), the switch on the latch ' \
                       'side of the door, TV/data on the wall opposite the door and an AC point at 2200 mm.',
          params: {
            origin: { type: :point, default: [0, 0, 0], desc: 'room min corner (inside faces) at floor level, mm' },
            length: { type: :number, default: 5000, min: 1000 },
            width: { type: :number, default: 4000, min: 1000 },
            room_type: { type: :enum, values: Lighting::TARGETS.keys, default: 'living' },
            door_wall: { type: :enum, values: %w[south north east west], default: 'south' },
            door_offset: { type: :number, default: 600, min: 0, desc: 'from the west (or south) end of that wall to the door edge' },
            door_width: { type: :number, default: 900, min: 600 },
            accessible: { type: :boolean, default: false },
            material: { type: :string, default: 'plastic_white' }
          }) do |p, ctx|
    c = ctx.calc('electrical_points', room_type: p[:room_type], length: p[:length], width: p[:width], doors: 1,
                                      accessible: p[:accessible])[:result]
    l = p[:length]
    w = p[:width]
    x0, y0, z0 = p[:origin]
    corners = [[x0, y0], [x0, y0 + w], [x0 + l, y0 + w], [x0 + l, y0]]
    walls = { 'west' => [0, w], 'north' => [1, l], 'east' => [2, w], 'south' => [3, l] }
    starts = [0, w, w + l, 2 * w + l]
    per = 2 * (l + w)
    wi, wl = walls[p[:door_wall]]
    off = [p[:door_offset], wl - p[:door_width]].min
    along_wall = %w[west north].include?(p[:door_wall]) ? off : wl - off - p[:door_width]
    d0 = starts[wi] + along_wall
    d1 = d0 + p[:door_width]
    locate = lambda do |d|
      d %= per
      i = (0..3).select { |k| d >= starts[k] - 1e-6 }.max
      [i, d - starts[i]]
    end
    frame = lambda do |d, z|
      i, s = locate.call(d)
      ClassicKit.wall_frame(corners[i], corners[(i + 1) % 4], s, z)
    end
    sock = ClassicKit.socket_def(ctx.model, 2, 'bs1363', p[:material])
    sw = ClassicKit.switch_def(ctx.model, p[:room_type] == 'living' ? 2 : 1, p[:material])
    dat = ClassicKit.data_def(ctx.model, p[:material])
    single = ClassicKit.socket_def(ctx.model, 1, 'bs1363', p[:material])
    hs = c[:heights_mm]
    sock_z = %w[kitchen kitchen_worktop].include?(p[:room_type]) ? hs[:worktop_socket] : hs[:socket]
    sock_z = hs[:bathroom_shaver] if %w[bathroom bathroom_mirror].include?(p[:room_type])
    placed = { sockets: 0, switches: 0, tv_data: 0, ac: 0 }
    g = Geo.group(ctx.entities, name: format('Electrical points %s', p[:room_type]), tag: :electrical) do |e|
      n = c[:double_sockets]
      n.times do |k|
        d = (k + 0.5) * per / n + d1
        rel = (d - d0) % per
        d = d1 + 400 if rel < p[:door_width] + 300 || rel > per - 300
        i, s = locate.call(d)
        len_i = i.even? ? w : l
        d += 400 - s if s < 300
        d -= s - (len_i - 400) if s > len_i - 300
        e.add_instance(sock, frame.call(d, z0 + sock_z))
        placed[:sockets] += 1
      end
      e.add_instance(sw, frame.call(d0 - 150 - 43, z0 + hs[:switch]))
      placed[:switches] += 1
      if c[:tv_points].positive? || c[:data_points].positive?
        dtv = (d0 + p[:door_width] / 2.0 + per / 2.0) % per
        e.add_instance(dat, frame.call(dtv, z0 + hs[:tv_point]))
        e.add_instance(sock, frame.call(dtv + 200, z0 + hs[:tv_point]))
        e.add_instance(sock, frame.call(dtv, z0 + hs[:tv_wall_mount]))
        placed[:tv_data] += 1
        placed[:sockets] += 2
      end
      if c[:ac_points].positive?
        dac = (d0 + per * 0.25) % per
        e.add_instance(single, frame.call(dac, z0 + hs[:ac_point]))
        placed[:ac] += 1
      end
    end
    ctx.note(format('%s %dx%d: %d double sockets at %d mm, switch at %d mm beside the door, %d TV/data, %d AC point(s) at %d mm.',
                    p[:room_type], l.round, w.round, placed[:sockets], sock_z, hs[:switch], placed[:tv_data], placed[:ac],
                    hs[:ac_point]))
    ctx.note('Circuits: separate lighting and socket circuits, RCD (30 mA) protection for sockets, dedicated circuits ' \
             'for AC, oven and water heater - final design by the electrical engineer.')
    ctx.track(g)
    { calculation: c, placed: placed }
  end

  builder('plumbing_point',
          category: 'plumbing',
          description: 'Plumbing stub-outs for a fixture on the wall face (hot left / cold right supply stubs with ' \
                       'angle valves, wall or floor drain) at typical rough-in heights from plumbing_points.',
          params: {
            origin: { type: :point, default: [0, 0, 0], desc: 'fixture centre line on the wall face at FLOOR level, mm' },
            fixture: { type: :enum, values: %w[basin wc sink shower bath washing_machine bidet dishwasher], default: 'basin' },
            rotation: { type: :number, default: 0 }
          }) do |p, ctx|
    t = ctx.calc('plumbing_points', fixture: p[:fixture])[:result]
    g = Geo.group(ctx.entities, name: format('Plumbing points %s', p[:fixture]), tag: :plumbing) do |e|
      supplies = []
      supplies << [-t[:spread] / 2.0, t[:hot], ClassicKit::PIPE_HOT, 'Hot supply'] if t[:hot]
      supplies << [t[:hot] ? t[:spread] / 2.0 : 0, t[:cold], ClassicKit::PIPE_COLD, 'Cold supply'] if t[:cold]
      supplies.each do |x, z, mat, nm|
        ClassicKit.sub(e, nm) do |s|
          ClassicKit.sub(s, 'Pipe stub', mat) { |q| Geo.rod(q, [x, 0, z], [x, -50, z], 10, segments: 12) }
          ClassicKit.sub(s, 'Angle valve', 'chrome') { |q| Geo.rod(q, [x, -50, z], [x, -75, z], 14, segments: 12) }
          ClassicKit.sub(s, 'Valve handle', 'chrome') { |q| Geo.rod(q, [x, -62, z], [x, -62, z + 30], 5, segments: 8) }
        end
      end
      if t[:head]
        ClassicKit.sub(e, 'Shower head outlet', 'chrome') { |s| Geo.rod(s, [0, 0, t[:head]], [0, -40, t[:head]], 12, segments: 12) }
      end
      r = t[:drain_dia] / 2.0
      if t[:drain].positive?
        ClassicKit.sub(e, 'Drain stub', ClassicKit::PIPE_DRAIN) { |s| Geo.rod(s, [0, 0, t[:drain]], [0, -60, t[:drain]], r, segments: 16) }
      else
        dist = p[:fixture] == 'wc' ? 300 : 450
        ClassicKit.sub(e, p[:fixture] == 'wc' ? 'WC floor outlet' : 'Floor drain', ClassicKit::PIPE_DRAIN) do |s|
          Geo.cylinder(s, 0, -dist, -80, r, 100, segments: 16)
        end
      end
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.note(format('%s rough-in: cold %s, hot %s, drain %s mm (%s). %s', p[:fixture], t[:cold].inspect, t[:hot].inspect,
                    t[:drain].positive? ? "#{t[:drain]} (wall, D#{t[:drain_dia]})" : "floor D#{t[:drain_dia]}",
                    'typical practice', p[:fixture] == 'wc' ? 'WC outlet 300 mm from the finished wall (typical rough-in).' : ''))
    ctx.track(g)
  end
end
