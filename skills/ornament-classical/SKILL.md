---
name: ornament-classical
description: Classical ornament (Greek / Roman / Renaissance / Beaux-Arts) for facades, porticoes and interiors - order-based (Vignola module) cornices, entablature enrichments (egg-and-dart, bead-and-reel, dentils, guilloche, Greek key, rinceau), acanthus, rosettes, festoons, laurel wreaths, shells, cartouches, keystones, eagle wings and doves, with depth hierarchy and placement rules. Part of the architectural-ornamentation engine. Triggers - classical ornament, Corinthian, Ionic, acanthus, egg and dart, rinceau, festoon, cartouche, keystone, eagle, زخرفة كلاسيكية، كورنثي، أيوني، أكانثوس، بيضة وسهم، إكليل، كارتوش، حجر القفل، نسر.
---
# Classical ornament (الزخرفة الكلاسيكية)

> بالعربية: الزخرفة الكلاسيكية الكاملة مبنية على المقياس (الموديول) وعلى ترتيب واضح للأهمية. كل زخرفة لها مكان
> صحيح في الواجهة: البيضة والسهم على الحلية المستديرة البارزة، والخرز على الحلية الصغيرة، والرينشو في الإفريز،
> والإكليل فوق الشباك، والشعار مرة واحدة فوق المدخل.

## When to use
Classical villas, porticoes, entrance halls, salons; any scheme built on an order. Governing skill:
`architectural-ornamentation` (rules, workflow, quality gate).

## Standards and rules of proportion
| Item | Value | Source |
|---|---|---|
| Module M | lower column radius; column 14 / 16 / 18 / 20 / 20 M (Tuscan … Composite) | Vignola; `Classical::ORDERS` |
| Entablature | 1/4 of the column (3.5 / 4 / 4.5 / 5 / 5 M) | Ware, *The American Vignola* |
| Dentils | height 1/4 cornice, width 1/8 cornice, interval 2/3 width | Vitruvius III.5 |
| Egg-and-dart | on the ovolo; band ≈ 0.11 × cornice, pitch ≈ 0.95 × band | practice (Chitham) |
| Modillions | one per column axis, ≈ 2 M centres (Corinthian / Composite) | practice |
| Window architrave | opening / 6 | Vignola |
| Keystone | top width ≈ span / 8 | practice |

## Expert design rules
1. **Each enrichment belongs to one moulding**: egg-and-dart → ovolo; bead-and-reel → astragal; leaf-and-dart or
   rinceau → frieze / cyma reversa; dentils → bed mould band; Greek key → plain bands and plinths. Never a
   random strip.
2. **Depth hierarchy**: crest and main cornice 100 %, window heads ~65 %, beads / rosettes ~35 %
   (`ornament_proportions` relief depths).
3. **Axes**: keystones on arch axes, modillions and soffit rosettes on column axes, egg pitch chosen so a whole
   number of eggs fits between axes (adjust `length`, not the pitch, by ±5 %).
4. **Acanthus grows upward and outward**; lean leaves toward the axis in pairs (`lean`, mirrored placements).
5. **One crest only** (eagle wings, cartouche): the entrance or the pediment.
6. **Corners**: cornices return round corners; at outside corners use a corner block (rosette) or mitre - never
   leave a sweep end open.

## Builders and tools
```json
{"tool": "calculate", "calculator": "ornament_proportions",
 "params": {"order": "corinthian", "lower_diameter": 600, "opening": [1300, 2600], "viewing_distance": 15}}
```

```json
{"tool": "ornament_profile", "preset": "corinthian_cornice", "module_mm": 300,
 "sweep": {"shape": "path", "path": [[0, 0], [9000, 0]], "z": 8400, "material": "stone_limestone"}}
```

```json
{"tool": "ornament_generate", "motif": "egg_and_dart", "component_id": "AO-CORNICE-EGG-01",
 "params": {"length": 1800, "height": 66}, "placement": {"origin": [0, -120, 7900]}}
```

```json
{"tool": "ornament_generate", "motif": "acanthus_leaf", "component_id": "AO-CONSOLE-LEAF-01",
 "params": {"width": 260, "lobes": 2, "lean": 0.15}, "placement": {"origin": [1200, 0, 7000], "repeat": [6, 1200]}}
```

```json
{"tool": "ornament_generate", "motif": "eagle_wings", "component_id": "AO-PEDIMENT-CREST-01",
 "params": {"width": 1600, "center": "shield", "primaries": 11}, "placement": {"origin": [4500, 0, 9600]},
 "fabrication": {"material": "grc", "max_piece": [1500, 1000]}}
```

```json
{"tool": "build", "builder": "classical_column",
 "params": {"order": "corinthian", "diameter": 600, "origin": [0, 0, 0]}}
```

## Procedure
1. Order and module (`classical_order_proportions` / `ornament_proportions`). 2. Cornice and bands
(`ornament_profile` presets). 3. Opening surrounds (`sweep_moulding`, `keystone`). 4. Enrichments on their
mouldings. 5. Crest. 6. Raking-light review; prototype approval; repetition; fabrication pass
(`ornament-fabrication`).

## Common mistakes
- Ornament size typed by eye instead of from the module.
- Egg-and-dart on a flat band, dentils on a Doric cornice.
- Full-depth carving on every window - no hierarchy.
- Leaves and eggs that do not land on the axes.

## Sources
- Vignola, *Regola delli cinque ordini* (1562); W. R. Ware, *The American Vignola* (1903).
- Vitruvius, *De architectura* III.5 (dentils): https://lexundria.com/vitr/3.5/cf
- R. Chitham, *The Classical Orders of Architecture* (2nd ed., Architectural Press, 2005).
