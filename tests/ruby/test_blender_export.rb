# frozen_string_literal: true

require_relative 'test_helper'
require 'json'
require 'tmpdir'

# SketchUp -> Blender exporter: GLB container, coordinate conversion,
# instancing, materials, proxies and lamps.
class TestBlenderExport < Minitest::Test
  include MockHelpers

  def setup
    fresh_model
    @dir = Dir.mktmpdir
  end

  def teardown
    FileUtils.rm_rf(@dir)
  end

  # Returns [json, bin] from a .glb file.
  def read_glb(path)
    data = File.binread(path)
    magic, version, length = data[0, 12].unpack('VVV')
    assert_equal 0x46546C67, magic
    assert_equal 2, version
    assert_equal data.bytesize, length
    jlen, jtype = data[12, 8].unpack('VV')
    assert_equal 0x4E4F534A, jtype
    json = JSON.parse(data[20, jlen])
    bin = nil
    if data.bytesize > 20 + jlen
      blen, btype = data[20 + jlen, 8].unpack('VV')
      assert_equal 0x004E4942, btype
      bin = data[28 + jlen, blen]
    end
    [json, bin]
  end

  def test_matrix_conversion_keeps_axes_and_metres
    # SketchUp: translate (1000 mm, 2000 mm, 3000 mm), no rotation
    a = [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 1000 / 25.4, 2000 / 25.4, 3000 / 25.4, 1]
    m = MzoryArchitect::GltfWriter.matrix(a)
    assert_in_delta 1.0, m[12], 1e-9  # x stays x
    assert_in_delta 3.0, m[13], 1e-9  # SketchUp z (up) -> glTF y (up)
    assert_in_delta(-2.0, m[14], 1e-9) # SketchUp y (north) -> glTF -z
    assert_equal [1, 0, 0], m[0, 3].map(&:round)
    assert_equal [0, 1, 0], m[4, 3].map(&:round)
    assert_equal [0, 0, 1], m[8, 3].map(&:round)
  end

  def test_rotation_about_vertical_axis_converts
    # 90 deg about SketchUp Z: x-axis -> +Y(SU) -> glTF -Z
    a = [0, 1, 0, 0, -1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]
    m = MzoryArchitect::GltfWriter.matrix(a)
    assert_equal [0, 0, -1], m[0, 3].map(&:round)
    assert_equal [0, 1, 0], m[4, 3].map(&:round) # up stays up
  end

  def test_pbr_from_names
    g = MzoryArchitect::GltfWriter
    assert_equal 1.0, g.pbr_for('glass_clear')[:transmission]
    assert_equal 1, g.pbr_for('chrome')[:metallic]
    assert_operator g.pbr_for('marble_carrara')[:roughness], :<, 0.2
    assert_operator g.pbr_for('fabric_velvet_green')[:roughness], :>, 0.9
    assert g.pbr_for('light_emitter')[:emissive_strength]
  end

  def test_export_scene_instancing_textures_and_proxies
    build('render_proxy', 'asset' => 'sofa_x', 'origin' => [0, 0, 0], 'size' => [2200, 950, 800])
    build('render_proxy', 'asset' => 'sofa_x', 'origin' => [3000, 0, 0], 'rotation' => 90, 'size' => [2200, 950, 800])
    build('generic_box', 'size' => [4000, 200, 3000], 'material' => 'oak', 'tag' => 'walls', 'name' => 'Wall A')
    build('generic_box', 'origin' => [0, 1000, 0], 'size' => [1000, 10, 1500], 'material' => 'glass_clear',
                         'name' => 'Pane')
    path = File.join(@dir, 'scene.glb')
    stats = MzoryArchitect::Dispatcher.handle('command' => 'export_blender', 'params' => { 'path' => path })
    assert stats[:bytes].positive?, stats.inspect
    json, bin = read_glb(path)
    refute_nil bin
    assert_equal bin.bytesize, json['buffers'][0]['byteLength']
    # the two proxies share ONE mesh (instancing)
    proxies = json['nodes'].select { |n| n.dig('extras', 'mz_proxy') == 'sofa_x' }
    assert_equal 2, proxies.size
    assert_equal 1, proxies.map { |n| n['mesh'] }.uniq.size
    assert_operator stats[:instances_reused], :>=, 1
    # materials: oak has a real-size texture embedded, glass uses transmission
    names = json['materials'].map { |m| m['name'] }
    assert_includes names, 'oak'
    oak = json['materials'].find { |m| m['name'] == 'oak' }
    assert oak['pbrMetallicRoughness']['baseColorTexture'], 'oak texture embedded'
    glass = json['materials'].find { |m| m['name'] == 'glass_clear' }
    assert_equal 1.0, glass.dig('extensions', 'KHR_materials_transmission', 'transmissionFactor')
    assert_includes json['extensionsUsed'], 'KHR_materials_transmission'
    # every accessor fits inside the binary chunk
    json['accessors'].each do |acc|
      v = json['bufferViews'][acc['bufferView']]
      assert_operator v['byteOffset'] + v['byteLength'], :<=, bin.bytesize
      assert_equal 0, v['byteOffset'] % 4
    end
    # positions are metres: the 4 m wall spans 4.0 in x
    wall = json['nodes'].find { |n| n['name'] == 'Wall A' }
    acc = json['accessors'][json['meshes'][wall['mesh']]['primitives'][0]['attributes']['POSITION']]
    assert_in_delta 4.0, acc['max'][0] - acc['min'][0], 1e-4
    # tags travel as custom properties
    assert_equal 'A02-Walls', wall.dig('extras', 'mz_tag')
  end

  def test_lamps_from_light_fittings
    build('pendant')
    path = File.join(@dir, 'lamp.glb')
    stats = MzoryArchitect::Dispatcher.handle('command' => 'export_blender', 'params' => { 'path' => path })
    json, = read_glb(path)
    lights = json.dig('extensions', 'KHR_lights_punctual', 'lights') || []
    assert_operator stats[:lights], :>=, 1, stats.inspect
    assert(lights.any? { |l| l['type'] == 'point' && l['intensity'].positive? }, lights.inspect)
  end

  def test_exports_full_detail_behind_performance_proxies
    build('render_proxy', 'asset' => 'chair_a', 'size' => [500, 500, 900])
    build('proxy_swap', 'mode' => 'proxy', 'min_faces' => 1)
    shown = Sketchup.active_model.definitions.to_a.map(&:name)
    assert(shown.any? { |n| n.end_with?('[proxy]') }, 'SketchUp shows the light proxy')
    path = File.join(@dir, 'full.glb')
    stats = MzoryArchitect::Dispatcher.handle('command' => 'export_blender', 'params' => { 'path' => path })
    json, = read_glb(path)
    defs = json['nodes'].map { |n| n.dig('extras', 'mz_definition') }.compact
    assert_includes defs, 'MZ PROXY chair_a', 'Blender gets the full-detail definition'
    refute(defs.any? { |d| d.end_with?('[proxy]') }, defs.inspect)
    assert_operator stats[:full_detail_restored].to_i, :>=, 1
  end

  def test_rejects_wrong_extension
    r = MzoryArchitect::Dispatcher.handle('command' => 'export_blender', 'params' => { 'path' => File.join(@dir, 'a.dae') })
    assert r[:error] || r.is_a?(Hash)
  rescue ArgumentError => e
    assert_match(/glb/, e.message)
  end
end
