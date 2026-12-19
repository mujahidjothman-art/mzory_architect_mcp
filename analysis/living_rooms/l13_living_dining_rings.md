# Design DNA - l13_living_dining_rings

- **Project:** living_rooms  
- **Image:** `design_refs/living_rooms/l13_living_dining_rings.jpg` (736×736 px)  
- **Space:** living + dining (open)  
- **Source:** Pinterest / social media (user supplied); render  
- **Data:** [l13_living_dining_rings.json](l13_living_dining_rings.json) (schema `mzory.design_analysis/0.1-draft`)

> Tags: **[visible]** seen in the image · **[inferred]** professional inference from evidence in the image · **[assumed]** not visible, from a professional standard (source given). Percentages are confidence.


## 0. Scale and room size (basis of every dimension)
- Method: sofa seat height as reference
- Reference: element: sofa seat height; assumed_mm: 450 **[inferred, 55 %]** - seat top above the floor line
- Warning: one reference only: sizes ±15-20 %
- length mm: 7500 **[inferred, 40 %]** - sofa + 6-seat dining
- width mm: 5000 **[inferred, 45 %]** - sofa + 6-seat dining
- ceiling height mm: 3000 **[inferred, 50 %]** - relative to the sofa / wall panels


## 1. Style and concept
- **Style:** modern contemporary (beige + black + walnut) **[inferred, 80 %]** - overall character
- **Style key:** `minimal_contemporary`
- **Concept:** framed ceiling with linear slots, 3-ring pendant over the sofa zone, walnut-slat TV wall and a dark dining set with a linear pendant **[inferred, 75 %]** - composition
- **Why it works:**
  - clear zoning by ceiling and pendants **[visible, 80 %]** - visible in the image
  - black accents tie console, table, pendants **[visible, 80 %]** - visible in the image
  - panel mouldings add a classic hint **[visible, 80 %]** - visible in the image


## 2. Colours and materials (60-30-10)
| Role | Colour | Sampled HEX | Material HEX | Share | Material | Finish | Tag |
|---|---|---|---|---|---|---|---|
| primary | beige | `#B8A898` | `#E3DACD` | 60 % | paint, porcelain 600×1200 | matt | visible 75 % |
| secondary | walnut | `#5A4736` | `#6A4A32` | 15 % | walnut slats | satin | visible 75 % |
| secondary | black | `#2C2118` | `#1E1E1E` | 15 % | black metal, dark lacquer | matt | visible 80 % |
| accent | art colours | `#826D58` | `-` | 10 % | art | - | visible 50 % |

hex_sampled = average of real pixels (includes the render light); hex_material = probable material colour in daylight [inferred].

**Dominant colours measured on the pixels [visible]:** `#947F6B` 15 %, `#B8A898` 14.7 %, `#AB9886` 13.9 %, `#5A4736` 13.2 %, `#A08C79` 11.1 %, `#CDC0B4` 10.8 %, `#2C2118` 10.7 %, `#826D58` 10.6 %


## 3. Furniture - design
| Piece | Count | Style | Size (mm) | Details | Materials |
|---|---|---|---|---|---|
| 3-seat sofa | 1 | modern | w: 2400; d: 950; h: 800 **[inferred, 50 %]** - relative | - **[visible, 75 %]** - visible in the image | beige fabric **[inferred, 55 %]** - colour and texture in the image |
| black rectangular table | 1 | frame table | w: 1200; d: 700; h: 400 **[inferred, 45 %]** - relative | - **[visible, 75 %]** - visible in the image | black metal, dark top **[visible, 55 %]** - colour and texture in the image |
| dining table + 6 chairs | 1 | dark table, upholstered chairs | w: 1800; d: 900; h: 750 **[inferred, 50 %]** - relative | - **[visible, 75 %]** - visible in the image | dark wood, fabric **[inferred, 55 %]** - colour and texture in the image |


## 4. Furniture - construction
_fabrication is not visible in a render: [inferred]/[assumed]_

**sofas / armchairs**
- frame: kiln-dried beech/pine 25-30 mm + 18 mm birch plywood; curves in laminated plywood **[assumed, 50 %]** - standard upholstery practice
- suspension: elastic webbing or no-sag springs at 100-120 mm **[assumed, 50 %]** - standard
- padding: seat HR foam 35-40 kg/m3 120-150 mm, back 25-30 kg/m3 + polyester wadding **[assumed, 50 %]** - standard
- joints: dowels + glue + corner blocks; staples for webbing **[assumed, 50 %]** - standard
- sequence: frame → suspension → foam → wadding → cut & sew cover → upholster → base/legs → cushions

**wall panelling**
- frame: walnut slats, applied mouldings; French cleats or battens; 8-10 mm shadow joints **[inferred, 55 %]** - joints visible
- sequence: battens → cleats → panels → LED channels → edging


## 5. Furniture layout (vs. Neufert)
- Type: living zone + dining zone in one room **[visible, 85 %]** - plan reading of the image
- Zones: lounge / TV **[inferred, 65 %]** - furniture groups; dining **[inferred, 65 %]** - furniture groups
- Circulation: between the zones **[inferred, 50 %]** - free floor in the image
- Doors / windows: curtains on the left **[inferred, 50 %]** - visible openings
- sofa to coffee table: 450 **[inferred, 45 %]** - visible gap
- across seating: n/a **[assumed]** - not applicable to this layout
- neufert check: Neufert: sofa-to-coffee-table 400-450 mm (reach); walkways 600-900 mm; conversation distance ≤ 3.0-3.5 m; TV viewing distance ≈ 1.5-2.5 × screen diagonal


## 6. Lighting
- **general:** linear slots in the framed ceiling **[visible, 80 %]** - visible fitting / glow; cove **[visible, 80 %]** - visible fitting / glow
- **task:** linear pendant over dining **[visible, 80 %]** - visible fitting / glow
- **accent:** TV wall slats **[visible, 80 %]** - visible fitting / glow
- **decorative:** 3-ring LED pendant **[visible, 80 %]** - visible fitting / glow
- **CCT:** 3000 **[inferred, 70 %]** - warm glow of the sources K

**Lumen method** (`lighting_lumen_method`, assumed): target **150.0 lx** (lighting_targets / CIBSE-SLL Code for Lighting 2022; EN 12464-1:2021 covers workplaces, residential values are design recommendations).  
Room 7500×5000 mm, ceiling 3000 mm, work plane 750 mm, reflectance medium, MF 0.8.  
K = 1.333, UF = 0.513 → required **13706 lm** → **16** × 900 lm downlights (4 x 4), achieved 157.7 lx, 3.84 W/m².


## 7. Ceilings
- Levels: framed raft with cove and linear slots **[inferred, 50 %]** - steps and glow lines
- Details: linear slots **[visible, 75 %]** - visible; cove **[visible, 75 %]** - visible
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
