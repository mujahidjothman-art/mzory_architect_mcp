# Design DNA - k06_arched_open_plan

- **Project:** kitchens  
- **Image:** `design_refs/kitchens/k06_arched_open_plan.jpg` (736×1307 px)  
- **Space:** open-plan kitchen + living + dining  
- **Source:** Pinterest / social media (user supplied); render  
- **Data:** [k06_arched_open_plan.json](k06_arched_open_plan.json) (schema `mzory.design_analysis/0.1-draft`)

> Tags: **[visible]** seen in the image · **[inferred]** professional inference from evidence in the image · **[assumed]** not visible, from a professional standard (source given). Percentages are confidence.


## 0. Scale and room size (basis of every dimension)
- Method: worktop height as reference
- Reference: element: worktop height; assumed_mm: 900 **[inferred, 60 %]** - front edge of the counter above the plinth
- Warning: one-point perspective; depths ±20 %
- length mm: 4000 **[inferred, 45 %]** - kitchen zone behind the arch
- width mm: 3500 **[inferred, 45 %]** - kitchen zone behind the arch
- ceiling height mm: 3000 **[inferred, 50 %]** - wall units run to the ceiling


## 1. Style and concept
- **Style:** soft modern (arches + warm wood) **[inferred, 85 %]** - lit arches, curved peninsula
- **Style key:** `soft_modern_arches`
- **Concept:** the kitchen is framed by a big lit arch; a curved peninsula with stools links it to the living room **[inferred, 85 %]** - visible
- **Why it works:**
  - arches as frames and light lines **[visible, 90 %]** - visible
  - all-curved language: arches, peninsula, round table **[visible, 85 %]** - visible
  - warm monochrome beige + walnut **[visible, 85 %]** - visible


## 2. Colours and materials (60-30-10)
| Role | Colour | Sampled HEX | Material HEX | Share | Material | Finish | Tag |
|---|---|---|---|---|---|---|---|
| primary | warm beige plaster & floor | `#C49975` | `#E5D6C3` | 60 % | matt plaster, polished porcelain | matt | visible 75 % |
| secondary | walnut | `#7E5332` | `#7A5636` | 20 % | walnut veneer, fluted column | satin | visible 80 % |
| secondary | white fronts | `#DCB791` | `#EDE8E2` | 15 % | white matt lacquer | matt | visible 70 % |
| accent | black / brass | `#4A270F` | `#1E1E1E` | 5 % | black stool legs, brass foot rings | satin | visible 70 % |

hex_sampled = average of real pixels (includes the render light); hex_material = probable material colour in daylight [inferred].

**Dominant colours measured on the pixels [visible]:** `#C49975` 18.1 %, `#AF8564` 16 %, `#996F4F` 12.7 %, `#AD7B52` 11.8 %, `#4A270F` 11.7 %, `#7E5332` 11.4 %, `#BD8C63` 9.3 %, `#DCB791` 8.9 %

**Materials:**
- surface: arches; material: gypsum board on curved studs with recessed LED channel **[inferred, 60 %]** - lit edge line


## 3. Furniture - design
| Piece | Count | Style | Size (mm) | Details | Materials |
|---|---|---|---|---|---|
| counter stools | 2 | quilted upholstered counter stools on black/brass frame | seat_h: 650; w: 450; d: 480 **[assumed, 50 %]** - NKBA: counter 900 mm -> seat 600-650 mm; 610 mm (24 in) width per seat | quilted upholstered counter stools on black/brass frame **[visible, 75 %]** - visible in the image | quilted beige fabric, black metal **[inferred, 55 %]** - colour and texture in the image |
| sectional sofa | 1 | low modern | w: 2800; d: 950; h: 780 **[assumed, 40 %]** - partly visible | beige fabric, knit cushions **[visible, 75 %]** - visible in the image | boucle/fabric **[inferred, 55 %]** - colour and texture in the image |
| round coffee table | 1 | marble top on fluted wood drum | d: 900; h: 400 **[assumed, 45 %]** - proportion | fluted walnut base **[visible, 75 %]** - visible in the image | marble, walnut **[inferred, 55 %]** - colour and texture in the image |


## 4. Furniture - construction
_fabrication is not visible in a render: [inferred]/[assumed]_

**kitchen cabinets**
- carcass: 18 mm moisture-resistant MDF/chipboard (V313), 8 mm back in a groove, 100-150 mm plinth on adjustable legs **[assumed, 55 %]** - EN 14749 practice
- fronts: lacquer + walnut veneer **[inferred, 55 %]** - front finish in the image
- hardware: concealed soft-close hinges, full-extension drawer runners (e.g. Blum/Hettich), 2-3 mm front gaps **[assumed, 50 %]** - standard
- worktop: 20 mm quartz, curved **[inferred, 50 %]** - edge thickness and veining in the image
- sequence: survey → shop drawings → carcasses → install & level → worktop template → worktop → fronts & adjust → appliances → LED

**gypsum ceiling**
- frame: 12.5 mm gypsum board on galvanised C/U channels at 400-600 mm, hangers at ≤1200 mm; arched portals 100 mm deep with LED channel **[assumed, 55 %]** - EN 13964 / manufacturer systems (Knauf, Gyproc)
- sequence: levels & setting out → hangers → main/cross channels → board → LED profiles → joint tape → paint


## 5. Furniture layout (vs. Neufert)
n/a


## 6. Lighting
- **general:** linear LED coves in the ceiling + downlights **[visible, 85 %]** - visible
- **task:** under-cabinet LED **[visible, 80 %]** - visible
- **accent:** LED in arches, niches, peninsula base **[visible, 90 %]** - visible
- **decorative:** globe linear pendant over dining **[visible, 80 %]** - visible
- **CCT:** 2700 **[inferred, 70 %]** - warm K

**Lumen method** (`lighting_lumen_method`, assumed): target **300.0 lx** (lighting_targets / CIBSE-SLL Code for Lighting 2022; EN 12464-1:2021 covers workplaces, residential values are design recommendations).  
Room 4000×3500 mm, ceiling 3000 mm, work plane 900 mm, reflectance medium, MF 0.8.  
K = 0.889, UF = 0.433 → required **12125 lm** → **14** × 900 lm downlights (2 x 7), achieved 311.9 lx, 9.0 W/m².


## 7. Ceilings
- Levels: name: perimeter dropped ceiling / raft; drop_mm: 150; finish: gypsum board, matt white **[inferred, 50 %]** - linear cove slots, arched gypsum portals with edge LED
- Details: linear cove slots, arched gypsum portals with edge LED **[visible, 75 %]** - visible glow
- Cornices: none (shadow gaps / coves) **[visible, 70 %]** - clean edges


## 8. Kitchen
- Layout: straight run + L corner, curved peninsula with seating **[visible, 75 %]** - visible
- Work triangle (`kitchen_work_triangle`, positions estimated **[inferred 40 %]**): sink-hob 1562 mm, hob-fridge 985 mm, fridge-sink 2062 mm, total 4608 mm → outside NKBA limits
  - Triangle leg sink_cooktop: 1562 (1219-2743 mm (4-9 ft)) ✓
  - Triangle leg cooktop_fridge: 985 (1219-2743 mm (4-9 ft)) ✗
  - Triangle leg fridge_sink: 2062 (1219-2743 mm (4-9 ft)) ✓
  - Triangle total: 4608 (<= 7925 mm (26 ft)) ✓
  - Work aisle (one cook): 1100 (>= 1067 mm) ✓
  - Island/peninsula intersects a leg: no (no leg cut by more than 12 in (305 mm)) ✓
  - _positions estimated from the image (plan not visible); NKBA Kitchen Planning Guidelines 2012+_
- worktop height mm: 900 **[assumed, 60 %]** - NKBA: 36 in (914 mm) standard; EN 1116: 850-950
- base depth mm: 600 **[assumed, 65 %]** - EN 1116 / common practice
- wall unit depth mm: 350 **[assumed, 60 %]** - common practice
- wall unit bottom mm: 1450 **[assumed, 50 %]** - NKBA: 15-18 in (380-460 mm) above the worktop
- plinth mm: 100 **[assumed, 50 %]** - 100-150 mm
- peninsula mm: l: 2000; w: 700; h: 900; radius: 500 **[inferred, 45 %]** - curved end
- materials: white matt uppers, walnut lowers, cream quartz top **[visible, 75 %]** - visible
- appliances: black fridge, built-in oven, gas hob, black hood **[visible, 80 %]** - visible
- storage: lit side shelves, fluted column with lit niches **[visible, 85 %]** - visible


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
