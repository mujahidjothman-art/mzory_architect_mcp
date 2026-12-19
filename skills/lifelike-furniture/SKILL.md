---
name: lifelike-furniture
description: Realistic furniture and textiles computed by the builder lifelike_furniture (and place_furniture) - sofas with sewn seat and back cushions, curved channelled sofas, barrel chairs, made beds with folded duvet and throw, dining chairs, fluted tables, real curtains on rings and brackets, lamps, plants, mirrors, art and rugs - with cloth materials in any colour, real sizes, how every piece is fixed to ceiling, wall or floor, and how to photograph it. Use for any furnished room or when furniture looks simplified, plastic or floating.
---
# Lifelike furniture (أثاث واقعي)

> بالعربية: أثاث محسوب بالكامل داخل سكتش أب بلا ملفات جاهزة: وسائد مخيّطة، وطيّات قماش، وخامات بأي لون، وكل قطعة مثبّتة على سقفها أو جدارها أو أرضيتها.

## When to use
- Any furnished room or image; "realistic sofa", "curved sofa", "make the bed", "curtains"; «أثاث واقعي»، «قنفة»، «كنبة منحنية»، «ستائر»، «سرير مرتّب».
- The user says furniture looks simplified, plastic, or that something hangs in the air.

## Builder
`lifelike_furniture` (or the tool `place_furniture`, which adds style attributes and uses it by default).
Position = centre of the footprint, rotation 0 = front toward +Y, size = [width, depth, height].

| Type | Normal size mm | Notes |
|---|---|---|
| `sofa`, `loveseat` | 2200-2800 x 950-1050 x 780-850 | `shape: round` = curved sofa, depth 1200-1400; `channels: true` = vertical rolls |
| `armchair` | 800-950 x 800-950 x 750-850 | `shape: round` = barrel chair on a swivel foot |
| `chaise`, `pouf` | 1500-1700 x 750 x 780; 500-700 round x 420 | |
| `bed` | mattress + 160 wide, + 200 long, headboard 1000-1300 | duvet, folded top, throw, four pillows and three accent pillows |
| `chair` | 480-560 x 540-600 x 800-860 | `shape: round` wraps the back |
| `dining_table` | 750 high; 600 of edge per person | rect = boat shape on two fluted pedestals |
| `coffee_table`, `side_table`, `console`, `desk` | 350-420, 500-600, 780-850, 740-760 high | `decor: false` leaves the top empty |
| `curtain` | 150-200 deep, window + 400-600 wide | pleats, rings, clips, rail, wall brackets; `closed: true` |
| `chandelier`, `pendant` | underside at 2000-2200, above a table 750-850 over the top | give z of the underside |
| `floor_lamp`, `plant`, `mirror`, `wall_art`, `rug` | picture centre at 1450-1550 | `rug` with band and fringe |

Sizes are typical practice (Neufert ranges); for circulation run `check_layout` first.

## Materials
Cloth with any colour: `velvet #2F4F3F`, `boucle #E9E1D3`, `linen #D8CDBA`, `leather #8A5A3C`, `cotton #F3F0E9`, `knit #C9B79C`. In `place_furniture` a plain `#RRGGBB` on an upholstered piece becomes cloth by itself.
- One calm main cloth (boucle, linen), one deeper cloth (velvet) on chairs, one accent on pillows. Let pillows, throw and art share the accent.
- Tops in stone (`marble_carrara`, `marble_nero`, `stone_travertine`), bases in wood or `brass_brushed`.

## Everything is fixed (`attach: true`, the default)
| Piece | What happens |
|---|---|
| chandelier, pendant | the rods grow or shrink until the canopy touches the ceiling above; build the ceiling first |
| curtain, mirror, picture | moves back to the wall behind it (within 500 mm) |
| everything else | is set on the floor finish or rug under it (within 300 mm) |

A warning in the reply ("No ceiling above ...", "No wall within 500 mm ...") means the piece is NOT fixed: correct the position or build the missing ceiling or wall.
Finish with `qc_check`: it lists every piece that touches nothing (type `floating`) with the gap in millimetres.

## Procedure
1. Walls, floor finish, then the ceiling (`plugin_build gypsum_ceiling` or `gypsum_ceiling`).
2. Rug, large seats, tables, then chairs, lamps, curtains, plants, art.
3. `seed`: another number for a second sofa or chair group, so folds and pillows differ.
4. `qc_check`, then images.

## Images indoors
`build display_mode {"mode": "interior"}`: no edges and no cast shadows, faces shaded by the sun. With cast shadows on, the ceiling blocks the sun and all folds disappear. Turn the light with `set_shadows` so it comes from the window side.

## Examples
```json
{"tool": "build", "builder": "lifelike_furniture", "params": {"type": "sofa", "shape": "round", "channels": true, "size": [3200, 1350, 790], "origin": [1150, 2400, 0], "rotation": -90, "material": "boucle #EAE3D6", "accent_material": "velvet #7A4B3A"}}
{"tool": "build", "builder": "lifelike_furniture", "params": {"type": "bed", "size": [1960, 2200, 1150], "origin": [2000, 1100, 0], "material": "linen #CFC3B0", "throw_material": "knit #8C7B6B"}}
{"tool": "build", "builder": "lifelike_furniture", "params": {"type": "curtain", "size": [3200, 180, 2750], "origin": [2900, 4900, 0], "rotation": 180, "material": "linen #D6C8B0"}}
```

## Common mistakes
- Furnishing before the ceiling exists: lamps have nothing to reach; place them again afterwards.
- One flat colour for everything: use cloth materials, not bare hex colours, in `lifelike_furniture`.
- `lod: 1` for images: it is only a quick layout study.
- Copying the same seed everywhere: identical folds look artificial.
- The same default sofa in every room and every project: use `varied_furniture` (skill `furniture-variety`), which changes
  the design, cloth and colour per room and remembers earlier projects.
