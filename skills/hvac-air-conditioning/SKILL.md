---
name: hvac-air-conditioning
description: Air conditioning for houses in Duhok / Kurdistan with wall split units - first-pass cooling load per room (ENERGY STAR chart corrected for ceiling height, sun, people, kitchen, top floor and the hot climate), choosing the number and size of split units (9000-30000 BTU/h), hanging indoor units at the right height and wall, placing outdoor units on the roof, ground or wall brackets with their service clearances, pipe sleeves, condensate and coordination with gypsum ceilings, curtains and the facade. Uses ac_cooling_load, ac_room, split_ac_indoor and ac_outdoor_unit. Triggers - air conditioning, AC, split unit, HVAC, cooling load, BTU, ton, outdoor unit, condenser, تكييف، سبلت، مكيف، طن تبريد، وحدة خارجية، كوندنسر، حمل التبريد، توزيع المكيفات.
---
# Air conditioning - split units (التكييف بالسبلت)

> بالعربية: تحسب هذه المهارة حمل التبريد التقريبي لكل غرفة، وتختار عدد المكيفات وحجمها بالـBTU
> (طن، طن ونصف، طنين). ثم تعلّق الوحدة الداخلية على الجدار الصحيح بالارتفاع الصحيح، وتضع الوحدة
> الخارجية على السطح أو على حمّالة جدارية مع المسافات المطلوبة للصيانة. وتنسّق ذلك مع سقف الجبس
> والستائر والواجهة.

## When to use
- After the walls, windows and ceiling heights are known, and **before** gypsum ceilings, curtains and
  facade decoration (the units and pipes must not clash with them).
- When the user asks "how many tons for this room", "where do the splits go", or wants outdoor units hidden
  on the roof or the facade.
- For a whole villa: run `ac_room` room by room, then place every outdoor unit with `ac_outdoor_unit`.

## Engineering standards
| Item | Value / rule | Source |
|---|---|---|
| Room area → capacity (8 ft ceiling) | 150–250 ft² 6000; 250–300 7000; 300–350 8000; 350–400 9000; 400–450 10 000; 450–550 12 000; 550–700 14 000; 700–1000 18 000; 1000–1200 21 000; 1200–1400 23 000; 1400–1500 24 000; 1500–2000 30 000 BTU/h | ENERGY STAR room-AC sizing chart |
| Heavily shaded / very sunny room | −10 % / +10 % | ENERGY STAR |
| More than two people regularly | +600 BTU/h per extra person | ENERGY STAR |
| Kitchen | +4000 BTU/h | ENERGY STAR |
| Higher ceiling | scale by ceiling height ÷ 2.44 m | ENERGY STAR (chart assumes 8 ft); scaling is a rule of thumb |
| Top floor under the roof slab | +15 % | rule of thumb |
| Climate factor (US chart → Duhok) | ×1.3 (Baghdad/Basra ×1.5) | rule of thumb, estimate |
| Indoor unit bottom above the floor | ≥ 2.3 m | LG split installation manuals |
| Gap from the unit top to the ceiling | ≥ 150 mm (some brands 200 mm) | Xiaomi/Mijia, Hisense installation data |
| Gap at the unit sides | ≥ 100–150 mm | LG manuals (≥ 10 cm), typical practice |
| Outdoor unit clearances | rear ≥ 300, front (fan) ≥ 700, sides ≥ 300 mm (≥ 600 on the service side) | LG installation manuals (check the chosen model) |
| Condensate drain | falls ≥ 1:100, trapped if it joins a drain | typical practice |
| Refrigerant pipes (liquid/gas) | 9–12k: 1/4"–3/8"; 18k: 1/4"–1/2"; 24–30k: 3/8"–5/8" | typical manufacturer data |
| AC power point | ≈ 2200 mm beside the indoor unit | typical practice (see `electrical-plumbing-points`) |

**All capacities are first-pass estimates.** A mechanical engineer's room-by-room load calculation
(ASHRAE method / Manual J / Carrier HAP) and the Iraqi / Kurdistan Region regulations govern the final
selection. The ENERGY STAR chart is a US chart: the climate factor is a rule of thumb.

## Expert design rules
- **Throw along the long side.** Mount the unit on a **short wall** so the air travels the length of the
  room. Never blow straight onto a bed, sofa, dining table or desk: in a bedroom put it on the wall
  **behind the headboard's side** or across the foot of the bed, never above the pillow.
- **Do not oversize.** An oversized unit short-cycles, leaves the room damp and wastes power. The calculator
  flags installed/load > 1.6.
- **Big rooms get two smaller units** on the same wall (or facing walls), not one 30 000 BTU unit. This
  gives better air spread and keeps one unit running if the other fails.
- **West-facing glazing** is the worst case in Duhok summers: use `sun: "sunny"`, and pair it with shading
  (`overhang_design` from `facades-exterior` / `doors-windows`).
- **Coordinate with gypsum.** A unit needs ≥ 150 mm free above it: under a bulkhead, the bulkhead bottom is
  the "ceiling". Do not hide a wall split inside a recess (it recirculates hot air).
- **Pipe route**: the pipe sleeve goes through the outside wall, sloping slightly outward. Keep the pipe run
  short (ideally ≤ 15 m and within the maker's limit) and the outdoor unit not far above or below.
- **Outdoor units**: put them on the roof or on a service balcony, never on the main facade unless a
  ventilated screen hides them. Shade them from the west sun but never box them in. Keep them away from
  bedroom windows (noise) and from the neighbour's window.
- **Curtain boxes and units**: a pelmet or curtain box must not sit under the unit's outlet.

## Builders and calculators
Wall-mounted unit: `origin` = point on the wall face at **floor level**, unit centre. `rotation` 0 = unit
faces −Y (room on the −Y side of the wall). For `ac_room`, `origin` is the room's inside min corner.

```json
{"tool": "calculate", "calculator": "ac_cooling_load",
 "params": {"length": 6000, "width": 4500, "ceiling_height": 3200, "room_type": "living",
            "occupants": 5, "sun": "sunny", "top_floor": true}}
```
Worked example (this exact call): 27 m² = 291 ft² → chart 7000 BTU/h; ×(3.2/2.44) ×1.1 +1800 (3 extra
people) ×1.15 ×1.3 = **17 798 BTU/h (5.22 kW, 659 BTU/h per m²)** → **1 × 18 000 BTU/h (1.5 ton)**; pipes
1/4" + 1/2"; unit 970×225×310 mm, bottom 2740 mm above the floor.

```json
{"tool": "build", "builder": "ac_room",
 "params": {"origin": [0, 0, 0], "length": 6000, "width": 4500, "ceiling_height": 3200, "room_type": "living",
            "occupants": 5, "sun": "sunny", "top_floor": true}}
```

```json
{"tool": "build", "builder": "split_ac_indoor",
 "params": {"origin": [2500, 4000, 0], "rotation": 0, "capacity": 12000, "ceiling_height": 3000,
            "pipe_side": "left", "wall_thickness": 250, "mark": "AC-B1"}}
```

```json
{"tool": "build", "builder": "ac_outdoor_unit",
 "params": {"origin": [2500, 4250, 3300], "rotation": 180, "capacity": 12000, "mount": "roof", "rear_gap": 300,
            "mark": "ODU-B1"}}
```
`mount`: `roof` (rubber anti-vibration blocks), `ground` (100 mm concrete plinth) or `bracket` (steel wall
brackets, `mount_height` = unit base above the origin).

## Procedure
1. List the conditioned rooms with length, width, ceiling height, orientation of the main glazing and
   whether they are under the roof.
2. Run `ac_cooling_load` per room. Tell the user the load, BTU/m² and the chosen unit(s), and say clearly
   that it is an estimate.
3. Build each room with `ac_room` (or `split_ac_indoor` when the wall is fixed by the furniture plan). Check
   the warnings, especially a unit bottom below 2.3 m under a bulkhead.
4. Place the outdoor units with `ac_outdoor_unit`: group them on the roof behind the parapet, or on the
   service balcony. Keep the front 700 mm and the sides free.
5. Add the AC power points (2200 mm) with `power_socket` (`height: 2200`) beside each unit if
   `electrical_points_room` was not used.
6. `capture_view` inside each room facing the unit, and one roof view showing the outdoor units.

## Realism checklist
- White glossy casing, a darker display window and a horizontal louvre: no unit is a plain box.
- Grey uPVC pipe sleeve plus the insulated pipe/cable bundle outside; condensate pipe visible on the
  roof or hidden in a duct.
- Outdoor units sit on rubber blocks or brackets, never directly on the slab, with a fan grille facing out.

## Verify
- Unit top 150 mm below the ceiling or bulkhead, bottom ≥ 2300 mm.
- The air throw runs along the room and does not blow onto the bed.
- Outdoor units: 700 mm free in front, ≥ 300 mm behind and on the sides, not facing a bedroom window.
- Sum of installed BTU/h per floor; tell the electrician the number of AC circuits.

## Common mistakes
- One 2-ton unit for a 20 m² bedroom "because Duhok is hot": damp air, short-cycling, noise.
- A unit above a door or inside a gypsum recess. A unit on the window wall blowing into the curtains.
- Outdoor units fixed on the main facade with dripping condensate over the entrance.
- Forgetting the 150 mm gap under a bulkhead or a cornice.

## Sources
- ENERGY STAR – Room air conditioners: sizing chart and adjustments – https://www.energystar.gov/most-efficient/me-certified-room-ac
- LG split-type installation manual (indoor > 2.3 m from the floor; outdoor clearances) – https://www.manualslib.com/manual/846681/Lg-Sj122cd.html?page=9
- Xiaomi Mijia split AC installation FAQ (≥ 15 cm to the ceiling) – https://www.mi.com/global/support/faq/details/KA-577703/
- Hisense split installation instructions (≥ 200 mm to the ceiling) – https://www.manualslib.com/manual/2208727/Hisense-7k.html?page=15
- Local rule: Iraqi / Kurdistan Region codes and the mechanical engineer's load calculation take precedence.
