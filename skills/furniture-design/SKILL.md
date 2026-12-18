---
name: furniture-design
description: Designing a piece of furniture from a reference image or a style - type, proportions, dimensions from ergonomics, legs and plinths, edges, upholstery details (channel tufting, piping, brass inlay), fabrics and finishes - and turning it into a buildable size for the builders (sofa, armchair, bed, tables, stools, TV unit). Uses the Design DNA of the references (analysis/, styles/) with the honesty tags visible / inferred / assumed. Arabic triggers - تصميم أثاث، تصميم كنبة، أبعاد الكنبة، كرسي، طاولة، مقاييس الأثاث، نسب الأثاث، مثل الصورة.
---
# Furniture design (تصميم الأثاث)

> بالعربية: تحوّل هذه المهارة قطعة أثاث من صورة مرجعية أو من طراز إلى تصميم بأبعاد صحيحة: النوع والنسب والأرجل والحواف والقماش والتفاصيل، مع وسم كل قيمة [مرئي]/[مستنتج]/[افتراض]، ثم تبنيها بأدوات البناء.

## When to use
- "Design a sofa like the one in this image", "what size should the armchairs be", "صمّم كنبة مثل هذه".
- Before `build` of any furniture when the user gave a reference image or a style (`styles/<style_key>.json`).

## Engineering standards (ergonomics; Neufert, Architects' Data, 4th ed.)
| Piece | Key dimensions |
|---|---|
| Lounge seat | seat height 400-450, seat depth 500-600 (lounge 550-650), arm 600-650, overall back 750-900 |
| Sofa | 600-700 mm of length per person; depth 850-1000 |
| Coffee table | height = seat height − 50 to 100 (350-420) |
| Dining | table 720-760; chair seat 450; 600 mm of table per person |
| Counter / bar stool | seat 600-650 at a 900 counter; 750 at 1050 |
| Bed | mattress top 500-600; nightstand top within ±50 of it; nightstand 400-600 wide |
| TV console | 300-450 high; screen centre ≈ eye height seated 1000-1100 |
Strength / safety of seating: EN 12520 (domestic seating).

## Expert design rules (from the Design DNA of the references)
1. **Honesty rule (mandatory).** Every value taken from a reference image is tagged **[visible]**, **[inferred]** (give the evidence) or **[assumed]** (give the standard). Sizes read from an image carry ±15-20 % unless the user gave a real dimension, which always wins. Never present an assumption as a fact; say it to the user.
2. Scale the piece from one reference (seat height 450 or the worktop 900), then correct to the standards above;
   a piece in a render is often slightly too long or too low - ergonomics wins.
3. Low backs (≈ 750-800) when a feature wall stands behind the seating (l07, l14): the wall must stay visible.
4. The references prefer: curved or rounded arms and backs (l03, l06, l11), plinths or hidden legs (block look),
   two-tone upholstery (cream + charcoal, beige + sage), brass inlay lines (l02), channel tufting 100-150 mm wide,
   biscuit tufting for modular majlis seating (l14).
5. Edges: 3-6 mm radius on wood and stone; 20-40 mm on upholstered arms; marble blocks mitred, plinth set back 50 mm.
6. Fabrics by use: bouclé and velvet for living / majlis, performance fabric for family rooms, leather accents.

## Builders and calculators
| Tool | Use |
|---|---|
| `place_furniture` | same coordinates as `check_layout` (centre, rotation 0 = front toward +Y); realistic by default (skill `lifelike-furniture`); `lod` 1 = quick box study. Each piece is fixed to the ceiling, wall or floor by itself |
| `get_style_dna` | `style_key`, `project` or `image`: palettes, furniture sizes, lighting, ceilings and profiles with their tags |
| `check_layout` | before building (`items`) and after (`from_model: true`): doors, routes, distances, windows. `qc_check` stays the whole-building check with the plan's door arcs |

## Procedure
1. Read the style and the image analysis (`furniture[]` with dims, details, materials and their tags).
2. Fix the dimensions with the table above; note every change from the image ("seat raised from 400 to 450").
3. Build with the builder closest to the piece; set fabric / wood / metal from the palette (`hex_material`).
4. Place it (see `interior-design`, furniture layout) and run `qc_check`.

## Examples from the analyses
- l07 back sofa: 2400 × 950 × 780, seat 450 [inferred 50 %] - ivory bouclé, rounded arms, plinth.
- l02: channel-tufted beige velvet with sage scroll arms and a brass inlay strip; brass block feet.
- k06 / k07: counter stools, seat 650 at a 900 peninsula [assumed from NKBA].

## Common mistakes
- Copying a render's proportions without checking ergonomics (coffee tables too high, sofas too shallow).
- Presenting an estimated size as measured - always give the tag and the reference used.

## Sources
- Neufert, Architects' Data, 4th ed. (Wiley-Blackwell 2012).
- EN 12520:2015 Furniture - domestic seating; EN 1728:2012 test methods.
- NKBA Kitchen Planning Guidelines (counter seating).
- Design DNA analyses in `analysis/` of this repository (2026).
