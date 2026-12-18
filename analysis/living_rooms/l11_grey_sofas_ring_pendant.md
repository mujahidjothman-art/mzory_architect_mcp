# Design DNA - l11_grey_sofas_ring_pendant

- **Project:** living_rooms  
- **Image:** `design_refs/living_rooms/l11_grey_sofas_ring_pendant.jpg` (736×981 px)  
- **Space:** living room (narrow)  
- **Source:** Pinterest / social media (user supplied); render  
- **Data:** [l11_grey_sofas_ring_pendant.json](l11_grey_sofas_ring_pendant.json) (schema `mzory.design_analysis/0.1-draft`)

> Tags: **[visible]** seen in the image · **[inferred]** professional inference from evidence in the image · **[assumed]** not visible, from a professional standard (source given). Percentages are confidence.


## 0. Scale and room size (basis of every dimension)
- Method: sofa seat height as reference
- Reference: element: sofa seat height; assumed_mm: 450 **[inferred, 55 %]** - seat top above the floor line
- Warning: one reference only: sizes ±15-20 %
- length mm: 7000 **[inferred, 40 %]** - long narrow room
- width mm: 4000 **[inferred, 45 %]** - long narrow room
- ceiling height mm: 3000 **[inferred, 50 %]** - relative to the sofa / wall panels


## 1. Style and concept
- **Style:** warm contemporary (grey + walnut) **[inferred, 80 %]** - overall character
- **Style key:** `warm_contemporary_grey_walnut`
- **Concept:** soft grey curved sofa and armchair with walnut side panels, oval walnut table on drum legs, ring pendant, lit TV console **[inferred, 75 %]** - composition
- **Why it works:**
  - curves soften a narrow room **[visible, 80 %]** - visible in the image
  - walnut repeated on table, console, slats **[visible, 80 %]** - visible in the image
  - LED cove draws the room's perimeter **[visible, 80 %]** - visible in the image


## 2. Colours and materials (60-30-10)
| Role | Colour | Sampled HEX | Material HEX | Share | Material | Finish | Tag |
|---|---|---|---|---|---|---|---|
| primary | beige walls & floor | `#CEAC95` | `#E4D8C8` | 55 % | paint, polished porcelain | matt | visible 75 % |
| secondary | blue-grey upholstery | `#90725C` | `#7C8590` | 25 % | wool/bouclé | matt | inferred 55 % |
| secondary | walnut | `#614634` | `#6A4A32` | 15 % | walnut veneer | satin | visible 80 % |
| accent | navy art / brass ring | `#38271D` | `#1F2A44` | 5 % | art, brass | satin | visible 70 % |

hex_sampled = average of real pixels (includes the render light); hex_material = probable material colour in daylight [inferred].

**Dominant colours measured on the pixels [visible]:** `#CEAC95` 17.8 %, `#614634` 14.1 %, `#BB9A84` 13.1 %, `#B28C72` 12.9 %, `#C8A287` 11.7 %, `#38271D` 11.5 %, `#E1C6B1` 9.5 %, `#90725C` 9.4 %


## 3. Furniture - design
| Piece | Count | Style | Size (mm) | Details | Materials |
|---|---|---|---|---|---|
| curved sofa | 1 | rounded, low | w: 2600; d: 950; h: 750 **[inferred, 50 %]** - relative | cushions **[visible, 75 %]** - visible in the image | grey bouclé **[inferred, 55 %]** - colour and texture in the image |
| curved armchair with wood side | 1 | round | w: 900; d: 850; h: 700 **[assumed, 45 %]** - relative | walnut panel **[visible, 75 %]** - visible in the image | bouclé, walnut **[visible, 55 %]** - colour and texture in the image |
| oval coffee table on drum legs | 1 | organic | w: 1400; d: 750; h: 400 **[inferred, 50 %]** - relative | 3 drum legs **[visible, 75 %]** - visible in the image | walnut **[visible, 55 %]** - colour and texture in the image |
| floating console | 1 | long low | w: 3000; d: 450; h: 400 **[inferred, 45 %]** - relative | LED under **[visible, 75 %]** - visible in the image | walnut **[visible, 55 %]** - colour and texture in the image |


## 4. Furniture - construction
_fabrication is not visible in a render: [inferred]/[assumed]_

**sofas / armchairs**
- frame: kiln-dried beech/pine 25-30 mm + 18 mm birch plywood; curves in laminated plywood **[assumed, 50 %]** - standard upholstery practice
- suspension: elastic webbing or no-sag springs at 100-120 mm **[assumed, 50 %]** - standard
- padding: seat HR foam 35-40 kg/m3 120-150 mm, back 25-30 kg/m3 + polyester wadding **[assumed, 50 %]** - standard
- joints: dowels + glue + corner blocks; staples for webbing **[assumed, 50 %]** - standard
- sequence: frame → suspension → foam → wadding → cut & sew cover → upholster → base/legs → cushions

**wall panelling**
- frame: stone-look panel; walnut slats; French cleats or battens; 8-10 mm shadow joints **[inferred, 55 %]** - joints visible
- sequence: battens → cleats → panels → LED channels → edging


## 5. Furniture layout (vs. Neufert)
- Type: sofa against the side wall facing the TV wall; window at the end **[visible, 85 %]** - plan reading of the image
- Zones: lounge / TV **[inferred, 65 %]** - furniture groups
- Circulation: along the window end **[inferred, 50 %]** - free floor in the image
- Doors / windows: window wall with sheers at the end **[inferred, 50 %]** - visible openings
- sofa to coffee table: 500 **[inferred, 45 %]** - visible gap
- across seating: 3000 **[inferred, 40 %]** - front edge to front edge
- neufert check: Neufert: sofa-to-coffee-table 400-450 mm (reach); walkways 600-900 mm; conversation distance ≤ 3.0-3.5 m; TV viewing distance ≈ 1.5-2.5 × screen diagonal


## 6. Lighting
- **general:** perimeter cove + downlights **[visible, 80 %]** - visible fitting / glow
- **task:** table lamp on the console **[visible, 80 %]** - visible fitting / glow; picture light **[visible, 80 %]** - visible fitting / glow
- **accent:** console under-light **[visible, 80 %]** - visible fitting / glow
- **decorative:** bronze ring LED pendant **[visible, 80 %]** - visible fitting / glow
- **CCT:** 3000 **[inferred, 70 %]** - warm glow of the sources K

**Lumen method** (`lighting_lumen_method`, assumed): target **150.0 lx** (lighting_targets / CIBSE-SLL Code for Lighting 2022; EN 12464-1:2021 covers workplaces, residential values are design recommendations).  
Room 7000×4000 mm, ceiling 3000 mm, work plane 750 mm, reflectance medium, MF 0.8.  
K = 1.131, UF = 0.481 → required **10915 lm** → **14** × 900 lm downlights (2 x 7), achieved 173.1 lx, 4.5 W/m².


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
