# Design DNA - f04_modern_black_stone_wood

- **Project:** villa_facades  
- **Image:** `design_refs/villa_facades/f04_modern_black_stone_wood.jpg` (1024×1536 px)  
- **Space:** house facade (2 storeys, garage)  
- **Source:** Pinterest / social media (user supplied); render  
- **Data:** [f04_modern_black_stone_wood.json](f04_modern_black_stone_wood.json) (schema `mzory.design_analysis/0.1-draft`)

> Tags: **[visible]** seen in the image · **[inferred]** professional inference from evidence in the image · **[assumed]** not visible, from a professional standard (source given). Percentages are confidence.


## 0. Scale and room size (basis of every dimension)
- Method: garage door
- Reference: element: single garage door; assumed_mm: w: 2700; h: 2200 **[inferred, 60 %]** - sectional door
- Warning: frontal view; depth unknown


## 1. Style and concept
- **Style:** modern prairie / contemporary (black frame + stone + wood) **[inferred, 80 %]** - flat overhanging roofs, black fascias, stone piers
- **Style key:** `modern_black_frame`
- **Concept:** deep black roof plates over a mix of glass, stacked stone and vertical wood slats **[inferred, 80 %]** - layers
- **Why it works:**
  - deep overhangs create strong horizontal shadow lines **[visible, 85 %]** - visible
  - stone piers anchor the corners; wood slats warm the centre **[visible, 80 %]** - visible
  - big black-framed glazing reflects the sky **[visible, 80 %]** - visible


## 2. Colours and materials (60-30-10)
| Role | Colour | Sampled HEX | Material HEX | Share | Material | Finish | Tag |
|---|---|---|---|---|---|---|---|
| primary | black fascia & frames | `#24221F` | `#1F1F1F` | 35 % | black aluminium fascia, black frames | matt | visible 85 % |
| secondary | cream ledgestone | `#A6A6AA` | `#D9C9A8` | 25 % | stacked ledgestone | natural | visible 70 % |
| secondary | light stucco | `#E4E8F3` | `#E6E2DA` | 25 % | acrylic render | matt | visible 60 % |
| accent | cedar slats & door | `#8A6A4A` | `#9C6B3C` | 15 % | cedar / thermo-wood slats | oiled | inferred 60 % |

hex_sampled = average of real pixels (includes the render light); hex_material = probable material colour in daylight [inferred].

**Dominant colours measured on the pixels [visible]:** `#838589` 14.9 %, `#BDC7DA` 14.6 %, `#4B4C45` 13.8 %, `#8A99B2` 13.6 %, `#E4E8F3` 12.2 %, `#24221F` 11.7 %, `#6C747A` 9.7 %, `#A6A6AA` 9.5 %

**Materials:**
- surface: fascia/soffit; material: black ACP fascia, cedar soffit with downlights **[inferred, 60 %]** - soffit grain


## 3. Furniture - design
n/a (no furniture in the image)


## 4. Furniture - construction
_fabrication is not visible in a render: [inferred]/[assumed]_

**building shell**
- frame: RC frame (columns/beams/slabs) with 200 mm concrete block infill **[assumed, 60 %]** - usual practice in Iraq/Gulf
- cladding: ledgestone veneer on render; ACP fascia on steel brackets; cedar slats on battens **[inferred, 50 %]** - joints/texture in the image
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
- composition: two overlapping flat-roof volumes; garage left, entrance centre, glazed living right **[visible, 85 %]** - visible
- axes symmetry: asymmetric, balanced **[visible, 85 %]** - visible
- storeys: 2 **[visible, 95 %]** - visible
- storey height mm: 3200 **[inferred, 50 %]** - garage door 2.2 m
- proportions: roof overhang ≈0.9-1.2 m; fascia ≈0.35 m **[inferred, 50 %]** - relative to garage door
- openings: large fixed + casement windows with transoms, sidelights at the door **[visible, 85 %]** - visible
- massing: stepped roofs at two heights **[visible, 85 %]** - visible


## 10. Columns and ornament (sections in cm, ready for followme)
- Classical order: n/a
- Ornament: slat screen, stone piers **[visible, 80 %]** - visible

**Profile - black fascia with drip** (preset `drip_sill`), 14.0 × 18.0 cm **[inferred 50 %]**  
Origin: wall face at the bottom of the moulding; x = projection, y = height. Path (followme): roof edges.  
Points (cm, closed):

```
(0,0) (18,0) (16.24,0) (16.24,0.48) (17.04,0.48) (17.04,0) (18,0) (18,10) (0,14)
```

**Profile - parapet coping** (preset `parapet_coping`), 12.0 × 6.0 cm **[inferred 50 %]**  
Origin: wall face at the bottom of the moulding; x = projection, y = height. Path (followme): chimney/parapets.  
Points (cm, closed):

```
(0,0) (4,2) (4.68,2) (4.68,2.36) (5.28,2.36) (5.28,2) (6,2) (6,8) (0,12)
```


## 11. Exterior
- entrance: wood pivot door with glass sidelights, 3 steps **[visible, 80 %]** - visible
- fence gate: none; open lawn **[visible, 70 %]** - visible
- landscape: grasses, boxwood, lawn, large-format paver drive with dark border **[visible, 80 %]** - visible
- lighting: soffit downlights, up/down sconces, path bollards **[visible, 75 %]** - visible fittings/glow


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
