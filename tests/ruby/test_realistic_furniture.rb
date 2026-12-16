# frozen_string_literal: true

require_relative 'test_helper'

# Realistic furniture: chair (upholstered / wood / bar stool) and table (rect / round, edges, bases).
class TestRealisticFurniture < Minitest::Test
  include MockHelpers

  def setup
    fresh_model
  end

  def top
    Sketchup.active_model.active_entities.grep(Sketchup::Group).first
  end

  def names
    top.entities.grep(Sketchup::Group).map(&:name)
  end

  def box_mm(g)
    b = g.bounds
    [b.min.x, b.min.y, b.min.z, b.max.x, b.max.y, b.max.z].map { |v| (v * 25.4).round }
  end

  def test_upholstered_chair_parts_and_size
    r = build('chair', 'style' => 'upholstered', 'width' => 480, 'depth' => 540, 'back_height' => 900)
    assert_empty r[:warnings]
    %w[Seat\ cushion Seat\ base Back].each { |n| assert_includes names, n }
    assert_equal 4, names.count { |n| n.include?('leg') }
    b = box_mm(top)
    assert_equal [-240, 0], [b[0], b[2]]
    assert_operator b[5], :<=, 900
    assert_operator b[4], :>, 540, 'back reclines behind the seat'
  end

  def test_wood_chair_and_seat_height_warning
    build('chair', 'style' => 'wood')
    assert(names.any? { |n| n.start_with?('Back rail') })
    fresh_model
    r = build('chair', 'seat_height' => 520)
    assert(r[:warnings].any? { |w| w.include?('430-490') })
  end

  def test_bar_stool_has_splayed_legs_and_footrest
    build('chair', 'style' => 'bar_stool', 'width' => 420, 'depth' => 420)
    assert_includes names, 'Footrest ring'
    assert_equal 4, names.count { |n| n.start_with?('Leg') }
  end

  def test_rect_table_with_apron
    r = build('table', 'length' => 1800, 'width' => 900, 'height' => 750, 'top_thickness' => 40)
    assert_empty r[:warnings]
    assert_equal [-900, -450, 0, 900, 450, 750], box_mm(top)
    assert_equal 4, names.count { |n| n.start_with?('Apron') }
    assert(r[:notes].first.include?('seats about 6'))
  end

  def test_round_pedestal_table_and_knee_warning
    build('table', 'shape' => 'round', 'length' => 1200, 'base' => 'pedestal', 'edge' => 'bullnose')
    assert_includes names, 'Turned pedestal'
    fresh_model
    thick = build('table', 'top_thickness' => 80)
    assert(thick[:warnings].any? { |w| w.include?('Knee') })
  end

  def test_tapered_leg_geometry
    g = Sketchup.active_model.active_entities.add_group
    leg = MzoryArchitect::RealKit.leg(g.entities, 'L', 'oak', 0, 0, 0, 700, 30, 45)
    b = leg.bounds
    assert_in_delta 45.0, (b.max.x - b.min.x) * 25.4, 0.01, 'top is the wide end'
    assert_in_delta 700.0, b.max.z * 25.4, 0.01
  end
end
