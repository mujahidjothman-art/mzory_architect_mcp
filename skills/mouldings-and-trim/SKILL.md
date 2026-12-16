---
name: mouldings-and-trim
description: Interior classical mouldings and trim sized by the room's height - crown mouldings and cornices (cove, ogee, classic, dentil, modern step), baseboards/skirtings, chair rails and dado, raised-panel wainscoting, door casings with plinth blocks and rosettes, window architraves with stool, window pediments and plaster ceiling medallions. Load it whenever the user wants a classic or neoclassical interior, cornices, skirting, wall panelling with frames, or door and window trim. Triggers - moulding, molding, crown, cornice, baseboard, skirting, chair rail, dado, wainscoting, boiserie, casing, architrave, pediment, medallion, rosette, كرانيش، كورنيش، نعلات، وزرة، بانوهات، تجاليد خشبية، حلق الباب، إطار الشباك، جملون الشباك، وردة السقف، ديكور كلاسيك داخلي.
---
# Mouldings and trim (الكرانيش والزخارف الداخلية)

> بالعربية: كرانيش السقف والنعلات والوزرة والبانوهات الخشبية وحلوق الأبواب وإطارات الشبابيك ووردة السقف،
> بمقاسات تُحسب من ارتفاع الغرفة وعرض الفتحة وفق قواعد العمارة الكلاسيكية، حتى يبدو الديكور الكلاسيكي حقيقياً.

## When to use
- Any classic, neoclassical or "French" interior: majlis, reception, dining, master bedroom, stair hall.
- Adding cornices, skirting and door/window trim to rooms built with the walls and doors-windows skills.
- Checking whether a moulding the user chose is too thin or too heavy for the ceiling height.

## Engineering standards
Classical interior trim reads the wall as a pedestal (dado), a column (the field) and an entablature
(the cornice). Values are **rules of thumb from classical practice** (Ware, *The American Vignola*), not
building code.

| Element | Rule | Example (ceiling 3000, door 900) |
|---|---|---|
| Crown / cornice drop | ≈ 1/20 – 1/14 of the wall height | 150–214, design 176 mm |
| Crown projection | ≈ equal to its drop | 176 mm |
| Chair rail / dado height | ≈ 0.3 × wall height (≈ 900 mm) | 900 mm |
| Baseboard height | ≈ 1/18 of wall height, ≥ 100 mm | 165 mm |
| Casing width | ≈ 1/6 of the opening width | 150 mm |
| Casing projection | 20–25 mm, always less than the plinth block | 22 mm |
| Plinth block | ≈ baseboard height + 35 mm, 5–10 mm proud of the casing | 200 mm |
| Wainscot stiles and rails | 80–100 mm; panels proportioned ≈ 1 : 1.6 or square | 90 mm |
| Ceiling medallion | ≈ 1/8–1/10 of the room's shorter side; centred on the chandelier | 500–700 mm |

Source: W. R. Ware, *The American Vignola* (1903) proportional rules, as encoded in the
`interior_trim_proportions` calculator; panel and medallion sizes are typical practice.

## Expert design rules
- **One family of profiles per room**; the cornice is always the largest moulding, then the casing,
  then the baseboard, then the chair rail.
- **Heights relate**: baseboard and plinth block line up; chair rail aligns with window stools where
  possible; door heads and window heads at one level with one head detail.
- **Cornice style by room**: `dentil` or `classic` in the majlis and dining room, `ogee` in bedrooms,
  `cove` for a soft plaster look, `modern_step` with a gypsum shadow gap for modern rooms.
- **Wainscoting**: an odd number of panels per wall or panels centred on a feature (fireplace, TV wall,
  bed); never a narrow sliver panel at a corner – adjust the panel width.
- **Materials**: painted wood (`wood_painted_white`) or plaster (`stucco_ornament`); gold leaf only on a
  thin bead, never on the whole profile.
- **Pediments over windows** only on the principal facade or the main room, alternating triangular and
  segmental in a row (Palladian rhythm).

## Builders and calculators
All sizes mm. Room-perimeter builders take the room's inner SW corner as `origin` with `length` × `width`,
or an explicit `points` polygon. Opening trims: `origin` is the opening's centre-bottom on the wall face,
`rotation` turns the wall.

```json
{"tool": "calculate", "calculator": "interior_trim_proportions",
 "params": {"ceiling_height": 3000, "opening_width": 900}}
```
Worked example (this exact call): crown drop 176 (range 150–214), projection 176, chair rail 900,
baseboard 165, casing 150 × 22, plinth block 200.
```json
{"tool": "build", "builder": "crown_moulding",
 "params": {"origin": [0, 0, 0], "length": 6000, "width": 4500, "ceiling_height": 3000, "style": "dentil"}}
```
`drop` / `projection` 0 = sized from the ceiling height by the rule above.
```json
{"tool": "build", "builder": "baseboard",
 "params": {"origin": [0, 0, 0], "length": 6000, "width": 4500, "ceiling_height": 3000,
            "style": "classical", "openings": []}}
```
Use `openings` (door positions along the perimeter) so the skirting stops at door casings.
```json
{"tool": "build", "builder": "chair_rail",
 "params": {"origin": [0, 0, 0], "length": 6000, "width": 4500, "height": 900}}
```
```json
{"tool": "build", "builder": "wainscoting",
 "params": {"origin": [0, 0, 0], "length": 3600, "height": 1000, "panel_style": "raised", "rotation": 0}}
```
```json
{"tool": "build", "builder": "door_casing",
 "params": {"origin": [1500, 0, 0], "width": 900, "height": 2100, "profile": "classical",
            "plinth_blocks": true, "rosettes": false, "head": "cornice"}}
```
```json
{"tool": "build", "builder": "window_architrave",
 "params": {"origin": [3000, 0, 0], "width": 1200, "height": 1500, "sill_height": 900,
            "profile": "ogee", "stool": true}}
```
```json
{"tool": "build", "builder": "window_pediment",
 "params": {"origin": [3000, 0, 2500], "width": 1500, "type": "segmental"}}
```
```json
{"tool": "build", "builder": "ceiling_medallion",
 "params": {"origin": [3000, 2250, 3000], "diameter": 650, "leaves": 12}}
```
Related: `wall_panelling` boiserie (interior-design), `ceiling_cornice` and `coffered_ceiling`
(gypsum-ceilings), `cornice_band` and `window_surround` for the exterior (facades-exterior).

Exterior sweeps around arched / round openings, column rings and carved reliefs (rosette, bird, wings, garland, keystone) are in `facade-ornaments-and-sweeps` (`sweep_moulding`, `relief_ornament`, `eps_moulding_check`).

## Procedure
1. Room walls, doors and windows exist; read the clear ceiling height (under any gypsum ceiling).
2. `interior_trim_proportions` with that height and the main door width; tell the user the sizes.
3. Build the cornice, then baseboard (with door openings), chair rail or wainscoting, then casings and
   architraves on every opening, then the medallion under the chandelier position.
4. Check alignments in an elevation `capture_view` (parallel projection) of each wall.

## Realism checklist
- Profiles are swept, with real ogee and cove curves and fillets – not rectangles.
- Mitred corners, returns at the ends; casings sit on plinth blocks; skirting stops against the plinth.
- A slight shadow line where trim meets the wall; shadows on to show depth.
- Paint finish slightly warmer white than the wall, or the same colour in a higher sheen.

## Verify
- Cornice drop within the calculated range; cornice > casing > baseboard in size.
- No skirting crossing a door opening; casings symmetrical about the opening.
- Medallion centred on the chandelier (`get_entity` both centres).

## Common mistakes
- A thin 60 mm cornice in a 3.5 m majlis (looks cheap) or a 300 mm cornice in a 2.6 m bedroom.
- Mixing modern square skirting with classical crowns and casings.
- Wainscot panels cut to slivers at corners; chair rail at a random height.
- Pediments on every window of every elevation.

## Sources
- W. R. Ware, *The American Vignola* (1903; Dover reprint ISBN 978-0-486-28310-4)
- G. B. da Vignola, *Regola delli cinque ordini d'architettura* (1562) – https://openlibrary.org/works/OL17009939W
- *Cyclopedia of Carpentry and Building*, "The Roman Orders" – https://chestofbooks.com/architecture/Cyclopedia-Carpentry-Building-7-10/The-Roman-Orders.html
- Panel proportions, medallion size, plinth-block sizes: typical practice / rule of thumb.
