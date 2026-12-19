---
name: interior-color-design
description: Interior colour coordination like an expert architect and colour consultant - colour harmonies (monochrome, analogous, complementary, split, triadic), the 60-30-10 proportion, light reflectance value (LRV) and why walls, ceilings and floors need different ones, undertones and warm/cool, how daylight orientation in Duhok and lamp colour temperature (2700-4000 K, CRI) change every colour, contrast between walls, floors, doors and stair nosings for safety (30 LRV points), flow across open-plan spaces, small and dark rooms, ceilings, paint sheens, palettes for modern, classical, Japandi and Mediterranean interiors mapped to material keys, and how to make custom paints in SketchUp. Uses color_scheme, color_contrast_check, define_material, set_material and lighting_lumen_method. Triggers - colour, color, palette, colour scheme, colour coordination, paint colours, wall colour, LRV, undertone, warm, cool, 60-30-10, accent colour, ألوان، تنسيق الألوان، لوحة ألوان، ألوان الجدران، صبغ، دهان، لون مميز، ألوان دافئة، ألوان باردة، درجة اللون. Also: Design DNA from reference images (colour & material / Design DNA).
---
# Interior colour design (تنسيق الألوان في التصميم الداخلي)

> بالعربية: هذه المهارة تنسّق الألوان كما يفعل معماري خبير ومستشار ألوان. تبني لوحة ألوان من لون أساسي
> بقاعدة 60-30-10، وتحسب انعكاس الضوء LRV لكل لون. وتراعي اتجاه الضوء في دهوك وحرارة لون الإنارة، وتفحص
> التباين بين الجدار والأرضية والباب للسلامة، وتربط الألوان بخامات مستودعك.

## When to use
- Choosing wall, ceiling, joinery, floor and accent colours for any room or a whole house; before
  `materials-and-realism` final materials and before photography/rendering.

## Engineering standards
| Item | Value / rule | Source |
|---|---|---|
| Proportion | 60 % dominant (walls/large surfaces), 30 % secondary (floor, joinery, big furniture), 10 % accent | design rule of thumb |
| LRV (light reflectance value) | 0 black – 100 white; ≈ relative luminance × 100 | CIE Y / W3C relative luminance (calculator) |
| Typical LRVs | ceilings ≥ 80; walls 50–75 (≥ 60 in dim rooms); floors 15–40 | typical practice; ties to `lighting_lumen_method` reflectances |
| Visual contrast for safety | ≥ 30 LRV points between floor/wall, wall/door, door/frame, stair nosing/tread, switch/wall | BS 8300-2:2018 |
| Lamp colour | homes 2700–3000 K; kitchens/bathrooms 3000 K; cool 4000 K only for workspaces | typical practice |
| Colour rendering | Ra ≥ 80 general, ≥ 90 where colour matters (kitchens, dressing, art) | EN 12464-1:2021 (Ra ≥ 80); typical practice for 90 |
| Paint sheen | walls matt; kitchens/bathrooms eggshell–satin (washable); doors/trim satin | typical practice |

## Expert design rules
- **Undertone first, colour second.** Every neutral leans warm (yellow/red), cool (blue/green) or neutral. Put
  neutrals of the same undertone together; a grey with a blue undertone beside a beige with a pink one looks dirty.
- **Light changes colour.** In Duhok, north rooms get cool, even light → use warm neutrals and slightly lighter
  tones; south and west rooms get strong warm sun → cooler or greener neutrals calm them. Check every sample in
  daylight and under the actual 2700–3000 K lamps.
- **Ceiling lighter than walls, floor darker than walls** — the natural order (sky, horizon, ground). Breaking it
  (dark ceiling, light floor) is a deliberate effect for high rooms only.
- **Open plan = one family**: one dominant wall colour through connected spaces, variation by intensity, not by hue.
- **Small or low rooms**: light, low-contrast walls and the same colour on trims and ceiling to blur edges; a
  darker colour on one end wall shortens a corridor-like room.
- **Accent with purpose**: on what you want seen (a niche, the bed wall, joinery), never on the wall with a window.
- **Materials are colours too**: wood, stone and fabric already bring hue; count them in the 60-30-10.
- **Safety contrast** (`color_contrast_check`): floor vs wall, doors vs walls, stair nosings, switches and handles —
  especially for elderly family members.

### Palettes by style (material keys + paint hex)
| Style | Dominant | Secondary | Accent | Keys |
|---|---|---|---|---|
| Modern warm | warm white #EDE8DF | greige #B8AE9F, oak | black #1E1E1E | `paint_warm_white`, `paint_greige`, `oak_light`, `steel_black` |
| Modern cool | soft grey #D9DAD6 | concrete #9C9A94, walnut | navy #1F3A5F | `concrete_fair_face`, `walnut`, `paint_navy` |
| Classical French | ivory #EFE8DA | pale grey #CFCBC2, gilt | powder blue #A9BCCB | `painted_white`, `gold_leaf`, `marble_carrara` |
| Classical Royal | cream #E9DFC9 | walnut, marble beige | burgundy #6E2233 / gold | `walnut`, `marble_beige`, `gold_leaf`, `fabric_velvet_*` |
| Japandi | rice white #EEEAE2 | light oak, sand #CDBFA8 | charcoal #3A3A38 | `oak_light`, `paint_greige` |
| Mediterranean | lime white #F1ECE2 | terracotta #B5653E | olive / blue #2E5E7E | `paint_terracotta`, `stone_travertine` |

### Aesthetic layers (what turns a safe palette into a beautiful one)
The house colour system prevents mistakes; these four layers make the room memorable. Apply them on top of any
palette and check them with `room_value_map`.
1. **Value map before hue** — the eye reads light and dark first. Per room by visible area: ≈ 50–70 % light
   (LRV ≥ 60), 20–40 % mid (LRV 20–60), 5–15 % dark (LRV < 20). No dark anchor = flat; too much dark = heavy.
2. **Texture before colour** — one colour in three textures (lime plaster wall, bouclé sofa, honed stone) looks richer
   than three colours on smooth surfaces. At least 3 textures per room: rough, smooth, soft.
3. **Repeat each accent about three times** — cushion, art, vase (or chair, lamp, book spines) so it reads as
   intended; one accent colour per room, two at most.
4. **One signature per house** — a single bold material or colour (walnut-panelled majlis, deep olive kitchen, green
   marble bath, terracotta courtyard wall) used in 2–3 places only. It is what visitors remember.
5. **Bring the outside in** — the garden green, the facade stone or the sky through the windows becomes the secondary
   colour, so the interior belongs to its place.

### House colour system (named library)
The house standard ("Interior Color Design System v1.0", full text in `docs/interior-color-design-system-v1.md`) is built in: `color_palette_library` returns any of its
5 master palettes or 9 room recipes with LRV, undertone, safety-contrast checks and material names.

| Master palette | Primary | Secondary | Wood | Accent / metal | Use |
|---|---|---|---|---|---|
| `modern_luxury` | #F2EDE4 warm ivory | #D4C4AE sand, #88796B taupe | #49392D dark walnut | #B08D57 champagne/brass, #343434 | living, entrance, luxury bedrooms |
| `modern_minimal` | #F7F5F0 soft white | #E2DED5 greige, #B9B3A8 stone | #A58B6F light oak | #56534E charcoal | minimalist living, modern kitchens |
| `classic_luxury` | #F0E5D3 classic cream | #C8AE8B antique beige | #674A38 mahogany | #6A2936 burgundy, #B99A59 antique gold | classic salons, dining |
| `natural_organic` | #F1EDE4 natural cream | #D5C9B7 sand, #A2A88D sage | #92765D natural oak | #68735B olive, #C6B9A5 limestone | family rooms, bedrooms |
| `dark_luxury` | #C5C0B8 warm grey | #776B61 dark taupe, #343638 graphite | #4A352B smoked walnut | #98734D bronze, #F1EBDD ivory | media rooms, feature walls |

Colours from the user's own reference images: skill `house-color-system` (`build_color_system`, `house_palette`).

Room recipes: `entrance`, `living`, `family`, `kitchen_warm`, `kitchen_minimal`, `master_bedroom`,
`bathroom_light`, `bathroom_dark`, `corridor_stair`.

**Wood families** — light: oak #A58B6F, ash #C6B49A, beech #D6BE9C · medium: teak #9A704B, walnut #76543D, warm oak
#92765D · dark: dark walnut #49392D, mahogany #674A38, espresso #33251F. One wood family per view.
**Metals** — champagne gold #C5A46D, brushed brass #B08D57, antique gold #A8874F, matte black #171717, bronze
#98734D, stainless #A7A9AC. One dominant metal (+ at most one secondary) per connected space.
**Lamp colour** — 2700 K bedrooms and lounges, 3000 K living and dining, 3000–3500 K kitchens and bathrooms,
4000 K utility and task only; CRI 90+ in premium rooms.
**Material names** — `CATEGORY_MATERIAL_COLOUR_FINISH` (e.g. `WALL_PAINT_IVORY_MATTE`, `WOOD_WALNUT_NATURAL_MATTE`,
`METAL_BRASS_BRUSHED`, `FABRIC_VELVET_OLIVE`): one material per name, reused across connected rooms, never
near-duplicates.
**Approval** — architecture → palette → materials → sample room by day and night → approval → whole house; never
change an approved colour without the user's approval.

What the checks found in the house recipes (and the fixes built into the library):
- Pure white ceilings (#FFFFFF) beside warm ivory walls break the undertone rule → warm off-white #F7F4EE.
- `corridor_stair`: walls #F4F1EA vs stair stone #D5CEC2 is only ≈ 26 LRV points → a dark nosing strip (#654735) on
  every step and a darker skirting line are required for safe stairs.
- `kitchen_warm` / `kitchen_minimal`: island vs floor 13 / 4 points → a recessed dark plinth or a darker island base
  so the island's foot is visible.
- Tone-on-tone pairs (countertop/backsplash, wall/curtains, wall/carpet) are fine — they are decorative, not edges
  people must see.

## Builders and calculators
```json
{"tool": "calculate", "calculator": "color_scheme",
 "params": {"base": "#8A9A7B", "scheme": "analogous", "mood": "balanced", "room_light": "normal"}}
```
Result: walls #D1D4CE (LRV ≈ 65), secondary #839283 (≈ 27), accent #9FA12F (≈ 33, darkened until it sits
≥ 30 LRV points from the walls), ceiling #F2F3F2 (≈ 89), trim #E8E9E7 (≈ 81) — a calm sage room.

```json
{"tool": "calculate", "calculator": "color_contrast_check",
 "params": {"pairs": [["Wall", "#EDE8DF", "Floor", "#8B6B4A"], ["Wall", "#EDE8DF", "Door", "#F2EFE8"]]}}
```
Result: wall/floor 64.5 LRV points ✓; wall/door only 5.4 ✗ — white doors vanish in white walls: darken the
door (or its frame) for anyone with low vision.

```json
{"tool": "calculate", "calculator": "lighting_lumen_method",
 "params": {"length": 5000, "width": 4000, "ceiling_height": 2800, "room_type": "living", "reflectance": "light"}}
```
```json
{"tool": "calculate", "calculator": "color_palette_library", "params": {"palette": "corridor_stair"}}
```

```json
{"tool": "calculate", "calculator": "room_value_map",
 "params": {"surfaces": [["Walls", "#F2EDE4", 38, "lime plaster", "base"], ["Floor", "#C8BBA7", 24, "honed stone", "base"],
                         ["Sofa", "#A99A88", 6, "boucle", "secondary"], ["Rug", "#DCCBB4", 8, "wool", "secondary"],
                         ["Coffee table", "#49392D", 1.5, "walnut", "dark"], ["Cushions", "#777B4E", 0.6, "velvet", "accent"],
                         ["Art", "#777B4E", 1.2, "canvas", "accent"], ["Chair", "#777B4E", 1, "velvet", "accent"],
                         ["Lamp and frames", "#171717", 0.5, "matte metal", "dark"]]}}
```
Result for the house `living` recipe: light 56.9 %, mid 37.1 %, dark 5.9 %, 8 textures, olive repeated 3× — all
pass; the only note is "no signature". The same room in beige only (walls, porcelain floor, linen sofa and
curtains) scores 100 % light, 0 % dark → "too flat: add a dark anchor … add mid tones".

Apply a palette in SketchUp: `define_material` {"name": "Wall sage", "color": "#D1D4CE"} → `set_material` on the
wall faces/groups; keep one material per paint so quantities and renders stay clean.

## Procedure
1. Fix the fixed colours first: floor, stone, wood, kitchen fronts (they are hard to change).
2. Choose the house signature (one bold material/colour, 2–3 places).
3. Pick the base colour from them or from the client's reference; run `color_scheme` (scheme + mood + room light)
   or start from `color_palette_library`.
4. Assign roles per room; check each room with `room_value_map` (value map, textures, repeated accents) and fix.
5. `color_contrast_check` for floor/wall, doors, stairs, switches; fix any failure.
6. Check lamp colour temperature and CRI with `lighting-design`; then `define_material` and `set_material`.
7. `architectural-photography`: the same view by day (sun on) and with the lights; adjust tones that drift.

## Common mistakes
- Choosing paint from a tiny chip under shop light; never testing on the wall.
- Pure white (#FFFFFF) everywhere: glaring in Duhok sun and flat in photos.
- Five accent colours in one room; cool LED 6500 K making warm colours grey.
- White doors on white walls in a house with elderly users.
- An all-beige house with no dark anchor, no texture and no signature: safe, but forgettable.

## Design DNA: palette and materials from reference images (color-material)
**When:** extracting or reproducing the colours and materials of a reference image or style. Read the project's `analysis/<project>/design_dna.json` (shared patterns) and the style file `styles/<style_key>.json` first; open the per-image `analysis/<project>/<image>.json` for exact values.

**Honesty rule (mandatory).** Every value taken from a reference image is tagged **[visible]**, **[inferred]** (give the evidence) or **[assumed]** (give the standard). Sizes read from an image carry ±15-20 % unless the user gave a real dimension, which always wins. Never present an assumption as a fact; say it to the user.

**Rules**
1. Two values per colour: `hex_sampled` = the measured average of real pixels (`scripts/sample_palette.py`,
   **[visible]**), darkened and warmed by the render light; `hex_material` = the probable colour of the material in
   daylight (**[inferred]**). Build SketchUp materials from `hex_material`, never from the sampled value.
2. 60-30-10 by area: one primary (walls, ceiling, large upholstery), one secondary (wood, joinery, stone), one accent
   ≤ 10 % (metal, a colour, art). The shares in an analysis must add up to ≈100 % (the data model rejects otherwise).
3. Name the finish with the colour: matt / satin / gloss / polished / honed / velvet. Finish changes the read colour
   more than a small hex change.
4. Separate interior and exterior palettes; facades are lit by daylight, interiors by 2700-3000 K.
5. Recurring palettes in the references (use them as starting points):
   - warm greige shell + walnut + brass/bronze (living rooms, majlis);
   - beige / taupe handleless + one material accent (walnut, Nero marble, sage or olive) + black or brass (kitchens);
   - white / cream render + black slim metal (modern neoclassical facades); travertine + timber + black (modern).

**Examples from the analyses**
- l07: primary greige `#D8D0C6` (sampled `#B1A89F`) 60 %, walnut `#4A3527` 25 %, white relief 10 %, bronze 3 %, marble 2 %.
- k03: taupe `#CBBBA8` 55 %, Nero Marquina `#1C1C1E` 25 % - value contrast is the whole design.

**Tools**
| Tool | Use |
|---|---|
| `apply_palette` | from an `image`, a `style_key` or given colours; returns the material names to use in the other tools |
| `get_style_dna` | `style_key`, `project` or `image`: palettes, furniture sizes, lighting, ceilings and profiles with their tags |
| `save_analysis` | validates, writes JSON + report, rebuilds the project DNA and the style library |

## Sources
- BSI – BS 8300-2:2018 *Design of an accessible and inclusive built environment – Buildings* (LRV contrast) – https://knowledge.bsigroup.com/
- W3C – WCAG 2.1, relative luminance and contrast ratio – https://www.w3.org/TR/WCAG21/#dfn-relative-luminance
- EN 12464-1:2021 *Lighting of work places – Indoor work places* (colour rendering)
- Johannes Itten, *The Art of Color* (harmonies, contrast), Wiley
- User-supplied house standard: *Interior Color Design System v1.0* (palettes, room recipes, naming, approval workflow)
- Design DNA analyses in `analysis/` of this repository (pixel-sampled palettes, 2026).
