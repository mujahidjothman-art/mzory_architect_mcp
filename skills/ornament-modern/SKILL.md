---
name: ornament-modern
description: Modern ornament and facade relief - shadow reveals, flat frames, stepped bands, fluted / reeded panels, parametric wave panels, faceted diamond panels, fin screens with depth gradients, geometric star medallions (regional modern) - aligned to the cladding module and drainage, CNC / GRC / EPS ready. Part of the architectural-ornamentation engine. Triggers - modern facade relief, fluted panel, reeded, parametric wall, 3D wall panel, fins, louvres, faceted, shadow gap, زخرفة حديثة، مودرن، ألواح ثلاثية الأبعاد، تخديد، فلوت، زعانف، واجهة بارامترية.
---
# Modern ornament (الزخرفة الحديثة)

> بالعربية: الزخرفة الحديثة لا تستعمل الورود ولا الأوراق. تعتمد على الظل والإيقاع: فواصل ظل، وإطارات مسطحة،
> وألواح مخددة، وموجات بارامترية، وزعانف يتغير بروزها على طول الواجهة. وكل شيء يتبع شبكة الكسوة ومسارات تصريف
> الماء.

## When to use
Modern villas and commercial facades, feature walls, entrance lobbies, stair towers, column cladding.

## Standards and rules
| Item | Value | Source |
|---|---|---|
| Module | the cladding / panel grid (e.g. 600 mm); joints on the grid | practice |
| Shadow reveal | 10-30 mm wide, 10-40 mm deep (SWP-007) | package sweep library (indicative) |
| Flute pitch | 30-60 mm interior, 60-150 mm exterior | practice |
| Fin projection | 100-300 mm; spacing ≤ projection for a strong shadow | practice |
| Readable rhythm | pitch ≥ 1.45 mm × viewing distance (m) × 3 | legibility estimate |

## Expert design rules
1. **No classical motifs** unless asked; modern relief is about light, rhythm and joints.
2. **Align every pitch to the module**: flute / fin counts = module multiples; panel joints fall in a groove or
   a reveal, never across a crest.
3. **Gradient, not noise**: vary depth smoothly (`gradient`, `curve: wave / ramp / dome`, `phase`), keep one
   idea per facade.
4. **Water**: vertical grooves drain; horizontal ribs need a sloped top and drip (`drip_sill`, `parapet_coping`).
5. **Light test**: check at low sun with `set_shadows` before approval - shallow relief can disappear at noon.

## Builders and tools
```json
{"tool": "ornament_generate", "motif": "flutes", "component_id": "AO-LOBBY-FLUTES-01", "style": "modern",
 "params": {"width": 2400, "height": 3000, "count": 48, "profile": "concave", "gradient": 0.3},
 "placement": {"origin": [0, 0, 1500]}, "fabrication": {"material": "mdf", "max_piece": [1220, 2440]}}
```

```json
{"tool": "ornament_generate", "motif": "wave_panel", "component_id": "AO-FEATURE-WAVE-01",
 "params": {"width": 3000, "height": 2700, "ribs": 50, "waves": 1.5, "phase": 0.3},
 "placement": {"origin": [0, 0, 1350]}, "fabrication": {"material": "grc", "max_piece": [1500, 2700]}}
```

```json
{"tool": "ornament_generate", "motif": "diamond_facets", "component_id": "AO-FACADE-FACETS-01",
 "params": {"width": 2400, "height": 1200, "cell": 200, "variation": 0.5, "seed": 7}, "placement": {"origin": [0, 0, 3600]}}
```

```json
{"tool": "ornament_generate", "motif": "geometric_star", "component_id": "AO-CEILING-STAR-01",
 "params": {"width": 1200, "points": 8}, "placement": {"surface": "ceiling", "origin": [3000, 2500, 3300], "tag": "ceiling"}}
```

```json
{"tool": "ornament_profile", "preset": "modern_shadow_band",
 "sweep": {"shape": "path", "path": [[0, 0], [14000, 0]], "z": 3200}}
```

```json
{"tool": "build", "builder": "facade_fins", "params": {}}
```

Recipe: `architectural-ornamentation/templates/modern-facade.recipe.json`.

## Common mistakes
- Pitches that ignore the panel grid (half flutes at every joint).
- Random noise instead of a gradient.
- Horizontal ribs with flat tops (dirt streaks).

## Sources
- Package sweep library (SWP-007 shadow reveal envelope, indicative).
- Legibility estimate: see `architectural-ornamentation/references/parametric-proportions.md`.
