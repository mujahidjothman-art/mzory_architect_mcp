# frozen_string_literal: true

module MzoryArchitect
  # Interior design calculators: kitchens, bathrooms, furniture clearances,
  # tiling quantities and false-ceiling (gypsum board) drops.
  #
  # Pure maths: nothing here touches Sketchup, so everything is unit-testable.
  # All inputs/outputs in millimetres unless the key says otherwise.
  #
  # Code numbers: NKBA Kitchen Planning Guidelines (2022 PDF), IRC 2021, IPC 2021,
  # 2010 ADA Standards. Everything marked "typical practice" / "rule of thumb" is
  # professional practice (cf. Neufert Architects' Data), NOT a code requirement.
  # Iraqi / Kurdistan Region codes and the project's engineers govern.
  module Interiors
    IN = 25.4
    FT = 304.8

    NKBA = 'NKBA Kitchen Planning Guidelines (2022) – https://kb.nkba.org/uploads/2022/05/Kitchen-Planning-Guidelines.pdf'
    IRC_R307 = 'IRC 2021 §R307.1 & Figure R307.1 (minimum fixture clearances) – ' \
               'https://codes.iccsafe.org/content/IRC2021P2/chapter-3-building-planning'
    IRC_P2705 = 'IRC 2021 §P2705.1 (WC 15 in to centreline, 21 in in front) – ' \
                'https://codes.iccsafe.org/content/IRC2021P2/chapter-27-plumbing-fixtures'
    IRC_P2708 = 'IRC 2021 §P2708.1 (shower >= 900 sq in, 30 in min. dimension) – ' \
                'https://codes.iccsafe.org/content/IRC2021P2/chapter-27-plumbing-fixtures'
    IRC_R305 = 'IRC 2021 §R305.1 (ceiling height) – https://codes.iccsafe.org/content/IRC2021P2/chapter-3-building-planning'
    IPC_405 = 'IPC 2021 §405.3.1 (WC 15 in to side, 30 in c/c, 21 in in front) – ' \
              'https://codes.iccsafe.org/content/IPC2021P2/chapter-4-fixtures-faucets-and-fixture-fittings'
    ADA_CH6 = '2010 ADA Standards §§604-609 – https://www.access-board.gov/ada/chapter/ch06/'
    NEUFERT = "Neufert, Architects' Data, 4th ed. (Wiley-Blackwell 2012) – typical practice"
    LOCAL = 'Iraqi / Kurdistan Region codes and the project engineers govern; these are international references.'

    module_function

    def r(v, n = 0)
      n.zero? ? v.to_f.round : v.to_f.round(n)
    end

    def check(rule, value, limit, ok, source)
      { rule: rule, value: value, limit: limit, ok: ok ? true : false, source: source }
    end

    def xy(p)
      raise ArgumentError, "expected [x, y] in mm, got #{p.inspect}" unless p.is_a?(Array) && p.size >= 2

      [p[0].to_f, p[1].to_f]
    end

    # ------------------------------------------------------------------
    # polygon helpers (also used by the interior builders)
    # ------------------------------------------------------------------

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

    # Counter-clockwise copy of a polygon without a repeated closing point.
    def ccw(poly)
      pts = poly.map { |p| xy(p) }
      pts.pop if pts.size > 3 && pts.first == pts.last
      raise ArgumentError, 'a room polygon needs at least 3 points' if pts.size < 3

      signed_area(pts).negative? ? pts.reverse : pts
    end

    # Inward (positive d) mitre offset of a CCW polygon by a constant distance.
    def inset(poly, d)
      pts = ccw(poly)
      n = pts.size
      lines = (0...n).map do |i|
        a = pts[i]
        b = pts[(i + 1) % n]
        len = Math.hypot(b[0] - a[0], b[1] - a[1])
        raise ArgumentError, 'polygon has a zero-length edge' if len < 1e-6

        nx = -(b[1] - a[1]) / len # left normal = inside for CCW
        ny = (b[0] - a[0]) / len
        [[a[0] + nx * d, a[1] + ny * d], [b[0] - a[0], b[1] - a[1]]]
      end
      out = (0...n).map do |i|
        l1 = lines[(i - 1) % n]
        l2 = lines[i]
        p1, d1 = l1
        p2, d2 = l2
        den = d1[0] * d2[1] - d1[1] * d2[0]
        if den.abs < 1e-9
          p2
        else
          t = ((p2[0] - p1[0]) * d2[1] - (p2[1] - p1[1]) * d2[0]) / den
          [p1[0] + d1[0] * t, p1[1] + d1[1] * t]
        end
      end
      area = signed_area(out)
      raise ArgumentError, "offset #{d} mm collapses the room polygon" if area <= 1.0

      out
    end

    # Even-odd point-in-polygon test.
    def inside?(pt, poly)
      x, y = pt
      c = false
      j = poly.size - 1
      poly.each_with_index do |a, i|
        b = poly[j]
        if (a[1] > y) != (b[1] > y) && x < (b[0] - a[0]) * (y - a[1]) / (b[1] - a[1]).to_f + a[0]
          c = !c
        end
        j = i
      end
      c
    end

    # Open polylines along a CLOSED loop with gaps cut out. loop: [[x,y],...];
    # gaps: [[s_from, s_to], ...] in distance along the loop from point 0.
    def loop_runs(loop, gaps)
      pts = loop + [loop.first]
      cum = [0.0]
      pts.each_cons(2) { |a, b| cum << cum.last + Math.hypot(b[0] - a[0], b[1] - a[1]) }
      per = cum.last
      at = lambda do |s|
        s %= per
        i = (0...(pts.size - 1)).find { |k| cum[k + 1] >= s } || pts.size - 2
        a = pts[i]
        b = pts[i + 1]
        f = (s - cum[i]) / [cum[i + 1] - cum[i], 1e-9].max
        [a[0] + (b[0] - a[0]) * f, a[1] + (b[1] - a[1]) * f]
      end
      g = gaps.map { |a, b| [a % per, (a % per) + (b - a)] }.sort
      return [] if g.empty?

      runs = []
      g.each_with_index do |(_, e), i|
        nxt = i + 1 < g.size ? g[i + 1][0] : g[0][0] + per
        next if nxt - e < 20

        run = [at.call(e)]
        verts = []
        cum[0...-1].each_with_index do |c, k|
          [c, c + per].each { |cc| verts << [cc, pts[k]] if cc > e + 1 && cc < nxt - 1 }
        end
        verts.sort_by(&:first).each { |_, q| run << q }
        run << at.call(nxt)
        runs << run
      end
      runs
    end

    # Distance along a closed loop of the point nearest to p.
    def loop_param(loop, p)
      pts = loop + [loop.first]
      best = nil
      acc = 0.0
      pts.each_cons(2) do |a, b|
        dx = b[0] - a[0]
        dy = b[1] - a[1]
        len = Math.hypot(dx, dy)
        t = len < 1e-9 ? 0 : (((p[0] - a[0]) * dx + (p[1] - a[1]) * dy) / (len * len)).clamp(0.0, 1.0)
        q = [a[0] + dx * t, a[1] + dy * t]
        dd = Math.hypot(p[0] - q[0], p[1] - q[1])
        best = [dd, acc + t * len] if best.nil? || dd < best[0]
        acc += len
      end
      best[1]
    end

    # ------------------------------------------------------------------
    # kitchen module list analysis (shared by kitchen_layout_check and kitchen_run)
    # ------------------------------------------------------------------

    TALL = %w[oven_tower fridge_tower tall fridge].freeze
    COUNTER = %w[base drawer sink cooktop dishwasher corner filler].freeze

    # [{type:, width:}] or ["sink:800", ...] -> [{type:, width:, x0:, x1:}]
    def parse_modules(list)
      x = 0.0
      Array(list).map do |m|
        type, width = if m.is_a?(String)
                        a, b = m.split(':')
                        [a, b]
                      elsif m.is_a?(Hash)
                        h = m.each_with_object({}) { |(k, v), o| o[k.to_s] = v }
                        [h['type'], h['width']]
                      else
                        raise ArgumentError, "module must be 'type:width' or {type:, width:} (got #{m.inspect})"
                      end
        type = type.to_s.strip
        w = Float(width || default_width(type))
        raise ArgumentError, "module #{type}: width must be > 0" unless w.positive?

        h = { type: type, width: w, x0: x, x1: x + w }
        if m.is_a?(Hash)
          m.each { |k, v| h[k.to_sym] = v unless %w[type width].include?(k.to_s) }
        end
        x += w
        h
      end
    end

    def default_width(type)
      { 'dishwasher' => 600, 'oven_tower' => 600, 'fridge_tower' => 600, 'fridge' => 900, 'sink' => 800,
        'cooktop' => 900, 'drawer' => 600, 'filler' => 50, 'corner' => 1100, 'tall' => 600, 'void' => 600 }[type] || 600
    end

    # Continuous counter frontage left/right of a module (stops at tall units, voids and run ends).
    def landing(mods, idx)
      left = 0.0
      (idx - 1).downto(0) do |i|
        break unless COUNTER.include?(mods[i][:type])

        left += mods[i][:width]
      end
      right = 0.0
      ((idx + 1)...mods.size).each do |i|
        break unless COUNTER.include?(mods[i][:type])

        right += mods[i][:width]
      end
      [left, right]
    end

    def kitchen_triangle(sink, cook, fridge, aisle: nil, cooks: 1)
      s = xy(sink)
      c = xy(cook)
      f = xy(fridge)
      legs = {
        sink_cooktop: Math.hypot(c[0] - s[0], c[1] - s[1]),
        cooktop_fridge: Math.hypot(f[0] - c[0], f[1] - c[1]),
        fridge_sink: Math.hypot(s[0] - f[0], s[1] - f[1])
      }
      total = legs.values.sum
      checks = legs.map do |k, v|
        check("Triangle leg #{k}", r(v), '1219-2743 mm (4-9 ft)', v >= 4 * FT - 0.5 && v <= 9 * FT + 0.5,
              'NKBA Guideline 3')
      end
      checks << check('Triangle total', r(total), '<= 7925 mm (26 ft)', total <= 26 * FT + 0.5, 'NKBA Guideline 3')
      if aisle
        need = cooks.to_i > 1 ? 48 * IN : 42 * IN
        checks << check("Work aisle (#{cooks.to_i > 1 ? 'two or more cooks' : 'one cook'})", r(aisle),
                        ">= #{r(need)} mm", aisle.to_f >= need - 0.5, 'NKBA Guideline 6')
      end
      { legs_mm: legs.transform_values { |v| r(v) }, legs_ft: legs.transform_values { |v| r(v / FT, 2) },
        total_mm: r(total), total_ft: r(total / FT, 2), checks: checks }
    end
  end

  # ======================================================================
  # calculators
  # ======================================================================

  calculator('kitchen_work_triangle',
             category: 'interiors',
             description: 'Work triangle between sink, cooktop and fridge (centre-front points in plan, mm): ' \
                          'leg lengths and total vs NKBA Guideline 3 (each leg 4-9 ft, total <= 26 ft) and ' \
                          'optional work-aisle check vs NKBA Guideline 6 (42 in one cook / 48 in two cooks).',
             params: {
               sink: { type: :array, required: true, example: [1500, 300], desc: '[x, y] centre-front of sink, mm' },
               cooktop: { type: :array, required: true, example: [3400, 300], desc: '[x, y] centre-front of hob, mm' },
               fridge: { type: :array, required: true, example: [300, 1800], desc: '[x, y] centre-front of fridge, mm' },
               aisle_width: { type: :number, desc: 'clear width between opposing counters / island, mm' },
               cooks: { type: :integer, default: 1, min: 1, max: 4 },
               island_blocks_leg: { type: :boolean, default: false,
                                    desc: 'true if an island/peninsula cuts a leg by more than 305 mm (12 in)' }
             }) do |p|
    t = Interiors.kitchen_triangle(p[:sink], p[:cooktop], p[:fridge], aisle: p[:aisle_width], cooks: p[:cooks])
    checks = t[:checks]
    checks << Interiors.check('Island/peninsula intersects a leg', p[:island_blocks_leg] ? 'yes' : 'no',
                              'no leg cut by more than 12 in (305 mm)', !p[:island_blocks_leg], 'NKBA Guideline 3')
    {
      inputs: p,
      result: { legs_mm: t[:legs_mm], legs_ft: t[:legs_ft], total_mm: t[:total_mm], total_ft: t[:total_ft],
                ok: checks.all? { |c| c[:ok] } },
      checks: checks,
      notes: ['Measure legs from the centre-front of each appliance/sink.',
              'The triangle is a guideline: in kitchens with several cooks NKBA also accepts work zones; keep ' \
              'traffic (walkways 36 in / 915 mm, NKBA Guideline 8) out of the triangle.', Interiors::LOCAL],
      sources: [Interiors::NKBA]
    }
  end

  calculator('kitchen_layout_check',
             category: 'interiors',
             description: 'Checks a kitchen_run module list (same format as the builder) against NKBA landing ' \
                          'areas (sink 24/18 in, cooktop 12/15 in, fridge 15 in, oven/microwave 15 in), ' \
                          'dishwasher within 36 in of the sink, prep area 36 in, total frontage 158 in, plus ' \
                          'counter height, wall-cabinet gap and hood height (typical practice).',
             params: {
               modules: { type: :array, required: true,
                          example: ['fridge_tower:600', 'drawer:600', 'sink:800', 'dishwasher:600', 'base:600',
                                    'cooktop:900', 'drawer:600'],
                          desc: 'list in run order: "type:width" or {type, width}' },
               counter_height: { type: :number, default: 900 },
               wall_gap: { type: :number, default: 550, desc: 'counter top to underside of wall cabinets, mm' },
               hood_height: { type: :number, default: 700, desc: 'hob to underside of hood, mm' },
               cooktop_type: { type: :enum, values: %w[gas induction], default: 'gas' },
               other_runs_frontage: { type: :number, default: 0, desc: 'counter frontage of other runs / island, mm' }
             }) do |p|
    mods = Interiors.parse_modules(p[:modules])
    checks = []
    notes = []
    inch = Interiors::IN
    sinks = mods.each_index.select { |i| mods[i][:type] == 'sink' }
    cooks = mods.each_index.select { |i| mods[i][:type] == 'cooktop' }
    fridges = mods.each_index.select { |i| %w[fridge fridge_tower].include?(mods[i][:type]) }
    ovens = mods.each_index.select { |i| mods[i][:type] == 'oven_tower' }
    dws = mods.each_index.select { |i| mods[i][:type] == 'dishwasher' }

    sinks.each do |i|
      l, rr = Interiors.landing(mods, i)
      big, small = [l, rr].max, [l, rr].min
      checks << Interiors.check('Sink landing (larger side)', Interiors.r(big), '>= 610 mm (24 in)', big >= 24 * inch - 1,
                                'NKBA Guideline 11')
      checks << Interiors.check('Sink landing (smaller side)', Interiors.r(small), '>= 457 mm (18 in)',
                                small >= 18 * inch - 1, 'NKBA Guideline 11')
      checks << Interiors.check('Prep area beside sink', Interiors.r(big), '>= 914 mm (36 in) continuous',
                                big >= 36 * inch - 1, 'NKBA Guideline 12')
    end
    cooks.each do |i|
      l, rr = Interiors.landing(mods, i)
      big, small = [l, rr].max, [l, rr].min
      checks << Interiors.check('Cooktop landing (larger side)', Interiors.r(big), '>= 381 mm (15 in)',
                                big >= 15 * inch - 1, 'NKBA Guideline 17')
      checks << Interiors.check('Cooktop landing (smaller side)', Interiors.r(small), '>= 305 mm (12 in)',
                                small >= 12 * inch - 1, 'NKBA Guideline 17')
    end
    fridges.each do |i|
      l, rr = Interiors.landing(mods, i)
      checks << Interiors.check('Fridge landing (handle side)', Interiors.r([l, rr].max), '>= 381 mm (15 in)',
                                [l, rr].max >= 15 * inch - 1, 'NKBA Guideline 16')
    end
    ovens.each do |i|
      l, rr = Interiors.landing(mods, i)
      checks << Interiors.check('Oven / microwave landing', Interiors.r([l, rr].max), '>= 381 mm (15 in) beside',
                                [l, rr].max >= 15 * inch - 1, 'NKBA Guidelines 22-23')
    end
    dws.each do |i|
      d = sinks.map do |s|
        a = mods[s]
        b = mods[i]
        b[:x0] >= a[:x1] ? b[:x0] - a[:x1] : [a[:x0] - b[:x1], 0].max
      end.min
      next notes << 'Dishwasher without a sink in this run: check NKBA Guideline 13 across runs.' if d.nil?

      checks << Interiors.check('Dishwasher to sink edge', Interiors.r(d), '<= 914 mm (36 in)', d <= 36 * inch + 1,
                                'NKBA Guideline 13')
    end
    if sinks.any? && cooks.any?
      s = mods[sinks.first]
      c = mods[cooks.first]
      gap = c[:x0] >= s[:x1] ? c[:x0] - s[:x1] : s[:x0] - c[:x1]
      checks << Interiors.check('Counter between sink and hob', Interiors.r(gap), '>= 600 mm (rule of thumb)',
                                gap >= 600, 'Typical practice (prep zone between wet and hot)')
    end
    frontage = mods.select { |m| Interiors::COUNTER.include?(m[:type]) && m[:type] != 'filler' }.sum { |m| m[:width] }
    frontage += p[:other_runs_frontage].to_f
    checks << Interiors.check('Total countertop frontage', Interiors.r(frontage), '>= 4013 mm (158 in)',
                              frontage >= 158 * inch - 1, 'NKBA Guideline 25')
    ch = p[:counter_height].to_f
    checks << Interiors.check('Counter height', Interiors.r(ch), '850-950 mm (typical; NKBA 28-45 in range)',
                              ch.between?(850, 950), 'Typical practice / NKBA Guideline 25')
    wg = p[:wall_gap].to_f
    checks << Interiors.check('Counter to wall cabinets', Interiors.r(wg), '>= 381 mm (15 in); 500-600 typical',
                              wg >= 15 * inch - 1, 'NKBA Guideline 25 (15 in clearance above counter)')
    hh = p[:hood_height].to_f
    lim = p[:cooktop_type] == 'gas' ? [650, 750] : [550, 700]
    checks << Interiors.check("Hood above #{p[:cooktop_type]} hob", Interiors.r(hh), "#{lim[0]}-#{lim[1]} mm typical",
                              hh.between?(lim[0], lim[1]),
                              'Hood manufacturer instructions govern (typical practice); NKBA Guideline 18 >= 24 in')
    notes << 'NKBA Guideline 24: where two landing areas are shared, use the larger plus 12 in (305 mm).'
    notes << 'Landing measured along this run only; an island within 48 in (1219 mm) can supply the fridge/oven ' \
             'landing (NKBA 16, 23).'
    notes << Interiors::LOCAL
    {
      inputs: p,
      result: { run_length_mm: Interiors.r(mods.sum { |m| m[:width] }), counter_frontage_mm: Interiors.r(frontage),
                modules: mods.map { |m| { type: m[:type], width: m[:width], x0: m[:x0], x1: m[:x1] } },
                ok: checks.all? { |c| c[:ok] } },
      checks: checks, notes: notes, sources: [Interiors::NKBA]
    }
  end

  calculator('bathroom_clearance_check',
             category: 'interiors',
             description: 'Bathroom fixture clearances: WC centreline to side wall/fixture, clear space in front ' \
                          'of WC and basin, shower size and the space in front of it. Mode "irc" (IRC 2021 ' \
                          'R307.1/P2705.1/P2708.1, IPC 405.3.1) or "ada" (2010 ADA Standards 604-608).',
             params: {
               mode: { type: :enum, values: %w[irc ada], default: 'irc' },
               wc_to_side_left: { type: :number, default: 450, desc: 'WC centreline to left wall/fixture, mm' },
               wc_to_side_right: { type: :number, default: 450, desc: 'WC centreline to right wall/fixture, mm' },
               wc_front_clear: { type: :number, default: 700, desc: 'front of WC to opposite wall/fixture, mm' },
               basin_front_clear: { type: :number, default: 700, desc: 'front of basin to opposite obstruction, mm' },
               shower_size: { type: :array, default: [900, 900], desc: '[width, depth] finished inside, mm' },
               shower_front_clear: { type: :number, default: 700, desc: 'clear space in front of shower entry, mm' },
               room_size: { type: :array, default: [2400, 1800], desc: '[L, W] for ADA turning circle, mm' },
               wc_seat_height: { type: :number, default: 420, desc: 'top of seat above floor, mm' },
               basin_rim_height: { type: :number, default: 850, desc: 'mm' }
             }) do |p|
    inch = Interiors::IN
    side = [p[:wc_to_side_left], p[:wc_to_side_right]].map(&:to_f)
    checks = []
    sw, sd = p[:shower_size].map(&:to_f)
    if p[:mode] == 'irc'
      checks << Interiors.check('WC centreline to side (min of both)', Interiors.r(side.min), '>= 381 mm (15 in)',
                                side.min >= 15 * inch - 0.5, 'IRC 2021 R307.1 / P2705.1; IPC 2021 405.3.1')
      checks << Interiors.check('Clear space in front of WC', Interiors.r(p[:wc_front_clear]), '>= 533 mm (21 in)',
                                p[:wc_front_clear].to_f >= 21 * inch - 0.5, 'IRC 2021 R307.1 / P2705.1')
      checks << Interiors.check('Clear space in front of basin', Interiors.r(p[:basin_front_clear]),
                                '>= 533 mm (21 in)', p[:basin_front_clear].to_f >= 21 * inch - 0.5,
                                'IRC 2021 Figure R307.1')
      checks << Interiors.check('Shower min. dimension', Interiors.r([sw, sd].min), '>= 762 mm (30 in)',
                                [sw, sd].min >= 30 * inch - 0.5, 'IRC 2021 P2708.1')
      area_in2 = sw * sd / (inch * inch)
      checks << Interiors.check('Shower area', "#{area_in2.round} sq in", '>= 900 sq in (0.58 m2)',
                                area_in2 >= 899.5, 'IRC 2021 P2708.1')
      checks << Interiors.check('Clear space in front of shower opening', Interiors.r(p[:shower_front_clear]),
                                '>= 610 mm (24 in)', p[:shower_front_clear].to_f >= 24 * inch - 0.5,
                                'IRC 2021 Figure R307.1')
    else
      checks << Interiors.check('WC centreline to side wall', Interiors.r(side.min), '406-457 mm (16-18 in)',
                                side.min.between?(16 * inch - 0.5, 18 * inch + 0.5), 'ADA 2010 604.2')
      checks << Interiors.check('WC clearance depth from rear wall (pan + front space)',
                                Interiors.r(p[:wc_front_clear].to_f + 700), '>= 1422 mm (56 in)',
                                p[:wc_front_clear].to_f + 700 >= 56 * inch - 0.5, 'ADA 2010 604.3.1 (pan ~700 assumed)')
      checks << Interiors.check('WC clearance width from side wall', Interiors.r(side.min + side.max),
                                '>= 1524 mm (60 in)', side.min + side.max >= 60 * inch - 0.5, 'ADA 2010 604.3.1')
      checks << Interiors.check('Seat height', Interiors.r(p[:wc_seat_height]), '432-483 mm (17-19 in)',
                                p[:wc_seat_height].to_f.between?(17 * inch - 0.5, 19 * inch + 0.5), 'ADA 2010 604.4')
      checks << Interiors.check('Basin rim height', Interiors.r(p[:basin_rim_height]), '<= 864 mm (34 in)',
                                p[:basin_rim_height].to_f <= 34 * inch + 0.5, 'ADA 2010 606.3')
      # transfer showers are exactly 36x36 in; allow +/- 13 mm construction tolerance (ADA 104.1.1)
      transfer = sw.between?(36 * inch - 13, 36 * inch + 13) && sd.between?(36 * inch - 13, 36 * inch + 13)
      rollin = [sw, sd].min >= 30 * inch - 0.5 && [sw, sd].max >= 60 * inch - 0.5
      checks << Interiors.check('Shower type', "#{sw.round}x#{sd.round}",
                                'transfer 915x915 (36x36 in) or roll-in >= 760x1525 (30x60 in)',
                                transfer || rollin, 'ADA 2010 608.2.1 / 608.2.2')
      l, w = p[:room_size].map(&:to_f)
      checks << Interiors.check('Turning space (room min. side)', Interiors.r([l, w].min), '>= 1524 mm (60 in) circle',
                                [l, w].min >= 60 * inch - 0.5, 'ADA 2010 603.2.1 / 304.3')
    end
    {
      inputs: p, result: { mode: p[:mode], ok: checks.all? { |c| c[:ok] } }, checks: checks,
      notes: ['Comfortable practice: WC centreline 450 mm to wall, 700-800 mm clear in front (rule of thumb).',
              'Measure to finished surfaces (tiles included).', Interiors::LOCAL],
      sources: [Interiors::IRC_R307, Interiors::IRC_P2705, Interiors::IRC_P2708, Interiors::IPC_405, Interiors::ADA_CH6]
    }
  end

  calculator('furniture_clearances',
             category: 'interiors',
             description: 'Typical-practice furniture clearances (walkways, sofa to coffee table, dining chair ' \
                          'pull-out, bed sides, wardrobe front, TV viewing distance). Optionally checks your ' \
                          'measured values. Neufert-style rules of thumb, not code.',
             params: {
               values: { type: :object, default: {},
                         desc: 'measured mm, any of: walkway, sofa_to_coffee_table, dining_table_to_wall, ' \
                               'bed_side, bed_foot, wardrobe_front, tv_distance, kitchen_island_aisle' },
               tv_size_in: { type: :number, default: 65, desc: 'TV diagonal (inches) for viewing distance' }
             }) do |p|
    diag = p[:tv_size_in].to_f * Interiors::IN
    rules = {
      walkway: [900, 1200, 'main walkway between furniture'],
      sofa_to_coffee_table: [400, 450, 'reach a drink, pass knees'],
      dining_table_to_wall: [900, 1100, 'chair pulled out + seated person (1100 if someone walks behind)'],
      bed_side: [600, 700, 'make the bed, get up'],
      bed_foot: [700, 900, 'walk past the foot of the bed'],
      wardrobe_front: [900, 1000, 'open hinged doors / drawers and stand'],
      tv_distance: [(diag * 1.2).round, (diag * 2.5).round, '1.2-2.5 x diagonal (4K TV)'],
      kitchen_island_aisle: [1067, 1219, 'NKBA work aisle 42 in (one cook) / 48 in (two cooks)']
    }
    table = rules.map { |k, (mn, good, why)| { item: k.to_s, min_mm: mn, comfortable_mm: good, why: why } }
    checks = p[:values].map do |k, v|
      rule = rules[k.to_sym]
      next nil unless rule

      src = k.to_sym == :kitchen_island_aisle ? 'NKBA Guideline 6' : 'Typical practice (Neufert)'
      Interiors.check(k.to_s, v.to_f.round, ">= #{rule[0]} mm (comfortable #{rule[1]})", v.to_f >= rule[0], src)
    end.compact
    {
      inputs: p, result: { table: table, ok: checks.all? { |c| c[:ok] } }, checks: checks,
      notes: ['Rules of thumb for comfortable use; accessible homes need 1500 mm turning circles (ADA 304).',
              'Keep 1000-1200 mm in front of kitchen appliances you open fully (oven, dishwasher).'],
      sources: [Interiors::NEUFERT, Interiors::NKBA]
    }
  end

  calculator('tile_quantities',
             category: 'interiors',
             description: 'Tiles / boxes for a floor or wall: area (or length x width) + tile size + joint + ' \
                          'waste % -> number of tiles, boxes, adhesive and grout (typical manufacturer formulas).',
             params: {
               area_m2: { type: :number, desc: 'net area m2 (overrides length x width)' },
               length: { type: :number, default: 4000, desc: 'room length, mm' },
               width: { type: :number, default: 3000, desc: 'room width, mm' },
               deduct_m2: { type: :number, default: 0, desc: 'openings / fixed furniture to deduct, m2' },
               tile: { type: :array, default: [600, 600], desc: '[w, h] mm' },
               tile_thickness: { type: :number, default: 9, desc: 'mm (for grout)' },
               joint: { type: :number, default: 2, min: 0, desc: 'joint width mm' },
               pattern: { type: :enum, values: %w[straight brick diagonal herringbone], default: 'straight' },
               waste_pct: { type: :number, desc: 'override waste %, default by pattern 10/10/15/15' },
               per_box: { type: :integer, desc: 'tiles per box (default from tile size)' },
               perimeter_m: { type: :number, desc: 'room perimeter for skirting, m' }
             }) do |p|
    area = if p[:area_m2]
             p[:area_m2].to_f
           elsif p[:length] && p[:width]
             p[:length].to_f * p[:width].to_f / 1e6
           else
             raise ArgumentError, 'tile_quantities: give area_m2 or length and width'
           end
    area -= p[:deduct_m2].to_f
    raise ArgumentError, 'tile_quantities: net area must be > 0' unless area.positive?

    tw, th = p[:tile].map(&:to_f)
    j = p[:joint].to_f
    cover = (tw + j) * (th + j) / 1e6
    waste = p[:waste_pct] || { 'straight' => 10, 'brick' => 10, 'diagonal' => 15, 'herringbone' => 15 }[p[:pattern]]
    exact = area / cover
    tiles = (exact * (1 + waste.to_f / 100.0) - 1e-9).ceil
    per_box = p[:per_box] || begin
      a = tw * th
      if a >= 1_440_000 then 1
      elsif a >= 720_000 then 2
      elsif a >= 360_000 then 4
      elsif a >= 180_000 then 6
      elsif a >= 90_000 then 11
      else (1_000_000 / a).floor
      end
    end
    boxes = (tiles.to_f / per_box).ceil
    grout = ((tw + th) / (tw * th)) * p[:tile_thickness].to_f * j * 1.6
    adhesive = tw * th >= 360_000 ? 6.0 : 4.5
    res = {
      net_area_m2: Interiors.r(area, 2), tile_cover_m2: Interiors.r(cover, 4), tiles_exact: Interiors.r(exact, 2),
      waste_pct: waste, tiles: tiles, per_box: per_box, boxes: boxes, area_supplied_m2: Interiors.r(boxes * per_box * tw * th / 1e6, 2),
      grout_kg: Interiors.r(grout * area, 1), adhesive_kg: Interiors.r(adhesive * area, 0)
    }
    res[:skirting_m] = Interiors.r(p[:perimeter_m].to_f * 1.05, 1) if p[:perimeter_m]
    {
      inputs: p, result: res, checks: [],
      notes: ['tiles = net area / ((w+j) x (h+j)) x (1 + waste), rounded up; boxes rounded up.',
              'Waste (rule of thumb): straight 10 %, diagonal/herringbone 15 %, many cuts or small rooms +5 %.',
              'Grout kg/m2 = (w+h)/(w*h) x thickness x joint x 1.6 (common manufacturer formula); adhesive ' \
              '~4-6 kg/m2 (10-12 mm notched trowel, back-butter tiles >= 600 mm). Check the product data sheet.',
              'Order all boxes from ONE production batch (shade/calibre).'],
      sources: ['Typical practice (tile and grout manufacturers\' consumption tables)']
    }
  end

  calculator('ceiling_drop_guide',
             category: 'interiors',
             description: 'Gypsum-board false ceiling planner: plenum needed for downlights / AC ducts / cove ' \
                          'LED, resulting ceiling levels and clear height checks, cove and shadow-gap ' \
                          'dimensions, framing spacings (typical practice; manufacturer systems govern).',
             params: {
               slab_height: { type: :number, default: 3200, desc: 'finished floor to slab soffit, mm' },
               field_height: { type: :number, default: 3000, desc: 'proposed main ceiling level, mm' },
               band_height: { type: :number, default: 2750, desc: 'proposed bulkhead/cove band underside, mm' },
               downlight_depth: { type: :number, default: 80, desc: 'recessed downlight body depth, mm' },
               duct_height: { type: :number, default: 0, desc: 'AC duct incl. insulation (0 = none), mm' },
               room: { type: :enum, values: %w[living bedroom kitchen bathroom corridor], default: 'living' }
             }) do |p|
    board = 12.5
    framing = 27 + 27 # two-level grid (main + furring channels), typical
    slab = p[:slab_height].to_f
    field = p[:field_height].to_f
    band = p[:band_height].to_f
    plenum_field = slab - field - board
    need_dl = p[:downlight_depth].to_f + 25 + framing / 2.0
    need_duct = p[:duct_height].to_f.positive? ? p[:duct_height].to_f + 50 + framing : 0
    plenum_band = slab - band - board
    checks = []
    checks << Interiors.check('Plenum above main field for downlights', Interiors.r(plenum_field),
                              ">= #{Interiors.r(need_dl)} mm", plenum_field >= need_dl,
                              'Typical practice: fitting depth + 25 mm + framing')
    if need_duct.positive?
      checks << Interiors.check('Plenum above bulkhead for AC duct', Interiors.r(plenum_band),
                                ">= #{Interiors.r(need_duct)} mm", plenum_band >= need_duct,
                                'Typical practice: duct + insulation + hangers; run ducts in the bulkhead band')
    end
    min_h = p[:room] == 'bathroom' ? 2032 : 2134
    checks << Interiors.check('Clear height under lowest ceiling', Interiors.r(band), ">= #{min_h} mm (code minimum)",
                              band >= min_h, 'IRC 2021 R305.1 (7 ft habitable; 6 ft 8 in bathrooms)')
    comfy = { 'living' => 2600, 'bedroom' => 2500, 'kitchen' => 2400, 'bathroom' => 2300, 'corridor' => 2300 }[p[:room]]
    checks << Interiors.check('Comfortable height under bulkhead', Interiors.r(band), ">= #{comfy} mm",
                              band >= comfy, 'Typical practice')
    step = field - band
    checks << Interiors.check('Step between band and field (fascia + cove opening)', Interiors.r(step),
                              '150-300 mm', step.between?(150, 300), 'Typical practice')
    {
      inputs: p,
      result: {
        board_mm: board, plenum_field_mm: Interiors.r(plenum_field), plenum_band_mm: Interiors.r(plenum_band),
        min_field_drop_mm: Interiors.r(need_dl + board), max_field_height_mm: Interiors.r(slab - need_dl - board),
        cove: { opening_mm: '100-150', depth_mm: '150-200', lip_mm: '40-60 (hides LED)',
                led_setback_mm: '>= 50 from lip; LED 10-14 W/m, 2700-3000 K', band_width_mm: '400-800' },
        shadow_gap: { width_mm: '10-20', depth_mm: '15-20', profile: 'aluminium shadow-gap trim, painted black/grey' },
        framing: { hangers_mm: '<= 1200 c/c', main_channels_mm: '<= 1200 c/c', furring_mm: '400-500 c/c (12.5 mm board)',
                   board: '12.5 mm standard; moisture-resistant (green) board in kitchens/bathrooms' },
        downlights: 'spacing ~ 1.0-1.5 x mounting height; >= 300-600 mm from walls (typical)'
      },
      checks: checks,
      notes: ['Values are typical practice for metal-framed gypsum ceilings (e.g. Knauf D112 / Gyproc MF-type ' \
              'systems): use the manufacturer\'s span tables for the actual board and loads.',
              'Leave 600x600 access panels under AC units, valves and junction boxes.', Interiors::LOCAL],
      sources: [Interiors::IRC_R305, 'Typical practice (gypsum-board system manufacturers\' installation guides)']
    }
  end
end
