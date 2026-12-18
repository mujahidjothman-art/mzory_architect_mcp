# Design DNA - f05_classical_hip_roof_gate

- **Project:** villa_facades  
- **Image:** `design_refs/villa_facades/f05_classical_hip_roof_gate.jpg` (1152×1440 px)  
- **Space:** classical villa with gatehouse (aerial)  
- **Source:** Pinterest / social media (user supplied); render  
- **Data:** [f05_classical_hip_roof_gate.json](f05_classical_hip_roof_gate.json) (schema `mzory.design_analysis/0.1-draft`)

> Tags: **[visible]** seen in the image · **[inferred]** professional inference from evidence in the image · **[assumed]** not visible, from a professional standard (source given). Percentages are confidence.


## 0. Scale and room size (basis of every dimension)
- Method: car and gate
- Reference: element: car length; assumed_mm: 4500 **[inferred, 55 %]** - sports car in the court
- Warning: aerial oblique view: heights foreshortened


## 1. Style and concept
- **Style:** neoclassical villa with hipped tile roofs (Gulf / Asian neoclassical) **[inferred, 80 %]** - hip roofs, balustrades, arched windows, pilasters
- **Style key:** `neoclassical_hip_roof`
- **Concept:** white symmetric body with a projecting arched portico, grey tiled hips repeated on the gatehouse; enclosed by a white wall with pierced panels **[inferred, 75 %]** - visible
- **Why it works:**
  - white walls vs. dark roofs give a crisp silhouette **[visible, 90 %]** - value contrast
  - repetition of hip roofs on house, portico and gatehouse unifies the composition **[visible, 85 %]** - visible
  - balustrades and pilasters add classical rhythm **[visible, 85 %]** - visible


## 2. Colours and materials (60-30-10)
| Role | Colour | Sampled HEX | Material HEX | Share | Material | Finish | Tag |
|---|---|---|---|---|---|---|---|
| primary | white render | `#CDCAC4` | `#F2EFEA` | 60 % | smooth render / GRC | matt | visible 80 % |
| secondary | slate grey roof tiles | `#4F554E` | `#4A4F55` | 20 % | concrete/clay tiles | matt | visible 80 % |
| secondary | black wrought iron | `#333630` | `#2A2A2A` | 5 % | wrought iron gates/windows | satin | visible 80 % |
| accent | green topiary | `#60685F` | `-` | 15 % | cloud-pruned trees, hedges | - | visible 80 % |

hex_sampled = average of real pixels (includes the render light); hex_material = probable material colour in daylight [inferred].

**Dominant colours measured on the pixels [visible]:** `#ADB4BB` 19.2 %, `#4F554E` 13.2 %, `#8A8E8C` 12.8 %, `#60685F` 12.7 %, `#78766C` 12 %, `#333630` 11.2 %, `#CDCAC4` 10 %, `#A6A4A1` 8.9 %

**Materials:**
- surface: mouldings; material: GRC cornices, pilasters, balusters **[inferred, 60 %]** - crisp white profiles
- surface: boundary wall; material: rendered wall with pierced GRC panels and lantern piers **[visible, 80 %]** - visible


## 3. Furniture - design
n/a (no furniture in the image)


## 4. Furniture - construction
_fabrication is not visible in a render: [inferred]/[assumed]_

**building shell**
- frame: RC frame (columns/beams/slabs) with 200 mm concrete block infill **[assumed, 60 %]** - usual practice in Iraq/Gulf
- cladding: render with GRC mouldings; tiled timber/steel hip roofs **[inferred, 50 %]** - joints/texture in the image
- sequence: structure → block walls → insulation & render or anchors → cladding / GRC mouldings → joints & sealant → paint


## 5. Furniture layout (vs. Neufert)
n/a


## 6. Lighting
n/a


## 7. Ceilings
n/a


## 8. Kitchen
n/a


## 9. Facade
- composition: 3 storeys; central projecting portico with arch and small hip roof; tall arched windows each side **[visible, 80 %]** - visible
- axes symmetry: near-symmetric about the entrance axis **[visible, 75 %]** - visible
- storeys: 3 **[visible, 80 %]** - window levels
- storey height mm: 3600 **[inferred, 40 %]** - car scale
- proportions: arched windows ≈1:2.5, roof pitch ≈30° **[inferred, 45 %]** - measured
- openings: tall arched windows with keystones, French windows behind balustrades **[visible, 80 %]** - visible
- massing: main block + projecting portico + side wing with arcade; terrace with balustrade **[visible, 80 %]** - visible


## 10. Columns and ornament (sections in cm, ready for followme)
- Classical order: type: pilasters (Tuscan-like plain capitals); D_mm: 400; ratio: ≈ 1:9 **[inferred, 40 %]** - small in the image
- Ornament: balustrades with ball finials, keystones, cornices at each floor, pierced wall panels **[visible, 80 %]** - visible

**Profile - eaves cornice** (preset `neoclassical_stepped_cornice`), 33.6 × 28.0 cm **[inferred 50 %]**  
Origin: wall face at the bottom of the moulding; x = projection, y = height. Path (followme): under the roof eaves.  
Points (cm, closed):

```
(0,0) (2.8,0) (2.8,4.2) (2.88,5.29) (3.12,6.34) (3.51,7.31) (4.03,8.16) (4.67,8.86) (5.39,9.37) (6.18,9.69) (7,9.8) (15.4,9.8) (15.4,16.8) (16.8,16.8) (16.8,18.2) (17.76,18.29) (18.68,18.57) (19.52,19.03) (20.27,19.63) (20.87,20.38) (21.33,21.23) (21.61,22.14) (21.7,23.1) (21.79,24.06) (22.07,24.98) (22.53,25.82) (23.13,26.56) (23.88,27.17) (24.73,27.63) (25.64,27.91) (26.6,28) (28,28) (28,33.6) (0,33.6)
```

**Profile - string course** (preset `modern_shadow_band`), 20.0 × 6.0 cm **[inferred 50 %]**  
Origin: wall face at the bottom of the moulding; x = projection, y = height. Path (followme): between storeys.  
Points (cm, closed):

```
(0,0) (6,0) (6,8) (2,8) (2,11) (6,11) (6,20) (0,20)
```


## 11. Exterior
- entrance: arched portico with steps and potted topiary **[visible, 80 %]** - visible
- fence gate: white boundary wall with pierced panels, lantern piers, gatehouse with hip roof and black wrought-iron double gate **[visible, 85 %]** - visible
- landscape: cloud-pruned trees, boxwood hedges, flower beds, gravel court **[visible, 85 %]** - visible
- lighting: lanterns on piers and gatehouse **[visible, 75 %]** - visible


## 12. Gaps
**Cannot be known from the image:**
- real plot, setbacks and building dimensions **[visible, 100 %]** - one view only
- the plans behind the facade (room behind each opening) **[visible, 100 %]** - not shown
- side and rear elevations **[visible, 100 %]** - not shown
- structural grid and slab depths **[visible, 100 %]** - hidden
- exact material products (stone type, panel sizes, paint codes) **[visible, 100 %]** - render textures
- exact moulding profiles (cornices drawn from proportion, not measured) **[visible, 100 %]** - resolution

**To raise the accuracy, please provide:**
1. plot plan with setbacks and the street side
2. floor plans (DWG) or at least storey heights
3. the material schedule or photos of the samples
4. the other elevations
