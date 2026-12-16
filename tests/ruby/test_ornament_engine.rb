# frozen_string_literal: true

require_relative 'test_helper'
require 'json'

# Ornament engine, Ruby side: relief_mesh placement, ornament_proportions, and every build / calculate step of the
# architectural-ornamentation recipe templates.
class TestOrnamentEngine < Minitest::Test
  include MockHelpers

  ROOT = File.expand_path('../..', __dir__)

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

  # a small pyramid relief 200 x 100 mm, 20 mm proud
  def mesh
    v = [[0, 0, 0], [200, 0, 0], [200, 0, 100], [0, 0, 100], [100, -20, 50]]
    t = [[0, 4, 1], [1, 4, 2], [2, 4, 3], [3, 4, 0]]
    [v, t]
  end

  def test_relief_mesh_wall_repeat_ceiling_column
    v, t = mesh
    r = build('relief_mesh', 'vertices' => v, 'triangles' => t, 'component_id' => 'AO-T-01', 'origin' => [0, 0, 2000],
                             'repeat' => [3, 400])
    assert_match(/4 triangles in one component, 3 placed/, r[:notes].first)
    assert_equal [-500, -20, 1950, 500, 0, 2050], mm(top)
    assert_equal 1, Sketchup.active_model.definitions.count { |d| d.name == 'AO AO-T-01' }
    fresh_model
    build('relief_mesh', 'vertices' => v, 'triangles' => t, 'component_id' => 'AO-T-02', 'surface' => 'ceiling',
                         'origin' => [0, 0, 3000])
    assert_equal 3000, mm(top)[5], 'hangs from the ceiling'
    assert_equal 2980, mm(top)[2]
    fresh_model
    r = build('relief_mesh', 'vertices' => v, 'triangles' => t, 'component_id' => 'AO-T-03', 'surface' => 'column',
                             'column_diameter' => 300)
    assert(r[:warnings].any? { |w| w.include?('60 %') })
    assert_equal(-170, mm(top)[1])
    fresh_model
    assert(build('relief_mesh', {})[:warnings].first.include?('ornament_generate'))
  end

  def test_ornament_proportions
    r = calc('ornament_proportions', 'order' => 'corinthian', 'lower_diameter' => 500, 'opening' => [1200, 2400],
                                     'viewing_distance' => 15)
    res = r[:result]
    assert_equal 250.0, res[:module_mm]
    assert_equal 375.0, res[:entablature][:frieze]
    assert_equal 200, res[:window_architrave][:width]
    assert_equal 150, res[:keystone][:top_width]
    assert_equal 22, res[:min_readable_detail_mm]
    assert_equal 500, res[:modillions_or_consoles][:spacing_axis]
    doric = calc('ornament_proportions', 'order' => 'doric', 'lower_diameter' => 400)
    assert_kind_of String, doric[:result][:dentils]
  end

  def test_recipe_build_and_calculate_steps_run
    files = Dir[File.join(ROOT, 'skills', 'architectural-ornamentation', 'templates', '*.recipe.json')]
    assert_operator files.size, :>=, 6
    n = 0
    files.each do |f|
      JSON.parse(File.read(f))['steps'].each do |st|
        fresh_model
        case st['tool']
        when 'build'
          build(st['builder'], st['params'] || {})
          n += 1
        when 'calculate'
          r = calc(st['calculator'], st['params'] || {})
          refute_nil r[:result], f
          n += 1
        end
      end
    end
    assert_operator n, :>=, 10
  end
end
