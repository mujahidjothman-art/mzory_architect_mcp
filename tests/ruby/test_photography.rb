# frozen_string_literal: true

require_relative 'test_helper'

# camera_shots: architectural photography shot planner (pure maths).
class TestPhotography < Minitest::Test
  include MockHelpers

  def setup
    fresh_model
  end

  def shots(r)
    r[:result][:shots].map { |s| [s[:name], s] }.to_h
  end

  def test_lens_to_vertical_fov
    assert_in_delta 61.93, MzoryArchitect::Photo.vfov(20), 0.01 # 2 atan(12/20)
    assert_in_delta 37.85, MzoryArchitect::Photo.vfov(35), 0.01
    f = MzoryArchitect::Photo.focal_for_hfov(MzoryArchitect::Photo.hfov(24, 16 / 9.0), 16 / 9.0)
    assert_in_delta 24.0, f, 1e-6
  end

  def test_room_shot_list
    r = calc('camera_shots', 'length' => 5000, 'width' => 4000, 'door_wall' => 'south', 'door_offset' => 800)
    s = shots(r)
    corner = s['Corner hero (two walls)']
    assert_equal [300, 300, 1200], corner[:eye]
    assert corner[:two_point], 'interior hero is horizontal'
    one = s['One-point symmetrical']
    assert_equal [2500, 300, 1200], one[:eye]
    assert_equal [2500, 4000, 1200], one[:target]
    # 5 m wall from 3.7 m: 2 atan(2.5/3.7) = 68.1 deg x 1.1 -> ~27.9 mm at 16:9
    assert_in_delta 27.9, one[:lens_mm], 0.2
    assert_equal [800, 300, 1500], s['Entry view'][:eye]
    refute s['Top view (hide the ceiling tag)'][:perspective]
    assert_equal 6, r[:result][:count]
  end

  def test_room_without_door_has_five_shots
    r = calc('camera_shots', 'feature_wall' => 'east')
    assert_equal 5, r[:result][:count]
    one = shots(r)['One-point symmetrical']
    assert_equal [300, 2000, 1200], one[:eye], 'back against the west wall, looking east'
    assert_equal [5000, 2000, 1200], one[:target]
  end

  def test_facade_shots_fit_the_building
    r = calc('camera_shots', 'subject' => 'facade', 'length' => 16_000, 'width' => 12_000, 'height' => 7500,
                             'facade' => 'south')
    s = shots(r)
    fr = s['Frontal eye level']
    hf = MzoryArchitect::Photo.hfov(35, 1.7778)
    vf = MzoryArchitect::Photo.vfov(35)
    d_w = 8000 * 1.15 / Math.tan(hf * Math::PI / 360)
    d_h = (7500 - 1600) * 1.1 / Math.tan(vf * Math::PI / 360) # the height governs here (~18.9 m)
    assert_operator d_h, :>, d_w
    assert_in_delta(-d_h, fr[:eye][1], 1)
    assert_equal 1600, fr[:eye][2]
    assert fr[:two_point]
    refute s['Elevation (orthographic)'][:perspective]
    refute s['Aerial 3/4'][:two_point]
    assert_equal 6, r[:result][:count]
  end

  def test_sun_matches_noaa_calculator
    alt, az = MzoryArchitect::Photo.sun(6, 21, 6)
    ref = calc('sun_position', 'month' => 6, 'day' => 21, 'hour' => 6, 'minute' => 0)[:result]
    assert_in_delta ref[:altitude_deg], alt, 0.6
    assert_in_delta ref[:azimuth_deg], az, 1.0
  end

  def test_light_hours_by_orientation
    assert_empty MzoryArchitect::Photo.light_hours('north', 12, 21), 'no sun on a north facade in winter'
    west = MzoryArchitect::Photo.light_hours('west', 12, 21)
    refute_empty west
    assert(west.all? { |h| h >= 12 }, 'west facade light is in the afternoon')
    east = MzoryArchitect::Photo.light_hours('east', 3, 21)
    assert(east.all? { |h| h < 12.5 }, 'east facade light is in the morning')
  end
end
