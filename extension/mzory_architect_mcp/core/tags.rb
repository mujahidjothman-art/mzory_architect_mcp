# frozen_string_literal: true

module MzoryArchitect
  # Standard tag (layer) names. Every builder puts its output on one of these so
  # the model can be shown/hidden by trade, like a real drawing set.
  module Tags
    STANDARD = {
      site:        'A01-Site',
      foundation:  'S01-Foundations',
      structure:   'S02-Columns-Beams-Slabs',
      walls:       'A02-Walls',
      openings:    'A03-Doors-Windows',
      stairs:      'A04-Stairs',
      roof:        'A05-Roof',
      facade:      'A06-Facade-Decor',
      floors:      'A07-Floor-Finishes',
      ceilings:    'A08-Ceilings',
      kitchen:     'I01-Kitchen',
      bathroom:    'I02-Bathroom',
      furniture:   'I03-Furniture',
      decor:       'I04-Interior-Decor',
      lighting:    'E01-Lighting',
      electrical:  'E02-Power-Points',
      plumbing:    'P01-Plumbing',
      landscape:   'L01-Landscape',
      annotation:  'Z01-Annotation',
      reference:   'Z02-Reference'
    }.freeze

    module_function

    def name_for(key)
      return nil if key.nil?

      STANDARD[key.to_sym] || key.to_s
    end

    # Returns the Sketchup::Layer, creating it if needed.
    def ensure(model, key)
      n = name_for(key)
      return nil if n.nil? || n.empty?

      model.layers[n] || model.layers.add(n)
    end
  end
end
