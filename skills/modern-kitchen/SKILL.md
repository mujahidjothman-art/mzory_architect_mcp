---
name: modern-kitchen
description: Designing a detailed modern kitchen like an expert kitchen architect - zoning and the NKBA rules, then the modern language - handleless fronts (gola channels or push-to-open), flat slab fronts in matt lacquer, Fenix, oak veneer or ceramic, a tall bank to the ceiling with integrated fridge, ovens and pantry, thin sintered-stone or quartz worktops with mitred edges, undermount sinks and flush hobs, islands with waterfall ends, seating and an island hood or downdraft, open floating shelves, a hidden back (dirty) kitchen for heavy Kurdish cooking, warm task lighting with high colour rendering, ventilation rates, materials palettes and a full worked kitchen with the builders. Uses kitchen_layout, kitchen_run, kitchen_island, kitchen_appliance, floating_shelves, ceiling_hood, kitchen_work_triangle, kitchen_layout_check, lighting_lumen_method and color_scheme. Triggers - modern kitchen, contemporary kitchen, minimalist kitchen, handleless kitchen, gola, island kitchen, kitchen island, sintered stone, tall units, integrated appliances, dirty kitchen, open shelves, island hood, مطبخ مودرن، مطبخ حديث، مطبخ بدون مقابض، جزيرة مطبخ، خزائن طويلة، أجهزة مدمجة، مطبخ خلفي، رفوف مفتوحة، شفاط جزيرة، سنتر ستون.
---
# Modern kitchen in detail (المطبخ المودرن بالتفصيل)

> بالعربية: هذه المهارة تصمم مطبخاً مودرن كما يصممه مهندس مطابخ خبير. تبدأ بتقسيم المناطق وقواعد NKBA،
> ثم تضيف لغة المودرن: واجهات بلا مقابض، وجدار خزائن طويلة حتى السقف بأجهزة مدمجة، وسطح عمل رفيع من الـ
> Sintered Stone، وجزيرة بنهاية شلال مع شفاط جزيرة، ورفوف عائمة، ومطبخ خلفي للطبخ الثقيل. وتغطي الإنارة
> والتهوية والخامات، وفيها مثال مطبخ كامل.

## When to use
- Any modern / contemporary / minimalist kitchen; `kitchen-design` holds the full NKBA rule set and the
  layout-by-room-size table — this skill adds the modern detail and the worked design.

## Engineering standards
| Item | Value / rule | Source |
|---|---|---|
| Work triangle, aisles, landings | legs 1219–2743 mm, aisle ≥ 1067 (1219 two cooks), landings per appliance | NKBA Kitchen Planning Guidelines (see `kitchen-design`) |
| Worktop height | 900 mm (920–950 for tall users); island seating at 900 with 400 mm overhang | typical practice / NKBA G9 |
| Handleless channel (gola) | horizontal channel ≈ 60–70 mm under the worktop and between drawers; vertical channel on tall units | manufacturer systems (typical) |
| Fronts | 18–22 mm; door gap 2–3 mm; tall doors ≤ 2400 mm per leaf (split above) | typical practice (`furniture-joinery`) |
| Worktop | sintered stone / porcelain 12 mm (mitred apron 40–60 mm), quartz 20–30 mm | typical practice / manufacturer data |
| Tall bank | to the ceiling or a 20–50 mm shadow gap below it; oven top ≈ 1400–1500 mm (eye level), microwave ≤ 1372 mm | NKBA G21 (microwave), typical practice |
| Hood above hob | gas 650–750, induction 550–700 mm | manufacturer instructions (typical) |
| Kitchen extract | ≥ 30 l/s (108 m³/h) through a cooker hood, or 60 l/s otherwise (intermittent) | UK Approved Document F 2021, Table 1.1 |
| Island hood | typical practice 600 m³/h or more, ducted outside, with make-up air | typical practice |
| Task light on worktops | ≈ 300–500 lux, 2700–3000 K, CRI ≥ 90 (true food colour) | typical practice; CRI per EN 12464-1:2021 (Ra ≥ 80 general) |

Local rule: gas installation (hose, shut-off valve, ventilation) by a licensed installer; Iraqi / Kurdistan Region
codes take precedence.

## Expert design rules
- **One plane, one line**: plinth line, worktop line, channel line and tall-bank top run unbroken; fronts align with
  the 32 mm grid; appliances fully integrated or in matching black/stainless — never mixed.
- **Tall bank as a wall**: fridge-freezer + oven + combi oven + pantry + broom cupboard in one floor-to-ceiling wall
  of tall units, at the end of a run or on its own wall, never splitting a worktop.
- **Island = workstation + social**: hob or sink on the island (not both crowded), 900–1100 mm deep (seating side
  + 400 overhang), waterfall ends in the worktop stone, 3 pendants or an island hood — not both at the same height.
- **Kurdish family reality**: heavy daily cooking with gas, frying and big pots → plan a **back kitchen**
  (مطبخ خلفي) with a gas range, deep sink and strong extraction behind a pocket or sliding door; the show kitchen
  keeps induction, coffee and prep.
- **Few wall units**: replace upper cabinets with 1–2 floating shelves or a full-height splash in the worktop stone;
  storage moves to drawers (deep pan drawers) and the tall bank.
- **Hidden things**: appliance garage for small appliances, bins in a pull-out under the sink, sockets in the
  splash or pop-up in the island, LED profiles recessed in channels and under shelves.
- **Materials (max 3 + 1)**: e.g. matt white or greige fronts + oak veneer tall bank + white sintered worktop +
  black accent (taps, channels, pendants). Pick colours with `interior-color-design` (`color_scheme`).

## Builders and calculators
Worked kitchen — open-plan 4.8 × 4.2 m, L + island, induction in the island, tall bank on the short wall:

```json
{"tool": "build", "builder": "kitchen_layout",
 "params": {"origin": [0, 0, 0], "room": [4800, 4200], "shape": "l",
            "run_a": ["drawer:600", "sink:800", "dishwasher:600", "drawer:600"],
            "run_b": ["fridge_tower:600", "oven_tower:600", "tall:600", "drawer:600"],
            "island": true, "island_length": 2400, "cooktop_type": "induction", "handle": "handleless",
            "front_material": "mdf_lacquer_white", "carcass_material": "mdf_lacquer_white",
            "counter_material": "quartz_white", "backsplash": "full", "wall_cabinets": false, "hood": "none",
            "appliance_finish": "black", "ceiling_height": 2800, "led_strip": true}}
```

```json
{"tool": "build", "builder": "kitchen_island",
 "params": {"origin": [1200, 2100, 0], "length": 2400, "modules": ["drawer:600", "cooktop:800", "drawer:600", "base:400"],
            "seating": true, "seat_overhang": 400, "waterfall": true, "pendants": false, "counter_material": "marble_carrara",
            "front_material": "oak", "handle": "handleless", "stool_material": "leather_cognac", "ceiling_height": 2800}}
```

```json
{"tool": "build", "builder": "ceiling_hood",
 "params": {"origin": [2400, 2400, 900], "style": "box", "width": 900, "depth": 500, "ceiling_height": 2800,
            "height_above_hob": 650, "cooktop_type": "induction", "finish": "steel_black"}}
```

```json
{"tool": "build", "builder": "floating_shelves",
 "params": {"origin": [600, 0, 0], "length": 1600, "count": 2, "first_height": 1450, "spacing": 380, "thickness": 40,
            "material": "oak", "led": true}}
```

```json
{"tool": "calculate", "calculator": "kitchen_work_triangle",
 "params": {"sink": [1000, 300], "cooktop": [2400, 2400], "fridge": [4500, 300], "aisle_width": 1200, "cooks": 2,
            "island_blocks_leg": false}}
```

```json
{"tool": "calculate", "calculator": "color_scheme",
 "params": {"base": "#B08D6E", "scheme": "analogous", "mood": "calm", "room_light": "normal"}}
```
Result: walls #E4E1DE (LRV ≈ 76), secondary #A09F7F (≈ 34), accent #955153 (≈ 13), ceiling #F3F2F2 (≈ 89) —
warm greige walls, olive-stone secondary for the island fronts, a deep rose accent for stools or a niche.

## Procedure
1. Brief: who cooks, how (heavy gas cooking → back kitchen), appliances list, seating count, storage needs.
2. Zoning and layout (`kitchen-design` table) → `kitchen_layout`; check `kitchen_work_triangle` and
   `kitchen_layout_check`.
3. Modern detail: handleless, tall bank, island with waterfall, splash, shelves, island hood or downdraft.
4. Lighting: downlights 400–600 mm from fronts, under-shelf LEDs, pendants 750 mm above the island
   (`lighting_lumen_method` for lux), all 2700–3000 K.
5. Colour and materials (`interior-color-design`), then `model-quality-control` (door swings, appliance doors
   opening against walls, clearances) and `architectural-photography` (one-point on the island, corner hero).

## Realism checklist
- 2–3 mm gaps between fronts, visible channel shadow, thin worktop edge, undermount sink, flush induction glass.
- Under-shelf and channel LEDs glowing; pendants or hood centred on the island axis.
- Styling: a board, a bowl, one plant — not a cluttered counter.

Finish the kitchen for the render with `styling_props` set `kitchen_counter` (board, fruit bowl, kettle, canisters, plant) and `chair` style `bar_stool` at the island (`photoreal-modeling`).

## Common mistakes
- A hob and a sink both on a 2.4 m island with no landing space.
- Flush ceiling extractor over a gas wok burner (poor capture).
- Handles on some doors and channels on others; stainless and black appliances mixed.
- No back kitchen in a Kurdish family villa: the show kitchen gets used for everything.

## Sources
- NKBA – Kitchen Planning Guidelines with Access Standards – https://nkba.org/
- UK Government – Approved Document F: Ventilation, Volume 1 Dwellings (2021), Table 1.1 – https://www.gov.uk/government/publications/ventilation-approved-document-f
- EN 12464-1:2021 *Light and lighting – Lighting of work places – Indoor work places* (colour rendering)
- Local rule: the gas installer, the electrician and Iraqi / Kurdistan Region codes take precedence.
