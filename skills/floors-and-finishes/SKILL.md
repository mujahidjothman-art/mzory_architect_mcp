---
name: floors-and-finishes
description: Builds realistic floor finishes and skirtings in SketchUp for any room polygon – porcelain and ceramic tiles, marble with contrast borders, terrazzo, oak boards, herringbone and basketweave parquet – at the right thickness and finished floor level, with swept skirting (flat, bevel, classic) that stops at door openings, plus tile/box/adhesive/grout quantities and wall tiling. Load it for floors, tiling, skirting, wall cladding or finish schedules. Arabic triggers – أرضيات، أرضية، سيراميك، بورسلين، كاشي، رخام، باركيه، خشب أرضيات، تيرازو، موزاييك، نعلة، وزرة، سكرتنك، تبليط، كمية الكاشي.
---
# Floors and finishes (الأرضيات والتشطيبات)

> بالعربية: هذه المهارة تبني الأرضيات بشكل واقعي (بورسلين، سيراميك، رخام مع إطار، تيرازو، خشب، باركيه هيرنغبون) بالسماكة ومنسوب التشطيب الصحيحين، مع النعلة (الوزرة) التي تتوقف عند الأبواب، وتحسب عدد البلاط والكراتين والغراء والترويب.

## When to use
- "Put marble flooring in the hall with a black border", "parquet in the bedrooms", "how many boxes of 60×120 tiles?".
- "أرضية رخام للصالة"، "باركيه لغرف النوم"، "كم كرتون كاشي أحتاج؟"، "نعلة".
- Finish schedules per room; wall tiling in kitchens and bathrooms (with the bathroom/kitchen skills).

## Engineering standards

| Item | Value | Source |
|---|---|---|
| Porcelain tile | water absorption E ≤ 0.5 % (group BIa) | EN 14411 / ISO 13006 classification |
| Minimum grout joint | ≥ 3 × the tile's facial size variation, never < 1.6 mm (1/16 in) | ANSI A108.02 §4.3.8 (as summarised by CTEF) |
| Large-format tile (any side > 380 mm / 15 in) | average joint ≥ 3 mm (1/8 in) rectified, ≥ 4.8 mm (3/16 in) calibrated | ANSI A108.02 §4.3.8.1 (as summarised by CTEF) |
| Movement joints, interior tile | every ≤ 7.6 m (25 ft) each direction, and at perimeters / changes of plane | TCNA Handbook EJ171 (as summarised by MAPEI) |
| Movement joints, exterior / sun-exposed | every 2.4–3.7 m (8–12 ft) each direction | TCNA Handbook EJ171 (as summarised by MAPEI) |
| Slip resistance | wet areas R10–R11 (shoes) / B–C (barefoot); dry living R9 | DIN 51130 / DIN 51097 classes (typical selection) |
| Floor build-up (finish + bed) | tiles 15–25, marble 25–35, parquet 12–22, laminate 8–12 mm | Typical practice |
| Screed under finishes | 40–75 mm sand-cement (bonded / unbonded) | Typical practice |
| Wood floor expansion gap | 10–15 mm at walls, hidden by skirting | Typical practice (manufacturer instructions govern) |
| Skirting | 80–120 mm high (modern 60–80 flush or shadow); classic 150–200 profiled | Typical practice |
| Waste allowance | straight/brick 10 %, diagonal/herringbone 15 %; boards 8 %/15 % | Typical practice |
| Adhesive / grout | ~4–6 kg/m² with 10–12 mm notched trowel; grout by (w+h)/(w·h) × thickness × joint × density | Typical practice (manufacturer data sheets govern) |

Local rule: Iraqi / Kurdistan Region codes and the product data sheets govern; in Duhok, tiles are often laid on a
sand-cement mortar bed (30–50 mm) instead of thin-bed adhesive – allow for it in the finished-floor level.

## Expert design rules
- **One floor across the living spaces** (hall, living, dining, kitchen) makes the home feel larger; change only at bedrooms (wood) and wet rooms (slip-resistant tile).
- **Set out from the centre** of the main room or from the main door axis, so cut tiles (≥ half a tile) end at the walls under furniture. Align joints with door centres and with the kitchen run.
- **Large-format porcelain** (60×120, 120×120) for modern rooms; use rectified tiles and keep joints 2–3 mm (ANSI asks ≥ 3 mm average for large-format rectified tiles – mention this when the user wants "no joint").
- **Marble**: borders 100–200 mm in a contrasting stone (`marble_nero` around `marble_beige` / `marble_carrara`) frame a reception hall; inlaid medallions under chandeliers.
- **Wood**: boards parallel to the longest wall or the main light; herringbone for classic rooms; never wood in bathrooms; engineered oak copes better than solid with Duhok's dry summers and heated winters.
- **Thresholds**: keep finished levels equal between rooms (adjust screed), wet rooms 10–20 mm lower with a marble threshold.
- **Skirting**: tile skirting in tiled rooms (same tile, 80–100 mm); painted MDF or wood skirting with wood floors; classic profile in boiserie rooms (match the wall-panelling skill). Skirting stops at door frames.
- **Underfloor heating** (common in new villas): use tile or engineered wood approved for UFH; movement joints over each heating zone.

### Floors by room (rule of thumb)
| Room | Finish | Tile / pattern | Skirting |
|---|---|---|---|
| Entrance / reception | `marble_beige` + `marble_nero` border 150 | 600×600 or 800×800 straight | marble 100 |
| Living / majlis | `porcelain_600` or `terrazzo` | 600×1200 brick (1/3 offset) | same tile 80 |
| Kitchen | `porcelain_grey_600` | 600×600 straight, R10 | same tile 80 |
| Bedrooms | `oak_floor` or `parquet_basketweave` | boards or herringbone | painted 100 |
| Bathroom | `porcelain_grey_600`, shower `mosaic_blue` | 600×600 / mosaic for falls, R11 | tile (walls tiled) |
| Stairs / exterior | `stone_travertine` / `granite_black` honed | slip-resistant | stone |

### Wall finishes (rule of thumb)
| Room / zone | Finish | Height | Builder |
|---|---|---|---|
| Bathroom | porcelain / ceramic, feature wall in stone | full height or ≥ 1829 mm in showers (IRC R307.2) | `bathroom_room` (`tile_height`) |
| Kitchen splash | worktop stone or ceramic | upstand 100 or full to wall units | `kitchen_run` (`backsplash`) |
| Living feature wall | wood slats, boiserie, stone cladding | full height | `wall_panelling` |
| Corridors / stairs | washable paint, wainscot 1000–1200 | — | `wall_panelling` style `boiserie` |
| General | emulsion paint on gypsum plaster | — | paint material on walls (`set_material`) |

### Palettes (material keys)
| Style | Floor | Skirting | Walls |
|---|---|---|---|
| Warm minimal | `oak_floor` | `paint_warm_white` flat 80 | `paint_warm_white` |
| Modern classic | `marble_carrara` + `marble_nero` border | classic 150 `paint_warm_white` | boiserie |
| Japandi | `oak_light` boards / `terrazzo` | bevel 60 `oak` | `paint_greige` |
| Luxury | `parquet_basketweave` / `marble_nero` | classic `walnut` | dark slat walls |

## Builders and calculators
Floor on any room polygon (finished-floor level `z` = top of finish; thickness goes down from it):
```json
{"tool": "build", "builder": "floor_finish",
 "params": {"points": [[0, 0], [5000, 0], [5000, 4000], [0, 4000]], "z": 0, "thickness": 30,
            "material": "marble_beige", "tile_size": [600, 600], "pattern": "straight",
            "border_width": 150, "border_material": "marble_nero",
            "skirting": true, "skirting_height": 100, "door_gaps": [[1000, 0, 900]]}}
{"tool": "build", "builder": "floor_finish",
 "params": {"points": [[0, 0], [4200, 0], [4200, 3600], [0, 3600]], "thickness": 15, "material": "oak_floor",
            "pattern": "herringbone", "skirting_height": 80, "skirting_material": "paint_warm_white"}}
```
`door_gaps`: `[x, y, width]` = centre of each door opening on the perimeter; the skirting stops there.
The result note gives area, perimeter, tiles and boxes (tiles) or m² to order (wood).

Skirting alone (path of wall faces, clockwise, so the skirting sits inside the room):
```json
{"tool": "build", "builder": "skirting",
 "params": {"path": [[0, 0], [0, 3500], [4000, 3500], [4000, 0]], "closed": true, "height": 120,
            "thickness": 15, "profile": "classic", "material": "paint_warm_white"}}
```
Quantities (floors or walls):
```json
{"tool": "calculate", "calculator": "tile_quantities",
 "params": {"length": 5000, "width": 4000, "tile": [600, 1200], "joint": 3, "pattern": "brick", "perimeter_m": 18}}
{"tool": "calculate", "calculator": "tile_quantities",
 "params": {"area_m2": 22.4, "deduct_m2": 2.1, "tile": [300, 600], "joint": 2, "pattern": "straight", "per_box": 8}}
```
Result: `tiles`, `boxes`, `area_supplied_m2`, `grout_kg`, `adhesive_kg`, `skirting_m` (check `per_box` with the supplier).
Wall tiling area = perimeter × tile height − doors/windows (bathroom_room reports this for bathrooms).

### Finished-floor levels (FFL) – keep them consistent (typical practice)
| Layer (from slab up) | Tiles on mortar bed (Duhok) | Tiles on screed + adhesive | Engineered wood |
|---|---|---|---|
| Slab top | −100 | −100 | −100 |
| Fill / insulation / UFH pipes | 0–40 | 0–40 | 0–40 |
| Screed | — | 50–60 | 60–70 |
| Mortar bed / adhesive | 30–50 | 5–10 | underlay 2–3 |
| Finish | 9–20 | 9–20 | 14–15 |
| **FFL** | **±0** | **±0** | **±0** |
Model the finish with `floor_finish` at `z: 0` and `thickness` = bed + finish (e.g. 30 for marble on a thin bed);
build the structural slab at −100 (or whatever the structure skill uses) so doors and stairs line up.

### Worked example – 5 × 4 m reception hall in marble with a black border
1. `floor_finish` with `marble_beige`, `border_width` 150, `marble_nero`, door gap at [1000, 0, 900] (first example above).
2. Build note: 20.0 m², perimeter 18.0 m, 61 tiles 600×600 incl. 10 % = 16 boxes, ~120 kg adhesive.
3. Border metres ≈ perimeter − door widths = 17.1 m of 150 mm strip (order + 10 %).
4. Add `rug` 3000 × 2000 under the seating and a medallion (inlaid disc) under the chandelier if classic.

## Procedure
1. Get room outlines (inside wall faces), door positions/widths, the structural slab level and the target FFL.
2. Choose finishes per room from the tables; agree the palette with the user.
3. Build `floor_finish` per room with `door_gaps`; use the same `z` everywhere except wet rooms (−10 to −20).
4. Run `tile_quantities` per material and sum; add 1–2 spare boxes from the same batch.
5. `capture_view` at eye level with the sun on (`set_shadows`) – floors read realistic only with reflections/shadows; check joints align with doors.
6. Give the user a finish schedule: room, material, size, pattern, area, boxes, skirting metres.

## Realism checklist
- Correct thickness and FFL: floors must not float above or sink below door thresholds.
- Material scale: tile and wood textures at real size (600 mm tiles, 150–200 mm boards).
- Borders and thresholds in a contrasting stone; skirting continuous, stopping at door frames.
- Slight colour variation (two materials alternating or a border) avoids a flat CG look.
- Rugs (`rug` builder) on large tiled floors break reflections and add warmth.

## Verify
- Build note: area, perimeter, tiles/boxes – compare with `tile_quantities`.
- `capture_view` top view for set-out and joint alignment; eye level for skirting and thresholds.
- `quantities` by tag `A07-Floor-Finishes` for areas per room.

## Common mistakes
- Forgetting the finish thickness → doors, kitchen plinths and stairs end up at wrong heights.
- Small cuts (< ½ tile) at the door or in the middle of the room.
- Joints "zero" with large-format tiles; no movement joints in large halls or terraces.
- Polished marble or glazed tile in showers and on outdoor steps (slippery).
- Solid wood in kitchens and bathrooms; no expansion gap under the skirting.
- Ordering tiles without waste or from different batches (shade differences).

## Sources
- ANSI A108.02 §4.3.8 grout-joint width – summarised by the Ceramic Tile Education Foundation: https://www.ceramictilefoundation.org/blog/want-credit-card-grout-joints-check-tile-industry-standards
- TCNA Handbook EJ171 movement joints – summarised by MAPEI: https://www.mapei.com/us/en-us/realta-mapei/article-detail/get-moving
- EN 14411 / ISO 13006 Ceramic tiles – definitions, classification (group BIa, E ≤ 0.5 %).
- DIN 51130 / DIN 51097 slip-resistance classification (R9–R13, A–C).
- Adhesive / grout consumption: tile-adhesive and grout manufacturers' data sheets (typical practice).
- Local rule: Iraqi / Kurdistan Region codes and the product data sheets take precedence.
