---
name: kitchen-design
description: Designs and builds realistic fitted kitchens in SketchUp to NKBA planning guidelines – straight, L, U, galley and island layouts with plinths, 19 mm carcasses and fronts, handles, quartz/granite/marble worktops, undermount sink and faucet, gas or induction hob, built-in oven and microwave towers, dishwasher, French-door fridge, wall units with LED strip and chimney/box/integrated hoods; checks work triangle, landing areas and aisles. Load it whenever the user asks for a kitchen, kitchen cabinets, island, worktop/countertop, appliances or a kitchen layout. Arabic triggers – مطبخ، كاونتر، خزائن، خزائن مطبخ، جزيرة مطبخ، رخامة المطبخ، مجلى، طباخ، شفاط، ثلاجة، فرن، ديكور مطبخ. Also: Design DNA from reference images (kitchen / Design DNA).
---
# Kitchen design (تصميم المطبخ)

> بالعربية: هذه المهارة تصمم وتبني مطبخاً واقعياً جداً في سكتش أب حسب إرشادات NKBA: قواعد (بلنث) وخزائن 18–19 مم وأبواب بفواصل 3 مم ومقابض ورخامة كوارتز/غرانيت مع بروز وظهر (باك سبلاش) ومجلى وحنفية وطباخ غاز أو كهربائي وفرن وثلاجة وشفاط، مع فحص مثلث العمل ومساحات الوضع والممرات.

## When to use
- "Design / build a kitchen", "add kitchen cabinets", "L-shaped kitchen with island", "مطبخ على شكل L"، "خزائن مطبخ".
- Checking an existing kitchen plan (triangle, aisles, landing areas) before modelling.
- Single appliances (fridge, oven, hob, hood, sink) for an existing kitchen.

## Engineering standards

| Item | Value | Source |
|---|---|---|
| Work triangle, each leg | 1219–2743 mm (4–9 ft) | NKBA Guideline 3 |
| Work triangle, total | ≤ 7925 mm (26 ft); no leg crossed by an island > 305 mm (12 in) | NKBA Guideline 3 |
| Work aisle | ≥ 1067 mm (42 in) one cook, ≥ 1219 mm (48 in) two cooks | NKBA Guideline 6 |
| U-kitchen opposing arms | ≥ 1524 mm (60 in) | NKBA Guideline 6 |
| Walkway | ≥ 915 mm (36 in) | NKBA Guideline 8 |
| Traffic behind seated diner | 915 mm to edge past, 1118 mm (44 in) to walk past | NKBA Guideline 7 |
| Seating knee space at 36 in counter | 610 wide × 381 deep (24 × 15 in) | NKBA Guideline 9 |
| Sink landing | 610 mm (24 in) one side + 457 mm (18 in) other side | NKBA Guideline 11 |
| Prep area | 914 × 610 mm (36 × 24 in) continuous, next to a sink | NKBA Guideline 12 |
| Dishwasher | edge within 914 mm (36 in) of the sink | NKBA Guideline 13 |
| Fridge landing | 381 mm (15 in) on the handle side (or across ≤ 48 in) | NKBA Guideline 16 |
| Cooktop landing | 305 mm (12 in) one side + 381 mm (15 in) other side | NKBA Guideline 17 |
| Cooktop to protected surface above | ≥ 610 mm (24 in); hood per manufacturer | NKBA Guideline 18 |
| Microwave bottom | ≤ 1372 mm (54 in) above floor | NKBA Guideline 21 |
| Oven / microwave landing | 381 mm (15 in) beside or above | NKBA Guidelines 22–23 |
| Shared landing areas | longer one + 305 mm (12 in) | NKBA Guideline 24 |
| Total countertop frontage | ≥ 4013 mm (158 in), 610 deep, 381 clear above | NKBA Guideline 25 |
| Worktop height | 900 mm (EU/Middle-East typical; NKBA range 28–45 in) | Typical practice |
| Base carcass | 720 high, 560–580 deep; plinth 100–150, recessed 50–75 mm | Typical practice (EU 600 system) |
| Wall units | bottom 500–600 above worktop (NKBA min 15 in / 381); 300–350 deep | Typical practice / NKBA 25 |
| Hood above hob | gas 650–750 mm, induction 550–700 mm | Hood manufacturer instructions (typical) |

Local rule: Iraqi / Kurdistan Region codes and the gas/electrical installer's rules take precedence (gas hobs: flexible hose, shut-off valve within reach, ventilation).

## Expert design rules
- **Zone first, triangle second.** Cold (fridge/pantry) → prep → wet (sink/DW) → prep → hot (hob/oven). Put the main prep counter (≥ 900 mm) between sink and hob.
- **Sink under the window** when possible (`wall_skip` the window span so no wall unit is drawn there).
- **Tall units at the ends** of runs, never in the middle of a worktop; fridge with its hinge against the wall.
- **Blind corners:** one run goes into the corner (corner unit 1000–1200 wide with ~450 door), the other butts against it with a 50 mm filler so doors/handles clear — `kitchen_layout` does this automatically.
- **Island:** ≥ 1067 mm all round (1200 preferred in Duhok family kitchens where 2+ people cook), 400 mm seating overhang, 600 mm per stool, pendants 750 mm above the worktop.
- **Proportions:** 1 plinth line, 1 worktop line, 1 wall-unit underside line and 1 top line across the whole kitchen; tall units align with wall-unit tops (`tall_top = worktop + wall_gap + wall_height`).
- **Gas hob in Kurdistan:** the common case; keep ≥ 300 mm from a tall unit side and from a window with curtains.
- **Storage rule of thumb:** a 3–4 m kitchen needs ≥ 2 drawer stacks; put cutlery drawer next to the dishwasher.

### Layout by room size (rule of thumb)
| Inside room (m) | Best layout | Typical modules | Notes |
|---|---|---|---|
| 1.8–2.4 wide, any length | `straight` | fridge_tower 600, drawer 600, sink 800, dishwasher 450–600, cooktop 600, drawer 400 | run ≥ 3.0 m for a usable triangle; door at one end |
| 2.4–2.8 wide | `galley` | A: sink + DW + drawers; C: tall units + cooktop | aisle ≥ 1067 (one cook), 1219 (two); dead-end galleys feel cramped below 2.4 m |
| 2.8–3.6 × 3.2–4.0 | `l` | A: drawer, sink, DW (window wall); B: drawer, cooktop 900, drawer, fridge tower | the classic Duhok apartment kitchen |
| ≥ 4.8 × ≥ 4.0 | `l` + island | island 1800–2400 × ~1050 with 400 overhang | width ≈ 625 + island + 2 × 1067; 1200 aisles preferred |
| ≥ 3.6 deep, ≥ 3.0 wide | `u` | B and C start with a 50 mm filler after the blind corner | ≥ 1524 mm between opposite arms (NKBA G6) |
| Villa / open plan | `l` or `u` + island + separate "dirty kitchen" | gas range and heavy cooking in the back kitchen | common in Kurdistan villas – show kitchen + service kitchen |

### Lighting (rule of thumb)
- Task light on every worktop: LED strip under wall units (built automatically, `led_strip: true`).
- General: downlights at 900–1200 mm spacing, 400–600 mm from the wall-unit fronts so the cook does not stand in their own shadow; 300–500 lux on worktops is common practice (check with the lighting calculator of the lighting skill if present).
- Island: 2–3 pendants, 750 mm above the worktop, 600–800 mm apart.

### Material palettes (material keys)
| Style | Fronts | Worktop / splash | Handles | Accent |
|---|---|---|---|---|
| Warm minimal | `oak_light` or `mdf_lacquer_white` | `quartz_white` | `handleless` | `aluminium_dark` grooves |
| Modern classic | `mdf_lacquer_navy` or `mdf_lacquer_sage` | `marble_carrara` full splash | `bar` + `brass_brushed` | brass pendants |
| Japandi | `oak` | `terrazzo` / `quartz_white` | `knob`, handle_material `walnut` | `paint_greige` walls |
| Dark luxury | `walnut` | `granite_black` or `marble_nero` | `bar` `steel_black` | black appliances (`appliance_finish: black`) |
| Practical Duhok family | `mdf_lacquer_white` | `granite_black` (hard-wearing) | `bar` `stainless` | `ceramic_wall_white` splash |

## Builders and calculators

`kitchen_run` – one straight run (origin = back-left corner on the wall face; modules along +X; fronts face +Y):
```json
{"tool": "build", "builder": "kitchen_run", "params": {
  "origin": [0, 0, 0], "rotation": 0,
  "modules": ["fridge_tower:600", "drawer:600", "sink:800", "dishwasher:600", "base:400", "cooktop:600", "drawer:600"],
  "counter_material": "quartz_white", "front_material": "mdf_lacquer_sage", "handle": "bar", "handle_material": "brass_brushed",
  "cooktop_type": "gas", "hood": "chimney", "backsplash": "full", "backsplash_material": "marble_carrara",
  "wall_gap": 550, "wall_height": 720, "ceiling_height": 2800, "wall_skip": [[1200, 2000]]}}
```
Module types: `base drawer sink cooktop dishwasher corner filler void oven_tower fridge_tower tall fridge`. Objects allow extras: `{"type":"cooktop","width":900,"oven":true}`, `{"type":"dishwasher","panel":false}` (stainless front), `{"type":"corner","width":1100,"blind":"start"}`, `{"type":"oven_tower","oven_z":850}`.
Rotation: 0 = wall on the south side; 180 = north wall (origin at the east end); 90 = east wall; −90 = west wall.

`kitchen_layout` – a whole kitchen in a rectangular room (origin = inside SW corner):
```json
{"tool": "build", "builder": "kitchen_layout", "params": {
  "room": [4000, 3200], "shape": "l",
  "run_a": ["drawer:600", "sink:800", "dishwasher:600"],
  "run_b": ["drawer:400", "cooktop:900", "drawer:500", "fridge_tower:600"],
  "corner_width": 1100, "island": false, "counter_material": "granite_black"}}
```
Shapes: `straight` (A on south wall), `l` (A south ending in SE corner + B east), `u` (+ C north from NE corner), `galley` (A south + C north). Add `"island": true, "island_length": 2400` for an island.

`kitchen_island`, `kitchen_appliance`:
```json
{"tool": "build", "builder": "kitchen_island", "params": {"origin": [2000, 2300, 0], "length": 2400, "seat_overhang": 400,
  "waterfall": true, "counter_material": "marble_carrara", "stool_material": "leather_cognac", "pendants": true}}
{"tool": "build", "builder": "kitchen_appliance", "params": {"type": "fridge", "origin": [0, 0, 0], "width": 900, "finish": "stainless"}}
```

Calculators:
```json
{"tool": "calculate", "calculator": "kitchen_work_triangle", "params": {"sink": [1900, 600], "cooktop": [3400, 1500], "fridge": [3400, 2750], "aisle_width": 1200, "cooks": 2}}
{"tool": "calculate", "calculator": "kitchen_layout_check", "params": {"modules": ["drawer:600","sink:800","dishwasher:600","base:600","cooktop:600","drawer:600"], "wall_gap": 550, "hood_height": 700, "cooktop_type": "gas", "other_runs_frontage": 1500}}
{"tool": "calculate", "calculator": "furniture_clearances", "params": {"values": {"kitchen_island_aisle": 1100}}}
```

### Worked example – 5.0 × 4.2 m open kitchen with island, two cooks
```json
{"tool": "build", "builder": "kitchen_layout",
 "params": {"room": [5000, 4200], "shape": "l", "island": true, "island_length": 2200,
            "run_a": ["base:600", "drawer:600", "dishwasher:600", "sink:800", "drawer:600"],
            "run_b": ["drawer:400", "cooktop:900", "drawer:600", "fridge_tower:600"],
            "front_material": "oak", "counter_material": "quartz_white", "handle": "handleless",
            "backsplash": "full", "hood": "integrated", "ceiling_height": 2750}}
```
The builder runs `kitchen_work_triangle` itself and reports: legs 1749 / 1350 / 2704 mm, total 5803 mm – inside
NKBA G3; island side aisles 1100 mm – OK. Putting the sink next to the corner keeps the fridge–sink leg under
2743 mm. Read back every warning, e.g. "Island side aisle 900 mm < 1067 mm (NKBA Guideline 6)" → shorten the
island (room width needs ≈ 625 + island + 2 × 1067 mm).

## Procedure
1. Get the room: inside size, window and door positions, ceiling height, gas/water/drain points. Ask the user for missing ones (number of cooks, island wanted, style).
2. Choose the shape from the room: < 2.4 m wide → straight or galley; 2.4–3.5 m → L; ≥ 3.6 m deep → L + island or U (check 1524 mm between U arms).
3. Draft module lists in 50 mm steps (300–1200 widths) and run `kitchen_layout_check` per run, then `kitchen_work_triangle`. Fix failures before modelling.
4. Build with `kitchen_layout` (or several `kitchen_run` calls for odd rooms, using `counter_from`/`wall_from` at corners and `end_panels: none` between walls).
5. Add island, then floor (`floor_finish`), ceiling (`gypsum_ceiling` with LED cove) and lighting.
6. Read the builder warnings back to the user, in Arabic, with the guideline number.

## Realism checklist
- Plinth recessed 60 mm with a dark seal line; fronts 19 mm with 3 mm reveals; worktop 30 mm with 25 mm overhang.
- End panels at exposed ends; 50 mm fillers at blind corners and next to walls.
- Handles consistent (one family, one finish); bar handles horizontal on drawers, vertical on doors.
- Backsplash: 100 mm upstand for granite, full-height stone or tile for quartz/marble; behind a chimney hood, up to the hood.
- LED strip under every wall unit; pendants over islands; a few accessories (bowl, cutting board) via `generic_box` if wanted.
- Appliances with detail: oven window and display, hob burners and grates or induction zones, fridge handles and dispenser.

## Verify
- `capture_view` from the entrance at eye level (1600 mm) and a top view; check reveals and corner joints.
- `kitchen_work_triangle` total and each leg; aisles with `furniture_clearances` (`kitchen_island_aisle`).
- `quantities` by tag `I01-Kitchen` for worktop area (m²) and running metres of base/wall units.

Finish the kitchen for the render with `styling_props` set `kitchen_counter` (board, fruit bowl, kettle, canisters, plant) and `chair` style `bar_stool` at the island (`photoreal-modeling`).

## Common mistakes
- Forgetting the 25 mm worktop overhang and the toe-kick → kitchen looks like boxes.
- Corner doors clashing (no filler) or two runs both entering the corner.
- Wall units directly above the hob, or the hood lower than 650 mm over a gas hob.
- Fridge door opening against a wall without a 50 mm filler.
- Island too close: < 1067 mm aisle; stools with < 381 mm knee overhang.
- Hob next to a tall unit or a window with curtains.

For a detailed modern kitchen (handleless, tall bank, island hood, back kitchen) use `modern-kitchen`; for colours use `interior-color-design`.

## Design DNA: kitchens from reference images
**When:** designing a kitchen "like this image" or in the style of a kitchens project. Read the project's `analysis/<project>/design_dna.json` (shared patterns) and the style file `styles/<style_key>.json` first; open the per-image `analysis/<project>/<image>.json` for exact values.

**Honesty rule (mandatory).** Every value taken from a reference image is tagged **[visible]**, **[inferred]** (give the evidence) or **[assumed]** (give the standard). Sizes read from an image carry ±15-20 % unless the user gave a real dimension, which always wins. Never present an assumption as a fact; say it to the user.

**Rules**
1. Dimensions not visible in an image are standards, tagged [assumed]: worktop 900 mm (NKBA 36 in; EN 1116
   850-950), base depth 600, wall units 350 deep starting 380-460 mm above the worktop (NKBA), plinth 100-150,
   counter stools seat 600-650 at a 900 counter with 610 mm (24 in) per seat.
2. Work triangle (NKBA Guideline 3): each leg 1219-2743 mm, total ≤ 7925 mm, no island cutting a leg by > 305 mm;
   aisle ≥ 1067 mm (one cook), ≥ 1219 mm (two cooks). Positions read from images are estimates (confidence 0.4):
   8/10 references failed on estimated positions - always check on the real plan.
3. Patterns of the 10 references: handleless fronts (8/10), wall units to the ceiling, tall tower for fridge and
   ovens, lit glass or open walnut niches flanking the hood, textured island (fluting, waterfall, curved end),
   polished 600×1200 floor, perimeter raft with cove, 2-3 pendants over the island.
4. Narrow kitchens: `kitchen_layout` with `auto_fit` (default) drops plain units, widest first, before appliances
   and warns for each; tell the user what was removed (NKBA landing areas usually suffer first).

**Examples from the analyses**
- k05 small U (2.4 × 3.6 m): legs 1221 / 943 / 1217 mm - two legs under 1219 → too tight for NKBA.
- k04 open kitchen (6 × 5 m): hob on the island, triangle 6589 mm ✓.

**Tools**
| Tool | Status | Use today |
|---|---|---|
| `check_kitchen` | phase 4 | `calculate` → `kitchen_work_triangle` + the warnings of `kitchen_layout` |
| `build` | available | `kitchen_layout` (shape, runs, island, `auto_fit`), `kitchen_island`, `kitchen_run` |
| `calculate_lighting` | phase 4 | `calculate` → `lighting_lumen_method` with room_type kitchen |
Tools marked *phase 4* are being added to this server (Design DNA tools); until they are listed by the server, use the tool in the right-hand column.

## Sources
- NKBA Kitchen Planning Guidelines (2022) – https://kb.nkba.org/uploads/2022/05/Kitchen-Planning-Guidelines.pdf
- Neufert, *Architects' Data*, 4th ed., Wiley-Blackwell 2012 – kitchens chapter (typical practice dimensions).
- Hood heights: the appliance manufacturer's installation instructions govern (values above are typical practice).
- Local rule: Iraqi / Kurdistan Region codes, the gas installer and the structural/MEP engineers take precedence.
- NKBA Kitchen Planning Guidelines (2012 and later editions).
- EN 1116:2004 Kitchen furniture - co-ordinating sizes.
