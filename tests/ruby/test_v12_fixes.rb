# frozen_string_literal: true

require_relative 'test_helper'

# 1.2.0 fixes found while building a real villa from an AutoCAD plan: paired columns, kitchens in
# narrow rooms, nightstand width, and the qc_scan command used by qc_check.
class TestV12Fixes < Minitest::Test
  include MockHelpers

  def setup
    fresh_model
  end

  def top_groups
    Sketchup.active_model.active_entities.grep(Sketchup::Group)
  end

  def test_colonnade_axis_positions_paired_columns
    r = build('colonnade', 'order' => 'tuscan', 'diameter' => 450, 'axis_positions' => [0, 600, 3200, 3800],
                           'pediment' => false)
    assert(r[:notes].any? { |n| n.include?('Free column axes') }, r[:notes].inspect)
    g = top_groups.first
    cols = g.entities.grep(Sketchup::ComponentInstance).select { |c| c.name.start_with?('Column C') }
    xs = cols.map { |c| (c.transformation.origin.x * 25.4).round }.sort
    assert_equal [0, 600, 3200, 3800], xs
  end

  def test_colonnade_axis_positions_too_close_is_refused
    e = assert_raises(ArgumentError) { build('colonnade', 'diameter' => 450, 'axis_positions' => [0, 300, 900]) }
    assert_includes e.message, 'closer than one diameter'
  end

  def test_kitchen_auto_fit_drops_plain_units_first
    r = build('kitchen_layout', 'shape' => 'l', 'room' => [2900, 4675],
                                'run_a' => ['drawer:600', 'sink:800', 'dishwasher:600'],
                                'run_b' => ['fridge_tower:600', 'oven_tower:600', 'cooktop:900', 'drawer:600'])
    assert_equal 1, r[:created].size
    removed = r[:warnings].select { |w| w.include?('auto_fit') }
    assert_equal 1, removed.size, r[:warnings].inspect
    assert_includes removed.first, 'drawer 600'
  end

  def test_kitchen_auto_fit_off_raises
    e = assert_raises(ArgumentError) do
      build('kitchen_layout', 'shape' => 'l', 'room' => [2900, 4675], 'auto_fit' => false,
                              'run_a' => ['drawer:600', 'sink:800', 'dishwasher:600'])
    end
    assert_includes e.message, 'longer than the room'
  end

  def test_bed_nightstand_width
    build('bed', 'size' => 'double', 'nightstand_width' => 400)
    g = top_groups.first
    stands = g.entities.grep(Sketchup::Group).select { |s| s.name == 'Nightstand' }
    assert_equal 2, stands.size
    bodies = stands.map { |s| s.entities.grep(Sketchup::Group).find { |b| b.name == 'Nightstand body' }.bounds }
    bodies.each { |b| assert_in_delta 400, b.width * 25.4, 2 }
    # headboard 1400 + 160, then a 50 mm gap and a 400 mm stand on each side
    span = (bodies.map { |b| b.max.x }.max - bodies.map { |b| b.min.x }.min) * 25.4
    assert_in_delta 1560 + 2 * (50 + 400), span, 2
  end

  def test_qc_scan_finds_nested_doors_and_furniture
    build('wall', 'start' => [0, 0], 'end' => [5000, 0], 'height' => 3000, 'thickness' => 200,
                  'openings' => [{ 'type' => 'door', 'offset' => 1000, 'width' => 900, 'height' => 2100 }])
    build('sofa', 'origin' => [2500, 300, 0])
    res = MzoryArchitect::Dispatcher.handle('command' => 'qc_scan', 'params' => {})
    assert res[:doors].size >= 1, 'the wall door must be found inside the wall group'
    d = res[:doors].first[:bounds_mm]
    assert_in_delta 900, d[:max][0] - d[:min][0], 200
    assert_equal 1, res[:furniture].size
  end
end
