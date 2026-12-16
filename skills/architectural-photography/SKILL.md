---
name: architectural-photography
description: Taking professional camera shots and screenshots of any room or any facade in SketchUp, the way an architect and an architectural photographer would - a full shot list (interior corner hero, one-point symmetrical, entry view, reverse, detail/vignette, top view; exterior orthographic elevation, frontal eye level, 3/4 hero, low angle, aerial, entrance detail) with exact camera positions from the camera_shots calculator, lens choice (16-24 mm rooms, 35 mm facades, 50 mm details) as SketchUp FOV, two-point perspective so verticals stay vertical, composition (thirds, foreground, leading lines, margins), the Duhok hours of raking sunlight for each facade, styles and tags to hide, image sizes (16:9, 4:5 for Instagram, 9:16 for reels), and the capture-check-adjust loop. Uses camera_shots, set_camera, set_shadows, set_tag_visibility, capture_view and create_scene. Triggers - screenshot, camera, shot, photo, photograph, view of the room, interior view, facade view, perspective, hero shot, lens, focal length, composition, لقطة، لقطة شاشة، كاميرا، تصوير، صورة للغرفة، صورة للواجهة، منظور، زاوية تصوير، عدسة، تكوين الصورة.
---
# Architectural photography in SketchUp (تصوير الغرف والواجهات كمصوّر معماري)

> بالعربية: هذه المهارة تجعل Claude يصوّر أي غرفة أو أي واجهة كما يصوّرها مهندس معماري ومصوّر محترف.
> يحسب مكان الكاميرا بالمليمتر، ويختار العدسة المناسبة، ويُبقي الخطوط العمودية عمودية. ويختار ساعة الشمس
> التي تُبرز الواجهة في دهوك، ثم يلتقط الصورة ويفحصها ويعدّلها قبل حفظها كمشهد.

## When to use
- The user asks for a screenshot, a camera, a view, a photo or "show me the room / facade".
- After a room or a facade is built, to check it (`capture_view`), and for the final presentation images.
- Before `sketchup-to-blender`: the scenes made here become the Blender cameras.

## Engineering standards (camera facts)
| Item | Value / rule | Source |
|---|---|---|
| Lens ↔ SketchUp FOV | vertical FOV = 2·atan(12 / f) for a 35 mm full frame: 16 mm → 73.7°, 20 mm → 61.9°, 24 mm → 53.1°, 35 mm → 37.8°, 50 mm → 27.0° | perspective geometry; SketchUp measures FOV vertically by default (Ruby API Camera) |
| Interior lenses | 16–24 mm for rooms; 50 mm for details | typical practice (architectural photography) |
| Exterior lenses | 24–35 mm; 50 mm+ for details | typical practice |
| Verticals | keep the camera **horizontal** (eye z = target z) → two-point perspective | perspective geometry; SketchUp Camera › Two-Point Perspective |
| Interior camera height | ≈ 1.0–1.3 m (around door-handle height) | typical practice |
| Exterior camera height | ≈ 1.5–1.7 m (eye level); 0.5–0.8 m for a low, monumental view | typical practice |
| Distortion limit | above ≈ 75° vertical FOV furniture at the frame edges stretches | typical practice |
| Image sizes | 1920×1080 (16:9) presentation, 3840×2160 print/4K, 1080×1350 (4:5) Instagram post, 1080×1920 (9:16) reels | platform formats |

## Expert design rules (the photographer's eye)
- **Two-point by default.** A tilted camera makes walls lean; lower or raise the camera instead of tilting it.
  Only aerials and small details may tilt.
- **Shoot into a corner** for the hero image: two walls, the window light, and the depth of the room.
  Use the one-point view for symmetrical rooms (majlis, bed wall, TV wall, classical facades).
- **Back against the wall, not a wider lens.** Gain distance first; go below 18–20 mm only when the room
  is truly small.
- **Composition**: put the main element on a third, keep ≈ 5–10 % margin at the edges, never cut a sofa or a
  chair in half at the frame edge, keep a foreground element (table corner, plant) to give depth, and let floor
  joints, ceiling coves or a path lead the eye in.
- **Clean the frame**: hide `Z01-Annotation`, `Z02-Reference`, grids and the ceiling tag (for plan views only);
  remove clutter; close or open doors on purpose.
- **Light tells the form**: raking sun (low, from the side) shows relief, stone and mouldings; flat frontal light
  kills them. Interiors look best with the sun in through the windows but not hitting the camera.
- **Style**: shadows on, thin or no profiles, no fog for interiors, a light sky and ground; same style, same sun
  and same lens for a whole set of images.
- **Facade sets**: elevation (orthographic, for drawings) + frontal + 3/4 hero + one detail is the minimum
  professional set; add low angle and aerial for villas.

## Builders and calculators
`camera_shots` returns every shot with `eye`, `target` (mm), `perspective`, `fov` and the lens it imitates.

```json
{"tool": "calculate", "calculator": "camera_shots",
 "params": {"subject": "room", "origin": [0, 0, 0], "length": 5000, "width": 4000, "height": 3000,
            "feature_wall": "north", "door_wall": "south", "door_offset": 800}}
```
Result: corner hero eye [300, 300, 1200] → target [3250, 4000, 1200], 20 mm (FOV 61.9°); one-point eye
[2500, 300, 1200] → [2500, 4000, 1200], fitted lens **27.9 mm** (FOV 46.5°); entry view from the door at 1500 mm;
reverse view; 50 mm detail; top view (parallel projection).

```json
{"tool": "calculate", "calculator": "camera_shots",
 "params": {"subject": "facade", "origin": [0, 0, 0], "length": 16000, "width": 12000, "height": 7500,
            "facade": "south"}}
```
Result: frontal camera ≈ 18.9 m in front of a 7.5 m-high facade (the height decides the distance with a 35 mm
lens), 3/4 hero 35° off axis, low angle at 600 mm with 24 mm, aerial, entrance detail at 50 mm, and the light:
south facade raking sun in Duhok 08:30–11:30 and 13:30–16:30 on 21 Dec, none on 21 June (the summer sun is
too high).

Then, for each shot:
```json
{"tool": "set_camera", "eye": [300, 300, 1200], "target": [3250, 4000, 1200], "perspective": true, "fov": 61.9}
```
```json
{"tool": "capture_view", "width": 1920, "height": 1080}
```
```json
{"tool": "create_scene", "name": "R1 Living - corner hero", "description": "20 mm, 1.2 m, two-point"}
```
For facades, set the sun first: `set_shadows` with `on: true`, `month: 12`, `day: 21`, `hour: 15`, `minute: 0`
(an hour from the calculator's light window).

## Procedure
1. Identify the subject: room (its inside corner, size, feature wall, door) or facade (building box and side).
2. Run `camera_shots`; pick the shots the user needs (all of them for a presentation).
3. Prepare: hide annotation/reference tags (`set_tag_visibility`), shadows on, the sun hour for facades.
4. For each shot: `set_camera` → `capture_view` → **look at the image** → adjust (move the eye 200–500 mm,
   change the lens one step, raise/lower the camera) → `capture_view` again until the frame is clean.
5. `create_scene` with a numbered name (`R1 …`, `F1 …`) and the lens/height in the description; for social
   media capture again at 1080×1350 or 1080×1920 with a narrower view.
6. Send the images to the user with one line per shot (what it shows, lens, height).

## Verify
- Verticals vertical in every eye-level image (door frames and corners parallel to the image edge).
- Nothing important cut at the edges; no camera inside a wall, a cabinet or the ceiling.
- Same lens and sun across a set; scene names in order.

## Common mistakes
- Default SketchUp view tilted down from 2 m: walls lean and the room looks like a box.
- 90° FOV to "fit everything": stretched furniture, tiny windows.
- Facades shot at noon in June: flat light, no shadows on the cornices and stone.
- Annotation, grids and the ceiling visible in a presentation image.

## Sources
- SketchUp Ruby API – Camera (perspective, fov, two-point) – https://ruby.sketchup.com/Sketchup/Camera.html
- NOAA GML – General Solar Position Calculations (sun altitude and azimuth) – https://gml.noaa.gov/grad/solcalc/solareqns.PDF
- Adrian Schulz, *Architectural Photography: Composition, Capture, and Digital Image Processing*, Rocky Nook
- Norman McGrath, *Photographing Buildings Inside and Out*, Whitney Library of Design
- Lens, height and composition values are professional rules of thumb, not standards.
