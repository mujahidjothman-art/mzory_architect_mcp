# Design DNA - l01_wood_panels_orange_chairs

- **Project:** living_rooms  
- **Image:** `design_refs/living_rooms/l01_wood_panels_orange_chairs.jpg` (1179×1412 px)  
- **Space:** double-height living room  
- **Source:** Pinterest / social media (user supplied); render  
- **Data:** [l01_wood_panels_orange_chairs.json](l01_wood_panels_orange_chairs.json) (schema `mzory.design_analysis/0.1-draft`)

> Tags: **[visible]** seen in the image · **[inferred]** professional inference from evidence in the image · **[assumed]** not visible, from a professional standard (source given). Percentages are confidence.


## 0. Scale and room size (basis of every dimension)
- Method: sofa seat height as reference
- Reference: element: sofa seat height; assumed_mm: 450 **[inferred, 55 %]** - seat top above the floor line
- Warning: one reference only: sizes ±15-20 %
- length mm: 7000 **[inferred, 40 %]** - double-height curtains ≈5 m
- width mm: 6000 **[inferred, 45 %]** - double-height curtains ≈5 m
- ceiling height mm: 5000 **[inferred, 50 %]** - relative to the sofa / wall panels


## 1. Style and concept
- **Style:** contemporary warm luxury (walnut + onyx-light) **[inferred, 80 %]** - overall character
- **Style key:** `contemporary_walnut_luxe`
- **Concept:** double-height walnut wall with a backlit textured stone strip; cream L-sofa and two rust tub chairs around a round dark table **[inferred, 75 %]** - composition
- **Why it works:**
  - vertical rhythm of panels and light reveals suits the double height **[visible, 80 %]** - visible in the image
  - rust chairs are the 10 % accent against walnut and cream **[visible, 80 %]** - visible in the image
  - backlit stone strip = focal point **[visible, 80 %]** - visible in the image


## 2. Colours and materials (60-30-10)
| Role | Colour | Sampled HEX | Material HEX | Share | Material | Finish | Tag |
|---|---|---|---|---|---|---|---|
| primary | walnut panels | `#65472E` | `#5E4430` | 45 % | walnut veneer panels | satin | visible 80 % |
| secondary | cream sofa / white marble floor | `#C7BCAE` | `#EDE8E2` | 30 % | bouclé, polished marble | matt / polished | visible 80 % |
| secondary | taupe curtains | `#82664C` | `#8E7660` | 15 % | linen-look blackout + sheers | matt | visible 75 % |
| accent | rust orange + leather brown | `#A37D59` | `#B5562C` | 10 % | velvet chairs, leather cushions | velvet / leather | visible 75 % |

hex_sampled = average of real pixels (includes the render light); hex_material = probable material colour in daylight [inferred].

**Dominant colours measured on the pixels [visible]:** `#B59779` 17.2 %, `#65472E` 14.7 %, `#5A351C` 12.6 %, `#432C1A` 12 %, `#A37D59` 11.7 %, `#2A170A` 11.7 %, `#82664C` 10.6 %, `#C7BCAE` 9.5 %

**Materials:**
- surface: feature strip; material: backlit textured stone/onyx-look panel with LED **[inferred, 55 %]** - translucent glow


## 3. Furniture - design
| Piece | Count | Style | Size (mm) | Details | Materials |
|---|---|---|---|---|---|
| L sectional | 1 | low modern, rounded | w: 3200; d: 2600; h: 750 **[inferred, 45 %]** - two runs | leather brown cushions, throw **[visible, 75 %]** - visible in the image | cream bouclé **[inferred, 55 %]** - colour and texture in the image |
| tub armchairs | 2 | barrel back on plinth | w: 800; d: 800; h: 750 **[assumed, 45 %]** - proportion | rust velvet **[visible, 75 %]** - visible in the image | velvet **[inferred, 55 %]** - colour and texture in the image |
| round coffee table | 1 | dark top on pedestal + thin legs | d: 1100; h: 400 **[inferred, 45 %]** - relative to sofa | dark lacquer **[visible, 75 %]** - visible in the image | lacquered wood/metal **[inferred, 55 %]** - colour and texture in the image |
| area rug | 1 | abstract | w: 3000; d: 4000 **[assumed, 40 %]** - covers the group | grey wave pattern **[visible, 75 %]** - visible in the image | wool **[assumed, 55 %]** - common practice |


## 4. Furniture - construction
_fabrication is not visible in a render: [inferred]/[assumed]_

**sofas / armchairs**
- frame: kiln-dried beech/pine 25-30 mm + 18 mm birch plywood; curves in laminated plywood **[assumed, 50 %]** - standard upholstery practice
- suspension: elastic webbing or no-sag springs at 100-120 mm **[assumed, 50 %]** - standard
- padding: seat HR foam 35-40 kg/m3 120-150 mm, back 25-30 kg/m3 + polyester wadding **[assumed, 50 %]** - standard
- joints: dowels + glue + corner blocks; staples for webbing **[assumed, 50 %]** - standard
- sequence: frame → suspension → foam → wadding → cut & sew cover → upholster → base/legs → cushions

**wall panelling**
- frame: walnut veneer 18 mm MDF; French cleats or battens; 8-10 mm shadow joints **[inferred, 55 %]** - joints visible
- sequence: battens → cleats → panels → LED channels → edging

**gypsum ceiling**
- frame: 12.5 mm gypsum board on galvanised C/U channels at 400-600 mm, hangers at ≤1200 mm; raft with cove and linear slots **[assumed, 55 %]** - EN 13964 / manufacturer systems (Knauf, Gyproc)
- sequence: levels & setting out → hangers → main/cross channels → board → LED profiles → joint tape → paint


## 5. Furniture layout (vs. Neufert)
- Type: L-sofa + 2 chairs around a round table, focal wall behind the sofa **[visible, 85 %]** - plan reading of the image
- Zones: conversation group **[inferred, 65 %]** - furniture groups
- Circulation: walkway along the curtains **[inferred, 50 %]** - free floor in the image
- Doors / windows: full-height window/curtain on the left **[inferred, 50 %]** - visible openings
- sofa to coffee table: 450 **[inferred, 45 %]** - visible gap
- across seating: 3000 **[inferred, 40 %]** - front edge to front edge
- neufert check: Neufert: sofa-to-coffee-table 400-450 mm (reach); walkways 600-900 mm; conversation distance ≤ 3.0-3.5 m; TV viewing distance ≈ 1.5-2.5 × screen diagonal


## 6. Lighting
- **general:** linear slots and downlights in the ceiling **[visible, 80 %]** - visible fitting / glow; cove **[visible, 80 %]** - visible fitting / glow
- **task:** - **[visible, 80 %]** - visible fitting / glow
- **accent:** LED reveals between walnut panels **[visible, 80 %]** - visible fitting / glow; backlit stone strip **[visible, 80 %]** - visible fitting / glow
- **decorative:** sculptural bronze wall light **[visible, 80 %]** - visible fitting / glow
- **CCT:** 2700-3000 **[inferred, 70 %]** - warm glow of the sources K

**Lumen method** (`lighting_lumen_method`, assumed): target **150.0 lx** (lighting_targets / CIBSE-SLL Code for Lighting 2022; EN 12464-1:2021 covers workplaces, residential values are design recommendations).  
Room 7000×6000 mm, ceiling 5000 mm, work plane 750 mm, reflectance medium, MF 0.8.  
K = 0.76, UF = 0.401 → required **19638 lm** → **22** × 900 lm downlights (2 x 11), achieved 151.4 lx, 4.71 W/m².


## 7. Ceilings
- Levels: stepped ceiling with cove at ≈5 m **[inferred, 50 %]** - steps and glow lines
- Details: linear black slots **[visible, 75 %]** - visible; cove **[visible, 75 %]** - visible
- Cornices: none (shadow gaps / coves) **[visible, 75 %]** - edges


## 8. Kitchen
n/a


## 9. Facade
n/a


## 10. Columns and ornament (sections in cm, ready for followme)
- Classical order: n/a
- Ornament: modern: reveals, textured stone strip **[visible, 80 %]** - visible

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
