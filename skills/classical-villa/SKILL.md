---
name: classical-villa
description: Designing and building a complete classical / neoclassical villa in detail, exterior AND interior, as in Duhok and Erbil - symmetric massing and axes, a rusticated stone base, an Ionic or Corinthian portico with pediment, quoins, string course and full cornice, window surrounds with alternating pediments, a crowning balustrade, arched loggias; inside, a double-height entrance hall with a grand stair and chandelier, a Palladian-proportioned salon/majlis with a coffered ceiling, crown cornice, boiserie, wainscoting and a marble fireplace, a dining room with medallion and chandelier, and classical bedrooms - with the room heights from Palladio's means and the trim sizes from the room height. Uses colonnade, quoins, window_surround, window_pediment, cornice_band, balustrade, arch, stone_cladding, palladian_room, interior_trim_proportions, coffered_ceiling, crown_moulding, wainscoting, wall_panelling, fireplace_mantel, ceiling_medallion, chandelier, staircase, floor_finish and door. Triggers - classical villa, neoclassical villa, classic house, palace, European villa, classic interior, classic majlis, salon, fireplace, boiserie, grand staircase, فيلا كلاسيك، فيلا كلاسيكية، نيو كلاسيك، قصر، ديكور كلاسيك، مجلس كلاسيك، صالون، مدفأة، بانوهات، درج رئيسي، ثريا.
---
# Classical villa in detail - exterior and interior (الفيلا الكلاسيكية بالتفصيل)

> بالعربية: تبني هذه المهارة فيلا كلاسيكية كاملة من الخارج والداخل. في الخارج: كتلة متناظرة، وقاعدة حجرية
> بارزة، ورواق بأعمدة أيونية أو كورنثية مع جملون، وأحجار زوايا، وكورنيش كامل، وإطارات شبابيك بجملونات
> متناوبة، ودرابزين يتوّج السطح. وفي الداخل: مدخل بارتفاع طابقين مع درج رئيسي وثريا، وصالون أو مجلس
> بنسب بالاديو، وسقف كيسون وكرانيش وبانوهات، ومدفأة رخام، وغرفة طعام، وغرف نوم كلاسيكية.

## When to use
- The user wants a classical, neoclassical, "European", palace-style villa, or a classical interior/majlis.
- This skill **orchestrates** the detailed skills: `classical-architecture` (orders and facade elements),
  `mouldings-and-trim` (interior trim), `gypsum-ceilings`, `interior-design`, `stairs`, `lighting-design`.

## Engineering standards
| Item | Value / rule | Source |
|---|---|---|
| Orders and proportions | column height, entablature, intercolumniation by module (Tuscan 7 D … Corinthian 10 D) | Vignola via `classical-architecture` (`classical_order_proportions`) |
| Pediment pitch | ≈ 12.5° (tympanum = 1/9 of the cornice length) | Vitruvius III.5.12 |
| Room plan shapes | square, 1:√2, 1:1⅓, 1:1½, 1:1⅔, 1:2 (and circle) | Palladio, *Four Books*, I.21 (`palladian_room`) |
| Principal room height | flat ceiling = width; vaulted/coved = arithmetic, geometric or harmonic mean of L and W | Palladio, *Four Books*, I.23 (`palladian_room`) |
| Cornice, dado, skirting, casings | from the ceiling height (crown ≈ 1/14–1/17 of the height) | `interior_trim_proportions` (mouldings-and-trim skill) |
| Balustrade | height ≥ 1000 mm with child-safe spacing where people stand | `balustrade_layout`; IRC 2021 §R312 |
| Fireplace hearth (wood-burning) | ≥ 406 mm in front of the opening, 203 mm each side; no combustible trim within 152 mm | IRC 2021 §R1001.10–R1001.11 |
| Grand stair | riser 150–165 mm, going 300–320 mm, width ≥ 1400 mm in the hall | comfortable classical practice within IRC §R311.7 (`stairs`) |

## Expert design rules — exterior
- **Symmetry and axes**: one main axis through the gate, the portico, the entrance door, the hall and the stair.
  Windows stacked on vertical axes; the same number of bays on each side of the centre.
- **Tripartite facade**: a rusticated or ashlar **base** (plinth to the first string course), a smooth **body**,
  and a **crown** (full cornice + balustrade or attic). Heights roughly 1 : 3 : 1 with the base the heaviest.
- **One order per facade**, in true proportion: Ionic for most villas, Corinthian only for a grand two-storey
  portico; pilasters repeat the order on the corners or between bays.
- **Hierarchy of windows**: the principal floor gets pediments (alternate triangular and segmental), the
  ground floor plain or eared surrounds, the attic small square windows; keystones only on arches.
- **Materials**: limestone or travertine in two tones at most (base darker), cream render, white or ivory trims,
  wrought-iron or stone balustrades, dark-green or walnut doors. No dark aluminium, no big frameless glass.
- **Entrance**: stylobate of 3–5 steps the full width of the portico, a double door 1.6–2.0 m wide under a
  transom, lanterns on both sides, a symmetrical garden with clipped hedges and a central fountain.

## Expert design rules — interior
- **Entrance hall**: double height, a marble floor with a border and a central medallion, the grand stair on the
  axis (or a pair of stairs), a chandelier hung on the axis, niches with sculptures, a gallery balustrade above.
- **Salon / majlis**: Palladian plan shape, height from the means (or a coffered ceiling to give it), the
  fireplace or a central feature on the main wall's axis, boiserie panels in odd numbers centred on that axis,
  a crown cornice sized to the height, dado and skirting, symmetrical furniture groups, silk/velvet curtains high
  and full-length.
- **Dining**: table centred under the medallion and the chandelier; a sideboard on the axis wall; wainscoting.
- **Bedrooms**: tray or coffered ceiling, an upholstered panelled headboard wall, symmetrical nightstands and lamps.
- **Doors**: panelled (6-panel or 4-panel), 2.4–2.7 m high on the principal floor, casings with plinth blocks and
  a cornice head on the main rooms.
- **Palette**: ivory, cream, warm grey; beige/Carrara/Nero marble; brass or gilt accents; walnut; velvet in deep
  green, blue or burgundy as the single accent colour.

## Builders and calculators
Worked villa: 2 storeys, 16 × 12 m main block, floor-to-floor 3680 mm (`storey_height`), stone plinth 450 mm.

**Exterior**
```json
{"tool": "calculate", "calculator": "colonnade_layout",
 "params": {"length": 9000, "order": "ionic", "lower_diameter": 500, "intercolumniation": "eustyle"}}
```

```json
{"tool": "build", "builder": "colonnade",
 "params": {"order": "ionic", "diameter": 500, "origin": [3500, -3000, 450], "count": 4, "intercolumniation": "eustyle",
            "pediment": true, "stylobate_steps": 3, "material": "stone_limestone"}}
```

```json
{"tool": "build", "builder": "stone_cladding",
 "params": {"origin": [0, 0, 0], "length": 16000, "height": 1200, "pattern": "ashlar", "material": "stone_travertine",
            "name": "Rusticated base"}}
```

```json
{"tool": "build", "builder": "quoins", "params": {"origin": [0, 0, 0], "height": 7400, "material": "stone_limestone"}}
```

```json
{"tool": "build", "builder": "cornice_band",
 "params": {"path": [[0, 0], [16000, 0], [16000, 12000], [0, 12000]], "closed": true, "z": 3650,
            "profile": "string_course", "name": "String course"}}
```

```json
{"tool": "build", "builder": "cornice_band",
 "params": {"path": [[0, 0], [16000, 0], [16000, 12000], [0, 12000]], "closed": true, "z": 7000,
            "profile": "cornice", "dentils": true, "name": "Main cornice"}}
```

```json
{"tool": "build", "builder": "window_surround",
 "params": {"origin": [1500, 0, 4500], "width": 1200, "height": 2200, "style": "eared", "head": "pediment", "sill": true}}
```

```json
{"tool": "build", "builder": "balustrade",
 "params": {"path": [[0, 0], [16000, 0]], "z": 7400, "height": 1000, "style": "vase"}}
```

```json
{"tool": "build", "builder": "arch",
 "params": {"origin": [12000, 0, 450], "span": 1800, "spring_height": 2600, "type": "semicircular", "keystone": true}}
```

**Interior** — salon 7.2 × 4.8 m, double height available 6.6 m:
```json
{"tool": "calculate", "calculator": "palladian_room", "params": {"length": 7200, "width": 4800, "available_height": 6600}}
```
Result: ratio 1.5 = Palladio's **1 : 1½** exactly; heights: flat 4800, harmonic **5760**, geometric 5879,
arithmetic 6000 — all fit in 6.6 m. Use 5760 (harmonic) for a coffered salon.

```json
{"tool": "calculate", "calculator": "interior_trim_proportions", "params": {"ceiling_height": 5760, "opening_width": 1600}}
```

```json
{"tool": "build", "builder": "coffered_ceiling",
 "params": {"origin": [0, 0, 0], "size": [7200, 4800], "ceiling_height": 5760, "bay": 1200, "beam_depth": 220, "beam_width": 220}}
```

```json
{"tool": "build", "builder": "crown_moulding",
 "params": {"length": 7200, "width": 4800, "ceiling_height": 5760, "style": "dentil"}}
```

```json
{"tool": "build", "builder": "wainscoting",
 "params": {"origin": [0, 0, 0], "length": 7200, "height": 1000, "panel_style": "raised"}}
```

```json
{"tool": "build", "builder": "wall_panelling",
 "params": {"origin": [0, 4800, 0], "length": 7200, "height": 4200, "style": "boiserie", "chair_rail": 1000,
            "material": "wood_painted_white", "accent_material": "gold_leaf"}}
```

```json
{"tool": "build", "builder": "fireplace_mantel",
 "params": {"origin": [3600, 4800, 0], "style": "pilaster", "opening_width": 1000, "opening_height": 800,
            "mantel_height": 1300, "firebox": "electric", "overmantel_mirror": true}}
```

```json
{"tool": "build", "builder": "chandelier",
 "params": {"origin": [3600, 2400, 0], "ceiling_height": 5760, "room_length": 7200, "room_width": 4800, "tiers": 3,
            "crystals": true}}
```

```json
{"tool": "build", "builder": "floor_finish",
 "params": {"points": [[0, 0], [7200, 0], [7200, 4800], [0, 4800]], "material": "marble_beige", "tile_size": [800, 800],
            "pattern": "diagonal", "border_width": 300, "border_material": "marble_nero"}}
```

```json
{"tool": "build", "builder": "staircase",
 "params": {"origin": [5000, 8000, 0], "layout": "u_shaped", "floor_to_floor": 3680, "width": 1400,
            "balustrade": "classical", "finish": "marble_beige"}}
```

```json
{"tool": "build", "builder": "door",
 "params": {"origin": [7000, 0, 0], "type": "double", "leaf_style": "panel6", "width": 1800, "height": 2700,
            "wall_thickness": 300, "leaf_material": "walnut", "hardware_material": "brass_brushed"}}
```

## Procedure
1. Brief, plot, program; draw the **axes** first (`grid_lines`) and keep every element on them.
2. Massing with the tripartite heights; `storey_height`; structure.
3. Exterior: base cladding → walls and openings on axes → portico (`colonnade_layout` then `colonnade`) →
   quoins → string course → window surrounds/pediments → main cornice → balustrade → gate and garden.
4. Interior, principal rooms first: `palladian_room` → ceiling (coffered/tray) → `interior_trim_proportions` →
   crown, wainscoting, boiserie, door casings → fireplace / focal wall → floor with border → lighting.
5. Hall and stair: grand stair on the axis with a classical balustrade, chandelier, niches.
6. `model-quality-control`, then `architectural-photography` (frontal one-point for the symmetric facade, 3/4 at
   raking sun, salon one-point on the fireplace axis).

## Realism checklist
- Every moulding has depth and a shadow; capitals and dentils read at eye level; no flat "painted" ornament.
- Two stone tones at most; trims slightly warmer than the walls; gilt only as an accent.
- Symmetry checked in plan and elevation (`capture_view` top and front, parallel projection).

## Common mistakes
- Columns too thin or too short for their order; pediments at roof pitch (30–45°).
- Ornament everywhere: pediments on every window, gold on every surface.
- A 3.0 m salon with a 6-panel boiserie and a giant cornice: trim sized for another room.
- Modern frameless glass and dark aluminium in a classical facade.

## Sources
- Andrea Palladio, *The Four Books of Architecture* (1570), Book I ch. 21 & 23 – Isaac Ware transl., Dover
- Giacomo Barozzi da Vignola, *Canon of the Five Orders of Architecture* (1562) – see `classical-architecture`
- Vitruvius, *Ten Books on Architecture*, Book III (pediments)
- Edith Wharton & Ogden Codman Jr., *The Decoration of Houses* (1897) – https://www.gutenberg.org/ebooks/40367
- ICC – IRC 2021 Chapter 10 (§R1001 masonry fireplaces) – https://codes.iccsafe.org/content/IRC2021P1/chapter-10-chimneys-and-fireplaces
- Local rule: Iraqi / Kurdistan Region codes, the structural engineer and Duhok municipality take precedence.
