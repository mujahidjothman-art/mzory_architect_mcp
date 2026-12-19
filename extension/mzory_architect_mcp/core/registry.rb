# frozen_string_literal: true

module MzoryArchitect
  # Registry of named builders (they draw in SketchUp) and calculators (pure
  # engineering maths, no geometry). Each entry declares its parameters so the
  # MCP side can show Claude a schema and so wrong input fails with a clear
  # message instead of half-built geometry.
  #
  #   MzoryArchitect.builder('isolated_footing',
  #     category: 'foundations',
  #     description: 'Pad footing with neck column, blinding and rebar',
  #     params: {
  #       origin: { type: :point, default: [0, 0, 0], desc: 'centre of footing at top of blinding, mm' },
  #       length: { type: :number, default: 1800, min: 300, desc: 'mm' }
  #     }) do |p, ctx|
  #     ...
  #   end
  class Registry
    Entry = Struct.new(:name, :category, :description, :params, :block)

    TYPES = %i[number integer string boolean array object point enum].freeze

    def initialize(kind)
      @kind = kind
      @entries = {}
    end

    def register(name, category:, description:, params: {}, &block)
      raise ArgumentError, "#{@kind} '#{name}' needs a block" unless block

      params.each do |k, spec|
        unless TYPES.include?(spec[:type])
          raise ArgumentError, "#{@kind} '#{name}': param #{k} has unknown type #{spec[:type].inspect}"
        end
      end
      @entries[name.to_s] = Entry.new(name.to_s, category.to_s, description, params, block)
    end

    def names
      @entries.keys.sort
    end

    def size
      @entries.size
    end

    def each_entry(&blk)
      @entries.values.each(&blk)
    end

    def fetch(name)
      e = @entries[name.to_s]
      return e if e

      near = names.select { |n| n.include?(name.to_s) || name.to_s.include?(n) }
      near = names.select { |n| n.split('_').any? { |w| name.to_s.include?(w) } } if near.empty?
      hint = near.empty? ? '' : " Did you mean: #{near.first(5).join(', ')}?"
      raise ArgumentError, "Unknown #{@kind} '#{name}'.#{hint} Call list_#{@kind}s to see all."
    end

    def list(category = nil)
      @entries.values
              .select { |e| category.nil? || category.to_s.empty? || e.category == category.to_s }
              .sort_by { |e| [e.category, e.name] }
              .map { |e| describe(e) }
    end

    def categories
      @entries.values.map(&:category).uniq.sort
    end

    def describe(e)
      {
        name: e.name,
        category: e.category,
        description: e.description,
        params: e.params.map do |k, s|
          h = { name: k.to_s, type: s[:type].to_s }
          h[:default] = s[:default] if s.key?(:default)
          h[:required] = true if s[:required]
          h[:values] = s[:values] if s[:values]
          h[:min] = s[:min] if s.key?(:min)
          h[:max] = s[:max] if s.key?(:max)
          h[:example] = s[:example] if s.key?(:example)
          h[:desc] = s[:desc] if s[:desc]
          h
        end
      }
    end

    # Merges defaults, validates and coerces. Unknown keys are rejected so a
    # typo ("lenght") is reported instead of silently ignored.
    def normalize(entry, given)
      given = (given || {}).each_with_object({}) { |(k, v), h| h[k.to_sym] = v }
      unknown = given.keys - entry.params.keys
      unless unknown.empty?
        raise ArgumentError, "#{entry.name}: unknown parameter(s) #{unknown.join(', ')}. " \
                             "Valid: #{entry.params.keys.join(', ')}"
      end

      entry.params.each_with_object({}) do |(k, spec), out|
        if given.key?(k) && !given[k].nil?
          out[k] = coerce(entry.name, k, spec, given[k])
        elsif spec.key?(:default)
          d = spec[:default]
          out[k] = d.is_a?(Array) || d.is_a?(Hash) ? Marshal.load(Marshal.dump(d)) : d
        elsif spec[:required]
          raise ArgumentError, "#{entry.name}: parameter '#{k}' is required (#{spec[:desc]})"
        else
          out[k] = nil
        end
      end
    end

    def coerce(bname, key, spec, v)
      where = "#{bname}.#{key}"
      case spec[:type]
      when :number
        n = number!(where, v) { Float(v) }
        raise ArgumentError, "#{where}: expected a finite number, got #{v.inspect}" unless n.finite?

        check_range(where, spec, n)
      when :integer
        n = number!(where, v) { v.is_a?(Float) ? Integer(v.round) : (v.is_a?(String) ? Integer(v.strip, 10) : Integer(v)) }
        check_range(where, spec, n)
      when :string
        v.to_s
      when :boolean
        return v if [true, false].include?(v)
        return true if %w[true yes 1 on].include?(v.to_s.downcase)
        return false if %w[false no 0 off].include?(v.to_s.downcase)

        raise ArgumentError, "#{where}: expected true/false, got #{v.inspect}"
      when :array
        raise ArgumentError, "#{where}: expected a list, got #{v.class}" unless v.is_a?(Array)

        v
      when :object
        raise ArgumentError, "#{where}: expected an object, got #{v.class}" unless v.is_a?(Hash)

        v.each_with_object({}) { |(a, b), h| h[a.to_sym] = b }
      when :point
        unless v.is_a?(Array) && [2, 3].include?(v.size) && v.all? { |c| c.is_a?(Numeric) }
          raise ArgumentError, "#{where}: expected [x, y] or [x, y, z] in mm, got #{v.inspect}"
        end

        v.size == 2 ? [v[0].to_f, v[1].to_f, 0.0] : v.map(&:to_f)
      when :enum
        s = v.to_s
        unless spec[:values].map(&:to_s).include?(s)
          raise ArgumentError, "#{where}: must be one of #{spec[:values].join(', ')} (got #{s})"
        end

        s
      end
    rescue TypeError
      raise ArgumentError, "#{where}: invalid value #{v.inspect}"
    end

    # "abc" as a number names the parameter instead of Ruby's bare "invalid value for Float()".
    def number!(where, v)
      yield
    rescue ArgumentError, TypeError, FloatDomainError
      raise ArgumentError, "#{where}: expected a number, got #{v.inspect}"
    end

    def check_range(where, spec, n)
      raise ArgumentError, "#{where}: #{n} is below the minimum #{spec[:min]}" if spec.key?(:min) && n < spec[:min]
      raise ArgumentError, "#{where}: #{n} is above the maximum #{spec[:max]}" if spec.key?(:max) && n > spec[:max]

      n
    end

    # Runs the entry. For builders, the caller wraps this in an undo operation.
    def invoke(name, params, ctx = nil)
      e = fetch(name)
      given = (params || {}).dup
      unique = given.delete('unique') || given.delete(:unique)
      p = normalize(e, given)
      return e.block.call(p) unless ctx
      # Repeats of the same furniture / fixture become copies of one component (same detail, stored once).
      if @kind == 'builder' && !unique && defined?(InstanceCache) && InstanceCache.eligible?(name, p)
        return InstanceCache.build(name, p, ctx) { e.block.call(p, ctx) }
      end

      e.block.call(p, ctx)
    end
  end

  BUILDERS = Registry.new('builder')
  CALCULATORS = Registry.new('calculator')

  def self.builder(name, **opts, &blk)
    BUILDERS.register(name, **opts, &blk)
  end

  def self.calculator(name, **opts, &blk)
    CALCULATORS.register(name, **opts, &blk)
  end

  # What a builder receives besides its parameters.
  class BuildContext
    attr_reader :model, :entities, :notes, :created, :warnings

    def initialize(model, entities = nil)
      @model = model
      @entities = entities || model.active_entities
      @notes = []
      @warnings = []
      @created = []
    end

    # Engineering note returned to Claude (e.g. "footing sized for 150 kPa").
    def note(msg)
      @notes << msg.to_s
    end

    # Something the user should check (clearance below standard, etc.).
    def warn(msg)
      @warnings << msg.to_s
    end

    # Register top-level entities so the reply can list their ids and sizes.
    def track(*ents)
      ents.flatten.compact.each { |e| @created << e unless @created.include?(e) }
      ents.flatten.first
    end

    def mat(key)
      Materials.get(@model, key)
    end

    def tag(key)
      Tags.ensure(@model, key)
    end

    # Call another builder inside the same undo step.
    def build(name, params = {})
      BUILDERS.invoke(name, params, self)
    end

    # Call a calculator.
    def calc(name, params = {})
      CALCULATORS.invoke(name, params)
    end

    # Builds into a different entities collection (e.g. inside a parent group).
    def within(entities)
      sub = BuildContext.new(@model, entities)
      r = yield sub
      @notes.concat(sub.notes)
      @warnings.concat(sub.warnings)
      r
    end
  end
end
