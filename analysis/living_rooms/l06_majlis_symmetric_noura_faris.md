# Design DNA - l06_majlis_symmetric_noura_faris

- **Project:** living_rooms  
- **Image:** `design_refs/living_rooms/l06_majlis_symmetric_noura_faris.jpg` (736×613 px)  
- **Space:** majlis (long, symmetric)  
- **Source:** Pinterest (Noura Faris Designs; user supplied); render  
- **Data:** [l06_majlis_symmetric_noura_faris.json](l06_majlis_symmetric_noura_faris.json) (schema `mzory.design_analysis/0.1-draft`)

> Tags: **[visible]** seen in the image · **[inferred]** professional inference from evidence in the image · **[assumed]** not visible, from a professional standard (source given). Percentages are confidence.


## 0. Scale and room size (basis of every dimension)
- Method: sofa seat height as reference
- Reference: element: sofa seat height; assumed_mm: 450 **[inferred, 55 %]** - seat top above the floor line
- Warning: one reference only: sizes ±15-20 %
- length mm: 10000 **[assumed, 40 %]** - four sofas along the sides
- width mm: 6500 **[inferred, 45 %]** - four sofas along the sides
- ceiling height mm: 4200 **[inferred, 50 %]** - relative to the sofa / wall panels


## 1. Style and concept
- **Style:** contemporary Gulf majlis (light, symmetric) **[inferred, 80 %]** - overall character
- **Style key:** `gulf_modern_majlis`
- **Concept:** four soft curvy sofas face each other along a central axis ending in a glazed wall and a sculptural glass chandelier **[inferred, 75 %]** - composition
- **Why it works:**
  - strict symmetry and a long axis **[visible, 80 %]** - visible in the image
  - light grey-beige with oak panels: calm **[visible, 80 %]** - visible in the image
  - chandelier cluster marks the centre **[visible, 80 %]** - visible in the image


## 2. Colours and materials (60-30-10)
| Role | Colour | Sampled HEX | Material HEX | Share | Material | Finish | Tag |
|---|---|---|---|---|---|---|---|
| primary | light grey-beige | `#ABA8A4` | `#E3DFD9` | 60 % | bouclé, plaster, rug | matt | visible 80 % |
| secondary | oak panels | `#9D9690` | `#B59C7E` | 20 % | oak veneer with LED | satin | inferred 60 % |
| secondary | taupe curtains & cushions | `#786D65` | `#8C7766` | 15 % | linen, velvet | matt | visible 75 % |
| accent | marble & black | `#4E443E` | `#EAE6E0` | 5 % | marble block tables, black floor lamps | polished | visible 75 % |

hex_sampled = average of real pixels (includes the render light); hex_material = probable material colour in daylight [inferred].

**Dominant colours measured on the pixels [visible]:** `#A6A19D` 14.6 %, `#9F9D99` 14.3 %, `#ABA8A4` 14.1 %, `#9D9690` 13.4 %, `#786D65` 12.9 %, `#4E443E` 10.5 %, `#C0BCB7` 10.4 %, `#8D8882` 9.8 %


## 3. Furniture - design
| Piece | Count | Style | Size (mm) | Details | Materials |
|---|---|---|---|---|---|
| curved sofas | 4 | soft rounded, low | w: 2600; d: 1000; h: 750 **[inferred, 45 %]** - relative | taupe/olive cushions **[visible, 75 %]** - visible in the image | bouclé **[inferred, 55 %]** - colour and texture in the image |
| marble block tables | 2 | square/rect | w: 1100; d: 1100; h: 350 **[assumed, 45 %]** - relative | veined marble **[visible, 75 %]** - visible in the image | marble **[visible, 55 %]** - colour and texture in the image |


## 4. Furniture - construction
_fabrication is not visible in a render: [inferred]/[assumed]_

**sofas / armchairs**
- frame: kiln-dried beech/pine 25-30 mm + 18 mm birch plywood; curves in laminated plywood **[assumed, 50 %]** - standard upholstery practice
- suspension: elastic webbing or no-sag springs at 100-120 mm **[assumed, 50 %]** - standard
- padding: seat HR foam 35-40 kg/m3 120-150 mm, back 25-30 kg/m3 + polyester wadding **[assumed, 50 %]** - standard
- joints: dowels + glue + corner blocks; staples for webbing **[assumed, 50 %]** - standard
- sequence: frame → suspension → foam → wadding → cut & sew cover → upholster → base/legs → cushions

**wall panelling**
- frame: oak veneer; French cleats or battens; 8-10 mm shadow joints **[inferred, 55 %]** - joints visible
- sequence: battens → cleats → panels → LED channels → edging


## 5. Furniture layout (vs. Neufert)
- Type: two pairs of sofas facing across the axis, tables in the centre **[visible, 85 %]** - plan reading of the image
- Zones: majlis conversation **[inferred, 65 %]** - furniture groups
- Circulation: central axis to the glazing **[inferred, 50 %]** - free floor in the image
- Doors / windows: glazed wall at the end, curtains on both sides **[inferred, 50 %]** - visible openings
- sofa to coffee table: 700 **[inferred, 45 %]** - visible gap
- across seating: 3400 **[inferred, 40 %]** - front edge to front edge
- neufert check: Neufert: sofa-to-coffee-table 400-450 mm (reach); walkways 600-900 mm; conversation distance ≤ 3.0-3.5 m; TV viewing distance ≈ 1.5-2.5 × screen diagonal


## 6. Lighting
- **general:** 2 recessed linear tracks with spots **[visible, 80 %]** - visible fitting / glow
- **task:** black arc floor lamps **[visible, 80 %]** - visible fitting / glow
- **accent:** LED reveals in wall panels **[visible, 80 %]** - visible fitting / glow
- **decorative:** glass-leaf chandelier **[visible, 80 %]** - visible fitting / glow
- **CCT:** 3000 **[inferred, 70 %]** - warm glow of the sources K

**Lumen method** (`lighting_lumen_method`, assumed): target **200.0 lx** (lighting_targets / CIBSE-SLL Code for Lighting 2022; EN 12464-1:2021 covers workplaces, residential values are design recommendations).  
Room 10000×6500 mm, ceiling 4200 mm, work plane 750 mm, reflectance medium, MF 0.8.  
K = 1.142, UF = 0.483 → required **33644 lm** → **38** × 900 lm downlights (2 x 19), achieved 203.1 lx, 5.26 W/m².


## 7. Ceilings
- Levels: flat with two recessed linear lines along the long sides **[inferred, 50 %]** - steps and glow lines
- Details: linear tracks **[visible, 75 %]** - visible
- Cornices: none (shadow gaps / coves) **[visible, 75 %]** - edges


## 8. Kitchen
n/a


## 9. Facade
n/a


## 10. Columns and ornament (sections in cm, ready for followme)
- Classical order: n/a
- Ornament: none

**Profile - recessed linear light slot** **[inferred 45 %]**  
Origin: ceiling face; x across the slot, y up into the void. Path (followme): straight runs in the ceiling.  
Points (cm, closed):

```
(0,0) (0,-1.25) (-1.5,-1.25) (-1.5,-8) (6.5,-8) (6.5,-1.25) (5,-1.25) (5,0)
```


## 11. Exterior
n/a


## 12. Gaps
**Cannot be known from the image:**
- real room size (all sizes from one furniture reference) **[visible, 100 %]** - no door/tile visible
- entrance and window positions outside the frame **[visible, 100 %]** - one view
- floor under the rug, HVAC grilles **[visible, 100 %]** - hidden
- real fabrics, veneers and stone **[visible, 100 %]** - render textures
- light fittings' models, lumens and beam angles **[visible, 100 %]** - render

**To raise the accuracy, please provide:**
1. room plan with dimensions, door and windows
2. clear ceiling height and beams
3. chosen furniture sizes/models
4. material samples
