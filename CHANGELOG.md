# Changelog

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
