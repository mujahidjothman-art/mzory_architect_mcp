# frozen_string_literal: true

require 'json'
require 'base64'
require 'tmpdir'

module MzoryArchitect
  # Turns one JSON request {"command": "...", "params": {...}} into a Ruby hash
  # result. Every command that changes the model runs inside ONE SketchUp undo
  # operation, so a single Ctrl+Z (or the `undo` command) removes it cleanly.
  module Dispatcher
    module_function

    COMMANDS = %w[
      ping model_info set_units list_entities get_entity delete_entities transform_entities
      set_material set_tag list_tags set_tag_visibility list_materials define_material
      list_builders build list_calculators calc
      create_scene set_camera view_preset zoom_extents set_shadows capture_view
      save_model export_model export_blender undo select quantities run_ruby qc_scan
      list_plugins plugin_commands plugin_run plugin_build library_preview library_insert
    ].freeze

    def handle(request)
      cmd = request['command'].to_s
      params = request['params'] || {}
      raise ArgumentError, "Unknown command '#{cmd}'. Known: #{COMMANDS.join(', ')}" unless COMMANDS.include?(cmd)

      send("cmd_#{cmd}", params)
    end

    def model
      Sketchup.active_model
    end

    # Wraps a block in a named undo step; aborts it if anything fails.
    def operation(name)
      m = model
      m.start_operation(name, true)
      begin
        result = yield
        m.commit_operation
        result
      rescue StandardError
        m.abort_operation
        raise
      end
    end

    # ---------------------------------------------------------------
    # info
    # ---------------------------------------------------------------

    def cmd_ping(_p)
      {
        pong: true,
        extension: VERSION,
        sketchup: Sketchup.version,
        ruby: RUBY_VERSION,
        builders: BUILDERS.size,
        calculators: CALCULATORS.size
      }
    end

    def cmd_model_info(_p)
      m = model
      ents = m.active_entities
      by_type = Hash.new(0)
      ents.each { |e| by_type[e.typename] += 1 }
      u = m.options['UnitsOptions']
      {
        title: m.title,
        path: m.path,
        units: { length_unit: unit_name(u['LengthUnit']), precision: u['LengthPrecision'] },
        top_level_counts: by_type,
        bounds_mm: Units.bounds_to_mm(m.bounds),
        tags: m.layers.map(&:name),
        materials_in_model: m.materials.map(&:name),
        scenes: m.pages.map(&:name),
        selection: m.selection.to_a.map { |e| summarize(e) }.first(50),
        camera: camera_hash(m.active_view.camera)
      }
    end

    def unit_name(code)
      { 0 => 'inches', 1 => 'feet', 2 => 'millimetres', 3 => 'centimetres', 4 => 'metres' }[code] || code.to_s
    end

    # Sets model units (architects in Iraq work in mm or cm).
    def cmd_set_units(p)
      codes = { 'mm' => 2, 'cm' => 3, 'm' => 4, 'inch' => 0, 'feet' => 1 }
      code = codes[p['unit'].to_s] || raise(ArgumentError, "unit must be one of #{codes.keys.join(', ')}")
      u = model.options['UnitsOptions']
      u['LengthFormat'] = 0
      u['LengthUnit'] = code
      u['LengthPrecision'] = (p['precision'] || 0).to_i
      { units: p['unit'] }
    end

    def summarize(e)
      h = { id: e.persistent_id, type: e.typename }
      h[:name] = e.name if e.respond_to?(:name) && !e.name.to_s.empty?
      h[:definition] = e.definition.name if e.is_a?(Sketchup::ComponentInstance)
      h[:tag] = e.layer.name if e.respond_to?(:layer) && e.layer
      h[:material] = e.material.name if e.respond_to?(:material) && e.material
      if e.respond_to?(:bounds)
        b = Units.bounds_to_mm(e.bounds)
        h[:bounds_mm] = b if b
      end
      h
    end

    def cmd_list_entities(p)
      limit = (p['limit'] || 200).to_i
      tag = p['tag']
      type = p['type']
      name_like = p['name_contains'].to_s.downcase
      list = []
      model.active_entities.each do |e|
        next if tag && (!e.respond_to?(:layer) || e.layer.name != tag)
        next if type && e.typename != type
        next if !name_like.empty? && !(e.respond_to?(:name) && e.name.to_s.downcase.include?(name_like))
        next if e.is_a?(Sketchup::Edge) && !p['include_edges']

        list << summarize(e)
        break if list.size >= limit
      end
      { count: list.size, entities: list }
    end

    # Read-only scan for model quality control: every architectural door (group / component named
    # "Door <name> <W>x<H>" by the wall and door builders, at any depth, in world coordinates) and every
    # top-level furniture item, with world bounds in mm. Furniture is not searched for doors (cabinet and
    # wardrobe fronts are also called "Door").
    # The geometry checks themselves run in the Python server (mcp_server/qc.py).
    def cmd_qc_scan(p)
      door_re = Regexp.new(p['door_pattern'] || '\ADoor\b.*\d+x\d+', Regexp::IGNORECASE)
      furn_tags = Array(p['furniture_tags'] || %w[I03-Furniture I04-Interior-Decor])
      limit = (p['limit'] || 2000).to_i
      doors = []
      walk = lambda do |ents, tr, depth|
        ents.each do |e|
          next unless e.is_a?(Sketchup::Group) || e.is_a?(Sketchup::ComponentInstance)
          break if doors.size >= limit

          etr = tr * e.transformation
          if door_re.match?(e.name.to_s)
            bb = Geom::BoundingBox.new
            db = e.definition.bounds
            8.times { |i| bb.add(db.corner(i).transform(etr)) }
            doors << { id: e.persistent_id, name: e.name, bounds_mm: Units.bounds_to_mm(bb) }
            next
          end
          next if e.layer && furn_tags.include?(e.layer.name)

          walk.call(e.definition.entities, etr, depth + 1) if depth < 6
        end
      end
      walk.call(model.active_entities, Geom::Transformation.new, 0)
      furniture = model.active_entities.select do |e|
        (e.is_a?(Sketchup::Group) || e.is_a?(Sketchup::ComponentInstance)) && e.layer && furn_tags.include?(e.layer.name)
      end.first(limit).map { |e| summarize(e).merge(plan_box(e)) }
      tags = furn_tags + [Tags.name_for(:lighting)]
      pieces = model.active_entities.select { |e| e.respond_to?(:definition) && e.layer && tags.include?(e.layer.name) && e.visible? }
      loose = pieces.first(300).map { |e| Support.nearest(model, e).merge(id: e.persistent_id, name: e.name) }
                    .select { |s| s[:gap_mm].nil? || s[:gap_mm] > Support::TOUCH }
      { doors: doors, furniture: furniture, floating: loose }
    end

    # The piece in its own axes: centre of the footprint, rotation and unrotated size, plus the "mzory"
    # attributes written by dna_furniture. Lets check_layout work on a rotated or moved piece.
    def plan_box(e)
      b = e.definition.bounds
      t = e.transformation
      c = b.center.transform(t)
      x = t.xaxis
      o = t.origin
      h = { center_mm: [Units.to_mm(c.x).round(1), Units.to_mm(c.y).round(1)],
            origin_mm: [Units.to_mm(o.x).round(1), Units.to_mm(o.y).round(1), Units.to_mm(o.z).round(1)],
            rotation_deg: (Math.atan2(x.y, x.x) * 180 / Math::PI).round(2),
            local_size_mm: [Units.to_mm(b.width).round(1), Units.to_mm(b.height).round(1), Units.to_mm(b.depth).round(1)] }
      dict = e.attribute_dictionary('mzory')
      if dict
        h[:mzory] = {}
        dict.each_pair { |k, v| h[:mzory][k] = v }
      end
      h
    end

    def find!(id)
      e = model.find_entity_by_persistent_id(id.to_i)
      raise ArgumentError, "No entity with id #{id}" unless e && e.valid?

      e
    end

    def cmd_get_entity(p)
      e = find!(p['id'])
      h = summarize(e)
      if e.respond_to?(:entities)
        h[:children] = e.entities.reject { |c| c.is_a?(Sketchup::Edge) }.first(100).map { |c| summarize(c) }
      end
      h[:volume_m3] = Units.to_m3(e.volume).round(4) if e.respond_to?(:volume) && e.volume.to_f.positive?
      h[:attributes] = e.attribute_dictionary('mzory_architect') if e.respond_to?(:attribute_dictionary)
      h
    end

    def cmd_delete_entities(p)
      ids = Array(p['ids'])
      operation('MCP delete') do
        ents = ids.map { |i| find!(i) }
        ents.each { |e| e.erase! if e.valid? }
        { deleted: ids.size }
      end
    end

    def cmd_transform_entities(p)
      ids = Array(p['ids'])
      operation('MCP transform') do
        t = Geom::Transformation.new
        if p['rotate_deg']
          c = p['rotate_center'] ? Units.pt(*p['rotate_center']) : nil
          ids.each do |i|
            e = find!(i)
            center = c || e.bounds.center
            e.transform!(Geom::Transformation.rotation(center, Geo::Z_AXIS, Units.deg(p['rotate_deg'])))
          end
        end
        if p['scale']
          ids.each do |i|
            e = find!(i)
            e.transform!(Geom::Transformation.scaling(e.bounds.min, p['scale'].to_f))
          end
        end
        if p['move']
          v = p['move']
          t = Geom::Transformation.translation(Geom::Vector3d.new(Units.mm(v[0]), Units.mm(v[1]), Units.mm(v[2] || 0)))
          ids.each { |i| find!(i).transform!(t) }
        end
        { transformed: ids.map { |i| summarize(find!(i)) } }
      end
    end

    def cmd_set_material(p)
      ids = Array(p['ids'])
      operation('MCP material') do
        mat = Materials.get(model, p['material'])
        ids.each do |i|
          e = find!(i)
          e.material = mat
          e.back_material = mat if p['back'] && e.respond_to?(:back_material=)
        end
        { material: mat && mat.name, count: ids.size }
      end
    end

    def cmd_set_tag(p)
      ids = Array(p['ids'])
      operation('MCP tag') do
        layer = Tags.ensure(model, p['tag'])
        ids.each { |i| find!(i).layer = layer }
        { tag: layer.name, count: ids.size }
      end
    end

    def cmd_list_tags(_p)
      {
        tags: model.layers.map { |l| { name: l.name, visible: l.visible? } },
        standard: Tags::STANDARD
      }
    end

    def cmd_set_tag_visibility(p)
      operation('MCP tag visibility') do
        l = Tags.ensure(model, p['tag'])
        l.visible = p['visible'] ? true : false
        { tag: l.name, visible: l.visible? }
      end
    end

    def cmd_list_materials(_p)
      { library: Materials.catalogue, in_model: model.materials.map(&:name) }
    end

    def cmd_define_material(p)
      operation('MCP define material') do
        m = Materials.define(model, name: p['name'].to_s, color: p['color'],
                                    texture_path: p['texture_path'], tile_mm: p['tile_mm'], alpha: p['alpha'])
        { material: m.name }
      end
    end

    # ---------------------------------------------------------------
    # builders & calculators
    # ---------------------------------------------------------------

    def cmd_list_builders(p)
      { categories: BUILDERS.categories, builders: BUILDERS.list(p['category']) }
    end

    def cmd_build(p)
      name = p['builder'].to_s
      BUILDERS.fetch(name) # fail fast before opening an operation
      ctx = BuildContext.new(model)
      ret = operation("MCP #{name}") { BUILDERS.invoke(name, p['params'] || {}, ctx) }
      ctx.track(ret) if ret.is_a?(Sketchup::Entity) || ret.is_a?(Array)
      result = {
        builder: name,
        created: ctx.created.select { |e| e.respond_to?(:valid?) && e.valid? }.map { |e| summarize(e) },
        notes: ctx.notes,
        warnings: ctx.warnings
      }
      result[:data] = ret if ret.is_a?(Hash)
      result
    end

    def cmd_list_calculators(p)
      { categories: CALCULATORS.categories, calculators: CALCULATORS.list(p['category']) }
    end

    def cmd_calc(p)
      { calculator: p['calculator'], result: CALCULATORS.invoke(p['calculator'].to_s, p['params'] || {}) }
    end

    # ---------------------------------------------------------------
    # views, scenes, images
    # ---------------------------------------------------------------

    def camera_hash(c)
      { eye_mm: Units.point_to_mm(c.eye), target_mm: Units.point_to_mm(c.target),
        perspective: c.perspective?, fov: (c.perspective? ? c.fov : nil) }
    end

    def apply_camera(p)
      view = model.active_view
      cam = view.camera
      if p['eye'] && p['target']
        eye = Units.pt(*p['eye'])
        target = Units.pt(*p['target'])
        dir = target - eye
        # straight up/down views need another up vector (Z would be parallel to the view direction)
        up = dir.valid? && dir.normalize.z.abs > 0.999 ? Geo::Y_AXIS : Geo::Z_AXIS
        cam.set(eye, target, up)
      end
      cam.perspective = p['perspective'] unless p['perspective'].nil?
      cam.fov = p['fov'].to_f if p['fov'] && cam.perspective?
      cam
    end

    def cmd_set_camera(p)
      cam = apply_camera(p)
      { camera: camera_hash(cam) }
    end

    # Standard architectural views around the current model.
    def cmd_view_preset(p)
      bb = model.bounds
      raise ArgumentError, 'the model is empty' unless bb.valid?

      c = bb.center
      r = [bb.diagonal, Units.mm(3000)].max
      dirs = {
        'top' => [0, 0, 1], 'front' => [0, -1, 0], 'back' => [0, 1, 0], 'left' => [-1, 0, 0],
        'right' => [1, 0, 0], 'iso' => [-1, -1, 0.8], 'iso_back' => [1, 1, 0.8], 'eye_level' => [-1, -1, 0.0]
      }
      d = dirs[p['preset'].to_s] || raise(ArgumentError, "preset must be one of #{dirs.keys.join(', ')}")
      v = Geom::Vector3d.new(*d).normalize
      eye = c.offset(v, r * 1.2)
      eye = Geom::Point3d.new(eye.x, eye.y, Units.mm(1600)) if p['preset'] == 'eye_level'
      up = p['preset'] == 'top' ? Geo::Y_AXIS : Geo::Z_AXIS
      cam = model.active_view.camera
      cam.set(eye, p['preset'] == 'eye_level' ? Geom::Point3d.new(c.x, c.y, Units.mm(1600)) : c, up)
      cam.perspective = !%w[top front back left right].include?(p['preset'].to_s)
      model.active_view.zoom_extents unless p['preset'] == 'eye_level'
      { camera: camera_hash(cam) }
    end

    def cmd_zoom_extents(_p)
      model.active_view.zoom_extents
      { camera: camera_hash(model.active_view.camera) }
    end

    def cmd_create_scene(p)
      operation('MCP scene') do
        apply_camera(p) if p['eye'] && p['target']
        name = p['name'].to_s
        existing = name.empty? ? nil : model.pages.find { |pg| pg.name == name }
        if existing
          existing.update # re-save the current view into the same scene (no duplicates)
          page = existing
        else
          page = model.pages.add(name.empty? ? nil : name)
        end
        page.description = p['description'].to_s if p['description']
        { scene: page.name, updated: !existing.nil?, scenes: model.pages.map(&:name) }
      end
    end

    # Sun and shadows. Defaults to Duhok, Kurdistan Region of Iraq.
    def cmd_set_shadows(p)
      si = model.shadow_info
      si['DisplayShadows'] = p.key?('on') ? (p['on'] ? true : false) : true
      si['Latitude'] = (p['latitude'] || 36.867).to_f
      si['Longitude'] = (p['longitude'] || 42.988).to_f
      si['TZOffset'] = (p['tz_offset'] || 3).to_f
      if p['month'] || p['hour']
        t = Time.utc(Time.now.year, (p['month'] || 6).to_i, (p['day'] || 21).to_i,
                     (p['hour'] || 14).to_i, (p['minute'] || 0).to_i)
        si['ShadowTime'] = t
      end
      { shadows: si['DisplayShadows'], latitude: si['Latitude'], longitude: si['Longitude'] }
    end

    # Renders the current view to PNG and returns it so Claude can SEE the model.
    def cmd_capture_view(p)
      w = (p['width'] || 1280).to_i.clamp(320, 3840)
      h = (p['height'] || 720).to_i.clamp(240, 2160)
      path = p['path'].to_s.empty? ? File.join(Dir.tmpdir, "mcp_view_#{Time.now.to_i}.png") : p['path'].to_s
      model.active_view.zoom_extents if p['zoom_extents']
      ok = model.active_view.write_image(filename: path, width: w, height: h, antialias: true, transparent: false)
      raise 'SketchUp could not write the image' unless ok && File.exist?(path)

      out = { path: path, width: w, height: h }
      out[:png_base64] = Base64.strict_encode64(File.binread(path)) unless p['return_image'] == false
      out
    end

    def cmd_save_model(p)
      path = p['path'].to_s
      if path.empty?
        raise ArgumentError, 'model has never been saved; give a path ending in .skp' if model.path.to_s.empty?

        done = model.save
      else
        raise ArgumentError, 'path must end with .skp' unless path.downcase.end_with?('.skp')

        done = p['copy'] ? model.save_copy(path) : model.save(path)
      end
      raise ArgumentError, "SketchUp refused to save to #{path.empty? ? model.path : path} (folder missing, no permission, or file in use)" if done == false

      { saved: path.empty? ? model.path : path }
    end

    def cmd_export_model(p)
      path = p['path'].to_s
      ext = File.extname(path).downcase
      allowed = %w[.dae .obj .fbx .3ds .dwg .dxf .stl .ifc .kmz .png .jpg .pdf]
      raise ArgumentError, "export path must end with one of #{allowed.join(' ')}" unless allowed.include?(ext)

      ok = model.export(path, false)
      raise "export to #{ext} failed (some formats need SketchUp Pro)" unless ok

      { exported: path }
    end

    # One .glb for Blender (exact geometry, instancing, PBR, lamps, cameras,
    # sun, tags and proxy names). See exporters/blender_export.rb.
    def cmd_export_blender(p)
      path = p['path'].to_s
      raise ArgumentError, 'path must end with .glb' unless File.extname(path).downcase == '.glb'

      dir = File.dirname(path)
      raise ArgumentError, "folder does not exist: #{dir}" unless File.directory?(dir)

      opts = { include_hidden: p['include_hidden'] == true, selection_only: p['selection_only'] == true,
               tags: p['tags'].is_a?(Array) ? p['tags'].map(&:to_s) : nil,
               lights: p['lights'] != false, cameras: p['cameras'] != false }
      BlenderExport.export(model, path, opts)
    end

    def cmd_undo(p)
      n = (p['steps'] || 1).to_i.clamp(1, 50)
      n.times { Sketchup.undo }
      { undone: n }
    end

    def cmd_select(p)
      sel = model.selection
      sel.clear
      Array(p['ids']).each { |i| sel.add(find!(i)) }
      { selected: sel.size }
    end

    # ---------------------------------------------------------------
    # quantity take-off (BOQ)
    # ---------------------------------------------------------------

    # Volumes of solid groups/components (m3) and their counts, summed by tag
    # and by material, plus face areas by material (m2) for finishes.
    def cmd_quantities(p)
      tag_filter = p['tag']
      rows = []
      walk = lambda do |ents, tr, depth|
        ents.each do |e|
          next unless e.is_a?(Sketchup::Group) || e.is_a?(Sketchup::ComponentInstance)
          next if tag_filter && e.layer.name != tag_filter && depth.zero?

          vol = e.respond_to?(:volume) ? e.volume.to_f : -1
          if vol.positive?
            rows << {
              id: e.persistent_id,
              name: (e.name.to_s.empty? && e.respond_to?(:definition) ? e.definition.name : e.name).to_s,
              tag: e.layer.name,
              material: e.material ? e.material.name : nil,
              volume_m3: Units.to_m3(vol).round(4)
            }
          elsif depth < 6
            sub = e.respond_to?(:definition) ? e.definition.entities : e.entities
            walk.call(sub, tr * e.transformation, depth + 1)
          end
        end
      end
      walk.call(model.active_entities, Geom::Transformation.new, 0)
      by_tag = Hash.new(0.0)
      by_mat = Hash.new(0.0)
      rows.each do |r|
        by_tag[r[:tag]] += r[:volume_m3]
        by_mat[r[:material] || '(default)'] += r[:volume_m3]
      end
      {
        items: rows.first((p['limit'] || 500).to_i),
        total_items: rows.size,
        volume_by_tag_m3: by_tag.transform_values { |v| v.round(3) },
        volume_by_material_m3: by_mat.transform_values { |v| v.round(3) },
        note: 'Only closed (solid) groups and components report a volume. Sizes are model sizes, ' \
              'without waste factors.'
      }
    end

    # ---------------------------------------------------------------
    # guarded Ruby
    # ---------------------------------------------------------------

    BLOCKED = /\b(system|exec|spawn|fork|syscall|popen|Open3|Process|Kernel\.open|IO\.|File\.(delete|unlink|write|rename|open|binwrite|chmod)|FileUtils|Dir\.(delete|rmdir|unlink|chdir)|exit!?|abort|at_exit|require|require_relative|load|eval|instance_eval|class_eval|module_eval|binding|ObjectSpace|Socket|TCPSocket|TCPServer|Net::|URI|open-uri|send_action|quit|Win32|Fiddle|WIN32OLE|ENV|\$stdin|\$0|remove_const|define_method|__send__|public_send|send)\b|`|%x/.freeze

    # A small, clean object to evaluate code in, with handy helpers.
    class RubyBox
      def model
        Sketchup.active_model
      end

      def ents
        model.active_entities
      end

      def mm(v)
        Units.mm(v)
      end

      def pt(x, y, z = 0)
        Units.pt(x, y, z)
      end

      def mat(key)
        Materials.get(model, key)
      end

      def tag(key)
        Tags.ensure(model, key)
      end

      def build(name, params = {})
        BUILDERS.invoke(name, params, BuildContext.new(model))
      end
    end

    # ---------------------------------------------------------------
    # other extensions installed in this SketchUp
    # ---------------------------------------------------------------

    def cmd_list_plugins(p)
      q = p['query'].to_s.downcase
      per = PluginHost.commands.group_by { |c| c[:folder].downcase }
      shared = PluginHost.commands.group_by { |c| PluginHost.slug(c[:plugin]) }
      list = PluginHost.extensions.map do |e|
        n = (per[e[:folder].downcase] || shared[PluginHost.slug(e[:name].sub(/\AFredo6 /, ''))] || []).size
        e.merge(commands: n)
      end
      # old single-file plugins do not register an extension; they still have commands
      known = list.map { |e| e[:folder].downcase }
      (per.keys - known).sort.each do |f|
        next if f =~ /libfredo6/

        list << { name: f, version: '', creator: '', description: 'plugin without an extension record', loaded: true, folder: f, commands: per[f].size }
      end
      list = list.select { |e| "#{e[:name]} #{e[:description]} #{e[:creator]}".downcase.include?(q) } unless q.empty?
      { count: list.size, plugins: list.sort_by { |e| e[:name].downcase }, recipes: PluginRecipes.list }
    end

    def cmd_plugin_commands(p)
      list = PluginHost.commands
      list = list.select { |c| PluginHost.matches?(c, p['plugin']) } unless p['plugin'].to_s.empty?
      q = p['query'].to_s.downcase
      list = list.select { |c| "#{c[:command]} #{c[:tip]} #{c[:plugin]}".downcase.include?(q) } unless q.empty?
      { count: list.size, commands: list.first(250).map { |c| c.reject { |k, _| %i[object folder].include?(k) } } }
    end

    def cmd_plugin_run(p)
      raise ArgumentError, 'command is missing' if p['command'].to_s.strip.empty?

      ents = Array(p['ids']).map { |id| find!(id) }
      inside = p['open'] ? find!(p['open']) : nil
      r = PluginHost.run(p, ents, inside)
      r.merge(new: r[:new].select(&:valid?).first(30).map { |e| summarize(e) })
    end

    def cmd_plugin_build(p)
      r = PluginRecipes.run(p['recipe'].to_s, p['params'] || {})
      e = r.delete(:entity)
      r[:created] = summarize(e) if e && e.valid?
      { recipe: p['recipe'] }.merge(r)
    end

    # ---------------------------------------------------------------
    # the user's own .skp library (indexed by the MCP server)
    # ---------------------------------------------------------------

    def cmd_library_preview(p)
      Library.preview(p)
    end

    def cmd_library_insert(p)
      ctx = BuildContext.new(model)
      data = operation("MCP library #{File.basename(p['path'].to_s, '.*')}") { Library.insert(model, p, ctx) }
      { created: ctx.created.select(&:valid?).map { |e| summarize(e) }, notes: ctx.notes, warnings: ctx.warnings }
        .merge(data)
    end

    def cmd_run_ruby(p)
      code = p['code'].to_s
      raise ArgumentError, 'code is empty' if code.strip.empty?

      if !Settings.unrestricted_ruby? && code =~ BLOCKED
        raise SecurityError, "Blocked for safety: '#{Regexp.last_match(0)}'. Use the builders, or enable " \
                             "'Allow unrestricted Ruby' in Extensions > Architect MCP (not recommended)."
      end

      result = operation('MCP Ruby') { RubyBox.new.instance_eval(code, 'mcp_run_ruby', 1) }
      text = result.is_a?(String) ? result : result.inspect
      { result: text[0, 8000] }
    end
  end
end
