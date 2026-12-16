# frozen_string_literal: true

require_relative 'test_helper'

# Classical villa additions: palladian_room calculator and fireplace_mantel builder.
class TestClassicalVilla < Minitest::Test
  include MockHelpers

  def setup
    fresh_model
  end

  def test_palladian_means
    r = calc('palladian_room', 'length' => 7200, 'width' => 4800, 'available_height' => 6600)[:result]
    assert_equal '1 : 1 1/2', r[:nearest_shape]
    assert_equal 6000, r[:height_arithmetic] # (7200 + 4800) / 2
    assert_equal 5879, r[:height_geometric]  # sqrt(7200 x 4800)
    assert_equal 5760, r[:height_harmonic]   # 2 x 7200 x 4800 / 12000
    assert r[:fits_available_height][:arithmetic]
  end

  def test_palladian_shape_deviation_and_order_of_sides
    r = calc('palladian_room', 'length' => 4000, 'width' => 5400)[:result] # sides given swapped
    assert_equal '1 : 1 1/3', r[:nearest_shape]                      # 1.35 is nearest 1.333
    assert_equal 5333, r[:exact_length_for_shape]
    assert_in_delta 1.3, r[:deviation_pct], 0.05
  end

  def test_fireplace_parts_and_sizes
    r = build('fireplace_mantel', 'style' => 'pilaster')
    assert_empty r[:warnings]
    g = Sketchup.active_model.active_entities.grep(Sketchup::Group).first
    names = g.entities.grep(Sketchup::Group).map(&:name)
    %w[Hearth Frieze Mantel\ shelf Mirror\ frame Capital\ block].each { |n| assert_includes names, n }
    b = g.bounds
    assert_in_delta(-406.0, b.min.y * 25.4, 0.5, 'hearth 16 in in front of the opening')
    assert_in_delta 903.0, b.max.x * 25.4, 0.5, 'hearth 8 in past each leg'
  end

  def test_wood_fireplace_warns_and_low_mantel_is_refused
    r = build('fireplace_mantel', 'firebox' => 'wood', 'overmantel_mirror' => false)
    assert(r[:warnings].any? { |w| w.include?('R1001') })
    fresh_model
    assert_raises(ArgumentError) { build('fireplace_mantel', 'mantel_height' => 900) }
  end
end
