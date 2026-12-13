---
name: structural-frame
description: Design and build the reinforced-concrete frame of a building in SketchUp - columns (rectangular with chamfered arrises or circular, optional visible bars and ties), beams between columns at slab level, suspended slabs (rectangle or polygon) with true openings for stairs and shafts and optional drop panels, and the ground-bearing floor build-up (hardcore, sand, polyethylene DPM, insulation, RC slab, screed). Preliminary sizing from ACI 318-19 (slab thickness Tables 7.3.1.1 / 8.3.1.1 / 8.3.1.2, beam depth Table 9.3.1.1, column axial capacity §22.4). Load it for any column, beam, slab, floor or frame request. Triggers - column, beam, slab, floor slab, frame, structure, drop panel, أعمدة، عمود، جسور، جسر، كمرة، سقف، بلاطة، سقف خرساني، هيكل خرساني، أرضية، فرشة، بولي إيثيلين، هوردي.
---
# Structural frame: columns, beams, slabs (الهيكل الإنشائي: أعمدة، جسور، بلاطات)

> بالعربية: هذه المهارة تبني الهيكل الخرساني: الأعمدة (مستطيلة بحواف مشطوفة أو دائرية) والجسور والسقوف (البلاطات)
> مع فتحات الدرج والمناور، وأرضية الطابق الأرضي بطبقاتها (حصى مدكوك، رمل، نايلون، خرسانة) — مع تقدير السماكات من
> كود ACI 318-19. هذه أبعاد أولية؛ الكود المحلي والمهندس الإنشائي هما المرجع.

## When to use
- After the foundations (`foundations` skill) and before walls, stairs and roofs.
- Whenever the user asks for columns, beams, a floor/roof slab, slab openings, or the ground-floor slab build-up.
- To answer "how thick should my slab be?" / "how deep is this beam?" (calculators only, no geometry).

## Engineering standards

### Slab thickness without deflection calculation
| Case | Minimum h (fy = 420 MPa) | Source |
|---|---|---|
| One-way solid slab, simply supported | l/20 | ACI 318-19 Table 7.3.1.1 |
| One-way, one end continuous | l/24 | ACI 318-19 Table 7.3.1.1 |
| One-way, both ends continuous | l/28 | ACI 318-19 Table 7.3.1.1 |
| One-way, cantilever | l/10 | ACI 318-19 Table 7.3.1.1 |
| fy ≠ 420 MPa (one-way, beams) | multiply by (0.4 + fy/700) | ACI 318-19 Table 7.3.1.1 / 9.3.1.1 footnotes |
| Two-way flat plate, exterior panel without edge beams | ln/30 | ACI 318-19 Table 8.3.1.1 |
| Two-way flat plate, exterior with edge beams / interior | ln/33 | ACI 318-19 Table 8.3.1.1 |
| Two-way with drop panels (ext. no edge beam / others) | ln/33 / ln/36 | ACI 318-19 Table 8.3.1.1 |
| Absolute minimum: without / with drop panels | 125 mm / 100 mm | ACI 318-19 §8.3.1.1 |
| Two-way with beams, 0.2 < αfm ≤ 2.0 | ln(0.8 + fy/1400)/(36 + 5β(αfm − 0.2)), ≥ 125 mm | ACI 318-19 Table 8.3.1.2 |
| Two-way with beams, αfm > 2.0 | ln(0.8 + fy/1400)/(36 + 9β), ≥ 90 mm | ACI 318-19 Table 8.3.1.2 |

### Beams, columns, cover
| Item | Value | Source |
|---|---|---|
| Beam depth: simply supported / one end cont. / both ends cont. / cantilever | l/16, l/18.5, l/21, l/8 | ACI 318-19 Table 9.3.1.1 |
| Column longitudinal steel | 1 % ≤ ρ ≤ 8 % | ACI 318-19 §10.6.1.1 |
| Max axial strength, tied column | φPn = 0.65 × 0.80 [0.85 f'c (Ag − Ast) + fy Ast] | ACI 318-19 §22.4.2.1, Table 21.2.2 |
| Tie spacing | ≤ min(16 db, 48 dtie, least column dimension) | ACI 318-19 §25.7.2.1 |
| Special moment frame column, least dimension | ≥ 300 mm | ACI 318-19 §18.7.2.1 |
| Cover: slabs not exposed (bars ≤ 36 mm) | 20 mm | ACI 318-19 Table 20.5.1.3.1 |
| Cover: beams and columns not exposed (to ties) | 40 mm | ACI 318-19 Table 20.5.1.3.1 |
| Practical slab minimum (fire, services) | 120 mm; 150–200 mm common in Iraqi RC houses | rule of thumb |
| Ribbed (hollow-block, "hordi") slab total depth | 250–300 mm for 5–6 m spans | typical local practice |
| Ground slab build-up | hardcore 150–250, sand 50, polyethylene ≥ 0.25 mm, slab 100–150 + mesh | typical practice |

Local Iraqi/KRG codes and the structural engineer's design govern; these are preliminary sizes.

## Expert design rules
- **Grid first.** Keep spans 3.5–6 m for RC houses; align columns on both axes so beams are continuous (shorter
  depth, less deflection). Put columns inside walls (column width ≤ wall thickness + plaster where possible).
- **Columns:** ≥ 300 mm in seismic frames (Kurdistan region is seismically active); orient the long side to resist the
  weaker frame direction; chamfer arrises (20 mm) – sharp corners spall. Ties at half spacing near both ends
  (≈ max(h/6, column size, 450 mm)).
- **Beams:** drop beams (below the slab) are cheapest; hidden (flat) beams within the slab depth give flat ceilings
  but need the engineer's deflection/shear check. Beam width = wall above (200–250). Top of beam = top of slab.
- **Slabs:** thickness from the calculator, then round up to 10 mm; don't go below 120 mm. Cantilever balconies need
  l/10 and a drip at the edge. Openings for stairs: size them from the stair's headroom note (≥ 2032 mm clear).
  Trim openings > 300 mm with extra bars.
- **Ground floor:** never pour on topsoil – remove it, compact hardcore in layers, blind with sand so the DPM is not
  punctured, lap the polyethylene 300 mm, place the slab with mesh in the top third. In Duhok's wet winters add the DPM
  always; add 50 mm XPS under heated floors.
- **Levels:** ground slab top = FFL − (screed + tile) ≈ −100; typical storey 3200 FFL-to-FFL (slab 150 + clear 3050).

## Builders and calculators

```json
{"tool": "calculate", "calculator": "slab_thickness",
 "params": {"span": 5200, "system": "two_way_flat", "panel": "interior", "drop_panels": false}}
{"tool": "calculate", "calculator": "beam_depth", "params": {"span": 5000, "support": "one_end_continuous", "wall_thickness": 250}}
{"tool": "calculate", "calculator": "column_size", "params": {"service_load_kn": 1400, "fc_mpa": 28, "rho_pct": 1.5}}
```

### `column`
```json
{"tool": "build", "builder": "column",
 "params": {"origin": [4000, 3800, -300], "height": 3350, "shape": "rectangular", "size": [300, 500],
            "chamfer": 20, "rotation": 0, "material": "concrete_fair_face",
            "show_rebar": true, "bars": 8, "bar_dia": 16, "tie_dia": 10, "tie_spacing": 150, "cover": 40,
            "lap_above": true, "mark": "C-B2"}}
```
`origin` = column centre and base level (top of neck or of the slab below); `height` up to the top of the slab above
for a frame model. Circular: `"shape": "circular", "diameter": 450` (hoops instead of ties).

### `beam`
```json
{"tool": "build", "builder": "beam",
 "params": {"start": [0, 0], "end": [4500, 0], "top_z": 3200, "width": 250, "depth": 0,
            "support": "one_end_continuous", "trim_start": 150, "trim_end": 150,
            "show_rebar": false, "mark": "B1"}}
```
`depth: 0` = automatic from Table 9.3.1.1. The beam hangs below `top_z` (top of slab).

### `slab`
```json
{"tool": "build", "builder": "slab",
 "params": {"origin": [0, 0], "length": 12500, "width": 8000, "top_z": 3200, "thickness": 0,
            "system": "two_way_beams", "openings": [[5200, 5000, 2400, 3000]],
            "drop_panels": [], "soffit_plaster": 15, "show_rebar": false, "mark": "S1"}}
```
- `points` for any polygon instead of `origin/length/width`. `openings` = `[x, y, w, d]` rectangles in plan.
- `thickness: 0` = automatic (`slab_thickness`), using `span` (default the shorter side).
- `drop_panels: [[x, y], ...]` + `drop_size`, `drop_depth` for flat slabs.

### `ground_floor_slab`
```json
{"tool": "build", "builder": "ground_floor_slab",
 "params": {"origin": [0, 0], "length": 12500, "width": 8000, "top_z": -100, "slab": 120,
            "hardcore": 200, "sand": 50, "dpm": true, "insulation": 50, "screed": 0, "show_mesh": true}}
```

### Worked example – two-storey house, 4.5 m × 5.0 m bays (preliminary)
| Element | Calculation | Result |
|---|---|---|
| Two-way slab with beams, ln = 5000 − 250 = 4750, αfm > 2, β = 1.1 | 4750 × (0.8 + 420/1400)/(36 + 9 × 1.1) | 114 mm → use **150 mm** (practical) |
| Interior beam, l = 5000, one end continuous | 5000/18.5 × 1.0 | 270 → **300 × 250** min, 450–500 if it carries walls |
| Edge beam carrying 200 mm block wall | width = wall | **250 × 500** |
| Interior column, 2 floors + roof, tributary 22.5 m², ~13 kN/m² per level | 3 × 22.5 × 13 ≈ 880 kN | `column_size` → **300 × 300**, 4–8 T16 |
| Storey | FFL to FFL | 3200 (slab 150 + 3050 clear) |

### Layer table for `ground_floor_slab` (bottom → top)
| Layer | Thickness | Material key | Purpose |
|---|---|---|---|
| Compacted hardcore / gravel | 150–250 | `gravel` | capillary break, bearing |
| Sand blinding | 30–50 | hex `#D6C49C` | protects the DPM from punctures |
| Polyethylene DPM | 0.25–0.3 (drawn 2) | `polyethylene_sheet` | rising damp |
| XPS (optional) | 50 | `insulation_xps` | heated floors, floor comfort |
| RC slab + mesh in top third | 100–150 | `concrete` | the floor |
| Screed (optional) | 40–60 | `screed` | levels for tiles/stone |

### Naming and tagging
- Marks follow the drawings: columns `C-B2` (grid letter + number), beams `B1…`, slabs `S1` per floor.
- Everything here goes to tag `S02-Columns-Beams-Slabs`; ground-slab layers too (they are structure).
- Builders return `data` with `concrete_m3` and `rebar_kg` – sum them for a quick BOQ (`quantity-takeoff` skill).

## Procedure
1. Confirm the column grid and storey heights (FFL levels) with the user; run `setup_project`.
2. Calculators: `slab_thickness` (longest panel), `beam_depth` (longest span), `column_size` (most loaded column).
   Quote the results and their sources.
3. Foundations (`foundations` skill) → `ground_floor_slab` → columns from the neck top to the first-floor slab top.
4. Beams on every grid line at `top_z` = slab top, trimmed at the column faces.
5. `slab` per floor with the stair opening (`staircase` note gives the minimum opening) and shafts.
6. Repeat columns/beams/slab for each storey (columns continue from the previous slab top).
7. `capture_view`, `quantities` by tag `S02-Columns-Beams-Slabs`, report sizes and any warnings.

## Realism checklist
- Fair-faced concrete (`concrete_fair_face`) for exposed frame; plain `concrete` for slabs; plaster soffit if the
  ceiling is plastered.
- Columns with 20 mm chamfers, beams and slabs as separate solids (never one merged mesh).
- Openings are real holes; drop panels only at flat-slab columns.
- Ground slab shows every layer: gravel texture, sand, dark DPM line, concrete.
- Rebar (X-ray) only when the user wants a structural presentation – it is heavy.

## Verify
- `view_preset iso`, then `front` with walls hidden: beams line up under slabs, columns reach slab soffits.
- `list_entities` with `{"tag": "S02-Columns-Beams-Slabs"}` – sizes from `bounds_mm`.
- `quantities` → concrete m³ per storey; compare slab volume ≈ area × thickness.
- Check stair openings against the stair builder's headroom note.

## Common mistakes
- Using the clear span for one-way tables (they use span l) or the c/c span for two-way tables (they use clear ln).
- Beam `top_z` set to the soffit instead of the slab top → beams float above the slab.
- Columns smaller than 300 mm in a seismic frame; long side oriented the wrong way.
- Forgetting the DPM / sand blinding under ground slabs; pouring on topsoil.
- Openings drawn as separate boxes instead of `openings` (no real hole, wrong volume).
- Presenting these numbers as final design – they are preliminary; the engineer designs the reinforcement.

## Sources
- ACI 318-19 (SI) – Tables 7.3.1.1, 8.3.1.1, 8.3.1.2, 9.3.1.1, 20.5.1.3.1; §10.6.1.1, §18.7.2.1, §22.4.2.1,
  §25.7.2.1 – https://www.concrete.org/store/productdetail.aspx?ItemID=318U19
- Ground-slab build-up, practical minimum thicknesses, hordi slab depths, grid spans: typical practice (rule of thumb).
- Local Iraqi/KRG codes and the project's structural engineer govern.
