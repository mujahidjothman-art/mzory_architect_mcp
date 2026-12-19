# Design DNA - l03_curved_cream_grey_sofas

- **Project:** living_rooms  
- **Image:** `design_refs/living_rooms/l03_curved_cream_grey_sofas.jpg` (735×672 px)  
- **Space:** living room  
- **Source:** Pinterest / social media (user supplied); render  
- **Data:** [l03_curved_cream_grey_sofas.json](l03_curved_cream_grey_sofas.json) (schema `mzory.design_analysis/0.1-draft`)

> Tags: **[visible]** seen in the image · **[inferred]** professional inference from evidence in the image · **[assumed]** not visible, from a professional standard (source given). Percentages are confidence.


## 0. Scale and room size (basis of every dimension)
- Method: sofa seat height as reference
- Reference: element: sofa seat height; assumed_mm: 450 **[inferred, 55 %]** - seat top above the floor line
- Warning: one reference only: sizes ±15-20 %
- length mm: 5500 **[inferred, 40 %]** - sofa ≈2.6 m
- width mm: 5000 **[inferred, 45 %]** - sofa ≈2.6 m
- ceiling height mm: 3000 **[inferred, 50 %]** - relative to the sofa / wall panels


## 1. Style and concept
- **Style:** soft modern luxe (curved, two-tone) **[inferred, 80 %]** - overall character
- **Style key:** `soft_modern_curved`
- **Concept:** curved channel-tufted cream sofa and three swivel tub chairs with charcoal shells around fluted drum tables; double gold ring chandelier **[inferred, 75 %]** - composition
- **Why it works:**
  - curves everywhere (sofa, chairs, drums, rings) **[visible, 80 %]** - visible in the image
  - two-tone cream/charcoal repeated on every seat **[visible, 80 %]** - visible in the image
  - LED-framed wall panel behind prints **[visible, 80 %]** - visible in the image


## 2. Colours and materials (60-30-10)
| Role | Colour | Sampled HEX | Material HEX | Share | Material | Finish | Tag |
|---|---|---|---|---|---|---|---|
| primary | cream | `#EBDCCE` | `#EDE6DC` | 55 % | bouclé / velvet | matt | visible 80 % |
| secondary | charcoal grey | `#422E20` | `#4A4A4C` | 25 % | velvet shells | velvet | visible 75 % |
| secondary | dark wood slats / shelves | `#67503D` | `#4E3A2A` | 10 % | walnut veneer | satin | visible 70 % |
| accent | gold | `#D0AE94` | `#B8964E` | 10 % | brushed gold metal | satin | visible 75 % |

hex_sampled = average of real pixels (includes the render light); hex_material = probable material colour in daylight [inferred].

**Dominant colours measured on the pixels [visible]:** `#422E20` 15.4 %, `#D0AE94` 15.1 %, `#BD977B` 13.4 %, `#977358` 12.6 %, `#A78A76` 12.3 %, `#2A1B10` 10.9 %, `#EBDCCE` 10.8 %, `#67503D` 9.5 %

**Materials:**
- surface: floor; material: polished beige marble/porcelain **[visible, 70 %]** - reflections


## 3. Furniture - design
| Piece | Count | Style | Size (mm) | Details | Materials |
|---|---|---|---|---|---|
| curved sofa | 1 | channel-tufted, curved | w: 2800; d: 1000; h: 780 **[inferred, 45 %]** - relative | charcoal outer shell **[visible, 75 %]** - visible in the image | cream + charcoal velvet **[inferred, 55 %]** - colour and texture in the image |
| swivel tub chairs | 3 | channel-tufted | w: 850; d: 850; h: 750 **[assumed, 45 %]** - relative | two-tone **[visible, 75 %]** - visible in the image | velvet **[inferred, 55 %]** - colour and texture in the image |
| fluted drum coffee tables | 2 | black and cream fluted drums with gold base | d: 700; h: 400 **[inferred, 45 %]** - relative | marble tops **[visible, 75 %]** - visible in the image | lacquer, marble, gold **[inferred, 55 %]** - colour and texture in the image |
| double ring LED chandelier | 1 | two gold rings | d: 1000 **[inferred, 45 %]** - relative | gold rings **[visible, 75 %]** - visible in the image | metal + LED **[inferred, 55 %]** - colour and texture in the image |


## 4. Furniture - construction
_fabrication is not visible in a render: [inferred]/[assumed]_

**sofas / armchairs**
- frame: kiln-dried beech/pine 25-30 mm + 18 mm birch plywood; curves in laminated plywood **[assumed, 50 %]** - standard upholstery practice
- suspension: elastic webbing or no-sag springs at 100-120 mm **[assumed, 50 %]** - standard
- padding: seat HR foam 35-40 kg/m3 120-150 mm, back 25-30 kg/m3 + polyester wadding **[assumed, 50 %]** - standard
- joints: dowels + glue + corner blocks; staples for webbing **[assumed, 50 %]** - standard
- sequence: frame → suspension → foam → wadding → cut & sew cover → upholster → base/legs → cushions

**wall panelling**
- frame: painted MDF panel with LED edge; French cleats or battens; 8-10 mm shadow joints **[inferred, 55 %]** - joints visible
- sequence: battens → cleats → panels → LED channels → edging


## 5. Furniture layout (vs. Neufert)
- Type: circular grouping: sofa + 3 chairs **[visible, 85 %]** - plan reading of the image
- Zones: conversation group **[inferred, 65 %]** - furniture groups
- Circulation: around the group **[inferred, 50 %]** - free floor in the image
- Doors / windows: balcony door on the right **[inferred, 50 %]** - visible openings
- sofa to coffee table: 450 **[inferred, 45 %]** - visible gap
- across seating: 2600 **[inferred, 40 %]** - front edge to front edge
- neufert check: Neufert: sofa-to-coffee-table 400-450 mm (reach); walkways 600-900 mm; conversation distance ≤ 3.0-3.5 m; TV viewing distance ≈ 1.5-2.5 × screen diagonal


## 6. Lighting
- **general:** downlights + cove **[visible, 80 %]** - visible fitting / glow
- **task:** - **[visible, 80 %]** - visible fitting / glow
- **accent:** LED frame on the wall panel, lit shelves **[visible, 80 %]** - visible fitting / glow
- **decorative:** ring chandelier **[visible, 80 %]** - visible fitting / glow
- **CCT:** 3000 **[inferred, 70 %]** - warm glow of the sources K

**Lumen method** (`lighting_lumen_method`, assumed): target **150.0 lx** (lighting_targets / CIBSE-SLL Code for Lighting 2022; EN 12464-1:2021 covers workplaces, residential values are design recommendations).  
Room 5500×5000 mm, ceiling 3000 mm, work plane 750 mm, reflectance medium, MF 0.8.  
K = 1.164, UF = 0.486 → required **10610 lm** → **12** × 900 lm downlights (3 x 4), achieved 152.8 lx, 3.93 W/m².


## 7. Ceilings
- Levels: dropped perimeter with cove **[inferred, 50 %]** - steps and glow lines
- Details: downlights **[visible, 75 %]** - visible
- Cornices: none (shadow gaps / coves) **[visible, 75 %]** - edges


## 8. Kitchen
n/a


## 9. Facade
n/a


## 10. Columns and ornament (sections in cm, ready for followme)
- Classical order: n/a
- Ornament: none

**Profile - gypsum cove (raft edge)** **[inferred 45 %]**  
Origin: slab soffit at the raft edge; x toward the wall, y up. Path (followme): raft perimeter.  
Points (cm, closed):

```
(0,-20) (50,-20) (50,0) (48,0) (48,-10) (1.2,-10) (1.2,-5) (0,-5)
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
