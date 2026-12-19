# frozen_string_literal: true
#
# A small, test-only stand-in for the SketchUp 2022 Ruby API.
#
# It is NOT a geometry kernel. It records what the extension asks SketchUp to
# do (faces, push/pulls, follow-me sweeps, groups, materials, tags, scenes...)
# and keeps enough geometry (vertices, normals, areas, volumes, bounds) for the
# builders and the dispatcher to be exercised end-to-end outside SketchUp.
#
# Only the API surface used by the extension is mocked. If a builder calls a
# method SketchUp does not have, the test fails here with NoMethodError, which
# is exactly what we want to catch before the code reaches SketchUp.

require 'json'

$mock_loaded_files = {}

def file_loaded?(f)
  $mock_loaded_files.key?(f)
end

def file_loaded(f)
  $mock_loaded_files[f] = true
end

class Numeric
  # SketchUp adds these conversions; internal unit is the inch.
  def mm
    to_f / 25.4
  end

  def cm
    to_f / 2.54
  end

  def m
    to_f / 0.0254
  end

  def inch
    to_f
  end

  def to_mm
    to_f * 25.4
  end

  def degrees
    to_f * Math::PI / 180.0
  end

  def radians
    to_f * 180.0 / Math::PI
  end
end

module Geom
  class PolygonMesh
    attr_reader :polygons

    def initialize(_np = 0, _npoly = 0)
      @pts = []
      @index = {}
      @polygons = []
    end

    def add_point(pt)
      key = pt.to_a.map { |v| v.round(6) }
      @index[key] ||= begin
        @pts << Geom::Point3d.new(*pt.to_a)
        @pts.size
      end
    end

    def set_uv(_index, _uv, _front)
      nil
    end

    def add_polygon(*idx)
      @polygons << idx.flatten
      @polygons.size
    end

    def point_at(i)
      @pts[i - 1]
    end

    def count_points
      @pts.size
    end
  end

  class Vector3d
    attr_accessor :x, :y, :z

    def initialize(*a)
      a = a.first.to_a if a.size == 1
      @x, @y, @z = (a + [0, 0, 0]).first(3).map(&:to_f)
    end

    def to_a
      [x, y, z]
    end

    def length
      Math.sqrt(x * x + y * y + z * z)
    end

    def valid?
      length > 1e-9
    end

    def normalize
      l = length
      raise ArgumentError, 'zero-length vector' if l < 1e-12

      Vector3d.new(x / l, y / l, z / l)
    end

    def normalize!
      n = normalize
      @x, @y, @z = n.to_a
      self
    end

    def reverse
      Vector3d.new(-x, -y, -z)
    end

    def +(o)
      Vector3d.new(x + o.x, y + o.y, z + o.z)
    end

    def -(o)
      Vector3d.new(x - o.x, y - o.y, z - o.z)
    end

    # SketchUp: Vector3d * Vector3d is the cross product.
    def *(o)
      return cross(o) if o.is_a?(Vector3d)

      Vector3d.new(x * o, y * o, z * o)
    end

    def cross(o)
      Vector3d.new(y * o.z - z * o.y, z * o.x - x * o.z, x * o.y - y * o.x)
    end

    def dot(o)
      x * o.x + y * o.y + z * o.z
    end
    alias % dot

    def parallel?(o)
      cross(o).length < 1e-9
    end

    def length=(l)
      n = normalize
      @x, @y, @z = (n * l).to_a
    end

    def transform(t)
      t.apply_vector(self)
    end

    def ==(o)
      o.respond_to?(:to_a) && to_a.zip(o.to_a).all? { |a, b| (a - b).abs < 1e-9 }
    end

    def inspect
      "Vector3d(#{x.round(4)}, #{y.round(4)}, #{z.round(4)})"
    end
  end

  class Point3d
    attr_accessor :x, :y, :z

    def initialize(*a)
      a = a.first.to_a if a.size == 1
      @x, @y, @z = (a + [0, 0, 0]).first(3).map(&:to_f)
    end

    def to_a
      [x, y, z]
    end

    def +(v)
      Point3d.new(x + v.x, y + v.y, z + v.z)
    end

    def -(o)
      return Vector3d.new(x - o.x, y - o.y, z - o.z) if o.is_a?(Point3d)

      Point3d.new(x - o.x, y - o.y, z - o.z)
    end

    def offset(v, dist = nil)
      v = Vector3d.new(v.to_a)
      v = v.normalize * dist if dist
      self + v
    end

    def distance(o)
      (self - Point3d.new(o.to_a)).length
    end

    def vector_to(o)
      Point3d.new(o.to_a) - self
    end

    def transform(t)
      t.apply_point(self)
    end

    def ==(o)
      o.respond_to?(:to_a) && to_a.zip(o.to_a).all? { |a, b| (a - b).abs < 1e-9 }
    end

    def inspect
      "Point3d(#{x.round(4)}, #{y.round(4)}, #{z.round(4)})"
    end
  end

  class Transformation
    attr_reader :m # 4x4 row-major

    def initialize(arg = nil)
      @m = [[1.0, 0, 0, 0], [0, 1.0, 0, 0], [0, 0, 1.0, 0], [0, 0, 0, 1.0]]
      if arg.is_a?(Point3d) || (arg.is_a?(Array) && arg.size == 3)
        p = Point3d.new(arg.to_a)
        @m[0][3] = p.x
        @m[1][3] = p.y
        @m[2][3] = p.z
      elsif arg.is_a?(Array) && arg.size == 16
        # SketchUp stores column-major
        4.times { |c| 4.times { |r| @m[r][c] = arg[c * 4 + r].to_f } }
      end
    end

    def self.from_matrix(m)
      t = new
      t.instance_variable_set(:@m, m)
      t
    end

    def self.translation(v)
      new(Point3d.new(v.to_a))
    end

    def self.rotation(point, axis, angle)
      a = Vector3d.new(axis.to_a).normalize
      c = Math.cos(angle)
      s = Math.sin(angle)
      t = 1 - c
      x, y, z = a.to_a
      r = [
        [t * x * x + c, t * x * y - s * z, t * x * z + s * y],
        [t * x * y + s * z, t * y * y + c, t * y * z - s * x],
        [t * x * z - s * y, t * y * z + s * x, t * z * z + c]
      ]
      p = Point3d.new(point.to_a)
      m = Array.new(4) { [0.0, 0.0, 0.0, 0.0] }
      3.times { |i| 3.times { |j| m[i][j] = r[i][j] } }
      # translation so that point stays fixed: T(p) * R * T(-p)
      3.times do |i|
        m[i][3] = p.to_a[i] - (r[i][0] * p.x + r[i][1] * p.y + r[i][2] * p.z)
      end
      m[3][3] = 1.0
      from_matrix(m)
    end

    def self.scaling(*a)
      if a.size == 1
        s = a[0].to_f
        sx = sy = sz = s
        o = Point3d.new(0, 0, 0)
      elsif a.size == 2
        o = Point3d.new(a[0].to_a)
        sx = sy = sz = a[1].to_f
      elsif a.size == 3
        o = Point3d.new(0, 0, 0)
        sx, sy, sz = a.map(&:to_f)
      else
        o = Point3d.new(a[0].to_a)
        sx, sy, sz = a[1..3].map(&:to_f)
      end
      m = [[sx, 0, 0, o.x * (1 - sx)], [0, sy, 0, o.y * (1 - sy)], [0, 0, sz, o.z * (1 - sz)], [0, 0, 0, 1.0]]
      from_matrix(m)
    end

    def self.axes(origin, xaxis, yaxis, zaxis)
      o = Point3d.new(origin.to_a)
      xs = Vector3d.new(xaxis.to_a)
      ys = Vector3d.new(yaxis.to_a)
      zs = Vector3d.new(zaxis.to_a)
      m = [
        [xs.x, ys.x, zs.x, o.x],
        [xs.y, ys.y, zs.y, o.y],
        [xs.z, ys.z, zs.z, o.z],
        [0, 0, 0, 1.0]
      ]
      from_matrix(m)
    end

    def *(o)
      case o
      when Transformation
        r = Array.new(4) { Array.new(4, 0.0) }
        4.times { |i| 4.times { |j| r[i][j] = (0..3).sum { |k| m[i][k] * o.m[k][j] } } }
        Transformation.from_matrix(r)
      when Point3d then apply_point(o)
      when Vector3d then apply_vector(o)
      else raise ArgumentError, "cannot multiply Transformation by #{o.class}"
      end
    end

    def apply_point(p)
      Point3d.new(
        m[0][0] * p.x + m[0][1] * p.y + m[0][2] * p.z + m[0][3],
        m[1][0] * p.x + m[1][1] * p.y + m[1][2] * p.z + m[1][3],
        m[2][0] * p.x + m[2][1] * p.y + m[2][2] * p.z + m[2][3]
      )
    end

    def apply_vector(v)
      Vector3d.new(
        m[0][0] * v.x + m[0][1] * v.y + m[0][2] * v.z,
        m[1][0] * v.x + m[1][1] * v.y + m[1][2] * v.z,
        m[2][0] * v.x + m[2][1] * v.y + m[2][2] * v.z
      )
    end

    def origin
      Point3d.new(m[0][3], m[1][3], m[2][3])
    end

    def xaxis
      Vector3d.new(m[0][0], m[1][0], m[2][0])
    end

    def yaxis
      Vector3d.new(m[0][1], m[1][1], m[2][1])
    end

    def zaxis
      Vector3d.new(m[0][2], m[1][2], m[2][2])
    end

    def inverse
      # general 3x3 inverse + translation
      a = m
      det = a[0][0] * (a[1][1] * a[2][2] - a[1][2] * a[2][1]) -
            a[0][1] * (a[1][0] * a[2][2] - a[1][2] * a[2][0]) +
            a[0][2] * (a[1][0] * a[2][1] - a[1][1] * a[2][0])
      raise 'singular transformation' if det.abs < 1e-12

      inv = Array.new(4) { Array.new(4, 0.0) }
      inv[0][0] = (a[1][1] * a[2][2] - a[1][2] * a[2][1]) / det
      inv[0][1] = (a[0][2] * a[2][1] - a[0][1] * a[2][2]) / det
      inv[0][2] = (a[0][1] * a[1][2] - a[0][2] * a[1][1]) / det
      inv[1][0] = (a[1][2] * a[2][0] - a[1][0] * a[2][2]) / det
      inv[1][1] = (a[0][0] * a[2][2] - a[0][2] * a[2][0]) / det
      inv[1][2] = (a[0][2] * a[1][0] - a[0][0] * a[1][2]) / det
      inv[2][0] = (a[1][0] * a[2][1] - a[1][1] * a[2][0]) / det
      inv[2][1] = (a[0][1] * a[2][0] - a[0][0] * a[2][1]) / det
      inv[2][2] = (a[0][0] * a[1][1] - a[0][1] * a[1][0]) / det
      3.times do |i|
        inv[i][3] = -(inv[i][0] * a[0][3] + inv[i][1] * a[1][3] + inv[i][2] * a[2][3])
      end
      inv[3][3] = 1.0
      Transformation.from_matrix(inv)
    end

    def to_a
      (0..3).flat_map { |c| (0..3).map { |r| m[r][c] } }
    end

    def identity?
      to_a == Transformation.new.to_a
    end
  end

  class BoundingBox
    def initialize
      @min = nil
      @max = nil
    end

    def add(*pts)
      pts.flatten.each do |p|
        if p.is_a?(BoundingBox)
          next unless p.valid?

          add(p.min, p.max)
          next
        end
        p = Point3d.new(p.to_a)
        if @min.nil?
          @min = Point3d.new(p.to_a)
          @max = Point3d.new(p.to_a)
        else
          @min = Point3d.new([@min.x, p.x].min, [@min.y, p.y].min, [@min.z, p.z].min)
          @max = Point3d.new([@max.x, p.x].max, [@max.y, p.y].max, [@max.z, p.z].max)
        end
      end
      self
    end

    def valid?
      !@min.nil?
    end

    def empty?
      !valid?
    end

    def min
      @min || Point3d.new(0, 0, 0)
    end

    def max
      @max || Point3d.new(0, 0, 0)
    end

    def width
      max.x - min.x
    end

    def height
      max.y - min.y
    end

    def depth
      max.z - min.z
    end

    def center
      Point3d.new((min.x + max.x) / 2, (min.y + max.y) / 2, (min.z + max.z) / 2)
    end

    def diagonal
      min.distance(max)
    end

    def corner(i)
      [min.x, max.x][i & 1].then do |x|
        Point3d.new(x, [min.y, max.y][(i >> 1) & 1], [min.z, max.z][(i >> 2) & 1])
      end
    end
  end

  def self.intersect_line_plane(*_a)
    nil
  end

  def self.point_in_polygon_2D(pt, poly, _border)
    x = pt.x
    y = pt.y
    inside = false
    j = poly.size - 1
    poly.each_with_index do |pi, i|
      pj = poly[j]
      if ((pi.y > y) != (pj.y > y)) && (x < (pj.x - pi.x) * (y - pi.y) / (pj.y - pi.y) + pi.x)
        inside = !inside
      end
      j = i
    end
    inside
  end
end

module Sketchup
  @next_pid = 1000

  # Observers are accepted and never called.
  class ModelObserver; end

  class << self
    attr_accessor :mock_model

    def extensions
      @extensions ||= []
    end

    def next_pid
      @next_pid += 1
    end

    def active_model
      @mock_model ||= Model.new
    end

    def reset_mock!
      @mock_model = Model.new
    end

    def version
      '22.0.354'
    end

    # writes a 1x1 PNG, like the thumbnail SketchUp keeps inside a .skp
    def save_thumbnail(skp, png)
      return false unless File.file?(skp)

      File.binwrite(png, ['89504e470d0a1a0a0000000d4948445200000001000000010806000000' \
                          '1f15c4890000000d49444154789c6360000002000154a24f5d0000000049454e44ae426082'].pack('H*'))
      true
    end

    def version_number
      2_200_000_354
    end

    def register_extension(ext, _load)
      ext.instance_variable_set(:@registered, true)
      true
    end

    def read_default(_section, _key, default = nil)
      default
    end

    def write_default(_section, _key, _value)
      true
    end

    def undo
      active_model.undo_count += 1
      true
    end

    def find_support_file(name, _dir = '')
      name
    end

    def platform
      :platform_win
    end
  end

  class Color
    attr_accessor :red, :green, :blue, :alpha

    def initialize(*a)
      if a.first.is_a?(String)
        h = a.first.delete('#')
        @red, @green, @blue = h.scan(/../).map { |c| c.to_i(16) }
      elsif a.first.is_a?(Array)
        @red, @green, @blue = a.first
      else
        @red, @green, @blue = a
      end
      @red ||= 0
      @green ||= 0
      @blue ||= 0
      @alpha = 255
    end

    def to_a
      [red, green, blue, alpha]
    end
  end

  class Entity
    attr_reader :persistent_id, :entityID
    attr_accessor :parent_entities

    def initialize
      @persistent_id = Sketchup.next_pid
      @entityID = @persistent_id
      @attrs = {}
      @deleted = false
    end

    def valid?
      !@deleted
    end

    def deleted?
      @deleted
    end

    def erase!
      @deleted = true
      parent_entities&.remove(self)
      true
    end

    def set_attribute(dict, key, value)
      (@attrs[dict] ||= {})[key] = value
    end

    def get_attribute(dict, key, default = nil)
      @attrs.fetch(dict, {}).fetch(key, default)
    end

    def attribute_dictionary(name, create = false)
      @attrs[name] ||= {} if create
      @attrs[name]
    end

    def typename
      self.class.name.split('::').last
    end

    def model
      Sketchup.active_model
    end
  end

  class Drawingelement < Entity
    attr_accessor :material, :hidden, :visible, :casts_shadows, :receives_shadows

    def visible?
      @visible != false
    end

    def initialize
      super
      @visible = true
      @hidden = false
    end

    def layer
      @layer || Sketchup.active_model.layers['Layer0']
    end

    def layer=(l)
      l = Sketchup.active_model.layers[l] if l.is_a?(String)
      raise TypeError, 'layer must be a Sketchup::Layer' unless l.is_a?(Sketchup::Layer)

      @layer = l
    end

    def material=(m)
      m = Sketchup.active_model.materials[m] if m.is_a?(String)
      raise TypeError, "material must be Sketchup::Material (got #{m.class})" unless m.nil? || m.is_a?(Sketchup::Material)

      @material = m
    end
  end

  class Vertex < Entity
    attr_reader :position

    def initialize(p)
      super()
      @position = Geom::Point3d.new(p.to_a)
    end
  end

  class Edge < Drawingelement
    attr_reader :start, :end
    attr_accessor :soft, :smooth

    def initialize(a, b)
      super()
      @start = Vertex.new(a)
      @end = Vertex.new(b)
      @soft = false
      @smooth = false
    end

    def vertices
      [@start, @end]
    end

    def length
      @start.position.distance(@end.position)
    end

    def line
      [@start.position, @end.position - @start.position]
    end

    def faces
      []
    end
  end

  class Curve
    attr_reader :edges

    def initialize(edges)
      @edges = edges
    end
  end

  class ArcCurve < Curve
    attr_reader :center, :radius

    def initialize(edges, center, radius)
      super(edges)
      @center = center
      @radius = radius
    end
  end

  class Face < Drawingelement
    attr_reader :points, :swept
    attr_accessor :back_material

    def initialize(points)
      super()
      raise ArgumentError, 'a face needs at least 3 points' if points.size < 3

      @points = points.map { |p| Geom::Point3d.new(p.to_a) }
      @swept = nil
      @pushed = 0.0
      check_planar!
    end

    def check_planar!
      n = newell
      raise ArgumentError, 'points are collinear / degenerate face' if n.length < 1e-9

      nn = n.normalize
      d = nn.dot(Geom::Vector3d.new(@points[0].to_a))
      @points.each do |p|
        if (nn.dot(Geom::Vector3d.new(p.to_a)) - d).abs > 1e-3
          raise ArgumentError, 'points are not planar'
        end
      end
    end

    def newell
      nx = ny = nz = 0.0
      @points.each_with_index do |p, i|
        q = @points[(i + 1) % @points.size]
        nx += (p.y - q.y) * (p.z + q.z)
        ny += (p.z - q.z) * (p.x + q.x)
        nz += (p.x - q.x) * (p.y + q.y)
      end
      Geom::Vector3d.new(nx, ny, nz)
    end

    def normal
      n = newell.normalize
      # SketchUp orients faces on the ground plane downward
      n
    end

    def area
      newell.length / 2.0
    end

    def reverse!
      @points.reverse!
      self
    end

    def vertices
      @points.map { |p| Vertex.new(p) }
    end

    def outer_loop
      self
    end

    def edges
      @points.each_with_index.map { |p, i| Edge.new(p, @points[(i + 1) % @points.size]) }
    end

    def plane
      n = normal
      [n.x, n.y, n.z, -n.dot(Geom::Vector3d.new(@points[0].to_a))]
    end

    def bounds
      Geom::BoundingBox.new.add(@points + extruded_points)
    end

    def extruded_points
      return [] if @pushed.zero?

      off = normal * @pushed
      @points.map { |p| p + off }
    end

    def pushed_volume
      (area * @pushed).abs
    end

    def pushpull(dist, _copy = false)
      dist = dist.to_f
      raise ArgumentError, 'pushpull distance is zero' if dist.abs < 1e-12

      @pushed += dist
      parent_entities&.register_solid(self)
      nil
    end

    def followme(path)
      path = [path] unless path.is_a?(Array)
      raise ArgumentError, 'followme needs a path of edges' if path.empty? || !path.all? { |e| e.is_a?(Edge) }

      @swept = path
      parent_entities&.register_sweep(self, path)
      true
    end

    def position_material(*_a)
      true
    end

    def classify_point(_p)
      1
    end
  end

  class Text < Drawingelement
    attr_accessor :text, :point, :vector

    def initialize(text, point, vector)
      super()
      @text = text
      @point = point
      @vector = vector
    end
  end

  class ConstructionPoint < Drawingelement
    attr_reader :position

    def initialize(p)
      super()
      @position = p
    end
  end

  class Entities
    include Enumerable
    attr_reader :parent, :solids, :sweeps

    def initialize(parent = nil)
      @parent = parent
      @items = []
      @solids = []
      @sweeps = []
    end

    def each(&blk)
      @items.dup.each(&blk)
    end

    def length
      @items.size
    end
    alias size length

    def count(*a, &b)
      a.empty? && !b ? @items.size : @items.count(*a, &b)
    end

    def [](i)
      @items[i]
    end

    def to_a
      @items.dup
    end

    def model
      Sketchup.active_model
    end

    def remove(e)
      @items.delete(e)
    end

    def adopt(e)
      e.parent_entities = self
      @items << e
      e
    end

    def register_solid(face)
      @solids << face unless @solids.include?(face)
    end

    def register_sweep(face, path)
      @sweeps << [face, path]
    end

    def add_faces_from_mesh(mesh, _flags = 0, front = nil, _back = nil)
      # A soft mesh of thousands of triangles would take minutes here: it stands in as its box diagonal.
      if mesh.polygons.size > 400
        pts = mesh.polygons.flatten.uniq.map { |i| mesh.point_at(i).to_a }
        lo, hi = %i[min max].map { |m| Geom::Point3d.new(*(0..2).map { |k| pts.map { |q| q[k] }.public_send(m) }) }
        add_line(lo, hi)
        return mesh.polygons.size
      end
      mesh.polygons.each do |poly|
        f = add_face(poly.map { |i| mesh.point_at(i) })
        f.material = front if front && f.respond_to?(:material=)
      end
      mesh.polygons.size
    end

    def add_face(*pts)
      pts = pts.flatten
      if pts.first.is_a?(Edge)
        pts = pts.map { |e| e.start.position }
      end
      pts = pts.map { |p| Geom::Point3d.new(p.to_a) }
      # drop consecutive duplicates like SketchUp
      clean = pts.each_with_index.reject { |p, i| p == pts[i - 1] }.map(&:first)
      adopt(Face.new(clean))
    end

    def add_line(a, b)
      raise ArgumentError, 'zero-length edge' if Geom::Point3d.new(a.to_a) == Geom::Point3d.new(b.to_a)

      adopt(Edge.new(a, b))
    end

    def add_edges(*pts)
      pts = pts.flatten.map { |p| Geom::Point3d.new(p.to_a) }
      pts.each_cons(2).map { |a, b| add_line(a, b) }
    end

    def add_curve(*pts)
      add_edges(*pts)
    end

    def add_circle(center, normal, radius, numsegs = 24)
      raise ArgumentError, 'radius must be > 0' unless radius.to_f.positive?

      c = Geom::Point3d.new(center.to_a)
      n = Geom::Vector3d.new(normal.to_a).normalize
      u = n.parallel?(Geom::Vector3d.new(0, 0, 1)) ? Geom::Vector3d.new(1, 0, 0) : n.cross(Geom::Vector3d.new(0, 0, 1)).normalize
      v = n.cross(u)
      pts = (0...numsegs).map do |i|
        a = 2 * Math::PI * i / numsegs
        c + (u * (Math.cos(a) * radius)) + (v * (Math.sin(a) * radius))
      end
      (pts + [pts.first]).each_cons(2).map { |a, b| add_line(a, b) }
    end

    def add_arc(center, xaxis, normal, radius, start_a, end_a, numsegs = 12)
      c = Geom::Point3d.new(center.to_a)
      u = Geom::Vector3d.new(xaxis.to_a).normalize
      n = Geom::Vector3d.new(normal.to_a).normalize
      v = n.cross(u)
      pts = (0..numsegs).map do |i|
        a = start_a + (end_a - start_a) * i / numsegs
        c + (u * (Math.cos(a) * radius)) + (v * (Math.sin(a) * radius))
      end
      pts.each_cons(2).map { |a, b| add_line(a, b) }
    end

    def add_ngon(center, normal, radius, numsides = 24)
      add_circle(center, normal, radius, numsides)
    end

    def add_group(*ents)
      g = Group.new
      adopt(g)
      g
    end

    def add_instance(definition, transformation)
      t = transformation.is_a?(Geom::Transformation) ? transformation : Geom::Transformation.new(transformation)
      i = ComponentInstance.new(definition, t)
      definition.instances << i
      adopt(i)
    end

    def add_text(text, point, vector = nil)
      adopt(Text.new(text, point, vector))
    end

    def add_cpoint(p)
      adopt(ConstructionPoint.new(p))
    end

    def add_dimension_linear(*_a)
      adopt(Drawingelement.new)
    end

    # Real API: moves/scales the given entities (here: groups and components).
    def transform_entities(tr, *list)
      list.flatten.each { |e| e.transform!(tr) if e.respond_to?(:transform!) }
      true
    end

    # Real API: erases everything in this collection.
    def clear!
      to_a.each(&:erase!)
      true
    end

    def erase_entities(*ents)
      ents.flatten.each(&:erase!)
      nil
    end

    def grep(klass, &blk)
      r = @items.select { |e| klass === e }
      blk ? r.each(&blk) : r
    end

    # Real SketchUp 2022 has no Entities#bounds: kept under another name so
    # extension code that calls entities.bounds fails here as it does in SketchUp.
    def mock_bounds
      bb = Geom::BoundingBox.new
      @items.each do |e|
        bb.add(e.bounds) if e.respond_to?(:bounds)
        bb.add(e.start.position, e.end.position) if e.is_a?(Edge)
      end
      @sweeps.each do |face, path|
        path.each { |ed| bb.add(ed.start.position, ed.end.position) }
        # approximate the swept profile around the path
        r = face.points.map { |p| p.distance(path.first.start.position) }.max || 0
        path.each do |ed|
          [ed.start.position, ed.end.position].each do |p|
            bb.add(p + Geom::Vector3d.new(r, r, r), p - Geom::Vector3d.new(r, r, r))
          end
        end
      end
      bb
    end

    def active_section_plane
      @active_section_plane
    end

    def active_section_plane=(sp)
      @active_section_plane = sp
    end

    def add_section_plane(plane)
      sp = SectionPlane.new(plane)
      (@section_planes ||= []) << sp
      sp
    end

    def section_planes
      @section_planes || []
    end

    # volume of closed solids created by push/pull (approximation used by tests)
    def mock_volume
      @solids.sum(&:pushed_volume)
    end
  end

  class ComponentDefinition < Entity
    attr_accessor :name, :description
    attr_reader :entities, :instances, :behavior

    def initialize(name)
      super()
      @name = name
      @entities = Entities.new(self)
      @instances = []
      @behavior = Behavior.new
      @description = ''
    end

    def bounds
      @entities.mock_bounds
    end

    def group?
      false
    end

    def image?
      false
    end

    def count_instances
      @instances.size
    end
  end

  class Behavior
    attr_accessor :is2d, :snapto, :cuts_opening, :always_face_camera, :shadows_face_sun

    def initialize
      @is2d = false
      @cuts_opening = false
    end
  end

  class DefinitionList
    include Enumerable

    def initialize
      @defs = []
    end

    def add(name)
      n = name
      i = 1
      while @defs.any? { |d| d.name == n }
        n = "#{name}##{i}"
        i += 1
      end
      d = ComponentDefinition.new(n)
      @defs << d
      d
    end

    def [](k)
      k.is_a?(Integer) ? @defs[k] : @defs.find { |d| d.name == k }
    end

    def each(&b)
      @defs.each(&b)
    end

    def size
      @defs.size
    end
    alias length size
    alias count size

    def purge_unused
      @defs.reject! { |d| d.instances.empty? }
    end

    # test helper: every path given to load, in order
    def loaded
      @loaded ||= []
    end

    # A library file becomes a definition holding a 2000 x 900 x 800 mm box (a sofa-sized stand-in), or the size
    # MOCK_SKP_SIZES gives for its file name.
    def load(path, allow_newer: false)
      raise ArgumentError, "no such file #{path}" unless File.file?(path)

      loaded << [path, allow_newer]
      w, d, h = (MOCK_SKP_SIZES[File.basename(path)] || [2000, 900, 800]).map { |v| v / 25.4 }
      defn = add(File.basename(path, '.*'))
      [0, h].each do |z|
        defn.entities.add_face(Geom::Point3d.new(0, 0, z), Geom::Point3d.new(w, 0, z), Geom::Point3d.new(w, d, z),
                               Geom::Point3d.new(0, d, z))
      end
      defn
    end
  end
  MOCK_SKP_SIZES = {}

  class Group < Drawingelement
    attr_accessor :name, :description
    attr_reader :entities, :transformation, :definition

    def initialize
      super()
      @name = ''
      @definition = ComponentDefinition.new('Group')
      @entities = @definition.entities
      @transformation = Geom::Transformation.new
    end

    def transform!(t)
      t = Geom::Transformation.new(t) unless t.is_a?(Geom::Transformation)
      @transformation = t * @transformation
      self
    end

    def transformation=(t)
      @transformation = t
    end

    def move!(t)
      @transformation = t.is_a?(Geom::Transformation) ? t : Geom::Transformation.new(t)
    end

    def bounds
      local = @entities.mock_bounds
      bb = Geom::BoundingBox.new
      return bb unless local.valid?

      8.times { |i| bb.add(local.corner(i).transform(@transformation)) }
      bb
    end

    def local_bounds
      @entities.mock_bounds
    end

    def make_unique
      self
    end

    def explode
      parent_entities&.remove(self)
      []
    end

    def manifold?
      !@entities.solids.empty?
    end

    def volume
      v = @entities.mock_volume
      @entities.grep(Group).each { |g| v += g.volume }
      v.zero? ? -1.0 : v
    end

    def copy
      g = Group.new
      parent_entities.adopt(g)
      g
    end

    # Real API: the group becomes a ComponentInstance in the same place, its
    # entities move into a new definition in model.definitions.
    def to_component
      d = Sketchup.active_model.definitions.add(@name.to_s.empty? ? 'Component' : @name)
      d.instance_variable_set(:@entities, @entities)
      inst = parent_entities.add_instance(d, @transformation)
      inst.name = @name
      inst.layer = layer
      inst.material = @material if @material
      erase!
      inst
    end

    def glued_to
      nil
    end

    def locked?
      false
    end
  end

  class ComponentInstance < Drawingelement
    attr_accessor :name, :transformation
    attr_reader :definition

    # Real API: swaps the definition used by this instance.
    def definition=(d)
      @definition.instances.delete(self)
      @definition = d
      d.instances << self
    end

    def initialize(definition, t)
      super()
      @definition = definition
      @transformation = t
      @name = ''
    end

    def transform!(t)
      t = Geom::Transformation.new(t) unless t.is_a?(Geom::Transformation)
      @transformation = t * @transformation
      self
    end

    def move!(t)
      @transformation = t
    end

    def bounds
      local = @definition.bounds
      bb = Geom::BoundingBox.new
      return bb unless local.valid?

      8.times { |i| bb.add(local.corner(i).transform(@transformation)) }
      bb
    end

    def entities
      @definition.entities
    end

    def make_unique
      self
    end

    def manifold?
      !@definition.entities.solids.empty?
    end

    def volume
      v = @definition.entities.mock_volume
      v.zero? ? -1.0 : v
    end

    def glue_to(_f)
      true
    end

    def explode
      parent_entities&.remove(self)
      []
    end

    def locked?
      false
    end
  end

  class Texture
    attr_accessor :size, :filename
    attr_writer :image_width, :image_height

    def image_width
      @image_width || 512
    end

    def image_height
      @image_height || 512
    end

    def initialize(file)
      @filename = file
      @size = [100.0, 100.0]
    end

    def width
      @size[0]
    end

    def height
      @size[1]
    end
  end

  class Material < Entity
    attr_accessor :name, :color, :alpha, :use_alpha, :colorize_type
    attr_reader :texture

    def initialize(name)
      super()
      @name = name
      @color = Color.new(200, 200, 200)
      @alpha = 1.0
      @texture = nil
    end

    def display_name
      @name
    end

    def texture=(t)
      @texture = t.nil? ? nil : Texture.new(t.is_a?(Array) ? t.first : t)
      @texture.size = [t[1].to_f, t[2].to_f] if t.is_a?(Array) && t.size >= 3
    end

    def materialType
      @texture ? 1 : 0
    end

    def use_alpha?
      alpha < 1.0
    end
  end

  class Materials
    include Enumerable

    def initialize
      @mats = []
    end

    def add(name)
      n = name
      i = 1
      while @mats.any? { |m| m.name == n }
        n = "#{name}#{i}"
        i += 1
      end
      m = Material.new(n)
      @mats << m
      m
    end

    def [](k)
      k.is_a?(Integer) ? @mats[k] : @mats.find { |m| m.name == k }
    end

    def each(&b)
      @mats.each(&b)
    end

    def size
      @mats.size
    end
    alias length size
    alias count size

    def current
      @mats.first
    end

    def purge_unused
      true
    end

    def remove(m)
      @mats.delete(m)
    end
  end

  class Layer < Entity
    attr_accessor :name, :visible, :color

    def initialize(name)
      super()
      @name = name
      @visible = true
    end

    def visible?
      @visible
    end

    def display_name
      @name
    end
  end

  class Layers
    include Enumerable

    def initialize
      @layers = [Layer.new('Layer0')]
    end

    def add(name)
      self[name] || (@layers << Layer.new(name)).last
    end

    def [](k)
      k.is_a?(Integer) ? @layers[k] : @layers.find { |l| l.name == k }
    end

    def each(&b)
      @layers.each(&b)
    end

    def size
      @layers.size
    end
    alias length size
    alias count size

    def remove(l, _ents = false)
      @layers.delete(l.is_a?(String) ? self[l] : l)
    end
  end

  class Camera
    attr_accessor :eye, :target, :up, :perspective, :fov

    def initialize(eye = Geom::Point3d.new(-1000, -1000, 1000), target = Geom::Point3d.new(0, 0, 0), up = Geom::Vector3d.new(0, 0, 1))
      @eye = eye
      @target = target
      @up = up
      @perspective = true
      @fov = 35.0
    end

    def set(eye, target, up)
      @eye = eye
      @target = target
      @up = up
      self
    end

    def perspective?
      @perspective
    end

    def direction
      (target - eye).normalize
    end
  end

  class View
    attr_accessor :camera
    attr_reader :written

    def initialize
      @camera = Camera.new
      @written = []
    end

    def zoom_extents
      self
    end

    def zoom(_x)
      self
    end

    def refresh
      self
    end

    def invalidate
      self
    end

    def vpwidth
      1600
    end

    def vpheight
      900
    end

    def write_image(opts, *_rest)
      path = opts.is_a?(Hash) ? opts[:filename] : opts
      # a 1x1 transparent PNG so callers can read the file back
      png = ['89504e470d0a1a0a0000000d4948445200000001000000010806000000' \
             '1f15c4890000000d49444154789c6360000002000154a24f5d0000000049454e44ae426082'].pack('H*')
      File.binwrite(path, png)
      @written << path
      true
    end
  end

  class SectionPlane < Entity
    attr_accessor :name, :layer
    attr_reader :plane

    def initialize(plane)
      super()
      @plane = plane
    end
  end

  class Page < Entity
    attr_accessor :name, :description, :camera, :use_camera, :use_shadow_info, :transition_time, :delay_time

    def initialize(name)
      super()
      @name = name
      @camera = Sketchup.active_model.active_view.camera.dup
      @section = Sketchup.active_model.entities.active_section_plane
    end

    attr_reader :section
    attr_accessor :use_section_planes

    def update(_flags = 127)
      true
    end
  end

  class Pages
    include Enumerable
    attr_accessor :selected_page

    def initialize
      @pages = []
    end

    def add(name = nil, _flags = 127, _index = -1)
      p = Page.new(name || "Scene #{@pages.size + 1}")
      @pages << p
      p
    end

    def [](k)
      k.is_a?(Integer) ? @pages[k] : @pages.find { |p| p.name == k }
    end

    def each(&b)
      @pages.each(&b)
    end

    def size
      @pages.size
    end
    alias length size
    alias count size

    def erase(p)
      @pages.delete(p)
    end
  end

  class ShadowInfo
    def initialize
      @h = { 'DisplayShadows' => false, 'Latitude' => 36.86, 'Longitude' => 42.99, 'TZOffset' => 3.0 }
    end

    def [](k)
      @h[k]
    end

    def []=(k, v)
      @h[k] = v
    end

    def keys
      @h.keys
    end
  end

  class RenderingOptions
    def initialize
      @h = {}
    end

    def [](k)
      @h[k]
    end

    def []=(k, v)
      @h[k] = v
    end
  end

  class OptionsProvider
    def initialize
      @h = { 'LengthUnit' => 4, 'LengthFormat' => 0, 'LengthPrecision' => 0 }
    end

    def [](k)
      @h[k]
    end

    def []=(k, v)
      @h[k] = v
    end
  end

  class OptionsManager
    def [](k)
      (@providers ||= {})[k] ||= OptionsProvider.new
    end
  end

  class Selection
    include Enumerable

    def initialize
      @items = []
    end

    def add(*e)
      @items |= e.flatten
    end

    def clear
      @items.clear
    end

    def each(&b)
      @items.each(&b)
    end

    def size
      @items.size
    end
    alias length size
    alias count size

    def empty?
      @items.empty?
    end

    def to_a
      @items.dup
    end
  end

  class Model
    attr_reader :entities, :materials, :layers, :pages, :definitions, :active_view,
                :shadow_info, :rendering_options, :options, :selection, :operations
    attr_accessor :undo_count, :path, :title

    # Real API: Model#set_attribute / #get_attribute (attribute dictionaries).
    def set_attribute(dict, key, value)
      ((@mz_attrs ||= {})[dict] ||= {})[key] = value
    end

    def get_attribute(dict, key, default = nil)
      (@mz_attrs || {}).fetch(dict, {}).fetch(key, default)
    end

    def initialize
      @entities = Entities.new(self)
      @materials = Materials.new
      @layers = Layers.new
      @pages = Pages.new
      @definitions = DefinitionList.new
      @active_view = View.new
      @shadow_info = ShadowInfo.new
      @rendering_options = RenderingOptions.new
      @options = OptionsManager.new
      @selection = Selection.new
      @operations = []
      @open_op = nil
      @undo_count = 0
      @path = ''
      @title = 'Untitled'
    end

    def active_entities
      @entities
    end

    def active_layer
      @layers['Layer0']
    end

    def start_operation(name, _disable_ui = false, _next_transparent = false, _transparent = false)
      raise 'operation already open (missing commit/abort)' if @open_op

      @open_op = name
      true
    end

    def commit_operation
      raise 'commit without start_operation' unless @open_op

      @operations << [@open_op, :committed]
      @open_op = nil
      true
    end

    def abort_operation
      @operations << [@open_op, :aborted] if @open_op
      @open_op = nil
      true
    end

    def bounds
      @entities.mock_bounds
    end

    # Planes a test puts round its pieces: [[axis 0..2, position in mm], ...]; a ray returns the nearest one ahead.
    attr_writer :ray_planes

    def raytest(ray, _wysiwyg = true)
      p, v = ray
      o = p.to_a
      d = v.to_a
      far = (@ray_planes || []).map { |axis, mm| d[axis].abs < 1e-9 ? nil : (mm / 25.4 - o[axis]) / d[axis] }
                               .compact.select { |t| t > 1e-6 }.min
      far && [Geom::Point3d.new(*(0..2).map { |i| o[i] + d[i] * far }), []]
    end

    def find_entity_by_persistent_id(*ids)
      ids = ids.flatten
      found = ids.map { |id| deep_find(@entities, id) }
      ids.size == 1 ? found.first : found
    end

    def find_entity_by_id(*ids)
      find_entity_by_persistent_id(*ids)
    end

    def deep_find(ents, id)
      ents.each do |e|
        return e if e.persistent_id == id
        next unless e.respond_to?(:entities) && !e.is_a?(Model)

        r = deep_find(e.entities, id)
        return r if r
      end
      nil
    end

    def save(path = nil)
      @path = path if path
      File.write(@path, 'mock skp') if @path && !@path.empty?
      true
    end

    def save_copy(path)
      File.write(path, 'mock skp')
      true
    end

    def export(path, _opts = {})
      File.write(path, 'mock export')
      true
    end

    def georeferenced?
      false
    end

    def tags
      @layers
    end

    def styles
      @styles ||= Styles.new
    end

    def number_faces
      0
    end
  end

  class Styles
    include Enumerable

    def each
      []
    end

    def size
      0
    end

    def selected_style
      nil
    end
  end
end

class SketchupExtension
  attr_accessor :name, :description, :version, :creator, :copyright

  def initialize(name, path)
    @name = name
    @path = path
  end
end

module UI
  @timers = {}
  @next = 0
  @menus = {}
  @messages = []

  class << self
    attr_reader :timers, :messages

    def start_timer(_secs, repeat = false, &blk)
      @next += 1
      @timers[@next] = [blk, repeat]
      @next
    end

    def stop_timer(id)
      @timers.delete(id)
      nil
    end

    # test helper: run every timer once
    def tick!
      @timers.dup.each do |id, (blk, repeat)|
        blk.call
        @timers.delete(id) unless repeat
      end
    end

    def menu(name = 'Extensions')
      @menus[name] ||= Menu.new
    end

    def messagebox(msg, *_a)
      @messages << msg
      1
    end

    def inputbox(_p, defaults, *_a)
      defaults
    end

    def add_context_menu_handler
      true
    end

    def openURL(url)
      @messages << url
      true
    end

    def openpanel(*_a)
      nil
    end

    def savepanel(*_a)
      nil
    end

    def select_directory(*_a)
      nil
    end
  end

  # Windows only remember that they were shown.
  class HtmlDialog
    attr_reader :shown

    def initialize(*_a); end

    def show
      @shown = true
    end

    def show_modal
      @shown = :modal
    end
  end

  class WebDialog < HtmlDialog; end

  class Menu
    attr_reader :items

    def initialize
      @items = []
    end

    def add_submenu(name)
      m = Menu.new
      @items << [name, m]
      m
    end

    def add_item(name, &blk)
      @items << [name, blk]
      @items.size
    end

    def add_separator
      @items << [:sep]
    end

    def set_validation_proc(*_a)
      true
    end
  end

  class Command
    attr_accessor :tooltip, :status_bar_text, :small_icon, :large_icon, :menu_text

    def initialize(name, &blk)
      @name = name
      @menu_text = name
      @blk = blk
    end

    def proc
      @blk
    end

    def set_validation_proc(*_a)
      true
    end
  end

  class Toolbar
    def initialize(_n)
      @cmds = []
    end

    def add_item(c)
      @cmds << c
    end

    def show
      true
    end

    def restore
      true
    end

    def get_last_state
      1
    end
  end
end

MF_GRAYED = 2
MF_ENABLED = 0
MF_CHECKED = 8
MF_UNCHECKED = 0
TB_VISIBLE = 1
MB_OK = 0
MB_OKCANCEL = 1
MB_YESNOCANCEL = 3
MB_YESNO = 4
MB_RETRYCANCEL = 5
IDOK = 1
IDCANCEL = 2
IDYES = 6
IDNO = 7

# Lengths: inches, as in SketchUp.
class Length < Numeric
  def initialize(inches)
    @inches = inches.to_f
    super()
  end

  def to_f
    @inches
  end

  def ==(other)
    other.respond_to?(:to_f) && other.to_f == @inches
  end
end

class Numeric
  def to_l
    Length.new(self)
  end
end
