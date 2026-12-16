---
name: model-performance
description: Keeps big SketchUp models fast WITHOUT reducing detail or accuracy - audits what makes the model heavy (faces x copies, identical groups, huge textures, unused definitions, slow display settings, distance from the origin, loose imported CAD lines), makes repeated furniture copies of one component automatically, turns identical groups into one shared component (exact match to 0.01 mm), shows heavy furniture/trees/chandeliers as light proxies while modelling and swaps the full detail back for renders, and switches the whole model between a fast work mode and a full present mode in one call. Uses performance_audit, work_mode, groups_to_components, proxy_swap, display_mode, set_tag_visibility and create_scene. Triggers - slow, lag, heavy model, performance, speed up, optimise, too many polygons, SketchUp freezes, proxy, LOD, work mode, بطء، بطيء، ثقيل، تعليق، تسريع، تحسين الأداء، النموذج ثقيل، بروكسي، وضع العمل.
---
# Model performance without losing detail (تسريع النموذج دون تقليل الدقة)

> بالعربية: هذه المهارة تسرّع النموذج دون أن تحذف أي تفصيلة. أولاً تفحص سبب الثقل. ثم تجمع العناصر
> المتطابقة في Component واحد، فتُخزَّن الهندسة مرة واحدة فقط. وتعرض الأثاث والأشجار الثقيلة كصناديق
> خفيفة أثناء العمل، مع حفظ النسخة الكاملة في خزنة مخفية، ثم تعيدها كاملة قبل الرندر. وتبدّل بين
> عرض سريع للعمل وعرض كامل للتقديم. أداة `work_mode` تفعل كل ذلك بأمر واحد وتعيده كما كان بأمر واحد،
> والأثاث المتكرر يصبح نسخاً من مكوّن واحد تلقائياً عند البناء.

## When to use
- The user says SketchUp is slow, lags or freezes, or the model is big (a full villa with furniture).
- **Automatically** in `architect-workflow` before stage 15 (furniture) and before every render or
  `capture_view` of a big model (swap the detail back first).

## Engineering standards (why each tool keeps the detail)
| Tool | What it changes | What it never changes | Basis |
|---|---|---|---|
| `performance_audit` | nothing (read only) | — | — |
| automatic instancing (every `build`) | the 2nd, 3rd ... identical piece is placed as another copy of the 1st | the detail of every copy, names, tags, materials, positions | definition stored once for all instances (Ruby API: ComponentDefinition / ComponentInstance) |
| `work_mode` work / present | tag visibility, display effects, optional proxies | geometry, materials, a tag the user hid himself (stays hidden) | Help Center: hide geometry with tags, turn off fog and shadows while modelling |
| `groups_to_components` | identical groups → instances of one definition | vertices, materials, names, tags, positions | SketchUp stores a definition once for all its instances (SketchUp Ruby API: ComponentDefinition / ComponentInstance) |
| `proxy_swap` proxy | which definition an instance shows | the original definition (kept, protected from Purge in a hidden vault) | `ComponentInstance#definition=` swaps the definition only |
| `proxy_swap` detail | proxies back to the original | — | same |
| `display_mode` | shadows, profiles, fog, depth cue on screen | geometry, materials, scenes | `RenderingOptions`, `ShadowInfo` |
| Texture size preference | screen texture size only | the image stored in the file | SketchUp Preferences > Graphics |

Rule of thumb: SketchUp stays fluid below about 1–2 million faces drawn on a GTX-class GPU. SketchUp's own
modelling runs on one CPU core, so fewer faces drawn and fewer entities processed is what speeds it up.

## Automatic instancing (no action needed)
Every `build` of a furniture or fixture builder with an `origin` (chair, table, nightstand, dresser, sofa,
armchair, bed, wardrobe, toilet, basin_vanity, bathtub, kitchen_appliance, pendant, chandelier, wall_sconce,
floor_lamp, downlight, tree, shrub, planter, fountain, classical_column ...) is keyed by its parameters (all
except position and rotation, plus the origin height). The first piece is built normally; when the same key
is built again, the first piece becomes a component named "MZ <name>" and every repeat is a copy of it. Ten
identical chairs = one chair stored, ten drawn, full detail on each.
- Different style, size, colour or height → a different key → a separate piece. Nothing is merged by guess.
- `"unique": true` in the params builds an independent group (a piece you will edit by hand).
- If you edited the first piece by hand before building the second, the copies carry your edit: use
  `"unique": true` or Make Unique.
- Composite builders (bedroom_room, kitchen_run, dining_set ...) are not cached as a whole; the pieces
  inside them are (the two nightstands of a bedroom are one component).

## Expert design rules
- **Measure before fixing**: always start with `performance_audit`. The heaviest 3–5 items usually account
  for most of the faces (one 3D-Warehouse sofa can outweigh the whole house).
- **Components for everything repeated**: windows, doors, chairs, balusters, lights, tiles. The repo's
  builders already use components for many repeated parts; `groups_to_components` catches the rest.
- **Proxies while designing, detail while presenting.** Never send a render or `capture_view` of proxies:
  run `proxy_swap detail` first.
- **Tags are a speed tool**: hide what you are not working on (furniture, landscape, MEP, the vault). Use
  scenes "Work – structure", "Work – interiors" with `set_tag_visibility` + `create_scene`.
- **Keep the Outliner closed** on big models; it redraws on every change.
- **Laptops**: run SketchUp on the NVIDIA GPU (NVIDIA Control Panel > Manage 3D settings > Program settings
  > SketchUp > preferred graphics processor = High-performance NVIDIA processor, and OpenGL rendering GPU =
  the NVIDIA card), not on "Auto-select", which on laptops picks the integrated Intel GPU. Details in
  `fast-modeling-workflow`.
- **Near the origin**: a model (or an imported DWG / survey) hundreds of metres or kilometres from 0,0,0 shows
  clipping, shaking faces and inference errors. Move it to the origin with one Move of everything; positions
  relative to each other do not change. `performance_audit` reports the distance.
- **Imported CAD is the classic hidden weight**: thousands of loose lines, empty layers, blocks. Clean it in a
  separate file, group it, give it its own tag. `performance_audit` counts loose top-level edges.
- **Purge only after `proxy_swap detail`** or with the vault in place (it protects the originals anyway).

## Builders and calculators
```json
{"tool": "build", "builder": "performance_audit", "params": {"top": 10, "texture_limit": 2048, "origin_limit_m": 1000, "loose_limit": 5000}}
```
Returns: total faces drawn, the heaviest items with their share %, sets of identical groups, big
textures, unused definitions, display settings, distance of the model centre from the origin, loose
top-level edges/faces, and one fix per finding.

One switch for modelling and one switch back (preferred over calling the pieces one by one):
```json
{"tool": "build", "builder": "work_mode", "params": {"mode": "work", "keep": ["furniture"], "proxies": true, "min_faces": 3000}}
```
Hides the heavy entourage tags (furniture, decor, lighting, landscape by default; `keep` the one you are
editing, `hide` to choose your own list), turns shadows, profiles, fog and depth cue off, and with
`proxies` shows heavy components as boxes.

```json
{"tool": "build", "builder": "work_mode", "params": {"mode": "present"}}
```
Shows exactly the tags work mode hid, restores the display settings, swaps proxies back to full detail.

```json
{"tool": "build", "builder": "work_mode", "params": {"mode": "scenes"}}
```
Saves the scenes "MZ Work (fast)" and "MZ Present (full)" (tags + display, no camera) so the user can switch
with one click; the model is left in full mode.

```json
{"tool": "build", "builder": "work_mode", "params": {"mode": "status"}}
```

```json
{"tool": "build", "builder": "chair", "params": {"origin": [3000, 0, 0], "unique": true}}
```
An independent chair (not a copy of the earlier identical ones).

```json
{"tool": "build", "builder": "groups_to_components", "params": {"apply": false}}
```
Report first; then the same call with `"apply": true`. Three identical windows become three copies of one
component: same positions, names and tags, same faces drawn, stored once.

```json
{"tool": "build", "builder": "proxy_swap", "params": {"mode": "proxy", "min_faces": 3000}}
```

```json
{"tool": "build", "builder": "proxy_swap", "params": {"mode": "detail"}}
```

```json
{"tool": "build", "builder": "display_mode", "params": {"mode": "work"}}
```

```json
{"tool": "build", "builder": "display_mode", "params": {"mode": "presentation"}}
```

## Procedure
1. `performance_audit` → tell the user the total faces and the top 3 culprits with their share, and any
   origin or imported-CAD finding.
2. Origin far away? Ask before moving (it changes coordinates the user may rely on); then one Move of all
   to near 0,0,0.
3. `groups_to_components` (report → apply).
4. Heavy imported furniture/trees as groups? Convert them to components (right-click > Make Component, or
   `run_ruby` with `group.to_component`).
5. `work_mode work` (with `keep` = the tag being edited, `proxies: true` on furnished models), then
   `work_mode scenes` once so the user has the two scenes.
6. Before images: `work_mode present` → `capture_view` / render.
   Rendering in Blender? No swap needed: `export_blender` writes the full-detail definitions from the vault
   automatically (skill `sketchup-to-blender`).
7. Run `performance_audit` again and report the before/after numbers.

## Verify
- `work_mode status` reports `work_mode: false` and `proxies_in_view: 0` before any render.
- Same total faces in detail mode before and after `groups_to_components`.
- After `proxy_swap detail`, no definition name ends with "[proxy]" in the instances you render.
- The vault group (tag `Z09-Detail-Vault`, hidden) exists while proxies are in use. Never delete it.

## Common mistakes
- "Optimising" by lowering circle segments or deleting mouldings: that loses the detail this skill keeps.
- Rendering with proxies still in place.
- Editing one copy after `groups_to_components` or automatic instancing and expecting the others to stay
  different (use Make Unique, or build with `"unique": true`).
- Hiding tags by hand and then running `work_mode present`: it only re-shows the tags work mode itself hid.
- Buying more CPU cores for SketchUp modelling: it uses one core; single-core speed and the GPU matter.

## Sources
- SketchUp Ruby API – ComponentInstance#definition= – https://ruby.sketchup.com/Sketchup/ComponentInstance.html
- SketchUp Ruby API – Group#to_component – https://ruby.sketchup.com/Sketchup/Group.html
- SketchUp Ruby API – RenderingOptions – https://ruby.sketchup.com/Sketchup/RenderingOptions.html
- SketchUp Help – Improving performance – https://help.sketchup.com/en/sketchup/improving-performance
- SketchUp Help – Clipping and missing faces (model far from the origin) – https://help.sketchup.com/en/sketchup/clipping-and-missing-faces
- SketchUp Help – Importing and exporting CAD files (purge layers, move geometry near the origin) – https://help.sketchup.com/en/sketchup/importing-and-exporting-cad-files
- SketchUp Ruby API – Pages#add / Page#use_camera= – https://ruby.sketchup.com/Sketchup/Pages.html
