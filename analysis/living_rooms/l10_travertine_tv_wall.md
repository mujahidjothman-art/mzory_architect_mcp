# Design DNA - l10_travertine_tv_wall

- **Project:** living_rooms  
- **Image:** `design_refs/living_rooms/l10_travertine_tv_wall.png` (1284×2778 px)  
- **Space:** TV wall (living / bedroom)  
- **Source:** Facebook Reels screenshot (user supplied), labelled AI content  
- **Data:** [l10_travertine_tv_wall.json](l10_travertine_tv_wall.json) (schema `mzory.design_analysis/0.1-draft`)

> Tags: **[visible]** seen in the image · **[inferred]** professional inference from evidence in the image · **[assumed]** not visible, from a professional standard (source given). Percentages are confidence.


## 0. Scale and room size (basis of every dimension)
- Method: sofa seat height as reference
- Reference: element: sofa seat height; assumed_mm: 450 **[inferred, 55 %]** - seat top above the floor line
- Warning: one reference only: sizes ±15-20 %
- length mm: 5000 **[inferred, 40 %]** - TV ≈65 in
- width mm: 4500 **[inferred, 45 %]** - TV ≈65 in
- ceiling height mm: 3000 **[inferred, 50 %]** - relative to the sofa / wall panels


## 1. Style and concept
- **Style:** contemporary warm luxe TV wall (travertine + walnut) **[inferred, 80 %]** - overall character
- **Style key:** `contemporary_walnut_luxe`
- **Concept:** a rounded travertine slab floats in front of a full-height travertine panel; walnut slats, lit walnut shelves and a floating walnut console with brass strip **[inferred, 75 %]** - composition
- **Why it works:**
  - layering of planes with backlight **[visible, 80 %]** - visible in the image
  - travertine + walnut + brass palette **[visible, 80 %]** - visible in the image
  - floating console reads light **[visible, 80 %]** - visible in the image


## 2. Colours and materials (60-30-10)
| Role | Colour | Sampled HEX | Material HEX | Share | Material | Finish | Tag |
|---|---|---|---|---|---|---|---|
| primary | travertine | `#DDD1BF` | `#E6DBC9` | 50 % | vein-cut travertine | honed | visible 80 % |
| secondary | walnut | `#493629` | `#5E4430` | 30 % | walnut veneer/slats | satin | visible 80 % |
| secondary | cream walls / marble floor | `#C5B5A0` | `#EAE3D8` | 15 % | paint, polished marble | matt / polished | visible 70 % |
| accent | brass | `#A99986` | `#B08D57` | 5 % | brushed brass strip | satin | visible 70 % |

hex_sampled = average of real pixels (includes the render light); hex_material = probable material colour in daylight [inferred].

**Dominant colours measured on the pixels [visible]:** `#C5B5A0` 14.4 %, `#A99986` 13.6 %, `#23221F` 13.6 %, `#B9A690` 13.1 %, `#6B5949` 12.3 %, `#957F69` 11.2 %, `#493629` 11 %, `#DDD1BF` 10.8 %


## 3. Furniture - design
| Piece | Count | Style | Size (mm) | Details | Materials |
|---|---|---|---|---|---|
| floating TV console | 1 | rounded ends, brass strip | w: 3600; d: 450; h: 350; height_above_floor: 300 **[inferred, 50 %]** - TV 65 in ≈1.45 m wide | 4 drawers, LED under **[visible, 75 %]** - visible in the image | walnut veneer, brass **[visible, 55 %]** - colour and texture in the image |
| lit shelving column | 1 | walnut box with bronze shelves | w: 450; d: 300; h: 2400 **[inferred, 45 %]** - relative | LED under each shelf **[visible, 75 %]** - visible in the image | walnut **[visible, 55 %]** - colour and texture in the image |


## 4. Furniture - construction
_fabrication is not visible in a render: [inferred]/[assumed]_

**wall panelling**
- frame: travertine 20 mm on plywood carcass; walnut slats 20×40 on black backing; French cleats or battens; 8-10 mm shadow joints **[inferred, 55 %]** - joints visible
- sequence: battens → cleats → panels → LED channels → edging


## 5. Furniture layout (vs. Neufert)
- Type: TV wall opposite the sofa **[visible, 85 %]** - plan reading of the image
- Zones: TV / lounge **[inferred, 65 %]** - furniture groups
- Circulation: - **[inferred, 50 %]** - free floor in the image
- Doors / windows: curtain on the right **[inferred, 50 %]** - visible openings
- sofa to coffee table: n/a **[assumed]** - not applicable to this layout
- across seating: n/a **[assumed]** - not applicable to this layout
- neufert check: Neufert: sofa-to-coffee-table 400-450 mm (reach); walkways 600-900 mm; conversation distance ≤ 3.0-3.5 m; TV viewing distance ≈ 1.5-2.5 × screen diagonal


## 6. Lighting
- **general:** cove + ring pendant **[visible, 80 %]** - visible fitting / glow
- **task:** - **[visible, 80 %]** - visible fitting / glow
- **accent:** backlight behind the floating slab, shelf LED, console under-light **[visible, 80 %]** - visible fitting / glow
- **decorative:** - **[visible, 80 %]** - visible fitting / glow
- **CCT:** 3000 **[inferred, 70 %]** - warm glow of the sources K

**Lumen method** (`lighting_lumen_method`, assumed): target **150.0 lx** (lighting_targets / CIBSE-SLL Code for Lighting 2022; EN 12464-1:2021 covers workplaces, residential values are design recommendations).  
Room 5000×4500 mm, ceiling 3000 mm, work plane 750 mm, reflectance medium, MF 0.8.  
K = 1.053, UF = 0.467 → required **9034 lm** → **12** × 900 lm downlights (3 x 4), achieved 179.3 lx, 4.8 W/m².


## 7. Ceilings
- Levels: curved cove ceiling **[inferred, 50 %]** - steps and glow lines
- Details: cove **[visible, 75 %]** - visible; downlights **[visible, 75 %]** - visible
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
