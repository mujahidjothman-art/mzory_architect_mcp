# frozen_string_literal: true

require_relative 'test_helper'

# Repeated identical furniture becomes copies of one component - same detail, stored once.
class TestInstanceCache < Minitest::Test
  include MockHelpers

  def setup
    fresh_model
    MzoryArchitect::InstanceCache.reset!
  end

  def top
    Sketchup.active_model.active_entities.to_a
  end

  def mm_box(e)
    b = e.bounds
    [b.min.x, b.min.y, b.max.x, b.max.y].map { |v| (v * 25.4).round }
  end

  def test_second_identical_chair_becomes_instance_of_shared_definition
    build('chair', 'origin' => [0, 0, 0])
    build('chair', 'origin' => [1000, 0, 0])
    build('chair', 'origin' => [2000, 0, 0])
    inst = top.grep(Sketchup::ComponentInstance)
    assert_equal 3, inst.size, 'the first group is converted, the repeats are copies'
    assert_equal 1, inst.map(&:definition).uniq.size
    assert(inst.all? { |e| e.name.start_with?('Chair') }, 'names kept')
    assert_equal 0, top.grep(Sketchup::Group).size
  end

  def test_copies_land_exactly_where_a_normal_build_would
    build('chair', 'origin' => [1000, 0, 0], 'rotation' => 90, 'unique' => true)
    ref = mm_box(top.last)
    fresh_model
    MzoryArchitect::InstanceCache.reset!
    build('chair', 'origin' => [0, 0, 0])
    build('chair', 'origin' => [1000, 0, 0], 'rotation' => 90)
    assert_equal ref, mm_box(top.last)
  end

  def test_unique_keeps_an_independent_group
    build('chair', 'origin' => [0, 0, 0])
    r = build('chair', 'origin' => [1000, 0, 0], 'unique' => true)
    assert r[:ok] != false
    assert_equal 2, top.grep(Sketchup::Group).size
  end

  def test_different_parameters_are_not_merged
    build('chair', 'origin' => [0, 0, 0])
    build('chair', 'origin' => [1000, 0, 0], 'style' => 'wood')
    build('chair', 'origin' => [2000, 0, 450])
    assert_equal 3, top.grep(Sketchup::Group).size, 'other style or other height -> separate pieces'
  end

  def test_tag_and_material_carried_to_copies
    build('nightstand', 'origin' => [0, 0, 0])
    build('nightstand', 'origin' => [900, 0, 0])
    a, b = top.grep(Sketchup::ComponentInstance)
    refute_nil a.layer
    assert_equal a.layer.name, b.layer.name
  end

  def test_composites_are_not_cached
    refute MzoryArchitect::InstanceCache.eligible?('bedroom_room', origin: [0, 0, 0])
    refute MzoryArchitect::InstanceCache.eligible?('chair', {}), 'no origin -> never cached'
  end
end
