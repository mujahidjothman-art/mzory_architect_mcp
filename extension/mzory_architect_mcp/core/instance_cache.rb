# frozen_string_literal: true

module MzoryArchitect
  # Same detail, stored once. When a furniture / fixture builder is called again with the SAME parameters (only the
  # position or rotation differ), the second piece is not modelled again: the first one becomes a component and
  # every repeat is a copy (instance) of it. SketchUp keeps one geometry in memory and in the file, however many
  # chairs, lamps or trees there are. Nothing is simplified.
  #
  # Safe by design:
  #  * only builders listed in BUILDERS, only when the result is one group placed exactly by origin + rotation
  #    (checked on the first build - otherwise that builder is never cached);
  #  * the origin height (z) is part of the key, because some pieces are measured from it;
  #  * `unique: true` in the params builds an independent copy (for a piece you will edit by hand).
  module InstanceCache
    DICT = 'MzoryInstance'
    BUILDERS = %w[
      chair table nightstand dresser bed_bench styling_props sofa armchair coffee_table bed wardrobe tv_unit bookshelf
      toilet basin_vanity towel_rail bathtub kitchen_appliance
      pendant chandelier wall_sconce floor_lamp downlight outdoor_bollard garden_lantern_post
      tree shrub planter fountain classical_column
    ].freeze

    @first = {}  # [model id, key] => the first group built with that key (not yet a component)
    @skip = {}   # builders whose output is not placed purely by origin + rotation

    module_function

    def eligible?(name, p)
      BUILDERS.include?(name) && p.key?(:origin) && !@skip[name]
    end

    def key(name, p)
      o = p[:origin] || [0, 0, 0]
      rest = p.reject { |k, _| %i[origin rotation].include?(k) }.sort_by { |k, _| k.to_s }
      "#{name}|z#{(o[2] || 0).to_f.round(1)}|#{rest.inspect}|code#{code_stamp}"
    end

    # Changes whenever a builder file changes (update, fix, reload), so a model never keeps reusing a
    # component made by older builder code: the next call builds the new geometry.
    def code_stamp
      Dir[File.join(__dir__, '..', 'builders', '*.rb')].map { |f| File.mtime(f).to_i }.max.to_i
    rescue StandardError
      0
    end

    def placement(p)
      o = p[:origin] || [0, 0, 0]
      t = Geom::Transformation.translation(Geom::Vector3d.new(Units.mm(o[0].to_f), Units.mm(o[1].to_f),
                                                              Units.mm((o[2] || 0).to_f)))
      r = p[:rotation].to_f
      r.zero? ? t : t * Geom::Transformation.rotation(Geo::ORIGIN, Geo::Z_AXIS, Units.deg(r))
    end

    def same?(t1, t2)
      t1.to_a.zip(t2.to_a).all? { |a, b| (a.to_f - b.to_f).abs < 1e-6 }
    end

    def definition_for(model, k)
      model.definitions.to_a.find do |d|
        d.respond_to?(:valid?) && d.valid? && d.get_attribute(DICT, 'key') == k && d.entities.length.positive?
      end
    end

    def unique_name(model, base)
      defs = model.definitions
      return defs.unique_name(base) if defs.respond_to?(:unique_name)

      n = base
      i = 1
      while defs[n]
        i += 1
        n = "#{base} ##{i}"
      end
      n
    end

    def copy_of(d, ctx, p)
      inst = ctx.entities.add_instance(d, placement(p))
      inst.name = d.get_attribute(DICT, 'name').to_s
      ln = d.get_attribute(DICT, 'layer')
      inst.layer = ctx.model.layers[ln] if ln && ctx.model.layers[ln]
      mn = d.get_attribute(DICT, 'material')
      inst.material = ctx.model.materials[mn] if mn && ctx.model.materials[mn]
      ctx.note("#{inst.name}: identical to an earlier piece - placed as another copy of component '#{d.name}' " \
               '(full detail, stored once). Pass unique: true for an independent piece.')
      ctx.track(inst)
    end

    def build(name, p, ctx)
      model = ctx.model
      k = key(name, p)
      d = definition_for(model, k)
      return copy_of(d, ctx, p) if d

      slot = [model.object_id, k]
      first = @first[slot]
      if first && first.valid?
        @first.delete(slot)
        layer = first.layer ? first.layer.name : nil
        mat = first.material ? first.material.name : nil
        gname = first.name.to_s
        inst = first.to_component
        d = inst.definition
        d.name = unique_name(model, "MZ #{gname.empty? ? name : gname}")
        d.set_attribute(DICT, 'key', k)
        d.set_attribute(DICT, 'name', gname)
        d.set_attribute(DICT, 'layer', layer) if layer
        d.set_attribute(DICT, 'material', mat) if mat
        inst.name = gname
        return copy_of(d, ctx, p)
      end
      ret = yield
      if ret.is_a?(Sketchup::Group) && ret.valid?
        if same?(ret.transformation, placement(p))
          @first[slot] = ret
        else
          @skip[name] = true
        end
      end
      ret
    end

    def reset!
      @first.clear
      @skip.clear
    end
  end
end
