---
name: wall-decor
description: Decorates walls like an interior designer with the builder wall_decor - one wall treatment (boiserie, fluted MDF panel, timber slats, wave slats, limewash panels in metal trims, travertine slabs, arched limewash feature with hidden LED) plus one focal piece on the furniture axis (abstract framed painting, pair, triptych, gallery wall, round or arched mirror, ceramic plates, floating shelves with props, layered disc sculpture) and a sconce pair, sized by wall_decor_layout (2/3 of the furniture, 180-250 mm above it, or centred at 1450-1525 mm), in the house palette, different in every room, keeping windows and doors clear. Triggers - wall decor, feature wall, art above sofa, gallery wall, mirror wall, TV wall decor, ديكور الجدار، ديكورات على الحائط، لوحات، مرايا، جدار مميز، بانوهات، تكسية حجر، خشب على الجدار، أقواس.
---
# Wall decor (ديكورات الجدران)

> بالعربية: كل جدار رئيسي يأخذ معالجة (بانوهات كلاسيك، خشب مضلع، شرائح خشب، حجر ترافرتين، قوس بإضاءة مخفية...) وقطعة
> رئيسية فوق الأثاث (لوحة، مرآة دائرية أو مقوسة، مجموعة لوحات، صحون سيراميك، رفوف)، ومعها شمعدانان جداريان. المقاسات
> والارتفاعات محسوبة، والألوان من لوحة صورك، ولا تتكرر نفس التركيبة في غرفتين.

## When to use
- After furniture is placed: the wall behind the sofa, the bed, the console, the majlis end wall, the dining wall.
- The user says a room is empty, plain, or «أريد ديكورات على الحائط».

## Engineering standards (typical practice, not code)
| Item | Value | Source |
|---|---|---|
| Free wall: centre of a picture or group | 1450-1525 mm (57-60 in) | gallery practice - Apartment Therapy, 57 in rule |
| Over furniture: bottom of the frame | 180-250 mm above it | Framebridge hanging guide |
| Width over furniture | about 2/3 (60-75 %) of the furniture | designers' rule of thumb |
| Gallery wall gaps | 50-75 mm, the group hung as one piece | Bob Vila, hanging pictures |
| Sconces | 1525-1675 mm to centre; bedside 1400-1650 mm | Lumens sconce guide; Montreal Lighting bedside guide |
| Fixing | mirrors over 15 kg: two fixings into solid wall or a French cleat | typical practice |

## Expert design rules
- One treatment and one focal piece per wall. A slatted wall with a gallery and plates and shelves is noise.
- The focal piece sits on the axis of the furniture under it, not of the wall (`centre`).
- Treatment where the eye lands: behind the sofa or bed as a feature zone (furniture + 450 mm each side), or the full
  wall for boiserie, slats and limewash panels.
- Classical and majlis rooms: boiserie with gilded mouldings, arched mirrors, candle sconces with 1-3 arms.
  Modern: fluted panels, travertine, wave slats, abstract art in thin frames with a white mount. Japandi: slats,
  shelves with few objects, plates. Organic: arched limewash feature, plates, layered discs.
- Never cover a window or a door: list them in `openings`; the treatment skips them and a focal piece that would
  cover one is left out with a warning.
- Every room another composition: `auto` takes the least used treatment and focal of that style in this model, and the
  sconces change arms and finish from wall to wall.

## Builders and calculators
| Name | Does |
|---|---|
| `wall_decor` | origin = left end of the wall FACE at floor, wall along +X, room on the -Y side; `length`, `ceiling_height`, `room`, `style` (modern, minimal, japandi, organic, classic, majlis), `treatment` (auto, none, boiserie, fluted, slats, wave, plaster_panels, stone, arch), `focal` (auto, none, art, art_pair, triptych, gallery, mirror_round, mirror_arch, plates, shelves, sculpture), `zone` (auto, feature, full), `furniture_width`, `furniture_top`, `centre`, `sconces` (auto, none, pair), `bedside`, `openings` [[x, width, sill, head]], `seed` |
| `wall_decor_layout` | the sizes and heights alone, with checks and sources |
| `house_palette` | the colours it uses (walls, accent, deep, wood, metal) |
| `wall_frame_art`, `wall_sconce`, `floating_shelves`, `wall_panelling`, `niche` | single pieces, when you compose by hand |

```json
{"tool": "calculate", "calculator": "wall_decor_layout", "params": {"wall_length": 4200, "furniture_width": 2400, "furniture_top": 850, "focal": "art"}}
{"tool": "build", "builder": "wall_decor", "params": {"origin": [0, 4500, 0], "length": 4200, "ceiling_height": 2900, "room": "family hall", "style": "modern", "furniture_width": 2400, "furniture_top": 850, "openings": [[3400, 700, 0, 2200]]}}
{"tool": "build", "builder": "wall_decor", "params": {"origin": [0, 6000, 0], "length": 5200, "ceiling_height": 3200, "room": "majlis", "style": "majlis", "treatment": "boiserie", "focal": "mirror_arch", "furniture_width": 3200, "furniture_top": 840}}
{"tool": "build", "builder": "wall_decor", "params": {"origin": [0, 4200, 0], "length": 3800, "ceiling_height": 2800, "room": "master bedroom", "style": "organic", "focal": "plates", "furniture_width": 2000, "furniture_top": 1250, "bedside": true}}
```

## Procedure
1. Walls, ceiling and the furniture of the room first (`varied_furniture`); note the furniture's width and top.
2. Measure the wall: its left end at floor level is `origin`; turn `rotation` so +X runs along the wall with the room
   on the -Y side (rotation 0: the wall is north of the room).
3. List the windows and doors of that wall in `openings` (x from the left end).
4. `wall_decor` with `treatment` and `focal` on `auto` (or the user's choice); `zone: full` for a whole-wall boiserie.
5. Next room: the same call with its own `room` name - another composition comes.
6. Real artwork: `define_material` with the image, then `set_material` on the Canvas group.

## Realism checklist
- Frames have depth (35-45 mm), a mount board on modern art, gilding on classical frames.
- Mirrors sit 30 mm off the wall in a metal rim; plates have a glazed well; travertine has 3 mm joints.
- Treatment depth is respected: art hangs on the face of the fluted panel or stone, not inside it.
- Light it: sconces on, hidden LED in the arch; render in Blender for real reflections in the mirror.

## Verify
- `wall_decor_layout` checks all ok (width ratio, gap above furniture, room below ceiling).
- `capture_view` square to the wall: the focal piece centred on the sofa or bed, sconces symmetrical.
- `variety_audit` / the notes: no two rooms with the same treatment and focal.

## Common mistakes
- Art centred on the wall while the sofa is off-centre.
- A small picture over a 3 m sofa (less than half its width): use `triptych` or `gallery`.
- Hanging over a headboard without `furniture_top` - the piece collides with the bed.
- Using `shelves` above a bed: things fall on the sleeper; over a headboard taller than 1100 mm the builder leaves them out.

## Sources
- Apartment Therapy, *Use the 57" Rule to Hang Pictures* - https://www.apartmenttherapy.com/how-to-hang-artwork-properly-57-inches-above-the-floor-6174
- Framebridge, *How to hang your art* (7-10 in above furniture) - https://www.framebridge.com/blog/how-to-hang-your-art
- Bob Vila, *How high to hang pictures* (groups hung as one piece) - https://www.bobvila.com/articles/how-high-to-hang-pictures/
- Lumens, *Wall sconces* (60-66 in to centre) - https://www.lumens.com/wall-sconces/white-paper/
- Montreal Lighting, *Wall sconce height* (bedside 55-65 in) - https://www.montreallighting.com/blogs/lighting-guides/wall-sconce-height
- Neufert, *Architects' Data*, 4th ed. (2012) - eye heights of standing and seated adults.
