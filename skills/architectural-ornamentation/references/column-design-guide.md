# Column & Pilaster Design Guide

## 1. Types
Doric, Ionic, Corinthian, Tuscan, Composite, modern smooth shaft, fluted shaft, square pilaster, engaged column, half-column.

## 2. Required inputs
- Total height.
- Shaft diameter or width.
- Base footprint.
- Capital footprint.
- Base height.
- Capital height.
- Shaft taper.
- Flute count and depth.
- Entasis requirement (if applicable).
- Material and whether decorative or structural.

## 3. Components
Model base, plinth, torus/scotia or selected base moldings, shaft, necking, capital, abacus, and optional decorative bands as separate components.

## 4. Proportion method
Choose a documented architectural order or a clearly labeled contemporary interpretation. Derive component proportions from total column height and selected order; do not mix incompatible orders. Provide a proportion diagram and dimension schedule.

## 5. Fluting
- Set flute count and angular spacing.
- Define flute profile and depth.
- Maintain sufficient residual wall thickness.
- Terminate flutes cleanly before base and capital.
- Verify no self-intersection or paper-thin geometry.

## 6. Structural caution
A decorative column wrap is not a structural column. If the column carries loads, its structure, reinforcement, footing, connections, and capacity must be designed and verified independently by a qualified structural engineer.

## In this repository
Columns: `classical_column` / `colonnade` (Vignola module, fluting, entasis). Base: `ornament_profile` preset `attic_base` swept as a ring (`sweep_moulding` shape ring). Neck astragal: shape ring + `astragal`. Shaft reliefs: `ornament_generate` with `placement.surface: "column"` (width ≤ 0.6 × diameter). Modern: `flutes` panel as column cladding.
