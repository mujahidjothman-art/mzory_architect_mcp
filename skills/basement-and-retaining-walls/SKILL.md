---
name: basement-and-retaining-walls
description: Building into the slope, typical of Duhok's hillside plots - basements and semi-basements (waterproofing grade and protection type, light wells, ventilation, sump), cantilever reinforced-concrete retaining walls (first proportions of stem, base, toe and heel, drainage behind the wall, weep holes, French drain), stepped terraces on a sloping plot, and the garage ramp down to a basement with its transition slopes. Uses parking_dimensions, strip_footing, wall, generic_box, slab, ground_floor_slab and staircase. Triggers - basement, cellar, semi-basement, retaining wall, sloping site, hillside, terrace, light well, garage ramp, French drain, drainage behind wall, قبو، سرداب، طابق تحت الأرض، جدار ساند، أرض منحدرة، مدرجات، منور، منحدر الكراج، تصريف خلف الجدار.
---
# Basements and retaining walls (القبو والجدران الساندة)

> بالعربية: كثير من قطع الأراضي في دهوك على منحدر. هذه المهارة تبني القبو مع العزل المائي المناسب والمنور
> والتهوية والبالوعة. وتعطي الأبعاد الأولية للجدار الساند الخرساني مع التصريف خلفه، وتصمّم منحدر الكراج
> إلى القبو مع كسر الميل في بدايته ونهايته حتى لا يحتك أسفل السيارة.

## When to use
- Sloping plots, basements, semi-basements, garages below the house, terraces and boundary retaining walls.
- After `space-planning` (levels) and with `foundations`; before `walls` and `site-and-landscape`.

## Engineering standards
| Item | Value / rule | Source |
|---|---|---|
| Basement grades (use of the space) | Grade 1: some seepage acceptable (car park, plant) · Grade 2: no water penetration (stores, workshops) · Grade 3: dry habitable space | BS 8102:2022 |
| Protection types | Type A barrier (membrane/tanking), Type B structurally integral (water-resisting concrete), Type C drained cavity; combine for Grade 3 | BS 8102:2022 |
| Cantilever retaining wall – first proportions | base width ≈ 0.5–0.7 H; stem top ≥ 200–300 mm; base thickness ≈ H/10–H/12 (≥ 300); toe ≈ B/3 | rule of thumb (Das, *Principles of Foundation Engineering*) |
| Stability checks (engineer) | overturning FS ≥ 2.0, sliding FS ≥ 1.5, bearing ≤ allowable | Das, *Principles of Foundation Engineering* (typical factors) |
| Drainage behind the wall | free-draining gravel 300 mm wide + perforated pipe Ø100–150 in geotextile at the heel; weep holes Ø75–100 every 1.5–2 m | typical practice |
| Garage ramp | ≤ 15 % (12 % preferred) with transitions at half slope over ≈ 3.5 m at top and bottom | calculator `parking_dimensions` (typical practice) |
| Habitable basement | ventilation and natural light through windows/light wells, or mechanical ventilation | typical practice; local codes |

**The structural engineer designs every retaining wall and basement wall** (soil report, water table,
surcharge from cars, seismic). The proportions above only size the model.

## Expert design rules
- **Use the slope**: put the garage and service rooms against the hill and the living rooms on the downhill
  side, where they get light and views. A semi-basement 1.2–1.5 m deep can get high windows.
- **Water is the enemy**: drain *outside* the wall (gravel + pipe + outfall), protect the membrane, and slope
  the ground away from the house. Never rely on the membrane alone for a Grade 3 room.
- **Light wells** (منور) ≥ 1 m deep from the wall with a drain at the bottom and a grille or railing on top.
- **Sump**: the lowest basement point gets a sump pit (≈ 600×600×600) with a pump if the outfall is higher.
- **Retaining walls over ≈ 1.2 m** are engineered elements; over ≈ 2.5–3 m consider stepping into terraces
  (each terrace ≥ its height in width) or a basement wall propped by the slabs.
- **Ramp**: the top transition prevents the car's underside from scraping; the bottom one prevents the bumper
  from hitting. Keep a 5–6 m flat landing at the top before the street.

## Builders and calculators
```json
{"tool": "calculate", "calculator": "parking_dimensions",
 "params": {"angle": 90, "cars": 3, "ramp_rise": 3000}}
```
Result: a 3 m drop at ≤ 15 % needs a 20 m ramp plus two 3.5 m transitions at 7.5 % → **≈ 23.5 m** in total.
That length usually decides whether a basement garage fits on the plot at all.

```json
{"tool": "build", "builder": "wall",
 "params": {"start": [0, 0], "end": [8000, 0], "height": 3300, "base_z": -3300, "thickness": 300,
            "core_material": "concrete", "exterior_finish": "none", "interior_finish": "plaster", "name": "RW1 stem"}}
```

```json
{"tool": "build", "builder": "generic_box",
 "params": {"origin": [0, -1200, -3700], "size": [8000, 2300, 400], "material": "concrete", "tag": "foundation",
            "name": "RW1 base (toe 900 / stem 300 / heel 1100)"}}
```

```json
{"tool": "build", "builder": "generic_box",
 "params": {"origin": [0, 300, -3300], "size": [8000, 300, 3000], "material": "gravel", "tag": "foundation",
            "name": "RW1 drainage gravel"}}
```
These show a 3.3 m retained height: base 2300 mm (≈ 0.7 H), base thickness 400 mm, stem 300 mm. Gravel
behind; add the perforated pipe with `extrude_polygon` or `generic_box` along the heel.

## Procedure
1. Get the levels: street, plot corners, ground floor FFL, basement FFL. Report the retained height at each wall.
2. Choose the basement grade by use; write the protection type in the notes (`text_label`).
3. Model basement walls (`wall` with concrete core), floor (`ground_floor_slab`), light wells, sump, ramp
   (length from `parking_dimensions`), retaining walls with base, gravel and pipe.
4. `create_scene` "Section through basement" (see `construction-documentation`) and `capture_view`.
5. Hand the retained heights and the surcharge to the structural engineer.

## Common mistakes
- A basement bedroom with no window, no ventilation and only bitumen paint outside.
- A 20 % ramp straight from the street with no transitions; the car scrapes on day one.
- Retaining walls with no drainage: water pressure, cracks and damp in the rooms behind.

## Sources
- BSI – BS 8102:2022 *Protection of below ground structures against water ingress – Code of practice* – https://knowledge.bsigroup.com/products/protection-of-below-ground-structures-against-water-ingress-code-of-practice
- Braja M. Das, *Principles of Foundation Engineering* (retaining walls: proportioning and stability), Cengage
- Neufert, *Architects' Data*, 4th ed. (ramps, garages, basements)
- Local rule: the soil report, the structural engineer and Duhok municipality requirements take precedence.
