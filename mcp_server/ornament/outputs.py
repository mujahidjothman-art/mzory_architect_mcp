"""Outputs of a relief: shaded preview, 16-bit CNC heightmap, closed STL solid, DXF outline, SketchUp mesh."""
from __future__ import annotations

import math
import os
import struct
import zlib


def _png(path, w, h, rows, color_type, depth):
    def chunk(tag, data):
        c = struct.pack('>I', len(data)) + tag + data
        return c + struct.pack('>I', zlib.crc32(tag + data) & 0xFFFFFFFF)

    raw = b''.join(b'\x00' + r for r in rows)
    with open(path, 'wb') as f:
        f.write(b'\x89PNG\r\n\x1a\n')
        f.write(chunk(b'IHDR', struct.pack('>IIBBBBB', w, h, depth, color_type, 0, 0, 0)))
        f.write(chunk(b'IDAT', zlib.compress(raw, 6)))
        f.write(chunk(b'IEND', b''))


def heightmap_png16(rel, path):
    """Greyscale 16-bit: white = highest point. Import in Vectric Aspire / ArtCAM / Carveco as a relief."""
    zmax = rel.max_h() or 1.0
    W = rel.w
    rows = []
    for j in range(rel.h):
        rows.append(b''.join(struct.pack('>H', int(65535 * max(0.0, v) / zmax)) for v in rel.H[j * W:(j + 1) * W]))
    _png(path, rel.w, rel.h, rows, 0, 16)
    return zmax


def preview_png(rel, path, base_rgb=(222, 214, 200), wall_rgb=(206, 200, 190), light_deg=(135, 40), scale=1):
    """Raking-light preview with self shadows and cavity darkening (what the carving will look like)."""
    W, Hh, res = rel.w, rel.h, rel.res
    H = rel.H
    az, el = math.radians(light_deg[0]), math.radians(light_deg[1])
    L = (math.cos(az) * math.cos(el), math.sin(el), math.sin(az) * math.cos(el))  # (x, toward viewer, z up)
    # light comes from the upper left: step toward it in pixel space
    sx, sz = math.cos(az), math.sin(az)
    rise = math.tan(el) * res
    # cavity term from a coarse blur
    blur = H[:]
    for _ in range(3):
        nb = blur[:]
        for j in range(1, Hh - 1):
            for i in range(1, W - 1):
                k = j * W + i
                nb[k] = (blur[k - 1] + blur[k + 1] + blur[k - W] + blur[k + W] + blur[k] * 2) / 6.0
        blur = nb
    rows = []
    for j in range(Hh):
        row = bytearray()
        for i in range(W):
            k = j * W + i
            h = H[k]
            hl = H[k - 1] if i > 0 else h
            hr = H[k + 1] if i < W - 1 else h
            hu = H[k - W] if j > 0 else h
            hd = H[k + W] if j < Hh - 1 else h
            nx = -(hr - hl) / (2 * res)
            nz = -(hu - hd) / (2 * res)
            nl = math.sqrt(nx * nx + 1 + nz * nz)
            lam = max(0.0, (nx * L[0] + L[1] + nz * L[2]) / nl)
            # cast shadow
            occ = 0.0
            for s in range(2, 48, 3):
                fx = i - sx * s
                fy = j - sz * s
                ii, jj = int(fx), int(fy)
                if ii < 0 or jj < 0 or ii >= W - 1 or jj >= Hh - 1:
                    break
                ax, ay = fx - ii, fy - jj
                q = jj * W + ii
                hv = (H[q] * (1 - ax) + H[q + 1] * ax) * (1 - ay) + (H[q + W] * (1 - ax) + H[q + W + 1] * ax) * ay
                o = (hv - h - s * rise) / (1.0 + 0.15 * s * res)
                if o > occ:
                    occ = o
            sh = 1.0 - 0.55 * min(1.0, occ / 4.0)
            cav = max(0.0, min(1.0, (blur[k] - h) / 6.0))
            ao = 1.0 - 0.55 * cav
            col = base_rgb if h > 0.05 else wall_rgb
            lit = (0.28 + 0.85 * lam * sh) * ao
            row += bytes(max(0, min(255, int(c * lit))) for c in col)
        rows.append(bytes(row))
    _png(path, W, Hh, rows, 2, 8)


def _grid(rel, step, backing):
    W = rel.w
    xs = list(range(0, rel.w, step))
    if xs[-1] != rel.w - 1:
        xs.append(rel.w - 1)
    js = list(range(0, rel.h, step))
    if js[-1] != rel.h - 1:
        js.append(rel.h - 1)
    return xs, js


def stl_solid(rel, path, backing=10.0, step=1):
    """Closed binary STL (top = backing + relief, flat back at z = 0): x, y in the ornament plane,
    z = height out of the block - ready for CNC CAM, 3D printing or a mould master."""
    xs, js = _grid(rel, step, backing)
    W = rel.w
    X = [rel.px(i) for i in xs]
    Y = [rel.pz(j) for j in js]
    Z = [[backing + rel.H[j * W + i] for i in xs] for j in js]
    tris = []

    def t(a, b, c):
        tris.append((a, b, c))

    nx, ny = len(xs), len(js)
    for r in range(ny - 1):
        for c in range(nx - 1):
            p00 = (X[c], Y[r], Z[r][c])
            p10 = (X[c + 1], Y[r], Z[r][c + 1])
            p01 = (X[c], Y[r + 1], Z[r + 1][c])
            p11 = (X[c + 1], Y[r + 1], Z[r + 1][c + 1])
            t(p00, p01, p10)
            t(p10, p01, p11)
            b00, b10, b01, b11 = [(p[0], p[1], 0.0) for p in (p00, p10, p01, p11)]
            t(b00, b10, b01)
            t(b10, b11, b01)
    # side walls
    def wall(pts):
        for a, b in zip(pts, pts[1:]):
            a0, b0 = (a[0], a[1], 0.0), (b[0], b[1], 0.0)
            t(a, a0, b)
            t(b, a0, b0)
    wall([(X[c], Y[0], Z[0][c]) for c in range(nx)][::-1])
    wall([(X[c], Y[-1], Z[-1][c]) for c in range(nx)])
    wall([(X[0], Y[r], Z[r][0]) for r in range(ny)])
    wall([(X[-1], Y[r], Z[r][-1]) for r in range(ny)][::-1])
    with open(path, 'wb') as f:
        f.write(b'Mzory ornament relief (mm)'.ljust(80, b' '))
        f.write(struct.pack('<I', len(tris)))
        for a, b, c in tris:
            ux, uy, uz = b[0] - a[0], b[1] - a[1], b[2] - a[2]
            vx, vy, vz = c[0] - a[0], c[1] - a[1], c[2] - a[2]
            n = (uy * vz - uz * vy, uz * vx - ux * vz, ux * vy - uy * vx)
            ln = math.sqrt(n[0] ** 2 + n[1] ** 2 + n[2] ** 2) or 1.0
            f.write(struct.pack('<12fH', n[0] / ln, n[1] / ln, n[2] / ln, *a, *b, *c, 0))
    return len(tris)


def contours(rel, level=0.3, step=1):
    """Marching squares outline(s) of the raised area -> list of closed polylines (mm)."""
    W = rel.w
    xs, js = _grid(rel, step, 0)
    val = [[rel.H[j * W + i] - level for i in xs] for j in js]
    X = [rel.px(i) for i in xs]
    Y = [rel.pz(j) for j in js]
    segs = []

    def lerp(p, q, a, b):
        t = a / (a - b) if a != b else 0.5
        return (round(p[0] + (q[0] - p[0]) * t, 3), round(p[1] + (q[1] - p[1]) * t, 3))

    for r in range(len(js) - 1):
        for c in range(len(xs) - 1):
            a, b, cc, d = val[r][c], val[r][c + 1], val[r + 1][c + 1], val[r + 1][c]
            pa, pb, pc, pd = (X[c], Y[r]), (X[c + 1], Y[r]), (X[c + 1], Y[r + 1]), (X[c], Y[r + 1])
            edges = []
            for (p, q, u, v) in ((pa, pb, a, b), (pb, pc, b, cc), (pc, pd, cc, d), (pd, pa, d, a)):
                if (u > 0) != (v > 0):
                    edges.append(lerp(p, q, u, v))
            if len(edges) == 2:
                segs.append((edges[0], edges[1]))
            elif len(edges) == 4:
                segs.append((edges[0], edges[1]))
                segs.append((edges[2], edges[3]))
    # chain segments
    nbr = {}
    for s in segs:
        for p in s:
            nbr.setdefault(p, []).append(s)
    used = set()
    loops = []
    for s in segs:
        if id(s) in used:
            continue
        used.add(id(s))
        chain = [s[0], s[1]]
        while True:
            end = chain[-1]
            nxt = None
            for o in nbr.get(end, []):
                if id(o) not in used:
                    nxt = o
                    break
            if not nxt:
                break
            used.add(id(nxt))
            chain.append(nxt[1] if nxt[0] == end else nxt[0])
        if len(chain) > 3:
            loops.append(chain)
    return loops


def dxf(path, polylines, closed=True, layer='ORNAMENT_OUTLINE', extra=None):
    """Minimal AutoCAD R12 DXF (POLYLINE) - opens in AutoCAD, hot-wire / laser / router CAM."""
    out = ['0', 'SECTION', '2', 'ENTITIES']
    groups = [(layer, polylines, closed)] + (extra or [])
    for lay, pls, cl in groups:
        for pl in pls:
            out += ['0', 'POLYLINE', '8', lay, '66', '1', '70', '1' if cl else '0']
            for x, y in pl:
                out += ['0', 'VERTEX', '8', lay, '10', '%.3f' % x, '20', '%.3f' % y, '30', '0.0']
            out += ['0', 'SEQEND']
    out += ['0', 'ENDSEC', '0', 'EOF']
    with open(path, 'w') as f:
        f.write('\n'.join(out) + '\n')


def sketchup_mesh(rel, max_faces=24000, min_step=1):
    """Grid mesh of the raised area for SketchUp: [x, -h, z] vertices (mm), triangles. Background cells
    (all corners on the wall) are skipped; the step grows until the face budget is met."""
    W = rel.w
    step = min_step
    while True:
        xs, js = _grid(rel, step, 0)
        live = 0
        for r in range(len(js) - 1):
            for c in range(len(xs) - 1):
                if (rel.H[js[r] * W + xs[c]] > 0.05 or rel.H[js[r] * W + xs[c + 1]] > 0.05 or
                        rel.H[js[r + 1] * W + xs[c]] > 0.05 or rel.H[js[r + 1] * W + xs[c + 1]] > 0.05):
                    live += 1
        if live * 2 <= max_faces or step > 64:
            break
        step += 1
    idx = {}
    verts = []
    tris = []

    def vid(c, r):
        key = (c, r)
        if key not in idx:
            i, j = xs[c], js[r]
            idx[key] = len(verts)
            verts.append([round(rel.px(i), 2), round(-max(0.0, rel.H[j * W + i]), 2), round(rel.pz(j), 2)])
        return idx[key]

    for r in range(len(js) - 1):
        for c in range(len(xs) - 1):
            hs = (rel.H[js[r] * W + xs[c]], rel.H[js[r] * W + xs[c + 1]], rel.H[js[r + 1] * W + xs[c]],
                  rel.H[js[r + 1] * W + xs[c + 1]])
            if max(hs) <= 0.05:
                continue
            a, b, d, e = vid(c, r), vid(c + 1, r), vid(c, r + 1), vid(c + 1, r + 1)
            # face toward -Y (viewer): rows go down in z
            tris.append([a, d, b])
            tris.append([b, d, e])
    return verts, tris, step
