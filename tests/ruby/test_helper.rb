# frozen_string_literal: true

# Loads the mock SketchUp API and the extension exactly as SketchUp would.
require_relative 'boot_mock'
require 'minitest/autorun'

module MockHelpers
  def fresh_model
    Sketchup.reset_mock!
    Sketchup.active_model
  end

  def mm_of(len)
    len * 25.4
  end

  # Runs a builder through the dispatcher (the same path Claude uses).
  def build(name, params = {})
    r = MzoryArchitect::Dispatcher.handle('command' => 'build', 'params' => { 'builder' => name, 'params' => params })
    r
  end

  def calc(name, params = {})
    MzoryArchitect::Dispatcher.handle('command' => 'calc',
                                      'params' => { 'calculator' => name, 'params' => params })[:result]
  end
end
