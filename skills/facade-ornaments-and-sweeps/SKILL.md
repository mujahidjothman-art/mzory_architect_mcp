---
name: facade-ornaments-and-sweeps
description: Sweeps (Follow Me) and carved ornament on facades, columns and ceilings, at real size and to construction specs - moulding profiles (cornices, ogee, cove, torus, astragal, architraves, sills, bands, plinths) swept along facades, around rectangular / arched / round / elliptical openings as frames, or as rings round columns; bas-relief motifs (rosette, bird, spread wings, acanthus, shell, scroll, garland, laurel wreath, cartouche, fleur-de-lis, 8-point star, keystone) with layered pillow-shaped petals, feathers and leaves; EPS foam (فلين) coating, weight, fixing, fire limits and legibility from the street. Uses sweep_moulding, relief_ornament, eps_moulding_check, cornice_band, window_surround, ceiling_cornice, ceiling_medallion, classical_column. Triggers - sweep, follow me, moulding, cornice, frame, ornament, relief, rosette, bird, wings, garland, EPS, foam, GRC, سويب، فولو مي، كرنيش، كورنيش، محجل، إطار شباك، زخرفة، زخارف، ديكور واجهة، وردة، طير، جناح، أجنحة، إكليل، فلين، فوم، جي آر سي، جبس، أعمدة، سقوف.
---
# Facade ornaments and sweeps (السويب والزخارف على الواجهات والأعمدة والسقوف)

> بالعربية: هذه المهارة تصنع نوعين من الزخرفة بأبعاد ومواصفات حقيقية.
> **الأول: الكرانيش والإطارات بأمر Follow Me (السويب).** تمشي بمقطع على مسار:
> - على طول الواجهة، مثل الكورنيش والحزام والقاعدة.
> - حول الشبابيك والأبواب كإطار (المحجل)، مستطيلة أو مقوّسة أو دائرية أو بيضاوية.
> - كحلقة حول العمود.
>
> **الثاني: زخارف بارزة محفورة**، مثل الوردة والطير والجناحين وورقة الأكانثوس والمحارة والإكليل وحجر
> القفل. كل بتلة وكل ريشة وكل ورقة قطعة ناعمة منفوخة، بعضها فوق بعض، فتلقي ظلاً حقيقياً.
>
> ومعها حساب الفلين (EPS): الوزن، وطريقة التثبيت، والشبك والطبقة الأسمنتية، وحد الحريق في المباني
> العالية، وهل تُقرأ التفاصيل من الشارع.

## Level
This is the quick, low-poly level. For professional carved ornament (real acanthus, feathers, festoons), CNC / casting files and the module-based proportion system use `architectural-ornamentation` (`ornament_generate`, `ornament_profile`, `ornament_proportions`).

## When to use
- "Cornice round the roof", "frame round the arched window / oculus", "ring at the column neck", "a bird / wings /
  rosette above the entrance", "garland over the windows", "EPS mouldings: how heavy, how to fix them".
- Interior ceilings: the same reliefs with `surface: "ceiling"`, cornices with `ceiling_cornice`, centre roses with
  `ceiling_medallion`.

## Engineering standards
| Item | Value | Source |
|---|---|---|
| EPS for shaped mouldings | EN 13163; ETICS board density ≤ 25 kg/m³, tensile TR100 (100 kPa); 20–30 kg/m³ typical for shapes | Caparol Capatect PS 032 datasheet; typical practice |
| Coating | alkali-resistant glass-fibre mesh ~160 g/m² embedded in polymer-cement base coat 3–5 mm, then finish | EAD 040083-00-0404 (ETA-07/0280) |
| Impact zone (≤ 2 m above ground) | add the reinforced "armour" mesh (~335 g/m²) | ETAs to EAD 040083 |
| Fixing by projection | ≤ 150 mm: adhesive + mesh lapped onto the wall; 150–300 mm: + mechanical anchors at ≤ 600 c/c; > 300 mm: steel brackets / support angle | manufacturers' typical practice |
| Fire | EPS is Euroclass E (combustible). England: external walls of residential buildings with a storey ≥ 18 m need A2-s1,d0 → use GRC / stone there | Caparol datasheet; Building Regulations 2010 reg. 7(2)/(4) |
| Weather | sloped (weathered) top ≥ 1:5 and a drip under every projection | typical practice |
| Legibility | eye resolves 1 arcmin (0.29 mm per m); a step or leaf reads as form at ~5 arcmin ≈ 1.45 mm per m of viewing distance (estimate) | visual acuity; rule of thumb |
| Relief depth | about 1/8–1/12 of the motif width; at 15 m away at least ~30 mm | typical practice (estimate) |
| Window architrave width | about 1/6–1/5 of the opening width (classical) | Vignola-based practice |

## Expert design rules
1. **Hierarchy before decoration.** Ornament goes where the structure "speaks": keystone at the crown of an arch,
   rosettes in corner blocks and metopes, a garland between window head and cornice, a crest (bird, wings,
   cartouche) only once - over the main entrance or in the pediment. Repeating a strong motif on every window kills
   it.
2. **Scale to the distance, not to the drawing.** Run `eps_moulding_check` with the real viewing distance. A 6 mm
   fillet that looks crisp in SketchUp is invisible from the street at 15 m. Small motifs high up must be bigger and
   deeper, not finer.
3. **Shadow is the material.** Relief depth makes the shadow; give the main motif 1/8–1/10 of its width in depth and
   keep the background flat. The builder raises the inner parts (boss, covert feathers) above the outer ones, like a
   carver.
4. **One family per building.** Classic: acanthus, rosette, shell, garland, laurel. Islamic or regional: the 8-point
   star with rosettes. Modern: `step_cornice`, `flat_frame`, no figurative motifs. Don't mix wings with stars.
5. **Frames follow the opening.** Same profile around all windows of one floor; arched and round openings get the
   same profile swept on a curve (`sweep_moulding` shape arch / circle), never a rectangle stuck on an arch.
6. **Columns**: rings (astragal at the neck, torus at the base) by `sweep_moulding` shape ring at the shaft radius.
   Flat reliefs only up to 0.6 × the shaft diameter (they gap at the edges); larger ones go on the capital, a
   pedestal or a flat pilaster.
7. **Build for fabrication.** Each motif is one component: CNC-cut EPS or cast GRC / gypsum from a mould of the model;
   long runs are joined every 1.0–1.2 m and at every structural movement joint.

## Builders and calculators
Frame round an arched window (origin = bottom centre of the opening on the wall face):
```json
{"tool": "build", "builder": "sweep_moulding",
 "params": {"shape": "arch", "opening": [1200, 2400], "profile": "window_architrave", "scale": 1.0,
            "origin": [3000, 0, 900], "material": "stucco_ornament"}}
```

Round oculus frame, a weathered sill and a crown cornice along the facade:
```json
{"tool": "build", "builder": "sweep_moulding",
 "params": {"shape": "circle", "opening": [800], "profile": "torus", "scale": 1.5, "origin": [6000, 0, 3800]}}
```

```json
{"tool": "build", "builder": "sweep_moulding",
 "params": {"shape": "path", "path": [[2350, 0], [3650, 0]], "z": 840, "profile": "sill", "material": "stone_limestone"}}
```

```json
{"tool": "build", "builder": "sweep_moulding",
 "params": {"shape": "path", "path": [[0, 0], [12000, 0], [12000, 10000], [0, 10000]], "closed": true, "z": 6600,
            "profile": "crown_cornice", "scale": 1.2, "material": "stucco_ornament", "name": "Roof cornice"}}
```

Column neck ring (origin = column axis on the floor):
```json
{"tool": "build", "builder": "sweep_moulding",
 "params": {"shape": "ring", "radius": 180, "z": 2700, "profile": "astragal", "origin": [0, 0, 0]}}
```

Relief ornaments:
```json
{"tool": "build", "builder": "relief_ornament",
 "params": {"motif": "wings", "size": 1400, "depth": 70, "center": "rosette", "origin": [6000, 0, 3600],
            "viewing_distance": 15, "material": "stucco_ornament"}}
```

```json
{"tool": "build", "builder": "relief_ornament",
 "params": {"motif": "keystone", "size": 260, "keystone_motif": "shell", "origin": [3000, 0, 3330]}}
```

```json
{"tool": "build", "builder": "relief_ornament",
 "params": {"motif": "garland", "size": 1100, "depth": 45, "origin": [3000, 0, 3700], "repeat": [3, 3000]}}
```

```json
{"tool": "build", "builder": "relief_ornament",
 "params": {"motif": "bird", "size": 600, "mirror": true, "origin": [1500, 0, 3200]}}
```

Ceiling relief and a column-shaft motif:
```json
{"tool": "build", "builder": "relief_ornament",
 "params": {"motif": "star8", "size": 900, "depth": 40, "surface": "ceiling", "origin": [2500, 2000, 3000]}}
```

```json
{"tool": "build", "builder": "relief_ornament",
 "params": {"motif": "acanthus", "size": 200, "surface": "column", "column_diameter": 400, "origin": [0, 0, 2300]}}
```

Check before ordering:
```json
{"tool": "calculate", "calculator": "eps_moulding_check",
 "params": {"profile": "crown_cornice", "scale": 1.2, "length": 44, "coat_thickness": 4, "eps_density": 20,
            "mount_height": 6.6, "building_height": 10, "viewing_distance": 15}}
```

## Procedure
1. Fix the wall and openings first (`walls`, `doors-windows`); ornament follows real openings.
2. Decide the family and hierarchy (rule 1 and 4): what goes on the entrance, on every window, at the roof line.
3. Sweeps: cornice and bands (`shape: path`, counter-clockwise on plan), frames per opening, sills, rings on columns.
4. Reliefs: keystones, crests, garlands; check `viewing_distance` warnings; one component per motif.
5. `eps_moulding_check` for each profile → weight, fixing, mesh, fire; switch to GRC / stone above 18 m.
6. Ceilings indoors: `ceiling_cornice`, `ceiling_medallion`, then `relief_ornament` with `surface: "ceiling"`.
7. Review with raking light (`architectural-photography`, low sun): the ornament must cast shadows you can read.

## Common mistakes
- Fine, shallow profiles high on the facade: they vanish at street distance.
- A rectangular frame stuck on an arched or round window.
- Big flat reliefs on a round column shaft (gaps at the edges).
- EPS cornices with a flat top and no drip: water runs down the wall and streaks it black.
- EPS on tall buildings without checking the fire rules.
- The same crest on every window.

## Sources
- EN 13163 EPS - e.g. Caparol Capatect PS 032 datasheet (density, TR100, Euroclass E):
  https://caparol.de/en/product-range/facade-and-insulation-technology/etics-insulating-board/insulating-board-of-polystyrene-hard-foam/capatect-ps-daemmplatte-032-dalmatiner-155156157
- EAD 040083-00-0404 ETICS with renderings - e.g. ETA-07/0280 Fassatherm (mesh 160 g/m², base coat 4–5 mm):
  https://www.fassabortolo.it/documents/10179/489895/DE_ETA+07-0280+FASSATHERM+CLASSIC.pdf/67677e54-cbc8-4e83-b4ec-85be2b818193
- Coated EPS mouldings (EPS core + fibreglass mesh + polymer-modified cementitious render), MouldeX:
  https://architectureanddesign.com.au/suppliers/prestige-wall-systems/mouldex-lightweight-architectural-mouldings-from-p
- Building Regulations 2010 (England), regulation 7(2) and 7(4) - external walls of relevant buildings with a
  storey ≥ 18 m (dwellings, residential, institutional) must be A2-s1,d0 or A1:
  https://www.legislation.gov.uk/uksi/2010/2214/regulation/7
- Robert Chitham, *The Classical Orders of Architecture* (2nd ed., Architectural Press, 2005) - mouldings and
  ornament hierarchy.
