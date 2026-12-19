# frozen_string_literal: true

require_relative 'test_helper'

# Computed furniture: exact size, closed skins that face outward, stable results.
class TestLifelike < Minitest::Test
  include MockHelpers

  S = MzoryArchitect::SoftForm
  L = MzoryArchitect::Lifelike
  SIZES = { 'sofa' => [2400, 980, 800], 'loveseat' => [1700, 900, 800], 'armchair' => [850, 850, 780], 'chaise' => [1500, 800, 780],
            'pouf' => [600, 600, 420], 'chair' => [500, 560, 820], 'bed' => [1960, 2200, 1150], 'coffee_table' => [1100, 700, 380],
            'side_table' => [480, 480, 550], 'dining_table' => [2200, 1050, 750], 'console' => [1400, 380, 800], 'desk' => [1500, 700, 750],
            'floor_lamp' => [420, 420, 1600], 'plant' => [900, 900, 1700], 'chandelier' => [900, 900, 700], 'pendant' => [450, 450, 900],
            'curtain' => [2600, 180, 2700], 'mirror' => [700, 40, 1700], 'wall_art' => [900, 35, 1200], 'rug' => [2600, 1800, 14] }.freeze

  # Thousands of mock faces would take minutes: each skin is recorded and stands in the model as its diagonal.
  def setup
    fresh_model
    @skins = list = []
    @original = S.method(:skin)
    S.define_singleton_method(:skin) do |ents, name, _mat, verts, polys, **_kw|
      list << [name, verts, polys]
      g = ents.add_group
      corner = ->(pick) { MzoryArchitect::Units.pt(*(0..2).map { |k| verts.map { |v| v[k] }.public_send(pick) }) }
      g.entities.add_line(corner.call(:min), corner.call(:max))
      g.name = name
      g
    end
  end

  def teardown
    S.define_singleton_method(:skin, @original)
  end

  # Every skin the block draws: [[name, vertices, polygons], ...]
  def skins
    @skins.clear
    yield
    @skins.dup
  end

  def test_the_real_skin_makes_one_face_per_triangle
    teardown
    g = S.skin(ents, 'x', '#808080', [[0, 0, 0], [10, 0, 0], [10, 10, 0], [0, 10, 5], [0, 10, 5]], [[0, 1, 2, 3], [3, 4, 3, 4]])
    assert_equal 2, g.entities.grep(Sketchup::Face).size
  end

  def ents
    Sketchup.active_model.entities
  end

  def edges_used_twice?(polys)
    seen = Hash.new(0)
    polys.each { |q| c = q.chunk_while { |a, b| a == b }.map(&:first); c.each_index { |i| seen[[c[i], c[(i + 1) % c.size]]] += 1 } }
    seen.all? { |(a, b), n| a == b || (n == 1 && seen[[b, a]] == 1) }
  end

  def volume(verts, polys)
    polys.sum do |q|
      (1...q.size - 1).sum do |i|
        a, b, c = verts[q[0]], verts[q[i]], verts[q[i + 1]]
        (a[0] * (b[1] * c[2] - b[2] * c[1]) - a[1] * (b[0] * c[2] - b[2] * c[0]) + a[2] * (b[0] * c[1] - b[1] * c[0])) / 6.0
      end
    end
  end

  def test_every_type_and_shape_has_the_ordered_size
    assert_equal L::TYPES.sort, SIZES.keys.sort
    SIZES.each do |type, size|
      %w[rect round].each do |shape|
        fresh_model
        build('lifelike_furniture', 'type' => type, 'size' => size, 'shape' => shape, 'origin' => [3000, 2000, 0])
        b = ents.to_a.first.bounds
        got = [b.width, b.height, b.depth].map { |v| mm_of(v) }
        (type == 'bed' ? 2 : 3).times { |i| assert_in_delta size[i], got[i], 1.0, "#{type} #{shape} #{i}" }
        assert_in_delta 3000, mm_of(b.center.x), 1, type
        assert_in_delta 0, mm_of(b.min.z), 1, type
      end
    end
  end

  def test_soft_shapes_are_closed_and_face_outward
    mat = '#808080'
    list = skins do
      S.cushion(ents, 'cushion', mat, 700, 650, 160, seed: 3, piping: mat)
      S.pillow(ents, 'pillow', mat, 450, 450, 160, S.pose([0, 0, 0], lean: -20, turn: 30), seed: 4, piping: mat, chop: 0.05)
      S.tube(ents, 'tube', mat, [[0, 0, 0], [0, 0, 300], [100, 0, 500]], [10, 20])
      S.turned(ents, 'turned', mat, [[40, 0], [60, 100], [30, 200]])
      S.fluted(ents, 'fluted', mat, 200, 180, 0, 400)
      S.slab(ents, 'slab', mat, S.rect(900, 500, 40), 300, 30)
      S.bent(ents, 'bent', mat, [0, 1000], -2.2, -0.9, 60) { [700, 900, 0, 400, 50, 10] }
      S.bent(ents, 'bent back', mat, [0, 1000], -0.9, -2.2, 60) { [700, 900, 0, 400, 50, 10] }
      S.cloth(ents, 'cloth', mat, 8, 8, 5) { |u, v| [u * 400, v * 400, 10 * Math.sin(u * 5)] }
    end
    assert_equal 12, list.size
    list.each do |name, verts, polys|
      assert edges_used_twice?(polys), "#{name} has a hole or a turned face"
      assert_operator volume(verts, polys), :>, 0, "#{name} is inside out"
    end
  end

  def test_whole_pieces_are_closed_too
    SIZES.each do |type, size|
      fresh_model
      open = skins { build('lifelike_furniture', 'type' => type, 'size' => size, 'shape' => type == 'sofa' ? 'round' : 'rect') }
             .reject { |n, _, _| %w[Frame Fringe Leaf].include?(n) }
             .reject { |_, v, q| edges_used_twice?(q) && volume(v, q).positive? }
      assert_empty open.map(&:first).uniq, type
    end
  end

  def test_a_standing_back_cushion_shows_its_crowned_side_to_the_room
    list = skins { build('lifelike_furniture', 'type' => 'sofa', 'size' => [2400, 980, 800]) }
    frame = list.find { |n, _, _| n == 'Back frame' }[1].map { |v| v[1] }.max
    back = list.find { |n, _, _| n == 'Back cushion' }[1].map { |v| v[1] }.max
    assert_operator back, :>, frame + 100
  end

  def test_same_order_same_component_other_seed_other_folds
    3.times { |i| build('lifelike_furniture', 'type' => 'chair', 'size' => [500, 560, 820], 'origin' => [i * 800, 0, 0]) }
    build('lifelike_furniture', 'type' => 'chair', 'size' => [500, 560, 820], 'seed' => 8)
    assert_equal 2, ents.grep(Sketchup::ComponentInstance).map(&:definition).uniq.size
    assert_equal S::Ripple.new(Random.new(5), 100, 10).at(3, 4), S::Ripple.new(Random.new(5), 100, 10).at(3, 4)
  end

  def test_cloth_names_take_any_colour
    m = MzoryArchitect::Materials.get(Sketchup.active_model, 'velvet #2f4f3f')
    assert_equal 'velvet #2F4F3F', m.name
    assert m.equal?(MzoryArchitect::Materials.get(Sketchup.active_model, 'Velvet:2F4F3F'))
    MzoryArchitect::Materials::CLOTHS.each_value { |c| assert File.exist?(File.join(MzoryArchitect::Materials::TEXTURE_DIR, c[:texture])), c[:texture] }
    assert_raises(ArgumentError) { build('lifelike_furniture', 'material' => 'silk #2F4F3F') }
    assert_empty ents.to_a
  end
end
