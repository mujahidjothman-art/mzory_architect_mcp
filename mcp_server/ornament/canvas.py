"""Relief canvas: a 2.5D height field in millimetres, sculpted with analytic primitives.

Coordinates: x to the right, z up (the elevation of the ornament), height h toward the viewer.
A 2.5D field has no undercuts by construction, so whatever is sculpted here can be milled by a
3-axis CNC router, cut as a mould pattern, or carved - the fabrication route is never blocked by
the geometry. Standard library only.
"""
from __future__ import annotations

import math


def catmull(points, n_per=8, closed=False):
    """Smooth spline through control points (centripetal-ish uniform Catmull-Rom)."""
    pts = [tuple(p) for p in points]
    if len(pts) < 3:
        if len(pts) == 2:
            a, b = pts
            return [(a[0] + (b[0] - a[0]) * i / n_per, a[1] + (b[1] - a[1]) * i / n_per) for i in range(n_per + 1)]
        return pts
    if closed:
        ext = [pts[-1]] + pts + [pts[0], pts[1]]
    else:
        ext = [(2 * pts[0][0] - pts[1][0], 2 * pts[0][1] - pts[1][1])] + pts + \
              [(2 * pts[-1][0] - pts[-2][0], 2 * pts[-1][1] - pts[-2][1])]
    out = []
    for i in range(1, len(ext) - 2):
        p0, p1, p2, p3 = ext[i - 1], ext[i], ext[i + 1], ext[i + 2]
        for k in range(n_per):
            t = k / n_per
            t2, t3 = t * t, t * t * t
            out.append(tuple(0.5 * ((2 * p1[j]) + (-p0[j] + p2[j]) * t + (2 * p0[j] - 5 * p1[j] + 4 * p2[j] - p3[j]) * t2 +
                                    (-p0[j] + 3 * p1[j] - 3 * p2[j] + p3[j]) * t3) for j in range(2)))
    out.append(ext[-2] if not closed else out[0])
    return out


def rot(pts, ang_deg, cx=0.0, cz=0.0):
    a = math.radians(ang_deg)
    c, s = math.cos(a), math.sin(a)
    return [(cx + (x - cx) * c - (z - cz) * s, cz + (x - cx) * s + (z - cz) * c) for x, z in pts]


def move(pts, dx, dz):
    return [(x + dx, z + dz) for x, z in pts]


def scale(pts, k, kz=None, cx=0.0, cz=0.0):
    kz = k if kz is None else kz
    return [(cx + (x - cx) * k, cz + (z - cz) * kz) for x, z in pts]


def mirror_x(pts):
    return [(-x, z) for x, z in pts]


# Cross-section shapes: s = 0 on the spine, 1 at the edge -> 0..1 height factor.
CROSS = {
    'round': lambda s: math.sqrt(max(0.0, 1 - s * s)),
    'soft': lambda s: (1 - s * s) ** 0.75,
    'leaf': lambda s: math.sqrt(max(0.0, 1 - s * s)) * (0.82 + 0.18 * s * s),  # slightly cupped blade
    'cup': lambda s: (1 - s ** 6) * (0.55 + 0.45 * s * s),                     # spoon: raised rims
    'flat': lambda s: min(1.0, 4.0 * (1 - s)),
    'v': lambda s: 1 - s,
    'ogee': lambda s: 0.5 + 0.5 * math.cos(math.pi * s),
}


class Relief:
    """Height field covering [x0, x1] x [z0, z1] mm at res mm per pixel."""

    def __init__(self, x0, x1, z0, z1, res):
        self.res = float(res)
        self.x0, self.z1 = float(x0), float(z1)
        self.w = max(8, int(math.ceil((x1 - x0) / res)))
        self.h = max(8, int(math.ceil((z1 - z0) / res)))
        self.x1 = self.x0 + self.w * self.res
        self.z0 = self.z1 - self.h * self.res
        self.H = [0.0] * (self.w * self.h)
        self.min_positive = []   # widths of raised features (fabrication check)
        self.min_groove = []     # widths of carved grooves

    # pixel helpers -----------------------------------------------------------
    def _span(self, xmin, xmax, zmin, zmax):
        r = self.res
        i0 = max(0, int((xmin - self.x0) / r))
        i1 = min(self.w - 1, int((xmax - self.x0) / r) + 1)
        j0 = max(0, int((self.z1 - zmax) / r))
        j1 = min(self.h - 1, int((self.z1 - zmin) / r) + 1)
        return i0, i1, j0, j1

    def px(self, i):
        return self.x0 + (i + 0.5) * self.res

    def pz(self, j):
        return self.z1 - (j + 0.5) * self.res

    # primitives --------------------------------------------------------------
    def stroke(self, spine, width, height, base=0.0, cross='round', mode='max', cap=True):
        """Sweep a variable-width, variable-height bead along a polyline spine.

        width / height / base: numbers or functions of t in [0, 1] along the spine (arc length).
        mode 'max' keeps the higher surface (layered carving), 'add' piles on top, 'carve' cuts in.
        """
        if len(spine) < 2:
            return
        wf = width if callable(width) else (lambda t, v=width: v)
        hf = height if callable(height) else (lambda t, v=height: v)
        bf = base if callable(base) else (lambda t, v=base: v)
        cf = CROSS[cross] if isinstance(cross, str) else cross
        seg = []
        tot = 0.0
        for a, b in zip(spine, spine[1:]):
            L = math.hypot(b[0] - a[0], b[1] - a[1])
            if L > 1e-9:
                seg.append((a, b, L, tot))
                tot += L
        if tot <= 0:
            return
        wmax = max(wf(k / 20.0) for k in range(21))
        self.min_positive.append(wmax) if mode != 'carve' else self.min_groove.append(wmax)
        H, W, res = self.H, self.w, self.res
        acc = {} if mode != 'max' else None
        ns = len(seg)
        for si, (a, b, L, s0) in enumerate(seg):
            ux, uz = (b[0] - a[0]) / L, (b[1] - a[1]) / L
            prev = seg[si - 1] if si > 0 else None
            nxt = seg[si + 1] if si < ns - 1 else None
            ta, tb = s0 / tot, (s0 + L) / tot
            hw = max(wf(ta), wf(tb), wf((ta + tb) / 2)) / 2.0 + res
            i0, i1, j0, j1 = self._span(min(a[0], b[0]) - hw, max(a[0], b[0]) + hw,
                                        min(a[1], b[1]) - hw, max(a[1], b[1]) + hw)
            for j in range(j0, j1 + 1):
                z = self.z1 - (j + 0.5) * res
                row = j * W
                for i in range(i0, i1 + 1):
                    x = self.x0 + (i + 0.5) * res
                    vx, vz = x - a[0], z - a[1]
                    along = vx * ux + vz * uz
                    if along < 0:
                        if prev is None:
                            if not cap:
                                continue
                        else:  # join wedge only: skip what the previous segment covers
                            pa, pb, pL, _ = prev
                            pal = ((x - pa[0]) * (pb[0] - pa[0]) + (z - pa[1]) * (pb[1] - pa[1])) / pL
                            if pal <= pL:
                                continue
                        along = 0.0
                    elif along > L:
                        if nxt is None:
                            if not cap:
                                continue
                        else:
                            na, nb, nL, _ = nxt
                            nal = ((x - na[0]) * (nb[0] - na[0]) + (z - na[1]) * (nb[1] - na[1])) / nL
                            if nal >= 0:
                                continue
                        along = L
                    dx, dz = vx - along * ux, vz - along * uz
                    d = math.sqrt(dx * dx + dz * dz)
                    t = (s0 + along) / tot
                    half = wf(t) / 2.0
                    if half <= 1e-6 or d >= half:
                        continue
                    v = cf(d / half) * hf(t)
                    k = row + i
                    if acc is None:
                        v += bf(t)
                        if v > H[k]:
                            H[k] = v
                    elif v > acc.get(k, 0.0):
                        acc[k] = v
        if acc:
            for k, v in acc.items():
                if mode == 'add':
                    H[k] += v
                elif H[k] > 0:
                    H[k] = max(H[k] - v, H[k] * 0.35)

    def blade(self, base_pt, angle, length, width, height, base=0.0, curve=0.0, p=0.8, q=0.7, cross='leaf',
              tip_lift=0.0, n=14):
        """Leaf / petal / feather: pointed both ends, widest at t = 0.5**(1/p); curve bends the spine
        (mm of sideways bow at mid-length), tip_lift raises the tip (turned-over leaf tips)."""
        a = math.radians(angle)
        ux, uz = math.cos(a), math.sin(a)
        nx, nz = -uz, ux
        spine = []
        for k in range(n + 1):
            t = k / n
            bow = curve * 4 * t * (1 - t) if curve else 0.0
            bow += curve * 0.0
            spine.append((base_pt[0] + ux * length * t + nx * bow, base_pt[1] + uz * length * t + nz * bow))

        def wf(t):
            return width * math.sin(math.pi * min(1.0, max(0.0, t)) ** p) ** q

        def hf(t):
            return height * (0.75 + 0.25 * math.sin(math.pi * t)) * (1 + tip_lift * t ** 3)

        self.stroke(spine, wf, hf, base, cross)
        return spine

    def dome(self, cx, cz, rx, rz, height, base=0.0, power=0.5, mode='max'):
        H, W, res = self.H, self.w, self.res
        i0, i1, j0, j1 = self._span(cx - rx, cx + rx, cz - rz, cz + rz)
        self.min_positive.append(2 * min(rx, rz))
        for j in range(j0, j1 + 1):
            z = self.z1 - (j + 0.5) * res
            dz = (z - cz) / rz
            for i in range(i0, i1 + 1):
                dx = (self.x0 + (i + 0.5) * res - cx) / rx
                r2 = dx * dx + dz * dz
                if r2 >= 1:
                    continue
                v = height * (1 - r2) ** power
                k = j * W + i
                if mode == 'max':
                    if v + base > H[k]:
                        H[k] = v + base
                elif mode == 'add':
                    H[k] += v
                else:
                    if H[k] > 0:
                        H[k] = max(H[k] - v, 0.0)

    def plate(self, cx, cz, w, h, height, radius=0.0, edge=3.0, shape='rect', base=0.0):
        """Flat plaque / panel with rounded plan corners and an eased (quarter-round) edge of `edge` mm."""
        H, W, res = self.H, self.w, self.res
        i0, i1, j0, j1 = self._span(cx - w / 2, cx + w / 2, cz - h / 2, cz + h / 2)
        hx, hz = w / 2.0, h / 2.0
        r = min(radius, hx, hz)
        for j in range(j0, j1 + 1):
            z = self.z1 - (j + 0.5) * res - cz
            for i in range(i0, i1 + 1):
                x = self.x0 + (i + 0.5) * res - cx
                if shape == 'ellipse':
                    q = math.sqrt((x / hx) ** 2 + (z / hz) ** 2)
                    sd = (q - 1) * min(hx, hz)
                else:
                    qx, qz = abs(x) - hx + r, abs(z) - hz + r
                    sd = math.hypot(max(qx, 0), max(qz, 0)) + min(max(qx, qz), 0) - r
                if sd >= 0:
                    continue
                f = 1.0 if edge <= 0 else math.sqrt(max(0.0, 1 - max(0.0, 1 + sd / edge) ** 2))
                v = base + height * f
                k = j * W + i
                if v > H[k]:
                    H[k] = v

    def poly_plate(self, poly, height, edge=3.0, base=0.0):
        """Flat plaque of any convex or concave outline with an eased edge (signed distance to the polygon)."""
        H, W, res = self.H, self.w, self.res
        xs = [q[0] for q in poly]
        zs = [q[1] for q in poly]
        i0, i1, j0, j1 = self._span(min(xs), max(xs), min(zs), max(zs))
        edges = list(zip(poly, poly[1:] + poly[:1]))
        for j in range(j0, j1 + 1):
            z = self.z1 - (j + 0.5) * res
            for i in range(i0, i1 + 1):
                x = self.x0 + (i + 0.5) * res
                inside = False
                dmin = 1e18
                for (ax, az), (bx, bz) in edges:
                    if (az > z) != (bz > z) and x < ax + (z - az) * (bx - ax) / (bz - az):
                        inside = not inside
                    ex, ez = bx - ax, bz - az
                    L2 = ex * ex + ez * ez or 1e-12
                    t = max(0.0, min(1.0, ((x - ax) * ex + (z - az) * ez) / L2))
                    dx, dz = x - ax - t * ex, z - az - t * ez
                    dd = dx * dx + dz * dz
                    if dd < dmin:
                        dmin = dd
                if not inside:
                    continue
                d = math.sqrt(dmin)
                f = 1.0 if edge <= 0 or d >= edge else math.sqrt(max(0.0, 1 - (1 - d / edge) ** 2))
                v = base + height * f
                k = j * W + i
                if v > H[k]:
                    H[k] = v

    def arc_spine(self, cx, cz, r, a0, a1, n=48, rz=None):
        rz = r if rz is None else rz
        return [(cx + r * math.cos(math.radians(a0 + (a1 - a0) * k / n)),
                 cz + rz * math.sin(math.radians(a0 + (a1 - a0) * k / n))) for k in range(n + 1)]

    def groove(self, spine, width, depth, cross='v'):
        self.stroke(spine, width, depth, cross=cross, mode='carve')

    # finishing --------------------------------------------------------------
    def blur(self, passes=1):
        W, Hh = self.w, self.h
        for _ in range(passes):
            src = self.H
            out = src[:]
            for j in range(1, Hh - 1):
                r0, r1, r2 = (j - 1) * W, j * W, (j + 1) * W
                for i in range(1, W - 1):
                    if src[r1 + i] == 0 and src[r0 + i] == 0 and src[r2 + i] == 0:
                        continue
                    out[r1 + i] = (src[r0 + i - 1] + 2 * src[r0 + i] + src[r0 + i + 1] + 2 * src[r1 + i - 1] +
                                   4 * src[r1 + i] + 2 * src[r1 + i + 1] + src[r2 + i - 1] + 2 * src[r2 + i] +
                                   src[r2 + i + 1]) / 16.0
            self.H = out

    def max_h(self):
        return max(self.H) if self.H else 0.0

    def crop(self, margin_mm=2.0):
        """Shrink the canvas to the sculpted area plus a margin (keeps the grid aligned)."""
        W = self.w
        js = [j for j in range(self.h) if any(v > 0.05 for v in self.H[j * W:(j + 1) * W])]
        if not js:
            return
        cols = [i for i in range(W) if any(self.H[j * W + i] > 0.05 for j in js)]
        m = int(math.ceil(margin_mm / self.res))
        i0, i1 = max(0, cols[0] - m), min(W - 1, cols[-1] + m)
        j0, j1 = max(0, js[0] - m), min(self.h - 1, js[-1] + m)
        nw, nh = i1 - i0 + 1, j1 - j0 + 1
        newH = []
        for j in range(j0, j1 + 1):
            newH.extend(self.H[j * W + i0:j * W + i1 + 1])
        self.x0 += i0 * self.res
        self.z1 -= j0 * self.res
        self.w, self.h = nw, nh
        self.x1 = self.x0 + nw * self.res
        self.z0 = self.z1 - nh * self.res
        self.H = newH
