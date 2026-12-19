"""Model quality control: furniture against doors (swing area + approach zone) and furniture against
furniture. Geometry runs here; the SketchUp side only scans the model (command `qc_scan`).

Zones, all in millimetres, axis-aligned boxes in plan:
  * door swing    - exact, from the plan's door arcs (import_dxf_plan), or, for doors found in the
                    model whose swing side is unknown, one leaf deep on BOTH sides (conservative);
  * door approach - a clear strip in front of the door on both sides of the wall, 600 mm deep by
                    default (Neufert: about 600 mm of standing room in front of a door; raise it to
                    1220-1525 mm for wheelchair users, ADA 2010 404.2.4).
Standard library only.
"""
from __future__ import annotations

import json

APPROACH_MM = 600
MIN_OVERLAP_MM = 50     # smaller overlaps are touching faces, not clashes
FLAT_MM = 40            # rugs and other flat items are ignored
LEVEL_BAND_MM = (-300, 1800)  # a zone applies to furniture standing from z0-300 to z0+1800


def overlap(a, b):
    """Overlap (dx, dy) of two boxes [x0, y0, x1, y1]; negative = apart."""
    return min(a[2], b[2]) - max(a[0], b[0]), min(a[3], b[3]) - max(a[1], b[1])


def _box(bounds):
    mn, mx = bounds["min"], bounds["max"]
    return [mn[0], mn[1], mx[0], mx[1]], mn[2], mx[2]


def zones_from_model_doors(doors, approach=APPROACH_MM):
    """Doors found in the model (world bounds). The long horizontal side is the opening; the swing
    side is unknown, so each side gets max(leaf, approach)."""
    zones = []
    for d in doors:
        (x0, y0, x1, y1), z0, _ = _box(d["bounds_mm"])
        w, t = x1 - x0, y1 - y0
        along_x = w >= t
        width = w if along_x else t
        leaf = width if width < 1100 else width / 2.0
        depth = max(leaf, approach)
        if along_x:
            boxes = [[x0, y0 - depth, x1, y0], [x0, y1, x1, y1 + depth]]
        else:
            boxes = [[x0 - depth, y0, x0, y1], [x1, y0, x1 + depth, y1]]
        for b in boxes:
            zones.append({"kind": "door", "box": b, "z": z0, "door": d.get("name", "Door"), "door_id": d.get("id")})
    return zones


def zones_from_plan(plan, origin=(0, 0), levels=None, approach=APPROACH_MM):
    """Exact swings from the plan's door arcs plus approach strips on both sides of every door."""
    levels = levels or plan.get("levels_mm") or {}
    ox, oy = origin
    zones = []
    for name, fl in plan["floors"].items():
        z = levels.get(name, 0)
        for s in fl["door_swings"]:
            x0, y0, x1, y1 = s["box"]
            zones.append({"kind": "swing", "box": [x0 + ox, y0 + oy, x1 + ox, y1 + oy], "z": z,
                          "door": f"{name} swing at {s['hinge']}"})
        for w in fl["walls"]:
            t = w["t"] / 2.0
            for o in w["openings"]:
                if o["type"] != "door":
                    continue
                if w["dir"] == "h":
                    b = [o["from"], w["c"] - t - approach, o["to"], w["c"] + t + approach]
                else:
                    b = [w["c"] - t - approach, o["from"], w["c"] + t + approach, o["to"]]
                zones.append({"kind": "approach", "box": [b[0] + ox, b[1] + oy, b[2] + ox, b[3] + oy], "z": z,
                              "door": f"{name} door {o['from']:.0f}-{o['to']:.0f}"})
    return zones


def check(furniture, zones, min_overlap=MIN_OVERLAP_MM, flat=FLAT_MM, overlaps=True):
    """Issues: furniture inside door zones, and furniture overlapping furniture on the same level."""
    items = []
    for f in furniture:
        if not f.get("bounds_mm"):
            continue
        box, z0, z1 = _box(f["bounds_mm"])
        if z1 - z0 < flat:
            continue
        items.append({"id": f.get("id"), "name": f.get("name") or f.get("definition") or "item", "box": box,
                      "z0": z0, "z1": z1})
    issues = []
    for it in items:
        for zn in zones:
            if not zn["z"] + LEVEL_BAND_MM[0] <= it["z0"] <= zn["z"] + LEVEL_BAND_MM[1]:
                continue
            ox, oy = overlap(it["box"], zn["box"])
            if ox > min_overlap and oy > min_overlap:
                what = {"swing": "داخل مسار دوران الباب", "approach": "في منطقة الوقوف أمام الباب",
                        "door": "يسدّ الباب (مسار الدوران أو الوقوف)"}[zn["kind"]]
                issues.append({"type": "door_" + zn["kind"], "item_id": it["id"], "item": it["name"], "door": zn["door"],
                               "overlap_mm": [round(ox), round(oy)],
                               "message": f"{it['name']} {what}: {zn['door']} (تداخل {round(ox)}×{round(oy)} مم)"})
    if overlaps:
        for i, a in enumerate(items):
            for b in items[i + 1:]:
                if a["z1"] <= b["z0"] or b["z1"] <= a["z0"]:
                    continue
                ox, oy = overlap(a["box"], b["box"])
                if ox > min_overlap and oy > min_overlap:
                    issues.append({"type": "furniture_overlap", "item_id": a["id"], "item": a["name"],
                                   "other_id": b["id"], "other": b["name"], "overlap_mm": [round(ox), round(oy)],
                                   "message": f"{a['name']} متداخل مع {b['name']} ({round(ox)}×{round(oy)} مم)"})
    return issues


SIDE_AR = {"floor": "الأرضية", "ceiling": "السقف", "wall": "الجدار"}


def floating(pieces):
    """Pieces that touch neither floor, ceiling, wall nor another object (qc_scan -> floating)."""
    issues = []
    for p in pieces or []:
        name, gap = p.get("name") or "item", p.get("gap_mm")
        where = (f"أقرب سند هو {SIDE_AR.get(p.get('side'), p.get('side'))} على بُعد {gap:g} مم" if gap is not None else "لا يوجد أي سند قريب")
        issues.append({"type": "floating", "item_id": p.get("id"), "item": name, "side": p.get("side"), "gap_mm": gap,
                       "message": f"{name} غير مثبّت ومعلّق في الهواء: {where}."})
    return issues


def run(args, call_sketchup):
    """MCP tool `qc_check`."""
    approach = float(args.get("approach_mm") or APPROACH_MM)
    scan = call_sketchup("qc_scan", {k: args[k] for k in ("furniture_tags", "door_pattern") if k in args})
    if args.get("plan_json"):
        with open(args["plan_json"], encoding="utf-8") as fh:
            plan = json.load(fh)
        zones = zones_from_plan(plan, plan.get("origin_mm") or [0, 0], plan.get("levels_mm"), approach)
        source = "plan"
    else:
        zones = zones_from_model_doors(scan["doors"], approach)
        source = "model"
    issues = check(scan["furniture"], zones, overlaps=args.get("overlaps", True))
    issues += floating(scan.get("floating"))
    return {
        "ok": not issues, "door_source": source, "doors_in_model": len(scan["doors"]),
        "zones": len(zones), "furniture": len(scan["furniture"]), "issues": issues,
        "summary": ("لا مشاكل: كل الأثاث بعيد عن مسارات الأبواب، ولا تداخل بين القطع، وكل قطعة مثبّتة على سند."
                    if not issues else f"{len(issues)} مشكلة: انقل القطع المذكورة ثم أعد qc_check."),
        "note": ("أبواب النموذج لا تحمل اتجاه الدوران، لذلك يُفحص الجانبان (احتياطي). للدقة الكاملة مرّر plan_json "
                 "من import_dxf_plan." if source == "model" else "مسارات الدوران من أقواس الأبواب في المخطط."),
    }
