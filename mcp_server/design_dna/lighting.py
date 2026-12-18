"""Lumen method: how many luminaires, where, and how much light a real scheme gives. Standard library only.

The targets, the utilisation factors and the grid rule are those of the SketchUp extension
(standards/lighting.rb); tests/python/test_design_dna_tools.py compares the two tables, so they cannot
drift apart. Lengths in mm, illuminance in lux.
"""
from __future__ import annotations

import math

# room type: (lux, range, work plane mm, basis)
TARGETS = {
    "living": (150, "100-300", 750, "typical residential design value (SLL/IES RP-11 ranges)"),
    "reception": (200, "150-300", 750, "typical design value for a guest/majlis room"),
    "bedroom": (100, "50-150", 750, "typical residential design value; bedside reading 300 lx task"),
    "kitchen": (300, "150-300", 900, "typical residential design value (general)"),
    "kitchen_worktop": (500, "300-500", 900, "typical task value on worktop (under-cabinet light)"),
    "bathroom": (150, "100-200", 750, "typical residential design value (general)"),
    "bathroom_mirror": (400, "300-500", 1600, "typical vertical illuminance at the face"),
    "dining": (200, "150-300", 750, "typical design value on the table"),
    "corridor": (100, "50-100", 0, "EN 12464-1 circulation areas 100 lx (workplace value used as upper bound)"),
    "stairs": (150, "100-150", 0, "EN 12464-1 stairs 150 lx (workplace value used as upper bound)"),
    "office": (500, "300-500", 750, "EN 12464-1 writing, reading, data processing 500 lx"),
    "garage": (75, "50-150", 0, "EN 12464-1 parking areas 75 lx (car park value)"),
    "exterior_entrance": (30, "20-50", 0, "typical residential entrance value (EN 12464-2 is the outdoor standard)"),
}
UF_LIGHT = [(0.6, 0.40), (0.8, 0.47), (1.0, 0.52), (1.25, 0.57), (1.5, 0.61), (2.0, 0.66), (2.5, 0.69), (3.0, 0.72),
            (4.0, 0.75), (5.0, 0.77)]
REFLECTANCE = {"light": (1.0, "0.7/0.5/0.2"), "medium": (0.88, "0.5/0.3/0.2"), "dark": (0.78, "0.3/0.1/0.1")}

# Light reaching the work plane, relative to a recessed downlight in the same room [assumed, representative]:
# a pendant is diffuse (part goes up), a cove only bounces off the ceiling (absolute UF ~0.20).
PENDANT_FACTOR = 0.8
COVE_UF = 0.20
COVE_LM_PER_M = 700     # typical 24 V strip for a cove, 8-10 W/m
LINEAR_LM_PER_M = 1200  # typical recessed linear profile, 12-14 W/m
SOURCES = ["CIBSE/SLL Code for Lighting (2022)", "EN 12464-1:2021 (workplaces only: home values are design advice)",
           "ANSI/IES RP-11-20 Lighting for Interior and Exterior Residential Environments"]


def utilisation(k, reflectance="light"):
    f = REFLECTANCE[reflectance][0]
    if k <= UF_LIGHT[0][0]:
        return UF_LIGHT[0][1] * f
    for (k0, u0), (k1, u1) in zip(UF_LIGHT, UF_LIGHT[1:]):
        if k <= k1:
            return (u0 + (u1 - u0) * (k - k0) / (k1 - k0)) * f
    return UF_LIGHT[-1][1] * f


def grid(n_min, length_m, width_m, smax_m):
    """Smallest rows x cols >= n_min with spacing <= smax, cells as square as possible."""
    best = None
    for rows in range(max(1, math.ceil(width_m / smax_m)), 41):
        cols = max(math.ceil(n_min / rows), math.ceil(length_m / smax_m), 1)
        key = (rows * cols, abs(length_m / cols - width_m / rows))
        if best is None or key < best[0]:
            best = (key, rows, cols)
    return best[1], best[2]


def scheme_light(scheme, uf, mf, area):
    """Lux given by each source of a real scheme (general light only)."""
    out = []
    for s in scheme:
        lm = s["lumens"] * s.get("count", 1) if s.get("lumens") else s["lm_per_m"] * s["length_m"]
        u = {"cove": COVE_UF, "pendant": uf * PENDANT_FACTOR}.get(s["kind"], uf)
        out.append({"kind": s["kind"], "lumens": round(lm), "UF": round(u, 3), "lux": round(lm * u * mf / area, 1)})
    return out


def calculate(length_mm, width_mm, ceiling_height_mm, room_type="living", target_lux=None, luminaire_lumens=800,
              luminaire_watts=9, reflectance="light", maintenance_factor=0.8, work_plane_mm=None, max_shr=1.5,
              suspension_mm=0, scheme=None, origin=(0, 0)):
    """Lumen method for a rectangular room. `origin` = its south-west corner, used for the positions."""
    lux, rng, plane, basis = TARGETS[room_type]
    target = float(target_lux or lux)
    wp = plane if work_plane_mm is None else work_plane_mm
    L, W = length_mm / 1000.0, width_mm / 1000.0
    hm = (ceiling_height_mm - suspension_mm - wp) / 1000.0
    if hm <= 0.3:
        raise ValueError(f"ارتفاع الإنارة فوق مستوى العمل {hm * 100:.0f} سم فقط: راجع ceiling_height_mm و suspension_mm.")
    area = L * W
    k = L * W / (hm * (L + W))
    uf, mf = utilisation(k, reflectance), maintenance_factor
    required = target * area / (uf * mf)
    rows, cols = grid(max(math.ceil(required / luminaire_lumens), 1), L, W, max_shr * hm)
    n = rows * cols
    sx, sy = length_mm / cols, width_mm / rows
    achieved = n * luminaire_lumens * uf * mf / area
    res = {
        "room": {"length_mm": length_mm, "width_mm": width_mm, "ceiling_height_mm": ceiling_height_mm, "area_m2": round(area, 2),
                 "room_type": room_type, "work_plane_mm": wp, "reflectance": REFLECTANCE[reflectance][1]},
        "target_lux": target, "target_range": rng, "target_basis": basis if not target_lux else "given by the user",
        "room_index_K": round(k, 3), "UF": round(uf, 3), "MF": mf, "required_lm": round(required),
        "downlights": {"fixtures": n, "rows": rows, "cols": cols, "luminaire_lm": luminaire_lumens,
                       "spacing_mm": [round(sx), round(sy)], "wall_offset_mm": [round(sx / 2), round(sy / 2)],
                       "achieved_lux": round(achieved, 1), "power_w": round(n * luminaire_watts, 1),
                       "power_density_w_m2": round(n * luminaire_watts / area, 2),
                       "positions_mm": [[round(origin[0] + sx * (c + 0.5)), round(origin[1] + sy * (r + 0.5))]
                                        for r in range(rows) for c in range(cols)]},
        "linear_cove_alternative": _linear_cove(length_mm, width_mm, target, uf, mf, area, origin),
        "formula": f"N = E·A/(φ·UF·MF) = {target:g}×{area:.1f}/({luminaire_lumens:g}×{uf:.3f}×{mf:g}) = "
                   f"{required / luminaire_lumens:.2f} → {n}",
        "sources": SOURCES,
    }
    if scheme:
        rows_ = scheme_light(scheme, uf, mf, area)
        total = sum(r["lux"] for r in rows_)
        missing = max(0.0, target - total)
        res["scheme"] = {"sources": rows_, "total_lux": round(total, 1), "meets_target": total >= 0.95 * target,
                         "missing_lux": round(missing, 1),
                         "extra_downlights": 0 if total >= 0.95 * target
                         else math.ceil(missing * area / (luminaire_lumens * uf * mf))}
    return res


def _linear_cove(length_mm, width_mm, target, uf, mf, area, origin):
    """The scheme of most reference images: a perimeter cove 600 mm from the walls plus two linear profiles
    along the long sides, sized so that together they reach the target."""
    inset = 600
    cl, cw = length_mm - 2 * inset, width_mm - 2 * inset
    if min(cl, cw) < 800:
        return None  # room too small for a raft with a cove
    cove_m = 2 * (cl + cw) / 1000.0
    cove_lux = cove_m * COVE_LM_PER_M * COVE_UF * mf / area
    need_m = max(0.0, target - cove_lux) * area / (uf * mf * LINEAR_LM_PER_M)
    long_x = length_mm >= width_mm
    avail = (cl if long_x else cw) / 1000.0
    each = min(max(need_m / 2, 0.6), avail)
    lux = cove_lux + 2 * each * LINEAR_LM_PER_M * uf * mf / area
    x0, y0 = origin
    off = 350  # line centre from the wall, inside the 600 mm band
    if long_x:
        a, b = x0 + (length_mm - each * 1000) / 2, x0 + (length_mm + each * 1000) / 2
        lines = [[[round(a), round(y)], [round(b), round(y)]] for y in (y0 + off, y0 + width_mm - off)]
    else:
        a, b = y0 + (width_mm - each * 1000) / 2, y0 + (width_mm + each * 1000) / 2
        lines = [[[round(x), round(a)], [round(x), round(b)]] for x in (x0 + off, x0 + length_mm - off)]
    return {"cove": {"length_m": round(cove_m, 2), "lm_per_m": COVE_LM_PER_M, "UF": COVE_UF, "lux": round(cove_lux, 1),
                     "rectangle_mm": [[x0 + inset, y0 + inset], [x0 + length_mm - inset, y0 + width_mm - inset]]},
            "linear": {"profiles": 2, "length_each_m": round(each, 2), "lm_per_m": LINEAR_LM_PER_M, "lines_mm": lines},
            "total_lux": round(lux, 1), "meets_target": lux >= 0.95 * target,
            "tag": "assumed", "source": "UF of a cove ≈0.20 and strip outputs are representative: confirm with photometry (DIALux/Relux)"}
