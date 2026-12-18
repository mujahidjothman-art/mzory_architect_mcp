# frozen_string_literal: true

require_relative 'test_helper'

# dna_furniture (used by the MCP tool place_furniture) and the plan data of qc_scan (used by check_layout).
class TestDesignDna < Minitest::Test
  include MockHelpers

  def setup
    fresh_model
  end

  def top
    Sketchup.active_model.active_entities.to_a.select { |e| e.is_a?(Sketchup::Group) || e.is_a?(Sketchup::ComponentInstance) }
  end

  def test_every_type_has_the_exact_size_and_attributes
    MzoryArchitect::DnaFurniture::TYPES.each do |type|
      fresh_model
      r = build('dna_furniture', 'type' => type, 'size' => [1200, 800, 900], 'position' => [5000, 3000, 750], 'lod' => 1)
      assert_equal 1, r[:created].size, "#{type}: #{r.inspect}"
      piece = top.first
      b = piece.bounds
      w = [b.width, b.height].map { |v| mm_of(v) }
      assert_in_delta 1200, w[0], 1, type unless %w[pouf floor_lamp plant].include?(type) # round: the width is the diameter
      assert_operator mm_of(b.max.z), :<=, 750 + 900 + 1, type
      assert_in_delta 5000, mm_of(b.center.x), 1, type
      assert_in_delta 3000, mm_of(b.center.y), 1, type
      assert_equal type, piece.get_attribute('mzory', 'type')
      assert_equal [1200.0, 800.0, 900.0], %w[width_mm depth_mm height_mm].map { |k| piece.get_attribute('mzory', k) }
    end
  end

  def test_identical_pieces_share_one_definition
    2.times { |i| build('dna_furniture', 'type' => 'armchair', 'size' => [850, 850, 760], 'position' => [i * 2000, 0, 0], 'lod' => 1) }
    assert_equal 1, top.map(&:definition).uniq.size
  end

  def test_meta_is_stored_and_the_realistic_piece_is_the_default
    build('dna_furniture', 'type' => 'sofa', 'size' => [2400, 950, 880], 'rotation' => 180, 'position' => [3000, 4000, 0],
                           'meta' => { 'style_key' => 'gulf_modern_majlis', 'confidence' => 0.5 })
    s = top.first
    assert_equal 3, s.get_attribute('mzory', 'lod')
    assert_equal 'gulf_modern_majlis', s.get_attribute('mzory', 'style_key')
    assert_in_delta 0.5, s.get_attribute('mzory', 'confidence')
    assert_equal 'I03-Furniture', s.layer.name
    assert_equal 'Sofa 2400x950x880', s.entities.to_a.first.name
    assert_in_delta 3000, mm_of(s.transformation.origin.x), 0.1
    assert_in_delta 4000, mm_of(s.transformation.origin.y), 0.1
  end

  def test_every_type_has_a_realistic_version
    MzoryArchitect::DnaFurniture::TYPES.each do |type|
      fresh_model
      build('dna_furniture', 'type' => type, 'size' => [1200, 800, 900])
      assert_equal 3, top.first.get_attribute('mzory', 'lod'), type
    end
  end

  def test_a_plain_colour_on_a_seat_becomes_cloth
    k = MzoryArchitect::DnaFurniture
    assert_equal 'boucle #AABBCC', k.cloth('sofa', '#aabbcc')
    assert_equal 'fabric_linen', k.cloth('sofa', 'fabric_linen')
    assert_equal '#AABBCC', k.cloth('dining_table', '#AABBCC')
    assert_equal 'velvet #AABBCC', k.detailed('sofa', 2400, 950, 800, 'rect', '#FFFFFF', '#AABBCC', nil)[1]['accent_material']
    assert_equal 'walnut', k.detailed('chair', 500, 560, 820, 'rect', '#FFFFFF', 'walnut', nil)[1]['leg_material']
  end

  def test_unknown_material_is_refused_before_drawing
    assert_raises(ArgumentError) { build('dna_furniture', 'material' => 'no_such_material') }
    assert_empty top
  end

  def test_qc_scan_returns_the_plan_box_of_a_rotated_piece
    build('dna_furniture', 'type' => 'bed', 'size' => [1800, 2100, 1000], 'rotation' => 90, 'position' => [4000, 2000, 0])
    f = MzoryArchitect::Dispatcher.handle('command' => 'qc_scan', 'params' => {})[:furniture].first
    assert_in_delta 90, f[:rotation_deg], 0.01
    assert_in_delta 4000, f[:origin_mm][0], 1
    assert_in_delta 1800, f[:local_size_mm][0], 1
    assert_equal 'bed', f[:mzory]['type']
  end
end
