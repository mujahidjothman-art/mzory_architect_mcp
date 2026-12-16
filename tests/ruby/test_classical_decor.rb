# frozen_string_literal: true

require_relative 'test_helper'

# Classical decor builders: floor_medallion, curtain_pelmet, wall_frame_art, fountain.
class TestClassicalDecor < Minitest::Test
  include MockHelpers

  def setup
    fresh_model
  end

  def top
    Sketchup.active_model.active_entities.grep(Sketchup::Group).first
  end

  def parts(g)
    g.entities.grep(Sketchup::Group).map(&:name)
  end

  def mm(v)
    (v * 25.4).round(1)
  end

  def test_medallion_rings_divider_and_star
    build('floor_medallion', 'diameter' => 1800, 'rings' => %w[marble_nero marble_beige marble_carrara])
    names = parts(top)
    assert_equal 3, names.count { |n| n.start_with?('Ring') }
    assert_includes names, 'Brass divider'
    assert(names.any? { |n| n.start_with?('Compass star 8') })
    assert_in_delta 900.0, mm(top.bounds.max.x), 0.5
    assert_operator mm(top.bounds.max.z), :<=, 6.0, 'flush inlay, a few mm proud at most'
  end

  def test_star_polygon
    pts = MzoryArchitect::DecorKit.star(8, 100, 40)
    assert_equal 16, pts.size
    assert_in_delta 100.0, Math.hypot(*pts[0]), 1e-9
    assert_in_delta 40.0, Math.hypot(*pts[1]), 1e-9
  end

  def test_pelmet_size_from_the_drop
    r = build('curtain_pelmet', 'window_width' => 1600, 'extension' => 250, 'top_z' => 2900, 'style' => 'box')
    assert(r[:notes].any? { |n| n.include?('2100 mm wide') && n.include?('483 mm high') }, r[:notes].inspect)
    assert_in_delta 2900.0, mm(top.bounds.max.z), 0.5
  end

  def test_swag_pelmet_has_swags_and_tails
    build('curtain_pelmet', 'style' => 'swag', 'window_width' => 2100)
    names = parts(top)
    assert_equal 3, names.count { |n| n.start_with?('Swag') } # 2100 / 700
    assert_equal 2, names.count { |n| n.start_with?('Tail') }
  end

  def test_art_at_gallery_height_or_above_furniture
    build('wall_frame_art', 'width' => 900, 'height' => 1200)
    assert_in_delta 900.0, mm(top.bounds.min.z), 0.5
    assert_in_delta 2100.0, mm(top.bounds.max.z), 0.5
    fresh_model
    r = build('wall_frame_art', 'kind' => 'mirror', 'height' => 1000, 'above' => 200, 'base_top' => 1300)
    assert_empty r[:warnings]
    assert_in_delta 1500.0, mm(top.bounds.min.z), 0.5
    assert_includes parts(top), 'Mirror glass'
  end

  def test_fountain_tiers_and_depth_warning
    r = build('fountain', 'tiers' => 2)
    assert_empty r[:warnings]
    names = parts(top)
    assert_equal 2, names.count { |n| n =~ /\ABowl \d\z/ }
    assert_includes names, 'Finial'
    fresh_model
    deep = build('fountain', 'basin_height' => 800)
    assert(deep[:warnings].any? { |w| w.include?('450') })
  end
end
