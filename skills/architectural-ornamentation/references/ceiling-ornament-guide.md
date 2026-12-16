# Ceiling Ornament Guide

## 1. Types
Perimeter cornice, central medallion, rosette, coffer, recessed tray, decorative beam, geometric panel, cove, dome, and integrated lighting reveal.

## 2. Required inputs
Room length/width, finished ceiling height, structural soffit, ceiling build-up, chandelier center, furniture axis, HVAC diffusers, access panels, sprinklers/detectors, and lighting layout.

## 3. Zoning
- Central zone.
- Intermediate panel zone.
- Perimeter border.
- Lighting zone.
- Services/access zone.

## 4. Coordination
Align central medallions with the intended chandelier or room axis, not automatically with room geometry if the furniture layout is asymmetric. Coordinate all openings and services before finalizing ornament.

## 5. Parametric fields
- Room dimensions.
- Border width.
- Recess depth.
- Cornice projection.
- Medallion diameter.
- Panel count.
- Panel spacing.
- Light positions.
- Service clearance.
- Material/system.

## 6. Safety
Confirm weight, support, suspension, fire performance, access, and installation requirements for overhead elements. Heavy ornaments must not be attached to unsupported ceiling boards.

## In this repository
Perimeter: `ceiling_cornice` or `ornament_profile` (`neoclassical_stepped_cornice`, `cove`-based elements) with `sweep`. Centre: `ceiling_medallion` or `ornament_generate` with `placement.surface: "ceiling"` (`rosette`, `patera`, `geometric_star`, `laurel_wreath`). Coffers: `coffered_ceiling` + rosettes repeated with `placement.repeat`. Use `fabrication.material: "gypsum"` (fibrous plaster) and read the weight before choosing fixings.
