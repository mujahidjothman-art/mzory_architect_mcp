---
name: fast-modeling-workflow
description: The habits and one-time settings that keep SketchUp 2022 fluid on a real project without lowering accuracy or detail - computer setup (NVIDIA GPU instead of integrated Intel on laptops, drivers, single-core CPU, RAM), file hygiene (clean imported DWG and 3D Warehouse models in a separate file first, purge, model near the origin, light textures), model structure (components for every repeat, tags per trade, nesting kept shallow) and the daily loop (work_mode work while modelling, work_mode present before images, Outliner closed, save often). Uses performance_audit, work_mode, groups_to_components and proxy_swap. Triggers - SketchUp slow on my laptop, settings for speed, before I start a big project, import DWG, 3D Warehouse model heavy, GPU, graphics card, NVIDIA, workflow, عادات العمل، إعدادات السرعة، كرت الشاشة، استيراد أوتوكاد، تنظيف الملف، سكتش أب بطيء على اللابتوب.
---
# Fast modelling workflow (عادات وإعدادات تجعل سكتش أب سريعاً دون أي تنازل عن الدقة)

> بالعربية: البطء في سكتش أب له أربعة مصادر حقيقية. الأول جهاز يشغّل البرنامج على كرت الشاشة الخطأ. الثاني
> ملف محمّل بخطوط أوتوكاد ونماذج 3D Warehouse غير منظّفة. الثالث تكرار المجموعات بدل المكوّنات. الرابع
> عرض كل شيء بكل المؤثرات طوال الوقت. هذه المهارة تعالج المصادر الأربعة بإعدادات وعادات، ولا تحذف أي تفصيلة.

## When to use
- At the start of a big project (villa with interiors, site with landscape), once per computer and once per
  file.
- When the user says SketchUp is slow on a laptop, or slow right after importing a DWG or a 3D Warehouse model.
- Together with `model-performance` (the tools); this skill is the checklist around them.

## Engineering standards (what actually limits speed)
| Limit | Fact | What helps | What does NOT help |
|---|---|---|---|
| CPU | SketchUp modelling runs on one core | higher single-core speed (PassMark single-thread score) | more cores (they help renderers, not modelling) |
| GPU | everything visible is drawn every frame; profiles, shadows, fog cost the most | the dedicated NVIDIA/AMD card, current driver, fewer effects while modelling | a stronger GPU when the laptop still runs SketchUp on the Intel chip |
| Visible geometry | the more faces and edges on screen, the slower | tags, scenes, proxies (`work_mode`) | deleting detail |
| Stored geometry | every group is its own copy; a component is stored once | components for repeats (automatic in this repo's builders) | copy-pasted groups |
| Coordinates | display precision is tuned for metres, not kilometres from the origin | model near 0,0,0 | — |
| File content | imported DWG brings loose lines, empty layers, blocks; Warehouse models bring hidden polygons and huge textures | clean in a separate file, purge | importing straight into the master model |

## Expert design rules
### 1. Computer (once)
- **Laptop with Intel + NVIDIA**: NVIDIA Control Panel > Manage 3D settings > Program settings > SketchUp
  (add SketchUp.exe if missing) > Preferred graphics processor = High-performance NVIDIA processor; set
  OpenGL rendering GPU to the NVIDIA card. Windows 10/11 also: Settings > System > Display > Graphics >
  SketchUp > High performance. "Auto-select" puts SketchUp on the integrated Intel GPU.
- Check inside SketchUp: Window > Preferences > Graphics should name the NVIDIA card, not "Intel".
- External monitor through a dock may force the integrated GPU: plug the monitor directly into the laptop.
- Update the NVIDIA driver (the Studio driver is the stable choice for design software).
- Plugged in, Windows power mode "Best performance": on battery the CPU and GPU slow down.
- 16 GB RAM is enough for a furnished villa; RAM is rarely the limit, single-core speed and the GPU are.

### 2. File hygiene (every import)
- **DWG**: open it in AutoCAD first, copy only what you need to a new file (or WBLOCK), run PURGE (all),
  OVERKILL, FLATTEN for 2D plans, move it near the origin; then import into an EMPTY SketchUp file, group
  it, put it on one tag (e.g. `Z02-Reference`), purge, and only then copy it into the master model.
- **3D Warehouse / downloaded furniture**: open it in its own file, check Entity Info / Model Info >
  Statistics (faces), purge, reduce textures above 2048 px, make it a component, save it to your library,
  and insert that.
- **Window > Model Info > Statistics > Purge Unused** before each save of a milestone.
- **Origin**: the model sits at or near 0,0,0. A survey in real coordinates is moved once to the origin
  (keep the shift written in the file name or a text so you can return to survey coordinates).

### 3. Structure (while modelling)
- Every repeated thing is a component. This repo's builders do it automatically: the second identical chair
  is a copy of the first. Existing groups: `groups_to_components`.
- One tag per trade, as the builders already use (walls, openings, furniture, landscape ...). Raw geometry
  stays on Untagged (Layer0); only groups and components carry tags.
- Keep nesting shallow: a chair inside a room inside a floor is fine; ten levels of groups is not.
- Arcs and circles: keep the segment counts the builders use; do not raise them "for quality" on parts
  seen from afar, and never lower them on parts that must be exact.

### 4. Daily loop
- Start: `work_mode work` with `keep` = what you edit today.
- Outliner closed on big models (it refreshes on every change). Entity Info open is fine.
- Before images or `capture_view`: `work_mode present`.
- Save often; turn on auto-save (Preferences > General) but not every 1-2 minutes on a heavy file.
- After a heavy import or a long session: `performance_audit`, then compare with the last numbers.

## Builders and calculators
```json
{"tool": "build", "builder": "performance_audit", "params": {"top": 5}}
```
First call on any slow file. It lists the heaviest items, identical groups, big textures, unused
definitions, display effects, the distance from the origin and loose imported CAD lines.

```json
{"tool": "build", "builder": "work_mode", "params": {"mode": "work", "keep": ["walls", "openings"]}}
```

```json
{"tool": "build", "builder": "work_mode", "params": {"mode": "scenes"}}
```

```json
{"tool": "build", "builder": "work_mode", "params": {"mode": "present"}}
```

```json
{"tool": "build", "builder": "groups_to_components", "params": {"apply": false}}
```

## Procedure
1. Ask the user one question if unknown: laptop or desktop, and which GPU. Give the GPU setting steps once.
2. `performance_audit`; report the top 3 causes in plain words (e.g. "one imported sofa = 41 % of the faces").
3. Imported CAD or Warehouse items among the causes → the cleaning steps above, in a separate file.
4. `groups_to_components` (report, then apply) for old groups.
5. `work_mode work` + `work_mode scenes`.
6. Work. Before images: `work_mode present`.
7. `performance_audit` again; report before/after.

## Verify
- Preferences > Graphics names the dedicated card.
- `performance_audit`: origin distance small, few loose top-level edges, no unused definitions.
- `work_mode status` before images: `work_mode: false`, `proxies_in_view: 0`.

## Common mistakes
- Lowering circle segments or deleting mouldings to "speed up": detail lost, and the real cause stays.
- Importing a raw DWG into the finished model: hundreds of empty tags and thousands of loose lines.
- Buying an 8-16 core CPU for modelling speed: SketchUp modelling uses one core.
- Leaving profiles and shadows on while modelling a furnished interior.
- Testing speed on battery power.

## Sources
- SketchUp Help – Improving performance (hide geometry with tags, turn off fog and shadows, purge, simple styles) – https://help.sketchup.com/en/sketchup/improving-performance
- SketchUp Help – Importing and exporting CAD files (purge unused layers, move geometry near the origin, reduce file size) – https://help.sketchup.com/en/sketchup/importing-and-exporting-cad-files
- SketchUp Help – Clipping and missing faces (model far from the origin) – https://help.sketchup.com/en/sketchup/clipping-and-missing-faces
- SketchUp Blog – Far out: display problems due to distance – https://blog.sketchup.com/film-tv/far-out-sketchup-display-problems-due-distance
- SketchUp Help – Making a detailed model in a lightweight way – https://help.sketchup.com/en/making-detailed-model-lightweight-way
- SketchUp Forum – Hardware recommendations (single core, clock speed) – https://forums.sketchup.com/t/hardware-recommendations-community-feedback/33180
- SketchUp Forum – How much would SketchUp Pro benefit from a CPU upgrade? – https://forums.sketchup.com/t/how-much-would-sketchup-pro-benefit-from-a-cpu-upgrade/187641
- SketchUp Forum – NVIDIA control panel: automatic selection prefers integrated Intel graphics – https://forums.sketchup.com/t/sketchup-2016-pro-hanging-up-on-startup/21133/19
- SketchUp Forum – OpenGL rendering GPU setting – https://forums.sketchup.com/t/sketchup2020-can-not-use-a-standalone-graphics-card/283822
- SketchUp Forum – Docks and external monitors forcing integrated graphics – https://forums.sketchup.com/t/sketchup-not-using-nvidia-gpu/206187
- SketchUcation – DWG/DXF import tips (PURGE, OVERKILL, FLATTEN before import) – https://community.sketchucation.com/post/1315012
