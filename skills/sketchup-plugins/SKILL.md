---
name: sketchup-plugins
description: Uses the OTHER extensions installed in the user's SketchUp to build things - an index of every installed extension with what it is for, whether it runs from code and its licence state, and a decision table "which one for which shape" (tubes, lofted vases, thick shells, bent screens, gypsum ceilings). Read it before plugin_run or plugin_build, when the user names a plugin, or when a shape has no builder.
---
# The user's SketchUp extensions (إضافات سكتش أب المثبتة)

> بالعربية: هذه المهارة فهرس كل إضافة مثبتة عند المستخدم: ماذا تفعل، وهل تعمل من الكود، وحالة ترخيصها، وأي إضافة تناسب أي شكل. بها يبني Claude بإضافات المستخدم نفسه.

Tested on the user's SketchUp 2022 on 2026-12-18: 71 extensions; 553 commands were started one by one on small test shapes.

## Which one for which shape
| Wanted | Use | Built-in alternative |
|---|---|---|
| chandelier arm, rail, branch, metal frame | `plugin_build` tube | `sweep_moulding` |
| vase, lamp body, shell, column with changing section | `plugin_build` loft (+ `thickness`) | vases in the decor of `lifelike_furniture` |
| horn, tap, curved arm | `plugin_build` loft_path | - |
| canopy, seat shell, drape between 3-4 curves | `plugin_build` skin (+ `thickness`) | - |
| thickness on any curved surface | `plugin_build` thicken | - |
| curved screen, counter, bench from a straight one | `plugin_build` bend | `lifelike_furniture` with `shape: round` for sofas |
| pebble, sculpture from a rough block | `plugin_build` smooth | `rounded_box` |
| suspended ceiling with coves and spots | `plugin_build` gypsum_ceiling | `gypsum_ceiling` builder |
| spiral, spring, rope | `plugin_run` "Helix along curve" | - |
| louvres, grilles, roof battens with the user at the mouse | 1001bit pro | `facade_fins`, `pitched_roof`, `staircase` |

## The four tools
1. `list_plugins` - what is installed, loaded, and which recipes are ready here.
2. `plugin_commands {"plugin": "jhs"}` - command names to pass on.
3. `plugin_build {"recipe": ..., "params": {...}}` - finished pieces in millimetres (verified recipes). Prefer these.
4. `plugin_run` - any other command: choose `ids`, or `open` a group and `take` faces/edges; answer its box with `inputs`; type into its tool with `values`; `finish: true` presses Enter.

## Procedure
1. Look in the table above. If a recipe fits, use `plugin_build`.
2. Otherwise read the family skill in the last column of the index, then `plugin_run` with `ask: true` to see the input fields and defaults without running anything.
3. Run it on a fresh group or a copy. The reply says what changed (`changed`, `new`), what the command asked (`inputs`), said (`messages`) and how many undo steps it made (`undo_steps`).
4. `capture_view` and look. If nothing changed, read `messages`; usually another selection is wanted.
5. Wrong result: `undo` with that number of steps.

## Rules
- Lengths in `inputs` are millimetres when the field's default is shown with "mm"; other numbers are passed as they are. Old plugins keep lengths as plain inches: a default of 3.94 without "mm" means 100 mm, so pass millimetres divided by 25.4.
- `error` in the reply together with new geometry = the plugin stopped half-way: undo.
- Licences: an unlicensed command does nothing or asks for a code. Tell the user; never type codes, never look for a way round. Licence, update, uninstall, purge and web commands are refused by the tool.
- A window that the plugin wants to open is held back and listed in `blocked`. Call again with `allow_window: true` only when the user is at the computer.
- Do not try an unknown command first on the user's real model; use a small test group.
- Three extensions did not load because one of their files is missing (see the index): suggest reinstalling them.

## Index of every extension
| Extension | For | State when tested | Skill |
|---|---|---|---|
| 1001bit pro | stairs, roofs, louvres, grilles, openings, arrays, fillets | works; most commands open their own window | `plugin-1001bit-and-building` |
| 3DArcStudio 3D Tree Maker | parametric 3D trees and grass | not registered in the test; the user activates it | `plugin-nature-copy-arrange` |
| 3skeng Engineering 2021 | mechanical / steel engineering tools | no command reachable from code; use its own menu | `plugin-present-and-exchange` |
| Advanced Camera Tools | film cameras, aspect masks, camera scenes | works by hand; not started from here | `plugin-present-and-exchange` |
| Angular Dimension 2 | angle dimension with arc and text | tool: the user clicks | `plugin-select-clean-organise` |
| Arcs Circles | arcs, circles, ellipse by tangents, points, radius | tools: the user clicks | `plugin-tubes-curves` |
| Artisan | organic modelling: subdivide, smooth, sculpt, crease, reduce | licence valid in the test; runs from code | `plugin-soft-shapes` |
| Bezier Surface | editable Bezier patches | tool: the user clicks | `plugin-tubes-curves` |
| BezierSpline | Bezier, Catmull, B-spline curves; convert polylines | conversions ask for inputs; drawing needs clicks | `plugin-tubes-curves` |
| CleanUp³ | merge faces, erase strays, purge, fix tags | menu only; its purge is for the user to confirm | `plugin-select-clean-organise` |
| CLF Component Stringer | strings a component along lines | menu only | `plugin-nature-copy-arrange` |
| CLF Components Onto Faces | puts a component on every selected face | menu only | `plugin-nature-copy-arrange` |
| Clf Loose to Groups | groups each loose island of geometry | menu only | `plugin-select-clean-organise` |
| CLF Perpendicular Face Tools | faces square to the end of a line (for Follow Me) | tools: the user clicks | `plugin-tubes-curves` |
| CLF Shape Bender | bends a group along any curve | starts; the curve is picked by hand | `plugin-bending` |
| ClothWorks | cloth simulation | not licensed in the test | `plugin-soft-shapes` |
| CopyAlongCurve | copies along a curve | menu only; code recipe in the skill | `plugin-nature-copy-arrange` |
| DPLineStyler | styled lines (hidden, centre, pipes) | works; its styles are stored for all models | `plugin-tubes-curves` |
| Dynamic Components | components with options and formulas | attributes can be read; editing in its window | `plugin-nature-copy-arrange` |
| Edge Tools² | divide faces, close gaps, simplify curves | runs from code | `plugin-select-clean-organise` |
| Eneroth Face Creator | all possible faces from selected edges | menu only; `Make Face` (s4u) does it from code | `plugin-select-clean-organise` |
| Eneroth Fractal Terrain Eroder | roughens terrain | menu only | `plugin-nature-copy-arrange` |
| Eneroth Random Selection | random part of a selection | menu only | `plugin-select-clean-organise` |
| Fredo6 Curviloft | surfaces from contours, along paths, from boundary curves | runs from code (recipes loft, loft_path, skin) | `plugin-fredo6` |
| Fredo6 Curvizard | weld, smooth, simplify, convert curves | tool + Enter | `plugin-fredo6` |
| Fredo6 Fredo Corner | rounds and bevels edges in 3D | started nothing in the test; it has a licence of its own | `plugin-fredo6` |
| Fredo6 FredoScale | box scaling, tapering, twisting, bending | tools: handles are dragged by hand | `plugin-fredo6` |
| Fredo6 FredoSketch | move, rotate, copy with options | version 1.2a has expired: the user updates it | `plugin-fredo6` |
| Fredo6 FredoSpline | spline curves and poly-corners | tools; drawing needs clicks | `plugin-fredo6` |
| Fredo6 JointPushPull | thickness for curved surfaces, round push-pull | thickening runs from code (recipe thicken) | `plugin-fredo6` |
| Fredo6 JointPushPullClassic | older version with a code interface | used by the recipe thicken | `plugin-fredo6` |
| Fredo6 LibFredo6 | shared library of the Fredo6 tools | nothing to run | `plugin-fredo6` |
| Fredo6 MoveAlignMe | move and align in three clicks | tool: the user clicks | `plugin-fredo6` |
| Gypsum Ceiling System | complete gypsum ceilings from 45 templates (the user's own extension) | runs from code (recipe gypsum_ceiling) | `plugin-gypsum-ceiling-system` |
| Helix along curve 0.9 | spiral around any curve, also as a tube | runs from code with inputs | `plugin-tubes-curves` |
| JHS Powerbar | pipes, tubes, extrusions, FFD, random, arrays, centring | runs from code (recipe tube) | `plugin-tubes-curves` |
| JWMShapes Tool | parametric shapes with editable sizes | menu only | `plugin-nature-copy-arrange` |
| Lumion Plugins for SketchUp | LiveSync and export to Lumion | started by the user | `plugin-present-and-exchange` |
| Material Browser | search for materials | opens its own window | `plugin-select-clean-organise` |
| Medeek Foundation | engineered footings and slabs (US timber practice) | tools and forms: the user draws | `plugin-1001bit-and-building` |
| Medeek Wall | framed walls with studs, openings, beams (US practice) | tools and forms: the user draws | `plugin-1001bit-and-building` |
| Mirror (TIG) | mirror at a point, line or plane | tool: the user clicks | `plugin-nature-copy-arrange` |
| Place Shapes Toolbar | box, cone, dome, torus, vault ... | placed by a click | `plugin-nature-copy-arrange` |
| Projection extension | project lines, guides, push faces along normals | partly from code | `plugin-tubes-curves` |
| s4u-Attach To Face | glues components to a face | needs components selected | `plugin-select-clean-organise` |
| s4u-Components | turns faces, lines, points, groups into components | asked for an e-mail and code in the test: not activated | `plugin-nature-copy-arrange` |
| s4u-Delete Overlap | deletes duplicates lying on each other | wants overlapping objects selected | `plugin-select-clean-organise` |
| s4u-Explode | explodes groups, components, curves | runs from code | `plugin-select-clean-organise` |
| s4u-Make Face | faces from selected edges | runs from code | `plugin-select-clean-organise` |
| s4u-Material | front/back material tools, reverse faces to the view | starts from code; result not verified | `plugin-select-clean-organise` |
| s4u-Scale Definitions | resets the scale of component definitions | wants scaled components selected | `plugin-select-clean-organise` |
| s4u-Scale Tools | scale to a fixed length, by ratio, by distance | asks for inputs | `plugin-select-clean-organise` |
| s4u-Stair | stair and slope from faces | asked for an e-mail and code in the test: not activated | `plugin-1001bit-and-building` |
| Sandbox Tools | terrain from contours, drape, smoove | SketchUp's own; used from its menus | `plugin-nature-copy-arrange` |
| SB Circle Intersect | exact circle intersections | does not load: its file SB_intersect_circles.rb is missing | `plugin-select-clean-organise` |
| SB Statistics Probe | statistics of an object | tool: the user clicks | `plugin-select-clean-organise` |
| SB dimension utilities, SB to Layer0 | select/move dimensions; clean tags of raw geometry | runs from code | `plugin-select-clean-organise` |
| FloorGenerator (SDM) | tiles and boards on faces | tool with its own window | `plugin-1001bit-and-building` |
| Selection Memory | steps through earlier selections | toolbar, by hand | `plugin-select-clean-organise` |
| Selection Toys | filters what is selected | runs from code | `plugin-select-clean-organise` |
| SketchUcation | extension store and manager | never started from here | `plugin-present-and-exchange` |
| SLB_JWM Slope Markers | slope annotations | does not load: slope_marker_tool.rb is missing | `plugin-1001bit-and-building` |
| SLB_JWM Wood Framing | wood framing | does not load: draw_framing_tool.rb is missing | `plugin-1001bit-and-building` |
| Slicer5, SplitTools (TIG) | slices a volume into sheets; splits | needs one group selected, then inputs | `plugin-nature-copy-arrange` |
| SUbD | OpenSubdiv subdivision with creases | toggles did nothing in the test: check its licence | `plugin-soft-shapes` |
| SuSolid | checks and repairs solids | wants groups selected | `plugin-select-clean-organise` |
| ToolbarEditor | custom toolbars | settings tool, by hand | `plugin-select-clean-organise` |
| Trimble Connect | cloud models and references | needs the user's own sign-in | `plugin-present-and-exchange` |
| True Bend | bends a group to an exact angle, length kept | runs from code (recipe bend) | `plugin-bending` |
| TT_Lib² | shared library of ThomThom's tools | nothing to run | `plugin-select-clean-organise` |
| Vertex Tools² | edit vertices with soft selection | not licensed in the test | `plugin-soft-shapes` |
| Voronoi + Conic | Voronoi cells, conic curves, triangulation | needs construction points in a face | `plugin-tubes-curves` |
| Weld | joins edges into one curve | no change in the test; SketchUp 2022 has its own Weld Edges | `plugin-select-clean-organise` |
| Windows Builder (D. Bur) | windows and doors of any shape in walls | opens its own window | `plugin-1001bit-and-building` |
| WireTool | hanging cables (catenary) | tool: the user clicks | `plugin-tubes-curves` |

## Examples
```json
{"tool": "plugin_build", "recipe": "tube", "params": {"points": [[0,0,0],[150,0,180],[420,0,200]], "diameter": 14, "material": "brass_brushed", "name": "Lamp arm"}}
{"tool": "plugin_build", "recipe": "loft", "params": {"sections": [{"center":[0,0,0],"radius":110},{"center":[0,0,220],"radius":190},{"center":[0,0,600],"radius":90},{"center":[0,0,760],"radius":78}], "thickness": -6, "material": "#B9A48C", "name": "Floor vase"}}
{"tool": "plugin_run", "command": "Helix along curve", "ids": [1234], "ask": true}
```

## Common mistakes
- Positive `thickness` grows outward, negative inward (keeps the outside size).
- Curviloft wants sections as clean closed curves; a section that crosses itself gives nothing.
- Expecting drawing tools (arcs, FredoScale handles, Medeek walls) to finish without the mouse. Use `leave_tool: true` and let the user click, or use a builder.
