---
name: rococo-onlays
description: Rococo / Louis XV / Baroque appliques (onlays) of the kind cast in polyurethane, resin or carved wood and finished in antique bronze, gilt or paint - scroll centre onlays (8 variants x 7 centres), left / right scroll pairs, corner and plume corners, crests, vertical drops, oval medallions, ribbon bows, flower swags and asymmetric rocaille cartouches - sized to the panel, door, headboard or wall they sit on, modelled in SketchUp and exported for CNC / moulding. Part of the architectural-ornamentation engine. Triggers - onlay, applique, appliqué, scroll onlay, corner onlay, rococo, Louis XV, baroque ornament, furniture ornament, headboard, wardrobe ornament, ribbon bow, rocaille, زخرفة لاصقة، أونلاي، أبليك، زخارف أثاث، زخرفة كلاسيك للأبواب، زخارف خزانة، زخرفة رأس السرير، زاوية زخرفية، شريطة، فيونكة، روكوكو، لويس الخامس عشر.
---
# Rococo onlays (الزخارف اللاصقة: روكوكو ولويس الخامس عشر)

> بالعربية: هذه هي الزخارف التي تُلصق على الأبواب والخزائن ورؤوس الأسرّة والجدران والمرايا، مثل القطعة التي
> صوّرتها. المهارة تبني عائلة كاملة منها:
> - **زخرفة الوسط الأفقية:** 8 أنماط للذراع و7 أنواع للوسط، أي 56 تركيبة من شكل واحد.
> - **باقي الأشكال:** زوج يمين ويسار، وزاوية، وزاوية ريشية، وتاج، وزخرفة عمودية، وميدالية بيضاوية، وفيونكة
>   (شريطة) بزهور أو إكليل، وإكليل زهور معلّق، وكارتوش روكاي غير متماثل.
> - **ما معها:** قواعد المقاسات والعمق والتشطيب (برونز قديم أو تذهيب أو دهان) والتركيب.

## When to use
Doors and wardrobe panels, bed heads, dressers and drawer fronts, mirror and door crowns, wall panels, fireplace
surrounds, ceiling coffers - classic / neoclassic interiors (very common in Iraqi and Kurdish villas).
Governing skill: `architectural-ornamentation`.

## The vocabulary (what makes it rococo)
Rocaille ornament is built from shell and rock forms, C- and S-scrolls, deliberate asymmetry and leafy sprays; a
handful of shapes - shell, C-scroll, S-curve, leaf - are bent and combined to frame anything. In the engine:

| Element | Where |
|---|---|
| C-scroll with a bead eye | inner scroll of every onlay arm (`volute`) |
| S-stem sheathed in acanthus | the arm (`leaves`, `stem` knobs) |
| Flame leaves (curling crests) | `flames` knob, plume corners |
| Centre: flower, rosette, shell, palmette, acanthus, cartouche, bead | `center` |
| Scroll tips | `tail`: curl, double, leaf, none |
| Asymmetry | `rocaille_cartouche`, `scroll_pair` (left / right) |
| Louis XVI softening | `ribbon_bow`, `floral_swag`, `scroll_medallion` |

## Types and parameters
| Motif | Use | Key parameters |
|---|---|---|
| `scroll_onlay` | horizontal centre onlay (the photo type) | `variant` louis_xv / regence / baroque / delicate / long_arm / crown / wave / minimal; `center`; `tails` |
| `scroll_pair` | one arm, ordered left + right | `side`, `variant` |
| `corner_onlay` | panel corners | `variant`, `center`; width = arm length |
| `plume_corner` | feathered corner | `plumes`, `arms` |
| `scroll_crest` | taller crown for mirrors, bed heads, doors | `center` shell / flower / rosette / cartouche |
| `scroll_drop` | vertical pendant for stiles, pilasters | `height`, `variant`, `center` |
| `scroll_medallion` | oval beaded medallion with arms | `center`, `variant` |
| `ribbon_bow` | Louis XVI bow with tails | `drop` flowers / wreath / none |
| `floral_swag` | light flower-and-ribbon swag | `sag`, `flowers` |
| `rocaille_cartouche` | asymmetric shell cartouche | `mirror` |

## Sizing rules (expert practice)
| Host | Onlay size |
|---|---|
| Door / wardrobe panel | centre onlay 0.5-0.7 of the panel width; corners: arm ≈ 1/5-1/4 of the short side |
| Over a door or mirror | crest ≈ opening width (+ architraves), height ≈ 0.3-0.4 of its width |
| Bed head | crest ≈ 0.6-0.8 of the headboard width |
| Stile / pilaster | drop ≈ 1/3-1/2 of its height, width ≤ 0.8 of the stile |
| Relief depth | about 1/7-1/15 of the width (catalogue onlays), default width / 16; never under ~6 mm |
| Viewing | interior pieces are seen at 1-4 m: grooves ≥ 1.5 mm, beads ≥ 4 mm |

## Expert design rules
1. **One family per room**: pick one variant and repeat it - corners, centres and drops in the same variant
   and centre type; vary only size.
2. **Hierarchy**: the bed head or main door gets the crest; secondary doors get centre onlays; drawers get small
   onlays or pairs.
3. **Symmetry with a twist**: Louis XV allows asymmetry inside a symmetric layout - mirror the `rocaille_cartouche`
   or `scroll_pair` on the other side.
4. **Finishes** (SketchUp materials): `bronze_antique` (the photo), `gilt_antique`, `gold_leaf`, or the panel colour
   with a darker glaze; paint the onlay and the moulding frame in one finish.
5. **Fabrication**: PU / resin cast from a silicone mould of a CNC-milled master (`fabrication.material: "pu_foam"`
   for the master, then casting); wood: CNC + hand finishing (`"wood"`); interior only for gypsum and MDF.
6. **Fixing**: PU onlays are glued (PU / construction adhesive) and pinned; heavy pieces on doors need a check
   of door weight and hinges.

## Tools
```json
{"tool": "ornament_generate", "motif": "scroll_onlay", "component_id": "AO-WARDROBE-ONLAY-01",
 "params": {"width": 600, "variant": "louis_xv", "center": "flower"}, "material": "bronze_antique",
 "placement": {"surface": "wall", "origin": [0, -20, 2050]}, "fabrication": {"material": "pu_foam", "tool_diameter": 3}}
```

```json
{"tool": "ornament_generate", "motif": "corner_onlay", "component_id": "AO-WARDROBE-CORNER-01",
 "params": {"width": 140, "variant": "louis_xv"}, "material": "bronze_antique", "place": false}
```

```json
{"tool": "ornament_generate", "motif": "scroll_crest", "component_id": "AO-BEDHEAD-CREST-01",
 "params": {"width": 1100, "center": "shell", "variant": "baroque"}, "material": "gilt_antique",
 "placement": {"origin": [0, -60, 1450]}}
```

```json
{"tool": "ornament_generate", "motif": "ribbon_bow", "component_id": "AO-MIRROR-BOW-01",
 "params": {"width": 260, "drop": "flowers"}, "material": "gilt_antique", "place": false}
```

```json
{"tool": "ornament_generate", "motif": "rocaille_cartouche", "component_id": "AO-OVERDOOR-ROCAILLE-01",
 "params": {"width": 500, "mirror": 0}, "placement": {"origin": [0, 0, 2450]}}
```

```json
{"tool": "ornament_generate", "motif": "scroll_drop", "component_id": "AO-STILE-DROP-01",
 "params": {"width": 160, "height": 600, "variant": "delicate", "center": "rosette"}, "place": false}
```

```json
{"tool": "build", "builder": "wardrobe", "params": {"width": 1800}}
```

## Procedure
1. Measure the host (panel, door, headboard) → choose the type and size from the table.
2. Prototype one piece at `detail: "standard"`, look at the returned preview, place it, `capture_view`.
3. Choose the family (variant + centre) and generate corners / drops / pairs in the same family.
4. Approve, then repeat with `placement.repeat` or more placements.
5. Fabrication pass: `detail: "high"`, material, tool; read warnings; deliver STL + heightmap + DXF + manifest.

## Common mistakes
- Mixing variants and centres in one room.
- Onlays too big for the panel (more than ~0.7 of its width) or too flat to read.
- Gilt onlays on a matt panel with no other gilt element - repeat the finish on the moulding.
- Fine grooves on painted PU: the paint fills under ~1.5 mm.

## Sources
- Rococo / rocaille vocabulary: https://madegooddesigns.com/rococo/ ; https://en.wikipedia.org/wiki/Rocaille
- Catalogue types and sizes (scroll centre, shell centre, plume corners, ribbon bows, swags, drops):
  https://www.houzz.com/products/victorian/building-materials/manufacturer--ekena_millwork ;
  https://shop.pacificcolumns.com/millwork/appliques-onlays.html?page=3 ;
  https://www.outwater.com/categories-list/carved-elements/appliques-and-ornaments/polyurethane-appliques-and-ornaments
- J. Paul Getty Museum, *Rococo Ébénisterie Furniture* (2021) - corner mounts, apron mounts, foliate scroll frames:
  https://www.getty.edu/publications/rococo/catalogue/17/
