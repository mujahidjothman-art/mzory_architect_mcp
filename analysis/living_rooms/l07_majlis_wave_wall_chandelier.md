# Design DNA - l07_majlis_wave_wall_chandelier

- **Project:** living_rooms  
- **Image:** `design_refs/living_rooms/l07_majlis_wave_wall_chandelier.jpg` (736×917 px)  
- **Space:** majlis / formal reception  
- **Source:** Pinterest (user supplied); render, not a photograph  
- **Data:** [l07_majlis_wave_wall_chandelier.json](l07_majlis_wave_wall_chandelier.json) (schema `mzory.design_analysis/0.1-draft`)

> Tags: **[visible]** seen in the image · **[inferred]** professional inference from evidence in the image · **[assumed]** not visible, from a professional standard (source given). Percentages are confidence.


## 0. Scale and room size (basis of every dimension)
- Method: one-point perspective; scale read at the depth of the back wall
- Reference: element: back sofa seat height; assumed_mm: 450; pixels: 50; px_per_m: 111 **[inferred, 55 %]** - seat top y≈551 px, floor line under the sofa y≈601 px
- Warning: no door, step or tile is visible: the sofa seat is the only reference, so all sizes are ±15-20 %
- back wall width mm: 5000 **[inferred, 55 %]** - panel edge to panel edge ≈556 px / 111 px/m
- room width mm: 6000 **[inferred, 45 %]** - side sofas + armchairs stand in front of the side walls beyond the back wall panels
- room length mm: 9000 **[assumed, 35 %]** - camera is far back; majlis in the Gulf/Iraq commonly 1.4-1.6 x width
- ceiling height mm: 3800 **[inferred, 50 %]** - back wall top y≈183 px -> 418 px / 111 px/m (tray level)
- ceiling band height mm: 3450 **[inferred, 45 %]** - perimeter band ≈35 cm below the tray (step + cove glow)


## 1. Style and concept
- **Style:** contemporary luxury majlis (Gulf modern) **[inferred, 80 %]** - symmetric seating, sculptural chandelier, relief feature wall, warm neutral palette
- **Style key:** `gulf_modern_majlis`
- **Concept:** a calm warm-neutral box whose single focal point is the lit white wave wall on the axis, framed by dark walnut and repeated in the flowing glass chandelier **[inferred, 75 %]** - everything aligns on the central axis toward the relief
- **Why it works:**
  - strict bilateral symmetry about the entrance axis (sofas, armchairs, lamps, niches, slats) **[visible, 95 %]** - mirror-image left/right halves
  - one focal point: the brightest and lightest surface (wave relief) sits behind the main sofa on the axis **[visible, 90 %]** - highest luminance and lightest value in the image
  - contrast of value: dark walnut panels (#2F221A) frame the light relief (#A99E95) -> depth **[visible, 90 %]** - sampled colours
  - rhythm: vertical fluted strips, LED lines and panels repeat at regular intervals **[visible, 85 %]** - verticals at both sides
  - texture contrast: relief, fluting, bouclé, woven pouf, veined marble on an otherwise plain shell **[visible, 85 %]** - visible textures
  - the chandelier repeats the wave motif in glass, tying ceiling and wall **[inferred, 70 %]** - similar flowing forms


## 2. Colours and materials (60-30-10)
| Role | Colour | Sampled HEX | Material HEX | Share | Material | Finish | Tag |
|---|---|---|---|---|---|---|---|
| primary | warm greige shell (ceiling, plaster, rug, upholstery) | `#B1A89F` | `#D8D0C6` | 60 % | matt emulsion / bouclé / wool-viscose rug | matt | visible 80 % |
| secondary | dark walnut | `#2F221A` | `#4A3527` | 25 % | walnut veneer on MDF, armchairs in chocolate velvet/bouclé | satin (veneer), matt (fabric) | visible 80 % |
| secondary | white relief / white sofas | `#CFCAC6` | `#EDE8E2` | 10 % | gypsum/GRG relief in matt white; ivory bouclé | matt | visible 80 % |
| accent | bronze / champagne metal | `#5D4634` | `#8C6A4A` | 3 % | PVD bronze stainless steel | brushed satin | inferred 60 % |
| accent | white-grey veined marble | `#ACA39A` | `#E9E6E2` | 2 % | Calacatta-type marble (or porcelain slab) | polished | visible 70 % |
| accent | warm light 2700-3000 K | `#CEB79C` | `-` | - | LED | - | inferred 75 % |

hex_sampled = average of the pixels (darkened and warmed by the 2700 K render light); hex_material = the probable material colour in daylight [inferred]. Interior only - no exterior in this image.

**Dominant colours measured on the pixels [visible]:** `#B2A89D` 14.6 %, `#7B6757` 13.7 %, `#8F7864` 13.4 %, `#2B1E16` 13.2 %, `#998879` 12.6 %, `#A79584` 11.6 %, `#CBC1B8` 11.5 %, `#584435` 9.5 %

**Materials:**
- surface: feature wall; material: parametric wave relief, GRG or CNC gypsum panels, matt white **[inferred, 60 %]** - soft rounded ridges, no stone veining, no joints visible
- surface: back wall flanks; material: walnut veneer panels with 10 mm shadow joints **[visible, 75 %]** - vertical grain, dark panels
- surface: fluted strips; material: reeded MDF or solid wood strips, lit from the sides **[visible, 75 %]** - vertical reeds at both sides of the relief
- surface: niches; material: smoked mirror / dark lacquer with linear bronze wall light **[inferred, 55 %]** - dark reflective panel #402F24 with a vertical light
- surface: floor; material: large rug over marble or large-format porcelain **[assumed, 40 %]** - floor hidden by the rug; common practice in majlis
- surface: curtains; material: taupe blackout over sheers, ceiling-hung **[visible, 70 %]** - left edge #826F5E


## 3. Furniture - design
| Piece | Count | Style | Size (mm) | Details | Materials |
|---|---|---|---|---|---|
| 3-seat sofa | 1 | contemporary, rounded arms, low back | w: 2400; d: 950; h: 780; seat_h: 450 **[inferred, 50 %]** - ≈261 px wide at the back-wall scale | rounded track arms, tight back, loose brown scatter cushions, plinth/hidden legs **[visible, 75 %]** - visible | ivory bouclé, chocolate velvet cushions **[inferred, 60 %]** - texture and colour |
| long sofa | 2 | same family as sofa_back | w: 2600; d: 950; h: 780 **[assumed, 40 %]** - only foreshortened ends visible | ivory seat with chocolate frame/arms, patterned lumbar cushions **[visible, 70 %]** - left and right | bouclé + velvet **[inferred, 55 %]** - texture |
| tub armchair | 4 | rounded shell, deep seat | w: 850; d: 850; h: 760 **[assumed, 45 %]** - proportion to the sofas | one at each corner of the seating rectangle **[visible, 80 %]** - 2 at the back corners, 2 cut by the frame at the front | chocolate bouclé/velvet #4D3A31 **[visible, 75 %]** - sampled |
| block coffee table | 2 | monolithic marble on recessed metal plinth | front: w: 1500; d: 1100; h: 380; back: w: 1300; d: 800; h: 380 **[assumed, 40 %]** - Neufert: coffee table ≈ sofa seat height minus 50-100 mm | mitred marble block, plinth recessed ≈50 mm, bronze tray on top **[visible, 75 %]** - visible | white-grey veined marble, PVD bronze plinth **[inferred, 60 %]** - veins and metal sheen |
| round pouf | 2 | drum | d: 500; h: 420 **[assumed, 50 %]** - typical | chevron woven fabric **[visible, 80 %]** - pattern visible | brown/ivory jacquard **[visible, 70 %]** - pattern |
| round side table with table lamp | 2 | drum, dark | d: 450; h: 550 **[assumed, 45 %]** - typical; top level with the sofa arm | pleated cream lamp shades **[visible, 75 %]** - visible | dark walnut / bronze **[inferred, 50 %]** - colour #362820 |
| sculptural glass chandelier | 1 | flowing glass ribbons on thin rods | w: 1800; h: 1400; drop_from_ceiling: 2000 **[inferred, 45 %]** - ≈ width of the relief | clear textured glass on dozens of fine rods **[visible, 85 %]** - visible | cast glass, brass rods **[inferred, 60 %]** - sheen |
| area rug | 1 | abstract, low pile | w: 4000; d: 6000 **[assumed, 40 %]** - covers the whole seating area | grey-beige abstract pattern **[visible, 80 %]** - visible | wool/viscose **[assumed, 40 %]** - typical |


## 4. Furniture - construction
_fabrication is not visible in a render: everything below is [inferred]/[assumed] from standard upholstery and joinery practice_

**sofas / armchairs**
- frame: kiln-dried beech or pine frame 25-30 mm + 18 mm birch plywood rails; curved arms in laminated plywood **[assumed, 50 %]** - standard upholstery practice
- suspension: elastic webbing or no-sag springs at 100-120 mm centres **[assumed, 50 %]** - standard
- padding: seat HR foam 35-40 kg/m³, 120-150 mm; back 25-30 kg/m³ wrapped in polyester wadding **[assumed, 50 %]** - standard
- joints: dowel + glue + corner blocks, staples for webbing **[assumed, 50 %]** - standard
- sequence: frame → webbing/springs → foam → wadding → cutting & sewing cover → upholstery → plinth & glides → cushions

**marble block coffee tables**
- frame: 18 mm MDF/plywood carcass, 20 mm marble mitred 45° and bonded with epoxy **[inferred, 50 %]** - thin uniform edges, no visible solid block weight
- plinth: 1.5 mm stainless steel PVD bronze, set back 50 mm **[inferred, 55 %]** - shadow line under the block
- sequence: carcass → marble cutting + mitres → bonding & polishing → plinth → felt pads

**wall panelling**
- frame: walnut veneer on 18 mm MDF, French cleats, 10 mm shadow joints **[inferred, 60 %]** - dark lines between panels
- sequence: battens → cleats → panels → LED channel in the joints → edging

**wave relief**
- frame: GRG or CNC gypsum panels ≈1200×600, max relief 150 mm, on a steel or timber stud wall; joints filled and painted **[inferred, 50 %]** - no joints visible -> filled and painted
- sequence: 3D model → CNC moulds → casting → fixing → jointing → paint → edge LED


## 5. Furniture layout (vs. Neufert)
- Type: closed symmetric rectangle (traditional majlis U + back sofa) around two tandem coffee tables **[visible, 90 %]** - plan reading of the image
- Zones: one conversation zone; no TV; focal wall opposite the entrance **[inferred, 75 %]** - nothing faces a screen
- Circulation: entrance on the axis from the camera side, aisles of ≈0.9-1.0 m between side sofas and the tables **[inferred, 50 %]** - space between tables and side sofas
- Doors / windows: windows behind the left curtains; entrance assumed on the axis behind the camera **[inferred, 50 %]** - curtains on the left only
- sofa to coffee table: 900 **[inferred, 45 %]** - visible gap
- across side sofas: 3300 **[inferred, 40 %]** - front edge to front edge
- neufert check: Neufert: 400-450 mm sofa-to-table for reach; 600-900 mm as a walkway; conversation distance up to ≈3.0-3.5 m. Here the gap is a walkway (good for a majlis with serving), but the tables are out of reach for people on the side sofas: the poufs and side tables compensate.


## 6. Lighting
- **general:** two linear magnetic tracks in the perimeter band, one per long side, with linear modules and spots **[visible, 80 %]** - black lines with lit segments top-left/top-right; cove (indirect) light at the edge of the central tray **[visible, 80 %]** - glow along the tray edge
- **task:** two table lamps on the side tables **[visible, 90 %]** - visible
- **accent:** vertical LED strips grazing the wave relief and the fluted strips **[visible, 85 %]** - bright vertical lines at the relief edges; linear bronze wall lights in the dark niches **[visible, 70 %]** - vertical light in each niche
- **decorative:** sculptural glass chandelier on the axis **[visible, 95 %]** - visible
- **CCT:** 2700-3000 **[inferred, 75 %]** - warm-yellow glow of every source K

**Lumen method** (`lighting_lumen_method`, assumed): target **200 lx** ().  
Room 9000×6000 mm, ceiling 4000 mm, work plane 750 mm, reflectance medium, MF 0.8.  
K = 1.108, UF = 0.477 → required **28302 lm** → **** × 900 lm downlights (), achieved  lx,  W/m².
- Downlight equivalent: 32 × 900 lm (4 × 8, spacing 1125 × 1500) -> 203 lx, 5.3 W/m²

**Scheme matching the image:**
- tracks: 2 tracks × 8 m, each 4 linear modules 600 mm (900 lm) + 8 spots (900 lm) = 21,600 lm -> E = 21600·0.477·0.8/54 ≈ 152 lx
- cove: tray perimeter ≈ 2×(7+4) = 22 m × 800 lm/m = 17,600 lm, indirect UF ≈ 0.20 -> ≈ 52 lx
- total_general_lux: 204
- tag: inferred
- confidence: 0.5
- note: the UF of indirect cove light and of track modules are representative values; confirm with DIALux/Relux and the manufacturer photometry


## 7. Ceilings
- Levels: name: perimeter band; drop_mm: 350; width_mm: 1000; finish: gypsum board, matt white **[inferred, 50 %]** - band wider than the linear track, step at the tray; name: central tray; drop_mm: 0; finish: gypsum board, matt warm white **[inferred, 55 %]** - lit by the cove
- Details: recessed linear track 50 mm wide flush in the band soffit **[visible, 75 %]** - black lines; cove with lip at the tray edge (light washes the tray soffit) **[visible, 75 %]** - glow line
- Cornices: none - shadow-gap junctions instead of classical cornices **[visible, 80 %]** - clean edges


## 8. Kitchen
n/a


## 9. Facade
n/a


## 10. Columns and ornament (sections in cm, ready for followme)
- Classical order: n/a
- Ornament: modern ornament: parametric wave relief, reeded (fluted) strips, shadow reveals **[visible, 85 %]** - visible

**Profile - ceiling band with cove and recessed track** **[inferred 45 %]**  
Origin: tray soffit at the tray edge; x toward the wall, y up (negative = below the tray). Path (followme): rectangle of the tray edge (followme along the tray perimeter).  
Points (cm, closed):

```
(0,-35) (28.5,-35) (28.5,-28) (33.5,-28) (33.5,-35) (100,-35) (100,-18) (1.2,-18) (1.2,-14) (0,-14)
```

**Profile - reed (one flute of the fluted strip)** **[inferred 50 %]**  
Origin: back of the board, left edge of the reed. Path (followme): vertical line, floor to ceiling; repeat every 3.0 cm.  
Points (cm, closed):

```
(0,0) (0,1.8) (0.2,2.55) (0.75,3.1) (1.5,3.3) (2.25,3.1) (2.8,2.55) (3,1.8) (3,0)
```

**Profile - shadow joint between walnut panels (the 10 × 18 mm void)** **[inferred 55 %]**  
Origin: wall face at the left panel edge; x along the wall, y out of the wall. Path (followme): vertical joint, panel module ≈ 600 mm.  
Points (cm, closed):

```
(0,0) (1,0) (1,1.8) (0,1.8)
```


## 11. Exterior
n/a


## 12. Gaps
**Cannot be known from the image:**
- real room size (L × W × H): every size here comes from one reference (sofa seat) **[visible, 100 %]** - no door, tile or step visible
- where the entrance and the windows are **[visible, 100 %]** - behind the camera / behind the curtains
- floor material under the rug **[visible, 100 %]** - hidden
- what the relief is made of (GRG, gypsum, Corian, stone) **[visible, 100 %]** - render material
- the chandelier model and size **[visible, 100 %]** - custom piece
- type of the ceiling lights (magnetic track or recessed linear) and the HVAC grilles **[visible, 100 %]** - no grilles visible
- actual fabric and veneer species **[visible, 100 %]** - render textures

**To raise the accuracy, please provide:**
1. the room plan with dimensions and the entrance/window positions (DWG or a sketch)
2. the clear ceiling height and the slab/beam depth
3. photos of the real materials or the supplier's names
4. the exact sofa models or their dimensions
