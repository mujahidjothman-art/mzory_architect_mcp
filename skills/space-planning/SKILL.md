---
name: space-planning
description: Space planning of houses and villas like a senior architect - room sizes (IRC 2021 code minimums + comfortable sizes), area schedule with circulation and walls to gross floor area, site coverage and FAR, zoning (public / private / service; Iraqi house pattern with a separate guest reception diwan / madhif), adjacencies, circulation, orientation for the Duhok climate, storey heights, stair placement and wet-core stacking; builds grids, room massing blocks, levels and the plot with setbacks. Triggers - floor plan, layout, room sizes, zoning, programme, plot, setback, مخطط، توزيع الفراغات، مساحات الغرف، برنامج المساحات، ديوانية، مضيف، الارتدادات، نسبة البناء.
---
# Space planning (تخطيط وتوزيع الفراغات)

> بالعربية: تساعد هذه المهارة على وضع برنامج المساحات، فحص أبعاد الغرف حسب الكود والأبعاد المريحة،
> توزيع المناطق (استقبال الضيوف/الديوانية، المعيشة العائلية، الخدمات)، التوجيه المناسب لمناخ دهوك، وبناء كتل الغرف والشبكة والمناسيب في سكتش أب.

## When to use
- The user gives a plot and a brief ("villa 2 floors, 4 bedrooms, diwan") or asks to check room sizes.
- Before any walls are built: the plan must be right first.

## Engineering standards

### Code minimums (international reference – IRC 2021, one- and two-family dwellings)
| Item | Minimum | Source |
|---|---|---|
| Habitable room floor area | 70 sq ft = **6.5 m²** | IRC 2021 §R304.1 |
| Habitable room min. horizontal dimension | 7 ft = **2134 mm** (kitchens exempt) | IRC 2021 §R304.2 |
| Ceiling height: habitable rooms, hallways | 7 ft = **2134 mm** | IRC 2021 §R305.1 |
| Ceiling height: bathrooms, toilets, laundry | 6 ft 8 in = **2032 mm** | IRC 2021 §R305.1 |
| Glazing of habitable rooms | **≥ 8 %** of floor area | IRC 2021 §R303.1 |
| Openable area (natural ventilation) | **≥ 4 %** of floor area | IRC 2021 §R303.1 |
| Hallway width | 3 ft = **915 mm** | IRC 2021 §R311.6 |
| Egress door | 32 in (≈ 815 mm) clear width, 78 in (≈ 1980 mm) clear height | IRC 2021 §R311.2 |
| Stair width / riser / tread | 36 in (915 mm) / 7¾ in (196 mm) max / 10 in (254 mm) min | IRC 2021 §R311.7.1, R311.7.5 |
| Bedrooms | emergency escape and rescue opening | IRC 2021 §R310 (check with `egress_window_check` if available) |

**Local codes govern.** Iraqi building codes, Kurdistan Region regulations and the Duhok municipality plot plan
(setbacks, coverage, height, number of floors, parking, façade line) always take precedence over these values.

### Comfortable sizes (rule of thumb / typical practice, cf. Neufert)
| Room | Comfortable area | Narrow side | Why |
|---|---|---|---|
| Guest reception (ديوانية / مضيف) | 20–40 m² | ≥ 4.0 m | seating along the walls for 10–16 guests |
| Living / family | 18–30 m² | ≥ 3.6 m | sofa group + 2.4–3.0 m TV distance |
| Dining | 10–16 m² | ≥ 3.0 m | 6-seat table 0.9 × 1.8 m + chair zones |
| Kitchen | 8–14 m² | ≥ 2.4 m | 600 counter + 1.0–1.2 m aisle |
| Master bedroom | 14–20 m² (+ en-suite, + dressing) | ≥ 3.6 m | king bed + 2 sides + wardrobe |
| Bedroom | 11–14 m² | ≥ 3.0 m | double bed + 700 mm walk space + wardrobe |
| Study | 8–12 m² | ≥ 2.6 m | desk + shelving |
| Bathroom | 3.5–6 m² | ≥ 1.6 m | WC + basin + shower 900 × 900 |
| Guest WC | 1.2–2.0 m² | ≥ 0.9 m | WC + small basin |
| Laundry | 3–6 m² | ≥ 1.7 m | washer, dryer, sink |
| Corridor | – | 1.2 m (1.5 m for wheelchair turning) | two people pass |
| Garage (1 car) | 18–21 m² | ≥ 3.0 m | car 2.5 × 5.0 m + door swing |
| Floor-to-floor | 3.0–3.3 m | – | 2.8–3.0 m clear + slab + finishes |

### Area schedule factors (typical practice)
| Factor | Typical | Notes |
|---|---|---|
| Circulation | 15–25 % of net | compact plan 15 %, villa with grand hall 25 % |
| Walls + columns | 10–15 % of net + circulation | 200–250 mm block walls, RC frame |
| Net-to-gross efficiency | 0.70–0.80 | |

## Expert design rules
1. **Zoning first** – three zones with their own access:
   - *Public / guest:* guest reception (diwan, madhif) with its **own entrance from the street**, guest WC
     nearby, and a direct but controlled link to the kitchen for serving – guests must not see the family zone.
   - *Family:* living/family room, dining, open or semi-open to the kitchen; bedrooms upstairs or in a wing.
   - *Service:* kitchen with a door to the **service yard** (gas cylinders, tanks, laundry line), laundry, store,
     maid room if needed, garage.
2. **Privacy gradient:** street → entrance → guest zone → family zone → bedrooms. Use a bent (L-shaped) entrance
   or a screen so the front door does not look into the living room (traditional practice in the region).
3. **Orientation for Duhok** (hot, dry summers; cool, wet winters):
   - Long axis **east–west**, main glazing **south** with horizontal overhangs (`overhang_design`, ~0.4–0.6 m
     deep for a 1.5 m window), **minimise west glass** (low afternoon sun – use fins / shutters), north light
     for studios and kitchens.
   - Living rooms and the guest reception south / south-east; kitchens, stairs, stores, bathrooms on the
     west or north as a thermal buffer.
   - Courtyards and cross ventilation (openings on opposite walls) for summer nights.
4. **Wet-core stacking:** bathrooms, kitchen and laundry above each other and back-to-back on shared shafts;
   keep the kitchen close to the service yard and the water tanks.
5. **Stairs:** central, near the entrance, visible but not inside the guest reception; give a landing at each
   floor wide enough (≥ stair width) and keep the roof access for tanks and solar heaters.
6. **Proportions:** habitable rooms between 1:1 and 1:1.5; avoid > 1:2 (unfurnishable). Doors in corners leave
   walls for furniture.
7. **Grid and structure:** 3.5–5.5 m bays for RC frame houses (rule of thumb), walls on grids, wet rooms within one
   bay. Confirm with the structural engineer.
8. **Plot:** draw the plot and setbacks from the official plot plan; footprint must fit the buildable area AND the
   coverage limit; gross area must respect the FAR – check with `space_program`.

## Builders and calculators
```json
{"calculator": "space_program", "params": {"rooms": [
  {"name": "Guest reception", "type": "guest_reception", "area": 32},
  {"name": "Living", "type": "living", "area": 26},
  {"name": "Kitchen", "type": "kitchen", "length": 4200, "width": 3200},
  {"name": "Bedroom", "type": "bedroom", "area": 13, "count": 3, "storey": 1},
  {"name": "Master", "type": "master_bedroom", "area": 18, "storey": 1},
  {"name": "Bath", "type": "bathroom", "area": 4.5, "count": 3}],
  "circulation_pct": 20, "walls_pct": 12, "storeys": 2,
  "plot_area_m2": 300, "max_coverage": 60, "max_far": 1.2}}
{"calculator": "room_check", "params": {"type": "bedroom", "length": 4000, "width": 3300,
  "ceiling_height": 2900, "window_area_m2": 1.8, "openable_area_m2": 0.9}}
{"calculator": "storey_height", "params": {"clear_height": 2900, "slab": 200, "floor_buildup": 80, "storeys": 2}}
{"calculator": "sun_position", "params": {"month": 6, "day": 21, "hours": [7, 9, 11, 13, 15, 17]}}
{"calculator": "overhang_design", "params": {"facade_azimuth": 180, "window_height": 1500, "gap_above": 300}}

{"builder": "plot_boundary", "params": {"points": [[0,0],[15000,0],[15000,20000],[0,20000]],
  "setbacks": [4000, 1500, 2000, 1500], "z": -450, "max_coverage": 60, "max_far": 1.2}}
{"builder": "program_blocks", "params": {"rooms": [{"name": "Diwan", "function": "guest_reception", "area": 32}]}}
{"builder": "room_block", "params": {"name": "Living", "function": "living", "origin": [4000, 1500, 0],
  "length": 6000, "width": 4500, "height": 3000}}
{"builder": "grid_lines", "params": {"x_bays": [4000, 4500, 4000], "y_bays": [4200, 3600]}}
{"builder": "level_marker", "params": {"storeys": 2, "floor_to_floor": 3200, "plinth": 450, "planes": true}}
{"builder": "north_arrow", "params": {"origin": [-3000, -3000, 0], "north_angle": 0}}
```
- `room_block` functions (colour code): living, family, dining, guest_reception (warm = public), bedroom,
  master_bedroom, study (blue = private), kitchen, laundry, storage, garage, service (yellow/grey = service),
  bathroom, wc (teal = wet), corridor, circulation, stair, outdoor, other. Blocks sit on tag Z02-Reference so
  they can be hidden when real walls are built.
- `room_block` runs `room_check` itself and returns failing checks as **warnings** – tell the user.

## Procedure
1. Collect the brief: family size, guests, number of floors, car(s), plot plan (dimensions, street side,
   setbacks, coverage, FAR, height limit) and north direction. Ask for missing municipal values – do not invent.
2. `space_program` → gross area, footprint per storey, coverage/FAR checks. Adjust the programme until it passes.
3. `build plot_boundary` (z = −plinth), `north_arrow`, `level_marker`.
4. `build program_blocks` off to the side to see relative sizes; then place `room_block`s on the plot
   storey by storey (z = storey × floor-to-floor), zoning as above, wet cores stacked.
5. `capture_view` top view; check zoning, adjacencies, sun (south glazing), privacy line from the entrance.
6. `build grid_lines` aligned with the room walls; then hand over to the walls / structure skills.
7. Run `room_check` for every room in the final layout; fix failures.

## Realism checklist
Massing blocks are diagrams: keep them translucent, coloured by function and labelled with name and area.
Hide tag Z02-Reference when presenting the real model.

## Verify
- `capture_view` from `view_preset top`: no overlaps, corridors ≥ 1.2 m, rooms labelled.
- Sum of block areas ≈ `space_program` net area.
- Footprint inside the setback polygon (`plot_boundary` data) and ≤ coverage limit.
- `set_shadows` 21 Dec 12:00 and 21 Jun 15:00: south rooms get winter sun, west glass is shaded.

## Common mistakes
- Bedrooms 2.4–2.7 m wide: they pass the code but cannot fit a double bed with circulation.
- Guest reception reached through the family living room.
- Kitchen without a service door, or far from the water tanks and service yard.
- Large west-facing glass in Duhok; no overhangs on the south.
- Forgetting walls and circulation (net area ≠ built area) – the house ends up 30 % bigger than the budget.
- Assuming setbacks/coverage: they come from the Duhok municipality for each plot.

## Sources
- IRC 2021 Chapter 3 (R303 light & ventilation, R304 room areas, R305 ceiling height, R310, R311) – https://codes.iccsafe.org/content/IRC2021P2/chapter-3-building-planning
- ICC, 2021 IRC Significant Changes – R303.1 (8 % glazing, 4 % openable) – https://www.iccsafe.org/wp-content/uploads/2021_SigChanges_IRC_303.1.pdf
- ADA 2010 Standards ch. 4 (route widths) – https://www.access-board.gov/ada/chapter/ch04/
- NOAA, General Solar Position Calculations – https://gml.noaa.gov/grad/solcalc/solareqns.PDF
- Neufert, *Architects' Data*, 4th ed. (Wiley-Blackwell, 2012) – room and furniture space requirements (typical sizes above are rules of thumb consistent with it).
- Watson & Crosbie (eds.), *Time-Saver Standards for Architectural Design*, 8th ed. (McGraw-Hill) – residential planning data.
- Local: Iraqi building codes, Kurdistan Region regulations and the Duhok municipality plot plan govern.
