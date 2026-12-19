---
name: classical-style-identities
description: "The four classical identities a villa can take and the rules that stop them mixing - French Neoclassical (Louis XVI boiserie, pale palette, gilt accents, Versailles parquet), Italian Classic (Palladian stone, columns, travertine, terracotta, arches), Royal Classic (rich gilt ornament, coffered and painted ceilings, damask, crystal) and Modern Neoclassical (simplified mouldings, neutral palette, fewer ornaments) - for each: facade, ceilings, walls, floors, furniture, fabrics, lighting, colours, materials, signature elements, what is forbidden, and the builder settings that produce it; plus how to run a Hybrid with clear rules. Use with classical-villa. Triggers - French classic, Louis XVI, Italian classic, royal classic, palace style, modern neoclassical, neoclassic, new classic, hybrid classic, كلاسيك فرنسي، لويس، كلاسيك إيطالي، كلاسيك ملكي، قصور، نيو كلاسيك، كلاسيك معاصر، دمج الطرز."
---
# Classical style identities (هويات الطراز الكلاسيكي)

> بالعربية: الكلاسيك ليس طرازاً واحداً. هذه المهارة تحدد أربع هويات: الفرنسي، والإيطالي، والملكي،
> والنيو كلاسيك المعاصر. لكل هوية قواعدها في الواجهة والسقف والجدران والأرضيات والأثاث والأقمشة والألوان،
> وما يُمنع فيها. وتشرح كيف تُدمج الهويات (Hybrid) بضوابط واضحة حتى لا تختلط العناصر عشوائياً.

## When to use
- Before the first sketch of any classical villa or classical interior, and whenever a reference image is given.
- When a design "looks crowded" or mixed: check it against one identity.

## Engineering standards (identity matrix)
| | French Neoclassical | Italian Classic | Royal Classic | Modern Neoclassical |
|---|---|---|---|---|
| Facade | smooth ashlar, pilasters, segmental pediments, French windows, wrought-iron balconies | Palladian portico, rusticated base, travertine, arches, loggias | giant order (2 storeys), domes/attics, sculpture, heavy cornices | simplified cornice, flat pilaster strips, plain surrounds |
| Ceilings | cove + medallion, light coffering | beams or deep coffers, vaults | painted panels, gilt coffers, multiple medallions | shadow gap + one fine crown, tray |
| Walls | boiserie panels with rosettes, pale paint | plaster, stone, pilasters, niches | damask/silk panels, gilt mouldings, mirrors | flat panel moulding, one colour |
| Floors | Versailles parquet, herringbone, marble borders | travertine/marble, terracotta in service areas | marble inlays, medallions, rich borders | large-format marble/porcelain, slim border |
| Furniture | Louis XV/XVI (cabriole / fluted legs), bergères | walnut, carved, heavier | gilt carved, tufted, large scale | classic silhouettes, plain legs, bouclé/velvet |
| Fabrics | silk, toile, linen, soft pastel | linen, brocade, earth tones | velvet, damask, fringes, swags | linen, velvet accents, no fringe |
| Lighting | crystal chandeliers, candle sconces | iron/bronze lanterns, chandeliers | multi-tier crystal, many sconces | modern chandeliers, cove light, few fittings |
| Palette | ivory, pale grey, powder blue, gilt | ochre, terracotta, warm stone, olive | gold, burgundy, royal blue, cream | white, greige, taupe, black/brass accent |
| Forbidden | heavy dark wood everywhere | gilt overload | minimal bare walls | swags, fringes, gold leaf on everything |

These identities are descriptive design guidance (history of style), not codes.

## Expert design rules
- **One identity per building**; per-room variation only inside the same family (a Royal majlis in an
  Italian villa is acceptable, a Modern bedroom is not).
- **Hybrid with rules** (when the client asks for it): choose a *base* identity for the shell (facade,
  doors, ceilings, floors) and allow a *second* identity only in loose furniture, fabrics and lighting. Never
  mix two orders, two ceiling languages or two metals (brass vs chrome) in one room.
- **Ornament density**: Modern Neo ≈ 1 ornament level, French ≈ 2, Italian ≈ 2–3 (stone mass), Royal ≈ 3–4;
  keep the level the same in every room of a floor.
- **Gold** is an accent (≤ 10 % of the visible surfaces) except in Royal; frames, fittings and one band.

## Builders and calculators (settings per identity)
| Element | French | Italian | Royal | Modern Neo |
|---|---|---|---|---|
| `crown_moulding.style` | `ogee` / `classic` | `classic` | `dentil` | `modern_step` |
| `wall_panelling.style` | `boiserie` + `gold_leaf` accent | – (plaster, `niche`) | `boiserie` + `gold_leaf` | `boiserie` one colour |
| ceiling | `gypsum_ceiling` `cove` + `ceiling_medallion` | `coffered_ceiling` deep beams | `coffered_ceiling` + medallions | `gypsum_ceiling` `flat`/`double_tray` |
| floor | `floor_finish` `herringbone` (`parquet_basketweave`/`oak_floor`) | `stone_travertine`, `straight` | `floor_medallion` + border | large `porcelain_600`, thin border |
| `curtain_pelmet.style` | `shaped` | `box` | `swag` | none (curtains only) |
| order (`colonnade`) | `ionic` | `ionic` / `tuscan` | `corinthian` / `composite` | pilaster strips only |

```json
{"tool": "build", "builder": "crown_moulding",
 "params": {"length": 6000, "width": 4500, "ceiling_height": 3600, "style": "modern_step"}}
```

```json
{"tool": "build", "builder": "floor_finish",
 "params": {"points": [[0, 0], [6000, 0], [6000, 4500], [0, 4500]], "material": "oak_floor", "tile_size": [600, 100],
            "pattern": "herringbone", "border_width": 150, "border_material": "walnut"}}
```

## Procedure
1. Ask or derive the identity (reference photo → matrix row by row); state it at the top of the design.
2. Write the room-by-room settings table from the matrix before modelling.
3. Build; after each room, `capture_view` and compare against the identity's "forbidden" row.
4. Run `model-quality-control` and a visual consistency pass across all rooms of a floor.

## Common mistakes
- French boiserie + Italian travertine coffers + Royal swags in one salon.
- Chrome taps and black aluminium windows in a French or Royal interior.
- "Modern neoclassical" that keeps every swag and fringe of Royal.

## Sources
- Edith Wharton & Ogden Codman Jr., *The Decoration of Houses* (1897) – https://www.gutenberg.org/ebooks/40367
- Andrea Palladio, *The Four Books of Architecture* (1570), Dover reprint
- Francis D. K. Ching, *A Visual Dictionary of Architecture*, 2nd ed., Wiley
- John Fleming & Hugh Honour, *The Penguin Dictionary of Decorative Arts* (furniture styles: Louis XV, Louis XVI)
