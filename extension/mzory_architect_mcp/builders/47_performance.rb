# frozen_string_literal: true

module MzoryArchitect
  # Speed without losing detail. These tools never simplify geometry:
  #  * performance_audit     - finds what makes the model heavy (read only)
  #  * display_mode          - fast "work" display vs full "presentation" display
  #  * groups_to_components  - identical groups share ONE definition (exact match only)
  #  * proxy_swap            - heavy components shown as light boxes while you work,
  #                            the full-detail definition is kept and swapped back
  module Perf
    module_function

    DICT = 'MzoryPerf'
    VAULT_TAG = 'Z09-Detail-Vault'
    PROXY_SUFFIX = ' [proxy]'

    def children(ents)
      ents.to_a.select { |e| e.is_a?(Sketchup::Group) || e.is_a?(Sketchup::ComponentInstance) }
    end

    def defn_of(e)
      e.respond_to?(:definition) && e.definition ? e.definition : nil
    end

    def ents_of(e)
      e.is_a?(Sketchup::Group) ? e.entities : e.definition.entities
    end

    # Faces drawn by one copy of a definition, nested content included.
    def faces_in(ents, memo, depth = 0)
      own = ents.to_a.count { |x| x.is_a?(Sketchup::Face) }
      return own if depth > 12

      own + children(ents).sum do |c|
        d = defn_of(c)
        key = d ? d.object_id : c.object_id
        memo[key] ||= faces_in(ents_of(c), memo, depth + 1)
      end
    end

    def edges_in(ents)
      ents.to_a.count { |x| x.is_a?(Sketchup::Edge) }
    end

    def r(v)
      (v.to_f * 25.4).round(2) # inch -> mm, 0.01 mm
    end

    # Exact geometric signature of a group's content in its LOCAL axes: every
    # face (vertices, material), every loose edge, every nested child (with its
    # transformation). Two groups merge only if these strings are identical.
    def signature(ents, depth = 0)
      parts = []
      ents.to_a.each do |x|
        case x
        when Sketchup::Face
          pts = x.vertices.map { |v| q = v.position; [r(q.x), r(q.y), r(q.z)] }.sort
          parts << "F#{pts.inspect}#{x.material ? x.material.name : '-'}"
        when Sketchup::Edge
          a = x.start.position
          b = x.end.position
          parts << "E#{[[r(a.x), r(a.y), r(a.z)], [r(b.x), r(b.y), r(b.z)]].sort.inspect}"
        when Sketchup::Group, Sketchup::ComponentInstance
          m = x.transformation.to_a.map { |v| v.to_f.round(6) }
          inner = depth > 10 ? x.object_id.to_s : signature(ents_of(x), depth + 1)
          parts << "C#{m.inspect}#{x.material ? x.material.name : '-'}{#{inner}}"
        end
      end
      parts.sort.join('|')
    end

    # Groups at the top level with identical content. A cheap key (face and
    # edge counts, local size) filters first; the exact signature is computed
    # only inside buckets of 2+, so big models stay quick to audit.
    def identical_sets(model, min = 2)
      buckets = Hash.new { |h, k| h[k] = [] }
      model.entities.grep(Sketchup::Group).each do |g|
        next if g.get_attribute(DICT, 'vault')

        b = g.definition.bounds # Entities has no #bounds in SketchUp 2022
        size = b.valid? ? [r(b.max.x - b.min.x), r(b.max.y - b.min.y), r(b.max.z - b.min.z)] : []
        buckets[[faces_in(g.entities, {}), edges_in(g.entities), size]] << g
      end
      sets = []
      buckets.values.select { |a| a.size >= min }.each do |a|
        a.group_by { |g| signature(g.entities) }.values.each { |s| sets << s if s.size >= min }
      end
      sets
    end

    def vault(model)
      g = model.entities.to_a.find { |e| e.is_a?(Sketchup::Group) && e.get_attribute(DICT, 'vault') }
      return g if g

      g = model.entities.add_group
      g.name = 'MZ detail vault (do not delete)'
      g.set_attribute(DICT, 'vault', true)
      tag = model.layers[VAULT_TAG] || model.layers.add(VAULT_TAG)
      tag.visible = false
      g.layer = tag
      g
    end

    def proxy_def(model, d)
      name = d.name + PROXY_SUFFIX
      model.definitions[name] || begin
        b = d.bounds
        pd = model.definitions.add(name)
        w = [r(b.max.x) - r(b.min.x), 1].max
        dd = [r(b.max.y) - r(b.min.y), 1].max
        h = [r(b.max.z) - r(b.min.z), 1].max
        g = pd.entities.add_group
        Geo.raw_box(g.entities, r(b.min.x), r(b.min.y), r(b.min.z), w, dd, h)
        Geo.style(g, name: 'Proxy box', material: '#B9C3CC')
        pd.set_attribute(DICT, 'detail', d.name)
        pd
      end
    end
  end

  builder('performance_audit',
          category: 'performance',
          description: 'Read-only health check of the open model: total faces drawn, the heaviest definitions ' \
                       '(faces x copies), identical groups that could share one component, huge textures, unused ' \
                       'definitions/materials and slow display settings, with a fix for each. Changes nothing.',
          params: {
            top: { type: :integer, default: 10, min: 1, max: 50, desc: 'how many heaviest items to list' },
            texture_limit: { type: :integer, default: 2048, min: 256, desc: 'flag textures larger than this (px)' },
            origin_limit_m: { type: :number, default: 1000, min: 10, desc: 'flag a model whose centre is farther than this from the origin' },
            loose_limit: { type: :integer, default: 5000, min: 1, desc: 'flag more loose (ungrouped) top-level edges than this' }
          }) do |p, ctx|
    model = ctx.model
    memo = {}
    usage = Hash.new { |h, k| h[k] = { copies: 0, faces: 0, name: '', kind: '' } }
    walk = lambda do |ents, depth|
      Perf.children(ents).each do |c|
        d = Perf.defn_of(c)
        key = d ? d.object_id : c.object_id
        u = usage[key]
        u[:copies] += 1
        u[:faces] = memo[key] ||= Perf.faces_in(Perf.ents_of(c), memo)
        u[:name] = c.is_a?(Sketchup::Group) ? (c.name.to_s.empty? ? 'Group' : c.name) : d.name
        u[:kind] = c.is_a?(Sketchup::Group) ? 'group' : 'component'
        walk.call(Perf.ents_of(c), depth + 1) if depth < 4 && c.is_a?(Sketchup::Group)
      end
    end
    walk.call(model.entities, 0)
    total = Perf.faces_in(model.entities, {})
    heavy = usage.values.map { |u| u.merge(drawn_faces: u[:faces] * u[:copies]) }
                 .sort_by { |u| -u[:drawn_faces] }.first(p[:top])
                 .map { |u| u.merge(share_pct: total.positive? ? (100.0 * u[:drawn_faces] / total).round(1) : 0) }
    dups = Perf.identical_sets(model)
               .map { |a| { name: a.first.name, copies: a.size, faces_each: Perf.faces_in(a.first.entities, {}) } }
               .sort_by { |x| -x[:copies] * x[:faces_each] }
    big_tex = model.materials.to_a.select { |m| m.texture && [m.texture.image_width, m.texture.image_height].max > p[:texture_limit] }
                   .map { |m| { material: m.name, px: [m.texture.image_width, m.texture.image_height] } }
    unused_defs = model.definitions.to_a.count { |d| d.count_instances.zero? && !d.name.end_with?(Perf::PROXY_SUFFIX) }
    ro = model.rendering_options
    si = model.shadow_info
    display = { shadows: si['DisplayShadows'] ? true : false, profiles: ro['DrawSilhouettes'] ? true : false,
                fog: ro['DisplayFog'] ? true : false, depth_cue: ro['DrawDepthQue'] ? true : false }
    tips = []
    tips << "Faces drawn: #{total}. Under ~1-2 million SketchUp stays fluid on a GTX-class GPU (rule of thumb)."
    tips << 'Heaviest item first: run proxy_swap on heavy components while modelling (detail is kept).' if heavy.any? { |h| h[:share_pct] >= 20 }
    tips << "#{dups.size} sets of identical groups: run groups_to_components (exact match, no geometry change)." if dups.any?
    tips << "#{big_tex.size} textures above #{p[:texture_limit]} px: in Preferences > Graphics untick 'Use maximum texture size' (display only, files keep full resolution)." if big_tex.any?
    tips << "#{unused_defs} unused definitions: Window > Model Info > Statistics > Purge Unused." if unused_defs.positive?
    tips << 'Run work_mode work while modelling (heavy tags hidden, shadows/profiles/fog off) and work_mode present before images.' if display.values.any?
    origin_m = 0.0
    b = model.bounds
    if b && !(b.respond_to?(:empty?) && b.empty?)
      c = [0, 1, 2].map { |i| (b.min.to_a[i] + b.max.to_a[i]) / 2.0 }
      origin_m = (Math.sqrt(c.sum { |v| v * v }) * 0.0254).round(1)
    end
    if origin_m > p[:origin_limit_m]
      tips << "Model centre is #{origin_m} m from the origin: move it (and its georeference) near 0,0,0 - far " \
              'coordinates cause camera clipping, jitter and inference errors. Positions relative to each other are unchanged.'
    end
    loose_edges = model.entities.grep(Sketchup::Edge).size
    loose_faces = model.entities.grep(Sketchup::Face).size
    if loose_edges > p[:loose_limit]
      tips << "#{loose_edges} loose top-level edges (typical of an imported DWG/DXF): group the import, put it on its own " \
              'tag, and clean it (purge, explode blocks you do not need, delete hidden layers) in a separate file first.'
    end
    tips << 'Keep the Outliner window closed on big models; hide tags you are not working on (work_mode work does it in one step).'
    ctx.note(tips.join(' '))
    { total_faces_drawn: total, heaviest: heavy, identical_groups: dups.first(p[:top]), big_textures: big_tex,
      unused_definitions: unused_defs, display: display, origin_distance_m: origin_m,
      loose_top_level: { edges: loose_edges, faces: loose_faces }, advice: tips }
  end

  builder('display_mode',
          category: 'performance',
          description: 'Switches the viewport between a fast "work" mode (shadows, profiles, fog and depth cue off) ' \
                       'and "presentation" (restores exactly the settings saved before work mode). "interior" = for images ' \
                       'of closed rooms: edges and cast shadows off (the ceiling would block the sun and flatten everything), ' \
                       'faces shaded by the sun so cushions and folds show their form. Geometry, ' \
                       'materials and scenes are not touched.',
          params: {
            mode: { type: :enum, values: %w[work presentation interior], default: 'work' }
          }) do |p, ctx|
    model = ctx.model
    ro = model.rendering_options
    si = model.shadow_info
    keys = %w[DrawSilhouettes DisplayFog DrawDepthQue]
    look = { ro => { 'EdgeDisplayMode' => 0, 'DrawSilhouettes' => false, 'DrawDepthQue' => false },
             si => { 'DisplayShadows' => false, 'UseSunForAllShading' => true, 'Dark' => 50, 'Light' => 50 } }
    if p[:mode] == 'interior'
      unless model.get_attribute(Perf::DICT, 'before_interior')
        was = look.map { |owner, set| set.keys.map { |k| [k, owner[k]] }.to_h }
        model.set_attribute(Perf::DICT, 'before_interior', JSON.generate(was))
      end
      look.each { |owner, set| set.each { |k, v| owner[k] = v } }
      ctx.note('Interior look on. Turn the light with set_shadows (time) so it comes from the window side; display_mode presentation puts everything back.')
    elsif p[:mode] == 'presentation' && (raw = model.get_attribute(Perf::DICT, 'before_interior'))
      look.keys.zip(JSON.parse(raw)).each { |owner, set| set.each { |k, v| owner[k] = v unless v.nil? } }
      model.set_attribute(Perf::DICT, 'before_interior', nil)
      ctx.note('Display settings restored as they were before the interior look.')
    elsif p[:mode] == 'work'
      unless model.get_attribute(Perf::DICT, 'saved')
        saved = keys.map { |k| [k, ro[k] ? true : false] }.to_h
        saved['DisplayShadows'] = si['DisplayShadows'] ? true : false
        model.set_attribute(Perf::DICT, 'saved', saved.to_a.flatten.map(&:to_s).join(','))
      end
      keys.each { |k| ro[k] = false }
      si['DisplayShadows'] = false
      ctx.note('Work mode: shadows, profiles, fog and depth cue off. Run display_mode presentation before images.')
    else
      raw = model.get_attribute(Perf::DICT, 'saved')
      if raw
        Hash[*raw.split(',')].each do |k, v|
          on = v == 'true'
          if k == 'DisplayShadows'
            si[k] = on
          else
            ro[k] = on
          end
        end
        model.set_attribute(Perf::DICT, 'saved', nil)
        ctx.note('Presentation mode: display settings restored as they were before work mode.')
      else
        si['DisplayShadows'] = true
        ro['DrawSilhouettes'] = true
        ctx.note('No saved settings: shadows and profiles turned on.')
      end
    end
    { mode: p[:mode], shadows: si['DisplayShadows'] ? true : false, profiles: ro['DrawSilhouettes'] ? true : false }
  end

  builder('groups_to_components',
          category: 'performance',
          description: 'Finds top-level groups whose content is IDENTICAL (every vertex to 0.01 mm, materials, nested ' \
                       'parts) and makes them copies of one shared component, so SketchUp stores and processes the ' \
                       'geometry once. Nothing is simplified; names, tags, materials and positions are kept. ' \
                       'apply false = report only.',
          params: {
            apply: { type: :boolean, default: false, desc: 'false = list what would change' },
            min_copies: { type: :integer, default: 2, min: 2 }
          }) do |p, ctx|
    model = ctx.model
    sets = Perf.identical_sets(model, p[:min_copies])
    report = sets.map { |a| { name: a.first.name, copies: a.size, faces_each: Perf.faces_in(a.first.entities, {}) } }
    saved = report.sum { |x| x[:faces_each] * (x[:copies] - 1) }
    if p[:apply]
      sets.each do |a|
        first = a.first
        inst = first.to_component
        d = inst.definition
        d.name = first.name.to_s.empty? ? 'MZ shared' : first.name if d.respond_to?(:name=)
        a[1..-1].each do |g|
          n = g.parent_entities.add_instance(d, g.transformation)
          n.name = g.name
          n.layer = g.layer
          n.material = g.material if g.material
          g.erase!
          ctx.track(n)
        end
        ctx.track(inst)
      end
      ctx.note("#{sets.size} sets merged; ~#{saved} duplicated faces now stored once. Geometry is unchanged.")
    else
      ctx.note("Report only: #{sets.size} sets of identical groups, ~#{saved} duplicated faces. Run with apply true.")
    end
    ctx.warn('Edit one copy and all copies change: right-click > Make Unique on a copy you want different.') if p[:apply] && sets.any?
    { sets: report, duplicated_faces: saved, applied: p[:apply] }
  end

  builder('proxy_swap',
          category: 'performance',
          description: 'Level-of-detail without losing detail: "proxy" shows every component heavier than ' \
                       'min_faces (furniture, trees, chandeliers, cars) as a light bounding box while you model; the ' \
                       'full definitions are kept untouched in a hidden vault so Purge cannot delete them; ' \
                       '"detail" swaps every proxy back to the original before rendering or capture_view.',
          params: {
            mode: { type: :enum, values: %w[proxy detail], default: 'proxy' },
            min_faces: { type: :integer, default: 3000, min: 1, desc: 'only components at least this heavy' },
            names: { type: :array, default: [], desc: 'optional: only definitions whose name contains one of these' }
          }) do |p, ctx|
    model = ctx.model
    memo = {}
    swapped = []
    instances = []
    collect = lambda do |ents, depth|
      Perf.children(ents).each do |c|
        next if c.is_a?(Sketchup::Group) && c.get_attribute(Perf::DICT, 'vault')

        instances << c if c.is_a?(Sketchup::ComponentInstance)
        collect.call(Perf.ents_of(c), depth + 1) if c.is_a?(Sketchup::Group) && depth < 6
      end
    end
    collect.call(model.entities, 0)
    if p[:mode] == 'proxy'
      v = nil
      instances.each do |i|
        d = i.definition
        next if d.name.end_with?(Perf::PROXY_SUFFIX)
        next if p[:names].any? && p[:names].none? { |n| d.name.downcase.include?(n.to_s.downcase) }

        f = memo[d.object_id] ||= Perf.faces_in(d.entities, {})
        next if f < p[:min_faces]

        v ||= Perf.vault(model)
        unless v.entities.to_a.any? { |x| x.is_a?(Sketchup::ComponentInstance) && x.definition == d }
          v.entities.add_instance(d, Geom::Transformation.new)
        end
        i.definition = Perf.proxy_def(model, d)
        i.set_attribute(Perf::DICT, 'detail', d.name)
        swapped << { name: d.name, faces: f }
      end
      ctx.note("#{swapped.size} heavy instances shown as proxies; their full definitions are kept in the hidden vault. " \
               'Run proxy_swap detail before render or capture_view.')
    else
      instances.each do |i|
        dn = i.get_attribute(Perf::DICT, 'detail')
        next unless dn

        d = model.definitions[dn]
        unless d
          ctx.warn("Original definition '#{dn}' not found: proxy left in place.")
          next
        end
        i.definition = d
        i.set_attribute(Perf::DICT, 'detail', nil)
        swapped << { name: dn }
      end
      ctx.note("#{swapped.size} proxies swapped back to full detail.")
    end
    total = swapped.sum { |s| s[:faces].to_i }
    { mode: p[:mode], instances: swapped.size, faces_hidden_from_view: total,
      by_definition: swapped.group_by { |s| s[:name] }.map { |k, a| { name: k, copies: a.size } } }
  end
end
