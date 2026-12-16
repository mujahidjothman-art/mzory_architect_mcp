# frozen_string_literal: true

module MzoryArchitect
  # Architectural photography for SketchUp cameras: a shot list with exact
  # eye/target/FOV for a rectangular room or one facade of a building, the
  # lens it imitates (35 mm-equivalent focal length) and, for facades, the
  # hours of raking sunlight in Duhok. Pure maths: no SketchUp objects.
  module Photo
    module_function

    SENSOR_H = 24.0 # full-frame height, mm (35 mm film)
    DUHOK = { lat: 36.867, lon: 42.988, tz: 3 }.freeze

    WALLS = %w[north south east west].freeze
    OPPOSITE = { 'north' => 'south', 'south' => 'north', 'east' => 'west', 'west' => 'east' }.freeze

    def rad(d)
      d * Math::PI / 180.0
    end

    def deg(r)
      r * 180.0 / Math::PI
    end

    # Vertical FOV (SketchUp's default way of measuring it) for a focal length.
    def vfov(focal)
      deg(2 * Math.atan(SENSOR_H / 2.0 / focal))
    end

    def hfov(focal, aspect)
      deg(2 * Math.atan(Math.tan(rad(vfov(focal) / 2)) * aspect))
    end

    # Focal length whose horizontal FOV equals h_deg at this aspect ratio.
    def focal_for_hfov(h_deg, aspect)
      v = 2 * Math.atan(Math.tan(rad(h_deg) / 2) / aspect)
      SENSOR_H / 2.0 / Math.tan(v / 2)
    end

    # Wall of a room (origin = inside min corner): [a, b, inward normal].
    def wall(o, l, w, name)
      x0, y0 = o
      x1 = x0 + l
      y1 = y0 + w
      { 'north' => [[x0, y1], [x1, y1], [0, -1]], 'south' => [[x0, y0], [x1, y0], [0, 1]],
        'west' => [[x0, y0], [x0, y1], [1, 0]], 'east' => [[x1, y0], [x1, y1], [-1, 0]] }[name]
    end

    def lerp(a, b, t)
      [a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t]
    end

    def add(p, v, k)
      [p[0] + v[0] * k, p[1] + v[1] * k]
    end

    def ang(v)
      Math.atan2(v[1], v[0])
    end

    # Horizontal angle (deg) that points a and b subtend from eye e.
    def subtended(e, a, b)
      d = (ang([a[0] - e[0], a[1] - e[1]]) - ang([b[0] - e[0], b[1] - e[1]])).abs
      d = 2 * Math::PI - d if d > Math::PI
      deg(d)
    end

    def r0(p)
      p.map { |v| v.round }
    end

    # Sun altitude and azimuth (deg, from north, clockwise) at clock hour h.
    # Declination by Cooper's formula; solar time from the longitude (no
    # equation of time: +/- 15 min).
    def sun(month, day, hour, lat = DUHOK[:lat], lon = DUHOK[:lon], tz = DUHOK[:tz])
      n = Time.utc(2025, month, day).yday
      decl = 23.44 * Math.sin(rad(360.0 / 365 * (284 + n)))
      solar = hour + (lon - tz * 15) / 15.0
      ha = rad((solar - 12) * 15)
      la = rad(lat)
      de = rad(decl)
      alt = Math.asin(Math.sin(la) * Math.sin(de) + Math.cos(la) * Math.cos(de) * Math.cos(ha))
      az_s = Math.atan2(Math.sin(ha), Math.cos(ha) * Math.sin(la) - Math.tan(de) * Math.cos(la))
      [deg(alt), (deg(az_s) + 180) % 360]
    end

    FACADE_AZ = { 'north' => 0, 'east' => 90, 'south' => 180, 'west' => 270 }.freeze

    # Hours (clock, UTC+3) with raking light on a facade: sun 8-55 deg high and
    # 15-70 deg off the facade normal.
    def light_hours(facade, month, day)
      (5..20).flat_map { |h| [h, h + 0.5] }.select do |h|
        alt, az = sun(month, day, h)
        off = ((az - FACADE_AZ[facade] + 540) % 360 - 180).abs
        alt.between?(8, 55) && off.between?(15, 70)
      end
    end

    def fmt_hours(list)
      return 'none (no direct raking sun)' if list.empty?

      ranges = list.chunk_while { |a, b| (b - a - 0.5).abs < 1e-6 }.map do |r|
        "#{hm(r.first)}-#{hm(r.last + 0.5)}"
      end
      ranges.join(', ')
    end

    def hm(h)
      format('%02d:%02d', h.floor, ((h % 1) * 60).round)
    end
  end

  calculator('camera_shots',
             category: 'presentation',
             description: 'Architectural photographer shot list for SketchUp: for a ROOM (corner hero, one-point, ' \
                          'entry, reverse, detail, plan) or one FACADE of a building (orthographic elevation, frontal, ' \
                          '3/4 hero, low angle, aerial, entrance detail) gives exact eye/target (mm), perspective, ' \
                          'vertical FOV and the 35 mm-equivalent lens, all two-point (verticals vertical) except aerial ' \
                          'and detail; for facades also the Duhok hours of raking sunlight in June and December.',
             params: {
               subject: { type: :enum, values: %w[room facade], default: 'room' },
               origin: { type: :point, default: [0, 0, 0], desc: 'room inside min corner, or building min corner, mm' },
               length: { type: :number, default: 5000, min: 1000, desc: 'along X, mm' },
               width: { type: :number, default: 4000, min: 1000, desc: 'along Y (room width or building depth), mm' },
               height: { type: :number, default: 3000, min: 2000, desc: 'ceiling height, or building height, mm' },
               feature_wall: { type: :enum, values: Photo::WALLS, default: 'north',
                               desc: 'room: the wall to feature (TV wall, bed wall, window wall)' },
               door_wall: { type: :enum, values: ['none'] + Photo::WALLS, default: 'none' },
               door_offset: { type: :number, default: 1000, min: 0, desc: 'door centre from the wall start (W or S end), mm' },
               facade: { type: :enum, values: Photo::WALLS, default: 'south', desc: 'facade: which face to shoot' },
               entrance_offset: { type: :number, default: -1, desc: 'facade: entrance centre from the facade start; -1 = middle' },
               camera_height: { type: :number, default: 0, min: 0, desc: '0 = 1200 interiors, 1600 exteriors' },
               aspect: { type: :number, default: 1.7778, min: 0.5, max: 3, desc: 'image width / height (16:9 = 1.7778, 4:5 = 0.8)' }
             }) do |p|
    asp = p[:aspect]
    x0, y0, z0 = p[:origin]
    shots = []
    shot = lambda do |name, purpose, eye, target, focal, persp = true|
      f = focal.round(1)
      shots << { name: name, purpose: purpose, eye: Photo.r0(eye), target: Photo.r0(target), perspective: persp,
                 fov: persp ? Photo.vfov(f).round(1) : nil, lens_mm: persp ? f : nil,
                 two_point: persp && (eye[2] - target[2]).abs < 1 }
    end
    checks = []
    notes = []
    light = nil
    if p[:subject] == 'room'
      l = p[:length]
      w = p[:width]
      ch = p[:camera_height].positive? ? p[:camera_height] : 1200
      zc = z0 + ch
      fa, fb, fn = Photo.wall([x0, y0], l, w, p[:feature_wall])
      oa, ob, on = Photo.wall([x0, y0], l, w, Photo::OPPOSITE[p[:feature_wall]])
      fmid = Photo.lerp(fa, fb, 0.5)
      omid = Photo.lerp(oa, ob, 0.5)
      inset = 300
      # 1 corner hero: from the opposite wall's start corner, aiming 35 % in from the far end of the feature wall
      ecorner = Photo.add(Photo.add(oa, on, inset), [ob[0] - oa[0], ob[1] - oa[1]].map { |v| v.zero? ? 0 : v / v.abs }, inset)
      far = Photo.lerp(fa, fb, 0.65)
      shot.call('Corner hero (two walls)', 'the main image: two walls, depth, furniture in context', ecorner + [zc], far + [zc], 20)
      # 2 one-point: centred, back against the opposite wall, lens fitted to the feature wall + 10 %
      eone = Photo.add(omid, on, inset)
      need = Photo.subtended(eone, fa, fb) * 1.1
      f1 = Photo.focal_for_hfov([need, 100].min, asp)
      f1c = f1.clamp(16, 35)
      shot.call('One-point symmetrical', 'formal, symmetric view of the feature wall', eone + [zc], fmid + [zc], f1c)
      checks << { rule: 'Feature wall fits the one-point frame', value: f1.round(1), limit: '>= 16 mm lens',
                  ok: f1 >= 16, source: 'perspective geometry' }
      # 3 entry view from the door
      if p[:door_wall] != 'none'
        da, db, dn = Photo.wall([x0, y0], l, w, p[:door_wall])
        len = Math.hypot(db[0] - da[0], db[1] - da[1])
        dp = Photo.lerp(da, db, [p[:door_offset] / len, 1].min)
        tgt = p[:door_wall] == p[:feature_wall] ? omid : fmid
        shot.call('Entry view', 'what a visitor sees on entering (eye height 1500)', Photo.add(dp, dn, 300) + [z0 + 1500],
                  tgt + [z0 + 1500], 24)
      end
      # 4 reverse
      shot.call('Reverse view', 'the opposite side of the room from the feature wall', Photo.add(fmid, fn, inset) + [zc],
                omid + [zc], 20)
      # 5 detail
      shot.call('Detail / vignette', 'close-up of materials and styling (slight down tilt)',
                Photo.add(fmid, fn, 2000) + [z0 + 1100], fmid + [z0 + 950], 50)
      # 6 plan
      c = [x0 + l / 2.0, y0 + w / 2.0]
      shot.call('Top view (hide the ceiling tag)', 'furniture layout from above, parallel projection',
                c + [z0 + p[:height] + 15_000], c + [z0], 0, false)
      notes << 'Interiors: camera 1.0-1.3 m (about door-handle height), horizontal, so verticals stay vertical; ' \
               '16-24 mm lenses for rooms, 50 mm for details; above ~75 deg vertical FOV furniture distorts.'
      notes << "Stand with your back to the wall (#{inset} mm inset); never put the camera inside a wall or furniture."
    else
      bl = p[:length]
      bd = p[:width]
      bh = p[:height]
      ch = p[:camera_height].positive? ? p[:camera_height] : 1600
      fac = p[:facade]
      fa, fb, inn = Photo.wall([x0, y0], bl, bd, fac)
      out = inn.map { |v| -v }
      fw = Math.hypot(fb[0] - fa[0], fb[1] - fa[1])
      depth = %w[north south].include?(fac) ? bd : bl
      fmid = Photo.lerp(fa, fb, 0.5)
      bc = [x0 + bl / 2.0, y0 + bd / 2.0]
      fit = lambda do |width_mm, focal|
        hf = Photo.hfov(focal, asp)
        vf = Photo.vfov(focal)
        d_w = width_mm / 2.0 * 1.15 / Math.tan(Photo.rad(hf / 2))
        d_h = (bh - ch) * 1.1 / Math.tan(Photo.rad(vf / 2))
        [d_w, d_h, 6000].max
      end
      d = fit.call(fw, 35)
      shot.call('Elevation (orthographic)', 'true elevation for drawings and comparison', fmid + [z0 + bh / 2.0],
                fmid + [z0 + bh / 2.0], 0, false)
      shots.last[:eye] = Photo.r0(Photo.add(fmid, out, d + 20_000) + [z0 + bh / 2.0])
      shot.call('Frontal eye level', 'one-point, symmetric facade at eye level', Photo.add(fmid, out, d) + [z0 + ch],
                fmid + [z0 + ch], 35)
      a = Photo.rad(35)
      u = [(fb[0] - fa[0]) / fw, (fb[1] - fa[1]) / fw]
      dir = [out[0] * Math.cos(a) + u[0] * Math.sin(a), out[1] * Math.cos(a) + u[1] * Math.sin(a)]
      d3 = fit.call(fw * Math.cos(a) + depth * Math.sin(a), 35)
      shot.call('3/4 hero', 'the cover image: facade plus one side, 35 deg off axis', Photo.add(bc, dir, d3 + depth / 2.0) + [z0 + ch],
                bc + [z0 + ch], 35)
      shot.call('Low angle', 'monumental, close and low (two-point keeps verticals)',
                Photo.add(fmid, out, [d * 0.6, 5000].max) + [z0 + 600], fmid + [z0 + 600], 24)
      shot.call('Aerial 3/4', 'context: roof, garden, site (verticals converge on purpose)',
                Photo.add(bc, dir, d3 * 1.4 + depth / 2.0) + [z0 + bh * 2 + 8000], bc + [z0 + bh / 2.0], 35)
      eo = p[:entrance_offset].negative? ? fw / 2.0 : [p[:entrance_offset], fw].min
      ep = Photo.lerp(fa, fb, eo / fw)
      shot.call('Entrance detail', 'door, steps, cladding and light at the entrance', Photo.add(ep, out, 5000) + [z0 + ch],
                ep + [z0 + 1400], 50)
      june = Photo.light_hours(fac, 6, 21)
      march = Photo.light_hours(fac, 3, 21)
      dec = Photo.light_hours(fac, 12, 21)
      light = { june_21: Photo.fmt_hours(june), march_21: Photo.fmt_hours(march), december_21: Photo.fmt_hours(dec) }
      notes << "Raking sunlight on the #{fac} facade in Duhok: 21 June #{light[:june_21]}; 21 March/September " \
               "#{light[:march_21]}; 21 Dec #{light[:december_21]} (sun 8-55 deg high, 15-70 deg off the facade; " \
               'approximate, +/- 15 min). Set it with set_shadows {month, day, hour, minute}.'
      if june.empty? && march.empty? && dec.empty?
        notes << 'No raking sun on this facade (typical of north facades): shadows off for soft light, or render dusk in Blender.'
      end
      checks << { rule: 'Frontal camera distance', value: d.round, limit: '>= 6000 mm', ok: true,
                  source: 'perspective geometry' }
    end
    {
      inputs: p,
      result: { shots: shots, count: shots.size }.merge(light ? { light: light } : {}),
      checks: checks,
      notes: notes + ['fov = vertical field of view in degrees (SketchUp measures it vertically by default); lens_mm = ' \
                      '35 mm-equivalent focal length. Apply each shot with set_camera {eye, target, perspective, fov}, ' \
                      'look with capture_view, then create_scene.'],
      sources: ['Perspective geometry: vertical FOV = 2 atan(12 / f) for a 24 mm-high full frame.',
                'Sun position: Cooper declination + hour angle (NOAA GML solar equations) – ' \
                'https://gml.noaa.gov/grad/solcalc/solareqns.PDF',
                'SketchUp Ruby API – Camera (fov, perspective) – https://ruby.sketchup.com/Sketchup/Camera.html']
    }
  end
end
