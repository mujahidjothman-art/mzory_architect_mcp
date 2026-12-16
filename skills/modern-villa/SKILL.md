---
name: modern-villa
description: Designing and building a detailed modern / contemporary villa in SketchUp, from massing to the last detail - interlocking volumes and cantilevers (sized from the structure), flat roofs with hidden parapets, deep slab-edge fascias, protruding picture-frame boxes around windows, floor-to-ceiling glazing and corner glass, vertical fins and slat screens on east/west, stone or timber accent walls, a large pivot entrance door under a cantilevered canopy, glass balustrades, pergolas, double-height living, interior shadow gaps and flush details, plus the exact builders (frame_box, facade_fins, slab_edge_fascia with wall_run, slab, curtain_wall, door pivot, balcony, canopy, pergola, flat_roof, stone_cladding) and a complete worked villa. Triggers - modern villa, contemporary villa, modern house, minimalist villa, modern facade, cantilever, frame box, fins, louvres, slat screen, fascia, flat roof villa, glass balustrade, pivot door, فيلا مودرن، فيلا حديثة، بيت مودرن، واجهة مودرن، كابولي، بروز، إطار بارز، فينات، كاسرات عمودية، شرائح خشب، فاشيا، باب محوري، درابزين زجاج.
---
# Modern villa in detail (الفيلا المودرن بالتفصيل)

> بالعربية: تبني هذه المهارة فيلا مودرن كاملة بتفاصيل حقيقية. تبدأ من الكتل المتداخلة والكابولي المحسوب
> إنشائياً، ثم السطح المخفي خلف الدروة، والفاشيا العريضة، والإطارات البارزة حول الشبابيك، والزجاج من الأرض
> إلى السقف، والفينات على الواجهتين الشرقية والغربية، وجدار الحجر أو الخشب، والباب المحوري تحت المظلة،
> والدرابزين الزجاجي. وتغطي أيضاً تفاصيل الداخل.

## When to use
- The user asks for a modern, contemporary or minimalist villa, a modern facade, or a modern renovation of a facade.
- Choose the style with `architectural-styles`, then follow this skill stage by stage inside `architect-workflow`.

## Engineering standards
| Item | Value / rule | Source |
|---|---|---|
| Cantilever slab (one-way) min. thickness | ℓ/10 of the cantilever (no deflection check) | ACI 318-19 Table 7.3.1.1 |
| Cantilever beam min. depth | ℓ/8 | ACI 318-19 Table 9.3.1.1 |
| Cantilever length | ≈ ≤ 1/3 of the back span (beyond that: deep beams, transfer structure) | rule of thumb – structural engineer decides |
| Guard (balcony, terrace, double-height void) | ≥ 914 mm in dwellings (IRC) / 1067 mm in other buildings (IBC); 1100 mm is usual practice | IRC 2021 §R312.1.2; IBC 2021 §1015.3 |
| Glass in guards and large low panels | safety glazing (laminated/tempered); a glass panel > 0.84 m² with its bottom < 450 mm above the floor is a hazardous location | IRC 2021 §R308.4.3–R308.4.4 |
| Floor-to-floor | ≈ 3.4–3.8 m (3.0–3.2 m clear + slab + ceiling void for ducts) | typical practice (`storey_height`) |
| Double-height living | ≈ 6.0–7.0 m | typical practice |
| Flat roof | falls 1.5–2 %, inverted build-up, hidden parapet 0.6–1.2 m | see `roofs` (`roof_falls`) |
| Frame box | band 150–300 mm, projection 300–600 mm (more needs a bracket from the slab) | typical practice |
| Fins | depth ≈ 0.6–1.0 × spacing; 40–60 mm thick aluminium or 40–60 mm timber | typical practice |
| Pivot door | 1.2–1.6 m wide, 2.7–3.5 m high, pivot ≈ 1/4–1/3 from the edge | typical practice / hardware makers |

The structural engineer sizes every cantilever, canopy and frame bracket; Iraqi / Kurdistan Region codes govern.

## Expert design rules
- **Massing first**: two or three simple boxes that slide past each other (one cantilevers 1.5–3 m), a
  recessed ground floor in dark glass so the upper box floats, and a horizontal proportion overall.
- **Three materials, one accent**: white/grey render + dark aluminium + **one** warm accent (travertine, stone
  in stack bond, or timber slats). Repeat each material in at least two places.
- **Lines run through**: window heads, fascia, canopy, pergola and parapet align on a few horizontal levels;
  joints of stone and fins align with window jambs.
- **Glass where the view and the sun allow**: big glass to the south (with an overhang or fascia sized by
  `overhang_design`) and to the garden; on the **west** use fins or a slat screen; small, deep windows on the street
  for privacy.
- **Frame boxes** pick out the important windows (master bedroom, stair) — two or three per facade, not all.
- **Entrance**: a double-height or cantilevered canopy, a 1.2–1.5 m pivot door, a stone or timber feature wall,
  floating steps, and a light line under the canopy.
- **No visible clutter**: hidden gutters behind parapets, downpipes in shafts or rear corners, AC units and tanks
  behind roof screens (`roof-services-solar-water`), no railings except glass or flat bar.
- **Interior**: open-plan living-dining-kitchen toward the garden, double-height void with a glass guard, floating
  stair, shadow-gap ceilings (`gypsum-ceilings`), flush skirting, handleless joinery (`furniture-joinery`),
  large-format porcelain floors (`floors-and-finishes`), linear and indirect lighting (`lighting-design`).

## Builders and calculators
New modern builders (facade-local axes: facade face at y = 0, outside on −Y, `rotation` turns the facade):
`frame_box`, `facade_fins`, `slab_edge_fascia`. With them: `wall_run`, `slab`, `curtain_wall`, `window`
(`fixed`, `sliding`), `door` (`pivot`, `sliding_glass`), `balcony` (`glass`), `canopy`, `pergola`, `flat_roof`,
`stone_cladding` (`stack`), `swimming_pool`, `led_strip`.

Worked villa — 2 storeys, ground box 16 × 12 m, upper box 16 × 10 m shifted 2 m east (2 m cantilever):

```json
{"tool": "calculate", "calculator": "storey_height",
 "params": {"clear_height": 3200, "floor_buildup": 80, "slab": 250, "ceiling_void": 150, "storeys": 2, "plinth": 450, "parapet": 900}}
```
Result: floor-to-floor **3680 mm** → FF FFL +3.68, structural slab tops +3.60 and +7.28 (80 mm finishes),
roof finishes +7.36, building ≈ 8.7 m above natural ground. The coordinates below use these levels.

```json
{"tool": "build", "builder": "wall_run",
 "params": {"points": [[0, 0], [16000, 0], [16000, 12000], [0, 12000]], "closed": true, "height": 3350,
            "thickness": 200, "insulation_thickness": 50, "exterior_finish": "plaster", "name": "GF ext"}}
```

```json
{"tool": "build", "builder": "slab",
 "params": {"points": [[0, 0], [18000, 0], [18000, 10000], [0, 10000]], "top_z": 3600, "thickness": 250,
            "system": "two_way_beams", "mark": "S1 (2 m cantilever east)"}}
```
2 m cantilever → slab ≥ 2000/10 = **200 mm** (250 used), edge beam ≥ 2000/8 = **250 mm** deep (ACI 318-19).

```json
{"tool": "build", "builder": "slab_edge_fascia",
 "params": {"points": [[0, 0], [18000, 0], [18000, 10000], [0, 10000]], "z_top": 3700, "height": 700,
            "projection": 300, "material": "plaster_white", "led": true}}
```

```json
{"tool": "build", "builder": "curtain_wall",
 "params": {"origin": [2000, 0, 0], "length": 8000, "height": 3200, "module": 1600, "transoms": [],
            "spandrel_rows": [], "frame_material": "aluminium_dark", "glass": "glass_clear", "name": "GF living glass"}}
```

```json
{"tool": "build", "builder": "door",
 "params": {"origin": [12000, 0, 0], "type": "pivot", "width": 1400, "height": 3000, "wall_thickness": 200,
            "leaf_material": "walnut", "name": "D-entrance pivot"}}
```

```json
{"tool": "build", "builder": "canopy",
 "params": {"origin": [11000, -2500, 3200], "length": 3600, "depth": 2500, "type": "slab", "name": "Entrance canopy"}}
```

```json
{"tool": "build", "builder": "stone_cladding",
 "params": {"origin": [13600, 0, 0], "length": 2400, "height": 3600, "pattern": "stack", "panel_length": 1200,
            "course_height": 300, "material": "stone_travertine", "name": "Entrance feature wall"}}
```

```json
{"tool": "build", "builder": "frame_box",
 "params": {"origin": [4000, 0, 4500], "width": 3000, "height": 1800, "band": 200, "projection": 500,
            "sides": "all", "material": "aluminium_dark", "led": true, "name": "FF master window frame"}}
```

```json
{"tool": "build", "builder": "facade_fins",
 "params": {"origin": [0, 12000, 0], "rotation": 270, "length": 6000, "height": 3200, "orientation": "vertical",
            "spacing": 300, "fin_depth": 250, "material": "aluminium_dark", "name": "West fins"}}
```

```json
{"tool": "build", "builder": "balcony",
 "params": {"origin": [2000, 0, 3600], "length": 4000, "depth": 1500, "railing": "glass", "rail_height": 1100}}
```

```json
{"tool": "build", "builder": "flat_roof",
 "params": {"origin": [0, 0, 0], "length": 18000, "width": 10000, "slab_top_z": 7280, "system": "inverted",
            "parapet": true, "parapet_height": 900, "parapet_material": "plaster_white", "coping_material": "aluminium_dark"}}
```

```json
{"tool": "build", "builder": "pergola",
 "params": {"origin": [0, 12000, 0], "length": 6000, "width": 3500, "height": 3200, "material": "aluminium_dark",
            "attached": true, "slats": true}}
```

```json
{"tool": "calculate", "calculator": "overhang_design", "params": {"facade_azimuth": 180, "window_height": 3200}}
```
Result: the 3.2 m south glass needs ≈ **830 mm** of overhang for full summer shade (and still gets ≈ 95 % winter
sun): the 300 mm fascia is not enough, so the 1500 mm balcony above the living glass does the shading.

## Procedure
1. Brief and plot (`space-planning`), program and massing with 2–3 volumes; agree it with a `capture_view` iso.
2. Levels (`storey_height`), grid and structure; size each cantilever with the engineer (ℓ/10 slab, ℓ/8 beam).
3. Walls with insulation and openings; glazing (curtain walls, fixed and sliding windows, pivot door).
4. Slabs with cantilevers, fascias, frame boxes, fins and screens, canopy, balconies, accent cladding.
5. Flat roof with hidden parapet; services hidden on the roof; pergola and pool (`site-and-landscape`).
6. Interiors (double height, stair, ceilings, joinery, lighting) with the linked skills.
7. `model-quality-control`, then `architectural-photography` (3/4 hero at raking sun) and `sketchup-to-blender`.

## Realism checklist
- Thick fascias and frames with sharp, true edges; 10–20 mm shadow gaps between materials.
- Dark aluminium frames 50–70 mm visible; glass slightly tinted; frameless glass balustrades with a top channel.
- Stack-bond stone with aligned joints; timber slats with gaps; render with a fine texture, not pure white.
- LED lines under canopies and fascias; landscape: lawn, gravel strips, a single sculptural tree.

## Common mistakes
- Too many materials and too many frame boxes; nothing lines up.
- Cantilevers drawn as thin 150 mm slabs over 3 m.
- Big unshaded west glass; visible AC units and tanks on the main facade.
- Classical details (cornices, keystones) on a modern facade.

## Sources
- ACI 318-19 *Building Code Requirements for Structural Concrete*, Tables 7.3.1.1 and 9.3.1.1 – https://www.concrete.org/store/productdetail.aspx?ItemID=31819
- ICC – IRC 2021 Chapter 3 (§R308 safety glazing, §R312 guards) – https://codes.iccsafe.org/content/IRC2021P2/chapter-3-building-planning
- ICC – IBC 2021 Chapter 10 (§1015 guards) – https://codes.iccsafe.org/content/IBC2021P2/chapter-10-means-of-egress
- Francis D. K. Ching, *Architecture: Form, Space, and Order*, 4th ed., Wiley
- Neufert, *Architects' Data*, 4th ed., Wiley-Blackwell
- Local rule: the structural engineer, Iraqi / Kurdistan Region codes and Duhok municipality take precedence.
