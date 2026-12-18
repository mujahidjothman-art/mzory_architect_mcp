# frozen_string_literal: true

require_relative 'test_helper'

# Envelope domain: walls, doors & windows, facade elements and their calculators.
class TestEnvelope < Minitest::Test
  include MockHelpers

  EM = MzoryArchitect::EnvelopeMath

  def setup
    fresh_model
  end

  # -------- helpers ----------------------------------------------------
  def top_groups
    Sketchup.active_model.active_entities.grep(Sketchup::Group)
  end

  def find_group(name_start, ents = Sketchup.active_model.active_entities)
    ents.grep(Sketchup::Group).find { |g| g.name.start_with?(name_start) }
  end

  def groups_named(name_start, ents)
    ents.grep(Sketchup::Group).select { |g| g.name.start_with?(name_start) }
  end

  def size_mm(entity)
    b = entity.bounds
    [mm_of(b.width).round(1), mm_of(b.height).round(1), mm_of(b.depth).round(1)]
  end

  def local_size_mm(group)
    b = group.entities.mock_bounds
    [mm_of(b.width).round(1), mm_of(b.height).round(1), mm_of(b.depth).round(1)]
  end

  # -------- pure maths -------------------------------------------------
  def test_region_loops_door_notch_and_window_hole
    loops = EM.region_loops(0, 5000, 0, 3000, [[1000, 900, 1200, 1500], [3000, 0, 900, 2100]])
    faces = EM.faces_from_loops(loops)
    assert_equal 1, faces.size, 'one solid wall face'
    outer, holes = faces.first
    assert_equal 8, outer.size, 'door notch makes an 8-point outline'
    assert_equal 1, holes.size, 'window is an inner hole'
    assert_in_delta 15.0 - 1.8 - 1.89, EM.region_area(0, 5000, 0, 3000, [[1000, 900, 1200, 1500], [3000, 0, 900, 2100]]) / 1e6, 1e-9
  end

  def test_region_full_height_opening_splits_wall
    faces = EM.faces_from_loops(EM.region_loops(0, 5000, 0, 3000, [[2000, 0, 900, 3000]]))
    assert_equal 2, faces.size
  end

  def test_region_lintel_merges_with_opening
    loops = EM.region_loops(0, 5000, 0, 3000, [[1000, 900, 1200, 1500], [850, 2400, 1500, 200]])
    _, holes = EM.faces_from_loops(loops).first
    assert_equal 1, holes.size
    assert_equal 8, holes.first.size, 'T-shaped hole = opening + lintel'
  end

  def test_mitre_offsets_right_angle
    # left turn at (5000,0); band 50 mm outside the line extends A by 50, B starts 50 earlier
    assert_equal [5050.0, -50.0], EM.mitre_offsets([0, 0], [5000, 0], [5000, 4000], -50).map { |v| v.round(3) }
    assert_equal [4900.0, 100.0], EM.mitre_offsets([0, 0], [5000, 0], [5000, 4000], 100).map { |v| v.round(3) }
  end

  # -------- calculators --------------------------------------------------
  def test_u_value_plastered_hollow_block_by_hand
    r = calc('wall_u_value')
    # 0.13 + 0.04 + 20/1000/1.0 + 0.20 + 15/1000/0.40 = 0.4275
    assert_in_delta 0.4275, r[:result][:r_total], 0.001
    assert_in_delta 1 / 0.4275, r[:result][:u_value], 0.002
  end

  def test_u_value_with_insulation_and_target
    layers = [{ 'material' => 'cement_plaster', 'thickness' => 10 },
              { 'material' => 'xps', 'thickness' => 50 },
              { 'material' => 'block_hollow_200', 'thickness' => 200 },
              { 'material' => 'gypsum_plaster', 'thickness' => 15 }]
    r = calc('wall_u_value', 'layers' => layers, 'target_u' => 0.6)
    rt = 0.13 + 0.04 + 0.01 + 0.05 / 0.034 + 0.20 + 0.0375
    assert_in_delta rt, r[:result][:r_total], 0.002
    assert_in_delta 1 / rt, r[:result][:u_value], 0.002
    assert r[:checks].first[:ok]
    e = assert_raises(ArgumentError) { calc('wall_u_value', 'layers' => [{ 'material' => 'unobtainium', 'thickness' => 10 }]) }
    assert_match(/lambda/, e.message)
  end

  def test_masonry_quantities_by_hand
    r = calc('masonry_quantities', 'length' => 5000, 'height' => 3000, 'openings' => [[1200, 1500]])[:result]
    assert_in_delta 13.2, r[:net_m2], 0.001
    assert_in_delta 0.3, r[:lintel_face_m2], 0.001 # (1200 + 2x150) x 200
    assert_in_delta 1e6 / (410 * 210), r[:blocks_per_m2], 0.01
    blocks = 12.9 * 1e6 / (410 * 210)
    assert_equal blocks.ceil, r[:blocks]
    assert_equal (blocks * 1.05).ceil, r[:blocks_with_waste]
    assert_in_delta 13.2 * 2 + (2 * 1500 + 1200) * 200 / 1e6, r[:plaster_m2], 0.01
  end

  def test_daylight_fails_for_tiny_window_and_passes_for_good_one
    bad = calc('daylight_ventilation_check', 'floor_area_m2' => 16,
                                             'windows' => [{ 'width' => 600, 'height' => 600, 'type' => 'casement' }])
    refute bad[:checks][0][:ok], 'tiny window must fail the 8% glazing rule'
    refute bad[:checks][1][:ok]
    good = calc('daylight_ventilation_check', 'floor_area_m2' => 16, 'glazing_area_m2' => 1.6, 'openable_area_m2' => 0.8)
    assert good[:checks].all? { |c| c[:ok] }
    assert_in_delta 1.28, good[:result][:min_glazing_m2], 1e-9
  end

  def test_egress_window
    two = calc('egress_window_check', 'window_width' => 1200, 'window_height' => 1400, 'type' => 'casement', 'sashes' => 2)
    refute two[:result][:ok], 'two narrow sashes (400 mm clear) fail the 508 mm width'
    one = calc('egress_window_check', 'window_width' => 900, 'window_height' => 1400, 'type' => 'casement', 'sashes' => 1)
    assert one[:result][:ok]
    assert_equal 680, one[:result][:clear_width]
    high = calc('egress_window_check', 'clear_width' => 600, 'clear_height' => 1000, 'sill_height' => 1200)
    refute high[:checks].find { |c| c[:rule] =~ /Sill/ }[:ok]
  end

  def test_door_size_guide
    acc = calc('door_size_guide', 'use' => 'accessible')
    assert_equal 943, acc[:result][:clear_width_open_90]
    assert acc[:checks].first[:ok]
    bath = calc('door_size_guide', 'use' => 'bathroom', 'leaf_width' => 700)
    refute bath[:checks].first[:ok], '700 leaf is below 815 mm accessible clear width'
  end

  def test_window_wall_ratio
    r = calc('window_wall_ratio', 'facade_length' => 10_000, 'facade_height' => 3000, 'window_area_m2' => 15,
                                  'orientation' => 'west')
    assert_in_delta 50.0, r[:result][:wwr_pct], 1e-9
    refute r[:checks].last[:ok]
  end

  # -------- walls ------------------------------------------------------
  def test_plain_wall_dimensions_and_layers
    r = build('wall', 'start' => [0, 0], 'end' => [5000, 0], 'height' => 3000)
    assert_equal 1, r[:created].size
    assert_equal [5000.0, 235.0, 3000.0], r[:created].first[:bounds_mm][:size]
    # core centred on the line: exterior face at y = -(20 + 100)
    assert_in_delta(-120.0, r[:created].first[:bounds_mm][:min][1], 0.01)
    wall = top_groups.first
    names = wall.entities.grep(Sketchup::Group).map(&:name)
    assert_includes names, 'Core'
    assert_includes names, 'Exterior plaster'
    assert_includes names, 'Interior plaster'
    assert_equal 'A02-Walls', wall.layer.name
    assert_equal 235.0, r[:data][:total_thickness]
  end

  def test_wall_rotated_along_y
    r = build('wall', 'start' => [0, 0], 'end' => [0, 4000], 'thickness' => 150, 'exterior_finish' => 'none',
                      'interior_finish' => 'none')
    s = r[:created].first[:bounds_mm][:size]
    assert_in_delta 150.0, s[0], 0.5
    assert_in_delta 4000.0, s[1], 0.5
  end

  def test_wall_with_windows_door_and_lintels
    ops = [{ 'type' => 'window', 'offset' => 800, 'width' => 1500, 'height' => 1500, 'sill' => 900 },
           { 'type' => 'window', 'offset' => 3000, 'width' => 1200, 'height' => 1500, 'sill' => 900, 'style' => 'sliding' },
           { 'type' => 'door', 'offset' => 5200, 'width' => 900, 'height' => 2100 }]
    r = build('wall', 'start' => [0, 0], 'end' => [7000, 0], 'openings' => ops)
    wall = top_groups.first
    windows = groups_named('Window', wall.entities)
    doors = groups_named('Door', wall.entities)
    assert_equal 2, windows.size
    assert_equal 1, doors.size
    assert_equal 'A03-Doors-Windows', windows.first.layer.name
    w1 = windows.find { |g| g.name == 'Window W1 1500x1500' }
    frame = find_group('Frame', w1.entities)
    fs = local_size_mm(frame)
    assert_equal 1500.0, fs[0], 'frame width = opening width'
    assert_equal 1500.0, fs[2], 'frame height = opening height'
    assert_equal 65.0, fs[1], 'casement frame depth'
    # window sits at sill height, frame centred in the 200 core (core from -100 to +100)
    wb = w1.bounds
    assert_in_delta 900 - 30, mm_of(wb.min.z), 0.5, 'sill (30 mm) under the frame'
    lintels = groups_named('Lintel', wall.entities)
    assert_equal 3, lintels.size
    assert(lintels.all? { |l| local_size_mm(l)[1] == 200.0 }, 'lintels as deep as the block core')
    # door lining depth = finished wall thickness
    lining = find_group('Frame lining', doors.first.entities)
    assert_equal 235.0, local_size_mm(lining)[1]
    assert_equal 3, r[:data][:segments].first[:openings].size
    assert_equal 7000.0, r[:created].first[:bounds_mm][:size][0]
  end

  def test_close_windows_share_one_lintel
    ops = [{ 'type' => 'window', 'offset' => 500, 'width' => 1000 },
           { 'type' => 'window', 'offset' => 1700, 'width' => 1000 }]
    r = build('wall', 'start' => [0, 0], 'end' => [4000, 0], 'openings' => ops)
    wall = top_groups.first
    lintels = groups_named('Lintel', wall.entities)
    assert_equal 1, lintels.size
    # from 500 - 20 - 150 to 2700 + 20 + 150
    assert_in_delta 2540.0, local_size_mm(lintels.first)[0], 0.5
    assert(r[:notes].any? { |n| n =~ /continuous lintel/ })
  end

  def test_opening_outside_wall_raises
    e = assert_raises(ArgumentError) do
      build('wall', 'start' => [0, 0], 'end' => [2000, 0], 'openings' => [{ 'type' => 'window', 'offset' => 1500, 'width' => 1200 }])
    end
    assert_match(/runs past the wall/, e.message)
  end

  def test_stone_clad_insulated_wall
    r = build('wall', 'start' => [0, 0], 'end' => [3000, 0], 'height' => 3000, 'exterior_finish' => 'stone',
                      'insulation_thickness' => 50,
                      'openings' => [{ 'type' => 'window', 'offset' => 900, 'width' => 1200, 'height' => 1500, 'arched' => true }])
    # 30 stone + 20 bed + 50 insulation + 200 core + 15 plaster
    assert_equal 315.0, r[:data][:total_thickness]
    wall = top_groups.first
    stone = find_group('Stone cladding', wall.entities)
    refute_nil stone
    assert_operator stone.entities.grep(Sketchup::ComponentInstance).size, :>, 10, 'full panels are components'
    win = groups_named('Window', wall.entities).first
    assert find_group('Arched head frame', find_group('Frame', win.entities).entities)
    assert r[:data][:segments].first[:stone][:panels].positive?
  end

  def test_closed_wall_run_mitres
    r = build('wall_run', 'points' => [[0, 0], [8000, 0], [8000, 6000], [0, 6000]], 'closed' => true)
    assert_equal 4, r[:created].size
    xs = r[:created].flat_map { |c| [c[:bounds_mm][:min][0], c[:bounds_mm][:max][0]] }
    ys = r[:created].flat_map { |c| [c[:bounds_mm][:min][1], c[:bounds_mm][:max][1]] }
    assert_in_delta(-120.0, xs.min, 0.5)
    assert_in_delta 8120.0, xs.max, 0.5
    assert_in_delta(-120.0, ys.min, 0.5)
    assert_in_delta 6120.0, ys.max, 0.5
    corners = top_groups.first.entities.grep(Sketchup::Group).select { |g| g.name.end_with?('corner') }
    assert_equal 3, corners.size, 'one mitre block per layer at the corner'
  end

  def test_room_walls_interior_size
    r = build('room_walls', 'length' => 4000, 'width' => 3500, 'sides' => {
                'south' => [{ 'type' => 'door', 'offset' => 300, 'width' => 900 }],
                'north' => [{ 'type' => 'window', 'offset' => 500, 'width' => 1500 }]
              })
    xs = r[:created].flat_map { |c| [c[:bounds_mm][:min][0], c[:bounds_mm][:max][0]] }
    ys = r[:created].flat_map { |c| [c[:bounds_mm][:min][1], c[:bounds_mm][:max][1]] }
    assert_in_delta 4000 + 2 * 235, xs.max - xs.min, 0.5
    assert_operator ys.max - ys.min, :>=, 3500 + 2 * 235 # sills/architraves project beyond the faces
    south = r[:data][:segments][0][:exterior_face]
    north_face = r[:data][:segments][2][:exterior_face]
    assert_in_delta 3500 + 2 * 235, north_face[0][1] - south[0][1], 0.01
    north = r[:data][:segments][2]
    # north side offsets are measured from the west end: converted along the westward travel
    assert_equal 4000 - 500 - 1500, north[:openings].first[:offset]
  end

  def test_partition_and_parapet
    r = build('partition', 'openings' => [{ 'type' => 'door', 'offset' => 500, 'width' => 800, 'style' => 'flush' }])
    assert_equal 100.0, r[:data][:total_thickness]
    fresh_model
    r = build('parapet_wall', 'points' => [[0, 0], [10_000, 0], [10_000, 8000], [0, 8000]])
    assert_equal 5, r[:created].size, '4 parapet walls + coping'
  end

  # -------- openings -----------------------------------------------------
  def test_window_types_and_options
    %w[fixed casement sliding tilt_turn].each do |t|
      fresh_model
      r = build('window', 'type' => t, 'width' => 1400, 'height' => 1600, 'grille' => t == 'fixed',
                          'shutter' => t == 'sliding' ? 'roller' : 'none', 'transom_height' => t == 'casement' ? 400 : 0)
      w = top_groups.first
      frame = find_group('Frame', w.entities)
      assert_equal 1400.0, local_size_mm(frame)[0], t
      assert_equal 1600.0, local_size_mm(frame)[2], t
      assert(r[:notes].any? { |n| n.include?(t) })
    end
    fresh_model
    build('window', 'type' => 'sliding', 'shutter' => 'roller')
    refute_nil find_group('Roller shutter', top_groups.first.entities)
  end

  def test_window_sill_projects_beyond_wall_face
    build('window', 'origin' => [0, 0, 900], 'reveal_ext' => 100, 'sill_projection' => 40)
    w = top_groups.first
    sill = find_group('Sill exterior', w.entities)
    b = sill.entities.mock_bounds
    assert_in_delta(-140.0, mm_of(b.min.y), 0.5, 'reveal 100 + projection 40')
    assert_in_delta 1200 + 2 * 50, mm_of(b.width), 0.5, 'ears 50 each side'
  end

  def test_door_types
    %w[flush panel4 panel6 glazed double sliding_glass pivot].each do |t|
      fresh_model
      w = t == 'double' ? 1600 : (t == 'sliding_glass' ? 2400 : (t == 'pivot' ? 1200 : 900))
      r = build('door', 'type' => t, 'width' => w, 'height' => t == 'pivot' ? 2600 : 2100, 'open_angle' => 30)
      d = top_groups.first
      frame = d.entities.grep(Sketchup::Group).find { |g| g.name =~ /\AFrame/ }
      assert_equal w.to_f, local_size_mm(frame)[0], t
      refute_empty r[:created]
    end
  end

  def test_door_handles_and_hinges
    build('door', 'type' => 'panel6')
    d = top_groups.first
    leaf = find_group('Door D1', d.entities)
    refute_nil leaf
    assert find_group('Lever handles', leaf.entities)
    assert find_group('Hinges', leaf.entities)
    assert_equal 6, groups_named('Raised panel', leaf.entities).size
  end

  def test_garage_door_in_wall
    ops = [{ 'type' => 'garage', 'offset' => 500, 'width' => 2700, 'height' => 2250 }]
    build('wall', 'start' => [0, 0], 'end' => [4000, 0], 'openings' => ops)
    wall = top_groups.first
    gd = find_group('Garage door', wall.entities)
    refute_nil gd
  end

  def test_curtain_wall_grid
    r = build('curtain_wall', 'length' => 6000, 'height' => 6600, 'module' => 1500, 'transoms' => [3300])
    assert_equal [6000.0, 198.0, 6600.0], r[:created].first[:bounds_mm][:size]
    assert(r[:notes].first.include?('4 bays'))
  end

  # -------- facade -----------------------------------------------------
  def test_stone_cladding_panel_count
    r = build('stone_cladding', 'length' => 1200, 'height' => 600, 'panel_length' => 600, 'course_height' => 300)
    # row 0: two full panels; row 1 (half-bond): cut 294 + full + cut 300 => 5 panels, 2 cut
    assert_equal 5, r[:data][:panels]
    assert_equal 2, r[:data][:cut_panels]
    assert_in_delta 0.72, r[:data][:net_area_m2], 1e-9
  end

  def test_facade_elements_build
    r = build('window_surround', 'style' => 'eared', 'head' => 'pediment', 'sill' => true)
    assert_equal 'A06-Facade-Decor', top_groups.first.layer.name
    refute_empty r[:created]
    %w[quoined plain].each { |s| refute_empty build('window_surround', 'style' => s)[:created] }
    r = build('cornice_band', 'path' => [[0, 0], [10_000, 0], [10_000, 8000], [0, 8000]])
    assert(r[:notes].first =~ /dentils/)
    %w[glass metal classical].each do |rail|
      fresh_model
      r = build('balcony', 'railing' => rail)
      refute_empty r[:created], rail
    end
    assert_equal 1, (r[:warnings].count { |w| w =~ /sphere/ })
    %w[slab glass metal].each { |t| refute_empty build('canopy', 'type' => t)[:created] }
    refute_empty build('pergola', 'attached' => true, 'roof' => 'polycarbonate')[:created]
  end
end
