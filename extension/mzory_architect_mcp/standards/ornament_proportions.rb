# frozen_string_literal: true

module MzoryArchitect
  # Parametric measurement system for ornament: every size is derived from a host dimension (the order's module M,
  # the opening, the frieze, the viewing distance) instead of being typed in by eye. Order values come from
  # Classical::ORDERS (Vignola); the rest are labelled rules of thumb or estimates.
  module OrnamentProportions
    module_function

    SRC_PRACTICE = 'Rule of thumb from classical practice (R. Chitham, The Classical Orders of Architecture, 2nd ed. ' \
                   '2005; Ware, The American Vignola) - verify against the precedent you follow'
    SRC_ACUITY = 'Visual acuity 1 arcminute = 0.29 mm per metre of distance; ~5 arcminutes (1.45 mm/m) for detail ' \
                 'to read as form - legibility estimate'

    def relief_depth(width, distance_m, exterior)
      d = width / (exterior ? 8.0 : 12.0)
      floor = distance_m.to_f * 1.45 * 1.5
      [[d, floor].max, width / 4.0].min
    end
  end

  calculator('ornament_proportions',
             category: 'classical',
             description: 'Parametric sizes for a whole ornament scheme from the host: order module M (Vignola, from the ' \
                          'column diameter or height) -> entablature, dentils, egg-and-dart, bead-and-reel, modillion / ' \
                          'console spacing, frieze relief, soffit rosettes; opening -> architrave width, keystone, sill, ' \
                          'festoon, crest; viewing distance -> minimum readable detail and relief depth. Feed the results ' \
                          'to ornament_generate / ornament_profile / sweep_moulding.',
             params: {
               order: { type: :enum, values: Classical::ORDERS.keys, default: 'ionic' },
               lower_diameter: { type: :number, default: 0, desc: 'mm (or give column_height)' },
               column_height: { type: :number, default: 0, desc: 'mm' },
               opening: { type: :array, default: [1200, 2200], desc: '[width, height] of the typical window / door, mm' },
               arch_span: { type: :number, default: 0, desc: 'mm, 0 = opening width' },
               viewing_distance: { type: :number, default: 12, desc: 'm, typical distance of the viewer' },
               exterior: { type: :boolean, default: true }
             }) do |p|
    o = Classical.order(p[:order])
    m = Classical.module_from(o, column_height: p[:column_height], lower_diameter: p[:lower_diameter])
    d = Classical.dims(p[:order], m)
    r = ->(v) { v.round(0) }
    ow, oh = p[:opening].map(&:to_f)
    span = p[:arch_span].to_f.positive? ? p[:arch_span].to_f : ow
    dist = p[:viewing_distance].to_f
    read_mm = dist * 1.45
    ent = d[:entablature]
    frieze_h = ent[:frieze]
    ovolo_h = ent[:cornice] * 0.11
    richer = %w[ionic corinthian composite].include?(p[:order])
    arch_w = ow / 6.0
    sizes = {
      module_mm: d[:module_mm], lower_diameter: d[:lower_diameter],
      entablature: ent,
      dentils: richer ? d[:dentils] : 'not used in the Tuscan / Doric order (Doric: mutules and guttae)',
      egg_and_dart: { band_height: r.call(ovolo_h), pitch: r.call(ovolo_h * 0.95), host: 'cornice ovolo (and capital echinus)' },
      bead_and_reel: { diameter: r.call([ovolo_h * 0.35, 12].max), host: 'astragal under the egg-and-dart / at the column neck' },
      modillions_or_consoles: if %w[corinthian composite].include?(p[:order])
                                { spacing_axis: r.call(2.0 * m), width: r.call(m * 2 / 3.0), height: r.call(ent[:cornice] * 0.22),
                                  rule: 'one on every column axis, spacing about 2 M (adjust to land on axes)' }
                              else
                                'Corinthian / Composite only (Ionic: dentils)'
                              end,
      soffit_rosette_diameter: %w[corinthian composite].include?(p[:order]) ? r.call(m * 2 / 3.0) : nil,
      frieze_relief: { band_height: r.call(frieze_h * 0.8), relief_depth: r.call(OrnamentProportions.relief_depth(frieze_h * 0.8, dist, p[:exterior])),
                       motifs: richer ? 'rinceau, anthemion, festoons with paterae' : 'triglyphs and metopes (Doric) or plain (Tuscan)' },
      window_architrave: { width: r.call(arch_w), projection: r.call(arch_w * 0.4), rule: 'width = opening / 6 (Vignola door / window)' },
      sill: { projection: r.call([arch_w * 0.5, 60].max), height: r.call([arch_w * 0.45, 50].max) },
      keystone: { top_width: r.call(span / 8.0), height: r.call(span / 8.0 * 1.5), rule: 'top width about 1/8 of the arch span' },
      festoon_over_opening: { width: r.call(ow + 2 * arch_w), drop: r.call((ow + 2 * arch_w) * 0.3) },
      crest_or_cartouche: { width: r.call(ow * 0.7), height: r.call(ow * 0.85) },
      rosette_in_corner_block: r.call(arch_w * 0.72),
      min_readable_detail_mm: r.call(read_mm),
      acuity_limit_mm: (dist * 0.29).round(1),
      relief_depth_for_width: { '300' => r.call(OrnamentProportions.relief_depth(300, dist, p[:exterior])),
                                '600' => r.call(OrnamentProportions.relief_depth(600, dist, p[:exterior])),
                                '1200' => r.call(OrnamentProportions.relief_depth(1200, dist, p[:exterior])) }
    }
    checks = [
      { rule: 'Smallest dentil / egg dimension reads at the viewing distance', value: r.call([ovolo_h, richer ? d[:dentils][:width] : ovolo_h].min),
        limit: r.call(read_mm), ok: [ovolo_h, richer ? d[:dentils][:width] : ovolo_h].min >= read_mm, source: OrnamentProportions::SRC_ACUITY },
      { rule: 'Architrave of the opening at least the readable detail x 4', value: r.call(arch_w), limit: r.call(read_mm * 4),
        ok: arch_w >= read_mm * 4, source: OrnamentProportions::SRC_ACUITY }
    ]
    {
      inputs: p, result: sizes, checks: checks,
      notes: ['Primary ornament (entrance crest, main cornice) at full depth; secondary (window heads) ~2/3; tertiary ' \
              '(rosettes, beads) ~1/3 - hierarchy, not equal emphasis.',
              'Values are nominal design sizes; fabrication tolerances and site measures are separate.'],
      sources: [Classical::SRC_VIGNOLA, Classical::SRC_WARE, Classical::SRC_VITRUVIUS_35, OrnamentProportions::SRC_PRACTICE,
                OrnamentProportions::SRC_ACUITY]
    }
  end
end
