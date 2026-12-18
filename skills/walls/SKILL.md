---
name: walls
description: Builds realistic layered walls in SketchUp to engineering practice - 200 mm concrete-block external walls (150/100 partitions), cement plaster outside, gypsum plaster inside, optional external insulation and Duhok/Mosul limestone or travertine cladding with real joints, mitred corners, openings cut with concrete lintels (150 mm bearing), plaster reveal returns and marble sills, gypsum partitions and roof parapets with sloped copings; plus U-value and block/plaster quantity calculators. Load it for any wall, room enclosure, building perimeter, parapet, partition, blockwork or plaster question. Triggers - wall, walls, blockwork, masonry, plaster, render, insulation, U-value, parapet, partition, جدار، حائط، حيطان، بلوك، طابوق، لياسة، لبخ، عزل حراري، ستارة السطح، قاطع، جبس بورد.
---
# Walls (الجدران والحيطان)

> بالعربية: بناء جدران واقعية بطبقاتها الحقيقية: بلوك 200 مم، لياسة إسمنتية من الخارج 20 مم وجبسية من الداخل
> 15 مم، عزل حراري وتكسية حجر (فرشي دهوك/الموصل أو ترافرتين) مع فواصل حقيقية، زوايا نظيفة، فتحات مع أعتاب
> خرسانية وتلبيس الأكتاف وعتبات رخام، وحساب معامل الانتقال الحراري U وكميات البلوك واللياسة.

## When to use
- The user draws a plan, a room, a building perimeter, a garden/boundary wall, a parapet or a partition.
- Any time doors/windows must sit in a wall: build the wall with `openings` and the wall builder inserts them,
  cuts the holes, adds lintels, reveals and sills (see the **doors-windows** skill for the opening types).
- Questions on wall build-ups, thermal insulation, U-values, block counts, plaster areas, cement bags.
- Stone facades: use `exterior_finish: "stone"` here, then the **facades-exterior** skill for cornices,
  surrounds and balconies.

## Engineering standards
Local Iraqi / Kurdistan Region codes and the structural engineer's drawings always govern; the values below are
references and typical practice for defaults.

### Typical wall build-ups (Duhok / KRG practice)
| Element | Build-up (outside → inside) | Finished thickness | Source |
|---|---|---|---|
| External wall, plastered | 20 cement plaster + 200 hollow block + 15 gypsum plaster | 235 mm | typical local practice |
| External wall, stone | 30 limestone + 20 mortar bed + 200 block + 15 plaster | 265 mm | typical local practice |
| External wall, insulated + stone | 30 stone + 20 bed + 50 XPS/rock wool + 200 block + 15 plaster | 315 mm | typical practice (ETICS / ventilated stone) |
| Internal wall | 15 + 150 block + 15 | 180 mm | typical local practice |
| Light partition | 15 + 100 block + 15 | 130 mm | typical local practice |
| Drywall partition | 12.5 board + 75 C-stud (rock wool) + 12.5 board | 100 mm | typical drywall practice |
| Parapet | 200 block plastered both sides + 50 coping | 1000–1100 to top | guard refs below |

### Block, plaster, lintels
| Item | Value | Source |
|---|---|---|
| Concrete block face size | 400 × 200 mm, thickness 100 / 150 / 200 | typical local market |
| Bed and head joints | 10 mm | typical practice |
| Blocks per m² (400×200 + 10 mm joints) | 1 / (0.41 × 0.21) = **11.6 /m²** (+5 % waste) | arithmetic |
| External cement plaster | 20 mm in two coats (1:3 / 1:4) | typical practice |
| Internal plaster | 12–15 mm gypsum or cement + skim, painted | typical practice |
| Lintel over every opening in blockwork | RC, one course deep (200 mm), full core width | typical practice; size by structural engineer |
| Lintel bearing | **≥ 150 mm each side** | rule of thumb (structural engineer confirms) |
| Openings closer than ~200 mm | one continuous lintel (the builder merges them) | typical practice |
| Opening head close to slab/beam (< lintel + 100 mm) | lintel runs to the soffit; the beam acts as lintel | typical practice |

### Guards (parapets on accessible roofs, balconies)
| Item | Value | Source |
|---|---|---|
| Guard height, dwellings | ≥ 36 in (914 mm) | IRC 2021 §R312.1.2 |
| Guard height, other buildings | ≥ 42 in (1067 mm) | IBC 2021 §1015.3 |
| Openings in guards | a 4 in (102 mm) sphere must not pass | IRC 2021 §R312.1.3 |
| Design default here | 1100 mm to top of coping | typical practice (above both) |

### Thermal (U-value)
U = 1 / (Rsi + Σ d/λ + Rse), Rsi = 0.13, Rse = 0.04 m²K/W for walls (horizontal heat flow) — *ISO 6946:2017*.
Typical design conductivities (ISO 10456 material classes; the manufacturer's declared value governs):

| Material | λ W/(m·K) or R | Note |
|---|---|---|
| Cement/sand plaster ~1800 kg/m³ | 1.00 | |
| Gypsum plaster ~1000 kg/m³ | 0.40 | |
| Reinforced concrete (columns, beams, lintels) | 2.30 | thermal bridge! |
| Solid dense block ~2000 kg/m³ | 1.35 | |
| 200 mm hollow concrete block | R ≈ 0.20 m²K/W (0.18–0.25) | manufacturer data governs |
| Limestone soft / hard | 1.10 / 1.70 | |
| Marble / granite | 3.50 / 2.80 | |
| XPS / EPS / mineral wool | 0.034 / 0.038 / 0.036 | declared values vary 0.030–0.040 |

Results with these defaults (calculator `wall_u_value`): plastered 200 hollow block **U ≈ 2.3 W/m²K**;
+50 mm XPS **≈ 0.53**; +75 mm **≈ 0.39**.

## Expert design rules
- **Exterior is on the RIGHT** of the start→end direction. Draw building perimeters **counter-clockwise** seen
  from above and every layer, sill and reveal comes out on the correct side.
- Use `location_line` deliberately: `core_center` for structural grids (block centred on axes),
  `interior_face` when the client gives clear room sizes (`room_walls` does this for you), `exterior_face`
  when matching a site boundary.
- Duhok climate: summers 40–45 °C, cold wet winters. Put insulation **outside** the block (ETICS or behind
  ventilated stone) so the block mass stays inside the thermal envelope; insulate columns and beams too or
  they become cold/hot stripes (thermal bridges) that show as mould lines inside.
- Keep openings ≥ 400–600 mm from wall ends and corners (piers carry the lintel bearings and resist the
  corner stresses); the builder refuses openings that run past the wall and warns if the bearing is short.
- Align window and door **heads** on each floor (typically 2100–2200 mm above FFL) so one lintel course runs
  through; choose the stone course height so sills and heads fall on joints (300 mm courses: sill 900, head 2100).
- Parapets: coping overhangs 30–50 mm each side with drips and falls **toward the roof**, so dirty water never
  runs down the facade.
- Partitions in wet rooms: block, not drywall (or moisture-resistant board with a waterproofing upstand).
- A free-standing compound (boundary) wall needs piers or a structural design; do not draw a 3 m high
  200 mm block wall without them (structural engineer).

## Builders and calculators
All lengths in mm. Openings are listed per wall: `offset` = distance from the wall START along the location
line to the LEFT edge of the finished opening; `sill` above the wall base.

### One wall with openings
```json
{"tool": "build", "builder": "wall",
 "params": {"name": "S1", "start": [0, 0], "end": [9000, 0], "height": 3200, "base_z": 0,
            "thickness": 200, "core_material": "block_concrete",
            "exterior_finish": "stone", "exterior_material": "stone_limestone",
            "stone_course": 300, "stone_length": 600, "stone_pattern": "running",
            "insulation_thickness": 50, "interior_finish": "plaster", "location_line": "core_center",
            "openings": [
              {"type": "window", "name": "W1", "offset": 900,  "width": 1500, "height": 1500, "sill": 900,
               "style": "casement", "sashes": 2, "frame_material": "aluminium_dark", "grille": true},
              {"type": "door",   "name": "D1", "offset": 3600, "width": 1200, "height": 2600, "style": "pivot"},
              {"type": "window", "name": "W2", "offset": 6300, "width": 1500, "height": 1500, "sill": 900,
               "style": "sliding", "shutter": "roller"}]}}
```
Returns `data.segments[0].exterior_face` (use it to place facade elements) and `openings` with heads.

### A building perimeter with mitred corners
```json
{"tool": "build", "builder": "wall_run",
 "params": {"name": "GF", "points": [[0, 0], [12000, 0], [12000, 9000], [0, 9000]], "closed": true,
            "height": 3200, "exterior_finish": "plaster",
            "openings": [
              {"segment": 0, "type": "door", "offset": 5400, "width": 1000, "height": 2200, "style": "panel6"},
              {"segment": 1, "type": "window", "offset": 2000, "width": 1200, "height": 1500, "sill": 900},
              {"segment": 2, "type": "window", "offset": 1500, "width": 2400, "height": 2100, "sill": 100,
               "style": "sliding", "panels": 2}]}}
```

### A room from its clear interior size
```json
{"tool": "build", "builder": "room_walls",
 "params": {"name": "Bedroom 1", "origin": [0, 0, 0], "length": 4200, "width": 3600, "height": 3000,
            "thickness": 200,
            "sides": {"south": [{"type": "door", "offset": 300, "width": 1000, "style": "flush", "grooves": 3}],
                      "east":  [{"type": "window", "offset": 1050, "width": 1500, "height": 1400, "sill": 900}]}}}
```
South/north offsets are measured from the WEST end, east/west offsets from the SOUTH end of the interior face.

### Partition and parapet
```json
{"tool": "build", "builder": "partition",
 "params": {"start": [4200, 0], "end": [4200, 3600], "system": "gypsum_75", "height": 3000,
            "openings": [{"type": "door", "offset": 400, "width": 800, "style": "flush"}]}}
```
```json
{"tool": "build", "builder": "parapet_wall",
 "params": {"points": [[0, 0], [12000, 0], [12000, 9000], [0, 9000]], "closed": true, "z": 6600,
            "height": 1100, "thickness": 200, "coping_material": "stone_limestone", "coping_overhang": 40}}
```

### Calculators
```json
{"tool": "calculate", "calculator": "wall_u_value",
 "params": {"layers": [{"material": "limestone_soft", "thickness": 30}, {"material": "mortar_bed", "thickness": 20},
                       {"material": "xps", "thickness": 50}, {"material": "block_hollow_200", "thickness": 200},
                       {"material": "gypsum_plaster", "thickness": 15}], "target_u": 0.6}}
```
```json
{"tool": "calculate", "calculator": "masonry_quantities",
 "params": {"length": 9000, "height": 3200, "thickness": 200,
            "openings": [[1500, 1500], [1200, 2600], [1500, 1500]], "plaster_sides": 2, "plaster_thickness": 20}}
```
`masonry_quantities` gives net m², lintel face, blocks (with waste), mortar m³, lintels, plaster m² including
reveals and cement bags (rule-of-thumb mixes). Cross-check with `qto_blockwork` (quantity-takeoff skill).

## Procedure
1. `setup_project` (mm, tags, Duhok sun) if the model is new.
2. Agree the build-up with the user (plaster / stone / insulated). Run `wall_u_value` for external walls and
   report U; suggest insulation if U > ~0.6 W/m²K.
3. Draw the ground-floor perimeter with `wall_run` (counter-clockwise, `closed: true`), then interior walls with
   `wall` (150) or `partition`. Put all doors/windows in `openings` with aligned heads.
4. Upper floors: same `points`, `base_z` = floor level (e.g. 3300), `height` = storey height minus slab.
5. Roof: `parapet_wall` on the slab edge line.
6. Facade decoration and balconies: **facades-exterior** skill, using each segment's `exterior_face`.
7. `masonry_quantities` per wall type for the BOQ; read the builder notes/warnings back to the user.

## Realism checklist
- Separate layers (core, plasters, insulation, stone, mortar bed) as named sub-groups with their own materials:
  section cuts show a true build-up.
- Reveals lined with plaster/stone returns, split at the frame line (outside material / inside plaster).
- Lintels one course deep inside the block core, hidden under the plaster but there for quantities and sections.
- Marble sills (30 mm) with 40 mm projection, fall and drip groove; interior window boards with 20 mm nosing.
- Stone cladding with real 6 mm joints showing the mortar bed; full panels are components (light model).
- Corners mitred layer by layer — plaster wraps the corner, no overlapping or z-fighting faces.
- Paint interior faces with `set_material` (paint_warm_white, paint_greige ...) if the user picks a colour.

## Verify
- `capture_view` iso + front elevation; turn on shadows (`set_shadows`, Duhok, 21 June 15:00) to read reveals.
- `list_entities` / bounds: wall length = start→end distance; finished thickness = `data.total_thickness`.
- `quantities` by tag `A02-Walls` and by material (block, plaster) vs. `masonry_quantities`.
- Section: a section plane through a window must show plaster – block – plaster, lintel above, sill below.

## Corners and junctions
Walls built one by one meet by themselves (`join: true`, the default): mitred layers at corners, T-junctions stop at the finished
face, free ends get plaster, so the grey block core never shows. The wall built first is refilled in place and keeps its id. A wall
that was moved or edited by hand is left alone; the new wall then runs past the corner. For a whole room `room_walls` is still the
shortest way.

## Common mistakes
- Drawing a perimeter clockwise: the "exterior" plaster and sills end up inside. Reverse the points.
- Giving `offset` from the exterior corner while `location_line` is `core_center`: offsets are along the
  location line from the start point.
- Openings at wall ends with no room for lintel bearing (warning) or past the end (error).
- Forgetting that upper-floor walls start at `base_z` = FFL of that floor.
- Using drywall in bathrooms or for external walls.
- Treating the U-value calculator as a code check: Iraqi/KRG energy requirements and product data govern.

## Sources
- IRC 2021 Chapter 3 (R303.1, R310, R311.2, R312) – https://codes.iccsafe.org/content/IRC2021P2/chapter-3-building-planning
- IBC 2021 §1015.3 guard height 42 in (1067 mm) – as adopted e.g. in WAC 51-50-1015:
  https://lawfilesext.leg.wa.gov/Law/WACArchive/2024/htm/WAC%20%2051%20-%2050%20%20CHAPTER/WAC%20%2051%20-%2050%20-1015.htm
- IRC 2021 R312.1.2 / R312.1.3 summary – https://www.jaspector.com/codes/irc-2021/ch03-building-planning/guard-height-baluster-spacing/
- ISO 6946:2017 Building components – thermal resistance and transmittance – https://www.iso.org/standard/65708.html
- ISO 10456:2007 Building materials – tabulated design values – https://www.iso.org/standard/40966.html
- CIBSE Guide A: Environmental design (2015), section 3 (thermal properties of building structures)
- Neufert, *Architects' Data*, 4th ed. (Wiley-Blackwell, 2012) – wall and opening dimensions
- Block size, plaster thickness, lintel bearing, mixes: typical practice / rule of thumb, not code values.
