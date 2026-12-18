# Design DNA - f10_neoclassical_hip_arch_video

- **Project:** villa_facades  
- **Image:** `design_refs/villa_facades/f10_neoclassical_hip_arch_video.jpg` (1080×1920 px)  
- **Space:** villa facade (2 storeys), frame from a video  
- **Source:** Pinterest collage video by Cihad Jamal (user supplied); render  
- **Data:** [f10_neoclassical_hip_arch_video.json](f10_neoclassical_hip_arch_video.json) (schema `mzory.design_analysis/0.1-draft`)

> Tags: **[visible]** seen in the image · **[inferred]** professional inference from evidence in the image · **[assumed]** not visible, from a professional standard (source given). Percentages are confidence.


## 0. Scale and room size (basis of every dimension)
- Method: entrance door
- Reference: element: double front door; assumed_mm: w: 1500; h: 2500 **[inferred, 50 %]** - black double door
- Warning: video frame, compressed; small details uncertain


## 1. Style and concept
- **Style:** modern neoclassical with hip roof **[inferred, 80 %]** - f06 language + tiled hip roof
- **Style key:** `modern_neoclassical`
- **Concept:** cream body, one double-height arched window, balcony over a canopied entrance, dark tiled hip roofs **[inferred, 75 %]** - visible
- **Why it works:**
  - arch as single focal element **[visible, 85 %]** - visible
  - dark roof caps the cream body **[visible, 85 %]** - visible
  - warm up/down lights and lit steps **[visible, 80 %]** - visible


## 2. Colours and materials (60-30-10)
| Role | Colour | Sampled HEX | Material HEX | Share | Material | Finish | Tag |
|---|---|---|---|---|---|---|---|
| primary | cream render | `#A99685` | `#E9DFD0` | 60 % | render + GRC cornices | matt | visible 75 % |
| secondary | dark roof tiles | `#1D1812` | `#2E2E30` | 15 % | concrete tiles | matt | visible 80 % |
| secondary | black frames & railings | `#554536` | `#222222` | 15 % | aluminium | matt | visible 80 % |
| accent | timber deck | `#745D49` | `#8B6A4F` | 10 % | WPC deck | satin | visible 75 % |

hex_sampled = average of real pixels (includes the render light); hex_material = probable material colour in daylight [inferred].

**Dominant colours measured on the pixels [visible]:** `#CAD0D8` 19 %, `#745D49` 16.5 %, `#A99685` 16.2 %, `#D6D9DE` 13.5 %, `#1D1812` 11.8 %, `#554536` 10.8 %, `#8F775E` 9.1 %, `#BDBCBE` 3.1 %

**Materials:**
- surface: cornices; material: GRC/EPS mouldings **[inferred, 55 %]** - profiles


## 3. Furniture - design
n/a (no furniture in the image)


## 4. Furniture - construction
_fabrication is not visible in a render: [inferred]/[assumed]_

**building shell**
- frame: RC frame (columns/beams/slabs) with 200 mm concrete block infill **[assumed, 60 %]** - usual practice in Iraq/Gulf
- cladding: render; GRC; tiled hip roof **[inferred, 50 %]** - joints/texture in the image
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
- composition: tall arch bay (left) + two-storey bay with balcony over the entrance (right) **[visible, 85 %]** - visible
- axes symmetry: asymmetric **[visible, 85 %]** - visible
- storeys: 2 **[visible, 90 %]** - visible
- storey height mm: 3600 **[inferred, 45 %]** - door 2.5 m
- proportions: arch ≈1:3.5 **[inferred, 45 %]** - measured
- openings: arched window with radial glazing bars; French windows behind a black railing **[visible, 80 %]** - visible
- massing: hip roofs over two blocks; balcony slab on the entrance canopy **[visible, 80 %]** - visible


## 10. Columns and ornament (sections in cm, ready for followme)
- Classical order: n/a
- Ornament: archivolt, cornices, string course **[visible, 80 %]** - visible

**Profile - eaves / balcony cornice** (preset `neoclassical_stepped_cornice`), 33.6 × 28.0 cm **[inferred 50 %]**  
Origin: wall face at the bottom of the moulding; x = projection, y = height. Path (followme): eaves and balcony slab.  
Points (cm, closed):

```
(0,0) (2.8,0) (2.8,4.2) (2.88,5.29) (3.12,6.34) (3.51,7.31) (4.03,8.16) (4.67,8.86) (5.39,9.37) (6.18,9.69) (7,9.8) (15.4,9.8) (15.4,16.8) (16.8,16.8) (16.8,18.2) (17.76,18.29) (18.68,18.57) (19.52,19.03) (20.27,19.63) (20.87,20.38) (21.33,21.23) (21.61,22.14) (21.7,23.1) (21.79,24.06) (22.07,24.98) (22.53,25.82) (23.13,26.56) (23.88,27.17) (24.73,27.63) (25.64,27.91) (26.6,28) (28,28) (28,33.6) (0,33.6)
```

**Profile - archivolt** (preset `three_fascia_architrave`, module 110 mm), 16.5 × 5.0 cm **[inferred 50 %]**  
Origin: wall face at the bottom of the moulding; x = projection, y = height. Path (followme): around the tall arch.  
Points (cm, closed):

```
(0,0) (0.62,0) (0.62,3.3) (1.36,3.3) (1.36,7.48) (2.23,7.48) (2.23,12.65) (2.24,12.81) (2.29,12.97) (2.37,13.11) (2.48,13.23) (2.61,13.34) (2.76,13.41) (2.92,13.46) (3.09,13.47) (3.26,13.49) (3.43,13.54) (3.58,13.61) (3.71,13.72) (3.81,13.84) (3.89,13.98) (3.94,14.14) (3.96,14.3) (4.95,14.3) (4.95,16.5) (0,16.5)
```


## 11. Exterior
- entrance: wide steps with planters, black double door, sconces **[visible, 85 %]** - visible
- fence gate: not visible **[visible, 60 %]** - frame
- landscape: planters, low shrubs, timber deck with lit edges **[visible, 80 %]** - visible
- lighting: up/down sconces, step lights, deck edge LED **[visible, 80 %]** - visible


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
