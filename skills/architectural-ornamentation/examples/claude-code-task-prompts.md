# Example Task Prompts

## A. Create a façade cornice
Inspect the current SketchUp model and identify the main façade roof datum. Propose a neoclassical cornice with a dimensioned section. Do not model until you list measured dimensions, assumptions, and missing information. Build one prototype component, validate its sweep and corner returns, then request approval before arraying it around the façade.

## B. Create a floral relief
Create a symmetrical acanthus-and-rosette relief for the entrance panel. Ask for the panel dimensions if they are not available. Provide front elevation, side section, relief depth, minimum feature review, and a fabrication method. Keep the relief and backing panel as separate components.

## C. Create a fluted column
Inspect the host column dimensions. Model base, shaft, capital, and flutes as separate components. State whether the column is decorative or structural. If structural, do not modify its load-bearing geometry; request engineer-approved dimensions for any attachment or cladding.

## D. Create EPS window surrounds
Read the opening dimensions from the model. Design side jambs, head, sill, and drip detail as separate parts. Produce a section through the full wall build-up and list manufacturer-dependent attachment and coating details as pending until confirmed.

## E. Create a balcony balustrade
Model the visual concept only after the run length and level difference are known. Establish a safety envelope and mark guard height, opening limits, loading, and anchorage as code/engineer verification items. Never label it compliant without verification.

## F. Whole classical facade from one module (this repository)
Run `templates/classical-villa-facade.recipe.json`: proportions first, then one prototype of each element, stop at
every `approval_gate`, then repeat and run the fabrication pass with `detail: "high"`.

## G. Eagle crest for an entrance
`ornament_proportions` with the door → crest width; `ornament_generate` `eagle_wings` (centre wreath) on the wall at
the crest height; read the preview; set `fabrication.material` to `grc`, `max_piece` to the mould size; deliver
STL + DXF + manifest.

## H. Ceiling rose aligned to the chandelier
Ask for the chandelier position, then `ornament_generate` `rosette` with `placement.surface: "ceiling"` at that
point, `fabrication.material: "gypsum"`, and check the weight before choosing fixings.

## I. Modern fluted entrance wall
`ornament_generate` `flutes` with the flute count = panel width / module; joints on grooves; GRC or MDF.
