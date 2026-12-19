---
name: interior-design
description: "Furnishes and decorates rooms in SketchUp with realistic, correctly sized furniture and soft furnishings – sofas (2/3-seat, L with chaise) with cushions and pillows, armchairs, coffee tables, dining sets with chair components, beds with headboard, mattress, duvet, pillows and nightstands with lamps, wardrobes, TV walls with slat panels, bookshelves, rugs, curtains with sheers, slatted or classical boiserie wall panelling – using furniture clearances and style palettes. Load it for living rooms, bedrooms, dining rooms, majlis, furniture layout or interior decor. Arabic triggers – أثاث، كنبة، قنفة، صالة، غرفة نوم، سرير، دولاب، خزانة ملابس، طاولة طعام، ديكور داخلي، ستائر، سجادة، مكتبة، تلفزيون، بديل خشب، فوم بانل، تجليد جدران. Also: Design DNA from reference images (furniture layout / Design DNA)."
---
# Interior design and furniture (التصميم الداخلي والأثاث)

> بالعربية: هذه المهارة تؤثث الغرف وتزينها بأثاث واقعي بمقاسات صحيحة: كنب ومقاعد، طاولات، طقم سفرة، سرير كامل مع الكومودينات والإنارة، دولاب، جدار تلفزيون بشرائح خشب، مكتبة، سجاد، ستائر، وتجليد جدران حديث أو كلاسيكي، مع مسافات الحركة وأنماط ألوان جاهزة.

## When to use
- "Furnish the living room", "design a master bedroom", "add a dining table for 8", "TV wall with wood slats".
- "صالة"، "غرفة نوم ماستر"، "مجلس"، "ديكور جدار التلفزيون"، "ستائر".
- Checking whether furniture fits before choosing sizes (`furniture_clearances`).

## Engineering standards
Furniture layout is not governed by building codes except for egress and accessibility; the numbers below are
typical practice (rule of thumb) unless a code is named.

| Item | Value | Source |
|---|---|---|
| Main circulation path | ≥ 900 mm (36 in); 1067 mm between two pieces where people pass often | NKBA G8 (kitchens), typical practice for other rooms |
| Accessible route | ≥ 915 mm clear, 1525 mm turning circle | ADA 2010 §403.5.1, §304.3 |
| Sofa to coffee table | 400–450 mm | Typical practice |
| Seat height / depth | sofa 420–450 / 550–600 mm; dining chair 450 / table 740–760 | Neufert (typical practice) |
| Dining chair pull-out | 750–900 mm table edge to wall; 1100 mm to walk behind a seated person | Typical practice (NKBA G7 gives 1118 mm for kitchen seating) |
| Dining width per person | 600 mm (700 comfortable); table 900–1000 wide | Neufert (typical practice) |
| Bed sides / foot | 600–700 mm sides, 700–900 mm at the foot | Typical practice |
| Wardrobe front | ≥ 900 mm (hinged doors open 450–600) | Typical practice |
| Wardrobe depth | 600 mm (hanging); 350–400 for shelves | Typical practice |
| TV viewing distance | ~1.2–1.6 × diagonal (4K) | Typical practice / manufacturer guidance |
| TV centre height (seated) | 1000–1100 mm | Typical practice |
| Curtain rod | 150–250 mm above the window head or near the ceiling; 200–300 mm past each side | Typical practice |
| Rug | front legs of all seats on the rug; 300–450 mm floor border | Typical practice |
| Bed sizes (mattress) | single 900, double 1400, queen 1600, king 1800, super king 2000 × 2000 | Typical EU/Middle-East sizes |

Local rule: Iraqi / Kurdistan Region codes govern egress widths, fire safety of finishes and accessibility.

## Expert design rules
- **Anchor each room**: living – sofa facing the focal wall (TV or window view); bedroom – bed on the wall opposite or beside the door, never under the window if avoidable; dining – table centred under the light, not the room.
- **Conversation circle**: seats within ~3 m of each other; L-sofa + 1–2 armchairs around a coffee table about 2/3 the sofa length.
- **Majlis** (guest sitting room, common in Duhok): long seating along walls, many seats, a central rug and low tables; 450 mm between facing seat fronts and tables; keep the entrance clear and separate from family areas.
- **Scale**: never fill more than ~60 % of the floor; leave one wall quieter than the feature wall.
- **Layers of light**: ambient (cove/downlights from the gypsum-ceilings skill), task (reading lamps, nightstand lamps), accent (TV-wall LED, shelf lights). Warm white 2700–3000 K in living and bedrooms.
- **Materials rule 60/30/10**: 60 % base (walls, floor), 30 % secondary (large furniture, curtains), 10 % accent (pillows, brass, green velvet).
- **Repeat** each material at least twice in a room (e.g. walnut in the TV unit and the coffee-table legs).
- **Soft furniture**: cushions, ottomans, headboard pads and mattresses as `rounded_box` (radius 30–60 mm, a small `bulge`), never sharp boxes.
- **Keep doors and windows working**: about 1 m clear in front of every door and out of each door's swing; nothing tall (wardrobe, bookcase, tall plant) in front of a window; the bed head on a wall without a door where one fits (layout rules adapted from 2ez4gcx/sketchup-mcp `furnish_room`, MIT).
- **Curtains high and wide**: rod close to the ceiling makes rooms look taller; floor-length, never ending mid-wall.

### Room layouts by size (rule of thumb)
| Room | Size (m) | Layout |
|---|---|---|
| Small living | 3.5 × 4.0 | `sofa` 3_seat on the long wall, `coffee_table` 1100 × 550, `tv_unit` 1800 opposite, `rug` 2000 × 1400 |
| Family living | 4.5 × 6.0 | `sofa` l_left + `armchair` ×2, `coffee_table` round 900, `tv_unit` 2400 with slats, `rug` 3000 × 2000 |
| Majlis | 5 × 7 | seating along 3 walls (several `sofa` 3_seat without arms gaps), `rug` 4000 × 3000, `coffee_table` ×2, `curtains` |
| Dining | 3.0 × 4.0 | `dining_set` 1800 × 900, 6 chairs (8 chairs needs 2400 × 1000 and ≥ 3.4 × 4.6 m) |
| Master bedroom | 4.0 × 4.5 | `bedroom_room` (whole room, see `bedroom-design`) or `bed` king, nightstands, `wardrobe` 2400–3000 on the side wall, `rug` under the lower 2/3 of the bed |
| Child bedroom | 3.0 × 3.5 | `bed` single, `wardrobe` 1200, `bookshelf` 800 |

### Palettes (material keys)
| Style | Walls / floor | Main furniture | Soft furnishings | Accents |
|---|---|---|---|---|
| Warm minimal | `paint_warm_white` / `oak_floor` | `oak_light`, `fabric_boucle` sofa | `fabric_linen` curtains, `rug_wool` | `brass_brushed` lamps |
| Modern classic | `paint_warm_white` boiserie with `gold_leaf` accent / `marble_carrara` floor | `fabric_velvet_blue` armchairs, `marble_nero` coffee table | `fabric_linen` + sheers | `gold_leaf`, `brass_brushed` |
| Japandi | `paint_greige` / `oak_floor` | `oak` low furniture, `fabric_linen` sofa, slat wall `oak` | `rug_wool` | `steel_black`, `stone_travertine` |
| Dark luxury | `walnut` slats on `#2B2B2B` felt / `parquet_basketweave` | `leather_cognac` sofa, `walnut` | `fabric_velvet_green` pillows | `brass_brushed`, `marble_nero` |
| Kurdish warm | `paint_warm_white` / `terrazzo` or `porcelain_600` | `walnut` majlis seating in `fabric_velvet_green` | rich `rug_wool` | `brass_brushed` trays, `gold_leaf` mirror |

## Builders and calculators
All furniture origins are the centre of the back at floor level unless noted; rotation 0 = back to the south wall,
facing +Y (north). Rotate 180 for the north wall, 90 / −90 for east / west.

```json
{"tool": "build", "builder": "sofa", "params": {"origin": [2500, 0, 0], "type": "l_left", "seat_width": 650,
  "fabric": "fabric_boucle", "pillow_fabric": "fabric_velvet_green", "legs": "wood", "leg_material": "walnut", "pillows": 3}}
{"tool": "build", "builder": "armchair", "params": {"origin": [800, 2600, 0], "rotation": -90, "style": "wing", "fabric": "fabric_velvet_blue"}}
{"tool": "build", "builder": "coffee_table", "params": {"origin": [2500, 1450, 0], "shape": "oval", "size": [1200, 700],
  "top_material": "marble_nero", "base": "pedestal", "base_material": "brass_brushed"}}
{"tool": "build", "builder": "dining_set", "params": {"origin": [6000, 1500, 0], "shape": "rect", "length": 2000, "width": 1000,
  "chairs": 8, "top_material": "walnut", "chair_fabric": "fabric_linen"}}
{"tool": "build", "builder": "bed", "params": {"origin": [2000, 4500, 0], "rotation": 180, "size": "king", "headboard": "channel",
  "fabric": "fabric_velvet_green", "wood_material": "walnut", "nightstands": true}}
{"tool": "build", "builder": "wardrobe", "params": {"origin": [0, 1200, 0], "rotation": -90, "width": 2400, "height": 2600,
  "type": "sliding", "material": "oak", "mirror_panel": true}}
{"tool": "build", "builder": "tv_unit", "params": {"origin": [2500, 5000, 0], "rotation": 180, "width": 2400, "tv_size_in": 75,
  "slat_panel": true, "panel_height": 2700, "material": "walnut", "slat_material": "oak"}}
{"tool": "build", "builder": "bookshelf", "params": {"origin": [4200, 0, 0], "width": 1000, "height": 2200, "shelves": 5}}
{"tool": "build", "builder": "rug", "params": {"origin": [2500, 1450, 0], "size": [3000, 2000], "material": "rug_wool"}}
{"tool": "build", "builder": "curtains", "params": {"origin": [2500, 5000, 0], "rotation": 180, "window_width": 2400,
  "rod_height": 2750, "state": "open", "fabric": "fabric_linen", "sheer": true}}
{"tool": "build", "builder": "wall_panelling", "params": {"origin": [0, 0, 0], "length": 3600, "height": 2800, "style": "boiserie",
  "material": "paint_warm_white", "accent_material": "gold_leaf", "panel_width": 700, "chair_rail": 900}}
```
Calculator (typical values + your measurements):
```json
{"tool": "calculate", "calculator": "furniture_clearances",
 "params": {"tv_size_in": 75, "values": {"walkway": 950, "sofa_to_coffee_table": 420, "bed_side": 650, "wardrobe_front": 1000, "tv_distance": 2800}}}
```
### Worked example – family living room 4.5 × 6.0 m (TV on the north wall, window on the west wall)
```json
{"tool": "calculate", "calculator": "furniture_clearances",
 "params": {"tv_size_in": 65, "values": {"walkway": 950, "sofa_to_coffee_table": 430, "tv_distance": 3600}}}
{"tool": "build", "builder": "sofa", "params": {"origin": [2250, 0, 0], "type": "l_left", "fabric": "fabric_linen",
  "pillow_fabric": "fabric_velvet_green", "leg_material": "walnut", "pillows": 3}}
{"tool": "build", "builder": "coffee_table", "params": {"origin": [2450, 1850, 0], "shape": "round", "size": [900],
  "top_material": "marble_nero", "base": "pedestal", "base_material": "walnut"}}
{"tool": "build", "builder": "armchair", "params": {"origin": [4500, 2300, 0], "rotation": 90, "fabric": "fabric_velvet_blue"}}
{"tool": "build", "builder": "tv_unit", "params": {"origin": [2250, 6000, 0], "rotation": 180, "width": 2400, "tv_size_in": 65,
  "material": "walnut", "slat_material": "oak", "panel_height": 2750}}
{"tool": "build", "builder": "rug", "params": {"origin": [2250, 1800, 0], "size": [3000, 2000]}}
{"tool": "build", "builder": "curtains", "params": {"origin": [0, 3000, 0], "rotation": -90, "window_width": 2000, "rod_height": 2700}}
```
The sofa seat front is ~950 mm from the wall, so the round table (r 450) at y 1850 leaves ~430 mm; it sits
right of the chaise. Then `floor_finish` (oak or 600×1200 porcelain) and a `gypsum_ceiling` cove centred on the group.

### Decor details that make renders believable (rule of thumb)
- Art centred at 1450–1550 mm above the floor, 200–250 mm above the sofa back; width ≈ 2/3 of the sofa.
- Mirrors opposite or beside windows to double the daylight; ask the client before placing one facing the bed (many prefer not to).
- Plants (large pot 300–400 mm) in a corner near the window; 3 objects of different heights on a shelf.
- Table lamps 600–700 mm tall on nightstands, shade bottom at eye level of a seated person.
- Pendant over a dining table: 700–800 mm above the top, 1/2–2/3 the table width.

Floors and skirting for the room: see the floors-and-finishes skill (`floor_finish`, `skirting`); ceilings: gypsum-ceilings skill.

## Procedure
1. Get the room outline, door swings, windows, AC units, sockets and the TV point. Ask for the style and who uses the room.
2. Run `furniture_clearances` with the planned distances; pick sizes from the tables above.
3. Build big pieces first (sofa/bed/wardrobe/dining), then tables and the TV wall, then rug, curtains, panelling.
4. Add floor (`floor_finish` with skirting), ceiling (`gypsum_ceiling` with cove) and lighting.
5. `capture_view` at eye level (1600 mm) from the door and from the main seat; adjust and repeat.
6. Tell the user the clearances achieved and any warnings, in Arabic.

## Realism checklist
- Cushions are soft (puffy loft), back cushions lean ~9°, throw pillows at the corners, slightly rotated.
- Beds: duvet drops over the sides, folded at the top, 2 pillows + 2 euro cushions + a throw at the foot.
- Rug under the front legs; curtains touch the floor; sheers behind the main curtains.
- Real thicknesses: shelves 25–30 mm, table tops 25–40 mm, marble 20–30 mm with a bevel, legs taper.
- Lamps on nightstands and a floor lamp next to the reading chair; a few books and vases on shelves.
- Mix of materials (wood + fabric + metal + stone) — never one colour for everything.

## Verify
- `furniture_clearances` checks all `ok`; walkways ≥ 900 mm; doors open fully.
- `capture_view` eye-level and top views; check nothing clips into walls (`list_entities` bounds).
- `quantities` by tag `I03-Furniture` and `I04-Interior-Decor` for a furniture schedule.

## Common mistakes
- Furniture too big for the room (an L-sofa in a 3.5 m room); coffee table too far (> 500 mm) from the sofa.
- Rug floating in the middle of the room, smaller than the seating group.
- TV too high (centre at 1500 mm) or too big for the distance; TV opposite a window (glare).
- Curtain rod at the window head with short curtains — the room looks low.
- Bed with no access on one side; wardrobe doors hitting the bed.
- Every surface in the same wood or the same white – no contrast or texture.

## Design DNA: furniture layout (furniture-layout)
**When:** placing furniture in a real room in the style of a reference, or checking a layout. Read the project's `analysis/<project>/design_dna.json` (shared patterns) and the style file `styles/<style_key>.json` first; open the per-image `analysis/<project>/<image>.json` for exact values.

**Honesty rule (mandatory).** Every value taken from a reference image is tagged **[visible]**, **[inferred]** (give the evidence) or **[assumed]** (give the standard). Sizes read from an image carry ±15-20 % unless the user gave a real dimension, which always wins. Never present an assumption as a fact; say it to the user.

**Rules (Neufert, Architects' Data, and practice)**
1. Distances: sofa to coffee table 400-450 mm (reach); walkway 600-900 mm; main route ≥ 900 mm (≥ 915 mm,
   ADA 2010 403.5.1, when someone uses a wheelchair); conversation distance ≤ 3.0-3.5 m across;
   TV viewing distance ≈ 1.5-2.5 × the screen diagonal; dining chair pull-out ≥ 900 mm behind the table edge.
2. Seats: 600-700 mm of sofa per person; a majlis seats along the walls (count the guests the user expects).
3. Doors and windows first: no furniture in a door swing or in the 600 mm approach in front of a door, no tall
   unit in front of a window; then run `qc_check` (with the plan JSON from `import_dxf_plan` when there is one) and
   fix every issue before showing an image.
4. Focal point: the seating faces the feature wall or the TV wall; the entrance looks at the focal wall
   (l07, l06, l14 majlis).
5. Layout types in the references: symmetric majlis rectangle with tables in tandem (3), L-sofa + 2 chairs (4),
   U-sofa (1), sofa + chair facing TV (3), curved group around drum tables (2).
6. Translate image sizes to the real room: scale the group to the room, keep the distances of rule 1, not the pixels.

**Examples from the analyses**
- l07 majlis: gap sofa-table ≈ 900 mm (walkway, not reach) - poufs and side tables compensate.
- Villa from the DWG (2026-12): the first layout put a sofa in front of a door; `qc_check` with the plan JSON
  found it and 6 other clashes; after moving: 0 issues.

**Tools**
| Tool | Use |
|---|---|
| `check_layout` | before building (`items`) and after (`from_model: true`): doors, routes, distances, windows. `qc_check` stays the whole-building check with the plan's door arcs |
| `place_furniture` | same coordinates as `check_layout` (centre, rotation 0 = front toward +Y); realistic by default (skill `lifelike-furniture`); `lod` 1 = quick box study. Each piece is fixed to the ceiling, wall or floor by itself |
| `qc_check` | after every furniture change |

## Sources
- Neufert, *Architects' Data*, 4th ed., Wiley-Blackwell 2012 – furniture dimensions and space allowances (typical practice).
- NKBA Kitchen Planning Guidelines (2022), G7–G8 seating clearances – https://kb.nkba.org/uploads/2022/05/Kitchen-Planning-Guidelines.pdf
- 2010 ADA Standards §304.3 turning space, §403.5.1 clear width – https://www.access-board.gov/ada/
- Local rule: Iraqi / Kurdistan Region codes (egress, fire rating of finishes) take precedence.
- Neufert, Architects' Data, 4th ed. (Wiley-Blackwell 2012) - furniture and circulation spaces.
- 2010 ADA Standards for Accessible Design, 403.5.1 and 404.2.4.
