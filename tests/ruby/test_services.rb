# frozen_string_literal: true

require_relative 'test_helper'

# Building services: split air conditioning (hvac) and roof services (water
# tanks, solar PV, solar water heaters). Numbers checked by hand.
class TestServices < Minitest::Test
  include MockHelpers

  def setup
    fresh_model
  end

  def top_groups
    Sketchup.active_model.active_entities.grep(Sketchup::Group)
  end

  def mm_box(g)
    b = g.bounds
    { min: [b.min.x, b.min.y, b.min.z].map { |v| (v * 25.4).round(1) },
      max: [b.max.x, b.max.y, b.max.z].map { |v| (v * 25.4).round(1) } }
  end

  def find_all(ents, prefix, out = [])
    ents.grep(Sketchup::Group).each do |g|
      out << g if g.name.start_with?(prefix)
      find_all(g.entities, prefix, out)
    end
    out
  end

  # ---------------- air conditioning ----------------------------------------

  def test_cooling_load_default_bedroom
    r = calc('ac_cooling_load')[:result]
    # 20 m2 = 215 sq ft -> ENERGY STAR band 150-250 = 6000 BTU/h
    assert_equal 6000, r[:chart_btu]
    # 6000 x 3000/2438.4 x 1.3 (Duhok) = 9596
    assert_in_delta 9596, r[:cooling_load_btu_h], 1
    assert_equal 1, r[:units]
    assert_equal 12_000, r[:unit_size_btu_h]
    assert_equal 2555, r[:indoor_unit_mm][:bottom_above_floor] # 3000 - 150 - 295
  end

  def test_cooling_load_adjustments_and_two_units
    k = calc('ac_cooling_load', 'room_type' => 'kitchen', 'ceiling_height' => 2400, 'climate' => 'temperate')[:result]
    assert_equal 10_000, k[:cooling_load_btu_h], '6000 + 4000 kitchen, no height/climate factor'
    big = calc('ac_cooling_load', 'length' => 10_000, 'width' => 8000, 'room_type' => 'reception',
                                  'occupants' => 8, 'sun' => 'sunny', 'top_floor' => true)[:result]
    # 861 sq ft -> 18000; x1.2303 x1.1 +3600 ; x1.15 x1.3
    exp = ((18_000 * 3000 / 2438.4 * 1.1 + 3600) * 1.15 * 1.3).round
    assert_in_delta exp, big[:cooling_load_btu_h], 1
    assert_equal 2, big[:units]
    assert_equal 24_000, big[:unit_size_btu_h]
  end

  def test_split_indoor_height_and_low_ceiling_warning
    r = build('split_ac_indoor', 'capacity' => 12_000)
    assert_empty r[:warnings]
    b = mm_box(top_groups.first)
    assert_in_delta 2850.0, b[:max][2], 0.5, 'unit top 150 mm under a 3000 mm ceiling'
    assert_in_delta(-210.0 - 14, b[:min][1], 0.5, 'louvre in front of the 210 mm deep body')
    fresh_model
    low = build('split_ac_indoor', 'capacity' => 24_000, 'ceiling_height' => 2600)
    assert(low[:warnings].any? { |w| w.include?('2300') }, low[:warnings].inspect)
    fresh_model
    odd = build('split_ac_indoor', 'capacity' => 16_000)
    assert(odd[:warnings].any? { |w| w.include?('18000') }, 'snaps 16000 to 18000')
  end

  def test_outdoor_unit_bracket_and_roof
    build('ac_outdoor_unit', 'mount' => 'bracket', 'mount_height' => 1800, 'capacity' => 18_000)
    b = mm_box(top_groups.first)
    assert_in_delta 1800.0 + 640, b[:max][2], 0.5
    assert_in_delta 1800.0 - 440, b[:min][2], 0.5, 'bracket legs 400 mm under the arm'
    fresh_model
    build('ac_outdoor_unit', 'mount' => 'roof')
    assert_equal 2, find_all(top_groups.first.entities, 'Anti-vibration').size
  end

  def test_ac_room_auto_wall_and_rotation
    r = build('ac_room', 'origin' => [1000, 2000, 0], 'length' => 6000, 'width' => 4500, 'room_type' => 'living')
    assert_equal 'west', r[:data][:mount_wall]
    units = top_groups.select { |g| g.name.start_with?('AC-') }
    assert_equal r[:data][:cooling][:units], units.size
    b = mm_box(units.first)
    assert_operator b[:min][0], :>=, 1000 - 260, 'sleeve goes into the west wall'
    assert_operator b[:max][0], :<=, 1000 + 260, 'unit hangs on the west wall'
    assert_in_delta 2000 + 2250, (b[:min][1] + b[:max][1]) / 2.0, 60, 'centred on the wall'
  end

  # ---------------- roof services --------------------------------------------

  def test_water_tank_size
    r = calc('water_tank_size')[:result]
    assert_equal 1200, r[:litres_needed] # 6 x 200 x 1
    assert_equal 1, r[:tanks]
    assert_equal 2058, r[:full_weight_kg_each]
    assert_in_delta 0.32, r[:pressure_at_highest_outlet_bar], 0.01 # 3.3 m x 0.0981
    two = calc('water_tank_size', 'occupants' => 8, 'storage_days' => 2, 'tank_litres' => 1000)[:result]
    assert_equal 4, two[:tanks] # 3200 L / 1000
  end

  def test_water_tank_builder_on_stand
    r = build('water_tank', 'count' => 2, 'capacity' => 1000, 'stand_height' => 1800)
    assert_empty r[:error].to_s
    g = top_groups.first
    b = mm_box(g)
    assert_in_delta 1800.0 + 1350, b[:max][2], 1.0, 'lid top = stand + catalogue tank height'
    assert_equal 0.0, b[:min][2]
    assert_equal 2, find_all(g.entities, 'Tank ').count { |t| t.name =~ /\ATank \d \d+ L/ }
    assert_equal 6, find_all(g.entities, 'Stand leg').size, '3 leg frames x 2'
  end

  def test_pv_row_spacing_duhok
    r = calc('pv_row_spacing')[:result]
    # 21 Dec, H = 45 deg, lat 36.867: altitude 16.3, azimuth 42.5 from south
    assert_in_delta 16.3, r[:sun_altitude_deg], 0.2
    assert_in_delta 1953, r[:row_depth_mm], 2 # 2278 cos 31
    assert_in_delta 4913, r[:row_pitch_mm], 15
    assert_operator r[:noon_only_pitch_mm], :<, r[:row_pitch_mm]
  end

  def test_solar_pv_size
    r = calc('solar_pv_size')[:result]
    assert_in_delta 2.34, r[:kwp_needed], 0.01 # 12 x 1.15 / 5.89
    assert_equal 5, r[:panels]
    assert_in_delta 6.7, r[:battery_kwh_nominal], 0.05 # 12 x 0.5 / 0.9
    assert_equal 8, r[:inverter_kw] # 5 x 1.25 = 6.25 -> 8
    w = calc('solar_pv_size', 'design_season' => 'winter')
    assert w[:checks].first[:ok], 'designing for winter covers winter'
  end

  def test_solar_panel_array_components
    build('solar_panel_array', 'rows' => 2, 'columns' => 6)
    g = top_groups.first
    mods = g.entities.grep(Sketchup::ComponentInstance).count { |i| i.definition.name.start_with?('MZ PV module') }
    assert_equal 12, mods
    b = mm_box(g)
    assert_in_delta 6 * 1154 - 20, b[:max][0] - b[:min][0] - 0, 300, 'row length (posts/ballast add a little)'
    assert_operator b[:max][1], :>, 4900, 'second row starts one pitch north'
  end

  def test_solar_water_heater
    r = build('solar_water_heater', 'tubes' => 20, 'tank_litres' => 200)
    assert_empty r[:warnings]
    assert_equal 20, find_all(top_groups.first.entities, 'Tube ').count { |t| t.name =~ /\ATube \d/ }
    assert_equal 300, calc('solar_water_heater_size')[:result][:tank_litres]
  end
end
