# frozen_string_literal: true

module MzoryArchitect
  # Split air conditioners: wall indoor units, outdoor condensing units (floor,
  # roof or wall bracket) and a whole-room layout from the ac_cooling_load
  # calculator. Real catalogue sizes so they can be coordinated with gypsum
  # ceilings, curtains, windows and the facade.
  module HvacKit
    module_function

    TAG = 'M01-HVAC'

    def sub(ents, name, mat = nil)
      g = ents.add_group
      yield g.entities
      Geo.style(g, name: name, material: mat)
    end

    def box(ents, x, y, z, w, d, h, mat, name)
      return nil unless w > 0.5 && d > 0.5 && h > 0.5

      Geo.part(ents, x, y, z, w, d, h, material: mat, name: name)
    end

    # Snap any number to the nearest standard split size.
    def snap(btu)
      Hvac::SPLIT_SIZES.min_by { |s| (s - btu.to_f).abs }
    end
  end

  builder('split_ac_indoor',
          category: 'hvac',
          description: 'Wall-mounted split AC indoor unit at catalogue size for 9000-30000 BTU/h, hung 150 mm below ' \
                       'the ceiling (unit bottom >= 2.3 m above the floor per LG manuals), with front panel, louvre, ' \
                       'display and the Ø65 pipe sleeve through the wall. origin = wall face at floor level, unit centre.',
          params: {
            origin: { type: :point, default: [0, 0, 0], desc: 'point on the wall face at FLOOR level, unit centre, mm' },
            rotation: { type: :number, default: 0, desc: 'deg; 0 = unit faces -Y (room on -Y side of the wall)' },
            capacity: { type: :integer, default: 12_000, desc: 'BTU/h: 9000, 12000, 18000, 24000 or 30000' },
            ceiling_height: { type: :number, default: 3000, min: 2200, desc: 'finished ceiling (or bulkhead) height, mm' },
            top_gap: { type: :number, default: 150, min: 50, desc: 'unit top to ceiling, mm' },
            pipe_side: { type: :enum, values: %w[left right], default: 'left', desc: 'side of the pipe sleeve, seen from the room' },
            wall_thickness: { type: :number, default: 250, min: 100, desc: 'for the sleeve length, mm' },
            mark: { type: :string, default: 'AC', desc: 'label, e.g. AC-1' }
          }) do |p, ctx|
    size = HvacKit.snap(p[:capacity])
    ctx.warn("Capacity #{p[:capacity].round} BTU/h is not a standard split size: used #{size}.") if size != p[:capacity].round
    w, d, h = Hvac::INDOOR_DIMS[size]
    b = p[:ceiling_height] - p[:top_gap] - h
    g = Geo.group(ctx.entities, name: format('%s split %d BTU %dx%d', p[:mark], size, w, h), tag: HvacKit::TAG) do |e|
      x0 = -w / 2.0
      HvacKit.box(e, x0, -d + 18, b, w, d - 18, h, 'plastic_white', 'Casing')
      HvacKit.box(e, x0 + 6, -d, b + h * 0.38, w - 12, 18, h * 0.58, 'plastic_white', 'Front panel')
      HvacKit.box(e, x0 + 40, -d + 25, b - 3, w - 80, d * 0.45, 3, 'rubber_black', 'Air outlet')
      HvacKit.box(e, x0 + 46, -d - 14, b + 4, w - 92, 55, 7, 'plastic_white', 'Louvre flap')
      HvacKit.box(e, w / 2.0 - 140, -d - 2, b + h * 0.47, 70, 2, 16, 'rubber_black', 'Display')
      HvacKit.box(e, x0 + 30, -d - 1, b + h * 0.92, w - 60, 1, 6, 'steel_white', 'Intake grille line')
      sx = p[:pipe_side] == 'left' ? x0 + 70 : -(x0 + 70) # facing the wall (+Y) from the room, left is -X
      HvacKit.sub(e, 'Pipe sleeve Ø65', 'upvc_grey') do |s|
        Geo.rod(s, [sx, 0, b + 45], [sx, p[:wall_thickness], b + 45 - p[:wall_thickness] / 50.0], 32.5, segments: 16)
      end
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.note(format('%s: %d BTU/h unit %dx%dx%d mm, top %d mm, bottom %d mm above the floor; pipes %s" / %s".',
                    p[:mark], size, w, d, h, (b + h).round, b.round, Hvac::PIPES[size][0], Hvac::PIPES[size][1]))
    ctx.warn("Unit bottom only #{b.round} mm above the floor: manufacturers ask for >= 2300 mm.") if b < 2300
    ctx.note('AC power point at ~2200 mm beside the unit; condensate drain falls >= 1:100 to a trap or outside.')
    ctx.track(g)
  end

  builder('ac_outdoor_unit',
          category: 'hvac',
          description: 'Split AC outdoor condensing unit at catalogue size, on a concrete plinth (ground), on rubber ' \
                       'blocks/steel stand (roof) or on steel wall brackets, with fan grille, valve cover and the ' \
                       'insulated pipe run to the wall; reports the service clearances (rear 300, front 700 mm).',
          params: {
            origin: { type: :point, default: [0, 0, 0], desc: 'outside wall face at ground/roof level, unit centre, mm' },
            rotation: { type: :number, default: 0, desc: 'deg; 0 = fan faces -Y, back to the wall' },
            capacity: { type: :integer, default: 12_000, desc: 'BTU/h of the matching indoor unit' },
            mount: { type: :enum, values: %w[ground roof bracket], default: 'roof' },
            mount_height: { type: :number, default: 1800, min: 300, desc: 'bracket only: unit base above origin, mm' },
            rear_gap: { type: :number, default: 300, min: 50, desc: 'wall to unit back, mm' },
            mark: { type: :string, default: 'ODU' }
          }) do |p, ctx|
    size = HvacKit.snap(p[:capacity])
    w, d, h = Hvac::OUTDOOR_DIMS[size]
    r = p[:rear_gap]
    y_back = -r
    y_front = -r - d
    base = case p[:mount]
           when 'ground' then 100
           when 'roof' then 150
           else p[:mount_height]
           end
    g = Geo.group(ctx.entities, name: format('%s outdoor %d BTU %dx%dx%d', p[:mark], size, w, d, h), tag: HvacKit::TAG) do |e|
      x0 = -w / 2.0
      HvacKit.box(e, x0, y_front, base, w, d, h, 'steel_white', 'Casing')
      fr = [h * 0.4, w * 0.28].min
      fx = x0 + w * 0.4
      fz = base + h / 2.0
      HvacKit.sub(e, 'Fan opening', 'rubber_black') { |s| Geo.rod(s, [fx, y_front, fz], [fx, y_front - 4, fz], fr, segments: 32) }
      [0.82, 0.55].each_with_index do |k, i|
        HvacKit.sub(e, "Grille ring #{i + 1}", 'steel_black') do |s|
          Geo.rod(s, [fx, y_front - 4, fz], [fx, y_front - 6 - i, fz], fr * k, segments: 32)
        end
      end
      HvacKit.sub(e, 'Fan hub', 'steel_white') { |s| Geo.rod(s, [fx, y_front - 6, fz], [fx, y_front - 12, fz], fr * 0.18, segments: 16) }
      HvacKit.box(e, w / 2.0, y_front + d * 0.35, base + h * 0.12, 12, d * 0.45, h * 0.32, 'steel_white', 'Valve cover')
      HvacKit.sub(e, 'Insulated pipes to wall', 'rubber_black') do |s|
        Geo.rod(s, [w / 2.0 + 30, y_front + d * 0.55, base + h * 0.2], [w / 2.0 + 30, 0, base + h * 0.2 + 30], 25, segments: 12)
      end
      case p[:mount]
      when 'ground'
        HvacKit.box(e, x0 - 50, y_front - 50, 0, w + 100, d + 100, 100, 'concrete', 'Concrete plinth 100')
      when 'roof'
        [x0 + 60, w / 2.0 - 160].each_with_index do |bx, i|
          HvacKit.box(e, bx, y_front - 20, 0, 100, d + 40, 150, 'rubber_black', "Anti-vibration block #{i + 1}")
        end
      else
        [x0 + 80, w / 2.0 - 120].each_with_index do |bx, i|
          HvacKit.box(e, bx, y_front - 60, base - 40, 40, d + r + 60, 40, 'steel_black', "Bracket arm #{i + 1}")
          HvacKit.box(e, bx, -40, base - 40 - 400, 40, 40, 400, 'steel_black', "Bracket wall leg #{i + 1}")
          HvacKit.sub(e, "Bracket strut #{i + 1}", 'steel_black') do |s|
            Geo.rod(s, [bx + 20, -20, base - 420], [bx + 20, y_front + 40, base - 40], 12, segments: 8)
          end
        end
      end
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.note(format('%s: %dx%dx%d mm on %s; keep rear >= 300, front >= 700, sides >= 300 mm free (600 mm on the ' \
                    'service side). Shade it from the west sun but never box it in.', p[:mark], w, d, h, p[:mount]))
    ctx.warn("Rear gap #{r.round} mm is tight: most manuals ask for 100-300 mm behind the unit.") if r < 100
    ctx.track(g)
  end

  builder('ac_room',
          category: 'hvac',
          description: 'Air-conditions a rectangular room: runs ac_cooling_load, picks the number and size of split ' \
                       'units and hangs them on the wall that throws air along the long side of the room (or the ' \
                       'wall you choose), evenly spaced, at the right height under the ceiling.',
          params: {
            origin: { type: :point, default: [0, 0, 0], desc: 'room min corner (inside faces) at floor level, mm' },
            length: { type: :number, default: 5000, min: 1000, desc: 'along X, mm' },
            width: { type: :number, default: 4000, min: 1000, desc: 'along Y, mm' },
            ceiling_height: { type: :number, default: 3000, min: 2200 },
            mount_wall: { type: :enum, values: %w[auto north south east west], default: 'auto',
                          desc: 'auto = a short wall, so the air throws along the room' },
            room_type: { type: :enum, values: Hvac::ROOM_TYPES, default: 'bedroom' },
            occupants: { type: :integer, default: 2, min: 0 },
            sun: { type: :enum, values: %w[shaded normal sunny], default: 'normal' },
            top_floor: { type: :boolean, default: false },
            climate: { type: :enum, values: Hvac::CLIMATE.keys, default: 'duhok' },
            wall_thickness: { type: :number, default: 250, min: 100 }
          }) do |p, ctx|
    c = ctx.calc('ac_cooling_load', length: p[:length], width: p[:width], ceiling_height: p[:ceiling_height],
                                    room_type: p[:room_type], occupants: p[:occupants], sun: p[:sun],
                                    top_floor: p[:top_floor], climate: p[:climate])[:result]
    l = p[:length]
    w = p[:width]
    x0, y0, z0 = p[:origin]
    wall = p[:mount_wall]
    wall = l >= w ? 'west' : 'south' if wall == 'auto'
    # [start point, direction along the wall, wall length, rotation]
    spec = {
      'south' => [[x0, y0], [1, 0], l, 180], 'north' => [[x0, y0 + w], [1, 0], l, 0],
      'west' => [[x0, y0], [0, 1], w, 90], 'east' => [[x0 + l, y0], [0, 1], w, 270]
    }[wall]
    (sx, sy), (dx, dy), len, rot = spec
    n = c[:units]
    units = []
    n.times do |k|
      s = (k + 0.5) * len / n
      units << ctx.build('split_ac_indoor', 'origin' => [sx + dx * s, sy + dy * s, z0], 'rotation' => rot,
                                            'capacity' => c[:unit_size_btu_h], 'ceiling_height' => p[:ceiling_height],
                                            'wall_thickness' => p[:wall_thickness], 'mark' => "AC-#{k + 1}")
    end
    ctx.note(format('Cooling load ~%d BTU/h (%.2f kW, %d BTU/h per m2) -> %d x %d BTU/h on the %s wall.',
                    c[:cooling_load_btu_h], c[:cooling_load_kw], c[:btu_per_m2], n, c[:unit_size_btu_h], wall))
    ctx.note('Estimate only: confirm with an HVAC load calculation. Place each outdoor unit with ac_outdoor_unit ' \
             '(pipe run ideally <= 15 m, see the unit manual).')
    ctx.track(units)
    { cooling: c, mount_wall: wall, groups: units.size }
  end
end
