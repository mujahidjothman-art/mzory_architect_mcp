---
name: furniture-joinery
description: "Built-in joinery and furniture made like a carpenter would make it - board materials and thicknesses (MDF, chipboard, plywood, solid wood, veneer), shelf spans that do not sag, carcass construction, backs, plinths and scribes, edge banding, hinges (35 mm cup, overlay, opening angle), drawer runners, handles and push-to-open, wardrobe interiors (hanging heights, shelves, drawers), TV walls, bookcases, vanity units and dressing tables, plus the modelling rules that make them read as real (gaps, reveals, bevels, separate parts). Uses wardrobe, tv_unit, bookshelf, kitchen_run, basin_vanity, generic_box, furniture_clearances and wall_panelling. Triggers - joinery, carpentry, cabinet, built-in, wardrobe interior, closet, dressing room, TV wall, bookcase, shelves, hinge, drawer, MDF, veneer, edge banding, نجارة، خزانة، دولاب، غرفة ملابس، رفوف، مكتبة، جدار تلفزيون، مفصلات، أدراج، خشب، ام دي اف، قشرة، كناري. Also: Design DNA from reference images (furniture construction / Design DNA)."
---
# Furniture and joinery (النجارة والأثاث المصنوع حسب الطلب)

> بالعربية: هذه المهارة تجعل الخزائن والأثاث المصنوع حسب الطلب كما يصنعه النجار. تحدد سماكات الألواح،
> وأطوال الرفوف التي لا تنحني، والمفصلات والأدراج والمقابض، وتقسيمات الدولاب من الداخل، والفواصل
> والحواف التي تجعل النموذج واقعياً قبل الرندر.

## When to use
- Fitted wardrobes, dressing rooms, TV walls, bookcases, vanity units, study desks, under-stair storage —
  anything a carpenter builds on site or in a workshop.
- After `interior-design` has fixed the furniture plan and clearances; with `materials-and-realism`.

## Engineering standards
| Item | Value / rule | Source |
|---|---|---|
| Carcass board | 18 mm (16–19) MDF/chipboard/plywood; back 6–8 mm in a groove, or 16–18 mm for wall-hung units | typical practice |
| Shelf span, 18 mm board, books | chipboard ≈ ≤ 600–700 mm, MDF ≈ ≤ 750 mm, plywood ≈ ≤ 900 mm, solid oak 25 mm ≈ ≤ 1000 mm | typical practice (sag ≤ about 1 mm per 300 mm) |
| Concealed hinge | 35 mm cup, 2 hinges up to ≈ 900 mm door height, 3 up to ≈ 1600, 4 up to ≈ 2000, 5 above | Blum hinge planning data (typical) |
| Door reveal (gap) | 2–3 mm between doors and fronts | typical practice |
| Drawer runners | full-extension, lengths 270–600 mm in 50 mm steps; ≥ 30–40 kg (60–70 kg for deep pan drawers) | manufacturer data (Blum, Hettich) |
| Wardrobe depth | 600 mm (550 minimum for hangers) | Neufert / typical practice |
| Hanging heights | long coats/dresses 1600–1800 mm clear; shirts/jackets 950–1050 mm | Neufert / typical practice |
| Rail height | ≈ 1700–1800 mm for a single rail; 1000 + 2000 mm for double hanging | typical practice |
| Plinth / toe kick | 80–150 mm high, set back 50–75 mm | typical practice |
| Edge banding | 0.4–2 mm PVC/ABS, or 0.6 mm real-wood veneer | typical practice |
| Joints (mortise and tenon, dovetail, finger) | joint size ≈ 0.3–0.5 × board thickness; 3–5 fingers/tails across a 200–400 mm drawer side | sketchup-mcp2 joinery defaults (typical practice) |

## Expert design rules
- **Design on a 32 mm system**: hinge and shelf-pin holes on a 32 mm grid; carcass widths 300–1000 mm.
  Wardrobe doors wider than ≈ 600 mm or taller than ≈ 2400 mm warp: split them.
- **Scribe and filler**: leave 20–50 mm filler panels against walls and ceilings (walls are never straight);
  a 20 mm top scribe under the ceiling or bulkhead.
- **Grain and veneer**: vertical grain on tall doors, book-matched across pairs; the same veneer sheet runs
  across a row of doors.
- **Handles**: bar handles at 1000–1100 mm on tall doors, on the top rail of base units; handleless channels
  or push-to-open need a 3 mm reveal and a soft-close/latch.
- **Internal layout**: a wardrobe needs both long and short hanging, 4–6 drawers, shoe space and a top shelf
  for suitcases; lighting strips in deep wardrobes.
- **TV wall**: the TV centre at eye height (≈ 1000–1100 mm seated); cable duct behind; ventilated media
  shelf; sockets behind (`electrical-plumbing-points`).
- **Model like a maker**: each board, door, drawer front and handle is its own group or component with a
  2–3 mm gap. Never one box with lines drawn on it.

## Builders and calculators
```json
{"tool": "build", "builder": "wardrobe",
 "params": {"origin": [0, 0, 0], "width": 3000, "height": 2600, "depth": 600, "type": "hinged",
            "handle": "bar", "material": "mdf_lacquer_white"}}
```

```json
{"tool": "build", "builder": "tv_unit",
 "params": {"origin": [0, 0, 0], "width": 2400, "tv_size_in": 75, "tv_centre": 1100, "slat_panel": true,
            "material": "walnut", "slat_material": "oak"}}
```

```json
{"tool": "build", "builder": "bookshelf",
 "params": {"origin": [0, 0, 0], "width": 900, "height": 2200, "depth": 330, "shelves": 6, "material": "oak"}}
```

```json
{"tool": "build", "builder": "generic_box",
 "params": {"origin": [3000, 0, 0], "size": [40, 600, 2600], "material": "mdf_lacquer_white", "tag": "furniture",
            "name": "Wardrobe filler 40 mm"}}
```
A 3000 mm wardrobe = 5 doors of ≈ 597 mm with 2 mm reveals (1 + 2 + 2 + 2 + 2 + 1 mm). A 2600 mm door
needs **4–5 hinges**. A 900 mm oak bookshelf with 25 mm shelves is within span; in 18 mm chipboard it would sag.

## Procedure
1. Fix the joinery positions on the plan (`interior-design`) and check clearances (`furniture_clearances`).
2. Measure wall-to-wall and floor-to-ceiling; subtract fillers and scribes; divide into carcasses ≤ 1000 mm.
3. Choose boards and finish; check every shelf span; count hinges and runners.
4. Build with the builders; add fillers, plinths, scribes and lighting; apply materials with grain direction.
5. `capture_view` close-up at eye level: gaps, handles and edges must read.

## Common mistakes
- Shelves of 1200 mm in 18 mm MDF loaded with books.
- Doors 3 m tall in one leaf; no filler against an out-of-square wall.
- Furniture modelled as solid blocks with no reveals: it renders like a box.

## Design DNA: how the furniture of the references is made (furniture-construction)
**When:** the user asks how a piece from a reference image is built, or for shop notes. Fabrication is never
visible in a render: everything here is **[inferred]** or **[assumed]** - say so every time.

**Upholstered seating (sofas, armchairs, beds)**
- Frame kiln-dried beech or pine 25-30 mm + 18 mm birch plywood rails; curved arms and backs in laminated (bent)
  plywood; joints dowelled and glued with corner blocks, webbing stapled.
- Suspension: elastic webbing or no-sag springs at 100-120 mm centres.
- Foam: seat HR 35-40 kg/m³, 120-150 mm; back 25-30 kg/m³; wrapped in polyester wadding.
- Sequence: frame → suspension → foam → wadding → cut and sew the cover → upholster → base / legs → cushions.
- Strength and durability of domestic seating: EN 12520 (safety, strength), EN 1728 (test methods).

**Stone-clad tables (marble block tables, waterfall islands)**
- 18 mm MDF or plywood carcass, 20 mm slabs mitred at 45° and bonded with epoxy; recessed plinth in 1.5 mm
  stainless steel with PVD bronze finish, set back 50 mm (the shadow line that makes the block float).

**Wall panelling and slats**
- Veneer on 18 mm MDF, French cleats or battens, 8-10 mm shadow joints that can hide an LED channel;
  slats 20 × 40 mm at 30-50 mm pitch on a black backing.

**Examples:** l07 (sofas, marble blocks, walnut panels, GRG wave), k08 (waterfall island), l10 (travertine slab
TV wall on a plywood carcass).

## Sources
- Blum – hinge application and number of hinges by door height (planning data) – https://www.blum.com/
- Hettich – drawer runner and hinge technical catalogue – https://www.hettich.com/
- Neufert, *Architects' Data*, 4th ed., Wiley-Blackwell (wardrobes, storage, human dimensions)
- Julius Panero & Martin Zelnik, *Human Dimension & Interior Space*, Watson-Guptill
- zinin/sketchup-mcp2 (MIT License) – joinery defaults in the modelling-strategy prompt – https://github.com/zinin/sketchup-mcp2
- EN 12520:2015 Furniture - Strength, durability and safety - Requirements for domestic seating.
- EN 1728:2012 Furniture - Seating - Test methods for strength and durability.
