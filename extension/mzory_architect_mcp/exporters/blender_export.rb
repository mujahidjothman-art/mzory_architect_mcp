# frozen_string_literal: true

module MzoryArchitect
  # SketchUp -> Blender: writes one .glb that Blender's built-in glTF importer
  # reads in every version (Collada was removed in Blender 5.0). Exact
  # geometry, real-size textures, PBR values from the material names,
  # components as shared meshes (instancing), scenes as cameras, the SketchUp
  # sun as a sun lamp, light fittings as real lamps with their lumens, and
  # every object's tag and proxy name as custom properties for the Blender
  # side (blender/mzory_blender_import.py).
  module BlenderExport
    module_function

    EMITTER = /light_emitter|light_warm_glow/i
    LIGHT_LUMENS = [[/downlight|spot/i, 800, 'spot'], [/chandelier/i, 3000, 'point'], [/pendant/i, 1200, 'point'],
                    [/sconce/i, 400, 'point'], [/led strip|led_strip/i, 600, 'point'], [/floor lamp|floor_lamp/i, 1000, 'point'],
                    [/bollard|lantern/i, 300, 'point']].freeze

    # options: include_hidden (false), tags (array of tag names to keep, nil = all
    # visible), selection_only (false), lights (true), cameras (true)
    def export(model, path, options = {})
      raise ArgumentError, 'path must end with .glb' unless path.to_s.downcase.end_with?('.glb')

      ctx = {
        model: model, w: GltfWriter.new, opts: options, meshes: {}, mats: {}, emitters: {},
        stats: { nodes: 0, meshes: 0, instances_reused: 0, triangles: 0, lights: 0, cameras: 0, proxies: 0,
                 materials: 0, textures: 0 }
      }
      roots = if options[:selection_only] && model.respond_to?(:selection) && model.selection.respond_to?(:to_a) &&
                 !model.selection.to_a.empty?
                model.selection.to_a
              else
                model.entities.to_a
              end
      loose = roots.grep(Sketchup::Face)
      unless loose.empty?
        mi = mesh_for(ctx, [:root], loose, nil, 'Loose geometry')
        ctx[:w].add_root(ctx[:w].add_node(name: 'Loose geometry', mesh: mi)) if mi
      end
      roots.each do |e|
        idx = node_for(ctx, e, nil, [])
        ctx[:w].add_root(idx) if idx
      end
      add_cameras(ctx) unless options[:cameras] == false
      sun = add_sun(ctx)
      ctx[:w].scene_extras = { 'mzory' => { 'exporter' => 'mzory_architect_mcp', 'version' => 1, 'units' => 'm',
                                            'up' => 'Y (glTF) = Z (SketchUp)', 'sun' => sun,
                                            'model' => model.respond_to?(:title) ? model.title.to_s : '' } }
      ctx[:w].write(path)
      ctx[:stats].merge(path: path, bytes: File.size(path))
    end

    def visible?(ctx, e)
      return true if ctx[:opts][:include_hidden]
      return false if e.respond_to?(:hidden?) && e.hidden?

      layer = e.respond_to?(:layer) ? e.layer : nil
      return true if layer.nil?
      return false if layer.respond_to?(:visible?) && !layer.visible?

      tags = ctx[:opts][:tags]
      return true if tags.nil? || tags.empty? || layer.name.to_s == 'Layer0' || layer.name.to_s == 'Untagged'

      tags.include?(layer.name.to_s)
    end

    def instance?(e)
      e.is_a?(Sketchup::Group) || e.is_a?(Sketchup::ComponentInstance)
    end

    def definition_of(e)
      e.respond_to?(:definition) && e.definition ? e.definition : e
    end

    def node_for(ctx, e, inherited, names)
      return nil unless instance?(e)
      return nil if e.respond_to?(:get_attribute) && e.get_attribute('MzoryPerf', 'vault') # proxy_swap's store
      return nil unless visible?(ctx, e)

      defn = full_detail(ctx, e) || definition_of(e)
      ents = defn.respond_to?(:entities) ? defn.entities : e.entities
      mat = e.material || inherited
      name = e.name.to_s.empty? ? defn.name.to_s : e.name.to_s
      chain = names + [name, defn.name.to_s]
      faces = ents.to_a.grep(Sketchup::Face).select { |f| visible?(ctx, f) }
      key = [defn.object_id, mat ? mat.name : nil]
      ctx[:stats][:instances_reused] += 1 if ctx[:meshes].key?(key)
      mi = faces.empty? ? nil : mesh_for(ctx, key, faces, mat, defn.name)
      children = ents.to_a.map { |c| node_for(ctx, c, mat, chain) }.compact
      light = ctx[:opts][:lights] == false ? nil : light_node(ctx, key, chain)
      children << light if light
      extras = { 'mz_tag' => (e.layer ? e.layer.name.to_s : ''), 'mz_definition' => defn.name.to_s }
      proxy = proxy_name(e, defn)
      if proxy
        extras['mz_proxy'] = proxy
        ctx[:stats][:proxies] += 1
      end
      ctx[:stats][:nodes] += 1
      ctx[:w].add_node(name: name, matrix: GltfWriter.matrix(e.transformation.to_a), mesh: mi, children: children,
                       extras: extras)
    end

    # proxy_swap (model-performance) may show a light box in SketchUp; Blender
    # always gets the full-detail definition it keeps in the vault.
    def full_detail(ctx, e)
      return nil unless e.respond_to?(:get_attribute)

      dn = e.get_attribute('MzoryPerf', 'detail')
      return nil if dn.nil? || dn.to_s.empty?

      d = ctx[:model].definitions[dn.to_s]
      ctx[:stats][:full_detail_restored] = ctx[:stats][:full_detail_restored].to_i + 1 if d
      d
    end

    def proxy_name(e, defn)
      a = e.respond_to?(:get_attribute) ? e.get_attribute('mzory', 'proxy') : nil
      a ||= defn.respond_to?(:get_attribute) ? defn.get_attribute('mzory', 'proxy') : nil
      return a.to_s unless a.nil? || a.to_s.empty?

      m = defn.name.to_s.match(/\AMZ PROXY (.+)\z/)
      m ? m[1].strip : nil
    end

    # One glTF mesh per (definition, inherited material): instances share it.
    def mesh_for(ctx, key, faces, inherited, name)
      return ctx[:meshes][key] if ctx[:meshes].key?(key)

      groups = Hash.new { |h, k| h[k] = { positions: [], uvs: [], textured: false } }
      em = { area: 0.0, c: [0.0, 0.0, 0.0], n: [0.0, 0.0, 0.0] }
      faces.each do |f|
        mat = f.material || (f.respond_to?(:back_material) ? f.back_material : nil) || inherited
        g = groups[mat]
        tex = mat && mat.respond_to?(:texture) ? mat.texture : nil
        g[:textured] ||= !tex.nil?
        uvh = own_uv_helper(f, tex)
        axes = tex && !uvh ? face_axes(f) : nil
        tris = triangles(f)
        tris.each do |tri|
          tri.each do |p|
            g[:positions].concat(GltfWriter.pos(p.x, p.y, p.z))
            g[:uvs].concat(uv_of(p, tex, uvh, axes)) if tex
          end
          ctx[:stats][:triangles] += 1
        end
        next unless mat && mat.name.to_s =~ EMITTER

        a = f.area.to_f
        bc = centroid(f)
        n = f.normal
        em[:area] += a
        3.times { |i| em[:c][i] += bc[i] * a }
        em[:n][0] += n.x * a
        em[:n][1] += n.y * a
        em[:n][2] += n.z * a
      end
      ctx[:emitters][key] = em if em[:area].positive?
      prims = groups.map do |mat, g|
        g[:uvs] = nil unless g[:textured] && g[:uvs].size * 3 == g[:positions].size * 2
        { material: material_index(ctx, mat), positions: g[:positions], uvs: g[:uvs] }
      end
      mi = ctx[:w].add_mesh(name, prims)
      ctx[:stats][:meshes] += 1 if mi
      ctx[:meshes][key] = mi
    end

    def triangles(f)
      if f.respond_to?(:mesh)
        m = f.mesh(0)
        m.polygons.map { |poly| poly.map { |i| m.point_at(i.abs) } }
      else
        pts = f.vertices.map(&:position)
        (1...(pts.size - 1)).map { |i| [pts[0], pts[i], pts[i + 1]] }
      end
    end

    def centroid(f)
      pts = f.vertices.map(&:position)
      s = [0.0, 0.0, 0.0]
      pts.each { |p| s[0] += p.x; s[1] += p.y; s[2] += p.z }
      s.map { |v| v / pts.size }
    end

    def own_uv_helper(f, tex)
      return nil unless tex && f.material && f.respond_to?(:get_UVHelper)

      f.get_UVHelper(true, false)
    rescue StandardError
      nil
    end

    def face_axes(f)
      n = f.normal
      a = n.respond_to?(:axes) ? n.axes : nil
      a ? [a[0], a[1]] : nil
    end

    # SketchUp texture coordinates (bottom-left origin, 1 = one tile) -> glTF
    # (top-left origin).
    def uv_of(p, tex, uvh, axes)
      if uvh
        q = uvh.get_front_UVQ(p)
        z = q.z.to_f.zero? ? 1.0 : q.z.to_f
        return [q.x / z, 1.0 - q.y / z]
      end
      tw = tex.respond_to?(:width) && tex.width.to_f.positive? ? tex.width.to_f : 39.37
      th = tex.respond_to?(:height) && tex.height.to_f.positive? ? tex.height.to_f : 39.37
      if axes
        u = p.x * axes[0].x + p.y * axes[0].y + p.z * axes[0].z
        v = p.x * axes[1].x + p.y * axes[1].y + p.z * axes[1].z
        [u / tw, 1.0 - v / th]
      else
        [p.x / tw, 1.0 - p.y / th]
      end
    end

    def material_index(ctx, mat)
      key = mat ? mat.name.to_s : '__default__'
      return ctx[:mats][key] if ctx[:mats].key?(key)

      pbr = GltfWriter.pbr_for(key)
      color = [0.8, 0.8, 0.8, 1.0]
      tex_path = nil
      if mat
        c = mat.color
        alpha = mat.respond_to?(:alpha) ? mat.alpha.to_f : 1.0
        color = [srgb(c.red), srgb(c.green), srgb(c.blue), alpha]
        tex_path = texture_file(mat)
        color = [1.0, 1.0, 1.0, alpha] if tex_path
        color[3] = 1.0 if pbr[:transmission]
      end
      pbr = pbr.merge(color: color, texture: tex_path)
      pbr[:emissive] = color[0, 3] if pbr[:emissive_strength]
      ctx[:stats][:materials] += 1
      ctx[:stats][:textures] += 1 if tex_path
      ctx[:mats][key] = ctx[:w].add_material(key, pbr)
    end

    # glTF factors are linear; SketchUp colours are sRGB 0..255.
    def srgb(v)
      c = v.to_f / 255.0
      c <= 0.04045 ? c / 12.92 : ((c + 0.055) / 1.055)**2.4
    end

    # Keeps the original image when it still exists (full resolution);
    # otherwise asks SketchUp to write the texture out.
    def texture_file(mat)
      tex = mat.texture
      return nil unless tex

      f = tex.filename.to_s
      return f if !f.empty? && File.exist?(f) && f =~ /\.(png|jpe?g)\z/i

      require 'tmpdir'
      out = File.join(Dir.tmpdir, "mz_tex_#{mat.name.to_s.gsub(/[^\w]+/, '_')}#{File.extname(f).downcase == '.jpg' ? '.jpg' : '.png'}")
      tex.respond_to?(:write) && tex.write(out) && File.exist?(out) ? out : nil
    rescue StandardError
      nil
    end

    def light_node(ctx, key, chain)
      em = ctx[:emitters][key]
      return nil unless em

      label = chain.join(' ')
      kind = 'point'
      lumens = 800
      LIGHT_LUMENS.each do |re, lm, k|
        next unless label =~ re

        lumens = lm
        kind = k
        break
      end
      m = label.match(/(\d{2,5})\s*lm/i)
      lumens = m[1].to_i if m
      c = em[:c].map { |v| v / em[:area] }
      n = GltfWriter.vec(*em[:n])
      light = { 'type' => kind, 'intensity' => (lumens / (4 * Math::PI)).round(3), 'color' => [1.0, 0.86, 0.72],
                'name' => "#{kind} #{lumens} lm" }
      light['spot'] = { 'innerConeAngle' => 0.35, 'outerConeAngle' => 0.7 } if kind == 'spot'
      li = ctx[:w].add_light(light)
      ctx[:stats][:lights] += 1
      origin = GltfWriter.pos(*c)
      # a lamp shines along its local -Z: point -Z along the emitter normal
      mat = GltfWriter.look_matrix(origin, n.map(&:-@))
      ctx[:w].add_node(name: "Lamp #{lumens} lm", matrix: mat, light: li, extras: { 'mz_lumens' => lumens })
    end

    def add_cameras(ctx)
      model = ctx[:model]
      list = []
      if model.respond_to?(:pages) && model.pages
        model.pages.each { |pg| list << [pg.name.to_s, pg.camera] if pg.respond_to?(:camera) && pg.camera }
      end
      if model.respond_to?(:active_view) && model.active_view && model.active_view.respond_to?(:camera)
        list << ['Current view', model.active_view.camera]
      end
      list.each do |name, cam|
        e = cam.eye
        t = cam.target
        u = cam.up
        z = GltfWriter.vec(e.x - t.x, e.y - t.y, e.z - t.z)
        mat = GltfWriter.look_matrix(GltfWriter.pos(e.x, e.y, e.z), z, GltfWriter.vec(u.x, u.y, u.z))
        persp = !cam.respond_to?(:perspective?) || cam.perspective?
        cd = if persp
               fov = cam.respond_to?(:fov) ? cam.fov.to_f : 35.0
               fov = 2 * Math.atan(Math.tan(fov * Math::PI / 360) / (16.0 / 9)) * 180 / Math::PI if cam.respond_to?(:fov_is_height?) && !cam.fov_is_height?
               { 'type' => 'perspective', 'name' => name,
                 'perspective' => { 'yfov' => fov * Math::PI / 180, 'znear' => 0.05, 'zfar' => 2000.0, 'aspectRatio' => 16.0 / 9 } }
             else
               h = cam.respond_to?(:height) ? cam.height.to_f * GltfWriter::INCH / 2 : 10.0
               { 'type' => 'orthographic', 'name' => name,
                 'orthographic' => { 'xmag' => h * 16.0 / 9, 'ymag' => h, 'znear' => 0.05, 'zfar' => 2000.0 } }
             end
        ci = ctx[:w].add_camera(cd)
        ctx[:w].add_root(ctx[:w].add_node(name: name, matrix: mat, camera: ci, extras: { 'mz_scene' => name }))
        ctx[:stats][:cameras] += 1
      end
    end

    def add_sun(ctx)
      model = ctx[:model]
      si = model.respond_to?(:shadow_info) ? model.shadow_info : nil
      return nil unless si

      d = si['SunDirection']
      return nil unless d

      dir = GltfWriter.vec(d.x, d.y, d.z)
      li = ctx[:w].add_light('type' => 'directional', 'intensity' => 2400.0, 'color' => [1.0, 0.96, 0.9], 'name' => 'Sun')
      ctx[:w].add_root(ctx[:w].add_node(name: 'Sun (SketchUp shadows)', matrix: GltfWriter.look_matrix([0, 50, 0], dir),
                                        light: li))
      ctx[:stats][:lights] += 1
      { 'direction_to_sun' => dir.map { |v| v.to_f.round(6) }, 'time' => si['ShadowTime'].to_s,
        'latitude' => si['Latitude'], 'longitude' => si['Longitude'] }
    rescue StandardError
      nil
    end
  end
end
