# frozen_string_literal: true

# A "headless SketchUp" for development and end-to-end tests: it runs the real
# extension (server, dispatcher, builders) on top of the mock API and pumps the
# UI timer loop, so the MCP server can talk to it exactly as to SketchUp.
#
#   ruby tests/ruby/fake_sketchup_server.rb [port]
$stdout.sync = true
require_relative 'boot_mock'

port = (ARGV[0] || MzoryArchitect::Settings::DEFAULT_PORT).to_i
UI.timers.clear # drop the extension's own autostart timer
MzoryArchitect::Settings.define_singleton_method(:port) { port }
server = MzoryArchitect::Server.new(port)
server.start
$stdout.sync = true
puts "FAKE-SKETCHUP READY #{port}"
trap('TERM') { exit }
trap('INT') { exit }
loop do
  UI.tick!
  sleep 0.01
end
