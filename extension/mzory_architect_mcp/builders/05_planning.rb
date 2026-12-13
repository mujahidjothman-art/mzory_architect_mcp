# frozen_string_literal: true

module MzoryArchitect
  # Space-planning, annotation and presentation helpers: structural/architectural
  # grids, room massing blocks with area labels, level markers, north arrow, plot
  # boundary with setbacks, dimension chains and a standard set of scenes.
  # Engineering maths lives in standards/planning.rb (calculators).
  module PlanningDraw
    # Space-planning colours by function. Convention of this extension (warm =
    # public, blue = private, yellow = service, teal = wet), not a standard.
    FUNCTION_COLORS = {
      'living' => '#F2B880', 'family' => '#F5C99B', 'dining' => '#F7D7A8', 'guest_reception' => '#E89A8C',
      'bedroom' => '#A9CBEB', 'master_bedroom' => '#86B3E3', 'study' => '#C5B4E3',
      'kitchen' => '#F3DE7E', 'laundry' => '#E2D9B6', 'storage' => '#D6D0C2', 'garage' => '#B9B9B9',
      'bathroom' => '#8FD3C8', 'wc' => '#A6DDD3', 'corridor' => '#E4E4E4', 'circulation' => '#E4E4E4',
      'stair' => '#CFCFCF', 'outdoor' => '#A8D5A2', 'service' => '#E2D9B6', 'other' => '#DDDDDD'
    }.freeze

    CHECK_TYPE = { 'circulation' => 'corridor' }.freeze

    module_function

    # Material for a function; translucent when alpha < 1.
    def zone_material(model, function, alpha = 1.0)
      hex = FUNCTION_COLORS[function] || FUNCTION_COLORS['other']
      name = alpha < 1.0 ? "Plan - #{function} (volume)" : "Plan - #{function}"
      Materials.define(model, name: name, color: hex, alpha: alpha)
    end

    # Grid labels: 1, 2, 3 ... or A, B, C ... skipping I and O (typical drawing
    # practice, they read as 1 and 0), then AA, AB ...
    def labels(start, n)
      if start.to_s =~ /\A\d+\z/
        s = start.to_i
        return (0...n).map { |i| (s + i).to_s }
      end
      letters = ('A'..'Z').to_a - %w[I O]
      first = letters.index(start.to_s.upcase) || 0
      (0...n).map do |i|
        k = first + i
        k < letters.size ? letters[k] : letters[k / letters.size - 1] + letters[k % letters.size]
      end
    end

    def level_text(z)
      m = z / 1000.0
      return '±0.00' if m.abs < 0.0005

      format('%+.2f', m)
    end

    def pt(x, y, z = 0)
      Units.pt(x, y, z)
    end
  end

  # ---------------------------------------------------------------------------
  # grid_lines
  # ---------------------------------------------------------------------------
  builder('grid_lines',
          category: 'planning',
          description: 'Structural / architectural setting-out grid: numbered grids 1,2,3 along X and lettered ' \
                       'grids A,B,C along Y (I and O skipped), with label bubbles at the ends and optional ' \
                       'dimension strings, on the reference tag. Build it first and place columns on it.',
          params: {
            origin: { type: :point, default: [0, 0, 0], desc: 'intersection of grid 1 / A, mm' },
            x_bays: { type: :array, default: [4000, 4500, 4000], desc: 'spacings between numbered grids (X), mm' },
            y_bays: { type: :array, default: [4000, 3500], desc: 'spacings between lettered grids (Y), mm' },
            overrun: { type: :number, default: 1500, min: 0, desc: 'line extension past the outer grids, mm' },
            bubble_diameter: { type: :number, default: 800, min: 100, desc: 'label circle, mm' },
            x_start: { type: :string, default: '1', desc: 'first label along X' },
            y_start: { type: :string, default: 'A', desc: 'first label along Y' },
            both_ends: { type: :boolean, default: true, desc: 'bubbles at both ends' },
            dimensions: { type: :boolean, default: true, desc: 'add bay and overall dimension strings' },
            rotation: { type: :number, default: 0, desc: 'degrees about Z through origin' }
          }) do |p, ctx|
    xb = p[:x_bays].map(&:to_f)
    yb = p[:y_bays].map(&:to_f)
    raise ArgumentError, 'bays must be positive numbers (mm)' unless (xb + yb).all?(&:positive?)

    xs = xb.each_with_object([0.0]) { |b, a| a << a.last + b }
    ys = yb.each_with_object([0.0]) { |b, a| a << a.last + b }
    xl = PlanningDraw.labels(p[:x_start], xs.size)
    yl = PlanningDraw.labels(p[:y_start], ys.size)
    o = p[:overrun]
    r = p[:bubble_diameter] / 2.0
    z = 0.0
    g = Geo.group(ctx.entities, name: "Grid #{xl.first}-#{xl.last} / #{yl.first}-#{yl.last}", tag: :reference)
    ents = g.entities
    draw = lambda do |name, a, b, dir, label|
      sub = ents.add_group
      sub.name = "Grid #{name}"
      e = sub.entities
      e.add_line(PlanningDraw.pt(a[0], a[1], z), PlanningDraw.pt(b[0], b[1], z))
      ends = p[:both_ends] ? [[a, -1], [b, 1]] : [[a, -1]]
      ends.each do |pnt, sgn|
        c = [pnt[0] + dir[0] * r * sgn, pnt[1] + dir[1] * r * sgn]
        e.add_circle(PlanningDraw.pt(c[0], c[1], z), Geo::Z_AXIS, Units.mm(r), 24)
        e.add_text(label, PlanningDraw.pt(c[0], c[1], z))
      end
      sub
    end
    xs.each_with_index { |x, i| draw.call(xl[i], [x, -o], [x, ys.last + o], [0, 1], xl[i]) }
    ys.each_with_index { |y, i| draw.call(yl[i], [-o, y], [xs.last + o, y], [1, 0], yl[i]) }
    if p[:dimensions]
      off_y = Geom::Vector3d.new(0, -Units.mm(o * 0.5), 0)
      off_x = Geom::Vector3d.new(-Units.mm(o * 0.5), 0, 0)
      xs.each_cons(2) { |a, b| ents.add_dimension_linear(PlanningDraw.pt(a, 0), PlanningDraw.pt(b, 0), off_y) }
      ys.each_cons(2) { |a, b| ents.add_dimension_linear(PlanningDraw.pt(0, a), PlanningDraw.pt(0, b), off_x) }
      if xs.size > 2
        ents.add_dimension_linear(PlanningDraw.pt(0, 0), PlanningDraw.pt(xs.last, 0), Geom::Vector3d.new(0, -Units.mm(o), 0))
      end
      if ys.size > 2
        ents.add_dimension_linear(PlanningDraw.pt(0, 0), PlanningDraw.pt(0, ys.last), Geom::Vector3d.new(-Units.mm(o), 0, 0))
      end
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.track(g)
    ctx.note("Grid #{xl.join(',')} x #{yl.join(',')}: overall #{xs.last.round} x #{ys.last.round} mm. Column " \
             'centres sit on grid intersections; keep the grid on its own tag (Z02-Reference).')
    if (xb + yb).any? { |b| b > 6000 }
      ctx.warn('A bay exceeds 6.0 m: beams/slabs grow deep in reinforced concrete houses; confirm with the ' \
               'structural engineer (rule of thumb: 3.5-5.5 m bays for residential RC frames).')
    end
    { grid: { x: xl.zip(xs.map(&:round)).to_h, y: yl.zip(ys.map(&:round)).to_h,
              intersections: xl.product(yl).map { |a, b| "#{a}/#{b}" } } }
  end

  # ---------------------------------------------------------------------------
  # room_block
  # ---------------------------------------------------------------------------
  builder('room_block',
          category: 'planning',
          description: 'Space-planning massing block for one room: coloured floor plate by function plus an ' \
                       'optional translucent volume, labelled with name, size and area; runs room_check (IRC ' \
                       'R304/R305 + comfortable sizes) and warns when the room is undersized.',
          params: {
            name: { type: :string, default: 'Living' },
            function: { type: :enum, values: PlanningDraw::FUNCTION_COLORS.keys, default: 'living' },
            origin: { type: :point, default: [0, 0, 0], desc: 'south-west inner corner at floor level, mm' },
            length: { type: :number, default: 5000, min: 100, desc: 'internal X dimension, mm' },
            width: { type: :number, default: 4200, min: 100, desc: 'internal Y dimension, mm' },
            height: { type: :number, default: 3000, min: 100, desc: 'clear ceiling height, mm' },
            volume: { type: :boolean, default: true, desc: 'draw the translucent room volume' },
            opacity: { type: :number, default: 0.3, min: 0.05, max: 1.0, desc: 'volume opacity' },
            rotation: { type: :number, default: 0 },
            check: { type: :boolean, default: true, desc: 'run room_check and report failures as warnings' }
          }) do |p, ctx|
    l = p[:length]
    w = p[:width]
    area = l * w / 1e6
    label = "#{p[:name]}\n#{format('%.2f x %.2f m', l / 1000.0, w / 1000.0)}\n#{format('%.1f m²', area)}"
    g = Geo.group(ctx.entities, name: "Room - #{p[:name]} #{format('%.1f', area)} m2", tag: :reference)
    Geo.part(g.entities, 0, 0, 0, l, w, 20, name: 'Floor plate',
                                                     material: PlanningDraw.zone_material(ctx.model, p[:function]))
    if p[:volume]
      Geo.part(g.entities, 0, 0, 20, l, w, p[:height] - 20, name: 'Room volume',
                                                                  material: PlanningDraw.zone_material(ctx.model, p[:function], p[:opacity]))
    end
    g.entities.add_text(label, PlanningDraw.pt(l / 2.0, w / 2.0, p[:volume] ? p[:height] : 20))
    g.set_attribute('mzory_architect', 'function', p[:function])
    g.set_attribute('mzory_architect', 'area_m2', area.round(2))
    Geo.place(g, p[:origin], p[:rotation])
    ctx.track(g)
    ctx.note("#{p[:name]}: #{format('%.2f', l / 1000.0)} x #{format('%.2f', w / 1000.0)} m = #{format('%.2f', area)} m2 net.")
    ctype = PlanningDraw::CHECK_TYPE[p[:function]] || p[:function]
    if p[:check] && Planning::TYPICAL.key?(ctype)
      res = ctx.calc('room_check', 'type' => ctype, 'length' => l, 'width' => w, 'ceiling_height' => p[:height])
      res[:checks].reject { |c| c[:ok] }.each do |c|
        ctx.warn("#{p[:name]}: #{c[:rule]} #{c[:value]} (needs #{c[:limit]}; #{c[:source]})")
      end
    end
    g
  end

  # ---------------------------------------------------------------------------
  # program_blocks
  # ---------------------------------------------------------------------------
  builder('program_blocks',
          category: 'planning',
          description: 'Lays out a whole space programme as room_block massing blocks sized from each area, ' \
                       'grouped by zone (public / private / service) in rows, to compare areas and start the ' \
                       'bubble-to-plan stage. Returns the area schedule.',
          params: {
            rooms: { type: :array, required: true,
                     example: [{ 'name' => 'Guest reception', 'function' => 'guest_reception', 'area' => 30 },
                               { 'name' => 'Living', 'function' => 'living', 'area' => 24 },
                               { 'name' => 'Kitchen', 'function' => 'kitchen', 'area' => 12 },
                               { 'name' => 'Bedroom 1', 'function' => 'bedroom', 'area' => 13 },
                               { 'name' => 'Bath', 'function' => 'bathroom', 'area' => 4.5 }],
                     desc: '[{name, function, area (m2) | length+width (mm)}]' },
            origin: { type: :point, default: [0, -20_000, 0], desc: 'start of the diagram (keep it off the building), mm' },
            max_row_length: { type: :number, default: 20_000, min: 2000, desc: 'mm' },
            gap: { type: :number, default: 600, min: 0, desc: 'space between blocks, mm' },
            aspect: { type: :number, default: 1.3, min: 1.0, max: 3.0, desc: 'length/width of blocks given by area' },
            height: { type: :number, default: 3000, min: 100 }
          }) do |p, ctx|
    zone = lambda do |f|
      if %w[guest_reception living family dining].include?(f) then 0
      elsif %w[bedroom master_bedroom study bathroom wc].include?(f) then 1
      else 2
      end
    end
    list = p[:rooms].each_with_index.map do |rm, i|
      rm = rm.each_with_object({}) { |(k, v), h| h[k.to_s] = v }
      f = rm['function'] || rm['type'] || 'other'
      f = 'other' unless PlanningDraw::FUNCTION_COLORS.key?(f.to_s)
      if rm['length'] && rm['width']
        l = rm['length'].to_f
        w = rm['width'].to_f
      elsif rm['area']
        a = rm['area'].to_f * 1e6
        raise ArgumentError, "rooms[#{i}]: area must be > 0" unless a.positive?

        l = (Math.sqrt(a * p[:aspect]) / 50.0).round * 50.0
        w = (a / l / 50.0).round * 50.0
      else
        raise ArgumentError, "rooms[#{i}]: give area (m2) or length and width (mm)"
      end
      { name: (rm['name'] || "Room #{i + 1}").to_s, function: f.to_s, length: l, width: w, zone: zone.call(f.to_s), i: i }
    end
    x = 0.0
    y = 0.0
    row_d = 0.0
    last_zone = nil
    schedule = []
    list.sort_by { |r| [r[:zone], r[:i]] }.each do |r|
      if (x.positive? && x + r[:length] > p[:max_row_length]) || (!last_zone.nil? && r[:zone] != last_zone && x.positive?)
        x = 0.0
        y -= row_d + p[:gap] * 2
        row_d = 0.0
      end
      o = p[:origin]
      ctx.build('room_block', 'name' => r[:name], 'function' => r[:function],
                              'origin' => [o[0] + x, o[1] + y - r[:width], o[2]],
                              'length' => r[:length], 'width' => r[:width], 'height' => p[:height])
      schedule << { name: r[:name], function: r[:function], size_mm: [r[:length].round, r[:width].round],
                    area_m2: (r[:length] * r[:width] / 1e6).round(2) }
      x += r[:length] + p[:gap]
      row_d = [row_d, r[:width]].max
      last_zone = r[:zone]
    end
    total = schedule.sum { |s| s[:area_m2] }
    ctx.note("#{schedule.size} rooms, net #{total.round(1)} m2. Rows: public, private, service. Use space_program " \
             'for gross area with circulation and walls.')
    { schedule: schedule, net_area_m2: total.round(2) }
  end

  # ---------------------------------------------------------------------------
  # level_marker
  # ---------------------------------------------------------------------------
  builder('level_marker',
          category: 'planning',
          description: 'Storey level markers (FFL / roof / natural ground) as labelled triangles and ticks on a ' \
                       'vertical staff, optionally with translucent level planes for section-like checking. ' \
                       'Default: 2 storeys at 3200 mm floor-to-floor, 450 mm plinth.',
          params: {
            position: { type: :point, default: [-3000, -3000, 0], desc: 'staff base in plan, mm' },
            storeys: { type: :integer, default: 2, min: 1, max: 60 },
            floor_to_floor: { type: :number, default: 3200, min: 2000, desc: 'mm' },
            plinth: { type: :number, default: 450, min: 0, desc: 'natural ground level below GF FFL, mm' },
            parapet: { type: :number, default: 0, min: 0, desc: 'adds a top-of-parapet level, mm' },
            levels: { type: :array, default: nil, desc: 'override: [{name, z (mm)}] or [[name, z], ...]' },
            planes: { type: :boolean, default: false, desc: 'draw translucent horizontal planes' },
            plane_origin: { type: :point, default: [0, 0, 0], desc: 'min corner of planes, mm' },
            plane_size: { type: :array, default: [12_000, 10_000], desc: '[X, Y] mm' }
          }) do |p, ctx|
    names = %w[GF FF SF TF]
    levels = if p[:levels]
               p[:levels].map do |item|
                 if item.is_a?(Array)
                   [item[0].to_s, item[1].to_f]
                 else
                   [(item['name'] || item[:name]).to_s, (item['z'] || item[:z]).to_f]
                 end
               end
             else
               list = (0...p[:storeys]).map { |i| ["#{names[i] || "L#{i}"} FFL", i * p[:floor_to_floor]] }
               list << ['Roof', p[:storeys] * p[:floor_to_floor]]
               list << ['Parapet top', p[:storeys] * p[:floor_to_floor] + p[:parapet]] if p[:parapet].positive?
               list.unshift(['NGL', -p[:plinth]]) if p[:plinth].positive?
               list
             end
    zs = levels.map { |_, z| z }
    g = Geo.group(ctx.entities, name: 'Levels', tag: :annotation)
    e = g.entities
    e.add_line(PlanningDraw.pt(0, 0, zs.min), PlanningDraw.pt(0, 0, zs.max)) if zs.max > zs.min
    tri = 250.0
    levels.each do |name, z|
      sub = e.add_group
      sub.name = "Level #{name} #{PlanningDraw.level_text(z)}"
      se = sub.entities
      se.add_line(PlanningDraw.pt(-600, 0, z), PlanningDraw.pt(1200, 0, z))
      f = se.add_face(PlanningDraw.pt(-tri / 2, 0, z + tri * 0.87), PlanningDraw.pt(tri / 2, 0, z + tri * 0.87),
                      PlanningDraw.pt(0, 0, z))
      f.material = ctx.mat('#202020') if f
      se.add_text("#{name} #{PlanningDraw.level_text(z)}", PlanningDraw.pt(300, 0, z + 120))
    end
    if p[:planes]
      sx, sy = p[:plane_size].map(&:to_f)
      po = p[:plane_origin]
      mat = Materials.define(ctx.model, name: 'Plan - level plane', color: '#6FA8DC', alpha: 0.15)
      levels.each do |name, z|
        sub = e.add_group
        sub.name = "Plane #{name}"
        face = Geo.hface(sub.entities, Geo.rect(po[0] - p[:position][0], po[1] - p[:position][1], sx, sy), z)
        face.material = mat
        face.back_material = mat
      end
    end
    Geo.place(g, [p[:position][0], p[:position][1], p[:position][2]], 0)
    ctx.track(g)
    ctx.note("Levels: #{levels.map { |n, z| "#{n} #{PlanningDraw.level_text(z)}" }.join(', ')} (m, relative to GF FFL ±0.00).")
    { levels: levels.map { |n, z| { name: n, z_mm: z.round } } }
  end

  # ---------------------------------------------------------------------------
  # north_arrow
  # ---------------------------------------------------------------------------
  builder('north_arrow',
          category: 'planning',
          description: 'North arrow symbol on the ground (circle, arrow and N), rotated to TRUE north. ' \
                       'north_angle = degrees true north is turned clockwise from model +Y.',
          params: {
            origin: { type: :point, default: [-4000, -4000, 0], desc: 'centre, mm' },
            size: { type: :number, default: 2000, min: 200, desc: 'circle diameter, mm' },
            north_angle: { type: :number, default: 0, desc: 'deg clockwise from model +Y to true north' },
            z_offset: { type: :number, default: 10, desc: 'lift above origin z to avoid z-fighting, mm' }
          }) do |p, ctx|
    rr = p[:size] / 2.0
    z = p[:z_offset]
    g = Geo.group(ctx.entities, name: 'North arrow', tag: :annotation)
    e = g.entities
    e.add_circle(PlanningDraw.pt(0, 0, z), Geo::Z_AXIS, Units.mm(rr), 32)
    arrow = [[0, rr * 0.95], [-rr * 0.35, -rr * 0.6], [0, -rr * 0.3], [rr * 0.35, -rr * 0.6]]
    sub = e.add_group
    sub.name = 'Arrow'
    f = Geo.hface(sub.entities, arrow, z)
    f.material = ctx.mat('#1E1E1E')
    e.add_text('N', PlanningDraw.pt(0, rr * 1.15, z))
    Geo.place(g, p[:origin], -p[:north_angle])
    ctx.track(g)
    unless p[:north_angle].zero?
      ctx.note("True north is #{p[:north_angle]} deg clockwise from +Y. Set the same in SketchUp's Solar North " \
               'toolbar so shadows (set_shadows) match the site.')
    end
    g
  end

  # ---------------------------------------------------------------------------
  # plot_boundary
  # ---------------------------------------------------------------------------
  builder('plot_boundary',
          category: 'planning',
          description: 'Plot (parcel) polygon with setback lines offset inward per edge, edge-length labels, ' \
                       'buildable-area fill and site figures (plot area, buildable area, max footprint by ' \
                       'coverage, max gross area by FAR). Setbacks/coverage/FAR must come from the Duhok plot plan.',
          params: {
            points: { type: :array, required: true, example: [[0, 0], [20_000, 0], [20_000, 30_000], [0, 30_000]],
                      desc: '[[x,y], ...] plot corners, mm (edge i = point i -> i+1; edge 0 is usually the street)' },
            setback: { type: :number, default: 2000, min: 0, desc: 'setback for every edge, mm' },
            setbacks: { type: :array, default: nil, desc: 'per-edge setbacks [front, side, rear, side...], mm' },
            z: { type: :number, default: 0, desc: 'ground level of the plot, mm (e.g. -450 if FFL is +450)' },
            fill: { type: :boolean, default: true, desc: 'draw plot and buildable faces' },
            max_coverage: { type: :number, default: nil, min: 0, desc: '% or fraction (from the permit)' },
            max_far: { type: :number, default: nil, min: 0, desc: 'floor area ratio (from the permit)' },
            dimensions: { type: :boolean, default: true, desc: 'dimension each setback' }
          }) do |p, ctx|
    pts = p[:points].map { |q| [q[0].to_f, q[1].to_f] }
    raise ArgumentError, 'points needs at least 3 [x,y] corners' if pts.size < 3

    n = pts.size
    sb = if p[:setbacks]
           raise ArgumentError, "setbacks needs #{n} values (one per edge)" unless p[:setbacks].size == n

           p[:setbacks].map(&:to_f)
         else
           [p[:setback]] * n
         end
    inner = Planning.offset_polygon(pts, sb)
    a_plot = Planning.signed_area(pts)
    a_in = Planning.signed_area(inner)
    flipped = (0...n).any? do |i|
      a = pts[i]
      b = pts[(i + 1) % n]
      c = inner[i]
      d = inner[(i + 1) % n]
      (b[0] - a[0]) * (d[0] - c[0]) + (b[1] - a[1]) * (d[1] - c[1]) <= 0
    end
    if flipped || a_in.abs < 1e6 || (a_in <=> 0) != (a_plot <=> 0)
      raise ArgumentError, 'setbacks are too large for this plot: no buildable area left'
    end

    z = p[:z]
    g = Geo.group(ctx.entities, name: "Plot #{format('%.1f', a_plot.abs / 1e6)} m2", tag: :site)
    e = g.entities
    pl = e.add_group
    pl.name = 'Plot boundary'
    if p[:fill]
      f = Geo.hface(pl.entities, pts, z + 2)
      f.material = ctx.mat('#E9E4D6')
    else
      pl.entities.add_edges((pts + [pts.first]).map { |q| PlanningDraw.pt(q[0], q[1], z + 2) })
    end
    sbg = e.add_group
    sbg.name = 'Setback line (buildable area)'
    if p[:fill]
      f2 = Geo.hface(sbg.entities, inner, z + 6)
      f2.material = Materials.define(ctx.model, name: 'Plan - buildable area', color: '#9BD18B', alpha: 0.45)
    else
      sbg.entities.add_edges((inner + [inner.first]).map { |q| PlanningDraw.pt(q[0], q[1], z + 6) })
    end
    pts.each_with_index do |a, i|
      b = pts[(i + 1) % n]
      mid = [(a[0] + b[0]) / 2.0, (a[1] + b[1]) / 2.0]
      len = Geo.dist2(a, b)
      e.add_text("Edge #{i}: #{format('%.2f', len / 1000.0)} m, setback #{format('%.2f', sb[i] / 1000.0)} m",
                 PlanningDraw.pt(mid[0], mid[1], z + 10))
      next unless p[:dimensions] && sb[i].positive?

      ia = inner[i]
      ib = inner[(i + 1) % n]
      dx = ib[0] - ia[0]
      dy = ib[1] - ia[1]
      t = ((mid[0] - ia[0]) * dx + (mid[1] - ia[1]) * dy) / (dx * dx + dy * dy)
      foot = [ia[0] + dx * t, ia[1] + dy * t]
      along = Geom::Vector3d.new(Units.mm((b[0] - a[0]) / len * 600), Units.mm((b[1] - a[1]) / len * 600), 0)
      e.add_dimension_linear(PlanningDraw.pt(mid[0], mid[1], z + 10), PlanningDraw.pt(foot[0], foot[1], z + 10), along)
    end
    ctx.track(g)
    plot_m2 = a_plot.abs / 1e6
    build_m2 = a_in.abs / 1e6
    data = { plot_area_m2: plot_m2.round(2), perimeter_m: (Planning.perimeter(pts) / 1000.0).round(2),
             buildable_area_m2: build_m2.round(2), setback_polygon: inner.map { |q| q.map(&:round) } }
    cov = Planning.fraction(p[:max_coverage])
    if cov
      data[:max_footprint_by_coverage_m2] = (plot_m2 * cov).round(2)
      data[:max_footprint_m2] = [plot_m2 * cov, build_m2].min.round(2)
    end
    if p[:max_far]
      data[:max_gross_floor_area_m2] = (plot_m2 * p[:max_far]).round(2)
      fp = data[:max_footprint_m2] || build_m2
      data[:storeys_to_reach_far] = (plot_m2 * p[:max_far] / fp).ceil if fp.positive?
    end
    ctx.note("Plot #{plot_m2.round(1)} m2; buildable inside setbacks #{build_m2.round(1)} m2.")
    ctx.warn('Setbacks, coverage, FAR and height limits must come from the Duhok municipality plot plan / ' \
             'building permit; the defaults here are placeholders.')
    data
  end

  # ---------------------------------------------------------------------------
  # dimension_chain
  # ---------------------------------------------------------------------------
  builder('dimension_chain',
          category: 'planning',
          description: 'Linear dimension string through a list of points (wall faces, openings, grid lines) ' \
                       'plus an optional overall dimension, on the annotation tag. Uses SketchUp linear dimensions.',
          params: {
            points: { type: :array, required: true, example: [[0, 0, 0], [1200, 0, 0], [2400, 0, 0], [6000, 0, 0]],
                      desc: '[[x,y,z], ...] mm in order along the string' },
            offset: { type: :array, default: [0, -800, 0], desc: 'offset vector of the dimension line, mm' },
            overall: { type: :boolean, default: true, desc: 'add an overall dimension further out' },
            name: { type: :string, default: 'Dimensions' }
          }) do |p, ctx|
    pts = p[:points].map { |q| [q[0].to_f, q[1].to_f, (q[2] || 0).to_f] }
    raise ArgumentError, 'points needs at least 2 points' if pts.size < 2

    off = p[:offset].map(&:to_f)
    raise ArgumentError, 'offset must not be zero' if off.all?(&:zero?)

    v = Geom::Vector3d.new(Units.mm(off[0]), Units.mm(off[1]), Units.mm(off[2] || 0))
    g = Geo.group(ctx.entities, name: p[:name], tag: :annotation)
    lens = []
    pts.each_cons(2) do |a, b|
      next if a == b

      g.entities.add_dimension_linear(Units.pt(*a), Units.pt(*b), v)
      lens << Math.sqrt((b[0] - a[0])**2 + (b[1] - a[1])**2 + (b[2] - a[2])**2).round
    end
    if p[:overall] && pts.size > 2
      g.entities.add_dimension_linear(Units.pt(*pts.first), Units.pt(*pts.last), Geom::Vector3d.new(v.x * 2, v.y * 2, v.z * 2))
    end
    ctx.track(g)
    { segments_mm: lens, overall_mm: lens.sum }
  end

  # ---------------------------------------------------------------------------
  # presentation_scenes
  # ---------------------------------------------------------------------------
  builder('presentation_scenes',
          category: 'planning',
          description: 'Creates a standard set of scenes framed on the model: aerial views, the four elevations ' \
                       '(parallel projection), a plan view and an eye-level two-point street view (1.6 m eye).',
          params: {
            scenes: { type: :array, default: %w[aerial_sw aerial_ne elev_south elev_north elev_east elev_west plan street_sw],
                      desc: 'any of aerial_sw aerial_se aerial_ne aerial_nw elev_south elev_north elev_east elev_west plan street_sw street_se' },
            prefix: { type: :string, default: '', desc: 'text before each scene name' },
            eye_height: { type: :number, default: 1600, min: 300, desc: 'street view eye height above FFL, mm' },
            fov: { type: :number, default: 45, min: 10, max: 120, desc: 'perspective field of view, degrees' }
          }) do |p, ctx|
    m = ctx.model
    bb = m.bounds
    if bb.valid?
      c = bb.center
      cx = Units.to_mm(c.x)
      cy = Units.to_mm(c.y)
      cz = Units.to_mm(c.z)
      diag = [Units.to_mm(bb.diagonal), 3000].max
    else
      cx = 5000.0
      cy = 5000.0
      cz = 3000.0
      diag = 15_000.0
    end
    view = m.active_view
    cam = view.camera
    saved = [cam.eye, cam.target, cam.up, cam.perspective?]
    dist = diag * 1.6
    defs = {
      'aerial_sw' => ['Aerial SW', [-1, -1, 0.75], true], 'aerial_se' => ['Aerial SE', [1, -1, 0.75], true],
      'aerial_ne' => ['Aerial NE', [1, 1, 0.75], true], 'aerial_nw' => ['Aerial NW', [-1, 1, 0.75], true],
      'elev_south' => ['Elevation South', [0, -1, 0], false], 'elev_north' => ['Elevation North', [0, 1, 0], false],
      'elev_east' => ['Elevation East', [1, 0, 0], false], 'elev_west' => ['Elevation West', [-1, 0, 0], false],
      'plan' => ['Plan', [0, 0, 1], false],
      'street_sw' => ['Street view SW', [-1, -1.6, 0], true], 'street_se' => ['Street view SE', [1, -1.6, 0], true]
    }
    made = []
    p[:scenes].each do |key|
      d = defs[key.to_s] || raise(ArgumentError, "unknown scene '#{key}'. Use: #{defs.keys.join(', ')}")
      label, dir, persp = d
      vec = Geom::Vector3d.new(*dir).normalize
      if key.to_s.start_with?('street')
        h = p[:eye_height]
        eye = Units.pt(cx + vec.x * dist * 0.9, cy + vec.y * dist * 0.9, h)
        target = Units.pt(cx, cy, h) # horizontal view = two-point perspective (verticals stay vertical)
      else
        eye = Units.pt(cx + vec.x * dist, cy + vec.y * dist, cz + vec.z * dist)
        target = Units.pt(cx, cy, cz)
      end
      up = key.to_s == 'plan' ? Geo::Y_AXIS : Geo::Z_AXIS
      cam.set(eye, target, up)
      cam.perspective = persp
      cam.fov = p[:fov] if persp
      view.zoom_extents unless key.to_s.start_with?('street')
      name = "#{p[:prefix]}#{label}"
      page = m.pages[name] || m.pages.add(name)
      page.update if page.respond_to?(:update)
      made << name
    end
    cam.set(saved[0], saved[1], saved[2])
    cam.perspective = saved[3]
    ctx.note("Scenes: #{made.join(', ')}. Turn shadows on (set_shadows) before updating scenes that should keep them.")
    { scenes: made }
  end
end
