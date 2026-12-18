# Design DNA - k01_u_beige_glass_cabinets

- **Project:** kitchens  
- **Image:** `design_refs/kitchens/k01_u_beige_glass_cabinets.jpg` (736×589 px)  
- **Space:** kitchen (U + peninsula)  
- **Source:** Pinterest / social media (user supplied); render  
- **Data:** [k01_u_beige_glass_cabinets.json](k01_u_beige_glass_cabinets.json) (schema `mzory.design_analysis/0.1-draft`)

> Tags: **[visible]** seen in the image · **[inferred]** professional inference from evidence in the image · **[assumed]** not visible, from a professional standard (source given). Percentages are confidence.


## 0. Scale and room size (basis of every dimension)
- Method: worktop height as reference
- Reference: element: worktop height; assumed_mm: 900 **[inferred, 60 %]** - front edge of the counter above the plinth
- Warning: one-point perspective; depths ±20 %
- length mm: 4000 **[inferred, 45 %]** - ≈7 base units across the back
- width mm: 3600 **[inferred, 45 %]** - ≈7 base units across the back
- ceiling height mm: 3000 **[inferred, 50 %]** - wall units run to the ceiling


## 1. Style and concept
- **Style:** modern warm minimal kitchen (beige + black glass) **[inferred, 85 %]** - handleless beige, black-framed lit glass
- **Style key:** `modern_warm_minimal_kitchen`
- **Concept:** calm beige box where lit fluted-glass cabinets in black frames become the jewellery **[inferred, 80 %]** - visible
- **Why it works:**
  - symmetry of the back wall around the hood **[visible, 85 %]** - visible
  - black frames repeat on window, hood and cabinets **[visible, 85 %]** - visible
  - warm LED inside glass cabinets and under wall units adds depth **[visible, 85 %]** - visible


## 2. Colours and materials (60-30-10)
| Role | Colour | Sampled HEX | Material HEX | Share | Material | Finish | Tag |
|---|---|---|---|---|---|---|---|
| primary | beige matt fronts | `#B29F8F` | `#D9CBBE` | 60 % | matt lacquered MDF / super-matt laminate | matt | visible 80 % |
| secondary | black frames & hood | `#271D14` | `#1E1E1E` | 15 % | black aluminium frames, black glass | matt | visible 85 % |
| secondary | beige marble backsplash / worktop | `#C6B3A1` | `#E6DCD0` | 20 % | marble or porcelain slab | polished | visible 75 % |
| accent | warm LED / bronze | `#AC937D` | `-` | 5 % | 2700-3000 K LED | - | visible 80 % |

hex_sampled = average of real pixels (includes the render light); hex_material = probable material colour in daylight [inferred].

**Dominant colours measured on the pixels [visible]:** `#B29F8F` 19.2 %, `#513E2A` 13 %, `#6F5A45` 12.6 %, `#9B8673` 11.8 %, `#AC937D` 11.7 %, `#8B7157` 11.7 %, `#271D14` 11.4 %, `#C6B3A1` 8.6 %

**Materials:**
- surface: floor; material: polished beige porcelain 600×1200 **[visible, 75 %]** - reflections
- surface: display cabinets; material: fluted glass in black aluminium frames **[visible, 80 %]** - texture


## 3. Furniture - design
n/a (no furniture in the image)


## 4. Furniture - construction
_fabrication is not visible in a render: [inferred]/[assumed]_

**kitchen cabinets**
- carcass: 18 mm moisture-resistant MDF/chipboard (V313), 8 mm back in a groove, 100-150 mm plinth on adjustable legs **[assumed, 55 %]** - EN 14749 practice
- fronts: matt lacquered MDF 19 mm, handleless with black gola profile **[inferred, 55 %]** - front finish in the image
- hardware: concealed soft-close hinges, full-extension drawer runners (e.g. Blum/Hettich), 2-3 mm front gaps **[assumed, 50 %]** - standard
- worktop: 20 mm quartz **[inferred, 50 %]** - edge thickness and veining in the image
- sequence: survey → shop drawings → carcasses → install & level → worktop template → worktop → fronts & adjust → appliances → LED

**gypsum ceiling**
- frame: 12.5 mm gypsum board on galvanised C/U channels at 400-600 mm, hangers at ≤1200 mm; perimeter raft 150 mm with LED cove **[assumed, 55 %]** - EN 13964 / manufacturer systems (Knauf, Gyproc)
- sequence: levels & setting out → hangers → main/cross channels → board → LED profiles → joint tape → paint


## 5. Furniture layout (vs. Neufert)
n/a


## 6. Lighting
- **general:** recessed downlights in the dropped perimeter + cove **[visible, 85 %]** - visible
- **task:** LED under wall units **[visible, 85 %]** - visible
- **accent:** LED inside glass cabinets **[visible, 85 %]** - visible
- **decorative:** loop LED pendant/sculpture **[visible, 70 %]** - visible
- **CCT:** 3000 **[inferred, 60 %]** - warm-neutral K

**Lumen method** (`lighting_lumen_method`, assumed): target **300.0 lx** (lighting_targets / CIBSE-SLL Code for Lighting 2022; EN 12464-1:2021 covers workplaces, residential values are design recommendations).  
Room 4000×3600 mm, ceiling 3000 mm, work plane 900 mm, reflectance medium, MF 0.8.  
K = 0.902, UF = 0.436 → required **12385 lm** → **14** × 900 lm downlights (2 x 7), achieved 305.3 lx, 8.75 W/m².


## 7. Ceilings
- Levels: name: perimeter dropped ceiling / raft; drop_mm: 150; finish: gypsum board, matt white **[inferred, 50 %]** - dropped perimeter ceiling with continuous cove light and downlights
- Details: dropped perimeter ceiling with continuous cove light and downlights **[visible, 75 %]** - visible glow
- Cornices: none (shadow gaps / coves) **[visible, 70 %]** - clean edges


## 8. Kitchen
- Layout: U-shape with peninsula (sink under the window on the left run) **[visible, 75 %]** - visible
- Work triangle (`kitchen_work_triangle`, positions estimated **[inferred 40 %]**): sink-hob 1612 mm, hob-fridge 1612 mm, fridge-sink 2800 mm, total 6025 mm → outside NKBA limits
  - Triangle leg sink_cooktop: 1612 (1219-2743 mm (4-9 ft)) ✓
  - Triangle leg cooktop_fridge: 1612 (1219-2743 mm (4-9 ft)) ✓
  - Triangle leg fridge_sink: 2800 (1219-2743 mm (4-9 ft)) ✗
  - Triangle total: 6025 (<= 7925 mm (26 ft)) ✓
  - Island/peninsula intersects a leg: no (no leg cut by more than 12 in (305 mm)) ✓
  - _positions estimated from the image (plan not visible); NKBA Kitchen Planning Guidelines 2012+_
- worktop height mm: 900 **[assumed, 60 %]** - NKBA: 36 in (914 mm) standard; EN 1116: 850-950
- base depth mm: 600 **[assumed, 65 %]** - EN 1116 / common practice
- wall unit depth mm: 350 **[assumed, 60 %]** - common practice
- wall unit bottom mm: 1450 **[assumed, 50 %]** - NKBA: 15-18 in (380-460 mm) above the worktop
- plinth mm: 100 **[assumed, 50 %]** - 100-150 mm
- tall units mm: 2400 **[inferred, 50 %]** - oven tower to ceiling level
- materials: beige matt fronts with black handle lines, quartz worktop, marble splashback **[visible, 75 %]** - visible
- appliances: built-in oven + microwave in a tall unit, gas hob, black chimney hood, undermount sink **[visible, 80 %]** - visible
- storage: glass display wall units, pantry glass tower, peninsula with fluted-glass end cabinet **[visible, 80 %]** - visible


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
