# frozen_string_literal: true

module MzoryArchitect
  # Every public parameter of this extension is in MILLIMETRES (and degrees).
  # SketchUp's internal unit is the inch, so all geometry goes through here.
  module Units
    MM_PER_INCH = 25.4

    module_function

    # millimetres -> SketchUp internal length (inches)
    def mm(value)
      value.to_f / MM_PER_INCH
    end

    # SketchUp internal length (inches) -> millimetres
    def to_mm(value)
      value.to_f * MM_PER_INCH
    end

    # square inches -> square metres
    def to_m2(sq_in)
      sq_in.to_f * (MM_PER_INCH**2) / 1_000_000.0
    end

    # cubic inches -> cubic metres
    def to_m3(cu_in)
      cu_in.to_f * (MM_PER_INCH**3) / 1_000_000_000.0
    end

    # point from millimetres
    def pt(x, y, z = 0)
      Geom::Point3d.new(mm(x), mm(y), mm(z))
    end

    def pts(list)
      list.map { |p| pt(p[0], p[1], p[2] || 0) }
    end

    def vec(x, y, z = 0)
      Geom::Vector3d.new(x.to_f, y.to_f, z.to_f)
    end

    def deg(a)
      a.to_f * Math::PI / 180.0
    end

    def point_to_mm(p)
      [to_mm(p.x).round(1), to_mm(p.y).round(1), to_mm(p.z).round(1)]
    end

    def bounds_to_mm(bb)
      return nil unless bb.valid?

      {
        min: point_to_mm(bb.min),
        max: point_to_mm(bb.max),
        size: [to_mm(bb.width).round(1), to_mm(bb.height).round(1), to_mm(bb.depth).round(1)]
      }
    end
  end
end
