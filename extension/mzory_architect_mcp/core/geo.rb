# frozen_string_literal: true

module MzoryArchitect
  # Geometry helpers shared by every builder. All lengths are millimetres.
  #
  # Conventions (read docs/CONVENTIONS.md):
  #  * Every builder makes ONE top-level group per element (a footing, a wall, a
  #    cabinet) so the user can move, hide, tag and quantify it.
  #  * Geometry is drawn in the group's LOCAL axes, then the group is placed with
  #    place(group, origin, rot_deg). Local +X = length, +Y = depth, +Z = up.
  #  * Faces are oriented outward before push/pull so solids come out manifold
  #    (that is what makes Entity Info show a volume and quantities work).
  module Geo
    Z_AXIS = Geom::Vector3d.new(0, 0, 1)
    X_AXIS = Geom::Vector3d.new(1, 0, 0)
    Y_AXIS = Geom::Vector3d.new(0, 1, 0)
    ORIGIN = Geom::Point3d.new(0, 0, 0)

    module_function

    def mm(v)
      Units.mm(v)
    end

    def pt(x, y, z = 0)
      Units.pt(x, y, z)
    end

    # ------------------------------------------------------------------
    # groups, tags, materials
    # ------------------------------------------------------------------

    # Creates a group, yields its entities, applies name/tag/material.
    def group(ents, name: nil, tag: nil, material: nil)
      g = ents.add_group
      yield g.entities if block_given?
      style(g, name: name, tag: tag, material: material)
      g
    end

    def style(entity, name: nil, tag: nil, material: nil)
      model = Sketchup.active_model
      entity.name = name.to_s if name && entity.respond_to?(:name=)
      if tag
        layer = Tags.ensure(model, tag)
        entity.layer = layer if layer
      end
      if material
        mat = Materials.get(model, material)
        entity.material = mat if mat
      end
      entity
    end

    # Moves a group/instance from local coordinates to origin [x,y,z] (mm),
    # rotated rot_deg about the vertical axis through that origin.
    def place(entity, origin = [0, 0, 0], rot_deg = 0)
      o = pt(origin[0], origin[1], origin[2] || 0)
      t = Geom::Transformation.translation(Geom::Vector3d.new(o.x, o.y, o.z))
      t *= Geom::Transformation.rotation(ORIGIN, Z_AXIS, Units.deg(rot_deg)) unless rot_deg.to_f.zero?
      entity.transform!(t)
      entity
    end

    # ------------------------------------------------------------------
    # faces & solids
    # ------------------------------------------------------------------

    # Horizontal face from 2D points [[x,y],...] at height z, normal up (or down).
    def hface(ents, poly, z = 0, up: true)
      f = ents.add_face(poly.map { |p| pt(p[0], p[1], z) })
      orient(f, up ? Z_AXIS : Z_AXIS.reverse)
    end

    # Flips a face so its normal points along `dir` (a Vector3d).
    def orient(face, dir)
      face.reverse! if face.normal.dot(dir) < 0
      face
    end

    # Extrudes a horizontal polygon upward by h (mm) from z. Returns the face.
    def extrude_up(ents, poly, h, z = 0)
      raise ArgumentError, 'height must be > 0' unless h.to_f.positive?

      f = hface(ents, poly, z, up: true)
      f.pushpull(mm(h))
      f
    end

    # Rectangular solid in a NEW group; origin is its min corner (mm).
    def box(ents, origin, size, name: nil, tag: nil, material: nil, rot: 0)
      w, d, h = size.map(&:to_f)
      raise ArgumentError, "box size must be positive, got #{size.inspect}" unless [w, d, h].all?(&:positive?)

      g = group(ents, name: name, tag: tag, material: material) do |e|
        extrude_up(e, rect(0, 0, w, d), h)
      end
      place(g, origin, rot)
    end

    # Raw box geometry (no group) inside `ents`; origin = min corner, local coords.
    def raw_box(ents, x, y, z, w, d, h)
      extrude_up(ents, rect(x, y, w, d), h, z)
    end

    # Box inside its own sub-group with its own material (for multi-material parts).
    def part(ents, x, y, z, w, d, h, material: nil, name: nil)
      g = ents.add_group
      raw_box(g.entities, x, y, z, w, d, h)
      style(g, name: name, material: material)
      g
    end

    # Prism from a 2D polygon (local coords) in a new group.
    def prism(ents, poly, h, origin: [0, 0, 0], rot: 0, z: 0, name: nil, tag: nil, material: nil)
      g = group(ents, name: name, tag: tag, material: material) do |e|
        extrude_up(e, poly, h, z)
      end
      place(g, origin, rot)
    end

    # A face in the local XZ plane (y = 0) from points [[x,z],...], pushed by
    # `thickness` toward +Y. Used for walls, doors, panels and profiles.
    def xz_extrude(ents, poly_xz, thickness, y = 0)
      f = ents.add_face(poly_xz.map { |p| pt(p[0], y, p[1]) })
      orient(f, Y_AXIS)
      f.pushpull(mm(thickness))
      f
    end

    # A face in the local YZ plane (x = 0) from points [[y,z],...], pushed toward +X.
    def yz_extrude(ents, poly_yz, thickness, x = 0)
      f = ents.add_face(poly_yz.map { |p| pt(x, p[0], p[1]) })
      orient(f, X_AXIS)
      f.pushpull(mm(thickness))
      f
    end

    # Rectangular plate in XZ with rectangular holes: [[x, z, w, h], ...].
    # Used by walls with door/window openings and by panelled doors.
    def xz_plate_with_holes(ents, width, height, thickness, holes = [], y = 0)
      outer = ents.add_face(rect_xz(0, 0, width, height).map { |p| pt(p[0], y, p[1]) })
      holes.each do |hx, hz, hw, hh|
        inner = ents.add_face(rect_xz(hx, hz, hw, hh).map { |p| pt(p[0], y, p[1]) })
        inner.erase! if inner && inner.valid?
      end
      face = outer.valid? ? outer : ents.grep(Sketchup::Face).max_by(&:area)
      orient(face, Y_AXIS)
      face.pushpull(mm(thickness))
      clean_stray_edges(ents)
      face
    end

    # Erases edges that bound no face (left over after cutting openings).
    def clean_stray_edges(ents)
      ents.grep(Sketchup::Edge).each { |e| e.erase! if e.valid? && e.faces.empty? }
    end

    # Vertical cylinder; (cx, cy, z) is the centre of the base (mm).
    def cylinder(ents, cx, cy, z, r, h, segments: 24)
      # Own group: a circle drawn on an existing face merges into it and
      # add_face then returns nil in real SketchUp.
      ents = ents.add_group.entities
      edges = ents.add_circle(pt(cx, cy, z), Z_AXIS, mm(r), segments)
      f = ents.add_face(edges)
      raise ArgumentError, "cylinder: SketchUp could not make the face (r=#{r} mm)" unless f

      orient(f, Z_AXIS)
      f.pushpull(mm(h))
      f
    end

    # Cylinder along an arbitrary axis from point a to point b (mm arrays).
    def rod(ents, a, b, r, segments: 12)
      pa = pt(*a)
      pb = pt(*b)
      axis = pb - pa
      raise ArgumentError, 'rod has zero length' if axis.length < 1e-6

      ents = ents.add_group.entities # see cylinder
      edges = ents.add_circle(pa, axis, mm(r), segments)
      f = ents.add_face(edges)
      raise ArgumentError, "rod: SketchUp could not make the face (r=#{r} mm)" unless f

      orient(f, axis)
      f.pushpull(axis.length)
      f
    end

    # Sweeps a 2D profile along a 3D polyline path (Follow Me).
    # profile: [[u, v], ...] mm, where v is up (world Z) and u points to the
    # RIGHT of the walking direction. Walk a room perimeter CLOCKWISE (seen from
    # above) to put a moulding on the room's inside face.
    # path: [[x,y,z], ...] mm. closed: true joins the last point to the first.
    def sweep(ents, profile, path, closed: false)
      raise ArgumentError, 'path needs at least 2 points' if path.size < 2
      raise ArgumentError, 'profile needs at least 3 points' if profile.size < 3

      p0 = pt(*path[0])
      p1 = pt(*path[1])
      dir = (p1 - p0).normalize
      up = dir.parallel?(Z_AXIS) ? X_AXIS : Z_AXIS
      right = dir.cross(up).normalize
      upv = right.cross(dir).normalize
      face_pts = profile.map do |u, v|
        p0.offset(right, mm(u)).offset(upv, mm(v))
      end
      before = ents.to_a
      face = ents.add_face(face_pts)
      orient(face, dir)
      pts = path.map { |p| pt(*p) }
      pts << pts.first if closed
      edges = ents.add_edges(pts)
      face.followme(edges)
      # remove the guide edges that did not become part of the solid
      edges.each { |e| e.erase! if e.valid? && e.faces.empty? }
      heal_seam(ents.to_a - before, p0, dir) if seam_inside_run?(pts, dir)
      face
    end

    # A loop that starts in the middle of a straight run (FacadeGeo.sweep_path): the sweep ends where it began.
    def seam_inside_run?(pts, dir)
      return false if pts.size < 4 || pts.first.distance(pts.last) > 0.001

      (pts[-1] - pts[-2]).normalize.dot(dir) > 0.9999
    end

    # Follow Me leaves the start section standing inside such a loop: a hidden face that shows as a hairline
    # and stops the moulding from being a solid. Erase it and its edges.
    def heal_seam(made, origin, dir)
      on_plane = ->(v) { (v.position - origin).dot(dir).abs < 0.001 }
      faces = made.select { |e| e.is_a?(Sketchup::Face) && e.valid? && e.vertices.all?(&on_plane) }
      seam = made.select { |e| e.is_a?(Sketchup::Edge) && e.valid? && e.vertices.all?(&on_plane) }
      faces.each(&:erase!)
      seam.each do |e|
        next unless e.valid?

        f = e.faces
        e.erase! if f.empty? || (f.size == 2 && f[0].normal.parallel?(f[1].normal))
      end
    end

    # Lathe: revolves a profile [[r, z], ...] (r >= 0, mm) around the vertical
    # axis through (cx, cy). Use for column shafts, balusters, finials, vases.
    def revolve(ents, profile, cx = 0, cy = 0, segments: 32)
      raise ArgumentError, 'profile needs at least 3 points' if profile.size < 3

      rmax = profile.map { |r, _| r.to_f }.max
      raise ArgumentError, 'profile radius must be > 0' unless rmax.positive?

      face = ents.add_face(profile.map { |r, z| pt(cx + r, cy, z) })
      zmin = profile.map { |_, z| z.to_f }.min
      circle = ents.add_circle(pt(cx, cy, zmin), Z_AXIS, mm(rmax), segments)
      face.followme(circle)
      circle.each { |e| e.erase! if e.valid? && e.faces.empty? }
      face
    end

    # ------------------------------------------------------------------
    # 2D point helpers (mm)
    # ------------------------------------------------------------------

    def rect(x, y, w, d)
      [[x, y], [x + w, y], [x + w, y + d], [x, y + d]]
    end

    def rect_xz(x, z, w, h)
      [[x, z], [x + w, z], [x + w, z + h], [x, z + h]]
    end

    # Points on an arc, angles in degrees, inclusive.
    def arc(cx, cy, r, a0, a1, n = 12)
      (0..n).map do |i|
        a = Units.deg(a0 + (a1 - a0) * i.to_f / n)
        [cx + r * Math.cos(a), cy + r * Math.sin(a)]
      end
    end

    # Rounded rectangle outline (for counter tops, rugs, mirrors).
    def rounded_rect(x, y, w, d, r, n = 6)
      r = [r.to_f, w / 2.0, d / 2.0].min
      return rect(x, y, w, d) if r <= 0.5

      arc(x + w - r, y + r, r, -90, 0, n) +
        arc(x + w - r, y + d - r, r, 0, 90, n) +
        arc(x + r, y + d - r, r, 90, 180, n) +
        arc(x + r, y + r, r, 180, 270, n)
    end

    # Offsets a simple rectangle-like polygon (axis aligned) inward by d.
    def inset_rect(x, y, w, d, by)
      rect(x + by, y + by, w - 2 * by, d - 2 * by)
    end

    # Evenly distributes n items along a length: returns centre positions.
    def distribute(length, n, margin = 0)
      return [] if n <= 0
      return [length / 2.0] if n == 1

      usable = length - 2 * margin
      step = usable / (n - 1).to_f
      (0...n).map { |i| margin + i * step }
    end

    # Distance between two 2D points.
    def dist2(a, b)
      Math.hypot(b[0] - a[0], b[1] - a[1])
    end

    # Angle in degrees of the vector a->b in plan.
    def angle2(a, b)
      Math.atan2(b[1] - a[1], b[0] - a[0]) * 180.0 / Math::PI
    end
  end
end
