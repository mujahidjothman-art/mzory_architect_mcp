# frozen_string_literal: true

# Writes a small sample .glb through the mock (walls, sofa, pendant, 2 proxies)
# for tests/blender/test_blender_import.py.
require_relative '../ruby/test_helper'
include MockHelpers # rubocop:disable Style/MixinUsage
fresh_model
build('room_walls', {})
build('sofa', 'origin' => [500, 500, 0])
build('pendant', 'origin' => [2000, 1700, 0])
build('render_proxy', 'asset' => 'test_cube', 'origin' => [2500, 2000, 0], 'size' => [600, 600, 600])
build('render_proxy', 'asset' => 'test_cube', 'origin' => [3200, 2000, 0], 'size' => [600, 600, 600])
# afternoon sun from the south-west, as SketchUp's ShadowInfo gives it (vector TO the sun)
Sketchup.active_model.shadow_info['SunDirection'] = Geom::Vector3d.new(-0.45, -0.55, 0.70)
out = ARGV.find { |a| a.end_with?('.glb') } || '/tmp/sample.glb'
p MzoryArchitect::Dispatcher.handle('command' => 'export_blender', 'params' => { 'path' => out })
