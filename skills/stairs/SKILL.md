---
name: stairs
description: Design and build code-compliant, very realistic staircases in SketchUp - straight, L-shaped with a quarter landing, U-shaped dog-leg with a half landing, and spiral stairs. Calculates risers, goings, Blondel 2R+G, flights, landings, headroom, width and handrail height against IRC 2021 R311.7 (homes) and IBC 2021 §1011 (other buildings), then builds the RC waist slab with structural steps, landings, marble/stone treads with nosing and risers, and modern steel, glass or classical turned balustrades with newels. Load it for any stair, step, landing, balustrade or handrail request. Triggers - stair, staircase, steps, landing, riser, tread, handrail, balustrade, spiral stair, درج، سلالم، سلم، درجة، قائمة، نائمة، بسطة، صدفة، درابزين، حاجز، درج حلزوني، درج دائري.
---
# Stairs (الدرج والسلالم)

> بالعربية: هذه المهارة تحسب الدرج حسب الكود (ارتفاع القائمة، عرض النائمة، قاعدة بلونديل 2R+G، البسطات، ارتفاع الرأس،
> عرض الدرج والدرابزين) ثم تبنيه بواقعية: بلاطة خرسانية مائلة مع درجات، بسطات، تكسية رخام بأنف، ودرابزين حديد أو زجاج
> أو كلاسيكي بقوائم مخروطة — مستقيم أو على شكل L أو U أو حلزوني. الكود المحلي والمهندس الإنشائي هما المرجع النهائي.

## When to use
- Any request for a stair, steps between levels, a landing, a balustrade/handrail, or "how many steps do I need?".
- When a slab opening for a stair must be sized (headroom).
- Before finishing floors: stair treads use the same stone as the floor in classical Iraqi villas.

## Engineering standards

| Rule | Residential (IRC 2021) | Other buildings (IBC 2021) | Source |
|---|---|---|---|
| Max riser | 196 mm (7¾ in) | 178 mm (7 in); min 102 mm (4 in) | IRC R311.7.5.1 / IBC §1011.5.2 |
| Min tread (going), nosing to nosing | 254 mm (10 in) | 279 mm (11 in) | IRC R311.7.5.2 / IBC §1011.5.2 |
| Variation within a flight | ≤ 9.5 mm (⅜ in) | ≤ 9.5 mm | IRC R311.7.5.1–.2 / IBC §1011.5.4 |
| Nosing projection | 19–32 mm (¾–1¼ in); not required if tread ≥ 279 mm | — | IRC R311.7.5.3 |
| Min clear width | 914 mm (36 in) | 1118 mm (44 in); 914 mm if occupant load < 50 | IRC R311.7.1 / IBC §1011.2 |
| Min headroom | 2032 mm (6 ft 8 in) | 2032 mm (80 in) | IRC R311.7.2 / IBC §1011.3 |
| Max rise of one flight | 3835 mm (151 in) | 3658 mm (12 ft) | IRC R311.7.3 / IBC §1011.8 |
| Landing depth (straight run) | ≥ width, need not exceed 914 mm | ≥ width, need not exceed 1219 mm (48 in) | IRC R311.7.6 / IBC §1011.6 |
| Handrail height above nosing line | 864–965 mm (34–38 in) | 864–965 mm | IRC R311.7.8.1 / IBC §1014.2 |
| Guard height | 914 mm (36 in); 864 mm on open stair sides | 1067 mm (42 in) | IRC R312.1.2 / IBC §1015.3 |
| Guard openings | 4 in (102 mm) sphere; 4⅜ in (111 mm) on open stair sides | 4 in up to 34 in high | IRC R312.1.3 / IBC §1015.4 |
| Spiral stair | width ≥ 660 mm (26 in), riser ≤ 241 mm (9½ in), tread ≥ 171 mm (6¾ in) at 305 mm from the narrow edge, headroom ≥ 1982 mm (6 ft 6 in) | not a general egress stair | IRC R311.7.10.1 |
| Comfort (Blondel) | 2R + G = 600–650 mm (≈ 630 ideal) | same | Blondel's rule, Neufert *Architects' Data* 4th ed. – rule of thumb |
| Comfortable dims | riser 150–175, going 280–300 mm, pitch ≤ 35–38° | | typical practice |
| Waist slab | ≈ horizontal span / 25, ≥ 150 mm | | rule of thumb (engineer designs) |

The US model codes are used as a well-documented reference; Iraqi/KRG building regulations and the structural
engineer govern where they differ.

## Expert design rules
- **Start from the floor-to-floor height (FFL to FFL), never the slab-to-slab.** Number of risers n = round(H / 170);
  riser = H/n exactly; treads per flight = risers − 1 (the top riser lands on the floor/landing).
- **Blondel first, then code.** A 165–175 mm riser with a 280–300 mm going feels right; 2R+G outside 600–650 means
  tiring (too steep) or tripping (too shallow).
- **Split long flights** with a landing; ≤ 16 risers per flight is a good rule; codes cap the rise (3835/3658 mm).
- **Dog-leg (U) stairs** are the norm in Iraqi houses: two flights of ~9–10 risers + a half landing, width
  1000–1200 mm, well gap 100–200 mm for the balustrade. L-stairs suit corner stair halls.
- **Headroom drives the slab opening**: the builder's note gives the minimum distance back from the top riser where
  the upper slab must be cut away (2032 mm + 200 mm slab).
- **Finishes change levels:** treads (marble 30 mm) and risers (20 mm) sit on the RC steps; the first and last
  risers must equal the others once the floor finishes are in – that is why levels are FFL to FFL.
- **Balustrade:** inside (well) side always; outside side only if not against a wall (then add a wall handrail).
  Classical villas: turned balusters 2–3 per tread, walnut moulded rail, newel posts at the ends and landings.
  Modern: 16 mm square steel bars at ≤ 115 mm centres or 12 mm toughened laminated glass side-fixed with standoffs.
- **Spiral stairs** only as secondary stairs (roof access) – 1600–2000 mm diameter for comfort.

## Builders and calculators

```json
{"tool": "calculate", "calculator": "stair_design",
 "params": {"floor_to_floor": 3200, "building_type": "residential", "layout": "u_shaped",
            "width": 1100, "available_run": 3000, "headroom": 2200, "handrail_height": 900}}
```
Returns `risers`, `riser`, `going`, `risers_per_flight`, `run_per_flight`, `blondel`, `pitch_deg`, `waist_thickness`
and a `checks` list (each with `ok` and its code section). `risers` / `going` force values and re-check them.

### `staircase`
```json
{"tool": "build", "builder": "staircase",
 "params": {"origin": [6000, 4200, 0], "rotation": 0, "layout": "u_shaped", "turn": "left",
            "floor_to_floor": 3200, "width": 1100, "building_type": "residential",
            "risers": 0, "going": 0, "first_flight_risers": 0, "landing_depth": 0, "well_gap": 150,
            "structure_material": "concrete", "finish": "marble_beige",
            "tread_thickness": 30, "riser_thickness": 20, "nosing": 25,
            "balustrade": "classical", "handrail_side": "inside", "handrail_height": 900,
            "rail_material": "walnut", "baluster_material": "marble_carrara", "mark": "ST1"}}
```
- `origin` = face of the FIRST riser at the RIGHT-hand edge of flight 1 (looking up the stair), z = lower FFL;
  `rotation` = direction of travel of flight 1 (0 = +X, 90 = +Y).
- `layout`: `straight` (auto landing if the rise is too high), `l_shaped`, `u_shaped`; `turn`: `left` / `right`.
- `finish`: any stone/tile/wood key (`marble_beige`, `marble_carrara`, `granite_black`, `terrazzo`, `oak`) or `none`.
- `balustrade`: `none`, `modern_bars`, `modern_glass`, `classical`; `handrail_side`: `inside`, `outside`, `both`,
  `left`, `right`, `none`.
- Returns the full design, the checks and the baluster count; warnings list every failed check.

### `spiral_staircase`
```json
{"tool": "build", "builder": "spiral_staircase",
 "params": {"origin": [1200, 1200, 3200], "floor_to_floor": 2900, "diameter": 1800,
            "column_diameter": 140, "direction": "ccw", "start_angle": 0, "tread_material": "oak"}}
```

### Worked example – Duhok villa, FFL 0.00 → +3.20, U-shaped
| Step | Value |
|---|---|
| Risers | n = round(3200/170) = 19 → riser = 3200/19 = **168.4 mm** (≤ 196 IRC) |
| Going | 630 − 2 × 168.4 = 293 → **295 mm** (≥ 254) |
| Blondel | 2 × 168.4 + 295 = **631.8 mm** (600–650 ✓) |
| Flights | 10 + 9 risers → treads 9 + 8 |
| Run of flight 1 | 9 × 295 = **2655 mm**; landing 1100 → stair hall length ≈ 3.8 m |
| Stair hall width | 2 × 1100 + 150 gap = **2350 mm** (+ plaster) |
| Pitch | atan(168.4/295) = **29.7°** |
| Waist | (2655 + 1100)/25 = 150.2 → rounded up to **160 mm** (builder default) |

### Balustrade styles at a glance
| Style | Balusters | Rail | Newel | Fits |
|---|---|---|---|---|
| `classical` | turned vase balusters (painted wood or marble), 2–3 per tread | walnut moulded rail | 150 × 150 post, cap + ball finial | classical villas, marble stairs |
| `modern_bars` | 16 × 16 black steel bars ≤ 115 mm centres | oak 50 × 40 | 50 × 50 steel | modern houses, terrazzo/porcelain |
| `modern_glass` | 12 mm toughened laminated glass, side-fixed on standoffs | Ø50 stainless cap rail | none | contemporary, open stair halls |

### Reading the `checks`
Each check is `{rule, value, limit, ok, source}`; any `ok: false` also appears in the builder `warnings`.
Fix in this order: riser → going → width → flight rise (add a landing) → headroom (enlarge the slab opening) →
Blondel (comfort). Never "fix" a failed riser by changing `floor_to_floor`.

## Procedure
1. Get FFL to FFL, the stair hall size (available run and width), building type, the style (classical/modern).
2. `calculate stair_design`; adjust `width`, `available_run` or `risers` until every check is `ok`; tell the user
   risers × riser = total rise and the 2R+G value.
3. `build staircase` at the stair hall; for U-stairs the plan footprint is (run + landing) × (2 × width + gap).
4. Read the headroom note and cut the upper slab opening (`slab` with `openings`), or check an existing one.
5. Hide the upper slab, `capture_view` from `iso`, then an `eye_level` view at the bottom of the stair.
6. Report: risers/treads, dimensions, checks with sources, slab-opening size, materials.

## Realism checklist
- Every step: stone tread with 25 mm projecting pencil-round nosing over a 20 mm stone riser – never a bare box.
- RC flight with a continuous sloping soffit (plaster colour if the soffit is plastered) and a thick landing slab.
- Equal risers top to bottom; landing finish flush with the floor finish.
- Balustrade continuous with newels at the start, landings and the top; balusters spaced so a 100 mm sphere can't pass.
- Classical: turned balusters with square blocks, moulded walnut rail, newel cap and finial. Modern: black steel bars
  with an oak rail, or frameless glass with stainless cap rail and standoffs.
- Tag `A04-Stairs`; one group per staircase with sub-groups per flight, landing and balustrade.

## Verify
- `capture_view` from `iso` and from `front`/`left` (side elevation shows the sawtooth and the sloping soffit).
- `list_entities {"tag": "A04-Stairs"}` → bounds height = floor_to_floor (top landing/floor) and footprint.
- Check the builder `warnings` (riser, going, width, headroom, flight rise) and the slab-opening note.
- Walk it: `set_camera` at eye height 1600 mm on the bottom step looking up – no head strike at the slab edge.

## Common mistakes
- Counting treads = risers (there is always one tread fewer per flight).
- Using slab-to-slab height, then the finishes make the first or last riser different (a trip hazard and a code fail).
- Riser 200+ mm or going < 250 mm to "fit the space" – redesign as L/U instead.
- Forgetting the slab opening or making it too short → headroom < 2032 mm.
- Balusters too far apart (children can pass) or handrail outside 864–965 mm.
- Spiral stairs as the main stair of a house.

## Sources
- IRC 2021, Chapter 3, R311.7 Stairways and R312 Guards – https://codes.iccsafe.org/content/IRC2021P1/chapter-3-building-planning
  (values cross-checked with the Montana DLI 2021 IRC Means of Egress training slides –
  https://bsd.dli.mt.gov/_docs/Training/2021-IRC-Means-of-Egress-Thursday-AM.pdf)
- IBC 2021, Chapter 10, §1011 Stairways, §1014 Handrails, §1015 Guards –
  https://codes.iccsafe.org/content/IBC2021P1/chapter-10-means-of-egress
- Blondel's rule (2R + G ≈ 600–650 mm): Neufert, *Architects' Data*, 4th ed. – rule of thumb.
- Waist thickness and comfortable dimensions: typical practice; the structural engineer designs the flight.
- Local Iraqi/KRG regulations govern where they differ.
