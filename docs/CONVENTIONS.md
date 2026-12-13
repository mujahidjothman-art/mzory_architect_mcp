# Developer conventions (read before adding a builder, calculator or skill)

This repository has three parts that must stay in step:

1. **`extension/`** – the SketchUp 2022 Ruby extension. It runs a local TCP server inside
   SketchUp and executes commands. Builders (geometry) and calculators (engineering maths)
   live here.
2. **`mcp_server/`** – a standard-library-only Python MCP server that Claude Desktop / Claude
   Code start. It forwards tool calls to the extension.
3. **`skills/`** – Claude skills (`skills/<name>/SKILL.md`). Each pairs engineering standards
   (with real sources) with the exact builders/calculators that implement them.

## Ruby: SketchUp 2022 = Ruby 2.7

* No Ruby 3 syntax or methods: no endless `def x = ...`, no `=>` rightward assignment / `in`
  pattern matching, no hash shorthand `{x:, y:}`, no anonymous block/arg forwarding (`&`, `*`,
  `**` alone), no `Hash#except`, `Array#intersect?`, `Integer#ceildiv`, `Data.define`, `it`.
* Check every file: `ruby-parse --27 path/to/file.rb` (gem `parser`), then `bash scripts/check_ruby27.sh`.
* Everything lives in `module MzoryArchitect`. Never define top-level methods or constants.
* `# frozen_string_literal: true` at the top of every file.

## Units and axes

* Every public parameter is in **millimetres** and **degrees**. Convert only through
  `Units.mm(v)` / `Units.pt(x, y, z)` / the `Geo` helpers. SketchUp's internal unit is the inch.
* World: +X east, +Y north, +Z up. `[0,0,0]` = finished ground-floor level (FFL ±0.00) at the
  building's south-west corner, unless the user says otherwise.
* Element local axes: +X along the element's length, +Y its depth/thickness, +Z up. Draw in
  local axes, then `Geo.place(group, origin, rotation_deg)`.

## Builders

```ruby
module MzoryArchitect
  builder('isolated_footing',
          category: 'foundations',
          description: 'One clear sentence on what it builds and the standard it follows (min 20 chars).',
          params: {
            origin: { type: :point, default: [0, 0, 0], desc: 'column centre at top of footing, mm' },
            length: { type: :number, default: 1800, min: 600, desc: 'mm (X)' },
            style:  { type: :enum, values: %w[plain stepped sloped], default: 'plain' },
            path:   { type: :array, required: true, example: [[0, 0], [5000, 0]], desc: '[[x,y],...] mm' }
          }) do |p, ctx|
    # p = normalised params (symbol keys, defaults merged, types checked)
    g = Geo.group(ctx.entities, name: 'Footing F1', tag: :foundation)
    ...
    ctx.note('Footing 1800x1800x500, cover 75 mm (ACI 318-19 Table 20.5.1.3.1)')
    ctx.warn('Soil bearing assumed 150 kPa: confirm with the soil report')
    ctx.track(g)   # every TOP-LEVEL group you create must be tracked
  end
end
```

Rules:

* Param types: `:number :integer :string :boolean :array :object :point :enum`.
  `:point` accepts `[x,y]` or `[x,y,z]` and always gives `[x,y,z]` floats.
* Every **required** param needs an `example:` (the smoke test runs every builder with defaults
  plus examples). Prefer good defaults so a builder works with no params at all.
* Never call `model.start_operation`: the dispatcher wraps every build in one undo step.
* **One top-level group per element** (a footing, a wall, a cabinet), named clearly
  (`'Window W1 1200x1500'`), tagged with a `Tags::STANDARD` key, and `ctx.track`-ed.
* **Separate solids go in separate sub-groups.** In SketchUp, two boxes drawn in the same
  `Entities` that touch will merge into one sticky mesh and break volumes. Use `Geo.part`,
  `Geo.box`, or a fresh `ents.add_group` for each solid piece (glass, frame, sill, handle ...).
* Materials: use keys from `core/materials.rb` (`Materials::LIBRARY`) or a hex string like
  `'#C8B89A'`. Do not edit core files; if a material is missing use a hex colour and say so in
  your report.
* Builders may call other builders (`ctx.build('wall', {...})`) and calculators
  (`ctx.calc('stair_design', {...})`) inside the same undo step.
* Return value: the main group (or an array of groups). A Hash return is passed to Claude as
  `data` (useful for schedules).
* Keep geometry reasonable: circles 16-32 segments; repeat elements (balusters, bars) should
  use a ComponentDefinition + `add_instance` when there are many (>20) of them.
* No solid boolean tools (`subtract`, `union`, `trim`) – they need SketchUp Pro.
  Build openings by drawing faces with holes before push/pull (`Geo.xz_plate_with_holes`).

### Geometry helpers (`core/geo.rb`)

| helper | use |
|---|---|
| `Geo.group(ents, name:, tag:, material:) { \|e\| ... }` | new group, draw inside |
| `Geo.box(ents, origin, [w,d,h], name:, tag:, material:, rot:)` | box in its own group |
| `Geo.part(ents, x,y,z, w,d,h, material:, name:)` | box sub-group in local coords |
| `Geo.raw_box(ents, x,y,z, w,d,h)` | box geometry without a group (use alone) |
| `Geo.prism(ents, poly2d, h, origin:, rot:, z:, ...)` | extruded plan polygon in a group |
| `Geo.extrude_up(ents, poly2d, h, z)` | extrude polygon (no group) |
| `Geo.xz_extrude(ents, poly_xz, t, y)` / `Geo.yz_extrude` | vertical profile pushed in +Y / +X |
| `Geo.xz_plate_with_holes(ents, w, h, t, [[x,z,w,h],...])` | wall/door leaf with openings |
| `Geo.cylinder(ents, cx, cy, z, r, h, segments:)` | vertical cylinder |
| `Geo.rod(ents, a, b, r)` | cylinder between two 3D points (rebar, rails) |
| `Geo.sweep(ents, profile_uv, path3d, closed:)` | Follow-Me moulding: u = right of travel, v = up |
| `Geo.revolve(ents, profile_rz, cx, cy, segments:)` | lathe: column shafts, balusters, vases |
| `Geo.rect`, `rect_xz`, `arc`, `rounded_rect`, `distribute`, `angle2`, `dist2` | 2D points |
| `Geo.place(entity, origin, rot_deg)` | move from local to world |

Faces are oriented by the helpers (ground-plane faces in SketchUp point DOWN by default – the
helpers flip them). If you call `ents.add_face` yourself, orient with `Geo.orient(face, vector)`
before `pushpull`.

## Calculators (pure maths, no SketchUp objects)

Put them in `standards/<domain>.rb` with `MzoryArchitect.calculator(...)`. They must not touch
`Sketchup` so they are unit-testable. Return a Hash:

```ruby
{ inputs: {...}, result: {...},
  checks: [{ rule: 'Riser height', value: 172, limit: '<= 196 mm', ok: true,
             source: 'IRC 2021 R311.7.5.1' }],
  notes: ['...'], sources: ['IRC 2021 R311.7.5 – https://codes.iccsafe.org/content/IRC2021P2/chapter-3-building-planning'] }
```

## Skills (`skills/<name>/SKILL.md`)

```markdown
---
name: kitchen-design
description: One paragraph: WHAT the skill builds and WHEN Claude should load it (trigger words, including Arabic ones like مطبخ).
---
# Kitchen design (تصميم المطبخ)

> بالعربية: one or two lines summarising the skill for the user.

## When to use
## Engineering standards        <- tables of numbers, each row with its source
## Expert design rules          <- the architect's judgement, not just code minimums
## Builders and calculators     <- exact names + JSON examples of `build` / `calculate` calls
## Procedure                    <- numbered steps Claude follows in SketchUp
## Realism checklist            <- materials, reveals, bevels, details that sell realism
## Verify                       <- capture_view angles, quantities, clearance checks
## Common mistakes
## Sources                      <- real, verifiable references with links
```

**Sources policy.** Cite only references you are confident exist and that say what you claim:
code name + edition + section (e.g. *IRC 2021 §R311.7.5.1*, *ACI 318-19 Table 7.3.1.1*,
*ADA 2010 Standards §404.2.3*, *NKBA Kitchen Planning Guidelines*, *EN 12464-1:2021*,
*Neufert Architects' Data, 4th ed.*). Give a link to the official/public page when you can
verify it (use WebSearch/WebFetch). Where a number is professional practice and not a code
requirement, say "rule of thumb" or "typical practice". Local codes govern: always remind the
user that the Iraqi / Kurdistan Region codes and the structural engineer's design take
precedence over these defaults.

## Tests

* `tests/ruby/test_<domain>.rb` – `require_relative 'test_helper'`, `include MockHelpers`,
  `fresh_model` in `setup`, then `build('name', {...})` / `calc('name', {...})`.
  Assert real numbers (sizes from bounds, calculator results checked by hand).
* `tests/ruby/test_all_builders.rb` runs every builder/calculator with defaults automatically.
* Run: `ruby -Itests/ruby tests/ruby/test_<domain>.rb` and `ruby -Itests/ruby tests/ruby/test_all_builders.rb`.
* The mock (`tests/ruby/mock_sketchup.rb`) mirrors the SketchUp API surface we use. If you need
  an API method it lacks, check the real API docs (https://ruby.sketchup.com/) first; only use
  methods that exist in SketchUp 2022.
