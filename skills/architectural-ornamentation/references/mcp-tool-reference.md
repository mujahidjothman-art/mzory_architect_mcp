# MCP tool reference (this repository's SketchUp server)

All lengths mm, angles degrees. Facade-local axes: x along the wall, wall face at y = 0, relief toward -Y, z up.

## `ornament_catalog` (read-only)
Returns motifs (style, category, description, params with default / min / max / unit), profile presets and
elements, fabrication materials and detail levels. Call it first.

## `ornament_generate`
| Field | Meaning |
|---|---|
| `motif` | catalogue name (required) |
| `params` | motif parameters; numbers = mm, `"1.5M"` = modules with `module_mm` |
| `component_id` | stable ID `AO-<ZONE>-<ELEMENT>-<NN>`; becomes the component and file names |
| `style` | classical / neoclassical / modern / hybrid (recorded in the manifest) |
| `detail` | draft (fast look) / standard / high (fabrication) |
| `place` | build in SketchUp (default true) |
| `placement` | `surface` wall / ceiling / column, `origin` [x, y, z] (motif centre on the surface), `rotation`, `repeat` [count, spacing], `column_diameter`, `tag` facade / ceiling / interior / column |
| `material` | SketchUp material (default `stucco_ornament`) |
| `fabrication` | `material` eps / pu_foam / grc / gypsum / stone / mdf / wood, `process`, `tool_diameter`, `max_piece` [w, h], `coat_mm`, `feed`, `stepover_ratio` |
| `backing_mm` | STL backing plate (default 10) |
| `outputs` | subset of preview, heightmap, stl, dxf, manifest |
| `out_dir` | default `~/Documents/MzoryOrnaments/<component_id>` (env `SKETCHUP_MCP_ORNAMENTS`) |

Returns the preview image + overall size, grid, files, fabrication review, warnings, SketchUp result.
Without SketchUp running the files are still written and `sketchup` says "not placed".

## `ornament_profile`
`preset` or `elements` ([[type, height, projection], ...], with `in_modules` + `module_mm`), `scale`, `name`,
`dxf`, `out_dir`, `sweep` (any `sweep_moulding` params - shape, path, closed, z, opening, origin, material).
Returns closed points, stats (area, perimeter, projection, height, wall contact, self_intersects) and the DXF path.

## Related builders and calculators
`sweep_moulding`, `relief_ornament` (light concept reliefs), `relief_mesh` (used by ornament_generate),
`cornice_band`, `window_surround`, `classical_column`, `entablature`, `colonnade`, `balustrade`, `ceiling_cornice`,
`ceiling_medallion`, `coffered_ceiling`; calculators `ornament_proportions`, `classical_order_proportions`,
`eps_moulding_check`, `balustrade_layout`.
