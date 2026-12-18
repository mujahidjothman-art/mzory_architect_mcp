---
name: model-quality-control
description: Mandatory check after every building stage and before delivery - clash detection between trades (columns or drop beams hitting doors, windows, stairs or gypsum ceilings; spotlights and AC units under beams; furniture inside walls; pipes through beams), door swings and headroom, room sizes and levels, stray or untagged geometry, non-solid groups and reversed faces, with read-only run_ruby scripts and capture_view. Covers structural coordination (column positions against rooms and openings). Triggers - check the model, QA, clash, clash detection, coordination, errors, validate, audit, before delivery, فحص النموذج، تعارضات، تداخل، كشف الأخطاء، تدقيق، تنسيق إنشائي، مراجعة قبل التسليم.
---
# Model quality control and clash detection (فحص النموذج وكشف التعارضات)

> بالعربية: بعد كل مرحلة بناء يجب أن يفحص Claude النموذج قبل أن يقول "انتهيت". يبحث عن جسر ساقط يقطع
> باباً أو شباكاً، وعمود وسط غرفة أو داخل فتحة، وسبوت أو مكيف تحت جسر، وأثاث داخل جدار، وأبواب لا تُفتح.
> ويفحص أيضاً المناسيب ومساحات الغرف، والعناصر بلا طبقة، والمجسمات غير المغلقة.

## When to use
- **Always** at the end of each stage of `architect-workflow` (structure, walls/openings, ceilings, MEP,
  furniture) and before any image, export or quantities.
- When the user says "check", "is it correct?", "find the mistakes", or before sending a model to a client.

## Engineering standards (what is checked)
| Check | Rule | Source |
|---|---|---|
| Door headroom under a beam | beam soffit ≥ door head + lintel (door 2100 mm → soffit ≥ 2300 mm) | `door_size_guide`, `walls` skill; IRC 2021 R311.2 (door height ≥ 78 in / 1981 mm) |
| Stair headroom | ≥ 2032 mm (6 ft 8 in) clear | IRC 2021 R311.7.2 |
| Spot / downlight under a beam | recessed fittings need the void depth from `ceiling_drop_guide`; never directly under a beam | `gypsum-ceilings` skill |
| AC unit | top ≥ 150 mm under the ceiling or bulkhead, bottom ≥ 2300 mm | `hvac-air-conditioning` skill |
| Room size, ceiling height, light, ventilation | per room type | `room_check`, `daylight_ventilation_check` |
| Door clear width | per use (entrance, bedroom, bathroom, accessible …) | `door_size_guide`, ADA 2010 §404.2.3 (≥ 32 in ≈ 813 mm clear) |
| Furniture clearances | circulation around beds, tables, sofas | `furniture_clearances` |
| Solids | every element a closed solid group with a tag | `docs/CONVENTIONS.md` |
| Design limits (default check set) | ceiling ≥ 2400 mm in rooms (≥ 2100 locally under bulkheads), doors ≥ 700 × 1950 mm, ≥ 600 mm passage between furniture (≥ 300 mm past low items), door swing zones and the space in front of doors free, kitchen work triangle checked, walls ≤ 600 mm thick | 2ez4gcx/sketchup-mcp `check_design` defaults (MIT, typical practice); IRC 2021 §R305 (habitable ceiling ≥ 7 ft / 2134 mm) |
| Pipes through beams | not through the middle third of a span's top/bottom zones; any sleeve only where the structural engineer allows | ACI 318-19 §20.6 / engineer's design (typical practice) |

## Expert rules
- **Clash first by trade pairs**, not "everything against everything": structure ↔ openings, structure ↔
  ceilings/lighting, structure ↔ stairs, walls ↔ furniture, MEP ↔ structure. Each pair has a typical mistake.
- **Columns**: never in the middle of a room, a door or a window; hide them in wall junctions or behind
  cladding. A column that falls inside a room means the grid or the plan must move. This is the
  structural-coordination check.
- **Drop beams** decide the ceiling: the gypsum level is beam soffit − (fitting depth + 50 mm), or a
  bulkhead follows the beam.
- **A bounding-box overlap is only a candidate.** Look at it with `capture_view` before calling it a clash.
- Report results as a table: element A, element B, problem, location (mm), proposed fix. Fix with
  builders or `transform_entities`, then re-run the check.

## Tools and scripts
### qc_check - furniture against doors and furniture (run before every interior image)
Every piece on the furniture tags is tested against (1) the swing area of each door leaf and (2) a clear
approach zone in front of each door on both sides of its wall, 600 mm by default (Neufert), and against
the other furniture on the same level. Rugs and other flat items are ignored.
```json
{"tool": "qc_check"}
{"tool": "qc_check", "plan_json": "C:/.../Villa_plan.json", "approach_mm": 600}
```
* Without `plan_json` the doors come from the model; their swing side is unknown, so both sides are
  tested (conservative: a bed beside a balcony door that opens the other way is still reported).
* With the plan JSON written by `import_dxf_plan`, the swing of every leaf comes from the door arcs of
  the drawing: exact. Prefer it whenever the building came from a DWG/DXF.
* `approach_mm` 1220-1525 for a wheelchair user (ADA 2010 404.2.4 maneuvering clearances).
* Fix every issue (move the piece, narrower nightstands with `nightstand_width`, another wall) and run
  `qc_check` again until it reports none. Never show the user an interior that fails it.

Calculators that act as checks:
```json
{"tool": "calculate", "calculator": "room_check",
 "params": {"type": "bedroom", "length": 3600, "width": 3200, "ceiling_height": 2800, "window_area_m2": 1.8}}
```
```json
{"tool": "calculate", "calculator": "door_size_guide", "params": {"use": "bathroom"}}
```

Read-only geometry checks with `run_ruby` (they change nothing; `ents`, `model`, `mm` are provided):

**1. Clash candidates between two tags** (bounding-box overlap > 1 litre):
```ruby
a_tag = 'S02-Columns-Beams-Slabs'; b_tag = 'A03-Doors-Windows'
pick = lambda { |t| ents.select { |e| (e.is_a?(Sketchup::Group) || e.is_a?(Sketchup::ComponentInstance)) && e.layer.name == t } }
out = []
pick.call(a_tag).product(pick.call(b_tag)).each do |a, b|
  i = a.bounds.intersect(b.bounds)
  next unless i.valid?
  litres = i.width * i.height * i.depth * 0.016387
  out << [a.name, b.name, litres.round(1), (i.center.to_a.map { |v| (v * 25.4).round })] if litres > 1
end
out
```
**2. Door heads under beams** (beam soffit lower than door top + 200 mm):
```ruby
doors = ents.grep(Sketchup::Group).select { |g| g.name =~ /door/i }
beams = ents.grep(Sketchup::Group).select { |g| g.name =~ /beam/i }
doors.product(beams).map do |d, b|
  next unless d.bounds.intersect(b.bounds).valid? || (d.bounds.max.z < b.bounds.min.z && d.bounds.center.distance(b.bounds.center) < b.bounds.diagonal)
  gap = ((b.bounds.min.z - d.bounds.max.z) * 25.4).round
  [d.name, b.name, gap] if gap < 200
end.compact
```
**3. Housekeeping**: untagged groups, non-solid groups, loose edges/faces at top level:
```ruby
gs = ents.grep(Sketchup::Group)
{ untagged: gs.select { |g| g.layer.name == 'Untagged' || g.layer.name == 'Layer0' }.map(&:name),
  not_solid: gs.reject(&:manifold?).map(&:name).first(30),
  loose_faces: ents.grep(Sketchup::Face).size, loose_edges: ents.grep(Sketchup::Edge).size }
```
Non-solid groups are normal for some decorative items (glass panes, labels). Report only the elements
whose volume matters (walls, slabs, columns, beams, footings) for `quantities`.

## Procedure
1. `model_info` → list the tags in use.
2. Run the trade-pair clash script for: structure × openings, structure × ceilings, structure × lighting,
   structure × stairs, walls × furniture, HVAC × ceilings.
3. Run the door-head script and the housekeeping script.
4. Run `room_check` for every room and `door_size_guide` for unusual doors.
5. `capture_view` each candidate (set_camera close to it) → confirm or dismiss.
6. Give the user the clash table and fix the confirmed ones; re-run the checks until clean.

## Common mistakes
- Declaring the model "done" without any check.
- Treating every bounding-box overlap as a clash (a wall and its own window always overlap). Filter
  expected pairs: window ↔ host wall, door ↔ host wall, slab ↔ column top.
- Lowering the whole ceiling to clear one beam instead of using a local bulkhead.

## Sources
- 2ez4gcx/sketchup-mcp (MIT) – `check_design` and `check_model` checks – https://github.com/2ez4gcx/sketchup-mcp
- SketchUp Ruby API – BoundingBox#intersect, Group#manifold? – https://ruby.sketchup.com/
- ICC – IRC 2021 §R311.2 (egress door), §R311.7.2 (stair headroom) – https://codes.iccsafe.org/content/IRC2021P2/chapter-3-building-planning
- 2010 ADA Standards §404.2.3 (door clear width) – https://www.access-board.gov/ada/
- ACI 318-19 *Building Code Requirements for Structural Concrete* (openings in members: engineer's design governs)
- Local rule: Iraqi / Kurdistan Region codes and the structural engineer's drawings take precedence.
