---
name: finish-schedule-tags
description: Tagging an interior like a finish schedule so the model becomes the bill of quantities - one tag per specification named "CODE-NN description" (FL floors, SK skirting, WL wall finishes, PA partitions, CL ceilings, CO cornices, DR doors, WN windows, GL glass, JN built-in joinery, FN loose furniture, LT lighting, SN sanitary ware, EQ equipment, CU curtains, DE decor, EX existing, RF reference), tag folders and colours by category, room groups for quantities per room, how each category is measured (up-facing area, underside area, one side of wall panels with returns and reveals, length, count, width x height), opening deductions, and a run_ruby takeoff recipe. Works alongside the trade tags (A07, A08, I03...). Adapted from the MIT-licensed 2ez4gcx/sketchup-mcp tag standard. Triggers - finish schedule, specification tags, interior BOQ, interior quantities, tag naming, FL-01, materials schedule, quantities per room, جدول التشطيبات، تسمية الطبقات، كميات الديكور، كميات التشطيبات، جدول المواصفات، كميات لكل غرفة.
---
# Finish-schedule tags and interior quantities (طبقات جدول التشطيبات وكميات الديكور)

> بالعربية: تنظّم هذه المهارة الطبقات في الديكور الداخلي بحيث تمثّل كل طبقة مواصفة واحدة، مثل
> «FL-01 بورسلين 60×60 رمادي». بهذا تصبح كل طبقة سطراً في جدول الكميات. وتشرح كيف تُقاس كل فئة:
> الأرضيات بالمساحة، والنعلات بالطول، والأبواب بالعدد. وتشرح كيف تُستخرج الكميات لكل غرفة.

## When to use
- Interior fit-out and decor projects where the client or contractor needs a finish schedule and an interior BOQ.
- After `interior-design`, `floors-and-finishes`, `gypsum-ceilings`, `furniture-joinery`; before `quantity-takeoff`
  (structure and blockwork) and `construction-documentation` (finish plans).

## Engineering standards (the tag standard)
| Code | Category | Measured as | Colour (Color by tag) |
|---|---|---|---|
| FL | Floor finishes | m², surfaces facing up (+ risers / platform fronts) | #b5835a |
| SK | Skirting | m, real length | #7a5230 |
| WL | Wall finishes | m², one side of each panel + returns and reveals | #d9c39a |
| PA | Partitions | m², one side | #a6a6a6 |
| CL | Ceilings | m², undersides + drops of stepped ceilings | #9cc3e6 |
| CO | Cornices and trims | m, real length | #5b8fc7 |
| DR / WN | Doors / windows | count | #8e5ea2 / #4f86c6 |
| GL | Glass partitions | m², one side | #7fd1d8 |
| JN / FN | Built-in joinery / loose furniture | count | #d9822b / #e3a857 |
| LT / SN / EQ / DE | Lighting / sanitary / equipment / decor | count | #f2d43d / #3fb6a8 / #7f8c8d / #5aa55a |
| CU | Curtains and blinds | m², width × height | #c0504d |
| EX | Existing structure | m³ | #595959 |
| RF | Reference (never measured) | – | #c8c8c8 |

Tag name = `CODE-NN description` with material + size/thickness + finish, for example `FL-01 Porcelain 600x600 grey
matt`, `WL-02 Walnut veneer panel 18mm`, `CL-01 Gypsum board flat 12.5mm`. Each tag goes into a tag folder named
after its category (`FL Floor finishes`, SketchUp 2021+). Room = a **named group without a tag** (`Living room`,
`Level 1 / Bedroom 2`) that holds that room's finishes and furniture.

Measuring conventions (typical practice, set per project): openings are deducted from wall areas; some markets do
not deduct small openings (e.g. < 0.25 m²); quantities are net model sizes **without waste** (add tile/board
waste in `quantity-takeoff` or `tile_quantities`).

## Expert design rules
- **One tag = one specification = one BOQ line.** Two different tiles never share a tag; the same tile in five
  rooms keeps one tag (rooms come from the room groups).
- **Tag the object, not raw faces.** Put the tag on the group/component; leave faces and inner parts on Untagged
  so they inherit it.
- **Trade tags still matter**: keep structure and shell on the standard tags (`S02`, `A02`, `A05`…); use the
  CODE-NN tags for finishes and fit-out. A finish layer modelled by `floor_finish` or `gypsum_ceiling` is re-tagged
  from `A07` / `A08` to its `FL-NN` / `CL-NN` tag.
- **No double finishes**: a floor tile and a parquet in the same place doubles the quantity; `model-quality-control`
  should look for stacked copies.
- **Name the pieces** `CODE room - location` (`WL-02 Living room - TV wall`) when room groups are not possible.

## Builders and calculators
Tag with `set_tag` (any name is accepted), for example `set_tag` ids `[123, 124]`, tag `FL-01 Porcelain 600x600 grey`.
Finishes come from the usual builders, then get their schedule tag:

```json
{"tool": "build", "builder": "floor_finish",
 "params": {"points": [[0, 0], [5000, 0], [5000, 4000], [0, 4000]], "material": "porcelain_grey_600", "tile_size": [600, 600],
            "name": "FL-01 Living room - floor"}}
```

```json
{"tool": "calculate", "calculator": "tile_quantities",
 "params": {"length": 5000, "width": 4000}}
```

Create the folders and colours once with `run_ruby` (SketchUp 2022 API: `Layers#add_folder`, `LayerFolder#add_layer`):
```ruby
spec = { 'FL' => ['Floor finishes', '#b5835a'], 'WL' => ['Wall finishes', '#d9c39a'], 'CL' => ['Ceilings', '#9cc3e6'] }
model.layers.each do |l|
  code = l.name[/\A([A-Z]{2})-\d+/, 1]
  next unless code && spec[code]
  name = "#{code} #{spec[code][0]}"
  f = model.layers.folders.find { |x| x.name == name } || model.layers.add_folder(name)
  f.add_layer(l)
  l.color = Sketchup::Color.new(spec[code][1])
end
model.layers.folders.map(&:name)
```

Interior takeoff with `run_ruby` (areas from faces seen in world space; counts by outermost tagged object):
```ruby
count_codes = %w[DR WN JN FN LT SN EQ DE]
out = Hash.new { |h, k| h[k] = { area_m2: 0.0, count: 0 } }
walk = lambda do |list, tr, tg|
  list.each do |e|
    own = e.respond_to?(:layer) && e.layer.name =~ /\A[A-Z]{2}-\d+/ ? e.layer.name : nil
    t = own || tg
    if e.is_a?(Sketchup::Group) || e.is_a?(Sketchup::ComponentInstance)
      if own && count_codes.include?(own[0, 2])
        out[own][:count] += 1
        next
      end
      d = e.is_a?(Sketchup::Group) ? e.entities : e.definition.entities
      walk.call(d, tr * e.transformation, t)
    elsif e.is_a?(Sketchup::Face) && t
      n = e.normal.transform(tr)
      a = e.area(tr) * 0.00064516
      code = t[0, 2]
      keep = case code
             when 'FL' then n.z > 0.7
             when 'CL' then n.z < -0.7
             when 'WL', 'PA', 'GL' then n.z.abs < 0.3
             else false
             end
      out[t][:area_m2] += a if keep
    end
  end
end
walk.call(model.entities, Geom::Transformation.new, nil)
out.map { |k, v| [k, v[:area_m2].round(2), v[:count]] }.sort
```
WL/PA/GL rows count **both** faces of a thin panel: halve them, or model wall finishes as one-sided panels on the
room side. Lengths (SK, CO) come from the longest bounding-box side of each run. These two recipes have not been
run in real SketchUp yet: check the first results against a hand measurement.

## Procedure
1. Agree the specification list with the user (each finish = one CODE-NN tag with full description).
2. Build the finishes and furniture; put each room's objects in a named, untagged room group.
3. `set_tag` every object to its CODE-NN tag; run the folder/colour recipe; check *Color by tag*.
4. Run the takeoff recipe; correct the double-sided rows; add waste in `quantity-takeoff`.
5. `create_scene` "Finish plan" with FL/SK/WL tags and walls visible (`construction-documentation`).

## Common mistakes
- Tags named by material only ("Wood"): no thickness or finish, so no price.
- Tagging raw faces inside groups: half the finish ends up on another line.
- Floors and ceilings drawn as thick boxes: the takeoff counts their sides.

## Sources
- 2ez4gcx/sketchup-mcp (MIT License, © 2026 Khuong Doan) – interior tag standard and measuring rules – https://github.com/2ez4gcx/sketchup-mcp
- SketchUp Ruby API – `Sketchup::Layers#add_folder`, `Sketchup::LayerFolder`, `Sketchup::Face#area` – https://ruby.sketchup.com/
- RICS – *New Rules of Measurement NRM 2* (detailed measurement for building works) – https://www.rics.org/
