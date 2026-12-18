# Design DNA - k07_arched_island_green_stools

- **Project:** kitchens  
- **Image:** `design_refs/kitchens/k07_arched_island_green_stools.jpg` (1000×1500 px)  
- **Space:** kitchen (L + island) inside an arch  
- **Source:** Pinterest / social media (user supplied); render  
- **Data:** [k07_arched_island_green_stools.json](k07_arched_island_green_stools.json) (schema `mzory.design_analysis/0.1-draft`)

> Tags: **[visible]** seen in the image · **[inferred]** professional inference from evidence in the image · **[assumed]** not visible, from a professional standard (source given). Percentages are confidence.


## 0. Scale and room size (basis of every dimension)
- Method: worktop height as reference
- Reference: element: worktop height; assumed_mm: 900 **[inferred, 60 %]** - front edge of the counter above the plinth
- Warning: one-point perspective; depths ±20 %
- length mm: 5000 **[inferred, 45 %]** - arched portal ≈4 m
- width mm: 4000 **[inferred, 45 %]** - arched portal ≈4 m
- ceiling height mm: 3000 **[inferred, 50 %]** - wall units run to the ceiling


## 1. Style and concept
- **Style:** soft modern / Mediterranean warm **[inferred, 85 %]** - lit arch, limestone curves, green velvet
- **Style key:** `soft_modern_arches`
- **Concept:** a lit plaster arch frames a greige handleless kitchen; a curved limestone island with walnut fluting and green velvet stools **[inferred, 85 %]** - visible
- **Why it works:**
  - arch + curved island = one soft language **[visible, 90 %]** - visible
  - green velvet stools are the accent (10 %) **[visible, 85 %]** - visible
  - geometric floor inlay marks the kitchen zone **[visible, 85 %]** - visible


## 2. Colours and materials (60-30-10)
| Role | Colour | Sampled HEX | Material HEX | Share | Material | Finish | Tag |
|---|---|---|---|---|---|---|---|
| primary | warm limestone/plaster | `#BF956A` | `#E6D5BE` | 55 % | limestone-look plaster, limestone | matt / honed | visible 75 % |
| secondary | greige fronts | `#A7815B` | `#B7AA98` | 20 % | matt lacquer | matt | visible 70 % |
| secondary | walnut fluting | `#7A542E` | `#7A5636` | 15 % | walnut | satin | visible 75 % |
| accent | olive velvet + brass | `#482C0F` | `#6B7048` | 10 % | velvet, brushed brass frames | satin | visible 75 % |

hex_sampled = average of real pixels (includes the render light); hex_material = probable material colour in daylight [inferred].

**Dominant colours measured on the pixels [visible]:** `#BF956A` 15.6 %, `#A17143` 13.6 %, `#A7815B` 13 %, `#B78758` 12.6 %, `#7A542E` 12.4 %, `#8E673F` 12.4 %, `#482C0F` 10.8 %, `#DAB890` 9.6 %

**Materials:**
- surface: floor; material: triangle-pattern porcelain inlay in a beige stone floor **[visible, 85 %]** - pattern


## 3. Furniture - design
| Piece | Count | Style | Size (mm) | Details | Materials |
|---|---|---|---|---|---|
| counter stools | 2 | round-back velvet stools on brass frames | seat_h: 650; w: 450; d: 480 **[assumed, 50 %]** - NKBA: counter 900 mm -> seat 600-650 mm; 610 mm (24 in) width per seat | round-back velvet stools on brass frames **[visible, 75 %]** - visible in the image | olive velvet, brushed brass **[inferred, 55 %]** - colour and texture in the image |


## 4. Furniture - construction
_fabrication is not visible in a render: [inferred]/[assumed]_

**kitchen cabinets**
- carcass: 18 mm moisture-resistant MDF/chipboard (V313), 8 mm back in a groove, 100-150 mm plinth on adjustable legs **[assumed, 55 %]** - EN 14749 practice
- fronts: lacquer, gola handleless; walnut fluting **[inferred, 55 %]** - front finish in the image
- hardware: concealed soft-close hinges, full-extension drawer runners (e.g. Blum/Hettich), 2-3 mm front gaps **[assumed, 50 %]** - standard
- worktop: limestone 30 mm with radiused end **[inferred, 50 %]** - edge thickness and veining in the image
- sequence: survey → shop drawings → carcasses → install & level → worktop template → worktop → fronts & adjust → appliances → LED

**gypsum ceiling**
- frame: 12.5 mm gypsum board on galvanised C/U channels at 400-600 mm, hangers at ≤1200 mm; arch on curved studs with LED channel **[assumed, 55 %]** - EN 13964 / manufacturer systems (Knauf, Gyproc)
- sequence: levels & setting out → hangers → main/cross channels → board → LED profiles → joint tape → paint


## 5. Furniture layout (vs. Neufert)
n/a


## 6. Lighting
- **general:** downlights + linear cove **[visible, 85 %]** - visible
- **task:** under-cabinet LED **[visible, 85 %]** - visible
- **accent:** arch edge LED, niche LED, island plinth LED **[visible, 90 %]** - visible
- **decorative:** none
- **CCT:** 2700 **[inferred, 70 %]** - warm K

**Lumen method** (`lighting_lumen_method`, assumed): target **300.0 lx** (lighting_targets / CIBSE-SLL Code for Lighting 2022; EN 12464-1:2021 covers workplaces, residential values are design recommendations).  
Room 5000×4000 mm, ceiling 3000 mm, work plane 900 mm, reflectance medium, MF 0.8.  
K = 1.058, UF = 0.468 → required **16026 lm** → **18** × 900 lm downlights (3 x 6), achieved 303.2 lx, 8.1 W/m².


## 7. Ceilings
- Levels: name: perimeter dropped ceiling / raft; drop_mm: 150; finish: gypsum board, matt white **[inferred, 50 %]** - lit arch portal with cove line following the arch
- Details: lit arch portal with cove line following the arch **[visible, 75 %]** - visible glow
- Cornices: none (shadow gaps / coves) **[visible, 70 %]** - clean edges


## 8. Kitchen
- Layout: L along back and right wall + curved island **[visible, 75 %]** - visible
- Work triangle (`kitchen_work_triangle`, positions estimated **[inferred 40 %]**): sink-hob 1897 mm, hob-fridge 1513 mm, fridge-sink 3324 mm, total 6735 mm → outside NKBA limits
  - Triangle leg sink_cooktop: 1897 (1219-2743 mm (4-9 ft)) ✓
  - Triangle leg cooktop_fridge: 1513 (1219-2743 mm (4-9 ft)) ✓
  - Triangle leg fridge_sink: 3324 (1219-2743 mm (4-9 ft)) ✗
  - Triangle total: 6735 (<= 7925 mm (26 ft)) ✓
  - Work aisle (one cook): 1100 (>= 1067 mm) ✓
  - Island/peninsula intersects a leg: no (no leg cut by more than 12 in (305 mm)) ✓
  - _positions estimated from the image (plan not visible); NKBA Kitchen Planning Guidelines 2012+_
- worktop height mm: 900 **[assumed, 60 %]** - NKBA: 36 in (914 mm) standard; EN 1116: 850-950
- base depth mm: 600 **[assumed, 65 %]** - EN 1116 / common practice
- wall unit depth mm: 350 **[assumed, 60 %]** - common practice
- wall unit bottom mm: 1450 **[assumed, 50 %]** - NKBA: 15-18 in (380-460 mm) above the worktop
- plinth mm: 100 **[assumed, 50 %]** - 100-150 mm
- island mm: l: 2600; w: 1000; h: 900; end_radius: 500 **[inferred, 45 %]** - relative
- materials: greige handleless, fluted base panel, beige stone worktop **[visible, 80 %]** - visible
- appliances: gas hob, black hood, sink under the window **[visible, 80 %]** - visible
- storage: tall handleless uppers to the ceiling, lit arched niche shelves **[visible, 85 %]** - visible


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
