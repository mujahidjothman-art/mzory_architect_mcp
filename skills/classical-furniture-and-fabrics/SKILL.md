---
name: classical-furniture-and-fabrics
description: Furnishing classical rooms - French and Italian classic furniture types and their proportions (bergère, fauteuil, canapé, wing chair, console, commode, extending dining table, four-poster and upholstered beds), symmetric furniture groups on the room axis, upholstery (velvet, silk, damask, linen, tufting, piping, fringes), classical window dressing (full-length curtains, sheers, pelmets, swags and tails, tiebacks), rugs sized to the group, and how to model them realistically with the existing builders, the new curtain_pelmet builder and proxies for carved pieces. Triggers - classic furniture, French furniture, Louis chair, bergère, wing chair, console, commode, upholstery, velvet, damask, curtains, drapes, pelmet, valance, swags, tiebacks, أثاث كلاسيك، كنب كلاسيك، كرسي لويس، كونسول، تنجيد، مخمل، دمسق، ستائر كلاسيكية، برنيطة الستارة، كورنيش الستارة، شراشيب.
---
# Classical furniture and fabrics (الأثاث والأقمشة الكلاسيكية)

> بالعربية: هذه المهارة تفرش الغرف الكلاسيكية بأنواع الأثاث الصحيحة ونسبها: الكنب، والكراسي بأنواعها،
> والكونسول، والكومودينو، وطاولة الطعام، وسرير بأعمدة. وتنظّم الأثاث في مجموعات متناظرة على محور الغرفة.
> وتغطي التنجيد بالمخمل والحرير والدمسق، والستائر الكلاسيكية مع البرنيطة والأكاليل والشراشيب.

## When to use
- After walls, ceilings and floors of a classical room are done (`classical-villa`), with `interior-design`.

## Engineering standards
| Item | Value / rule | Source |
|---|---|---|
| Seat height / depth | 430–460 mm / 500–560 mm (bergères deeper, 550–600) | Panero & Zelnik, *Human Dimension & Interior Space* |
| Sofa (canapé) | 1800–2400 mm long, back 900–1050 mm (classic backs taller than modern) | typical practice |
| Console | 750–850 mm high, 350–450 mm deep, centred on a mirror or art | typical practice |
| Dining | 600–700 mm of table edge per person; 900–1100 mm table width | Neufert |
| Conversation group | seats within ≈ 2.4–3 m of each other; 400–450 mm from sofa to coffee table | typical practice (`furniture_clearances`) |
| Rug | all front legs on the rug; 300–450 mm of floor showing at the walls | typical practice |
| Curtains | full length (touch or break 10–20 mm on the floor), rod/pelmet near the ceiling, 200–300 mm past each side | typical practice |
| Pelmet height | ≈ 1/6 of the curtain drop | typical practice (`curtain_pelmet` default) |
| Upholstery rub test | domestic heavy use ≥ 25,000–30,000 Martindale cycles | BS EN ISO 12947 (test method); typical grading |

## Expert design rules
- **Symmetry**: pairs of armchairs, lamps, consoles and sconces on the axis of the fireplace, the window or the
  door; the sofa faces the focal point.
- **Scale with the room**: a 5.7 m salon needs taller backs, larger rugs and bigger lamps; small furniture in a
  big room looks cheap.
- **Fabric hierarchy**: one main fabric (velvet or damask), one plain (linen), one accent (silk/fringe) per room;
  curtains in the main or plain fabric, never in a third pattern.
- **Identity** (`classical-style-identities`): French = carved light wood, pale silk; Italian = walnut, linen and
  brocade; Royal = gilt, velvet, fringes, swags; Modern Neo = classic shapes, plain legs, no fringe.
- **Carved pieces** (cabriole legs, carved backs) are not built from boxes: use good 3D assets as proxies
  (`model-performance` → `proxy_swap`) and keep the light builder version while designing.

## Builders and calculators
```json
{"tool": "calculate", "calculator": "furniture_clearances", "params": {"tv_size_in": 65}}
```

```json
{"tool": "build", "builder": "sofa",
 "params": {"origin": [1500, 800, 0], "type": "3_seat", "seat_height": 450, "back_height": 1000, "depth": 950,
            "fabric": "fabric_velvet_green", "legs": "wood", "leg_material": "walnut", "pillows": 4}}
```

```json
{"tool": "build", "builder": "armchair",
 "params": {"origin": [800, 2600, 0], "rotation": 90, "style": "wing", "fabric": "fabric_velvet_blue", "legs": "wood"}}
```

```json
{"tool": "build", "builder": "curtains",
 "params": {"origin": [0, 0, 0], "window_width": 1600, "rod_height": 2400, "extension": 250, "state": "open",
            "fabric": "fabric_velvet_green", "sheer": true, "rod_material": "brass_brushed"}}
```

```json
{"tool": "build", "builder": "curtain_pelmet",
 "params": {"origin": [0, 0, 0], "window_width": 1600, "top_z": 2900, "style": "swag", "fabric": "fabric_velvet_green",
            "trim": "gold_leaf"}}
```

```json
{"tool": "build", "builder": "rug",
 "params": {"origin": [1000, 600, 0], "size": [3500, 2500], "material": "rug_wool", "border_material": "#6B2E2E"}}
```
`curtain_pelmet` sits over the curtains: build the curtains with `rod_height` just under the pelmet bottom it
reports (2900 − 483 = 2417 mm for a 2.9 m top).

Soft parts (seat and back cushions, ottomans, mattresses) look real only with rounded edges: build them with
`rounded_box` (radius 30–60 mm, `bulge` 0.1–0.25 for a pillow puff) on top of the sofa or bed frame.

```json
{"tool": "build", "builder": "rounded_box",
 "params": {"origin": [1600, 850, 430], "size": [650, 620, 160], "radius": 45, "bulge": 0.15, "material": "fabric_velvet_green",
            "name": "Seat cushion"}}
```

## Procedure
1. Fix the room's focal point and axes; draw the furniture groups symmetric on them (`furniture_clearances`).
2. Choose identity fabrics (main / plain / accent) and woods.
3. Build seating, tables, consoles, beds; rugs; curtains + pelmets; then lamps and sconces in pairs.
4. Swap in detailed carved assets for renders only (`model-performance`, `sketchup-to-blender`).

## Common mistakes
- Modern low sofas in a 5 m-high classical salon.
- Curtains stopping at the sill; pelmets narrower than the curtains.
- Five patterned fabrics in one room.

## Sources
- Julius Panero & Martin Zelnik, *Human Dimension & Interior Space*, Watson-Guptill
- Neufert, *Architects' Data*, 4th ed., Wiley-Blackwell
- Edith Wharton & Ogden Codman Jr., *The Decoration of Houses* (1897) – https://www.gutenberg.org/ebooks/40367
- ISO 12947 *Textiles – Determination of the abrasion resistance of fabrics by the Martindale method*
