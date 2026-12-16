---
name: project-phasing
description: Organising a project in stages from brief to handover - RIBA Plan of Work 2020 stages (0 strategic definition to 7 use) and the familiar concept / schematic / design development / construction documents phases, what to model and what to deliver at each stage (massing, layout, detailed model, working drawings, BOQ), decision gates with the client, the municipal permit and Kurdistan Engineers Union stamps, the construction sequence on site for a villa (excavation to finishes) mapped to SketchUp tags and scenes, and a 4D-style phase view of the model. Uses architect-workflow, create_scene, set_tag_visibility, quantities and the QA skill. Triggers - phases, stages, project plan, schedule, timeline, RIBA, design stages, construction sequence, deliverables, milestones, مراحل المشروع، مراحل التصميم، جدول زمني، تسلسل التنفيذ، تسليمات، رخصة البناء، مراحل البناء.
---
# Project phasing (مراحل المشروع من الفكرة إلى التسليم)

> بالعربية: تقسّم هذه المهارة المشروع إلى مراحل واضحة. لكل مرحلة ما يُرسم وما يُسلَّم وما يوافق عليه
> العميل قبل الانتقال إلى التالية. وتربط تسلسل التنفيذ في الموقع بطبقات سكتش أب ومشاهده، فترى النموذج
> مرحلة بمرحلة: الحفر ثم الأساسات ثم الهيكل ثم الجدران ثم التشطيبات.

## When to use
- At the start of any project (to agree scope and stages), when the user asks "what's next?", and to produce
  a construction-sequence presentation.
- `architect-workflow` says *how* to model each stage; this skill says *when* and *what to hand over*.

## Engineering standards
| Stage (RIBA 2020) | Usual name | Model content | Deliverable |
|---|---|---|---|
| 0 Strategic definition | — | none | brief, budget, plot data |
| 1 Preparation and briefing | brief | plot, setbacks, sun | space program (`space_program`) |
| 2 Concept design | concept / SD | massing, zoning, `program_blocks` | 2–3 options, views |
| 3 Spatial coordination | design development | walls, openings, grid, levels, stair, facades | plans, elevations, sections for the permit |
| 4 Technical design | construction documents | structure, MEP points, details, finishes | working drawings, schedules, BOQ |
| 5 Manufacturing and construction | construction | site changes | site instructions, as-built updates |
| 6 Handover | handover | as-built model | as-built set, manuals |
| 7 Use | in use | — | maintenance |

Stages: RIBA Plan of Work 2020. The permit drawings, the Duhok municipality submission and the Kurdistan
Engineers Union stamps follow local procedures; confirm them with the municipality.

## Expert design rules
- **Never detail an unapproved concept**: get a written client sign-off at the end of stages 2 and 3.
  Changes after stage 4 cost many times more.
- **One model, many phases**: keep one SketchUp model; show phases by tags (the standard tags already split
  site, foundations, structure, walls, openings, roof, finishes, MEP, furniture).
- **Construction sequence (villa)**: setting-out → excavation → blinding and foundations → ground beams and
  DPM → ground slab → columns → upper slabs (storey by storey) → blockwork → MEP first fix → plaster →
  screeds and waterproofing → windows and doors → MEP second fix → tiling and gypsum → joinery → paint →
  external works and landscaping.
- **QA at every gate**: run `model-quality-control` before every hand-over.
- **Quantities per phase**: `quantities` / `qto_*` filtered by tag give a cash-flow by stage.

## Builders and calculators
```json
{"tool": "calculate", "calculator": "space_program",
 "params": {"rooms": [{"name": "Bedroom", "type": "bedroom", "area": 16, "count": 4}, {"name": "Living", "type": "living", "area": 35}, {"name": "Kitchen", "type": "kitchen", "area": 18}], "storeys": 2, "plot_area_m2": 600}}
```
Phase scenes use the scene and tag tools, for example:
- `set_tag_visibility` → only `S01-Foundations` + `A01-Site` → `create_scene` "Phase 1 – Foundations"
- add `S02-Columns-Beams-Slabs` → `create_scene` "Phase 2 – Frame"
- add `A02-Walls`, `A03-Doors-Windows`, `A05-Roof` → "Phase 3 – Shell"
- add `A07`, `A08`, `E01`, `E02`, `P01`, `M01-HVAC`, `M02-Roof-Services` → "Phase 4 – Finishes and services"
- everything → "Phase 5 – Complete"; then `capture_view` each scene for a sequence sheet.

## Procedure
1. Agree the stages, the deliverables of each and the decision gates with the user; write them in the reply.
2. For the current stage, follow `architect-workflow` only up to that stage's model content.
3. At the end of the stage: `model-quality-control`, scenes, images, quantities if relevant; list open issues.
4. Build the phase scenes for a construction-sequence presentation when asked.

## Common mistakes
- Modelling furniture and lights before the layout is approved.
- Separate SketchUp files per phase that drift apart.
- No record of what the client approved at each gate.

## Sources
- RIBA – Plan of Work 2020 – https://www.architecture.com/knowledge-and-resources/resources-landing-page/riba-plan-of-work
- AIA – *The Architect's Handbook of Professional Practice* (SD / DD / CD phases), Wiley
- Local rule: Duhok municipality permit procedure and Kurdistan Engineers Union requirements take precedence.
