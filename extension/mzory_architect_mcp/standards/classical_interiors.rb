# frozen_string_literal: true

module MzoryArchitect
  # Palladio's room proportions (Four Books, Book I, ch. 21 and 23): the seven
  # preferred plan shapes and the ceiling height of a room from its length and
  # width by the arithmetic, geometric and harmonic means. Pure maths.
  module Palladio
    module_function

    SHAPES = [['square', 1.0], ['square + diagonal (1 : 1.414)', Math.sqrt(2)], ['1 : 1 1/3', 4.0 / 3],
              ['1 : 1 1/2', 1.5], ['1 : 1 2/3', 5.0 / 3], ['1 : 2 (double square)', 2.0]].freeze

    SRC = 'Andrea Palladio, The Four Books of Architecture (1570), Book I, ch. 21 (shapes of rooms) and ch. 23 ' \
          '(heights of rooms) – Isaac Ware transl. 1738, Dover reprint'
  end

  calculator('palladian_room',
             category: 'classical',
             description: 'Palladian proportions for a principal room (salon, majlis, dining, hall): how close the plan ' \
                          'is to one of Palladio\'s seven shapes, the length that would make it exact, and the ceiling ' \
                          'height from the arithmetic, geometric and harmonic means of length and width (vaulted or ' \
                          'coved ceilings) or equal to the width (flat ceilings).',
             params: {
               length: { type: :number, default: 7200, min: 1000, desc: 'longer side, mm' },
               width: { type: :number, default: 4800, min: 1000, desc: 'shorter side, mm' },
               available_height: { type: :number, default: 0, min: 0, desc: 'floor-to-slab you have, mm (0 = no check)' }
             }) do |p|
    l, w = [p[:length], p[:width]].max, [p[:length], p[:width]].min
    ratio = l / w
    name, r = Palladio::SHAPES.min_by { |_, v| (v - ratio).abs }
    arith = (l + w) / 2.0
    geo = Math.sqrt(l * w)
    harm = 2 * l * w / (l + w)
    avail = p[:available_height]
    fits = avail.positive? ? { arithmetic: arith <= avail, geometric: geo <= avail, harmonic: harm <= avail, flat: w <= avail } : nil
    {
      inputs: p,
      result: { ratio: ratio.round(3), nearest_shape: name, exact_length_for_shape: (w * r).round,
                deviation_pct: ((ratio / r - 1) * 100).round(1),
                height_flat_ceiling: w.round, height_arithmetic: arith.round, height_geometric: geo.round,
                height_harmonic: harm.round, fits_available_height: fits },
      checks: [{ rule: 'Plan close to a Palladian shape', value: "#{((ratio / r - 1) * 100).round(1)} %",
                 limit: 'within +/- 5 %', ok: (ratio / r - 1).abs <= 0.05, source: Palladio::SRC }],
      notes: ['Heights by the means apply to vaulted/coved ceilings; Palladio gives flat-ceilinged rooms a height ' \
              'equal to their width. The harmonic mean is the lowest of the three.',
              'In a villa these heights suit the principal rooms only (double-height salon, majlis, entrance hall); ' \
              'bedrooms keep normal heights. A coffered or tray ceiling can make up part of the difference.',
              'Then size the cornice, dado and skirting from the chosen height with interior_trim_proportions.'],
      sources: [Palladio::SRC]
    }
  end
end
