---
name: plugin-select-clean-organise
description: Selecting, cleaning, repairing and organising SketchUp models with the installed extensions - Selection Toys, Edge Tools², SuSolid (close holes, reversed faces), s4u Make Face / Explode / Material / Delete Overlap / Scale, CleanUp³, Weld, Eneroth tools, SB tools, Angular Dimension, Material Browser - which commands run from code on given ids and a safe order for cleaning. Use for messy imports, open solids, stray edges, wrong face sides, duplicates.
---
# Select, clean, organise (التحديد والتنظيف والتنظيم)

> بالعربية: تنظيف النماذج المستوردة: إغلاق الثقوب، قلب الوجوه، حذف المكرر، لحام الخطوط، وتحديد عناصر بعينها.

## How to run
`plugin_commands {"plugin": "selection toys"}` lists the commands, `plugin_run` starts one; the rules are in the skill `sketchup-plugins`.
If the extension is missing on this computer, say so and use the built-in alternative named below. Never work around a licence.

## Safe order for a messy import
1. `save_model` under a new name first.
2. `Delete Overlap` (s4u) on the selected objects, then `Close All Edge Gaps` (Edge Tools², asks for a tolerance; start with 1 mm).
3. `Make Face` (s4u) on open contours.
4. Solids: select the groups, `Close Holes`, `Flip Reversed`, `Intersection Check` (SuSolid).
5. `Simplify Curves` (Edge Tools²) for DWG splines with hundreds of segments.
6. `performance_audit` and `groups_to_components` (built in) for repeated pieces. Purging is for the user to decide.

## Selection Toys
Works on the current selection: give `ids`, or `open` a group.

| How it behaved when tested | Commands |
|---|---|
| Runs at once on the selection | `Convert into Components` |
| Starts a tool (try `values` + `finish`; tools that need points: `leave_tool: true`) | `Connected Faces by Angle`; `Select Edge Loops` |
| Opens its own window (`allow_window: true`, the user continues there) | `UI Settings` |
| No visible effect in the test (toggle, view option, or needs another selection) | `Selection Border`; `Border Edges`; `Smooth Edges`; `Soft Edges`; `Hidden`; `Back Default Material`; `Front Default Material`; `Radial Dimensions`; `Linear Dimensions`; `3D Polylines`; `n-Gons`; `Polygons`; `Circles`; `Arcs`; `Curves`; `Section Planes`; `Images`; `Text`; `Guide Points`; `Guides`; `Components`; `Groups`; `Faces`; `Edges`; `Active with Selected Materials`; `All on Selected Layers`; `Active on Selected Layers`; `Connected By Layer`; `Connected By Back Material`; `Connected By Material`; `Faces by Area`; `Opposite Faces`; `Coplanar Faces`; `Parallel Faces`; `Same Direction Faces`; `Perpendicular Faces`; `Connected Faces by Area`; `Connected Same Direction Faces`; `Connected Coplanar Faces`; `Connected Parallel Faces`; `Connected Perpendicular Faces`; `Quad-face Loops`; `Select All from same Layer`; `Select Active from same Layer`; `Select All`; `Select Active` |

## Edge Tools²

| How it behaved when tested | Commands |
|---|---|
| Runs at once on the selection | `Co-linear to Green (Y) Axis`; `Co-linear to Red (X) Axis`; `Co-linear from start to end`; `Erase Stray Curves` |
| Asks for inputs (answer with `inputs`) | `Simplify Curves`; `Close All Edge Gaps` |
| Starts a tool (try `values` + `finish`; tools that need points: `leave_tool: true`) | `Find Edge Gaps`; `Divide Face` |
| No visible effect in the test (toggle, view option, or needs another selection) | `Co-linear to Blue (Z) Axis` |

## SuSolid

| How it behaved when tested | Commands |
|---|---|
| Runs at once on the selection | `Delete Singles` |
| Starts a tool (try `values` + `finish`; tools that need points: `leave_tool: true`) | `analyse` |
| Wanted another selection in the test and said so in `messages` | `Libra`; `Assign Weight`; `Divide`; `Group Ungruped`; `Flip Reversed`; `Assign Material`; `Intersection Check`; `Repair Distorted`; `Close Holes`; `Delete Inside`; `Delete Coplanar` |

## s4u tools

**Make Face**

| How it behaved when tested | Commands |
|---|---|
| Runs at once on the selection | `Make Face` |

**Explode**

| How it behaved when tested | Commands |
|---|---|
| Runs at once on the selection | `Explode Group,Component,Image or Curves` |
| Wanted another selection in the test and said so in `messages` | `Explode IN Group,Component` |

**Material (front/back, reverse to the view)**

| How it behaved when tested | Commands |
|---|---|
| No visible effect in the test (toggle, view option, or needs another selection) | `Reverse front face to view and Back to Front`; `Reverse front face to view`; `Exchange material and reverse`; `Exchange front,back material`; `Back to front and reverse`; `Back to front` |

**Delete Overlap**

| How it behaved when tested | Commands |
|---|---|
| Wanted another selection in the test and said so in `messages` | `Delete Overlap` |

**Attach To Face**

| How it behaved when tested | Commands |
|---|---|
| Wanted another selection in the test and said so in `messages` | `Attach Selected Components to Face` |

**Scale Definitions**

| How it behaved when tested | Commands |
|---|---|
| Wanted another selection in the test and said so in `messages` | `Scale Definitions` |

**Scale Tools**

| How it behaved when tested | Commands |
|---|---|
| Asks for inputs (answer with `inputs`) | `Scale fixed length`; `Scale ratio`; `Scale distance` |
| Wanted another selection in the test and said so in `messages` | `Reset scale` |

## Weld, SB tools, dimensions

**Weld**

| How it behaved when tested | Commands |
|---|---|
| Asks for inputs (answer with `inputs`) | `Weld Settings` |
| No visible effect in the test (toggle, view option, or needs another selection) | `Weld` |

**SB to Layer0**

| How it behaved when tested | Commands |
|---|---|
| Runs at once on the selection | `Explode to Layer0` |
| No visible effect in the test (toggle, view option, or needs another selection) | `Primitives to Layer0` |

**SB dimension utilities**

| How it behaved when tested | Commands |
|---|---|
| Asks for inputs (answer with `inputs`) | `Move Dimensions to Layer` |
| No visible effect in the test (toggle, view option, or needs another selection) | `Select All Dimensions` |

**SB Statistics Probe**

| How it behaved when tested | Commands |
|---|---|
| Starts a tool (try `values` + `finish`; tools that need points: `leave_tool: true`) | `Statistics Probe` |

**Angular Dimension 2**

| How it behaved when tested | Commands |
|---|---|
| Starts a tool (try `values` + `finish`; tools that need points: `leave_tool: true`) | `Draw` |
| Opens its own window (`allow_window: true`, the user continues there) | `Settings` |

## Menu only (the user starts them)
| Extension | For |
|---|---|
| CleanUp³ | merge coplanar faces, erase stray edges, fix tags; read its options before pressing Clean |
| Eneroth Face Creator | every face the selected edges allow |
| Eneroth Random Selection | pick a random share, e.g. 30 % of the bricks, to vary the colour |
| Clf Loose to Groups | one group per loose island |
| Selection Memory | step back to earlier selections |
| Material Browser | search materials by name |
| ToolbarEditor | own toolbars |
| TT_Lib² | library needed by ThomThom's tools; keep it |

SB Circle Intersect does not load: `SB_intersect_circles.rb` is missing; suggest reinstalling it.

## Common mistakes
- Exploding everything before cleaning: geometry sticks together and tags are lost.
- `Close Holes` on a deliberately open shell (a vase) makes a lid.
