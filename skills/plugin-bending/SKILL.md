---
name: plugin-bending
description: Bending straight geometry into curves in SketchUp - True Bend (exact angle, length kept, runs from code through plugin_build bend), CLF Shape Bender (along any drawn curve), FredoScale radial bending - with the formulas for radius, chord and sagitta. Use for curved fluted screens, reception counters, curved benches, arched panels and curved stair strings.
---
# Bending (الثني والتقويس)

> بالعربية: اثنِ قطعة مستقيمة إلى قوس بزاوية مضبوطة: حاجز خشبي مقوّس، كاونتر استقبال، مقعد منحنٍ. الطول الأصلي يبقى ثابتاً على الوجه الخلفي.

## How to run
`plugin_commands {"plugin": "bend"}` lists the commands, `plugin_run` starts one; the rules are in the skill `sketchup-plugins`.
If the extension is missing on this computer, say so and use the built-in alternative named below. Never work around a licence.

## Numbers first
For a piece of length L (mm) bent by the angle a (degrees):
| Value | Formula | L = 4000, a = 42 |
|---|---|---|
| radius R | L / (a x pi / 180) | 5457 |
| chord (new width) | 2 R sin(a/2) | 3911 |
| sagitta (depth gained) | R (1 - cos(a/2)) | 362 |

The depth of the finished piece = sagitta + thickness. Check that it fits before building.

## True Bend (verified at 45, 60, 90 and 180 degrees, both ways)
- `plugin_build bend {id, angle, segments}`. The piece lies along its own X axis. Positive angle: the ends come toward +Y (hollow side to the front); negative: away.
- The middle of the back edge (smallest Y) stays where it was; that edge keeps its length.
- `segments`: 24 for up to 90 degrees, 36-48 for half circles.
- Nested groups are bent too, so a whole screen of slats works in one go.

```json
{"tool": "plugin_build", "recipe": "bend", "params": {"id": 1234, "angle": 42, "segments": 24, "material": "walnut", "name": "Curved fluted screen"}}
```

| How it behaved when tested | Commands |
|---|---|
| Wanted another selection in the test and said so in `messages` | `TrueBend` |

## CLF Shape Bender
Bends along any drawn curve: the group lies on the red axis with a straight line of its length; then the line and the curve are picked. Start it with `ids` and `leave_tool: true`, then guide the user: pick the straight line, pick the curve, arrow keys flip it, Enter.

| How it behaved when tested | Commands |
|---|---|
| Starts a tool (try `values` + `finish`; tools that need points: `leave_tool: true`) | `Shape Bender` |

## Others
- FredoScale "Radial Bending (Free)": by hand, when the user wants to see it while dragging.
- Curved sofas and barrel chairs: `lifelike_furniture` with `shape: round` gives real cushions, better than bending a straight sofa.

## Common mistakes
- Text and components glued to faces do not bend well: bend first, add them afterwards.
- Textures run along the straight piece; check wood grain after bending.
