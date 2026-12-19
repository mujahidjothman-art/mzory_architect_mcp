# Design DNA - b01_wave_stone_bedroom

- **Project:** bedrooms  
- **Image:** `design_refs/bedrooms/b01_wave_stone_bedroom.jpg` (1000×1500 px)  
- **Space:** master bedroom  
- **Source:** Pinterest / social media (user supplied); render  
- **Data:** [b01_wave_stone_bedroom.json](b01_wave_stone_bedroom.json) (schema `mzory.design_analysis/0.1-draft`)

> Tags: **[visible]** seen in the image · **[inferred]** professional inference from evidence in the image · **[assumed]** not visible, from a professional standard (source given). Percentages are confidence.


## 0. Scale and room size (basis of every dimension)
- Method: sofa seat height as reference
- Reference: element: sofa seat height; assumed_mm: 450 **[inferred, 55 %]** - seat top above the floor line
- Warning: one reference only: sizes ±15-20 %
- length mm: 5000 **[inferred, 40 %]** - bed 1.8 m + nightstands
- width mm: 4500 **[inferred, 45 %]** - bed 1.8 m + nightstands
- ceiling height mm: 3000 **[inferred, 50 %]** - relative to the sofa / wall panels


## 1. Style and concept
- **Style:** Japandi luxe bedroom (slats + stone wave) **[inferred, 80 %]** - overall character
- **Style key:** `japandi_wabi_sabi`
- **Concept:** a floating rough stone/plaster wave crosses a fully slatted cream wall above a low soft bed; paper lantern pendants **[inferred, 75 %]** - composition
- **Why it works:**
  - one sculptural gesture (the wave) over calm repetition (slats) **[visible, 80 %]** - visible in the image
  - symmetry of nightstands, lanterns and trees **[visible, 80 %]** - visible in the image
  - warm dark floor anchors the light room **[visible, 80 %]** - visible in the image


## 2. Colours and materials (60-30-10)
| Role | Colour | Sampled HEX | Material HEX | Share | Material | Finish | Tag |
|---|---|---|---|---|---|---|---|
| primary | cream slats & bedding | `#C8BDAF` | `#ECE6DC` | 60 % | painted MDF slats, linen bedding | matt | visible 80 % |
| secondary | stone wave | `#9D9286` | `#D8D0C3` | 15 % | sculpted plaster / GRG stone texture | rough | visible 75 % |
| secondary | dark oak floor & nightstands | `#3E322A` | `#4A3A2E` | 20 % | smoked oak planks, dark lacquer | matt | visible 80 % |
| accent | olive green & warm light | `#635548` | `-` | 5 % | olive trees, 2700 K | - | visible 70 % |

hex_sampled = average of real pixels (includes the render light); hex_material = probable material colour in daylight [inferred].

**Dominant colours measured on the pixels [visible]:** `#AFA395` 16.5 %, `#3E322A` 13.7 %, `#87796B` 13.2 %, `#9D9286` 12.8 %, `#968777` 12.6 %, `#A69889` 12.4 %, `#C8BDAF` 10 %, `#635548` 8.8 %

**Materials:**
- surface: feature; material: floating sculpted plaster/GRG wave with LED behind **[inferred, 55 %]** - shadow gap and glow


## 3. Furniture - design
| Piece | Count | Style | Size (mm) | Details | Materials |
|---|---|---|---|---|---|
| upholstered bed | 1 | low, soft headboard | w: 1800; l: 2100; h: 1000 **[inferred, 50 %]** - relative to nightstands | rounded headboard cushions **[visible, 75 %]** - visible in the image | cream fabric **[inferred, 55 %]** - colour and texture in the image |
| nightstands | 2 | rounded dark cabinets with open shelf + basket | w: 600; d: 450; h: 550 **[inferred, 45 %]** - relative | baskets **[visible, 75 %]** - visible in the image | dark lacquer, rattan **[visible, 55 %]** - colour and texture in the image |
| paper lanterns | 2 | two-tier lantern | d: 350; h: 600 **[inferred, 45 %]** - relative | paper **[visible, 75 %]** - visible in the image | paper, black metal **[visible, 55 %]** - colour and texture in the image |


## 4. Furniture - construction
_fabrication is not visible in a render: [inferred]/[assumed]_

**bed**
- frame: kiln-dried beech/pine 25-30 mm + 18 mm birch plywood; curves in laminated plywood **[assumed, 50 %]** - standard upholstery practice
- suspension: elastic webbing or no-sag springs at 100-120 mm **[assumed, 50 %]** - standard
- padding: seat HR foam 35-40 kg/m3 120-150 mm, back 25-30 kg/m3 + polyester wadding **[assumed, 50 %]** - standard
- joints: dowels + glue + corner blocks; staples for webbing **[assumed, 50 %]** - standard
- sequence: frame → suspension → foam → wadding → cut & sew cover → upholster → base/legs → cushions

**wall panelling**
- frame: MDF slats painted; GRG wave on a steel frame; French cleats or battens; 8-10 mm shadow joints **[inferred, 55 %]** - joints visible
- sequence: battens → cleats → panels → LED channels → edging


## 5. Furniture layout (vs. Neufert)
- Type: bed centred on the feature wall; symmetric nightstands **[visible, 85 %]** - plan reading of the image
- Zones: sleeping **[inferred, 65 %]** - furniture groups
- Circulation: both sides of the bed **[inferred, 50 %]** - free floor in the image
- Doors / windows: not visible **[inferred, 50 %]** - visible openings
- bed sides: 700 **[inferred, 40 %]** - visible
- bed foot: 1000 **[inferred, 40 %]** - visible
- neufert check: Neufert / practice: 600-700 mm at the sides, 700-900 mm at the foot


## 6. Lighting
- **general:** cove at the ceiling line **[visible, 80 %]** - visible fitting / glow
- **task:** paper lantern pendants as bedside lights **[visible, 80 %]** - visible fitting / glow
- **accent:** backlight behind the stone wave **[visible, 80 %]** - visible fitting / glow
- **decorative:** lanterns **[visible, 80 %]** - visible fitting / glow
- **CCT:** 2700 **[inferred, 70 %]** - warm glow of the sources K

**Lumen method** (`lighting_lumen_method`, assumed): target **100.0 lx** (lighting_targets / CIBSE-SLL Code for Lighting 2022; EN 12464-1:2021 covers workplaces, residential values are design recommendations).  
Room 5000×4500 mm, ceiling 3000 mm, work plane 750 mm, reflectance medium, MF 0.8.  
K = 1.053, UF = 0.467 → required **6022 lm** → **8** × 900 lm downlights (2 x 4), achieved 119.5 lx, 3.2 W/m².


## 7. Ceilings
- Levels: flat with perimeter cove **[inferred, 50 %]** - steps and glow lines
- Details: cove **[visible, 75 %]** - visible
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
