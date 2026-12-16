# Balustrade & Railing Design Guide

## 1. Types
Stone/precast balustrade, concrete balustrade, metal railing, wrought iron, glass guard, and modern perforated screen.

## 2. Parametric inputs
- Run length.
- Guard height.
- Top/bottom rail dimensions.
- Newel/post dimensions.
- Baluster profile and spacing.
- Number of bays.
- End offsets.
- Material.
- Connection concept.
- Applicable code jurisdiction.

## 3. Layout
Calculate bay count from total run length, end offsets, and a selected module. Do not simply divide by a visually pleasing spacing if the resulting opening violates code.

## 4. Safety and engineering
Guard height, opening limits, line/point loads, impact requirements, anchorage, edge distances, glass specification, corrosion protection, and substrate capacity must be verified against applicable local regulations and by qualified professionals.

## 5. Decorative modeling
Create decorative scrolls, floral motifs, and balusters as separate components. Keep the safety envelope visible in drawings and do not allow decorative openings to compromise compliance.

## 6. Outputs
Plan/elevation, section, bay schedule, post locations, material schedule, connection details, and compliance items marked verified or pending.

## In this repository
Use `calculate` → `balustrade_layout` for bay count and opening checks, then `build` → `balustrade`. Decorative panels between posts: `ornament_generate` (`rinceau`, `guilloche`, `geometric_star`) as separate components. The guard's height, loads and anchorage stay pending until the engineer verifies them.
