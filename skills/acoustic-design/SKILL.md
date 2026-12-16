---
name: acoustic-design
description: Sound in houses, apartments and offices - airborne sound insulation of walls and floors (STC / Rw), impact sound between floors (IIC, floating screed), which wall and partition build-ups reach which rating, doors and windows as weak points, quiet bedroom planning (away from the street, the generator, AC outdoor units, the stair and the lift), reverberation in large halls, majlis and open-plan offices (Sabine), and acoustic ceilings and panels. Uses partition, wall, floor_finish, gypsum_ceiling, wall_panelling, curtains and rug. Triggers - acoustic, sound insulation, soundproof, noise, STC, Rw, IIC, impact noise, echo, reverberation, home cinema, majlis acoustics, عزل صوتي، ضوضاء، صدى، ارتداد الصوت، صوت الخطوات، سينما منزلية، صوتيات القاعة.
---
# Acoustic design (العزل الصوتي ومعالجة الصوت)

> بالعربية: تمنع هذه المهارة انتقال الصوت بين الشقق والغرف، سواء صوت الكلام أو صوت الخطوات من الطابق
> الأعلى. تختار نوع الجدار أو القاطع المناسب، وتبعد غرف النوم عن مصادر الضجيج كالشارع والمولدة والمكيفات.
> وتعالج الصدى في الصالات الكبيرة والديوان والمكاتب المفتوحة.

## When to use
- Apartments and mixed-use buildings (separating walls and floors), bedrooms next to living/majlis or the
  street, home cinemas, large halls and open-plan offices.
- With `walls` / `gypsum-ceilings` / `floors-and-finishes` while choosing build-ups.

## Engineering standards
| Item | Value / rule | Source |
|---|---|---|
| Walls and floors between dwelling units (airborne) | STC ≥ 50 lab (≥ 45 field) | IBC 2021 §1206.2 |
| Floor-ceilings between dwelling units (impact) | IIC ≥ 50 lab (≥ 45 field) | IBC 2021 §1206.3 |
| Better-quality housing | STC / IIC 55 ("market rate") to 60 ("luxury") | WoodWorks / HUD-based guidance |
| Bedroom night noise | ≈ 30 dB(A) LAeq inside for good sleep | WHO *Guidelines for Community Noise* (1999) |
| Reverberation time | RT60 = 0.161 · V / A (V room volume m³, A absorption m² Sabine) | Sabine formula (physics) |
| Typical targets | living/majlis 0.5–0.7 s; meeting room 0.6–0.8 s; home cinema 0.3–0.5 s | typical practice |
| Typical ratings (estimate) | 100 mm block plastered ≈ STC 40–45; 200 mm block plastered ≈ 45–50; single-stud gypsum 2×12.5 + mineral wool ≈ 45–50; double stud / two layers each side ≈ 55+ | typical practice – use tested manufacturer data |

## Expert design rules
- **Mass, airtightness, decoupling**: heavy walls, no gaps (sockets back-to-back are leaks), and two separate
  leaves where high ratings are needed. A crack or an open duct ruins a good wall.
- **The door is the weak point**: a hollow-core door is ≈ STC 20; bedrooms and offices need solid-core doors
  with seals. Sliding windows leak sound more than casements.
- **Plan away from noise**: bedrooms not on the street side or next to the generator, AC outdoor units, water
  pumps, lift or stair; storerooms and wardrobes act as buffers.
- **Impact noise** is stopped at the floor, not the ceiling below: a floating screed on a resilient layer
  (≈ 5–10 mm) or carpet/rugs; tiles glued straight onto the slab are loud.
- **Echo**: big majlis and halls with marble floors and plaster walls sound harsh. Add absorption: curtains,
  rugs, upholstered seating, timber slat panels with felt behind, or a perforated gypsum ceiling.
- **Services**: wrap soil pipes in bedrooms with acoustic lagging; mount pumps and AC units on rubber pads
  (`ac_outdoor_unit` roof mount already does).

## Builders and calculators
```json
{"tool": "build", "builder": "partition",
 "params": {"start": [0, 0], "end": [4500, 0], "system": "gypsum_100", "height": 3000, "name": "P-bed acoustic"}}
```

```json
{"tool": "build", "builder": "wall_panelling",
 "params": {"origin": [0, 0, 0], "length": 4000, "height": 2400}}
```

```json
{"tool": "build", "builder": "rug",
 "params": {"origin": [1000, 1000, 0], "size": [3000, 2000]}}
```
Worked reverberation (by hand): a 8×6×3.2 m majlis = 154 m³. Hard finishes give A ≈ 0.03 × 220 m² ≈ 7 m² →
RT ≈ 0.161 × 154 / 7 ≈ **3.5 s** (echoey). Adding a 20 m² rug (α ≈ 0.4), 15 m² curtains (α ≈ 0.5) and
upholstered seats (≈ 8 m²) brings A to ≈ 30 m² → **≈ 0.8 s**. Absorption coefficients are typical values.

## Procedure
1. Mark the noise sources (street, generator, pumps, AC, stair, lift) and the quiet rooms on the plan.
2. Choose wall/floor build-ups to the targets; note the required STC/IIC on `text_label`s.
3. Specify doors (solid core + seals) and windows (laminated or double glazing on the street side).
4. Large rooms: estimate RT60, then add absorbent finishes with the furniture and panelling builders.
5. Run `model-quality-control` for back-to-back sockets and pipes in separating walls.

## Common mistakes
- A gypsum partition stopped at the false ceiling: sound passes over it through the void.
- Bedroom above the generator room or next to the lift shaft.
- Marble everywhere in a large majlis with no soft surfaces.

## Sources
- Commercial Acoustics – IBC §1206 sound transmission requirements explained (STC 50 / IIC 50) – https://commercial-acoustics.com/sound-advice/ibc-1206-sound-transmission-requirements/
- American Wood Council – TR15 (IBC §1206: STC/IIC 50 lab, 45 field) – https://awc.org/wp-content/uploads/2021/12/AWC-TR15-1901.pdf
- WoodWorks – Acoustics solutions paper (entry 50 / market 55 / luxury 60) – https://www.woodworks.org/wp-content/uploads/Acoustics_Solutions_Paper.pdf
- WHO – *Guidelines for Community Noise* (1999) – https://www.who.int/publications/i/item/a68672
- ISO 717-1:2020 (airborne sound insulation rating, Rw)
- Local rule: Iraqi codes and the building's own acoustic consultant (for halls and cinemas) take precedence.
