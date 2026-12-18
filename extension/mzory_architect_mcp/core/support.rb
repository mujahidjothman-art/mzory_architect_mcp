# frozen_string_literal: true

module MzoryArchitect
  # Nothing hangs in the air: before a piece is drawn it is moved against what carries it (ceiling, wall or floor),
  # and qc_scan reports every piece that touches nothing.
  module Support
    HANGING = %w[chandelier pendant].freeze
    ON_WALL = %w[curtain mirror wall_art].freeze
    TOUCH = 6.0 # mm: closer than this counts as fixed
    INSIDE = 60.0 # mm: rays start this deep inside the piece, so a piece sunk into the floor is still "standing"

    module_function

    # First thing met from a point (mm) along a direction, ignoring the piece itself: distance in mm or nil.
    def distance(model, from, dir, limit, ignore = nil)
      p = Units.pt(*from)
      v = Geom::Vector3d.new(*dir)
      gone = 0.0
      12.times do
        hit = model.raytest([p, v], true)
        return nil if hit.nil?

        gone += Units.to_mm(p.distance(hit[0]))
        return nil if gone > limit
        return gone unless ignore && hit[1].include?(ignore)

        p = hit[0].offset(v, Units.mm(0.2))
        gone += 0.2
      end
      nil
    end

    def turned(x, y, deg)
      a = deg * Math::PI / 180
      [x * Math.cos(a) - y * Math.sin(a), x * Math.sin(a) + y * Math.cos(a)]
    end

    # Where the ordered piece really goes: [position, height, note]. Only small corrections; a hanging lamp keeps the
    # height of its underside and its rods grow or shrink until the canopy meets the ceiling.
    def settle(model, type, size, pos, rot)
      w, d, h = size
      x, y, z = pos
      z = z.to_f
      if HANGING.include?(type)
        up = distance(model, [x, y, z + [h * 0.2, 50].min], [0, 0, 1], 6000)
        return [[x, y, z], h, "No ceiling above the #{type}: it hangs at the ordered height."] if up.nil?

        room = up + [h * 0.2, 50].min
        return [[x, y, z], room, nil] if room >= h * 0.5

        [[x, y, z + room - h], h, "The ceiling is low here: the #{type} was raised to fit under it."]
      elsif ON_WALL.include?(type)
        back = turned(0, -1, rot) + [0]
        level = type == 'curtain' ? h - 40 : h / 2.0
        near = [-0.35, 0, 0.35].map do |k|
          ox, oy = turned(w * k, 0, rot)
          distance(model, [x + ox, y + oy, z + level], back, d / 2.0 + 500)
        end.compact.min
        return [[x, y, z], h, "No wall within 500 mm behind the #{type}: it is not fixed to anything."] if near.nil?

        move = near - d / 2.0
        [[x + back[0] * move, y + back[1] * move, z], h, nil]
      else
        tops = [[0, 0], [-0.4, -0.4], [0.4, -0.4], [0.4, 0.4], [-0.4, 0.4]].map do |u, v|
          ox, oy = turned(w * u, d * v, rot)
          down = distance(model, [x + ox, y + oy, z + INSIDE], [0, 0, -1], 360)
          down && z + INSIDE - down
        end.compact
        return [[x, y, z], h, nil] if tops.empty?

        [[x, y, tops.max], h, nil]
      end
    end

    # The nearest carrier of a finished piece: { side:, gap_mm: }, gap 0 = fixed; side nil = nothing near at all.
    def nearest(model, entity, limit = 3000.0)
      b = entity.bounds
      lo = [b.min.x, b.min.y, b.min.z].map { |v| Units.to_mm(v) }
      hi = [b.max.x, b.max.y, b.max.z].map { |v| Units.to_mm(v) }
      at = ->(k, f) { lo[k] + (hi[k] - lo[k]) * f }
      spots = [0.5, 0.08, 0.92]
      flat = spots.product(spots)
      best = { side: nil, gap_mm: nil }
      tries = { 'floor' => flat.map { |u, v| [[at.call(0, u), at.call(1, v), lo[2] + INSIDE], [0, 0, -1]] },
                'ceiling' => flat.map { |u, v| [[at.call(0, u), at.call(1, v), hi[2] - INSIDE], [0, 0, 1]] },
                'wall' => spots.product([0.5, 0.93]).flat_map do |u, v|
                  z = at.call(2, v)
                  [[[at.call(0, u), lo[1] + INSIDE, z], [0, -1, 0]], [[at.call(0, u), hi[1] - INSIDE, z], [0, 1, 0]],
                   [[lo[0] + INSIDE, at.call(1, u), z], [-1, 0, 0]], [[hi[0] - INSIDE, at.call(1, u), z], [1, 0, 0]]]
                end }
      tries.each do |side, rays|
        rays.each do |from, dir|
          far = distance(model, from, dir, limit + INSIDE, entity)
          next if far.nil?

          gap = [far - INSIDE, 0.0].max
          best = { side: side, gap_mm: gap.round(1) } if best[:gap_mm].nil? || gap < best[:gap_mm]
          return { side: side, gap_mm: 0.0 } if gap <= TOUCH
        end
      end
      best
    end
  end
end
