"""Profile grammar: compose a moulding section from classical elements stacked bottom -> top.

Each element = (type, height, projection_step) in mm (or module fractions in presets). The section starts on the
wall at (0, 0), its face is built upward element by element (u = projection from the wall, v = height) and it
closes back along the wall - a closed, planar, non-self-intersecting polygon ready for sweep_moulding
(custom_profile), a hot-wire DXF, or quantity take-off.
"""
from __future__ import annotations

import math

ELEMENTS = {
    'fillet': 'vertical flat face (listel) - also use for fasciae',
    'step': 'horizontal step out (positive) or in (negative) with no height',
    'ovolo': 'convex quarter round (egg-and-dart host)',
    'cavetto': 'concave quarter hollow',
    'cyma_recta': 'ogee: convex below, concave above (crowning cymatium)',
    'cyma_reversa': 'reverse ogee (talon): concave below, convex above (bed mould)',
    'torus': 'convex half round (bases)',
    'astragal': 'small half round bead (bead-and-reel host)',
    'scotia': 'deep concave hollow between tori (bases)',
    'chamfer': 'straight bevel',
    'corona': 'deep vertical face with a drip groove in its soffit (cornice)',
    'wash': 'sloped (weathered) top back to the wall - sheds rain',
    'reveal': 'modern shadow gap: recess in by `p` for height `h`',
}


def _arc(cx, cz, r, a0, a1, n=8):
    return [(cx + r * math.cos(math.radians(a0 + (a1 - a0) * i / n)),
             cz + r * math.sin(math.radians(a0 + (a1 - a0) * i / n))) for i in range(1, n + 1)]


def _quarter(u, z, h, p, convex):
    """Elliptic quarter from (u, z) to (u + p, z + h)."""
    pts = []
    for i in range(1, 9):
        t = math.radians(90 * i / 8)
        if convex:   # bulges outward-down: ovolo
            pts.append((u + p * math.sin(t), z + h * (1 - math.cos(t))))
        else:        # hollow: cavetto
            pts.append((u + p * (1 - math.cos(t)), z + h * math.sin(t)))
    return pts


def build(elements, close_top=True):
    pts = [(0.0, 0.0)]
    u, z = 0.0, 0.0
    first = True
    for el in elements:
        kind = el[0]
        h = float(el[1]) if len(el) > 1 else 0.0
        p = float(el[2]) if len(el) > 2 else 0.0
        if first and kind not in ('step',):
            pts.append((u, z)) if u else None
        first = False
        if kind == 'step':
            u += h  # (step uses h as the projection change)
            pts.append((u, z))
        elif kind == 'fillet':
            u += p
            pts.append((u, z))
            z += h
            pts.append((u, z))
        elif kind == 'chamfer':
            u += p
            z += h
            pts.append((u, z))
        elif kind == 'ovolo':
            pts += _quarter(u, z, h, p, True)
            u, z = u + p, z + h
        elif kind == 'cavetto':
            pts += _quarter(u, z, h, p, False)
            u, z = u + p, z + h
        elif kind in ('cyma_recta', 'cyma_reversa'):
            half_h, half_p = h / 2, p / 2
            first_convex = kind == 'cyma_recta'  # recta: convex below, concave above
            pts += _quarter(u, z, half_h, half_p, first_convex)
            pts += _quarter(u + half_p, z + half_h, half_h, half_p, not first_convex)
            u, z = u + p, z + h
        elif kind in ('torus', 'astragal'):
            r = h / 2
            bulge = p if p else r
            for i in range(1, 13):
                a = math.radians(-90 + 180 * i / 12)
                pts.append((u + bulge * math.cos(a), z + r + r * math.sin(a)))
            z += h
        elif kind == 'scotia':
            r = h / 2
            dep = p if p else r * 0.8
            for i in range(1, 13):
                a = math.radians(-90 + 180 * i / 12)
                pts.append((u - dep * math.cos(a), z + r + r * math.sin(a)))
            z += h
        elif kind == 'corona':
            u += p
            pts.append((u, z))
            # drip groove in the soffit (u - 15 .. u - 25 from the face), 6 mm deep
            g = min(max(h * 0.08, 6.0), 14.0)
            pts[-1:] = [(u - 2.2 * g, z), (u - 2.2 * g, z + g * 0.6), (u - 1.2 * g, z + g * 0.6), (u - 1.2 * g, z), (u, z)]
            z += h
            pts.append((u, z))
        elif kind == 'reveal':
            u -= p
            pts.append((u, z))
            z += h
            pts.append((u, z))
            u += p
            pts.append((u, z))
        elif kind == 'wash':
            pts.append((0.0 + max(0.0, u - p), z + h))
            u = max(0.0, u - p)
            z += h
        else:
            raise ValueError('unknown profile element %r; use %s' % (kind, ', '.join(ELEMENTS)))
    if close_top and u > 0:
        pts.append((0.0, z))
    out = []
    for q in pts:
        q = (round(q[0], 2), round(q[1], 2))
        if not out or abs(out[-1][0] - q[0]) + abs(out[-1][1] - q[1]) > 0.05:
            out.append(q)
    if len(out) > 2 and out[0] == out[-1]:
        out.pop()
    return remove_spurs(out)


def remove_spurs(poly):
    """Drop points where the outline doubles back on itself along a straight line (a spur), e.g.
    (0,0) -> (90,0) -> (76.8,0): the edge to 90 and back overlaps, which makes followme faces wrong.
    Also drops points that lie in the middle of a straight run. Repeats until nothing changes."""
    pts = list(poly)
    changed = True
    while changed and len(pts) > 3:
        changed = False
        n = len(pts)
        for i in range(n):
            a, b, c = pts[i - 1], pts[i], pts[(i + 1) % n]
            cr = (b[0] - a[0]) * (c[1] - b[1]) - (b[1] - a[1]) * (c[0] - b[0])
            if abs(cr) < 1e-6:  # a, b, c on one line: b is a spur or a redundant middle point
                pts.pop(i)
                changed = True
                break
    return pts


# Presets: element lists in fractions of the module M (= lower column radius). Totals follow Vignola's order
# cornices (heights / projections in modules as in Classical::ORDERS); the split between elements is a
# conventional simplification - verify against the precedent you follow.
PRESETS = {
    'tuscan_cornice': {'height_M': 4 / 3, 'proj_M': 4 / 3, 'els': [
        ('cavetto', 0.18, 0.15), ('fillet', 0.06, 0.05), ('ovolo', 0.2, 0.22), ('corona', 0.42, 0.55),
        ('fillet', 0.06, 0.03), ('cyma_recta', 0.32, 0.3), ('fillet', 0.09, 0.03)]},
    'doric_cornice': {'height_M': 1.5, 'proj_M': 2.0, 'els': [
        ('fillet', 0.08, 0.1), ('cyma_reversa', 0.17, 0.12), ('fillet', 0.24, 0.35), ('ovolo', 0.17, 0.2),
        ('corona', 0.4, 0.75), ('fillet', 0.05, 0.04), ('cyma_recta', 0.31, 0.32), ('fillet', 0.08, 0.05)]},
    'ionic_cornice': {'height_M': 1.75, 'proj_M': 1.0 + 13 / 18, 'els': [
        ('cyma_reversa', 0.17, 0.12), ('fillet', 0.5, 0.22), ('fillet', 0.05, 0.05), ('ovolo', 0.22, 0.22),
        ('corona', 0.44, 0.6), ('fillet', 0.05, 0.04), ('cyma_recta', 0.25, 0.37), ('fillet', 0.07, 0.03)]},
    'corinthian_cornice': {'height_M': 2.0, 'proj_M': 2.0 + 2 / 18, 'els': [
        ('cyma_reversa', 0.17, 0.12), ('fillet', 0.33, 0.2), ('fillet', 0.05, 0.05), ('ovolo', 0.17, 0.2),
        ('fillet', 0.45, 0.5), ('cyma_reversa', 0.08, 0.06), ('corona', 0.33, 0.45), ('fillet', 0.05, 0.04),
        ('cyma_recta', 0.28, 0.4), ('fillet', 0.09, 0.03)]},
    'three_fascia_architrave': {'height_M': 1.5, 'proj_M': 0.45, 'els': [
        ('fillet', 0.3, 0.05), ('fillet', 0.38, 0.06), ('fillet', 0.47, 0.07), ('cyma_reversa', 0.15, 0.14),
        ('fillet', 0.2, 0.08)]},
    'attic_base': {'height_M': 1.0, 'proj_M': 1 / 3, 'els': [
        ('fillet', 1 / 3, 1 / 3), ('step', -0.07), ('torus', 0.25, 0.07), ('step', -0.06), ('fillet', 0.03, 0.0),
        ('scotia', 0.14, 0.06), ('fillet', 0.03, 0.0), ('step', -0.03), ('torus', 0.19, 0.05), ('step', -0.12),
        ('fillet', 0.03, 0.0)]},
    # modern / neoclassical, absolute mm at scale 1
    'neoclassical_stepped_cornice': {'height_mm': 240, 'proj_mm': 200, 'els': [
        ('fillet', 30, 20), ('cavetto', 40, 30), ('fillet', 50, 60), ('fillet', 10, 10), ('cyma_recta', 70, 70),
        ('fillet', 40, 10)]},
    'modern_shadow_band': {'height_mm': 200, 'proj_mm': 60, 'els': [
        ('fillet', 80, 60), ('reveal', 30, 40), ('fillet', 90, 0)]},
    'drip_sill': {'height_mm': 70, 'proj_mm': 90, 'els': [
        ('fillet', 0, 90), ('corona', 50, 0), ('wash', 20, 90)]},
    'parapet_coping': {'height_mm': 120, 'proj_mm': 60, 'els': [
        ('chamfer', 20, 40), ('corona', 60, 20), ('wash', 40, 60)]},
}


def preset(name, module_mm=0.0, scale=1.0):
    if name not in PRESETS:
        raise ValueError('unknown profile preset %r; known: %s' % (name, ', '.join(PRESETS)))
    pr = PRESETS[name]
    if 'height_M' in pr:
        if not module_mm:
            raise ValueError('%s is proportioned by the module: give module_mm (= lower column radius)' % name)
        k = module_mm * scale
        els = [(e[0],) + tuple(v * k for v in e[1:]) for e in pr['els']]
        poly = build(els)
        st = stats(poly)
        ku = pr['proj_M'] * k / st['projection_mm']
        kv = pr['height_M'] * k / st['height_mm']
        return [(round(u * ku, 2), round(v * kv, 2)) for u, v in poly]
    else:
        els = [(e[0],) + tuple(v * scale for v in e[1:]) for e in pr['els']]
    return build(els)


def stats(poly):
    a = 0.0
    per = 0.0
    for i, p in enumerate(poly):
        q = poly[(i + 1) % len(poly)]
        a += p[0] * q[1] - q[0] * p[1]
        per += math.hypot(q[0] - p[0], q[1] - p[1])
    return {'area_mm2': round(abs(a) / 2, 1), 'perimeter_mm': round(per, 1),
            'projection_mm': round(max(p[0] for p in poly), 1),
            'height_mm': round(max(p[1] for p in poly) - min(p[1] for p in poly), 1),
            'wall_contact_mm': round(max(p[1] for p in poly if p[0] < 0.5) - min(p[1] for p in poly if p[0] < 0.5), 1)
            if any(p[0] < 0.5 for p in poly) else 0.0}


def self_intersects(poly):
    n = len(poly)

    def cross(o, a, b):
        return (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0])

    for i in range(n):
        a, b = poly[i], poly[(i + 1) % n]
        for j in range(i + 2, n):
            if i == 0 and j == n - 1:
                continue
            c, d = poly[j], poly[(j + 1) % n]
            d1, d2 = cross(c, d, a), cross(c, d, b)
            d3, d4 = cross(a, b, c), cross(a, b, d)
            if ((d1 > 1e-9 and d2 < -1e-9) or (d1 < -1e-9 and d2 > 1e-9)) and \
               ((d3 > 1e-9 and d4 < -1e-9) or (d3 < -1e-9 and d4 > 1e-9)):
                return True
    return False
