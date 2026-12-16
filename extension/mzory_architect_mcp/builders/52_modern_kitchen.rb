# frozen_string_literal: true

module MzoryArchitect
  module ModernKitchenKit
    module_function

    def box(ents, x, y, z, w, d, h, mat, name)
      return nil unless w > 0.5 && d > 0.5 && h > 0.5

      Geo.part(ents, x, y, z, w, d, h, material: mat, name: name)
    end
  end

  builder('floating_shelves',
          category: 'kitchen',
          description: 'Floating wall shelves with hidden brackets - the open shelving of modern kitchens, TV walls and ' \
                       'bathrooms - thick solid-looking boards with an optional warm LED line under each shelf. ' \
                       'origin = wall face at floor level, left end; the room is on the -Y side.',
          params: {
            origin: { type: :point, default: [0, 0, 0] },
            rotation: { type: :number, default: 0 },
            length: { type: :number, default: 1200, min: 200 },
            count: { type: :integer, default: 2, min: 1, max: 8 },
            first_height: { type: :number, default: 1450, min: 300, desc: 'top of the lowest shelf above the floor, mm' },
            spacing: { type: :number, default: 380, min: 150, desc: 'shelf to shelf, mm' },
            thickness: { type: :number, default: 40, min: 18 },
            depth: { type: :number, default: 260, min: 120 },
            material: { type: :string, default: 'oak' },
            led: { type: :boolean, default: true },
            name: { type: :string, default: 'Floating shelves' }
          }) do |p, ctx|
    t = p[:thickness]
    d = p[:depth]
    g = Geo.group(ctx.entities, name: format('%s %dx%d x%d', p[:name], p[:length].round, d.round, p[:count]), tag: :kitchen) do |e|
      p[:count].times do |i|
        top = p[:first_height] + i * p[:spacing]
        ModernKitchenKit.box(e, 0, -d, top - t, p[:length], d, t, p[:material], "Shelf #{i + 1}")
        if p[:led]
          ModernKitchenKit.box(e, 20, -d + 40, top - t - 3, p[:length] - 40, 12, 3, 'light_warm_glow', "LED under shelf #{i + 1}")
        end
      end
    end
    Geo.place(g, p[:origin], p[:rotation])
    load = (p[:length] / 1000.0 * 25).round
    ctx.note(format('%d shelves %dx%dx%d mm, tops at %s mm. Hidden steel brackets every 400-600 mm into solid wall ' \
                    '(about %d kg per shelf for crockery).', p[:count], p[:length].round, d.round, t.round,
                    (0...p[:count]).map { |i| (p[:first_height] + i * p[:spacing]).round }.join(', '), load))
    ctx.warn('Thin shelves (< 30 mm) over 900 mm long sag under plates: use 40 mm or add a bracket.') if t < 30 && p[:length] > 900
    ctx.track(g)
  end

  builder('ceiling_hood',
          category: 'kitchen',
          description: 'Extractor over an island hob without a chimney: a flush ceiling unit set into the gypsum ceiling, ' \
                       'a slim box hood hung on rods, or a pendant-style hood; with the 400-650 mm clearance band ' \
                       'checked against the hob. origin = centre of the hob on the worktop.',
          params: {
            origin: { type: :point, default: [0, 0, 900], desc: 'hob centre at worktop level, mm' },
            rotation: { type: :number, default: 0 },
            style: { type: :enum, values: %w[flush box pendant], default: 'box' },
            width: { type: :number, default: 900, min: 500 },
            depth: { type: :number, default: 500, min: 300 },
            ceiling_height: { type: :number, default: 2800, min: 2200, desc: 'finished ceiling above the floor, mm' },
            worktop_height: { type: :number, default: 900, min: 700 },
            height_above_hob: { type: :number, default: 650, min: 400, desc: 'box / pendant only' },
            cooktop_type: { type: :enum, values: %w[gas induction], default: 'induction' },
            finish: { type: :string, default: 'steel_black' }
          }) do |p, ctx|
    w = p[:width]
    d = p[:depth]
    ch = p[:ceiling_height] - p[:worktop_height] # ceiling above the origin
    k = ModernKitchenKit
    above = p[:style] == 'flush' ? ch : p[:height_above_hob]
    g = Geo.group(ctx.entities, name: format('Island hood %s %dx%d', p[:style], w.round, d.round), tag: :kitchen) do |e|
      case p[:style]
      when 'flush'
        k.box(e, -w / 2.0, -d / 2.0, ch - 40, w, d, 40, p[:finish], 'Ceiling extractor body')
        k.box(e, -w / 2.0 + 30, -d / 2.0 + 30, ch - 41, w - 60, d - 60, 1, 'aluminium_silver', 'Grease filter')
      else
        hh = p[:style] == 'pendant' ? 120 : 300
        k.box(e, -w / 2.0, -d / 2.0, above, w, d, hh, p[:finish], 'Hood body')
        k.box(e, -w / 2.0 + 40, -d / 2.0 + 40, above - 1, w - 80, d - 80, 1, 'aluminium_silver', 'Grease filter')
        k.box(e, -w / 2.0 + 60, -d / 2.0 + 40, above - 3, w - 120, 20, 2, 'light_warm_glow', 'Hob light')
        [[-w / 2.0 + 60, 0], [w / 2.0 - 60, 0]].each_with_index do |(x, y), i|
          k.box(e, x - 6, y - 6, above + hh, 12, 12, ch - above - hh, 'stainless', "Suspension rod #{i + 1}")
        end
      end
    end
    Geo.place(g, p[:origin], p[:rotation])
    min_gap = p[:cooktop_type] == 'gas' ? 650 : 550
    ctx.note(format('Island hood %s %dx%d, %d mm above the hob. Extract at least 30 l/s (108 m3/h) from the hood ' \
                    '(Approved Document F); island hoods need more (typical practice: 600 m3/h or more, with make-up air).', p[:style], w.round,
                    d.round, above.round))
    if p[:style] != 'flush' && above < min_gap
      ctx.warn("Only #{above.round} mm above a #{p[:cooktop_type]} hob: makers ask for about #{min_gap} mm or more.")
    end
    ctx.warn('A flush ceiling extractor over a gas hob captures poorly: prefer a box hood or a downdraft.') if p[:style] == 'flush' && p[:cooktop_type] == 'gas'
    ctx.track(g)
  end
end
