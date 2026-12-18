---
name: plugin-nature-copy-arrange
description: Copying along curves, arrays, scattering, terrain, trees and ready shapes with the installed extensions - CopyAlongCurve, CLF Component Stringer, Components Onto Faces, s4u-Components, JHS random and grid tools, Mirror, Place Shapes, JWMShapes, Dynamic Components, 3DArcStudio trees, Sandbox, Eneroth terrain, Slicer5 - with what runs from code and code recipes for the menu-only ones. Use for rows of columns or lights, pebbles, planting, contour terrain and sliced models.
---
# Copy, arrange, nature (النسخ والتوزيع والطبيعة)

> بالعربية: توزيع عنصر على مسار أو شبكة، وتبعثر عشوائي، وأشجار وتضاريس، وتقطيع مجسّم إلى شرائح.

## How to run
`plugin_commands {"plugin": "jhs"}` lists the commands, `plugin_run` starts one; the rules are in the skill `sketchup-plugins`.
If the extension is missing on this computer, say so and use the built-in alternative named below. Never work around a licence.

## Distribution without the mouse
| Wanted | Way |
|---|---|
| grid of a component | `Comps to Grid Array [SD Mitch]` (asks for inputs) |
| along a curve | `Copy Comps Path [SD Mitch]` (asks for inputs), or the code below |
| random turn / size | `Random Rotate`, `Random Scale`, `Random Scale & Rotate` (JHS) on selected components |
| drop objects on a surface | `Drop at Intersection [R Wilson]` |
| a component on every face | CLF Components Onto Faces (menu) |

Copy along a curve with `run_ruby` (turned to follow it):
```json
{"tool": "run_ruby", "code": "d=model.find_entity_by_persistent_id(1234).definition; q=(0..20).map{|i| a=i*Math::PI/20; [4000*Math.cos(a),4000*Math.sin(a)]}; q.each_cons(2){|a,b| r=Math.atan2(b[1]-a[1],b[0]-a[0]); ents.add_instance(d, Geom::Transformation.new(pt(a[0],a[1],0))*Geom::Transformation.rotation(ORIGIN,Z_AXIS,r))}; q.size"}
```

## s4u-Components
Lines, faces, points and groups to components. It asked for an e-mail and an authorisation code when tested: the user activates it.

| How it behaved when tested | Commands |
|---|---|
| Asks for inputs (answer with `inputs`) | `Groups to Components`; `FaceCurver to Components-Interact`; `Faces to Components-Uniform`; `Faces to Components-Arrange`; `Faces to Components`; `Faces to Components-Interact`; `Lines to Components-Arrange`; `Lines to Components`; `Draw Lines to Components`; `Points to Components`; `Replace Components`; `Objects to Components` |

## Mirror (TIG)

| How it behaved when tested | Commands |
|---|---|
| Starts a tool (try `values` + `finish`; tools that need points: `leave_tool: true`) | `Mirror Selection` |

## Place Shapes Toolbar
Primitives placed by a click. From code: `generic_box`, `rounded_box`, `classical_column` or `run_ruby`.

| How it behaved when tested | Commands |
|---|---|
| Asks for inputs (answer with `inputs`) | `Set shape base unit` |
| No visible effect in the test (toggle, view option, or needs another selection) | `Sphere`; `Hexagon`; `Roof`; `Box`; `Pyramid`; `Wedge`; `Geodesic sphere`; `Icosahedron`; `Torus`; `Vault`; `Dome`; `Cone`; `Cylinder`; `Geodesic dome` |

JWMShapes Tool (Draw menu) makes parametric shapes whose sizes can be edited later.

## Dynamic Components
Options are kept in the attribute dictionary `dynamic_attributes`; change them in "Component Options".

| How it behaved when tested | Commands |
|---|---|
| Starts a tool (try `values` + `finish`; tools that need points: `leave_tool: true`) | `Interact` |
| Opens its own window (`allow_window: true`, the user continues there) | `Generate Report...`; `Component Options`; `Component Attributes` |

## Trees and grass: 3DArcStudio 3D Tree Maker
Not registered when tested; new trees need the user's activation. Built-in: `tree`, `shrub`, `hedge`, `planter`, `lawn`; indoors `lifelike_furniture` type `plant`.

| How it behaved when tested | Commands |
|---|---|
| Starts a tool (try `values` + `finish`; tools that need points: `leave_tool: true`) | `New Tree...` |
| Opens its own window (`allow_window: true`, the user continues there) | `Make Grass...` |
| No visible effect in the test (toggle, view option, or needs another selection) | `Redraw`; `Proxies` |

## Terrain
- Sandbox "From Contours", "Drape", "Stamp", "Smoove" are in SketchUp's Draw / Tools menus; only this toolbar command was reachable from code:

| How it behaved when tested | Commands |
|---|---|
| Starts a tool (try `values` + `finish`; tools that need points: `leave_tool: true`) | `Flip Edge` |

- Eneroth Fractal Terrain Eroder (menu) roughens selected faces: one or two passes, faces multiply quickly.

## Slicer5 and SplitTools (TIG)
Select exactly one solid group, then the command asks for the cutting values: sheets for CNC or cardboard models.

| How it behaved when tested | Commands |
|---|---|
| Wanted another selection in the test and said so in `messages` | `Slicer5 Exporter`; `Slicer5 Audit`; `Slicer5 Slotter`; `Slicer5` |

| How it behaved when tested | Commands |
|---|---|
| Wanted another selection in the test and said so in `messages` | `SplitSausage` |

## Common mistakes
- Copying groups instead of components: the file grows with every copy.
- Random scale above 15 % looks wrong on furniture; use it on stones and plants.
