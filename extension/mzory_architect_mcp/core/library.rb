# frozen_string_literal: true

require 'base64'
require 'tmpdir'

module MzoryArchitect
  # Models from the user's own .skp library (indexed and searched by the MCP server, mcp_server/library.py).
  # Here: the thumbnail SketchUp keeps in a .skp, and placing a library model as a component.
  module Library
    DICT = 'mzory_library'
    HEAVY_FACES = 150_000
    FACE_COUNT_LIMIT = 500_000

    module_function

    def check_path!(path)
      path = path.to_s
      raise ArgumentError, 'path must be a .skp file' unless path.downcase.end_with?('.skp')
      raise ArgumentError, "file not found: #{path}" unless File.file?(path)

      path
    end

    def preview(p)
      path = check_path!(p['path'])
      png = File.join(Dir.tmpdir, "mzory_lib_#{Time.now.to_i}_#{rand(1_000_000)}.png")
      ok = Sketchup.save_thumbnail(path, png)
      raise "SketchUp could not read a thumbnail from #{File.basename(path)}" unless ok && File.file?(png)

      out = { path: path, name: File.basename(path, '.*'), png_base64: Base64.strict_encode64(File.binread(png)) }
      begin
        File.delete(png)
      rescue SystemCallError
        nil
      end
      out
    end

    def same_file?(a, b)
      File.expand_path(a.to_s).downcase == File.expand_path(b.to_s).downcase
    end

    # Loads the file once per model: a second insert of the same file reuses its definition.
    def definition_for(model, path)
      d = model.definitions.find { |x| same_file?(x.get_attribute(DICT, 'path'), path) }
      return [d, true] if d && d.valid?

      d = begin
        model.definitions.load(path, allow_newer: true) # SketchUp 2021.1+: files from newer versions too
      rescue ArgumentError, TypeError
        model.definitions.load(path)
      end
      raise "SketchUp could not load #{File.basename(path)}" unless d

      d.set_attribute(DICT, 'path', path)
      [d, false]
    end

    def count_faces(ents, seen = {}, limit = FACE_COUNT_LIMIT)
      n = 0
      ents.each do |e|
        if e.is_a?(Sketchup::Face)
          n += 1
        elsif e.is_a?(Sketchup::Group) || e.is_a?(Sketchup::ComponentInstance)
          n += count_faces(e.definition.entities, seen, limit - n)
        end
        break if n >= limit
      end
      n
    end

    def insert(model, p, ctx)
      path = check_path!(p['path'])
      defn, reused = definition_for(model, path)
      b = defn.bounds
      raise "#{File.basename(path)} is empty" unless b.valid? && b.diagonal.positive?

      size = [b.width, b.height, b.depth].map { |v| Units.to_mm(v) }
      scale = p['scale'] ? p['scale'].to_f : 1.0
      fit = p['fit_mm']
      if fit.is_a?(Array) && !p['scale']
        ratios = fit.first(3).each_with_index.map { |f, i| f && size[i].positive? ? f.to_f / size[i] : nil }.compact
        scale = ratios.min if ratios.any?
      end
      raise ArgumentError, "scale must be positive, got #{scale}" unless scale.positive?

      anchor = case p['anchor'].to_s
               when 'min' then b.min
               when 'origin' then Geom::Point3d.new(0, 0, 0)
               else Geom::Point3d.new(b.center.x, b.center.y, b.min.z)
               end
      at = Units.pt(*(p['origin'] || [0, 0, 0]))
      t = Geom::Transformation.translation(Geom::Vector3d.new(at.x, at.y, at.z)) *
          Geom::Transformation.rotation(Geom::Point3d.new(0, 0, 0), Geo::Z_AXIS, Units.deg(p['rotation'] || 0)) *
          Geom::Transformation.scaling(scale) *
          Geom::Transformation.translation(Geom::Vector3d.new(-anchor.x, -anchor.y, -anchor.z))
      inst = ctx.entities.add_instance(defn, t)
      inst.name = (p['name'] || File.basename(path, '.*')).to_s
      inst.layer = Tags.ensure(model, p['tag'] || :furniture)
      inst.set_attribute(DICT, 'path', path)
      ctx.track(inst)

      placed = size.map { |v| (v * scale).round(1) }
      faces = count_faces(defn.entities)
      ctx.warn("#{inst.name}: #{faces}+ faces - heavy; consider a render proxy (skill model-performance)") if faces >= HEAVY_FACES
      if placed.max > 6000
        ctx.warn("#{inst.name} is #{placed.map(&:round).join(' x ')} mm - drawn in other units? give fit_mm or scale")
      elsif placed.max.positive? && placed.max < 50
        ctx.warn("#{inst.name} is only #{placed.map(&:round).join(' x ')} mm - drawn in metres? give fit_mm or scale")
      end
      { definition: defn.name, reused_definition: reused, scale: scale.round(4), model_size_mm: size.map { |v| v.round(1) },
        placed_size_mm: placed, faces: faces }
    end
  end
end
