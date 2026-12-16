---
name: photoreal-modeling
description: Modelling everything so it looks real before any render - furniture, chairs, tables, sofas, cushions, beds, doors, worktops, glass, metal and fabrics - with real dimensions, real edges (eased, bevelled, bullnose, rounded upholstery with a pillow puff), separate parts with true gaps and thicknesses, smooth curves, real-scale material textures (wood grain along the board, marble slabs, travertine, terrazzo, concrete, limewash, linen, boucle, leather) painted by make_texture, small imperfections, and a per-category realism checklist. Uses chair, table, rounded_box, sofa, armchair, bed, curtains, make_texture, define_material, set_material, model-performance and capture_view. Triggers - realistic, photoreal, real looking, realism, detailed furniture, chair, table, edges, rounded edges, bevel, cushion, upholstery, texture, wood grain, marble texture, fabric texture, واقعي، واقعية، أثاث واقعي، كراسي، طاولة، حواف واقعية، حواف مدورة، شطف، خامات واقعية، ملمس، تكسجر، عروق الخشب، رخام، قماش.
---
# Photoreal modelling (النمذجة الواقعية لكل شيء)

> بالعربية: هذه المهارة تجعل كل شيء في النموذج يبدو حقيقياً قبل الرندر: الأثاث والكراسي والطاولات والكنب
> والأبواب والأسطح. تستعمل أبعاداً حقيقية، وحوافاً حقيقية (مكسورة أو مشطوفة أو مدوّرة، ووسائد منفوخة قليلاً)،
> وقطعاً منفصلة بفواصل وسماكات حقيقية. والخامات صور حقيقية بمقياسها الصحيح: عروق الخشب على طول اللوح،
> ورخام، وترافرتين، وتيرازو، وخرسانة، وجص، وكتان، وبوكليه، وجلد. وتضيف عيوباً صغيرة مقصودة، وقائمة فحص لكل نوع.

## When to use
- Always, for anything the client will see close up: furniture, kitchens, bathrooms, joinery, doors, finishes.
- Rule from `architect-workflow`: never let the render hide modelling errors — the SketchUp model itself must look
  real in `capture_view`.

## Engineering standards (real sizes and real edges)
| Object | Real dimensions | Real edge | Source |
|---|---|---|---|
| Dining chair | seat 450–480 high, 450–500 wide, 500–560 deep; back 850–950 | upholstery radius 25–40 + 10–15 % puff; wood seat eased 4–6 | Panero & Zelnik; typical practice |
| Armchair / lounge | seat 400–430, depth 750–900 | cushions radius 40–60, puff 15–25 % | Panero & Zelnik |
| Bar / counter stool | seat 740–780 for 1050 bar, 620–660 for 900 counter | seat bullnose; legs splayed 80–120 | typical practice |
| Dining / coffee / side / console table | 740–760 / 400–450 / 500–600 / 780–820 high | top eased 2–3 mm, or bullnose = half the thickness | Neufert |
| Table top | wood 30–45, stone 20–30, sintered 12 (mitred apron) | eased 2–3 mm, never razor sharp | typical practice |
| Knee clearance | ≥ 610–650 mm under a dining apron | — | Panero & Zelnik |
| Cabinet fronts, doors | 18–22 mm, gaps 2–3 mm | edges 1–2 mm radius | typical practice (`furniture-joinery`) |
| Mattress / cushions / pillows | mattress 200–280 thick; seat cushion 80–150 | radius 30–60, puff 10–25 % | typical practice |
| Glass | 6–12 mm (tables 10–12, shelves 8) | polished edge | typical practice |
| Curved parts | 24–48 segments for visible circles, 12–16 for hidden ones | soft + smooth edges | SketchUp practice (`model-performance`) |
| Texture scale | wood 1200 × 600 (150 mm boards), marble slab 1200, tiles 600, fabric 100–150, plaster 1500 | — | `make_texture` defaults (typical) |

## Expert design rules
1. **No sharp boxes for soft or touched things.** Cushions, mattresses, seats, ottomans → `rounded_box` (radius
   30–60, bulge 0.1–0.25). Table tops, worktops, shelves → eased 2–3 mm or bevel (`table` `edge`, `rounded_box`
   radius 3, segments 2).
2. **Separate parts, real gaps**: seat, frame, legs, back, cushions, handles each a group; 2–3 mm between fronts,
   5–10 mm between cushions, legs set in 40–80 mm from the top edge.
3. **Taper and splay**: chair and table legs taper (bottom ≈ 65–75 % of top); stool legs splay out; nothing is a
   perfect vertical box.
4. **Materials as textures, at real scale**: `make_texture` → material at the right `tile_mm`; wood grain runs along
   the board/plank length (rotate the texture with the part); one material per finish, reused everywhere.
5. **Colour realism**: no pure white or black; woods with two tones (base + grain); stone with veins or pores;
   fabrics slightly darker in the creases (puff shading comes from the geometry).
6. **Controlled imperfection**: cushions turned 2–5°, a throw folded over an arm, books not aligned, curtains with
   folds (`curtains`), a rug slightly off-axis — perfect alignment reads as CGI.
7. **Light shows realism**: check every piece with shadows on (`set_shadows`) at a low sun; soft edges catch
   highlights, sharp boxes do not.
8. **Performance**: repeated chairs and stools as the same builder call (components where possible); swap very
   heavy downloaded models to proxies while designing (`model-performance`).

## Builders and calculators
```json
{"tool": "build", "builder": "chair",
 "params": {"origin": [0, -600, 0], "style": "upholstered", "width": 480, "depth": 540, "back_height": 900,
            "recline": 10, "fabric": "fabric_boucle", "wood": "walnut"}}
```

```json
{"tool": "build", "builder": "table",
 "params": {"origin": [0, 0, 0], "shape": "rect", "length": 1800, "width": 900, "height": 750, "top_thickness": 40,
            "edge": "eased", "base": "legs", "top_material": "oak", "base_material": "oak"}}
```

```json
{"tool": "build", "builder": "table",
 "params": {"origin": [3000, 0, 0], "shape": "round", "length": 1200, "height": 750, "edge": "bullnose",
            "base": "pedestal", "top_material": "marble_carrara", "base_material": "walnut"}}
```

```json
{"tool": "build", "builder": "chair",
 "params": {"origin": [0, 2000, 0], "style": "bar_stool", "seat_height": 650, "width": 420, "depth": 420,
            "fabric": "leather_cognac", "wood": "oak", "metal": "brass_brushed"}}
```

```json
{"tool": "build", "builder": "rounded_box",
 "params": {"origin": [0, 3000, 430], "size": [650, 620, 140], "radius": 45, "bulge": 0.15, "material": "fabric_linen",
            "name": "Sofa seat cushion"}}
```

Textures (MCP tool, runs on your computer and defines the material in SketchUp):
```json
{"tool": "make_texture", "kind": "wood", "name": "WOOD_WALNUT_NATURAL_MATTE", "base": "#76543D", "second": "#4A3324"}
```
```json
{"tool": "make_texture", "kind": "marble", "name": "MARBLE_WHITE_HONED", "base": "#EEEAE3", "second": "#8E8A86"}
```
Kinds: wood, marble, travertine, terrazzo, concrete, plaster, fabric, boucle, leather. Images are seamless and
saved in `Documents/MzoryTextures` (`SKETCHUP_MCP_TEXTURES` changes it); then `set_material` with the name.
For a real photo texture (a client's marble slab), use `define_material` with its `texture_path` and `tile_mm`.

Bedroom pieces and props built the same way (see `bedroom-design`): `nightstand`, `dresser`, `bed_bench`,
`bedroom_room`, and `styling_props` (kitchen_counter, bedside, dresser, coffee_table, shelf). Kitchen fronts from
`kitchen_run` / `kitchen_island` have eased 1.5 mm edges and the worktop an eased 3 mm stone nosing.

## Procedure
1. Block the room; place furniture with clearances (`interior-design`, `furniture_clearances`).
2. Replace boxes with realistic builders: `chair`, `table`, `sofa`/`armchair` + `rounded_box` cushions, `bed`,
   `curtains`, joinery builders with gaps.
3. Make the materials: `make_texture` for wood, stone, plaster and fabrics in the palette colours
   (`interior-color-design`); name them `CATEGORY_MATERIAL_COLOUR_FINISH`; `set_material`.
4. Add imperfection and styling (`classical-accessories-styling` / `interior-design`).
5. `model-quality-control` (no clashes, legs on the floor, nothing floating) → `capture_view` close-ups with
   shadows → fix → `architectural-photography` → `sketchup-to-blender` for the render.

## Realism checklist
- [ ] Every soft object rounded and slightly puffed; every hard edge eased, never razor sharp.
- [ ] Real thicknesses: tops 30–45, glass 6–12, fronts 18–22, rugs 10–15 mm above the floor.
- [ ] Legs tapered/splayed, set in from the edges; feet touch the floor exactly.
- [ ] Textures at real scale, grain along the length, no stretched or tiny repeating patterns.
- [ ] No pure white/black; no two materials of the same name with different colours.
- [ ] A few intentional imperfections; shadows on in the check images.

## Common mistakes
- Chairs and sofas as sharp boxes with a colour; tables with 1 mm "paper" tops or 100 mm slabs.
- Wood texture running across a long board, or a marble texture tiling every 300 mm.
- Everything perfectly aligned and centred; no soft shadows anywhere.

## Sources
- Julius Panero & Martin Zelnik, *Human Dimension & Interior Space*, Watson-Guptill (seating and table dimensions)
- Neufert, *Architects' Data*, 4th ed., Wiley-Blackwell
- SketchUp Ruby API – `Geom::PolygonMesh`, `Entities#add_faces_from_mesh`, soft/smooth edges, `Texture#size=` – https://ruby.sketchup.com/
- 2ez4gcx/sketchup-mcp (MIT) – rounded-mesh and soften technique for furniture – https://github.com/2ez4gcx/sketchup-mcp
