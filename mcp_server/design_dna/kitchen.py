"""Kitchen checks: work triangle, aisle and heights (NKBA Kitchen Planning Guidelines). Standard library only.

Same limits as the extension calculators kitchen_work_triangle and kitchen_layout_check. Lengths in mm.
"""
from __future__ import annotations

import math

FT, IN = 304.8, 25.4
LEGS_AR = {"sink_cooktop": "المغسلة ← الموقد", "cooktop_fridge": "الموقد ← الثلاجة", "fridge_sink": "الثلاجة ← المغسلة"}
SOURCES = ["NKBA Kitchen Planning Guidelines", "EN 1116 Kitchen furniture - co-ordinating sizes"]


def _check(rule, value, limit, ok, source, message):
    return {"rule": rule, "value": round(value) if isinstance(value, (int, float)) else value, "limit": limit, "ok": bool(ok),
            "source": source, "message": message}


def _band(key, name, value, lo, hi, source, advice=""):
    """A value that must lie between lo and hi (hi None = no upper limit)."""
    ok = value >= lo - 1 and (hi is None or value <= hi + 1)
    limit = f">= {lo} mm" if hi is None else f"{lo}-{hi} mm"
    side = "أقل" if value < lo else "أكثر"
    msg = (f"{name}: {value / 10:g} سم ضمن الحد." if ok
           else f"{name}: {value / 10:g} سم، {side} من المطلوب ({lo / 10:g}{'' if hi is None else f'-{hi / 10:g}'} سم). {advice}".strip())
    return _check(key, value, limit, ok, source, msg)


def check(sink=None, cooktop=None, fridge=None, aisle_mm=None, cooks=1, island_blocks_leg=False, worktop_height_mm=None,
          wall_unit_bottom_mm=None, hood_bottom_mm=None, cooktop_type="gas", base_depth_mm=None, wall_unit_depth_mm=None,
          stool_seat_mm=None, counter_height_mm=None):
    checks, result = [], {}
    if sink and cooktop and fridge:
        legs = {"sink_cooktop": math.dist(sink, cooktop), "cooktop_fridge": math.dist(cooktop, fridge),
                "fridge_sink": math.dist(fridge, sink)}
        total = sum(legs.values())
        for k, v in legs.items():
            ok = 4 * FT - 0.5 <= v <= 9 * FT + 0.5
            why = "قصير: لا تبقى مساحة عمل بينهما" if v < 4 * FT else "طويل: خطوات كثيرة أثناء الطبخ"
            checks.append(_check(f"leg_{k}", v, "1219-2743 mm (4-9 ft)", ok, "NKBA Guideline 3",
                                 f"ضلع {LEGS_AR[k]} = {v / 10:.0f} سم" + (" ضمن الحد." if ok else f"، وهو {why} (المطلوب 122-274 سم).")))
        ok = total <= 26 * FT + 0.5
        checks.append(_check("triangle_total", total, "<= 7925 mm (26 ft)", ok, "NKBA Guideline 3",
                             f"مجموع مثلث العمل {total / 10:.0f} سم" + (" ضمن الحد." if ok else "، أكبر من 792 سم: قرّب الأجهزة.")))
        checks.append(_check("island_cuts_leg", "yes" if island_blocks_leg else "no", "no leg cut by more than 305 mm",
                             not island_blocks_leg, "NKBA Guideline 3",
                             "الجزيرة تقطع أحد أضلاع المثلث: انقل جهازاً إلى الجزيرة أو قصّرها." if island_blocks_leg
                             else "لا شيء يقطع أضلاع المثلث."))
        result = {"legs_mm": {k: round(v) for k, v in legs.items()}, "total_mm": round(total)}
    if aisle_mm is not None:
        need = round((48 if cooks > 1 else 42) * IN)
        checks.append(_band("work_aisle", "عرض ممر العمل", aisle_mm, need, None, "NKBA Guideline 6",
                            f"المطلوب لـ{'طبّاخين' if cooks > 1 else 'طبّاخ واحد'}."))
    if worktop_height_mm is not None:
        checks.append(_band("worktop_height", "ارتفاع سطح العمل", worktop_height_mm, 850, 950, "EN 1116 / NKBA Guideline 25",
                            "القيمة الشائعة 90 سم."))
    if wall_unit_bottom_mm is not None:
        gap = wall_unit_bottom_mm - (worktop_height_mm or 900)
        checks.append(_band("worktop_to_wall_units", "الفراغ بين سطح العمل والخزائن العلوية", gap, 381, None,
                            "NKBA Guideline 25 (15 in)", "الشائع 50-60 سم."))
    if hood_bottom_mm is not None:
        lo, hi = (650, 750) if cooktop_type == "gas" else (550, 700)
        checks.append(_band("hood_above_hob", "ارتفاع الشفاط فوق الموقد", hood_bottom_mm - (worktop_height_mm or 900), lo, hi,
                            "typical practice; the hood manufacturer's instructions govern", "تعليمات الشركة المصنّعة هي الحاكمة."))
    if base_depth_mm is not None:
        checks.append(_band("base_depth", "عمق الخزائن السفلية", base_depth_mm, 580, 650, "EN 1116", "القياسي 60 سم."))
    if wall_unit_depth_mm is not None:
        checks.append(_band("wall_unit_depth", "عمق الخزائن العلوية", wall_unit_depth_mm, 300, 400, "common practice",
                            "الشائع 35 سم حتى لا تصطدم بالرأس."))
    if stool_seat_mm is not None:
        counter = counter_height_mm or worktop_height_mm or 900
        checks.append(_band("stool_to_counter", "الفرق بين سطح الجزيرة ومقعد الكرسي", counter - stool_seat_mm, 230, 330,
                            "common practice (NKBA seating: 24 in per seat)", "لتدخل الركبتان بارتياح."))
    result["ok"] = all(c["ok"] for c in checks)
    failed = [c for c in checks if not c["ok"]]
    return {"result": result, "checks": checks, "sources": SOURCES,
            "summary": "المطبخ مطابق في كل ما فُحص." if not failed
            else f"{len(failed)} من {len(checks)} فحوص غير مطابقة: " + " ".join(c["message"] for c in failed)}
