# frozen_string_literal: true

module MzoryArchitect
  # Documentation scenes in one call: a cut plan and a reflected ceiling view
  # per level, the four exterior elevations, and four interior elevations per
  # room. Each scene stores its own section plane (on a hidden tag, which still
  # cuts) and a parallel-projection camera. Adapted from the create_scenes idea
  # of 2ez4gcx/sketchup-mcp (MIT).
  module DocKit
    module_function

    SECTION_TAG = 'Z03-Sections'

    def section_tag(model)
      t = model.layers.find { |l| l.name == SECTION_TAG } || model.layers.add(SECTION_TAG)
      t.visible = false if t.respond_to?(:visible=)
      t
    end

    def camera(eye, target, up, height_mm)
      cam = Sketchup::Camera.new(Units.pt(*eye), Units.pt(*target), up)
      cam.perspective = false
      cam.height = Geo.mm(height_mm) if cam.respond_to?(:height=)
      cam
    end

    # Adds a scene with the given section plane (or none) and camera.
    def page(model, name, section, cam, description)
      model.entities.active_section_plane = section
      model.active_view.camera = cam
      existing = model.pages.find { |pg| pg.name == name }
      model.pages.erase(existing) if existing
      pg = model.pages.add(name)
      pg.use_section_planes = true if pg.respond_to?(:use_section_planes=)
      pg.description = description if pg.respond_to?(:description=)
      pg
    end

    # Show only the named tags (plus Layer0); returns the previous visibility to restore.
    def only_tags(model, names)
      prev = {}
      model.layers.each do |l|
        next unless l.respond_to?(:visible=)

        prev[l] = l.visible?
        l.visible = names.include?(l.name) || l.name == 'Layer0' || l.name == 'Untagged' if l.name != SECTION_TAG
      end
      prev
    end

    def restore_tags(prev)
      prev.each { |l, v| l.visible = v }
    end

    def cut(model, tag, point, normal, name)
      sp = model.entities.add_section_plane([Units.pt(*point), Geom::Vector3d.new(*normal)])
      sp.layer = tag
      sp.name = name if sp.respond_to?(:name=)
      sp
    end
  end

  builder('documentation_scenes',
          category: 'presentation',
          description: 'Creates the drawing scenes in one call: per level a cut plan (section 1200 mm above FFL, ' \
                       'looking down) and a ceiling plan (ceilings and lights seen from above, cut under the next slab), the four exterior ' \
                       'elevations, and four interior elevations for every room you list - each scene with its own ' \
                       'section plane on the hidden tag Z03-Sections and a parallel camera. Re-running replaces them.',
          params: {
            levels: { type: :array, default: [0], desc: 'finished floor levels, mm, e.g. [0, 3680]' },
            cut_height: { type: :number, default: 1200, min: 300, desc: 'plan cut above each FFL, mm' },
            storey_height: { type: :number, default: 3680, min: 2400, desc: 'floor-to-floor, for the ceiling cut, mm' },
            kinds: { type: :array, default: %w[plan ceiling elevations rooms], desc: 'any of plan, ceiling, elevations, rooms' },
            rooms: { type: :array, default: [],
                     desc: 'interior elevations: [{"name":"Salon","rect":[x0,y0,x1,y1],"level":0,"height":3200}, ...]' },
            prefix: { type: :string, default: 'DOC' }
          }) do |p, ctx|
    m = ctx.model
    bb = m.bounds
    unless bb.valid?
      ctx.warn('The model is empty: build something first, then make the documentation scenes.')
      next { scenes: [], count: 0 }
    end

    mm = ->(v) { (v * 25.4).round(1) }
    x0 = mm.call(bb.min.x)
    y0 = mm.call(bb.min.y)
    z0 = mm.call(bb.min.z)
    x1 = mm.call(bb.max.x)
    y1 = mm.call(bb.max.y)
    z1 = mm.call(bb.max.z)
    cx = (x0 + x1) / 2.0
    cy = (y0 + y1) / 2.0
    size = [x1 - x0, y1 - y0, 1000].max
    tag = DocKit.section_tag(m)
    view = m.active_view
    saved = view.camera
    kinds = p[:kinds].map(&:to_s)
    made = []
    levels = p[:levels].map(&:to_f)
    levels.each_with_index do |ffl, i|
      zc = ffl + p[:cut_height]
      lv = format('L%d (%+.2f)', i, ffl / 1000.0)
      if kinds.include?('plan')
        sp = DocKit.cut(m, tag, [cx, cy, zc], [0, 0, -1], "Plan cut #{lv}")
        cam = DocKit.camera([cx, cy, zc + 50_000], [cx, cy, zc], Geo::Y_AXIS, size * 1.15)
        made << DocKit.page(m, "#{p[:prefix]} Plan #{lv}", sp, cam, "Cut at #{zc.round} mm, looking down").name
      end
      next unless kinds.include?('ceiling')

      # Ceiling plan the way 2ez4gcx does it: seen from above (same orientation as the plan, not mirrored), cut
      # just under the next slab, with only ceilings, lighting and walls showing.
      zt = ffl + p[:storey_height] - 300
      sp = DocKit.cut(m, tag, [cx, cy, zt], [0, 0, -1], "Ceiling cut #{lv}")
      cam = DocKit.camera([cx, cy, zt + 50_000], [cx, cy, zt], Geo::Y_AXIS, size * 1.15)
      shown = DocKit.only_tags(m, [Tags::STANDARD[:ceilings], Tags::STANDARD[:lighting], Tags::STANDARD[:walls]])
      made << DocKit.page(m, "#{p[:prefix]} Ceiling #{lv}", sp, cam,
                          "Ceilings and lights from above, cut at #{zt.round} mm").name
      DocKit.restore_tags(shown)
    end
    if kinds.include?('elevations')
      zm = (z0 + z1) / 2.0
      h = (z1 - z0) * 1.3 + 1000
      { 'South' => [[cx, y0 - 50_000, zm], x1 - x0], 'North' => [[cx, y1 + 50_000, zm], x1 - x0],
        'East' => [[x1 + 50_000, cy, zm], y1 - y0], 'West' => [[x0 - 50_000, cy, zm], y1 - y0] }.each do |side, (eye, wid)|
        cam = DocKit.camera(eye, [cx, cy, zm], Geo::Z_AXIS, [h, wid * 0.65].max)
        made << DocKit.page(m, "#{p[:prefix]} Elevation #{side}", nil, cam, "#{side} elevation, parallel projection").name
      end
    end
    if kinds.include?('rooms')
      p[:rooms].each do |r|
        r = r.transform_keys(&:to_s)
        a, b, c, d = r['rect'].map(&:to_f)
        rx0, rx1 = [a, c].minmax
        ry0, ry1 = [b, d].minmax
        ffl = (r['level'] || 0).to_f
        rh = (r['height'] || 3000).to_f
        zm = ffl + rh / 2.0
        rcx = (rx0 + rx1) / 2.0
        rcy = (ry0 + ry1) / 2.0
        ht = rh * 1.25
        # [wall seen, cut point, cut normal (kept side), eye, view height]
        { 'north' => [[rcx, ry0 + 50, zm], [0, 1, 0], [rcx, ry0 - 50_000, zm], [ht, (rx1 - rx0) * 0.62].max],
          'south' => [[rcx, ry1 - 50, zm], [0, -1, 0], [rcx, ry1 + 50_000, zm], [ht, (rx1 - rx0) * 0.62].max],
          'east' => [[rx0 + 50, rcy, zm], [1, 0, 0], [rx0 - 50_000, rcy, zm], [ht, (ry1 - ry0) * 0.62].max],
          'west' => [[rx1 - 50, rcy, zm], [-1, 0, 0], [rx1 + 50_000, rcy, zm], [ht, (ry1 - ry0) * 0.62].max] }
          .each do |wall, (pt, n, eye, vh)|
            name = "#{p[:prefix]} #{r['name']} - #{wall} wall"
            sp = DocKit.cut(m, tag, pt, n, name)
            cam = DocKit.camera(eye, [pt[0], pt[1], zm], Geo::Z_AXIS, vh)
            made << DocKit.page(m, name, sp, cam, "Interior elevation of the #{wall} wall").name
          end
      end
    end
    m.entities.active_section_plane = nil
    view.camera = saved
    ctx.note("#{made.size} scenes: #{made.first(6).join(', ')}#{made.size > 6 ? ' ...' : ''}")
    ctx.note('Section planes sit on the hidden tag Z03-Sections (hidden planes still cut). Open a scene, then ' \
             'capture_view or export it; plans and elevations are parallel projections.')
    ctx.warn('Interior elevations need rooms: pass rooms [{name, rect, level, height}].') if kinds.include?('rooms') && p[:rooms].empty?
    { scenes: made, count: made.size }
  end
end
