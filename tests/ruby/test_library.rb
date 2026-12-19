# frozen_string_literal: true

require_relative 'test_helper'
require 'tmpdir'

# Placing models from the user's own .skp library (the index and search are tested in Python).
class TestLibrary < Minitest::Test
  include MockHelpers

  def setup
    fresh_model
    @dir = Dir.mktmpdir('mzory_lib')
    @sofa = File.join(@dir, 'Modern Sofa.skp')
    File.binwrite(@sofa, 'skp')
  end

  def teardown
    FileUtils.remove_entry(@dir) if @dir && File.directory?(@dir)
  end

  def insert(params)
    MzoryArchitect::Dispatcher.handle('command' => 'library_insert', 'params' => params)
  end

  def test_commands_are_known
    %w[library_preview library_insert].each { |c| assert_includes MzoryArchitect::Dispatcher::COMMANDS, c }
  end

  def test_insert_places_the_footprint_centre_at_origin_on_the_furniture_tag
    r = insert('path' => @sofa, 'origin' => [3000, 2000, 0])
    assert_equal [2000.0, 900.0, 800.0], r[:placed_size_mm]
    inst = Sketchup.active_model.active_entities.to_a.last
    assert_equal 'Modern Sofa', inst.name
    assert_equal 'I03-Furniture', inst.layer.name
    bb = inst.bounds
    assert_in_delta 3000, mm_of(bb.center.x), 0.5
    assert_in_delta 2000, mm_of(bb.center.y), 0.5
    assert_in_delta 0, mm_of(bb.min.z), 0.5
    assert_equal 1, r[:created].size
    assert_equal [[@sofa, true]], Sketchup.active_model.definitions.loaded
  end

  def test_fit_scales_uniformly_and_the_same_file_is_loaded_once
    r = insert('path' => @sofa, 'fit_mm' => [1800, nil, nil])
    assert_in_delta 0.9, r[:scale], 1e-6
    assert_equal [1800.0, 810.0, 720.0], r[:placed_size_mm]
    r2 = insert('path' => @sofa, 'origin' => [0, 3000], 'rotation' => 90, 'anchor' => 'min')
    assert r2[:reused_definition]
    bb = Sketchup.active_model.active_entities.to_a.last.bounds # min corner at origin, then turned 90 degrees
    assert_in_delta(-900, mm_of(bb.min.x), 0.5)
    assert_in_delta 3000, mm_of(bb.min.y), 0.5
    assert_in_delta 5000, mm_of(bb.max.y), 0.5
    assert_equal 1, Sketchup.active_model.definitions.loaded.size
  end

  def test_wrong_units_are_reported
    Sketchup::MOCK_SKP_SIZES['tiny.skp'] = [2, 0.9, 0.8] # drawn in metres
    tiny = File.join(@dir, 'tiny.skp')
    File.binwrite(tiny, 'skp')
    r = insert('path' => tiny)
    assert(r[:warnings].any? { |w| w.include?('metres') }, r[:warnings].inspect)
  ensure
    Sketchup::MOCK_SKP_SIZES.delete('tiny.skp')
  end

  def test_bad_paths_fail_before_anything_is_built
    assert_raises(ArgumentError) { insert('path' => File.join(@dir, 'missing.skp')) }
    assert_raises(ArgumentError) { insert('path' => File.join(@dir, 'notes.txt')) }
    assert_empty Sketchup.active_model.active_entities.to_a
  end

  def test_preview_returns_the_thumbnail
    r = MzoryArchitect::Dispatcher.handle('command' => 'library_preview', 'params' => { 'path' => @sofa })
    assert r[:png_base64].start_with?('iVBOR')
    assert_equal 'Modern Sofa', r[:name]
  end
end
