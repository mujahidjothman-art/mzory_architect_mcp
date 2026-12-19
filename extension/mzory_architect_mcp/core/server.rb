# frozen_string_literal: true

require 'socket'
require 'json'

module MzoryArchitect
  # Persistent user settings (stored by SketchUp in the registry on Windows).
  module Settings
    SECTION = 'MzoryArchitectMCP'

    module_function

    # Not 9876: other SketchUp MCP bridges (su_mcp and others) already use it.
    DEFAULT_PORT = 9877

    def port
      Sketchup.read_default(SECTION, 'port', DEFAULT_PORT).to_i
    end

    def port=(v)
      Sketchup.write_default(SECTION, 'port', v.to_i)
    end

    def autostart?
      Sketchup.read_default(SECTION, 'autostart', true) ? true : false
    end

    def autostart=(v)
      Sketchup.write_default(SECTION, 'autostart', v ? true : false)
    end

    def unrestricted_ruby?
      Sketchup.read_default(SECTION, 'unrestricted_ruby', false) ? true : false
    end

    def unrestricted_ruby=(v)
      Sketchup.write_default(SECTION, 'unrestricted_ruby', v ? true : false)
    end
  end

  # Local TCP bridge between the MCP server (Python) and SketchUp.
  #
  # SketchUp's Ruby API may only be used on SketchUp's main thread, and Ruby
  # threads are starved inside SketchUp. So instead of a thread, a repeating
  # UI timer polls a non-blocking socket ~10 times a second. Each request is
  # one line of JSON; each reply is one line of JSON.
  #
  # The server listens on 127.0.0.1 only: nothing outside this computer can
  # reach it.
  class Server
    HOST = '127.0.0.1'
    # Sent in every reply: lets the MCP server spot a different program on the port.
    SERVER_ID = 'mzory_architect'
    MAX_LINE = 20 * 1024 * 1024

    attr_reader :port, :log

    def initialize(port = Settings.port)
      @port = port
      @server = nil
      @clients = {}
      @timer = nil
      @log = []
    end

    def running?
      !@server.nil?
    end

    def start
      return true if running?

      @server = TCPServer.new(HOST, @port)
      @timer = UI.start_timer(0.1, true) { safe_tick }
      log_line("listening on #{HOST}:#{@port}")
      true
    rescue StandardError => e
      @server = nil
      log_line("could not start: #{e.message}")
      raise
    end

    def stop
      UI.stop_timer(@timer) if @timer
      @timer = nil
      @clients.each_key { |c| close_client(c) }
      @clients.clear
      @server&.close
      @server = nil
      log_line('stopped')
      true
    end

    def safe_tick
      tick
    rescue StandardError => e
      log_line("tick error: #{e.class}: #{e.message}")
    end

    def tick
      return unless @server

      accept_new
      @clients.keys.each { |c| service(c) }
    end

    def accept_new
      10.times do
        sock = @server.accept_nonblock(exception: false)
        break if sock == :wait_readable || sock.nil?

        @clients[sock] = +''
      end
    end

    def service(sock)
      data = sock.read_nonblock(65_536, exception: false)
      return if data == :wait_readable

      if data.nil? # client closed
        close_client(sock)
        return
      end
      buf = @clients[sock]
      buf << data.force_encoding('UTF-8')
      if buf.bytesize > MAX_LINE
        reply(sock, { ok: false, error: 'request too large' })
        close_client(sock)
        return
      end
      while (idx = buf.index("\n"))
        line = buf.slice!(0, idx + 1).strip
        next if line.empty?

        reply(sock, process(line))
      end
    rescue IOError, SystemCallError
      close_client(sock)
    end

    def process(line)
      req = JSON.parse(line)
      # A reply is always sent, so the MCP server never waits for nothing.
      return { ok: false, error: 'request must be a JSON object' } unless req.is_a?(Hash)

      started = Time.now
      result = Dispatcher.handle(req)
      { id: req['id'], ok: true, result: result, ms: ((Time.now - started) * 1000).round }
    rescue JSON::ParserError => e
      { ok: false, error: "invalid JSON: #{e.message}" }
    rescue StandardError, SecurityError, ScriptError => e
      log_line("#{req && req['command']}: #{e.class}: #{e.message}")
      { id: req && req['id'], ok: false, error: "#{e.class}: #{e.message}",
        where: (e.backtrace || []).grep(/mzory_architect|mcp_run_ruby/).first(4) }
    end

    def reply(sock, hash)
      sock.write(JSON.generate(sanitize(hash.merge(server: SERVER_ID))) + "\n")
    rescue IOError, SystemCallError
      close_client(sock)
    end

    # JSON cannot carry NaN/Infinity or SketchUp objects: make everything plain.
    def sanitize(o)
      case o
      when Hash then o.each_with_object({}) { |(k, v), h| h[k.to_s] = sanitize(v) }
      when Array then o.map { |v| sanitize(v) }
      when Float then o.finite? ? o : nil
      when Integer, String, TrueClass, FalseClass, NilClass then o
      when Symbol then o.to_s
      when Geom::Point3d then Units.point_to_mm(o)
      when Sketchup::Entity then (o.respond_to?(:persistent_id) ? { id: o.persistent_id, type: o.typename } : o.to_s)
      else o.to_s
      end
    end

    def close_client(sock)
      @clients.delete(sock)
      sock.close unless sock.closed?
    rescue StandardError
      nil
    end

    def log_line(msg)
      @log << "[#{Time.now.strftime('%H:%M:%S')}] #{msg}"
      @log.shift while @log.size > 200
      puts "Architect MCP: #{msg}" if $stdout
    end
  end
end
