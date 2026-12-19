---
name: model-library
description: Uses the user's OWN library of ready SketchUp models on his computer (furniture, beds, wardrobes, kitchens, bathroom fittings, lamps and chandeliers, curtains, rugs, plants, decor, people, cars - e.g. D:\SketchUp_Library with thousands of .skp files from Telegram packs) - index the folder once with library_index, find models in Arabic or English with library_search (Iraqi words too - قنفة، ميز، كنتور، برده، زولية), look at the thumbnail with library_preview, then place the right one at real size with library_insert (centre on the room axis, rotation, fit_mm, tag I03-Furniture) and check with qc_check. Covers when a library model beats a computed builder, units and scale checks, heavy models, files from newer SketchUp versions and duplicates. Triggers - my library, my models, my furniture files, ready models, skp library, insert a model, مكتبتي، مكتبة سكتش أب، موديلات جاهزة، أثاث جاهز، نماذج جاهزة، ملفات سكتش أب، أدخل موديل، من مكتبتي، قرص D.
---
# The user's model library (مكتبة النماذج الخاصة بالمستخدم)

> بالعربية: المستخدم عنده آلاف الموديلات الجاهزة (أثاث وديكور وإنارة) على قرص D. فهرسها مرة واحدة، ثم ابحث بالعربي أو الإنكليزي، شاهد الصورة المصغّرة، وأدخل الموديل بحجمه الحقيقي في مكانه الصحيح.

## When to use
- The user asks for "my", "ready" or "real" furniture, names a model he has, or a builder has no such piece
  (a specific brand chair, a carved classical bed, a car, people, a particular chandelier).
- Images for a client where one hero piece must look exactly like a real product.
- Use the computed builders (`lifelike_furniture`, `varied_furniture`, `kitchen_*`) instead when the piece must fit an
  exact size, take the house palette, or be repeated in many variants: they are lighter and fully editable.

## Tools
| Tool | What it does |
|---|---|
| `library_index {root}` | Walks the folder once (minutes for thousands of files; later runs read only new or changed files). Keeps the index in the user's profile, never writes in his library. Reports models per folder and per kind, duplicate copies, files saved by SketchUp 2023+ |
| `library_categories` | The same summary later, without reading the disk |
| `library_search {query, category, limit, include_newer}` | Words from file and folder names, Arabic and English, with Iraqi synonyms; each duplicate shown once with `copies` |
| `library_preview {path}` | The thumbnail SketchUp stored in the file: LOOK at it before inserting |
| `library_insert {path, origin, rotation, anchor, fit_mm, scale, tag, name}` | One component, one undo step; the same file again reuses the loaded definition |

Kinds understood (search either word): sofa (كنبة، قنفة)، armchair (فوتيه)، chair (كرسي)، table (ميز، طاولة)، coffee_table (طاولة وسط)،
dining (سفرة، ميز طعام)، bed (سرير، غرفة نوم)، nightstand (كومدينة)، wardrobe (كنتور، دولاب، خزانة)، dresser (تسريحة)، tv (طاولة تلفزيون)،
shelf (رفوف، مكتبة)، kitchen (مطبخ)، appliance (ثلاجة، فرن، شفاط)، bathroom (حمام، مغسلة، شاور، بانيو)، lamp (ثريا، نجفة، سبوت، أباجورة)،
curtain (ستارة، برده)، rug (سجادة، زولية)، plant (نبات، سندانة)، decor (لوحة، مراية، تحفة)، door، window، stair، column، ornament،
majlis (مجلس، جلسة عربية)، outdoor، car، person، office، kids، fireplace (مدفأة)، ceiling (جبس)، modern (مودرن).

## Procedure
1. First time: `library_index {"root": "D:\\SketchUp_Library"}` (the folder the user names). Tell him in one line
   how many models, how many duplicates and how many come from a newer SketchUp.
2. `library_search` with the room and style words ("قنفة مودرن رمادي", "classic bed"). Prefer results whose `kinds`
   match the piece and whose folder matches the style. Show the user 2-3 candidates by name when the choice matters.
3. `library_preview` the best one or two; if the thumbnail is empty or shows a whole room, skip the file.
4. Decide the position from `space-planning` / `check_layout` (clearances, front of the piece toward the room):
   `origin` = centre of the footprint on the floor (anchor `center`), `rotation` 0 = as modelled.
5. `library_insert` with `fit_mm` = the real size you need (e.g. a 3-seat sofa `[2300, null, null]`, a double bed
   `[null, 2100, null]`, a chandelier `[null, null, 900]`); the model keeps its proportions.
6. Read the reply: `placed_size_mm` must be a believable real size (sofa 2000-2800 long, chair seat 450 high,
   door 2100 high). A warning about metres or other units means the file was drawn wrongly: give `fit_mm`.
7. `capture_view`, then `qc_check` (door swings, overlaps, floating pieces). Library models sit on the floor finish
   only if `origin` z is the finished floor level.

## Rules
- Never open or change the user's library files; insert only. Saving goes to the project file.
- One model per role per room from the library; for many identical chairs insert once and copy the component.
- `faces` above about 150 000 gives a warning: such a model slows SketchUp - use it once for the hero shot, or swap it
  for a render proxy (`model-performance`, `48_render_proxy`) and keep the real one for Blender (`sketchup-to-blender`).
- Files saved by SketchUp 2023 or later load into 2022 with `allow_newer`; newer features (some materials, Live
  Components) may be missing - prefer a 2022-or-older copy when the search shows one.
- Many Telegram packs repeat the same file under different folders: `copies` tells you; never insert two copies of
  one model thinking they differ.
- Tag stays `I03-Furniture` (or `decor`, `lighting`, `landscape`, `bathroom`, `kitchen` by kind) so tags, quantities
  and `qc_check` keep working.

## Examples
```json
{"tool": "library_index", "root": "D:\\SketchUp_Library"}
{"tool": "library_search", "query": "قنفة مودرن", "limit": 10}
{"tool": "library_preview", "path": "D:\\SketchUp_Library\\01_Living\\Sofas\\ModernSofa_3seat.skp"}
{"tool": "library_insert", "path": "D:\\SketchUp_Library\\01_Living\\Sofas\\ModernSofa_3seat.skp", "origin": [2500, 3600, 0], "rotation": 180, "fit_mm": [2400, null, null]}
{"tool": "library_insert", "path": "D:\\SketchUp_Library\\05_Lighting\\Chandelier_crystal.skp", "origin": [2500, 2200, 2250], "anchor": "center", "fit_mm": [null, null, 900], "tag": "lighting"}
```
The paths above show the form only; use the paths that `library_search` returns.
