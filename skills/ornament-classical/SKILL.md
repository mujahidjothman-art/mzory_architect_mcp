---
name: ornament-classical
description: Classical ornament (Greek / Roman / Renaissance / Beaux-Arts) for facades, porticoes and interiors - order-based (Vignola module) cornices, entablature enrichments (egg-and-dart, bead-and-reel, dentils, guilloche, Greek key, rinceau), acanthus, rosettes, festoons, laurel wreaths, shells, cartouches, keystones, eagle wings and doves, with depth hierarchy and placement rules. Part of the architectural-ornamentation engine. Triggers - classical ornament, Corinthian, Ionic, acanthus, egg and dart, rinceau, festoon, cartouche, keystone, eagle, زخرفة كلاسيكية، كورنثي، أيوني، أكانثوس، بيضة وسهم، إكليل، كارتوش، حجر القفل، نسر. Also: Design DNA from reference images (classical ornament / Design DNA).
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

## Design DNA: columns and classical ornament from reference images (classical-ornament)
**When:** identifying the order and the mouldings of a classical facade or interior image and rebuilding them to
proportion. Read the project's `analysis/<project>/design_dna.json` (shared patterns) and the style file `styles/<style_key>.json` first; open the per-image `analysis/<project>/<image>.json` for exact values.

**Honesty rule (mandatory).** Every value taken from a reference image is tagged **[visible]**, **[inferred]** (give the evidence) or **[assumed]** (give the standard). Sizes read from an image carry ±15-20 % unless the user gave a real dimension, which always wins. Never present an assumption as a fact; say it to the user.

**Rules (Vignola, Regola delli cinque ordini, 1562)**
1. Identify the order by the capital: plain echinus + abacus = Tuscan or Doric (triglyphs = Doric); volutes = Ionic;
   acanthus = Corinthian; volutes over acanthus = Composite. Shaft height ≈ 7 D Tuscan, 8 D Doric, 9 D Ionic,
   10 D Corinthian and Composite; module M = D / 2.
2. Estimate D from the image, then derive everything else from M - never measure mouldings in pixels.
   Cornice by module (this repo's presets): Tuscan 4/3 M high × 4/3 M projection; Doric 1.5 × 2 M; Ionic 1.75 × 1.72 M;
   Corinthian 2 × 2.1 M. Example f07 (D 450 → M 225): Tuscan cornice 30 cm high, 30 cm projection.
3. Bases: Attic base 1 M high for Doric to Composite; Tuscan base simple torus + plinth.
4. Fluted pilasters (f08, f09): 20 or 24 flutes, concave, width ≈ ¼ M, separated by fillets ≈ ⅓ of a flute.
5. Ornament hierarchy: richest at the entrance and arch heads (keystones, cartouches, rococo onlays), plainer
   elsewhere; repeat ornament with the rhythm of the bays.
6. Every section is stored as a closed profile in cm and validated (no self-crossing, no spurs) before followme.

**Tools**
| Tool | Status | Use today |
|---|---|---|
| `create_column` | phase 4 | `build` → `column` / `colonnade` (order, diameter, `axis_positions`) |
| `create_molding` | phase 4 | `ornament_profile` (preset + module_mm) then `sweep_moulding` |
| `save_analysis` | phase 4 | store the order and the profiles in the analysis JSON |
Tools marked *phase 4* are being added to this server (Design DNA tools); until they are listed by the server, use the tool in the right-hand column.

## Sources
- Vignola, *Regola delli cinque ordini* (1562); W. R. Ware, *The American Vignola* (1903).
- Vitruvius, *De architectura* III.5 (dentils): https://lexundria.com/vitr/3.5/cf
- R. Chitham, *The Classical Orders of Architecture* (2nd ed., Architectural Press, 2005).
- Vignola, Regola delli cinque ordini d'architettura (1562).
- Chitham, The Classical Orders of Architecture, 2nd ed. (2005).
