---
name: site-and-landscape
description: Site works and landscape around a villa - boundary walls with piers, railings and finials, entrance gates (swing or sliding, arched), paving with kerbs, lawns, trees (olive, cypress, palm, pine, deciduous, fruit), shrubs, hedges, planters and urns, a swimming pool with steps, coping and deck, a classical pergola, and parking bays with aisles and accessible bays. Load it whenever the user wants the garden, yard, fence, gate, driveway, parking, pool or planting modelled or checked. Triggers - site, landscape, garden, yard, boundary wall, fence, gate, paving, driveway, parking, carport, lawn, trees, palm, olive, hedge, planter, pool, swimming pool, pergola, سياج، سور، بوابة، حديقة، تنسيق حدائق، ثيل، أشجار، زيتون، نخيل، سرو، سياج نباتي، أحواض زرع، مسبح، بلاط خارجي، كراج، مواقف سيارات، برگولا.
---
# Site and landscape (الموقع وتنسيق الحديقة)

> بالعربية: السور الخارجي بالأعمدة والحديد والرؤوس الزخرفية، البوابة، البلاط الخارجي والبردورات، الثيل،
> الأشجار (زيتون، سرو، نخيل، صنوبر)، الشجيرات والسياج النباتي، أحواض الزرع، المسبح مع الدرج والحافة
> والسطح، البرگولا الكلاسيكية، ومواقف السيارات بأبعادها الصحيحة.

## When to use
- After the building massing and the plot boundary exist (space-planning skill → `plot_boundary`).
- Driveways, car parking, the entrance gate and boundary wall; a garden, pool or pergola.
- Presentation views where an empty site makes the villa look unreal.

## Engineering standards
| Item | Value | Source |
|---|---|---|
| Car stall (90°) | 2500 × 5000 mm (≥ 2300 wide) | Neufert, *Architects' Data* 4th ed., parking chapter |
| Two-way aisle (90°) | 6000 mm; module 11.0 m single-sided | Neufert (typical European practice) |
| Accessible car bay | 2440 mm + 1525 mm access aisle (van 3350 mm) | 2010 ADA Standards §502 |
| Ramp to a garage | ≤ 15 % (1:6.7), preferably 12 %, with ~3.5 m half-slope transitions | typical practice (Neufert) |
| Private pool turnover | 4–6 h; pump flow = volume ÷ turnover | typical practice |
| Pool water level | ≈ 150 mm below the coping (skimmer mouth) | typical practice |
| Shallow-end floor slope | ≤ 1:10 | typical practice |
| Diving | needs > 2500 mm depth and a defined envelope – none in a typical villa pool | typical practice |
| Pool steps | treads 250–300 mm, risers ≤ 250 mm | typical practice |
| Trees from foundations / pools | ≥ crown radius + 2 m | horticultural rule of thumb |
| Boundary wall height | per the municipality's building permit (Duhok) | local regulation governs |

Pool fencing, wall heights, setbacks and parking counts are set by the Duhok municipality / KRG
regulations and the permit drawings; the values here are typical practice.

## Expert design rules
- **Climate first (Duhok: hot dry summers, cold wet winters)**: shade terraces and the pool from the
  south-west and west (low afternoon summer sun) with deciduous trees, a pergola or olive groves; keep
  winter sun on the south facade; use drought-tolerant planting with drip irrigation (hydrozoning).
- **Planting palette** that thrives in the region: olive, pomegranate, fig, cypress (screening), date and
  fan palms near the pool, pine away from pools (needles); shrubs rosemary, lavender, oleander, myrtle,
  bay laurel, jasmine, bougainvillea on walls.
- **Approach sequence**: gate on the villa's main axis, paved drive or path to the entrance canopy,
  lantern posts at the gate and steps, low bollards along the path.
- **Boundary wall**: solid base (≈ 900 mm) with railing above for front walls (privacy plus view);
  full solid walls on side and rear boundaries; piers every ~3 m with caps or finials.
- **Pool**: long side parallel to the house, ≥ 1.5 m deck all round (wider on the sunny side), steps in a
  corner of the shallow end, equipment room hidden but within ~15 m.
- **Parking**: cars should not reverse on to the street when avoidable; keep tree pits between bays.

## Builders and calculators
All sizes mm; plan points are `[x, y]`, `z` sets the level.

```json
{"tool": "calculate", "calculator": "parking_dimensions",
 "params": {"angle": 90, "stall_width": 2500, "stall_length": 5000, "cars": 4, "two_sided": false}}
```
Worked example (this exact call): 6000 mm aisle, 11.0 m module, 10.0 m row for 4 cars, 27.5 m² per car.
```json
{"tool": "build", "builder": "parking_bays",
 "params": {"origin": [0, 0, 0], "cars": 3, "angle": 90, "stall_width": 2500, "stall_length": 5000,
            "include_aisle": true}}
```
```json
{"tool": "calculate", "calculator": "swimming_pool_design",
 "params": {"length": 10000, "width": 4000, "shallow_depth": 1200, "deep_depth": 1800, "turnover_hours": 6}}
```
→ 40 m² surface, 60 m³, pump 10 m³/h, filter ≈ 0.33 m², floor slope 1:10.
```json
{"tool": "build", "builder": "swimming_pool",
 "params": {"origin": [0, 0, 0], "length": 10000, "width": 4000, "shallow_depth": 1200, "deep_depth": 1800,
            "steps": true, "coping": 350, "deck": 1500, "deck_material": "stone_travertine"}}
```
```json
{"tool": "build", "builder": "boundary_wall",
 "params": {"path": [[0, 0], [20000, 0]], "height": 2200, "style": "railing", "solid_height": 900,
            "pier_spacing": 3000, "finials": true}}
```
```json
{"tool": "build", "builder": "gate",
 "params": {"origin": [8000, 0, 0], "width": 4000, "height": 2000, "type": "swing", "leaves": 2, "arched": true}}
```
```json
{"tool": "build", "builder": "paving",
 "params": {"points": [[0, 0], [6000, 0], [6000, 4000], [0, 4000]], "material": "paver_concrete", "kerb": true}}
```
```json
{"tool": "build", "builder": "lawn", "params": {"points": [[0, 0], [8000, 0], [8000, 6000], [0, 6000]]}}
```
```json
{"tool": "calculate", "calculator": "planting_palette", "params": {"species": "olive"}}
```
```json
{"tool": "build", "builder": "tree",
 "params": {"species": "olive", "positions": [[2000, 2000, 0], [6000, 2500, 0], [9000, 1800, 0]], "vary": true}}
```
```json
{"tool": "build", "builder": "shrub", "params": {"positions": [[1000, 500, 0], [2200, 500, 0]], "diameter": 900}}
```
```json
{"tool": "build", "builder": "hedge", "params": {"path": [[0, 0], [6000, 0]], "height": 1200, "width": 600}}
```
```json
{"tool": "build", "builder": "planter", "params": {"origin": [0, 0, 0], "type": "urn", "size": 700}}
```
```json
{"tool": "build", "builder": "classical_pergola",
 "params": {"origin": [0, 0, 0], "length": 4800, "width": 3000, "height": 2700, "posts": "tuscan", "bays": 2}}
```
Garden lighting: `outdoor_bollard`, `garden_lantern_post` (lighting-design skill).

## Procedure
1. `plot_boundary` (space-planning) for the plot, setbacks and buildable area; place the building.
2. Boundary wall and gate on the street side, then the driveway `paving` and `parking_bays`
   (check with `parking_dimensions`).
3. Paths and terraces (`paving`), lawn areas, then the pool (`swimming_pool_design` first) and pergola.
4. Trees by function (shade SW/W, screening along boundaries), shrubs, hedges and planters.
5. Garden lighting; then `view_preset` top for the site plan and a high aerial `capture_view`.

## Realism checklist
- Ground is not flat green: lawn, paving with kerbs and joints, gravel and planting beds of different
  materials; paving slightly above lawn level.
- Trees vary in size and rotation (`vary: true`); groups of 3 or 5, not soldier lines (except cypress
  avenues on an axis).
- Pool water surface ≈ 150 mm below the coping; deck in light stone; steps visible.
- Walls have pier caps, finials and a coping; gates have real bars and leaves, not a slab.

## Verify
- Parking: stall and aisle sizes match the calculator; cars can turn into the gate.
- Pool: water volume reported vs calculator; deck width; trees ≥ 2 m plus crown radius from the pool.
- Site plan view: everything inside the plot boundary; nothing blocks the entrance axis.

## Common mistakes
- Modelling the villa on an empty grey plane – it reads as a toy.
- A single huge tree species everywhere; pines over the pool; palms in a cold windy corner.
- Gate narrower than 3.0 m for cars; stall 2.2 m wide; aisle 4 m for 90° two-way parking.
- Pool deck too narrow (≤ 1 m) or water at the coping level.

## Sources
- Neufert, *Architects' Data*, 4th ed. (Wiley-Blackwell 2012, ISBN 978-1-4051-9253-8) – parking chapter
- 2010 ADA Standards §502 Parking spaces – https://archive.ada.gov/regs2010/2010ADAStandards/2010ADAstandards.htm
- Pool turnover, water level, steps, planting distances and species: typical practice / horticultural
  rule of thumb; Duhok municipality and KRG regulations govern.
