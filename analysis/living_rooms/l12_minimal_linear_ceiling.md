# Design DNA - l12_minimal_linear_ceiling

- **Project:** living_rooms  
- **Image:** `design_refs/living_rooms/l12_minimal_linear_ceiling.jpg` (736×736 px)  
- **Space:** living room (minimal)  
- **Source:** Pinterest / social media (user supplied); render  
- **Data:** [l12_minimal_linear_ceiling.json](l12_minimal_linear_ceiling.json) (schema `mzory.design_analysis/0.1-draft`)

> Tags: **[visible]** seen in the image · **[inferred]** professional inference from evidence in the image · **[assumed]** not visible, from a professional standard (source given). Percentages are confidence.


## 0. Scale and room size (basis of every dimension)
- Method: sofa seat height as reference
- Reference: element: sofa seat height; assumed_mm: 450 **[inferred, 55 %]** - seat top above the floor line
- Warning: one reference only: sizes ±15-20 %
- length mm: 5000 **[inferred, 40 %]** - sofa 2.2 m
- width mm: 4000 **[inferred, 45 %]** - sofa 2.2 m
- ceiling height mm: 3000 **[inferred, 50 %]** - relative to the sofa / wall panels


## 1. Style and concept
- **Style:** minimal contemporary **[inferred, 80 %]** - overall character
- **Style key:** `minimal_contemporary`
- **Concept:** plain beige room; the ceiling does the work: perimeter cove, two linear light slots and a dark shelving wall with TV **[inferred, 75 %]** - composition
- **Why it works:**
  - restraint: few pieces, one palette **[visible, 80 %]** - visible in the image
  - dark shelving unit as the only contrast **[visible, 80 %]** - visible in the image
  - linear lights lengthen the room **[visible, 80 %]** - visible in the image


## 2. Colours and materials (60-30-10)
| Role | Colour | Sampled HEX | Material HEX | Share | Material | Finish | Tag |
|---|---|---|---|---|---|---|---|
| primary | beige | `#BCB1A3` | `#E3DACD` | 65 % | paint, porcelain, fabric | matt | visible 80 % |
| secondary | dark brown/black joinery | `#302B22` | `#2B2621` | 20 % | dark lacquer, smoked oak | matt | visible 80 % |
| secondary | marble-look TV wall | `#D7D2C9` | `#E9E6E1` | 10 % | porcelain slab | matt | visible 70 % |
| accent | greenery | `#6E5F4E` | `-` | 5 % | plant | - | visible 60 % |

hex_sampled = average of real pixels (includes the render light); hex_material = probable material colour in daylight [inferred].

**Dominant colours measured on the pixels [visible]:** `#BCB1A3` 15.5 %, `#AA9E91` 14.6 %, `#6E5F4E` 13.5 %, `#B3A595` 13.2 %, `#A49380` 12.6 %, `#8F8372` 10.9 %, `#302B22` 10 %, `#D7D2C9` 9.6 %


## 3. Furniture - design
| Piece | Count | Style | Size (mm) | Details | Materials |
|---|---|---|---|---|---|
| 3-seat sofa | 1 | track arms, black legs | w: 2200; d: 900; h: 800 **[inferred, 50 %]** - relative | cushions **[visible, 75 %]** - visible in the image | beige fabric **[inferred, 55 %]** - colour and texture in the image |
| armchair | 1 | same family | w: 800; d: 850; h: 800 **[assumed, 45 %]** - relative | - **[visible, 75 %]** - visible in the image | fabric **[inferred, 55 %]** - colour and texture in the image |
| round coffee table on black pedestal | 1 | pedestal | d: 900; h: 420 **[assumed, 45 %]** - relative | - **[visible, 75 %]** - visible in the image | stone/wood + black **[inferred, 55 %]** - colour and texture in the image |


## 4. Furniture - construction
_fabrication is not visible in a render: [inferred]/[assumed]_

**gypsum ceiling**
- frame: 12.5 mm gypsum board on galvanised C/U channels at 400-600 mm, hangers at ≤1200 mm; raft + slots **[assumed, 55 %]** - EN 13964 / manufacturer systems (Knauf, Gyproc)
- sequence: levels & setting out → hangers → main/cross channels → board → LED profiles → joint tape → paint


## 5. Furniture layout (vs. Neufert)
- Type: sofa facing the TV wall; chair at the window **[visible, 85 %]** - plan reading of the image
- Zones: lounge / TV **[inferred, 65 %]** - furniture groups
- Circulation: window side **[inferred, 50 %]** - free floor in the image
- Doors / windows: window in the end wall **[inferred, 50 %]** - visible openings
- sofa to coffee table: 450 **[inferred, 45 %]** - visible gap
- across seating: 2800 **[inferred, 40 %]** - front edge to front edge
- neufert check: Neufert: sofa-to-coffee-table 400-450 mm (reach); walkways 600-900 mm; conversation distance ≤ 3.0-3.5 m; TV viewing distance ≈ 1.5-2.5 × screen diagonal


## 6. Lighting
- **general:** perimeter cove **[visible, 80 %]** - visible fitting / glow; 2 linear slots **[visible, 80 %]** - visible fitting / glow; downlights **[visible, 80 %]** - visible fitting / glow
- **task:** - **[visible, 80 %]** - visible fitting / glow
- **accent:** shelf lights **[visible, 80 %]** - visible fitting / glow
- **decorative:** - **[visible, 80 %]** - visible fitting / glow
- **CCT:** 3000 **[inferred, 70 %]** - warm glow of the sources K

**Lumen method** (`lighting_lumen_method`, assumed): target **150.0 lx** (lighting_targets / CIBSE-SLL Code for Lighting 2022; EN 12464-1:2021 covers workplaces, residential values are design recommendations).  
Room 5000×4000 mm, ceiling 3000 mm, work plane 750 mm, reflectance medium, MF 0.8.  
K = 0.988, UF = 0.455 → required **8242 lm** → **10** × 900 lm downlights (2 x 5), achieved 163.8 lx, 4.5 W/m².


## 7. Ceilings
- Levels: perimeter raft 150-200 mm with cove **[inferred, 50 %]** - steps and glow lines
- Details: 2 linear black slots **[visible, 75 %]** - visible; 3 small downlights in a row **[visible, 75 %]** - visible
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
