# frozen_string_literal: true

require_relative 'test_helper'

# Knowledge extracted from 2ez4gcx/sketchup-mcp (MIT): documentation_scenes and rounded_box,
# plus the straight-down camera fix in set_camera.
class TestExtracted < Minitest::Test
  include MockHelpers

  def setup
    fresh_model
  end

  def model
    Sketchup.active_model
  end

  def test_documentation_scenes_full_set
    build('wall_run', 'points' => [[0, 0], [12_000, 0], [12_000, 9000], [0, 9000]], 'closed' => true, 'height' => 3300)
    r = build('documentation_scenes', 'levels' => [0, 3680],
                                      'rooms' => [{ 'name' => 'Salon', 'rect' => [0, 0, 6000, 4500], 'level' => 0, 'height' => 3200 }])
    assert_equal 12, r[:data][:count] # 2 plans + 2 ceilings + 4 elevations + 4 room walls
    plan = model.pages['DOC Plan L1 (+3.68)']
    pt, n = plan.section.plane
    assert_in_delta 4880.0, pt.z * 25.4, 0.5, 'cut 1200 above the second FFL'
    assert_operator n.z, :<, 0, 'plan keeps what is below the cut'
    refute plan.camera.perspective?
    assert_nil model.pages['DOC Elevation South'].section, 'exterior elevations are not cut'
    wall = model.pages['DOC Salon - north wall'].section
    assert_in_delta 50.0, wall.plane[0].y * 25.4, 0.5
    assert_nil model.entities.active_section_plane, 'no section left active afterwards'
    sec = model.layers.find { |l| l.name == 'Z03-Sections' }
    refute sec.visible?, 'section planes live on a hidden tag'
  end

  def test_documentation_scenes_rerun_replaces
    build('generic_box', 'origin' => [0, 0, 0], 'size' => [1000, 1000, 1000])
    build('documentation_scenes', 'kinds' => ['plan'])
    build('documentation_scenes', 'kinds' => ['plan'])
    assert_equal 1, model.pages.count
  end

  def test_documentation_scenes_needs_a_model
    r = build('documentation_scenes')
    assert_equal 0, r[:data][:count]
    assert(r[:warnings].any? { |w| w.include?('empty') })
  end

  def test_rounded_box_mesh_and_bounds
    v, q = MzoryArchitect::SoftKit.rounded_box(100, 100, 100, 20, 3)
    assert_equal 600, q.size # 6 faces x 10 x 10 cells
    assert_in_delta 100.0, v.map { |p| p.map(&:abs).max }.max, 1e-6
    corner = v.max_by { |p| p.sum }
    assert_in_delta 80 + 20 / Math.sqrt(3), corner[0], 1e-6, 'corner pushed onto the sphere of radius r'
    r = build('rounded_box', 'size' => [800, 800, 180], 'radius' => 40)
    g = model.active_entities.grep(Sketchup::Group).first
    b = g.bounds
    assert_equal [0.0, 0.0, 0.0, 800.0, 800.0, 180.0], [b.min.x, b.min.y, b.min.z, b.max.x, b.max.y, b.max.z].map { |x| (x * 25.4).round(1) }
    assert_empty r[:warnings]
  end

  def test_rounded_box_bulge_and_radius_clamp
    r = build('rounded_box', 'size' => [600, 600, 150], 'radius' => 200, 'bulge' => 0.2)
    assert(r[:warnings].any? { |w| w.include?('74 mm') })
    b = model.active_entities.grep(Sketchup::Group).first.bounds
    assert_in_delta 165.0, b.max.z * 25.4, 0.5, 'top puffs up by bulge x half height (0.2 x 75)'
  end

  def test_top_view_camera_uses_y_up
    MzoryArchitect::Dispatcher.handle('command' => 'set_camera', 'params' => { 'eye' => [0, 0, 20_000], 'target' => [0, 0, 0] })
    assert_in_delta 1.0, model.active_view.camera.up.y, 1e-9, 'straight-down view: up = Y, not Z'
    MzoryArchitect::Dispatcher.handle('command' => 'set_camera', 'params' => { 'eye' => [0, -9000, 1600], 'target' => [0, 0, 1600] })
    assert_in_delta 1.0, model.active_view.camera.up.z, 1e-9, 'normal views keep Z up'
  end
end
