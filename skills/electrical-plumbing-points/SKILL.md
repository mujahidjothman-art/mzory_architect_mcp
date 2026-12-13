---
name: electrical-plumbing-points
description: Building-services points modelled at their real heights - power sockets (BS 1363 or Schuko), light switches by the door, TV/data points, AC points, a whole room's electrical points from its size and type, and plumbing supply/drain stubs for basin, WC, sink, shower, bath, bidet, washing machine and dishwasher. Load it whenever the user wants sockets, switches, electrical or plumbing points, MEP points on a plan, or rough-in heights. Triggers - socket, outlet, switch, electrical points, TV point, data point, AC point, plumbing, water point, drain, rough-in, MEP, بريز، مقبس، سويچ، مفتاح إنارة، نقاط كهرباء، نقطة تلفزيون، نقطة سبلت، تمديدات، نقاط ماء، مجاري، تأسيس صحي، تأسيس كهرباء.
---
# Electrical and plumbing points (نقاط الكهرباء والصحيات)

> بالعربية: توزيع البريزات والسويچات ونقاط التلفزيون والإنترنت والسبلت حسب نوع الغرفة ومحيطها،
> بارتفاعاتها الحقيقية، ونقاط الماء الحار والبارد والصرف لكل جهاز صحي حسب ارتفاعات التأسيس المعتادة.

## When to use
- After walls and doors exist and before furniture/finishes: placing sockets, switches and TV/AC points.
- Kitchens and bathrooms: supply and drain stubs at the right height before tiling and cabinets.
- Producing an MEP-points view (tag `electrical` / `plumbing`) for the electrician and plumber.

## Engineering standards
| Item | Height / rule | Source |
|---|---|---|
| General socket (centre) | 300 mm AFF | typical practice in Iraq / Kurdistan Region dwellings |
| Worktop socket | 1100 mm (150–200 mm above a 900 mm worktop), every ~1.2 m of worktop | typical practice |
| Light switch | 1200 mm, 150 mm from the door frame on the latch side | typical practice; within ADA §308 reach 380–1220 mm |
| TV point / wall-mounted TV | 300 mm / 1150 mm | typical practice |
| AC split-unit point | ≈ 2200 mm beside the indoor unit | typical practice |
| Water-heater point | ≈ 1800 mm | typical practice |
| Socket spacing | no point of usable wall > 1.8 m from a socket (≤ 3.6 m between outlets) | NFPA 70 (NEC) §210.52, used as a spacing yardstick |
| Bathroom | no sockets in zones 0–2 (0.6 m from bath/shower); shaver unit or RCD socket outside zone 2 | IEC 60364-7-701 |
| Operable parts (accessible design) | 380–1220 mm | 2010 ADA Standards §308 |

| Fixture (rough-in, mm above finished floor) | Cold | Hot | Spread H/C | Drain (Ø) |
|---|---|---|---|---|
| Basin | 550 | 550 | 200 | 450 (Ø40) |
| WC (floor or concealed cistern) | 200 | – | – | in slab (Ø110) |

Other fixtures (sink, shower, bath, bidet, washing machine, dishwasher) come from `plumbing_points`.
All plumbing heights are **typical practice / manufacturer rough-in data**; the fixture maker's rough-in
sheet and local plumbing rules govern. Convention used: hot on the LEFT, cold on the RIGHT facing the
fixture. Drain falls 1:40–1:100 depending on diameter (rule of thumb). Local Iraqi / KRG electricity
authority rules govern circuits and protection.

## Expert design rules
- **Sockets follow the furniture**: either side of the bed (nightstands), behind the TV unit (a 4-gang
  cluster with TV + data), by the desk, at the sofa ends; a cleaning socket in every corridor.
- **Switches on the latch side**, inside the room, 150 mm from the architrave; two-way switching at both
  ends of corridors and stairs and at the bed for the bedroom light.
- **Kitchen**: dedicated points for oven, hob, hood (≈ 2100 mm), fridge, dishwasher, washing machine and
  microwave; worktop sockets never behind the hob or over the sink.
- **Bathroom**: mirror light and shaver point beside the mirror; water heater point near the ceiling;
  ventilation fan switch outside or wired to the light.
- **Coordinate with tiles**: in tiled walls, place points on tile joints or tile centres.

## Builders and calculators
Wall-mounted points: `origin` = point on the wall face at floor level, `rotation` turns the face
(0 = faces −Y). Heights are in their own parameter.

```json
{"tool": "calculate", "calculator": "electrical_points",
 "params": {"room_type": "living", "length": 5000, "width": 4000, "doors": 1, "accessible": false}}
```
Worked example (this exact call): 5 double sockets, 1 switch, 1 TV point, 1 data point, 1 AC point,
18 m perimeter, socket spacing 3.42 m (≤ 3.6 m ok), switch 1200 mm within reach range.
```json
{"tool": "build", "builder": "electrical_points_room",
 "params": {"origin": [0, 0, 0], "length": 5000, "width": 4000, "room_type": "living",
            "door_wall": "south", "door_offset": 600, "door_width": 900}}
```
Places all of a room's sockets, switch, TV/data and AC points around the walls from the calculator.
```json
{"tool": "build", "builder": "power_socket",
 "params": {"origin": [2400, 0, 0], "height": 300, "gang": 2, "kind": "bs1363", "rotation": 0}}
```
```json
{"tool": "build", "builder": "light_switch",
 "params": {"origin": [1650, 0, 0], "height": 1200, "gangs": 2, "rotation": 0}}
```
```json
{"tool": "build", "builder": "data_tv_point", "params": {"origin": [2600, 0, 0], "height": 300}}
```
```json
{"tool": "calculate", "calculator": "plumbing_points", "params": {"fixture": "basin"}}
```
```json
{"tool": "build", "builder": "plumbing_point", "params": {"origin": [800, 0, 0], "fixture": "basin", "rotation": 0}}
```

## Procedure
1. Walls, doors and the furniture layout first (walls, doors-windows, interior-design skills).
2. `electrical_points` per room → counts and heights; tell the user the totals per room.
3. `electrical_points_room` for each room; then move individual sockets to the furniture with
   `transform_entities`, add worktop sockets in kitchens with `power_socket` at 1100 mm.
4. Plumbing: for each fixture `plumbing_points`, then `plumbing_point` on the wall behind it.
5. Isolate the `electrical` and `plumbing` tags (`set_tag_visibility`) and `capture_view` each wall
   elevation for the site team; `quantities` gives the point counts.

## Realism checklist
- Face plates 86 × 86 mm (BS) or 80 × 80 mm (Schuko) standing 8–10 mm proud of the finish, not the block.
- Switches and sockets aligned on one horizontal line per wall; matching plate material in a room.
- Pipe stubs with chrome stop-valves at basins and WCs; drain at the right diameter.

## Verify
- `get_entity` on a point → height above floor matches the table; switch within 150 mm of the frame.
- No socket within 600 mm of a bath or shower edge; none behind the hob.
- Count in `quantities` equals the calculator's numbers.

## Common mistakes
- Sockets at a fixed spacing ignoring where the bed, sofa and TV will be.
- Switches behind the door swing (on the hinge side).
- Worktop sockets at 300 mm hidden behind base cabinets.
- Basin drain below the vanity's drawer line; WC supply on the wrong side of a concealed cistern.

## Sources
- 2010 ADA Standards §308 Reach ranges – https://www.access-board.gov/ada/guides/chapter-3-operable-parts/
- NFPA 70 National Electrical Code §210.52 (dwelling receptacle spacing) – https://www.nfpa.org/codes-and-standards/nfpa-70-standard-development/70
- IEC 60364-7-701 Low-voltage electrical installations – Locations containing a bath or shower – IEC webstore
- BS 1363 13 A plugs and socket-outlets – BSI
- Heights and rough-in values: typical practice and manufacturer rough-in sheets; local codes govern.
