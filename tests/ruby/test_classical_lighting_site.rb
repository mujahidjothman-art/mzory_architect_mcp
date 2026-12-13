# frozen_string_literal: true

require_relative 'test_helper'

# Classical orders & mouldings, lighting, electrical/plumbing points, site & landscape.
# Calculator numbers are checked against hand calculations in the comments.
class TestClassicalLightingSite < Minitest::Test
  include MockHelpers

  def setup
    fresh_model
  end

  def size(r, i = 0)
    r[:created][i][:bounds_mm][:size]
  end

  def top_group(prefix)
    Sketchup.active_model.entities.to_a.find { |e| e.respond_to?(:name) && e.name.to_s.start_with?(prefix) }
  end

  def instances_in(group)
    group.entities.to_a.count { |e| e.is_a?(Sketchup::ComponentInstance) }
  end

  # ------------------------------------------------------------------ classical calculators

  def test_vignola_column_heights_in_modules
    { 'tuscan' => 14, 'doric' => 16, 'ionic' => 18, 'corinthian' => 20, 'composite' => 20 }.each do |o, mods|
      r = calc('classical_order_proportions', 'order' => o, 'lower_diameter' => 500)[:result]
      assert_in_delta 250.0, r[:module_mm], 0.01
      assert_in_delta mods * 250.0, r[:column][:total], 0.5, o
      assert_in_delta mods * 250.0 / 4.0, r[:entablature][:total], 1.0, "#{o}: entablature = 1/4 column"
      assert_in_delta 500 * 5 / 6.0, r[:upper_diameter], 0.5
    end
  end

  def test_module_from_column_height
    # Tuscan column 2800 mm -> M = 2800/14 = 200 -> D = 400
    r = calc('classical_order_proportions', 'order' => 'tuscan', 'column_height' => 2800)[:result]
    assert_in_delta 200.0, r[:module_mm], 0.01
    assert_in_delta 400.0, r[:lower_diameter], 0.1
  end

  def test_colonnade_eustyle_spacing
    r = calc('colonnade_layout', 'length' => 10_000, 'order' => 'ionic', 'lower_diameter' => 500,
                                 'intercolumniation' => 'eustyle')[:result]
    assert_operator r[:columns], :>=, 2
    assert r[:axis_spacing].positive?
  end

  def test_balustrade_child_safe_gap
    r = calc('balustrade_layout', 'length' => 3000, 'height' => 1000, 'child_safe' => true)
    assert(r[:checks].all? { |c| c[:ok] }, r[:checks].reject { |c| c[:ok] }.inspect)
  end

  def test_interior_trim_crown_drop
    r = calc('interior_trim_proportions', 'ceiling_height' => 3400)[:result]
    assert_in_delta 3400 / 17.0, r[:crown_drop], 15
  end

  # ------------------------------------------------------------------ lighting

  def test_lumen_method_by_hand
    # 4 x 5 m living, 150 lx, 800 lm, ceiling 2800, work plane 750:
    # Hm = 2.05, K = 20 / (2.05 * 9) = 1.084, UF ~ 0.537, MF 0.8
    # N = 150 * 20 / (800 * 0.537 * 0.8) = 8.73 -> 9 -> grid 3 x 3, E = 9*800*0.537*0.8/20 = 154.6 lx
    r = calc('lighting_lumen_method', 'length' => 5000, 'width' => 4000, 'room_type' => 'living')[:result]
    assert_in_delta 2.05, r[:mounting_height_m], 0.001
    assert_in_delta 1.084, r[:room_index], 0.002
    assert_in_delta 0.537, r[:uf], 0.002
    assert_equal 9, r[:fixtures]
    assert_equal [3, 3], [r[:rows], r[:cols]].sort
    assert_in_delta 154.6, r[:achieved_lux], 0.6
    assert_operator r[:achieved_lux], :>=, 150
  end

  def test_lighting_layout_places_calculated_count
    r = build('lighting_layout', 'length' => 5000, 'width' => 4000, 'room_type' => 'living')
    assert_equal 9, r[:data][:calculation][:fixtures]
    g = top_group('Lighting layout')
    refute_nil g
    assert_equal 9, instances_in(g)
    assert_equal 9, r[:data][:placed]
  end

  def test_kitchen_needs_more_light_than_bedroom
    k = calc('lighting_lumen_method', 'length' => 4000, 'width' => 3500, 'room_type' => 'kitchen')[:result]
    b = calc('lighting_lumen_method', 'length' => 4000, 'width' => 3500, 'room_type' => 'bedroom')[:result]
    assert_operator k[:fixtures], :>, b[:fixtures]
  end

  def test_chandelier_rule_of_thumb
    # 5 m + 6 m = 11 -> diameter ~ 11 * 83.3 = 916 mm (rule of thumb, inches = feet sum)
    r = calc('chandelier_size', 'room_length' => 6000, 'room_width' => 5000)[:result]
    assert_in_delta 916, r[:diameter], 30
  end

  # ------------------------------------------------------------------ electrical / plumbing

  def test_electrical_room_places_switch_and_sockets
    r = build('electrical_points_room', 'length' => 5000, 'width' => 4000, 'room_type' => 'living')
    c = r[:data][:calculation]
    assert_equal 1, r[:data][:placed][:switches]
    assert_operator r[:data][:placed][:sockets], :>=, c[:double_sockets]
    assert_equal 1200, c[:heights_mm][:switch]
    assert_operator c[:heights_mm][:switch], :<=, 1220 # ADA 2010 §308 reach range 15-48 in
  end

  def test_socket_and_switch_sizes
    s = build('power_socket', 'gang' => 2, 'height' => 300)
    assert_in_delta 146, size(s)[0], 2
    assert_in_delta 86, size(s)[2], 2
    w = build('light_switch', 'gangs' => 1)
    assert_in_delta 86, size(w)[0], 2
  end

  def test_plumbing_points_basin
    t = calc('plumbing_points', 'fixture' => 'basin')[:result]
    assert_equal 550, t[:cold]
    r = build('plumbing_point', 'fixture' => 'basin')
    assert_empty r[:warnings]
    %w[wc shower bath washing_machine].each { |f| refute_empty build('plumbing_point', 'fixture' => f)[:created] }
  end

  # ------------------------------------------------------------------ classical builders

  def test_column_height_matches_orders
    %w[tuscan doric ionic corinthian composite].each do |o|
      fresh_model
      r = build('classical_column', 'order' => o, 'diameter' => 400)
      mods = { 'tuscan' => 14, 'doric' => 16, 'ionic' => 18, 'corinthian' => 20, 'composite' => 20 }[o]
      # Mock revolve/sweep bounds are approximate, so allow a generous band.
      assert_in_delta mods * 200, size(r)[2], mods * 200 * 0.12, o
    end
  end

  def test_colonnade_uses_components
    r = build('colonnade', 'count' => 6, 'order' => 'ionic', 'diameter' => 400)
    refute_empty r[:created]
    defs = Sketchup.active_model.definitions.to_a.map(&:name)
    assert(defs.any? { |n| n.start_with?('MZ Column ionic') })
  end

  def test_arch_and_balustrade_and_quoins
    %w[semicircular segmental pointed].each do |t|
      refute_empty build('arch', 'type' => t, 'span' => 1800)[:created]
    end
    b = build('balustrade', 'path' => [[0, 0], [4000, 0], [4000, 2000]], 'height' => 1000)
    # Mock bounds pad every revolve (balusters) by the profile size, so only a band is checked.
    assert_operator size(b)[2], :>=, 950
    assert_operator size(b)[2], :<=, 1600
    lay = calc('balustrade_layout', 'length' => 3000, 'height' => 1000)[:result]
    assert_operator lay[:pitch], :<=, lay[:baluster_diameter] * 0.65 + 102
    refute_empty build('quoins')[:created]
    refute_empty build('niche')[:created]
  end

  def test_mouldings_build
    %w[cove ogee classic dentil modern_step].each do |s|
      refute_empty build('crown_moulding', 'style' => s)[:created], s
    end
    refute_empty build('baseboard', 'openings' => [[1000, 900]])[:created]
    refute_empty build('wainscoting')[:created]
    refute_empty build('door_casing', 'head' => 'cornice')[:created]
    refute_empty build('window_pediment', 'type' => 'segmental')[:created]
  end

  def test_lighting_fixtures_have_emitter
    r = build('chandelier')
    refute_empty r[:created]
    mats = Sketchup.active_model.materials.to_a.map(&:name)
    assert(mats.any? { |n| n.to_s.downcase.include?('emitter') || n.to_s.downcase.include?('glow') }, mats.inspect)
  end

  # ------------------------------------------------------------------ site

  def test_parking_90_deg_by_hand
    r = calc('parking_dimensions', 'angle' => 90, 'cars' => 4)[:result]
    assert_equal 5000, r[:stall_depth]
    assert_equal 2500, r[:curb_length_per_car]
    assert_equal 6000, r[:aisle_width]
    assert_equal 11_000, r[:module_width]
  end

  def test_pool_volume_by_hand
    # 10 x 4 m, depths 1.2 / 1.8 -> avg 1.5 -> 60 m3; 6 h turnover -> 10 m3/h
    r = calc('swimming_pool_design', 'length' => 10_000, 'width' => 4000)[:result]
    assert_in_delta 60.0, r[:volume_m3], 0.01
    assert_in_delta 10.0, r[:pump_flow_m3_h], 0.01
    b = build('swimming_pool', 'length' => 10_000, 'width' => 4000, 'deck' => 0)
    s = size(b)
    assert_operator s[0], :>, 10_000
    assert_operator s[0], :<, 11_200
    assert_operator s[2], :>, 1800
  end

  def test_every_tree_species_plausible
    MzoryArchitect::Site::TREES.each do |sp, t|
      fresh_model
      r = build('tree', 'species' => sp, 'vary' => false)
      s = size(r)
      # Mock bounds pad revolved crowns by their profile size: check a band, not the exact size.
      assert_operator s[2], :>=, t[:height] * 0.8, "#{sp} height"
      assert_operator s[0], :>, t[:crown] * 0.4, "#{sp} crown"
      next unless %w[olive pine deciduous fruit].include?(sp)

      # Real crown extent from the blob ellipsoids (exact, unlike the padded mock bounds).
      ext = crown_extent(Sketchup.active_model.definitions["MZ Tree #{sp}"])
      width = [ext[1][0] - ext[0][0], ext[1][1] - ext[0][1]].max
      assert_in_delta t[:crown], width, t[:crown] * 0.3, "#{sp} crown width"
      assert_in_delta t[:height], ext[1][2], t[:height] * 0.2, "#{sp} crown top"
    end
  end

  # Min/max corner (mm) of all crown-blob instances: unit sphere (r = 1000 mm) mapped by each transformation.
  def crown_extent(defn)
    lo = [Float::INFINITY] * 3
    hi = [-Float::INFINITY] * 3
    r = 1000 / 25.4
    defn.entities.to_a.grep(Sketchup::ComponentInstance).each do |i|
      next unless i.definition.name.start_with?('MZ Crown blob')

      (0..6).each do |a|
        (0...12).each do |b|
          th = Math::PI * a / 6
          ph = 2 * Math::PI * b / 12
          q = i.transformation.apply_point(Geom::Point3d.new(r * Math.sin(th) * Math.cos(ph), r * Math.sin(th) * Math.sin(ph),
                                                             r * Math.cos(th)))
          [q.x, q.y, q.z].each_with_index do |v, k|
            lo[k] = [lo[k], v * 25.4].min
            hi[k] = [hi[k], v * 25.4].max
          end
        end
      end
    end
    [lo, hi]
  end

  def test_row_of_cypresses_is_components
    pos = (0...6).map { |i| [i * 2500, 0, 0] }
    r = build('tree', 'species' => 'cypress', 'positions' => pos)
    assert_equal 6, r[:data][:count]
    assert_equal 6, instances_in(top_group('Tree cypress'))
  end

  def test_site_builders
    refute_empty build('boundary_wall', 'style' => 'solid', 'height' => 2000)[:created]
    w = build('boundary_wall', 'path' => [[0, 0], [9000, 0], [9000, 6000]])
    assert_operator w[:data][:piers], :>=, 6
    refute_empty build('gate', 'type' => 'sliding', 'leaves' => 1)[:created]
    refute_empty build('gate', 'arched' => false, 'piers' => false)[:created]
    %w[90 60 45 0].each { |a| refute_empty build('parking_bays', 'angle' => a.to_i)[:created], a }
    refute_empty build('classical_pergola', 'posts' => 'square')[:created]
    refute_empty build('planter', 'type' => 'box')[:created]
    refute_empty build('hedge', 'path' => [[0, 0], [3000, 0], [3000, 3000]])[:created]
  end
end
