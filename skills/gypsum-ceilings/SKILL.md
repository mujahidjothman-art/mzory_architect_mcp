---
name: gypsum-ceilings
description: Designs and builds realistic suspended gypsum-board (drywall) false ceilings in SketchUp – flat with shadow gap, perimeter bulkhead, LED cove (indirect light) with lip and wash, double tray, floating panel with hidden LED, coffered ceilings with stepped mouldings and gold bead, and classical cornices – with plenum checks for downlights and AC ducts, clear-height checks, downlight layout and framing guidance. Load it for any false ceiling, suspended ceiling, cove light, bulkhead, coffer or cornice request. Arabic triggers – جبس بورد، جبسن بورد، سقف ثانوي، سقف مستعار، سقف معلق، ديكور جبس، إنارة مخفية، كوف لايت، بلكهيد، سقف بطبقتين، كورنيش، كرانيش، سبوت لايت. Also: Design DNA from reference images (ceiling / Design DNA).
---
# Gypsum-board ceilings (أسقف الجبس بورد)

> بالعربية: هذه المهارة تصمم وتبني أسقف الجبس بورد بشكل واقعي: سقف مستوٍ مع فاصل ظل، بلكهيد محيطي، سقف بإنارة مخفية (كوف) مع الشفة والإضاءة المنعكسة، سقف بطبقتين، لوح معلق، سقف كيسون (مربعات) وكرانيش كلاسيكية، مع فحص الفراغ فوق السقف للسبوتات ومجاري التكييف والارتفاع الصافي.

## When to use
- "Design a gypsum ceiling for the living room", "cove lighting", "drop ceiling to hide the AC duct", "coffered ceiling", "cornice".
- "سقف جبس للصالة"، "إنارة مخفية"، "تنزيل السقف للتكييف"، "كرانيش جبس".
- Before modelling ceilings: check how low the ceiling must come with `ceiling_drop_guide`.

## Engineering standards

| Item | Value | Source |
|---|---|---|
| Ceiling height, habitable rooms | ≥ 2134 mm (7 ft) | IRC 2021 §R305.1 |
| Ceiling height, bathrooms / toilets | ≥ 2032 mm (6 ft 8 in) | IRC 2021 §R305.1 |
| Gypsum board | 12.5 mm standard; moisture-resistant (MR, "green") board in kitchens and bathrooms; fire-rated (Type X / F) where a rating is needed | EN 520 board types / typical practice |
| Hanger and main-channel spacing | ≤ 1200 mm c/c | Typical practice (Knauf D112 / Gyproc MF-type systems – use the manufacturer's tables) |
| Furring channel spacing | 400–500 mm c/c for 12.5 mm board | Typical practice (manufacturer's tables govern) |
| Plenum for recessed downlight | fitting depth + ~25 mm + framing (≈ 130–160 mm for an 80 mm fitting) | Typical practice |
| Plenum for AC duct | duct + insulation + ~50 mm + framing; run ducts inside the bulkhead band | Typical practice |
| Step band → field | 150–300 mm | Typical practice |
| Cove opening / depth / lip | 100–150 / 150–200 / 40–60 mm; LED ≥ 50 mm behind the lip | Typical practice |
| Cove LED | 10–14 W/m, 2700–3000 K, aluminium profile with diffuser | Typical practice |
| Shadow gap | 10–20 mm wide, 15–20 mm deep, aluminium trim | Typical practice |
| Downlight spacing | ~1.0–1.5 × mounting height; 300–600 mm from walls | Typical practice |
| Access panels | 600 × 600 under AC units, valves, junction boxes | Typical practice |

Local rule: Iraqi / Kurdistan Region codes, the fire authority and the manufacturer's system details govern;
hangers are fixed to the structural slab with anchors approved for the load — never to the board or ducts.

## Expert design rules
- **Start from the slab.** Typical Duhok concrete-frame houses have 3.1–3.3 m floor-to-slab. Keep the main field as high as the downlights allow (often 2950–3050) and drop only a perimeter band (2650–2800) where AC ducts and curtain boxes run.
- **Cove proportions** read best when the band is 500–700 mm wide and the step 200–300 mm; the LED must be invisible from any seat (lip ≥ 40 mm above the LED).
- **Big rooms (> 25 m²)**: cove or double tray; **medium (12–25 m²)**: bulkhead or single cove; **small rooms / corridors**: flat with shadow gap and 2–3 downlights; **bathrooms**: flat MR board, IP-rated downlights.
- **Follow the furniture**: the central field or floating panel is centred over the bed, the dining table or the seating group, not necessarily the room.
- **Curtain box (pelmet)**: 150–200 mm wide slot in the band over windows so curtain rods disappear (model with `generic_box` or leave the band open there).
- **Classical rooms**: coffers or a double tray with `stucco_ornament` cornice and a `gold_leaf` bead; keep at least 2.8 m under the beams.
- **Light layers**: cove = ambient glow (warm 2700–3000 K); downlights = task; avoid a grid of 20 downlights — fewer, well placed (over tables, worktops, art).
- **Lines**: align bands with walls, beams and kitchen wall-unit fronts; avoid band edges that cut a window head.

### By room (rule of thumb)
| Room | Style | Field / band (mm, slab 3200) | Notes |
|---|---|---|---|
| Living / majlis 5 × 7 m | `cove` or `double_tray` | 3000 / 2750, band 600–800 | AC duct in the band, linear slot diffusers in the band fascia |
| Bedroom 4 × 4.5 m | `cove` or `floating_panel` | 2950 / 2700 | panel or field centred over the bed, no downlight above the pillow |
| Kitchen | `bulkhead` | 2800 / 2600 | band over the wall units; MR board; downlights 500 mm in front of the units |
| Bathroom | `flat` | 2500–2600 | MR board, fan duct above, IP44+ downlights |
| Corridor | `flat` or `bulkhead` | 2600–2700 | shadow gap; downlights every 1.2–1.5 m |
| Formal dining / reception | `coffered_ceiling` + `ceiling_cornice` | 3000 | chandelier at the central coffer |

### Palettes (material keys)
| Style | Board / paint | Trim / accents |
|---|---|---|
| Modern minimal | `gypsum_board` | `aluminium_dark` shadow gap, warm cove |
| Warm wood accent | `gypsum_board` + `oak` slats in the field (`wall_panelling` laid flat) | `steel_black` |
| Modern classic | `gypsum_board` coffers | `stucco_ornament` cornice, `gold_leaf` bead |
| Luxury dark | `paint_*` dark field inside a white band | `brass_brushed` trims |

## Builders and calculators
Plan first:
```json
{"tool": "calculate", "calculator": "ceiling_drop_guide",
 "params": {"slab_height": 3200, "field_height": 3000, "band_height": 2750, "downlight_depth": 80, "duct_height": 250, "room": "living"}}
```
Result gives plenum above the field and the band, the maximum field height, clear-height checks (IRC R305.1),
the step check, and typical cove / shadow-gap / framing values.

Ceiling over any room polygon (points = inside wall faces, mm):
```json
{"tool": "build", "builder": "gypsum_ceiling",
 "params": {"points": [[0, 0], [5000, 0], [5000, 7000], [0, 7000]], "style": "cove",
            "field_height": 3000, "band_height": 2750, "band_width": 700, "cove_depth": 150, "cove_opening": 120,
            "shadow_gap": 15, "slab_height": 3250, "led": true, "downlights": true, "downlight_spacing": 1200}}
{"tool": "build", "builder": "gypsum_ceiling",
 "params": {"points": [[0, 0], [4500, 0], [4500, 4000], [0, 4000]], "style": "floating_panel",
            "field_height": 2950, "band_height": 2700, "band_width": 900, "slab_height": 3200}}
{"tool": "build", "builder": "gypsum_ceiling",
 "params": {"points": [[0, 0], [6000, 0], [6000, 3000], [3500, 3000], [3500, 5500], [0, 5500]], "style": "double_tray",
            "field_height": 2950, "band_height": 2700, "tray_inset": 600, "tray_rise": 120, "hangers": true}}
```
Styles: `flat` (one field + shadow gap), `bulkhead` (perimeter band at `band_height`, field at `field_height`),
`cove` (band + hidden LED + lip + wash), `double_tray` (cove + raised inner tray with edge glow),
`floating_panel` (panel hung at `band_height` with LED on its top edge).

Coffered ceiling and cornice:
```json
{"tool": "build", "builder": "coffered_ceiling",
 "params": {"origin": [0, 0, 0], "size": [4800, 4000], "ceiling_height": 3000, "beam_depth": 180, "beam_width": 180,
            "bay": 1200, "material": "gypsum_board", "accent_material": "gold_leaf"}}
{"tool": "build", "builder": "ceiling_cornice",
 "params": {"points": [[0, 0], [4800, 0], [4800, 4000], [0, 4000]], "height": 3000, "profile": "classic",
            "projection": 120, "drop": 120, "material": "stucco_ornament"}}
```

### Cove section (what the builder models, default values)
```
 slab soffit  ─────────────────────────────────────────────  +3250
                     plenum ≥ 130 mm for 80 mm downlights
 field board  ═══════════════════════╗ (field overhangs the cove by cove_depth 150)   +3000
                         light wash ░░░░║
                                        ║ cove back
       LED strip 12 mm ▪                ║   ← opening 120 mm
 lip 45 mm  ║                           ║
 band fascia║═══════════════════════════╝ band 700 wide                         +2750
 shadow gap 15 mm ▐ wall
```
- Fascia height = field − band − opening (here 3000 − 2750 − 120 = 130 mm).
- The builder refuses a cove when field − band < opening + 50, or when the band is too narrow for the cove depth.

### Worked example – 5 × 7 m majlis, slab at 3250, 250 mm AC duct along the long walls
1. `ceiling_drop_guide` with `slab_height` 3250, `field_height` 3050, `band_height` 2800, `duct_height` 250:
   field plenum 188 mm ≥ 132 → OK; band plenum 438 mm ≥ 354 → duct fits in the band; step 250 mm → OK.
2. `gypsum_ceiling` style `cove`, band 800 wide (duct + linear diffuser), `downlight_spacing` 1400 along the band.
3. `ceiling_cornice` not needed with a cove; add a curtain box over the window wall.
4. Tell the user: field +3050, band +2800, ~19 m of LED (cove perimeter: 2 × (3.7 + 5.7) m), downlights count from the note.

## Procedure
1. Get the slab soffit height (from the structure model or the user), beams, AC unit and duct routes, curtain positions.
2. Run `ceiling_drop_guide`; agree field and band heights with the user; fix failing checks (raise the field, move ducts into the band).
3. Build `gypsum_ceiling` per room with the room polygon (wall faces). Use `coffered_ceiling` + `ceiling_cornice` for classical rooms.
4. Place light: downlights come with the builder; add pendants/chandeliers separately; check lux with the lighting skill if available.
5. `capture_view` at eye level looking up ~20° and a section view; show the user the cove from the main seat.
6. Report board area (note in the build result), number of downlights, LED metres (= cove perimeter) and access panels.

## Realism checklist
- Shadow-gap line at the wall (dark aluminium trim) – the single biggest realism detail of modern ceilings.
- Cove: fascia, lip, back wall and a soft warm glow on the field; LED never visible.
- Field slightly overhangs the cove (the builder does this) so the light washes upward.
- Downlights with a trim ring and dark lens, aligned on a grid or on the band centreline.
- Different materials only where real: painted gypsum everywhere, wood or dark paint as an accent.
- Cornice continuous around the room with mitred corners (the builder sweeps one closed path).

## Verify
- `ceiling_drop_guide` checks all `ok`; lowest ceiling ≥ 2134 mm (≥ 2032 in bathrooms), comfortable ≥ 2.6 m in living rooms.
- Section `capture_view`: plenum above the field ≥ downlight depth + 25 + framing; ducts fit in the band.
- `quantities` by tag `A08-Ceilings`; LED length ≈ cove perimeter; count downlights in the build note.

## Common mistakes
- Dropping the whole ceiling 400 mm to hide one duct – drop a band instead.
- Cove with no lip (LED dots visible) or a lip too high (no light comes out).
- Downlights in the cove band shining onto the TV or directly above the bed pillows.
- Bands that do not align with walls/beams, making the room look crooked.
- Ordinary board in bathrooms; no access panels under AC units and valves.
- Forgetting the curtain box: rods end up screwed to the gypsum fascia.

## Design DNA: ceilings from reference images (ceiling-design)
**When:** reproducing the ceiling of a reference: levels, coves, linear light slots, rafts. Read the project's `analysis/<project>/design_dna.json` (shared patterns) and the style file `styles/<style_key>.json` first; open the per-image `analysis/<project>/<image>.json` for exact values.

**Honesty rule (mandatory).** Every value taken from a reference image is tagged **[visible]**, **[inferred]** (give the evidence) or **[assumed]** (give the standard). Sizes read from an image carry ±15-20 % unless the user gave a real dimension, which always wins. Never present an assumption as a fact; say it to the user.

**Rules**
1. The references use three ceiling types: perimeter raft (band) with a cove at the edge of the central tray
   (most living rooms, majlis); floating raft over an island or a seating group (kitchens k04, k08); flat ceiling
   with recessed black linear slots or magnetic track (l05, l06, l12, l14).
2. Cove geometry: drop 150-350 mm; lip 40-60 mm high; free gap between the lip and the ceiling ≥ 100-150 mm so the
   light spreads (smaller gaps make a hard line); LED 10-14 W/m aimed up and inward.
3. Linear slot: 50 mm wide, 80 mm deep profile, flush with the board; keep 300-600 mm from walls.
4. Board on galvanised channels (EN 13964 / manufacturer systems): hangers ≤ 1200 mm, channels 400-600 mm.
5. Save the section as a closed profile in cm (it is validated: no self-crossing, no spurs) and sweep it.

**Example section (l07, cm, origin at the tray soffit):**
`(0,-35) (28.5,-35) (28.5,-28) (33.5,-28) (33.5,-35) (100,-35) (100,-18) (1.2,-18) (1.2,-14) (0,-14)`
- band 1.0 m wide, 35 cm drop, recessed track at 28.5-33.5, cove lip at x 0-1.2.

**Tools**
| Tool | Status | Use today |
|---|---|---|
| `create_molding` | phase 4 | `build` → `sweep_moulding` with the points (`custom_profile`, mm), or `ornament_profile` |
| `build` | available | gypsum ceiling builders of this skill (raft, cove, bulkhead) |
| `calculate_lighting` | phase 4 | `lighting_lumen_method` (cove counted as indirect, UF ≈ 0.2) |
Tools marked *phase 4* are being added to this server (Design DNA tools); until they are listed by the server, use the tool in the right-hand column.

## Sources
- IRC 2021 §R305.1 Minimum ceiling height – https://codes.iccsafe.org/content/IRC2021P2/chapter-3-building-planning
- EN 520:2004+A1:2009 Gypsum plasterboards – definitions and requirements (board types A, F, H, …).
- Knauf D112 and Saint-Gobain Gyproc MF ceiling system guides – framing and hanger spacings (typical practice; use the current manufacturer tables for the actual product).
- Local rule: Iraqi / Kurdistan Region codes, the fire authority and the structural engineer (anchors to the slab) take precedence.
- EN 13964:2014 Suspended ceilings - requirements and test methods.
