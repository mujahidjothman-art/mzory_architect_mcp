---
name: bedroom-design
description: Designing and building a complete, very realistic bedroom - bed with upholstered headboard and layered bedding, nightstands with 3 mm drawer gaps and eased edges matched to the mattress height, chest of drawers / dresser with mirror, bench at the foot, built-in wardrobe clear of the door, rug sized to the bed, curtains hung high and wide, lamps and styling props - all in one coordinated colour scheme with a light / mid / dark value map, real walkways (600-700 beside the bed, 900 in front of wardrobes) and the IRC minimum room and escape-window checks. Uses bedroom_room, bed, nightstand, dresser, bed_bench, wardrobe, rug, curtains, styling_props, bedroom_check, make_texture. Triggers - bedroom, master bedroom, bed, nightstand, bedside table, dresser, chest of drawers, wardrobe, bench, غرفة نوم، غرفة النوم الرئيسية، سرير، سرير نوم، كومودينو، طاولة جانبية، تسريحة، دراور، خزانة ملابس، دولاب، بنش، سجادة، ستائر، تنسيق ألوان غرفة النوم.
---
# Bedroom design (تصميم غرفة النوم الواقعية)

> بالعربية: هذه المهارة تبني غرفة نوم كاملة وواقعية جداً من كل النواحي. **الأبعاد:** مأخوذة من الحجوم القياسية
> ومن مسافات حركة حقيقية. **الحواف:** مكسورة 2–4 مم، وبين أدراج الخشب فواصل 3 مم. **الشكل:** أرجل مستدقة،
> ووسائد منفوخة، وسرير بطبقات مفارش كاملة. **الألوان:** نظام واحد منسق لكل القطع، ومعه خريطة قيم (فاتح، متوسط،
> غامق). وتفحص الغرفة بالحد الأدنى للمساحة ونافذة الهروب في كود IRC.

## When to use
- "Design a master bedroom", "realistic bed", "add nightstands and a dresser", "will a king bed fit 3.6 × 4 m?".
- Any bedroom before a render: use `bedroom_room` for the whole room, the single builders to place or replace pieces.
- Kitchens use `kitchen_run` / `kitchen_island` (fronts now have eased 1.5 mm edges and the worktop an eased stone
  nosing) plus `styling_props` set `kitchen_counter` and `chair` style `bar_stool` (`photoreal-modeling`).

## Engineering standards
| Item | Value | Source |
|---|---|---|
| Habitable room | ≥ 6.5 m² (70 ft²), no side < 2134 mm (7 ft) | IRC 2021 R304.1–R304.2 |
| Escape window in a sleeping room | net clear opening ≥ 0.53 m² (5.7 ft²), sill ≤ 1118 mm (44 in) | IRC 2021 R310 |
| Mattresses (European) | single 900, double 1400, queen 1600, king 1800, super-king 2000 × 2000 | manufacturers' sizes |
| Mattress top | 550–650 mm (builder: 630) | typical practice |
| Walkway beside the bed | 600 min, 700 comfortable | Neufert; Panero & Zelnik |
| At the foot of the bed | 750 min, 900 when a wardrobe or dresser is opposite | Neufert; Panero & Zelnik |
| In front of hinged wardrobe doors / drawers | 900 mm | typical practice |
| Nightstand | top within ±50 mm of the mattress top; 400–500 wide (500–600 beside a queen/king) × 350–450 deep | typical practice |
| Dresser | 750–900 high, 450–500 deep; mirror bottom ~200 above the top | typical practice |
| Bench at the foot | 420–460 high, 380–450 deep, 300 mm narrower than the bed | typical practice |
| Wardrobe | 600 deep; rail ~1700–1800 high for long coats | Neufert |
| Rug | 600 past each side of the bed and the foot, from just in front of the nightstands (queen → about 3000 × 2300) | typical practice |
| Curtain rod | near the ceiling, 200–300 mm past each side of the window | typical practice |

## Expert design rules
1. **Headboard on a solid wall**, not under the window (draughts, glare) and not on a wall shared with a bathroom.
   From the door you should see the foot or the side of the bed, never walk straight into it.
2. **Walkways are the design.** First check `bedroom_check`; it gives the largest bed that keeps 700 mm on both
   sides. A king bed with 400 mm walkways looks luxurious in a render and is miserable in real life.
3. **Realism lives in the edges and the gaps**: every wood part eased 2–4 mm, drawer fronts separated by 3 mm shadow
   gaps, the top overhanging 10 mm, legs tapered and slightly splayed. A nightstand that is one sharp box is the first
   thing that makes a render look fake.
4. **The bed is layers**: base → mattress with rounded edges → duvet with a folded top and side drops → two sleeping
   pillows → Euro cushions leaning back → a throw across the lower third. Each layer is a separate soft solid.
5. **One scheme for the whole room** (`scheme`): light envelope (walls, bedding, LRV ≥ 60), mid furniture and fabrics
   (LRV 20–60), and at least one dark anchor (LRV < 20: throw, cushion or a wood tone). The builder prints this value
   map and warns when no dark anchor exists - the room would look flat.
6. **Feature wall behind the bed only**: paint a deeper tone, timber slats (modern) or boiserie (classic) - one wall,
   never four.
7. **Styling in threes**: on each surface a high, a medium and a low object, one natural (plant, branch, wood), one
   reflective (brass tray, glass), and a third of the surface left empty (`styling_props`).
8. **Textures, not flat colours**: every role is a named material (`BR headboard`, `BR bedding`, `BR rug` ...);
   re-texture it with `make_texture` (boucle / fabric / wood) at the same colour and the whole room updates.

## Builders and calculators
Fit check first:
```json
{"tool": "calculate", "calculator": "bedroom_check",
 "params": {"room": [4200, 4500], "bed_size": "king", "wardrobe": "side", "window_area": 1.2, "sill_height": 900}}
```

The whole room in one coordinated scheme (warm_neutral, modern_minimal, modern_luxury, classic_luxury,
natural_organic, dark_luxury):
```json
{"tool": "build", "builder": "bedroom_room",
 "params": {"origin": [0, 0, 0], "room": [4200, 4500], "ceiling_height": 2800, "bed_size": "queen",
            "scheme": "modern_luxury", "door_offset": 250, "door_width": 900, "window_wall": "east",
            "window_width": 1600}}
```

Single pieces (origin = wall face at the centre, the piece projects +Y; rotation 180 for the north wall):
```json
{"tool": "build", "builder": "nightstand",
 "params": {"origin": [-1300, 0, 0], "style": "drawers", "width": 500, "depth": 400, "mattress_top": 630,
            "base": "legs", "material": "walnut", "top_material": "marble_beige", "handle": "knob", "lamp": true}}
```

```json
{"tool": "build", "builder": "nightstand",
 "params": {"origin": [1300, 0, 0], "style": "round_pedestal", "width": 450, "base": "plinth", "material": "oak"}}
```

```json
{"tool": "build", "builder": "dresser",
 "params": {"origin": [0, 0, 0], "width": 1200, "depth": 480, "height": 800, "rows": 3, "cols": 2,
            "base": "legs", "material": "walnut", "front_material": "mdf_lacquer_sage", "top_material": "stone_travertine",
            "handle": "bar", "mirror": "arched", "styling": true}}
```

```json
{"tool": "build", "builder": "bed_bench",
 "params": {"origin": [0, 2400, 0], "width": 1300, "depth": 420, "height": 450, "seat": "channel",
            "fabric": "fabric_boucle", "wood": "walnut"}}
```

```json
{"tool": "build", "builder": "styling_props",
 "params": {"origin": [0, 0, 900], "set": "kitchen_counter", "length": 1800, "depth": 600, "wood": "oak",
            "metal": "brass_brushed", "ceramic": "#E9E3D8", "accent": "#68735B"}}
```

Then give the fabrics a real weave at the same colour:
```json
{"tool": "make_texture", "params": {"kind": "boucle", "name": "BR headboard", "base": "#D4C4AE", "define": true}}
```

## Procedure
1. `bedroom_check` with the real room → choose the bed size it calls comfortable.
2. `bedroom_room` with that bed, the scheme and the true door / window positions (rotate the origin so the headboard
   wall is "north").
3. Read the notes: walkways, what was left out (bench / dresser), the value map. Fix any warning before styling.
4. `make_texture` for `BR headboard` (boucle or fabric), `BR rug` (fabric), `BR curtains` (fabric); wood stays a
   library texture.
5. `styling_props` on the dresser / nightstands if you replaced them; `lighting-design` for the ceiling layer.
6. `architectural-photography` → a 24 mm one-point view from the door and a 35 mm three-quarter view of the bed.

## Common mistakes
- Bed under the window or squeezed against a wall to fit a bigger size.
- Nightstands much lower or higher than the mattress; lamps with the shade bottom far above eye level in bed.
- Small rug floating in the middle; the rug must run under the bed and 600 mm past it.
- Every surface covered with objects; no empty space.
- Four strong colours with the same value - no dark anchor, so nothing reads.
- Curtains hung on the window frame instead of near the ceiling and past the window.

## Sources
- International Code Council, *International Residential Code 2021*, chapter 3 (R304 minimum room areas, R310
  emergency escape openings): https://codes.iccsafe.org/content/IRC2021P2/chapter-3-building-planning
- Ernst & Peter Neufert, *Architects' Data* (4th ed., Wiley-Blackwell, 2012) - bedroom furniture and clearances.
- Julius Panero & Martin Zelnik, *Human Dimension & Interior Space* (Whitney Library of Design, 1979) - bed and
  storage clearances.
- House colour system: [docs/interior-color-design-system-v1.md](../../docs/interior-color-design-system-v1.md)
  (master_bedroom recipe and the five master palettes); BS 8300-2:2018 for LRV contrast.
