# Design DNA - f01_modern_wood_cladding

- **Project:** villa_facades  
- **Image:** `design_refs/villa_facades/f01_modern_wood_cladding.jpg` (736×946 px)  
- **Space:** villa facade (3 storeys, corner plot)  
- **Source:** Pinterest / social media (user supplied); render  
- **Data:** [f01_modern_wood_cladding.json](f01_modern_wood_cladding.json) (schema `mzory.design_analysis/0.1-draft`)

> Tags: **[visible]** seen in the image · **[inferred]** professional inference from evidence in the image · **[assumed]** not visible, from a professional standard (source given). Percentages are confidence.


## 0. Scale and room size (basis of every dimension)
- Method: car and entrance door as references
- Reference: element: sedan car height; assumed_mm: 1450 **[inferred, 55 %]** - car on the drive in front of the entrance
- Warning: perspective from a low corner viewpoint: heights more reliable than depths


## 1. Style and concept
- **Style:** contemporary luxury villa (stone + wood + black) **[inferred, 85 %]** - flat roofs, large glazing, warm wood frame, white stone panels
- **Style key:** `modern_stone_wood`
- **Concept:** two interlocking volumes: a wood-framed glass box on a white stone body, a carved roof terrace and a lit planter ledge **[inferred, 75 %]** - volumes read separately
- **Why it works:**
  - material contrast: warm wood frame vs. cool white stone vs. black glazing bars **[visible, 90 %]** - three distinct materials
  - vertical rhythm of tall windows and the wood fin strip balances the horizontal cornice and canopy **[visible, 80 %]** - verticals/horizontals
  - depth: the roof terrace cut-out and the canopy throw deep shadows **[visible, 80 %]** - dark soffits
  - evening warm light from soffit downlights makes the wood glow **[visible, 85 %]** - warm glow


## 2. Colours and materials (60-30-10)
| Role | Colour | Sampled HEX | Material HEX | Share | Material | Finish | Tag |
|---|---|---|---|---|---|---|---|
| primary | white limestone panels | `#E2D8D7` | `#ECE6DE` | 55 % | limestone / porcelain facade panels in a grid | honed / matt | visible 75 % |
| secondary | warm wood cladding | `#877975` | `#9A6B4A` | 25 % | composite wood (WPC) or thermo-wood boards | satin | inferred 60 % |
| secondary | black aluminium / glass | `#130E0A` | `#1E1E1E` | 15 % | powder-coated aluminium, tinted double glazing | matt / gloss glass | visible 80 % |
| accent | greenery & warm light | `#3C2F26` | `-` | 5 % | planters, topiary, 2700 K LED | - | visible 70 % |

hex_sampled = average of real pixels (includes the render light); hex_material = probable material colour in daylight [inferred].

**Dominant colours measured on the pixels [visible]:** `#C6BFC1` 17.5 %, `#877975` 16.3 %, `#3C2F26` 13.2 %, `#130E0A` 12.4 %, `#E2D8D7` 11.8 %, `#8F929E` 10.8 %, `#B6A9A6` 9.3 %, `#625D5C` 8.7 %

**Materials:**
- surface: main walls; material: limestone-look panels ≈600×1200 on anchors **[inferred, 60 %]** - panel joint grid
- surface: frames / fascia; material: wood-look composite boards, horizontal on fascias **[inferred, 60 %]** - grain
- surface: glazing; material: black aluminium curtain wall with opaque spandrels at slab level **[visible, 80 %]** - black bands


## 3. Furniture - design
n/a (no furniture in the image)


## 4. Furniture - construction
_fabrication is not visible in a render: [inferred]/[assumed]_

**building shell**
- frame: RC frame (columns/beams/slabs) with 200 mm concrete block infill **[assumed, 60 %]** - usual practice in Iraq/Gulf
- cladding: stone panels on stainless anchors over insulation; wood composite on aluminium subframe **[inferred, 50 %]** - joints/texture in the image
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
- composition: asymmetric: wood-framed glass volume (left) + stone volume with roof terrace (right); corner entrance under a canopy **[visible, 85 %]** - visible
- axes symmetry: no overall symmetry; each volume is symmetric in itself **[visible, 70 %]** - visible
- storeys: 3 **[visible, 80 %]** - three window levels
- storey height mm: 3600 **[inferred, 50 %]** - ≈2.5 car heights per storey
- proportions: glass:solid ≈ 45:55; tall windows ≈ 1:2.5 **[inferred, 50 %]** - measured on the image
- openings: full-height black-framed windows, frameless entrance glazing **[visible, 80 %]** - visible
- massing: projecting box with deep frame + recessed terrace above the right volume **[visible, 80 %]** - visible


## 10. Columns and ornament (sections in cm, ready for followme)
- Classical order: n/a
- Ornament: modern: framed boxes, wood fin strip, recessed terrace **[visible, 80 %]** - visible

**Profile - parapet coping** (preset `parapet_coping`), 14.4 × 7.2 cm **[inferred 50 %]**  
Origin: wall face at the bottom of the moulding; x = projection, y = height. Path (followme): roof parapets.  
Points (cm, closed):

```
(0,0) (4.8,2.4) (5.88,2.4) (5.88,2.76) (6.48,2.76) (6.48,2.4) (7.2,2.4) (7.2,9.6) (0,14.4)
```

**Profile - canopy / slab edge shadow band** (preset `modern_shadow_band`), 20.0 × 6.0 cm **[inferred 50 %]**  
Origin: wall face at the bottom of the moulding; x = projection, y = height. Path (followme): canopy edge.  
Points (cm, closed):

```
(0,0) (6,0) (6,8) (2,8) (2,11) (6,11) (6,20) (0,20)
```


## 11. Exterior
- entrance: corner entrance under a cantilevered canopy with lanterns **[visible, 80 %]** - visible
- fence gate: open front with low bollards, no fence **[visible, 70 %]** - bollards
- landscape: topiary spirals, low hedges, planters on the canopy **[visible, 80 %]** - visible
- lighting: canopy downlights, uplights at planters, bollards, wall lanterns 2700 K **[visible, 75 %]** - visible fittings/glow


## 12. Gaps
**Cannot be known from the image:**
- real plot, setbacks and building dimensions **[visible, 100 %]** - one view only
- the plans behind the facade (room behind each opening) **[visible, 100 %]** - not shown
- side and rear elevations **[visible, 100 %]** - not shown
- structural grid and slab depths **[visible, 100 %]** - hidden
- exact material products (stone type, panel sizes, paint codes) **[visible, 100 %]** - render textures

**To raise the accuracy, please provide:**
1. plot plan with setbacks and the street side
2. floor plans (DWG) or at least storey heights
3. the material schedule or photos of the samples
4. the other elevations
