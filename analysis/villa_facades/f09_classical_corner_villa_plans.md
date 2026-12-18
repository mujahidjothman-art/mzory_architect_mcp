# Design DNA - f09_classical_corner_villa_plans

- **Project:** villa_facades  
- **Image:** `design_refs/villa_facades/f09_classical_corner_villa_plans.jpg` (900×1200 px)  
- **Space:** classical corner villa + furnished GF/FF plans  
- **Source:** Alpha Architects poster (user supplied); render  
- **Data:** [f09_classical_corner_villa_plans.json](f09_classical_corner_villa_plans.json) (schema `mzory.design_analysis/0.1-draft`)

> Tags: **[visible]** seen in the image · **[inferred]** professional inference from evidence in the image · **[assumed]** not visible, from a professional standard (source given). Percentages are confidence.


## 0. Scale and room size (basis of every dimension)
- Method: gate and door
- Reference: element: entrance gate height; assumed_mm: 2400 **[inferred, 50 %]** - ornate gate between piers
- Warning: the plans have no dimensions: room sizes only from furniture (sofa 2.2 m)


## 1. Style and concept
- **Style:** ornate neoclassical (rococo onlays) - Gulf luxury **[inferred, 85 %]** - arched openings with onlays, pilasters, ornate gates
- **Style key:** `neoclassical_ornate_gulf`
- **Concept:** white corner villa with repeated tall arched bays, gilded onlays above the arches and lavish wrought-iron **[inferred, 80 %]** - visible
- **Why it works:**
  - rhythm of identical arched bays wrapping the corner **[visible, 85 %]** - visible
  - ornament concentrated at arch heads and gates (hierarchy) **[visible, 85 %]** - visible
  - warm cove light under cornices outlines the stepped parapets **[visible, 80 %]** - visible


## 2. Colours and materials (60-30-10)
| Role | Colour | Sampled HEX | Material HEX | Share | Material | Finish | Tag |
|---|---|---|---|---|---|---|---|
| primary | white GRC / stone | `#D0CCC8` | `#F2EEE8` | 75 % | GRC / limestone | matt | visible 80 % |
| secondary | black & gold ironwork | `#393227` | `#1E1A16` | 10 % | wrought iron with gilt details | satin / gilt | visible 80 % |
| accent | gilt onlays | `#A1A3A9` | `#B8964E` | 5 % | gilded GRC/PU onlays | gilt | inferred 50 % |
| accent | dusk sky reflection / hedges | `#567091` | `-` | 10 % | glass, boxwood | - | visible 70 % |

hex_sampled = average of real pixels (includes the render light); hex_material = probable material colour in daylight [inferred].

**Dominant colours measured on the pixels [visible]:** `#849DBA` 22.9 %, `#5F81A9` 15.9 %, `#B1B6BD` 12.7 %, `#D0CCC8` 12.3 %, `#567091` 12.1 %, `#393227` 10.6 %, `#A1A3A9` 8.2 %, `#828D9C` 5.3 %

**Materials:**
- surface: ornament; material: PU/GRC rococo onlays, fluted pilasters, carved frieze panels **[inferred, 55 %]** - visible


## 3. Furniture - design
n/a (no furniture in the image)


## 4. Furniture - construction
_fabrication is not visible in a render: [inferred]/[assumed]_

**building shell**
- frame: RC frame (columns/beams/slabs) with 200 mm concrete block infill **[assumed, 60 %]** - usual practice in Iraq/Gulf
- cladding: GRC/stone cladding; PU onlays gilded; wrought-iron **[inferred, 50 %]** - joints/texture in the image
- sequence: structure → block walls → insulation & render or anchors → cladding / GRC mouldings → joints & sealant → paint


## 5. Furniture layout (vs. Neufert)
- Type: plans: GF = formal majlis with central table & symmetric seating, guest bedroom, kitchen, stair+lift core, living/dining along the front; FF = 3 bedrooms with baths, family lounge **[visible, 70 %]** - furnished plans
- Zones: guests (majlis, front living) separated from family (FF) by the central stair core **[inferred, 60 %]** - plan reading
- Circulation: central hall with stair and lift; entrances on two streets **[inferred, 50 %]** - plan
- Doors / windows: door swings drawn; most furniture clear of them **[visible, 60 %]** - plan


## 6. Lighting
n/a


## 7. Ceilings
n/a


## 8. Kitchen
n/a


## 9. Facade
- composition: 2 storeys; arched bays separated by pilasters; projecting curved balconies; stepped parapets **[visible, 85 %]** - visible
- axes symmetry: each facade symmetric about its entrance gate **[visible, 80 %]** - visible
- storeys: 2 **[visible, 95 %]** - visible
- storey height mm: 4000 **[inferred, 45 %]** - tall arches
- proportions: arched bays ≈1:2.5 **[inferred, 50 %]** - measured
- openings: tall arched windows/doors with ornate grilles; curved balconies **[visible, 85 %]** - visible
- massing: corner block with projecting bays and fluted panel at the corner **[visible, 80 %]** - visible


## 10. Columns and ornament (sections in cm, ready for followme)
- Classical order: type: fluted pilasters with Corinthian-like capitals; D_mm: 400 **[inferred, 45 %]** - flutes and leafy capitals
- Ornament: rococo onlays over arches (see skill rococo-onlays), keystones, cornices with cove light, balusters/iron **[visible, 80 %]** - visible

**Profile - main cornice (module 200)** (preset `corinthian_cornice`, module 200 mm), 40.0 × 42.2 cm **[inferred 50 %]**  
Origin: wall face at the bottom of the moulding; x = projection, y = height. Path (followme): stepped parapets.  
Points (cm, closed):

```
(0,0) (0.02,0.33) (0.09,0.65) (0.21,0.94) (0.36,1.2) (0.55,1.41) (0.76,1.57) (0.99,1.67) (1.24,1.7) (1.48,1.73) (1.71,1.83) (1.92,1.99) (2.11,2.2) (2.26,2.46) (2.38,2.75) (2.45,3.07) (2.47,3.4) (6.59,3.4) (6.59,10) (7.62,10) (7.62,11) (8.42,11.07) (9.2,11.26) (9.91,11.57) (10.53,12) (11.05,12.51) (11.43,13.1) (11.66,13.74) (11.74,14.4) (22.04,14.4) (22.04,23.4) (22.05,23.56) (22.09,23.71) (22.14,23.84) (22.22,23.97) (22.31,24.07) (22.42,24.14) (22.54,24.18) (22.66,24.2) (22.78,24.21) (22.89,24.26) (23,24.34) (23.09,24.43) (23.17,24.56) (23.23,24.69) (23.26,24.84) (23.27,25) (31.18,25) (31.18,25.36) (31.8,25.36) (31.8,25) (32.54,25) (32.54,31.6) (33.37,31.6) (33.37,32.6) (34.17,32.65) (34.94,32.81) (35.65,33.07) (36.28,33.42) (36.79,33.84) (37.17,34.33) (37.41,34.85) (37.48,35.4) (37.56,35.95) (37.8,36.47) (38.18,36.96) (38.69,37.38) (39.32,37.73) (40.03,37.99) (40.8,38.15) (41.6,38.2) (42.22,38.2) (42.22,40) (0,40)
```

**Profile - arch archivolt** (preset `three_fascia_architrave`, module 100 mm), 15.0 × 4.5 cm **[inferred 50 %]**  
Origin: wall face at the bottom of the moulding; x = projection, y = height. Path (followme): around each arch.  
Points (cm, closed):

```
(0,0) (0.56,0) (0.56,3) (1.24,3) (1.24,6.8) (2.02,6.8) (2.02,11.5) (2.04,11.65) (2.08,11.79) (2.16,11.92) (2.26,12.03) (2.38,12.12) (2.51,12.19) (2.66,12.24) (2.81,12.25) (2.97,12.26) (3.11,12.31) (3.25,12.38) (3.37,12.47) (3.47,12.58) (3.54,12.71) (3.58,12.85) (3.6,13) (4.5,13) (4.5,15) (0,15)
```


## 11. Exterior
- entrance: ornate double gates between lit piers on both streets **[visible, 85 %]** - visible
- fence gate: white piers with lanterns, low wall, ornate black-gold gates **[visible, 85 %]** - visible
- landscape: clipped hedges **[visible, 70 %]** - visible
- lighting: cove under cornices, pier lanterns, interior glow **[visible, 85 %]** - visible


## 12. Gaps
**Cannot be known from the image:**
- real plot, setbacks and building dimensions **[visible, 100 %]** - one view only
- the plans behind the facade (room behind each opening) **[visible, 100 %]** - not shown
- side and rear elevations **[visible, 100 %]** - not shown
- structural grid and slab depths **[visible, 100 %]** - hidden
- exact material products (stone type, panel sizes, paint codes) **[visible, 100 %]** - render textures
- exact moulding profiles (cornices drawn from proportion, not measured) **[visible, 100 %]** - resolution
- plan dimensions and wall thicknesses **[visible, 100 %]** - no dimension lines

**To raise the accuracy, please provide:**
1. plot plan with setbacks and the street side
2. floor plans (DWG) or at least storey heights
3. the material schedule or photos of the samples
4. the other elevations
5. the DWG of these plans (import_dxf_plan can read it directly)
