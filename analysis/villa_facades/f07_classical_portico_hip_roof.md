# Design DNA - f07_classical_portico_hip_roof

- **Project:** villa_facades  
- **Image:** `design_refs/villa_facades/f07_classical_portico_hip_roof.jpg` (1200×1800 px)  
- **Space:** classical villa facade (2 storeys, symmetric)  
- **Source:** Pinterest / social media (user supplied); render  
- **Data:** [f07_classical_portico_hip_roof.json](f07_classical_portico_hip_roof.json) (schema `mzory.design_analysis/0.1-draft`)

> Tags: **[visible]** seen in the image · **[inferred]** professional inference from evidence in the image · **[assumed]** not visible, from a professional standard (source given). Percentages are confidence.


## 0. Scale and room size (basis of every dimension)
- Method: entrance door
- Reference: element: arched double door; assumed_mm: w: 1600; h: 2700 **[inferred, 55 %]** - door between the columns
- Warning: frontal elevation-like view: good for proportions


## 1. Style and concept
- **Style:** French / American neoclassical (Palladian centre) **[inferred, 85 %]** - pedimented portico, hip roof, arched windows
- **Style key:** `neoclassical_portico`
- **Concept:** strict symmetry: a two-storey columned portico with a pediment and cartouche on the axis, arched windows below, French windows with Juliet balconies above **[inferred, 85 %]** - visible
- **Why it works:**
  - perfect bilateral symmetry and a clear central axis **[visible, 95 %]** - visible
  - hierarchy: arched GF (heavier) vs. rectangular FF (lighter) **[visible, 85 %]** - visible
  - quoins/pilaster strips frame the corners; slate hip roof caps the block **[visible, 85 %]** - visible


## 2. Colours and materials (60-30-10)
| Role | Colour | Sampled HEX | Material HEX | Share | Material | Finish | Tag |
|---|---|---|---|---|---|---|---|
| primary | white stone / render | `#B2B6B8` | `#F1EFEA` | 65 % | smooth limestone-look render, GRC | matt | visible 80 % |
| secondary | slate roof | `#2B3D19` | `#2F3440` | 15 % | natural slate | matt | inferred 55 % |
| secondary | black steel windows & railings | `#1C2710` | `#1E1E1E` | 10 % | black steel/aluminium | satin | visible 85 % |
| accent | warm interior light & brass lanterns | `#828886` | `-` | 10 % | 2700 K | - | visible 75 % |

hex_sampled = average of real pixels (includes the render light); hex_material = probable material colour in daylight [inferred].

**Dominant colours measured on the pixels [visible]:** `#2B3D19` 17.7 %, `#B0CDE9` 17.6 %, `#B2B6B8` 14.5 %, `#828886` 11.8 %, `#CAE0F4` 11.5 %, `#1C2710` 10.6 %, `#3A4C29` 8.7 %, `#99B3C8` 7.7 %

**Materials:**
- surface: walls; material: limestone-look render with rusticated quoin strips **[inferred, 60 %]** - banded corners


## 3. Furniture - design
n/a (no furniture in the image)


## 4. Furniture - construction
_fabrication is not visible in a render: [inferred]/[assumed]_

**building shell**
- frame: RC frame (columns/beams/slabs) with 200 mm concrete block infill **[assumed, 60 %]** - usual practice in Iraq/Gulf
- cladding: render; GRC columns/cornices; slate on timber roof **[inferred, 50 %]** - joints/texture in the image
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
- composition: 5 bays: 2 + portico + 2; portico two storeys with a pediment **[visible, 90 %]** - visible
- axes symmetry: perfectly symmetric **[visible, 95 %]** - visible
- storeys: 2 **[visible, 95 %]** - visible
- storey height mm: 3800 **[inferred, 50 %]** - door 2.7 m + arch
- proportions: arched windows ≈1:2.3; FF windows ≈1:2; portico width ≈1/3 of the facade **[inferred, 55 %]** - measured
- openings: GF arched windows with glazing bars, FF French windows with black Juliet balconies **[visible, 90 %]** - visible
- massing: rectangular block, slight portico projection, hip roof ≈30° **[visible, 85 %]** - visible


## 10. Columns and ornament (sections in cm, ready for followme)
- Classical order: type: Tuscan; D_mm: 450; height_mm: 3400; ratio: ≈ 1:7.5 (Vignola Tuscan 1:7); base: torus + plinth; capital: echinus + square abacus **[inferred, 55 %]** - plain shafts, simple capitals
- Ornament: pediment with cartouche relief, entablature at the balcony, string course, quoin strips, Juliet balconies **[visible, 85 %]** - visible

**Profile - Tuscan cornice of the portico (module = 225 mm)** (preset `tuscan_cornice`, module 225 mm), 30.0 × 30.0 cm **[inferred 50 %]**  
Origin: wall face at the bottom of the moulding; x = projection, y = height. Path (followme): portico entablature and pediment rakes.  
Points (cm, closed):

```
(0,0) (0.07,0.79) (0.26,1.55) (0.57,2.26) (0.99,2.87) (1.5,3.38) (2.09,3.75) (2.72,3.98) (3.38,4.06) (4.51,4.06) (4.51,5.41) (5.48,5.5) (6.41,5.76) (7.27,6.17) (8.02,6.74) (8.64,7.42) (9.1,8.2) (9.38,9.05) (9.47,9.93) (20.22,9.93) (20.22,10.38) (20.97,10.38) (20.97,9.93) (21.88,9.93) (21.88,19.4) (22.56,19.4) (22.56,20.76) (23.22,20.82) (23.86,21.03) (24.44,21.36) (24.95,21.81) (25.37,22.36) (25.69,22.98) (25.88,23.66) (25.94,24.37) (26.01,25.07) (26.2,25.75) (26.51,26.37) (26.94,26.92) (27.45,27.37) (28.03,27.7) (28.67,27.91) (29.33,27.98) (30.01,27.98) (30.01,30.01) (0,30.01)
```

**Profile - column base (attic type, module 225)** (preset `attic_base`, module 225 mm), 22.5 × 7.5 cm **[assumed 40 %]**  
Origin: wall face at the bottom of the moulding; x = projection, y = height. Path (followme): revolve around the column axis.  
Points (cm, closed):

```
(0,0) (7.5,0) (7.5,7.47) (5.92,7.47) (6.33,7.57) (6.71,7.85) (7.04,8.29) (7.29,8.87) (7.45,9.55) (7.5,10.28) (7.45,11) (7.29,11.68) (7.04,12.26) (6.71,12.7) (6.33,12.98) (5.92,13.08) (4.58,13.08) (4.58,13.75) (4.23,13.81) (3.9,13.96) (3.62,14.21) (3.41,14.54) (3.27,14.91) (3.23,15.32) (3.27,15.73) (3.41,16.11) (3.62,16.43) (3.9,16.68) (4.23,16.84) (4.58,16.89) (4.58,17.56) (3.9,17.56) (4.19,17.63) (4.46,17.85) (4.7,18.19) (4.87,18.63) (4.99,19.14) (5.03,19.69) (4.99,20.24) (4.87,20.76) (4.7,21.2) (4.46,21.54) (4.19,21.75) (3.9,21.82) (1.2,21.82) (1.2,22.49) (0,22.49)
```

**Profile - eaves cornice** (preset `neoclassical_stepped_cornice`), 33.6 × 28.0 cm **[inferred 50 %]**  
Origin: wall face at the bottom of the moulding; x = projection, y = height. Path (followme): under the hip roof.  
Points (cm, closed):

```
(0,0) (2.8,0) (2.8,4.2) (2.88,5.29) (3.12,6.34) (3.51,7.31) (4.03,8.16) (4.67,8.86) (5.39,9.37) (6.18,9.69) (7,9.8) (15.4,9.8) (15.4,16.8) (16.8,16.8) (16.8,18.2) (17.76,18.29) (18.68,18.57) (19.52,19.03) (20.27,19.63) (20.87,20.38) (21.33,21.23) (21.61,22.14) (21.7,23.1) (21.79,24.06) (22.07,24.98) (22.53,25.82) (23.13,26.56) (23.88,27.17) (24.73,27.63) (25.64,27.91) (26.6,28) (28,28) (28,33.6) (0,33.6)
```


## 11. Exterior
- entrance: 3 wide steps to the portico, arched glazed double door, lanterns on the columns **[visible, 85 %]** - visible
- fence gate: not visible **[visible, 60 %]** - frame
- landscape: formal: lawn parterres with paving strips, boxwood balls, palms, light paved forecourt with grey bands **[visible, 90 %]** - visible
- lighting: wall lanterns between windows, bollards along the path **[visible, 85 %]** - visible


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
