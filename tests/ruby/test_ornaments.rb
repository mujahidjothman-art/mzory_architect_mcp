# frozen_string_literal: true

require_relative 'test_helper'

# Facade ornament: sweep_moulding (Follow Me frames / paths / rings), relief_ornament motifs, eps_moulding_check.
class TestOrnaments < Minitest::Test
  include MockHelpers

  def setup
    fresh_model
  end

  def top
    Sketchup.active_model.active_entities.grep(Sketchup::Group).first
  end

  def mm(g)
    b = g.bounds
    [b.min.x, b.min.y, b.min.z, b.max.x, b.max.y, b.max.z].map { |v| (v * 25.4).round }
  end

  def test_every_sweep_shape_builds
    %w[rect arch circle ellipse ring path].each do |sh|
      fresh_model
      r = build('sweep_moulding', 'shape' => sh, 'profile' => 'torus')
      assert_match(/projects 40 mm/, r[:notes].first, sh)
    end
  end

  def test_frame_run_length_and_projection_warning
    r = build('sweep_moulding', 'shape' => 'rect', 'opening' => [1200, 1800])
    assert_match(/6\.00 m run/, r[:notes].first)
    fresh_model
    big = build('sweep_moulding', 'shape' => 'path', 'profile' => 'crown_cornice', 'path' => [[0, 0], [5000, 0]])
    assert(big[:warnings].any? { |w| w.include?('steel bracket') })
  end

  def test_profile_library_is_closed_and_valid
    MzoryArchitect::OrnamentKit.profiles.each do |name, prof|
      assert_operator prof.size, :>=, 3, name
      assert(prof.all? { |u, _| u >= -0.01 }, "#{name}: nothing behind the wall face")
      assert_operator MzoryArchitect::OrnamentKit.area(prof).abs, :>, 100, name
    end
  end

  def test_every_motif_is_size_wide_and_on_the_wall
    MzoryArchitect::OrnamentKit::MOTIFS.each do |m|
      fresh_model
      build('relief_ornament', 'motif' => m, 'size' => 500, 'depth' => 50, 'origin' => [0, 0, 2000])
      b = mm(top)
      assert_in_delta 500, b[3] - b[0], 2, m
      assert_equal 0, b[4], "#{m} sits on the wall face"
      assert_operator b[1], :>=, -75, "#{m} relief depth about 50 mm"
      assert_operator b[1], :<, -30, m
    end
  end

  def test_ceiling_column_repeat_and_checks
    build('relief_ornament', 'motif' => 'rosette', 'surface' => 'ceiling', 'origin' => [0, 0, 3000], 'repeat' => [3, 800])
    b = mm(top)
    assert_equal 3000, b[5], 'hangs from the ceiling'
    assert_equal 3, top.entities.grep(Sketchup::ComponentInstance).size
    fresh_model
    r = build('relief_ornament', 'motif' => 'wings', 'surface' => 'column', 'size' => 500, 'column_diameter' => 400)
    assert(r[:warnings].any? { |w| w.include?('shaft') })
    fresh_model
    r = build('relief_ornament', 'motif' => 'shell', 'size' => 300, 'depth' => 15, 'viewing_distance' => 20)
    assert(r[:warnings].any? { |w| w.include?('readable shadow') })
  end

  def test_eps_moulding_check
    r = calc('eps_moulding_check', 'profile' => 'window_architrave', 'length' => 6, 'building_height' => 9)
    assert_operator r[:result][:coated_weight_kg_per_m], :<, 5
    assert_match(/adhesive/, r[:result][:fixing])
    assert(r[:checks][2][:ok])
    tall = calc('eps_moulding_check', 'profile' => 'crown_cornice', 'building_height' => 24)
    refute tall[:checks][2][:ok], 'EPS on a building >= 18 m is flagged'
    assert_match(/steel/, tall[:result][:fixing])
  end
end
