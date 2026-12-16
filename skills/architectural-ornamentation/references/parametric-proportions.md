# Parametric proportions - the measurement system

Every ornament size is derived from a host dimension. Never type a size "by eye": compute it, record the rule,
and let the manifest carry it. Calculator: `calculate` → `ornament_proportions` (and `classical_order_proportions`).

## 1. The order module M (classical / neoclassical)
M = lower column radius (Vignola). Column heights and entablatures in modules (from `Classical::ORDERS`):

| Order | Column | Architrave | Frieze | Cornice | Cornice projection |
|---|---:|---:|---:|---:|---:|
| Tuscan | 14 M | 1 M | 7/6 M | 4/3 M | 4/3 M |
| Doric | 16 M | 1 M | 1.5 M | 1.5 M | 2 M |
| Ionic | 18 M | 1.25 M | 1.5 M | 1.75 M | 1 13/18 M |
| Corinthian | 20 M | 1.5 M | 1.5 M | 2 M | 2 2/18 M |
| Composite | 20 M | 1.5 M | 1.5 M | 2 M | 2 2/18 M |

Entablature = 1/4 of the column (Ware, *The American Vignola*). Profile presets `tuscan_cornice` … `corinthian_cornice`
hit these totals exactly; their internal split is a conventional simplification.

| Ornament | Rule | Basis |
|---|---|---|
| Dentils (Ionic, Corinthian, Composite) | height = 1/4 cornice, width = 1/8 cornice, interval = 2/3 width | Vitruvius III.5 (as in `classical_order_proportions`) |
| Egg-and-dart | band = cornice ovolo (~0.11 × cornice), pitch ≈ 0.95 × band | practice (Chitham) |
| Bead-and-reel | diameter ≈ 0.35 × egg band, min 12 mm | practice |
| Modillions / consoles | one on each column axis, ≈ 2 M centres, width ≈ 2/3 M | practice (Vignola Corinthian) |
| Soffit rosettes | ≈ 2/3 M diameter, between modillions | practice |
| Frieze relief | band ≈ 0.8 × frieze height; depth by distance (§3) | practice |

## 2. The opening module
| Element | Rule |
|---|---|
| Window / door architrave width | opening width / 6 (Vignola), projection ≈ 0.4 × width |
| Corner-block rosette | ≈ 0.72 × architrave width |
| Sill | projection ≥ 60 mm, sloped top, drip groove |
| Keystone | top width ≈ span / 8, height ≈ 1.5 × top width, taper 0.75-0.8 |
| Festoon over an opening | width = opening + 2 architraves, drop ≈ 0.3 × width |
| Crest / cartouche | ≈ 0.7 × opening width wide |

## 3. The viewing module (legibility)
- The eye resolves about 1 arcminute = 0.29 mm per metre of distance. A step, leaf or groove reads as **form**
  (not texture) at about 5 arcminutes ≈ **1.45 mm per metre** - a planning estimate, not a standard.
- Relief depth: about 1/8 of the motif width outside (sun and distance flatten), 1/12 inside; never less than
  1.5 × the readable detail. At 15 m: readable detail ≈ 22 mm, minimum relief depth ≈ 33 mm.
- High on the building, make motifs **bigger and simpler**, not finer.

## 4. Hierarchy
Primary (entrance crest, main cornice, portico capital): full depth and richest motif. Secondary (window heads,
string courses): ~2/3 depth. Tertiary (rosettes, beads, small panels): ~1/3. Leave quiet zones.

## 5. Writing lengths
`ornament_generate` takes `"2M"` / `"0.75M"` when `module_mm` is given, so a scheme can be rescaled by changing one
number. Example: `{"motif": "rosette", "module_mm": 250, "params": {"width": "0.67M"}}` → 167 mm soffit rosette.

Sources: Vignola (1562); W. R. Ware, *The American Vignola* (1903); Vitruvius, *De architectura* III.5;
R. Chitham, *The Classical Orders of Architecture* (2005). Rules of thumb are labelled as such.
