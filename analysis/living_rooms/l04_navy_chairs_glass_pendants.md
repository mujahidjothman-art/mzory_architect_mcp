# Design DNA - l04_navy_chairs_glass_pendants

- **Project:** living_rooms  
- **Image:** `design_refs/living_rooms/l04_navy_chairs_glass_pendants.jpg` (1179×1520 px)  
- **Space:** living room (classic-modern, tall)  
- **Source:** Pinterest / social media (user supplied); render  
- **Data:** [l04_navy_chairs_glass_pendants.json](l04_navy_chairs_glass_pendants.json) (schema `mzory.design_analysis/0.1-draft`)

> Tags: **[visible]** seen in the image · **[inferred]** professional inference from evidence in the image · **[assumed]** not visible, from a professional standard (source given). Percentages are confidence.


## 0. Scale and room size (basis of every dimension)
- Method: sofa seat height as reference
- Reference: element: sofa seat height; assumed_mm: 450 **[inferred, 55 %]** - seat top above the floor line
- Warning: one reference only: sizes ±15-20 %
- length mm: 6500 **[inferred, 40 %]** - tall windows ≈3.8 m
- width mm: 6000 **[inferred, 45 %]** - tall windows ≈3.8 m
- ceiling height mm: 4000 **[inferred, 50 %]** - relative to the sofa / wall panels


## 1. Style and concept
- **Style:** modern classic (panel mouldings + brass) **[inferred, 80 %]** - overall character
- **Style key:** `modern_classic_mouldings`
- **Concept:** ivory walls with picture-frame mouldings around a backlit fabric centre; curved ivory sofas, navy velvet chairs, glass-disc cluster pendant **[inferred, 75 %]** - composition
- **Why it works:**
  - symmetry about the central wall **[visible, 80 %]** - visible in the image
  - navy as the strong accent against ivory and brass **[visible, 80 %]** - visible in the image
  - cluster pendant fills the tall volume **[visible, 80 %]** - visible in the image


## 2. Colours and materials (60-30-10)
| Role | Colour | Sampled HEX | Material HEX | Share | Material | Finish | Tag |
|---|---|---|---|---|---|---|---|
| primary | ivory walls & sofas | `#C8C1B8` | `#EEEAE3` | 60 % | paint, bouclé | matt | visible 80 % |
| secondary | taupe fabric panels / curtains | `#968876` | `#9C8C78` | 20 % | fabric wall panels, linen | matt | visible 75 % |
| secondary | white marble floor & rug | `#B9B1A8` | `#ECE9E4` | 10 % | polished marble, round rug | polished | visible 75 % |
| accent | navy velvet + brass | `#1D1D1B` | `#1F2A44` | 10 % | velvet, brushed brass | velvet / satin | visible 80 % |

hex_sampled = average of real pixels (includes the render light); hex_material = probable material colour in daylight [inferred].

**Dominant colours measured on the pixels [visible]:** `#B9B1A8` 17 %, `#7B7061` 14.7 %, `#B2A799` 12.8 %, `#1D1D1B` 11.9 %, `#A89E91` 11.2 %, `#605443` 11.1 %, `#C8C1B8` 10.8 %, `#968876` 10.5 %

**Materials:**
- surface: walls; material: applied mouldings (picture frames) on painted plaster **[visible, 85 %]** - visible


## 3. Furniture - design
| Piece | Count | Style | Size (mm) | Details | Materials |
|---|---|---|---|---|---|
| curved sofas | 2 | curved back on brass base | w: 2400; d: 950; h: 780 **[inferred, 50 %]** - relative | navy and brown cushions **[visible, 75 %]** - visible in the image | ivory fabric, brass **[inferred, 55 %]** - colour and texture in the image |
| armchairs | 2 | brass frame, navy velvet | w: 800; d: 850; h: 800 **[assumed, 45 %]** - relative | visible frame **[visible, 75 %]** - visible in the image | velvet, brass **[visible, 55 %]** - colour and texture in the image |
| round glass coffee table | 1 | 2-tier glass with brass ring | d: 1100; h: 420 **[inferred, 50 %]** - relative | visible **[visible, 75 %]** - visible in the image | glass, brass **[visible, 55 %]** - colour and texture in the image |
| cluster pendant of glass discs | 1 | 12 glass discs on brass rods | d: 1600; h: 1800 **[inferred, 45 %]** - relative | visible **[visible, 75 %]** - visible in the image | glass, brass **[visible, 55 %]** - colour and texture in the image |


## 4. Furniture - construction
_fabrication is not visible in a render: [inferred]/[assumed]_

**sofas / armchairs**
- frame: kiln-dried beech/pine 25-30 mm + 18 mm birch plywood; curves in laminated plywood **[assumed, 50 %]** - standard upholstery practice
- suspension: elastic webbing or no-sag springs at 100-120 mm **[assumed, 50 %]** - standard
- padding: seat HR foam 35-40 kg/m3 120-150 mm, back 25-30 kg/m3 + polyester wadding **[assumed, 50 %]** - standard
- joints: dowels + glue + corner blocks; staples for webbing **[assumed, 50 %]** - standard
- sequence: frame → suspension → foam → wadding → cut & sew cover → upholster → base/legs → cushions

**wall panelling**
- frame: applied PU/MDF mouldings on plaster; fabric panels backlit; French cleats or battens; 8-10 mm shadow joints **[inferred, 55 %]** - joints visible
- sequence: battens → cleats → panels → LED channels → edging


## 5. Furniture layout (vs. Neufert)
- Type: conversation circle on a round rug, two sofas + two chairs **[visible, 85 %]** - plan reading of the image
- Zones: conversation group **[inferred, 65 %]** - furniture groups
- Circulation: walkway to the window **[inferred, 50 %]** - free floor in the image
- Doors / windows: tall black-framed window on the left **[inferred, 50 %]** - visible openings
- sofa to coffee table: 500 **[inferred, 45 %]** - visible gap
- across seating: 2800 **[inferred, 40 %]** - front edge to front edge
- neufert check: Neufert: sofa-to-coffee-table 400-450 mm (reach); walkways 600-900 mm; conversation distance ≤ 3.0-3.5 m; TV viewing distance ≈ 1.5-2.5 × screen diagonal


## 6. Lighting
- **general:** coffered ceiling with linear black slots + downlights **[visible, 80 %]** - visible fitting / glow
- **task:** - **[visible, 80 %]** - visible fitting / glow
- **accent:** backlit fabric panels, wall sconce **[visible, 80 %]** - visible fitting / glow
- **decorative:** glass disc cluster pendant **[visible, 80 %]** - visible fitting / glow
- **CCT:** 3000 **[inferred, 70 %]** - warm glow of the sources K

**Lumen method** (`lighting_lumen_method`, assumed): target **150.0 lx** (lighting_targets / CIBSE-SLL Code for Lighting 2022; EN 12464-1:2021 covers workplaces, residential values are design recommendations).  
Room 6500×6000 mm, ceiling 4000 mm, work plane 750 mm, reflectance medium, MF 0.8.  
K = 0.96, UF = 0.449 → required **16286 lm** → **20** × 900 lm downlights (4 x 5), achieved 165.7 lx, 4.62 W/m².


## 7. Ceilings
- Levels: coffer (raised centre) with linear slots **[inferred, 50 %]** - steps and glow lines
- Details: linear slots **[visible, 75 %]** - visible; cove **[visible, 75 %]** - visible
- Cornices: none (shadow gaps / coves) **[visible, 75 %]** - edges


## 8. Kitchen
n/a


## 9. Facade
n/a


## 10. Columns and ornament (sections in cm, ready for followme)
- Classical order: n/a
- Ornament: picture-frame mouldings, round decorative plates **[visible, 85 %]** - visible

**Profile - recessed linear light slot** **[inferred 45 %]**  
Origin: ceiling face; x across the slot, y up into the void. Path (followme): straight runs in the ceiling.  
Points (cm, closed):

```
(0,0) (0,-1.25) (-1.5,-1.25) (-1.5,-8) (6.5,-8) (6.5,-1.25) (5,-1.25) (5,0)
```

**Profile - picture-frame wall moulding** **[inferred 45 %]**  
Origin: wall face; x out, y across the moulding. Path (followme): rectangular frames on the wall.  
Points (cm, closed):

```
(0,0) (0,4.5) (0.6,4.5) (1.2,3.9) (1.4,2.6) (2,2) (2,0)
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
