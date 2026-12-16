# frozen_string_literal: true

require_relative 'test_helper'

# Modern-villa facade builders: facade_fins, frame_box, slab_edge_fascia.
class TestModern < Minitest::Test
  include MockHelpers

  def setup
    fresh_model
  end

  def top
    Sketchup.active_model.active_entities.grep(Sketchup::Group).first
  end

  def mm_box(g)
    b = g.bounds
    [b.min.x, b.min.y, b.min.z, b.max.x, b.max.y, b.max.z].map { |v| (v * 25.4).round(1) }
  end

  def test_vertical_fins_are_components_spread_over_the_length
    r = build('facade_fins', 'length' => 3000, 'height' => 3000, 'spacing' => 300, 'fin_depth' => 250)
    assert_empty r[:warnings]
    g = top
    fins = g.entities.grep(Sketchup::ComponentInstance)
    assert_equal 10, fins.size # floor((3000 - 40) / 300) + 1
    assert_equal [0.0, -250.0, 0.0, 3000.0, 0.0, 3000.0], mm_box(g)
  end

  def test_horizontal_screen_with_standoff_gets_rails
    build('facade_fins', 'orientation' => 'horizontal', 'standoff' => 120, 'spacing' => 150, 'fin_depth' => 80)
    b = mm_box(top)
    assert_in_delta(-200.0, b[1], 0.1, '120 mm stand-off + 80 mm blades')
    assert_in_delta(-50.0, b[2], 0.1, 'bottom rail under the screen')
  end

  def test_frame_box_all_sides
    build('frame_box', 'origin' => [0, 0, 900], 'width' => 2400, 'height' => 2400, 'band' => 200, 'projection' => 450)
    assert_equal [-200.0, -450.0, 700.0, 2600.0, 0.0, 3500.0], mm_box(top)
  end

  def test_frame_box_u_shape_and_bracket_warning
    r = build('frame_box', 'sides' => 'u_shape', 'projection' => 800)
    assert(r[:warnings].any? { |w| w.include?('bracket') })
    assert_in_delta 900.0, mm_box(top)[2], 0.1, 'no sill band on a u-shaped frame'
  end

  def test_fascia_orientation_independent_of_point_order
    ccw = [[0, 0], [12_000, 0], [12_000, 9000], [0, 9000]]
    assert_operator MzoryArchitect::ModernKit.signed_area(ccw), :>, 0
    assert_operator MzoryArchitect::ModernKit.signed_area(ccw.reverse), :<, 0
    r = build('slab_edge_fascia', 'points' => ccw.reverse, 'z_top' => 3700, 'height' => 700)
    assert(r[:notes].any? { |n| n.include?('42.0 m long') })
  end
end
