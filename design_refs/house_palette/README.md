# house_palette — صورك للألوان

ضع هنا صور التصاميم التي تحب ألوانها (مثلاً 34 صورة jpg أو png أو webp)، صورة الغرفة فقط بلا نصوص أو أشرطة سوداء،
وفي ضوء النهار إن أمكن. ثم:

```
python scripts/build_color_system.py design_refs/house_palette
```

أو من Claude: الأداة `build_color_system` مع `folder` = المسار الكامل لهذا المجلد (و `apply: true` إذا كان سكتش أب مفتوحاً).

النتيجة `color_system.json` هنا: عائلات لونية (جدران، أقمشة، خشب، لون مميز، معدن) تقرؤها `house_palette` و
`varied_furniture` و `wall_decor`. المهارة: `skills/house-color-system/SKILL.md`.

The images themselves are not committed (they belong to their authors); `color_system.json` may be committed.
