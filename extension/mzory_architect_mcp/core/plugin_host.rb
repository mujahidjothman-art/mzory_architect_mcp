# frozen_string_literal: true

module MzoryArchitect
  # Runs the other extensions installed in this SketchUp: every toolbar button and menu item that an extension made
  # with UI::Command can be started with a chosen selection, its input box answered, its tool given a typed value and
  # finished with Enter. Nothing here reads, changes or works around a licence: a command that needs one simply does
  # nothing or says so, and that message is returned.
  module PluginHost
    # Never started from here: licences, updates, uninstalling, web pages, shops, settings, data wipes.
    DENY = Regexp.new(['licen[sc]e', 'paypal', 'donat', 'update', 'uninstall', 'activate', 'purge', 'web ?site', 'home page',
                       'learning', 'tutorial', 'check for', '\\btrial\\b', '\\bbuy\\b', 'register', 'language', 'trace log',
                       '\\babout\\b', 'sign ?in\\b', 'log ?in\\b', '\\bsupport\\b', 'feedback'].join('|'), Regexp::IGNORECASE).freeze
    DENY_PLUGIN = /sketchucation|trimble_connect|toolbareditor|lumion|mzory_architect/i.freeze
    LIB6 = /lib6traductor/i.freeze

    module_function

    def model
      Sketchup.active_model
    end

    def plugins_dir
      @plugins_dir ||= File.expand_path(File.join(__dir__, '..', '..')).tr('\\', '/')
    end

    # ---------------------------------------------------------------- what is installed

    def slug(text)
      text.to_s.downcase.gsub(/[^a-z0-9]+/, '_').gsub(/\A_+|_+\z/, '')
    end

    # "tt_truebend" from ".../Plugins/tt_truebend/command.rb" or ".../Plugins/tt_truebend.rb"
    def folder_of(path)
      rel = path.to_s.tr('\\', '/').sub(%r{\A.*/plugins/}i, '')
      rel.split('/').first.to_s.sub(/\.(rb|rbe|rbs)\z/i, '')
    end

    def extensions
      Sketchup.extensions.map do |e|
        path = e.respond_to?(:extension_path) ? e.extension_path : ''
        { name: e.name.to_s, version: e.version.to_s, creator: e.creator.to_s, description: e.description.to_s.strip[0, 220],
          loaded: e.loaded?, folder: folder_of(path) }
      end
    end

    # Every runnable command: { plugin:, command:, tip:, folder:, object: }
    def commands
      names = extensions.each_with_object({}) { |e, h| h[e[:folder].downcase] = e[:name] }
      seen = {}
      ObjectSpace.each_object(UI::Command) do |c|
        text = c.menu_text.to_s.strip
        next if text.empty? || !c.respond_to?(:proc) || c.proc.nil?

        src = (c.proc.source_location || ['?']).first.to_s
        folder = folder_of(src)
        tip = c.tooltip.to_s.strip
        plugin = if src =~ LIB6 && tip =~ /\A([\w³² ]+?) - /
                   Regexp.last_match(1)
                 else
                   names[folder.downcase] || folder
                 end
        next if folder =~ DENY_PLUGIN || plugin =~ DENY_PLUGIN || text =~ DENY

        seen[[plugin, text]] ||= { plugin: plugin, command: text, tip: tip[0, 160], folder: folder, object: c }
      end
      seen.values.sort_by { |h| [h[:plugin].downcase, h[:command].downcase] }
    end

    def matches?(cmd, plugin)
      want = slug(plugin)
      [cmd[:plugin], cmd[:folder]].any? { |x| slug(x) == want || slug(x).include?(want) }
    end

    def find(command, plugin = nil)
      all = commands
      all = all.select { |c| matches?(c, plugin) } if plugin && !plugin.to_s.empty?
      raise ArgumentError, "No installed extension matches '#{plugin}'. Use list_plugins to see what is there." if all.empty?

      want = slug(command)
      hit = all.select { |c| slug(c[:command]) == want }
      hit = all.select { |c| slug(c[:command]).include?(want) } if hit.empty? && !want.empty?
      if hit.empty?
        raise ArgumentError, "No command '#{command}'#{plugin ? " in #{plugin}" : ''}. Available: " \
                             "#{all.first(40).map { |c| c[:command] }.join(' | ')}"
      end
      if hit.size > 1
        raise ArgumentError, "'#{command}' matches several commands: " \
                             "#{hit.first(12).map { |c| "#{c[:plugin]} > #{c[:command]}" }.join(' | ')}. Name the plugin."
      end
      hit.first
    end

    # ---------------------------------------------------------------- answering windows

    # While the block runs, input boxes are answered from `answers` and message boxes are collected instead of
    # stopping SketchUp. answers: an array in the order of the fields, or { part of the field's label => value }.
    def answering(answers, confirm, allow_window, log)
      names = %i[inputbox messagebox openURL openpanel savepanel select_directory]
      saved = names.select { |n| UI.respond_to?(n) }.map { |n| [n, UI.method(n)] }
      host = self
      boxes = 0
      UI.define_singleton_method(:inputbox) do |*a|
        boxes += 1
        labels = Array(a[0]).map(&:to_s)
        defaults = Array(a[1]).dup
        lists = a[2].is_a?(Array) ? a[2].map(&:to_s) : []
        log[:inputs] << { fields: labels.each_with_index.map { |l, i| { label: l.strip, default: host.show(defaults[i]), options: lists[i].to_s.empty? ? nil : lists[i].split('|') }.compact } }
        next false if answers == :ask || boxes > 3

        host.fill(labels, defaults, lists, answers)
      end
      UI.define_singleton_method(:messagebox) do |*a|
        log[:messages] << a[0].to_s.strip[0, 300]
        raise 'the command keeps asking' if log[:messages].size > 8

        case a[1]
        when MB_YESNO, MB_YESNOCANCEL then confirm ? IDYES : IDNO
        when MB_OKCANCEL, MB_RETRYCANCEL then confirm ? IDOK : IDCANCEL
        else IDOK
        end
      end
      %i[openURL openpanel savepanel select_directory].each do |n|
        UI.define_singleton_method(n) { |*a| log[:blocked] << "#{n} #{a.first}"[0, 160]; n == :openURL ? true : nil }
      end
      windows(log, allow_window) { yield }
    ensure
      saved.each { |n, m| UI.define_singleton_method(n, m) }
    end

    # A modal window would stop SketchUp until somebody clicks, so it is never opened; other windows only on request.
    module WindowGuard
      class << self
        attr_accessor :log, :allow
      end

      def show(*args, &blk)
        return super if WindowGuard.log.nil? || WindowGuard.allow

        WindowGuard.log[:blocked] << 'window'
        nil
      end

      def show_modal(*args, &blk)
        return super if WindowGuard.log.nil?

        WindowGuard.log[:blocked] << 'window (modal)'
        nil
      end
    end

    def windows(log, allow)
      [UI::HtmlDialog, UI::WebDialog].each { |k| k.prepend(WindowGuard) unless k.ancestors.include?(WindowGuard) }
      WindowGuard.log = log
      WindowGuard.allow = allow
      yield
    ensure
      WindowGuard.log = nil
    end

    def show(value)
      value.is_a?(Length) ? "#{Units.to_mm(value).round(2)} mm" : value.to_s
    end

    def fill(labels, defaults, lists, answers)
      out = defaults.dup
      given = case answers
              when Array then answers.each_with_index.to_a.map { |v, i| [i, v] }
              when Hash
                answers.map do |k, v|
                  i = labels.index { |l| slug(l) == slug(k) } || labels.index { |l| slug(l).include?(slug(k)) }
                  raise ArgumentError, "No field '#{k}'. Fields: #{labels.map(&:strip).join(' | ')}" if i.nil?

                  [i, v]
                end
              else []
              end
      given.each { |i, v| out[i] = coerce(v, defaults[i], lists[i], labels[i]) unless v.nil? || i >= labels.size }
      out
    end

    # Lengths arrive in millimetres; everything keeps the type of the plugin's own default.
    def coerce(value, default, list, label)
      return value if value.is_a?(Length)

      options = list.to_s.empty? ? nil : list.split('|')
      if options
        v = value == true ? 'Yes' : (value == false ? 'No' : value.to_s)
        hit = options.find { |o| o.casecmp(v).zero? }
        raise ArgumentError, "'#{label.to_s.strip}' takes one of: #{options.join(' | ')}" if hit.nil?

        return hit
      end
      case default
      when Length then value.is_a?(Numeric) ? Units.mm(value).to_l : value.to_s.to_l
      when Integer then Integer(value)
      when Float then Float(value)
      when String then value.to_s
      else value
      end
    end

    # ---------------------------------------------------------------- running

    class StepCounter < Sketchup::ModelObserver
      attr_reader :steps

      def initialize
        super
        @steps = 0
      end

      def onTransactionCommit(_model)
        @steps += 1
      end
    end

    def counts(ents, depth = 0, into = Hash.new(0))
      ents.each do |e|
        into[e.typename] += 1
        counts(e.definition.entities, depth + 1, into) if depth < 4 && e.respond_to?(:definition)
      end
      into
    end

    def ruby_tool
      t = model.tools.active_tool
      t if t.respond_to?(:onReturn) || t.respond_to?(:onUserText)
    end

    # Starts a command object on the current selection; returns what happened.
    def start(command, inputs: nil, values: nil, finish: false, confirm: true, allow_window: false)
      log = { inputs: [], messages: [], blocked: [] }
      m = model
      ents = m.active_entities
      before = counts(m.entities)
      known = ents.to_a
      obs = StepCounter.new
      m.add_observer(obs)
      error = nil
      tool = nil
      begin
        answering(inputs, confirm, allow_window, log) do
          command.call
          # some tools switch themselves off when their button is "pressed" a second time
          command.call if (finish || values) && ruby_tool.nil? && m.tools.active_tool_id == 21_022 && log.values.all?(&:empty?)
          tool = ruby_tool
          Array(values).each { |v| ruby_tool.onUserText(v.to_s, m.active_view) if ruby_tool.respond_to?(:onUserText) }
          if finish
            first = tool.class
            3.times do
              t = ruby_tool
              break unless t.respond_to?(:onReturn) && t.instance_of?(first)

              t.onReturn(m.active_view)
            end
          end
        end
      rescue ArgumentError, NameError, TypeError, RuntimeError, RangeError => e
        raise if e.is_a?(ArgumentError) && e.message =~ /\A(No field|')/

        error = "#{e.class}: #{e.message}"[0, 240]
      ensure
        m.remove_observer(obs)
      end
      after = counts(m.entities)
      changed = (before.keys | after.keys).each_with_object({}) { |k, h| d = after[k] - before[k]; h[k] = d unless d.zero? }
      { changed: changed, new: ents.to_a - known, undo_steps: obs.steps, tool: tool && tool.class.name,
        waiting: !finish && !ruby_tool.nil?, error: error }.merge(log)
    end

    # Selects what the command works on. inside: a group to open first, then :all, :faces or :edges of it.
    def with_selection(entities, inside: nil, take: 'all')
      m = model
      path = m.active_path
      m.select_tool(nil)
      m.selection.clear
      if inside
        raise ArgumentError, 'open must be a group or component' unless inside.respond_to?(:definition)

        m.active_path = (path || []) + [inside]
        list = inside.definition.entities.to_a
        list = list.grep(Sketchup::Face) if take.to_s == 'faces'
        list = list.grep(Sketchup::Edge) if take.to_s == 'edges'
        m.selection.add(list)
      else
        m.selection.add(entities) unless entities.empty?
      end
      yield
    ensure
      m.select_tool(nil) unless @keep_tool
      begin
        m.active_path = path
      rescue StandardError
        nil # the opened group may be gone
      end
    end

    def run(p, entities, inside)
      cmd = find(p['command'], p['plugin'])
      inputs = p['ask'] ? :ask : p['inputs']
      @keep_tool = p['leave_tool'] ? true : false
      r = with_selection(entities, inside: inside, take: p['take'] || 'all') do
        start(cmd[:object].proc, inputs: inputs, values: p['values'], finish: p['finish'], confirm: p['confirm'] != false,
                                 allow_window: p['allow_window'])
      end
      r.merge(plugin: cmd[:plugin], command: cmd[:command])
    ensure
      @keep_tool = false
    end
  end
end
