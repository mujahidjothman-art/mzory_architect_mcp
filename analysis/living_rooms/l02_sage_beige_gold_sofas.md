# Design DNA - l02_sage_beige_gold_sofas

- **Project:** living_rooms  
- **Image:** `design_refs/living_rooms/l02_sage_beige_gold_sofas.jpg` (1024×1536 px)  
- **Space:** living room (classic-modern)  
- **Source:** Pinterest / social media (user supplied); render  
- **Data:** [l02_sage_beige_gold_sofas.json](l02_sage_beige_gold_sofas.json) (schema `mzory.design_analysis/0.1-draft`)

> Tags: **[visible]** seen in the image · **[inferred]** professional inference from evidence in the image · **[assumed]** not visible, from a professional standard (source given). Percentages are confidence.


## 0. Scale and room size (basis of every dimension)
- Method: sofa seat height as reference
- Reference: element: sofa seat height; assumed_mm: 450 **[inferred, 55 %]** - seat top above the floor line
- Warning: one reference only: sizes ±15-20 %
- length mm: 6000 **[inferred, 40 %]** - sofa 2.2 m
- width mm: 5000 **[inferred, 45 %]** - sofa 2.2 m
- ceiling height mm: 3200 **[inferred, 50 %]** - relative to the sofa / wall panels


## 1. Style and concept
- **Style:** classic-modern (Art Deco touches): beige & sage with brass **[inferred, 80 %]** - overall character
- **Style key:** `classic_modern_brass`
- **Concept:** channel-tufted beige sofas with sage scroll arms and brass inlay strips on cream marble; painting with gold frame as focal **[inferred, 75 %]** - composition
- **Why it works:**
  - two-tone upholstery with brass lines gives Deco luxury **[visible, 80 %]** - visible in the image
  - sage repeats in the painting, cushions and chairs **[visible, 80 %]** - visible in the image
  - polished cream marble reflects warm light **[visible, 80 %]** - visible in the image


## 2. Colours and materials (60-30-10)
| Role | Colour | Sampled HEX | Material HEX | Share | Material | Finish | Tag |
|---|---|---|---|---|---|---|---|
| primary | beige velvet / cream marble | `#D1BEAB` | `#DCCFBF` | 60 % | velvet, polished marble | velvet / polished | visible 80 % |
| secondary | sage green velvet | `#736852` | `#8F9A7F` | 25 % | velvet | velvet | visible 75 % |
| secondary | taupe drapery & fluted panels | `#A69179` | `#A89884` | 10 % | linen, fluted MDF | matt | visible 70 % |
| accent | polished brass | `#C7B199` | `#B08D57` | 5 % | brass inlays and feet | polished | visible 80 % |

hex_sampled = average of real pixels (includes the render light); hex_material = probable material colour in daylight [inferred].

**Dominant colours measured on the pixels [visible]:** `#D1BEAB` 17.9 %, `#736852` 15.3 %, `#A69179` 12.4 %, `#B7A48F` 12.1 %, `#C7B199` 11.2 %, `#8C7D66` 11.1 %, `#564B37` 10.3 %, `#E8E0D6` 9.7 %

**Materials:**
- surface: walls; material: cream stone panel with lit edge, fluted taupe panels **[visible, 70 %]** - visible


## 3. Furniture - design
| Piece | Count | Style | Size (mm) | Details | Materials |
|---|---|---|---|---|---|
| 3-seat sofa | 1 | channel-tufted back, scroll arms with brass strip | w: 2300; d: 950; h: 850 **[inferred, 50 %]** - relative | brass block feet, brass inlay line **[visible, 75 %]** - visible in the image | beige + sage velvet **[visible, 55 %]** - colour and texture in the image |
| loveseat | 1 | same family | w: 1700; d: 950; h: 850 **[assumed, 45 %]** - relative | same **[visible, 75 %]** - visible in the image | velvet **[visible, 55 %]** - colour and texture in the image |
| scroll-arm armchair | 2 | rolled arms with brass strip | w: 900; d: 900; h: 800 **[assumed, 45 %]** - relative | sage velvet **[visible, 75 %]** - visible in the image | velvet **[visible, 55 %]** - colour and texture in the image |


## 4. Furniture - construction
_fabrication is not visible in a render: [inferred]/[assumed]_

**sofas with brass inlay (brass strip set in a routed groove)**
- frame: kiln-dried beech/pine 25-30 mm + 18 mm birch plywood; curves in laminated plywood **[assumed, 50 %]** - standard upholstery practice
- suspension: elastic webbing or no-sag springs at 100-120 mm **[assumed, 50 %]** - standard
- padding: seat HR foam 35-40 kg/m3 120-150 mm, back 25-30 kg/m3 + polyester wadding **[assumed, 50 %]** - standard
- joints: dowels + glue + corner blocks; staples for webbing **[assumed, 50 %]** - standard
- sequence: frame → suspension → foam → wadding → cut & sew cover → upholster → base/legs → cushions

**wall panelling**
- frame: fluted MDF painted; French cleats or battens; 8-10 mm shadow joints **[inferred, 55 %]** - joints visible
- sequence: battens → cleats → panels → LED channels → edging


## 5. Furniture layout (vs. Neufert)
- Type: U of sofas and chairs around a rug **[visible, 85 %]** - plan reading of the image
- Zones: conversation group **[inferred, 65 %]** - furniture groups
- Circulation: walkway between chairs **[inferred, 50 %]** - free floor in the image
- Doors / windows: window with curtains at the back right **[inferred, 50 %]** - visible openings
- sofa to coffee table: 600 **[inferred, 45 %]** - visible gap
- across seating: 3000 **[inferred, 40 %]** - front edge to front edge
- neufert check: Neufert: sofa-to-coffee-table 400-450 mm (reach); walkways 600-900 mm; conversation distance ≤ 3.0-3.5 m; TV viewing distance ≈ 1.5-2.5 × screen diagonal


## 6. Lighting
- **general:** cove and downlights **[visible, 80 %]** - visible fitting / glow
- **task:** - **[visible, 80 %]** - visible fitting / glow
- **accent:** LED frame around the stone panel **[visible, 80 %]** - visible fitting / glow
- **decorative:** - **[visible, 80 %]** - visible fitting / glow
- **CCT:** 3000 **[inferred, 70 %]** - warm glow of the sources K

**Lumen method** (`lighting_lumen_method`, assumed): target **150.0 lx** (lighting_targets / CIBSE-SLL Code for Lighting 2022; EN 12464-1:2021 covers workplaces, residential values are design recommendations).  
Room 6000×5000 mm, ceiling 3200 mm, work plane 750 mm, reflectance medium, MF 0.8.  
K = 1.113, UF = 0.478 → required **11768 lm** → **14** × 900 lm downlights (2 x 7), achieved 160.4 lx, 4.2 W/m².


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
- Ornament: brass inlay lines, fluted panels **[visible, 80 %]** - visible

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
