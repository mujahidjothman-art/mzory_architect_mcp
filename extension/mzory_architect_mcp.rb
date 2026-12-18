# frozen_string_literal: true
#
# Architect MCP for SketchUp 2022
# ---------------------------------------------------------------
# Loader file. SketchUp loads every .rb file in its Plugins folder at start-up;
# this one only registers the extension so it can be switched on and off from
# Window > Extension Manager. The real code lives in the folder of the same name.
#
# Compatible with SketchUp 2022 (Ruby 2.7). No Ruby 3 syntax is used.

require 'sketchup.rb'
require 'extensions.rb'

module MzoryArchitect
  PLUGIN_ID   = 'mzory_architect_mcp'
  PLUGIN_NAME = 'Architect MCP (Claude)'
  VERSION     = '1.3.0'

  unless file_loaded?(__FILE__)
    ext = SketchupExtension.new(PLUGIN_NAME, File.join(PLUGIN_ID, 'main'))
    ext.description = 'Connects SketchUp to Claude through the Model Context Protocol (MCP) ' \
                      'and adds an architectural builder library: foundations, frames, walls, ' \
                      'doors and windows, stairs, roofs, kitchens, bathrooms, lighting, ' \
                      'classical decoration and interiors, built to engineering standards.'
    ext.version     = VERSION
    ext.creator     = 'Mzory'
    ext.copyright   = '2026'
    Sketchup.register_extension(ext, true)
    file_loaded(__FILE__)
  end
end
