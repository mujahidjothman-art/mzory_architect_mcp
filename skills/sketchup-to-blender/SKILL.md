---
name: sketchup-to-blender
description: Moves the SketchUp model to Blender for rendering with NO loss of accuracy and keeps SketchUp light - one export_blender call writes a .glb (glTF 2.0, read natively by Blender; tested on 4.2 LTS and 5.3, unlike Collada which Blender 5.0 removed) with exact geometry in metres, components as shared meshes, real-size textures, PBR materials from the material names, lamps with lumens from the light fittings, SketchUp scenes as cameras and the SketchUp sun; full detail is exported even while proxy_swap shows light boxes; render_proxy stand-ins are replaced in Blender by full-detail assets from your library; blender/mzory_blender_import.py then merges vertices, smooths by angle, adds non-destructive bevels and bump, builds the sky and sets up Cycles for a 6 GB GPU. Triggers - Blender, render in Blender, export to Blender, glb, gltf, Cycles, Eevee, proxy asset, high-poly furniture, realistic render, بليندر، رندر بليندر، تصدير إلى بليندر، تحويل إلى بليندر، glb، رندر واقعي، أصول عالية التفاصيل.
---
# SketchUp → Blender without losing detail (من سكتش أب إلى بليندر دون فقدان الدقة)

> بالعربية: سكتش أب للتصميم والقياسات الدقيقة، وبليندر للرندر والتفاصيل الثقيلة. أمر واحد يصدّر النموذج
> كله إلى ملف .glb بنفس الأبعاد تماماً، مع الخامات والإضاءة والكاميرات والشمس. ثم يضيف سكربت بليندر
> الحواف المشطوفة والنعومة، ويضع الأثاث عالي التفاصيل مكان الصناديق الخفيفة. بهذا يبقى سكتش أب خفيفاً،
> والرندر كاملاً.

## When to use
- Whenever the final images are rendered in Blender (Cycles/EEVEE), and whenever SketchUp gets slow
  because of heavy furniture, trees, cars or chandeliers that only matter in the render.
- With `model-performance` (keeps SketchUp fast) and `materials-and-realism` (material names drive the PBR).

## Engineering standards
| Item | Value / rule | Source |
|---|---|---|
| Exchange format | glTF 2.0 binary (.glb): built into Blender's importer in every current version | Khronos glTF 2.0 spec; Blender manual |
| Collada (.dae) | built-in Collada import/export **removed in Blender 5.0** (4.5 LTS was the last) | Blender developer forum announcement |
| Units / axes | metres, Y up in the file; Blender converts back to Z up, so SketchUp X/Y/Z = Blender X/Y/Z | glTF 2.0 spec (coordinate system and units) |
| Precision | float32 positions: ≈ 0.004 mm at 50 m from the origin (well below any drawing tolerance) | IEEE 754 float32 (24-bit mantissa) |
| Instancing | every component definition is written once; all its copies share that mesh in Blender | glTF nodes/meshes |
| Lamps | KHR_lights_punctual, intensity = lumens ÷ 4π candela; Blender converts at 683 lm/W | KHR_lights_punctual; Blender glTF importer |
| Glass / water / metal | KHR_materials_transmission + ior, metallic/roughness from the material name | glTF PBR extensions |
| Best fixed render settings for a GTX 1660 Ti (6 GB) | Cycles GPU (OptiX or CUDA), adaptive sampling, OpenImageDenoise; keep textures ≤ 4K | typical practice |

## Expert design rules
- **Split the work**: SketchUp holds what must be exact (walls, openings, levels, joinery, stairs, ceilings);
  Blender adds what only the eye needs (rounded edges, fabric folds, displacement, dense trees, decor).
- **Never "optimise" by lowering segments or deleting detail in SketchUp.** Use `proxy_swap` (detail kept in
  the vault and exported automatically) or `render_proxy` (detail lives only in Blender).
- **Edges**: SketchUp edges are knife-sharp; real objects are not. The Blender bevel (1.5 mm architecture,
  3 mm furniture) is a modifier, so the mesh and its dimensions are unchanged.
- **Asset library**: one folder of .blend files; each asset is a collection (or object) named exactly like the
  proxy (`sofa_chesterfield_3s`). Model assets at real size; the importer centres them on the proxy in plan and
  stands them on its bottom, and reports any size difference over 5 %.
- **Lighting is physical**: a 1200 lm pendant arrives as ≈ 1.8 W in Blender. For interiors raise the camera
  exposure (Render ▸ Color Management ▸ Exposure +2 to +4), as a photographer would, instead of faking lamp power.
- **Re-export freely**: the SketchUp model stays the master. Re-export the .glb after every design change and
  re-run the importer in a fresh Blender scene, or keep a Blender "look" file and replace only the imported collections.

## Builders and calculators
```json
{"tool": "build", "builder": "render_proxy",
 "params": {"asset": "sofa_chesterfield_3s", "origin": [1200, 800, 0], "rotation": 0, "size": [2200, 950, 780],
            "tag": "furniture"}}
```
A light box with the real size; the strip on its -Y face shows its front. Copies share one component.

Export (MCP tool, not a builder):
`export_blender` with `{"path": "C:/Users/<you>/Documents/villa.glb"}`. Options: `tags` (only these tags),
`selection_only`, `include_hidden`, `lights`, `cameras`. It returns faces, meshes, reused instances, lamps,
cameras, proxies and full-detail definitions restored from `proxy_swap`.

Blender side (`blender/mzory_blender_import.py`):
- Tested with Blender 4.2 LTS and 5.3; written to run on 3.6 and later.
- Add-on: Preferences ▸ Add-ons ▸ Install ▸ the file; then File ▸ Import ▸ *Mzory SketchUp (.glb)*.
- Command line: `blender --python mzory_blender_import.py -- --glb villa.glb --library D:/assets --save villa.blend`
- Blender MCP: run the file, then `import_mzory(r"...\villa.glb", library=r"D:\assets")`.

## Procedure
1. `performance_audit` (`model-performance`) → `groups_to_components` → `proxy_swap proxy` for heavy
   components; use `render_proxy` for assets that exist only in Blender.
2. Set the scenes you want as cameras (`create_scene`) and the sun (`set_shadows` with the real date/time).
3. `export_blender` → tell the user the path and the stats (faces, lamps, cameras, proxies).
4. In Blender: run the importer with the asset library; read its report (missing assets, size mismatches).
5. Pick the camera, adjust exposure, render. Change the design in SketchUp, never in Blender, then re-export.

## Verify
- Report: `proxies_missing` empty, `proxy_size_mismatch` empty or explained.
- Measure one wall and one door in Blender (N panel ▸ Dimensions): same mm as SketchUp.
- Sun direction in Blender matches the SketchUp shadows of the same scene.

## Common mistakes
- Exporting Collada for Blender 5 (no importer any more) or OBJ (loses instancing, lamps and cameras).
- Rendering with SketchUp proxies visible (the importer hides them; do not unhide).
- Assets modelled at the wrong scale (cm vs m): the size-mismatch report catches it.

## Sources
- Khronos – glTF 2.0 specification – https://registry.khronos.org/glTF/specs/2.0/glTF-2.0.html
- Khronos – KHR_lights_punctual – https://github.com/KhronosGroup/glTF/tree/main/extensions/2.0/Khronos/KHR_lights_punctual
- Blender devtalk – Moving Collada I/O to legacy status (removed in 5.0) – https://devtalk.blender.org/t/moving-collada-i-o-to-legacy-status/34621/79
- Blender Manual – glTF 2.0 import/export – https://docs.blender.org/manual/en/latest/addons/import_export/scene_gltf2.html
- SketchUp Ruby API – PolygonMesh, UVHelper, ShadowInfo – https://ruby.sketchup.com/
