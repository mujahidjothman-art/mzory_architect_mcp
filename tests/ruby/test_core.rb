# frozen_string_literal: true

require_relative 'test_helper'

class TestCore < Minitest::Test
  include MockHelpers

  def setup
    fresh_model
  end

  def test_ping
    r = MzoryArchitect::Dispatcher.handle('command' => 'ping')
    assert r[:pong]
    assert_operator r[:builders], :>, 0
  end

  def test_units_roundtrip
    assert_in_delta 1000.0, MzoryArchitect::Units.to_mm(MzoryArchitect::Units.mm(1000)), 1e-9
  end

  def test_generic_box_bounds_in_mm
    r = build('generic_box', 'origin' => [1000, 2000, 0], 'size' => [3000, 200, 2800])
    b = r[:created].first[:bounds_mm]
    assert_equal [1000.0, 2000.0, 0.0], b[:min]
    assert_equal [3000.0, 200.0, 2800.0], b[:size]
  end

  def test_box_rotated_90
    r = build('generic_box', 'origin' => [0, 0, 0], 'size' => [3000, 200, 1000], 'rotation' => 90)
    b = r[:created].first[:bounds_mm]
    assert_in_delta 200.0, b[:size][0], 0.5
    assert_in_delta 3000.0, b[:size][1], 0.5
  end

  def test_unknown_param_is_rejected
    e = assert_raises(ArgumentError) { build('generic_box', 'lenght' => 3) }
    assert_match(/unknown parameter/, e.message)
  end

  def test_unknown_builder_suggests
    e = assert_raises(ArgumentError) { build('generic_boxx') }
    assert_match(/generic_box/, e.message)
  end

  def test_failed_build_aborts_operation
    assert_raises(ArgumentError) { build('generic_box', 'size' => [0, 1, 1]) }
    assert_equal :aborted, Sketchup.active_model.operations.last[1]
  end

  def test_materials_library_and_hex
    m = Sketchup.active_model
    assert MzoryArchitect::Materials.get(m, 'concrete')
    assert_equal '#C8B89A', MzoryArchitect::Materials.get(m, 'C8B89A').name
    assert_raises(ArgumentError) { MzoryArchitect::Materials.get(m, 'no_such_material') }
  end

  def test_all_textures_exist
    MzoryArchitect::Materials::LIBRARY.each do |k, v|
      next unless v[:texture]

      f = File.join(MzoryArchitect::Materials::TEXTURE_DIR, v[:texture])
      assert File.exist?(f), "texture missing for #{k}: #{v[:texture]}"
    end
  end

  def test_run_ruby_is_guarded
    assert_raises(SecurityError) do
      MzoryArchitect::Dispatcher.handle('command' => 'run_ruby', 'params' => { 'code' => 'system("dir")' })
    end
    r = MzoryArchitect::Dispatcher.handle('command' => 'run_ruby', 'params' => { 'code' => 'mm(25.4).round(3)' })
    assert_equal '1.0', r[:result]
  end

  def test_run_ruby_blocks_open_pipes_new_files_and_stdin
    ['open("| calc.exe")', "x = open '|whoami'", 'File.new("C:/a.txt", "w")', 'v = $stdin.read', 'p $0'].each do |code|
      assert_raises(SecurityError, code) do
        MzoryArchitect::Dispatcher.handle('command' => 'run_ruby', 'params' => { 'code' => code })
      end
    end
    # names that only contain "open" are still allowed
    r = MzoryArchitect::Dispatcher.handle('command' => 'run_ruby', 'params' => { 'code' => 'opening = 900; opening + 100' })
    assert_equal '1000', r[:result]
  end

  def test_server_always_answers_even_a_request_that_is_not_an_object
    s = MzoryArchitect::Server.new(0)
    ['[1, 2]', '"ping"', '42'].each do |line|
      r = s.process(line)
      assert_equal false, r[:ok], line
      assert_match(/JSON object/, r[:error])
    end
    assert_equal true, s.process('{"id": 7, "command": "ping"}')[:ok]
  end

  def test_wrong_numbers_name_the_parameter
    e = assert_raises(ArgumentError) { build('generic_box', 'rotation' => 'ninety') }
    assert_match(/generic_box\.rotation/, e.message)
  end

  def test_capture_view_returns_png
    build('generic_box')
    r = MzoryArchitect::Dispatcher.handle('command' => 'capture_view', 'params' => { 'width' => 640, 'height' => 360 })
    assert r[:png_base64].start_with?('iVBOR')
  end

  def test_quantities
    build('generic_box', 'size' => [1000, 1000, 1000], 'tag' => 'foundation')
    q = MzoryArchitect::Dispatcher.handle('command' => 'quantities', 'params' => {})
    assert_in_delta 1.0, q[:volume_by_tag_m3]['S01-Foundations'], 0.01
  end
end
