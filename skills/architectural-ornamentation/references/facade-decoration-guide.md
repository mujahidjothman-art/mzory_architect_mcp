# Façade Decoration Guide

## 1. Survey
Record façade width, storey heights, parapet/roof line, opening locations, structural grid, cladding build-up, drainage routes, service penetrations, and site exposure.

## 2. Element library
- Main and secondary cornices.
- Window and door surrounds.
- Architraves and lintels.
- Sills and drip profiles.
- Pediments.
- Pilasters and engaged columns.
- String courses.
- Quoins.
- Keystones.
- Relief plaques and medallions.
- Balcony fascia and balustrade interfaces.

## 3. Layout rules
- Establish horizontal datum lines.
- Establish vertical axes and opening centers.
- Align related openings.
- Set primary, secondary, tertiary decoration.
- Check façade balance from street view and close-up view.
- Preserve water drainage and façade movement joints.

## 4. Window surround schedule
For each opening, document:
- Opening ID and measured width/height.
- Side frame width and projection.
- Head profile and projection.
- Sill projection and slope.
- Drip groove.
- Keystone/pediment dimensions if used.
- Joint positions and fixing concept.

Do not obstruct opening operation, shutters, screens, ventilation, or maintenance access.

## 5. Exterior exposure
Review rainwater run-off, freeze/thaw where relevant, UV, thermal movement, corrosion, wind suction, substrate condition, and compatibility of coatings/adhesives.

## 6. Drawing outputs
Provide overall elevation, enlarged opening details, cornice section, corner detail, fixing concept, material schedule, and unresolved engineering checks.

## In this repository
Opening surrounds: `sweep_moulding` (rect / arch / circle / ellipse) or `window_surround`; sills `ornament_profile` preset `drip_sill`; keystones `ornament_generate` `keystone`; crests `eagle_wings`, `cartouche`; window heads `festoon`; string courses `ornament_profile` + `sweep`. Recipes: `templates/classical-villa-facade.recipe.json`, `neoclassical-entrance.recipe.json`, `modern-facade.recipe.json`.
