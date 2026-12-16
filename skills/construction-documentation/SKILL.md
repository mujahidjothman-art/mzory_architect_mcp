---
name: construction-documentation
description: Turning the SketchUp model into drawings a contractor can build from - plan cuts at 1.2 m, building sections, four elevations, enlarged details (wall-foundation junction, roof waterproofing, bathroom floor, stone cladding fixing), section planes and scenes made with run_ruby, dimension chains, level markers, labels, drawing scales and line conventions, door/window and finish schedules, sheet list and export for LayOut or PDF. Triggers - working drawings, construction drawings, shop drawings, section, elevation, detail, plan cut, sheet, schedule, LayOut, المخططات التنفيذية، مقطع، قطاع، واجهة، تفصيلة، جدول الأبواب والشبابيك، جدول التشطيبات، لوحة.
---
# Construction documentation (المخططات التنفيذية والتفاصيل)

> بالعربية: المجسم وحده لا يكفي الورشة. هذه المهارة تُخرج من النموذج مساقط مقطوعة على 1.2 م، ومقاطع
> رأسية، والواجهات الأربع، وتفاصيل مكبّرة: التقاء الجدار بالأساس، عزل السطح، أرضية الحمام، تثبيت الحجر.
> وتضيف الأبعاد والمناسيب والجداول، ومشاهد جاهزة للنقل إلى LayOut أو PDF.

## When to use
- After the model passes `model-quality-control`, when the user wants drawings for the municipality,
  the contractor or the client.
- When a specific detail is asked: "show me the parapet detail", "section through the stair".

## Standards and conventions
| Item | Value | Source |
|---|---|---|
| Plan cut height | ≈ 1.2 m above the floor (shows windows and doors) | common drafting practice (Ching, *Architectural Graphics*) |
| Scales | site 1:200–1:500; plans/sections/elevations 1:100 or 1:50; details 1:20, 1:10, 1:5 | ISO 5455 (drawing scales) |
| Line weights | cut elements heaviest, elements in view medium, beyond/hidden light | ISO 128 / Ching, *Architectural Graphics* |
| Levels | FFL ±0.00 at ground floor; every slab, parapet and roof level marked | repo convention (`level_marker`) |
| Dimensions | in mm; three chains on plans: openings, walls/axes, overall | typical practice |
| Section planes by Ruby | `Entities#add_section_plane(point, normal)`, `#active_section_plane=`; the kept part is on the side the normal points to | SketchUp Ruby API (SketchUp 2014+) |

## Expert rules
- **Every section must cut something important**: the stair, a double-height space, the wet core and an
  opening in the external wall. Two sections at right angles at least.
- **Hide what confuses**: furniture, rugs and decorative lights off in working drawings (tags), on in
  client drawings.
- **Details at large scale show layers**: plaster / block / insulation / stone; slab / screed to falls /
  membrane / protection / tiles. The `walls`, `roofs` and `bathroom-design` builders already model
  these layers: cut them, do not redraw them.
- **Schedules come from the model**: door/window names (`W1 1200x1500`) and finishes come from
  `list_entities` and `quantities`, never typed by hand.
- SketchUp (Make/Pro 2022) cannot export DWG/vector PDF without Pro. Export PNG scenes, or the user
  opens the scenes in LayOut (Pro).

## Tools
Dimension chain and labels:
```json
{"tool": "build", "builder": "dimension_chain",
 "params": {"points": [[0, 0, 0], [3600, 0, 0], [7800, 0, 0], [12000, 0, 0]], "offset": [0, -1500, 0], "overall": true}}
```
```json
{"tool": "build", "builder": "text_label", "params": {"text": "SECTION A-A  1:50", "position": [0, -3000, 0]}}
```
Plan cut and section scenes (`run_ruby`):
```ruby
# Ground-floor plan cut at +1.20 m, looking down
sp = model.entities.add_section_plane(pt(0, 0, 1200), [0, 0, -1])
sp.name = 'Plan GF +1.20'
model.entities.active_section_plane = sp
model.pages.add('Plan GF')
```
```ruby
# Section A-A across the building at y = 6000 mm, looking north (keeps the north part)
sp = model.entities.add_section_plane(pt(0, 6000, 0), [0, 1, 0])
sp.name = 'Section A-A'
sp.symbol = 'A'
model.entities.active_section_plane = sp
model.pages.add('Section A-A')
```
Then `view_preset` (top / front, parallel projection) and `capture_view` for each scene. Use
`presentation_scenes` for the four elevations.

Door/window schedule from the model:
```ruby
ents.grep(Sketchup::Group).select { |g| g.layer.name == 'A03-Doors-Windows' }
    .group_by(&:name).map { |n, a| [n, a.size] }.sort
```

### All drawing scenes in one call
`documentation_scenes` makes, per level, a cut plan (1200 mm above FFL) and a ceiling plan (ceilings and
lights seen from above, cut under the next slab), the four exterior elevations, and four interior elevations per
room — each scene with its own section plane on the hidden tag `Z03-Sections` (hidden planes still cut) and a
parallel camera. Re-running it replaces the scenes.

```json
{"tool": "build", "builder": "documentation_scenes",
 "params": {"levels": [0, 3680], "cut_height": 1200, "storey_height": 3680,
            "rooms": [{"name": "Salon", "rect": [0, 0, 7200, 4800], "level": 0, "height": 3200}]}}
```

## Procedure (a full set)
1. Sheet list: A-00 site; A-01.. plans (each floor + roof); A-10 elevations ×4; A-20 sections ×2+;
   A-30 details; A-40 schedules (doors, windows, finishes); S- and MEP sheets come from their engineers.
2. Hide furniture/decor tags; create the plan-cut scene per floor, the section scenes and the elevations.
3. Add `dimension_chain` (three chains), `level_marker`, `grid_lines` labels and `text_label` notes.
4. Details: put a section plane through the junction, zoom with `set_camera`, `capture_view` at high
   resolution, label the layers.
5. Schedules from `list_entities` / `quantities`; finishes from `floors-and-finishes` and `quantity-takeoff`.
6. Export: `save_model`; PNG per scene with `capture_view`; tell the user to compose sheets in LayOut.

## Common mistakes
- A section through an empty part of the building. No levels on sections. Dimensions to the plaster in
  one place and to the block in another (state which, usually structural/block faces for setting out).
- Leaving the last section plane active in every scene.

## Sources
- 2ez4gcx/sketchup-mcp (MIT) – `create_scenes` (plan, ceiling, elevation scenes with section planes on a hidden tag) – https://github.com/2ez4gcx/sketchup-mcp
- SketchUp Ruby API – Entities#add_section_plane, #active_section_plane= – https://ruby.sketchup.com/Sketchup/Entities.html
- SketchUp Ruby API – SectionPlane (#activate, #symbol=) – https://ruby.sketchup.com/Sketchup/SectionPlane.html
- ISO 128 (technical drawings – presentation, lines) and ISO 5455 (scales)
- Francis D. K. Ching, *Architectural Graphics*, 6th ed., Wiley
- Local rule: Duhok municipality and Kurdistan Engineers Union drawing requirements take precedence.
