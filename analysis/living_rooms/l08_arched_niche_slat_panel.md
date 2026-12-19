# Design DNA - l08_arched_niche_slat_panel

- **Project:** living_rooms  
- **Image:** `design_refs/living_rooms/l08_arched_niche_slat_panel.jpg` (1080×1920 px)  
- **Space:** living room (TV-less feature wall), video frame  
- **Source:** Pinterest collage video by Cihad Jamal (user supplied); frame  
- **Data:** [l08_arched_niche_slat_panel.json](l08_arched_niche_slat_panel.json) (schema `mzory.design_analysis/0.1-draft`)

> Tags: **[visible]** seen in the image · **[inferred]** professional inference from evidence in the image · **[assumed]** not visible, from a professional standard (source given). Percentages are confidence.


## 0. Scale and room size (basis of every dimension)
- Method: sofa seat height as reference
- Reference: element: sofa seat height; assumed_mm: 450 **[inferred, 55 %]** - seat top above the floor line
- Warning: one reference only: sizes ±15-20 %
- length mm: 5500 **[inferred, 40 %]** - L-sofa ≈3 m
- width mm: 4500 **[inferred, 45 %]** - L-sofa ≈3 m
- ceiling height mm: 3000 **[inferred, 50 %]** - relative to the sofa / wall panels


## 1. Style and concept
- **Style:** warm contemporary with arches and botanical mural **[inferred, 80 %]** - overall character
- **Style key:** `soft_modern_arches`
- **Concept:** symmetric wall: lit arched niche with palm mural, central walnut slat panel with metal leaf sculpture, two lit arched niches with round art **[inferred, 75 %]** - composition
- **Why it works:**
  - arches + slats **[visible, 80 %]** - visible in the image
  - lit niches give depth **[visible, 80 %]** - visible in the image
  - green mural accent **[visible, 80 %]** - visible in the image


## 2. Colours and materials (60-30-10)
| Role | Colour | Sampled HEX | Material HEX | Share | Material | Finish | Tag |
|---|---|---|---|---|---|---|---|
| primary | warm white walls | `#E5E5E5` | `#EDE8E1` | 55 % | paint | matt | visible 70 % |
| secondary | walnut slats | `#513F2D` | `#5E4430` | 20 % | walnut | satin | visible 75 % |
| secondary | grey sofa / beige rug | `#A89886` | `#BDB5AA` | 20 % | fabric, wool | matt | visible 70 % |
| accent | palm green & black/gold art | `#7D6B58` | `#5E6B4E` | 5 % | mural, metal art | matt | visible 60 % |

hex_sampled = average of real pixels (includes the render light); hex_material = probable material colour in daylight [inferred].

**Dominant colours measured on the pixels [visible]:** `#E5E5E5` 24.4 %, `#513F2D` 20.8 %, `#7D6B58` 15.5 %, `#A89886` 14.4 %, `#948271` 13.4 %, `#C3B6A6` 9.4 %, `#E7E4E1` 1.1 %, `#F0EBE2` 1 %


## 3. Furniture - design
| Piece | Count | Style | Size (mm) | Details | Materials |
|---|---|---|---|---|---|
| L sofa | 1 | low modern | w: 3000; d: 1800; h: 750 **[assumed, 45 %]** - relative | cushions **[visible, 75 %]** - visible in the image | grey fabric **[inferred, 55 %]** - colour and texture in the image |
| block coffee table | 1 | white + wood blocks | w: 1200; d: 700; h: 380 **[assumed, 45 %]** - relative | storage **[visible, 75 %]** - visible in the image | lacquer + oak **[inferred, 55 %]** - colour and texture in the image |


## 4. Furniture - construction
_fabrication is not visible in a render: [inferred]/[assumed]_

**sofas / armchairs**
- frame: kiln-dried beech/pine 25-30 mm + 18 mm birch plywood; curves in laminated plywood **[assumed, 50 %]** - standard upholstery practice
- suspension: elastic webbing or no-sag springs at 100-120 mm **[assumed, 50 %]** - standard
- padding: seat HR foam 35-40 kg/m3 120-150 mm, back 25-30 kg/m3 + polyester wadding **[assumed, 50 %]** - standard
- joints: dowels + glue + corner blocks; staples for webbing **[assumed, 50 %]** - standard
- sequence: frame → suspension → foam → wadding → cut & sew cover → upholster → base/legs → cushions

**wall panelling**
- frame: walnut slats on MDF; niches in gypsum; French cleats or battens; 8-10 mm shadow joints **[inferred, 55 %]** - joints visible
- sequence: battens → cleats → panels → LED channels → edging


## 5. Furniture layout (vs. Neufert)
- Type: L-sofa facing the feature wall **[visible, 85 %]** - plan reading of the image
- Zones: lounge **[inferred, 65 %]** - furniture groups
- Circulation: front side **[inferred, 50 %]** - free floor in the image
- Doors / windows: not visible **[inferred, 50 %]** - visible openings
- sofa to coffee table: 450 **[inferred, 45 %]** - visible gap
- across seating: n/a **[assumed]** - not applicable to this layout
- neufert check: Neufert: sofa-to-coffee-table 400-450 mm (reach); walkways 600-900 mm; conversation distance ≤ 3.0-3.5 m; TV viewing distance ≈ 1.5-2.5 × screen diagonal


## 6. Lighting
- **general:** cove perimeter + downlights **[visible, 80 %]** - visible fitting / glow
- **task:** - **[visible, 80 %]** - visible fitting / glow
- **accent:** arched niche LED, slat panel uplight **[visible, 80 %]** - visible fitting / glow
- **decorative:** - **[visible, 80 %]** - visible fitting / glow
- **CCT:** 3000 **[inferred, 70 %]** - warm glow of the sources K

**Lumen method** (`lighting_lumen_method`, assumed): target **150.0 lx** (lighting_targets / CIBSE-SLL Code for Lighting 2022; EN 12464-1:2021 covers workplaces, residential values are design recommendations).  
Room 5500×4500 mm, ceiling 3000 mm, work plane 750 mm, reflectance medium, MF 0.8.  
K = 1.1, UF = 0.475 → required **9770 lm** → **12** × 900 lm downlights (3 x 4), achieved 165.9 lx, 4.36 W/m².


## 7. Ceilings
- Levels: perimeter raft with cove **[inferred, 50 %]** - steps and glow lines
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

**Profile - reed / flute (one module)** **[inferred 45 %]**  
Origin: back of the board. Path (followme): vertical, floor to ceiling; repeat every 3.0 cm.  
Points (cm, closed):

```
(0,0) (0,1.8) (0.2,2.55) (0.75,3.1) (1.5,3.3) (2.25,3.1) (2.8,2.55) (3,1.8) (3,0)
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
