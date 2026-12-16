---
name: materials-and-realism
description: Making SketchUp 2022 models look real - SketchUp 2022 has no PBR (Photoreal/PBR materials arrived in SketchUp 2025), so realism comes from correct colours, textures at real-world scale, transparent glass, a separate material per element, bevels and reveals, no z-fighting, texture positioning and the user's own photos via define_material; includes the full table of material library keys with the real finish each one represents, palettes for modern, classical, Japandi and Mediterranean villas, and notes for V-Ray, Enscape and D5 rendering. Triggers - materials, textures, finishes, realistic, render, palette, خامات، مواد، تشطيبات، واقعية، ألوان، ملمس، رندر.
---
# Materials and realism (الخامات والواقعية)

> بالعربية: كيف نجعل نموذج سكتش أب 2022 واقعياً: ألوان صحيحة، ملمس بمقاسه الحقيقي، زجاج شفاف، مادة منفصلة لكل
> عنصر، حواف مشطوفة، منع تداخل الأسطح، واستخدام صور المستخدم كخامات؛ مع جدول كامل لمفاتيح المواد ولوحات ألوان للفلل الحديثة والكلاسيكية.

## When to use
- After the geometry of a room/facade is built, before scenes and images.
- When the user asks for a style (modern, classical, Japandi, Mediterranean) or gives a photo of a finish.

## Engineering standards (what SketchUp 2022 can and cannot do)

| Fact | Consequence | Source |
|---|---|---|
| SketchUp 2022 materials = colour + optional texture image + opacity; no reflection/roughness/normal maps | realism in the viewport comes from colour, texture scale and light/shadow | SketchUp Help – Materials – https://help.sketchup.com/en/sketchup/adding-colors-and-textures-materials |
| PBR ("Photoreal Materials") were introduced in **SketchUp 2025.0** | do not promise PBR inside SketchUp 2022; use a renderer for reflections | SketchUp 2025.0 release notes – https://help.sketchup.com/en/release-notes/sketchup-desktop-20250 |
| A texture has a real-world size (`tile_mm`) | a 600 × 600 tile must repeat every 600 mm (two tiles per 1200 texture here) | `core/materials.rb` |
| Textures can be positioned/rotated per face (Position Texture tool) | align grout lines with room corners, wood grain along the plank | SketchUp Help – Positioning Textures – https://help.sketchup.com/en/sketchup/positioning-textures |
| Opacity (alpha) < 1 makes a material translucent | glass 0.2–0.35, frosted 0.6–0.7 | `core/materials.rb` |

### Library keys (`list_materials`) and the real finish they stand for
Textures are procedurally generated (no licence issues). "tile" = size of one texture image in the real world.

| key | category | texture / colour | real finish & use |
|---|---|---|---|
| `concrete` | structure | 1200 x 1200 mm tile | cast-in-place RC (columns, beams, slabs, footings) |
| `concrete_fair_face` | structure | 2400 x 1200 mm tile | exposed architectural concrete, tie-hole panels 2.4 x 1.2 m |
| `concrete_lean` | structure | 800 x 800 mm tile | blinding / lean concrete under footings |
| `rebar_steel` | structure | plain colour #5C483A | reinforcement bars (structural detail views) |
| `steel_structural` | structure | plain colour #4A4E54 | painted structural steel (beams, canopies) |
| `polyethylene_sheet` | structure | plain colour #282E34, opacity 0.85 | DPM / polythene under slabs |
| `waterproofing` | structure | plain colour #202022 | bitumen membrane, roof and basement waterproofing |
| `insulation_xps` | structure | plain colour #78AACD | XPS boards (roof, foundation edges) |
| `insulation_rockwool` | structure | plain colour #CDB478 | mineral wool in cavities / partitions |
| `screed` | structure | 1500 x 1500 mm tile | sand-cement screed, roof falls |
| `soil` | site | 2000 x 2000 mm tile | excavated / natural soil |
| `gravel` | site | 800 x 800 mm tile | gravel bed, roof ballast, landscape |
| `block_concrete` | masonry | 800 x 400 mm tile | Iraqi concrete hollow block 400x200 before plaster |
| `brick_red` | masonry | 1000 x 600 mm tile | red clay brick (traditional / industrial look) |
| `brick_yellow` | masonry | 1000 x 600 mm tile | yellow brick (traditional Iraqi طابوق facades) |
| `stone_limestone` | masonry | 1200 x 600 mm tile | limestone cladding and copings (local Kurdistan stone look) |
| `stone_travertine` | masonry | 1200 x 600 mm tile | travertine cladding and paving |
| `stone_rubble` | masonry | 1500 x 1000 mm tile | rubble stone walls, mountain-village style |
| `plaster_white` | finish | 1500 x 1500 mm tile | gypsum / lime plaster, white (interiors) |
| `plaster_cement` | finish | 1500 x 1500 mm tile | cement render (exterior, before paint) |
| `paint_warm_white` | finish | plain colour #F4EFE4 | emulsion paint, warm white |
| `paint_greige` | finish | plain colour #CCC2B2 | emulsion paint, greige (modern / Japandi) |
| `paint_sage` | finish | plain colour #A8B49E | emulsion paint, sage green |
| `paint_navy` | finish | plain colour #2C3A54 | emulsion paint, navy accent wall |
| `paint_terracotta` | finish | plain colour #BA6C4E | emulsion paint, terracotta (Mediterranean) |
| `gypsum_board` | finish | plain colour #F6F6F2 | gypsum ceiling / partition board |
| `stucco_ornament` | finish | plain colour #F0EADC | cornices, ceiling roses, classical mouldings |
| `gold_leaf` | finish | plain colour #C9A452 | gilding on classical mouldings (use sparingly) |
| `marble_carrara` | stone | 1200 x 1200 mm tile | white Carrara-type marble floors, counters, cladding |
| `marble_nero` | stone | 1200 x 1200 mm tile | black marble (Nero Marquina type) accents |
| `marble_beige` | stone | 1200 x 1200 mm tile | beige marble (Crema-type) floors |
| `granite_black` | stone | 600 x 600 mm tile | black granite worktops, stair treads |
| `quartz_white` | stone | 800 x 800 mm tile | engineered quartz worktops |
| `porcelain_600` | tile | 1200 x 1200 mm tile | 600x600 porcelain floor tile, beige |
| `porcelain_grey_600` | tile | 1200 x 1200 mm tile | 600x600 porcelain floor tile, grey |
| `ceramic_wall_white` | tile | 600 x 600 mm tile | 300x600 ceramic wall tile (bathroom, kitchen) |
| `mosaic_blue` | tile | 300 x 300 mm tile | glass mosaic (pools, showers) |
| `terrazzo` | tile | 800 x 800 mm tile | terrazzo floors (cast or tiles) |
| `oak` | wood | 1200 x 200 mm tile | oak veneer / solid oak joinery |
| `oak_light` | wood | 1200 x 200 mm tile | light oak (Japandi, Scandinavian) |
| `walnut` | wood | 1200 x 200 mm tile | walnut veneer (luxury joinery, doors) |
| `oak_floor` | wood | 2400 x 800 mm tile | oak plank flooring |
| `parquet_basketweave` | wood | 600 x 600 mm tile | basket-weave parquet (classical) |
| `wood_painted_white` | wood | plain colour #F2F0EA | painted timber (classical doors, panelling) |
| `mdf_lacquer_white` | wood | plain colour #F6F5F2 | lacquered MDF kitchen / wardrobe fronts, white |
| `mdf_lacquer_sage` | wood | plain colour #96A48C | lacquered MDF fronts, sage |
| `mdf_lacquer_navy` | wood | plain colour #28344C | lacquered MDF fronts, navy |
| `aluminium_dark` | metal | plain colour #383A3E | anthracite aluminium window / door frames |
| `aluminium_silver` | metal | plain colour #BABCBE | natural anodised aluminium |
| `steel_black` | metal | plain colour #1C1C1E | black steel (railings, frames, industrial) |
| `stainless` | metal | plain colour #C4C6C8 | stainless steel (sinks, appliances, handrails) |
| `brass_brushed` | metal | plain colour #B6965C | brushed brass (handles, lights, trims) |
| `chrome` | metal | plain colour #D6D8DC | chrome (taps, fittings) |
| `wrought_iron` | metal | plain colour #282624 | wrought-iron balustrades and gates (classical) |
| `glass_clear` | glass | plain colour #AAC8D6, opacity 0.25 | clear double glazing |
| `glass_tinted` | glass | plain colour #5A6E78, opacity 0.45 | tinted / solar-control glass |
| `glass_frosted` | glass | plain colour #E4EAEC, opacity 0.7 | frosted / sandblasted glass (bathrooms) |
| `mirror` | glass | plain colour #C8D2D6 | mirror |
| `fabric_linen` | fabric | 300 x 300 mm tile | linen upholstery, curtains |
| `fabric_boucle` | fabric | 250 x 250 mm tile | boucle upholstery |
| `fabric_velvet_green` | fabric | plain colour #345444 | green velvet upholstery |
| `fabric_velvet_blue` | fabric | plain colour #2A3E64 | blue velvet upholstery |
| `leather_cognac` | fabric | plain colour #92542E | cognac leather |
| `rug_wool` | fabric | 1000 x 1000 mm tile | wool rug |
| `roof_tile_terracotta` | roof | 900 x 900 mm tile | clay roof tiles (Mediterranean) |
| `roof_tile_grey` | roof | 900 x 900 mm tile | grey concrete roof tiles |
| `roof_tiles_flat` | roof | 1200 x 1200 mm tile | flat roof tiles / roof pavers |
| `grass` | site | 2000 x 2000 mm tile | lawn |
| `asphalt` | site | 2000 x 2000 mm tile | asphalt road / drive |
| `paver_concrete` | site | 1200 x 1200 mm tile | interlocking concrete pavers (drives, yards) |
| `water_pool` | site | plain colour #46A0C4, opacity 0.6 | pool / fountain water |
| `foliage` | site | plain colour #406634 | tree / shrub leaves (simple massing) |
| `bark` | site | plain colour #584230 | tree trunks |
| `light_emitter` | light | plain colour #FFFAE8 | glowing light surface (renderers: make emissive) |
| `light_warm_glow` | light | plain colour #FFD696, opacity 0.9 | warm lamp shade / LED strip glow |
| `appliance_black` | misc | plain colour #18181A | black appliances, glass ceramic hobs |
| `porcelain_sanitary` | misc | plain colour #F8F8F6 | WC, basin, bathtub |
| `plastic_white` | misc | plain colour #ECECEC | switches, sockets, plastic parts |
| `sand` | earth | plain colour #D6C49C | sand blinding / bedding layers under slabs |
| `upvc_grey` | misc | plain colour #9A9EA3 | uPVC rainwater and drain pipes |
| `steel_white` | metal | plain colour #E8E8E4 | white powder-coated steel (garage doors, railings) |
| `granite_grey` | stone | 600 x 600 mm tile | grey granite plinths, steps, kerbs |
| `fabric_sheer` | fabric | #F4F1EA, 45 % opacity | voile / sheer curtains |
| `cotton_white` | fabric | plain colour #F2EFE8 | bedding, white upholstery |
| `felt_black` | fabric | plain colour #2B2B2B | acoustic felt behind slat walls |
| `rubber_black` | misc | plain colour #141414 | gaskets, rubber, tyre-black details |

Missing a finish? `define_material` with a hex colour, or with the user's own photo:
```json
{"name": "Duhok limestone (client sample)", "texture_path": "C:/Users/<user>/Pictures/stone.jpg", "tile_mm": [600, 300]}
{"name": "Paint RAL 9010", "color": "#F1ECE1"}
{"name": "Glass bronze", "color": "#6E5A46", "alpha": 0.35}
```
`tile_mm` = the real size the photo covers (measure it: a photo of 4 tiles of 600 mm → `[1200, 1200]`).
Crop the photo square, straight-on, evenly lit, and make it seamless (offset + clone) before use.

## Expert design rules
1. **One material per real element.** Wall plaster, skirting, door leaf, door frame, handle, glass, sill – each its
   own group with its own material. This is what makes a model read as built, and what renderers need.
2. **Scale is everything.** Wrong texture scale is the first thing that makes a model look fake: bricks
   ≈ 240 × 75 mm with 10 mm joints, blocks 400 × 200, floor planks 150–200 mm wide, tiles 600 × 600 / 600 × 1200.
3. **Colour realism:** avoid pure white (#FFFFFF) and pure black; real white paint is around #F2EFE8, real black
   steel around #1E1E1E. Desaturate: real materials are rarely saturated.
4. **Glass** = `glass_clear` on a separate 6–24 mm thick pane inside a frame; never paint a wall face with glass.
5. **Edges:** real objects have bevels and reveals. Use 5–10 mm chamfers on counters, shadow gaps (10–20 mm reveals)
   between wall and ceiling, skirting 80–120 mm, door architraves 60–90 mm, window sills projecting 30–50 mm.
6. **No z-fighting:** two faces in the same plane flicker. Offset finishes by ≥ 2–5 mm (rug 10 mm above floor,
   cladding as a separate layer 20–30 mm off the block wall), or delete the face underneath.
7. **Textures, not flat colours**: `make_texture` paints seamless wood, stone, plaster and fabric textures at
   real scale and defines the material (`photoreal-modeling`).
8. **Round the soft things**: cushions, mattresses, ottomans and table tops get real rounded edges with
   `rounded_box` (one smoothed mesh), not a box with lines.
9. **Soften curved geometry** (smooth edges on cylinders, mouldings) and hide construction edges in presentation
   styles.
10. **Weathering** outside: plinth slightly darker (`plaster_cement`), limestone copings, darker grout on pavers.
11. **Restraint:** 3 main materials + 1 accent per space reads as designed; 8 materials read as a showroom.

## Palettes (starting points – adjust with the client)
| Style | Walls | Floors | Joinery / accents | Exterior |
|---|---|---|---|---|
| Modern villa | `paint_warm_white`, `paint_greige` | `porcelain_grey_600`, `porcelain_600` (large format) | `walnut`, `aluminium_dark`, `steel_black` | `plaster_white` render, `stone_limestone` bands, `aluminium_dark` frames, `glass_tinted` |
| Classical (neo-classical) | `paint_warm_white`, `stucco_ornament` cornices | `marble_carrara` + `marble_nero` borders, `parquet_basketweave` | `wood_painted_white`, `brass_brushed`, `gold_leaf` (sparingly), `fabric_velvet_blue` | `stone_limestone`, `stone_travertine`, `wrought_iron`, `roof_tile_terracotta` |
| Japandi | `paint_greige`, `plaster_white` | `oak_floor`, `oak_light` | `oak_light`, `fabric_linen`, `fabric_boucle`, `steel_black` details | `plaster_cement`, `oak` cladding, `steel_black` |
| Mediterranean | `plaster_white`, `paint_terracotta` accents | `terrazzo`, `porcelain_600`, `mosaic_blue` in wet areas | `oak`, `wrought_iron`, `fabric_linen` | `plaster_white`, `roof_tile_terracotta`, `stone_rubble` garden walls, `water_pool` |
| Traditional Kurdish / Iraqi | `plaster_white`, lime-wash | `stone_limestone`, `terrazzo` | `walnut` doors, `brass_brushed` | `stone_rubble`, `brick_yellow`, `wrought_iron` (verify with the client) |

## Builders and calculators
Most builders take a `material` (or several) parameter with these keys. After building:
```json
{"tool": "set_material", "ids": [123, 124], "material": "stone_limestone"}
{"tool": "define_material", "name": "Client marble", "texture_path": "D:/samples/marble.jpg", "tile_mm": [1200, 600]}
```
Room finish quantities for these materials: `calculate qto_room_finishes` (see `quantity-takeoff`).

## Procedure
1. Agree the palette with the user (table above), list it back with keys.
2. Apply per tag: walls, floors, ceilings, openings, joinery, facade – `set_material` on the ids from `list_entities`.
3. `capture_view` (eye level, shadows on) and inspect: scale, z-fighting, colour harmony.
4. Fix texture scale with `define_material` (`tile_mm`) or ask the user to align with Position Texture where
   joints must start at a corner.
5. For final images: export to the renderer (below) or use SketchUp styles + shadows (`scenes-and-presentation`).

## Realism checklist
- [ ] every visible element has a real material (no default white/blue faces)
- [ ] texture scale checked against a known size (tile, brick, plank)
- [ ] glass transparent, frames dark/metal, sills and drips present
- [ ] skirting, architraves, cornices / shadow gaps
- [ ] bevels on worktops, stair nosings, furniture
- [ ] no coplanar faces; finishes offset 2–5 mm
- [ ] landscape: grass, pavers, trees, ground under the building (`ground_plane`)
- [ ] shadows on, Duhok location, realistic date/time

## Renderers (outside SketchUp 2022)
- **V-Ray, Enscape, D5 Render** all work from the SketchUp model. Keep: one material per element, clear material
  names ("Floor - porcelain 600 grey"), real-scale textures, and glass as thin solids – they then map well to the
  renderer's material editor where reflection, roughness and bump are added.
- Mark lamps with `light_emitter` / `light_warm_glow` so they are easy to convert to emissive materials.
- Check the renderer's own documentation for which SketchUp versions it supports before installing.

## Verify
- `capture_view` at eye level (1.6 m) and close-up (1–2 m from a wall) – tile and brick joints must look right.
- `model_info` → `materials_in_model`: no stray "Material1", "<auto>" or duplicated colours.

## Common mistakes
- Painting the whole group instead of each part (doors and frames the same colour).
- Textures 10× too big or small; wood grain running across planks.
- Glass on a face of the wall; transparent walls.
- Pure saturated colours; too many materials.
- Expecting reflections or PBR inside SketchUp 2022.

## Sources
- SketchUp Help Center – Materials, Textures, and Environments – https://help.sketchup.com/en/sketchup/adding-colors-and-textures-materials
- SketchUp Help Center – Positioning Textures – https://help.sketchup.com/en/sketchup/positioning-textures
- SketchUp Help Center – Choosing a Style – https://help.sketchup.com/en/sketchup/choosing-style
- SketchUp 2025.0 release notes (Photoreal / PBR materials) – https://help.sketchup.com/en/release-notes/sketchup-desktop-20250
- SketchUp Ruby API – Material, Texture – https://ruby.sketchup.com/
- Typical finish sizes (tiles, bricks, planks): manufacturers' standard formats; rules of thumb in this skill are professional practice, not codes.
