# Design DNA - k02_sage_island_curved_shelves

- **Project:** kitchens  
- **Image:** `design_refs/kitchens/k02_sage_island_curved_shelves.jpg` (736×589 px)  
- **Space:** kitchen (L + island)  
- **Source:** Pinterest / social media (user supplied); render  
- **Data:** [k02_sage_island_curved_shelves.json](k02_sage_island_curved_shelves.json) (schema `mzory.design_analysis/0.1-draft`)

> Tags: **[visible]** seen in the image · **[inferred]** professional inference from evidence in the image · **[assumed]** not visible, from a professional standard (source given). Percentages are confidence.


## 0. Scale and room size (basis of every dimension)
- Method: worktop height as reference
- Reference: element: worktop height; assumed_mm: 900 **[inferred, 60 %]** - front edge of the counter above the plinth
- Warning: one-point perspective; depths ±20 %
- length mm: 4800 **[inferred, 45 %]** - island + 3 runs
- width mm: 4200 **[inferred, 45 %]** - island + 3 runs
- ceiling height mm: 3000 **[inferred, 50 %]** - wall units run to the ceiling


## 1. Style and concept
- **Style:** modern sage & marble kitchen **[inferred, 85 %]** - sage fronts, fluted island, curved niches
- **Style key:** `modern_sage_kitchen`
- **Concept:** sage green fronts and a fluted island with curved lit niches; black glass cabinets and marble splash frame the hood **[inferred, 80 %]** - visible
- **Why it works:**
  - sage + white marble + walnut is a soft, natural palette **[visible, 85 %]** - visible
  - the curved island niches echo the globe pendants **[visible, 80 %]** - visible
  - symmetry around the hood with two lit glass cabinets **[visible, 85 %]** - visible


## 2. Colours and materials (60-30-10)
| Role | Colour | Sampled HEX | Material HEX | Share | Material | Finish | Tag |
|---|---|---|---|---|---|---|---|
| primary | sage green fronts | `#7F6B5A` | `#8A9A80` | 45 % | matt lacquer / Fenix | matt | inferred 60 % |
| secondary | white marble | `#C7B099` | `#ECE7E1` | 25 % | Calacatta-type marble/quartz | polished | visible 75 % |
| secondary | walnut | `#705237` | `#7A5636` | 15 % | walnut veneer | satin | visible 75 % |
| accent | black glass & appliances | `#20170F` | `#1E1E1E` | 15 % | black glass, black steel | gloss | visible 80 % |

hex_sampled = average of real pixels (includes the render light); hex_material = probable material colour in daylight [inferred].

**Dominant colours measured on the pixels [visible]:** `#A28D7B` 17.1 %, `#7F6B5A` 13 %, `#43301F` 12.8 %, `#4F4736` 12.5 %, `#20170F` 11.9 %, `#705237` 11.4 %, `#967B64` 10.9 %, `#C7B099` 10.4 %

**Materials:**
- surface: floor; material: polished light marble/porcelain 600×1200 **[visible, 75 %]** - reflections


## 3. Furniture - design
| Piece | Count | Style | Size (mm) | Details | Materials |
|---|---|---|---|---|---|
| globe pendants | 2 | glass globe on black rod | d: 200; drop_mm: 900 **[inferred, 50 %]** - relative to island | warm filament globes **[visible, 75 %]** - visible in the image | glass, black metal **[inferred, 55 %]** - colour and texture in the image |


## 4. Furniture - construction
_fabrication is not visible in a render: [inferred]/[assumed]_

**kitchen cabinets**
- carcass: 18 mm moisture-resistant MDF/chipboard (V313), 8 mm back in a groove, 100-150 mm plinth on adjustable legs **[assumed, 55 %]** - EN 14749 practice
- fronts: matt lacquer MDF, integrated handles **[inferred, 55 %]** - front finish in the image
- hardware: concealed soft-close hinges, full-extension drawer runners (e.g. Blum/Hettich), 2-3 mm front gaps **[assumed, 50 %]** - standard
- worktop: 20 mm marble/quartz **[inferred, 50 %]** - edge thickness and veining in the image
- sequence: survey → shop drawings → carcasses → install & level → worktop template → worktop → fronts & adjust → appliances → LED

**gypsum ceiling**
- frame: 12.5 mm gypsum board on galvanised C/U channels at 400-600 mm, hangers at ≤1200 mm; perimeter raft with cove **[assumed, 55 %]** - EN 13964 / manufacturer systems (Knauf, Gyproc)
- sequence: levels & setting out → hangers → main/cross channels → board → LED profiles → joint tape → paint


## 5. Furniture layout (vs. Neufert)
n/a


## 6. Lighting
- **general:** downlights + perimeter cove **[visible, 80 %]** - visible
- **task:** under-cabinet LED **[visible, 80 %]** - visible
- **accent:** LED in niches and shelves **[visible, 85 %]** - visible
- **decorative:** 2 globe pendants over the island **[visible, 90 %]** - visible
- **CCT:** 2700-3000 **[inferred, 65 %]** - warm K

**Lumen method** (`lighting_lumen_method`, assumed): target **300.0 lx** (lighting_targets / CIBSE-SLL Code for Lighting 2022; EN 12464-1:2021 covers workplaces, residential values are design recommendations).  
Room 4800×4200 mm, ceiling 3000 mm, work plane 900 mm, reflectance medium, MF 0.8.  
K = 1.067, UF = 0.469 → required **16119 lm** → **18** × 900 lm downlights (3 x 6), achieved 301.7 lx, 8.04 W/m².


## 7. Ceilings
- Levels: name: perimeter dropped ceiling / raft; drop_mm: 150; finish: gypsum board, matt white **[inferred, 50 %]** - dropped perimeter with cove light, downlights
- Details: dropped perimeter with cove light, downlights **[visible, 75 %]** - visible glow
- Cornices: none (shadow gaps / coves) **[visible, 70 %]** - clean edges


## 8. Kitchen
- Layout: L/U with island; sink under the right window, hob on the back wall, fridge left **[visible, 75 %]** - visible
- Work triangle (`kitchen_work_triangle`, positions estimated **[inferred 40 %]**): sink-hob 1697 mm, hob-fridge 2059 mm, fridge-sink 3007 mm, total 6763 mm → outside NKBA limits
  - Triangle leg sink_cooktop: 1697 (1219-2743 mm (4-9 ft)) ✓
  - Triangle leg cooktop_fridge: 2059 (1219-2743 mm (4-9 ft)) ✓
  - Triangle leg fridge_sink: 3007 (1219-2743 mm (4-9 ft)) ✗
  - Triangle total: 6763 (<= 7925 mm (26 ft)) ✓
  - Work aisle (one cook): 1100 (>= 1067 mm) ✓
  - Island/peninsula intersects a leg: no (no leg cut by more than 12 in (305 mm)) ✓
  - _positions estimated from the image (plan not visible); NKBA Kitchen Planning Guidelines 2012+_
- worktop height mm: 900 **[assumed, 60 %]** - NKBA: 36 in (914 mm) standard; EN 1116: 850-950
- base depth mm: 600 **[assumed, 65 %]** - EN 1116 / common practice
- wall unit depth mm: 350 **[assumed, 60 %]** - common practice
- wall unit bottom mm: 1450 **[assumed, 50 %]** - NKBA: 15-18 in (380-460 mm) above the worktop
- plinth mm: 100 **[assumed, 50 %]** - 100-150 mm
- island mm: l: 2400; w: 1000; h: 900 **[inferred, 50 %]** - relative to the hob run
- materials: sage matt fronts, marble worktop and splash, walnut shelving **[visible, 75 %]** - visible
- appliances: black French-door fridge, stacked ovens, gas hob, black hood, undermount sink **[visible, 80 %]** - visible
- storage: tall walnut open shelving lit, glass display cabinets, island with curved open niches **[visible, 85 %]** - visible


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
