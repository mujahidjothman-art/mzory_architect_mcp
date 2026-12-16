---
name: sketchup-mcp-basics
description: How to drive SketchUp 2022 well through this Architect MCP - every tool and when to use it, millimetre units and origin conventions, one undo step per build, entity ids, the standard tag set, material keys, capture_view after each step, reading builder errors, run_ruby safety limits, performance tips and troubleshooting (server not reachable, port 9877 or a port taken by another bridge, timeouts). Load it at the start of any SketchUp session or when something goes wrong. Triggers - SketchUp, MCP, connection, error, undo, tags, سكتش أب، سكيتش اب، MCP، اتصال، خطأ، تراجع، طبقات.
---
# Using the SketchUp Architect MCP (أساسيات استخدام سكتش أب عبر MCP)

> بالعربية: هذه المهارة تشرح لـ Claude كيف يعمل داخل سكتش أب 2022 عبر هذا الـ MCP: الأدوات، الوحدات بالمليمتر،
> نقطة الأصل، خطوة تراجع واحدة لكل بناء، الطبقات القياسية، مفاتيح المواد، التقاط صورة بعد كل خطوة، وحل المشاكل.

## When to use
- First thing in every session (after `architect-workflow`), and whenever a tool call fails.
- When you are unsure which tool fits: builder vs calculator vs `run_ruby`.

## Engineering standards (conventions of this extension)

| Convention | Value | Source |
|---|---|---|
| Length unit of every parameter | millimetres; angles in degrees | `docs/CONVENTIONS.md` |
| SketchUp internal unit | inch (the extension converts with `Units.mm`) | SketchUp Ruby API – https://ruby.sketchup.com/ |
| Axes | +X east, +Y north, +Z up | `docs/CONVENTIONS.md` |
| Origin `[0,0,0]` | ground-floor FFL ±0.00 at the building's south-west corner | `docs/CONVENTIONS.md` |
| Undo | each `build`, `set_material`, `run_ruby` ... = ONE undo step | `core/dispatcher.rb` |
| Ids | `persistent_id` integers returned in `created[].id` | `core/dispatcher.rb` |
| Default site | Duhok 36.867 N, 42.988 E, UTC+3 | `setup_project`, `set_shadows` |
| Server | 127.0.0.1, port 9877 (changeable in Extensions menu; must match SKETCHUP_MCP_PORT), timeout 180 s | `mcp_server/sketchup_mcp_server.py` |

### The tools and when to use them

| Tool | Use it for | Notes |
|---|---|---|
| `list_skills` / `read_skill` | standards + exact builder parameters | read the skill BEFORE building an element |
| `sketchup_status` | is SketchUp reachable? versions, builder count | first call; if it fails see Troubleshooting |
| `model_info` | units, bounds, tags, materials, scenes, selection, camera | call after reconnecting or before editing a user's model |
| `set_units` | display units mm / cm / m | Iraqi drawings: mm (or cm) |
| `list_builders` / `build` | ALL geometry (walls, slabs, stairs, windows, kitchens ...) | prefer builders over `run_ruby` |
| `list_calculators` / `calculate` | sizing and checks, no geometry | quote results (with source) to the user |
| `list_entities` / `get_entity` | find ids, sizes, volumes, attributes | filter by `tag` or `name_contains` |
| `transform_entities` | move (mm), rotate (deg about Z), scale | one undo step |
| `delete_entities` | remove by id | destructive: confirm ids first |
| `list_materials` / `set_material` / `define_material` | finishes | keys from `core/materials.rb`, or `#RRGGBB` |
| `list_tags` / `set_tag` / `set_tag_visibility` | organise and hide trades | standard keys below |
| `view_preset` / `set_camera` / `zoom_extents` | camera | see `scenes-and-presentation` |
| `create_scene` | save a named view | or `build presentation_scenes` for a full set |
| `set_shadows` | sun for a date/time (Duhok default) | see `scenes-and-presentation` |
| `capture_view` | PNG of the view so YOU can see the model | after every major step |
| `quantities` | volumes (m3) of solid groups by tag / material | see `quantity-takeoff` |
| `select` | highlight entities for the user | good when explaining |
| `undo` | undo N steps | each build is one step |
| `make_texture` | paint a seamless wood / marble / travertine / terrazzo / concrete / plaster / fabric / boucle / leather texture and define it as a material at real size | runs in the Python server on this computer (`photoreal-modeling`) |
| `ornament_catalog` / `ornament_generate` / `ornament_profile` | professional ornament engine: list motifs; sculpt a relief, place it in SketchUp and write STL / 16-bit heightmap / DXF / manifest; compose and sweep moulding profiles | run in the Python server on this computer (`architectural-ornamentation`) |
| `save_model` / `export_model` | .skp, or .dae .obj .fbx .dwg .pdf .png ... | some formats need SketchUp Pro |
| `run_ruby` | last resort for what no builder covers | guarded, see below |

### Standard tags (`core/tags.rb`) – pass the KEY to builders / `set_tag`

| key | tag | key | tag |
|---|---|---|---|
| site | A01-Site | kitchen | I01-Kitchen |
| foundation | S01-Foundations | bathroom | I02-Bathroom |
| structure | S02-Columns-Beams-Slabs | furniture | I03-Furniture |
| walls | A02-Walls | decor | I04-Interior-Decor |
| openings | A03-Doors-Windows | lighting | E01-Lighting |
| stairs | A04-Stairs | electrical | E02-Power-Points |
| roof | A05-Roof | plumbing | P01-Plumbing |
| facade | A06-Facade-Decor | landscape | L01-Landscape |
| floors | A07-Floor-Finishes | annotation | Z01-Annotation |
| ceilings | A08-Ceilings | reference | Z02-Reference |

Material keys: call `list_materials` (concrete, block_concrete, plaster_white, marble_carrara, oak_floor,
glass_clear ...). The full key table with real-world meaning is in the `materials-and-realism` skill.

## Expert design rules
1. **Plan before geometry.** Area schedule (`space_program`), grid (`grid_lines`), levels (`level_marker`), then
   structure, walls, openings, finishes, furniture, lighting, presentation.
2. **One element = one group**, named like a drawing label (`Wall W3 200 mm`, `Window W1 1200x1500`), on a
   standard tag. Never draw loose faces in the model root: they stick to everything.
3. **Keep the user's model safe.** Read `model_info` first on an existing model; never delete what you did not
   create without asking; prefer `undo` to fix your own mistakes.
4. **Check with numbers, then with eyes.** `calculate` for code checks, `capture_view` to see, `get_entity` for
   sizes. Report both to the user.
5. **Work in metres in conversation, millimetres in tool calls.** "4.20 m" → `4200`.

## Builders and calculators
Start of a project:
```json
{"builder": "setup_project", "params": {"unit": "mm"}}
{"builder": "grid_lines", "params": {"x_bays": [4000, 4500, 4000], "y_bays": [4200, 3600]}}
{"builder": "level_marker", "params": {"storeys": 2, "floor_to_floor": 3200, "plinth": 450}}
```
Reading an error: builders validate input first, so an error such as
`room_block.length: 50.0 is below the minimum 100` or `unknown parameter(s) lenght` means NOTHING was built
(the operation was aborted). Fix the parameter and call again. `Unknown builder 'x'. Did you mean: ...` lists
close names.

Every `build` reply contains `created` (ids, tag, bounds in mm), `notes` (engineering notes to pass on),
`warnings` (things below standard – always tell the user) and sometimes `data` (schedules, areas).

## Procedure
1. `sketchup_status` → if it fails, follow Troubleshooting.
2. `read_skill('architect-workflow')`, then this skill, then the skill for each element.
3. `model_info`; on a new model `build setup_project`.
4. For each element: read its skill → `calculate` (size it) → `build` → `capture_view` → fix with `undo` /
   `transform_entities` / rebuild.
5. Hide tags you are not working on (`set_tag_visibility`) to keep SketchUp fast and the views readable.
6. At milestones: `save_model` (ask the user for a path the first time), create scenes.

## Realism checklist
See `materials-and-realism`; in short: real-size textures, separate materials per part, glass transparent,
nothing coplanar (z-fighting), small bevels on visible edges.

## Verify
- After each build: `capture_view` (`view_preset iso` or `eye_level`). Look for floating parts, gaps, z-fighting,
  wrong rotation, wrong side of a wall.
- `get_entity` on the main group: bounds in mm must match what you intended.
- `quantities` should list solids with volumes; a missing volume means a non-manifold group.

## run_ruby safety limits
- Blocked words include `system`, `exec`, `File.write`, `require`, `eval`, `send`, sockets, `ENV`, backticks.
  Do not try to get around the block; if the user really needs it they can enable *Allow unrestricted Ruby* in
  Extensions > Architect MCP – explain the risk and prefer a builder.
- Helpers inside `run_ruby`: `model`, `ents`, `mm(v)`, `pt(x,y,z)`, `mat(key)`, `tag(key)`, `build(name, params)`.
- Keep snippets short, wrap new geometry in a group, and remember the code runs in ONE undo step.

## Performance tips for SketchUp 2022
- Repeated objects (> 20: balusters, chairs, tiles, trees, light fittings) as components (`add_instance`), not
  copied groups: one definition is stored once.
- Circles 16–32 segments; avoid huge counts of small faces; avoid 3D text.
- Hide tags (`set_tag_visibility`) for heavy trades (furniture, landscape) while modelling; turn shadows off
  while modelling and on only for presentation.
- Purge unused components/materials before saving (Window > Model Info > Statistics > Purge Unused, or
  `run_ruby`: `model.definitions.purge_unused; model.materials.purge_unused`).
- Very large builds may approach the 180 s timeout: build per storey or per room.

## Troubleshooting
| Symptom | Cause | Fix |
|---|---|---|
| `Cannot reach SketchUp on 127.0.0.1:9877` | SketchUp closed or server not started | Open SketchUp 2022 → Extensions > Architect MCP (Claude) > Start server |
| `Port 9877 ... answers, but not as Architect MCP` | Another program (often another SketchUp MCP extension) uses the port | Extensions > Architect MCP (Claude) > Change port..., and set the same `SKETCHUP_MCP_PORT` for the MCP server |
| still unreachable | port changed / used by another program | menu > change port; set `SKETCHUP_MCP_PORT` in the Claude config to the same number |
| `did not answer within 180 s` | a long build or a modal dialog is open in SketchUp | close dialogs; call `model_info`; split the build; raise `SKETCHUP_MCP_TIMEOUT` |
| a build timed out — retry? | SketchUp may still finish the edit after the client gave up | **never retry blindly**: `list_entities` / `model_info` first, then build only what is missing (a blind retry builds it twice); read-only calls are safe to repeat (zinin/sketchup-mcp2 troubleshooting, MIT) |
| `Unknown builder` | typo / different version | `list_builders` |
| build gives no volume in `quantities` | open (non-solid) geometry | rebuild with builders; do not draw loose faces |
| things merged together | geometry drawn in the same context | always use separate groups |
| export failed | format needs Pro (dwg, ifc, pdf vector) | export .skp/.dae/.png instead |

## Common mistakes
- Passing metres or centimetres (`4.2`) instead of millimetres (`4200`).
- Forgetting that z = 0 is FFL, so the natural ground is at −plinth (e.g. −450).
- Creating many scenes before the model is finished (scenes keep the old camera; update them at the end).
- Using `run_ruby` for things a builder does: no validation, no notes, no standards.
- Not telling the user the warnings a builder returned.

## Sources
- zinin/sketchup-mcp2 (MIT) – troubleshooting: timeouts and safe retries – https://github.com/zinin/sketchup-mcp2/blob/main/docs/troubleshooting.md
- SketchUp Ruby API reference – https://ruby.sketchup.com/ (Entities, Pages, ShadowInfo, Camera)
- SketchUp Help Center – Creating Scenes – https://help.sketchup.com/en/sketchup/creating-scenes
- SketchUp Help Center – Materials, Textures, and Environments – https://help.sketchup.com/en/sketchup/adding-colors-and-textures-materials
- Model Context Protocol – https://modelcontextprotocol.io/
- This repository: `docs/CONVENTIONS.md`, `core/tags.rb`, `core/materials.rb`, `core/dispatcher.rb`.
