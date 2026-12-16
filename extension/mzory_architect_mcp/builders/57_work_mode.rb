# frozen_string_literal: true

module MzoryArchitect
  # One switch for a fluid viewport while modelling, and one switch back to the full model before images.
  # Nothing is simplified or deleted: tags are only hidden, display effects only turned off, and heavy components
  # (optional) only shown as boxes while their full definitions stay in the model. "present" restores exactly what
  # was there before "work".
  module WorkMode
    HEAVY_TAGS = %i[furniture decor lighting landscape].freeze
    WORK_SCENE = 'MZ Work (fast)'
    PRESENT_SCENE = 'MZ Present (full)'

    module_function

    def flag(name, fallback)
      Object.const_defined?(name) ? Object.const_get(name) : fallback
    end

    # Rendering options + shadows + tag visibility; never the camera, so switching scenes does not move the view.
    def scene_flags
      flag(:PAGE_USE_RENDERING_OPTIONS, 2) | flag(:PAGE_USE_SHADOWINFO, 4) | flag(:PAGE_USE_LAYER_VISIBILITY, 32)
    end

    def tag_names(model, list)
      list.map { |k| Tags.name_for(k) }.compact.uniq.select { |n| model.layers[n] }
    end

    def hidden_by_us(model)
      raw = model.get_attribute(Perf::DICT, 'work_tags')
      raw.to_s.empty? ? [] : raw.split("\n")
    end

    def in_work?(model)
      model.get_attribute(Perf::DICT, 'work_mode') ? true : false
    end

    def enter(ctx, p)
      model = ctx.model
      hide = p[:hide].empty? ? HEAVY_TAGS : p[:hide]
      keep = tag_names(model, p[:keep])
      names = tag_names(model, hide) - keep
      active = model.respond_to?(:active_layer) ? model.active_layer : nil
      names.reject! { |n| active && active.name == n }
      newly = names.select { |n| model.layers[n].visible? }
      newly.each { |n| model.layers[n].visible = false }
      model.set_attribute(Perf::DICT, 'work_tags', (hidden_by_us(model) | newly).join("\n"))
      ctx.build('display_mode', 'mode' => 'work')
      proxies = 0
      if p[:proxies]
        r = ctx.build('proxy_swap', 'mode' => 'proxy', 'min_faces' => p[:min_faces])
        proxies = r[:instances].to_i
        model.set_attribute(Perf::DICT, 'work_proxies', true) if proxies.positive?
      end
      model.set_attribute(Perf::DICT, 'work_mode', true)
      ctx.note("Work mode: hid #{newly.size} heavy tag(s) (#{newly.join(', ')}), shadows/profiles/fog off" \
               "#{proxies.positive? ? ", #{proxies} heavy component(s) shown as boxes" : ''}. " \
               'Nothing was deleted or simplified. Run work_mode present before images or capture_view.')
      { hidden_tags: newly, proxies: proxies }
    end

    def leave(ctx)
      model = ctx.model
      shown = hidden_by_us(model).select { |n| model.layers[n] }
      shown.each { |n| model.layers[n].visible = true }
      model.set_attribute(Perf::DICT, 'work_tags', nil)
      ctx.build('display_mode', 'mode' => 'presentation')
      restored = 0
      if model.get_attribute(Perf::DICT, 'work_proxies')
        restored = ctx.build('proxy_swap', 'mode' => 'detail')[:instances].to_i
        model.set_attribute(Perf::DICT, 'work_proxies', nil)
      end
      model.set_attribute(Perf::DICT, 'work_mode', nil)
      ctx.note("Present mode: #{shown.size} tag(s) shown again, display settings restored" \
               "#{restored.positive? ? ", #{restored} proxies back to full detail" : ''}.")
      { shown_tags: shown, proxies_restored: restored }
    end

    def save_scene(model, name)
      pg = model.pages[name]
      if pg
        pg.update(scene_flags)
      else
        pg = model.pages.add(name, scene_flags)
      end
      pg.use_camera = false if pg.respond_to?(:use_camera=)
      pg
    end
  end

  builder('work_mode',
          category: 'performance',
          description: 'Fast modelling without losing accuracy. "work": hides the heavy tags you are not editing ' \
                       '(furniture, decor, lighting, landscape by default), turns shadows/profiles/fog off and, with ' \
                       'proxies true, shows heavy components as boxes (full definitions kept). "present": restores ' \
                       'exactly what was there. "scenes": saves two scenes, "MZ Work (fast)" and "MZ Present (full)", ' \
                       'that switch tags and display without moving the camera. "status": reports the current state.',
          params: {
            mode: { type: :enum, values: %w[work present scenes status], default: 'work' },
            hide: { type: :array, default: [], desc: 'tag keys or names to hide in work mode (default: heavy entourage tags)' },
            keep: { type: :array, default: [], desc: 'tags to keep visible even if listed in hide (the ones you are editing)' },
            proxies: { type: :boolean, default: false, desc: 'also show heavy components as light boxes while working' },
            min_faces: { type: :integer, default: 3000, min: 1, desc: 'proxy only components at least this heavy' }
          }) do |p, ctx|
    model = ctx.model
    case p[:mode]
    when 'work'
      r = WorkMode.enter(ctx, p)
      { mode: 'work' }.merge(r)
    when 'present'
      r = WorkMode.leave(ctx)
      { mode: 'present' }.merge(r)
    when 'scenes'
      was_work = WorkMode.in_work?(model)
      WorkMode.leave(ctx) if was_work
      WorkMode.enter(ctx, p.merge(proxies: false))
      WorkMode.save_scene(model, WorkMode::WORK_SCENE)
      WorkMode.leave(ctx)
      WorkMode.save_scene(model, WorkMode::PRESENT_SCENE)
      ctx.note("Scenes '#{WorkMode::WORK_SCENE}' and '#{WorkMode::PRESENT_SCENE}' saved (tags + display, no camera). " \
               'Click them to switch; turn off scene transitions (Model Info > Animation) for an instant switch.')
      { mode: 'scenes', scenes: [WorkMode::WORK_SCENE, WorkMode::PRESENT_SCENE] }
    else
      ro = model.rendering_options
      si = model.shadow_info
      hidden = model.layers.to_a.reject(&:visible?).map(&:name)
      proxies = model.definitions.to_a.select { |d| d.name.end_with?(Perf::PROXY_SUFFIX) }.sum { |d| d.instances.size }
      state = { work_mode: WorkMode.in_work?(model), hidden_tags: hidden, hidden_by_work_mode: WorkMode.hidden_by_us(model),
                shadows: si['DisplayShadows'] ? true : false, profiles: ro['DrawSilhouettes'] ? true : false,
                proxies_in_view: proxies, total_faces: Perf.faces_in(model.entities, {}) }
      ctx.note(state[:work_mode] ? 'Model is in work mode: run work_mode present before images.' : 'Model is in full (present) mode.')
      { mode: 'status' }.merge(state)
    end
  end
end
