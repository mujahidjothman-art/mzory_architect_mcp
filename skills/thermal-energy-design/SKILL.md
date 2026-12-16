---
name: thermal-energy-design
description: Thermal comfort and energy for Duhok's climate (hot dry summers, cold winters) - wall and roof U-values with insulation layers, glazing ratio per orientation, glass type (U-value, SHGC), overhangs and shading for the south and west, thermal bridges at columns, beams and slab edges, roof insulation, orientation and cross-ventilation, and how these choices cut the AC and heating loads. Uses wall_u_value, window_wall_ratio, overhang_design, sun_position, daylight_ventilation_check, wall (insulation_thickness), flat_roof and set_shadows. Triggers - insulation, thermal, U-value, energy, energy efficient, heat gain, shading, sun protection, double glazing, thermal bridge, passive design, orientation, عزل حراري، كفاءة الطاقة، معامل الانتقال الحراري، تظليل، كاسرات شمس، زجاج مزدوج، جسر حراري، توجيه المبنى، تصميم مناخي.
---
# Thermal and energy design (العزل الحراري وكفاءة الطاقة)

> بالعربية: صيف دهوك حار جداً وشتاؤها بارد. هذه المهارة تختار طبقات العزل للجدران والسقف وتحسب
> معامل الانتقال الحراري U. وتضبط نسبة الزجاج في كل واجهة ونوعه، وتصمّم الكاسرات للجنوب والغرب.
> وتعالج الجسور الحرارية عند الأعمدة والجسور، فيقل حمل التكييف والتدفئة.

## When to use
- At concept (orientation, glazing ratio), at wall/roof design (`walls`, `roofs`), at window design
  (`doors-windows`), and before `hvac-air-conditioning` (a better envelope means smaller units).

## Engineering standards
| Item | Reference value | Source |
|---|---|---|
| Opaque mass wall (with insulation) | U ≤ 0.098 Btu/h·ft²·°F ≈ **0.56 W/m²K** | IECC 2021 Table R402.1.2, climate zone 3 (yardstick) |
| Ceiling / roof | U ≤ 0.026 ≈ **0.15 W/m²K** (insulation above deck 0.039 ≈ 0.22) | IECC 2021 Table R402.1.2, CZ 3 |
| Windows | U ≤ 0.30 ≈ **1.7 W/m²K**, SHGC ≤ **0.25** | IECC 2021 Table R402.1.2, CZ 3 |
| Plain 200 mm hollow block + plaster | U ≈ 2.2–2.6 W/m²K (no insulation) | calculator `wall_u_value` |
| Window-to-wall ratio | west: 10–15 %; the calculator gives the recommended range for each orientation | calculator `window_wall_ratio` (typical practice) |
| Overhang depth | from the real sun angles of Duhok on 21 June / 21 Dec | calculator `overhang_design` (NOAA sun position) |

The IECC climate-zone-3 values are **a yardstick**, not the law in Iraq. Duhok's climate is assumed to be
close to a hot-summer/cool-winter zone; the Iraqi building energy requirements, where adopted, govern.

## Expert design rules
- **Orientation first, insulation second, AC last.** Long facades north–south; service rooms, stairs and
  garages on the west as a buffer; bedrooms away from the west.
- **West is the hardest facade**: small windows, vertical fins or deep reveals, light colours; an overhang
  alone does not stop a low afternoon sun.
- **South**: horizontal overhang sized with `overhang_design` — full shade in June, sun in December.
- **Roof** gives the biggest single gain in summer: 50–75 mm XPS on top (inverted roof) or under the screed,
  plus a light-coloured finish.
- **Thermal bridges**: wrap columns and beam faces in the façade with the same insulation (or a 30–50 mm board
  under the plaster); otherwise mould lines appear on the inside in winter.
- **Glass**: double glazing with low-E / solar-control on S and W; frames with thermal breaks.
- **Night ventilation**: openable windows on two opposite sides of each main room (`daylight_ventilation_check`).

## Builders and calculators
```json
{"tool": "calculate", "calculator": "wall_u_value",
 "params": {"layers": [{"material": "cement_plaster", "thickness": 20}, {"material": "block_hollow_200", "thickness": 200},
                       {"material": "xps", "thickness": 50}, {"material": "gypsum_plaster", "thickness": 15}]}}
```
Result: R ≈ 1.90 m²K/W → **U ≈ 0.53 W/m²K** (meets the 0.56 yardstick). The same wall without the 50 mm XPS is
≈ 2.3 W/m²K, more than four times the heat flow.

```json
{"tool": "calculate", "calculator": "overhang_design",
 "params": {"facade_azimuth": 270, "window_height": 1500}}
```
Result for a west window: the sun reaches it only after noon; a horizontal overhang needs ≈ 860 mm at 14:00 and
cannot stop the later, lower sun. **Add vertical fins or shutters on the west.**

```json
{"tool": "calculate", "calculator": "window_wall_ratio",
 "params": {"facade_length": 12000, "facade_height": 6600, "orientation": "west"}}
```

```json
{"tool": "build", "builder": "wall",
 "params": {"start": [0, 0], "end": [6000, 0], "height": 3200, "thickness": 200, "insulation_thickness": 50,
            "exterior_finish": "stone", "name": "W-ext insulated"}}
```

## Procedure
1. Orientation and zoning check on the massing (`sun_position`, `set_shadows` 21 June 15:00 and 21 Dec 12:00).
2. Choose the wall and roof build-ups; run `wall_u_value`; note the U-values on the drawings.
3. Glazing ratio per facade (`window_wall_ratio`) and glass spec; shading per facade (`overhang_design`).
4. Model insulation in the walls (`insulation_thickness`) and on the roof; wrap columns and beams at the facade.
5. Pass the improved envelope to `hvac-air-conditioning` (use `sun: "shaded"` where shading is real).

## Common mistakes
- Insulating the walls but not the roof slab.
- Big west-facing glass in the living room "for the view" with no fins.
- Concrete columns and ring beams left uninsulated in an insulated wall.

## Sources
- UpCodes – IECC Table R402.1.2 maximum assembly U-factors – https://up.codes/viewer/utah/iecc-2024/chapter/RE_4/re-residential-energy-efficiency
- Utah Clean Energy – 2021 IECC U-factor table by climate zone (zone 3: windows 0.30, SHGC 0.25, mass wall 0.098) – https://hub.utahcleanenergy.org/wp-content/uploads/2025/10/UPD_Maximum-Assembly-U-Factors-and-Fenestration-Window-Requirements-for-Utah-Climate-Zones-.pdf
- ISO 6946:2017 – Building components – Thermal resistance and thermal transmittance – calculation method
- NOAA GML – Solar position equations – https://gml.noaa.gov/grad/solcalc/solareqns.PDF
- Local rule: Iraqi building energy requirements, where adopted, take precedence.
