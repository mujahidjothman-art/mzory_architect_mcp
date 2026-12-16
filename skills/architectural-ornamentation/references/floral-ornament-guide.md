# Floral & Botanical Ornament Guide

## 1. Supported motifs
Rose, lotus, rosette, acanthus, laurel, olive branch, palm leaf, vine, floral garland, leaf scroll, symmetrical bouquet.

## 2. Parametric inputs
- `motif_type`
- `overall_width_mm`
- `overall_height_mm`
- `relief_depth_mm`
- `petal_count`
- `leaf_count`
- `symmetry_mode` (none / bilateral / radial)
- `detail_level` (low / medium / high)
- `base_panel_width_mm`
- `base_panel_height_mm`
- `minimum_feature_mm`
- `fabrication_method`

## 3. Construction logic
1. Establish a silhouette and center axis.
2. Build primary masses.
3. Add secondary petals/leaves.
4. Add veins and fine relief only if scale permits.
5. Separate background panel from raised geometry.
6. Check intersections and minimum feature thickness.
7. Simplify details that cannot survive casting, CNC cutting, coating, or installation.

## 4. Scale behavior
At small dimensions, reduce petal and vein count. At larger dimensions, add depth hierarchy rather than simply increasing the number of thin details. Use a test sample at 1:1 before production.

## 5. Applications
- Window crown.
- Entrance panel.
- Pediment center.
- Column capital.
- Ceiling medallion.
- Wall panel.
- Console or furniture-related architectural detail.

## 6. Manufacturing cautions
- Deep undercuts may require multi-part molds or hand finishing.
- Thin petal tips are vulnerable to breakage.
- Exterior motifs need water-shedding geometry and compatible coatings.
- Specify a material-appropriate minimum thickness with the fabricator; do not use a universal value.

## In this repository
Floral motifs: `acanthus_leaf` (lobes 1-3, lean), `rosette` (petals, layers, seeded boss), `festoon`, `laurel_wreath`, `rinceau`, `husk_drop`, `patera`, `anthemion`. `detail_level` maps to the tool's `detail` (draft / standard / high); petal and vein counts scale with size, and the fabrication review flags veins that the tool or coat cannot hold.
