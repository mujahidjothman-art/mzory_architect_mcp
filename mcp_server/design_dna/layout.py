"""Furniture layout against the room, the doors, the windows and the distances people need. Standard library only.

Plan geometry in millimetres. An item is {id, type, x, y, w, d, rotation_deg, h}: (x, y) = centre of its
footprint, w x d = width x depth, and at rotation 0 its FRONT looks toward +Y (the side you sit or stand on),
like the furniture builders of the extension. Angles are counter-clockwise.

What is checked (Neufert, Architects' Data, and the rules quoted in each issue):
  * the item is inside the room and does not overlap another one;
  * nothing stands in a door swing or in the approach zone in front of a door;
  * a person can walk from every door to every seat, bed and cupboard: the WIDEST route is searched, so the
    reported width is the narrowest point of the best way through;
  * sofa - coffee table, bed sides and foot, wardrobe front, dining table, TV distance, conversation distance;
  * tall pieces in front of windows; somebody faces the focal point.
"""
from __future__ import annotations

import heapq
import math

TOL = 20               # touching faces are not an overlap
WALK_MIN, WALK_OK = 600, 900
APPROACH = 600
FLAT = {"rug"}
HANGING = {"chandelier", "pendant", "wall_art", "curtain", "wall_light", "mirror"}
TABLES = {"coffee_table"}
SEATS = {"sofa", "armchair", "loveseat", "chaise"}
NEEDS_ACCESS = SEATS | {"bed", "wardrobe", "desk", "dining_table", "chair", "console", "bookshelf"}
NAMES_AR = {"sofa": "الكنبة", "loveseat": "الكنبة الثنائية", "armchair": "الكرسي", "chaise": "الشيزلونج", "coffee_table": "طاولة الوسط",
            "side_table": "الطاولة الجانبية", "bed": "السرير", "nightstand": "الكومودينو", "wardrobe": "الخزانة", "desk": "المكتب",
            "dining_table": "طاولة الطعام", "chair": "الكرسي", "tv_unit": "وحدة التلفاز", "console": "الكونسول",
            "bookshelf": "المكتبة", "pouf": "البوف", "plant": "النبتة", "floor_lamp": "الأباجورة", "rug": "السجادة",
            "chandelier": "الثريا", "pendant": "الإنارة المعلّقة", "curtain": "الستارة", "mirror": "المرآة", "wall_art": "اللوحة"}


# ------------------------------------------------------------------ geometry
def corners(it):
    a = math.radians(it.get("rotation_deg") or 0)
    c, s = math.cos(a), math.sin(a)
    hw, hd = it["w"] / 2.0, it["d"] / 2.0
    return [(it["x"] + px * c - py * s, it["y"] + px * s + py * c) for px, py in ((-hw, -hd), (hw, -hd), (hw, hd), (-hw, hd))]


def front(it):
    a = math.radians(it.get("rotation_deg") or 0)
    return -math.sin(a), math.cos(a)


def local(it, p):
    a = math.radians(it.get("rotation_deg") or 0)
    dx, dy = p[0] - it["x"], p[1] - it["y"]
    return dx * math.cos(a) + dy * math.sin(a), -dx * math.sin(a) + dy * math.cos(a)


def dist_to_item(it, p):
    lx, ly = local(it, p)
    return math.hypot(max(abs(lx) - it["w"] / 2.0, 0), max(abs(ly) - it["d"] / 2.0, 0))


def dist_to_segment(p, a, b):
    vx, vy = b[0] - a[0], b[1] - a[1]
    L2 = vx * vx + vy * vy
    t = 0 if L2 == 0 else max(0.0, min(1.0, ((p[0] - a[0]) * vx + (p[1] - a[1]) * vy) / L2))
    return math.hypot(p[0] - a[0] - t * vx, p[1] - a[1] - t * vy)


def inside(p, poly):
    r = False
    for i, (x1, y1) in enumerate(poly):
        x2, y2 = poly[(i + 1) % len(poly)]
        if (y1 > p[1]) != (y2 > p[1]) and p[0] < (x2 - x1) * (p[1] - y1) / (y2 - y1) + x1:
            r = not r
    return r


def penetration(pa, pb):
    """Overlap depth of two convex polygons (separating axes); <= 0 when apart."""
    best = float("inf")
    for poly in (pa, pb):
        for i in range(len(poly)):
            x1, y1 = poly[i]
            x2, y2 = poly[(i + 1) % len(poly)]
            n = math.hypot(x2 - x1, y2 - y1)
            if n < 1e-9:
                continue
            ax, ay = (y2 - y1) / n, -(x2 - x1) / n
            a = [p[0] * ax + p[1] * ay for p in pa]
            b = [p[0] * ax + p[1] * ay for p in pb]
            best = min(best, min(max(a), max(b)) - max(min(a), min(b)))
    return best


def ray(p, d, a, b):
    """Distance from p along the unit vector d to the segment a-b, or None."""
    ex, ey = b[0] - a[0], b[1] - a[1]
    den = d[0] * ey - d[1] * ex
    if abs(den) < 1e-9:
        return None
    t = ((a[0] - p[0]) * ey - (a[1] - p[1]) * ex) / den
    u = ((a[0] - p[0]) * d[1] - (a[1] - p[1]) * d[0]) / den
    return t if t >= -1e-6 and -1e-9 <= u <= 1 + 1e-9 else None


def edges(poly):
    return [(poly[i], poly[(i + 1) % len(poly)]) for i in range(len(poly))]


def side_gap(it, side, others, room, ignore=()):
    """Free distance from one side of an item (front / back / left / right) to the first thing in front of
    that side: (gap in mm, the item it meets or None for a wall)."""
    fx, fy = front(it)
    d = {"front": (fx, fy), "back": (-fx, -fy), "right": (fy, -fx), "left": (-fy, fx)}[side]
    along, depth = ((fy, -fx), it["d"]) if side in ("front", "back") else ((fx, fy), it["w"])
    span = it["w"] if side in ("front", "back") else it["d"]
    best, hit = float("inf"), None
    for i in range(9):
        t = (i / 8.0 - 0.5) * (span - 20)
        p = (it["x"] + d[0] * depth / 2.0 + along[0] * t, it["y"] + d[1] * depth / 2.0 + along[1] * t)
        for a, b in edges(room):
            r = ray(p, d, a, b)
            if r is not None and r < best:
                best, hit = r, None
        for o in others:
            if o is it or o["type"] in ignore:
                continue
            if dist_to_item(o, p) < 1:
                return 0.0, o
            for a, b in edges(corners(o)):
                r = ray(p, d, a, b)
                if r is not None and 0 <= r < best:
                    best, hit = r, o
    return best, hit


# ------------------------------------------------------------------ doors
def door_zones(doors, room, approach=APPROACH):
    """Swing and approach rectangles on the room side, as polygons, and the point where one enters."""
    out = []
    for i, dr in enumerate(doors):
        (ax, ay), (bx, by) = dr["a"], dr["b"]
        w = math.hypot(bx - ax, by - ay)
        ux, uy = (bx - ax) / w, (by - ay) / w
        m = ((ax + bx) / 2.0, (ay + by) / 2.0)
        n = (-uy, ux) if inside((m[0] - uy * 60, m[1] + ux * 60), room) else (uy, -ux)
        name = dr.get("name") or f"الباب {i + 1}"

        def rect(depth):
            return [(ax, ay), (bx, by), (bx + n[0] * depth, by + n[1] * depth), (ax + n[0] * depth, ay + n[1] * depth)]
        z = {"name": name, "width": w, "entry": (m[0] + n[0] * 30, m[1] + n[1] * 30), "approach": rect(approach), "a": (ax, ay), "b": (bx, by)}
        if dr.get("swing", "in") == "in":
            z["swing"] = rect(w / (dr.get("leaves") or 1))
        out.append(z)
    return out


def open_walls(room, doors):
    """Room edges without the door openings, so that a route may start in the doorway."""
    segs = []
    for a, b in edges(room):
        L = math.hypot(b[0] - a[0], b[1] - a[1])
        if L < 1:
            continue
        ux, uy = (b[0] - a[0]) / L, (b[1] - a[1]) / L
        cuts = []
        for z in doors:
            if max(dist_to_segment(z["a"], a, b), dist_to_segment(z["b"], a, b)) > 150:
                continue
            t = sorted(((q[0] - a[0]) * ux + (q[1] - a[1]) * uy) for q in (z["a"], z["b"]))
            cuts.append((max(0, t[0]), min(L, t[1])))
        pos = 0.0
        for t0, t1 in sorted(cuts) + [(L, L)]:
            if t0 - pos > 1:
                segs.append(((a[0] + ux * pos, a[1] + uy * pos), (a[0] + ux * t0, a[1] + uy * t0)))
            pos = max(pos, t1)
    return segs


# ------------------------------------------------------------------ routes
class Routes:
    """Widest route between a door and a piece of furniture on a grid of the room."""

    def __init__(self, room, obstacles, walls):
        xs, ys = [p[0] for p in room], [p[1] for p in room]
        x0, y0, x1, y1 = min(xs), min(ys), max(xs), max(ys)
        self.step = max(50.0, math.sqrt((x1 - x0) * (y1 - y0) / 14000.0))
        self.items = obstacles
        self.walls = walls
        self.cells = {}
        for i in range(int((x1 - x0) / self.step) + 1):
            for j in range(int((y1 - y0) / self.step) + 1):
                p = (x0 + (i + 0.5) * self.step, y0 + (j + 0.5) * self.step)
                if not inside(p, room):
                    continue
                wall = min((dist_to_segment(p, a, b) for a, b in walls), default=1e9)
                ds = sorted((dist_to_item(o, p), k) for k, o in enumerate(obstacles))[:2]
                self.cells[(i, j)] = (p, wall, ds)

    def _clear(self, cell, skip):
        _, wall, ds = self.cells[cell]
        near = next((d for d, k in ds if k != skip), 1e9)
        return min(wall, near)

    def width(self, entry, target):
        """Narrowest point (mm) of the widest route from `entry` to item number `target`; 0 = no way."""
        it = self.items[target]
        start = min(self.cells, key=lambda c: math.dist(self.cells[c][0], entry), default=None)
        if start is None:
            return 0.0
        door = min((dist_to_segment(entry, a, b) for a, b in self.walls), default=1e9)
        best = {start: door}
        heap = [(-door, start)]
        while heap:
            neg, c = heapq.heappop(heap)
            w = -neg
            if w < best.get(c, 0) - 1e-9:
                continue
            if dist_to_item(it, self.cells[c][0]) <= 300 + self.step / 2:
                return 2 * w
            for di in (-1, 0, 1):
                for dj in (-1, 0, 1):
                    q = (c[0] + di, c[1] + dj)
                    if q == c or q not in self.cells:
                        continue
                    # In the doorway the wall beside the opening limits the width, not the cells next to it.
                    cw = min(w, self._clear(q, target))
                    if cw > 1 and cw > best.get(q, 0) + 1e-9:
                        best[q] = cw
                        heapq.heappush(heap, (-cw, q))
        return 0.0


# ------------------------------------------------------------------ the check
def _name(it):
    return it.get("name") or (NAMES_AR.get(it["type"], it["type"]) + (f" ({it['id']})" if it.get("id") else ""))


def cm(v):
    return f"{v / 10:.0f} سم"


def check(room, items, doors=(), windows=(), focal_point=None, approach_mm=APPROACH, walkway_min_mm=WALK_MIN):
    issues, measures = [], []

    def issue(level, rule, message, source="Neufert, Architects' Data", **extra):
        issues.append(dict({"level": level, "rule": rule, "message": message, "source": source}, **extra))

    for i, it in enumerate(items):
        it.setdefault("id", f"{it['type']}_{i + 1}")
    floor = [it for it in items if it["type"] not in FLAT | HANGING]
    polys = {it["id"]: corners(it) for it in items}

    for it in items:
        if it["type"] in HANGING:
            continue
        out = [p for p in polys[it["id"]] if not inside(p, room) and min(dist_to_segment(p, a, b) for a, b in edges(room)) > TOL]
        if out:
            far = max(min(dist_to_segment(p, a, b) for a, b in edges(room)) for p in out)
            issue("error", "inside_room", f"{_name(it)} خارج حدود الغرفة بمقدار {cm(far)}.", "geometry", item=it["id"])

    for i, a in enumerate(floor):
        for b in floor[i + 1:]:
            depth = penetration(polys[a["id"]], polys[b["id"]])
            if depth > TOL:
                issue("error", "overlap", f"{_name(a)} متداخل مع {_name(b)} بعمق {cm(depth)}.", "geometry", item=a["id"], other=b["id"])

    zones = door_zones(doors, room, approach_mm)
    for z in zones:
        for it in floor:
            if z.get("swing") and penetration(z["swing"], polys[it["id"]]) > TOL:
                issue("error", "door_swing", f"{_name(it)} داخل مسار دوران {z['name']}: الباب لن يفتح بالكامل.", item=it["id"], door=z["name"])
            elif penetration(z["approach"], polys[it["id"]]) > TOL:
                issue("error", "door_approach", f"{_name(it)} في منطقة الوقوف أمام {z['name']} ({cm(approach_mm)}).", item=it["id"],
                      door=z["name"])

    if zones and floor:
        rt = Routes(room, floor, open_walls(room, zones))
        for k, it in enumerate(floor):
            if it["type"] not in NEEDS_ACCESS:
                continue
            for z in zones:
                w = rt.width(z["entry"], k)
                w = min(w, z["width"])
                measures.append({"measure": "route", "from": z["name"], "to": it["id"], "width_mm": round(w, -1)})
                if w < walkway_min_mm - rt.step:
                    issue("error", "route", f"لا يوجد ممر كافٍ من {z['name']} إلى {_name(it)}: أضيق نقطة {cm(w)} والمطلوب "
                          f"{cm(walkway_min_mm)} على الأقل.", item=it["id"], door=z["name"], width_mm=round(w, -1))
                elif w < min(WALK_OK, z["width"]) - rt.step - 50:
                    issue("info", "route", f"الممر من {z['name']} إلى {_name(it)} عرضه {cm(w)}: مقبول، والمريح للممر الرئيسي "
                          f"{cm(WALK_OK)}.", item=it["id"], door=z["name"], width_mm=round(w, -1))

    for it in floor:
        _piece_rules(it, floor, room, issue, measures)
    _seating_rules(floor, issue, measures, focal_point)

    for n, win in enumerate(windows):
        sill = win.get("sill_mm", 900)
        for it in floor:
            if (it.get("h") or 0) <= sill + 50 or it["type"] in {"plant", "floor_lamp"}:
                continue
            a, b = win["a"], win["b"]
            near = min(dist_to_segment(p, a, b) for p in polys[it["id"]] + [((polys[it["id"]][i][0] + polys[it["id"]][i - 1][0]) / 2,
                                                                            (polys[it["id"]][i][1] + polys[it["id"]][i - 1][1]) / 2) for i in range(4)])
            if near < 300:
                tall = it["h"] >= 1500
                issue("error" if tall else "warning", "window", f"{_name(it)} بارتفاع {cm(it['h'])} أمام {win.get('name') or f'الشباك {n + 1}'} "
                      f"(الجلسة {cm(sill)}): " + ("يحجب الضوء والتهوية." if tall else "يغطي أسفل الزجاج."), "design practice", item=it["id"])

    count = {lv: sum(1 for x in issues if x["level"] == lv) for lv in ("error", "warning", "info")}
    order = {"error": 0, "warning": 1, "info": 2}
    issues.sort(key=lambda x: order[x["level"]])
    head = ("التوزيع سليم: لا أخطاء." if not count["error"] else f"{count['error']} خطأ يجب إصلاحه قبل التنفيذ.")
    return {"ok": count["error"] == 0, "counts": count, "issues": issues, "measurements": measures, "items": len(items),
            "summary": head + (f" {count['warning']} تنبيه." if count["warning"] else "") + (f" {count['info']} ملاحظة." if count["info"] else "")}


def _piece_rules(it, floor, room, issue, measures):
    t = it["type"]

    def gap(side, ignore=()):
        g, hit = side_gap(it, side, floor, room, ignore)
        measures.append({"measure": f"{side}_clearance", "item": it["id"], "to": hit["id"] if hit else "wall", "mm": round(g)})
        return g, hit

    if t in SEATS:
        g, hit = gap("front", {"pouf", "side_table", "floor_lamp"})
        if hit is not None and hit["type"] in TABLES:
            txt = f"المسافة بين {_name(it)} و{_name(hit)} {cm(g)}"
            if g < 350:
                issue("error" if g < 300 else "warning", "sofa_table", txt + ": ضيقة على الركبتين، المطلوب 40-45 سم.", item=it["id"], mm=round(g))
            elif g > 600:
                issue("info", "sofa_table", txt + ": خارج متناول اليد (المريح 40-45 سم)؛ أضف طاولة جانبية أو قرّبها.", item=it["id"], mm=round(g))
    elif t == "bed":
        sides = [gap(s, {"nightstand"})[0] for s in ("left", "right")]
        need = 600
        good = sum(1 for s in sides if s >= need - TOL)
        if good < (2 if it["w"] >= 1400 else 1):
            issue("error" if good == 0 else "warning", "bed_side", f"جانبا {_name(it)}: {cm(sides[0])} و{cm(sides[1])}، والمطلوب 60 سم "
                  + ("في الجهتين لسرير مزدوج." if it["w"] >= 1400 else "في جهة واحدة على الأقل."), item=it["id"])
        foot, _ = gap("front")
        if foot < 700 - TOL:
            issue("warning" if foot >= 600 else "error", "bed_foot", f"المسافة عند قدم {_name(it)} {cm(foot)} والمطلوب 70 سم.", item=it["id"])
    elif t == "wardrobe":
        g, _ = gap("front")
        if g < 900 - TOL:
            issue("error" if g < 700 else "warning", "wardrobe_front", f"أمام {_name(it)} {cm(g)} فقط، والمطلوب 90 سم لفتح الأبواب والوقوف.",
                  item=it["id"])
    elif t == "dining_table":
        low = min((gap(s, {"chair"}) for s in ("front", "back", "left", "right")), key=lambda q: q[0])
        if low[0] < 900 - TOL:
            issue("error" if low[0] < 750 else "warning", "dining", f"حول {_name(it)} {cm(low[0])} في أضيق جهة، والمطلوب 90 سم لسحب الكرسي "
                  "والجلوس.", item=it["id"])


def _seating_rules(floor, issue, measures, focal_point):
    seats = [it for it in floor if it["type"] in SEATS]
    for i, a in enumerate(seats):
        for b in seats[i + 1:]:
            fa, fb = front(a), front(b)
            if fa[0] * fb[0] + fa[1] * fb[1] > -0.85:  # not facing each other
                continue
            if local(a, (b["x"], b["y"]))[1] <= 0 or abs(local(a, (b["x"], b["y"]))[0]) > (a["w"] + b["w"]) / 2:
                continue
            g = local(a, (b["x"], b["y"]))[1] - a["d"] / 2.0 - b["d"] / 2.0
            measures.append({"measure": "conversation", "item": a["id"], "to": b["id"], "mm": round(g)})
            if g > 3500:
                issue("warning", "conversation", f"المسافة بين {_name(a)} و{_name(b)} المتقابلتين {cm(g)}: أبعد من مسافة الحديث المريحة "
                      "(3.0-3.5 م).", item=a["id"])
    for tv in (it for it in floor if it["type"] == "tv_unit"):
        diag = (tv.get("tv_size_in") or 65) * 25.4
        facing = [s for s in seats if local(s, (tv["x"], tv["y"]))[1] > 0 and
                  abs(local(s, (tv["x"], tv["y"]))[0]) < local(s, (tv["x"], tv["y"]))[1]]
        if seats and not facing:
            issue("warning", "tv", "لا يوجد مقعد يواجه التلفاز.", item=tv["id"])
        for s in facing:
            dist = math.dist((s["x"], s["y"]), (tv["x"], tv["y"]))
            measures.append({"measure": "tv_distance", "item": s["id"], "mm": round(dist), "diagonals": round(dist / diag, 2)})
            if s["type"] == "sofa" and not 1.2 * diag <= dist <= 2.5 * diag:
                best = f"{1.2 * diag / 1000:.1f}-{2.5 * diag / 1000:.1f} م"
                issue("warning", "tv", f"المسافة من {_name(s)} إلى التلفاز {dist / 1000:.1f} م، والمناسب لشاشة "
                      f"{tv.get('tv_size_in') or 65} بوصة {best}.", "1.2-2.5 x the screen diagonal (4K)", item=s["id"])
    if focal_point and seats:
        def angle(s):
            v = (focal_point[0] - s["x"], focal_point[1] - s["y"])
            n = math.hypot(*v) or 1
            return math.degrees(math.acos(max(-1, min(1, (front(s)[0] * v[0] + front(s)[1] * v[1]) / n))))
        if min(angle(s) for s in seats) > 45:
            issue("warning", "focal_point", "لا يوجد مقعد موجّه إلى نقطة التركيز: أدر الكنبة الرئيسية نحوها.", "design practice")
