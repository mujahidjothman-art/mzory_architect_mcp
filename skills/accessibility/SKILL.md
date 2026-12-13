---
name: accessibility
description: Accessible (barrier-free) design for wheelchair users and the elderly - key numbers of the 2010 ADA Standards and ISO 21542 (routes 915 mm, turning circle 1525 mm, doors 815 mm clear, ramps 1:12 with 760 mm max rise per run and 1525 mm landings, accessible bathroom with grab bars), accessible entrance and ramp design, with calculators ramp_check and accessible_route_check. Triggers - accessibility, wheelchair, ramp, disabled, elderly, barrier-free, ذوي الاحتياجات الخاصة، ذوي الإعاقة، كرسي متحرك، منحدر، رامب، كبار السن، حمام لذوي الاحتياجات.
---
# Accessibility (التصميم لذوي الاحتياجات الخاصة)

> بالعربية: أرقام التصميم الشامل للكرسي المتحرك وكبار السن حسب معايير ADA 2010 و ISO 21542: عرض الممرات،
> دائرة الدوران 1525 مم، عرض الأبواب، المنحدرات بميل 1:12 مع بسطات، والحمام المناسب مع مقابض الاستناد.

## When to use
- Entrances with steps (most houses in Duhok have a 300–600 mm plinth), ramps, lifts.
- Houses for elderly parents, clinics, offices, mosques, schools, any public building.
- When the user asks "is this accessible?" or mentions a wheelchair.

## Engineering standards
All values: *2010 ADA Standards for Accessible Design* (US) unless marked. ISO 21542:2021 is the international
standard; Iraqi / KRG accessibility requirements govern where they exist.

### Space and routes
| Item | Value | Source |
|---|---|---|
| Clear width of an accessible route | **915 mm** min (815 mm for ≤ 610 mm long) | ADA §403.5.1 |
| Passing space (route < 1525 mm wide) | 1525 × 1525 mm every 61 m max | ADA §403.5.3 |
| Running slope of a walking surface | ≤ 1:20 (steeper = ramp) | ADA §403.3 |
| Cross slope | ≤ 1:48 | ADA §403.3 |
| Turning space | **1525 mm** circle, or T-shape in a 1525 mm square (arms 915 mm) | ADA §304.3.1, §304.3.2 |
| Clear floor space (one wheelchair) | **760 × 1220 mm** | ADA §305.3 |
| Forward reach range | 380–1220 mm above floor | ADA §308.2.1 |

### Doors
| Item | Value | Source |
|---|---|---|
| Clear opening width | **815 mm** min (door open 90°) → use a 900–1000 mm leaf | ADA §404.2.3 |
| Thresholds | 13 mm high max | ADA §404.2.5 |
| Hardware (lever, not knob) | 865–1220 mm above floor | ADA §404.2.7 |
| Manoeuvring space, pull side, front approach | 1525 mm deep | ADA §404.2.4.1 (Table 404.2.4.1) |
| Manoeuvring space, push side, front approach | 1220 mm deep | ADA §404.2.4.1 |

### Ramps
| Item | Value | Source |
|---|---|---|
| Running slope | **not steeper than 1:12** (8.33 %) | ADA §405.2 |
| Rise of one run | **760 mm** max | ADA §405.6 |
| Clear width between handrails | **915 mm** min (1200 mm recommended, rule of thumb) | ADA §405.5 |
| Landing length | **1525 mm** min; landing width ≥ ramp width | ADA §405.7.2, §405.7.3 |
| Landing where the ramp turns | 1525 × 1525 mm min | ADA §405.7.4 |
| Handrails | both sides when rise > 150 mm; top 865–965 mm | ADA §405.8, §505.4 |
| Edge protection | curb / barrier on open sides | ADA §405.9 |
| Comfort | 1:15–1:20 for elderly and long ramps | rule of thumb |

Example: plinth 600 mm → 600 × 12 = **7.2 m** of ramp (one run), plus 1.525 m landings top and bottom.
1500 mm rise → two runs of 750 mm, 18 m of ramp + one intermediate landing (better: a lift).

### Accessible bathroom
| Item | Value | Source |
|---|---|---|
| WC centreline from side wall | 405–455 mm | ADA §604.2 |
| Clearance around WC | 1525 mm (from side wall) × 1420 mm (from rear wall) | ADA §604.3.1 |
| WC seat height | 430–485 mm | ADA §604.4 |
| Side grab bar | 1065 mm long min, ≤ 305 mm from rear wall | ADA §604.5.1 |
| Rear grab bar | 915 mm long min | ADA §604.5.2 |
| Grab bar height (top) | 840–915 mm | ADA §609.4 |
| Grab bar diameter | 32–51 mm | ADA §609.2.1 |
| Lavatory rim | 865 mm max, knee space under it | ADA §606.3, §306 |
| Mirror bottom edge (over a lavatory) | 1015 mm max | ADA §603.3 |
| Toilet paper dispenser | 180–230 mm in front of WC, 380–1220 mm high | ADA §604.7 |
| Roll-in shower | 760 × 1525 mm min, no curb | ADA §608.2 |

Practical room: about **2.2 × 2.2 m** (≈ 1.7 × 2.2 m minimum) with an outward-opening or sliding 900–1000 mm door
(rule of thumb from the dimensions above).

## Expert design rules
1. **Level entrance first.** In Duhok houses the plinth is often 450–600 mm: plan the ramp with the site layout
   (it needs 6–8 m plus landings), or raise the path gradually (≤ 1:20 = no handrails needed).
2. Put one accessible bedroom + accessible bathroom on the **ground floor** of family villas for elderly parents.
3. Corridors 1200–1500 mm, doors 900–1000 mm leaves, lever handles, no thresholds; sliding doors in small rooms.
4. Use contrast (colour/tone) between floor, wall and door frames for people with low vision (typical practice).
5. Stairs for the elderly: risers 150–170 mm, continuous handrails both sides, nosings marked (rule of thumb).
6. Switches 900–1100 mm and sockets ≥ 400 mm above floor are inside the 380–1220 mm reach range.

## Builders and calculators
```json
{"calculator": "ramp_check", "params": {"rise": 600, "slope_ratio": 15, "clear_width": 1200, "available_length": 12000}}
{"calculator": "accessible_route_check", "params": {"corridor_width": 1200, "door_clear_width": 850,
  "turning_space": 1600, "threshold_height": 10, "hardware_height": 1000, "pull_side_depth": 1525}}
{"calculator": "room_check", "params": {"type": "corridor", "length": 8000, "width": 1200}}
```
Geometry: build the ramp slab with `extrude_polygon` (sloped parts with the stairs/ramps builders if available
– see `list_builders category stairs`), check widths with `dimension_chain`, and draw the 1525 mm turning
circle as a reference while planning (`run_ruby`: `g = ents.add_group; g.entities.add_circle(pt(x,y,5), Geom::Vector3d.new(0,0,1), mm(762), 24); g.layer = tag(:reference)`).

## Procedure
1. `ramp_check` with the real rise (plinth + any step at the door) → length, runs, landings.
2. Place the ramp on the site plan (`plot_boundary`, `capture_view top`): straight or switch-back.
3. Check every door on the route (`accessible_route_check`) and the turning circles in the bathroom and bedroom.
4. Build, then `capture_view` and `dimension_chain` key widths for the user.

## Realism checklist
- Handrails as round 32–51 mm (ADA §505.7.1; 40–42 mm typical) stainless or powder-coated steel tubes with returns at the ends.
- Tactile/contrasting strips at the top and bottom of ramps and stairs.
- Anti-slip finish on ramps (brushed concrete, textured stone `stone_limestone`, `paver_concrete`).

## Verify
- Ramp: measured slope ≤ 1:12, each run ≤ 760 mm rise, landings 1525 mm, handrails both sides.
- Bathroom plan: 1525 mm circle fits clear of the door swing and fixtures.
- `capture_view` eye-level at 1.2 m (wheelchair eye height ≈ 1.1–1.2 m, rule of thumb) to judge reach.

## Common mistakes
- Ramps at 1:8 "because there is no space" – use a lift or a switch-back instead.
- Forgetting landings (a 1.5 m rise is NOT one 18 m ramp).
- 800 mm door leaves: the clear opening is only ≈ 720 mm.
- Inward-opening doors in small accessible WCs (the door swing eats the turning space).
- Thresholds and steps at balconies and showers.

## Sources
- 2010 ADA Standards, Chapter 3 Building Blocks (§304, §305, §308) – https://www.access-board.gov/ada/chapter/ch03/
- 2010 ADA Standards, Chapter 4 Accessible Routes (§403, §404, §405) – https://www.access-board.gov/ada/chapter/ch04/
- 2010 ADA Standards, Chapter 5 General Site and Building Elements (§505 handrails) – https://www.access-board.gov/ada/chapter/ch05/
- 2010 ADA Standards, Chapter 6 Plumbing Elements (§603–§609) – https://www.access-board.gov/ada/chapter/ch06/
- U.S. Access Board, Guide to the ADA Standards: Ramps and Curb Ramps – https://www.access-board.gov/files/ada/guides/ramps.pdf
- ISO 21542:2021 Building construction – Accessibility and usability of the built environment – https://www.iso.org/standard/71860.html
- Local: Iraqi / Kurdistan Region accessibility requirements and the Duhok municipality govern.
