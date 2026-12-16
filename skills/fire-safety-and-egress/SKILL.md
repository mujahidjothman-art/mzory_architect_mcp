---
name: fire-safety-and-egress
description: Fire safety and means of escape for villas, apartment buildings, offices, shops and restaurants - travel distance to an exit, number of exits, exit and stair widths, door swing toward the exit, dead-end corridors, emergency escape windows from bedrooms, smoke alarms and their interconnection, fire extinguishers, hose cabinets, separating the garage and the generator/boiler room, and marking all of it on the model (tag Z01-Annotation). Uses egress_window_check, door_size_guide, stair_design, accessible_route_check, text_label and run_ruby path checks. Triggers - fire, fire safety, escape, egress, exit, travel distance, emergency exit, smoke alarm, smoke detector, extinguisher, fire hose, fire door, حريق، سلامة، مخارج طوارئ، مسافة الهروب، باب طوارئ، كاشف دخان، طفاية، صندوق حريق، باب مقاوم للحريق.
---
# Fire safety and egress (السلامة من الحريق ومخارج الطوارئ)

> بالعربية: تفحص هذه المهارة أن كل شخص في المبنى يصل إلى مخرج آمن خلال مسافة محددة. تتحقق من عدد
> المخارج وعرضها، ومن فتح الأبواب باتجاه الهروب، ومن نوافذ الهروب في غرف النوم. وتوزّع كواشف الدخان
> وطفايات الحريق، وتفصل الكراج وغرفة المولدة.

## When to use
- Any building with more than one family, any office/shop/restaurant, and every villa (bedrooms, garage,
  generator room, stair).
- After `space-planning` and `stairs`, before `construction-documentation` (the fire plan is a sheet).

## Engineering standards
| Item | Value / rule | Source |
|---|---|---|
| Exit access travel distance (no sprinklers) | 200 ft ≈ 61 m for A, E, F-1, M, R, S-1 and B | IBC 2021 Table 1017.2 |
| Travel distance with sprinklers | R / M ≈ 76 m (250 ft); B (offices) ≈ 91 m (300 ft) | IBC 2021 Table 1017.2 |
| Dead-end corridor | ≤ 6 m (20 ft); 15 m (50 ft) in sprinklered B, E, F, I-1, M, R, S, U | IBC 2021 §1020.5 |
| Two exits required | occupant load of a space/storey > 49 (typical) | IBC 2021 §1006.2 / Table 1006.3.3 |
| Corridor width | ≥ 1118 mm (44 in); 914 mm (36 in) for < 50 occupants | IBC 2021 §1020.3 |
| Exit stair width | ≥ 1118 mm (44 in); 914 mm (36 in) for < 50 occupants | IBC 2021 §1011.2 |
| Door swing | in the direction of egress when the room serves ≥ 50 people | IBC 2021 §1010.1.2.1 |
| Bedroom escape window | ≥ 0.53 m² clear (0.46 m² at grade), ≥ 508 mm wide, ≥ 610 mm high, sill ≤ 1118 mm | IRC 2021 §R310 (calculator `egress_window_check`) |
| Smoke alarms (dwellings) | in each bedroom, outside each sleeping area near the bedrooms, on every storey incl. basement; all interconnected | IRC 2021 §R314.3, §R314.4 |
| Portable extinguishers | ordinary hazard class A: travel ≤ 75 ft (≈ 23 m) to one | NFPA 10 |
| Garage / dwelling separation | ½-inch gypsum on the garage side minimum; self-closing solid door into the house | IRC 2021 §R302.5–R302.6 |

The Kurdistan Region Civil Defence (الدفاع المدني) approval and the Iraqi codes govern. The values above
are reference yardsticks for early design.

## Expert design rules
- **Count the occupants first** (`commercial-and-office-design` gives load factors), then the number of exits.
  Most villa rooms fall far below the thresholds; offices, halls and restaurants rarely do.
- **Two exits must be far apart**: at least half the diagonal of the space (one third with sprinklers,
  IBC §1007.1.1). Two doors side by side count as one exit.
- **The stair is the escape route** in apartment buildings: enclosed, with self-closing doors, never through
  a kitchen or a shop.
- **Generator and boiler rooms**: on the ground floor or roof, with their own outside door, ventilated, never
  under a bedroom; the diesel tank outside or in a bunded area.
- **Kitchens**: extinguisher (class F/K for cooking oil) or fire blanket near the exit, not behind the hob.
- **Gas cylinders** stay outside in a ventilated service yard (`space-planning`).
- **Security grilles** on bedroom windows must open from inside without a key, otherwise the window is not
  an escape opening.

## Builders and calculators
```json
{"tool": "calculate", "calculator": "egress_window_check",
 "params": {"window_width": 1200, "window_height": 1400, "type": "sliding", "sill_height": 900}}
```
Result: a 1200×1400 two-leaf sliding window gives only ≈ 430×1180 mm clear (0.51 m² < 0.53 m²): **fails** as a
bedroom escape window. Use a casement or a tilt-turn sash, or a wider window.

```json
{"tool": "calculate", "calculator": "door_size_guide", "params": {"use": "double_entrance"}}
```

```json
{"tool": "calculate", "calculator": "accessible_route_check",
 "params": {"corridor_width": 1200, "door_clear_width": 850, "turning_space": 1525}}
```

```json
{"tool": "build", "builder": "text_label",
 "params": {"text": "EXIT -> travel 34 m (max 61 m)", "position": [2500, 1200, 100]}}
```
Travel distance is measured along the real walking path (around furniture and partitions), not in a straight
line: measure the polyline with `run_ruby` (sum of segment lengths) and label it.

## Procedure
1. Classify each storey/space (residential, office, shop, assembly) and compute its occupant load.
2. Draw the walking path from the most remote point to each exit; measure it; check the travel distance and
   the dead ends.
3. Check exit count, separation, widths, door swings and the stair (`stair_design`).
4. Run `egress_window_check` for every bedroom window.
5. Place smoke alarm symbols (small `generic_box` on the ceiling, tag `annotation`) in every bedroom, the
   bedroom corridor and each storey; extinguishers by exits and in the kitchen; label everything.
6. `create_scene` "Fire plan" with only annotation, walls and openings visible; `capture_view` top.

## Verify
- Every bedroom has a compliant escape window or a door to a protected corridor.
- No point is beyond the travel distance; no dead end longer than allowed.
- Garage → house door is solid and self-closing; generator room has its own outside access.

## Common mistakes
- Sliding windows counted as escape openings by their full frame size.
- A single stair in a 4-storey apartment block that opens into the ground-floor shop.
- Exit doors that open inward in a 60-seat restaurant; fixed security bars on bedroom windows.

## Sources
- ICC – IBC 2021 Chapter 10 Means of Egress (Table 1017.2, §1006, §1010, §1011, §1020) – https://codes.iccsafe.org/content/IBC2021P2/chapter-10-means-of-egress
- Washington State WAC 51-54A-1017 – copy of IBC Table 1017.2 travel distances – https://lawfilesext.leg.wa.gov/Law/WAC/WAC%20%2051%20%20TITLE/WAC%20%2051%20-%2054A%20CHAPTER/WAC%20%2051%20-%2054A-1017.htm
- ICC – IRC R314 smoke alarms (locations, interconnection) – https://www.iccsafe.org/wp-content/uploads/bcac/IRC-R314.pdf
- ICC – IRC 2021 Chapter 3 (R302 garage separation, R310 emergency escape openings) – https://codes.iccsafe.org/content/IRC2021P2/chapter-3-building-planning
- NFPA 10 *Standard for Portable Fire Extinguishers* – https://www.nfpa.org/codes-and-standards/nfpa-10-standard-development/10
- Local rule: Kurdistan Region Civil Defence requirements and Iraqi codes take precedence.
