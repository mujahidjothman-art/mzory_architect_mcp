# frozen_string_literal: true

require_relative 'test_helper'

# Walls built one by one must meet like one run: no block core showing at the corners (user report, 2026-12).
class TestWallJoin < Minitest::Test
  include MockHelpers

  SQUARE = [[0, 0], [6000, 0], [6000, 5000], [0, 5000]].freeze

  def setup
    fresh_model
  end

  def walls
    Sketchup.active_model.active_entities.grep(Sketchup::Group).select { |g| g.name.start_with?('Wall') }
  end

  def parts(group, name)
    group.entities.grep(Sketchup::Group).select { |g| g.name == name }
  end

  def box_of(groups)
    b = groups.map(&:bounds)
    [b.map { |q| mm_of(q.min.x) }.min, b.map { |q| mm_of(q.min.y) }.min, b.map { |q| mm_of(q.max.x) }.max, b.map { |q| mm_of(q.max.y) }.max]
      .map { |v| v.round(1) }
  end

  # plan area of every piece of one layer, all walls
  def layer_area(layer)
    walls.flat_map { |g| parts(g, layer) + parts(g, "#{layer} corner") }.sum do |q|
      b = q.bounds
      mm_of(b.width) * mm_of(b.height)
    end
  end

  def build_square(order, ops = {})
    order.each { |i| build('wall', 'name' => "W#{i}", 'start' => SQUARE[i], 'end' => SQUARE[(i + 1) % 4], 'openings' => ops[i] || []) }
  end

  def test_four_separate_walls_equal_one_mitred_run_in_any_order
    build('wall_run', 'points' => SQUARE)
    want = [box_of(walls), %w[Core Exterior\ plaster Interior\ plaster].map { |l| layer_area(l).round }]
    [[0, 1, 2, 3], [2, 0, 3, 1], [3, 2, 1, 0]].each do |order|
      fresh_model
      build_square(order)
      assert_equal 4, walls.size
      assert_equal want[0], box_of(walls), order.inspect
      assert_equal 4, walls.sum { |g| parts(g, 'Core corner').size }, order.inspect
      assert_equal 0, walls.sum { |g| parts(g, 'End finish').size }, 'no free end is left'
      assert_equal want[1], %w[Core Exterior\ plaster Interior\ plaster].map { |l| layer_area(l).round }, order.inspect
    end
  end

  def test_the_door_stays_where_it_was_when_a_neighbour_moves_the_start
    # the first wall starts 125 mm before the corner, as walls read from a DXF do
    build('wall', 'name' => 'A', 'start' => [125, 0], 'end' => [5000, 0],
                  'openings' => [{ 'type' => 'door', 'offset' => 1000, 'width' => 900, 'height' => 2100 }])
    door = lambda do
      d = MzoryArchitect::Dispatcher.handle('command' => 'qc_scan', 'params' => {})[:doors].first[:bounds_mm]
      [d[:min][0], d[:max][0]].map(&:round)
    end
    before = door.call
    id = walls.first.persistent_id
    build('wall', 'name' => 'B', 'start' => [0, 4000], 'end' => [0, 125])
    assert_equal before, door.call
    assert_equal id, walls.find { |g| g.name.include?(' A ') }.persistent_id, 'the old wall keeps its id'
    assert_equal 1, walls.sum { |g| parts(g, 'Core corner').size }
  end

  def test_the_new_walls_own_door_stays_put_when_its_start_moves_to_the_corner
    door = [{ 'type' => 'door', 'offset' => 1000, 'width' => 900, 'height' => 2100 }]
    where = lambda do
      d = MzoryArchitect::Dispatcher.handle('command' => 'qc_scan', 'params' => {})[:doors].first[:bounds_mm]
      [d[:min][1], d[:max][1]].map(&:round)
    end
    build('wall', 'name' => 'B', 'start' => [6000, 125], 'end' => [6000, 4000], 'openings' => door)
    alone = where.call
    fresh_model
    build('wall', 'name' => 'A', 'start' => [0, 0], 'end' => [6000, 0])
    build('wall', 'name' => 'B', 'start' => [6000, 125], 'end' => [6000, 4000], 'openings' => door)
    assert_equal alone, where.call
  end

  def test_free_ends_are_plastered
    build('wall', 'start' => [0, 0], 'end' => [4000, 0])
    g = walls.first
    caps = parts(g, 'End finish')
    assert_equal 2, caps.size
    core = parts(g, 'Core').first.bounds
    assert_in_delta 20, mm_of(core.min.x), 0.1
    assert_in_delta 3980, mm_of(core.max.x), 0.1
    assert_in_delta 0, mm_of(g.bounds.min.x), 0.1
    fresh_model
    build('wall', 'start' => [0, 0], 'end' => [4000, 0], 'join' => false)
    assert_empty parts(walls.first, 'End finish')
  end

  def test_a_t_junction_stops_at_the_finished_face
    build('wall', 'name' => 'Main', 'start' => [0, 0], 'end' => [8000, 0])
    build('partition', 'name' => 'Cross', 'system' => 'block_100', 'start' => [4000, 3000], 'end' => [4000, 60])
    cross = walls.find { |g| g.name.include?('Cross') }
    assert_in_delta 115, mm_of(cross.bounds.min.y), 0.2, 'core 100 + interior plaster 15'
    assert_equal 1, parts(cross, 'End finish').size, 'only the free end'
    assert_equal 2, parts(walls.find { |g| g.name.include?('Main') }, 'End finish').size
  end

  def test_a_wall_edited_by_hand_is_not_rebuilt
    build('wall', 'name' => 'A', 'start' => [0, 0], 'end' => [5000, 0])
    walls.first.entities.add_group.name = 'my detail'
    build('wall', 'name' => 'B', 'start' => [5000, 0], 'end' => [5000, 4000])
    a = walls.find { |g| g.name.include?(' A ') }
    assert_equal 1, parts(a, 'my detail').size
    b = walls.find { |g| g.name.include?(' B ') }
    assert_operator mm_of(b.bounds.min.y), :<=, -119.9, 'the new wall covers the corner instead'
  end

  def test_parallel_and_distant_walls_are_left_alone
    build('wall', 'name' => 'A', 'start' => [0, 0], 'end' => [5000, 0])
    build('wall', 'name' => 'B', 'start' => [0, 3000], 'end' => [5000, 3000])
    build('wall', 'name' => 'C', 'start' => [5000, 0], 'end' => [5000, 2000], 'base_z' => 3600)
    assert_equal 6, walls.sum { |g| parts(g, 'End finish').size }
  end
end
