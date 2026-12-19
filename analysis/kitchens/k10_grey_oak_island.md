# Design DNA - k10_grey_oak_island

- **Project:** kitchens  
- **Image:** `design_refs/kitchens/k10_grey_oak_island.jpg` (1024×1536 px)  
- **Space:** kitchen (L + island)  
- **Source:** Pinterest / social media (user supplied); render  
- **Data:** [k10_grey_oak_island.json](k10_grey_oak_island.json) (schema `mzory.design_analysis/0.1-draft`)

> Tags: **[visible]** seen in the image · **[inferred]** professional inference from evidence in the image · **[assumed]** not visible, from a professional standard (source given). Percentages are confidence.


## 0. Scale and room size (basis of every dimension)
- Method: worktop height as reference
- Reference: element: worktop height; assumed_mm: 900 **[inferred, 60 %]** - front edge of the counter above the plinth
- Warning: one-point perspective; depths ±20 %
- length mm: 4800 **[inferred, 45 %]** - L + island with 3 stools
- width mm: 4200 **[inferred, 45 %]** - L + island with 3 stools
- ceiling height mm: 3000 **[inferred, 50 %]** - wall units run to the ceiling


## 1. Style and concept
- **Style:** modern grey & oak kitchen **[inferred, 80 %]** - grey matt + natural oak
- **Style key:** `modern_grey_oak_kitchen`
- **Concept:** grey matt frame with a band of oak uppers and an oak waterfall on the island; 3 stools **[inferred, 80 %]** - visible
- **Why it works:**
  - grey + oak is calm and warm **[visible, 85 %]** - visible
  - oak band at eye level focuses the back wall **[visible, 80 %]** - visible
  - two clear globe pendants centre the island **[visible, 85 %]** - visible


## 2. Colours and materials (60-30-10)
| Role | Colour | Sampled HEX | Material HEX | Share | Material | Finish | Tag |
|---|---|---|---|---|---|---|---|
| primary | grey matt fronts | `#776252` | `#8E8A86` | 50 % | matt lacquer / laminate | matt | visible 70 % |
| secondary | natural oak | `#92735B` | `#B08A64` | 25 % | oak veneer | satin | visible 80 % |
| secondary | white quartz / beige porcelain | `#D4C1AE` | `#ECE8E2` | 20 % | quartz, 600×1200 porcelain | polished | visible 75 % |
| accent | stainless & glass | `#433427` | `#A6A6A6` | 5 % | stainless fridge, glass globes | satin | visible 75 % |

hex_sampled = average of real pixels (includes the render light); hex_material = probable material colour in daylight [inferred].

**Dominant colours measured on the pixels [visible]:** `#BDA694` 19.1 %, `#69513D` 14.4 %, `#776252` 12.5 %, `#AA927F` 12.5 %, `#B79C86` 11.7 %, `#433427` 10.8 %, `#92735B` 10.3 %, `#D4C1AE` 8.6 %


## 3. Furniture - design
| Piece | Count | Style | Size (mm) | Details | Materials |
|---|---|---|---|---|---|
| counter stools | 3 | upholstered stools on oak legs with footrest | seat_h: 650; w: 450; d: 480 **[assumed, 50 %]** - NKBA: counter 900 mm -> seat 600-650 mm; 610 mm (24 in) width per seat | upholstered stools on oak legs with footrest **[visible, 75 %]** - visible in the image | grey fabric, oak **[inferred, 55 %]** - colour and texture in the image |


## 4. Furniture - construction
_fabrication is not visible in a render: [inferred]/[assumed]_

**kitchen cabinets**
- carcass: 18 mm moisture-resistant MDF/chipboard (V313), 8 mm back in a groove, 100-150 mm plinth on adjustable legs **[assumed, 55 %]** - EN 14749 practice
- fronts: matt lacquer + oak veneer, integrated handles **[inferred, 55 %]** - front finish in the image
- hardware: concealed soft-close hinges, full-extension drawer runners (e.g. Blum/Hettich), 2-3 mm front gaps **[assumed, 50 %]** - standard
- worktop: 20 mm quartz **[inferred, 50 %]** - edge thickness and veining in the image
- sequence: survey → shop drawings → carcasses → install & level → worktop template → worktop → fronts & adjust → appliances → LED

**gypsum ceiling**
- frame: 12.5 mm gypsum board on galvanised C/U channels at 400-600 mm, hangers at ≤1200 mm; perimeter raft with cove **[assumed, 55 %]** - EN 13964 / manufacturer systems (Knauf, Gyproc)
- sequence: levels & setting out → hangers → main/cross channels → board → LED profiles → joint tape → paint


## 5. Furniture layout (vs. Neufert)
n/a


## 6. Lighting
- **general:** downlights + cove **[visible, 85 %]** - visible
- **task:** under-cabinet LED **[visible, 85 %]** - visible
- **accent:** shelf LED **[visible, 80 %]** - visible
- **decorative:** 2 clear globe pendants **[visible, 90 %]** - visible
- **CCT:** 2700-3000 **[inferred, 65 %]** - warm K

**Lumen method** (`lighting_lumen_method`, assumed): target **300.0 lx** (lighting_targets / CIBSE-SLL Code for Lighting 2022; EN 12464-1:2021 covers workplaces, residential values are design recommendations).  
Room 4800×4200 mm, ceiling 3000 mm, work plane 900 mm, reflectance medium, MF 0.8.  
K = 1.067, UF = 0.469 → required **16119 lm** → **18** × 900 lm downlights (3 x 6), achieved 301.7 lx, 8.04 W/m².


## 7. Ceilings
- Levels: name: perimeter dropped ceiling / raft; drop_mm: 150; finish: gypsum board, matt white **[inferred, 50 %]** - dropped perimeter with cove, downlights
- Details: dropped perimeter with cove, downlights **[visible, 75 %]** - visible glow
- Cornices: none (shadow gaps / coves) **[visible, 70 %]** - clean edges


## 8. Kitchen
- Layout: L + island; sink under the left window, hob on the back wall, fridge right **[visible, 80 %]** - visible
- Work triangle (`kitchen_work_triangle`, positions estimated **[inferred 40 %]**): sink-hob 2302 mm, hob-fridge 1931 mm, fridge-sink 3748 mm, total 7982 mm → outside NKBA limits
  - Triangle leg sink_cooktop: 2302 (1219-2743 mm (4-9 ft)) ✓
  - Triangle leg cooktop_fridge: 1931 (1219-2743 mm (4-9 ft)) ✓
  - Triangle leg fridge_sink: 3748 (1219-2743 mm (4-9 ft)) ✗
  - Triangle total: 7982 (<= 7925 mm (26 ft)) ✗
  - Work aisle (one cook): 1100 (>= 1067 mm) ✓
  - Island/peninsula intersects a leg: no (no leg cut by more than 12 in (305 mm)) ✓
  - _positions estimated from the image (plan not visible); NKBA Kitchen Planning Guidelines 2012+_
- worktop height mm: 900 **[assumed, 60 %]** - NKBA: 36 in (914 mm) standard; EN 1116: 850-950
- base depth mm: 600 **[assumed, 65 %]** - EN 1116 / common practice
- wall unit depth mm: 350 **[assumed, 60 %]** - common practice
- wall unit bottom mm: 1450 **[assumed, 50 %]** - NKBA: 15-18 in (380-460 mm) above the worktop
- plinth mm: 100 **[assumed, 50 %]** - 100-150 mm
- island mm: l: 2000; w: 1000; h: 900 **[inferred, 50 %]** - 3 stools ≈ 600 mm each
- materials: grey matt + oak veneer, quartz, marble-look splash **[visible, 80 %]** - visible
- appliances: stainless fridge, built-in oven, gas hob, slim black hood **[visible, 80 %]** - visible
- storage: open lit oak shelf, tall grey units **[visible, 85 %]** - visible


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
