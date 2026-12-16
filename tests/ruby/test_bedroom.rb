# frozen_string_literal: true

require_relative 'test_helper'

# Realistic bedroom: nightstand, dresser, bed bench, styling props, bedroom_room and bedroom_check.
class TestBedroom < Minitest::Test
  include MockHelpers

  def setup
    fresh_model
  end

  def top
    Sketchup.active_model.active_entities.grep(Sketchup::Group).first
  end

  def kids(g = top)
    g.entities.to_a.select { |e| e.is_a?(Sketchup::Group) || e.is_a?(Sketchup::ComponentInstance) }
  end

  def mm(g)
    b = g.bounds
    [b.min.x, b.min.y, b.min.z, b.max.x, b.max.y, b.max.z].map { |v| (v * 25.4).round }
  end

  def test_nightstand_matches_mattress_and_has_gapped_drawers
    r = build('nightstand', 'lamp' => false)
    assert_empty r[:warnings]
    assert_equal [-260, 0, 0, 260, 425, 610], mm(top), 'top 610 = mattress 630 - 20, 10 mm overhang'
    fronts = kids.select { |g| g.name == 'Drawer front' }.map { |g| mm(g) }
    assert_equal 2, fronts.size
    gap = fronts.map { |f| f[2] }.max - fronts.map { |f| f[5] }.min
    assert_in_delta 3, gap, 1, '3 mm shadow gap between drawer fronts'
    fresh_model
    assert(build('nightstand', 'height' => 450)[:warnings].any? { |w| w.include?('50 mm') })
  end

  def test_dresser_graduated_drawers_and_mirror
    build('dresser', 'styling' => false)
    hs = kids.select { |g| g.name == 'Drawer front' }.map { |g| b = mm(g); b[5] - b[2] }.uniq.sort
    assert_equal 3, hs.size, 'three drawer heights'
    names = kids.map(&:name)
    assert_includes names, 'Mirror glass'
    assert_equal 4, names.count('Tapered leg')
  end

  def test_bench_and_props
    build('bed_bench', 'width' => 1300)
    assert_operator kids.count { |g| g.name == 'Seat channel' }, :>=, 6
    %w[kitchen_counter bedside dresser coffee_table shelf].each do |set|
      fresh_model
      r = build('styling_props', 'set' => set)
      assert_empty r[:warnings]
      assert_operator kids.size, :>=, 3, set
    end
  end

  def test_bedroom_room_coordinated_and_complete
    r = build('bedroom_room', {})
    assert_empty r[:warnings], r[:warnings].inspect
    names = kids.map(&:name)
    %w[Wardrobe Bed Nightstand Bed\ bench Dresser Rug Curtains].each do |n|
      assert(names.any? { |x| x.start_with?(n) }, "missing #{n}")
    end
    assert_equal 2, names.count { |x| x.start_with?('Nightstand') }
    stands = kids.select { |e| e.name.start_with?('Nightstand') }
    assert(stands.all? { |e| e.is_a?(Sketchup::ComponentInstance) }, 'identical nightstands share one component')
    assert_equal 1, stands.map(&:definition).uniq.size
    m = Sketchup.active_model.materials
    %w[walls headboard bedding throw rug curtains].each { |role| refute_nil m["BR #{role}"], role }
    bed = mm(kids.find { |g| g.name.start_with?('Bed queen') })
    ward = mm(kids.find { |g| g.name.start_with?('Wardrobe') })
    base_left = (bed[0] + bed[3]) / 2.0 - (1600 + 60) / 2.0
    assert_operator base_left - 600, :>=, 900, '900 mm between the wardrobe doors and the bed side'
    assert_operator ward[3], :<=, 640
  end

  def test_bedroom_room_warns_when_bed_too_big
    r = build('bedroom_room', 'room' => [3200, 3300], 'bed_size' => 'king')
    assert(r[:warnings].any? { |w| w.include?('Walkway') })
  end

  def test_bedroom_check
    r = calc('bedroom_check', 'room' => [4000, 3600])
    assert r[:result][:bed_fits]
    assert_equal 'queen', r[:result][:largest_bed_comfortable]
    assert_equal [3000, 2300], r[:result][:rug_mm]
    small = calc('bedroom_check', 'room' => [2000, 3000], 'wardrobe' => 'none')
    refute small[:checks][1][:ok], '2000 mm side is under the IRC 2134 mm minimum'
  end
end
