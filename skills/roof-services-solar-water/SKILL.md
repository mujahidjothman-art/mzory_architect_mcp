---
name: roof-services-solar-water
description: The working roof of a house in Duhok / Kurdistan - storage water tanks on a steel stand (size for the family and days without mains, full weight on beams/columns, gravity pressure at the top-floor shower), rooftop solar PV for power cuts (kWp from daily kWh with Duhok seasonal yields, panels, battery, inverter, best tilt 31 deg south, row spacing with no winter shading) and evacuated-tube solar water heaters; plus a roof layout that keeps tanks, panels, outdoor AC units, walkways and the stair room working together. Uses water_tank_size, water_tank, solar_pv_size, pv_row_spacing, solar_panel_array, solar_water_heater_size and solar_water_heater. Triggers - water tank, roof tank, tank stand, water pressure, solar panels, PV, photovoltaic, battery, inverter, solar water heater, roof layout, خزان ماء، خزانات السطح، حامل الخزان، ضغط الماء، طاقة شمسية، ألواح شمسية، منظومة شمسية، بطارية، انفرتر، سخان شمسي، تنظيم السطح.
---
# Roof services - water tanks, solar PV, solar water heaters (خدمات السطح)

> بالعربية: هذه المهارة تنظّم سطح البيت. تحسب حجم خزانات الماء وعددها حسب الأفراد وأيام انقطاع الماء،
> ووزنها على السقف، وضغط الماء عند دوش الطابق الأخير. وتصمّم منظومة الطاقة الشمسية: عدد الألواح والبطارية
> والانفرتر، بزاوية 31° نحو الجنوب، مع مسافة بين الصفوف تمنع الظل في الشتاء. وتضيف السخان الشمسي.
> كل ذلك يُبنى في سكتش أب بأحجام حقيقية.

## When to use
- After the roof slab, parapets, stair room and structural grid exist (`roofs`, `structural-frame`).
- Whenever the user mentions tanks, water pressure, solar panels, generators/power cuts, solar heaters or
  "organise the roof".
- Before final elevations: tanks and panels change the skyline and must be seen from the street views.

## Engineering standards
| Item | Value / rule | Source |
|---|---|---|
| Household water use | Iraq ≈ 392 L/person/day; global average 200 L/person/day (design default) | ANND Iraq report (Iraq Energy Institute 2018) |
| Ordinary flat-roof live load | 0.96 kN/m² (20 psf) | ASCE/SEI 7-22 Table 4.3-1 |
| Full 2000 L tank | ≈ 2.06 t on ≈ 1.33 m² → ≈ 15 kN/m²: **must bear on beams/columns** | calculator (physics) |
| Gravity pressure | 1 m of head ≈ 0.098 bar; ≥ 0.3 bar for a usable shower | physics; threshold = typical practice |
| Tank stand height | 1.5–2.5 m; beyond that use a booster pump | typical practice |
| Duhok PV yield per kWp | winter 3.26, spring 6.73, summer 8.58, autumn 4.99 kWh/day | Profile Solar – Duhok |
| Best fixed PV tilt, Duhok | ≈ 31° facing due south (studies: 25–35°) | Profile Solar; KJAR 2020 (DPU campus); Zurfi et al. (IJPEDS) |
| Row spacing | no shading on 21 Dec from 09:00 to 15:00 solar time; sun position by NOAA equations | NOAA GML solar equations; criterion = typical practice |
| Dust/heat derate | ×1.15 on kWp | rule of thumb |
| Inverter | ≥ 1.25 × the largest load running at once | rule of thumb |
| Battery | daily kWh × night share ÷ depth of discharge (LiFePO4 ≈ 0.9) | rule of thumb |
| Solar water heater | ≈ 50 L/person/day; ≈ 10 L per 58×1800 mm tube; ≈ 45° tilt | typical practice |
| Tank and panel sizes | 1000 L ≈ Ø1050×1350; 2000 L ≈ Ø1300×1700; 550 W module ≈ 2278×1134 mm | typical catalogue values |

The structural engineer must check the slab and beams under tanks and frames, and must check wind uplift
and anchorage. A licensed installer and the KRG electricity rules decide the PV wiring, protection and grid
connection.

## Expert design rules
- **Zone the roof**: south part = PV (nothing taller to its south); north part = tanks, solar water heater,
  outdoor AC units and the stair room. Their shadows then fall away from the panels.
- **Tanks over the structure**: place the stand legs exactly over beams/columns (snap to the grid lines). Put
  them close to the vertical water shaft and above the bathrooms (short pipes, better pressure).
- **Pressure before height**: a 2 m stand gives only ≈ 0.32 bar at a top-floor shower. For rain showers or
  thermostatic mixers specify a booster pump with a pressure vessel; do not raise the stand to 4 m.
- **Storage**: one day of family use minimum where the mains is intermittent. Prefer two smaller tanks over
  one large one (cleaning without cutting water, smaller point loads).
- **PV rows**: keep the row pitch from `pv_row_spacing`. On tight roofs use landscape modules or 20–25° tilt
  rather than letting rows shade each other. A parapet's shadow also counts.
- **Design season**: "annual" gives a cheaper system that falls short in winter. If the house must run in
  winter power cuts (heaters, pumps), design for `winter` or keep the generator connection.
- **Access**: a 600 mm walkway to every row (cleaning dust is weekly maintenance in summer) and to the tank lids.
- **Skyline**: hide tanks behind a parapet or a screen on the street side. Classical villas especially
  need a balustrade or screen wall (`classical-architecture`).

## Builders and calculators
Origins are on the **roof slab top**. `rotation` 0 = panels/tubes face south (−Y); tank rows run along +X.

```json
{"tool": "calculate", "calculator": "water_tank_size",
 "params": {"occupants": 7, "storage_days": 1.5, "tank_litres": 2000, "stand_height": 2000}}
```
Worked example (this exact call): 7 × 200 × 1.5 = **2100 L** → **2 × 2000 L** (4000 L stored), 2058 kg
each when full (40.4 kN in total), ≈ 15.2 kN/m² under one tank (far above the 0.96 kN/m² roof live load:
over beams/columns), static head 3.3 m → **0.32 bar** at the top-floor shower.

```json
{"tool": "build", "builder": "water_tank",
 "params": {"origin": [8000, 11000, 6600], "capacity": 2000, "count": 2, "gap": 300, "stand_height": 2000}}
```

```json
{"tool": "calculate", "calculator": "solar_pv_size",
 "params": {"daily_kwh": 15, "design_season": "annual", "peak_load_kw": 6, "night_fraction": 0.5}}
```
Worked example (this exact call): 15 × 1.15 ÷ 5.89 = 2.93 kWp → **6 × 550 W = 3.3 kWp**; battery
7.5 kWh usable → **8.3 kWh nominal**; inverter **8 kW** (6 × 1.25 = 7.5); output ≈ 9.4 kWh/day in winter
(short of 15: the check fails, so design for winter or keep the generator) and ≈ 24.6 kWh/day in summer;
rows 4913 mm apart, ≈ 33 m² of roof.

```json
{"tool": "calculate", "calculator": "pv_row_spacing",
 "params": {"tilt": 31, "slope_length": 2278, "hours_from_noon": 3}}
```
Result: sun 16.3° high at 09:00 on 21 Dec, row depth 1953 mm, **pitch 4913 mm** (clear gap ≈ 2960 mm).

```json
{"tool": "build", "builder": "solar_panel_array",
 "params": {"origin": [1000, 1000, 6600], "rows": 2, "columns": 3, "tilt": 31, "orientation": "portrait"}}
```

```json
{"tool": "calculate", "calculator": "solar_water_heater_size", "params": {"occupants": 7}}
```
Result: 350 L → one 360 L unit with 36 tubes, ≈ 492 kg full.

```json
{"tool": "build", "builder": "solar_water_heater",
 "params": {"origin": [5000, 12000, 6600], "tank_litres": 200, "tubes": 20, "tilt": 45}}
```

## Procedure
1. Ask (or assume and say): family size, days without mains water, daily kWh to cover (or the main loads:
   fridge, lights, fans, pumps, one AC), and whether winter cover matters.
2. Run `water_tank_size`, `solar_pv_size` (+ `pv_row_spacing`) and `solar_water_heater_size`. Report the
   numbers and the failed checks honestly (roof load, winter shortfall, low pressure).
3. Draw the roof zones: PV south, services north, walkways 600 mm, stair room and parapet shadows.
4. Build the tanks over beams/columns, then the PV rows, then the solar heater, then the outdoor AC units
   (`hvac-air-conditioning`).
5. `capture_view` from above (plan) and an eye-level street view to check what shows over the parapet.

## Realism checklist
- Ribbed beige/white polyethylene tanks with lids, uPVC outlet and overflow pipes running down to the roof.
- Galvanised stand: legs, beams, deck plate, cross bracing, base plates.
- PV modules with a silver frame and dark-blue cells, aluminium posts and concrete ballast; never floating.
- Solar heater: a stainless tank on top, transparent dark tubes, white steel frame.

## Verify
- No PV row is in the shadow of a tank, the stair room or a parapet at 09:00 and 15:00 on 21 Dec
  (`set_shadows` + `capture_view`).
- Tank stand legs sit on beam/column lines; report the total kN to the structural engineer.
- Walkways of 600 mm and access to every tank lid and to the roof door.

## Common mistakes
- Tanks placed in mid-span of a slab "because it's only water" (2 t each).
- Panels squeezed into rows 1 m apart: they lose most of their winter output to shading.
- PV in the north half of the roof, behind the tanks.
- A 4 m tank tower for pressure instead of a small booster pump.

## Sources
- Profile Solar – Solar PV analysis of Duhok, Iraq – https://profilesolar.com/locations/Iraq/Duhok/
- Optimization of Tilt Angle of a PV System … Duhok (Kurdistan Journal of Applied Research, 2020) – https://kjar.spu.edu.iq/index.php/kjar/article/view/542
- World Bank – Iraq solar irradiation and PV power potential maps (Global Solar Atlas) – https://datacatalog.worldbank.org/search/dataset/0041748/iraq-solar-irradiation-and-pv-power-potential-maps
- NOAA GML – General Solar Position Calculations – https://gml.noaa.gov/grad/solcalc/solareqns.PDF
- ANND – Iraq report (domestic water 392 L/person/day) – https://annd.org/uploads/publications/Iraq_Report_(EN).pdf
- ASCE/SEI 7-22 *Minimum Design Loads*, Table 4.3-1 (roof live loads)
- Local rule: Iraqi / Kurdistan Region codes, the structural engineer and the KRG electricity rules take precedence.
