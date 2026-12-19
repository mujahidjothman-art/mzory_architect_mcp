"""House colour system from the user's own reference images (e.g. 34 photos of interiors he likes).

Each image is sampled (palette.sample, needs Pillow), every swatch gets a role by its CIELAB lightness, chroma and hue:

    light   L* >= 78, C* < 14          walls, ceilings            (the 60 %)
    mid     neutral mid tones          sofas, curtains, rugs      (the 30 %)
    wood    browns: L* 18-70, C* 14-40, hue 50-88 deg   floors, legs, joinery
    accent  C* >= 24 (>= 14 if dark)    pillows, art, one chair    (the 10 %)
    dark    L* < 28, low chroma        the dark anchor (frames, metal, stone)

Images with similar walls, upholstery, wood and accent are grouped (k-means) into a few FAMILIES; each family is one
coherent palette. One project uses one family (open plan = one colour family); the next project takes another one, so
the colour itself does not repeat from villa to villa. The output feeds the SketchUp builders house_palette,
varied_furniture and wall_decor.

Pixel colours of a photo include its lighting, so they read darker and warmer than the paint or cloth. Each image is
therefore lifted so its lightest large neutral reaches about L* 91 (a white wall in daylight) - an estimate, said so in the
notes. Standard library only (plus Pillow for sampling).
"""
from __future__ import annotations

import glob
import math
import os
import random


SCHEMA = "mzory.color_system/1"
EXTS = (".jpg", ".jpeg", ".png", ".webp")


# ------------------------------------------------------------------ colour maths (sRGB D65 <-> CIELAB)
def _lin(c):
    c /= 255.0
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


def _gam(c):
    c = 12.92 * c if c <= 0.0031308 else 1.055 * c ** (1 / 2.4) - 0.055
    return max(0, min(255, round(c * 255)))


def hex_to_rgb(h):
    h = h.lstrip("#")
    return [int(h[i:i + 2], 16) for i in (0, 2, 4)]


def rgb_to_hex(rgb):
    return "#%02X%02X%02X" % tuple(max(0, min(255, round(v))) for v in rgb)


def _f(t):
    return t ** (1 / 3) if t > 216 / 24389 else (24389 / 27 * t + 16) / 116


def _fi(t):
    return t ** 3 if t ** 3 > 216 / 24389 else (116 * t - 16) / (24389 / 27)


WHITE = (0.95047, 1.0, 1.08883)


def hex_to_lab(h):
    r, g, b = (_lin(v) for v in hex_to_rgb(h))
    x = 0.4124 * r + 0.3576 * g + 0.1805 * b
    y = 0.2126 * r + 0.7152 * g + 0.0722 * b
    z = 0.0193 * r + 0.1192 * g + 0.9505 * b
    fx, fy, fz = _f(x / WHITE[0]), _f(y / WHITE[1]), _f(z / WHITE[2])
    return [116 * fy - 16, 500 * (fx - fy), 200 * (fy - fz)]


def lab_to_hex(lab):
    L, a, b = lab
    fy = (L + 16) / 116
    fx, fz = fy + a / 500, fy - b / 200
    x, y, z = _fi(fx) * WHITE[0], _fi(fy) * WHITE[1], _fi(fz) * WHITE[2]
    r = 3.2406 * x - 1.5372 * y - 0.4986 * z
    g = -0.9689 * x + 1.8758 * y + 0.0415 * z
    bl = 0.0557 * x - 0.2040 * y + 1.0570 * z
    return rgb_to_hex([_gam(max(0.0, v)) for v in (r, g, bl)])


def lch(lab):
    L, a, b = lab
    return L, math.hypot(a, b), math.degrees(math.atan2(b, a)) % 360


def lrv(h):
    """Light reflectance value ~ relative luminance x 100 (as standards/colour.rb)."""
    r, g, b = (_lin(v) for v in hex_to_rgb(h))
    return round(100 * (0.2126 * r + 0.7152 * g + 0.0722 * b), 1)


def undertone(h):
    _L, a, b = hex_to_lab(h)
    if abs(a) < 2.5 and abs(b) < 4:
        return "neutral"
    return "warm" if b > 0 and b > -a * 0.5 else "cool"


def dist(p, q):
    return math.sqrt(sum((x - y) ** 2 for x, y in zip(p, q)))


# ------------------------------------------------------------------ roles
def role_of(lab):
    L, C, h = lch(lab)
    if 18 <= L < 70 and 14 <= C <= 40 and 50 <= h <= 88:
        return "wood"
    if C >= 24 or (C >= 14 and L < 50):
        return "accent"  # navy, burgundy and bottle green are accents even when dark; beige stays a neutral
    if L < 28:
        return "dark"
    if L >= 78 and C < 14:
        return "light"
    return "mid"


HUE_WORDS = [(25, "rose"), (60, "terracotta"), (88, "sand"), (110, "olive"), (165, "sage"), (225, "teal"), (300, "blue"),
             (340, "plum"), (360, "rose")]


def describe(h):
    L, C, hue = lch(hex_to_lab(h))
    if C < 8:
        return "white" if L > 88 else "ivory" if L > 78 else "greige" if L > 55 else "taupe" if L > 35 else "charcoal"
    word = next(w for lim, w in HUE_WORDS if hue < lim)
    if word == "terracotta" and C < 30:
        word = "sand"
    if word == "rose" and L < 42:
        word = "burgundy"
    if word in ("sand", "terracotta") and L < 45:
        word = "walnut" if word == "sand" else "rust"
    return ("pale " if L > 80 else "deep " if L < 40 else "") + word


# ------------------------------------------------------------------ k-means (deterministic)
def kmeans(points, k, weights=None, iters=40, seed=7):
    if not points:
        return [], []
    k = max(1, min(k, len(points)))
    w = weights or [1.0] * len(points)
    rng = random.Random(seed)
    centres = [points[max(range(len(points)), key=lambda i: w[i])]]
    while len(centres) < k:  # k-means++ with a fixed seed: the same images give the same families
        d2 = [min(dist(p, c) ** 2 for c in centres) * w[i] for i, p in enumerate(points)]
        tot = sum(d2)
        if tot <= 0:
            break
        r, acc = rng.random() * tot, 0.0
        for i, v in enumerate(d2):
            acc += v
            if acc >= r:
                centres.append(points[i])
                break
    labels = [0] * len(points)
    for _ in range(iters):
        labels = [min(range(len(centres)), key=lambda c: dist(p, centres[c])) for p in points]
        new = []
        for c in range(len(centres)):
            idx = [i for i, l in enumerate(labels) if l == c]
            if not idx:
                new.append(centres[c])
                continue
            tw = sum(w[i] for i in idx)
            new.append([sum(points[i][j] * w[i] for i in idx) / tw for j in range(len(points[0]))])
        if all(dist(a, b) < 1e-6 for a, b in zip(new, centres)):
            break
        centres = new
    return centres, labels


# ------------------------------------------------------------------ per image
def image_files(sources):
    files = []
    for s in sources if isinstance(sources, (list, tuple)) else [sources]:
        if os.path.isdir(s):
            files += [f for f in glob.glob(os.path.join(s, "*")) if f.lower().endswith(EXTS)]
        else:
            files += [f for f in glob.glob(s) if f.lower().endswith(EXTS)]
    return sorted(set(files))


def swatches(path, width=160, step=5.0, merge=7.0, keep_pct=0.25):
    """Colours of a photo with their share of the picture, small accents kept.

    Median-cut palettes spend their slots on the many shades of a big wall and drop a 2 % cushion; here every pixel is
    put in a CIELAB cell (step x step x step), cells are merged greedily from the largest when closer than `merge`
    (Delta E 1976), and anything above `keep_pct` % survives.
    """
    from PIL import Image  # optional dependency
    im = Image.open(path).convert("RGB")
    w, h = im.size
    im = im.resize((width, max(1, round(width * h / w))))
    cache, cells = {}, {}
    raw = im.tobytes()
    px = list(zip(raw[0::3], raw[1::3], raw[2::3]))
    for rgb in px:
        lab = cache.get(rgb)
        if lab is None:
            lab = cache[rgb] = hex_to_lab(rgb_to_hex(rgb))
        key = (round(lab[0] / step), round(lab[1] / step), round(lab[2] / step))
        c = cells.get(key)
        if c is None:
            cells[key] = [1, lab[0], lab[1], lab[2]]
        else:
            c[0] += 1
            c[1] += lab[0]
            c[2] += lab[1]
            c[3] += lab[2]
    groups = []  # [count, sumL, suma, sumb]
    for n, sl, sa, sb in sorted(cells.values(), key=lambda c: -c[0]):
        mean = [sl / n, sa / n, sb / n]
        for g in groups:
            if dist(mean, [g[1] / g[0], g[2] / g[0], g[3] / g[0]]) < merge:
                g[0] += n
                g[1] += sl
                g[2] += sa
                g[3] += sb
                break
        else:
            groups.append([n, sl, sa, sb])
    total = len(px)
    out = [{"lab": [g[1] / g[0], g[2] / g[0], g[3] / g[0]], "share_pct": round(100.0 * g[0] / total, 2)} for g in groups]
    return {"size_px": [w, h], "colours": [c for c in sorted(out, key=lambda c: -c["share_pct"]) if c["share_pct"] >= keep_pct]}


def profile(path):
    """Swatches of one image with roles, lifted to daylight. Returns a dict."""
    raw = swatches(path)["colours"]
    labs = [c["lab"] for c in raw]
    neutrals = [l[0] for l, c in zip(labs, raw) if lch(l)[1] < 16 and c["share_pct"] >= 3] or [max(l[0] for l in labs)]
    lift = max(1.0, min(1.3, 91.0 / max(max(neutrals), 1)))  # lightest large neutral -> about a white wall in daylight
    out = []
    for c, lab in zip(raw, labs):
        day = [min(97.0, lab[0] * lift), lab[1], lab[2]]
        out.append({"hex": lab_to_hex(day), "hex_sampled": lab_to_hex(lab), "share_pct": c["share_pct"], "role": role_of(day), "lab": day})
    return {"image": os.path.splitext(os.path.basename(path))[0], "lift": round(lift, 3), "swatches": out}


ROLES = ["light", "mid", "wood", "accent", "dark"]


def _mean_lab(sw, role):
    s = [x for x in sw if x["role"] == role]
    if not s:
        return None
    t = sum(x["share_pct"] for x in s)
    return [sum(x["lab"][j] * x["share_pct"] for x in s) / t for j in range(3)], t


def features(p):
    """Vector that says what an interior feels like: wall, upholstery, wood colour, accent hue, darkness."""
    sw = p["swatches"]
    v = []
    for role, default in (("light", [90, 1, 6]), ("mid", [65, 2, 10]), ("wood", [45, 8, 22])):
        m = _mean_lab(sw, role)
        lab = m[0] if m else default
        v += [lab[0] * 0.6, lab[1], lab[2]]
    acc = _mean_lab(sw, "accent")
    if acc:
        ab = acc[0][1:]
    else:  # a muted accent (olive, slate) still tells interiors apart: take the most colourful swatch
        top = max(sw, key=lambda x: lch(x["lab"])[1])
        ab = top["lab"][1:] if lch(top["lab"])[1] >= 8 else [0.0, 0.0]
    v += [ab[0] * 1.5, ab[1] * 1.5]
    dark = sum(x["share_pct"] for x in sw if x["role"] == "dark")
    v.append(dark * 0.4)
    return v


# ------------------------------------------------------------------ families
def _role_colours(swatches, role, n):
    s = [x for x in swatches if x["role"] == role]
    if not s:
        return []
    cents, labels = kmeans([x["lab"] for x in s], n, [x["share_pct"] for x in s])
    weight = [sum(s[i]["share_pct"] for i, l in enumerate(labels) if l == c) for c in range(len(cents))]
    order = sorted(range(len(cents)), key=lambda c: -weight[c])
    out, seen = [], []
    for c in order:
        if any(dist(cents[c], q) < 6 for q in seen):  # near-duplicates read as one colour
            continue
        seen.append(cents[c])
        out.append((lab_to_hex(cents[c]), round(weight[c], 1)))
    return out


def _shift(h, dL=0.0, k=1.0):
    L, a, b = hex_to_lab(h)
    return lab_to_hex([max(5, min(97, L + dL)), a * k, b * k])


def _metal(accents, dark):
    for h in accents:
        L, C, hue = lch(hex_to_lab(h))
        if 45 <= L <= 78 and 25 <= C <= 60 and 60 <= hue <= 95:
            return "brass_brushed"
    if dark and lch(hex_to_lab(dark[0]))[1] < 6:
        return "steel_black"
    return "bronze_antique"


def family(fid, members):
    sw = [x for p in members for x in p["swatches"]]
    walls = _role_colours(sw, "light", 3)
    mids = _role_colours(sw, "mid", 4)
    woods = _role_colours(sw, "wood", 2)
    accents = _role_colours(sw, "accent", 3)
    darks = _role_colours(sw, "dark", 2)
    notes = []
    if not walls:
        walls = [("#F1ECE3", 0)]
        notes.append("no light neutral found: walls default to warm white #F1ECE3")
    if not woods:
        woods = [("#7A5636", 0)]
        notes.append("no wood tone found: walnut #7A5636 assumed")
    # upholstery: the neutral mids, or (light interiors) walls made a step deeper so the sofa does not vanish
    upholstery = [h for h, _ in mids if lch(hex_to_lab(h))[0] >= 45][:3]
    while len(upholstery) < 3:
        base = walls[min(len(upholstery), len(walls) - 1)][0]
        cand = _shift(base, -8 - 7 * len(upholstery), 1.15)
        if cand in upholstery:
            break
        upholstery.append(cand)
    deep = [h for h, _ in mids if lch(hex_to_lab(h))[0] < 45][:2] + [h for h, _ in darks][:2]
    if not deep:
        deep = [_shift(woods[0][0], -12)]
    acc = [h for h, _ in accents] or [_shift(h, -25, 1.4) for h, _ in mids[:1]] or [deep[0]]
    if not accents:
        notes.append("no saturated accent in these images: the accent is a deeper tone of the main neutral")
    tot = {r: sum(x["share_pct"] for x in sw if x["role"] == r) for r in ROLES}
    s = sum(tot.values()) or 1
    name = f"{describe(walls[0][0])} walls, {describe(upholstery[0])} cloth, {describe(woods[0][0])} wood, {describe(acc[0])} accent"
    swatch = lambda h: {"hex": h, "lrv": lrv(h), "undertone": undertone(h), "name": describe(h)}  # noqa: E731
    return {
        "id": fid, "name": name, "images": [p["image"] for p in members],
        "walls": [h for h, _ in walls], "ceiling": _shift(walls[0][0], 3, 0.6), "upholstery": upholstery, "deep": deep[:3],
        "accent": acc[:3], "wood": [h for h, _ in woods], "dark": [h for h, _ in darks], "metal": _metal(acc, [h for h, _ in darks]),
        "proportions_pct": {r: round(100 * tot[r] / s) for r in ROLES},
        "swatches": {k: [swatch(h) for h in v] for k, v in (("walls", [h for h, _ in walls]), ("upholstery", upholstery),
                                                              ("accent", acc[:3]), ("wood", [h for h, _ in woods]), ("deep", deep[:3]))},
        "notes": notes,
    }


def build(sources, families=None):
    files = image_files(sources)
    if len(files) < 2:
        raise ValueError(f"need at least 2 images (jpg/png/webp); found {len(files)} in {sources}")
    profiles = [profile(f) for f in files]
    k = families or max(2, min(6, round(len(profiles) / 7)))
    k = max(1, min(k, len(profiles)))
    cents, labels = kmeans([features(p) for p in profiles], k)
    groups = [[p for p, l in zip(profiles, labels) if l == c] for c in range(len(cents))]
    groups = sorted([g for g in groups if g], key=len, reverse=True)
    fams = []
    for i, g in enumerate(groups, 1):
        f = family(f"house_{i}", g)
        f["id"] = f"house_{i}_" + "_".join(describe(f["walls"][0]).split()[-1:] + describe(f["accent"][0]).split()[-1:])
        fams.append(f)
    by_image = {img: f["id"] for f in fams for img in f["images"]}
    return {
        "schema": SCHEMA, "images": len(profiles), "families": fams,
        "per_image": [{"image": p["image"], "family": by_image[p["image"]], "lift": p["lift"],
                       "colours": [{"hex": x["hex"], "role": x["role"], "share_pct": x["share_pct"]} for x in p["swatches"]]}
                      for p in profiles],
        "notes": ["Colours are lifted from photo pixels to an estimated daylight colour (lightest large neutral -> L* 91); "
                  "match real paint against a fan deck before ordering.",
                  "One project = one family (pass it to house_palette); the next project takes another family."],
    }
