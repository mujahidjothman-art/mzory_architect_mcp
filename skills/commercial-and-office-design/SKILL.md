---
name: commercial-and-office-design
description: Non-residential buildings - offices, shops and showrooms, restaurants and cafes, clinics, mixed-use buildings with shops below apartments - occupant load from floor area, number of WCs and washbasins, accessible WC and parking, office layouts (open plan, cellular offices, meeting rooms, reception, server and storage), shop fronts and storefront glazing, restaurant kitchen/dining split, column grids and storey heights for commercial floors, and how to model them with the existing builders. Triggers - office, shop, store, showroom, restaurant, cafe, clinic, commercial, mixed use, retail, meeting room, reception, open plan, public toilets, مكتب، مكاتب، محل، محلات، معرض، مطعم، كافيه، عيادة، تجاري، مبنى مختلط، قاعة اجتماعات، استقبال، دورات مياه عامة.
---
# Commercial and office design (المكاتب والمحلات والمطاعم)

> بالعربية: المهارات الأخرى مصممة للسكن. هذه المهارة تضيف قواعد المكاتب والمحلات والمطاعم والعيادات
> والمباني المختلطة. تحسب عدد الأشخاص من المساحة، ثم عدد المراحيض والمغاسل ودورة مياه ذوي الإعاقة،
> وتنظّم المكاتب وقاعات الاجتماعات والاستقبال وواجهات المحلات.

## When to use
- Any brief that is not a private house: offices, shops, restaurants, clinics, ground-floor shops under flats.
- Together with `fire-safety-and-egress` (exits depend on the occupant load) and `accessibility`.

## Engineering standards
| Item | Value / rule | Source |
|---|---|---|
| Occupant load – business (offices) | 150 ft² ≈ 14 m² gross per person | IBC 2021 Table 1004.5 |
| Occupant load – mercantile (shop floor) | 60 ft² ≈ 5.6 m² gross per person | IBC 2021 Table 1004.5 |
| Occupant load – unconcentrated tables and chairs (restaurant dining) | 15 ft² ≈ 1.4 m² net per person | IBC 2021 Table 1004.5 |
| Commercial kitchen | 200 ft² ≈ 18.6 m² gross per person | IBC 2021 Table 1004.5 |
| WCs – business | 1 per 25 for the first 50, then 1 per 50 | IBC 2021 Table 2902.1 / IPC Table 403.1 |
| Washbasins – business | 1 per 40 for the first 80, then 1 per 80 | IBC 2021 Table 2902.1 / IPC Table 403.1 |
| WCs / basins – restaurants | 1 WC per 75, 1 basin per 200 (per sex) | IBC 2021 Table 2902.1 |
| Accessible WC | 1525 mm turning circle; door clear ≥ 815 mm | 2010 ADA Standards §304, §404 (`accessibility`) |
| Accessible parking bay | 2440 mm + 1525 mm aisle (van 3350) | ADA 2010 §502 (calculator `parking_dimensions`) |
| Office workplace | ≈ 8–13 m² NIA per workstation (open plan dense to generous) | typical practice (BCO Guide to Specification) |
| Meeting room | ≈ 2–2.5 m² per seat | typical practice / Neufert |
| Commercial storey height | 3.6–4.2 m floor-to-floor (raised floor + ceiling void for ducts) | typical practice |
| Shop ground floor | 4.0–5.0 m floor-to-floor (mezzanine possible) | typical practice |

## Expert design rules
- **Grid first**: offices work on a 7.5–8.4 m column grid (multiples of 1.2–1.5 m planning modules), shops on
  wide clear spans with columns behind the shop-front line.
- **Core**: stair, lift, risers, WCs and the cleaner's store grouped in one core; WCs stacked floor above floor.
- **Daylight depth**: open-plan offices ≤ about 6–7 m from a window per side (≈ 2–2.5 × the window head height);
  deeper floors need atria or cellular rooms on the dark side.
- **Shop front**: full-height glazing between piers, the sign band above (≈ 600–900 mm), a roller shutter box
  hidden in the slab edge, a 1–2% fall to the street at the threshold.
- **Restaurants**: dining ≈ 60–65 %, kitchen + stores ≈ 35–40 %; the kitchen never opens straight onto the
  dining room without a lobby; a grease trap before the public sewer.
- **Mixed use**: separate entrance and stair for the flats; the shop's services never run through the flats.

## Builders and calculators
Model offices and shops with the general builders: `room_walls`, `partition` (glass meeting rooms with
`curtain_wall`), `door`, `window`, `curtain_wall`, `canopy` (shop-front canopy), `slab`, `column`,
`bathroom_room`, `parking_bays`, `text_label` for room names and occupant counts.

```json
{"tool": "calculate", "calculator": "parking_dimensions",
 "params": {"angle": 90, "cars": 12, "two_sided": true}}
```

```json
{"tool": "build", "builder": "partition",
 "params": {"start": [0, 0], "end": [6000, 0], "system": "gypsum_100", "height": 2900}}
```

```json
{"tool": "build", "builder": "canopy",
 "params": {"origin": [0, 0, 3200], "length": 6000, "depth": 1500, "type": "metal"}}
```

```json
{"tool": "calculate", "calculator": "room_check",
 "params": {"type": "study", "length": 4000, "width": 3000, "ceiling_height": 2900}}
```
Worked occupant count (by hand): a 420 m² gross office floor ÷ 14 m² = **30 people** → WCs 30/25 = 2,
basins 30/40 = 1 (round up). One must be the accessible WC. A 120 m² restaurant dining room ÷ 1.4 m² = **86 seats**.
With more than 49 people the room needs **two exits** (`fire-safety-and-egress`).

## Procedure
1. Gross area per floor → occupant load per use (table above). Report it.
2. Fixtures count, accessible WC, parking (including accessible bays) and exits.
3. Grid and core (`structural-frame`, `stairs`), storey heights (`storey_height` with a ceiling void).
4. Layout zones with `room_block` / `program_blocks`, then walls, glazing and fit-out.
5. Run `fire-safety-and-egress`, then `model-quality-control`.

## Common mistakes
- Using villa room sizes for offices (no circulation, no core, no WC count).
- Shops with 3 m floor-to-floor: no space for ducts, sign band or shutter box.
- Restaurant kitchen exhaust discharging under the flats' windows.

## Sources
- ICC – IBC 2021 Chapter 10 (Table 1004.5 occupant load factors) – https://codes.iccsafe.org/content/IBC2021P2/chapter-10-means-of-egress
- ICC – IPC 2021 Significant changes, Table 403.1 business ratios (1 WC per 25 for the first 50 …) – https://www.iccsafe.org/wp-content/uploads/2021_SigChanges_IPC_403.1.1.pdf
- UpCodes – IBC Chapter 29 Table 2902.1 (minimum plumbing fixtures) – https://up.codes/viewer/general-services-administration/ibc-2024/chapter/29/plumbing-systems
- U.S. Access Board – 2010 ADA Standards – https://www.access-board.gov/ada/
- British Council for Offices – *BCO Guide to Specification* (occupancy density) – https://www.bco.org.uk/
- Neufert, *Architects' Data*, 4th ed., Wiley-Blackwell (offices, restaurants, shops)
- Local rule: Duhok municipality, Iraqi codes and Civil Defence approvals take precedence.
