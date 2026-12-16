# Quality Control Checklist

## Geometry
- [ ] Correct units and axes.
- [ ] Profiles are closed and planar.
- [ ] No self-intersections.
- [ ] Sweep orientation is stable.
- [ ] Solids are valid where required.
- [ ] No duplicate or stray geometry.
- [ ] Minimum feature sizes reviewed.
- [ ] Components are editable and named.

## Architectural coordination
- [ ] Style language is coherent.
- [ ] Main axes and datums align.
- [ ] Openings and services are clear.
- [ ] Cornices and trims do not block drainage.
- [ ] Repeated modules align.
- [ ] Visual hierarchy is balanced.

## Fabrication
- [ ] Material and finish specified.
- [ ] Manufacturing method selected.
- [ ] Piece sizes are transportable.
- [ ] Joints and returns documented.
- [ ] Fabricator tolerances confirmed.
- [ ] Installation access reviewed.

## Engineering and safety
- [ ] Structural status identified.
- [ ] Attachments reviewed by responsible professional.
- [ ] Guardrail compliance verified where relevant.
- [ ] Fire and façade requirements checked.
- [ ] Weather exposure reviewed.
- [ ] Manufacturer system approval obtained where required.

## Deliverables
- [ ] Front elevation.
- [ ] Side section.
- [ ] Plan/top view if relevant.
- [ ] 3D view.
- [ ] Dimension schedule.
- [ ] Material schedule.
- [ ] Piece/quantity schedule.
- [ ] Outstanding issues register.

## In this repository
Automatic checks available: `ornament_profile` → `self_intersects`, wall contact; `ornament_generate` → bounds grounded on the surface, face count, fabrication warnings; `eps_moulding_check` → fire limit, fixing class, legibility; `ornament_proportions` → legibility of dentils / eggs at the viewing distance. Record each result as passed / failed / pending in the manifest.
