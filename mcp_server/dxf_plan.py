"""Read a 2D architectural plan (DXF) and turn it into walls, openings, door swings and room labels,
then optionally build the walls in SketchUp with the `wall` builder.

Drawing conventions (all configurable through `layers`):
  * walls   - two parallel lines per wall on the exterior / interior wall layers;
  * doors   - a swing arc per leaf on the door layer (centre = hinge, radius = leaf width);
  * windows - lines along the wall, inside the wall gap, on the window layer;
  * rooms   - TEXT / MTEXT labels on the text layer.
Several floors drawn side by side or one above the other in one drawing are told apart by a
rectangle per floor (`floors`), each with the offset that brings it back onto the ground-floor grid.

All thresholds are given in millimetres; drawing units come from $INSUNITS (or `unit_mm`).
Needs the optional package ezdxf:  pip install ezdxf   (or: uv sync --extra dxf).
"""
from __future__ import annotations

import json
import math
import os
from collections import defaultdict

DEFAULT_LAYERS = {
    "ext": "A-WALL-EXT", "int": "A-WALL-INT", "door": "A-DOOR", "window": "A-WIND", "text": "A-TEXT",
}
INSUNITS_MM = {1: 25.4, 2: 304.8, 4: 1.0, 5: 10.0, 6: 1000.0}

# Opening defaults used when the plan has no elevations. Each one is a professional assumption
# (reported as such): heights after Neufert / common practice in Iraq; change them per project.
OPENING_RULES = {
    "ext_window": {"height": 2400, "sill": 600, "arched_max_width": 1600, "style": "casement"},
    "int_window": {"height": 1500, "sill": 900},
    "garage_gate_min_width": 1900, "garage_gate": {"height": 2700, "style": "double", "arched": True},
    "main_door_min_width": 1500, "main_door": {"height": 3000, "style": "double"},
    "ext_door": {"height": 2500, "style": "glazed"},
    "int_door": {"height": 2200, "style": "panel6"},
    "opening": {"height": 2400},
    "min_opening_width": 550,  # narrower gaps are T-junctions of walls, not openings
}


class PlanError(Exception):
    """Raised with a message meant for the user (Arabic + English)."""


def _ezdxf():
    try:
        import ezdxf  # noqa: PLC0415 - optional dependency
    except ImportError as e:
        raise PlanError("مكتبة ezdxf غير مثبتة: نفّذ  pip install ezdxf  ثم أعد المحاولة "
                        "(ezdxf is not installed: pip install ezdxf).") from e
    return ezdxf


def _segments(msp, layer):
    out = []
    for e in msp.query(f'LINE[layer=="{layer}"]'):
        out.append(((e.dxf.start.x, e.dxf.start.y), (e.dxf.end.x, e.dxf.end.y)))
    for e in msp.query(f'LWPOLYLINE[layer=="{layer}"]'):
        pts = [(p[0], p[1]) for p in e.get_points("xy")]
        if e.closed and pts:
            pts.append(pts[0])
        out += list(zip(pts, pts[1:]))
    for e in msp.query(f'POLYLINE[layer=="{layer}"]'):
        pts = [(v.dxf.location.x, v.dxf.location.y) for v in e.vertices]
        if e.is_closed and pts:
            pts.append(pts[0])
        out += list(zip(pts, pts[1:]))
    return out


def _orient(seg, tol):
    (x1, y1), (x2, y2) = seg
    if abs(y1 - y2) < tol:
        return "h", (y1 + y2) / 2, min(x1, x2), max(x1, x2)
    if abs(x1 - x2) < tol:
        return "v", (x1 + x2) / 2, min(y1, y2), max(y1, y2)
    return None  # sloped walls are not supported yet


def pair_walls(segments, tmin, tmax, tol, min_len):
    """Pair parallel lines facing each other into wall pieces: dir, centre, thickness, from, to."""
    pieces = []
    for kind in ("h", "v"):
        ls = sorted((o for o in (_orient(s, tol) for s in segments) if o and o[0] == kind and o[3] - o[2] > min_len),
                    key=lambda o: o[1])
        seen = set()
        for i, a in enumerate(ls):
            best = None
            for j, b in enumerate(ls):
                if j == i:
                    continue
                d = b[1] - a[1]
                if not tmin <= d <= tmax:
                    continue
                lo, hi = max(a[2], b[2]), min(a[3], b[3])
                if hi - lo < min_len:
                    continue
                if best is None or d < best[0]:
                    best = (d, lo, hi)
            if best:
                d, lo, hi = best
                key = (kind, round(a[1] + d / 2, 6), round(lo, 6), round(hi, 6))
                if key not in seen:
                    seen.add(key)
                    pieces.append({"dir": kind, "c": a[1] + d / 2, "t": d, "a": lo, "b": hi})
    return pieces


def merge_runs(pieces, gap_max, tol):
    """Collinear pieces of the same thickness become one run; the gaps between them are openings."""
    groups = defaultdict(list)
    for w in pieces:
        groups[(w["dir"], round(w["c"] / tol), round(w["t"] / tol))].append(w)
    runs = []
    for ws in groups.values():
        ws.sort(key=lambda w: w["a"])
        cur = dict(ws[0], gaps=[])
        for w in ws[1:]:
            if w["a"] <= cur["b"] + tol:
                cur["b"] = max(cur["b"], w["b"])
            elif w["a"] - cur["b"] <= gap_max:
                cur["gaps"].append([cur["b"], w["a"]])
                cur["b"] = w["b"]
            else:
                runs.append(cur)
                cur = dict(w, gaps=[])
        runs.append(cur)
    return runs


def _door_arcs(msp, layer):
    arcs = []
    for e in msp.query(f'ARC[layer=="{layer}"]'):
        c, r = e.dxf.center, e.dxf.radius
        a0, a1 = e.dxf.start_angle, e.dxf.end_angle
        if a1 < a0:
            a1 += 360
        pts = [(c.x, c.y)] + [(c.x + r * math.cos(math.radians(a0 + (a1 - a0) * i / 12)),
                                c.y + r * math.sin(math.radians(a0 + (a1 - a0) * i / 12))) for i in range(13)]
        xs, ys = [p[0] for p in pts], [p[1] for p in pts]
        arcs.append({"hinge": [c.x, c.y], "leaf": r, "box": [min(xs), min(ys), max(xs), max(ys)]})
    return arcs


def _texts(msp, layer):
    out = []
    for e in msp.query(f'TEXT MTEXT[layer=="{layer}"]'):
        t = e.dxf.text if e.dxftype() == "TEXT" else e.plain_text()
        t = " ".join(t.split())
        if t:
            out.append({"text": t, "x": e.dxf.insert.x, "y": e.dxf.insert.y})
    return out


def read_plan(path, floors=None, layers=None, unit_mm=None, ext_thickness_mm=(180, 320),
              int_thickness_mm=(70, 170), gap_max_mm=3200, tol_mm=20):
    """Read the plan. Returns a dict in MILLIMETRES, each floor already moved by its offset:
    {"unit_mm", "floors": {name: {"walls": [...], "door_swings": [...], "rooms": [...]}}}.
    floors: [{"name": "GF", "window": [x0, y0, x1, y1], "offset": [dx, dy]}] in drawing units;
    default = one floor "F0" covering the whole drawing."""
    if not os.path.isfile(path):
        raise PlanError(f"ملف المخطط غير موجود: {path} (plan file not found)")
    ezdxf = _ezdxf()
    try:
        doc = ezdxf.readfile(path)
    except Exception as e:  # noqa: BLE001 - ezdxf raises several types
        raise PlanError(f"تعذّرت قراءة ملف DXF: {e} (cannot read DXF; save the DWG as DXF first)") from e
    msp = doc.modelspace()
    lay = dict(DEFAULT_LAYERS, **(layers or {}))
    present = {ly.dxf.name for ly in doc.layers}
    missing = [lay[k] for k in ("ext", "int") if lay[k] not in present]
    if len(missing) == 2:
        raise PlanError("لا توجد طبقات جدران بالأسماء %s في الملف. الطبقات الموجودة: %s "
                        "(wall layers not found; pass `layers`)." % (missing, sorted(present)[:40]))
    u = float(unit_mm or INSUNITS_MM.get(doc.units, 0) or 0)
    if not u:
        ext = msp.query("LINE")
        span = max((abs(e.dxf.end.x - e.dxf.start.x) for e in ext), default=0)
        u = 1000.0 if span < 500 else 1.0  # an unlabelled drawing a few hundred units wide is in metres
    k = 1.0 / u  # mm -> drawing units
    tol = tol_mm * k

    ext_segs, int_segs = _segments(msp, lay["ext"]), _segments(msp, lay["int"])
    wind = [o for o in (_orient(s, tol) for s in _segments(msp, lay["window"])) if o]
    arcs = _door_arcs(msp, lay["door"])
    door_pts = []
    for e in msp.query(f'LINE[layer=="{lay["door"]}"]'):
        door_pts += [(e.dxf.start.x, e.dxf.start.y), (e.dxf.end.x, e.dxf.end.y)]
    door_pts += [tuple(a["hinge"]) for a in arcs]
    texts = _texts(msp, lay["text"])

    if not floors:
        floors = [{"name": "F0", "window": [-1e12, -1e12, 1e12, 1e12], "offset": [0, 0]}]

    def inside(win, pts):
        return all(win[0] <= x <= win[2] and win[1] <= y <= win[3] for x, y in pts)

    result = {"unit_mm": u, "source": os.path.basename(path), "layers": lay, "floors": {}}
    for f in floors:
        win, (ox, oy) = f["window"], f.get("offset", [0, 0])
        walls = []
        for kind, segs, (t0, t1) in (("ext", ext_segs, ext_thickness_mm), ("int", int_segs, int_thickness_mm)):
            pieces = pair_walls([s for s in segs if inside(win, s)], t0 * k, t1 * k, tol, 50 * k)
            for r in merge_runs(pieces, gap_max_mm * k, tol):
                ops = []
                for g0, g1 in r["gaps"]:
                    mid = (g0 + g1) / 2
                    px, py = (mid, r["c"]) if r["dir"] == "h" else (r["c"], mid)
                    is_win = any(d == r["dir"] and abs(c - r["c"]) < 200 * k and a >= g0 - 60 * k and b <= g1 + 60 * k
                                 and b - a > 300 * k for d, c, a, b in wind)
                    reach = (g1 - g0) / 2 + 600 * k
                    is_door = any(math.hypot(x - px, y - py) < reach for x, y in door_pts)
                    ops.append({"type": "window" if is_win else ("door" if is_door else "opening"),
                                "from": g0, "to": g1})
                walls.append({"kind": kind, "dir": r["dir"], "c": r["c"], "t": r["t"], "a": r["a"], "b": r["b"],
                              "openings": ops})
        # move to the ground-floor grid and convert to mm
        sh = {"h": (oy, ox), "v": (ox, oy)}
        for w in walls:
            dc, da = sh[w["dir"]]
            w["c"] = round((w["c"] - dc) * u, 1)
            w["t"] = round(w["t"] * u, 1)
            w["a"], w["b"] = round((w["a"] - da) * u, 1), round((w["b"] - da) * u, 1)
            for o in w["openings"]:
                o["from"], o["to"] = round((o["from"] - da) * u, 1), round((o["to"] - da) * u, 1)
        swings = [{"hinge": [round((a["hinge"][0] - ox) * u, 1), round((a["hinge"][1] - oy) * u, 1)],
                   "leaf": round(a["leaf"] * u, 1),
                   "box": [round((a["box"][0] - ox) * u, 1), round((a["box"][1] - oy) * u, 1),
                           round((a["box"][2] - ox) * u, 1), round((a["box"][3] - oy) * u, 1)]}
                  for a in arcs if inside(win, [a["hinge"]])]
        rooms = [{"text": t["text"], "x": round((t["x"] - ox) * u, 1), "y": round((t["y"] - oy) * u, 1)}
                 for t in texts if inside(win, [(t["x"], t["y"])])]
        result["floors"][f["name"]] = {"walls": walls, "door_swings": swings, "rooms": rooms}
    return result


def _centre(walls):
    ext = [w for w in walls if w["kind"] == "ext"] or walls
    if not ext:
        return 0.0, 0.0
    xs, ys = [], []
    for w in ext:
        m = (w["a"] + w["b"]) / 2
        xs.append(m if w["dir"] == "h" else w["c"])
        ys.append(w["c"] if w["dir"] == "h" else m)
    return (min(xs) + max(xs)) / 2, (min(ys) + max(ys)) / 2


def wall_params(floor, origin=(0, 0), base_z=0, height=3000, rules=None, name_prefix="", min_len_mm=300):
    """Parameters for the `wall` builder, one dict per wall run of a floor returned by read_plan.
    Exterior walls run so that the outside is on the right of start->end (the builder's convention)."""
    r = dict(OPENING_RULES, **(rules or {}))
    cx, cy = _centre(floor["walls"])
    out = []
    for i, w in enumerate(floor["walls"]):
        if w["b"] - w["a"] < min_len_mm:
            continue
        ext = w["kind"] == "ext"
        if not ext:
            fwd = True
        elif w["dir"] == "h":
            fwd = w["c"] < cy   # south wall runs +x: outside (-y) on the right
        else:
            fwd = w["c"] > cx   # east wall runs +y: outside (+x) on the right
        a, b, c = w["a"], w["b"], w["c"]
        pa, pb = ((a, c), (b, c)) if w["dir"] == "h" else ((c, a), (c, b))
        if not fwd:
            pa, pb = pb, pa
        ops = []
        for o in w["openings"]:
            width = o["to"] - o["from"]
            if width < r["min_opening_width"]:
                continue
            off = (o["from"] - a) if fwd else (b - o["to"])
            base = {"type": o["type"], "offset": round(off), "width": round(width)}
            if o["type"] == "window":
                spec = dict(r["ext_window"] if ext else r["int_window"])
                arched_max = spec.pop("arched_max_width", 0)
                if ext:
                    spec["arched"] = width <= arched_max
            elif o["type"] == "door":
                if ext and width > r["garage_gate_min_width"]:
                    spec = r["garage_gate"]
                elif ext and width >= r["main_door_min_width"]:
                    spec = r["main_door"]
                else:
                    spec = r["ext_door"] if ext else r["int_door"]
            else:
                spec = r["opening"]
            ops.append(dict(base, **spec))
        out.append({"start": [origin[0] + round(pa[0]), origin[1] + round(pa[1])],
                    "end": [origin[0] + round(pb[0]), origin[1] + round(pb[1])],
                    "base_z": base_z, "height": height, "thickness": round(w["t"]),
                    "openings": ops, "name": f"{name_prefix}{w['kind']}-{i + 1}"})
    return out


def import_plan(args, call_sketchup=None):
    """MCP tool `import_dxf_plan`."""
    plan = read_plan(args["path"], floors=args.get("floors"), layers=args.get("layers"),
                     unit_mm=args.get("unit_mm"))
    origin = args.get("origin") or [0, 0]
    levels = args.get("levels") or {}
    heights = args.get("heights") or {}
    out_json = args.get("out_json") or os.path.splitext(args["path"])[0] + "_plan.json"
    plan["origin_mm"] = origin
    plan["levels_mm"] = levels
    with open(out_json, "w", encoding="utf-8") as fh:
        json.dump(plan, fh, ensure_ascii=False, indent=1)
    summary = {"plan_json": out_json, "unit_mm": plan["unit_mm"], "floors": {}}
    for name, fl in plan["floors"].items():
        kinds = defaultdict(int)
        for w in fl["walls"]:
            for o in w["openings"]:
                kinds[o["type"]] += 1
        summary["floors"][name] = {
            "walls_ext": sum(w["kind"] == "ext" for w in fl["walls"]),
            "walls_int": sum(w["kind"] == "int" for w in fl["walls"]),
            "openings": dict(kinds), "door_swings": len(fl["door_swings"]),
            "rooms": [r["text"] for r in fl["rooms"]][:60],
        }
    summary["assumptions"] = ("ارتفاعات الفتحات وجلسات الشبابيك [افتراض] من OPENING_RULES لأن المسقط لا يعطيها؛ "
                              "مرّر rules أو عدّل بعد البناء (opening heights/sills are assumptions).")
    if args.get("build"):
        if call_sketchup is None:
            raise PlanError("البناء يحتاج اتصالاً بسكتش أب (build needs SketchUp).")
        built, errors = 0, []
        for name, fl in plan["floors"].items():
            for wp in wall_params(fl, origin, levels.get(name, 0), heights.get(name, args.get("wall_height", 3000)),
                                  args.get("rules"), name_prefix=f"{name}-"):
                try:
                    call_sketchup("build", {"builder": "wall", "params": wp})
                    built += 1
                except Exception as e:  # noqa: BLE001 - report every failed wall, keep going
                    errors.append({"wall": wp["name"], "error": str(e)[:200]})
        summary["built_walls"] = built
        summary["errors"] = errors
    return summary
