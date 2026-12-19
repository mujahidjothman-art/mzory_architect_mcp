# Changelog

## 1.3.0 (unreleased)

Design DNA: design in the style of analysed reference images. Realistic furniture, pieces that are really fixed, and
building with the extensions installed in the user's SketchUp.

### Added
- Furniture variety: `varied_furniture` chooses a design family, cloth, palette colour and leg finish not used in other
  rooms of the model nor in earlier projects (history in `~/.mzory_architect/furniture_history.json`), pieces of one
  room match; `variety_audit` lists repeats; `house_palette` sets the colour family. Skill `furniture-variety`.
- House colour system from the user's own images: MCP tool `build_color_system` (CIELAB sampling that keeps small
  accents, roles, k-means families, LRV and undertone) and `scripts/build_color_system.py`. Skill `house-color-system`.
- Wall decor: `wall_decor` (8 treatments, 10 focal pieces, sconce pairs, windows kept clear, different per room) and
  the calculator `wall_decor_layout`. Skill `wall-decor`.
- `lifelike_furniture` builder and skill: 20 computed types (sewn cushions, draped throws and duvets, curved channelled
  sofas, barrel chairs, fluted tables, curtains on rings and brackets, real leaves ...). `place_furniture` and
  `dna_furniture` use it by default; lod 1 stays for quick studies.
- Cloth materials in any colour: `velvet #2F4F3F`, `boucle`, `linen`, `cotton`, `leather`, `knit`, from six generated
  neutral textures. The library fabrics use them too.
- Pieces fix themselves: lamps reach the ceiling above, curtains, mirrors and pictures go back to the wall, the rest
  stands on the floor or rug (`attach`). `qc_check` reports every piece that touches nothing (`floating`).
- Other extensions: tools `list_plugins`, `plugin_commands`, `plugin_run`, `plugin_build` (tube, loft, loft_path, skin,
  thicken, bend, smooth, gypsum_ceiling). Licence, update, uninstall and web commands are refused. Ten skills cover
  every extension found on the user's computer.
- `display_mode` `interior` for images of closed rooms.
- Ten MCP tools, with Pydantic inputs and Arabic messages (need `pip install pydantic`): `save_analysis`,
  `list_styles`, `get_style_dna`, `calculate_lighting`, `check_layout`, `check_kitchen`, `create_column`,
  `create_molding`, `place_furniture`, `apply_palette`. Lighting, kitchen and layout checks run without SketchUp.
- `check_layout` searches the widest walking route from every door to every seat, bed and wardrobe.
- `dna_furniture` builder: 24 furniture types at their real size, with a `mzory` attribute dictionary.
- `analysis/` (35 reference images, honesty tags), `styles/` (25 styles), nine Design DNA skills.

### Changed
- `wall` and `partition` join the walls they touch (`join`, on by default) and plaster free ends.
- `qc_scan` also returns the centre, rotation, own size and `mzory` attributes of each piece.
- `save_model` waits until SketchUp has finished writing the file, reports its size, and fails when SketchUp refuses.
- The report, library and palette code moved from `scripts/` into `mcp_server/design_dna/`; the scripts still work.

### Fixed
- Walls drawn one by one left a notch at the corner that showed the grey block core.
- Closed sweeps (cornices, ceiling bands, pediments): Follow Me left the start section inside the loop, which showed
  as a hairline and stopped the moulding from being a solid.
- `drip_sill` profile doubled back on its own edge.
- Ruby tests that had never been run: four of 1.2.0 and five of `test_envelope.rb`.

## 1.2.0 (unreleased)

Found while building a real two-storey classical villa from an AutoCAD drawing.

### Added
- `import_dxf_plan` tool: reads a DXF plan (double-line walls, door arcs, window symbols, room labels,
  several floors in one drawing), writes a plan JSON in mm and optionally builds every wall with its
  openings. Needs the optional package `ezdxf`.
- `qc_check` tool: furniture against door swings and the 600 mm approach zone (exact from the plan's
  door arcs, conservative from the model), and furniture against furniture. Arabic messages.
- `qc_scan` extension command (read-only) used by `qc_check`: doors at any depth with world bounds,
  and the furniture.
- `colonnade`: `axis_positions` for free column axes, e.g. paired 2+2 porticoes.
- `kitchen_layout`: `auto_fit` (default on) drops plain units, widest first, when a run is longer than
  its wall, instead of failing; the work-triangle check uses the fitted runs.
- `bed`: `nightstand_width` (300-700 mm) for narrow rooms.
- `pyproject.toml` (`uv run pytest`), GitHub Actions CI for the Python and Ruby tests.
- `design_refs/` for reference images (kept local, not published) with a committed `refs.json` index.

### Changed
- `run_ruby` description: tool ids are persistent ids (`find_entity_by_persistent_id`).
