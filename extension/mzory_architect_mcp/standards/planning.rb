# frozen_string_literal: true

module MzoryArchitect
  # Space planning, accessibility, sun position and quantity take-off calculators.
  # Pure maths: nothing here touches Sketchup, so everything is unit-testable.
  #
  # Code numbers come from the IRC 2021 (residential), the 2010 ADA Standards and
  # NOAA's solar position equations. "Typical" / "comfortable" values are
  # professional rules of thumb (Neufert-style practice), NOT code requirements.
  # Iraqi / Kurdistan Region codes and the Duhok municipality govern the project.
  module Planning
    SQFT_TO_M2 = 0.09290304
    FT_TO_MM = 304.8

    IRC_R303 = 'IRC 2021 §R303.1 – https://www.iccsafe.org/wp-content/uploads/2021_SigChanges_IRC_303.1.pdf'
    IRC_R304 = 'IRC 2021 §R304.1-R304.2 – https://codes.iccsafe.org/content/IRC2021P2/chapter-3-building-planning'
    IRC_R305 = 'IRC 2021 §R305.1 – https://codes.iccsafe.org/content/IRC2021P2/chapter-3-building-planning'
    IRC_R311 = 'IRC 2021 §R311 (means of egress) – https://codes.iccsafe.org/content/IRC2021P2/chapter-3-building-planning'
    ADA_CH3 = 'ADA 2010 Standards ch. 3 (§304 turning space, §305 clear floor space) – https://www.access-board.gov/ada/chapter/ch03/'
    ADA_CH4 = 'ADA 2010 Standards ch. 4 (§403 routes, §404 doors, §405 ramps) – https://www.access-board.gov/ada/chapter/ch04/'
    NOAA = 'NOAA GML, General Solar Position Calculations – https://gml.noaa.gov/grad/solcalc/solareqns.PDF'
    LOCAL = 'Iraqi / Kurdistan Region building codes and the Duhok municipality (plot plan / permit) govern ' \
            'setbacks, heights, coverage and room minimums; the values here are international references.'

    HABITABLE = %w[bedroom master_bedroom living dining guest_reception study kitchen family].freeze

    # Comfortable sizes = rule of thumb / typical practice (furniture + circulation,
    # cf. Neufert Architects' Data). area_m2: [comfortable min, generous];
    # min_dim: comfortable narrowest side in mm.
    TYPICAL = {
      'bedroom'         => { area: [11.0, 14.0], min_dim: 3000, why: 'double bed 1600x2000 + 700 mm walk space on 3 sides + wardrobe 600' },
      'master_bedroom'  => { area: [14.0, 20.0], min_dim: 3600, why: 'king bed + bedside tables + wardrobe wall; en-suite separate' },
      'living'          => { area: [18.0, 30.0], min_dim: 3600, why: 'sofa group + 2.4-3.0 m viewing distance + circulation' },
      'family'          => { area: [16.0, 25.0], min_dim: 3600, why: 'daily family room (TV, floor seating)' },
      'guest_reception' => { area: [20.0, 40.0], min_dim: 4000, why: 'diwan / madhif: seating along the walls for 10-16 guests' },
      'dining'          => { area: [10.0, 16.0], min_dim: 3000, why: '6-seat table 900x1800 + 750-900 mm chair zones' },
      'kitchen'         => { area: [8.0, 14.0], min_dim: 2400, why: 'counter 600 + 1000-1200 mm work aisle + counter/table' },
      'study'           => { area: [8.0, 12.0], min_dim: 2600, why: 'desk 1400x700 + chair zone + shelving' },
      'bathroom'        => { area: [3.5, 6.0], min_dim: 1600, why: 'WC + basin + 900x900 shower or bath 1700' },
      'wc'              => { area: [1.2, 2.0], min_dim: 900, why: 'WC + small basin; door may swing out' },
      'laundry'         => { area: [3.0, 6.0], min_dim: 1700, why: 'washer + dryer + sink + 1000 mm standing space' },
      'storage'         => { area: [1.0, 4.0], min_dim: 900, why: 'pantry / store' },
      'corridor'        => { area: [0.0, 0.0], min_dim: 1200, why: 'two people pass; furniture can be carried' },
      'garage'          => { area: [18.0, 21.0], min_dim: 3000, why: 'one car 2.5x5.0 m + door swing + walkway' }
    }.freeze

    module_function

    def r(v, n = 2)
      v.to_f.round(n)
    end

    def check(rule, value, limit, ok, source)
      { rule: rule, value: value, limit: limit, ok: ok ? true : false, source: source }
    end

    # Area of a simple polygon [[x,y],...] in the same units squared (signed: CCW > 0).
    def signed_area(poly)
      s = 0.0
      poly.each_with_index do |a, i|
        b = poly[(i + 1) % poly.size]
        s += a[0].to_f * b[1].to_f - b[0].to_f * a[1].to_f
      end
      s / 2.0
    end

    def perimeter(poly)
      poly.each_with_index.sum do |a, i|
        b = poly[(i + 1) % poly.size]
        Math.hypot(b[0].to_f - a[0].to_f, b[1].to_f - a[1].to_f)
      end
    end

    # Inward offset of a simple polygon. dists: one distance per edge (edge i =
    # point i -> point i+1). Returns the new polygon, same vertex order as input.
    def offset_polygon(poly, dists)
      pts = poly.map { |p| [p[0].to_f, p[1].to_f] }
      n = pts.size
      raise ArgumentError, 'a polygon needs at least 3 points' if n < 3

      ccw = signed_area(pts).positive?
      lines = (0...n).map do |i|
        a = pts[i]
        b = pts[(i + 1) % n]
        dx = b[0] - a[0]
        dy = b[1] - a[1]
        len = Math.hypot(dx, dy)
        raise ArgumentError, "polygon edge #{i} has zero length" if len < 1e-9

        # left normal points inward for a CCW polygon
        nx = -dy / len
        ny = dx / len
        unless ccw
          nx = -nx
          ny = -ny
        end
        d = dists[i].to_f
        [[a[0] + nx * d, a[1] + ny * d], [dx / len, dy / len]]
      end
      (0...n).map do |i|
        l1 = lines[(i - 1) % n]
        l2 = lines[i]
        p1, d1 = l1
        p2, d2 = l2
        den = d1[0] * d2[1] - d1[1] * d2[0]
        if den.abs < 1e-9
          p2 # collinear consecutive edges
        else
          t = ((p2[0] - p1[0]) * d2[1] - (p2[1] - p1[1]) * d2[0]) / den
          [p1[0] + d1[0] * t, p1[1] + d1[1] * t]
        end
      end
    end

    def leap?(y)
      (y % 4).zero? && ((y % 100) != 0 || (y % 400).zero?)
    end

    def day_of_year(y, m, d)
      days = [31, leap?(y) ? 29 : 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
      raise ArgumentError, "month must be 1-12 (got #{m})" unless (1..12).cover?(m)
      raise ArgumentError, "day must be 1-#{days[m - 1]} (got #{d})" unless (1..days[m - 1]).cover?(d)

      days.first(m - 1).sum + d
    end

    def deg(v)
      v * 180.0 / Math::PI
    end

    def rad(v)
      v * Math::PI / 180.0
    end

    # NOAA "General Solar Position Calculations". Times are local clock time.
    # Returns altitude/azimuth in degrees (azimuth clockwise from true north).
    def sun(lat, lon, tz, year, month, day, hour, minute)
      doy = day_of_year(year, month, day)
      ndays = leap?(year) ? 366.0 : 365.0
      utc_hour = hour + minute / 60.0 - tz
      g = 2.0 * Math::PI / ndays * (doy - 1 + (utc_hour - 12.0) / 24.0)
      eqtime = 229.18 * (0.000075 + 0.001868 * Math.cos(g) - 0.032077 * Math.sin(g) -
                         0.014615 * Math.cos(2 * g) - 0.040849 * Math.sin(2 * g))
      decl = 0.006918 - 0.399912 * Math.cos(g) + 0.070257 * Math.sin(g) - 0.006758 * Math.cos(2 * g) +
             0.000907 * Math.sin(2 * g) - 0.002697 * Math.cos(3 * g) + 0.00148 * Math.sin(3 * g)
      time_offset = eqtime + 4.0 * lon - 60.0 * tz
      tst = hour * 60.0 + minute + time_offset
      ha = rad(tst / 4.0 - 180.0)
      la = rad(lat)
      cosz = Math.sin(la) * Math.sin(decl) + Math.cos(la) * Math.cos(decl) * Math.cos(ha)
      zen = Math.acos(cosz.clamp(-1.0, 1.0))
      az = deg(Math.atan2(Math.sin(ha), Math.cos(ha) * Math.sin(la) - Math.tan(decl) * Math.cos(la))) + 180.0
      az %= 360.0
      # sunrise/sunset (zenith 90.833 deg accounts for refraction and solar disc)
      x = Math.cos(rad(90.833)) / (Math.cos(la) * Math.cos(decl)) - Math.tan(la) * Math.tan(decl)
      hrs = x.abs <= 1 ? deg(Math.acos(x)) : nil
      noon = 720.0 - 4.0 * lon - eqtime + tz * 60.0
      {
        altitude: 90.0 - deg(zen), azimuth: az, declination: deg(decl), equation_of_time_min: eqtime,
        hour_angle: deg(ha), solar_noon_min: noon,
        sunrise_min: hrs ? 720.0 - 4.0 * (lon + hrs) - eqtime + tz * 60.0 : nil,
        sunset_min: hrs ? 720.0 - 4.0 * (lon - hrs) - eqtime + tz * 60.0 : nil
      }
    end

    def clock(min)
      return nil if min.nil?

      m = min.round % 1440
      format('%02d:%02d', m / 60, m % 60)
    end

    # Converts '35%' / 35 / 0.35 to a fraction 0.35.
    def fraction(v)
      return nil if v.nil?

      f = v.to_s.delete('%').to_f
      f > 1.0 ? f / 100.0 : f
    end
  end

  # ---------------------------------------------------------------------------
  # room_check
  # ---------------------------------------------------------------------------
  calculator('room_check',
             category: 'planning',
             description: 'Checks one room against IRC 2021 minimums (R304 area 6.5 m2 / 2134 mm min ' \
                          'dimension, R305 ceiling height, R303 glazing 8% / openable 4%, R311.6 hallway 915 mm) ' \
                          'and typical comfortable sizes for that room type (rule of thumb).',
             params: {
               type: { type: :enum, default: 'bedroom',
                       values: Planning::TYPICAL.keys,
                       desc: 'room function' },
               length: { type: :number, default: 4000, min: 1, desc: 'internal clear length, mm' },
               width: { type: :number, default: 3500, min: 1, desc: 'internal clear width, mm' },
               ceiling_height: { type: :number, default: 2900, min: 1, desc: 'finished floor to ceiling, mm' },
               window_area_m2: { type: :number, default: nil, min: 0, desc: 'total glazing area, m2 (optional)' },
               openable_area_m2: { type: :number, default: nil, min: 0, desc: 'openable window area, m2 (optional)' },
               door_clear_width: { type: :number, default: nil, min: 0, desc: 'clear door opening, mm (optional)' }
             }) do |p|
    t = p[:type]
    l = p[:length]
    w = p[:width]
    area = l * w / 1e6
    short = [l, w].min
    long = [l, w].max
    habitable = Planning::HABITABLE.include?(t)
    typ = Planning::TYPICAL[t]
    checks = []
    notes = []

    if t == 'corridor'
      checks << Planning.check('Hallway width (code minimum)', short.round, '>= 915 mm (3 ft)', short >= 914,
                               'IRC 2021 §R311.6')
      checks << Planning.check('Hallway width (accessible route)', short.round, '>= 915 mm; 1525 mm for passing',
                               short >= 915, 'ADA 2010 §403.5.1, §403.5.3')
      checks << Planning.check('Hallway width (comfortable)', short.round, '>= 1200 mm (rule of thumb)',
                               short >= 1200, "typical practice (Neufert)")
    else
      if habitable
        checks << Planning.check('Habitable room floor area', Planning.r(area), '>= 6.5 m2 (70 sq ft)',
                                 area >= 70 * Planning::SQFT_TO_M2 - 1e-9, 'IRC 2021 §R304.1')
        if t == 'kitchen'
          notes << 'Kitchens are exempt from the 7 ft (2134 mm) minimum dimension (IRC 2021 §R304.2 exception).'
        else
          checks << Planning.check('Min. horizontal dimension', short.round, '>= 2134 mm (7 ft)',
                                   short >= 7 * Planning::FT_TO_MM - 0.5, 'IRC 2021 §R304.2')
        end
      end
      if typ[:area][0].positive?
        checks << Planning.check("Comfortable area for #{t}", Planning.r(area),
                                 ">= #{typ[:area][0]} m2 (generous #{typ[:area][1]} m2)",
                                 area >= typ[:area][0], 'rule of thumb / typical practice (Neufert)')
      end
      checks << Planning.check("Comfortable narrow side for #{t}", short.round, ">= #{typ[:min_dim]} mm",
                               short >= typ[:min_dim], 'rule of thumb / typical practice (Neufert)')
      if habitable && long / short > 2.0
        checks << Planning.check('Proportion (long/short)', Planning.r(long / short), '<= 2.0 for furnishable rooms',
                                 false, 'rule of thumb / typical practice')
      end
    end

    if %w[bathroom wc laundry].include?(t)
      checks << Planning.check('Ceiling height (bath/toilet/laundry)', p[:ceiling_height].round, '>= 2032 mm (6 ft 8 in)',
                               p[:ceiling_height] >= 2032, 'IRC 2021 §R305.1')
    elsif habitable || t == 'corridor'
      checks << Planning.check('Ceiling height (habitable / hallway)', p[:ceiling_height].round, '>= 2134 mm (7 ft)',
                               p[:ceiling_height] >= 2134, 'IRC 2021 §R305.1')
      if habitable
        checks << Planning.check('Ceiling height (hot climate comfort)', p[:ceiling_height].round,
                                 '>= 2700 mm (2800-3000 mm usual in Duhok)', p[:ceiling_height] >= 2700,
                                 'rule of thumb / typical practice')
      end
    end

    if habitable && !p[:window_area_m2].nil?
      need = 0.08 * area
      checks << Planning.check('Natural light: glazing area', Planning.r(p[:window_area_m2]),
                               ">= 8% of floor = #{Planning.r(need)} m2", p[:window_area_m2] >= need - 1e-9,
                               'IRC 2021 §R303.1')
      if p[:window_area_m2] > 0.25 * area
        notes << 'Glazing exceeds ~25% of the floor area: in Duhok summers check solar gain, shade south ' \
                 'glass with overhangs and keep west glass small (rule of thumb).'
      end
    end
    if habitable && !p[:openable_area_m2].nil?
      need = 0.04 * area
      checks << Planning.check('Natural ventilation: openable area', Planning.r(p[:openable_area_m2]),
                               ">= 4% of floor = #{Planning.r(need)} m2", p[:openable_area_m2] >= need - 1e-9,
                               'IRC 2021 §R303.1')
    end
    unless p[:door_clear_width].nil?
      checks << Planning.check('Door clear width (accessible)', p[:door_clear_width].round, '>= 815 mm (32 in)',
                               p[:door_clear_width] >= 815, 'ADA 2010 §404.2.3')
    end

    notes << "Typical #{t}: #{typ[:why]}."
    notes << 'Bedrooms also need an emergency escape and rescue opening (IRC 2021 §R310) - check window size.' if t.include?('bedroom')
    notes << Planning::LOCAL
    failed = checks.reject { |c| c[:ok] }
    {
      inputs: p,
      result: { area_m2: Planning.r(area), short_side_mm: short.round, long_side_mm: long.round,
                volume_m3: Planning.r(area * p[:ceiling_height] / 1000.0),
                pass: failed.empty?, failed: failed.map { |c| c[:rule] } },
      checks: checks,
      notes: notes,
      sources: [Planning::IRC_R303, Planning::IRC_R304, Planning::IRC_R305, Planning::IRC_R311, Planning::ADA_CH4,
                "Neufert, Architects' Data (4th ed., Wiley-Blackwell 2012) – room and furniture dimensions"]
    }
  end

  # ---------------------------------------------------------------------------
  # space_program
  # ---------------------------------------------------------------------------
  calculator('space_program',
             category: 'planning',
             description: 'Area schedule: list of rooms -> net area, + circulation (typ. 15-25%) and walls/structure ' \
                          '(typ. 10-15%) -> gross floor area; footprint per storey checked against the plot, the ' \
                          'site coverage ratio and the FAR the user gives (from the Duhok plot plan).',
             params: {
               rooms: { type: :array, required: true,
                        example: [{ 'name' => 'Guest reception', 'type' => 'guest_reception', 'area' => 30 },
                                  { 'name' => 'Living', 'type' => 'living', 'area' => 24 },
                                  { 'name' => 'Kitchen', 'type' => 'kitchen', 'length' => 4000, 'width' => 3200 },
                                  { 'name' => 'Bedroom', 'type' => 'bedroom', 'area' => 13, 'count' => 3 },
                                  { 'name' => 'Bathroom', 'type' => 'bathroom', 'area' => 4.5, 'count' => 2 }],
                        desc: "[{name, type?, area (m2) | length+width (mm), count?, storey?}, ...]" },
               circulation_pct: { type: :number, default: 20, min: 0, max: 60, desc: '% of net area' },
               walls_pct: { type: :number, default: 12, min: 0, max: 40, desc: '% of net+circulation for walls/columns' },
               storeys: { type: :integer, default: 2, min: 1, max: 60 },
               plot_area_m2: { type: :number, default: nil, min: 0, desc: 'plot area, m2 (optional)' },
               max_coverage: { type: :number, default: nil, min: 0, desc: 'max site coverage, % or fraction (from the permit)' },
               max_far: { type: :number, default: nil, min: 0, desc: 'max floor area ratio (from the permit)' }
             }) do |p|
    rows = []
    checks = []
    p[:rooms].each_with_index do |rm, i|
      rm = rm.each_with_object({}) { |(k, v), h| h[k.to_s] = v } if rm.is_a?(Hash)
      raise ArgumentError, "rooms[#{i}] must be an object {name, area}" unless rm.is_a?(Hash)

      count = (rm['count'] || 1).to_i
      area = if rm['area']
               rm['area'].to_f
             elsif rm['length'] && rm['width']
               rm['length'].to_f * rm['width'].to_f / 1e6
             else
               raise ArgumentError, "rooms[#{i}] (#{rm['name']}): give area (m2) or length and width (mm)"
             end
      type = rm['type'].to_s
      row = { name: (rm['name'] || "Room #{i + 1}").to_s, type: type, area_m2: Planning.r(area), count: count,
              subtotal_m2: Planning.r(area * count), storey: rm['storey'] }
      typ = Planning::TYPICAL[type]
      if typ && typ[:area][0].positive?
        ok = area >= typ[:area][0]
        row[:comfortable] = ok
        checks << Planning.check("#{row[:name]} area", row[:area_m2], ">= #{typ[:area][0]} m2 (comfortable)", ok,
                                 'rule of thumb / typical practice (Neufert)')
      end
      if Planning::HABITABLE.include?(type)
        checks << Planning.check("#{row[:name]} code minimum", row[:area_m2], '>= 6.5 m2', area >= 6.5,
                                 'IRC 2021 §R304.1')
      end
      rows << row
    end
    net = rows.sum { |x| x[:subtotal_m2] }
    circ = net * p[:circulation_pct] / 100.0
    walls = (net + circ) * p[:walls_pct] / 100.0
    gross = net + circ + walls
    footprint = gross / p[:storeys]
    res = { net_area_m2: Planning.r(net), circulation_m2: Planning.r(circ), walls_structure_m2: Planning.r(walls),
            gross_floor_area_m2: Planning.r(gross), footprint_per_storey_m2: Planning.r(footprint),
            efficiency_net_to_gross: Planning.r(net / gross, 3), rows: rows }
    by_storey = rows.group_by { |x| x[:storey] }
    if by_storey.keys.compact.any?
      res[:net_by_storey_m2] = by_storey.map { |k, v| [k.nil? ? 'unassigned' : k.to_s, Planning.r(v.sum { |x| x[:subtotal_m2] })] }.to_h
    end
    if p[:circulation_pct] < 15 || p[:circulation_pct] > 25
      checks << Planning.check('Circulation allowance', p[:circulation_pct], '15-25 % of net (typical houses)', false,
                               'rule of thumb / typical practice')
    end
    if p[:plot_area_m2]
      plot = p[:plot_area_m2]
      res[:plot_area_m2] = plot
      res[:actual_coverage_pct] = Planning.r(footprint / plot * 100, 1)
      res[:actual_far] = Planning.r(gross / plot, 3)
      checks << Planning.check('Footprint fits plot', Planning.r(footprint), "< #{plot} m2", footprint < plot, 'geometry')
      cov = Planning.fraction(p[:max_coverage])
      if cov
        res[:max_footprint_m2] = Planning.r(plot * cov)
        checks << Planning.check('Site coverage', "#{res[:actual_coverage_pct]} %", "<= #{Planning.r(cov * 100, 1)} %",
                                 footprint <= plot * cov + 1e-9, 'user / Duhok municipality plot plan')
      end
      if p[:max_far]
        res[:max_gross_area_m2] = Planning.r(plot * p[:max_far])
        checks << Planning.check('Floor area ratio (FAR)', res[:actual_far], "<= #{p[:max_far]}",
                                 gross <= plot * p[:max_far] + 1e-9, 'user / Duhok municipality plot plan')
      end
    end
    {
      inputs: p.reject { |k, _| k == :rooms },
      result: res,
      checks: checks,
      notes: ['Net = sum of room areas (inside finished walls). Gross = net + circulation + walls/structure.',
              'Circulation 15-25% and walls 10-15% are typical practice for 200-250 mm block walls, not code values.',
              Planning::LOCAL],
      sources: [Planning::IRC_R304, "Neufert, Architects' Data (4th ed.) – space requirements"]
    }
  end

  # ---------------------------------------------------------------------------
  # ramp_check
  # ---------------------------------------------------------------------------
  calculator('ramp_check',
             category: 'planning',
             description: 'Accessible ramp per ADA 2010 §405: length at 1:12 (or flatter) for a given rise, number ' \
                          'of runs (max 760 mm rise each), 1525 mm landings, width, handrails, total straight length ' \
                          'and a switch-back alternative.',
             params: {
               rise: { type: :number, default: 600, min: 1, desc: 'total vertical rise, mm' },
               slope_ratio: { type: :number, default: 12, min: 1, desc: 'run per unit rise: 12 = 1:12 (max steepness), 15, 20' },
               clear_width: { type: :number, default: 1200, min: 1, desc: 'clear width between handrails, mm' },
               landing_length: { type: :number, default: 1525, min: 1, desc: 'landing clear length, mm' },
               available_length: { type: :number, default: nil, min: 0, desc: 'space available for a straight ramp, mm (optional)' }
             }) do |p|
    rise = p[:rise]
    s = p[:slope_ratio]
    max_run_rise = 760.0
    runs = (rise / max_run_rise).ceil
    run_rise = rise / runs
    run_len = run_rise * s
    ramp_len = rise * s
    total_straight = ramp_len + (runs - 1) * p[:landing_length] + 2 * p[:landing_length]
    checks = [
      Planning.check('Running slope', "1:#{Planning.r(s, 1)}", 'not steeper than 1:12', s >= 12, 'ADA 2010 §405.2'),
      Planning.check('Rise of each run', run_rise.round, '<= 760 mm (30 in)', run_rise <= 760 + 1e-9, 'ADA 2010 §405.6'),
      Planning.check('Clear width', p[:clear_width].round, '>= 915 mm (36 in)', p[:clear_width] >= 915, 'ADA 2010 §405.5'),
      Planning.check('Landing length', p[:landing_length].round, '>= 1525 mm (60 in)', p[:landing_length] >= 1525,
                     'ADA 2010 §405.7.3')
    ]
    if s < 16
      checks << Planning.check('Comfort slope', "1:#{Planning.r(s, 1)}", '1:15-1:20 preferred for elderly / long ramps',
                               false, 'rule of thumb / typical practice')
    end
    if p[:available_length]
      checks << Planning.check('Straight ramp fits', total_straight.round, "<= #{p[:available_length].round} mm available",
                               total_straight <= p[:available_length], 'geometry')
    end
    notes = []
    notes << (rise > 150 ? 'Rise > 150 mm: handrails on both sides required (ADA 2010 §405.8, §505); top at 865-965 mm.' : 'Rise <= 150 mm: handrails not required by §405.8.')
    notes << 'Edge protection (curb or barrier) on open sides (ADA 2010 §405.9); cross slope not steeper than 1:48 (§405.3).'
    notes << 'Where runs change direction the landing must be at least 1525 x 1525 mm (ADA 2010 §405.7.4).'
    notes << 'Slopes of 1:20 or flatter are walking surfaces, not ramps (ADA 2010 §403.3, §405).' if s >= 20
    notes << Planning::LOCAL
    {
      inputs: p,
      result: {
        ramp_horizontal_length_mm: ramp_len.round, runs: runs, rise_per_run_mm: Planning.r(run_rise, 1),
        run_length_mm: run_len.round, intermediate_landings: runs - 1,
        total_length_straight_with_landings_mm: total_straight.round,
        switchback_footprint_mm: [(run_len + 2 * p[:landing_length]).round, (2 * p[:clear_width] + 100).round],
        slope_percent: Planning.r(100.0 / s, 2), handrails_required: rise > 150
      },
      checks: checks,
      notes: notes,
      sources: [Planning::ADA_CH4, 'ADA 2010 Standards §505 handrails – https://www.access-board.gov/ada/chapter/ch05/']
    }
  end

  # ---------------------------------------------------------------------------
  # accessible_route_check
  # ---------------------------------------------------------------------------
  calculator('accessible_route_check',
             category: 'planning',
             description: 'Wheelchair route check per ADA 2010: corridor width 915 mm (§403.5.1), passing space ' \
                          '1525 mm (§403.5.3), turning circle 1525 mm (§304.3), door clear width 815 mm (§404.2.3), ' \
                          'thresholds, hardware height, pull-side manoeuvring space.',
             params: {
               corridor_width: { type: :number, default: 1200, min: 0, desc: 'clear width, mm' },
               route_length: { type: :number, default: nil, min: 0, desc: 'length of the narrow route, mm (optional)' },
               turning_space: { type: :number, default: 1525, min: 0, desc: 'largest clear circle in the room, mm' },
               door_clear_width: { type: :number, default: 850, min: 0, desc: 'clear opening (door at 90 deg), mm' },
               threshold_height: { type: :number, default: nil, min: 0, desc: 'mm (optional)' },
               hardware_height: { type: :number, default: nil, min: 0, desc: 'door handle height, mm (optional)' },
               pull_side_depth: { type: :number, default: nil, min: 0, desc: 'clear depth on the pull side of a door, mm (optional)' }
             }) do |p|
    checks = [
      Planning.check('Route clear width', p[:corridor_width].round, '>= 915 mm (36 in)', p[:corridor_width] >= 915,
                     'ADA 2010 §403.5.1'),
      Planning.check('Turning space', p[:turning_space].round, '>= 1525 mm circle (or T-shape in 1525 square)',
                     p[:turning_space] >= 1525, 'ADA 2010 §304.3'),
      Planning.check('Door clear width', p[:door_clear_width].round, '>= 815 mm (32 in)', p[:door_clear_width] >= 815,
                     'ADA 2010 §404.2.3')
    ]
    if p[:route_length] && p[:corridor_width] < 1525 && p[:route_length] > 61_000
      checks << Planning.check('Passing spaces', p[:route_length].round,
                               '1525x1525 passing space every 61 m when width < 1525 mm', false, 'ADA 2010 §403.5.3')
    end
    unless p[:threshold_height].nil?
      checks << Planning.check('Threshold height', p[:threshold_height].round, '<= 13 mm (1/2 in)',
                               p[:threshold_height] <= 13, 'ADA 2010 §404.2.5')
    end
    unless p[:hardware_height].nil?
      h = p[:hardware_height]
      checks << Planning.check('Door hardware height', h.round, '865-1220 mm', h >= 865 && h <= 1220, 'ADA 2010 §404.2.7')
    end
    unless p[:pull_side_depth].nil?
      checks << Planning.check('Pull side manoeuvring (front approach)', p[:pull_side_depth].round, '>= 1525 mm',
                               p[:pull_side_depth] >= 1525, 'ADA 2010 §404.2.4.1 (Table 404.2.4.1)')
    end
    failed = checks.reject { |c| c[:ok] }
    {
      inputs: p,
      result: { pass: failed.empty?, failed: failed.map { |c| c[:rule] },
                recommended: { corridor_mm: 1500, door_leaf_mm: 900, turning_circle_mm: 1525,
                               clear_floor_space_mm: [760, 1220], reach_range_mm: [380, 1220] } },
      checks: checks,
      notes: ['A 900 mm door leaf gives about 815-850 mm clear opening once the stop and the open leaf are deducted.',
              'Clear floor space for a wheelchair is 760 x 1220 mm (ADA 2010 §305.3); forward reach 380-1220 mm (§308.2.1).',
              'ISO 21542:2021 gives the international equivalent; check the Iraqi/KRG accessibility requirements.',
              Planning::LOCAL],
      sources: [Planning::ADA_CH3, Planning::ADA_CH4, 'ISO 21542:2021 – https://www.iso.org/standard/71860.html']
    }
  end

  # ---------------------------------------------------------------------------
  # sun_position
  # ---------------------------------------------------------------------------
  calculator('sun_position',
             category: 'planning',
             description: 'Solar altitude and azimuth (NOAA general solar position equations) for a date, local ' \
                          'time and place; also solar noon, sunrise, sunset, shadow length ratio and a sun vector. ' \
                          'Default Duhok 36.867N 42.988E, UTC+3, 21 June 12:00.',
             params: {
               latitude: { type: :number, default: 36.867, min: -90, max: 90 },
               longitude: { type: :number, default: 42.988, min: -180, max: 180, desc: 'east positive' },
               tz_offset: { type: :number, default: 3, desc: 'hours from UTC (Iraq: +3, no DST)' },
               year: { type: :integer, default: 2026 },
               month: { type: :integer, default: 6, min: 1, max: 12 },
               day: { type: :integer, default: 21, min: 1, max: 31 },
               hour: { type: :integer, default: 12, min: 0, max: 23 },
               minute: { type: :integer, default: 0, min: 0, max: 59 },
               hours: { type: :array, default: nil, desc: 'optional list of hours for a daily table, e.g. [7,9,11,13,15,17]' }
             }) do |p|
    s = Planning.sun(p[:latitude], p[:longitude], p[:tz_offset], p[:year], p[:month], p[:day], p[:hour], p[:minute])
    alt = s[:altitude]
    az = s[:azimuth]
    # sun direction in model axes (+X east, +Y north, +Z up), pointing TO the sun
    vec = [Math.cos(Planning.rad(alt)) * Math.sin(Planning.rad(az)),
           Math.cos(Planning.rad(alt)) * Math.cos(Planning.rad(az)),
           Math.sin(Planning.rad(alt))].map { |v| v.round(4) }
    res = {
      altitude_deg: Planning.r(alt), azimuth_deg: Planning.r(az), sun_up: alt > 0,
      declination_deg: Planning.r(s[:declination]), equation_of_time_min: Planning.r(s[:equation_of_time_min]),
      solar_noon: Planning.clock(s[:solar_noon_min]), sunrise: Planning.clock(s[:sunrise_min]),
      sunset: Planning.clock(s[:sunset_min]),
      shadow_length_per_m_height: alt > 0.5 ? Planning.r(1.0 / Math.tan(Planning.rad(alt)), 3) : nil,
      sun_vector_model: vec
    }
    if p[:hours]
      res[:table] = p[:hours].map do |h|
        x = Planning.sun(p[:latitude], p[:longitude], p[:tz_offset], p[:year], p[:month], p[:day], h.to_i, 0)
        { time: format('%02d:00', h.to_i), altitude_deg: Planning.r(x[:altitude], 1), azimuth_deg: Planning.r(x[:azimuth], 1) }
      end
    end
    {
      inputs: p,
      result: res,
      checks: [],
      notes: ['Azimuth is measured clockwise from TRUE north (90 = east, 180 = south, 270 = west).',
              'Accuracy of the NOAA series is about +-1 minute of time / a fraction of a degree: fine for shading design.',
              'Model +Y is assumed to be true north; if the plot is rotated, rotate the vector or set Solar North in SketchUp.'],
      sources: [Planning::NOAA, 'NOAA Solar Calculator – https://gml.noaa.gov/grad/solcalc/']
    }
  end

  # ---------------------------------------------------------------------------
  # overhang_design
  # ---------------------------------------------------------------------------
  calculator('overhang_design',
             category: 'planning',
             description: 'Horizontal overhang (brise-soleil, balcony slab) depth that fully shades a window during ' \
                          'chosen summer hours, and how much of the window still receives winter sun, using the NOAA ' \
                          'sun position for Duhok (default) and the facade orientation.',
             params: {
               facade_azimuth: { type: :number, default: 180, min: 0, max: 360, desc: 'direction the facade faces: 180 = south, 90 = east, 270 = west' },
               window_height: { type: :number, default: 1500, min: 1, desc: 'glass height, mm' },
               gap_above: { type: :number, default: 300, min: 0, desc: 'from window head up to the overhang underside, mm' },
               latitude: { type: :number, default: 36.867 },
               longitude: { type: :number, default: 42.988 },
               tz_offset: { type: :number, default: 3 },
               summer_month: { type: :integer, default: 6, min: 1, max: 12 },
               summer_day: { type: :integer, default: 21, min: 1, max: 31 },
               summer_hours: { type: :array, default: [10, 11, 12, 13, 14], desc: 'local hours to shade fully' },
               winter_month: { type: :integer, default: 12, min: 1, max: 12 },
               winter_day: { type: :integer, default: 21, min: 1, max: 31 },
               winter_hour: { type: :integer, default: 12, min: 0, max: 23 }
             }) do |p|
    vshade = p[:window_height] + p[:gap_above]
    per_hour = p[:summer_hours].map do |h|
      s = Planning.sun(p[:latitude], p[:longitude], p[:tz_offset], 2026, p[:summer_month], p[:summer_day], h.to_i, 0)
      rel = Planning.rad(s[:azimuth] - p[:facade_azimuth])
      facing = s[:altitude] > 0 && Math.cos(rel) > 0.01
      if facing
        # vertical shadow angle (profile angle) on the facade
        prof = Math.atan(Math.tan(Planning.rad(s[:altitude])) / Math.cos(rel))
        depth = vshade / Math.tan(prof)
        { time: format('%02d:00', h.to_i), altitude: Planning.r(s[:altitude], 1), azimuth: Planning.r(s[:azimuth], 1),
          profile_angle: Planning.r(Planning.deg(prof), 1), depth_needed_mm: depth.round }
      else
        { time: format('%02d:00', h.to_i), altitude: Planning.r(s[:altitude], 1), azimuth: Planning.r(s[:azimuth], 1),
          note: 'sun behind the facade (already shaded)', depth_needed_mm: 0 }
      end
    end
    depth = per_hour.map { |x| x[:depth_needed_mm] }.max.to_i
    w = Planning.sun(p[:latitude], p[:longitude], p[:tz_offset], 2026, p[:winter_month], p[:winter_day], p[:winter_hour], 0)
    wrel = Planning.rad(w[:azimuth] - p[:facade_azimuth])
    winter = if w[:altitude] > 0 && Math.cos(wrel) > 0.01 && depth.positive?
               wprof = Math.atan(Math.tan(Planning.rad(w[:altitude])) / Math.cos(wrel))
               shadow_drop = depth * Math.tan(wprof) # below the overhang
               lit = (vshade - shadow_drop).clamp(0, p[:window_height])
               { profile_angle: Planning.r(Planning.deg(wprof), 1), sunlit_fraction: Planning.r(lit / p[:window_height], 2) }
             else
               { sunlit_fraction: depth.zero? ? 1.0 : 0.0, note: 'sun not on this facade at that time' }
             end
    notes = ['Extend the overhang beyond each side of the window by about the same depth (rule of thumb), or add fins.']
    if p[:facade_azimuth] > 225 && p[:facade_azimuth] < 315
      notes << 'West facade: low afternoon sun cannot be stopped by an overhang; use vertical fins, mashrabiya ' \
               'screens or shutters and keep west glass small (typical practice for hot-dry climates).'
    end
    notes << 'Depths come from geometry only; check them in SketchUp with set_shadows at the same dates and hours.'
    {
      inputs: p,
      result: { overhang_depth_mm: depth, shaded_height_mm: vshade.round, summer: per_hour, winter: winter },
      checks: [],
      notes: notes,
      sources: [Planning::NOAA]
    }
  end

  # ---------------------------------------------------------------------------
  # storey_height
  # ---------------------------------------------------------------------------
  calculator('storey_height',
             category: 'planning',
             description: 'Floor-to-floor height from clear ceiling height + floor build-up + slab + false-ceiling ' \
                          'void, and building height for n storeys with plinth and parapet; checks IRC R305 and ' \
                          'typical residential 3.0-3.3 m floor-to-floor.',
             params: {
               clear_height: { type: :number, default: 2900, min: 1, desc: 'finished floor to finished ceiling, mm' },
               floor_buildup: { type: :number, default: 80, min: 0, desc: 'tiles + mortar/screed, mm' },
               slab: { type: :number, default: 200, min: 0, desc: 'structural slab, mm' },
               ceiling_void: { type: :number, default: 0, min: 0, desc: 'gypsum ceiling drop incl. board, mm' },
               storeys: { type: :integer, default: 2, min: 1 },
               plinth: { type: :number, default: 450, min: 0, desc: 'ground floor FFL above natural ground, mm' },
               parapet: { type: :number, default: 1000, min: 0, desc: 'roof parapet height, mm' }
             }) do |p|
    ftf = p[:clear_height] + p[:floor_buildup] + p[:slab] + p[:ceiling_void]
    levels = (0..p[:storeys]).map { |i| { level: i.zero? ? 'GF FFL' : (i == p[:storeys] ? 'Roof (top of finishes)' : "Floor #{i} FFL"), z_mm: (i * ftf).round } }
    height = p[:plinth] + p[:storeys] * ftf + p[:parapet]
    {
      inputs: p,
      result: { floor_to_floor_mm: ftf.round, levels: levels, building_height_above_ngl_mm: height.round,
                ngl_z_mm: -p[:plinth].round },
      checks: [
        Planning.check('Clear ceiling height', p[:clear_height].round, '>= 2134 mm (habitable)', p[:clear_height] >= 2134,
                       'IRC 2021 §R305.1'),
        Planning.check('Floor-to-floor (residential)', ftf.round, '3000-3300 mm typical', ftf >= 3000 && ftf <= 3300,
                       'rule of thumb / typical practice')
      ],
      notes: ['Origin convention: z = 0 is ground floor FFL, so natural ground is at -plinth.',
              'Maximum building height and number of storeys are set by the Duhok municipality for each plot.',
              Planning::LOCAL],
      sources: [Planning::IRC_R305]
    }
  end

  # ---------------------------------------------------------------------------
  # quantity take-off helpers
  # ---------------------------------------------------------------------------
  calculator('qto_room_finishes',
             category: 'planning',
             description: 'Finishes take-off for one rectangular room: floor & ceiling m2, wall gross/net m2 after ' \
                          'openings, plaster & paint m2, wall tiling m2, skirting m, with optional waste factors ' \
                          '(typical practice).',
             params: {
               length: { type: :number, default: 4000, min: 1, desc: 'internal, mm' },
               width: { type: :number, default: 3500, min: 1, desc: 'internal, mm' },
               height: { type: :number, default: 2900, min: 1, desc: 'floor to ceiling, mm' },
               openings: { type: :array, default: [],
                           desc: "[{type:'door'|'window', width, height, count}] or [[w,h],...] (windows), mm" },
               wall_tile_height: { type: :number, default: 0, min: 0, desc: 'tiling height on walls (wet rooms), mm' },
               floor_waste_pct: { type: :number, default: 7, min: 0, desc: 'tiles: 5-10% typical' },
               wall_tile_waste_pct: { type: :number, default: 10, min: 0 },
               paint_coats: { type: :integer, default: 2, min: 1 }
             }) do |p|
    l = p[:length] / 1000.0
    w = p[:width] / 1000.0
    h = p[:height] / 1000.0
    per = 2 * (l + w)
    floor = l * w
    open_area = 0.0
    door_width = 0.0
    tile_open = 0.0
    th = p[:wall_tile_height] / 1000.0
    p[:openings].each do |o|
      if o.is_a?(Array)
        ow = o[0].to_f / 1000
        oh = o[1].to_f / 1000
        typ = 'window'
        n = 1
      else
        o = o.each_with_object({}) { |(k, v), x| x[k.to_s] = v }
        ow = o['width'].to_f / 1000
        oh = o['height'].to_f / 1000
        typ = o['type'].to_s
        n = (o['count'] || 1).to_i
      end
      open_area += ow * oh * n
      door_width += ow * n if typ == 'door'
      tile_open += ow * [oh, th].min * n if typ == 'door' # windows usually above tile height in wet rooms
    end
    gross = per * h
    net = gross - open_area
    tiles_wall = th.positive? ? (per * [th, h].min - tile_open) : 0.0
    paint_wall = net - tiles_wall
    rows = [
      { item: 'Floor finish (tiles/parquet)', unit: 'm2', net: Planning.r(floor), with_waste: Planning.r(floor * (1 + p[:floor_waste_pct] / 100.0)) },
      { item: 'Skirting', unit: 'm', net: Planning.r(per - door_width), with_waste: Planning.r((per - door_width) * 1.05) },
      { item: 'Wall plaster (one face)', unit: 'm2', net: Planning.r(net), with_waste: Planning.r(net) },
      { item: 'Wall tiles', unit: 'm2', net: Planning.r(tiles_wall), with_waste: Planning.r(tiles_wall * (1 + p[:wall_tile_waste_pct] / 100.0)) },
      { item: "Wall paint (#{p[:paint_coats]} coats, area per coat)", unit: 'm2', net: Planning.r(paint_wall), with_waste: Planning.r(paint_wall) },
      { item: 'Ceiling plaster/paint or gypsum', unit: 'm2', net: Planning.r(floor), with_waste: Planning.r(floor) }
    ]
    {
      inputs: p,
      result: { floor_area_m2: Planning.r(floor), perimeter_m: Planning.r(per), wall_gross_m2: Planning.r(gross),
                openings_m2: Planning.r(open_area), wall_net_m2: Planning.r(net), rows: rows },
      checks: [],
      notes: ['Measured to internal finished faces. Waste factors are typical practice (cuts, breakage), not standards; ' \
              'use the measurement rules of your contract (e.g. deduct only openings above a minimum size).',
              'Plaster/paint areas are one wall face; add the other face of partitions in the next room.'],
      sources: []
    }
  end

  calculator('qto_blockwork',
             category: 'planning',
             description: 'Concrete blockwork take-off for a wall: net m2 after openings, number of blocks ' \
                          '(face size + joint), mortar m3, with waste (typical practice).',
             params: {
               length: { type: :number, default: 10_000, min: 1, desc: 'wall length, mm' },
               height: { type: :number, default: 3000, min: 1, desc: 'mm' },
               thickness: { type: :number, default: 200, min: 50, desc: 'block thickness, mm' },
               openings: { type: :array, default: [], desc: '[[w,h], ...] mm' },
               block_face: { type: :array, default: [400, 200], desc: '[length, height] of one block, mm' },
               joint: { type: :number, default: 10, min: 0, desc: 'mortar joint, mm' },
               waste_pct: { type: :number, default: 5, min: 0 }
             }) do |p|
    gross = p[:length] * p[:height] / 1e6
    open_a = p[:openings].sum { |o| o[0].to_f * o[1].to_f / 1e6 }
    net = gross - open_a
    bl, bh = p[:block_face].map(&:to_f)
    per_m2 = 1e6 / ((bl + p[:joint]) * (bh + p[:joint]))
    blocks = net * per_m2
    wall_vol = net * p[:thickness] / 1000.0
    block_vol = blocks * bl * bh * p[:thickness] / 1e9
    mortar = [wall_vol - block_vol, 0].max
    {
      inputs: p,
      result: { wall_gross_m2: Planning.r(gross), openings_m2: Planning.r(open_a), wall_net_m2: Planning.r(net),
                blocks_per_m2: Planning.r(per_m2), blocks: blocks.ceil,
                blocks_with_waste: (blocks * (1 + p[:waste_pct] / 100.0)).ceil,
                mortar_m3_solid_joints: Planning.r(mortar, 3), wall_volume_m3: Planning.r(wall_vol, 3) },
      checks: [],
      notes: ['Hollow blocks take extra mortar in the cells at bed joints; increase mortar by 20-30% (typical practice).',
              'Add lintels over openings and bond beams as the structural engineer specifies.'],
      sources: []
    }
  end

  calculator('qto_rebar_weight',
             category: 'planning',
             description: 'Reinforcement weight: kg/m = d^2/162 (d in mm, steel 7850 kg/m3), per bar mark and total, ' \
                          'with lap/waste allowance; for the BOQ.',
             params: {
               bars: { type: :array, required: true,
                       example: [{ 'mark' => 'F1 bottom', 'diameter' => 16, 'length' => 2.0, 'count' => 18 },
                                 { 'mark' => 'C1 vertical', 'diameter' => 16, 'length' => 4.2, 'count' => 8 }],
                       desc: '[{mark, diameter (mm), length (m, each bar), count}]' },
               waste_pct: { type: :number, default: 5, min: 0, desc: 'laps, cutting waste (typical 3-8%)' }
             }) do |p|
    rows = p[:bars].map do |b|
      b = b.each_with_object({}) { |(k, v), x| x[k.to_s] = v }
      d = b['diameter'].to_f
      kgm = d * d / 162.0
      len = b['length'].to_f * (b['count'] || 1).to_i
      { mark: b['mark'].to_s, diameter_mm: d, kg_per_m: Planning.r(kgm, 3), total_length_m: Planning.r(len),
        weight_kg: Planning.r(kgm * len) }
    end
    total = rows.sum { |x| x[:weight_kg] }
    by_dia = rows.group_by { |x| x[:diameter_mm] }.map { |d, v| ["T#{d.round}", Planning.r(v.sum { |x| x[:weight_kg] })] }.to_h
    {
      inputs: p,
      result: { rows: rows, by_diameter_kg: by_dia, total_kg: Planning.r(total),
                total_with_waste_kg: Planning.r(total * (1 + p[:waste_pct] / 100.0)),
                total_with_waste_t: Planning.r(total * (1 + p[:waste_pct] / 100.0) / 1000.0, 3) },
      checks: [],
      notes: ['d^2/162 = 7850 kg/m3 x pi/4 x d^2 / 10^6 (exact divisor 162.2): standard quick rule.',
              'Bar lengths should come from the bar bending schedule of the structural drawings.'],
      sources: []
    }
  end

  calculator('boq_rates',
             category: 'planning',
             description: 'Prices a bill of quantities with unit rates THE USER supplies (no built-in prices): ' \
                          'amount per item, subtotal, optional contingency %, total; flags items without a rate.',
             params: {
               items: { type: :array, required: true,
                        example: [{ 'item' => 'Concrete C25 footings', 'unit' => 'm3', 'qty' => 12.5 },
                                  { 'item' => 'Blockwork 200 mm', 'unit' => 'm2', 'qty' => 180 }],
                        desc: '[{item, unit, qty, rate?}] rate in the user currency per unit' },
               currency: { type: :string, default: 'IQD' },
               contingency_pct: { type: :number, default: 0, min: 0, max: 50 }
             }) do |p|
    missing = []
    rows = p[:items].each_with_index.map do |entry, i|
      row_in = entry.each_with_object({}) { |(k, v), x| x[k.to_s] = v }
      rate = row_in['rate'].nil? ? nil : row_in['rate'].to_f
      qty = row_in['qty'].to_f
      missing << (row_in['item'] || "item #{i + 1}").to_s if rate.nil?
      { no: i + 1, item: row_in['item'].to_s, unit: row_in['unit'].to_s, qty: Planning.r(qty, 3), rate: rate,
        amount: rate ? Planning.r(qty * rate) : nil }
    end
    sub = rows.sum { |x| x[:amount] || 0 }
    cont = sub * p[:contingency_pct] / 100.0
    {
      inputs: p.reject { |k, _| k == :items },
      result: { currency: p[:currency], rows: rows, subtotal: Planning.r(sub), contingency: Planning.r(cont),
                total: Planning.r(sub + cont), items_without_rate: missing, complete: missing.empty? },
      checks: [],
      notes: ['Unit rates are the user\'s (contractor quotes / current Duhok market); this tool has no prices.',
              'Quantities from the model are net; apply waste factors before pricing if the rates exclude them.'],
      sources: []
    }
  end
end
