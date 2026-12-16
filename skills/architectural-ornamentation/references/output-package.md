# Output package (3D + technical documentation)

`ornament_generate` writes, per component ID:

| File | For | Notes |
|---|---|---|
| `<ID>_preview.png` | approval | raking light from the upper left with cast shadows and cavity darkening |
| `<ID>_heightmap16.png` + `_heightmap.json` | CNC relief CAM (Vectric Aspire, Carveco, ArtCAM) | 16-bit grey, white = high; JSON gives width, height and z max in mm |
| `<ID>.stl` | CNC 3D toolpaths, 3D printing, mould masters | closed solid, relief on a backing plate, z = out of the block, mm |
| `<ID>_outline.dxf` | blank cutting, router boundary, installation set-out | layer ORNAMENT_OUTLINE; ORNAMENT_JOINTS = piece joints |
| `<ID>_manifest.json` | regeneration, schedules | parameters, overall size, fabrication review, assumptions, unresolved checks (schema `templates/ornament-parameters.schema.json`) |

`ornament_profile` writes `<name>.dxf` (section at 1:1, wall face on x = 0) for hot-wire cutting and the
sweep schedule. In SketchUp each ornament is one component `AO <ID>`; repeats are instances.

Drawings: make scenes with `create_scene` (front elevation, section via `documentation_scenes`, 3D view) and
dimension with the `construction-documentation` skill. Schedules: read the manifests.
