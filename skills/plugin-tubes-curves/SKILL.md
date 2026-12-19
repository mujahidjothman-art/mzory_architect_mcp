---
name: plugin-tubes-curves
description: Tubes, pipes, spirals, cables, curves and line work with the installed extensions - JHS Powerbar (lines to tube, pipe along path, extrude along path), Helix along curve, WireTool, BezierSpline, Bezier Surface, Arcs Circles, Projection, CLF Perpendicular Faces, Voronoi + Conic, DPLineStyler - with the input fields to answer from code. Use for lamp arms, handrails, springs, ropes, branches, metal frames, cables and styled lines.
---
# Tubes, curves and lines (الأنابيب والمنحنيات)

> بالعربية: أنابيب على أي مسار (ذراع ثريا، درابزين، إطار معدني، أغصان)، ولولب ونوابض، وأسلاك متدلية، ومنحنيات.

## How to run
`plugin_commands {"plugin": "jhs"}` lists the commands, `plugin_run` starts one; the rules are in the skill `sketchup-plugins`.
If the extension is missing on this computer, say so and use the built-in alternative named below. Never work around a licence.

## JHS Powerbar
**Verified:** the recipe `tube` uses "Lines to Tube [D. Bur]".
- `points` as many as needed (12-20 for a smooth arc), `diameter`, `precision` 6 for branches, 12 for rails, 24 for close-ups.
- From an existing curve: `id` of a group that holds only the curve.

```json
{"tool": "plugin_build", "recipe": "tube", "params": {"points": [[0,0,0],[0,0,400],[60,0,520],[180,0,560]], "diameter": 16, "precision": 14, "material": "steel_black"}}
```

Input fields seen when asked (any part of the label is enough):
| Command | Fields |
|---|---|
| Lines to Tube [D. Bur] | Follow me on curves, Create group, Each tube is a group, Material, Diameter, Precision |
| Pipe Along Path [TIG] | Outside Diameter, Inside Diameter, Segments, C-points, C-line, Move path (hollow pipes) |
| Extrude Along Path [R Wilson] | Alignment, Width, Height |
| Split Up [TIG] | Divisions |

| How it behaved when tested | Commands |
|---|---|
| Runs at once on the selection | `C-Points at Vertex [TIG]`; `SketchyFFD (Classic) Input Box [www.mindsightstudios.com]`; `SketchyFFD (Classic) 3x3x3 [www.mindsightstudios.com]`; `Proxify Components (Toggle) [SD Mitch - CadFather]`; `Random Scale & Rotate [TBD - CadFather]`; `Random Rotate [TBD - CadFather]`; `Random Scale [TBD - CadFather]`; `Explode All Curves [CadFather]`; `Drop at Intersection [R Wilson]`; `Center on Blue [Pixero - CadFather]`; `Center on Green [Pixero - CadFather]`; `Center on Red [Pixero - CadFather]`; `Face Finder [Ithil]` |
| Asks for inputs (answer with `inputs`) | `Split Up [TIG]`; `SubDivide Face [SD Mitch]`; `Select Face - Subdivide by Cell Size`; `Equalise Curve Segments [SD Mitch - CadFather]`; `Drop at Level... [R Wilson]`; `Comps to Grid Array [SD Mitch]`; `Copy Comps Path [SD Mitch]`; `Lines to Tube [D. Bur]`; `Pipe Along Path [TIG]`; `Extrude Along Path [R Wilson]`; `Upright Extruder Input [Julia Christine Eneroth]` |
| Starts a tool (try `values` + `finish`; tools that need points: `leave_tool: true`) | `Composwapper [Rick Wilson - CadFather]`; `Rotix [TBD - CadFather]`; `3D Rotate [Julia Christine Eneroth]`; `Align Tool [D. Bur]`; `JS Mover [Pixero]`; `Mirror [TIG - CadFather]`; `Copy Along Path [R Wilson]`; `Extrude Lines [D. Bur]`; `Offset Edge [SD Mitch]` |
| Opens its own window (`allow_window: true`, the user continues there) | `AMS Smooth Dialog [A. Synytsia]` |
| Wanted another selection in the test and said so in `messages` | `Select C-Points and 1 Component to place`; `Connect Cpoints with Line [SD Mitch]`; `Upright Extruder Edge [Julia Christine Eneroth]`; `Upright Extruder [Julia Christine Eneroth]` |
| No visible effect in the test (toggle, view option, or needs another selection) | `SketchyFFD (Classic) Unlock Edges [www.mindsightstudios.com]`; `SketchyFFD (Classic) Lock Edges [www.mindsightstudios.com]`; `SuperWeld [TIG - CadFather]`; `AMS Smooth to Quadrants [A. Synytsia]`; `UnSmooze [M. Noblet - CadFather]`; `Smooze Hard [M. Noblet - CadFather]`; `Smooze Lite [M. Noblet - CadFather]`; `AMS Smooth Run [A. Synytsia]` |

## Helix along curve (verified)
Spiral round a selected curve. Fields: Radius 1, Radius 2, Laps, Sections per lap, Phase, Noise, Adherence, Calculation mode, Direction, Create tube, tube radius and sides. More than 20 laps with a tube means thousands of faces.

```json
{"tool": "plugin_run", "command": "Helix along curve", "ids": [11,12,13], "inputs": {"Radius 1": 60, "Radius 2": 20, "Laps": 10, "Create tube": true, "Tube Rad": 8}}
```

## WireTool
Hanging cables between two clicks. From code: compute a parabola (sag 3-8 % of the span) and use the recipe `tube`.

| How it behaved when tested | Commands |
|---|---|
| Starts a tool (try `values` + `finish`; tools that need points: `leave_tool: true`) | `Draw Wires (Catenary)` |

## BezierSpline
Drawing needs clicks; the conversions ask for inputs (offset, number of segments) and work on a selected curve.

| How it behaved when tested | Commands |
|---|---|
| Asks for inputs (answer with `inputs`) | `Polyline T-Bone Corners`; `Polyline Chamfer`; `Uniform B-Spline`; `Polyline Arc Corners`; `Polyline Divider for Animation`; `Polyline Dog-Bone Corners`; `Polyline Divider`; `Polyline Segmentor` |
| Starts a tool (try `values` + `finish`; tools that need points: `leave_tool: true`) | `F-Spline`; `Catmull Spline`; `Classic Bezier curve`; `Polyline`; `Cubic Bezier curve`; `Courbette` |
| No visible effect in the test (toggle, view option, or needs another selection) | `Extra Parameters (TAB)`; `Vertex marks (toggle F5)`; `Edit`; `Close loop with line (Toggle F8)`; `Close loop nicely (Toggle F9)` |

## Bezier Surface

| How it behaved when tested | Commands |
|---|---|
| Starts a tool (try `values` + `finish`; tools that need points: `leave_tool: true`) | `Create Quadpatch` |
| Opens its own window (`allow_window: true`, the user continues there) | `Entity Properties` |

## Arcs Circles (D. Bur)

| How it behaved when tested | Commands |
|---|---|
| Asks for inputs (answer with `inputs`) | `Settings` |
| Starts a tool (try `values` + `finish`; tools that need points: `leave_tool: true`) | `Arc: Center, 1 Point, Length`; `Arc: Center, 2 Points`; `Arc: 3 Points`; `Ellipse`; `Ngon: 2 Points`; `Circle: 3 Tangents`; `Circle: 2 Tangents, Radius`; `Circle: 3 Points`; `Circle: Diameter`; `Arc: 2 Points, Tangent`; `Arc: 2 Points, Radius`; `Arc: 2 Points, Angle` |

## CLF Perpendicular Face Tools
A circle, square or own profile square to the end of a line, ready for Follow Me.

| How it behaved when tested | Commands |
|---|---|
| Starts a tool (try `values` + `finish`; tools that need points: `leave_tool: true`) | `Perpendicular Custom Face`; `Perpendicular Circle`; `Perpendicular Square` |

## Projection extension

| How it behaved when tested | Commands |
|---|---|
| Runs at once on the selection | `Project  lines/guides as guide points on face(s)`; `Guide through intersections of faces`; `Guide through line` |
| Asks for inputs (answer with `inputs`) | `Erase guides` |
| Starts a tool (try `values` + `finish`; tools that need points: `leave_tool: true`) | `Extrude lines`; `Push-Pull faces along their normals`; `Push-Pull faces along vector`; `Faces to plane along vector`; `Faces perpendicular to face`; `Lines perpendicular to faces`; `Point perpendicular to line/face`; `Rectangle Guides`; `Radial Guides`; `Guides at divisions`; `Guides at measured intervals`; `Guide normal through face`; `Insert construction point` |

## Voronoi + Conic
Put construction points inside a face, select all, then run. Good for perforated screens; check that the smallest cell can be made.

| How it behaved when tested | Commands |
|---|---|
| Asks for inputs (answer with `inputs`) | `Triangulate Points` |
| Starts a tool (try `values` + `finish`; tools that need points: `leave_tool: true`) | `Conic Curve In Face` |
| Wanted another selection in the test and said so in `messages` | `Voronoi XY` |

## DPLineStyler
Hidden, centre, pipe and electrical line styles on selected edges. Its style list belongs to the program, not to the model: do not create, duplicate or delete styles unless the user asks.

| How it behaved when tested | Commands |
|---|---|
| Runs at once on the selection | `Style Lines` |
| Asks for inputs (answer with `inputs`) | `Delete`; `Make`; `Create`; `Duplicate`; `Edit`; `Style Settings` |

## Common mistakes
- Tube diameter larger than twice the tightest bend radius: the tube folds.
- Separate edges instead of one path: gaps at the corners. Give all points in one `points` list.
