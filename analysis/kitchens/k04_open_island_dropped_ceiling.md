# Design DNA - k04_open_island_dropped_ceiling

- **Project:** kitchens  
- **Image:** `design_refs/kitchens/k04_open_island_dropped_ceiling.jpg` (1024×1024 px)  
- **Space:** kitchen (open, island)  
- **Source:** Pinterest / social media (user supplied); render  
- **Data:** [k04_open_island_dropped_ceiling.json](k04_open_island_dropped_ceiling.json) (schema `mzory.design_analysis/0.1-draft`)

> Tags: **[visible]** seen in the image · **[inferred]** professional inference from evidence in the image · **[assumed]** not visible, from a professional standard (source given). Percentages are confidence.


## 0. Scale and room size (basis of every dimension)
- Method: worktop height as reference
- Reference: element: worktop height; assumed_mm: 900 **[inferred, 60 %]** - front edge of the counter above the plinth
- Warning: one-point perspective; depths ±20 %
- length mm: 6000 **[inferred, 45 %]** - large open plan
- width mm: 5000 **[inferred, 45 %]** - large open plan
- ceiling height mm: 3200 **[inferred, 50 %]** - wall units run to the ceiling


## 1. Style and concept
- **Style:** contemporary grey luxury kitchen **[inferred, 80 %]** - grey lacquer, dark wood, lit display
- **Style key:** `modern_grey_wood_kitchen`
- **Concept:** grey and dark-wood island under a dropped square raft with cove; linear pendant; lit glass display **[inferred, 80 %]** - visible
- **Why it works:**
  - ceiling raft frames the island **[visible, 85 %]** - visible
  - dark fluted wood end panel vs. light grey **[visible, 85 %]** - visible
  - plinth LED makes the island float **[visible, 85 %]** - visible


## 2. Colours and materials (60-30-10)
| Role | Colour | Sampled HEX | Material HEX | Share | Material | Finish | Tag |
|---|---|---|---|---|---|---|---|
| primary | light grey fronts | `#B6A797` | `#C9C6C0` | 50 % | matt lacquer | matt | visible 70 % |
| secondary | dark smoked oak | `#362A20` | `#3D2F25` | 20 % | smoked oak veneer, fluted | satin | visible 80 % |
| secondary | grey porcelain floor + marble inlay | `#A19587` | `#B8B2AA` | 25 % | 600×1200 porcelain, marble rug inlay | polished | visible 75 % |
| accent | warm LED | `#D4C4B1` | `-` | 5 % | 3000 K | - | visible 80 % |

hex_sampled = average of real pixels (includes the render light); hex_material = probable material colour in daylight [inferred].

**Dominant colours measured on the pixels [visible]:** `#B6A797` 14.7 %, `#362A20` 13.8 %, `#AB9A87` 13.5 %, `#897A69` 13.1 %, `#9B8975` 12.9 %, `#A19587` 12.4 %, `#D4C4B1` 10.4 %, `#615445` 9.2 %

**Materials:**
- surface: display tower; material: bronze glass shelves with LED **[visible, 75 %]** - visible


## 3. Furniture - design
n/a (no furniture in the image)


## 4. Furniture - construction
_fabrication is not visible in a render: [inferred]/[assumed]_

**kitchen cabinets**
- carcass: 18 mm moisture-resistant MDF/chipboard (V313), 8 mm back in a groove, 100-150 mm plinth on adjustable legs **[assumed, 55 %]** - EN 14749 practice
- fronts: lacquer + smoked oak veneer, push-to-open **[inferred, 55 %]** - front finish in the image
- hardware: concealed soft-close hinges, full-extension drawer runners (e.g. Blum/Hettich), 2-3 mm front gaps **[assumed, 50 %]** - standard
- worktop: 20 mm quartz **[inferred, 50 %]** - edge thickness and veining in the image
- sequence: survey → shop drawings → carcasses → install & level → worktop template → worktop → fronts & adjust → appliances → LED

**gypsum ceiling**
- frame: 12.5 mm gypsum board on galvanised C/U channels at 400-600 mm, hangers at ≤1200 mm; raft 200 mm with cove **[assumed, 55 %]** - EN 13964 / manufacturer systems (Knauf, Gyproc)
- sequence: levels & setting out → hangers → main/cross channels → board → LED profiles → joint tape → paint


## 5. Furniture layout (vs. Neufert)
n/a


## 6. Lighting
- **general:** downlights + cove of the raft + linear slots **[visible, 85 %]** - visible
- **task:** linear pendant over the island, under-cabinet LED **[visible, 85 %]** - visible
- **accent:** display tower LED, plinth LED **[visible, 85 %]** - visible
- **decorative:** linear pendant **[visible, 80 %]** - visible
- **CCT:** 3000 **[inferred, 60 %]** - warm-neutral K

**Lumen method** (`lighting_lumen_method`, assumed): target **300.0 lx** (lighting_targets / CIBSE-SLL Code for Lighting 2022; EN 12464-1:2021 covers workplaces, residential values are design recommendations).  
Room 6000×5000 mm, ceiling 3200 mm, work plane 900 mm, reflectance medium, MF 0.8.  
K = 1.186, UF = 0.49 → required **22959 lm** → **26** × 900 lm downlights (2 x 13), achieved 305.9 lx, 7.8 W/m².


## 7. Ceilings
- Levels: name: perimeter dropped ceiling / raft; drop_mm: 200; finish: gypsum board, matt white **[inferred, 50 %]** - square dropped raft with cove over the island; linear light slots
- Details: square dropped raft with cove over the island; linear light slots **[visible, 75 %]** - visible glow
- Cornices: none (shadow gaps / coves) **[visible, 70 %]** - clean edges


## 8. Kitchen
- Layout: island with hob; back run with sink; tall oven/fridge wall left **[visible, 70 %]** - visible
- Work triangle (`kitchen_work_triangle`, positions estimated **[inferred 40 %]**): sink-hob 1868 mm, hob-fridge 2474 mm, fridge-sink 2247 mm, total 6589 mm → OK
  - Triangle leg sink_cooktop: 1868 (1219-2743 mm (4-9 ft)) ✓
  - Triangle leg cooktop_fridge: 2474 (1219-2743 mm (4-9 ft)) ✓
  - Triangle leg fridge_sink: 2247 (1219-2743 mm (4-9 ft)) ✓
  - Triangle total: 6589 (<= 7925 mm (26 ft)) ✓
  - Work aisle (one cook): 1200 (>= 1067 mm) ✓
  - Island/peninsula intersects a leg: no (no leg cut by more than 12 in (305 mm)) ✓
  - _positions estimated from the image (plan not visible); NKBA Kitchen Planning Guidelines 2012+_
- worktop height mm: 900 **[assumed, 60 %]** - NKBA: 36 in (914 mm) standard; EN 1116: 850-950
- base depth mm: 600 **[assumed, 65 %]** - EN 1116 / common practice
- wall unit depth mm: 350 **[assumed, 60 %]** - common practice
- wall unit bottom mm: 1450 **[assumed, 50 %]** - NKBA: 15-18 in (380-460 mm) above the worktop
- plinth mm: 100 **[assumed, 50 %]** - 100-150 mm
- island mm: l: 2800; w: 1200; h: 900 **[inferred, 50 %]** - raft size
- materials: grey matt fronts, light quartz tops, smoked oak fluting **[visible, 75 %]** - visible
- appliances: 2 built-in ovens, induction hob on the island, integrated fridge assumed **[inferred, 50 %]** - fridge not visible
- storage: tall units, glass display tower, island drawers **[visible, 80 %]** - visible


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
