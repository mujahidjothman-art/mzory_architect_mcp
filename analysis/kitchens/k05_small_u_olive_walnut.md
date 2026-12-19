# Design DNA - k05_small_u_olive_walnut

- **Project:** kitchens  
- **Image:** `design_refs/kitchens/k05_small_u_olive_walnut.jpg` (1000×1500 px)  
- **Space:** small kitchen (U)  
- **Source:** Pinterest / social media (user supplied); render  
- **Data:** [k05_small_u_olive_walnut.json](k05_small_u_olive_walnut.json) (schema `mzory.design_analysis/0.1-draft`)

> Tags: **[visible]** seen in the image · **[inferred]** professional inference from evidence in the image · **[assumed]** not visible, from a professional standard (source given). Percentages are confidence.


## 0. Scale and room size (basis of every dimension)
- Method: worktop height as reference
- Reference: element: worktop height; assumed_mm: 900 **[inferred, 60 %]** - front edge of the counter above the plinth
- Warning: one-point perspective; depths ±20 %
- length mm: 3600 **[inferred, 45 %]** - narrow U, 3 base units across
- width mm: 2400 **[inferred, 45 %]** - narrow U, 3 base units across
- ceiling height mm: 2800 **[inferred, 50 %]** - wall units run to the ceiling


## 1. Style and concept
- **Style:** warm modern / Japandi small kitchen **[inferred, 80 %]** - olive, walnut, terrazzo curve
- **Style key:** `japandi_olive_walnut_kitchen`
- **Concept:** olive base units, light taupe uppers and a walnut tall wall with an integrated black fridge; a curved terrazzo end with lit niches **[inferred, 80 %]** - visible
- **Why it works:**
  - three-tone vertical layering (olive / taupe / walnut) **[visible, 85 %]** - visible
  - curves soften a narrow room **[visible, 80 %]** - visible
  - lit open niches break the walnut wall **[visible, 85 %]** - visible


## 2. Colours and materials (60-30-10)
| Role | Colour | Sampled HEX | Material HEX | Share | Material | Finish | Tag |
|---|---|---|---|---|---|---|---|
| primary | walnut | `#6F4B2C` | `#6E4A2E` | 35 % | walnut veneer | satin | visible 80 % |
| secondary | olive green | `#3D3425` | `#4F5639` | 25 % | matt lacquer | matt | visible 75 % |
| secondary | taupe uppers / cream tiles | `#BC9F7F` | `#C8BBA9` | 25 % | matt lacquer, vertical zellige-type tiles | matt / gloss | visible 75 % |
| accent | terrazzo & black | `#261B0D` | `#BDB2A3` | 15 % | terrazzo worktop, black tap/fridge | honed | visible 75 % |

hex_sampled = average of real pixels (includes the render light); hex_material = probable material colour in daylight [inferred].

**Dominant colours measured on the pixels [visible]:** `#A47F5E` 18.8 %, `#6F4B2C` 14.4 %, `#3D3425` 13.7 %, `#261B0D` 11.8 %, `#7B5D3F` 11.2 %, `#5D3A1C` 10.8 %, `#9A6E46` 10.4 %, `#BC9F7F` 8.9 %

**Materials:**
- surface: floor; material: large beige stone tiles 600×600 **[visible, 70 %]** - grid


## 3. Furniture - design
n/a (no furniture in the image)


## 4. Furniture - construction
_fabrication is not visible in a render: [inferred]/[assumed]_

**kitchen cabinets**
- carcass: 18 mm moisture-resistant MDF/chipboard (V313), 8 mm back in a groove, 100-150 mm plinth on adjustable legs **[assumed, 55 %]** - EN 14749 practice
- fronts: lacquer + walnut veneer, handleless **[inferred, 55 %]** - front finish in the image
- hardware: concealed soft-close hinges, full-extension drawer runners (e.g. Blum/Hettich), 2-3 mm front gaps **[assumed, 50 %]** - standard
- worktop: terrazzo 20 mm with bull-nose curve **[inferred, 50 %]** - edge thickness and veining in the image
- sequence: survey → shop drawings → carcasses → install & level → worktop template → worktop → fronts & adjust → appliances → LED

**gypsum ceiling**
- frame: 12.5 mm gypsum board on galvanised C/U channels at 400-600 mm, hangers at ≤1200 mm; flat **[assumed, 55 %]** - EN 13964 / manufacturer systems (Knauf, Gyproc)
- sequence: levels & setting out → hangers → main/cross channels → board → LED profiles → joint tape → paint


## 5. Furniture layout (vs. Neufert)
n/a


## 6. Lighting
- **general:** downlights **[visible, 80 %]** - visible
- **task:** under-cabinet LED **[visible, 85 %]** - visible
- **accent:** LED in open niches **[visible, 85 %]** - visible
- **decorative:** none
- **CCT:** 2700 **[inferred, 65 %]** - warm K

**Lumen method** (`lighting_lumen_method`, assumed): target **300.0 lx** (lighting_targets / CIBSE-SLL Code for Lighting 2022; EN 12464-1:2021 covers workplaces, residential values are design recommendations).  
Room 3600×2400 mm, ceiling 2800 mm, work plane 900 mm, reflectance medium, MF 0.8.  
K = 0.758, UF = 0.401 → required **8080 lm** → **9** × 900 lm downlights (3 x 3), achieved 300.5 lx, 9.38 W/m².


## 7. Ceilings
- Levels: name: perimeter dropped ceiling / raft; drop_mm: 0; finish: gypsum board, matt white **[inferred, 50 %]** - flat ceiling with downlights
- Details: flat ceiling with downlights **[visible, 75 %]** - visible glow
- Cornices: none (shadow gaps / coves) **[visible, 70 %]** - clean edges


## 8. Kitchen
- Layout: U-shape, aisle ≈1.1 m; sink under the window, hob on the back wall, fridge in the walnut wall **[visible, 80 %]** - visible
- Work triangle (`kitchen_work_triangle`, positions estimated **[inferred 40 %]**): sink-hob 1221 mm, hob-fridge 943 mm, fridge-sink 1217 mm, total 3381 mm → outside NKBA limits
  - Triangle leg sink_cooktop: 1221 (1219-2743 mm (4-9 ft)) ✓
  - Triangle leg cooktop_fridge: 943 (1219-2743 mm (4-9 ft)) ✗
  - Triangle leg fridge_sink: 1217 (1219-2743 mm (4-9 ft)) ✗
  - Triangle total: 3381 (<= 7925 mm (26 ft)) ✓
  - Work aisle (one cook): 1100 (>= 1067 mm) ✓
  - Island/peninsula intersects a leg: no (no leg cut by more than 12 in (305 mm)) ✓
  - _positions estimated from the image (plan not visible); NKBA Kitchen Planning Guidelines 2012+_
- worktop height mm: 900 **[assumed, 60 %]** - NKBA: 36 in (914 mm) standard; EN 1116: 850-950
- base depth mm: 600 **[assumed, 65 %]** - EN 1116 / common practice
- wall unit depth mm: 350 **[assumed, 60 %]** - common practice
- wall unit bottom mm: 1450 **[assumed, 50 %]** - NKBA: 15-18 in (380-460 mm) above the worktop
- plinth mm: 100 **[assumed, 50 %]** - 100-150 mm
- aisle mm: 1100 **[inferred, 45 %]** - NKBA Guideline 6: ≥1067 (one cook)
- materials: olive matt bases, taupe uppers, walnut tall units, terrazzo worktop with curved end **[visible, 80 %]** - visible
- appliances: integrated black French-door fridge, gas hob, slim hood, black tap **[visible, 80 %]** - visible
- storage: walnut tall pantry, lit open niches, curved terrazzo end niches **[visible, 85 %]** - visible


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
