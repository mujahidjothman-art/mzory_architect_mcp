# frozen_string_literal: true

require_relative 'test_helper'

# Space planning, accessibility, sun position and quantity take-off.
class TestPlanning < Minitest::Test
  include MockHelpers

  def setup
    fresh_model
  end

  def failed_rules(res)
    res[:checks].reject { |c| c[:ok] }.map { |c| c[:rule] }
  end

  # ---------------- calculators ----------------

  def test_room_check_narrow_bedroom_fails
    r = calc('room_check', 'type' => 'bedroom', 'length' => 4000, 'width' => 2000, 'ceiling_height' => 2900)
    refute r[:result][:pass]
    assert_in_delta 8.0, r[:result][:area_m2], 1e-9
    assert_includes failed_rules(r), 'Min. horizontal dimension' # 2000 < 2134 (IRC R304.2)
    assert_includes failed_rules(r), 'Comfortable narrow side for bedroom'
    refute_includes failed_rules(r), 'Habitable room floor area' # 8.0 m2 >= 6.5 m2
  end

  def test_room_check_good_bedroom_passes_and_glazing
    r = calc('room_check', 'type' => 'bedroom', 'length' => 4000, 'width' => 3500, 'ceiling_height' => 2900,
                           'window_area_m2' => 1.2, 'openable_area_m2' => 0.6)
    # 14 m2: glazing needs 1.12 m2 (8%), openable 0.56 m2 (4%)
    assert r[:result][:pass], failed_rules(r).inspect
    r2 = calc('room_check', 'type' => 'bedroom', 'length' => 4000, 'width' => 3500, 'window_area_m2' => 1.0)
    assert_includes failed_rules(r2), 'Natural light: glazing area'
  end

  def test_room_check_low_bathroom_and_corridor
    b = calc('room_check', 'type' => 'bathroom', 'length' => 2400, 'width' => 1800, 'ceiling_height' => 2000)
    assert_includes failed_rules(b), 'Ceiling height (bath/toilet/laundry)'
    c = calc('room_check', 'type' => 'corridor', 'length' => 6000, 'width' => 900, 'ceiling_height' => 2600)
    assert_includes failed_rules(c), 'Hallway width (code minimum)'
    c2 = calc('room_check', 'type' => 'corridor', 'length' => 6000, 'width' => 1200, 'ceiling_height' => 2600)
    assert c2[:result][:pass]
  end

  def test_kitchen_exempt_from_min_dimension
    k = calc('room_check', 'type' => 'kitchen', 'length' => 4000, 'width' => 2000)
    refute_includes failed_rules(k), 'Min. horizontal dimension'
  end

  def test_space_program_areas
    r = calc('space_program', 'rooms' => [{ 'name' => 'Living', 'type' => 'living', 'area' => 30 },
                                          { 'name' => 'Bed', 'type' => 'bedroom', 'area' => 12, 'count' => 3 },
                                          { 'name' => 'Kitchen', 'length' => 4000, 'width' => 2500 }],
                             'circulation_pct' => 20, 'walls_pct' => 10, 'storeys' => 2,
                             'plot_area_m2' => 300, 'max_coverage' => 60, 'max_far' => 1.2)
    res = r[:result]
    assert_in_delta 76.0, res[:net_area_m2], 1e-6         # 30 + 36 + 10
    assert_in_delta 15.2, res[:circulation_m2], 1e-6      # 20 %
    assert_in_delta 9.12, res[:walls_structure_m2], 1e-6  # 10 % of 91.2
    assert_in_delta 100.32, res[:gross_floor_area_m2], 1e-6
    assert_in_delta 50.16, res[:footprint_per_storey_m2], 1e-6
    assert_in_delta 180.0, res[:max_footprint_m2], 1e-6
    assert_in_delta 360.0, res[:max_gross_area_m2], 1e-6
    assert(r[:checks].select { |c| c[:rule] == 'Site coverage' }.all? { |c| c[:ok] })
  end

  def test_space_program_far_exceeded
    r = calc('space_program', 'rooms' => [{ 'name' => 'Hall', 'area' => 200 }], 'storeys' => 1,
                             'plot_area_m2' => 200, 'max_far' => 1.0, 'max_coverage' => 0.5)
    assert_includes failed_rules(r), 'Floor area ratio (FAR)'
    assert_includes failed_rules(r), 'Site coverage'
  end

  def test_ramp_600_rise
    r = calc('ramp_check', 'rise' => 600)
    assert_equal 7200, r[:result][:ramp_horizontal_length_mm]
    assert_equal 1, r[:result][:runs]
    assert r[:result][:handrails_required]
    refute_includes failed_rules(r), 'Running slope'
  end

  def test_ramp_long_rise_needs_landings
    r = calc('ramp_check', 'rise' => 1500, 'slope_ratio' => 12)
    assert_equal 18_000, r[:result][:ramp_horizontal_length_mm]
    assert_equal 2, r[:result][:runs]               # 1500 / 760 -> 2 runs of 750
    assert_equal 1, r[:result][:intermediate_landings]
    assert_equal 18_000 + 3 * 1525, r[:result][:total_length_straight_with_landings_mm]
    steep = calc('ramp_check', 'rise' => 300, 'slope_ratio' => 10, 'clear_width' => 800)
    assert_includes failed_rules(steep), 'Running slope'
    assert_includes failed_rules(steep), 'Clear width'
  end

  def test_accessible_route
    ok = calc('accessible_route_check', {})
    assert ok[:result][:pass]
    bad = calc('accessible_route_check', 'corridor_width' => 900, 'door_clear_width' => 760,
                                         'turning_space' => 1400, 'threshold_height' => 20, 'hardware_height' => 1300)
    f = failed_rules(bad)
    %w[Route\ clear\ width Turning\ space Door\ clear\ width Threshold\ height Door\ hardware\ height].each do |rule|
      assert_includes f, rule
    end
  end

  def test_sun_position_duhok_summer_solstice_noon
    r = calc('sun_position', 'month' => 6, 'day' => 21, 'hour' => 12, 'minute' => 10)[:result]
    # 90 - 36.867 + 23.44 = 76.57 deg; solar noon in Duhok is about 12:10 (UTC+3, 42.99E)
    assert_in_delta 76.5, r[:altitude_deg], 0.6
    assert_in_delta 180.0, r[:azimuth_deg], 6.0
    assert_match(/\A12:(0[5-9]|1[0-4])\z/, r[:solar_noon])
    assert_in_delta 23.44, r[:declination_deg], 0.1
  end

  def test_sun_position_winter_and_afternoon
    w = calc('sun_position', 'month' => 12, 'day' => 21, 'hour' => 12, 'minute' => 10)[:result]
    assert_in_delta 90 - 36.867 - 23.44, w[:altitude_deg], 0.6 # ~29.7 deg
    pm = calc('sun_position', 'month' => 6, 'day' => 21, 'hour' => 16, 'minute' => 0)[:result]
    assert_operator pm[:azimuth_deg], :>, 250 # afternoon sun in the west
    assert_operator pm[:altitude_deg], :>, 30
    assert_operator pm[:altitude_deg], :<, 50
    t = calc('sun_position', 'hours' => [8, 12, 16])[:result][:table]
    assert_equal 3, t.size
  end

  def test_overhang_south
    r = calc('overhang_design', 'facade_azimuth' => 180, 'window_height' => 1500, 'gap_above' => 300,
                                'summer_hours' => [12])[:result]
    # profile angle ~ 76.5 deg -> depth = 1800 / tan(76.5) ~ 430 mm
    assert_in_delta 430, r[:overhang_depth_mm], 40
    assert_operator r[:winter][:sunlit_fraction], :>, 0.9 # low winter sun gets under the overhang
  end

  def test_storey_height
    r = calc('storey_height', 'clear_height' => 2900, 'floor_buildup' => 80, 'slab' => 200, 'storeys' => 2,
                              'plinth' => 450, 'parapet' => 1000)[:result]
    assert_equal 3180, r[:floor_to_floor_mm]
    assert_equal 450 + 2 * 3180 + 1000, r[:building_height_above_ngl_mm]
  end

  def test_qto_room_finishes
    r = calc('qto_room_finishes', 'length' => 4000, 'width' => 3000, 'height' => 3000,
                                  'openings' => [{ 'type' => 'door', 'width' => 900, 'height' => 2100 }, [1500, 1200]],
                                  'floor_waste_pct' => 10)[:result]
    assert_in_delta 12.0, r[:floor_area_m2], 1e-9
    assert_in_delta 42.0, r[:wall_gross_m2], 1e-9
    assert_in_delta 1.89 + 1.8, r[:openings_m2], 1e-9
    assert_in_delta 42.0 - 3.69, r[:wall_net_m2], 1e-9
    floor = r[:rows].find { |x| x[:item].start_with?('Floor') }
    assert_in_delta 13.2, floor[:with_waste], 1e-9
    skirting = r[:rows].find { |x| x[:item] == 'Skirting' }
    assert_in_delta 14.0 - 0.9, skirting[:net], 1e-9
  end

  def test_qto_blockwork
    r = calc('qto_blockwork', 'length' => 10_000, 'height' => 3000, 'openings' => [[1000, 2000]])[:result]
    assert_in_delta 28.0, r[:wall_net_m2], 1e-9
    assert_in_delta 11.61, r[:blocks_per_m2], 0.01 # 1 / (0.41 x 0.21)
    assert_equal (28 * 11.614).ceil, r[:blocks]
  end

  def test_qto_rebar_weight
    r = calc('qto_rebar_weight', 'bars' => [{ 'mark' => 'a', 'diameter' => 12, 'length' => 10, 'count' => 1 },
                                            { 'mark' => 'b', 'diameter' => 18, 'length' => 1, 'count' => 10 }],
                                 'waste_pct' => 0)[:result]
    assert_in_delta 144.0 / 162 * 10 + 324.0 / 162 * 10, r[:total_kg], 0.01 # 8.89 + 20.0
  end

  def test_boq_rates_user_rates_only
    r = calc('boq_rates', 'items' => [{ 'item' => 'Concrete', 'unit' => 'm3', 'qty' => 10, 'rate' => 100 },
                                      { 'item' => 'Paint', 'unit' => 'm2', 'qty' => 50 }],
                          'contingency_pct' => 10)[:result]
    assert_in_delta 1000.0, r[:subtotal], 1e-9
    assert_in_delta 1100.0, r[:total], 1e-9
    assert_equal ['Paint'], r[:items_without_rate]
    refute r[:complete]
  end

  def test_offset_polygon_rectangle
    inner = MzoryArchitect::Planning.offset_polygon([[0, 0], [20_000, 0], [20_000, 30_000], [0, 30_000]],
                                                    [5000, 2000, 3000, 2000])
    assert_equal [[2000, 5000], [18_000, 5000], [18_000, 27_000], [2000, 27_000]], inner.map { |q| q.map(&:round) }
    # clockwise input gives the same inward result
    cw = MzoryArchitect::Planning.offset_polygon([[0, 0], [0, 10_000], [10_000, 10_000], [10_000, 0]], [1000] * 4)
    assert_in_delta 64e6, MzoryArchitect::Planning.signed_area(cw).abs, 1
  end

  # ---------------- builders ----------------

  def test_grid_lines_bounds_and_labels
    r = build('grid_lines', 'x_bays' => [4000, 5000], 'y_bays' => [3000], 'overrun' => 1000,
                            'bubble_diameter' => 600)
    b = r[:created].first[:bounds_mm]
    # X: from -1000 - 600 (bubble) to 9000 + 1000 + 600 ; Y: -1000 - 600 to 3000 + 1000 + 600
    assert_in_delta(-1600, b[:min][0], 1)
    assert_in_delta 10_600, b[:max][0], 1
    assert_in_delta(-1600, b[:min][1], 1)
    assert_in_delta 4600, b[:max][1], 1
    assert_equal({ '1' => 0, '2' => 4000, '3' => 9000 }, r[:data][:grid][:x])
    assert_equal({ 'A' => 0, 'B' => 3000 }, r[:data][:grid][:y])
    assert_equal 'Z02-Reference', r[:created].first[:tag]
  end

  def test_grid_labels_skip_i_and_o
    l = MzoryArchitect::PlanningDraw.labels('G', 4)
    assert_equal %w[G H J K], l
    assert_equal 'AA', MzoryArchitect::PlanningDraw.labels('A', 25).last
  end

  def test_room_block_size_and_warning
    r = build('room_block', 'name' => 'Bed 2', 'function' => 'bedroom', 'origin' => [1000, 2000, 0],
                            'length' => 4000, 'width' => 2000, 'height' => 3000)
    b = r[:created].first[:bounds_mm]
    assert_equal [1000.0, 2000.0, 0.0], b[:min]
    assert_equal [4000.0, 2000.0, 3000.0], b[:size]
    assert(r[:warnings].any? { |w| w.include?('Min. horizontal dimension') })
    ok = build('room_block', 'name' => 'Living', 'function' => 'living', 'length' => 6000, 'width' => 4500,
                             'volume' => false)
    assert_equal [6000.0, 4500.0, 20.0], ok[:created].first[:bounds_mm][:size]
    assert_empty ok[:warnings]
  end

  def test_program_blocks
    r = build('program_blocks', 'rooms' => [{ 'name' => 'Living', 'function' => 'living', 'area' => 24 },
                                            { 'name' => 'Bed', 'function' => 'bedroom', 'area' => 12 },
                                            { 'name' => 'Kitchen', 'function' => 'kitchen', 'length' => 4000, 'width' => 3000 }])
    assert_equal 3, r[:created].size
    assert_in_delta 48.0, r[:data][:net_area_m2], 0.6
  end

  def test_level_marker
    r = build('level_marker', 'position' => [0, 0, 0], 'storeys' => 2, 'floor_to_floor' => 3200, 'plinth' => 450)
    names = r[:data][:levels].map { |l| [l[:name], l[:z_mm]] }
    assert_equal [['NGL', -450], ['GF FFL', 0], ['FF FFL', 3200], ['Roof', 6400]], names
    b = r[:created].first[:bounds_mm]
    assert_in_delta(-450, b[:min][2], 1)
    assert_operator b[:max][2], :>=, 6400
    assert_equal '±0.00', MzoryArchitect::PlanningDraw.level_text(0)
    assert_equal '+3.20', MzoryArchitect::PlanningDraw.level_text(3200)
    assert_equal '-0.45', MzoryArchitect::PlanningDraw.level_text(-450)
  end

  def test_level_marker_planes
    r = build('level_marker', 'position' => [-2000, -2000, 0], 'planes' => true, 'plane_origin' => [0, 0, 0],
                              'plane_size' => [10_000, 8000], 'plinth' => 0)
    b = r[:created].first[:bounds_mm]
    assert_in_delta 10_000, b[:max][0], 1
    assert_in_delta 8000, b[:max][1], 1
  end

  def test_north_arrow_rotated
    r = build('north_arrow', 'origin' => [0, 0, 0], 'size' => 2000, 'north_angle' => 90)
    b = r[:created].first[:bounds_mm]
    # rotated 90 deg clockwise: the 'N' text side now points to +X; circle radius 1000
    assert_in_delta 2000, b[:size][0], 5
    assert_in_delta 2000, b[:size][1], 5
  end

  def test_plot_boundary
    r = build('plot_boundary', 'points' => [[0, 0], [20_000, 0], [20_000, 30_000], [0, 30_000]],
                               'setbacks' => [5000, 2000, 3000, 2000], 'max_coverage' => 60, 'max_far' => 1.5)
    d = r[:data]
    assert_in_delta 600.0, d[:plot_area_m2], 1e-6
    assert_in_delta 16.0 * 22.0, d[:buildable_area_m2], 1e-6
    assert_in_delta 352.0, d[:max_footprint_m2], 1e-6 # buildable 352 < 60% x 600 = 360
    assert_in_delta 900.0, d[:max_gross_floor_area_m2], 1e-6
    assert_equal 3, d[:storeys_to_reach_far]
    b = r[:created].first[:bounds_mm]
    assert_equal [20_000.0, 30_000.0], b[:size].first(2)
    assert(r[:warnings].any? { |w| w.include?('Duhok') })
    assert_raises(ArgumentError) do
      build('plot_boundary', 'points' => [[0, 0], [5000, 0], [5000, 5000], [0, 5000]], 'setback' => 3000)
    end
  end

  def test_dimension_chain
    r = build('dimension_chain', 'points' => [[0, 0, 0], [1200, 0, 0], [3000, 0, 0]])
    assert_equal [1200, 1800], r[:data][:segments_mm]
    assert_equal 3000, r[:data][:overall_mm]
    assert_equal 'Z01-Annotation', r[:created].first[:tag]
  end

  def test_presentation_scenes
    build('generic_box', 'size' => [10_000, 8000, 6000])
    r = build('presentation_scenes', 'scenes' => %w[aerial_sw elev_south street_sw], 'prefix' => 'V1 ')
    assert_equal ['V1 Aerial SW', 'V1 Elevation South', 'V1 Street view SW'], r[:data][:scenes]
    assert_equal 3, Sketchup.active_model.pages.size
    assert_raises(ArgumentError) { build('presentation_scenes', 'scenes' => ['nope']) }
  end
end
