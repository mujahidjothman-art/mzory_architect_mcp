---
name: ornament-neoclassical
description: Neoclassical ornament (Adam, Greek Revival, Empire, contemporary neoclassical villas) - restrained hierarchy, lower relief, more negative space - anthemion friezes, paterae, husk drops, laurel medallions, guilloche, Greek key, stepped cornices, three-fascia architraves. Part of the architectural-ornamentation engine. Triggers - neoclassical, Adam style, Greek Revival, anthemion, palmette, patera, husk, medallion, نيوكلاسيك، كلاسيك حديث، أنثيميون، باتيرا، ميدالية.
---
# Neoclassical ornament (الزخرفة النيوكلاسيكية)

> بالعربية: النيوكلاسيك يعني زخرفة أقل وعمقاً أخف ومساحات هادئة أكثر. نستعمل فيه إفريز الأنثيميون والباتيرا وسلاسل
> الزهور المتدلية والميدالية بإكليل الغار. ونستعمل خطوطاً هندسية واضحة وتماثلاً دقيقاً.

## When to use
Modern villas in a classical spirit (very common in the Kurdistan Region), door cases, salons, facades with pilasters.

## Standards and proportions
| Item | Value | Source |
|---|---|---|
| Relief depth | about 2/3 of the classical equivalent; flat grounds | practice (Adam / Greek Revival) |
| Motif count | one primary motif per elevation zone; secondary motifs repeat | practice |
| Frieze | 1.5 M (Ionic) - anthemion band ≈ 0.8 × frieze | Vignola / practice |
| Architrave | three fasciae (`three_fascia_architrave`) or opening / 6 | Vignola |
| Paterae | at frieze ends over pilasters, diameter ≈ frieze height × 0.6 | practice |

## Expert design rules
1. **Fewer, flatter, cleaner**: lower `depth` (about 2/3 of the automatic value) and leave plain fields.
2. **Linear rhythm**: anthemion and guilloche run continuously; paterae and husk drops punctuate the axes.
3. **Symmetry about the door axis**; motifs mirrored, never "free" compositions.
4. **Neoclassical cornice** = stepped profile with one cyma, no dentils (`neoclassical_stepped_cornice`).
5. **Materials**: gypsum indoors, GRC or coated EPS outside - keep grooves coat-safe (`ornament-fabrication`).

## Builders and tools
```json
{"tool": "ornament_generate", "motif": "anthemion", "component_id": "AO-HALL-FRIEZE-01", "style": "neoclassical",
 "params": {"length": 2400, "height": 240, "depth": 20}, "placement": {"origin": [0, 0, 2950]},
 "fabrication": {"material": "gypsum"}}
```

```json
{"tool": "ornament_generate", "motif": "patera", "component_id": "AO-HALL-PATERA-01",
 "params": {"width": 180, "flutes": 24, "oval": 0.75}, "placement": {"origin": [-1300, 0, 2950], "repeat": [2, 2600]}}
```

```json
{"tool": "ornament_generate", "motif": "husk_drop", "component_id": "AO-PILASTER-HUSK-01",
 "params": {"width": 110, "husks": 8}, "placement": {"origin": [-1100, 0, 1800], "repeat": [2, 2200]}}
```

```json
{"tool": "ornament_profile", "preset": "neoclassical_stepped_cornice", "scale": 1.0,
 "sweep": {"shape": "path", "path": [[0, 0], [10000, 0]], "z": 6600}}
```

```json
{"tool": "build", "builder": "sweep_moulding",
 "params": {"shape": "rect", "opening": [1400, 2600], "profile": "window_architrave", "scale": 1.45, "origin": [0, 0, 0]}}
```

Recipe: `architectural-ornamentation/templates/neoclassical-entrance.recipe.json`.

## Common mistakes
- Classical depth and density on a neoclassical villa: looks heavy and dated.
- Mixing anthemion (Greek) with rococo cartouches.
- Paterae and drops off the pilaster axes.

## Sources
- R. Chitham, *The Classical Orders of Architecture* (2005); Vignola / Ware (module and entablature).
- Robert and James Adam, *The Works in Architecture* (1773-1778) - Adam ornament vocabulary (reference).
