---
name: bathroom-design
description: Designs and builds realistic bathrooms in SketchUp to IRC/IPC fixture clearances (and ADA for accessible rooms) – wall-hung or floor WCs with concealed cistern and flush plate, vanities with vessel/undermount basins and LED mirrors, tray or walk-in showers with 8 mm glass, built-in or freestanding bathtubs, heated towel rails, full wall and floor tiling; checks clearances and shower size. Load it for any bathroom, toilet, WC, shower, bathtub, vanity or tiling request. Arabic triggers – حمام، مغسلة، مرحاض، تواليت، كرسي حمام، دوش، شاور، بانيو، حوض استحمام، سيراميك حمام، مرآة، منشفة.
---
# Bathroom design (تصميم الحمامات)

> بالعربية: هذه المهارة تبني حماماً واقعياً جداً: مرحاض معلق مع خزان مخفي ولوحة سحب، مغسلة مع وحدة ومرآة بإضاءة خلفية، دوش بزجاج 8 مم أو بانيو، منشفة كهربائية، وتبليط الجدران والأرضية، مع فحص المسافات حسب الكود الأمريكي (IRC/IPC) أو ADA لذوي الاحتياجات.

## When to use
- "Design a bathroom 2.4 × 1.8 m", "add a walk-in shower", "wall-hung toilet", "حمام ماستر"، "حمام ضيوف".
- Checking whether a WC/basin/shower fits before the walls are built.
- Accessible bathroom (elderly parents, wheelchair) → use `mode: "ada"` checks.

## Engineering standards

| Item | Value | Source |
|---|---|---|
| WC centreline to side wall / fixture | ≥ 381 mm (15 in) | IRC 2021 R307.1 & P2705.1; IPC 2021 405.3.1 |
| Clear space in front of WC | ≥ 533 mm (21 in) | IRC 2021 R307.1 & P2705.1 |
| Clear space in front of basin | ≥ 533 mm (21 in) | IRC 2021 Figure R307.1 |
| Clear space in front of shower opening | 610 mm (24 in) | IRC 2021 Figure R307.1 (commonly cited; verify in the figure) |
| Shower size | ≥ 900 sq in (0.58 m²) and ≥ 762 mm (30 in) min. dimension, finished | IRC 2021 P2708.1 |
| Wall finish in tub/shower | non-absorbent to ≥ 1829 mm (6 ft) | IRC 2021 R307.2 |
| Bathroom ceiling height | ≥ 2032 mm (6 ft 8 in) | IRC 2021 R305.1 |
| ADA WC centreline | 406–457 mm (16–18 in) from side wall | ADA 2010 604.2 |
| ADA WC clearance | 1525 mm (60 in) from side wall × 1420 mm (56 in) from rear wall | ADA 2010 604.3.1 |
| ADA seat height | 430–485 mm (17–19 in) | ADA 2010 604.4 |
| ADA grab bars | side 1065 mm (42 in), rear 915 mm (36 in), 840–915 mm high | ADA 2010 604.5, 609.4 |
| ADA lavatory rim | ≤ 865 mm (34 in) | ADA 2010 606.3 |
| ADA mirror bottom over basin | ≤ 1015 mm (40 in) | ADA 2010 603.3 |
| ADA transfer / roll-in shower | 915 × 915 mm / 760 × 1525 mm | ADA 2010 608.2.1 / 608.2.2 |
| Comfortable WC side / front | 450 mm / 700–800 mm | Typical practice |
| Vanity height / depth | 850 mm / 450–550 mm | Typical practice |
| Rain head / mixer / rail | 2100–2200 / 1000–1100 / 1100–1800 mm | Typical practice |
| Floor fall to drain | 1–2 % in the shower zone | Typical practice |

Local rule: Iraqi / Kurdistan Region codes and the plumbing engineer govern (drain diameters, venting, water heater, earthing of the heated towel rail).

## Expert design rules
- **Wet → dry from the far wall:** shower/bath at the end opposite the door, WC in the middle, vanity nearest the door (what `bathroom_room` does).
- **Concealed cistern + wall-hung WC** saves ~100 mm and makes cleaning easy; box it at 1100–1200 mm and use the top as a shelf.
- **Walk-in shower ≥ 1200 × 900** with a single fixed glass panel and linear drain feels luxurious; 900 × 900 is the minimum comfortable size.
- **Tile layout:** start full tiles at eye level and at the shower niche; vertical joints of floor and wall aligned on the feature wall; same tile on floor and shower floor (smaller format, e.g. mosaic, for the fall).
- **Ventilation:** window or extract fan in every bathroom; the false ceiling hides the duct (see gypsum-ceilings skill).
- **Duhok practice:** a floor drain in every bathroom (wet-floor cleaning), tanking 150 mm up the walls and full height in the shower; separate WC for guests (`toilet` + small `basin_vanity` 450).
- **Light:** mirror light at face level + ceiling downlights; warm 3000 K; IP-rated fittings in the shower zone.

### Layout by room size (rule of thumb)
| Inside room (mm) | Layout | Fixtures |
|---|---|---|
| 900 × 1500 guest WC | WC on the far wall, hand basin on the side | `toilet` wall-hung + `basin_vanity` width 450 depth 350 |
| 1500 × 2100 | in-line: shower 900 at the end, WC, vanity 600 | `bathroom_room` `room: [2100, 1500]`, `shower_size: [800, 900]` (check P2708.1) |
| 1800–2000 × 2400–2700 | in-line on the long wall (default `bathroom_room`) | shower 900–1200, WC, vanity 800–1000 |
| 2200 × 2800 | bath across the end wall + separate shower or shower over bath | `wet: "bathtub"`, glass screen |
| ≥ 3000 × 3500 master | walk-in shower 1600 × 900, freestanding tub in front of the window, double vanity 1600 | separate WC niche with door if possible |
| Accessible | 1525 mm turning circle, roll-in shower 760 × 1525, WC centreline 406–457 from the wall | `mode: "ada"` checks; grab bars via `generic_box` |

### Heights at a glance (typical practice)
| Element | Height above FFL |
|---|---|
| WC seat | 400–420 (ADA 430–485) |
| Flush plate centre | 1000–1050 |
| Basin top | 850 (ADA ≤ 865 rim) |
| Mirror bottom | 1000–1100 (ADA ≤ 1015 reflecting surface) |
| Shower mixer | 1000–1100 |
| Rain head underside | 2100–2200 |
| Towel rail bottom | 300 (ladder) / 1100 (bar) |
| Shower niche | 1000–1200, 300–600 wide, 100 deep |

### Palettes (material keys)
| Style | Walls | Feature wall | Floor | Vanity / metal |
|---|---|---|---|---|
| Spa white | `ceramic_wall_white` | `marble_carrara` | `porcelain_grey_600` | `oak` + `chrome` |
| Warm travertine | `stone_travertine` | `stone_travertine` | `marble_beige` | `walnut` + `brass_brushed` |
| Modern dark | `porcelain_grey_600` | `marble_nero` | `porcelain_grey_600` | `mdf_lacquer_navy` + `steel_black` |
| Terrazzo Japandi | `plaster_white` (wainscot 1200) | `terrazzo` | `terrazzo` | `oak_light` + `steel_black` |

## Builders and calculators

Whole room (origin = inside SW corner of plastered walls, door on the south wall):
```json
{"tool": "build", "builder": "bathroom_room", "params": {"room": [2700, 1900], "wet": "shower", "shower_size": [900, 900],
  "shower_base": "linear_drain", "toilet_type": "wall_hung", "door_offset": 150, "door_width": 800,
  "tile_height": 2400, "wall_tile": "ceramic_wall_white", "feature_tile": "marble_carrara",
  "floor_tile": "porcelain_grey_600", "metal_material": "brass_brushed", "vanity_front": "walnut"}}
```
Single fixtures (origin = wall face, fixture projects +Y; rotate 180 for a north wall):
```json
{"tool": "build", "builder": "toilet", "params": {"origin": [1340, 1890, 0], "rotation": 180, "type": "wall_hung", "seat_height": 420, "flush_plate_material": "chrome"}}
{"tool": "build", "builder": "basin_vanity", "params": {"origin": [450, 1890, 0], "rotation": 180, "width": 800, "basin": "vessel", "faucet": "wall", "counter_material": "marble_carrara", "front_material": "oak"}}
{"tool": "build", "builder": "shower", "params": {"origin": [2690, 1890, 0], "rotation": 180, "width": 1200, "depth": 900, "base": "linear_drain", "enclosure": "walk_in", "metal_material": "steel_black", "head": "ceiling_rain"}}
{"tool": "build", "builder": "bathtub", "params": {"origin": [0, 0, 0], "type": "freestanding", "length": 1700, "width": 800}}
{"tool": "build", "builder": "towel_rail", "params": {"origin": [2300, 10, 0], "type": "ladder", "width": 500, "height": 1200}}
```
Calculators:
```json
{"tool": "calculate", "calculator": "bathroom_clearance_check", "params": {"mode": "irc", "wc_to_side_left": 450, "wc_to_side_right": 450, "wc_front_clear": 700, "basin_front_clear": 700, "shower_size": [900, 900], "shower_front_clear": 800}}
{"tool": "calculate", "calculator": "bathroom_clearance_check", "params": {"mode": "ada", "wc_to_side_left": 450, "wc_to_side_right": 1100, "wc_front_clear": 800, "wc_seat_height": 450, "basin_rim_height": 850, "shower_size": [915, 915], "room_size": [2600, 2200]}}
{"tool": "calculate", "calculator": "tile_quantities", "params": {"area_m2": 18.5, "deduct_m2": 1.7, "tile": [300, 600], "joint": 2, "pattern": "straight"}}
```

### Worked example – master bathroom 3000 × 2200 with bath
```json
{"tool": "calculate", "calculator": "bathroom_clearance_check",
 "params": {"mode": "irc", "wc_to_side_left": 500, "wc_to_side_right": 450, "wc_front_clear": 800,
            "basin_front_clear": 900, "shower_size": [1200, 900], "shower_front_clear": 900}}
```
```json
{"tool": "build", "builder": "bathroom_room",
 "params": {"room": [3000, 2200], "wet": "bathtub", "toilet_type": "wall_hung", "vanity_width": 0,
            "wall_tile": "stone_travertine", "feature_tile": "stone_travertine", "floor_tile": "marble_beige",
            "metal_material": "brass_brushed", "vanity_front": "walnut", "tile_height": 2600}}
```
Result: bath 1680 on the north wall, WC 450 mm from the bath, clear 1440 mm in front of the WC; the
fixture wall is full, so the builder puts the vanity on the west wall and says so in a warning.
Then the ceiling (moisture-resistant board):
```json
{"tool": "build", "builder": "gypsum_ceiling",
 "params": {"points": [[0, 0], [3000, 0], [3000, 2200], [0, 2200]], "style": "flat", "field_height": 2600,
            "slab_height": 3000, "downlight_spacing": 900}}
```

## Procedure
1. Confirm inside size (plastered), door position and swing, window, ceiling height, where the soil stack is (the WC goes near it).
2. Run `bathroom_clearance_check` with the intended positions (IRC; ADA if accessible).
3. Build `bathroom_room` (or individual fixtures for irregular rooms). Read all warnings back.
4. Add the false ceiling (`gypsum_ceiling`, style `flat` or `cove`, moisture-resistant board) and lights.
5. Tile quantities: walls = perimeter × tile height − openings; floor via `floor_finish` note or `tile_quantities`.
6. `capture_view` from the door at 1600 mm eye height and a plan view.

## Realism checklist
- Tiles stop under the ceiling or at a clean line; feature wall in a different stone behind the WC/vanity.
- Concealed-cistern boxing with a stone shelf; flush plate centred over the WC at ~1000 mm.
- Glass 8 mm with thin metal profiles; stabiliser bar; linear drain grate along the back wall.
- Mirror floating 25 mm off the wall with warm LED glow; basin waste and taps in one metal finish.
- Towel rail near the shower exit; soft-close seat; vessel basin with click-clack waste.

## Verify
- Clearances table from `bathroom_clearance_check` all `ok`.
- WC centre ≥ 381 mm (prefer 450) from glass and vanity; 533 mm (prefer 700+) in front.
- Shower ≥ 762 mm and 900 sq in finished; door swing does not hit the WC.
- `quantities` by tag `I02-Bathroom`.

## Common mistakes
- Measuring clearances to the wall instead of the finished tile face.
- Shower door opening onto the WC; glass panel blocking the entry (< 600 mm opening).
- Mirror too high or narrower than the basin zone; no light at the mirror.
- No fall to the drain, no tanking; ordinary gypsum board in the ceiling of a wet room.
- Vanity drawers clashing with the door swing.

## Sources
- IRC 2021 §R305.1, §R307.1–R307.2, Figure R307.1 – https://codes.iccsafe.org/content/IRC2021P2/chapter-3-building-planning
- IRC 2021 §P2705.1 (WC clearances), §P2708.1 (shower size) – https://codes.iccsafe.org/content/IRC2021P2/chapter-27-plumbing-fixtures (summaries checked at https://www.jaspector.com/codes/irc-2021/ch27-plumbing-fixtures/water-closet-clearance-code/ and https://www.jaspector.com/codes/irc-2021/ch27-plumbing-fixtures/minimum-shower-size-code/)
- IPC 2021 §405.3.1 – https://codes.iccsafe.org/content/IPC2021P2/chapter-4-fixtures-faucets-and-fixture-fittings
- 2010 ADA Standards, Chapter 6 (§§603–609) – https://www.access-board.gov/ada/chapter/ch06/
- Neufert, *Architects' Data*, 4th ed. (2012) – bathroom space allowances (typical practice).
- Local rule: Iraqi / Kurdistan Region codes and the plumbing engineer take precedence.
