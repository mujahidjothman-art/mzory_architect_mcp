# frozen_string_literal: true

require_relative 'test_helper'

# Nothing hangs in the air (user report, 2026-12): lamps reach the ceiling, curtains the wall, the rest the floor.
class TestSupport < Minitest::Test
  include MockHelpers

  S = MzoryArchitect::Support

  def setup
    fresh_model
    @m = Sketchup.active_model
    @m.ray_planes = [[2, 20], [2, 3200], [1, 5000], [1, 0], [0, 0], [0, 6000]] # floor finish, ceiling, walls
  end

  def test_a_lamp_grows_until_it_touches_the_ceiling
    pos, h, remark = S.settle(@m, 'chandelier', [900, 900, 850], [2700, 2400, 2060], 0)
    assert_equal [2700, 2400, 2060], pos
    assert_in_delta 1140, h, 0.5
    assert_nil remark
    pos, h, remark = S.settle(@m, 'pendant', [400, 400, 900], [2700, 2400, 2900], 0)
    assert_in_delta 3200, pos[2] + h, 0.5, 'a low ceiling lifts the lamp instead of squashing it'
    assert_match(/raised/, remark)
  end

  def test_wall_pieces_move_back_to_the_wall
    pos, = S.settle(@m, 'curtain', [3000, 180, 2700], [2900, 4850, 20], 180)
    assert_in_delta 4910, pos[1], 0.5
    pos, = S.settle(@m, 'wall_art', [900, 35, 1150], [5900, 4000, 1150], 90)
    assert_in_delta 5982.5, pos[0], 0.5
    _, _, remark = S.settle(@m, 'mirror', [700, 40, 1700], [3000, 2500, 300], 0)
    assert_match(/No wall/, remark)
  end

  def test_the_rest_stands_on_the_floor_finish
    [0, 20, 60].each { |z| assert_in_delta 20, S.settle(@m, 'sofa', [2400, 950, 800], [2000, 2000, z], 30)[0][2], 0.01 }
    assert_equal 1500, S.settle(@m, 'plant', [300, 300, 500], [2000, 2000, 1500], 0)[0][2], 'on a shelf nothing is near: left alone'
  end

  def test_the_check_names_the_gap
    g = @m.entities.add_group
    box = ->(z0, z1) { g.entities.clear!; g.entities.add_line(MzoryArchitect::Units.pt(2000, 2000, z0), MzoryArchitect::Units.pt(2500, 2500, z1)) }
    box.call(20, 800)
    assert_equal({ side: 'floor', gap_mm: 0.0 }, S.nearest(@m, g))
    box.call(60, 800)
    assert_equal({ side: 'floor', gap_mm: 40.0 }, S.nearest(@m, g))
    box.call(2060, 2910)
    assert_equal({ side: 'ceiling', gap_mm: 290.0 }, S.nearest(@m, g))
    @m.ray_planes = []
    assert_nil S.nearest(@m, g)[:gap_mm]
  end

  def test_builders_use_it_and_can_be_told_not_to
    r = build('lifelike_furniture', 'type' => 'pendant', 'size' => [400, 400, 900], 'origin' => [3000, 2500, 2000])
    assert_in_delta 1200, r[:created].first[:bounds_mm][:size][2], 1
    r = build('lifelike_furniture', 'type' => 'pendant', 'size' => [400, 400, 900], 'origin' => [3000, 2500, 2000], 'attach' => false)
    assert_in_delta 900, r[:created].first[:bounds_mm][:size][2], 1
    build('dna_furniture', 'type' => 'chandelier', 'size' => [900, 900, 800], 'position' => [3000, 2500, 2100])
    piece = @m.entities.to_a.last
    assert_in_delta 3200, mm_of(piece.bounds.max.z), 1
    assert_in_delta 1100, piece.get_attribute('mzory', 'height_mm'), 1
    assert_empty MzoryArchitect::Dispatcher.handle('command' => 'qc_scan', 'params' => {})[:floating].select { |f| f[:id] == piece.persistent_id }
  end
end
