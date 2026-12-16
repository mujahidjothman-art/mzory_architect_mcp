# frozen_string_literal: true

require 'json'

module MzoryArchitect
  # Minimal glTF 2.0 binary (.glb) writer. Pure Ruby (no SketchUp calls), so it
  # is unit-testable. Geometry is stored as non-indexed float32 triangles in
  # metres (Y up), which keeps every SketchUp coordinate to ~0.005 mm at 50 m.
  class GltfWriter
    FLOAT = 5126
    ARRAY_BUFFER = 34_962

    attr_reader :json

    def initialize(generator = 'Mzory Architect MCP')
      @json = { 'asset' => { 'version' => '2.0', 'generator' => generator },
                'scene' => 0, 'scenes' => [{ 'nodes' => [] }] }
      @bin = String.new(encoding: Encoding::BINARY)
      @ext_used = {}
      @lights = []
      @images_by_path = {}
    end

    def push(key, item)
      (@json[key] ||= []) << item
      @json[key].size - 1
    end

    def use_extension(name)
      @ext_used[name] = true
    end

    # Appends raw bytes as a bufferView, 4-byte aligned. Returns its index.
    def add_view(bytes, target = nil)
      @bin << ("\0" * ((4 - @bin.bytesize % 4) % 4))
      view = { 'buffer' => 0, 'byteOffset' => @bin.bytesize, 'byteLength' => bytes.bytesize }
      view['target'] = target if target
      @bin << bytes.b
      push('bufferViews', view)
    end

    def add_accessor(floats, type)
      n = { 'VEC2' => 2, 'VEC3' => 3 }[type]
      view = add_view(floats.pack('e*'), ARRAY_BUFFER)
      acc = { 'bufferView' => view, 'componentType' => FLOAT, 'count' => floats.size / n, 'type' => type }
      if type == 'VEC3'
        cols = (0...n).map { |i| floats.each_slice(n).map { |v| v[i] } }
        acc['min'] = cols.map(&:min)
        acc['max'] = cols.map(&:max)
      end
      push('accessors', acc)
    end

    # Image file (png/jpg) embedded once per path. Returns a texture index.
    def add_texture(path)
      @images_by_path[path] ||= begin
        mime = path.downcase.end_with?('.png') ? 'image/png' : 'image/jpeg'
        view = add_view(File.binread(path))
        img = push('images', { 'bufferView' => view, 'mimeType' => mime, 'name' => File.basename(path) })
        @sampler ||= push('samplers', { 'wrapS' => 10_497, 'wrapT' => 10_497 })
        push('textures', { 'sampler' => @sampler, 'source' => img })
      end
    end

    # pbr: { color: [r,g,b,a] 0..1, metallic:, roughness:, texture: path|nil,
    #        transmission:, ior:, emissive: [r,g,b], emissive_strength: }
    def add_material(name, pbr)
      m = { 'name' => name.to_s, 'doubleSided' => true,
            'pbrMetallicRoughness' => { 'baseColorFactor' => pbr[:color].map { |c| c.to_f.round(4) },
                                        'metallicFactor' => pbr[:metallic].to_f,
                                        'roughnessFactor' => pbr[:roughness].to_f } }
      if pbr[:texture] && File.exist?(pbr[:texture].to_s)
        m['pbrMetallicRoughness']['baseColorTexture'] = { 'index' => add_texture(pbr[:texture]) }
      end
      m['alphaMode'] = 'BLEND' if pbr[:color][3].to_f < 0.999
      ext = {}
      if pbr[:transmission].to_f.positive?
        use_extension('KHR_materials_transmission')
        ext['KHR_materials_transmission'] = { 'transmissionFactor' => pbr[:transmission].to_f }
      end
      if pbr[:ior]
        use_extension('KHR_materials_ior')
        ext['KHR_materials_ior'] = { 'ior' => pbr[:ior].to_f }
      end
      if pbr[:emissive]
        m['emissiveFactor'] = pbr[:emissive].map(&:to_f)
        if pbr[:emissive_strength]
          use_extension('KHR_materials_emissive_strength')
          ext['KHR_materials_emissive_strength'] = { 'emissiveStrength' => pbr[:emissive_strength].to_f }
        end
      end
      m['extensions'] = ext unless ext.empty?
      push('materials', m)
    end

    # prims: [{ material: index|nil, positions: [x,y,z,...], uvs: [u,v,...]|nil }]
    def add_mesh(name, prims)
      out = prims.reject { |pr| pr[:positions].empty? }.map do |pr|
        attrs = { 'POSITION' => add_accessor(pr[:positions], 'VEC3') }
        attrs['TEXCOORD_0'] = add_accessor(pr[:uvs], 'VEC2') if pr[:uvs] && !pr[:uvs].empty?
        p = { 'attributes' => attrs, 'mode' => 4 }
        p['material'] = pr[:material] if pr[:material]
        p
      end
      return nil if out.empty?

      push('meshes', { 'name' => name.to_s, 'primitives' => out })
    end

    def add_light(light)
      use_extension('KHR_lights_punctual')
      @lights << light
      @lights.size - 1
    end

    def add_camera(cam)
      push('cameras', cam)
    end

    # node: { name:, matrix: [16] column-major | nil, mesh:, children:, extras:, camera:, light: }
    def add_node(node)
      n = { 'name' => node[:name].to_s }
      n['matrix'] = node[:matrix].map { |v| v.to_f.round(9) } if node[:matrix] && !identity?(node[:matrix])
      n['mesh'] = node[:mesh] if node[:mesh]
      n['camera'] = node[:camera] if node[:camera]
      n['children'] = node[:children] if node[:children] && !node[:children].empty?
      n['extras'] = node[:extras] if node[:extras] && !node[:extras].empty?
      n['extensions'] = { 'KHR_lights_punctual' => { 'light' => node[:light] } } if node[:light]
      push('nodes', n)
    end

    def add_root(index)
      @json['scenes'][0]['nodes'] << index
    end

    def scene_extras=(h)
      @json['scenes'][0]['extras'] = h
    end

    def identity?(m)
      id = [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]
      m.each_with_index.all? { |v, i| (v.to_f - id[i]).abs < 1e-12 }
    end

    def to_glb
      j = @json.dup
      j['extensions'] = { 'KHR_lights_punctual' => { 'lights' => @lights } } unless @lights.empty?
      j['extensionsUsed'] = @ext_used.keys unless @ext_used.empty?
      @bin << ("\0" * ((4 - @bin.bytesize % 4) % 4))
      j['buffers'] = [{ 'byteLength' => @bin.bytesize }] unless @bin.empty?
      txt = JSON.generate(j).b
      txt << (' ' * ((4 - txt.bytesize % 4) % 4))
      chunks = [txt.bytesize, 0x4E4F534A].pack('VV') + txt
      chunks << [@bin.bytesize, 0x004E4942].pack('VV') + @bin unless @bin.empty?
      [0x46546C67, 2, 12 + chunks.bytesize].pack('VVV') + chunks
    end

    def write(path)
      File.binwrite(path, to_glb)
    end

    # ---------------- coordinate helpers (SketchUp inches Z-up -> glTF m Y-up)

    INCH = 0.0254

    def self.pos(x, y, z)
      [x * INCH, z * INCH, -y * INCH]
    end

    def self.vec(x, y, z)
      [x, z, -y]
    end

    # SketchUp Transformation#to_a (column-major, inches) -> glTF matrix.
    def self.matrix(a)
      ax = vec(a[0], a[1], a[2])
      ay = vec(a[4], a[5], a[6])
      az = vec(a[8], a[9], a[10])
      t = pos(a[12], a[13], a[14])
      w = a[15].to_f.zero? ? 1.0 : a[15].to_f
      t = t.map { |v| v / w }
      cx = ax
      cy = az
      cz = ay.map(&:-@)
      [cx[0], cx[1], cx[2], 0, cy[0], cy[1], cy[2], 0, cz[0], cz[1], cz[2], 0, t[0], t[1], t[2], 1]
    end

    # Node matrix whose local +Z points along `z` (glTF coords) at `origin` (m).
    def self.look_matrix(origin, z, up_hint = [0, 1, 0])
      z = norm(z)
      up = up_hint
      up = [1, 0, 0] if dot(up, z).abs > 0.99
      x = norm(cross(up, z))
      y = cross(z, x)
      [x[0], x[1], x[2], 0, y[0], y[1], y[2], 0, z[0], z[1], z[2], 0, origin[0], origin[1], origin[2], 1]
    end

    def self.norm(v)
      l = Math.sqrt(v.sum { |c| c * c })
      l.zero? ? [0, 0, 1] : v.map { |c| c / l }
    end

    def self.dot(a, b)
      a[0] * b[0] + a[1] * b[1] + a[2] * b[2]
    end

    def self.cross(a, b)
      [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]]
    end

    # Physically based defaults from a material name (library keys and common
    # words). Returns metallic / roughness / transmission / ior / emission.
    def self.pbr_for(name)
      n = name.to_s.downcase
      case n
      when /light_emitter|light_warm_glow|emitter|glow/
        { metallic: 0, roughness: 0.5, emissive_strength: 12.0 }
      when /mirror/ then { metallic: 1, roughness: 0.02 }
      when /glass_frosted/ then { metallic: 0, roughness: 0.35, transmission: 1.0, ior: 1.5 }
      when /glass|glazing/ then { metallic: 0, roughness: 0.02, transmission: 1.0, ior: 1.5 }
      when /water/ then { metallic: 0, roughness: 0.02, transmission: 1.0, ior: 1.33 }
      when /chrome/ then { metallic: 1, roughness: 0.06 }
      when /gold/ then { metallic: 1, roughness: 0.25 }
      when /stainless|brass|copper|bronze/ then { metallic: 1, roughness: 0.3 }
      when /aluminium|aluminum/ then { metallic: 1, roughness: 0.35 }
      when /wrought_iron|steel_structural|rebar/ then { metallic: 0.8, roughness: 0.6 }
      when /steel_black|steel_white|metal/ then { metallic: 0.5, roughness: 0.45 }
      when /marble|quartz|granite|porcelain|ceramic|mosaic|lacquer|terrazzo|sanitary/ then { metallic: 0, roughness: 0.15 }
      when /leather/ then { metallic: 0, roughness: 0.4 }
      when /oak|walnut|wood|parquet|mdf|timber|veneer/ then { metallic: 0, roughness: 0.45 }
      when /fabric|velvet|linen|boucle|rug|cotton|felt|sheer|wool|curtain/ then { metallic: 0, roughness: 0.92 }
      when /rubber/ then { metallic: 0, roughness: 0.8 }
      when /plastic|upvc|appliance/ then { metallic: 0, roughness: 0.35 }
      when /plaster|paint|stucco|gypsum|concrete|block|brick|stone|travertine|limestone|rubble|screed|sand|soil|gravel|asphalt|paver|grass|foliage|bark|roof_tile|render|insulation/
        { metallic: 0, roughness: 0.88 }
      else { metallic: 0, roughness: 0.6 }
      end
    end
  end
end
