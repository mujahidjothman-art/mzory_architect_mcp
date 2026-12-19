# Design DNA - k09_beige_gloss_l_island

- **Project:** kitchens  
- **Image:** `design_refs/kitchens/k09_beige_gloss_l_island.jpg` (1200×2129 px)  
- **Space:** kitchen (L + island)  
- **Source:** Pinterest / social media (user supplied); render  
- **Data:** [k09_beige_gloss_l_island.json](k09_beige_gloss_l_island.json) (schema `mzory.design_analysis/0.1-draft`)

> Tags: **[visible]** seen in the image · **[inferred]** professional inference from evidence in the image · **[assumed]** not visible, from a professional standard (source given). Percentages are confidence.


## 0. Scale and room size (basis of every dimension)
- Method: worktop height as reference
- Reference: element: worktop height; assumed_mm: 900 **[inferred, 60 %]** - front edge of the counter above the plinth
- Warning: one-point perspective; depths ±20 %
- length mm: 5000 **[inferred, 45 %]** - L + island
- width mm: 4400 **[inferred, 45 %]** - L + island
- ceiling height mm: 3000 **[inferred, 50 %]** - wall units run to the ceiling


## 1. Style and concept
- **Style:** modern warm gloss kitchen **[inferred, 80 %]** - beige gloss, plinth LED, glass pendants
- **Style key:** `modern_warm_minimal_kitchen`
- **Concept:** beige gloss handleless L with an island; light everywhere: cove, plinth, shelves, glass pendants **[inferred, 80 %]** - visible
- **Why it works:**
  - monochrome beige feels large **[visible, 85 %]** - visible
  - light layers give depth **[visible, 85 %]** - visible
  - black pendant caps and stools legs punctuate **[visible, 75 %]** - visible


## 2. Colours and materials (60-30-10)
| Role | Colour | Sampled HEX | Material HEX | Share | Material | Finish | Tag |
|---|---|---|---|---|---|---|---|
| primary | beige gloss fronts | `#C6A185` | `#D9CBBE` | 60 % | high-gloss lacquer | gloss | visible 75 % |
| secondary | white quartz | `#F1CDA0` | `#F0EDE8` | 20 % | quartz | polished | visible 70 % |
| secondary | polished porcelain floor | `#DAB08E` | `#E4DDD3` | 15 % | 600×1200 porcelain | polished | visible 75 % |
| accent | black & jute | `#654A2F` | `#1E1E1E` | 5 % | black metal, jute runner | matt | visible 70 % |

hex_sampled = average of real pixels (includes the render light); hex_material = probable material colour in daylight [inferred].

**Dominant colours measured on the pixels [visible]:** `#DAB08E` 18.4 %, `#C6A185` 14.3 %, `#9B7656` 13.9 %, `#C19671` 13.1 %, `#B18B6B` 12 %, `#654A2F` 9.7 %, `#D3A783` 9.4 %, `#F1CDA0` 9.2 %


## 3. Furniture - design
| Piece | Count | Style | Size (mm) | Details | Materials |
|---|---|---|---|---|---|
| counter stools | 2 | upholstered high-back stools, black legs | seat_h: 650; w: 450; d: 480 **[assumed, 50 %]** - NKBA: counter 900 mm -> seat 600-650 mm; 610 mm (24 in) width per seat | upholstered high-back stools, black legs **[visible, 75 %]** - visible in the image | cream fabric, black metal **[inferred, 55 %]** - colour and texture in the image |


## 4. Furniture - construction
_fabrication is not visible in a render: [inferred]/[assumed]_

**kitchen cabinets**
- carcass: 18 mm moisture-resistant MDF/chipboard (V313), 8 mm back in a groove, 100-150 mm plinth on adjustable legs **[assumed, 55 %]** - EN 14749 practice
- fronts: high-gloss lacquer MDF, push/gola **[inferred, 55 %]** - front finish in the image
- hardware: concealed soft-close hinges, full-extension drawer runners (e.g. Blum/Hettich), 2-3 mm front gaps **[assumed, 50 %]** - standard
- worktop: 20 mm quartz **[inferred, 50 %]** - edge thickness and veining in the image
- sequence: survey → shop drawings → carcasses → install & level → worktop template → worktop → fronts & adjust → appliances → LED

**gypsum ceiling**
- frame: 12.5 mm gypsum board on galvanised C/U channels at 400-600 mm, hangers at ≤1200 mm; perimeter raft 200 mm with cove **[assumed, 55 %]** - EN 13964 / manufacturer systems (Knauf, Gyproc)
- sequence: levels & setting out → hangers → main/cross channels → board → LED profiles → joint tape → paint


## 5. Furniture layout (vs. Neufert)
n/a


## 6. Lighting
- **general:** downlights + perimeter cove **[visible, 90 %]** - visible
- **task:** under-cabinet LED **[visible, 85 %]** - visible
- **accent:** plinth LED, shelf LED **[visible, 90 %]** - visible
- **decorative:** 2 clear-glass pendants with filament lamps **[visible, 85 %]** - visible
- **CCT:** 2700 **[inferred, 75 %]** - yellow glow K

**Lumen method** (`lighting_lumen_method`, assumed): target **300.0 lx** (lighting_targets / CIBSE-SLL Code for Lighting 2022; EN 12464-1:2021 covers workplaces, residential values are design recommendations).  
Room 5000×4400 mm, ceiling 3000 mm, work plane 900 mm, reflectance medium, MF 0.8.  
K = 1.114, UF = 0.478 → required **17259 lm** → **20** × 900 lm downlights (4 x 5), achieved 312.7 lx, 8.18 W/m².


## 7. Ceilings
- Levels: name: perimeter dropped ceiling / raft; drop_mm: 200; finish: gypsum board, matt white **[inferred, 50 %]** - dropped perimeter with deep cove, downlights
- Details: dropped perimeter with deep cove, downlights **[visible, 75 %]** - visible glow
- Cornices: none (shadow gaps / coves) **[visible, 70 %]** - clean edges


## 8. Kitchen
- Layout: L + island; sink under the left window, hob on the back wall, fridge right **[visible, 80 %]** - visible
- Work triangle (`kitchen_work_triangle`, positions estimated **[inferred 40 %]**): sink-hob 2546 mm, hob-fridge 2088 mm, fridge-sink 3985 mm, total 8619 mm → outside NKBA limits
  - Triangle leg sink_cooktop: 2546 (1219-2743 mm (4-9 ft)) ✓
  - Triangle leg cooktop_fridge: 2088 (1219-2743 mm (4-9 ft)) ✓
  - Triangle leg fridge_sink: 3985 (1219-2743 mm (4-9 ft)) ✗
  - Triangle total: 8619 (<= 7925 mm (26 ft)) ✗
  - Work aisle (one cook): 1100 (>= 1067 mm) ✓
  - Island/peninsula intersects a leg: no (no leg cut by more than 12 in (305 mm)) ✓
  - _positions estimated from the image (plan not visible); NKBA Kitchen Planning Guidelines 2012+_
- worktop height mm: 900 **[assumed, 60 %]** - NKBA: 36 in (914 mm) standard; EN 1116: 850-950
- base depth mm: 600 **[assumed, 65 %]** - EN 1116 / common practice
- wall unit depth mm: 350 **[assumed, 60 %]** - common practice
- wall unit bottom mm: 1450 **[assumed, 50 %]** - NKBA: 15-18 in (380-460 mm) above the worktop
- plinth mm: 100 **[assumed, 50 %]** - 100-150 mm
- island mm: l: 2200; w: 900; h: 900 **[inferred, 50 %]** - relative
- materials: beige gloss handleless, quartz, glossy porcelain **[visible, 80 %]** - visible
- appliances: stainless French-door fridge, double oven column, gas hob, slim hood **[visible, 85 %]** - visible
- storage: open lit shelves, tall units **[visible, 85 %]** - visible


## 9. Facade
n/a


## 10. Columns and ornament (sections in cm, ready for followme)
- Classical order: n/a
- Ornament: none

**Profile - gypsum cove (perimeter raft edge)** **[inferred 45 %]**  
Origin: slab soffit at the raft edge; x toward the wall, y up. Path (followme): raft perimeter.  
Points (cm, closed):

```
(0,-15) (40,-15) (40,0) (38,0) (38,-8) (1.2,-8) (1.2,-4) (0,-4)
```


## 11. Exterior
n/a


## 12. Gaps
**Cannot be known from the image:**
- real room size and where the door is **[visible, 100 %]** - one view
- the 4th wall (behind the camera) and the fridge position when not visible **[visible, 100 %]** - out of frame
- appliance models and sizes **[visible, 100 %]** - render
- worktop and front materials (real product) **[visible, 100 %]** - render textures
- services: sink drain, gas/electric hob, extraction route **[visible, 100 %]** - hidden

**To raise the accuracy, please provide:**
1. kitchen plan with dimensions, door and window
2. ceiling height and beams
3. chosen appliances (fridge, oven, hob, hood)
4. front / worktop samples
