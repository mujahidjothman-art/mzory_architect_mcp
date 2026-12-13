# frozen_string_literal: true

# Boots the mock SketchUp API and loads the extension exactly as SketchUp would.
$LOAD_PATH.unshift File.join(__dir__, 'stubs')
require_relative 'mock_sketchup'

EXT_DIR = File.expand_path('../../extension', __dir__)
load File.join(EXT_DIR, 'mzory_architect_mcp.rb')
require File.join(EXT_DIR, 'mzory_architect_mcp', 'main.rb')
