---
name: plugin-fredo6
description: Fredo6 extensions in SketchUp - Curviloft (surfaces from contours, along a path, from boundary curves), JointPushPull (thickness on curved faces), Curvizard (weld, smooth, simplify curves), FredoScale (taper, twist, stretch, bend with a box), FredoSpline, MoveAlignMe, FredoCorner (rounding) and FredoSketch - what each does, what runs from code, and the settings. Use for lofted vases, shells, canopies, organic forms or thick curved walls.
---
# Fredo6 extensions (إضافات فريدو)

> بالعربية: أدوات فريدو للأسطح المنحنية: Curviloft يصنع سطحاً بين مقاطع، وJointPushPull يعطي السطح المنحني سماكة، وCurvizard ينظّف المنحنيات.

## When to use
- "Vase", "curved shell", "canopy", "free-form surface", "give it thickness"; «سطح منحني»، «مزهرية»، «مظلة»، «سماكة لسطح».

## How to run
`plugin_commands {"plugin": "Curviloft"}` lists the commands, `plugin_run` starts one; the rules are in the skill `sketchup-plugins`.
If the extension is missing on this computer, say so and use the built-in alternative named below. Never work around a licence.

## Curviloft (runs from code)
- `loft`: 2 or more sections. The same number of sides in every circle gives the cleanest mesh (24-36). Sections may differ in size, height and position; keep them in order.
- `loft_path`: two sections and a path that starts in the first and ends in the last.
- `skin`: 3 or 4 curves whose ends touch exactly. Same number of points on opposite curves.
- The first launch after SketchUp starts may do nothing; the recipe repeats it by itself.

```json
{"tool": "plugin_build", "recipe": "loft_path", "params": {"sections": [{"center":[0,0,0],"radius":60},{"center":[300,0,300],"radius":20,"normal":[1,0,0]}], "path": [[0,0,0],[15,0,93],[57,0,176],[124,0,243],[207,0,285],[300,0,300]]}}
{"tool": "plugin_build", "recipe": "skin", "params": {"curves": [[[0,0,0],[350,0,150],[700,0,0]],[[700,0,0],[700,300,-60],[700,600,0]],[[700,600,0],[350,600,150],[0,600,0]],[[0,600,0],[0,300,-60],[0,0,0]]], "thickness": 12, "material": "walnut"}}
```

| How it behaved when tested | Commands |
|---|---|
| Starts a tool (try `values` + `finish`; tools that need points: `leave_tool: true`) | `Skin Contours`; `Loft along path`; `Loft by Spline` |

## JointPushPull (thickening runs from code)
- `plugin_build thicken {id, thickness}` on a group whose faces all look the same way. Reverse wrong faces first, or parts go the other way.
- Thickness must be smaller than the smallest inside radius, otherwise the shell folds into itself.
- Flat faces need no extension: `extrude_polygon`.

| How it behaved when tested | Commands |
|---|---|
| Starts a tool (try `values` + `finish`; tools that need points: `leave_tool: true`) | `Round Push Pull`; `Joint Push Pull`; `Thickener`; `Extrude Push Pull`; `Normal Push Pull`; `Vector Push Pull`; `Follow Push Pull` |
| Opens its own window (`allow_window: true`, the user continues there) | `Plugin Information [Sketchucation]...`; `Default Parameters...` |
| Wanted another selection in the test and said so in `messages` | `Purge all data` |

| How it behaved when tested | Commands |
|---|---|
| Runs at once on the selection | `Redo Same Push Pull` |
| No visible effect in the test (toggle, view option, or needs another selection) | `Undo Push Pull and reselect faces` |

## Curvizard (tool + Enter)
`plugin_run` with `open` = the group, `take: "edges"`, `finish: true`.

| How it behaved when tested | Commands |
|---|---|
| Starts a tool (try `values` + `finish`; tools that need points: `leave_tool: true`) | `Edge Properties`; `Convert to Polygon`; `Smooth Contours`; `Simplify Contours`; `Cleanup Contours`; `Convert Edges to Guides`; `Convert to Arc / Circle`; `Make Curves (weld)`; `Explode Curves` |

## FredoScale
Box handles are dragged by hand: start it with `leave_tool: true` and tell the user what to drag. For exact bending use `plugin_build bend`.

| How it behaved when tested | Commands |
|---|---|
| Starts a tool (try `values` + `finish`; tools that need points: `leave_tool: true`) | `Rotation (Free)`; `Make Unique`; `Radial Bending (Free)`; `Box Rotation`; `Box Twisting`; `Box Stretching to Target`; `Box Stretching`; `Planar Shearing (Free)`; `Box Planar Shearing to Target`; `Box Planar Shearing`; `Box Tapering to Target`; `Box Tapering`; `Box Scaling to Target`; `Box Scaling` |

## FredoSpline
Interactive curve drawing. From code, compute the points and give them to a builder or to the recipe `tube`.

| How it behaved when tested | Commands |
|---|---|
| Starts a tool (try `values` + `finish`; tools that need points: `leave_tool: true`) | `Polycorner Dog-Bone`; `Polycorner Arc`; `Polyline Divider`; `Polyline`; `Bezier Nurbs`; `Convert Curves`; `Swap Curves`; `Edit Curves`; `Create Curves`; `Bezier Classic`; `Purge All data`; `Purge data`; `Global Fit Spline`; `Local Fit Spline`; `Polycorner Generic`; `Polyline Segmentor`; `Polycorner Chamfer`; `Polycorner Bezier`; `Polycorner Squircle`; `Courbette`; `Polycorner T-Bone` |
| Opens its own window (`allow_window: true`, the user continues there) | `Quick Launcher` |

## MoveAlignMe

| How it behaved when tested | Commands |
|---|---|
| Starts a tool (try `values` + `finish`; tools that need points: `leave_tool: true`) | `Move and Glue`; `Move - Pivot - Straighten` |

## FredoCorner
Rounds, bevels and subdivides the edges of solids. Its commands started nothing in the test, and it carries its own licence registration: ask the user whether it is activated. Alternatives: `rounded_box`, `chair`, `table`, and the eased edges of `lifelike_furniture`.

| How it behaved when tested | Commands |
|---|---|
| Wanted another selection in the test and said so in `messages` | `Repair` |
| No visible effect in the test (toggle, view option, or needs another selection) | `Chop Corner`; `SubDivision`; `Bevel`; `Round` |

## FredoSketch
Version 1.2a answered "has expired, please upgrade": the user updates it from SketchUcation. Use `transform_entities` meanwhile.

## Common mistakes
- Lofting a circle of 24 sides to one of 16: twisted faces.
- Thickening before welding: an open seam becomes a visible slit.
