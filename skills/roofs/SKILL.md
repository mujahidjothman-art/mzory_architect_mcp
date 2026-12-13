---
name: roofs
description: Design and build realistic roofs in SketchUp - flat concrete roofs with the full waterproofing build-up laid to falls (screed to falls, bitumen membrane with upstand, XPS insulation as an inverted or conventional roof, protection screed, roof tiles or gravel), parapets with sloped stone coping and drip grooves, roof outlets or scuppers with hopper heads and downpipes; and pitched gable or hip roofs (inclined RC slab or timber rafters and deck, clay tiles, ridge and hip caps, fascia and barge boards, gutters and swan-neck downpipes, gable walls). Uses BS 6229:2018 / IBC 2021 §1507 for falls. Load it for any roof, terrace, parapet, drainage or tile-roof request. Triggers - roof, flat roof, pitched roof, gable, hip, parapet, coping, waterproofing, insulation, gutter, سطح، سقف السطح، عزل، عزل مائي، عزل حراري، ميول، تصريف، مزراب، ستارة السطح، دروة، جملون، سقف مائل، قرميد، مزاريب.
---
# Roofs (السطوح والأسقف)

> بالعربية: هذه المهارة تبني السطح المستوي بطبقاته الحقيقية: خرسانة الميول، العزل المائي (بيتومين) مع رفعه على الستارة،
> العزل الحراري XPS، طبقة الحماية، والكاشي أو الحصى، مع الستارة (الدروة) والغطاء الحجري بميل وخط تقطير، والمزاريب
> أو مصارف السطح؛ والسقف المائل الجملون أو الهرمي بالقرميد والميازيب. الكود المحلي والمهندس هما المرجع النهائي.

## When to use
- Any roof: flat RC roof of an Iraqi/Kurdish house, roof terrace, parapet, pitched tile roof, villa hip roof.
- Questions about roof falls, screed thickness, number of outlets, insulation position, parapet height.
- After the top slab (`structural-frame`) and walls; before facade decoration (coping/cornices).

## Engineering standards

| Item | Value | Source |
|---|---|---|
| Flat roof minimum finished fall | 1:80 (1.25 %) | BS 6229:2018 |
| Flat roof design fall (to achieve 1:80 after tolerances/deflection) | 1:40 (2.5 %) | BS 6229:2018 |
| Minimum slope, built-up / modified bitumen / single-ply membranes | ¼ in per 12 in (2 %) | IBC 2021 §1507.10.1–§1507.13.1 |
| Clay & concrete tiles, minimum slope (with double underlayment below 4:12) | 2½:12 (≈ 12°) | IBC 2021 §1507.3.2 |
| Membrane upstand above finished roof | ≥ 150 mm | typical practice (BS 6229 guidance) |
| Secondary (overflow) drainage where parapets trap water | required | IPC 2021 §1108 |
| Guard (parapet) on an accessible roof | ≥ 1067 mm (42 in) | IBC 2021 §1015.3 |
| Local parapet practice | 900–1200 mm, block 200 mm, plastered, stone coping | typical local practice |
| Screed at the outlet | 30–50 mm minimum | rule of thumb |
| Outlet spacing / number | ≥ 2 per roof (or 1 + overflow), ≤ 15–20 m apart | rule of thumb |
| Rain flow | Q (L/s) = A (m²) × i (mm/h) / 3600 | rational method (use local rainfall data) |
| Pitched roof overhang | 450–750 mm eaves, 200–400 mm verges | typical practice |

The structural engineer designs the roof slab; local Iraqi/KRG codes govern.

## Expert design rules (Duhok climate)
- **Hot dry summers (45 °C+), cold wet winters, occasional snow**: every flat roof needs falls, a membrane, insulation
  and a light reflective finish. A level roof ponds and leaks.
- **Inverted roof (insulation above the membrane)** is the default here: the XPS shades the bitumen from UV and
  50 °C thermal cycling, so the membrane lasts much longer. Conventional (insulation below) needs a vapour control layer.
- **Falls**: design at 2–2.5 %; the longest drainage path sets the screed thickness: t_max = t_min + L × slope. For long
  roofs use lightweight (foam/perlite) screed, or split the roof into several falls / a valley to cut the dead load.
- **Outlets/scuppers at the low edge**, never in a corner where the membrane folds; a scupper through the parapet
  with a hopper head and downpipe is the common local detail ("مزراب"); add an overflow scupper 50 mm higher.
- **Parapet**: membrane turned up ≥ 150 mm and tucked into a chase or under a flashing; coping wider than the wall
  with drip grooves both sides and the top falling to the roof so dirt doesn't streak the facade.
- **Pitched roofs**: 25–35° for clay tiles; overhangs shade south windows in summer; gutters on every eave with
  downpipes taken back to the wall by a swan neck. Inclined RC slabs (common in Kurdistan) get the tiles on battens
  over a membrane; timber roofs need ventilation at eaves and ridge.

## Builders and calculators

```json
{"tool": "calculate", "calculator": "roof_falls",
 "params": {"drainage_length": 9600, "slope_pct": 2, "min_thickness": 40, "roof_area_m2": 120,
            "rain_intensity_mm_h": 75}}
```
→ rise, maximum/average screed thickness, screed m³, fall ratio, rain flow (L/s), minimum outlets.

### `flat_roof`
```json
{"tool": "build", "builder": "flat_roof",
 "params": {"origin": [0, 0], "length": 12500, "width": 10000, "slab_top_z": 6400,
            "include_slab": false, "system": "inverted", "fall_direction": "y-", "slope_pct": 2,
            "screed_min": 40, "membrane": 4, "insulation": 50, "protection": 30,
            "finish": "tiles", "finish_thickness": 25,
            "parapet": true, "parapet_height": 1200, "parapet_thickness": 200,
            "parapet_material": "plaster_white", "coping_material": "stone_limestone", "coping_overhang": 50,
            "upstand": 150, "drain_type": "scupper", "drains": 0, "ground_z": 0, "mark": "R1"}}
```
- `points` for any polygon roof (outer face of the parapet). `fall_direction`: the edge the water flows to
  (`x-`, `x+`, `y-`, `y+`) or `four_way` to a central outlet (rectangles).
- `drain_type`: `scupper` (through the parapet with hopper + downpipe to `ground_z`), `outlet` (grating + dome +
  pipe stub through the slab), `none`. Returns finished roof levels, parapet height above the finish, screed m³.

### `pitched_roof`
```json
{"tool": "build", "builder": "pitched_roof",
 "params": {"origin": [0, 0, 6400], "length": 14000, "width": 10000, "type": "hip", "pitch": 30,
            "ridge_axis": "auto", "overhang": 600, "verge_overhang": 300,
            "structure": "rc_slab", "slab_thickness": 150, "covering": "roof_tile_terracotta",
            "covering_thickness": 50, "ridge_cap": true, "fascia": true, "gutters": true,
            "gable_walls": true, "wall_thickness": 200, "wall_material": "stone_limestone", "mark": "PR1"}}
```
- `origin` = min corner of the OUTER wall face at wall-plate (eave) level. `type`: `gable` or `hip`.
- `structure: "timber_rafters"` draws rafters (`rafter` [50, 175] @ `rafter_spacing`), hip rafters, ridge beam and a
  22 mm deck. Covering keys: `roof_tile_terracotta`, `roof_tile_grey`.

### Worked example – 12.5 × 10 m roof, falls to the south parapet
| Item | Value |
|---|---|
| Drainage length (inside parapets + upstand) | 10000 − 2 × 204 = 9592 mm |
| Screed | 40 mm at the scuppers → 40 + 0.02 × 9592 = **232 mm** at the north parapet (avg ≈ 136 mm) |
| Build-up over the screed | membrane 4 + XPS 50 + protection 30 + tiles 25 = **109 mm** |
| Finished roof | +3.349 (low) to +3.541 (high) over a +3.200 slab top |
| Parapet 1200 above slab | **859 mm** above the highest finish → raise to ≥ 1410 mm if the roof is used (IBC 1067) |
| Rain flow (75 mm/h, 120 m²) | 120 × 75 / 3600 = **2.5 L/s** → 2 scuppers + 1 overflow |

### Flat roof layers (inverted, top → bottom)
| Layer | Typical | Key | Note |
|---|---|---|---|
| Roof tiles (cement/terrazzo "كاشي") or gravel | 20–30 / 50 | `roof_tiles_flat` / `gravel` | light colour reflects summer sun |
| Protection screed over geotextile | 30–50 | `screed` | spreads foot traffic over the XPS |
| XPS insulation | 50–80 | `insulation_xps` | closed-cell, takes wetting |
| Bitumen membrane, 2 layers | 4–8 | `waterproofing` | turned up ≥ 150 mm |
| Screed to falls | 30–250 | `screed` | lightweight on long falls |
| RC roof slab | 150–200 | `concrete` | `structural-frame` |

### Pitched roof geometry
- Rise = (span/2) × tan(pitch); rafter length = (span/2 + overhang)/cos(pitch).
- Hip roofs with equal pitches: hips in plan at 45°, ridge length = length − width.
- Eave soffit level = wall plate − overhang × tan(pitch) – check it clears window heads.

## Procedure
1. Get the roof outline, top-of-slab level, use (accessible terrace or not), style (flat/gable/hip), outlet location.
2. Flat: `calculate roof_falls` with the longest drainage path; choose `fall_direction` toward the street/yard side
   where downpipes can discharge; confirm the parapet height (≥ 1067 mm above the finish if accessible).
3. `build flat_roof` (or `pitched_roof`) on top of the slab built with `slab`.
4. `capture_view` iso; then close-ups of the parapet/coping and a scupper.
5. Report: build-up (top→bottom), finished levels, screed thickness range, outlets/scuppers, parapet height above
   the finished roof, and warnings.

## Realism checklist
- Every layer is a separate solid with its own material: screed (wedge), black membrane, blue XPS, protection
  screed, roof tiles (600 mm texture) or gravel.
- Membrane upturn visible behind the parapet; coping overhangs both faces with drips, top falls inward.
- Scuppers with aluminium hopper heads and downpipes with a swan neck to the wall and a shoe at the ground.
- Pitched roofs: real overhangs, fascia/barge boards, half-round gutters, ridge/hip cap tiles, gable walls closing the
  triangle, tile texture on the slope.
- Tag `A05-Roof`.

## Verify
- `view_preset iso`, `capture_view`; `front` view shows the parapet height and the coping.
- Data: `finished_level_low/high` – the highest point must stay ≥ 150 mm below the top of the upstand; parapet height
  above the finish reported.
- `quantities {"tag": "A05-Roof"}` → screed, insulation, tile volumes (divide by thickness for m²).
- Pitched: ridge level from the data matches the elevation drawings; eaves don't clash with windows.

## Common mistakes
- No falls, or falls toward the wall of a neighbour / over the front door.
- Insulation under a bitumen membrane exposed to the sun (blisters, short life) – prefer inverted.
- Outlets in corners or at the high side; only one outlet and no overflow.
- Parapet measured from the slab, not from the finished roof (loses 150–300 mm of guard height).
- Coping flush with the wall (no drip) → streaked facades.
- Tiles on a pitch below the maker's minimum; gutters without downpipes.

## Sources
- BS 6229:2018 *Flat roofs with continuously supported flexible waterproof coverings – Code of practice* (1:80 finished,
  1:40 design falls) – summary by IKO: https://ikogroup.co.uk/news-advice/what-is-the-minimum-drainage-falls-for-a-single-ply-flat-roof/
- IBC 2021 Chapter 15, §1507.3.2, §1507.10.1–§1507.13.1 –
  https://codes.iccsafe.org/content/IBC2021P1/chapter-15-roof-assemblies-and-rooftop-structures
- IBC 2021 §1015.3 guards – https://codes.iccsafe.org/content/IBC2021P1/chapter-10-means-of-egress
- IPC 2021 §1108 secondary (emergency overflow) roof drains – https://codes.iccsafe.org/content/IPC2021P1
- Parapet, coping, outlet spacing, overhangs: typical practice (rule of thumb). Local Iraqi/KRG codes govern.
