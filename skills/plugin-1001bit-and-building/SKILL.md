---
name: plugin-1001bit-and-building
description: Building-element extensions installed in SketchUp - 1001bit pro (stairs, escalators, roofs, rafters, louvres, grilles, openings, frames, arrays, fillets), Medeek Wall and Medeek Foundation (US timber framing), Windows Builder, s4u-Stair, FloorGenerator, Wood Framing and Slope Markers - what they offer, what needs the user at the mouse, and which built-in builder does the same from code. Use when the user names one of them or wants its editable objects.
---
# Building-element extensions (إضافات عناصر البناء)

> بالعربية: إضافات 1001bit وMedeek والنوافذ والأرضيات. أغلبها يفتح نافذته الخاصة ويحتاج المستخدم على الماوس، لذلك يُفضَّل البناء بأدوات هذا المشروع إلا إذا طلبها المستخدم بالاسم.

## How to run
`plugin_commands {"plugin": "1001bit"}` lists the commands, `plugin_run` starts one; the rules are in the skill `sketchup-plugins`.
If the extension is missing on this computer, say so and use the built-in alternative named below. Never work around a licence.

## Which way
| Element | From code (preferred) | Extension when the user wants it |
|---|---|---|
| stairs | `staircase`, `spiral_staircase` | 1001bit staircases, s4u-Stair |
| pitched roof | `pitched_roof` | 1001bit "Create hip roof", rafters, battens |
| louvres, fins | `facade_fins` | 1001bit "Horizontal louvres" |
| windows, doors | `window`, `door` | Windows Builder, 1001bit frames |
| masonry walls (Iraq / Kurdistan) | `wall`, `room_walls` | - |
| timber-framed walls (US) | - | Medeek Wall |
| concrete footings | `isolated_footing`, `raft_foundation` | Medeek Foundation (stemwalls, slab on grade) |
| tiles, parquet | `floor_finish` | FloorGenerator |

## 1001bit pro
Windows with many parameters: start with `allow_window: true`, tell the user which values to type, then they press its own button.

| How it behaved when tested | Commands |
|---|---|
| Asks for inputs (answer with `inputs`) | `Offset edges`; `Merge Layer`; `Set Layer` |
| Starts a tool (try `values` + `finish`; tools that need points: `leave_tool: true`) | `Draw face on plane`; `Draw perpendicular line (3D)`; `Slice faces horizontally`; `Extend`; `Chamfer`; `Fillet`; `Move vertex`; `Align selected entities (2 point)`; `Align selected entities (3 points)`; `Create best fit face`; `Contour`; `Site Boundary`; `Cut and Fill`; `Extrude taper`; `Extrude along path`; `Extrude to plane`; `Information between 2 points`; `Center of circle and arc` |
| Opens its own window (`allow_window: true`, the user continues there) | `Scaling tools`; `Build escalator`; `Build staircase (Type 3)`; `Build staircase (Type 2)`; `Horizontal louvres`; `Horizontal grooves`; `Grilles and screens`; `Openings on walls`; `Vertical walls`; `Path array`; `Rectangular array`; `Linear array`; `Divide along edges`; `Preset window and door frames`; `Columns`; `Foundations`; `Profiles on plane`; `Staircases`; `Metal decks`; `Revolved surface`; `Slope selected edges`; `Create hip roof`; `Create rafters, battens/purlins`; `Create joists`; `Divide panels`; `Create door frame`; `Create window frame`; `Edges to profiles` |
| Wanted another selection in the test and said so in `messages` | `Draw edges on plane`; `Draw perpendicular line (on x,y plane)`; `Center point`; `Build spiral staircase`; `Build staircase (Type 4)`; `Build staircase - single flight`; `Polar array`; `Vertical slice`; `Merge selected faces`; `Select path`; `Create ramp on along selected path`; `Test tools` |
| No visible effect in the test (toggle, view option, or needs another selection) | `Point on face from reference point`; `Create rafters,joists and purlins` |

## Medeek Wall and Medeek Foundation
American light-frame construction in feet and inches: studs, headers, shear walls, beams, blockouts, stemwalls. They draw with the mouse and keep editable parameters in the group. Not suitable for block or concrete houses.

**Medeek Wall**

| How it behaved when tested | Commands |
|---|---|
| Asks for inputs (answer with `inputs`) | `Draw Column` |
| Starts a tool (try `values` + `finish`; tools that need points: `leave_tool: true`) | `Delete Blocking`; `Edit Blocking`; `Draw Blocking`; `Delete SW`; `Edit SW`; `Move SW`; `Draw SSW`; `Edit Stairs`; `Draw Stairs`; `Delete SSW`; `Edit SSW`; `Move SSW`; `Edit Post`; `Draw Post`; `Edit Beam`; `Draw Beam`; `Delete Column`; `Edit Column`; `Move Column`; `Stretch Wall`; `Join Wall`; `Split Wall`; `Edit Wall`; `Move Wall`; `Open/Close`; `Delete Opening`; `Edit Opening`; `Move Opening`; `Garage Door`; `Door`; `Window` |
| Opens its own window (`allow_window: true`, the user continues there) | `Global Settings`; `Gable Wall` |
| Wanted another selection in the test and said so in `messages` | `SW Schedule`; `Scenes`; `Estimating`; `Wall` |
| No visible effect in the test (toggle, view option, or needs another selection) | `Create PDF`; `Export DXF`; `Engineering` |

**Medeek Foundation**

| How it behaved when tested | Commands |
|---|---|
| Asks for inputs (answer with `inputs`) | `Slab on Grade`; `Slab`; `Stemwall Foundation` |
| Starts a tool (try `values` + `finish`; tools that need points: `leave_tool: true`) | `Delete Opening`; `Edit Opening`; `Move Opening`; `Draw Opening`; `Delete Blockout`; `Edit Blockout`; `Move Blockout`; `Draw Blockout`; `Move Stemwall Segment`; `Draw Stemwall Step`; `Draw Interior Bearing`; `Draw Polyine Stemwall`; `Move SOG Edge`; `Delete Slab Depression`; `Edit Slab Depression`; `Move Slab Depression`; `Draw Slab Depression`; `Delete Brick Ledge`; `Edit Brick Ledge`; `Add Brick Ledge`; `Delete Interior Footing`; `Edit Interior Footing`; `Move Interior Footing`; `Draw Interior Footing`; `Strip Footing`; `Column Footing` |
| Opens its own window (`allow_window: true`, the user continues there) | `Global Settings` |
| No visible effect in the test (toggle, view option, or needs another selection) | `Engineering` |

## Windows Builder (D. Bur)

| How it behaved when tested | Commands |
|---|---|
| Opens its own window (`allow_window: true`, the user continues there) | `Rectangular window` |
| Wanted another selection in the test and said so in `messages` | `Wall puncher`; `Polygonal window` |

## s4u-Stair
Asked for an e-mail and an authorisation code when tested: the user activates it.

| How it behaved when tested | Commands |
|---|---|
| Asks for inputs (answer with `inputs`) | `Make Slope`; `Make Stair` |

## FloorGenerator
Tiles, bricks and boards with joints on a selected face; its window holds the pattern and sizes, then the user clicks the face.

| How it behaved when tested | Commands |
|---|---|
| Starts a tool (try `values` + `finish`; tools that need points: `leave_tool: true`) | `FlrGen` |

## Not loading
SLB_JWM Wood Framing (`draw_framing_tool.rb`) and SLB_JWM Slope Markers (`slope_marker_tool.rb`) report a missing file at start-up: suggest reinstalling them.

## Common mistakes
- Mixing extension walls with this project's `wall`: quantities and automatic corner joints work only for the built-in walls.
