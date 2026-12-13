---
name: foundations
description: Design and build realistic reinforced-concrete foundations in SketchUp exactly as they are built on site - isolated pad footings (plain, stepped, sloped) with lean-concrete blinding, necks/pedestals, bottom mesh with hooks, column starter bars and ties, strip (wall) footings along a polyline, raft (mat) foundations with edge thickening, DPM and insulation, tie beams and ground beams, and a whole foundation grid in one call. Sizes footings from column load and soil bearing (ACI 318-19). Load it for any foundation, footing, substructure or excavation request. Triggers - foundation, footing, pad, raft, mat, tie beam, ground beam, blinding, rebar, أساسات، أساس، قواعد، قاعدة منفصلة، أساس شريطي، لبشة، حصيرة، ميدة، ميدات، جسور أرضية، رقبة العمود، خرسانة نظافة، حديد التسليح، حفريات.
---
# Foundations (الأساسات)

> بالعربية: هذه المهارة تصمم وتبني الأساسات الخرسانية المسلحة كما تُنفَّذ في الموقع: خرسانة النظافة، القواعد المنفصلة
> (عادية/مدرجة/مائلة)، رقبة العمود، شبكة حديد سفلية بخطافات، أشاير الأعمدة والكانات، الأساس الشريطي، اللبشة، والميدات
> (الجسور الأرضية) — مع حساب أبعاد القاعدة من حمل العمود وقدرة تحمل التربة. الكود المحلي العراقي/الإقليمي والمهندس الإنشائي هما المرجع النهائي.

## When to use
- The user asks for footings, foundations, substructure, a foundation plan, tie beams (ميدات), a raft (لبشة), or
  "show me the reinforcement / excavation".
- Before building columns: columns stand on necks whose top is the tie-beam level.
- When a quantity of concrete / rebar / blinding for the substructure is needed (`quantities`, builder `data`).

## Engineering standards

| Item | Value used | Source |
|---|---|---|
| Concrete cover, cast against and permanently exposed to earth | 75 mm | ACI 318-19 Table 20.5.1.3.1 |
| Cover, formed surfaces exposed to earth/weather, bars ≥ 19 mm / ≤ 16 mm | 50 / 40 mm | ACI 318-19 Table 20.5.1.3.1 |
| Depth of footing above bottom reinforcement | ≥ 150 mm | ACI 318-19 §13.3.1.2 |
| Minimum flexural steel in footings/slabs (fy = 420 MPa) | 0.0018 Ag | ACI 318-19 §7.6.1.1 / §8.6.1.1 |
| Two-way (punching) shear strength (square column) | φVc = 0.75 × 0.33 λs λ √f'c b0 d | ACI 318-19 §22.6.5.2, φ Table 21.2.1 |
| One-way shear without stirrups | Vc = 0.66 λs λ ρw^(1/3) √f'c bw d | ACI 318-19 Table 22.5.5.1 |
| Size-effect factor | λs = √(2 / (1 + 0.004 d)) ≤ 1 | ACI 318-19 §22.5.5.1.3 |
| Standard 90° hook extension | 12 db | ACI 318-19 Table 25.3.1 |
| Load combination for ultimate design | 1.2D + 1.6L (average ≈ 1.4–1.5 × service) | ACI 318-19 §5.3.1 |
| Bar mass | d²/162 kg/m (steel 7850 kg/m³) | standard BBS practice |
| Blinding (lean concrete) | 50–100 mm, C10–C15, projecting 100–150 mm | typical practice (rule of thumb) |
| Founding level (Duhok) | below fill/topsoil and the seasonal moisture zone, typically 1.2–2.0 m | typical practice – soil report governs |
| Lap length of column starters | ≈ 40–50 db above the neck/slab | typical practice (engineer's detail) |

Local Iraqi/KRG codes, the soil investigation report and the project's structural engineer always govern; everything
here is a preliminary design for modelling.

## Expert design rules
- **Bearing comes from the soil report**, never from a guess. If the user has none, say the default 150 kPa is an
  assumption (typical for stiff clay / dense gravel around Duhok) and flag it.
- **Size with service loads, design with factored loads.** `footing_size` does exactly that: area = P(1 + self-weight)/q_allow,
  then punching, one-way shear and flexure with Pu ≈ 1.5 P.
- **Equalise pressures** under all footings (same q, not same size) to limit differential settlement; corner and edge
  columns carry less load – use `corner_footing` overrides in `foundation_grid`.
- **Tie beams (ميدات)** connect every isolated footing in both directions: they restrain lateral movement in an
  earthquake (northern Iraq is seismically active), reduce differential settlement and carry the ground-floor walls.
  Typical 250×500 to 300×600, top flush with the neck top. Ground beams (`ground_beam`) carry walls just below DPC.
- **Neck (رقبة)** = column + 50 mm each side, from footing top to tie-beam top; it keeps the column out of the backfill.
- **Stepped / sloped footings** save concrete on big pads (> 2.5 m) but cost formwork; the sloped top must keep ≥ 250 mm
  at the edge and a flat 75 mm shelf around the neck for the formwork.
- **Strip footings** under load-bearing walls: width from wall load / bearing; main bars ACROSS the strip, distribution
  bars ALONG it; corners mitred so the reinforcement is continuous.
- **Raft** when footings would cover > ~50 % of the plan, on weak or variable soil, or with a basement: edge thickening
  (downstand) stiffens the perimeter and protects against frost/erosion; DPM under the raft; basements need tanking.
- **Never found on fill**, tree roots or the old topsoil; step footings if the founding level changes (step ≤ footing
  depth, rule of thumb).
- **Excavation**: allow 300–500 mm working space; batter the sides or shore them; keep water out (winter rain in Duhok).

## Builders and calculators

Size first, then build:

```json
{"tool": "calculate", "calculator": "footing_size",
 "params": {"service_load_kn": 900, "allowable_bearing_kpa": 150, "column": [400, 400], "fc_mpa": 25}}
```
Returns `length/width/depth`, `bars` ("T14 @ 150 mm both ways"), bearing pressure, punching and one-way shear checks.

### `isolated_footing`
```json
{"tool": "build", "builder": "isolated_footing",
 "params": {"origin": [0, 0, -1500], "length": 1800, "width": 1800, "depth": 500, "style": "stepped",
            "column": [400, 400], "neck_offset": 50, "neck_top_z": -300,
            "blinding": 100, "blinding_projection": 100, "cover": 75,
            "bar_dia": 14, "bar_spacing": 150, "starter_bars": 8, "starter_dia": 16,
            "show_rebar": true, "excavation": true, "working_space": 500, "ground_z": -150, "mark": "F1"}}
```
- `origin` = column centre in plan, `z` = UNDERSIDE of the footing (founding level; blinding goes below it).
- `service_load_kn > 0` sizes it automatically with `footing_size` (and `bearing_kpa`).
- `style`: `plain`, `stepped`, `sloped`. Rebar: bottom mesh both ways with 12db hooks, L-shaped starters resting on the
  mesh, two ties in the footing and ties @150 in the neck. Returns `concrete_m3`, `blinding_m3`, `rebar_kg`.

### `strip_footing`
```json
{"tool": "build", "builder": "strip_footing",
 "params": {"path": [[0, 0], [10000, 0], [10000, 8000], [0, 8000]], "closed": true,
            "width": 800, "depth": 350, "bottom_z": -1200, "stem": "block", "stem_width": 200,
            "stem_top_z": -100, "bar_dia": 12, "bar_spacing": 200, "long_bars": 4, "mark": "SF1"}}
```
`path` is the wall CENTRELINE. `stem`: `none`, `concrete`, `block` (foundation wall up to plinth/DPC level).

### `raft_foundation`
```json
{"tool": "build", "builder": "raft_foundation",
 "params": {"points": [[0, 0], [14000, 0], [14000, 9000], [6000, 9000], [6000, 12000], [0, 12000]],
            "thickness": 600, "top_z": -150, "edge_thickening": true, "edge_width": 800, "edge_depth": 300,
            "dpm": true, "insulation": 50, "bar_dia": 16, "bar_spacing": 200, "mark": "RF1"}}
```
Or a rectangle: `"origin": [0,0], "length": 12000, "width": 10000`. Meshes top & bottom are clipped to any polygon.

### `tie_beam` / `ground_beam`
```json
{"tool": "build", "builder": "tie_beam",
 "params": {"start": [0, 0], "end": [4500, 0], "top_z": -300, "width": 250, "depth": 500,
            "trim_start": 250, "trim_end": 250, "top_bars": 3, "bottom_bars": 3, "bar_dia": 16,
            "stirrup_dia": 10, "stirrup_spacing": 200, "mark": "TB-A12"}}
```
`trim_*` = half the neck size so the beam stops at the neck faces; bars run 40 db into the neck.

### `foundation_grid` (fastest way to a full foundation plan)
```json
{"tool": "build", "builder": "foundation_grid",
 "params": {"origin": [0, 0], "x_spacings": [4000, 4500, 4000], "y_spacings": [3800, 4200],
            "bottom_z": -1600, "neck_top_z": -300, "column": [400, 400],
            "footing": {"length": 1800, "depth": 500, "style": "plain"},
            "corner_footing": {"length": 1400, "depth": 450},
            "tie_beam": {"width": 250, "depth": 500}}}
```
Grid numbers run along X (1, 2, 3 …), letters along Y (A, B …); footings are marked `F-A1`, tie beams `TB-A12`.

### Calculators
| name | use |
|---|---|
| `footing_size` | pad size, depth, shear checks, bottom bars |
| `rebar_schedule` | `{"items": [[14, 2100, 26], [16, 2400, 8]]}` → kg per mark, totals with waste |
| `column_size` | neck/column size for the load (see `structural-frame`) |

## Procedure
1. Ask for (or assume and state): column loads or number of storeys, allowable bearing, founding depth, column grid.
   Rule of thumb when no loads: ~12–15 kN/m² per floor × tributary area.
2. `calculate footing_size` for an interior, an edge and a corner column; round to 50 mm; keep 2–3 footing types.
3. `build foundation_grid` (or individual `isolated_footing` + `tie_beam`). Use the same `neck_top_z` everywhere.
4. Strip footings under load-bearing walls / boundary walls with `strip_footing`.
5. `build ground_floor_slab` on top (see `structural-frame`), then columns from `neck_top_z`.
6. `capture_view` (see Verify), then `quantities` with tag `S01-Foundations` and sum the builders' `rebar_kg`.
7. Report: footing schedule (mark, size, depth, bars), concrete m³, blinding m³, steel kg, and the assumptions.

## Realism checklist
- Blinding visible as a darker lean-concrete skirt 100 mm wider than every footing and beam.
- Real bar diameters (T12–T16) as cylinders, 75 mm clear above the blinding, hooks turned up, starters lapping above
  the neck, ties with 135° hooks – seen in X-ray or section views.
- Necks slightly bigger than the columns; tie beams framing into necks, not into footings.
- DPM and insulation as thin separate layers under the raft; edge downstand at the perimeter.
- Excavation outline with working space and battered sides when presenting construction stages.
- Separate groups per element, all on tag `S01-Foundations`, named with their mark (`Footing F-A1 1800x1800x500`).

## Verify
- `view_preset iso` + `set_tag_visibility` (hide walls/roof) + `capture_view` – whole foundation plan.
- Section idea: `set_camera` low and close, eye at z ≈ -800 looking at one footing; X-ray the concrete with
  `run_ruby` only if the user wants to see bars (`model.rendering_options['ModelTransparency'] = true`).
- `quantities` with `{"tag": "S01-Foundations"}` → concrete/blinding volumes by material.
- Check every footing's `warnings` (bearing, cover, punching) and report them.
- Founding level consistent; neck tops = tie-beam tops; column starters line up with the column grid.

## Common mistakes
- Using the factored load to size the plan area (makes footings too big) or the service load for shear (unsafe).
- Forgetting blinding and cover → bars drawn touching the soil.
- Tie beams sitting on footings instead of framing into necks; tie beams missing in one direction.
- Footings of very different pressures side by side → differential settlement cracks.
- Mixing up `origin z` (underside of footing) with natural ground level.
- Drawing a raft without DPM / edge thickening, or leaving the slab level with the ground (no step to FFL).
- Ignoring the soil report and the engineer – always state "preliminary".

## Sources
- ACI 318-19, *Building Code Requirements for Structural Concrete* (SI), §13.3.1.2, Table 20.5.1.3.1, §22.5, §22.6,
  Table 25.3.1, §7.6.1.1 – https://www.concrete.org/store/productdetail.aspx?ItemID=318U19
- ACI 318-19 §5.3.1 load combinations (same document).
- Bar mass d²/162 kg/m: from steel density 7850 kg/m³ (π/4 · d² · 7850 / 10⁶) – standard bar-bending-schedule practice.
- Blinding, neck, tie-beam proportions, founding depth: typical practice (rule of thumb) – confirm with the
  structural engineer and the soil investigation report.
- Local codes: Iraqi building and concrete codes and KRG requirements take precedence over these defaults.
