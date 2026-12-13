# frozen_string_literal: true

require_relative 'test_helper'

# Structure domain: foundations, frame, stairs, roofs (calculators checked by hand).
class TestStructure < Minitest::Test
  include MockHelpers

  def setup
    fresh_model
  end

  def bounds(r, i = 0)
    r[:created][i][:bounds_mm]
  end

  # ------------------------------------------------------------------ calculators

  def test_bar_mass_d2_over_162
    r = calc('rebar_schedule', 'items' => [[16, 1000, 1], [12, 2000, 3]])
    assert_in_delta 256 / 162.0, r[:result][:rows][0][:kg], 0.01
    assert_in_delta 144 / 162.0 * 6, r[:result][:rows][1][:kg], 0.01
    assert_in_delta 1.580 + 5.333, r[:result][:total_kg], 0.01
  end

  def test_footing_size_by_hand
    # A = 800 * 1.10 / 150 = 5.867 m2 -> sqrt = 2.422 m -> 2450 mm
    r = calc('footing_size', 'service_load_kn' => 800, 'allowable_bearing_kpa' => 150)
    assert_equal 2450, r[:result][:length]
    assert_equal 2450, r[:result][:width]
    assert_operator r[:result][:bearing_pressure_kpa], :<=, 150
    assert_operator r[:result][:depth] - 75 - 16, :>=, 150 # ACI 318-19 §13.3.1.2
    assert(r[:checks].all? { |c| c[:ok] }, r[:checks].reject { |c| c[:ok] }.inspect)
  end

  def test_footing_rectangular_aspect
    r = calc('footing_size', 'service_load_kn' => 1000, 'allowable_bearing_kpa' => 200, 'shape' => 'rectangular',
                             'aspect' => 2.0)
    area = r[:result][:length] * r[:result][:width] / 1e6
    assert_operator area, :>=, 1000 * 1.1 / 200.0
    assert_operator r[:result][:length], :>, r[:result][:width]
  end

  def test_slab_thickness_tables
    assert_equal 200.0, calc('slab_thickness', 'span' => 4000, 'support' => 'simply_supported')[:result][:min_thickness]
    assert_equal 150.0, calc('slab_thickness', 'span' => 4200, 'support' => 'both_ends_continuous')[:result][:min_thickness]
    flat = calc('slab_thickness', 'span' => 6000, 'system' => 'two_way_flat', 'panel' => 'interior')
    assert_in_delta 6000 / 33.0, flat[:result][:min_thickness], 0.1
    assert_equal 190, flat[:result][:rounded]
    small = calc('slab_thickness', 'span' => 3000, 'system' => 'two_way_flat', 'panel' => 'interior')
    assert_equal 125.0, small[:result][:min_thickness] # absolute minimum without drop panels
    beams = calc('slab_thickness', 'span' => 5000, 'system' => 'two_way_beams', 'alpha_fm' => 3, 'beta' => 1.0)
    assert_in_delta 5000 * (0.8 + 0.3) / 45.0, beams[:result][:min_thickness], 0.1
  end

  def test_beam_depth_table
    r = calc('beam_depth', 'span' => 5000, 'support' => 'simply_supported')
    assert_in_delta 312.5, r[:result][:min_depth], 0.1
    assert_equal 350, r[:result][:depth]
    assert_equal 300, calc('beam_depth', 'span' => 2000, 'support' => 'cantilever')[:result][:depth]
  end

  def test_column_size
    r = calc('column_size', 'service_load_kn' => 1200)
    assert_operator r[:result][:size][0], :>=, 300
    assert_operator r[:result][:bars], :>=, 4
  end

  def test_stair_design_residential
    r = calc('stair_design', 'floor_to_floor' => 3200)
    res = r[:result]
    assert_equal 19, res[:risers]
    assert_in_delta 3200 / 19.0, res[:riser], 0.1
    assert_equal 295.0, res[:going]
    assert_in_delta 19 * res[:riser], 3200, 1.0
    assert(r[:checks].all? { |c| c[:ok] }, r[:checks].reject { |c| c[:ok] }.inspect)
    blondel = r[:checks].find { |c| c[:rule].start_with?('Blondel') }
    assert_operator blondel[:value], :>=, 600
    assert_operator blondel[:value], :<=, 650
  end

  def test_stair_design_flags_high_riser
    r = calc('stair_design', 'floor_to_floor' => 3200, 'risers' => 15)
    riser = r[:checks].find { |c| c[:rule] == 'Riser height' }
    assert_in_delta 213.3, riser[:value], 0.1
    refute riser[:ok], 'a 213 mm riser must fail IRC 2021 R311.7.5.1 (196 mm)'
    assert_equal 'IRC 2021 R311.7.5.1', riser[:source]
  end

  def test_stair_design_commercial_and_flight_split
    r = calc('stair_design', 'floor_to_floor' => 3600, 'building_type' => 'commercial')
    assert_operator r[:result][:riser], :<=, 178
    assert_operator r[:result][:going], :>=, 279
    tall = calc('stair_design', 'floor_to_floor' => 4500)
    assert_equal 2, tall[:result][:flights] # > 3835 mm needs a landing (IRC R311.7.3)
    narrow = calc('stair_design', 'floor_to_floor' => 3000, 'width' => 800)
    refute narrow[:checks].find { |c| c[:rule] == 'Clear width' }[:ok]
  end

  def test_roof_falls
    r = calc('roof_falls', 'drainage_length' => 6000, 'slope_pct' => 2, 'min_thickness' => 40)
    assert_in_delta 120.0, r[:result][:rise], 0.01
    assert_in_delta 160.0, r[:result][:max_thickness], 0.01
    refute calc('roof_falls', 'slope_pct' => 1.0)[:checks].first[:ok]
  end

  # ------------------------------------------------------------------ foundations

  def test_isolated_footing_dimensions
    r = build('isolated_footing', 'origin' => [0, 0, -1500], 'length' => 1800, 'depth' => 500,
                                  'show_rebar' => false, 'neck_top_z' => -300)
    b = bounds(r)
    assert_in_delta 2000.0, b[:size][0], 0.5 # 1800 + 2 x 100 blinding projection
    assert_in_delta 2000.0, b[:size][1], 0.5
    assert_in_delta(-1600.0, b[:min][2], 0.5) # 100 mm blinding under founding level
    assert_in_delta(-300.0, b[:max][2], 0.5)  # neck top
    assert_equal [1800, 1800, 500], r[:data][:size].map(&:round)
    assert_in_delta 1.62, r[:data][:concrete_m3], 0.001
  end

  def test_isolated_footing_rebar_and_styles
    %w[plain stepped sloped].each do |st|
      fresh_model
      r = build('isolated_footing', 'style' => st, 'excavation' => true)
      assert_equal :committed, Sketchup.active_model.operations.last[1]
      assert_operator r[:data][:rebar_kg], :>, 20
      # starter bars rise a lap length (50 x 16 = 800 mm) above the neck top
      assert_operator bounds(r)[:max][2], :>, -300 + 790
    end
  end

  def test_footing_auto_sized_from_load
    r = build('isolated_footing', 'service_load_kn' => 800, 'bearing_kpa' => 150, 'show_rebar' => false)
    assert_equal 2450, r[:data][:size][0].round
  end

  def test_strip_footing_open_and_closed
    r = build('strip_footing', 'path' => [[0, 0], [6000, 0], [6000, 4000]], 'show_rebar' => false,
                               'stem' => 'none', 'blinding' => 0)
    b = bounds(r)
    assert_in_delta 6400.0, b[:size][0], 1.0 # half width beyond each end/corner
    assert_in_delta 4400.0, b[:size][1], 1.0
    assert_in_delta 10.0, r[:data][:length_m], 0.01
    rc = build('strip_footing', 'path' => [[0, 0], [8000, 0], [8000, 6000], [0, 6000]], 'closed' => true)
    assert_in_delta 28.0, rc[:data][:length_m], 0.01
    assert_operator rc[:data][:rebar_kg], :>, 0
  end

  def test_raft_area_and_layers
    r = build('raft_foundation', 'length' => 12_000, 'width' => 10_000, 'show_rebar' => false)
    assert_in_delta 120.0, r[:data][:area_m2], 0.01
    b = bounds(r)
    assert_in_delta(-150.0, b[:max][2], 0.5)
    # raft 500 + edge 300 + DPM 2 + blinding 100 below the top
    assert_in_delta(-150 - 500 - 300 - 2 - 100, b[:min][2], 0.5)
    poly = build('raft_foundation', 'points' => [[0, 0], [8000, 0], [8000, 5000], [4000, 9000], [0, 5000]])
    assert_operator poly[:data][:rebar_kg], :>, 100
  end

  def test_tie_beam_and_grid
    r = build('tie_beam', 'start' => [0, 0], 'end' => [5000, 0], 'trim_start' => 250, 'trim_end' => 250)
    assert_equal 4500, r[:data][:length]
    assert_in_delta 4.5 * 0.25 * 0.5, r[:data][:concrete_m3], 0.001
    fresh_model
    g = build('foundation_grid')
    assert_equal 9, g[:data][:footings].size
    assert_equal 12, g[:data][:tie_beams].size
    assert_equal 21, g[:created].size
  end

  # ------------------------------------------------------------------ frame

  def test_column_rect_and_circular
    r = build('column', 'size' => [300, 400], 'height' => 3000, 'show_rebar' => true)
    s = bounds(r)[:size]
    assert_in_delta 300.0, s[0], 0.5
    assert_in_delta 400.0, s[1], 0.5
    assert_in_delta 3000.0, s[2], 0.5
    c = build('column', 'shape' => 'circular', 'diameter' => 450, 'show_rebar' => true)
    assert_in_delta 450.0, bounds(c)[:size][0], 1.0
  end

  def test_beam_auto_depth
    r = build('beam', 'start' => [0, 0], 'end' => [5000, 0], 'top_z' => 3200, 'support' => 'simply_supported',
                      'show_rebar' => true)
    b = bounds(r)
    assert_in_delta 3200.0, b[:max][2], 0.5
    assert_in_delta 3200.0 - 350, b[:min][2], 0.5 # 5000/16 -> 350 mm
  end

  def test_slab_with_opening
    r = build('slab', 'length' => 6000, 'width' => 5000, 'top_z' => 3200, 'thickness' => 150,
                      'openings' => [[1000, 1000, 1000, 2500]], 'show_rebar' => true)
    assert_in_delta 27.5, r[:data][:area_m2], 0.01
    b = bounds(r)
    assert_in_delta 3050.0, b[:min][2], 0.5
    assert_in_delta 3200.0, b[:max][2], 0.5
    auto = build('slab', 'thickness' => 0, 'system' => 'one_way', 'length' => 4200, 'width' => 8000)
    assert_equal 150, auto[:data][:thickness]
  end

  def test_ground_floor_slab_layers
    r = build('ground_floor_slab')
    b = bounds(r)
    assert_in_delta(-100.0, b[:max][2], 0.5)
    assert_in_delta(-100 - 120 - 2 - 50 - 200, b[:min][2], 0.5)
  end

  # ------------------------------------------------------------------ stairs

  def test_straight_stair_total_rise
    r = build('staircase', 'layout' => 'straight', 'floor_to_floor' => 3200, 'width' => 1000,
                           'finish' => 'none', 'balustrade' => 'none')
    d = r[:data][:design]
    assert_equal 19, d[:risers]
    assert_in_delta 3200.0, d[:risers] * d[:riser], 1.0
    b = bounds(r)
    assert_in_delta 3200.0, b[:max][2], 0.5           # top step = upper floor
    assert_in_delta 18 * 295.0, b[:size][0], 0.5       # 18 goings
    assert_in_delta 1000.0, b[:size][1], 0.5
  end

  def test_u_and_l_stairs_with_balustrades
    %w[modern_bars modern_glass classical].each do |bal|
      %w[u_shaped l_shaped].each do |lay|
        %w[left right].each do |turn|
          fresh_model
          r = build('staircase', 'layout' => lay, 'turn' => turn, 'balustrade' => bal)
          assert_equal :committed, Sketchup.active_model.operations.last[1], "#{lay} #{turn} #{bal}"
          assert_equal [10, 9], r[:data][:design][:risers_per_flight]
          assert_operator r[:data][:balusters], :>, 0 unless bal == 'modern_glass'
          assert_operator bounds(r)[:max][2], :>, 3200 # handrail/newel above the top landing
        end
      end
    end
  end

  def test_staircase_warns_on_steep_riser
    r = build('staircase', 'layout' => 'straight', 'risers' => 15, 'balustrade' => 'none')
    assert(r[:warnings].any? { |w| w.include?('Riser height') }, r[:warnings].inspect)
  end

  def test_spiral_stair
    r = build('spiral_staircase', 'floor_to_floor' => 2900, 'diameter' => 1800)
    assert_equal 14, r[:data][:risers]
    assert(r[:data][:checks].find { |c| c[:rule] == 'Clear width' }[:ok])
  end

  # ------------------------------------------------------------------ roofs

  def test_flat_roof_levels
    r = build('flat_roof', 'length' => 12_000, 'width' => 10_000, 'slab_top_z' => 3200)
    # region inside parapet (200) + upstand (4): 10000 - 408 = 9592 mm drainage length
    hmax = 40 + 0.02 * 9592
    assert_equal (3200 + hmax + 4 + 50 + 30 + 25).round, r[:data][:finished_level_high]
    assert_equal 3200 + 40 + 109, r[:data][:finished_level_low]
    assert_operator r[:data][:drains], :>=, 1
    fw = build('flat_roof', 'fall_direction' => 'four_way', 'drain_type' => 'outlet', 'include_slab' => true,
                            'system' => 'conventional', 'finish' => 'gravel')
    assert_equal 1, fw[:data][:drains]
  end

  def test_pitched_roofs
    g = build('pitched_roof', 'type' => 'gable', 'length' => 10_000, 'width' => 8000, 'pitch' => 30)
    assert_in_delta 8000 / 2.0 * Math.tan(Math::PI / 6), g[:data][:rise], 1.0
    assert_operator bounds(g)[:max][2], :>, 3200 + 2309
    fresh_model
    h = build('pitched_roof', 'type' => 'hip', 'length' => 8000, 'width' => 8000, 'structure' => 'timber_rafters')
    assert_operator h[:data][:rafters], :>, 20
    fresh_model
    y = build('pitched_roof', 'length' => 6000, 'width' => 12_000, 'structure' => 'timber_rafters')
    b = bounds(y)
    assert_operator b[:size][1], :>, 12_000 # ridge along Y, verges beyond the walls
    assert_in_delta 3000 * Math.tan(Math::PI / 6), y[:data][:rise], 1.0
  end
end
