# frozen_string_literal: true

require_relative 'test_helper'
require 'tmpdir'

# No furniture repeats between rooms or projects; wall decor compositions; the wall decor rules.
class TestVarietyAndWallDecor < Minitest::Test
  include MockHelpers

  V = MzoryArchitect::Variety

  def setup
    @dir = Dir.mktmpdir
    @was = ENV['MZORY_VARIETY_HISTORY']
    ENV['MZORY_VARIETY_HISTORY'] = File.join(@dir, 'history.json')
    fresh_model
  end

  def teardown
    ENV['MZORY_VARIETY_HISTORY'] = @was
    FileUtils.rm_rf(@dir)
  end

  def model
    Sketchup.active_model
  end

  def piece(type, room, extra = {})
    r = build('varied_furniture', { 'type' => type, 'room' => room }.merge(extra))
    assert_empty r[:warnings]
    V.log(model).last
  end

  def test_the_same_type_in_two_rooms_is_a_different_design
    a = piece('sofa', 'living')
    b = piece('sofa', 'family hall')
    c = piece('sofa', 'upper lounge')
    assert_equal 3, [a, b, c].map { |e| e['family'] }.uniq.size
    assert_equal 3, model.definitions.count { |d| d.name.start_with?('MZ sofa') }
    assert_empty build('variety_audit')[:data][:repeats]
  end

  def test_pieces_in_the_same_room_match_unless_asked
    piece('armchair', 'living')
    piece('armchair', 'living')
    defs = model.definitions.select { |d| d.name.start_with?('MZ armchair') }
    assert_equal 1, defs.size, 'a pair of armchairs is one design'
    assert_equal 1, V.log(model).size
    piece('armchair', 'living', 'match' => false)
    assert_equal 2, model.definitions.count { |d| d.name.start_with?('MZ armchair') }
  end

  def test_the_next_project_does_not_repeat_the_last_one
    first = piece('sofa', 'living')
    fresh_model
    second = piece('sofa', 'living')
    refute_equal [first['family'], first['cloth'], first['colour']], [second['family'], second['cloth'], second['colour']]
    refute_equal first['project'], second['project']
    fresh_model
    third = piece('sofa', 'living', 'history' => false)
    assert_equal first['family'], third['family'], 'without history the first choice comes back'
  end

  def test_majlis_rooms_get_majlis_families
    e = piece('sofa', 'مجلس الرجال')
    assert_includes %w[piped_classic majlis_long], e['family']
  end

  def test_house_palette_colours_are_used_and_bad_input_is_refused
    fam = { 'id' => 'mine', 'walls' => ['#EEE8DD'], 'upholstery' => ['#B7A38A'], 'deep' => ['#3E4A3D'], 'accent' => ['#9C6B3F'],
            'wood' => ['#5A4030'], 'metal' => 'bronze_antique' }
    r = build('house_palette', 'palette' => { 'families' => [fam] })
    assert_equal 'mine', r[:data][:palette]['id']
    assert_equal '#B7A38A', piece('sofa', 'living')['colour']
    assert_equal 'walnut', V.wood_key('#5A4030')
    assert_raises(ArgumentError) { build('house_palette', 'palette' => { 'id' => 'x', 'upholstery' => [] }) }
    assert_raises(ArgumentError) { build('varied_furniture', 'type' => 'sofa', 'family' => 'nope') }
  end

  def test_every_family_builds
    V::FAMILIES.each do |type, fams|
      fams.each { |f| assert_equal f[:id], piece(type, "room #{f[:id]}", 'family' => f[:id], 'options' => { 'attach' => false })['family'] }
    end
  end

  def test_wall_decor_changes_from_room_to_room
    done = %w[living majlis family\ hall upper\ lounge].map do |room|
      build('wall_decor', 'room' => room, 'style' => 'modern', 'furniture_width' => 2400, 'furniture_top' => 850)[:data]
    end
    assert_equal 4, done.map { |d| d[:treatment] }.uniq.size
    assert_equal 4, done.map { |d| d[:focal] }.uniq.size
  end

  def test_every_treatment_and_focal_builds_and_keeps_windows_clear
    MzoryArchitect::WallDecorKit::ALL_TREATMENTS.each do |t|
      MzoryArchitect::WallDecorKit::ALL_FOCALS.each do |f|
        r = build('wall_decor', 'room' => "#{t} #{f}", 'treatment' => t, 'focal' => f, 'furniture_width' => 2200,
                                'furniture_top' => 850, 'openings' => [[100, 500, 900, 2100]])
        assert_equal [t, f], [r[:data][:treatment], r[:data][:focal]]
      end
    end
    r = build('wall_decor', 'room' => 'blocked', 'focal' => 'art', 'centre' => 400, 'openings' => [[100, 900, 900, 2100]])
    assert_equal 'none', r[:data][:focal]
    assert(r[:warnings].any? { |w| w.include?('window or door') })
  end

  def test_art_above_a_sofa_follows_the_rules
    r = calc('wall_decor_layout', 'furniture_width' => 2400, 'furniture_top' => 850, 'focal' => 'art')
    assert_equal 1584, r[:result][:width]                  # 66 % of 2400
    assert_equal 1050, r[:result][:bottom]                 # 200 mm above the sofa back
    assert(r[:checks].all? { |c| c[:ok] })
    free = calc('wall_decor_layout', 'furniture_width' => 0, 'furniture_top' => 0, 'focal' => 'art')
    assert_equal 1500, free[:result][:centre_height]
  end

  def test_gallery_frames_fit_and_share_one_spine
    frames = MzoryArchitect::WallDecorRules.gallery(1600, 1000, 7, 60, 3)
    assert_equal 7, frames.size
    frames.each do |x, z, w, h|
      assert_operator x, :>=, 0
      assert_operator x + w, :<=, 1601
      assert_operator z + h, :<=, 1001
    end
    spine = 1000 * 0.52
    assert(frames.all? { |_x, z, _w, h| (z - (spine + 30)).abs <= 1 || (z + h - (spine - 30)).abs <= 1 })
  end
end
