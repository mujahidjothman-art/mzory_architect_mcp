# Design DNA - f06_neoclassical_tall_arch

- **Project:** villa_facades  
- **Image:** `design_refs/villa_facades/f06_neoclassical_tall_arch.jpg` (1200×1500 px)  
- **Space:** villa facade (2-3 storeys)  
- **Source:** Pinterest / social media (user supplied); render  
- **Data:** [f06_neoclassical_tall_arch.json](f06_neoclassical_tall_arch.json) (schema `mzory.design_analysis/0.1-draft`)

> Tags: **[visible]** seen in the image · **[inferred]** professional inference from evidence in the image · **[assumed]** not visible, from a professional standard (source given). Percentages are confidence.


## 0. Scale and room size (basis of every dimension)
- Method: entrance door and steps
- Reference: element: front door height; assumed_mm: 2400 **[inferred, 55 %]** - black pivot door with long pulls
- Warning: frontal; depth unknown


## 1. Style and concept
- **Style:** modern neoclassical (white, black metal) **[inferred, 85 %]** - cornices + minimal black railings
- **Style key:** `modern_neoclassical`
- **Concept:** a white stepped mass with heavy cornices and one double-height arched window as the signature **[inferred, 80 %]** - visible
- **Why it works:**
  - one strong arch against horizontal cornices **[visible, 90 %]** - focal
  - black frames and railings sharpen a soft white body **[visible, 85 %]** - contrast
  - up/down wall lights paint vertical stripes at dusk **[visible, 85 %]** - visible


## 2. Colours and materials (60-30-10)
| Role | Colour | Sampled HEX | Material HEX | Share | Material | Finish | Tag |
|---|---|---|---|---|---|---|---|
| primary | warm white render | `#BCB0AA` | `#EFE8DF` | 65 % | smooth render, GRC cornices | matt | visible 80 % |
| secondary | black metal | `#292320` | `#222222` | 20 % | black aluminium frames, railings, door | matt | visible 85 % |
| accent | timber deck & interiors | `#987B68` | `#8B6A4F` | 10 % | IPE/WPC deck | oiled | visible 75 % |
| accent | greenery | `#69584D` | `-` | 5 % | potted plants | - | visible 70 % |

hex_sampled = average of real pixels (includes the render light); hex_material = probable material colour in daylight [inferred].

**Dominant colours measured on the pixels [visible]:** `#C0C6D2` 16.6 %, `#987B68` 14.7 %, `#292320` 12.3 %, `#BCB0AA` 12.3 %, `#69584D` 12.3 %, `#A09C9E` 11.5 %, `#7E7572` 10.4 %, `#D0D3DA` 9.9 %

**Materials:**
- surface: cornices / archivolt; material: GRC or EPS-core mouldings with render **[inferred, 55 %]** - crisp profiles


## 3. Furniture - design
n/a (no furniture in the image)


## 4. Furniture - construction
_fabrication is not visible in a render: [inferred]/[assumed]_

**building shell**
- frame: RC frame (columns/beams/slabs) with 200 mm concrete block infill **[assumed, 60 %]** - usual practice in Iraq/Gulf
- cladding: render on block; GRC cornices; aluminium railings **[inferred, 50 %]** - joints/texture in the image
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
- composition: tall arched bay (left) + stepped terraces with balconies (right) **[visible, 85 %]** - visible
- axes symmetry: asymmetric; balanced by the arch **[visible, 85 %]** - visible
- storeys: 3 **[visible, 70 %]** - upper terrace
- storey height mm: 3600 **[inferred, 45 %]** - door 2.4 m
- proportions: arched window ≈1:4 (very tall); cornice projection ≈0.4 m **[inferred, 45 %]** - measured
- openings: double-height arch with mullions; sliding doors to balconies **[visible, 85 %]** - visible
- massing: stepped cantilevered balconies with soffit downlights **[visible, 80 %]** - visible


## 10. Columns and ornament (sections in cm, ready for followme)
- Classical order: n/a
- Ornament: archivolt moulding around the tall arch, heavy stepped cornices, simple string courses **[visible, 85 %]** - visible

**Profile - main cornice** (preset `neoclassical_stepped_cornice`), 38.4 × 32.0 cm **[inferred 50 %]**  
Origin: wall face at the bottom of the moulding; x = projection, y = height. Path (followme): roof and balcony slab edges.  
Points (cm, closed):

```
(0,0) (3.2,0) (3.2,4.8) (3.29,6.05) (3.56,7.25) (4.01,8.36) (4.61,9.32) (5.33,10.12) (6.16,10.71) (7.06,11.08) (8,11.2) (17.6,11.2) (17.6,19.2) (19.2,19.2) (19.2,20.8) (20.29,20.91) (21.34,21.23) (22.31,21.74) (23.16,22.44) (23.86,23.29) (24.37,24.26) (24.69,25.31) (24.8,26.4) (24.91,27.49) (25.23,28.54) (25.74,29.51) (26.44,30.36) (27.29,31.06) (28.26,31.57) (29.31,31.89) (30.4,32) (32,32) (32,38.4) (0,38.4)
```

**Profile - archivolt (around the tall arch)** (preset `three_fascia_architrave`, module 120 mm), 18.0 × 5.4 cm **[inferred 50 %]**  
Origin: wall face at the bottom of the moulding; x = projection, y = height. Path (followme): semicircle + jambs of the tall window.  
Points (cm, closed):

```
(0,0) (0.68,0) (0.68,3.6) (1.48,3.6) (1.48,8.16) (2.43,8.16) (2.43,13.8) (2.45,13.98) (2.5,14.14) (2.59,14.3) (2.71,14.44) (2.85,14.55) (3.01,14.63) (3.19,14.68) (3.38,14.7) (3.56,14.72) (3.74,14.77) (3.9,14.85) (4.04,14.96) (4.16,15.1) (4.25,15.26) (4.3,15.42) (4.32,15.6) (5.4,15.6) (5.4,18) (0,18)
```


## 11. Exterior
- entrance: wide lit steps, black pivot door with long pulls, potted plants **[visible, 85 %]** - visible
- fence gate: not visible **[visible, 60 %]** - frame
- landscape: timber deck with lit edges, planters, palms **[visible, 80 %]** - visible
- lighting: up/down cylinder sconces, step lights, soffit downlights 2700-3000 K **[visible, 85 %]** - visible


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
