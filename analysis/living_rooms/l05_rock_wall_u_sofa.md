# Design DNA - l05_rock_wall_u_sofa

- **Project:** living_rooms  
- **Image:** `design_refs/living_rooms/l05_rock_wall_u_sofa.jpg` (736×917 px)  
- **Space:** living room (Japandi luxe)  
- **Source:** Pinterest / social media (user supplied); render  
- **Data:** [l05_rock_wall_u_sofa.json](l05_rock_wall_u_sofa.json) (schema `mzory.design_analysis/0.1-draft`)

> Tags: **[visible]** seen in the image · **[inferred]** professional inference from evidence in the image · **[assumed]** not visible, from a professional standard (source given). Percentages are confidence.


## 0. Scale and room size (basis of every dimension)
- Method: sofa seat height as reference
- Reference: element: sofa seat height; assumed_mm: 450 **[inferred, 55 %]** - seat top above the floor line
- Warning: one reference only: sizes ±15-20 %
- length mm: 6000 **[inferred, 40 %]** - U sofa ≈4 m
- width mm: 5000 **[inferred, 45 %]** - U sofa ≈4 m
- ceiling height mm: 2900 **[inferred, 50 %]** - relative to the sofa / wall panels


## 1. Style and concept
- **Style:** Japandi luxe / wabi-sabi **[inferred, 80 %]** - overall character
- **Style key:** `japandi_wabi_sabi`
- **Concept:** a rough rock-texture wall against fine vertical slats and smooth panels; deep modular U-sofa around a dark round table **[inferred, 75 %]** - composition
- **Why it works:**
  - texture contrast: rock vs. smooth bouclé **[visible, 80 %]** - visible in the image
  - muted monochrome greige **[visible, 80 %]** - visible in the image
  - one sculptural light line as art **[visible, 80 %]** - visible in the image


## 2. Colours and materials (60-30-10)
| Role | Colour | Sampled HEX | Material HEX | Share | Material | Finish | Tag |
|---|---|---|---|---|---|---|---|
| primary | greige / ivory | `#AFA094` | `#E6DFD4` | 60 % | bouclé, wool rug, plaster | matt | visible 80 % |
| secondary | rock texture | `#857467` | `#B5ADA3` | 20 % | 3D plaster rock / stone | rough | visible 75 % |
| secondary | oak slats with black lines | `#746255` | `#A08668` | 15 % | oak veneer, black metal | matt | visible 70 % |
| accent | dark wood | `#43342C` | `#3B2E25` | 5 % | smoked wood | matt | visible 75 % |

hex_sampled = average of real pixels (includes the render light); hex_material = probable material colour in daylight [inferred].

**Dominant colours measured on the pixels [visible]:** `#AFA094` 15.9 %, `#857467` 13.7 %, `#746255` 12.6 %, `#A59487` 12.6 %, `#907D6E` 12.2 %, `#998A7F` 12.2 %, `#43342C` 10.4 %, `#BFB4AA` 10.4 %

**Materials:**
- surface: feature wall; material: 3D rock-texture plaster (sculpted) or stone veneer **[inferred, 55 %]** - texture


## 3. Furniture - design
| Piece | Count | Style | Size (mm) | Details | Materials |
|---|---|---|---|---|---|
| modular U-sofa | 1 | deep, low, square | w: 4000; d: 2600; h: 700; seat_depth: 1000 **[inferred, 45 %]** - relative | loose cushions, throws **[visible, 75 %]** - visible in the image | ivory bouclé **[inferred, 55 %]** - colour and texture in the image |
| round coffee table (two halves) | 1 | split round top on dark base | d: 1000; h: 380 **[inferred, 45 %]** - relative | smoked wood **[visible, 75 %]** - visible in the image | wood **[inferred, 55 %]** - colour and texture in the image |


## 4. Furniture - construction
_fabrication is not visible in a render: [inferred]/[assumed]_

**modular sofa**
- frame: kiln-dried beech/pine 25-30 mm + 18 mm birch plywood; curves in laminated plywood **[assumed, 50 %]** - standard upholstery practice
- suspension: elastic webbing or no-sag springs at 100-120 mm **[assumed, 50 %]** - standard
- padding: seat HR foam 35-40 kg/m3 120-150 mm, back 25-30 kg/m3 + polyester wadding **[assumed, 50 %]** - standard
- joints: dowels + glue + corner blocks; staples for webbing **[assumed, 50 %]** - standard
- sequence: frame → suspension → foam → wadding → cut & sew cover → upholster → base/legs → cushions

**wall panelling**
- frame: oak veneer slats on black backing; French cleats or battens; 8-10 mm shadow joints **[inferred, 55 %]** - joints visible
- sequence: battens → cleats → panels → LED channels → edging


## 5. Furniture layout (vs. Neufert)
- Type: U-sofa around a central table; window on the left **[visible, 85 %]** - plan reading of the image
- Zones: conversation / TV-less lounge **[inferred, 65 %]** - furniture groups
- Circulation: open front side **[inferred, 50 %]** - free floor in the image
- Doors / windows: floor-to-ceiling window left **[inferred, 50 %]** - visible openings
- sofa to coffee table: 450 **[inferred, 45 %]** - visible gap
- across seating: 2400 **[inferred, 40 %]** - front edge to front edge
- neufert check: Neufert: sofa-to-coffee-table 400-450 mm (reach); walkways 600-900 mm; conversation distance ≤ 3.0-3.5 m; TV viewing distance ≈ 1.5-2.5 × screen diagonal


## 6. Lighting
- **general:** black magnetic track with spots, recessed spots **[visible, 80 %]** - visible fitting / glow
- **task:** - **[visible, 80 %]** - visible fitting / glow
- **accent:** cove on top of the rock wall **[visible, 80 %]** - visible fitting / glow
- **decorative:** LED line sculpture sconce **[visible, 80 %]** - visible fitting / glow
- **CCT:** 2700-3000 **[inferred, 70 %]** - warm glow of the sources K

**Lumen method** (`lighting_lumen_method`, assumed): target **150.0 lx** (lighting_targets / CIBSE-SLL Code for Lighting 2022; EN 12464-1:2021 covers workplaces, residential values are design recommendations).  
Room 6000×5000 mm, ceiling 2900 mm, work plane 750 mm, reflectance medium, MF 0.8.  
K = 1.268, UF = 0.504 → required **11161 lm** → **14** × 900 lm downlights (2 x 7), achieved 169.4 lx, 4.2 W/m².


## 7. Ceilings
- Levels: flat with recessed magnetic track **[inferred, 50 %]** - steps and glow lines
- Details: black track **[visible, 75 %]** - visible; cove at the rock wall **[visible, 75 %]** - visible
- Cornices: none (shadow gaps / coves) **[visible, 75 %]** - edges


## 8. Kitchen
n/a


## 9. Facade
n/a


## 10. Columns and ornament (sections in cm, ready for followme)
- Classical order: n/a
- Ornament: rock texture, slats **[visible, 80 %]** - visible

**Profile - recessed linear light slot** **[inferred 45 %]**  
Origin: ceiling face; x across the slot, y up into the void. Path (followme): straight runs in the ceiling.  
Points (cm, closed):

```
(0,0) (0,-1.25) (-1.5,-1.25) (-1.5,-8) (6.5,-8) (6.5,-1.25) (5,-1.25) (5,0)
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
