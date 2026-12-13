---
name: quantity-takeoff
description: Quantity take-off and bill of quantities (BOQ) from the SketchUp model - using the quantities tool (volumes of solid groups by tag and material), mapping standard tags to BOQ items (concrete by element, blockwork m2, plaster m2, tiles m2, paint m2, skirting m, steel kg), waste factors (typical practice), rebar weight d2/162 kg/m, room finishes and blockwork calculators, how to present a BOQ table, and pricing ONLY with unit rates the user provides. Triggers - quantities, BOQ, bill of quantities, cost estimate, take-off, كميات، جدول كميات، حساب الكميات، BOQ، تكلفة، كلفة، تخمين، حديد التسليح.
---
# Quantity take-off and BOQ (حساب الكميات وجدول الكميات)

> بالعربية: استخراج الكميات من نموذج سكتش أب (حجوم الخرسانة حسب العنصر، مساحات البلوك واللبخ والبلاط والصبغ،
> أطوال الوزرة، وزن حديد التسليح d²/162)، مع نسب الهدر المعتادة، وعرض جدول الكميات، والتسعير فقط بأسعار يعطيها المستخدم.

## When to use
- The user asks "how much concrete / blocks / tiles", a BOQ, or a cost estimate.
- At the end of each design stage to compare options.

## Engineering standards

### What the model can measure
| Quantity | How | Source / note |
|---|---|---|
| Volume of each solid group/component (m³) | `quantities` tool; totals by tag and by material | `core/dispatcher.rb` – only closed (manifold) solids report a volume |
| Sizes of an element | `get_entity` / `list_entities` bounds in mm | bounding box, not net size of irregular shapes |
| Room finishes (floor, walls, ceiling, skirting) | `calculate qto_room_finishes` with room dims and openings | this skill |
| Blockwork m² and blocks | `calculate qto_blockwork` | this skill |
| Rebar weight | `calculate qto_rebar_weight` (kg/m = d²/162) | 7850 kg/m³ × π/4 × d² / 10⁶ = d²/162.2 |
| Pricing | `calculate boq_rates` with the user's unit rates | no built-in prices |
Other domains may add calculators such as `rebar_schedule`, `masonry_quantities`, `tile_quantities` – check
`list_calculators` and use them when they fit better.

### Tags → BOQ items (standard tag set)
| Tag | BOQ items | Unit |
|---|---|---|
| S01-Foundations | lean concrete (blinding), RC footings / strip / raft, tie beams, DPM, waterproofing, backfill | m³, m², m³ |
| S02-Columns-Beams-Slabs | RC columns, beams, slabs (separate rows), formwork (contact area), rebar | m³, m², kg / t |
| A02-Walls | blockwork by thickness (100/150/200/250), plaster both faces, paint, cladding | m², m² |
| A03-Doors-Windows | doors and windows by type (schedule), sills, lintels | no., m |
| A04-Stairs | RC stair (m³), stone/marble treads & risers (m), handrail (m) | m³, m, m |
| A05-Roof | screed to falls, insulation, waterproofing, protection tiles, parapet coping | m², m |
| A06-Facade-Decor | stone cladding, cornices, columns, mouldings | m², m, no. |
| A07-Floor-Finishes | tiles / marble / parquet by type, skirting | m², m |
| A08-Ceilings | gypsum board ceilings, cornices, paint | m², m |
| I01–I04 | kitchen cabinets (m run), sanitary fixtures (no.), furniture (no.) | m, no. |
| E01/E02/P01 | light points, sockets, plumbing points | no. |
| L01-Landscape, A01-Site | excavation, paving, kerbs, grass, walls | m³, m², m |

### Waste factors (typical practice – NOT standards; follow the contract's measurement rules)
| Item | Typical allowance |
|---|---|
| Ready-mix concrete | 2–5 % |
| Reinforcement (laps, cutting) | 3–8 % (laps are better measured from the bar schedule) |
| Concrete blocks | 3–5 % |
| Floor tiles, straight lay | 5–10 %; diagonal / herringbone 10–15 % |
| Wall tiles | 8–12 % |
| Marble / stone slabs | 10–15 % |
| Paint | measured per coat; coverage from the manufacturer |
| Plaster | measured net; mortar volume +10–15 % |

## Expert design rules
1. **Model for quantities:** one solid group per element, correct tag, correct material, no overlaps (two slabs
   overlapping at a beam = double concrete). Decide a rule (slabs over beams, beams between columns) and keep it.
2. **Concrete by element**, not one total: footings, columns, beams, slabs and stairs have different rates and
   formwork.
3. **Net vs gross:** model quantities are net; state waste separately so the user sees both.
4. **Openings:** deduct openings in walls (usual practice deducts openings above a minimum size – state the rule).
5. **Units and rounding:** m³ to 2 decimals, m² to 1–2, kg to 0 decimals, counts as integers.
6. **Prices:** never invent unit rates or market prices. Ask the user for rates (IQD or USD) or leave the rate
   column empty; `boq_rates` flags items without a rate.
7. **Traceability:** each BOQ row says where it came from (tag, calculator, or manual measurement).

## Builders and calculators
```json
{"tool": "quantities", "tag": "S02-Columns-Beams-Slabs"}
{"calculator": "qto_room_finishes", "params": {"length": 4200, "width": 3600, "height": 2900,
  "openings": [{"type": "door", "width": 900, "height": 2100}, {"type": "window", "width": 1500, "height": 1400}],
  "wall_tile_height": 0, "floor_waste_pct": 7}}
{"calculator": "qto_blockwork", "params": {"length": 12500, "height": 3000, "thickness": 200,
  "openings": [[900, 2100], [1500, 1400]], "block_face": [400, 200], "joint": 10, "waste_pct": 5}}
{"calculator": "qto_rebar_weight", "params": {"bars": [
  {"mark": "F1 bottom both ways", "diameter": 16, "length": 2.1, "count": 22},
  {"mark": "C1 vertical", "diameter": 16, "length": 4.0, "count": 8},
  {"mark": "C1 ties", "diameter": 8, "length": 1.4, "count": 30}], "waste_pct": 5}}
{"calculator": "boq_rates", "params": {"currency": "IQD", "contingency_pct": 5, "items": [
  {"item": "RC footings C25", "unit": "m3", "qty": 14.2, "rate": "<user's rate per m3>"},
  {"item": "Blockwork 200 mm", "unit": "m2", "qty": 236.0}]}}
```
(Put the user's number in `rate`; an item without `rate` is listed in `items_without_rate` and gets no amount.)

Face areas by material (when finishes are modelled as faces), via `run_ruby`:
```ruby
areas = Hash.new(0.0)
walk = lambda do |list, tr|
  list.each do |e|
    if e.is_a?(Sketchup::Face)
      areas[e.material ? e.material.name : '(default)'] += e.area(tr)
    elsif e.is_a?(Sketchup::Group) || e.is_a?(Sketchup::ComponentInstance)
      walk.call(e.definition.entities, tr * e.transformation)
    end
  end
end
walk.call(ents, Geom::Transformation.new)
areas.map { |k, v| [k, (v * 0.00064516).round(2)] }.to_h  # sq inch -> m2
```
(This counts every face, both sides of thin parts included – use it for finishes modelled as single faces.)

## Procedure
1. `model_info` and `list_tags`: confirm elements are on the right tags; fix with `set_tag`.
2. `quantities` (all, then per tag) → concrete volumes by element and material. Check suspicious values
   with `get_entity` (e.g. a slab volume ≠ area × thickness).
3. Finishes per room with `qto_room_finishes` (room list from `space_program` / `room_block`).
4. Walls with `qto_blockwork` per wall type; rebar from the structural bar schedule with `qto_rebar_weight`.
5. Assemble the BOQ table (below); apply waste; price with `boq_rates` only if the user gave rates.
6. Tell the user the assumptions (measurement rules, waste, what is excluded: MEP, external works, fees).

### BOQ table format
| No. | Item description | Unit | Net qty | Waste % | Qty | Rate (user) | Amount |
|---|---|---|---|---|---|---|---|
| 1 | Lean concrete 100 mm under footings | m³ | 3.20 | 5 | 3.36 | – | – |
| 2 | RC footings C25 incl. formwork | m³ | 14.20 | 3 | 14.63 | – | – |
| 3 | Blockwork 200 mm hollow concrete block | m² | 236.0 | 5 | 247.8 | – | – |
Group by trade: 1 Earthworks, 2 Concrete, 3 Masonry, 4 Plaster & paint, 5 Floor & wall finishes, 6 Doors &
windows, 7 Roof, 8 Sanitary & kitchen, 9 Electrical, 10 External works.

## Realism checklist
Not visual – but quantities are only as good as the model: solids closed, no overlaps, real thicknesses
(slab 150–250, walls 200/250, plaster 15–20 mm each face, tiles + mortar 30–50 mm).

## Verify
- Concrete total ≈ hand estimate (e.g. a 2-storey 200 m² house frame is typically in the tens of m³ for slabs
  alone – a value 10× off means a unit or overlap error).
- `quantities` items count = number of structural elements built.
- Blocks per m² ≈ 11.6 for 400 × 200 blocks with 10 mm joints; rebar 16 mm = 1.58 kg/m.

## Common mistakes
- Using `quantities` on groups that are not solid (no volume reported → missing from the totals).
- Double counting slab–beam or column–beam intersections.
- Mixing net model quantities with waste-inclusive supplier quantities.
- Inventing prices or using outdated market rates – always the user's rates.
- Measuring plaster on one face only for internal partitions.

## Sources
- SketchUp Ruby API – Group#volume, Face#area – https://ruby.sketchup.com/
- SketchUp Ruby API – Sketchup::Group (`volume` returns a positive value only for manifold solids) – https://ruby.sketchup.com/Sketchup/Group.html
- Steel density 7850 kg/m³ → d²/162 kg/m: standard engineering rule (e.g. used in bar schedules).
- Waste factors, BOQ layout and trade order: professional practice (rule of thumb); the contract's method of
  measurement (e.g. the one adopted by the client or the Iraqi standard specifications) governs.
