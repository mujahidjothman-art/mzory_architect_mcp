---
name: architect-workflow
description: The master workflow of an expert architect working in SketchUp 2022 through this MCP - how to take a brief (villa, house, flat, interior or facade) from requirements to a realistic, code-checked 3D model, in the right order (project setup, plan and grid, foundations, structure, walls and openings, stairs, roof, facade, interiors, ceilings, lighting, MEP points, site, scenes, quantities), which skill and builder to use at each stage, and how to check each stage. Load it FIRST for any design or modelling request, and whenever the user asks for something no other skill covers. Triggers - design a villa, design a house, build the model, full project, architect, workflow, where to start, صمم فيلا، صمم بيت، مشروع كامل، ابدأ المشروع، اعمل كمهندس معماري، نموذج كامل، تصميم معماري، مراحل التصميم.
---
# Architect workflow (سير عمل المهندس المعماري الخبير)

> بالعربية: هذه هي المهارة الرئيسية. تنظّم العمل كما يعمل مهندس معماري خبير: فهم المتطلبات، ثم المخطط
> والشبكة، ثم الأساسات والهيكل، ثم الجدران والفتحات والدرج والسقف والواجهة، ثم الداخل والإنارة والتمديدات،
> ثم الموقع والمشاهد والكميات، مع التحقق بعد كل مرحلة، وتختار المهارة المناسبة لكل خطوة.

## When to use
- Any request to design or model a building, a floor, a room, a facade or a garden.
- Any request that spans several skills ("make me a classical villa with a pool").
- A request no other skill covers: reason like an architect, use `generic_box` / `extrude_polygon` /
  `run_ruby` for the geometry, and say which standard or rule of thumb you applied.

## How an expert works (principles)
1. **Brief before geometry.** Know the plot, the storeys, the rooms and their sizes, the style
   (classical / modern / Kurdish-Mediterranean), and the budget level. Ask only what changes the design;
   assume the rest and state the assumption.
2. **Calculate, then draw.** Every element has a calculator (sizes, spacing, counts, checks). Run it,
   read its `checks`, then build with the numbers it gives. Never size structure, stairs, lights or
   parking by eye.
3. **Order of construction = order of modelling.** Lower elements set the dimensions of upper ones.
4. **Look after every stage.** `capture_view` from the angle that shows the stage; fix before moving on.
5. **Real materials and real details** (reveals, sills, drips, copings, skirting, shadow gaps) – this is
   what makes a model look real, not polygon count.
6. **Codes**: the skills cite IRC/IBC, ADA, ACI 318, EN, Neufert and classical canon as references.
   **Iraqi and Kurdistan Region codes, the Duhok municipality and the structural engineer govern.**
   Say so whenever a number is safety-critical.

## The stages and which skill to load

| # | Stage | Skill | Key calls |
|---|---|---|---|
| 0 | Session, units, tags, materials | `sketchup-mcp-basics` | `sketchup_status`, `setup_project` |
| 1 | Brief, area programme, room sizes | `space-planning`, `accessibility` | `space_program`, `room_check`, `program_blocks` |
| 2 | Plot, setbacks, grid, levels, sun | `space-planning`, `scenes-and-presentation` | `plot_boundary`, `grid_lines`, `storey_height`, `sun_position` |
| 3 | Foundations | `foundations` | `footing_size`, `foundation_grid`, `ground_floor_slab` |
| 4 | Columns, beams, slabs | `structural-frame` | `column_size`, `beam_depth`, `slab_thickness`, `column`, `beam`, `slab` |
| 5 | External and internal walls | `walls` | `wall_run`, `room_walls`, `partition`, `wall_u_value` |
| 6 | Doors and windows | `doors-windows` | `daylight_ventilation_check`, `window`, `door` |
| 7 | Stairs | `stairs` | `stair_design`, `staircase` |
| 8 | Roof, parapets | `roofs` | `roof_falls`, `flat_roof`, `pitched_roof`, `parapet_wall` |
| 8a | Roof services: water tanks, solar PV, solar water heater | `roof-services-solar-water` | `water_tank_size`, `solar_pv_size`, `pv_row_spacing`, `water_tank`, `solar_panel_array`, `solar_water_heater` |
| 9 | Facade and exterior details | `facades-exterior`, `classical-architecture` | `stone_cladding`, `window_surround`, `cornice_band`, `colonnade`, `balcony` |
| 10 | Kitchen | `kitchen-design` | `kitchen_work_triangle`, `kitchen_layout` |
| 11 | Bathrooms | `bathroom-design` | `bathroom_clearance_check`, `bathroom_room` |
| 12 | Floors and wall finishes | `floors-and-finishes` | `tile_quantities`, `floor_finish`, `skirting` |
| 12a | Air conditioning (split units, before ceilings and curtains) | `hvac-air-conditioning` | `ac_cooling_load`, `ac_room`, `split_ac_indoor`, `ac_outdoor_unit` |
| 13 | Gypsum ceilings | `gypsum-ceilings` | `ceiling_drop_guide`, `gypsum_ceiling`, `coffered_ceiling` |
| 14 | Mouldings and classical interior trim | `mouldings-and-trim` | `interior_trim_proportions`, `crown_moulding`, `door_casing` |
| 15 | Furniture and decoration | `interior-design` | `furniture_clearances`, `sofa`, `bed`, `curtains`, `rug` |
| 16 | Lighting by room size | `lighting-design` | `lighting_lumen_method`, `lighting_layout`, `chandelier` |
| 17 | Electrical and plumbing points | `electrical-plumbing-points` | `electrical_points_room`, `plumbing_point` |
| 18 | Site, garden, pool, parking | `site-and-landscape` | `boundary_wall`, `gate`, `swimming_pool`, `tree` |
| 19 | Materials and realism pass | `materials-and-realism` | `list_materials`, `set_material`, `define_material` |
| 20 | Scenes, shadows, images | `scenes-and-presentation` | `presentation_scenes`, `set_shadows`, `capture_view` |
| 21 | Quantities and BOQ | `quantity-takeoff` | `quantities`, `qto_*`, `boq_rates` |

Cross-cutting skills: `architectural-styles` (choose at stage 1, apply at 9, 14, 15), `modern-villa` and `classical-villa` (complete villas in each style, exterior and interior, stages 2-20), `project-phasing`
(stages and deliverables), `thermal-energy-design` and `acoustic-design` (with 5–6 and 8),
`waterproofing-and-drainage` (with 8, 11, 18), `basement-and-retaining-walls` (sloping plots, with 3),
`mep-coordination` (after 12a and 17), `fire-safety-and-egress` and `commercial-and-office-design`
(non-residential and multi-family), `furniture-joinery` (with 15), `modern-kitchen` and `interior-color-design` (with 14-15), `photoreal-modeling` (every visible object, before any render), `bedroom-design` (bedrooms), `facade-ornaments-and-sweeps` (cornices, frames, carved ornament, EPS), `architectural-ornamentation` (professional ornament engine + fabrication files), `finish-schedule-tags` (tag finishes as a schedule after 12-15), `architectural-photography` (camera shots of any room or facade, with 20), `construction-documentation` (after 21),
`fast-modeling-workflow` once per computer and per file (GPU setting, clean imports, origin), `model-performance` before furniture and before every render of a big model (`work_mode work` while modelling, `work_mode present` before images; not needed for Blender), `sketchup-to-blender` for the final renders, and
`model-quality-control` at the end of **every** stage.

Classical villas use `classical-villa` with `classical-style-identities` (choose French / Italian / Royal /
Modern Neoclassical, or a ruled Hybrid, before stage 2), `classical-floors-and-inlays`,
`classical-furniture-and-fabrics`, `classical-accessories-styling` and `classical-landscape-and-lighting`.

**Realism rule:** never rely on the render to hide modelling errors. Columns, capitals, cornices, furniture,
doors and hardware are modelled as real shapes at real sizes, nothing clashes with walls or floors, door swings
and passages are clear, and `model-quality-control` passes before any render or export.

Interior-only jobs start at stage 5 (or 10) with the room's existing walls; facade-only jobs at stage 9.
Skip stages the user does not need, but never skip the calculators of the stages you do.

## Starting from an AutoCAD plan (DWG / DXF)
1. Save the DWG as DXF (AutoCAD SAVEAS, or the AutoCAD MCP `drawing_export_dxf`).
2. `import_dxf_plan` with the wall / door / window / text layer names and, when both floors are in one
   drawing, a `floors` window + offset per floor. Check the summary (walls, openings, door swings, room
   names) against the drawing before building; then run it again with `build: true`, `origin`, `levels`
   and `heights`. Opening heights and sills are assumptions (plans have none): say so to the user.
3. Keep the plan JSON it writes: `qc_check` uses its door arcs for exact swing checks.
4. Furnish room by room from the room names it read, then `qc_check` with `plan_json`.

## Designing in the style of a reference ("design a 5 x 6 m living room in the style of X")
1. `list_styles`, then `get_style_dna` (the style, the project, or one image). Tell the user which image you follow.
2. Ask only for what changes the design: the room size, the door and window positions, the ceiling height.
3. Plan on paper first: list the furniture (sizes from the DNA, scaled to the room), then `check_layout` with the
   doors, windows and focal point. Move pieces until it reports no error; keep the list, its coordinates are the ones
   `place_furniture` uses.
4. `calculate_lighting`, first for the target, then with the `scheme` you will really build (slots + cove).
5. `apply_palette` from the same image and note the material names it returns.
6. Build: floor, walls with openings, ceiling, `create_molding` (`from_image` for the ceiling or cornice section),
   lights at the calculated positions, the feature wall (`ornament_generate`, `wall_panelling`), then
   `place_furniture` for every item (realistic by default; skill `lifelike-furniture`). Ceiling before lamps:
   lamps reach up to it, curtains go back to the wall, the rest stands on the floor by itself.
7. `check_layout` with `from_model: true` and `qc_check` (also lists pieces that touch nothing), then
   `build display_mode {"mode": "interior"}` and `capture_view`: look at the images and fix what looks wrong.
   The user's own extensions can build parts of it: skill `sketchup-plugins`.
8. Report every value with its reason and its tag [visible] / [inferred] / [assumed].

## Procedure (a full villa)
1. `sketchup_status` → `setup_project` (units mm, standard tags, site location Duhok unless told).
2. Brief: confirm storeys, bedrooms, majlis/reception, kitchen type, style, plot size. `space_program`
   → gross area and footprint; tell the user the totals and any FAR/coverage problem.
3. `plot_boundary` with setbacks → buildable area; `program_blocks` massing; `capture_view` top.
   Agree the layout before detailed modelling.
4. `grid_lines` on the column grid; `storey_height` → levels; `level_marker`.
5. Foundations → frame → `ground_floor_slab` → upper slabs (one storey at a time, bottom up).
6. Walls with openings (`wall_run` for the envelope, `partition` inside) → windows and doors checked for
   daylight and egress → stairs (headroom note gives the slab opening) → roof and parapet.
7. Facade layer: cladding, surrounds, cornices, classical elements, balconies, canopy.
8. Interiors room by room: floor finish, ceiling, trim, kitchen/bath, furniture, lighting, points.
9. Site: wall, gate, paving, parking, lawn, trees, pool, pergola, garden lights.
10. Materials pass; `presentation_scenes`; shadows on (summer afternoon for drama, winter noon to show
    sun access); `capture_view` the hero shots; `save_model`.
11. `quantities` + `qto_*`; prices only with rates the user gives (`boq_rates`).

## Verify (after every stage)
- `capture_view` with `view_preset` iso / front / top; compare with the user's intent.
- Read each calculator's `checks`: any `ok: false` is reported to the user with the fix, not hidden.
- `list_entities` on the stage's tag: nothing floating, nothing duplicated, all on the right tag.
- Units sanity: a door ~900 × 2100, a storey ~3200–3600 floor-to-floor, a stair riser ~170.

## Common mistakes
- Modelling furniture before walls are final; drawing upper floors before the slab exists.
- Raw boxes for everything (use the builders – they carry the details and the standards).
- Ignoring calculator warnings, or not telling the user which values are code vs rule of thumb.
- One huge undo-less `run_ruby` – prefer builders (one undo step each) and small scripts.
- Forgetting shadows and site context in the final images.

## Sources
- The cited standards live in each stage skill (IRC/IBC 2021, ADA 2010, ACI 318-19, EN 12464-1,
  NKBA, Neufert, Vitruvius/Vignola), each with links.
- SketchUp Ruby API – https://ruby.sketchup.com/
- Model Context Protocol – https://modelcontextprotocol.io/
