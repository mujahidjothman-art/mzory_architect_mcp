---
name: waterproofing-and-drainage
description: Keeping water out and taking it away - flat-roof waterproofing build-up and upstands, roof falls and rainwater outlets, wet-room (bathroom, shower, kitchen) membranes with floor falls to the drain and upturns, balconies and terraces, damp-proofing at the ground floor, and the external drainage of a plot (soil and rainwater pipes, inspection chambers/manholes, gradients, septic tank or connection to the public sewer, grease trap). Uses roof_falls, flat_roof, parapet_wall, ground_floor_slab, plumbing_point, bathroom_room, extrude_polygon and generic_box. Triggers - waterproofing, membrane, leak, damp, roof drain, rainwater, gutter, downpipe, shower slope, floor drain, manhole, inspection chamber, sewer, septic tank, grease trap, عزل مائي، تسريب، رطوبة، تصريف أمطار، مزراب، ميول الحمام، جالي، غرفة تفتيش، منهول، مجاري، بيارة، سبتك تانك، مصيدة دهون.
---
# Waterproofing and drainage (العزل المائي والتصريف)

> بالعربية: أكثر شكاوى البيوت في دهوك سببها الماء: تسريب السطح، رطوبة الحمامات، وانسداد المجاري. هذه
> المهارة تحدد طبقات العزل والقلبات، وميول السطح والحمام نحو الجالي، والعزل ضد الرطوبة عند الأرض. وتصمّم
> شبكة المجاري الخارجية بالميول وغرف التفتيش والبيارة أو الربط بالمجاري العامة.

## When to use
- With `roofs` (falls, outlets), `bathroom-design` and `kitchen-design` (wet areas), `foundations`/`ground_floor_slab`
  (damp-proofing), `basement-and-retaining-walls`, and `site-and-landscape` (external drainage).
- Before `construction-documentation`: these are the details contractors get wrong most often.

## Engineering standards
| Item | Value / rule | Source |
|---|---|---|
| Shower floor fall | ≥ ¼ in per ft ≈ **2 %** toward the drain, continuous | IPC §417.5.2 (TCNA shower methods) |
| Bathroom floor outside the shower | ≈ 1 % to a floor gully | typical practice |
| Wet-room membrane | whole floor + 150 mm up the walls; shower walls to ≥ 1800–2000 mm | typical practice (membrane maker's details) |
| Flat roof fall | ≥ 1.5–2 % to outlets (calculator `roof_falls`) | see `roofs` skill |
| Roof membrane upstand | ≥ 150 mm above the finished roof surface, under a coping or flashing | typical practice |
| Outlets | ≥ 2 per roof area (one can block); overflow through the parapet | typical practice |
| Soil drain (Ø100 with WC) | gradient ≥ 1:80; 1:40 typical | Approved Document H (England), §H1 |
| Inspection chamber | at every change of direction or gradient, at junctions, and at the head of each run | Approved Document H |
| Septic tank | sized for ≈ 2 days of household sewage; then soakaway; check the municipality | typical practice |
| Grease trap | before the sewer for restaurant kitchens | typical practice / local rules |

## Expert design rules
- **Falls are made in the screed, not in the tiles.** The slab is flat; the screed builds the fall
  (`roof_falls` gives its thickness).
- **Membrane continuity**: wall-to-floor corners get a fillet and a reinforcing tape; pipes get collars;
  the door threshold of a bathroom gets a small step or a drain line.
- **Roof**: membrane → protection layer → insulation (inverted roof) or insulation below (warm roof) → screed
  to falls → tiles. Upstands run behind the parapet coping. Water tanks and AC stands sit on pads with their
  own membrane patches (`roof-services-solar-water`).
- **Ground floor**: polyethylene DPM under the slab, a DPC in the walls ≥ 150 mm above the outside ground,
  and the ground sloping away from the building.
- **External drainage**: separate rainwater from foul water where the municipality requires it; the lowest
  chamber must still fall to the street sewer. Check this **before** setting the basement level.
- **Manholes** stay outside rooms and out of the driveway centre line; covers align with paving joints.

## Builders and calculators
```json
{"tool": "calculate", "calculator": "roof_falls",
 "params": {"drainage_length": 8000, "slope_pct": 1.5, "roof_area_m2": 180}}
```
Result: 120 mm rise over 8 m (1:67), screed 40–160 mm (average 100 mm, ≈ 18 m³), ≈ 3.75 L/s of rain at
75 mm/h → **at least 2 outlets**.

```json
{"tool": "build", "builder": "generic_box",
 "params": {"origin": [2000, 1500, -900], "size": [600, 600, 900], "material": "concrete_fair_face",
            "tag": "plumbing", "name": "IC1 inspection chamber 600x600, invert -0.75"}}
```

```json
{"tool": "build", "builder": "plumbing_point",
 "params": {"origin": [1200, 0, 0], "fixture": "shower"}}
```
Model the external drain runs as thin `extrude_polygon` strips or `generic_box` pipes on the `plumbing` tag,
and label each chamber with its cover and invert levels (`text_label`).

## Procedure
1. Roof: `roof_falls` → outlets, upstands, overflow; note the build-up on a `text_label`.
2. Wet rooms: mark the membrane extent and the falls to each gully; check the threshold.
3. Ground floor: DPM, DPC height above finished ground; external ground falls away.
4. External drainage: pipe route from each stack to the street, chambers at every bend/junction, gradient
   check from the street sewer level backwards; septic tank + soakaway if there is no sewer.
5. `create_scene` "Drainage plan" (plumbing + site tags) and `capture_view` top.

## Common mistakes
- Flat shower floors with the fall made by thick tile adhesive.
- Roof membranes stopped at the slab edge with no upstand: leaks at every parapet.
- Basement floor lower than the street sewer with no pump.

## Sources
- Tile Letter – Recessing shower floors (IPC §417.5.2: ¼ in per foot) – https://www.tileletter.com/?p=18371
- ICC – International Plumbing Code 2021, Chapter 4 (§417 showers) – https://codes.iccsafe.org/content/IPC2021P1
- UK Government – Approved Document H: Drainage and waste disposal – https://www.gov.uk/government/publications/drainage-and-waste-disposal-approved-document-h
- BS 8102:2022 (below-ground waterproofing) – https://knowledge.bsigroup.com/products/protection-of-below-ground-structures-against-water-ingress-code-of-practice
- Local rule: Duhok municipality sewer-connection rules and Iraqi codes take precedence.
