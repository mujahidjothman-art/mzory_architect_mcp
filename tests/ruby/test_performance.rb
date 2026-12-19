# frozen_string_literal: true

require_relative 'test_helper'

# Performance tools: they must make the model lighter to display WITHOUT
# changing or simplifying any geometry.
class TestPerformance < Minitest::Test
  include MockHelpers

  def setup
    fresh_model
  end

  def model
    Sketchup.active_model
  end

  def top
    model.active_entities.to_a
  end

  def faces(ents)
    MzoryArchitect::Perf.faces_in(ents, {})
  end

  def test_audit_reports_heaviest_and_identical_groups
    3.times { |i| build('window', 'origin' => [i * 2000, 0, 900]) }
    build('sofa')
    r = build('performance_audit')[:data]
    assert_operator r[:total_faces_drawn], :>, 0
    assert_equal 3, r[:identical_groups].first[:copies], 'three identical windows found'
    assert_operator r[:heaviest].first[:drawn_faces], :>=, r[:heaviest].last[:drawn_faces]
    assert_equal 0, model.definitions.to_a.count { |d| d.name.include?('[proxy]') }, 'audit changes nothing'
  end

  def test_groups_to_components_keeps_geometry_and_places
    3.times { |i| build('window', 'origin' => [i * 2000, 0, 900]) }
    build('window', 'origin' => [0, 5000, 900], 'width' => 900) # different: must stay a group
    before = top.map { |e| [e.name, e.bounds.min.to_a.map { |v| v.round(4) }] }.sort
    total_before = faces(model.entities)
    dry = build('groups_to_components')[:data]
    assert_equal false, dry[:applied]
    assert_equal 4, top.grep(Sketchup::Group).size, 'report only'
    r = build('groups_to_components', 'apply' => true)[:data]
    assert_equal 3, r[:sets].first[:copies]
    insts = top.grep(Sketchup::ComponentInstance)
    assert_equal 3, insts.size
    assert_equal 1, insts.map(&:definition).uniq.size, 'one shared definition'
    assert_equal 1, top.grep(Sketchup::Group).size, 'the different window stays a group'
    after = top.map { |e| [e.name, e.bounds.min.to_a.map { |v| v.round(4) }] }.sort
    assert_equal before, after, 'same names and same positions'
    assert_equal total_before, faces(model.entities), 'same faces drawn: nothing simplified'
  end

  def test_proxy_swap_round_trip_keeps_the_detail
    build('sofa')
    build('performance_audit')
    g = top.grep(Sketchup::Group).first
    inst = g.to_component
    d = inst.definition
    detail_faces = faces(d.entities)
    r = build('proxy_swap', 'min_faces' => 1)[:data]
    assert_equal 1, r[:instances]
    assert inst.definition.name.end_with?('[proxy]')
    assert_operator faces(inst.definition.entities), :<, detail_faces
    vault = top.find { |e| e.is_a?(Sketchup::Group) && e.get_attribute('MzoryPerf', 'vault') }
    refute_nil vault, 'detail kept in the vault'
    refute vault.layer.visible?, 'vault hidden'
    model.definitions.purge_unused
    refute_nil model.definitions[d.name], 'purge cannot delete the original'
    build('proxy_swap', 'mode' => 'detail')
    assert_equal d, inst.definition
    assert_equal detail_faces, faces(inst.definition.entities), 'full detail back'
  end

  def test_interior_look_and_back
    m = Sketchup.active_model
    m.rendering_options['EdgeDisplayMode'] = 1
    m.shadow_info['Dark'] = 30
    m.shadow_info['DisplayShadows'] = true
    2.times { build('display_mode', 'mode' => 'interior') }
    assert_equal [0, 50, false], [m.rendering_options['EdgeDisplayMode'], m.shadow_info['Dark'], m.shadow_info['DisplayShadows']]
    build('display_mode', 'mode' => 'presentation')
    assert_equal [1, 30, true], [m.rendering_options['EdgeDisplayMode'], m.shadow_info['Dark'], m.shadow_info['DisplayShadows']]
  end

  def test_display_mode_round_trip
    model.shadow_info['DisplayShadows'] = true
    model.rendering_options['DrawSilhouettes'] = true
    build('display_mode', 'mode' => 'work')
    refute model.shadow_info['DisplayShadows']
    refute model.rendering_options['DrawSilhouettes']
    build('display_mode', 'mode' => 'presentation')
    assert model.shadow_info['DisplayShadows']
    assert model.rendering_options['DrawSilhouettes']
  end
end
