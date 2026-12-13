---
name: doors-windows
description: Realistic doors and windows to engineering standards - aluminium/wood/uPVC windows (fixed, casement 1-3 sashes, sliding 2-4 panels, tilt-turn, top-lights, semicircular arched heads) with real frame and sash profiles, double glazing set back in the frame, glazing beads, handles, marble sills with drip, security grilles and roller shutters; doors (flush with grooves, 4/6 raised-panel classic, glazed, double, sliding glass, pivot entrance) with linings, stops, moulded architraves, hinges, levers and thresholds; garage sectional doors and curtain walls; daylight, egress and door-size checks. Load it whenever an opening is placed or sized. Triggers - window, door, glazing, sill, lintel, egress, daylight, garage door, curtain wall, شباك، شبابيك، نافذة، باب، أبواب، زجاج، دبل جام، كيپنك، حماية، عتبة، رخام الشباك، باب كراج، واجهة زجاجية.
---
# Doors and windows (الأبواب والشبابيك)

> بالعربية: شبابيك وأبواب واقعية بمقاطع حقيقية: إطار ألمنيوم 50×65 مم، زجاج دبل 24 مم داخل الإطار، عتبة رخام
> بميل وتنقيط وبروز 40 مم، حماية وكيپنك، أبواب خشب بحشوات وبراويز وأقفال ومفصلات، أبواب سحاب وأبواب دوّارة،
> مع فحص الإضاءة والتهوية الطبيعية (8% و4%) وشباك الطوارئ وعرض الأبواب.

## When to use
- Any door/window in a wall: put it in the wall's `openings` (walls skill) – the wall cuts the hole, adds the
  lintel, reveals and sills and calls these builders with the right depths. Use the builders directly for a
  stand-alone element or a replacement.
- Sizing questions: "how big should the bedroom window be?", "is 800 enough for the bathroom door?",
  "egress window", daylight/ventilation, window-to-wall ratio.

## Engineering standards
Local Iraqi / KRG codes govern; IRC/IBC/ADA values below are internationally used references.

### Daylight, ventilation, escape
| Rule | Value | Source |
|---|---|---|
| Glazing of a habitable room | ≥ **8 %** of its floor area | IRC 2021 §R303.1 |
| Openable area (natural ventilation) | ≥ **4 %** of floor area | IRC 2021 §R303.1 |
| Comfortable design target | 10–15 % glazing, shaded | rule of thumb |
| Emergency escape opening (sleeping rooms) – net clear area | ≥ 5.7 ft² (**0.530 m²**); 5.0 ft² (0.465 m²) at grade | IRC 2021 §R310.2.1 |
| – net clear height / width | ≥ **610 mm** / ≥ **508 mm** | IRC 2021 §R310.2.1 |
| – sill to floor | ≤ **1118 mm** | IRC 2021 §R310.2.2 |
| Bars/grilles on escape windows | openable from inside without keys or tools | IRC 2021 §R310.4 |
| Window-to-wall ratio, upper reference | ≤ 40 % of gross wall (prescriptive) | ASHRAE 90.1-2019 §5.5.4.2.1 |

### Doors
| Item | Value | Source |
|---|---|---|
| Accessible clear width (door open 90°, face of door to stop) | ≥ **815 mm** (32 in) | ADA 2010 §404.2.3 |
| Dwelling egress door clear width / height | ≥ 813 mm / ≥ 1981 mm | IRC 2021 §R311.2 |
| Main entrance leaf | 1000–1200 (pivot 1200–1600) × 2200–2600 | typical practice (Neufert) |
| Room door leaf | 800–900 × 2100 | typical practice |
| Bathroom / WC leaf | 700–800 × 2100 (opens out or slides if small) | typical practice |
| Double / French door | 1400–1800 × 2200–2700 | typical practice |
| Garage | single 2400–3000, double 4800–5400 wide; 2100–2400 high | typical practice |
| Clear width ≈ leaf − leaf thickness − stop − ~5 mm | 900 leaf → ~840 clear | geometry |
| Lever height | ~1000 mm (900–1100) | typical practice; ADA §404.2.7 hardware 865–1220 mm |

### Windows (typical practice)
| Item | Value |
|---|---|
| Head height | 2100–2200 mm above FFL, aligned with door heads |
| Sill – living/bedroom | 800–1000 mm (≤ 1118 for egress) |
| Sill – kitchen over worktop | 1050–1100 mm (worktop 900 + splashback) |
| Sill – bathroom (privacy) | 1500–1700 mm, frosted glass |
| Floor-to-ceiling / French window | sill 0–100 mm + guard rail or safety glass |
| Aluminium frame sightline / depth | 50 mm / 60–75 mm casement, 80–100 mm sliding (2 tracks) |
| Sash sightline | 60–70 mm |
| Double glazing | 4-16-4 = 24 mm (or 6-12-6), set centrally in the frame depth |
| Marble/stone sill | 30 mm thick, 30–50 mm projection, drip groove 15–25 mm from the edge, ~5 % fall |
| Low sills | below ~850 mm add a guard or safety glass (see IRC 2021 §R312.2, §R308.4.3) |

## Expert design rules
- **Orientation in Duhok** (lat 36.9° N, hot dry summers): south windows are easy to shade with a horizontal
  overhang/balcony (run `overhang_design`); east and especially **west** windows get low hot sun – keep them
  smaller and deep-set with roller shutters (كيپنك) or vertical fins; north gives even, glare-free light.
- Window-to-wall ratio per facade (`window_wall_ratio`): south 20–35 %, north 15–30 %, east 10–20 %,
  west 10–15 % (rule of thumb, hot-dry climate).
- **Proportion:** classical facades use vertical windows 1:1.6–1:2 (w:h), piers between windows ≥ the window
  width, windows stacked above each other floor to floor, heads aligned. Modern facades: horizontal bands or
  full-height glazing, still aligned to a grid.
- Bedrooms: one opening sash ≥ 600 mm clear wide for escape – a 2-panel slider of 1200 mm fails (`egress_window_check`).
- Security grilles are common in Duhok; on bedroom windows they must open from inside (escape).
- Bathroom doors open outward or slide when the room is small (a collapsed person can block an inward door).
- Put the frame in the insulation plane (`frame_position: "exterior"`) when the wall is insulated; centred in
  the block otherwise (the builders do this automatically).
- Thresholds: flush marble saddle inside; exterior doors need a step/upstand or a drained sill (waterproofing).

## Builders and calculators
Local axes: +X along the width, **exterior at −Y** (same as walls), origin = outer bottom-left of the frame
on its exterior face at sill/threshold level.

### Window (stand-alone)
```json
{"tool": "build", "builder": "window",
 "params": {"name": "W3", "origin": [2000, -120, 900], "rotation": 0, "type": "casement", "sashes": 2,
            "width": 1500, "height": 1600, "transom_height": 400, "frame_material": "aluminium_dark",
            "glazing": "double", "glass": "glass_clear", "sill_material": "marble_beige",
            "sill_projection": 40, "reveal_ext": 100, "reveal_int": 70, "grille": true}}
```
Other types: `"type": "sliding", "panels": 2|3|4` · `"type": "fixed", "columns": 3, "rows": 2` ·
`"type": "tilt_turn", "sashes": 1, "hinge": "left"` · `"arched": true` (semicircular head; height ≥ width/2 + 300) ·
`"shutter": "roller", "shutter_closed": 0.4` · `"frame_material": "wood"` (walnut, 70 mm profiles).

### Window inside a wall (preferred)
```json
{"tool": "build", "builder": "wall",
 "params": {"start": [0, 0], "end": [5000, 0], "height": 3200,
            "openings": [{"type": "window", "offset": 1000, "width": 1200, "height": 2100, "sill": 600,
                          "style": "fixed", "arched": true, "columns": 1, "frame_material": "wood"},
                         {"type": "window", "offset": 3000, "width": 1200, "height": 600, "sill": 1600,
                          "style": "tilt_turn", "sashes": 1, "glass": "glass_frosted"}]}}
```

### Doors
```json
{"tool": "build", "builder": "door",
 "params": {"name": "D2", "origin": [3000, -120, 0], "type": "panel6", "width": 1000, "height": 2200,
            "wall_thickness": 235, "swing": "left", "opens": "in", "open_angle": 30,
            "leaf_material": "walnut", "hardware_material": "brass_brushed", "architrave_width": 80}}
```
Types: `flush` (`grooves` 0–12, oak_light / mdf_lacquer_white) · `panel4` · `panel6` · `glazed` (glass_frosted) ·
`double` (+ `leaf_style`, astragal) · `sliding_glass` (`panels` 2–4, aluminium frame 100 deep) ·
`pivot` (70 mm leaf, pivot at 1/5 width, 1300 mm stainless pulls). In a wall use
`{"type": "door", "style": "double", "leaf_style": "panel4", ...}`.

### Garage door and curtain wall
```json
{"tool": "build", "builder": "wall",
 "params": {"start": [0, 0], "end": [4000, 0], "height": 3000,
            "openings": [{"type": "garage", "offset": 650, "width": 2700, "height": 2250, "style": "ribbed",
                          "windows": true}]}}
```
```json
{"tool": "build", "builder": "curtain_wall",
 "params": {"origin": [0, -200, 0], "length": 6000, "height": 6600, "module": 1500,
            "transoms": [3200, 3500], "spandrel_rows": [1], "glass": "glass_tinted"}}
```

### Calculators
```json
{"tool": "calculate", "calculator": "daylight_ventilation_check",
 "params": {"floor_area_m2": 15.1, "windows": [{"width": 1500, "height": 1500, "type": "casement", "count": 1}]}}
```
```json
{"tool": "calculate", "calculator": "egress_window_check",
 "params": {"window_width": 1200, "window_height": 1400, "type": "casement", "sashes": 2, "sill_height": 900}}
```
```json
{"tool": "calculate", "calculator": "door_size_guide", "params": {"use": "bathroom", "leaf_width": 800}}
```
```json
{"tool": "calculate", "calculator": "window_wall_ratio",
 "params": {"facade_length": 12000, "facade_height": 6600, "windows": [[1500,1500],[1500,1500],[1500,1500],[1500,1500]],
            "orientation": "west"}}
```

## Procedure
1. For each room: `room_check` / `daylight_ventilation_check` → minimum glazing; choose window count and size.
2. Bedrooms: `egress_window_check` with the chosen type – switch sliding → casement if it fails.
3. Doors: `door_size_guide` per use; main entrance ≥ 1000 leaf; accessible routes ≥ 815 clear.
4. Fix one head height per floor (e.g. 2200) and derive sills: `sill = head − height`.
5. Facade check per orientation: `window_wall_ratio`, then shading (`overhang_design`, shutters, fins).
6. Build walls with `openings` (walls skill). Use stand-alone `window`/`door` only outside walls.
7. Read the notes: clear widths, glass area; act on warnings (low sill, narrow door, shutter reveal).

## Realism checklist
- Frame, sashes, glass, beads, handles, sills each in their own sub-group and material.
- Glass set back inside the frame (not flush), double glazing 24 mm, frosted in bathrooms, tinted only on
  curtain walls/shopfronts.
- Exterior marble sill with fall, drip and ears 50 mm past the jambs; interior window board with nosing.
- Doors: lining = full wall depth, 12 mm stops, architraves both faces mitred, 3 hinges, levers at 1000 mm with
  escutcheons, marble threshold; a door shown 20–30° open reads as a door in renders.
- Match frame colour across the building (dark grey RAL 7016-like `aluminium_dark` is the Duhok favourite).
- Roller-shutter boxes need ≥ 60 mm exterior reveal; grilles in the reveal, not on the glass.

## Verify
- Frame bounds = opening size (`get_entity` on the window → sub-group "Frame ...").
- `capture_view` front elevation: heads aligned, rhythm of piers, sill line.
- `capture_view` close-up iso with shadows: reveal depth and sill projection cast real shadows.
- Re-run `daylight_ventilation_check` with the final sizes; report glazing % per room.

## Common mistakes
- Placing windows by hand over a wall instead of in `openings` (no hole, no lintel, no reveals).
- Sliding windows in bedrooms that fail escape width; fixed glass counted as openable area.
- Same window size on every orientation – west windows overheat in July.
- Door leaf = opening: the opening (frame outer) is leaf + 2 × 30 lining + 6 mm gaps.
- Grilles welded shut on bedroom windows.
- Arched head with height < width/2 + 300 mm (no room for the sash below the springing).

## Sources
- IRC 2021 Chapter 3 – R303.1 light & ventilation, R308.4.3, R310.2 escape openings, R311.2 egress door,
  R312 guards & window fall protection – https://codes.iccsafe.org/content/IRC2021P2/chapter-3-building-planning
- IRC R303.1 summary (8 % / 4 %) – https://www.jaspector.com/codes/irc-2021/ch03-building-planning/habitable-room-window-light-ventilation/
- ICC proposal text quoting R310.2 values (5.7 ft², 24 in, 20 in, 44 in) – https://www.iccsafe.org/wp-content/uploads/IRC-3-2-EERO-9.27.2018.pdf
- 2010 ADA Standards, Chapter 4 (§404.2.3 clear width, §404.2.7 hardware) – https://www.access-board.gov/ada/chapter/ch04/
- ASHRAE Standard 90.1-2019, §5.5.4.2.1 vertical fenestration area
- Neufert, *Architects' Data*, 4th ed. (2012) – door and window sizes
- Profile sizes, sill details, sill/head heights, shutter/grille practice: typical practice (rule of thumb).
