---
name: ornament-fabrication
description: Turning ornament into manufacturable parts - CNC (3-axis relief from STL / 16-bit heightmap), hot-wire EPS profiles (DXF), mould masters and GRC / gypsum casting, stone carving - with tool reach, coat loss, steep walls, piece splitting in quiet zones, weight, machine time, joints and the approval register. Part of the architectural-ornamentation engine. Triggers - CNC, STL, heightmap, DXF, hot wire, mould, casting, GRC, EPS, fabrication, shop drawing, تصنيع، سي إن سي، قالب، صب، فلين، جي آر سي، ملف STL، قطع بالسلك الحار.
---
# Ornament fabrication (تصنيع الزخارف)

> بالعربية: هذه المهارة تحوّل الزخرفة إلى قطع يمكن تصنيعها.
> - **ملفات الماكينة:** STL وخريطة ارتفاع 16-bit لماكينة الـ CNC، وملف DXF للقطع بالسلك الحار وتحديد الحدود.
> - **فحص قابلية التصنيع:** هل تصل فريزة الماكينة إلى أدق حفرة؟ وهل تملأ طبقة التلبيس الحفر الدقيقة؟ وهل الجدران
>   شديدة الانحدار تعيق فك القالب؟
> - **التقطيع والتنفيذ:** تقطيع القطع الكبيرة عند المناطق الهادئة من الزخرفة، مع الوزن وزمن التشغيل.

## Engineering standards
| Item | Value | Source |
|---|---|---|
| EPS | EN 13163; ETICS board density ≤ 25 kg/m³, TR100, Euroclass E | Caparol PS 032 datasheet |
| EPS coating | alkali-resistant glass-fibre mesh ~160 g/m² in 4-5 mm base coat; armour mesh ~335 g/m² in impact zones | EAD 040083 ETAs |
| Fire | combustible cladding banned on external walls of relevant buildings ≥ 18 m (England) | Building Regulations 2010 reg. 7(2) |
| Coat loss (engine rule) | grooves < 2.5 × coat fill up; raised details < 4 × coat round off | estimate |
| Tool reach (engine rule) | grooves narrower than the ball-nose diameter are cut wider / shallower | machining geometry |
| Steep walls | > 75° on more than ~8 % of the area → draft / silicone mould / smaller stepover | practice (estimate) |

## Routes
| Material (`fabrication.material`) | Process | Max piece default | Notes |
|---|---|---|---|
| `eps` | CNC / hot-wire, then mesh + coat | 1200 × 1000 | exterior, light; coat-safe detail only |
| `pu_foam` | CNC | 1200 × 2400 | crisp detail; carving or mould master |
| `grc` | cast from a mould milled from the STL | 2000 × 1500 | 13 mm skin (estimate), heavy, A1 / A2 class |
| `gypsum` | fibrous plaster cast | 1200 × 1200 | interior ceilings and walls |
| `stone` | CNC + hand finishing | 1000 × 800 | heaviest; slow feed |
| `mdf` / `wood` | CNC | 1220 × 2440 / 600 × 2400 | interior only |

## Expert rules
1. **Design at the fabrication scale**: run `ornament_generate` with the real `fabrication` before approval;
   fix every warning (enlarge, deepen grooves, change material) rather than hoping the workshop will.
2. **Joints in quiet zones**: the engine places cut lines in the lowest-relief band (DXF layer ORNAMENT_JOINTS);
   check them against the facade joints.
3. **One master, many casts**: for repeats, mill one PU or MDF master from the STL, cast GRC / gypsum.
4. **Tolerances are the fabricator's**: they stay in `unresolved_checks` until confirmed.
5. **Fixing is engineered**: weight and projection go to the engineer; `eps_moulding_check` gives only the class.

## Tools
```json
{"tool": "ornament_generate", "motif": "festoon", "component_id": "AO-FESTOON-FAB-01", "detail": "high",
 "params": {"width": 1800}, "place": false,
 "fabrication": {"material": "eps", "tool_diameter": 6, "max_piece": [1200, 1000], "coat_mm": 3}}
```

```json
{"tool": "ornament_generate", "motif": "rosette", "component_id": "AO-ROSE-MASTER-01", "detail": "high",
 "params": {"width": 500, "petals": 12, "layers": 3}, "place": false,
 "fabrication": {"material": "pu_foam", "tool_diameter": 3, "stepover_ratio": 0.08}}
```

```json
{"tool": "ornament_profile", "preset": "ionic_cornice", "module_mm": 200, "dxf": true}
```

```json
{"tool": "calculate", "calculator": "eps_moulding_check",
 "params": {"profile": "crown_cornice", "scale": 1.2, "length": 40, "building_height": 12, "viewing_distance": 15}}
```

## Output package
See `architectural-ornamentation/references/output-package.md` (preview, 16-bit heightmap + JSON, STL, DXF with
joints, manifest).

## Common mistakes
- Fine veins on coated EPS - they disappear under the coat.
- A 10 mm tool for 3 mm grooves.
- Pieces larger than the block / bed / mould / truck.
- Treating the model or render as fabrication approval.

## Sources
- Caparol Capatect PS 032 (EN 13163): https://caparol.de/en/product-range/facade-and-insulation-technology/etics-insulating-board/insulating-board-of-polystyrene-hard-foam/capatect-ps-daemmplatte-032-dalmatiner-155156157
- ETA-07/0280 to EAD 040083-00-0404: https://www.fassabortolo.it/documents/10179/489895/DE_ETA+07-0280+FASSATHERM+CLASSIC.pdf/67677e54-cbc8-4e83-b4ec-85be2b818193
- Building Regulations 2010 reg. 7: https://www.legislation.gov.uk/uksi/2010/2214/regulation/7
