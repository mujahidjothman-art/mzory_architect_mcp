---
name: scenes-and-presentation
description: Presenting the SketchUp model like an architectural office - camera heights (eye level 1.5-1.6 m), two-point perspective, field of view, a standard scene set (site/aerial, four elevations, plan, eye-level street and interior views, section-like views by hiding tags), sun and shadows for Duhok with a solar table, styles, exporting images and ideas for a presentation sheet; uses presentation_scenes, view_preset, set_camera, set_shadows, create_scene and capture_view. Triggers - scenes, views, camera, shadows, presentation, render, export image, مشاهد، لقطات، كاميرا، ظلال، رندر، إخراج، عرض المشروع، صور.
---
# Scenes and presentation (المشاهد والإخراج)

> بالعربية: كيف نُخرج المشروع بصور احترافية: ارتفاع عين المشاهد 1.5–1.6 م، منظور بنقطتي تلاشي، زاوية الرؤية،
> مجموعة مشاهد قياسية (جوية، واجهات، مسقط، منظور شارع، داخلي)، الظلال حسب شمس دهوك، الأنماط، وتصدير الصور ولوحة العرض.

## When to use
- When the model (or a stage of it) is ready to show, and to check daylight/shadows during design.
- When the user asks for images, scenes, a sheet, an animation path or a render.

## Engineering standards (camera and sun facts)

| Item | Value | Source |
|---|---|---|
| Standing eye height | 1.5–1.7 m (use **1.6 m**) | rule of thumb / typical practice; `view_preset eye_level` uses 1.6 m |
| Seated eye height (interiors, majlis) | 1.1–1.2 m | rule of thumb |
| Two-point perspective | camera view direction horizontal (eye z = target z) → verticals stay vertical | perspective geometry; SketchUp Camera > Two-Point Perspective |
| Exterior FOV | 35–45° | typical practice (SketchUp default 35°) |
| Interior FOV | 55–70° (above ~75° distorts) | typical practice |
| Elevations / plans | parallel projection (no perspective) | drawing convention |
| Sun position | NOAA equations; Duhok 36.867 N, 42.988 E, UTC+3 | NOAA – https://gml.noaa.gov/grad/solcalc/solareqns.PDF |
| Shadows in SketchUp | from geo-location + date + time + north | SketchUp Help – https://help.sketchup.com/en/sketchup/casting-real-world-shadows |

### Sun over Duhok (calculated with `sun_position`, local time UTC+3; altitude° / azimuth° from north)
| Date | Sunrise | Solar noon | Sunset | 08:00 | 10:00 | 12:00 | 14:00 | 16:00 |
|---|---|---|---|---|---|---|---|---|
| 21 Mar | 06:12 | 12:16 | 18:20 | 20/107 | 41/132 | 53/173 | 46/219 | 27/248 |
| 21 Jun | 04:49 | 12:09 | 19:30 | 35/86 | 59/107 | 76/171 | 63/248 | 39/272 |
| 21 Sep | 05:54 | 12:01 | 18:09 | 24/108 | 45/135 | 54/180 | 45/224 | 25/252 |
| 21 Dec | 07:17 | 12:06 | 16:55 | 7/126 | 23/149 | 30/179 | 24/209 | 8/232 |

Reading: summer noon sun is very high (76°) → short overhangs shade south glass; summer afternoon sun comes
from the WEST at 40–60° → west glass needs fins/screens; winter noon sun is 30° → it enters south windows.

## Expert design rules
1. **Hero view = eye-level two-point perspective** from the street corner (south-west in the default orientation),
   1.6 m eye, building filling 60–70 % of the frame, sky on top third.
2. **Elevations in parallel projection**, shadows on (gives depth to recesses and overhangs), sun from the
   front-left at 30–45°.
3. **Light for presentation:** late morning or mid-afternoon (sun 30–50° high) gives long readable shadows;
   avoid noon in summer (flat). For Duhok exteriors: 21 Mar or 21 Sep 15:00–16:00, or 21 Jun 16:00 for west
   facades.
4. **Interiors:** camera in a corner or doorway, 1.2–1.6 m high, horizontal, FOV 60°; show the window wall
   or the main feature wall; switch "use sun for shading" on so interiors are not flat.
5. **Section-like views** without SketchUp Pro tools: hide the roof and upper-floor tags (`set_tag_visibility`)
   for a "dollhouse" view, or hide A02-Walls above to show furniture layouts from the top.
6. **Consistency:** same style, same sun, same FOV for a set of images; scene names with a prefix (`V1 `, `V2 `)
   per design option.
7. **Annotation scenes**: show Z01-Annotation (dimensions, levels, north arrow) only in drawing-like scenes.

## Builders and calculators
```json
{"builder": "presentation_scenes", "params": {"scenes": ["aerial_sw", "aerial_ne", "elev_south", "elev_north",
  "elev_east", "elev_west", "plan", "street_sw"], "prefix": "V1 ", "eye_height": 1600, "fov": 40}}
{"calculator": "sun_position", "params": {"month": 3, "day": 21, "hour": 15, "minute": 30}}
{"tool": "set_shadows", "on": true, "month": 3, "day": 21, "hour": 15, "minute": 30}
{"tool": "set_camera", "eye": [-6000, -9000, 1600], "target": [6000, 4000, 1600], "perspective": true, "fov": 40}
{"tool": "create_scene", "name": "V1 Entrance", "description": "street view from the south-west corner"}
{"tool": "capture_view", "width": 1920, "height": 1080, "path": "C:/Projects/Villa/images/V1_entrance.png"}
```
`presentation_scenes` frames each view on the current model bounds; street views are horizontal (two-point).
Interior views: `set_camera` with eye and target at the same z (e.g. 1500 mm) inside the room, then `create_scene`.

Supporting builders: `north_arrow`, `level_marker`, `dimension_chain`, `grid_lines` (on annotation/reference
tags – hide them in rendered scenes).

## Procedure
1. `model_info` → check tags; hide Z02-Reference (massing blocks, grids) for presentation.
2. `set_shadows` with the chosen date/time (Duhok default) and check the north (Solar North if the plot is rotated).
3. `build presentation_scenes` (prefix per option). Add interior scenes with `set_camera` + `create_scene`.
4. For each scene: `capture_view` (1920 × 1080 or 3840 × 2160), look at it, adjust the camera, then overwrite the
   scene with `run_ruby`: `model.pages['V1 Entrance'].update` (stores the current camera, tags and shadows).
   Re-running `presentation_scenes` also updates the scenes it made (same names).
5. Section-like/dollhouse views: hide tags, save as scenes (the scene stores visible tags).
6. Export: `capture_view` with a `path` keeps the PNG; `export_model` to `.png/.jpg` for File > Export > 2D Graphic;
   `.dae/.obj/.fbx` for external renderers.
7. Save the model (`save_model`).

## Realism checklist
- Ground plane, landscape and a road/pavement around the building; a few trees and people for scale.
- Shadows on, sky/ground style with a subtle gradient; edges thin or off for presentation (style), profiles on for
  diagrams.
- No floating objects; no z-fighting; glass transparent; lights marked for renderers.
- Camera never below the floor or inside a wall; verticals vertical.

## Presentation sheet ideas (A3 / A1)
- Title, location (Duhok), north arrow, scale bar; hero perspective large; plans with room names and areas from
  `program_blocks` / `space_program`; two elevations; sun-path note ("south overhangs 450 mm, west fins").
- Area table (net / gross / coverage / FAR) from `space_program` and `plot_boundary`.
- Material board: 6–9 swatches with names (`materials-and-realism`).
- For drawings to scale use LayOut (SketchUp Pro) or export images and compose in another program.

## Verify
- `capture_view` every scene; check horizon level, framing, shadows direction (sun from south in Duhok at noon).
- Scenes list in `model_info` matches the plan; tag visibility per scene is correct.

## Common mistakes
- Three-point perspective from a high eye: converging verticals make buildings look like they are falling.
- FOV 90° interiors (fish-eye furniture).
- Creating scenes early and forgetting to update them after design changes.
- Shadows at noon in June (nearly none) or with the north not set (shadows on the wrong side).
- Leaving grids, levels and massing blocks visible in renders.

For exact camera positions, lenses and the sun hour for any single room or facade, use the
`architectural-photography` skill (`camera_shots` calculator).

## Sources
- SketchUp Help Center – Creating Scenes – https://help.sketchup.com/en/sketchup/creating-scenes
- SketchUp Help Center – Casting Real-World Shadows – https://help.sketchup.com/en/sketchup/casting-real-world-shadows
- SketchUp Help Center – Choosing a Style – https://help.sketchup.com/en/sketchup/choosing-style
- SketchUp Ruby API – Camera, Pages, ShadowInfo – https://ruby.sketchup.com/
- NOAA GML – General Solar Position Calculations – https://gml.noaa.gov/grad/solcalc/solareqns.PDF ; NOAA Solar Calculator – https://gml.noaa.gov/grad/solcalc/
- Camera heights, FOV ranges and lighting times above are professional rules of thumb, not standards.
