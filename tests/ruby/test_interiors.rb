# frozen_string_literal: true

require_relative 'test_helper'

# Interiors domain: kitchens, bathrooms, furniture, floors and ceilings.
class TestInteriors < Minitest::Test
  include MockHelpers

  def setup
    fresh_model
  end

  # ---------------- helpers -------------------------------------------------

  def top_groups
    Sketchup.active_model.active_entities.grep(Sketchup::Group)
  end

  # Depth-first search for sub-groups whose name starts with prefix.
  def find_all(ents, prefix, out = [])
    ents.grep(Sketchup::Group).each do |g|
      out << g if g.name.start_with?(prefix)
      find_all(g.entities, prefix, out)
    end
    out
  end

  # Bounds (mm) of a sub-group drawn directly in an untransformed top group.
  def mm_bounds(g)
    b = g.bounds
    { min: [b.min.x, b.min.y, b.min.z].map { |v| (v * 25.4).round(1) },
      max: [b.max.x, b.max.y, b.max.z].map { |v| (v * 25.4).round(1) } }
  end

  # ---------------- kitchen ---------------------------------------------------

  def test_kitchen_run_standard_heights_and_depths
    r = build('kitchen_run', 'modules' => ['drawer:600', 'sink:800', 'dishwasher:600', 'base:600', 'cooktop:600',
                                            'drawer:600'], 'end_panels' => 'none')
    assert_empty r[:warnings], r[:warnings].inspect
    run = top_groups.first
    top = find_all(run.entities, 'Countertop').first
    b = mm_bounds(top)
    assert_in_delta 900.0, b[:max][2], 0.1, 'worktop at 900 mm'
    assert_in_delta 870.0, b[:min][2], 0.1, 'plinth + carcass = 870 mm under a 30 mm top'
    edge = mm_bounds(find_all(run.entities, 'Countertop eased front edge').first)
    assert_in_delta 625.0, edge[:max][1], 0.1, '600 deep units + 25 mm overhang (eased nosing is the front 10 mm)'
    assert_in_delta 615.0, b[:max][1], 0.1
    assert_in_delta 3800.0, b[:max][0] - b[:min][0], 0.1

    carc = find_all(run.entities, 'Carcass drawer').first
    cb = mm_bounds(carc)
    assert_in_delta 150.0, cb[:min][2], 0.1, 'carcass sits on a 150 plinth'
    assert_in_delta 720.0, cb[:max][2] - cb[:min][2], 0.1, 'EU 720 mm carcass'
    assert_in_delta 580.0, cb[:max][1], 0.1

    door = find_all(run.entities, 'Door leaf').first
    db = mm_bounds(door)
    assert_in_delta 600.0, db[:max][1], 0.1, 'front face of doors at 600'
    assert_in_delta 19.0, db[:max][1] - db[:min][1], 0.1, '19 mm fronts'
    assert_in_delta 867.0, db[:max][2], 0.1, '3 mm reveal under the worktop'

    plinth = find_all(run.entities, 'Plinth (toe').first
    assert_in_delta 540.0, mm_bounds(plinth)[:max][1], 0.1, 'toe-kick recessed 60 mm'

    wall = find_all(run.entities, 'Wall carcass').first
    wb = mm_bounds(wall)
    assert_in_delta 1450.0, wb[:min][2], 0.1, 'wall units 550 above the worktop'
    assert_operator wb[:min][2] - 900, :>=, 500
    assert_operator wb[:min][2] - 900, :<=, 600
    assert_in_delta 2170.0, wb[:max][2], 0.1
    refute_empty find_all(run.entities, 'Gas hob')
    refute_empty find_all(run.entities, 'Cooker hood chimney')
    refute_empty find_all(run.entities, 'Undermount sink')
    refute_empty find_all(run.entities, 'Faucet')
  end

  def test_kitchen_run_warns_on_short_sink_landing
    r = build('kitchen_run', 'modules' => ['fridge_tower:600', 'sink:800', 'base:300', 'cooktop:600', 'drawer:400'])
    assert(r[:warnings].any? { |w| w.include?('Sink landing') }, r[:warnings].inspect)
  end

  def test_kitchen_layout_l_corner_and_triangle
    r = build('kitchen_layout', 'shape' => 'l', 'room' => [4000, 3200])
    assert_empty r[:warnings], r[:warnings].inspect
    assert(r[:notes].any? { |n| n.include?('Work triangle') })
    parent = top_groups.first
    names = parent.entities.grep(Sketchup::Group).map(&:name)
    assert(names.any? { |n| n.start_with?('Run A') })
    assert(names.any? { |n| n.start_with?('Run B') })
    refute_empty find_all(parent.entities, 'Blind corner panel')
  end

  def test_kitchen_layout_u_and_galley
    r = build('kitchen_layout', 'shape' => 'u', 'room' => [3600, 3800], 'run_a' => ['sink:800'],
                                'run_b' => ['cooktop:900'], 'run_c' => ['fridge_tower:600'])
    assert_equal 1, r[:created].size
    fresh_model
    r = build('kitchen_layout', 'shape' => 'galley', 'room' => [3000, 2000])
    assert(r[:warnings].any? { |w| w.include?('Galley aisle') }, 'aisle 800 < 1067 must warn')
  end

  def test_kitchen_island_and_appliances
    r = build('kitchen_island', 'length' => 2400)
    assert_empty r[:warnings]
    isl = top_groups.first
    assert_equal 4, find_all(isl.entities, 'Bar stool').size
    %w[fridge oven microwave cooktop hood sink dishwasher].each do |t|
      fresh_model
      r = build('kitchen_appliance', 'type' => t)
      refute_empty r[:created], t
    end
  end

  def test_work_triangle_calculator
    r = calc('kitchen_work_triangle', 'sink' => [0, 0], 'cooktop' => [1500, 0], 'fridge' => [1500, 2000])
    assert_equal 1500, r[:result][:legs_mm][:sink_cooktop]
    assert_equal 2000, r[:result][:legs_mm][:cooktop_fridge]
    assert_equal 2500, r[:result][:legs_mm][:fridge_sink]
    assert_equal 6000, r[:result][:total_mm]
    assert r[:result][:ok]
    bad = calc('kitchen_work_triangle', 'sink' => [0, 0], 'cooktop' => [1000, 0], 'fridge' => [4000, 3000],
                                        'aisle_width' => 1000)
    refute bad[:result][:ok]
    assert(bad[:checks].any? { |c| c[:rule].include?('sink_cooktop') && !c[:ok] }, 'leg 1000 < 1219')
    assert(bad[:checks].any? { |c| c[:rule].include?('Work aisle') && !c[:ok] }, 'aisle 1000 < 1067')
  end

  def test_kitchen_layout_check_landings
    ok = calc('kitchen_layout_check', 'modules' => ['drawer:600', 'sink:800', 'dishwasher:600', 'base:600',
                                                    'cooktop:600', 'drawer:600'], 'other_runs_frontage' => 1000)
    assert ok[:result][:ok], ok[:checks].reject { |c| c[:ok] }.inspect
    assert_equal 3800, ok[:result][:run_length_mm]
    bad = calc('kitchen_layout_check', 'modules' => ['tall:600', 'sink:800', 'base:300', 'tall:600'])
    small = bad[:checks].find { |c| c[:rule] == 'Sink landing (larger side)' }
    assert_equal 300, small[:value]
    refute small[:ok]
  end

  # ---------------- bathroom -------------------------------------------------

  def test_bathroom_clearance_irc_pass_and_fail
    ok = calc('bathroom_clearance_check', 'wc_to_side_left' => 450, 'wc_to_side_right' => 400,
                                          'wc_front_clear' => 600, 'shower_size' => [800, 800])
    assert ok[:result][:ok], ok[:checks].reject { |c| c[:ok] }.inspect
    bad = calc('bathroom_clearance_check', 'wc_to_side_left' => 300, 'wc_front_clear' => 450,
                                           'shower_size' => [700, 900])
    refute bad[:result][:ok]
    fails = bad[:checks].reject { |c| c[:ok] }.map { |c| c[:rule] }
    assert_includes fails, 'WC centreline to side (min of both)'
    assert_includes fails, 'Clear space in front of WC'
    assert_includes fails, 'Shower min. dimension'
  end

  def test_bathroom_clearance_ada
    r = calc('bathroom_clearance_check', 'mode' => 'ada', 'wc_to_side_left' => 450, 'wc_to_side_right' => 1100,
                                         'wc_front_clear' => 800, 'wc_seat_height' => 450, 'basin_rim_height' => 860,
                                         'shower_size' => [915, 915], 'room_size' => [2600, 2200])
    assert r[:result][:ok], r[:checks].reject { |c| c[:ok] }.inspect
    r2 = calc('bathroom_clearance_check', 'mode' => 'ada', 'basin_rim_height' => 900)
    refute r2[:checks].find { |c| c[:rule] == 'Basin rim height' }[:ok]
  end

  def test_bathroom_room_layout_is_compliant
    r = build('bathroom_room', 'room' => [2700, 1900])
    assert_empty r[:warnings], r[:warnings].inspect
    room = top_groups.first
    %w[Shower WC Vanity Towel].each { |n| refute_empty find_all(room.entities, n), n }
    tiles = find_all(room.entities, 'North feature wall').first
    assert_in_delta 2400.0, mm_bounds(tiles)[:max][2], 0.1
  end

  def test_bathroom_room_too_tight_warns
    r = build('bathroom_room', 'room' => [2000, 1300])
    refute_empty r[:warnings]
  end

  def test_fixtures_build
    %w[wall_hung floor].each do |t|
      fresh_model
      r = build('toilet', 'type' => t, 'cistern' => 'close_coupled')
      assert(r[:notes].first.include?('381'))
    end
    fresh_model
    build('basin_vanity', 'width' => 1400, 'double' => true)
    assert_equal 2, find_all(top_groups.first.entities, 'Vessel basin').size
    fresh_model
    r = build('shower', 'width' => 700, 'depth' => 700)
    assert(r[:warnings].any? { |w| w.include?('P2708.1') })
    fresh_model
    build('bathtub', 'type' => 'freestanding')
    build('towel_rail')
    assert_equal 2, top_groups.size
  end

  # ---------------- calculators: tiles, ceilings, furniture ----------------------

  def test_tile_quantities_by_hand
    # 4.0 x 3.0 = 12 m2; 600x600, no joint: 12 / 0.36 = 33.33 x 1.10 = 36.67 -> 37 tiles; 4/box -> 10 boxes
    r = calc('tile_quantities', 'length' => 4000, 'width' => 3000, 'tile' => [600, 600], 'joint' => 0)
    assert_equal 12.0, r[:result][:net_area_m2]
    assert_equal 37, r[:result][:tiles]
    assert_equal 4, r[:result][:per_box]
    assert_equal 10, r[:result][:boxes]
    d = calc('tile_quantities', 'area_m2' => 10, 'tile' => [300, 600], 'joint' => 0, 'pattern' => 'herringbone')
    # 10 / 0.18 = 55.56 x 1.15 = 63.9 -> 64
    assert_equal 64, d[:result][:tiles]
  end

  def test_ceiling_drop_guide
    ok = calc('ceiling_drop_guide')
    assert(ok[:checks].all? { |c| c[:ok] }, ok[:checks].reject { |c| c[:ok] }.inspect)
    bad = calc('ceiling_drop_guide', 'slab_height' => 3000, 'field_height' => 2960, 'band_height' => 2100)
    fails = bad[:checks].reject { |c| c[:ok] }.map { |c| c[:rule] }
    assert_includes fails, 'Plenum above main field for downlights'
    assert_includes fails, 'Clear height under lowest ceiling'
  end

  def test_furniture_clearances
    r = calc('furniture_clearances', 'values' => { 'walkway' => 700, 'bed_side' => 650 })
    refute r[:result][:ok]
    assert_equal false, r[:checks].find { |c| c[:rule] == 'walkway' }[:ok]
    assert_equal true, r[:checks].find { |c| c[:rule] == 'bed_side' }[:ok]
  end

  # ---------------- furniture & finishes -----------------------------------------

  def test_bed_mattress_matches_size
    build('bed', 'size' => 'king')
    m = find_all(top_groups.first.entities, 'Mattress').first
    b = mm_bounds(m)
    assert_in_delta 1800.0, b[:max][0] - b[:min][0], 0.5
    assert_in_delta 2000.0, b[:max][1] - b[:min][1], 0.5
    assert_equal 2, find_all(top_groups.first.entities, 'Nightstand').count { |g| g.name == 'Nightstand' }
  end

  def test_sofa_and_dining_set
    build('sofa', 'type' => '3_seat')
    assert_equal 3, find_all(top_groups.first.entities, 'Seat cushion').size
    fresh_model
    build('dining_set', 'chairs' => 6)
    set = top_groups.first
    assert_equal 6, set.entities.grep(Sketchup::ComponentInstance).size
  end

  def test_floor_finish_with_border_and_door_gap
    r = build('floor_finish', 'points' => [[0, 0], [4000, 0], [4000, 3500], [0, 3500]], 'border_width' => 150,
                              'door_gaps' => [[1000, 0, 900]])
    floor = r[:created].find { |c| c[:name].start_with?('Floor finish') }
    assert_equal [0.0, 0.0, -20.0], floor[:bounds_mm][:min]
    assert_equal 20.0, floor[:bounds_mm][:size][2]
    assert(r[:created].any? { |c| c[:name].start_with?('Skirting') })
    assert(r[:notes].any? { |n| n.include?('14.0 m2') })
  end

  def test_polygon_helpers
    sq = [[0, 0], [4000, 0], [4000, 3000], [0, 3000]]
    assert_equal [[600.0, 600.0], [3400.0, 600.0], [3400.0, 2400.0], [600.0, 2400.0]], MzoryArchitect::Interiors.inset(sq, 600)
    runs = MzoryArchitect::Interiors.loop_runs(sq.reverse, [[13_000, 13_800]])
    assert_equal 1, runs.size
    assert_raises(ArgumentError) { MzoryArchitect::Interiors.inset(sq, 2000) }
  end

  # ---------------- ceilings -----------------------------------------------------

  def test_gypsum_cove_ceiling_levels
    r = build('gypsum_ceiling', 'style' => 'cove', 'field_height' => 3000, 'band_height' => 2750, 'band_width' => 600)
    assert_empty r[:warnings], r[:warnings].inspect
    c = top_groups.first
    band = mm_bounds(find_all(c.entities, 'Perimeter band').first)
    assert_in_delta 2750.0, band[:min][2], 0.1
    assert_in_delta 2880.0, band[:max][2], 0.1, 'fascia = 3000 - 2750 - 120 opening = 130'
    field = mm_bounds(find_all(c.entities, 'Central field').first)
    assert_in_delta 3000.0, field[:min][2], 0.1
    assert_in_delta 450.0, field[:min][0], 0.1, 'field overhangs the cove by 150 (600 - 150)'
    refute_empty find_all(c.entities, 'LED strip')
    refute_empty find_all(c.entities, 'Shadow-gap trim')
    assert_operator c.entities.grep(Sketchup::ComponentInstance).size, :>, 4
  end

  def test_gypsum_ceiling_rejects_impossible_cove_and_warns_low_plenum
    assert_raises(ArgumentError) { build('gypsum_ceiling', 'field_height' => 2800, 'band_height' => 2700) }
    r = build('gypsum_ceiling', 'style' => 'flat', 'field_height' => 3200, 'slab_height' => 3250)
    assert(r[:warnings].any? { |w| w.include?('Plenum') }, r[:warnings].inspect)
  end

  def test_coffered_and_cornice
    r = build('coffered_ceiling', 'size' => [4800, 3600], 'bay' => 1200)
    assert(r[:notes].first.start_with?('4 x 3 coffers'))
    r = build('ceiling_cornice', 'profile' => 'cove')
    assert(r[:created].first[:name].include?('16.6 m'))
  end
end
