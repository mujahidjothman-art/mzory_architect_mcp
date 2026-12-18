# Changelog

## 1.3.0 (unreleased)

Design DNA: design in the style of analysed reference images.

### Added
- Ten MCP tools, with Pydantic inputs and Arabic messages (need `pip install pydantic`): `save_analysis`,
  `list_styles`, `get_style_dna`, `calculate_lighting`, `check_layout`, `check_kitchen`, `create_column`,
  `create_molding`, `place_furniture`, `apply_palette`. Lighting, kitchen and layout checks run without SketchUp.
- `check_layout` searches the widest walking route from every door to every seat, bed and wardrobe.
- `dna_furniture` builder: 24 furniture types at their real size, lod 1 (light component) or lod 3 (detailed
  builder), with a `mzory` attribute dictionary.
- `analysis/` (35 reference images, honesty tags), `styles/` (25 styles), nine Design DNA skills.

### Changed
- `qc_scan` also returns the centre, rotation, own size and `mzory` attributes of each piece.
- `save_model` waits until SketchUp has finished writing the file, reports its size, and fails when SketchUp refuses.
- The report, library and palette code moved from `scripts/` into `mcp_server/design_dna/`; the scripts still work.

### Fixed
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
