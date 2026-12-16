---
name: classical-landscape-and-lighting
description: The classical villa's garden, boundary and night image - formal garden on the facade axis (allée, parterre of clipped hedges, gravel and paved paths, urns, cypress and olive, a tiered fountain as the focal point), boundary walls with piers and finials and wrought-iron gates (car and pedestrian), plants for Duhok's climate, and exterior lighting that reveals the architecture without glare (uplights on columns, grazing light on stone, wall lanterns at the door, path bollards, lanterns on gate piers, fountain light, warm colour, shielded fittings). Uses fountain, hedge, tree, planter, paving, lawn, boundary_wall, gate, swimming_pool, wall_sconce, garden_lantern_post, outdoor_bollard and led_strip. Triggers - classical garden, formal garden, landscape, parterre, fountain, statue, urn, boundary wall, gate, wrought iron, exterior lighting, facade lighting, uplight, حديقة كلاسيكية، تنسيق حدائق، نافورة، أحواض، أسوار، بوابة حديد، إضاءة خارجية، إنارة الواجهة، إضاءة الأعمدة.
---
# Classical landscape, boundary and exterior lighting (الحديقة والسور والإنارة الخارجية للفيلا الكلاسيكية)

> بالعربية: هذه المهارة تصمم حديقة كلاسيكية على محور الواجهة: ممر رئيسي، وأحواض مشذّبة، ونافورة في نقطة
> التركيز، وأشجار سرو وزيتون. وتصمم السور بأعمدته وتيجانه، والبوابة الحديدية. وتصمم الإضاءة الليلية التي تُبرز
> الأعمدة والحجر بلا وهج.

## When to use
- After the villa's facade is set (`classical-villa`), with `site-and-landscape` for levels, parking and pools.

## Engineering standards
| Item | Value / rule | Source |
|---|---|---|
| Main allée | width ≈ entrance portico width (or ≥ 3 m), on the facade axis | classical garden practice (Le Nôtre) |
| Parterre hedges | box/myrtle 400–600 mm high, 300–400 mm wide; paths 1.2–1.8 m | typical practice |
| Fountain basin | rim 400–500 mm high (seat height), water ≤ ~450 mm deep where children play | typical practice (`fountain` warns) |
| Boundary wall | piers every 2.5–3.5 m, stone caps and finials; railing over a 0.6–0.9 m solid base | typical practice (`boundary_wall`) |
| Car gate | 3.5–4.5 m clear; pedestrian gate 1.0–1.2 m beside it | typical practice (`gate`) |
| Wall lantern at the door | lantern ≈ 1/4–1/3 of the door height, centre ≈ 1.7–1.9 m | typical practice |
| Path lighting | bollards every 3–5 m, low and shielded | typical practice |
| Obtrusive light | aim light at the building, shield sources, limit upward light, switch off late at night | ILP Guidance Note 01/21 (CIE 150:2017) |
| Colour | warm white 2700–3000 K on stone | typical practice |

## Expert design rules
- **Axis first**: gate → allée → fountain → portico → door. Symmetrical planting both sides; the fountain sits on
  the axis at ⅓–½ of the front garden depth so it frames, not blocks, the view of the portico.
- **Climate (Duhok)**: olive, cypress, pine, pomegranate, rosemary and lavender borders take the summer heat;
  lawn only where it is used (water); gravel and stone paths elsewhere; shade trees on the west.
- **Boundary**: solid lower wall for privacy toward the street, railing above; the same stone as the villa base;
  lanterns on the gate piers; a guard/garbage niche hidden in the wall.
- **Night image**: light the **architecture**, not the sky — narrow uplights (10–25°) at the foot of each column,
  grazing light on rusticated stone, soft wash under the portico ceiling, lanterns at the door, a glow in the
  fountain; never floodlight the whole facade from the street.
- **Layers**: facade 1 layer, garden 1 layer (trees and fountain), paths 1 layer, each on its own circuit and timer.

## Builders and calculators
```json
{"tool": "build", "builder": "fountain",
 "params": {"origin": [8000, -9000, 0], "basin_diameter": 3600, "basin_height": 450, "tiers": 2, "height": 2400}}
```

```json
{"tool": "build", "builder": "paving",
 "params": {"points": [[6500, -18000], [9500, -18000], [9500, -3000], [6500, -3000]], "material": "stone_travertine"}}
```

```json
{"tool": "build", "builder": "hedge", "params": {"path": [[2000, -16000], [6000, -16000], [6000, -11000]], "height": 500, "width": 350}}
```

```json
{"tool": "build", "builder": "tree", "params": {"species": "cypress", "origin": [5800, -4000, 0]}}
```

```json
{"tool": "build", "builder": "planter", "params": {"origin": [6300, -3500, 0], "type": "urn", "size": 800}}
```

```json
{"tool": "build", "builder": "boundary_wall",
 "params": {"path": [[0, -20000], [6000, -20000]], "height": 2200, "style": "railing", "solid_height": 800,
            "pier_spacing": 3000, "finials": true, "material": "stone_travertine"}}
```

```json
{"tool": "build", "builder": "gate",
 "params": {"origin": [6000, -20000, 0], "width": 4000, "height": 2400, "type": "swing", "arched": true, "piers": true}}
```

```json
{"tool": "build", "builder": "wall_sconce",
 "params": {"origin": [6900, -3000, 0], "mount_height": 1800, "style": "candle", "arms": 2, "finish": "brass_brushed"}}
```

```json
{"tool": "build", "builder": "outdoor_bollard", "params": {"origin": [6300, -12000, 0], "height": 700, "style": "classical"}}
```

```json
{"tool": "build", "builder": "garden_lantern_post", "params": {"origin": [5500, -19700, 0], "height": 2600}}
```

## Procedure
1. Draw the axes from the gate to the door; place gate, allée, fountain and portico steps on them.
2. Parterres and hedges symmetric about the axis; trees (cypress pairs on the axis, olives as specimens).
3. Boundary wall with piers, gates and lanterns; service gate and parking away from the axis.
4. Lighting plan: column uplights, door lanterns, bollards, gate lanterns, fountain; one circuit per layer.
5. `set_shadows` off, a night style if available, then `architectural-photography` (frontal on the axis).

## Common mistakes
- A fountain or a tree exactly in front of the door, hiding the portico.
- Floodlights on the street fence blinding visitors and neighbours.
- Lawn over the whole plot in Duhok's summer; no shade on the west.

## Sources
- Institution of Lighting Professionals – GN01/21 *The reduction of obtrusive light* – https://theilp.org.uk/publication/guidance-note-1-for-the-reduction-of-obtrusive-light-2021/
- Penelope Hobhouse, *The Story of Gardening* (formal French and Italian gardens), DK
- Neufert, *Architects' Data*, 4th ed. (gardens, gates, paths)
