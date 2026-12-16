# Fabrication, Tolerances & Installation Coordination

## 1. Purpose
Translate a 3D decorative model into manufacturable and installable parts.

## 2. Manufacturing routes
- CNC routing/milling.
- Hot-wire foam cutting.
- 3D printing.
- Plaster molding/casting.
- GRC/GFRC casting.
- Stone carving.
- Metal fabrication.
- Manual artisan production.

Select the route based on material, geometry, relief, repeat quantity, finish, and available workshop capability.

## 3. Required fabrication information
- Part ID.
- Overall dimensions.
- Cross-section.
- Material.
- Finish.
- Quantity.
- Grain/fiber direction where relevant.
- Joint type and position.
- Fixing/attachment concept.
- Handling limits.
- Installation sequence.
- Tolerance source.
- Inspection method.

## 4. Tolerances
Do not apply one universal tolerance to all materials. Obtain tolerances from the fabricator, product standard, manufacturer, and installation method. Model nominal dimensions separately from fabrication allowances and site adjustment.

## 5. Segmentation
Split long or complex components based on:
- Transport dimensions.
- Lifting/handling.
- Tool envelope.
- Mold size.
- Site access.
- Joint visibility.
- Thermal movement.
- Installation sequence.

## 6. Installation coordination
Check substrate condition, fixing access, adhesive compatibility, mechanical restraint, corrosion, water ingress, sealants, movement joints, and maintenance access.

## 7. Sign-off
Record approvals required from architect, structural engineer, façade consultant, manufacturer, and installer. A 3D model or rendered image is not a fabrication approval.

## In this repository
The engine's review (`ornament_generate` → `fabrication`) reports: material and process, tool and stepover, relief volume and weight, block thickness, finest raised detail and groove vs the tool, coat loss, steep-wall share (> 75°), machining time estimate, and splits oversized pieces with joints placed in the lowest-relief band (DXF layer ORNAMENT_JOINTS). Tolerances are never assumed - they stay in `unresolved_checks` until the fabricator confirms.
