# frozen_string_literal: true

module MzoryArchitect
  module ClassicalInteriorKit
    module_function

    def box(ents, x, y, z, w, d, h, mat, name)
      return nil unless w > 0.5 && d > 0.5 && h > 0.5

      Geo.part(ents, x, y, z, w, d, h, material: mat, name: name)
    end
  end

  builder('fireplace_mantel',
          category: 'classical',
          description: 'Classical fireplace surround - the focal point of a salon or majlis: marble legs (plain, ' \
                       'pilasters with capitals, or corbels under the shelf), frieze, moulded mantel shelf, firebox ' \
                       'opening, hearth in front and an optional gilded overmantel mirror. origin = wall face at ' \
                       'floor level, centre of the fireplace; the room is on the -Y side.',
          params: {
            origin: { type: :point, default: [0, 0, 0], desc: 'wall face at floor level, fireplace centre, mm' },
            rotation: { type: :number, default: 0, desc: 'deg; 0 = faces -Y' },
            opening_width: { type: :number, default: 900, min: 400 },
            opening_height: { type: :number, default: 750, min: 400 },
            leg_width: { type: :number, default: 250, min: 100 },
            mantel_height: { type: :number, default: 1250, min: 900, desc: 'top of the shelf above the floor, mm' },
            depth: { type: :number, default: 200, min: 80, desc: 'projection of the surround from the wall, mm' },
            style: { type: :enum, values: %w[plain pilaster corbel], default: 'pilaster' },
            firebox: { type: :enum, values: %w[decorative electric gas wood], default: 'electric' },
            material: { type: :string, default: 'marble_carrara' },
            hearth_material: { type: :string, default: 'marble_nero' },
            overmantel_mirror: { type: :boolean, default: true },
            mirror_frame: { type: :string, default: 'gold_leaf' }
          }) do |p, ctx|
    ow = p[:opening_width]
    oh = p[:opening_height]
    lw = p[:leg_width]
    dp = p[:depth]
    mh = p[:mantel_height]
    m = p[:material]
    hz = 40 # hearth thickness
    shelf_t = 60
    total = ow + 2 * lw
    frieze_z = hz + oh
    frieze_h = mh - shelf_t - frieze_z
    raise ArgumentError, 'mantel_height too low for this opening (needs a frieze >= 80 mm)' if frieze_h < 80

    front = [406, dp + 150].max # hearth extension in front of the opening (IRC R1001.10: 16 in)
    g = Geo.group(ctx.entities, name: format('Fireplace %s %dx%d', p[:style], total.round, mh.round), tag: :decor) do |e|
      k = ClassicalInteriorKit
      k.box(e, -(total / 2.0 + 203), -front, 0, total + 406, front, hz, p[:hearth_material], 'Hearth')
      k.box(e, -ow / 2.0, -6, hz, ow, 6, oh, 'steel_black', "Firebox (#{p[:firebox]})")
      k.box(e, -ow / 2.0 - 60, -12, hz, 60, 12, oh, p[:hearth_material], 'Slip L')
      k.box(e, ow / 2.0, -12, hz, 60, 12, oh, p[:hearth_material], 'Slip R')
      k.box(e, -ow / 2.0 - 60, -12, hz + oh - 60, ow + 120, 12, 60, p[:hearth_material], 'Slip head')
      [-1, 1].each do |sd|
        x = sd.negative? ? -total / 2.0 : ow / 2.0
        k.box(e, x, -dp, hz, lw, dp, oh, m, sd.negative? ? 'Leg L' : 'Leg R')
        case p[:style]
        when 'pilaster'
          k.box(e, x - 15, -dp - 15, hz, lw + 30, dp + 15, 120, m, 'Plinth block')
          k.box(e, x - 15, -dp - 15, frieze_z - 90, lw + 30, dp + 15, 90, m, 'Capital block')
          k.box(e, x + 40, -dp - 8, hz + 160, lw - 80, 8, oh - 290, m, 'Pilaster panel')
        when 'corbel'
          3.times do |i|
            k.box(e, x + 30 + i * 15, -dp - 20 - i * 25, mh - shelf_t - 120 + i * 40, lw - 60 - i * 30, 20 + i * 25, 40, m,
                  "Corbel step #{i + 1}")
          end
        end
      end
      k.box(e, -total / 2.0, -(dp - 20), frieze_z, total, dp - 20, frieze_h, m, 'Frieze')
      k.box(e, -total / 2.0 - 60, -(dp + 60), mh - shelf_t, total + 120, dp + 60, shelf_t, m, 'Mantel shelf')
      k.box(e, -total / 2.0 - 30, -(dp + 30), mh - shelf_t - 30, total + 60, dp + 30, 30, m, 'Shelf bed moulding')
      if p[:overmantel_mirror]
        mw = total - 100
        mz = mh + 150
        mhh = [mw * 1.2, 1300].min
        k.box(e, -mw / 2.0, -40, mz, mw, 40, mhh, p[:mirror_frame], 'Mirror frame')
        k.box(e, -mw / 2.0 + 70, -45, mz + 70, mw - 140, 5, mhh - 140, 'mirror', 'Mirror glass')
      end
    end
    Geo.place(g, p[:origin], p[:rotation])
    ctx.note(format('Fireplace %d mm wide, shelf at %d mm, opening %dx%d, hearth %d mm deep in front (%s).', total.round,
                    mh.round, ow.round, oh.round, front.round, p[:firebox]))
    if p[:firebox] == 'wood'
      ctx.warn('Wood-burning: hearth >= 406 mm in front and 203 mm each side, no combustible trim within 152 mm of the ' \
               'opening, a flue and a chimney (IRC R1001). A gas or electric insert avoids the chimney.')
    end
    ctx.track(g)
  end
end
