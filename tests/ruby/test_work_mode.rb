# frozen_string_literal: true

require_relative 'test_helper'

# work_mode: one switch to a fast viewport and one switch back - nothing deleted, everything restored exactly.
class TestWorkMode < Minitest::Test
  include MockHelpers

  def setup
    fresh_model
    MzoryArchitect::InstanceCache.reset!
    build('bedroom_room', {})
    build('tree', 'origin' => [9000, 0, 0])
  end

  def model
    Sketchup.active_model
  end

  def vis(name)
    model.layers[name].visible?
  end

  def test_work_hides_heavy_tags_and_present_restores_exactly
    model.layers['A07-Floor-Finishes'].visible = false # the user had hidden this one himself
    model.shadow_info['DisplayShadows'] = true
    faces_before = MzoryArchitect::Perf.faces_in(model.entities, {})
    d = build('work_mode', 'mode' => 'work')[:data]
    assert_includes d[:hidden_tags], 'I03-Furniture'
    refute vis('I03-Furniture')
    refute vis('L01-Landscape')
    refute model.shadow_info['DisplayShadows']
    assert_equal faces_before, MzoryArchitect::Perf.faces_in(model.entities, {}), 'no geometry touched'
    build('work_mode', 'mode' => 'present')
    assert vis('I03-Furniture')
    assert vis('L01-Landscape')
    refute vis('A07-Floor-Finishes'), 'a tag the user hid stays hidden'
    assert model.shadow_info['DisplayShadows']
  end

  def test_keep_leaves_the_tag_being_edited_visible
    build('work_mode', 'mode' => 'work', 'keep' => ['furniture'])
    assert vis('I03-Furniture')
    refute vis('I04-Interior-Decor')
  end

  def test_proxies_round_trip
    d = build('work_mode', 'mode' => 'work', 'proxies' => true, 'min_faces' => 50)[:data]
    assert d[:proxies].positive?
    s = build('work_mode', 'mode' => 'status')[:data]
    assert s[:work_mode]
    assert s[:proxies_in_view].positive?
    r = build('work_mode', 'mode' => 'present')[:data]
    assert_equal d[:proxies], r[:proxies_restored]
    assert_equal 0, build('work_mode', 'mode' => 'status')[:data][:proxies_in_view]
  end

  def test_scenes_saved_without_camera_and_model_left_full
    build('work_mode', 'mode' => 'scenes')
    names = model.pages.map(&:name)
    assert_includes names, 'MZ Work (fast)'
    assert_includes names, 'MZ Present (full)'
    assert(model.pages.all? { |pg| pg.use_camera == false }, 'switching scenes must not move the camera')
    assert vis('I03-Furniture')
    build('work_mode', 'mode' => 'scenes')
    assert_equal 2, model.pages.count, 'running again updates, does not duplicate'
  end

  def test_audit_reports_origin_distance_and_loose_cad_lines
    fresh_model
    ents = model.active_entities
    12.times { |i| ents.add_line(Geom::Point3d.new(200_000 + i, 0, 0), Geom::Point3d.new(200_000 + i, 10, 0)) }
    d = build('performance_audit', 'origin_limit_m' => 10, 'loose_limit' => 10)[:data]
    assert d[:origin_distance_m] > 10
    assert_equal 12, d[:loose_top_level][:edges]
    assert(d[:advice].any? { |t| t.include?('origin') })
    assert(d[:advice].any? { |t| t.include?('DWG') })
  end
end
