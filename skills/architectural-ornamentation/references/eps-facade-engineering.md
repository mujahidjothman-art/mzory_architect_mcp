# EPS & Lightweight Façade Ornament Engineering

## 1. Scope
Decorative EPS shapes and lightweight façade trim are non-structural unless separately engineered. The complete system includes substrate, adhesive/fixings, mesh reinforcement, base coat, finish coat, joints, and weather detailing.

## 2. Applications
Cornices, window surrounds, pilaster wraps, bands, brackets, lightweight panels, and decorative reliefs.

## 3. Required specification fields
- EPS grade/density: manufacturer-defined.
- Core thickness.
- Finished dimensions.
- Reinforcement mesh type and lap.
- Base-coat system.
- Finish-coat type and color.
- Adhesive compatibility.
- Mechanical fixing type and spacing: manufacturer/engineer-defined.
- Substrate type and condition.
- Joint and sealant details.
- Fire performance documentation.
- UV/weather exposure suitability.
- Water-shedding and drip details.

## 4. Design rules
- Do not expose unprotected EPS.
- Do not assume adhesive-only attachment is suitable.
- Do not invent fixing spacing or anchor capacity.
- Avoid water traps and unsealed horizontal joints.
- Provide movement and joint details.
- Split oversized ornaments for handling and installation.
- Confirm compatibility of all layers as one tested system.

## 5. Required drawings
Cross-section through the complete façade build-up, corner/return detail, joint detail, fixing concept, schedule, and manufacturer system reference.

## 6. Approval
Obtain manufacturer confirmation and project-specific façade/structural review for attachment, wind actions, fire requirements, and substrate suitability.

## In this repository
Engine numbers (sources in `skills/facade-ornaments-and-sweeps`): EPS to EN 13163 (e.g. density ≤ 25 kg/m³, TR100, Euroclass E), alkali-resistant glass-fibre mesh ~160 g/m² in a 4-5 mm base coat (EAD 040083 ETAs), armour mesh ~335 g/m² in impact zones; England bans combustible materials on external walls of relevant buildings ≥ 18 m (reg. 7(2)). `eps_moulding_check` gives weight and fixing class per profile; `ornament_generate` with `fabrication.material: "eps"` warns when the coat would fill grooves (< 2.5 × coat) or round off details (< 4 × coat). Fixing spacing and anchor capacity remain manufacturer / engineer data.
