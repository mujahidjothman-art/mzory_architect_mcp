# Sweep & Profile Library

## 1. Purpose
A controlled reference for creating linear moldings along straight, curved, and closed paths. Dimensions below are starting design envelopes only; select final dimensions from the host building, style, material, exposure, and manufacturer system.

## 2. Profile families
| ID | Profile | Typical visual use | Indicative section envelope (W × H) |
|---|---|---|---:|
| SWP-001 | Simple bevel | Modern trim | 20–60 × 20–60 mm |
| SWP-002 | Cove | Ceiling transition | 30–100 × 30–100 mm |
| SWP-003 | Ogee | Classical molding | 40–120 × 30–100 mm |
| SWP-004 | Stepped | Neoclassical bands | 60–180 × 40–120 mm |
| SWP-005 | Dentil cornice | Classical entablature | 100–300 × 100–250 mm |
| SWP-006 | Crown cornice | Interior/exterior crown | 60–250 × 50–200 mm |
| SWP-007 | Shadow reveal | Modern junction | 10–30 × 10–40 mm |
| SWP-008 | Drip edge | Exterior water-shedding trim | project-specific |

## 3. Profile coordinate convention
- Origin: lower-left of section.
- X: horizontal projection away from host wall.
- Z: vertical section height.
- Profile plane: X-Z.
- Path tangent: local Y direction at the start.
- Units: mm.
- Profile must be closed, planar, and non-self-intersecting.

## 4. Geometry rules
- Use arcs or tangent-continuous curves for smooth transitions.
- Avoid extremely small radii that cannot be fabricated or coated.
- Avoid knife edges; define a minimum edge radius appropriate to material and process.
- Keep the profile's mounting face flat and wide enough for the selected attachment system.
- Add a drip groove to exposed horizontal exterior projections where required by the façade/waterproofing design.
- Provide returns and end caps at terminations.
- For closed loops, create explicit corner strategy: mitre, molded corner block, radius transition, or segmented assembly.

## 5. Sweep workflow
1. Draw the path centerline.
2. Check path continuity and tangent changes.
3. Build the section on a plane normal to the start tangent.
4. Confirm the profile is closed.
5. Sweep along a short test path.
6. Inspect profile twist and orientation.
7. Run full sweep.
8. Inspect corners, end faces, and underside.
9. Check solid validity and volume.
10. Split into transportable pieces if required.

## 6. Corner handling
- Mitres: suitable for many linear trim systems, subject to material and joint design.
- Corner blocks: useful for ornate classical profiles and repeatable production.
- Radiused transitions: preferred when the profile and material can form a continuous curve.
- Segmented curves: use controlled joints and a fabrication drawing.

Never allow the sweep to silently twist or invert at a path corner.

## 7. Dimension schedule
Record:
- Overall length.
- Section width and height.
- Maximum projection.
- Minimum thickness.
- Path radius.
- Number of segments.
- Joint locations.
- End conditions.
- Material and finish.
- Tolerance and source of tolerance.

## 8. SketchUp implementation notes
Use the SketchUp Follow Me tool or Ruby API only if the available MCP environment supports it. Otherwise create a documented Ruby script or manual steps. Validate the generated geometry in SketchUp; do not rely solely on successful script execution.

## In this repository
Library mapping: SWP-001 bevel → element `chamfer`; SWP-002 cove → `cavetto`; SWP-003 ogee → `cyma_recta` / `cyma_reversa`; SWP-004 stepped → `neoclassical_stepped_cornice`; SWP-005 dentil cornice → `ionic_cornice` / `corinthian_cornice` + `cornice_band` dentils; SWP-006 crown → `sweep_moulding` profile `crown_cornice`; SWP-007 shadow reveal → `modern_shadow_band`; SWP-008 drip edge → `drip_sill`. Orientation in `sweep_moulding`: u = projection from the wall, v = up; walk facade paths counter-clockwise on plan; frames walk the opening counter-clockwise seen from outside, starting at the bottom centre, and the frame grows away from the opening.
