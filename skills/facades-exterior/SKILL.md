---
name: facades-exterior
description: Facade design and exterior elements for realistic villas and buildings - composition (base/middle/top, rhythm, alignment, proportion), natural stone cladding with real panel joints and cut panels around openings, classical cornices with dentils, string courses and plinth bands, window surrounds (plain/eared/quoined, keystones, cornice or pediment heads, corbelled sills), balconies with code-height guards (glass, metal, classical balusters), entrance canopies, pergolas and curtain walls, plus window-to-wall ratio and shading. Load it when designing or detailing any elevation. Triggers - facade, elevation, exterior, cladding, cornice, balcony, canopy, pergola, واجهة، واجهات، حجر، حلان، تكسية حجر، كرنيش، كورنيش، بلكونة، شرفة، مظلة، برگولا، ترافرتين، مرمر، إطار الشباك. Also: Design DNA from reference images (facade / Design DNA).
---
# Facades and exterior elements (الواجهات والعناصر الخارجية)

> بالعربية: تصميم واجهات واقعية: تكسية حجر (حلان / ترافرتين) بألواح وفواصل حقيقية وقطع حول الفتحات، كرنيش كلاسيكي
> بأسنان (دنتل)، أحزمة وقاعدة حجرية، إطارات شبابيك بحجر مفتاح وتاج، بلكونات بدرابزين بارتفاع آمن (≥ 1070 مم)،
> مظلات مداخل وبرگولات، وواجهات زجاجية؛ مع نسبة الزجاج للجدار والتظليل حسب الاتجاه في دهوك.

## When to use
- Designing or detailing an elevation, or making a model "look real" from outside.
- Adding cladding, cornices, bands, surrounds, balconies, canopies, pergolas, curtain walls.
- Checking glazing ratio, shading, guard heights on balconies and roof terraces.

## Engineering standards
Local Iraqi / KRG codes and municipal facade rules govern; the references below are international.

| Item | Value | Source |
|---|---|---|
| Guard required where floor is > 30 in (762 mm) above grade | yes | IRC 2021 §R312.1.1 |
| Guard height – dwellings | ≥ 36 in (**914 mm**) | IRC 2021 §R312.1.2 |
| Guard height – other buildings | ≥ 42 in (**1067 mm**) | IBC 2021 §1015.3 |
| Guard openings (balusters) | a **4 in (102 mm)** sphere must not pass | IRC 2021 §R312.1.3 |
| Practice used by the builders | 1100 mm guards, 90–100 mm baluster gaps | typical practice (safer than both) |
| Window-to-wall ratio, upper reference | ≤ 40 % of gross wall | ASHRAE 90.1-2019 §5.5.4.2.1 |
| Glazing in guards / balustrades | laminated or toughened safety glass | typical practice; IRC 2021 §R308.4 (hazardous locations) |

### Construction practice (rule of thumb / typical practice – verify with supplier and engineer)
| Element | Typical values |
|---|---|
| Adhered stone (Mosul marble/limestone "حلان", travertine) | 20–30 mm on 20 mm cement-sand bed; panels 600×300, 400×200, 600×400 |
| Mechanically anchored stone | 30–50 mm thick with stainless anchors; use above ~3 m height, on heavy panels and over doors |
| Stone joints | 3–6 mm, sealed or pointed; movement joints at floor lines |
| Course heights | set so sills and heads fall on a joint (e.g. 300 mm courses, sills at 900 = 3 courses) |
| Cornice | projection ≈ height; drip groove under the corona; weathered (sloped) top |
| String course / band | 150–250 mm high, 40–80 mm projection, at floor or sill lines |
| Plinth (base) | 400–900 mm high, 30–60 mm proud, harder/darker stone (granite, dense limestone) |
| Window surround | band 1/6–1/8 of the opening width (120–200 mm), projection 30–50 mm |
| Balcony slab | depth 1200–1800 typical (cantilever designed by the structural engineer); finish falls 1–2 % outward, drip under the edge |
| Canopy | underside ≥ 2400 mm above the step, projection ≥ door swing + 300 |
| Pergola | clear height 2400–2700, rafters 400–600 c/c, posts 150×150 timber or 100×100 steel |

## Expert design rules
- **Base – middle – top.** Heavy plinth (darker stone) → clad body with regular rhythm → crowning cornice or
  parapet coping. A facade without a defined top looks unfinished.
- **Rhythm and alignment.** Windows stacked vertically floor to floor, heads aligned across the facade
  (one head height per floor), piers between windows ≥ window width on classical facades.
- **Proportion.** Classical windows 1:1.6–1:2 (w:h); doors 1:2.2–1:2.5; ground floor 10–20 % taller than upper
  floors; symmetry about the entrance on formal villas.
- **One stone, one accent.** Main cladding in one stone and colour (`stone_limestone` or `stone_travertine`),
  accents (surrounds, cornice, quoins) in a smoother or slightly different stone; max 2–3 facade materials.
- **Align the stone grid with openings.** Choose `course_height` so sills/heads land on joints; the builder
  cuts panels around holes – fewer cut panels = better facade and less waste.
- **Shading by orientation (Duhok, 36.9° N):** south – horizontal overhangs/balconies (`overhang_design`);
  east/west – vertical fins, deep reveals, roller shutters, pergolas; avoid large unshaded west glass.
- **Balconies double as shading** for the windows below; slab edge needs a drip, and the finish must fall away from
  the door; door threshold ≥ 50 mm above the balcony finish (waterproofing practice).
- **Curtain walls** suit stair halls, double-height living rooms and commercial ground floors; avoid on the west.
- **Cornice return:** run cornices round the corners (closed path) or stop them against a pier – never mid-air.
- Keep all decor on the `A06-Facade-Decor` tag so it can be hidden for plans and quantities.

## Builders and calculators
All facade builders work in wall local axes: origin on the wall **exterior face**, +X along the wall,
elements project to **−Y**. Get the face from a wall's data: `data.exterior_face` (y offset) or build the wall
with `"exterior_finish": "stone"` to clad it directly (walls skill).

### Stone cladding (stand-alone panel field)
```json
{"tool": "build", "builder": "stone_cladding",
 "params": {"origin": [0, -120, 0], "rotation": 0, "length": 6000, "height": 3300,
            "holes": [[1000, 900, 1500, 1500], [3800, 0, 1000, 2200]], "pattern": "running",
            "panel_length": 600, "course_height": 300, "joint": 5, "thickness": 30, "bed": 20,
            "material": "stone_travertine"}}
```
Returns `panels`, `cut_panels`, `net_area_m2` → use for ordering (+10 % waste for cuts).

### Window surround
```json
{"tool": "build", "builder": "window_surround",
 "params": {"origin": [1000, -170, 900], "width": 1500, "height": 1500, "band": 180, "projection": 40,
            "style": "eared", "keystone": true, "head": "cornice", "sill": true, "material": "stone_limestone"}}
```
`head: "pediment"` for the main/central window only; `style: "quoined"` for rusticated jambs. With `sill: true`
build the window with `"sill_material": "none"` (the surround brings a corbelled sill).

### Cornice, string course, plinth
```json
{"tool": "build", "builder": "cornice_band",
 "params": {"path": [[-170, -170], [12170, -170], [12170, 10170], [-170, 10170]], "closed": true,
            "z": 6600, "profile": "cornice", "scale": 1.0, "dentils": true, "material": "stone_limestone"}}
```
```json
{"tool": "build", "builder": "cornice_band",
 "params": {"path": [[-170, -170], [12170, -170]], "closed": false, "z": 3300, "profile": "string_course"}}
```
```json
{"tool": "build", "builder": "cornice_band",
 "params": {"path": [[-170, -170], [12170, -170], [12170, 10170], [-170, 10170]], "closed": true,
            "z": 0, "profile": "plinth", "material": "granite_black"}}
```
The path runs along the exterior face, drawn counter-clockwise (plan) so the profile faces outward.

### Balcony, canopy, pergola
```json
{"tool": "build", "builder": "balcony",
 "params": {"origin": [3000, -170, 3300], "length": 3600, "depth": 1500, "slab_thickness": 150,
            "finish_material": "porcelain_600", "railing": "classical", "sides": "three", "rail_height": 1100}}
```
```json
{"tool": "build", "builder": "canopy",
 "params": {"origin": [4400, -170, 2700], "length": 2400, "depth": 1300, "type": "glass"}}
```
```json
{"tool": "build", "builder": "pergola",
 "params": {"origin": [0, 10200, 0], "length": 5000, "width": 3500, "height": 2600, "material": "oak",
            "attached": false, "slats": true, "roof": "polycarbonate"}}
```

### Curtain wall and ratio check
```json
{"tool": "build", "builder": "curtain_wall",
 "params": {"origin": [8000, -200, 0], "length": 3000, "height": 6600, "module": 1500,
            "transoms": [3200, 3500], "spandrel_rows": [1], "glass": "glass_tinted"}}
```
```json
{"tool": "calculate", "calculator": "window_wall_ratio",
 "params": {"facade_length": 12000, "facade_height": 6600,
            "windows": [[1500, 1500], [1500, 1500], [1500, 1500], [1000, 2200]], "orientation": "south"}}
```
```json
{"tool": "calculate", "calculator": "overhang_design",
 "params": {"facade_azimuth": 270, "window_height": 1500, "gap_above": 300}}
```

## Procedure
1. Fix floor levels, head heights and the window grid (doors-windows skill); check `window_wall_ratio` per
   orientation and shading (`overhang_design`).
2. Build walls with `exterior_finish` = `stone` or `plaster` and their openings (walls skill). Read
   `exterior_face` from the result.
3. Add the plinth, string courses at floor/sill lines and the crowning cornice or parapet (`parapet_wall`).
4. Add window surrounds on the main facade only (classical), keeping band/projection consistent.
5. Add balconies (check guard height and that they shade the windows below), entrance canopy, pergola.
6. `capture_view` each elevation (`view_preset` front/right/back/left, parallel projection) and an iso with
   shadows (`set_shadows` July 15:00 for west, December noon for south).
7. `quantities` by material → stone m², cornice m, balusters count.

## Realism checklist
- Stone shows real joints (3–6 mm), running bond with cut panels at edges and around openings – not a texture
  on a flat face.
- Plinth, bands and cornice cast shadows (projection 30–80 mm, cornice ~300 mm).
- Sills project with drips; reveals 100–150 mm deep give the facade depth.
- Balcony slab edge with drip, nosing in marble, guard 1100 mm, balusters ≤ 100 mm apart.
- Max 2–3 materials; aluminium and railing colour consistent; downpipes and AC units planned (not on the main facade).
- Entrance emphasised: canopy, surround, steps, lighting.

## Verify
- Elevation captures: alignment of heads/sills, piers, symmetry; no element floating or intersecting glass.
- Close-up captures at corners: cornice mitres closed, cladding returns, plinth continuous.
- Balcony note shows guard height ≥ 1067 mm and baluster gap; fix warnings before presenting.
- Stone cladding data: cut panel share < ~25 %; otherwise adjust `course_height`/`panel_length`.

## Common mistakes
- Cornice or band with a closed path drawn clockwise – the profile faces inward into the wall.
- Stone cladding over the window glass (forgot `holes`) or holes not matching the wall's openings.
- Surround band wider than the pier between windows; keystone on every window of a modern facade.
- Balcony guard 900 mm "because it looks better" – below the 1067 mm IBC value; glass guards without
  handrail/laminated glass.
- Canopy underside below 2400 mm or blocking the door swing.
- Too many stones and colours; plaster and stone meeting without a band or reveal.

## Design DNA: facades from reference images (facade-design)
**When:** designing a facade from a reference or in a project style; reading composition, proportions and
materials of a facade image. Read the project's `analysis/<project>/design_dna.json` (shared patterns) and the style file `styles/<style_key>.json` first; open the per-image `analysis/<project>/<image>.json` for exact values.

**Honesty rule (mandatory).** Every value taken from a reference image is tagged **[visible]**, **[inferred]** (give the evidence) or **[assumed]** (give the standard). Sizes read from an image carry ±15-20 % unless the user gave a real dimension, which always wins. Never present an assumption as a fact; say it to the user.

**Rules**
1. Scale from a known element: door 2.1-2.4 m (main doors 2.4-3.0), riser 160-170 mm, car 1.45 m high / 4.5-4.9 m
   long, garage door 2.2 m; say which one you used.
2. Two families in the references:
   - modern (f01-f04): stone or travertine panels + timber + black frames, flat roofs, deep soffits with downlights,
     light slits;
   - neoclassical (f05-f10): white or cream render / limestone, stepped cornices 24-36 cm, arches (one double-height
     arched window as the signature), black slim metal in the modern variants, hipped tiles or flat parapets.
3. Composition: symmetry on the entrance axis (portico or tall portal) for classical; asymmetric balance of
   volumes for modern. Ornament is concentrated at the entrance and at the arch heads.
4. Storey height ≈ 3.6 m (median of the references); 2 storeys in 7/10.
5. Exterior light 2700-3000 K: up/down sconces, step lights, cove under cornices, soffit downlights, lanterns on piers.

**Examples from the analyses**
- f07: 5 bays, Tuscan portico D 450 mm (≈ 1:7.5), pediment with cartouche, slate hip roof, formal lawn parterres.
- f06 / f10: modern neoclassical: double-height arch with archivolt, stepped cornices, black railings.

**Tools**
| Tool | Status | Use today |
|---|---|---|
| `create_column` | phase 4 | `build` → `column` / `colonnade` (`axis_positions` for paired columns) |
| `create_molding` | phase 4 | `build` → `cornice_band`, `sweep_moulding`; `ornament_profile` presets |
| `get_style_dna` | phase 4 | read `styles/<style_key>.json` |
Tools marked *phase 4* are being added to this server (Design DNA tools); until they are listed by the server, use the tool in the right-hand column.

## Sources
- IRC 2021 Chapter 3 – R308.4 safety glazing, R312.1 guards (R312.1.1 height above grade, R312.1.2 36 in,
  R312.1.3 4 in sphere) – https://codes.iccsafe.org/content/IRC2021P2/chapter-3-building-planning
- IRC R312.1 summary – https://www.jaspector.com/codes/irc-2021/ch03-building-planning/
- IBC 2021 §1015.3 guard height 42 in (as adopted, Washington WAC 51-50-1015) – https://app.leg.wa.gov/wac/default.aspx?cite=51-50-1015
- ASHRAE Standard 90.1-2019, §5.5.4.2.1 vertical fenestration area
- Neufert, *Architects' Data*, 4th ed. (2012) – facade proportions, balconies, canopies
- Stone thickness, anchoring threshold, joints, cornice/band proportions: typical practice (rule of thumb);
  confirm with the stone supplier and structural engineer.
- Design DNA analyses in `analysis/villa_facades/` of this repository (2026).
