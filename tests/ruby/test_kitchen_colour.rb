# frozen_string_literal: true

require_relative 'test_helper'

# Modern kitchen builders (floating_shelves, ceiling_hood), the black-appliance fix,
# and the colour calculators (color_scheme, color_contrast_check).
class TestKitchenColour < Minitest::Test
  include MockHelpers

  def setup
    fresh_model
  end

  def top
    Sketchup.active_model.active_entities.grep(Sketchup::Group).first
  end

  def z(g)
    [g.bounds.min.z, g.bounds.max.z].map { |v| (v * 25.4).round(1) }
  end

  def test_lrv_and_contrast_basics
    c = MzoryArchitect::Colour
    assert_equal 100.0, c.lrv('#FFFFFF')
    assert_equal 0.0, c.lrv('#000')
    assert_in_delta 18.4, c.lrv('#777777'), 0.1
    assert_equal 21.0, c.contrast_ratio('#000000', '#FFFFFF')
    hsl = c.rgb_to_hsl(c.hex_to_rgb('#8A9A7B'))
    assert_equal '#8A9A7B', c.rgb_to_hex(c.hsl_to_rgb(hsl))
    assert_raises(ArgumentError) { c.hex_to_rgb('green') }
  end

  def test_scheme_targets_lrv_and_accent_contrast
    %w[monochrome analogous complementary split_complementary triadic].each do |s|
      r = calc('color_scheme', 'scheme' => s)
      pal = r[:result][:palette]
      assert_in_delta 65.6, pal[:dominant_60][:lrv], 1.0, "#{s}: balanced walls aim at LRV 65"
      assert(r[:checks].all? { |k| k[:ok] }, "#{s}: #{r[:checks].reject { |k| k[:ok] }.inspect}")
      assert_operator pal[:ceiling][:lrv], :>, pal[:dominant_60][:lrv]
    end
    dim = calc('color_scheme', 'base' => '#1F3A5F', 'mood' => 'bold', 'room_light' => 'dim')
    assert_operator dim[:result][:palette][:dominant_60][:lrv], :>=, 60, 'dim rooms keep light walls even when bold'
  end

  def test_contrast_check_flags_white_door_on_white_wall
    r = calc('color_contrast_check', 'pairs' => [%w[Wall #EDE8DF Floor #8B6B4A], %w[Wall #EDE8DF Door #F2EFE8]])
    assert_equal ['Wall / Door'], r[:result][:failing]
    assert_in_delta 64.5, r[:result][:pairs][0][:lrv_difference], 0.2
  end

  def test_floating_shelves
    r = build('floating_shelves', 'count' => 3, 'first_height' => 1400, 'spacing' => 400, 'thickness' => 40)
    assert_empty r[:warnings]
    assert_equal [1357.0, 2200.0], z(top) # LED 3 mm under the lowest shelf; top of the third at 2200
    names = top.entities.grep(Sketchup::Group).map(&:name)
    assert_equal 3, names.count { |n| n.start_with?('LED') }
    fresh_model
    thin = build('floating_shelves', 'thickness' => 25, 'length' => 1200)
    assert(thin[:warnings].any? { |w| w.include?('sag') })
  end

  def test_ceiling_hood_styles_and_clearance
    build('ceiling_hood', 'style' => 'box', 'height_above_hob' => 650)
    assert_equal [1547.0, 2800.0], z(top) # hob light 3 mm under the hood at 900 + 650; rods to the ceiling
    fresh_model
    gas = build('ceiling_hood', 'style' => 'pendant', 'height_above_hob' => 500, 'cooktop_type' => 'gas')
    assert(gas[:warnings].any? { |w| w.include?('650') })
    fresh_model
    flush = build('ceiling_hood', 'style' => 'flush', 'cooktop_type' => 'gas')
    assert(flush[:warnings].any? { |w| w.include?('downdraft') })
  end

  def test_black_appliances_build
    assert_nil build('kitchen_run', 'appliance_finish' => 'black')[:error]
    fresh_model
    assert_nil build('kitchen_appliance', 'type' => 'oven', 'finish' => 'black')[:error]
  end

  def test_palette_library_flags_stair_and_island_contrast
    stair = calc('color_palette_library', 'palette' => 'corridor_stair')
    failing = stair[:checks].reject { |c| c[:ok] }.map { |c| c[:rule] }
    assert_equal ['walls vs floor'], failing
    assert(stair[:checks].find { |c| c[:rule] == 'stair_stone vs stair_nosing' }[:ok], 'the added nosing contrasts')
    kit = calc('color_palette_library', 'palette' => 'kitchen_warm')
    assert(kit[:checks].any? { |c| c[:rule] == 'floor vs island' && !c[:ok] })
    lux = calc('color_palette_library', 'palette' => 'modern_luxury')[:result][:colours]
    assert_equal '#F2EDE4', lux[:primary][:hex]
    assert_in_delta 85.0, lux[:primary][:lrv], 0.1
  end

  def test_room_value_map_balanced_and_flat
    e = MzoryArchitect::CALCULATORS.instance_variable_get(:@entries)['room_value_map']
    ok = calc('room_value_map', 'surfaces' => e.params[:surfaces][:example])
    assert_equal({ 'light' => 56.9, 'mid' => 37.1, 'dark' => 5.9 }, ok[:result][:value_map_pct])
    assert(ok[:checks].all? { |c| c[:ok] })
    flat = calc('room_value_map', 'surfaces' => [%w[Walls #F2EDE4 40 paint base], %w[Floor #DCCBB4 25 porcelain base],
                                                 %w[Sofa #D5CEC2 8 linen secondary]])
    assert_equal 100.0, flat[:result][:value_map_pct]['light']
    assert(flat[:notes].any? { |n| n.start_with?('Too flat') })
    refute(flat[:checks].find { |c| c[:rule] == 'Dark anchor' }[:ok])
  end
end
