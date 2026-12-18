---
name: plugin-gypsum-ceiling-system
description: Building suspended gypsum ceilings with the user's OWN extension "Gypsum Ceiling System" through plugin_build gypsum_ceiling - all 45 templates with their ids (popular, trend, modern, classic), room parameters, how its window opens and closes by itself, editing afterwards, and when to use the built-in gypsum_ceiling builder instead. Use whenever this user asks for a gypsum ceiling, false ceiling, hidden lighting or cove.
---
# Gypsum Ceiling System (إضافة المستخدم للأسقف الجبسية)

> بالعربية: هذه إضافة المستخدم نفسه. 45 قالباً جاهزاً بإنارة مخفية وسبوتات وكرانيش، يبنيها Claude بأمر واحد بقياس الغرفة.

## When to use
- Any gypsum / false ceiling for this user; «سقف جبس»، «إنارة مخفية»، «سقف ثانوي». It is the user's own product: prefer it over the built-in builder.
- Extension missing: use the builder `gypsum_ceiling` (skill `gypsum-ceilings`).

## Run
```json
{"tool": "plugin_build", "recipe": "gypsum_ceiling", "params": {"length": 6000, "width": 5000, "height": 3200, "at": [0,0,0], "preset": "two_level_cove"}}
```
| Parameter | Meaning |
|---|---|
| `length`, `width` | clear room size along X and Y, at least 1500 |
| `height` | floor to the slab soffit; the ceiling hangs below it |
| `at` | inner room corner on the floor (smallest x, y) |
| `angle` | degrees, when the room is turned |
| `preset` | template id below |
| `keep_window` | true leaves the extension's window open for the user |

The extension works the pieces out in its own window: it opens for a moment, builds and closes. The answer comes after 1-3 seconds.

## Templates
- Popular: `frame_cove` (Frame + hidden lighting), `two_level_cove` (Two levels + hidden lighting), `octagon_cove` (Octagonal recess), `stepped_corners` (Stepped corners), `twin_living` (Living + dining, two recesses), `cove_circle` (Frame + floating circle), `three_step` (Three stepped levels), `circle_cove` (Round recess)
- Trend: `t_light_lines` (Parallel light lines), `t_geo_lines` (Frame + cross light lines), `t_staggered` (Staggered lines), `t_diagonal` (Diagonal lines), `t_wallwash` (LED wall-wash slot), `t_magnetic` (Recess + magnetic track), `t_black_grid` (Black track grid), `t_pill` (Pill-shaped recess), `t_squircle` (Soft-square recess), `t_offset` (Off-centre recess), `t_wood` (Wood slat recess), `t_wood_strip` (Walnut slat band), `t_panels` (Panelled, reveal joints), `t_panels_led` (Panels + LED grooves), `t_pelmet` (Tray + curtain pocket), `t_pelmet_double` (Double curtain pocket), `t_gloss_panels` (High-gloss panels), `t_gloss_tiles` (60x60 gloss tiles), `t_backlit` (Backlit stretch panel), `t_floating_glow` (Floating panel)
- Modern: `shadow_flat` (Flat + shadow gap), `wave_modern` (Wavy frame), `cross_cove` (Cross recess), `frame` (Perimeter frame), `two_level` (Two stepped levels), `rounded_cove` (Rounded corners), `oval_cove` (Oval recess), `island` (Floating island), `strips` (Linear strips), `recessed_lines` (Recessed light lines), `modern_services` (AC grille and access panel)
- Classic: `classic_cornice` (Cornice + rosette), `concave_classic` (Concave corners + crown), `classic_octagon` (Octagonal tray + cornice), `classic_coffers` (Coffers with cornices), `luxury` (Luxury villa), `classic_twin` (Classic salon, two recesses)

Built and checked from code so far: `two_level_cove`, `classic_cornice`. The others use the same route.

## Choosing
| Room | Start with |
|---|---|
| majlis, reception | `two_level_cove`, `cove_circle`, `luxury`; classic rooms `classic_cornice`, `classic_coffers` |
| living with TV | `t_light_lines`, `frame_cove`, `t_wood` |
| bedroom | `t_offset` (over the bed), `shadow_flat`, `rounded_cove` |
| window wall with curtains | `t_pelmet`, `t_pelmet_double` |
| corridor, office | `recessed_lines`, `t_panels` |

Check the clear height with `ceiling_drop_guide` (skill `gypsum-ceilings`). The reply's `bounds_mm` shows the real lowest point; keep at least 2400 mm, better 2600.

## After building
- The ceiling is one group with tags for gypsum, LED, spotlights and hangers; it stores its elements. To edit, the user selects it and loads it in the extension; the ceiling is updated in place.
- A chandelier hangs from the slab soffit (`height`), not from the lowest band.
- Look at tall cabinets, doors and curtain rails afterwards: they must stay below the lowest band.

## Common mistakes
- Giving the outside size of the walls: the ceiling then runs into them. Use the clear inside size.
- Building it twice: look for an existing "Gypsum ceiling" group first.
