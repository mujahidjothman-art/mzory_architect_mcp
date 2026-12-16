---
name: classical-accessories-styling
description: The final layer that makes a classical room look finished - mirrors and paintings with moulded gilt frames hung at gallery height or above consoles and mantels, pairs and symmetric groups, sconces flanking mirrors, vases, urns, sculpture in niches, table lamps, clocks and candelabra, brass and bronze door and furniture hardware matched to the room's metal, books and objects styled in odd numbers - with exact hanging rules and the wall_frame_art builder. Triggers - accessories, styling, decor, mirror, painting, art, frame, gallery wall, vase, sculpture, statue, niche, candelabra, door handles, hardware, brass, إكسسوارات، تنسيق، ديكور، مرآة، لوحة، إطار ذهبي، تماثيل، مزهريات، نيش، مقابض، نحاس، برونز.
---
# Classical accessories and styling (الإكسسوارات والتنسيق الكلاسيكي)

> بالعربية: هذه هي الطبقة الأخيرة التي تجعل الغرفة الكلاسيكية مكتملة. تحدد المرايا واللوحات بإطارات ذهبية
> وارتفاع تعليقها، والأزواج المتناظرة، والأبليكات حول المرآة، والمزهريات والتماثيل في النيشات، والمقابض النحاسية.
> وكلها بقواعد قياس دقيقة.

## When to use
- After furniture and lighting (`classical-furniture-and-fabrics`, `lighting-design`), before photography.

## Engineering standards
| Item | Value / rule | Source |
|---|---|---|
| Art centre height | ≈ 1450–1525 mm above the floor (gallery standard) | typical museum/gallery practice |
| Above furniture | bottom of the frame 150–250 mm above a sofa back, console or mantel | typical practice (`wall_frame_art` warns) |
| Width over furniture | art or mirror ≈ ⅔–¾ of the furniture/mantel width | typical practice |
| Sconces flanking a mirror | 150–250 mm from the frame, centre ≈ 1500–1700 mm | typical practice (`wall_sconce`) |
| Groups | odd numbers (3, 5) on shelves and tables; pairs on axes | styling practice |
| Door hardware | lever centre ≈ 900–1050 mm above the floor | typical practice; accessible range (ADA §308) |
| Metal | one metal family per room (brass/gilt or bronze), matching handles, sconces, frames | styling practice |

## Expert design rules
- **Axis and pairs**: mirror over the mantel, a pair of sconces, a pair of urns on the mantel ends, a pair of
  armchairs below — the classical room is read as a set of symmetric "stations".
- **Mirrors where they double the light or the view**: opposite windows, over the mantel, at the end of a
  corridor; never facing a bed head.
- **Niches** carry one object each (urn or sculpture), lit from above or inside.
- **Restraint**: fewer, larger pieces. Empty wall is part of the composition.
- **Hardware is ornament**: lever handles, escutcheons and hinges in the room's metal, on every door and cabinet.

## Builders and calculators
```json
{"tool": "build", "builder": "wall_frame_art",
 "params": {"origin": [3600, 4800, 0], "kind": "mirror", "width": 1100, "height": 1300, "above": 180, "base_top": 1300,
            "frame_material": "gold_leaf"}}
```
Mirror over a 1300 mm mantel shelf: bottom at 1480 mm, centre at 2130 mm (180 mm above the shelf).

```json
{"tool": "build", "builder": "wall_frame_art",
 "params": {"origin": [1200, 4800, 0], "kind": "painting", "width": 900, "height": 1200, "centre_height": 1500}}
```

```json
{"tool": "build", "builder": "wall_sconce",
 "params": {"origin": [2850, 4800, 0], "mount_height": 1700, "style": "candle", "arms": 2, "finish": "brass_brushed", "rotation": 0}}
```

```json
{"tool": "build", "builder": "niche",
 "params": {"origin": [6000, 4800, 0], "width": 700, "height": 1500, "sill_height": 900, "surround": true}}
```

```json
{"tool": "build", "builder": "planter", "params": {"origin": [6350, 4600, 900], "type": "urn", "size": 450, "plant": false}}
```

## Procedure
1. List the room's stations (mantel, console, sofa wall, niches, doors) on the axes.
2. Mirrors and art with `wall_frame_art` (gallery height or above furniture); sconce pairs.
3. Objects in niches and on mantels/consoles (urns, vases, clocks) in pairs or odd groups.
4. Check hardware and metal consistency; `capture_view` one-point on each station (`architectural-photography`).

## Common mistakes
- Art hung at 2.2 m "because the ceiling is high"; tiny frames on a big wall.
- Chrome handles with brass sconces and gilt frames in the same room.
- Every surface covered with objects.

## Sources
- U.S. Access Board – 2010 ADA Standards §308 (reach ranges for operable parts) – https://www.access-board.gov/ada/
- Edith Wharton & Ogden Codman Jr., *The Decoration of Houses* (1897), ch. on bric-à-brac – https://www.gutenberg.org/ebooks/40367
- Hanging heights and groupings above are professional rules of thumb.
