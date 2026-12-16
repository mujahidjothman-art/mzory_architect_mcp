# Architectural Ornamentation Engine
**Professional Advanced · Classical / Neoclassical / Modern · 3D + Technical Documentation**

Adopted from the uploaded package (`architectural-ornamentation-engine-professional-advanced`) and wired to this
repository's SketchUp 2022 MCP server, which adds the geometry engine the package left open.

## What is in the folder
| Path | Content |
|---|---|
| `SKILL.md` | governing skill: rules, tools, parametric system, workflow, quality gate, deliverables |
| `references/` | the package guides (each with an "In this repository" section) + `motif-catalog.md` (generated from the engine), `parametric-proportions.md`, `mcp-tool-reference.md`, `output-package.md` |
| `templates/` | the package schemas (ornament parameters, material, sweep profile, example cornice) + `ornament-generate.schema.json`, `ornament-profile.schema.json`, `recipe.schema.json` and six project recipes (`*.recipe.json`) |
| `examples/` | Claude Code task prompts |

Companion skills: `ornament-classical`, `ornament-neoclassical`, `ornament-modern`, `ornament-fabrication`; quick
low-poly versions in `facade-ornaments-and-sweeps`.

## Engine (in `mcp_server/ornament/`, Python standard library only)
- `canvas.py` - 2.5D relief sculpting (variable-width strokes, blades, domes, plaques, grooves) - no undercuts, so
  every ornament can be CNC-milled, cast from a milled master or carved.
- `motifs.py` - 22 parametric motifs; `profiles.py` - moulding grammar and Vignola presets.
- `outputs.py` - preview, 16-bit heightmap, watertight STL, DXF, SketchUp mesh; `fabrication.py` - review.
- MCP tools: `ornament_catalog`, `ornament_generate`, `ornament_profile`; SketchUp builder `relief_mesh`;
  calculator `ornament_proportions`.

## Installation for Claude Code
The skills live in `skills/` of this repository and are served by the MCP tools `list_skills` / `read_skill`.
To use them as native Claude Code skills as well, copy the folders into your project's `.claude/skills/`:

```text
your-project/.claude/skills/architectural-ornamentation/
your-project/.claude/skills/ornament-classical/   (etc.)
```

## Units and boundary
Millimetres everywhere; `"nM"` strings only with `module_mm`. This is design assistance and modelling - not
structural, fire, facade-engineering or manufacturer approval. Attachments, guards, overhead and heavy elements need
project-specific verification by qualified professionals under local regulations.
