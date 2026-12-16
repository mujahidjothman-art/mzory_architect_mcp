---
name: classical-floors-and-inlays
description: Classical floors that read as designed, not tiled - marble layouts centred on the room and on the chandelier, contrasting borders, inlaid medallions (rosone) with rings and a compass star, Versailles and herringbone parquet, chevron, checkerboard halls, thresholds and transitions between marble and wood, joints aligned with doors and walls, and stair landings. Uses floor_finish, floor_medallion, tile_quantities and skirting. Triggers - marble floor, marble pattern, inlay, medallion, rosone, border, Versailles parquet, herringbone, chevron, checkerboard, threshold, floor transition, أرضيات رخام، تصاميم رخام، وردة أرضية، ميدالية رخام، إطار رخام، باركيه فرساي، هيرنغ بون، شطرنج، عتبة، انتقال الأرضيات.
---
# Classical floors and inlays (الأرضيات الكلاسيكية والوردات الرخامية)

> بالعربية: الأرضية الكلاسيكية يجب أن تُصمَّم ولا يكفي أن تُبلَّط. هذه المهارة تضبط مركز البلاط على محور
> الغرفة وتحت الثريا، وتضيف إطاراً من رخام مختلف، ووردة رخامية بحلقات ونجمة. وتغطي باركيه فرساي والهيرنغ بون
> والشطرنج، والعتبات والانتقال بين الرخام والخشب.

## When to use
- Entrance halls, salons, majlis, dining rooms and corridors of classical villas; with `floors-and-finishes`.

## Engineering standards
| Item | Value / rule | Source |
|---|---|---|
| Layout origin | tiles centred on the room axes (or the chandelier); cut tiles ≥ ½ tile at the edges | typical practice (`floors-and-finishes`) |
| Border | 100–300 mm contrasting band, 300–600 mm from the wall in large rooms | typical practice |
| Medallion | ≈ ⅓–½ of the room width, or the chandelier diameter × 1.5–2 | typical practice |
| Versailles panel | ≈ 750–1000 mm square panels of interlaced oak | typical (historic panels ≈ 1 m) |
| Herringbone / chevron | boards 70–120 mm wide, 6–8 × as long | typical practice |
| Checkerboard hall | 400–600 mm squares set diagonally, black (Nero) and white (Carrara) | typical practice |
| Threshold | marble saddle under doors where materials change, ≤ 13 mm level difference, bevelled | 2010 ADA Standards §404.2.5 (thresholds ≤ ½ in) |
| Quantities | add waste: straight 5–7 %, diagonal/herringbone 10–15 % | `tile_quantities` |

## Expert design rules
- **The floor answers the ceiling**: the medallion sits exactly under the chandelier and the ceiling medallion; the
  border echoes the coffer or the cornice line.
- **Joints run to the doors**: a joint line on the axis of the main door and the stair; never a sliver at a
  threshold.
- **Halls in stone, rooms in wood (French)**; all stone in Italian and Royal villas; large format, thin border in
  Modern Neoclassical (`classical-style-identities`).
- **Transitions** at the door leaf line (closed door hides the change), with a marble saddle.
- **Stairs**: landings carry the border; treads in the same marble as the hall.

## Builders and calculators
```json
{"tool": "build", "builder": "floor_finish",
 "params": {"points": [[0, 0], [7200, 0], [7200, 6000], [0, 6000]], "material": "marble_carrara", "tile_size": [600, 600],
            "pattern": "diagonal", "border_width": 250, "border_material": "marble_nero", "name": "Hall marble"}}
```

```json
{"tool": "build", "builder": "floor_medallion",
 "params": {"origin": [3600, 3000, 20], "diameter": 2400, "rings": ["marble_nero", "marble_beige", "marble_carrara"],
            "ring_width": 150, "star_points": 8, "star_material": "marble_nero", "accent_material": "gold_leaf"}}
```

```json
{"tool": "build", "builder": "floor_finish",
 "params": {"points": [[0, 0], [5000, 0], [5000, 4200], [0, 4200]], "material": "oak_floor", "tile_size": [600, 90],
            "pattern": "herringbone", "border_width": 120, "border_material": "walnut", "name": "Salon herringbone"}}
```

```json
{"tool": "calculate", "calculator": "tile_quantities",
 "params": {"length": 7200, "width": 6000, "tile": [600, 600], "joint": 2, "pattern": "diagonal", "perimeter_m": 26.4}}
```
Versailles parquet: `floor_finish` with `parquet_basketweave` (closest library material) and `tile_size`
[1000, 1000]; for exact Versailles panels import a texture with `define_material` (`materials-and-realism`).

## Procedure
1. Find the room axes and the chandelier point; decide the pattern by identity and room.
2. `floor_finish` with border; `floor_medallion` under the chandelier (z = finish top).
3. Thresholds/saddles at changes; stair landings with the border.
4. `tile_quantities` with the right waste; `capture_view` top to check alignment.

## Common mistakes
- Medallion off the chandelier axis; border cut by a wardrobe or a kitchen island.
- Diagonal pattern starting from a corner instead of the centre.
- A wood-to-marble change in the middle of a doorway with a 20 mm step.

## Sources
- U.S. Access Board – 2010 ADA Standards §404.2.5 (thresholds) – https://www.access-board.gov/ada/
- Edith Wharton & Ogden Codman Jr., *The Decoration of Houses* (1897), ch. on floors – https://www.gutenberg.org/ebooks/40367
- Neufert, *Architects' Data*, 4th ed. (floor finishes)
