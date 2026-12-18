# frozen_string_literal: true

require 'json'

module MzoryArchitect
  # Ready recipes on top of PluginHost: build real geometry with the extensions the user installed.
  # Every recipe names the extension it needs; when it is missing or refuses to work, the error says so.
  module PluginRecipes
    RECIPES = {
      'tube' => { needs: 'JHS Powerbar', desc: 'round tube along points or a curve (chandelier arms, rails, table frames)',
                  params: 'points [[x,y,z]..] or id of a group holding a curve, diameter 20, precision 12, smooth true' },
      'loft' => { needs: 'Curviloft', desc: 'smooth surface through two or more sections (vases, lamps, legs, shells)',
                  params: 'sections [{center,radius,sides,normal} | {points,closed}], thickness 0' },
      'loft_path' => { needs: 'Curviloft', desc: 'surface from the first section to the last along a path (horns, taps, arms)',
                       params: 'sections (2), path [[x,y,z]..], thickness 0' },
      'skin' => { needs: 'Curviloft', desc: 'surface stretched between 3 or 4 boundary curves (seat shells, canopies, drapes)',
                  params: 'curves [[[x,y,z]..]..] that meet at their ends, thickness 0' },
      'thicken' => { needs: 'JointPushPull', desc: 'gives a curved surface a real thickness', params: 'id of the surface group, thickness 20' },
      'bend' => { needs: 'TrueBend', desc: 'bends a straight group into an arc (curved sofas, benches, counters, ceilings)',
                  params: 'id, angle 90 (positive = ends come forward to +Y), segments 24' },
      'smooth' => { needs: 'Artisan', desc: 'subdivides and smooths a rough mesh into a soft form', params: 'id, iterations 2' },
      'gypsum_ceiling' => { needs: 'Gypsum Ceiling System',
                            desc: 'a complete suspended ceiling from a template of the user\'s own extension (frames, coves, LED, spots)',
                            params: 'length, width, height, at [x,y,z] room corner on the floor, angle 0, preset frame_cove' }
    }.freeze

    module_function

    def host
      PluginHost
    end

    def model
      Sketchup.active_model
    end

    def available?(name)
      case name
      when 'tube' then !command_or_nil('Lines to Tube [D. Bur]', 'jhs').nil?
      when 'loft', 'loft_path', 'skin' then !command_or_nil('Loft by Spline', 'Curviloft').nil?
      when 'thicken' then defined?(::JointPushPull) && ::JointPushPull.respond_to?(:Api_call)
      when 'bend' then defined?(::TT::Plugins::TrueBend::Bender) ? true : false
      when 'smooth' then !command_or_nil('Subdivide and Smooth', 'artisan').nil?
      when 'gypsum_ceiling' then defined?(::MJ::GypsumCeiling) && ::MJ::GypsumCeiling.respond_to?(:show_dialog)
      end ? true : false
    end

    def command_or_nil(text, plugin)
      host.find(text, plugin)
    rescue ArgumentError
      nil
    end

    def list
      RECIPES.map { |k, v| { recipe: k, ready: available?(k) }.merge(v) }
    end

    def run(name, p)
      info = RECIPES[name] || raise(ArgumentError, "Unknown recipe '#{name}'. Recipes: #{RECIPES.keys.join(', ')}")
      unless available?(name)
        raise PluginMissing, "هذه الوصفة تحتاج الإضافة «#{info[:needs]}» وهي غير مثبتة أو غير مفعّلة في SketchUp. " \
                             "(needs the extension '#{info[:needs]}')"
      end

      send("make_#{name}", p)
    end

    class PluginMissing < StandardError; end
    class PluginFailed < StandardError; end

    # ------------------------------------------------------------------ helpers

    def pt(v)
      Geom::Point3d.new(Units.mm(v[0]), Units.mm(v[1]), Units.mm(v[2] || 0))
    end

    def new_group(p, default)
      g = model.active_entities.add_group
      g.name = (p['name'] || default).to_s
      g
    end

    def draw_section(ents, s)
      if s['radius']
        n = s['normal'] || [0, 0, 1]
        ents.add_circle(pt(s['center'] || [0, 0, 0]), Geom::Vector3d.new(n), Units.mm(s['radius']), (s['sides'] || 24).to_i)
      else
        pts = s['points'].map { |q| pt(q) }
        pts << pts.first if s['closed'] != false && pts.first.distance(pts.last) > 0.001
        ents.add_curve(pts)
      end
    end

    def finish(group, p, extra = {})
      model.start_operation('Extension result', true, false, true)
      if p['material']
        m = Materials.get(model, p['material'])
        paint(group, m)
      end
      group.name = p['name'].to_s if p['name']
      group.layer = Tags.ensure(model, p['tag']) if p['tag']
      model.commit_operation
      { entity: group }.merge(extra)
    end

    # Paints bare faces too: a material on a group alone does not show on faces the extension painted.
    def paint(group, mat)
      group.material = mat
      each_face(group) do |f|
        f.material = nil
        f.back_material = nil
      end
    end

    def each_face(group, depth = 0, &blk)
      group.definition.entities.each do |e|
        if e.is_a?(Sketchup::Face) then blk.call(e)
        elsif e.respond_to?(:definition) && depth < 4 then each_face(e, depth + 1, &blk)
        end
      end
    end

    def face_count(group)
      n = 0
      each_face(group) { n += 1 }
      n
    end

    def soften(ents, angle = 50.0)
      ents.grep(Sketchup::Edge).each do |e|
        next unless e.faces.size == 2 && e.faces[0].normal.angle_between(e.faces[1].normal) < angle * Math::PI / 180.0

        e.soft = true
        e.smooth = true
      end
    end

    def run_tool(text, plugin, group, what)
      cmd = host.find(text, plugin)
      r = nil
      2.times do # the first launch after SketchUp starts only wakes the extension up
        r = host.with_selection([], inside: group) { host.start(cmd[:object].proc, finish: true) }
        return r if face_count(group).positive?
      end

      group.erase! if group.valid?
      raise PluginFailed, "#{plugin} made no surface from these #{what}. #{(r[:messages] + [r[:error]]).compact.join(' ')}".strip
    end

    # Moves what the tool made up into our group and drops the construction curves.
    def keep_result(group)
      ents = group.entities
      subs = ents.grep(Sketchup::Group)
      loose = ents.grep(Sketchup::Edge).select { |e| e.faces.empty? }
      ents.erase_entities(loose) unless loose.empty?
      subs.each(&:explode) if subs.size == 1
      soften(ents)
      group
    end

    # ------------------------------------------------------------------ recipes

    def make_tube(p)
      g = new_group(p, 'Tube')
      if p['id']
        src = model.find_entity_by_persistent_id(p['id'].to_i)
        raise ArgumentError, "No entity with id #{p['id']}" unless src

        src.definition.entities.grep(Sketchup::Edge).map { |e| [e.start.position, e.end.position] }.each { |a, b| g.entities.add_line(a, b) }
      else
        raise ArgumentError, 'tube needs points (two or more) or id' if Array(p['points']).size < 2

        g.entities.add_curve(p['points'].map { |q| pt(q) })
      end
      cmd = host.find('Lines to Tube [D. Bur]', 'jhs')
      r = host.with_selection([], inside: g, take: 'edges') do
        host.start(cmd[:object].proc, inputs: { 'Create group' => 'Yes', 'Each tube' => 'No',
                                                'Diameter' => Units.mm(p['diameter'] || 20).to_l, 'Precision' => (p['precision'] || 12).to_i })
      end
      raise PluginFailed, "The tube command made nothing. #{(r[:messages] + [r[:error]]).compact.join(' ')}" if face_count(g).zero?

      g.entities.grep(Sketchup::Group).each(&:explode)
      loose = g.entities.grep(Sketchup::Edge).select { |e| e.faces.empty? }
      g.entities.erase_entities(loose) unless loose.empty?
      soften(g.entities) unless p['smooth'] == false
      finish(g, p)
    end

    def make_loft(p)
      raise ArgumentError, 'loft needs at least two sections' if Array(p['sections']).size < 2

      g = new_group(p, 'Loft')
      p['sections'].each { |s| draw_section(g.entities, s) }
      run_tool('Loft by Spline', 'Curviloft', g, 'sections')
      thicken_if(keep_result(g), p)
    end

    def make_loft_path(p)
      raise ArgumentError, 'loft_path needs two sections and a path' if Array(p['sections']).size < 2 || Array(p['path']).size < 2

      g = new_group(p, 'Loft along path')
      p['sections'].each { |s| draw_section(g.entities, s) }
      g.entities.add_curve(p['path'].map { |q| pt(q) })
      run_tool('Loft along path', 'Curviloft', g, 'sections and path')
      thicken_if(keep_result(g), p)
    end

    def make_skin(p)
      raise ArgumentError, 'skin needs three or four curves' unless (3..4).cover?(Array(p['curves']).size)

      g = new_group(p, 'Skin')
      p['curves'].each { |c| g.entities.add_curve(c.map { |q| pt(q) }) }
      run_tool('Skin Contours', 'Curviloft', g, 'curves')
      thicken_if(keep_result(g), p)
    end

    def thicken_if(group, p)
      thicken(group, p['thickness'].to_f) if p['thickness'].to_f.abs > 0.01
      finish(group, p, faces: face_count(group))
    end

    def thicken(group, t)
      unless available?('thicken')
        raise PluginMissing, "Thickness needs the extension 'JointPushPull'. The surface itself was made; call again without thickness."
      end
      before = face_count(group)
      host.with_selection([], inside: group, take: 'faces') do
        host.answering(nil, true, false, inputs: [], messages: [], blocked: []) do
          ::JointPushPull.Api_call('J', model.selection, Units.mm(t), nil, 'T', 'A', false)
        end
      end
      raise PluginFailed, 'JointPushPull did not thicken this surface.' if face_count(group) <= before

      soften(group.definition.entities, 40.0)
      group
    end

    def make_thicken(p)
      g = fetch_group(p)
      thicken(g, (p['thickness'] || 20).to_f)
      finish(g, p, faces: face_count(g))
    end

    def fetch_group(p)
      g = model.find_entity_by_persistent_id(p['id'].to_i)
      raise ArgumentError, "No group with id #{p['id']}" unless g.respond_to?(:definition)

      g
    end

    # Bends around the middle of the piece, which stays where it was and keeps facing the same way.
    def make_bend(p)
      g = fetch_group(p)
      angle = (p['angle'] || 90).to_f
      raise ArgumentError, 'angle must be between 1 and 359 degrees (negative bends the other way)' unless (1..359).cover?(angle.abs)

      keep = g.transformation
      b = g.definition.bounds
      tb = ::TT::Plugins::TrueBend
      model.start_operation('Bend', true)
      g.transformation = Geom::Transformation.new
      y = angle.positive? ? 1 : -1
      bender = tb::Bender.new(g, tb::Segment.new(b.min, Geom::Point3d.new(b.max.x, b.min.y, b.min.z)), Geom::Vector3d.new(0, -1, 0))
      bender.bend(Geom::Vector3d.new(0, y * 10, 0))
      bender.angle = angle.abs * Math::PI / 180.0
      bender.subdivisions = (p['segments'] || 24).to_i
      r = bender.commit
      r.transformation = keep * r.transformation
      model.commit_operation
      finish(r, p, faces: face_count(r))
    rescue StandardError
      model.abort_operation
      raise
    end

    def make_smooth(p)
      g = fetch_group(p)
      before = face_count(g)
      mat = g.material
      cmd = host.find('Subdivide and Smooth', 'artisan')
      r = host.with_selection([g]) { host.start(cmd[:object].proc, values: [(p['iterations'] || 2).to_i], finish: true) }
      raise PluginFailed, "Artisan changed nothing. #{r[:messages].join(' ')}" if !g.valid? || face_count(g) <= before

      model.start_operation('Extension result', true, false, true)
      drop_cage(g)
      g.material = mat
      model.commit_operation
      finish(g, p, faces: face_count(g))
    end

    # Artisan keeps the rough mesh as a see-through cage around the smooth one; only the smooth one is wanted.
    def drop_cage(group)
      ents = group.definition.entities
      smooth = ents.grep(Sketchup::ComponentInstance).find { |c| c.layer.name =~ /subsurf/i }
      return if smooth.nil?

      cage = ents.to_a.select { |e| e.layer.name =~ /proxy/i }
      ents.erase_entities(cage.grep(Sketchup::Edge))
      ents.erase_entities(cage.select(&:valid?)) if cage.any?(&:valid?)
      smooth.explode.each { |e| e.layer = model.layers[0] if e.valid? && e.respond_to?(:layer=) }
      ents.grep(Sketchup::Face).each { |f| f.material = nil if f.material && f.material.name =~ /subsurf/i }
    end

    # The template is worked out by the extension's own window (it opens, builds and closes by itself), so the answer
    # comes a moment later: the caller asks again with known: [...] until `entity` is there.
    def make_gypsum_ceiling(p)
      gc = ::MJ::GypsumCeiling
      if p['known']
        made = gc.ceilings(model).reject { |c| p['known'].include?(c[:pid]) }.first
        return { pending: true, known: p['known'] } if made.nil?

        dlg = gc.instance_variable_get(:@dlg)
        dlg.close if dlg && p['keep_window'] != true
        return finish(model.find_entity_by_persistent_id(made[:pid]), p, preset: made[:preset])
      end
      known = gc.ceilings(model).map { |c| c[:pid] }
      at = p['at'] || [0, 0, 0]
      room = { L: (p['length'] || 5000) / 10.0, W: (p['width'] || 4000) / 10.0, H: (p['height'] || 3000) / 10.0,
               ox: at[0] / 10.0, oy: at[1] / 10.0, oz: (at[2] || 0) / 10.0, ang: (p['angle'] || 0).to_f }
      code = "(function(){Object.assign(state.room,#{JSON.generate(room)});var q=PRESETS.find(function(z){return z.id===" \
             "#{JSON.generate((p['preset'] || 'frame_cove').to_s)};});if(!q)return;state.preset=q.id;state.editPid=null;" \
             "state.elements=q.make(state.room.L,state.room.W,{});document.getElementById('asCeiling').checked=false;" \
             'update();if(!document.getElementById("btnBuild").disabled)sketchup.build(payload());})()'
      gc.show_dialog
      tries = 0
      timer = UI.start_timer(0.3, true) do
        tries += 1
        if gc.instance_variable_get(:@ready)
          UI.stop_timer(timer)
          gc.instance_variable_get(:@dlg).execute_script(code)
        elsif tries > 60
          UI.stop_timer(timer)
        end
      end
      { pending: true, known: known }
    end
  end
end
