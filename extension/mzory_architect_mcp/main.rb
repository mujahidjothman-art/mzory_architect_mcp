# frozen_string_literal: true

require 'sketchup.rb'

module MzoryArchitect
  ROOT = File.dirname(__FILE__)

  # Load order matters: core first, then pure standards, then builders.
  def self.load_all
    %w[units materials tags geo registry instance_cache support plugin_host plugin_recipes dispatcher server].each do |f|
      require File.join(ROOT, 'core', f)
    end
    Dir[File.join(ROOT, 'standards', '*.rb')].sort.each { |f| require f }
    Dir[File.join(ROOT, 'builders', '*.rb')].sort.each { |f| require f }
    Dir[File.join(ROOT, 'exporters', '*.rb')].sort.each { |f| require f }
  end

  load_all

  class << self
    attr_reader :server

    # quiet = true (autostart) hides the success message only: a failure is
    # always shown, otherwise Claude can only report "cannot reach SketchUp".
    def start_server(quiet = false)
      @server ||= Server.new(Settings.port)
      @server.start
      UI.messagebox("Architect MCP is listening on port #{Settings.port}.") unless quiet
      true
    rescue StandardError => e
      @server = nil
      UI.messagebox("Architect MCP could not start on port #{Settings.port}:\n#{e.message}\n\n" \
                    "Another program (often another SketchUp MCP extension) is using this port.\n" \
                    "Extensions > #{PLUGIN_NAME} > Change port..., then give Claude the same port " \
                    "(environment variable SKETCHUP_MCP_PORT).\n\n" \
                    'تعذّر تشغيل الخادم: المنفذ مستخدم من برنامج آخر. غيّر المنفذ من القائمة.')
      false
    end

    def stop_server
      @server&.stop
      @server = nil
      true
    end

    def running?
      !@server.nil? && @server.running?
    end

    def show_status
      lines = [
        "Server: #{running? ? 'RUNNING' : 'stopped'}",
        "Port: #{Settings.port}",
        "Builders: #{BUILDERS.size}   Calculators: #{CALCULATORS.size}",
        "Unrestricted Ruby: #{Settings.unrestricted_ruby? ? 'ON (careful)' : 'off'}",
        '',
        'Last log lines:'
      ] + (@server ? @server.log.last(8) : [])
      UI.messagebox(lines.join("\n"))
    end

    def change_port
      input = UI.inputbox(['Port (1024-65535)'], [Settings.port.to_s], 'Architect MCP')
      return unless input

      port = input[0].to_i
      if port < 1024 || port > 65_535
        UI.messagebox('Port must be between 1024 and 65535.')
        return
      end
      Settings.port = port
      if running?
        stop_server
        start_server
      end
    end
  end

  unless file_loaded?(__FILE__)
    menu = UI.menu('Extensions').add_submenu(PLUGIN_NAME)
    menu.add_item('Start server') { start_server }
    menu.add_item('Stop server') { stop_server }
    menu.add_item('Status...') { show_status }
    menu.add_separator
    menu.add_item('Change port...') { change_port }
    item = menu.add_item('Start automatically with SketchUp') { Settings.autostart = !Settings.autostart? }
    menu.set_validation_proc(item) { Settings.autostart? ? MF_CHECKED : MF_UNCHECKED }
    item2 = menu.add_item('Allow unrestricted Ruby (advanced)') do
      Settings.unrestricted_ruby = !Settings.unrestricted_ruby?
    end
    menu.set_validation_proc(item2) { Settings.unrestricted_ruby? ? MF_CHECKED : MF_UNCHECKED }

    # Start quietly a moment after SketchUp finishes loading. The timer is stopped before anything
    # else: SketchUp repeats a one-shot timer while its block shows a message box (the "port in use"
    # message), which would open a new box every 2 seconds.
    if Settings.autostart?
      autostart = UI.start_timer(2, false) do
        UI.stop_timer(autostart)
        start_server(true)
      end
    end
    file_loaded(__FILE__)
  end
end
