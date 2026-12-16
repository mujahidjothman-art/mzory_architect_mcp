---
name: mep-coordination
description: Coordinating electrical, lighting, air conditioning, ventilation and plumbing with the structure and the ceilings - vertical shafts, ceiling voids, routes for pipes, drains and cables, bathroom and kitchen exhaust fans, concealed ducted AC and grille positions, drain falls under slabs, sleeves through beams and walls, and clash rules between systems. Use with hvac-air-conditioning, electrical-plumbing-points, lighting-design and gypsum-ceilings. Triggers - MEP, services coordination, shaft, riser, ceiling void, duct, ducted AC, concealed, exhaust fan, extract, ventilation, cable route, pipe route, sleeve, تنسيق الخدمات، الكهرباء والميكانيك، شفت، مجاري هواء، دكت، مكيف مخفي، شفاط، تهوية، مسار الأنابيب، فتحات الخدمات.
---
# MEP coordination (تنسيق الكهرباء والميكانيك والصحي)

> بالعربية: هذه المهارة لا ترسم نقطة واحدة، بل تنسّق الأنظمة كلها مع بعض ومع الهيكل. تحدد مكان الشفتات
> الرأسية، وعمق الفراغ فوق الجبس، ومسارات الدكت والأنابيب والكابلات، وشفاطات الحمام والمطبخ، والمكيف
> المخفي (Ducted) وفتحاته. وتمنع التعارض بين الأنظمة.

## When to use
- After structure and walls, **before** gypsum ceilings and finishes.
- When the user chooses concealed ducted AC, wants hidden pipes, or asks "where do the drains go?".

## Engineering standards
| Item | Value / rule | Source |
|---|---|---|
| Bathroom local exhaust | 50 cfm (≈ 24 L/s) intermittent or 20 cfm (≈ 10 L/s) continuous | IRC 2021 Table M1505.4.4 / ASHRAE 62.2 |
| Kitchen local exhaust | 100 cfm (≈ 47 L/s) intermittent (range hood) | IRC 2021 Table M1505.4.4 / ASHRAE 62.2 |
| Exhaust discharge | to outdoors, never into the roof void or ceiling void | IRC 2021 §M1501.1 |
| Drain gradient (100 mm) | 1:40 typical; 1:80 minimum with at least one WC | Approved Document H (England) Table 6 |
| Access to drains | cleanouts at bends/changes; inspection chambers outside | Approved Document H |
| Ceiling void for ducted AC | duct + insulation + hangers, typically 300–400 mm under the beam soffit | manufacturer data (Daikin ceiling unit ≥ 350 mm), typical practice |
| Supply/return grilles | supply along the window wall or long side, return away from supply | typical practice |
| Separation | power cables away from water pipes; no pipes above electrical panels | typical practice; IEC 60364 |

## Expert rules
- **Stack the wet rooms** vertically (bathrooms over bathrooms, kitchen over kitchen) and give them a
  shared vertical **shaft** (≥ 600×400 mm for a villa) next to a column, with an access panel.
- **Choose the ceiling level from the deepest service**, then check against beams:
  ceiling = beam soffit − (deepest service + 50 mm). A ducted unit usually decides it.
- **Ducts run parallel to beams**, crossing them only where the engineer allows a sleeve. Never under a
  drop beam in a corridor of 2.4 m height.
- **Drains have priority** (they need falls). Then ducts (big), then water pipes, then cables (flexible).
- **Every bathroom without an openable window needs a fan**; ducts to the facade or the roof, with a
  back-draft flap. Kitchens: hood ducted outside, not recirculating, for Kurdish cooking.
- **Split AC condensate**: route to a floor drain or a roof gutter; never drip on the facade.
- **Electrical**: distribution board in a dry, accessible place (entrance/stair hall), not in a bathroom
  or under the stair water tank line.

## Tools
Room-level loads and points come from the specialist calculators:
```json
{"tool": "calculate", "calculator": "ac_cooling_load",
 "params": {"length": 6000, "width": 4500, "ceiling_height": 3000, "room_type": "living", "occupants": 4}}
```
```json
{"tool": "calculate", "calculator": "plumbing_points", "params": {}}
```
```json
{"tool": "calculate", "calculator": "ceiling_drop_guide", "params": {}}
```
Model a shaft, a duct or a pipe run as tagged boxes so they show in clash checks:
```json
{"tool": "build", "builder": "generic_box",
 "params": {"origin": [4200, 3000, 0], "size": [600, 400, 6600], "material": "#9AA4AD", "tag": "plumbing",
            "name": "Shaft SH-1 600x400"}}
```
```json
{"tool": "build", "builder": "generic_box",
 "params": {"origin": [1000, 2000, 2650], "size": [4000, 400, 250], "material": "#C9CED3", "tag": "ceilings",
            "name": "Duct supply 400x250"}}
```
Then run the clash scripts of `model-quality-control` for services × structure.

## Procedure
1. Mark the wet rooms and stack them; place the shafts (`generic_box`, tag `plumbing`).
2. Decide the AC system per floor (split or ducted). For ducted: unit in the corridor/bath ceiling,
   supply/return grilles, duct boxes along beams.
3. Exhaust fans for every internal bathroom; hood duct for the kitchen.
4. Drain routes from each fixture to the shaft with falls; check the slab depth / drop needed.
5. Set the ceiling levels (`ceiling_drop_guide`) and build the gypsum ceilings.
6. Run `model-quality-control` clash checks; fix; `capture_view` with the ceiling tag hidden.

## Common mistakes
- Ducted AC chosen after the ceilings are built: no space under the beams.
- Bathroom fan discharging into the ceiling void. WC far from any shaft (long flat drain).
- Cables and water pipes sharing one chase.

## Sources
- ICC – IRC 2021 Chapter 15, Table M1505.4.4 (minimum local exhaust) – https://codes.iccsafe.org/content/IRC2021P2
- ASHRAE Standard 62.2 – Ventilation and acceptable indoor air quality in residential buildings – https://www.ashrae.org/technical-resources/bookstore/standards-62-1-62-2
- Approved Document H – Drainage and waste disposal (England) – https://www.gov.uk/government/publications/drainage-and-waste-disposal-approved-document-h
- Daikin ceiling-unit application data (ceiling void ≥ 350 mm) – https://www.manualslib.com/manual/1117838/Daikin-Ff-C.html?page=15
- Local rule: the MEP engineer's design and Kurdistan Region regulations take precedence.
