# analysis - Design DNA of the reference images

One folder per project of `design_refs/` (images are kept local, see `design_refs/README.md`).

| File | What it is |
|---|---|
| `<image>.json` | the analysis of one image on 12 axes; **source of truth**. Every value is `{value, tag, confidence, evidence or source}` with tag `visible` / `inferred` / `assumed` |
| `<image>.md` | English report generated from the JSON (`python scripts/render_analysis.py`) |
| `l07_*.ar.md` | the hand-written Arabic template report (phase 1) |
| `design_dna.json` | patterns shared by the images of the project (`python scripts/build_design_dna.py`); the `patterns` list is hand-written and kept on rebuild |

`styles/<style_key>.json` accumulates each style over all projects (same script; a `rules` field is kept on rebuild).
Colours: `python scripts/sample_palette.py design_refs/<project>`. Lighting and kitchen numbers come from the
calculators `lighting_lumen_method` and `kitchen_work_triangle` of the SketchUp extension.

Schema: `mzory.design_analysis/0.1-draft` (Pydantic models come in phase 3).
