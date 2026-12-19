# Design DNA - l14_majlis_tv_glass_chandelier_gd

- **Project:** living_rooms  
- **Image:** `design_refs/living_rooms/l14_majlis_tv_glass_chandelier_gd.jpg` (1179×1069 px)  
- **Space:** majlis with TV wall  
- **Source:** Pinterest (GD studio; user supplied); render  
- **Data:** [l14_majlis_tv_glass_chandelier_gd.json](l14_majlis_tv_glass_chandelier_gd.json) (schema `mzory.design_analysis/0.1-draft`)

> Tags: **[visible]** seen in the image · **[inferred]** professional inference from evidence in the image · **[assumed]** not visible, from a professional standard (source given). Percentages are confidence.


## 0. Scale and room size (basis of every dimension)
- Method: sofa seat height as reference
- Reference: element: sofa seat height; assumed_mm: 450 **[inferred, 55 %]** - seat top above the floor line
- Warning: one reference only: sizes ±15-20 %
- length mm: 9000 **[assumed, 40 %]** - 4 modular sofas
- width mm: 6500 **[inferred, 45 %]** - 4 modular sofas
- ceiling height mm: 4200 **[inferred, 50 %]** - relative to the sofa / wall panels


## 1. Style and concept
- **Style:** contemporary Gulf majlis (tufted modular) **[inferred, 80 %]** - overall character
- **Style key:** `gulf_modern_majlis`
- **Concept:** long symmetric majlis toward a white TV wall with a marble console; tufted modular sofas; butterfly glass chandelier; linear ceiling lights **[inferred, 75 %]** - composition
- **Why it works:**
  - symmetry and a strong axis **[visible, 80 %]** - visible in the image
  - tone-on-tone greige with marble and bronze **[visible, 80 %]** - visible in the image
  - chandelier as the only exuberant element **[visible, 80 %]** - visible in the image


## 2. Colours and materials (60-30-10)
| Role | Colour | Sampled HEX | Material HEX | Share | Material | Finish | Tag |
|---|---|---|---|---|---|---|---|
| primary | greige | `#A99788` | `#E0D8CE` | 60 % | bouclé, wool rug | matt | visible 75 % |
| secondary | brown wood/fabric wall panels | `#615145` | `#6E5A48` | 20 % | wood veneer, fabric | satin | visible 70 % |
| secondary | white TV wall + marble | `#C2B2A2` | `#EFECE8` | 15 % | lacquer, Calacatta-type marble | matt / polished | visible 75 % |
| accent | bronze | `#44372E` | `#8C6A4A` | 5 % | bronze table bases | satin | visible 70 % |

hex_sampled = average of real pixels (includes the render light); hex_material = probable material colour in daylight [inferred].

**Dominant colours measured on the pixels [visible]:** `#A99788` 16.3 %, `#615145` 15.6 %, `#A38F7F` 14.1 %, `#9B8A7D` 12.3 %, `#948173` 12 %, `#44372E` 10.2 %, `#7D6D5F` 9.8 %, `#C2B2A2` 9.7 %


## 3. Furniture - design
| Piece | Count | Style | Size (mm) | Details | Materials |
|---|---|---|---|---|---|
| tufted modular sofas | 4 | biscuit-tufted | w: 2600; d: 1000; h: 750 **[inferred, 50 %]** - relative | cushions **[visible, 75 %]** - visible in the image | bouclé **[inferred, 55 %]** - colour and texture in the image |
| organic coffee tables | 2 | marble top on bronze drum | w: 1100; d: 700; h: 380 **[assumed, 45 %]** - relative | - **[visible, 75 %]** - visible in the image | marble, bronze **[visible, 55 %]** - colour and texture in the image |
| floating marble console | 1 | low | w: 3500; d: 450; h: 300 **[inferred, 45 %]** - relative | - **[visible, 75 %]** - visible in the image | marble **[visible, 55 %]** - colour and texture in the image |


## 4. Furniture - construction
_fabrication is not visible in a render: [inferred]/[assumed]_

**modular tufted sofas**
- frame: kiln-dried beech/pine 25-30 mm + 18 mm birch plywood; curves in laminated plywood **[assumed, 50 %]** - standard upholstery practice
- suspension: elastic webbing or no-sag springs at 100-120 mm **[assumed, 50 %]** - standard
- padding: seat HR foam 35-40 kg/m3 120-150 mm, back 25-30 kg/m3 + polyester wadding **[assumed, 50 %]** - standard
- joints: dowels + glue + corner blocks; staples for webbing **[assumed, 50 %]** - standard
- sequence: frame → suspension → foam → wadding → cut & sew cover → upholster → base/legs → cushions

**wall panelling**
- frame: veneer and fabric panels; French cleats or battens; 8-10 mm shadow joints **[inferred, 55 %]** - joints visible
- sequence: battens → cleats → panels → LED channels → edging


## 5. Furniture layout (vs. Neufert)
- Type: two rows of sofas facing across the axis toward the TV wall **[visible, 85 %]** - plan reading of the image
- Zones: majlis / TV **[inferred, 65 %]** - furniture groups
- Circulation: central axis **[inferred, 50 %]** - free floor in the image
- Doors / windows: window and door on the left **[inferred, 50 %]** - visible openings
- sofa to coffee table: 600 **[inferred, 45 %]** - visible gap
- across seating: 3200 **[inferred, 40 %]** - front edge to front edge
- neufert check: Neufert: sofa-to-coffee-table 400-450 mm (reach); walkways 600-900 mm; conversation distance ≤ 3.0-3.5 m; TV viewing distance ≈ 1.5-2.5 × screen diagonal


## 6. Lighting
- **general:** 4 recessed linear slots **[visible, 80 %]** - visible fitting / glow
- **task:** - **[visible, 80 %]** - visible fitting / glow
- **accent:** LED reveals, lit niche **[visible, 80 %]** - visible fitting / glow
- **decorative:** butterfly glass chandelier **[visible, 80 %]** - visible fitting / glow
- **CCT:** 3000 **[inferred, 70 %]** - warm glow of the sources K

**Lumen method** (`lighting_lumen_method`, assumed): target **200.0 lx** (lighting_targets / CIBSE-SLL Code for Lighting 2022; EN 12464-1:2021 covers workplaces, residential values are design recommendations).  
Room 9000×6500 mm, ceiling 4200 mm, work plane 750 mm, reflectance medium, MF 0.8.  
K = 1.094, UF = 0.474 → required **30854 lm** → **35** × 900 lm downlights (5 x 7), achieved 204.2 lx, 5.38 W/m².


## 7. Ceilings
- Levels: flat with recessed linear slots **[inferred, 50 %]** - steps and glow lines
- Details: linear slots **[visible, 75 %]** - visible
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
