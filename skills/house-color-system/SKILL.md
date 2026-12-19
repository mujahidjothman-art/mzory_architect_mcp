---
name: house-color-system
description: Builds the user's own colour system from his reference images (for example 34 photos of interiors he likes) - samples every image in CIELAB, keeps small accents, gives each colour a role (walls, upholstery, wood, accent, dark anchor), groups similar images into 2-6 colour families with LRV and undertone, saves color_system.json, and makes one family the active palette of the model so varied_furniture and wall_decor use it. Load it when the user gives reference images for colours, asks for a colour system from his pictures, or wants every project in another colour. Triggers - colour system from my images, palette from photos, my colours, نظام ألوان من صوري، ألوان حسب الصور، أعطيك صور للألوان، لوحة ألوان من الصور، 34 صورة.
---
# House colour system from your images (نظام الألوان من صورك)

> بالعربية: تضع صورك (مثلاً 34 صورة) في مجلد واحد، فتُستخرج منها ألوان الجدران والأقمشة والخشب واللون المميز، وتُجمع
> الصور المتشابهة في عائلات لونية. كل مشروع يأخذ عائلة واحدة متناسقة، والمشروع التالي يأخذ عائلة أخرى.

## When to use
- The user sends reference photos for colours, or says «أعطيك صور وتطلع منها الألوان».
- Before furnishing and decorating any project (`furniture-variety`, `wall-decor`).

## Engineering standards
| Item | Value / rule | Source |
|---|---|---|
| Colour space | CIELAB D65, distance Delta E*ab (1976) | CIE 15:2018 *Colorimetry*, 4th ed. |
| LRV | relative luminance x 100 | W3C WCAG 2.1 relative luminance - https://www.w3.org/TR/WCAG21/#dfn-relative-luminance |
| Safety contrast | >= 30 LRV points wall/floor, wall/door | BS 8300-2:2018 |
| 60-30-10 | walls / furniture and floor / accent | design rule of thumb |

## How the images become colours
1. Every pixel goes into a CIELAB cell; cells closer than Delta E 7 merge; anything above 0.25 % of the picture
   survives, so a navy cushion of 2 % is not lost (median-cut palettes drop it).
2. A photo's pixels carry its lighting, so they read darker than the real paint: each image is lifted until its
   lightest large neutral is L* 91 (a white wall in daylight). This is an estimate - check paint against a fan deck.
3. Roles by lightness L*, chroma C* and hue h:

| Role | Rule | Used for |
|---|---|---|
| light | L* >= 78, C* < 14 | walls, ceiling |
| mid | other neutrals | sofas, curtains, rugs |
| wood | L* 18-70, C* 14-40, h 50-88 deg | floors, legs, joinery |
| accent | C* >= 24, or C* >= 14 when dark (navy, burgundy, bottle green) | pillows, art, one chair |
| dark | L* < 28, low chroma | frames, black metal, dark stone |

4. Images with similar walls, upholstery, wood and accent are grouped by k-means (2-6 families; default images / 7,
   so 34 images give 5). Each family: `walls`, `ceiling`, `upholstery` (3), `deep`, `accent`, `wood`, `dark`,
   `metal` (brass if a brass-like accent appears, black steel for crisp dark neutrals, else bronze), shares and LRVs.

## Expert design rules
- One family per project: open-plan spaces read as one house. Rooms differ by which accent and which cloth they take.
- The sofa must not vanish into the wall: upholstery is kept at least a step darker than the wall colour.
- If the images have no strong accent (all-beige interiors), the accent becomes a deeper tone of the main neutral.
  Say so to the user; he may want to add one image with the accent he likes.
- Check safety contrast with `color_contrast_check` (wall vs floor, wall vs door) before finishing.

## Builders and tools
| Tool / builder | Use |
|---|---|
| MCP tool `build_color_system` | `folder` (path to the images), `families`, `save` (default true), `apply` + `family` |
| `scripts/build_color_system.py` | the same from a terminal: `python scripts/build_color_system.py design_refs/house_palette` |
| `house_palette` | make one family active in the open model (auto = the least used in earlier projects) |
| `color_contrast_check`, `room_value_map` | verify the result |

```json
{"tool": "build", "builder": "house_palette", "params": {"palette": {"families": [{"id": "house_1_ivory_olive", "walls": ["#EFE9DF", "#E4DCCD"], "upholstery": ["#D5C9B7", "#C6B9A5", "#B2A795"], "deep": ["#4E5D44", "#3E3A36"], "accent": ["#68735B", "#B5653E"], "wood": ["#7A5636"], "metal": "bronze_antique"}]}}}
{"tool": "calculate", "calculator": "color_contrast_check", "params": {"pairs": [["Wall", "#EFE9DF", "Floor", "#7A5636"], ["Wall", "#EFE9DF", "Door", "#D5C9B7"]]}}
```

## Procedure
1. Ask the user to put the images (jpg, png or webp) in one folder, e.g. `design_refs/house_palette/` of the
   repository or any folder on his computer, and to give its full path. Images sent in chat cannot be read as pixels
   by the tool; they must be files on disk.
2. `build_color_system` with that `folder` (and `apply: true` when a SketchUp model is open).
3. Show the families to the user (name, walls, cloths, wood, accent, which images) and ask which one this project
   takes, or let `house_palette` take the least used one.
4. Furnish with `varied_furniture`, decorate with `wall_decor`; both read the active family.
5. Next project: run `house_palette` again without `family` - another family comes.

## Verify
- `color_system.json` has every image under one family (`per_image`).
- Walls LRV 60-85, floors 15-40, contrast pairs >= 30 points.
- Look at a `capture_view` in daylight: if the walls look grey, the photos were dark - lift with a lighter wall from
  the same family or a paint chosen by eye.

## Common mistakes
- Feeding screenshots with UI, text or large black bars: they become "dark" colours. Crop to the room.
- Night photos and warm-lit renders: their whites are orange. Prefer daylight images.
- Taking one family per room: the house then looks like a showroom of samples.

## Sources
- CIE 15:2018 *Colorimetry*, 4th edition, Commission Internationale de l'Eclairage - CIELAB and Delta E.
- W3C, *Web Content Accessibility Guidelines 2.1*, relative luminance - https://www.w3.org/TR/WCAG21/#dfn-relative-luminance
- BS 8300-2:2018 *Design of an accessible and inclusive built environment - Buildings* - visual contrast 30 LRV points.
- Interior Color Design System v1.0 (`docs/interior-color-design-system-v1.md`, this repository).
