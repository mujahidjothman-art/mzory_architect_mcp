---
name: lighting-design
description: Lighting design by the room's size - lux targets per room, the lumen method (room index, utilisation and maintenance factors) to get the number and spacing of downlights, then real luminaires in SketchUp - recessed downlights, a full ceiling layout, pendants over islands and tables, chandeliers sized to the room, wall sconces, LED cove strips, floor lamps, garden bollards and lantern posts. Load it whenever the user asks how many lights a room needs, where to put them, or wants lighting modelled or rendered. Triggers - lighting, lights, lux, lumen, downlight, spot, pendant, chandelier, sconce, LED strip, cove light, lighting layout, إنارة، توزيع الإنارة، إضاءة، سبوت، لوكس، لومن، نجفة، ثريا، معلقة، إضاءة مخفية، شريط ليد، أبليك، إنارة الحديقة. Also: Design DNA from reference images (lighting / Design DNA).
---
# Lighting design (توزيع الإنارة حسب مساحة الغرفة)

> بالعربية: تحديد شدة الإضاءة المطلوبة (لوكس) لكل نوع غرفة، ثم حساب عدد السبوتات وتباعدها بطريقة
> اللومن (معامل الغرفة، معامل الاستخدام، معامل الصيانة)، ثم رسم وحدات إنارة حقيقية: سبوتات، معلقات،
> ثريات بحجم يناسب الغرفة، أبليكات، إضاءة مخفية في الجبس، وإنارة الحديقة.

## When to use
- "How many spots does this room need?" / "وزّع الإنارة في الصالة" – always calculate before drawing.
- Placing downlights in a gypsum ceiling, pendants over an island or dining table, a chandelier in a
  reception (diwan/majlis), cove LED in a tray ceiling, sconces beside a mirror or bed.
- Exterior: entrance, garden path and pool lighting.

## Engineering standards
Dwellings are outside the scope of EN 12464-1, so residential lux values are **typical design values**
taken from the SLL/IES ranges; office, stair, corridor and car-park values are EN 12464-1 workplace values
used as an upper bound. The calculator labels every value with its basis.

| Space | Design lux (range) | Work plane | Basis |
|---|---|---|---|
| Living | 150 (100–300) | 750 mm | typical residential design value (SLL / IES RP-11 ranges) |
| Reception / majlis | 200 (150–300) | 750 mm | typical design value |
| Bedroom | 100 (50–150), bedside reading 300 task | 750 mm | typical residential design value |
| Kitchen general / worktop task | 300 / 500 | 900 mm | typical (worktop from under-cabinet light) |
| Bathroom general / mirror (vertical, at face) | 150 / 400 | 750 / 1600 mm | typical design values |
| Dining (on table) | 200 (150–300) | 750 mm | typical design value |
| Corridor / stairs | 100 / 150 | floor | EN 12464-1 circulation areas / stairs |
| Home office | 500 | 750 mm | EN 12464-1 writing, reading, data processing |
| Garage | 75 | floor | EN 12464-1 parking areas |
| Exterior entrance | 30 (20–50) | ground | typical residential value (EN 12464-2 is the outdoor standard) |

| Rule | Value | Source |
|---|---|---|
| Number of luminaires | N = E × A / (Φ × UF × MF) | lumen method – SLL Code for Lighting |
| Room index | K = L × W / (Hm × (L + W)), Hm = luminaire to work plane | lumen method – SLL Code for Lighting |
| Maintenance factor (clean domestic LED) | 0.8 | typical design value |
| Spacing-to-height ratio of a wide-beam downlight | ≤ 1.0–1.5 | manufacturer photometric data (typical) |
| First row from the wall | ½ of the spacing | lumen-method layout practice |
| Utilisation factor table | representative values for a recessed LED downlight, reflectances 0.7/0.5/0.2 | typical – replace with the maker's UF table |
| Colour temperature | 2700–3000 K living/bed, 3000–4000 K kitchen/bath/office; CRI ≥ 90 at home | typical practice |
| Chandelier diameter | ≈ 83 mm per metre of (room L + W); height ≈ 230 mm per metre of ceiling | designer rule of thumb |
| Chandelier / pendant over a table | bottom 760–860 mm above the top; ≥ 300 mm narrower than the table | rule of thumb |
| Walk-under clearance | ≥ 2100 mm to the bottom of any fitting not over furniture | rule of thumb |
| Bathroom luminaires | IP-rated in zones 0–2 (IP44 typical in zone 2) | IEC 60364-7-701 |

Local Iraqi / Kurdistan Region electrical rules and the luminaire manufacturer's data govern; for a final
design export the room to DIALux or Relux with the real photometric (LDT/IES) files.

## Expert design rules
- **Layer the light**: general (downlights), task (under-cabinet, mirror, reading), accent (cove LED,
  wall washers on art or stone), decorative (chandelier, pendant, sconce). A room lit only by a grid of
  spots looks like an office.
- **Calculate the grid, then adjust it to the architecture**: align rows with the room's axis, the gypsum
  bulkhead and the furniture, not with the slab. Keep spots ≥ 300 mm from cornices and curtain pockets.
- **Over the island**: 2–3 pendants, 700–800 mm apart, bottom 750–850 mm above the worktop.
- **Majlis / reception**: one chandelier on the room's centre or two on the long axis, plus a cove in the
  tray ceiling and wall sconces at 1650–1800 mm; dimmable.
- **Bedroom**: no downlight directly over the pillow; reading lights or sconces each side of the bed.
- **Warm and dimmable** in living spaces (2700–3000 K). Never mix colour temperatures in one ceiling.
- **Garden**: low-glare bollards along paths every 3–4 m, lantern posts at gates and steps, up-lights on
  olive and palm trunks; light the steps, not the eyes.

## Builders and calculators
All sizes mm; `origin` is the room's south-west inner corner unless the builder says otherwise.

### Targets and the lumen method (always first)
```json
{"tool": "calculate", "calculator": "lighting_targets", "params": {"room_type": "all"}}
```
```json
{"tool": "calculate", "calculator": "lighting_lumen_method",
 "params": {"length": 5000, "width": 4000, "ceiling_height": 2800, "room_type": "living",
            "luminaire_lumens": 800, "luminaire_watts": 9, "reflectance": "light"}}
```
Worked example (this exact call): area 20 m², Hm 2.05 m, K 1.08, UF 0.54, MF 0.8 → N = 8.73 → **9 spots
in 3 × 3**, spacing 1667 × 1333 mm, first row 833 / 667 mm from the walls, 155 lx achieved, 81 W
(4.05 W/m²). A 4.0 × 3.5 m bedroom gives 6 spots (2 × 3); a 3.6 × 3.0 m kitchen with a 2700 ceiling
needs 12 × 800 lm (or 6 × 1600 lm) for 300 lx.
```json
{"tool": "calculate", "calculator": "chandelier_size",
 "params": {"room_length": 5000, "room_width": 4500, "ceiling_height": 3200, "over_table": false}}
```
→ diameter ≈ 790 mm, height ≈ 740 mm, bottom at 2150 mm (walk-under OK).

### Build the lighting
```json
{"tool": "build", "builder": "lighting_layout",
 "params": {"origin": [0, 0, 0], "length": 5000, "width": 4000, "ceiling_height": 2800,
            "room_type": "living", "luminaire_lumens": 800, "luminaire_watts": 9}}
```
Runs the lumen method and places the whole grid of downlights in the ceiling (each one a component with a
glowing lens on the `lighting` tag). Use `target_lux` to override the table value.
```json
{"tool": "build", "builder": "downlight", "params": {"origin": [1200, 900, 2800], "diameter": 90}}
```
```json
{"tool": "build", "builder": "pendant",
 "params": {"origin": [1800, 1500, 0], "ceiling_height": 2800, "bottom_height": 1700,
            "shade": "dome", "diameter": 350, "finish": "brass_brushed"}}
```
```json
{"tool": "build", "builder": "chandelier",
 "params": {"origin": [2500, 2250, 0], "ceiling_height": 3200, "room_length": 5000, "room_width": 4500,
            "tiers": 2, "arms": 8, "crystals": true}}
```
`diameter: 0` sizes it from the room by the rule above; `over_table: true` hangs it for a dining table.
```json
{"tool": "build", "builder": "wall_sconce",
 "params": {"origin": [1500, 0, 0], "mount_height": 1700, "style": "candle", "arms": 2, "rotation": 0}}
```
```json
{"tool": "build", "builder": "led_strip",
 "params": {"path": [[150, 150, 2650], [4850, 150, 2650], [4850, 3850, 2650], [150, 3850, 2650]],
            "facing": "up", "lumens_per_m": 1000, "warm": true}}
```
Run the cove strip inside the pocket of a `gypsum_ceiling` (gypsum-ceilings skill), facing up.
```json
{"tool": "build", "builder": "floor_lamp", "params": {"origin": [300, 3600, 0], "height": 1600}}
```
```json
{"tool": "build", "builder": "outdoor_bollard", "params": {"origin": [0, 0, 0], "height": 800, "style": "modern"}}
```
```json
{"tool": "build", "builder": "garden_lantern_post", "params": {"origin": [0, 0, 0], "height": 2600}}
```

## Procedure
1. Read the room's inner size and ceiling height (`get_entity` on the room or the user's plan); a gypsum
   drop ceiling lowers the mounting height – use its underside, not the slab.
2. `lighting_targets` for the room type; agree the lux and colour temperature with the user if unusual.
3. `lighting_lumen_method` → number, grid and wattage. If the spacing ratio check fails, use more,
   smaller fittings; if over-lighting > 1.5 × target, use lower lumens.
4. `lighting_layout` for the general light, then add task and decorative layers (pendants, chandelier,
   sconces, cove LED) and the switches (electrical-plumbing-points skill).
5. Exterior: bollards along paths, lantern posts at the gate and steps (site-and-landscape skill).
6. `set_shadows` off, `view_preset` top for the reflected ceiling plan; `capture_view` interior perspective.

## Realism checklist
- Downlights sit flush in the gypsum with a thin white or black trim; no floating discs.
- Light-emitting faces use `light_emitter` / `light_warm_glow` so renderers (V-Ray, Enscape, D5) pick
  them up as emissive; cove strips hidden behind the gypsum lip.
- Pendant cords truly vertical, canopy on the ceiling; chandelier arms symmetrical with crystals.
- One colour temperature per space; brass or black finishes repeated from the hardware.

## Verify
- `calculate` result: `achieved_lux` ≥ target, SHR check ok, power density sensible (3–6 W/m² living,
  8–12 W/m² kitchen).
- Top view: first row half a spacing from each wall; grid centred on the room or on the ceiling feature.
- Section view: pendant/chandelier bottom heights as calculated; nothing below 2100 mm in a walkway.

## Common mistakes
- Counting spots by eye ("one per square metre") – usually far too many and glaring.
- Measuring the mounting height from the slab when a gypsum ceiling is 300 mm lower.
- A spot over the bed pillow, the TV screen or the mirror front (shadows on the face – use side light).
- Chandelier too small for a 6 m majlis, or hung so low people hit it.
- Cove LED visible from the room (lip too low) or 6500 K "cool daylight" strips in a living room.

## Design DNA: lighting taken from reference images
**When:** the user shows a reference image or names a style ("light it like this majlis", "صالة بطراز المشروع X")
and you must reproduce its lighting with real numbers. Read the project's `analysis/<project>/design_dna.json` (shared patterns) and the style file `styles/<style_key>.json` first; open the per-image `analysis/<project>/<image>.json` for exact values.

**Honesty rule (mandatory).** Every value taken from a reference image is tagged **[visible]**, **[inferred]** (give the evidence) or **[assumed]** (give the standard). Sizes read from an image carry ±15-20 % unless the user gave a real dimension, which always wins. Never present an assumption as a fact; say it to the user.

**Rules**
1. Read the four layers in the image and keep all four: general (cove, linear slots, downlights), task (lamps,
   under-cabinet LED, pendants over worktops), accent (grazing on reliefs and slats, niche LED, backlit stone),
   decorative (chandelier / pendant). In the 25 interior references: general + accent in 25/25, decorative in 21/25,
   task lamps in living rooms only 3/14.
2. Target illuminance from `lighting_targets`: 200 lx living / majlis (range 150-300), 300 lx kitchen general,
   500 lx on the worktop. EN 12464-1:2021 is for workplaces: in homes these are design values, say so.
3. Compute the general light with the lumen method N = E·A / (φ·UF·MF) (`lighting_lumen_method`) on the real room.
   The result is a downlight count; convert it to the scheme of the image instead of filling the ceiling:
   - linear slots / magnetic-track modules count like downlights (direct light, same UF);
   - a cove is indirect: use UF ≈ 0.20 (representative; confirm with photometry) - it adds atmosphere, little lux.
   Worked example (l07 majlis, 9 × 6 m, H 4.0 m): required 28,300 lm (K 1.11, UF 0.477, MF 0.8). Two tracks of
   12 × 900 lm = 21,600 lm → 152 lx; cove 22 m × 800 lm/m × UF 0.20 → 52 lx; total ≈ 204 lx ✓.
4. Colour temperature of the references: 2700-3000 K everywhere (3000 K in 10/14 living rooms, 2700 K in 5/10
   kitchens). CRI ≥ 90 near marble, wood and skin.
5. Accent on a relief or slats = grazing light from the edge (LED in a 15-20 mm channel at the side or top), never
   frontal: grazing is what makes a wave wall or reeds read.
6. Never put a downlight over a sofa back, a bed head or in front of a mirror (glare, shadows on faces).

**Examples from the analyses**
- l07 majlis: 2 tracks + cove + grazing on the wave wall + chandelier → 204 lx general, 2700-3000 K.
- k08 kitchen: floating raft with cove + 3 brass pendants + under-cabinet + plinth LED; 300 lx → 20 downlight equivalents.
- b01 bedroom: cove + lantern pendants as bedside lights + backlight behind the stone wave; 2700 K.

**Tools**
| Tool | Status | Use today |
|---|---|---|
| `calculate_lighting` | phase 4 | `calculate` → `lighting_lumen_method` (+ `lighting_targets`) |
| `get_style_dna` | phase 4 | read `styles/<style_key>.json` |
| `build` | available | `lighting_layout` (downlight grid from the lumen method), `downlight`, `led_strip`, `chandelier` |
Tools marked *phase 4* are being added to this server (Design DNA tools); until they are listed by the server, use the tool in the right-hand column.

## Sources
- CIBSE / SLL Code for Lighting (2022) – https://cibse.org/knowledge-research/knowledge-portal/sll-code-for-lighting-2022
- EN 12464-1:2021 Lighting of indoor work places (workplaces only) – https://www.evs.ee/en/evs-en-12464-1-2021
- ANSI/IES RP-11 Lighting for Interior and Exterior Residential Environments – https://webstore.ansi.org/standards/iesna/ansiiesalarp1126
- IEC 60364-7-701 Locations containing a bath or shower (zones 0–2) – IEC webstore
- UF table, SHR, colour temperatures, chandelier sizing: typical practice / designer rules of thumb.
- CIBSE / SLL Code for Lighting 2022.
- EN 12464-1:2021 (workplaces; used here as a reference only).
- Design DNA analyses in `analysis/` of this repository (reference images, 2026).
