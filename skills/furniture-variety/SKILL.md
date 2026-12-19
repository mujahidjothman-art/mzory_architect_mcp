---
name: furniture-variety
description: Stops the same sofa, chair, bed, table or lamp from appearing in every room and every project. The builder varied_furniture picks a design family (track-arm, piped classic, deep lounge, curved channel, majlis long, barrel chair, wrap-back dining chair ...), a cloth, a colour of the house palette and a leg finish that this model and earlier projects have used least, then builds the realistic piece; pieces of one room still match (pairs, dining sets). variety_audit lists any repeat. Load it for every furnished interior, and whenever the user says furniture repeats, looks copied, or is the same in all drawings. Triggers - repeated furniture, same sofa everywhere, variety, different furniture per room, أثاث متكرر، نفس الأثاث في كل الخرائط، تنويع الأثاث، كل غرفة أثاث مختلف، لا أريد أثاث مكرر.
---
# Furniture variety (أثاث غير متكرر)

> بالعربية: كل غرفة تأخذ تصميماً مختلفاً من القنفات والكراسي والطاولات والإنارة، وكل مشروع جديد يتجنب ما استُخدم في
> المشاريع السابقة. أما قطع الغرفة الواحدة (كرسيان متقابلان، كراسي الطعام) فتبقى متطابقة لأن التطابق هنا تصميم وليس تكراراً.

## When to use
- Furnishing any room, and always when more than one room has the same type of furniture.
- The user says «أثاث متكرر»، «نفس القنفة في كل الغرف»، «نفس الأثاث في كل الخرائط».

## Why it repeated
`lifelike_furniture` stores one component per set of parameters. Called with its defaults (boucle #E9E1D3, seed 7,
walnut legs) it gives the very same component in every room and every villa. `varied_furniture` changes the design
itself, not only the seed: shape, arms, piping or channels, size, cloth, colour and legs.

## Expert design rules
| Rule | Why |
|---|---|
| Different rooms, different families | The eye compares rooms seen one after another (majlis → family hall): a repeated sofa reads as a catalogue, not a home. |
| Same room, same piece | Two armchairs facing each other, a set of dining chairs, two bedside lamps must match: symmetry and sets are design. |
| One family per house in colour, varied in form | Colour flows (one palette family per project, see `house-color-system`); forms change from room to room. |
| The majlis is formal | Rooms named majlis / مجلس / ديوان get the classic and majlis families automatically (piped, long, velvet, gilt). |
| The next project starts elsewhere | Designs of earlier projects are remembered in `~/.mzory_architect/furniture_history.json` and avoided. |

Typical sizes of each family follow Neufert, *Architects' Data*, 4th ed. (seating and sleeping chapters); run
`check_layout` / `furniture_clearances` for circulation before placing.

## Builders and calculators
| Builder | Does |
|---|---|
| `varied_furniture` | Chooses and builds one piece. `type`, `room`, `origin`, `rotation`, `style` (any, modern, minimal, japandi, organic, classic, majlis), `size` (empty = the family's size), `match`, `history`, `family` (force one), `options` (any `lifelike_furniture` parameter: pillows, throw, decor, closed, attach) |
| `house_palette` | Sets the colour family the pieces use (from `build_color_system`, or a built-in one) |
| `variety_audit` | Read-only list of every varied piece by room and any repeat between rooms |

Families per type (ids for `family`):
- sofa: `track_arm`, `piped_classic`, `deep_lounge`, `curved_channel`, `curved_plain`, `majlis_long`
- loveseat: `track_two`, `piped_two`, `round_two` · armchair: `box_arm`, `barrel_channel`, `barrel_smooth`, `club_piped`
- chaise: `chaise_plain`, `chaise_piped` · pouf: `pouf_round`, `pouf_channel`
- chair: `chair_square`, `chair_wrap`, `chair_tall_piped` · bed: `bed_low`, `bed_tall_piped`, `bed_soft`
- coffee_table: `round_stone`, `oval_wood`, `rect_marble` · side_table: `side_round`, `side_square`
- dining_table: `dining_boat`, `dining_round`, `dining_oval` · console: `console_stone`, `console_gilt` · desk: `desk_wood`
- floor_lamp: `lamp_slim`, `lamp_round` · rug: `rug_rect`, `rug_round`, `rug_oval` · curtain: `curtain_linen`, `curtain_velvet`

```json
{"tool": "build", "builder": "varied_furniture", "params": {"type": "sofa", "room": "family hall", "origin": [2500, 1200, 0], "rotation": 0}}
{"tool": "build", "builder": "varied_furniture", "params": {"type": "sofa", "room": "majlis", "origin": [9000, 1200, 0], "style": "majlis"}}
{"tool": "build", "builder": "varied_furniture", "params": {"type": "armchair", "room": "family hall", "origin": [600, 3000, 0], "rotation": -90}}
{"tool": "build", "builder": "varied_furniture", "params": {"type": "coffee_table", "room": "family hall", "origin": [2500, 2400, 0], "options": {"decor": true}}}
{"tool": "build", "builder": "variety_audit", "params": {}}
```

## Procedure
1. Colour first: `build_color_system` on the user's image folder with `apply: true`, or `house_palette` (auto = a
   family not used in the last projects).
2. Walls, floor finish and ceiling (lamps and curtains attach to them).
3. Per room, the big piece first (sofa, bed, dining table), then its partners. Always give `room` the real room name;
   the same name means the same set.
4. A second, different piece of the same type in one room (a sofa and a different loveseat): `match: false`.
5. `variety_audit`, then `qc_check` (nothing floating), then the photos.

## Kitchens and bathrooms
The kitchen builders have no families yet. Vary them by hand per project: another style from
`list_styles` (project `kitchens`: sage, taupe, grey oak, walnut, olive-walnut, black marble ...), another layout
(`l`, `u`, `galley`, island or not), appliance `finish` (stainless / black) and `hood_style` (chimney / box /
`ceiling_hood`). Do not reuse the same kitchen recipe in two villas of the same client.

## Realism checklist
- Every piece real size, standing on the floor finish or rug (`attach: true`, the default).
- Cloth materials (velvet, boucle, linen, knit, leather) with texture, never a flat hex.
- Accent of the palette repeated about three times per room: pillows, throw, art.
- Render in Blender for photo realism (`sketchup-to-blender`): SketchUp's own viewport never looks like a photograph.

## Verify
- `variety_audit`: `repeats` empty. `shared_components` only inside one room.
- A `capture_view` from each scene: no two scenes show the same sofa or the same colour of upholstery.

## Common mistakes
- Calling `lifelike_furniture` directly with default materials in every room: that is the repetition.
- Different `room` names for one room ("living", "Living Room"): the set stops matching. Names are compared in lower case.
- Changing only the seed: folds change, the sofa does not.
- A new model with `history: false`: the last project's designs come back.

## Sources
- Neufert, E. & P., *Architects' Data*, 4th ed., Wiley-Blackwell 2012 - furniture and seating dimensions.
- Interior Color Design System v1.0 (this repository, `docs/interior-color-design-system-v1.md`) - the built-in palettes.
- Local codes and the client's brief take precedence over these defaults.
