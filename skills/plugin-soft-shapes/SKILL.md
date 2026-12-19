---
name: plugin-soft-shapes
description: Organic and soft modelling with the installed extensions - Artisan (subdivide and smooth, sculpt, crease, reduce polygons), SUbD, Vertex Tools², ClothWorks and SketchyFFD - which are licensed, how to run Artisan from code, polygon limits, and when the built-in lifelike_furniture or rounded_box is the better choice. Use for pebbles, sculptures, organic tables, soft forms or draped cloth.
---
# Soft and organic shapes (الأشكال اللينة والعضوية)

> بالعربية: Artisan يحوّل كتلة بسيطة إلى شكل ناعم (حجر، منحوتة، طاولة عضوية). للأثاث المنجّد استعمل الأداة المدمجة lifelike_furniture فهي أسرع وبلا ترخيص.

## When to use
- "Sculpture", "pebble table", "organic", "smooth this"; «منحوتة»، «شكل عضوي»، «نعّم الشكل».
- Sofas, beds, cushions, throws, curtains: use `lifelike_furniture` (no extension needed).

## How to run
`plugin_commands {"plugin": "artisan"}` lists the commands, `plugin_run` starts one; the rules are in the skill `sketchup-plugins`.
If the extension is missing on this computer, say so and use the built-in alternative named below. Never work around a licence.

## Artisan (licence valid when tested; runs from code)
1. Build a rough closed block: a handful of quads, one group.
2. `plugin_build smooth {id, iterations}`: 1 = soft box, 2 = pebble. Faces grow about fourfold each time. Above 3 the model slows down.
3. The result shrinks inside the rough block. Compare `bounds_mm` in the reply with the size you want and scale with `transform_entities`.
4. Keep an edge sharp: `Crease Selection` on those edges first (it asks for Operation and Scope).
5. Too heavy: `Reduce Polygons` (it asks for the percentage).

```json
{"tool": "plugin_build", "recipe": "smooth", "params": {"id": 1234, "iterations": 2, "material": "marble_nero", "name": "Pebble table"}}
{"tool": "plugin_run", "command": "Reduce Polygons", "plugin": "Artisan", "ids": [1234], "ask": true}
```

| How it behaved when tested | Commands |
|---|---|
| Runs at once on the selection | `Triangulate`; `Smooth Selection`; `Subdivide Selection`; `Subdivide and Smooth` |
| Asks for inputs (answer with `inputs`) | `Crease Selection`; `Settings`; `Reduce Polygons`; `Make Planar` |
| Starts a tool (try `values` + `finish`; tools that need points: `leave_tool: true`) | `Vertex Scale`; `Set Active Plane`; `Vertex Rotate`; `Vertex Move`; `Vertex Select`; `Paint Brush`; `Select Brush`; `Sculpt Brush`; `Knife Subdivide`; `Extrude`; `Crease Tool` |

Brushes (Sculpt, Paint, Select) need the mouse: `leave_tool: true`.

## SketchyFFD (in JHS Powerbar)
`SketchyFFD (Classic) 3x3x3` puts 27 control points round a group; moving points deforms it. From code the cage can be made; the points are moved by the user.

## SUbD
OpenSubdiv with creases. Turning subdivision on changed nothing in the test; ask the user whether the licence is active.

| How it behaved when tested | Commands |
|---|---|
| Starts a tool (try `values` + `finish`; tools that need points: `leave_tool: true`) | `Quad Push/Pull Tool`; `Seams Tool`; `Crease Tool` |
| Opens its own window (`allow_window: true`, the user continues there) | `Entity Info`; `Subdivided` |
| Wanted another selection in the test and said so in `messages` | `Decrease Subdivisions`; `Increase Subdivisions` |
| No visible effect in the test (toggle, view option, or needs another selection) | `Convert to Plain Mesh`; `Subdivision Off`; `Subdivision On`; `Display Edges` |

## Vertex Tools²
Not licensed when tested. With a licence, the user starts "Edit Vertices" and works by hand.

| How it behaved when tested | Commands |
|---|---|
| Runs at once on the selection | `Erase` |
| Opens its own window (`allow_window: true`, the user continues there) | `Align to Custom…`; `Align to Local`; `Align to World`; `Align to View`; `Heal`; `Merge To Point`; `Merge Close Vertices`; `Merge`; `Make Planar`; `Vertex Slide`; `Bevel`; `Poke`; `Insert`; `Scale`; `Move`; `Connected Soft-Selection by Edges`; `Rotate`; `Connected Soft-Selection`; `Cosine Soft-Selection`; `Linear Soft-Selection`; `Select Only Visible`; `Select Polygon`; `Select Circle`; `Select Rectangle`; `Select Freehand`; `Select`; `Bridge`; `Relax Vertices`; `Edit Vertices` |
| No visible effect in the test (toggle, view option, or needs another selection) | `Gizmo Panel`; `Relax Panel`; `Selection Panel`; `Info Panel`; `Panel Flyouts`; `Dock Right`; `Visible`; `Orientation Lock`; `Show Normals`; `Lock UV Mapping`; `Auto-Smooth`; `Slide By Percent`; `Slide By Offset`; `Bevel By Percent`; `Bevel By Offset`; `Fit To Plane`; `Poke at Weighted Mean Average`; `Poke at Mean Average`; `Ignore Backfaces`; `Invert Selection`; `Select None`; `Select All`; `Relax Borders`; `Relax Z-Axis`; `Relax Y-Axis`; `Relax X-Axis`; `Exit Vertex Mode` |

## ClothWorks
Cloth simulation; not licensed when tested. Draped cloth without it: `lifelike_furniture` type `curtain`, the throws on its sofas and beds, or the recipe `skin`.

## Common mistakes
- Smoothing a group with holes or inner faces: spikes. Clean first (skill `plugin-select-clean-organise`).
- Smoothing a whole furniture group at once: smooth the soft parts, not the legs.
