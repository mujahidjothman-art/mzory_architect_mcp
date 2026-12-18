# Design DNA - k08_taupe_island_brass_pendants

- **Project:** kitchens  
- **Image:** `design_refs/kitchens/k08_taupe_island_brass_pendants.jpg` (1199×1312 px)  
- **Space:** kitchen (straight + island)  
- **Source:** Pinterest / social media (user supplied); render  
- **Data:** [k08_taupe_island_brass_pendants.json](k08_taupe_island_brass_pendants.json) (schema `mzory.design_analysis/0.1-draft`)

> Tags: **[visible]** seen in the image · **[inferred]** professional inference from evidence in the image · **[assumed]** not visible, from a professional standard (source given). Percentages are confidence.


## 0. Scale and room size (basis of every dimension)
- Method: worktop height as reference
- Reference: element: worktop height; assumed_mm: 900 **[inferred, 60 %]** - front edge of the counter above the plinth
- Warning: one-point perspective; depths ±20 %
- length mm: 5000 **[inferred, 45 %]** - straight run ≈4.5 m
- width mm: 4200 **[inferred, 45 %]** - straight run ≈4.5 m
- ceiling height mm: 3000 **[inferred, 50 %]** - wall units run to the ceiling


## 1. Style and concept
- **Style:** modern taupe handleless kitchen with waterfall marble **[inferred, 85 %]** - taupe, Pietra grey, brass
- **Style key:** `modern_taupe_handleless`
- **Concept:** one long handleless taupe run, a waterfall marble island under a floating lit raft with three brass pendants **[inferred, 85 %]** - visible
- **Why it works:**
  - monochrome taupe/grey with brass as the only accent **[visible, 85 %]** - visible
  - raft and plinth light make volumes float **[visible, 90 %]** - visible
  - waterfall marble gives weight to the island **[visible, 85 %]** - visible


## 2. Colours and materials (60-30-10)
| Role | Colour | Sampled HEX | Material HEX | Share | Material | Finish | Tag |
|---|---|---|---|---|---|---|---|
| primary | taupe fronts | `#98785F` | `#A69A8C` | 55 % | super-matt laminate/lacquer | matt | visible 75 % |
| secondary | grey Pietra marble | `#8B705C` | `#8C8682` | 25 % | Pietra grey marble/porcelain | polished | visible 80 % |
| secondary | white quartz top | `#E3CBAC` | `#ECEAE6` | 10 % | quartz | polished | visible 70 % |
| accent | brushed brass | `#C5A994` | `#B08D57` | 10 % | brushed brass pendants | satin | visible 80 % |

hex_sampled = average of real pixels (includes the render light); hex_material = probable material colour in daylight [inferred].

**Dominant colours measured on the pixels [visible]:** `#C5A994` 15.6 %, `#98785F` 13.7 %, `#8B705C` 13.6 %, `#7D5F45` 13 %, `#B7967C` 12.6 %, `#A38975` 12.1 %, `#523B25` 9.8 %, `#E3CBAC` 9.7 %

**Materials:**
- surface: floor; material: polished grey marble 600×1200 **[visible, 75 %]** - veining


## 3. Furniture - design
| Piece | Count | Style | Size (mm) | Details | Materials |
|---|---|---|---|---|---|
| cylinder pendants | 3 | brass tube | d: 70; h: 400; drop_mm: 800 **[inferred, 50 %]** - relative | brushed brass **[visible, 75 %]** - visible in the image | brass **[inferred, 55 %]** - colour and texture in the image |


## 4. Furniture - construction
_fabrication is not visible in a render: [inferred]/[assumed]_

**kitchen cabinets**
- carcass: 18 mm moisture-resistant MDF/chipboard (V313), 8 mm back in a groove, 100-150 mm plinth on adjustable legs **[assumed, 55 %]** - EN 14749 practice
- fronts: super-matt laminate, gola black **[inferred, 55 %]** - front finish in the image
- hardware: concealed soft-close hinges, full-extension drawer runners (e.g. Blum/Hettich), 2-3 mm front gaps **[assumed, 50 %]** - standard
- worktop: marble 20 mm, mitred waterfall **[inferred, 50 %]** - edge thickness and veining in the image
- sequence: survey → shop drawings → carcasses → install & level → worktop template → worktop → fronts & adjust → appliances → LED

**gypsum ceiling**
- frame: 12.5 mm gypsum board on galvanised C/U channels at 400-600 mm, hangers at ≤1200 mm; floating raft 150 mm with cove **[assumed, 55 %]** - EN 13964 / manufacturer systems (Knauf, Gyproc)
- sequence: levels & setting out → hangers → main/cross channels → board → LED profiles → joint tape → paint


## 5. Furniture layout (vs. Neufert)
n/a


## 6. Lighting
- **general:** cove of the floating raft **[visible, 85 %]** - visible
- **task:** 3 brass pendants over the island, under-cabinet LED **[visible, 90 %]** - visible
- **accent:** shelf LED, plinth LED **[visible, 85 %]** - visible
- **decorative:** brass pendants **[visible, 85 %]** - visible
- **CCT:** 2700 **[inferred, 70 %]** - warm K

**Lumen method** (`lighting_lumen_method`, assumed): target **300.0 lx** (lighting_targets / CIBSE-SLL Code for Lighting 2022; EN 12464-1:2021 covers workplaces, residential values are design recommendations).  
Room 5000×4200 mm, ceiling 3000 mm, work plane 900 mm, reflectance medium, MF 0.8.  
K = 1.087, UF = 0.473 → required **16649 lm** → **20** × 900 lm downlights (4 x 5), achieved 324.3 lx, 8.57 W/m².


## 7. Ceilings
- Levels: name: perimeter dropped ceiling / raft; drop_mm: 150; finish: gypsum board, matt white **[inferred, 50 %]** - floating rectangular raft with cove over the island
- Details: floating rectangular raft with cove over the island **[visible, 75 %]** - visible glow
- Cornices: none (shadow gaps / coves) **[visible, 70 %]** - clean edges


## 8. Kitchen
- Layout: straight run + island (sink assumed on the island, not visible) **[inferred, 50 %]** - sink not visible
- Work triangle (`kitchen_work_triangle`, positions estimated **[inferred 40 %]**): sink-hob 1942 mm, hob-fridge 2309 mm, fridge-sink 2550 mm, total 6800 mm → OK
  - Triangle leg sink_cooktop: 1942 (1219-2743 mm (4-9 ft)) ✓
  - Triangle leg cooktop_fridge: 2309 (1219-2743 mm (4-9 ft)) ✓
  - Triangle leg fridge_sink: 2550 (1219-2743 mm (4-9 ft)) ✓
  - Triangle total: 6800 (<= 7925 mm (26 ft)) ✓
  - Work aisle (one cook): 1100 (>= 1067 mm) ✓
  - Island/peninsula intersects a leg: no (no leg cut by more than 12 in (305 mm)) ✓
  - _positions estimated from the image (plan not visible); NKBA Kitchen Planning Guidelines 2012+_
- worktop height mm: 900 **[assumed, 60 %]** - NKBA: 36 in (914 mm) standard; EN 1116: 850-950
- base depth mm: 600 **[assumed, 65 %]** - EN 1116 / common practice
- wall unit depth mm: 350 **[assumed, 60 %]** - common practice
- wall unit bottom mm: 1450 **[assumed, 50 %]** - NKBA: 15-18 in (380-460 mm) above the worktop
- plinth mm: 100 **[assumed, 50 %]** - 100-150 mm
- island mm: l: 2600; w: 1000; h: 900 **[inferred, 50 %]** - relative
- materials: taupe handleless with black gola lines, waterfall marble island **[visible, 85 %]** - visible
- appliances: gas hob; integrated fridge/oven assumed in tall units **[assumed, 40 %]** - not visible
- storage: tall lit open shelving unit, lit niche in the uppers **[visible, 85 %]** - visible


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
