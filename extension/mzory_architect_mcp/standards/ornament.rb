# frozen_string_literal: true

module MzoryArchitect
  # EPS (foam) facade mouldings and ornaments: weight, fixing, coating, fire and how big a detail must be to read
  # from the street. Pure maths; the profile shapes come from OrnamentKit (builders/55_ornaments.rb).
  module OrnamentSpec
    module_function

    COAT_DENSITY = 1700.0 # kg/m3, hardened polymer-cement base coat (estimate 1600-1800)
    ACUITY_MM_PER_M = 0.29 # 1 arcminute
    READ_MM_PER_M = 1.45 # ~5 arcminutes: a step or lobe that reads as form, not texture (rule of thumb)

    SRC_EPS = 'EPS to EN 13163 (e.g. Caparol Capatect PS 032: density <= 25 kg/m3, tensile TR100 = 100 kPa, ' \
              'fire Euroclass E) - https://caparol.de/en/product-range/facade-and-insulation-technology/etics-' \
              'insulating-board/insulating-board-of-polystyrene-hard-foam/capatect-ps-daemmplatte-032-dalmatiner-155156157'
    SRC_ETICS = 'EAD 040083-00-0404 ETICS with renderings; e.g. ETA-07/0280 Fassatherm: alkali-resistant glass-fibre ' \
                'mesh 160 g/m2, base coat 4-5 mm - https://www.fassabortolo.it/documents/10179/489895/DE_ETA+07-0280+' \
                'FASSATHERM+CLASSIC.pdf/67677e54-cbc8-4e83-b4ec-85be2b818193'
    SRC_MOULD = 'Coated EPS mouldings: EPS core + fibreglass mesh + polymer-modified cementitious render (MouldeX) - ' \
                'https://architectureanddesign.com.au/suppliers/prestige-wall-systems/mouldex-lightweight-architectural-mouldings-from-p'
    SRC_FIRE = 'England: Building Regulations 2010 reg. 7(2)/(4) - external walls of relevant buildings (a storey >= 18 m, ' \
               'with dwellings / residential / institutional use) must be A2-s1,d0 or A1 - ' \
               'https://www.legislation.gov.uk/uksi/2010/2214/regulation/7'
  end

  calculator('eps_moulding_check',
             category: 'facade',
             description: 'Engineering check of an EPS (foam) facade moulding or a carved relief before it is ordered: ' \
                          'section area and EPS volume, coated weight per metre (mesh + polymer-cement coat), how to fix ' \
                          'it (adhesive only / + anchors / steel bracket by projection and weight), fire limit on tall ' \
                          'buildings (EPS is Euroclass E), and whether its smallest step reads from the viewing distance.',
             params: {
               profile: { type: :enum, values: %w[crown_cornice step_cornice ogee cyma_reversa cove ovolo torus astragal
                                                  window_architrave flat_frame sill string_course band plinth],
                          default: 'crown_cornice' },
               custom_profile: { type: :array, default: [], desc: '[[u, v], ...] mm overrides profile' },
               scale: { type: :number, default: 1.0, min: 0.2, max: 4 },
               length: { type: :number, default: 10, desc: 'run, m' },
               coat_thickness: { type: :number, default: 4, desc: 'mesh-reinforced base coat + finish, mm' },
               eps_density: { type: :number, default: 20, desc: 'kg/m3' },
               mount_height: { type: :number, default: 6, desc: 'height of the moulding above ground, m' },
               building_height: { type: :number, default: 10, desc: 'top occupied floor / building height, m' },
               viewing_distance: { type: :number, default: 15, desc: 'typical street viewing distance, m' }
             }) do |p|
    k = OrnamentKit
    s = OrnamentSpec
    prof = p[:custom_profile].empty? ? k.profiles[p[:profile]] : p[:custom_profile].map { |a| [Float(a[0]), Float(a[1])] }
    prof = prof.map { |u, v| [u * p[:scale], v * p[:scale]] }
    area = k.area(prof).abs / 1e6 # m2
    per = k.perimeter(prof) / 1000.0
    vs = prof.map(&:last)
    contact = (vs.max - vs.min) / 1000.0 # back face against the wall (approx.)
    exposed = [per - contact, 0].max
    proj = prof.map(&:first).max
    eps_kg = area * p[:eps_density]
    coat_kg = exposed * p[:coat_thickness] / 1000.0 * s::COAT_DENSITY
    kg_m = eps_kg + coat_kg
    steps = prof.each_cons(2).map { |a, b| Geo.dist2(a, b) }.select { |l| l > 10 } # drips / grooves <= 10 mm are functional
    min_step = steps.min || 0
    read = p[:viewing_distance] * s::READ_MM_PER_M
    fixing = if proj <= 150 && kg_m <= 15
               'adhesive (polymer-cement) over the full back + mesh lapped 100 mm onto the wall'
             elsif proj <= 300
               'adhesive + mechanical anchors (screw / hammer-in, through the EPS into the masonry) at <= 600 mm c/c'
             else
               'steel support angle or brackets at <= 600 mm c/c, EPS shaped around them, plus adhesive'
             end
    checks = [
      { rule: 'Base coat thickness with embedded alkali-resistant mesh (>= 3 mm)', value: p[:coat_thickness], limit: 3,
        ok: p[:coat_thickness] >= 3, source: s::SRC_ETICS },
      { rule: 'EPS density for shaped mouldings (>= 15 kg/m3; 20-30 typical)', value: p[:eps_density], limit: 15,
        ok: p[:eps_density] >= 15, source: s::SRC_EPS },
      { rule: 'Combustible EPS on a building >= 18 m (A2-s1,d0 needed: use GRC / stone instead)', value: p[:building_height],
        limit: 18, ok: p[:building_height] < 18, source: s::SRC_FIRE },
      { rule: 'Smallest visible step (> 10 mm) reads at the viewing distance, mm (estimate ~5 arcmin)', value: min_step.round(1),
        limit: read.round(1), ok: min_step >= read, source: 'visual acuity 1 arcmin = 0.29 mm per m; legibility rule of thumb x5' }
    ]
    notes = []
    notes << 'Ground-floor mouldings within 2 m of the ground: use the reinforced (armour) mesh, ~ 335 g/m2, against knocks.' if p[:mount_height] < 2.5
    notes << 'Weathered (sloped) top >= 1:5 and a drip under every projection, or dirt streaks run down the wall.'
    notes << 'Joints of long runs every 1.0-1.2 m (block length), glued and meshed; movement joint at every structural joint.'
    notes << 'Iraqi / Kurdistan Region civil-defence rules govern the fire limit; reg. 7(2) is a reference.'
    {
      inputs: p,
      result: {
        projection_mm: proj.round, section_m2: area.round(5), eps_m3: (area * p[:length]).round(3),
        coated_weight_kg_per_m: kg_m.round(1), total_weight_kg: (kg_m * p[:length]).round,
        coat_area_m2: (exposed * p[:length]).round(2), mesh_m2_with_laps: (exposed * p[:length] * 1.1 + 0.2 * p[:length]).round(2),
        fixing: fixing, smallest_readable_detail_mm: read.round, acuity_limit_mm: (p[:viewing_distance] * s::ACUITY_MM_PER_M).round(1)
      },
      checks: checks, notes: notes, sources: [s::SRC_EPS, s::SRC_ETICS, s::SRC_MOULD, s::SRC_FIRE]
    }
  end
end
