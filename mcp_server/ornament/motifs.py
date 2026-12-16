"""Parametric ornament motifs drawn into a Relief (mm). Each motif is registered with its style, category,
parameters (defaults, ranges, units) and canvas extents, so the engine, the MCP catalogue and the skills all
read one source of truth.

Conventions: width = overall width W (mm); for strips (egg-and-dart, bead-and-reel, guilloche, Greek key,
anthemion, rinceau) length = run length and height = band height; depth = maximum relief (mm).
"""
from __future__ import annotations

import math

from .canvas import catmull, rot, move, mirror_x

MOTIFS = {}


def motif(name, style, category, params, extents, desc):
    def deco(fn):
        MOTIFS[name] = {'name': name, 'style': style, 'category': category, 'params': params,
                        'extents': extents, 'draw': fn, 'description': desc}
        return fn
    return deco


def P(default, lo=None, hi=None, unit='mm', desc=''):
    return {'default': default, 'min': lo, 'max': hi, 'unit': unit, 'desc': desc}


COMMON = {
    'width': P(600, 40, 6000, 'mm', 'overall width'),
    'depth': P(0, 0, 300, 'mm', 'maximum relief, 0 = automatic (width / 10, strips: height / 4)'),
}


def spiral(cx, cz, r0, r1, turns, a0=0.0, n=60, cw=False):
    """Logarithmic spiral from radius r0 (outside) to r1 (eye) - volutes and scrolls."""
    pts = []
    k = math.log(r1 / r0) / (turns * 2 * math.pi)
    for i in range(n + 1):
        th = turns * 2 * math.pi * i / n
        r = r0 * math.exp(k * th)
        a = a0 + (-th if cw else th)
        pts.append((cx + r * math.cos(a), cz + r * math.sin(a)))
    return pts


# ============================================================================ helpers
def fingers(R, root, axis_deg, n, length, width, height, base, spread=60.0, curl=0.0, vein=True, cross='leaf'):
    """Fan of n pointed leaf fingers from root (acanthus lobe / palmette / feather fan)."""
    spines = []
    for k in range(n):
        f = 0 if n == 1 else (k / (n - 1) - 0.5)
        ang = axis_deg + f * spread
        ln = length * (1.0 - 0.28 * abs(f) * 2) ** 0.8
        sp = R.blade(root, ang, ln, width * (1 - 0.25 * abs(f)), height, base=base, curve=curl * f * length * 0.25,
                     p=0.55, q=0.62, cross=cross, tip_lift=0.25)
        spines.append(sp)
        if vein:
            R.groove(sp[2:-3], width * 0.12, height * 0.35)
    return spines


def acanthus_leaf(R, cx, cz, h, d, lean=0.0, lobes=2, base=0.0, mirror=False, flip=False):
    """Acanthus leaf of height h from (cx, cz) upward (flip = hanging down, mirror = leaning the other way):
    a cupped leaf body, `lobes` pairs of overlapping side lobes each split into a fan of veined pointed fingers
    curling upward, raised veins from the midrib, eyes (dark pockets) where lobes overlap, a raffled top lobe
    and an overturned tip; the midrib is a narrow raised pipe between two channels."""
    sx = -1.0 if mirror else 1.0
    sz = -1.0 if flip else 1.0

    def T(q):
        return (cx + sx * q[0], cz + sz * q[1])

    def A(a):
        r = math.radians(a)
        return math.degrees(math.atan2(sz * math.sin(r), sx * math.cos(r)))

    rib_l = catmull([(0, 0), (lean * 0.15 * h, 0.4 * h), (lean * 0.45 * h, 0.78 * h), (lean * 0.7 * h, 0.96 * h)], 10)
    rib = [T(q) for q in rib_l]

    def at(t):
        return rib_l[int(t * (len(rib_l) - 1))]

    # leaf body
    R.stroke(rib, lambda t: h * 0.34 * math.sin(math.pi * min(1.0, 0.08 + t) ** 0.75) ** 0.7, d * 0.2, base=base,
             cross='cup')
    lobe_t = [0.14, 0.38, 0.6][:max(1, min(3, int(lobes)))]
    for li, t in enumerate(lobe_t):
        q = at(t)
        for s in (-1, 1):
            axis = 90 - s * (72 - li * 16) + lean * 18
            L = h * (0.44 - 0.07 * li)
            ar = math.radians(axis)
            ux, uz = math.cos(ar), math.sin(ar)
            # lobe body (cupped), slightly lifted toward its tip
            R.blade(T(q), A(axis), L * 0.92, L * 0.62, d * 0.36, base=base + d * 0.06, curve=s * L * 0.1,
                    p=0.55, q=0.5, cross='cup', tip_lift=0.4)
            root = (q[0] + ux * L * 0.42, q[1] + uz * L * 0.42)
            nf = 5 if li == 0 else 4
            for k in range(nf):
                f = k / (nf - 1) - 0.5
                fa = axis + s * 10 + f * 78
                fl = L * (0.6 - 0.22 * abs(f))
                sp = R.blade(T(root), A(fa), fl, L * 0.17, d * 0.3, base=base + d * (0.2 + 0.04 * (0.5 - abs(f))),
                             curve=sx * sz * s * fl * 0.12, p=0.5, q=0.6, cross='leaf', tip_lift=0.5)
                R.groove(sp[2:-3], max(L * 0.022, R.res * 1.5), d * 0.1)
            # raised vein from the midrib to the lobe
            R.stroke([T(q), T(root)], L * 0.06, d * 0.14, base=base + d * 0.3)
            # eye between this lobe and the next one up
            ea = math.radians(axis + s * 32)
            eye = (q[0] + math.cos(ea) * L * 0.3, q[1] + math.sin(ea) * L * 0.3)
            R.blade(T(eye), A(axis + s * 60), L * 0.2, L * 0.07, d * 0.4, p=0.7, q=0.7, cross='round') if False else None
            R.dome(T(eye)[0], T(eye)[1], L * 0.045, L * 0.075, d * 0.5, mode='carve')
    # top lobe: raffled fan pointing up, tip overturned
    q = at(0.8)
    R.blade(T(q), A(90 + lean * 25), h * 0.26, h * 0.3, d * 0.32, base=base + d * 0.1, p=0.6, q=0.5, cross='cup')
    for k in range(7):
        f = k / 6 - 0.5
        sp = R.blade(T((q[0], q[1] + h * 0.04)), A(90 + lean * 25 + f * 130), h * (0.2 - 0.07 * abs(f)), h * 0.06,
                     d * 0.28, base=base + d * 0.3, p=0.5, q=0.6, tip_lift=0.5)
        R.groove(sp[2:-3], max(h * 0.008, R.res * 1.5), d * 0.08)
    tip = rib_l[-1]
    R.blade(T((tip[0], tip[1] + h * 0.03)), A(-90 + lean * 10), h * 0.12, h * 0.11, d * 0.3, base=base + d * 0.55,
            p=0.4, q=0.5, cross='round')
    # midrib pipe and its two channels
    R.stroke(rib[:int(len(rib) * 0.82)], lambda t: h * (0.038 - 0.022 * t), d * 0.2, base=base + d * 0.36, cross='round')
    for off in (-1, 1):
        ch = [T((x + off * h * (0.045 - 0.025 * k / len(rib_l)), z)) for k, (x, z) in enumerate(rib_l[1:-4])]
        R.groove(ch, max(h * 0.014, R.res * 1.5), d * 0.12, cross='round')
    return rib


def rosette(R, cx, cz, r, d, petals=8, layers=3, base=0.0, seeds=True):
    for L in range(layers):
        k = 1 - L * (0.62 / max(layers, 1))
        off = (180.0 / petals) * (L % 2)
        for i in range(petals):
            a = off + i * 360.0 / petals
            ar = math.radians(a)
            root = (cx + math.cos(ar) * r * 0.1 * k, cz + math.sin(ar) * r * 0.1 * k)
            sp = R.blade(root, a, r * 0.95 * k, r * 0.62 * k * (6.0 / petals) ** 0.5, d * (0.32 + 0.08 * L),
                         base=base + d * 0.18 * L, p=0.7, q=0.45, cross='cup', tip_lift=0.35)
            R.groove(sp[3:-4], lambda t, k=k: max(r * 0.03 * k, R.res * 2.5) * (1 - 0.6 * t), d * 0.1, cross='round')
            # notched (heart-shaped) petal tip
            tip = sp[-1]
            R.dome(tip[0], tip[1], r * 0.03 * k, r * 0.03 * k, d * 0.3, mode='carve')
    R.dome(cx, cz, r * 0.2, r * 0.2, d * 0.35, base=base + d * 0.55)
    if seeds:
        for i in range(10):
            a = i * 137.5
            rr = r * 0.13 * math.sqrt((i + 0.5) / 10)
            R.dome(cx + rr * math.cos(math.radians(a)), cz + rr * math.sin(math.radians(a)), r * 0.035, r * 0.035,
                   d * 0.12, base=base + d * 0.82)


def ribbon(R, pts, w, d, base=0.0, twist=True):
    """Flat fabric ribbon with soft folds (width breathes as it twists)."""
    sp = catmull(pts, 10)
    R.stroke(sp, (lambda t: w * (0.65 + 0.35 * abs(math.cos(t * 7)))) if twist else w, d, base=base, cross='flat')
    R.groove(sp[3:-3], w * 0.14, d * 0.25, cross='round')
    return sp


def bow(R, cx, cz, s, d, base=0.0):
    for sg in (-1, 1):
        loop = catmull([(cx, cz), (cx + sg * s * 0.5, cz + s * 0.35), (cx + sg * s * 0.95, cz + s * 0.05),
                        (cx + sg * s * 0.55, cz - s * 0.2), (cx, cz)], 8)
        R.stroke(loop, s * 0.22, d * 0.6, base=base + d * 0.2, cross='soft')
        R.groove(loop[4:-4], s * 0.06, d * 0.25, cross='round')
    R.dome(cx, cz, s * 0.16, s * 0.18, d * 0.75, base=base + d * 0.25)


def leaf_pair_branch(R, spine, s, d, leaf_len, leaf_w, base=0.0, berries=True, flip=1):
    """Laurel / olive branch: stem with alternate pairs of veined leaves (and berries)."""
    R.stroke(spine, s * 0.018, d * 0.3, base=base, cross='round')
    n = len(spine)
    for k in range(2, n - 1, 3):
        a, b = spine[k - 1], spine[k + 1]
        tang = math.degrees(math.atan2(b[1] - a[1], b[0] - a[0]))
        g = 1 - 0.35 * k / n
        for sd in (-1, 1):
            sp = R.blade(spine[k], tang + sd * 38 * flip, leaf_len * g, leaf_w * g, d * 0.5, base=base + d * 0.15,
                         curve=sd * leaf_len * 0.15, p=0.75, q=0.6)
            R.groove(sp[2:-3], leaf_w * 0.1, d * 0.18)
        if berries and k % 2 == 0:
            R.dome(spine[k][0] + leaf_w * 0.4, spine[k][1] - leaf_w * 0.3, leaf_w * 0.28, leaf_w * 0.28, d * 0.55,
                   base=base + d * 0.2)
    tip = spine[-1]
    a = spine[-2]
    R.blade(tip, math.degrees(math.atan2(tip[1] - a[1], tip[0] - a[0])), leaf_len * 0.7, leaf_w * 0.7, d * 0.45,
            base=base + d * 0.15)


def feather(R, root, ang, length, width, d, base=0.0, barbs=True, curve=0.0, rounded=False):
    """Feather with raised rachis (shaft), vane and barb grooves angled toward the tip."""
    sp = R.blade(root, ang, length, width, d * 0.6, base=base, curve=curve, p=0.4 if not rounded else 0.75,
                 q=0.55 if not rounded else 0.35, cross='soft')
    R.stroke(sp[:-2], lambda t: width * (0.14 - 0.1 * t), d * 0.3, base=base + d * 0.45, cross='round')
    if barbs and length > 30:
        n = max(4, int(length / max(width * 0.45, 4)))
        for k in range(1, n):
            i = int(k / n * (len(sp) - 3))
            a, b = sp[i], sp[min(i + 1, len(sp) - 1)]
            t_ang = math.atan2(b[1] - a[1], b[0] - a[0])
            for sd in (-1, 1):
                g = t_ang + sd * math.radians(118)
                tt = k / n
                pp, qq = (0.4, 0.55) if not rounded else (0.75, 0.35)
                L = 0.42 * width * math.sin(math.pi * min(1.0, tt) ** pp) ** qq
                end = (a[0] + math.cos(g) * L, a[1] + math.sin(g) * L)
                R.groove([a, end], max(width * 0.06, R.res * 2.2), d * 0.12, cross='round')
    return sp


# ============================================================================ CLASSICAL
@motif('acanthus_leaf', 'classical', 'floral_relief',
       {**COMMON, 'height': P(0, 0, 8000, 'mm', '0 = 1.3 x width'), 'lobes': P(2, 1, 3, 'count'),
        'lean': P(0.0, -0.4, 0.4, 'ratio', 'tip leans sideways')},
       lambda p: (-0.62 * p['width'], 0.62 * p['width'], -0.05 * p['width'], (p['height'] or 1.3 * p['width']) * 1.06),
       'Classical acanthus leaf: midrib, 1-3 pairs of lobes with serrated veined fingers, eyes between lobes, '
       'raffled top lobe with turned-over tip. Capitals, consoles, keystones, friezes.')
def draw_acanthus(R, p):
    h = p['height'] or 1.3 * p['width']
    acanthus_leaf(R, 0, 0, h, p['depth'], lean=p['lean'], lobes=int(p['lobes']))


@motif('rosette', 'classical', 'floral_relief',
       {**COMMON, 'petals': P(8, 5, 16, 'count'), 'layers': P(3, 1, 4, 'count'), 'boss': P(1, 0, 1, 'flag', 'seeded centre')},
       lambda p: (-0.55 * p['width'], 0.55 * p['width'], -0.55 * p['width'], 0.55 * p['width']),
       'Layered classical rosette: 1-4 rings of cupped, veined petals with notched turned-up tips, seeded boss. '
       'Metopes, corner blocks, coffers, ceiling centres.')
def draw_rosette(R, p):
    rosette(R, 0, 0, p['width'] / 2.0, p['depth'], int(p['petals']), int(p['layers']), seeds=bool(p['boss']))


@motif('egg_and_dart', 'classical', 'molding_enrichment',
       {'length': P(1200, 100, 20000, 'mm', 'run'), 'height': P(80, 20, 600, 'mm', 'band (= ovolo height)'),
        'depth': P(0, 0, 200), 'pitch': P(0, 0, 1000, 'mm', '0 = 0.95 x height')},
       lambda p: (-p['length'] / 2, p['length'] / 2, -p['height'] / 2, p['height'] / 2),
       'Egg-and-dart band: ovoid eggs inside cupped shells, arrow-headed darts between - enrichment of an ovolo.')
def draw_egg_dart(R, p):
    h, d = p['height'], p['depth']
    pitch = p['pitch'] or 0.95 * h
    n = max(1, int(p['length'] / pitch))
    x0 = -n * pitch / 2
    R.plate(0, 0, n * pitch, h, d * 0.18, edge=h * 0.06)
    for i in range(n):
        cx = x0 + (i + 0.5) * pitch
        # shell (cupped casing)
        shell = catmull([(cx - pitch * 0.38, h * 0.45), (cx - pitch * 0.42, -h * 0.05), (cx, -h * 0.47),
                         (cx + pitch * 0.42, -h * 0.05), (cx + pitch * 0.38, h * 0.45)], 8)
        R.stroke(shell, h * 0.1, d * 0.55, base=d * 0.15, cross='round')
        # egg
        egg = [(cx, h * 0.4), (cx, -h * 0.36)]
        R.stroke(catmull(egg, 12), lambda t: pitch * 0.58 * math.sin(math.pi * min(1, t ** 0.85)) ** 0.6,
                 d * 0.82, base=d * 0.12, cross='round')
        # dart
        dx = x0 + i * pitch
        if i > 0:
            R.blade((dx, h * 0.45), -90, h * 0.8, pitch * 0.13, d * 0.7, base=d * 0.1, p=0.95, q=0.45, cross='v')
            for sd in (-1, 1):
                R.blade((dx, -h * 0.05), -90 + sd * 28, h * 0.32, pitch * 0.1, d * 0.55, base=d * 0.1, p=0.7, cross='v')
    R.plate(0, h * 0.5 - h * 0.04, n * pitch, h * 0.08, d * 0.3, edge=h * 0.02)


@motif('bead_and_reel', 'classical', 'molding_enrichment',
       {'length': P(1200, 100, 20000), 'height': P(30, 8, 200, 'mm', 'astragal diameter'), 'depth': P(0, 0, 100)},
       lambda p: (-p['length'] / 2, p['length'] / 2, -p['height'] * 0.6, p['height'] * 0.6),
       'Bead-and-reel astragal: elongated beads alternating with pairs of thin reels.')
def draw_bead_reel(R, p):
    h, d = p['height'], p['depth']
    unit = h * 2.3
    n = max(1, int(p['length'] / unit))
    x0 = -n * unit / 2
    for i in range(n):
        cx = x0 + i * unit + h * 0.75
        R.dome(cx, 0, h * 0.72, h * 0.48, d, power=0.5)
        for k in (1.62, 1.95):
            R.dome(x0 + i * unit + h * k, 0, h * 0.11, h * 0.42, d * 0.8)


@motif('guilloche', 'classical', 'molding_enrichment',
       {'length': P(1200, 200, 20000), 'height': P(120, 30, 600), 'depth': P(0, 0, 150), 'flowers': P(1, 0, 1, 'flag')},
       lambda p: (-p['length'] / 2, p['length'] / 2, -p['height'] / 2, p['height'] / 2),
       'Guilloche: two interlaced bands over and under each other, rosettes in the eyes.')
def draw_guilloche(R, p):
    h, d = p['height'], p['depth']
    L = p['length']
    pitch = h * 1.25
    n = int(L / pitch)
    x0 = -n * pitch / 2
    bw = h * 0.16
    R.plate(0, 0, n * pitch, h, d * 0.12, edge=h * 0.04)
    for band in (0, 1):
        pts = []
        for k in range(n * 24 + 1):
            x = x0 + k * pitch / 24
            pts.append((x, (h * 0.34) * math.sin(math.pi * (x - x0) / pitch + band * math.pi)))
        # over/under: alternate the height each half wave
        R.stroke(pts, bw, lambda t, b=band: d * (0.55 + 0.25 * math.cos(math.pi * t * n + b * math.pi)), base=d * 0.15,
                 cross='flat')
        R.groove(pts, bw * 0.25, d * 0.15, cross='round')
    if p['flowers']:
        for i in range(n):
            rosette(R, x0 + (i + 0.5) * pitch, 0, h * 0.22, d * 0.8, petals=6, layers=1, base=d * 0.1, seeds=False)


@motif('greek_key', 'classical', 'molding_enrichment',
       {'length': P(1200, 200, 20000), 'height': P(120, 30, 600), 'depth': P(0, 0, 100)},
       lambda p: (-p['length'] / 2, p['length'] / 2, -p['height'] / 2, p['height'] / 2),
       'Greek key (meander): continuous square-spiral band, flat top, crisp edges.')
def draw_greek_key(R, p):
    h, d = p['height'], p['depth']
    u = h / 4.5                      # grid unit; band = u / 2, gaps = u / 2
    n = max(1, int(p['length'] / (4 * u)))
    x0 = -n * 4 * u / 2
    zb = -h / 2 + u * 0.25
    R.stroke([(x0, zb), (x0 + n * 4 * u, zb)], u * 0.5, d, cross='flat')
    for i in range(n):
        bx = x0 + i * 4 * u + u * 0.5
        hook = [(0, 0), (0, 4), (3, 4), (3, 1), (1, 1), (1, 3), (2, 3), (2, 2)]
        R.stroke([(bx + a * u, zb + b * u) for a, b in hook], u * 0.5, d, cross='flat')


@motif('festoon', 'classical', 'floral_relief',
       {**COMMON, 'sag': P(0.32, 0.15, 0.6, 'ratio', 'drop of the swag / width'), 'fruit': P(1, 0, 1, 'flag'),
        'ribbons': P(1, 0, 1, 'flag')},
       lambda p: (-0.56 * p['width'], 0.56 * p['width'], -(p['sag'] + 0.36) * p['width'], 0.1 * p['width']),
       'Festoon (swag): dense overlapping leaf bunches, fullest at the centre, fruit and flowers, ribbon bows at the '
       'hooks with fluttering tails. Over windows and doors, friezes.')
def draw_festoon(R, p):
    s, d = p['width'], p['depth']
    sag = p['sag'] * s

    def at(x):
        return -sag * (1 - (2 * x / s) ** 2)

    n = 34
    for layer in (0, 1):
        for i in range(n):
            t = (i + 0.5 + layer * 0.5) / n
            x = -s / 2 + t * s
            z = at(x)
            big = 1 - abs(2 * t - 1)
            tang = math.degrees(math.atan2(sag * 8 * x / s ** 2, 1))
            for sd in (-1, 1):
                ln = s * (0.07 + 0.09 * big)
                sp = R.blade((x, z + big * s * 0.02), tang + 90 + sd * (40 + 20 * layer) + (8 if i % 2 else -8), ln,
                             ln * 0.42, d * 0.42, base=d * (0.08 + 0.22 * big + 0.12 * layer), curve=sd * ln * 0.12,
                             p=0.7, q=0.6)
                R.groove(sp[2:-3], ln * 0.04, d * 0.12)
    if p['fruit']:
        for fx in (-0.3, 0.0, 0.3):
            x = fx * s
            z = at(x) - s * 0.02
            if fx == 0:
                for k in range(9):  # grape bunch
                    gx = x + (k % 3 - 1) * s * 0.028 + (0.014 * s if (k // 3) % 2 else 0)
                    gz = z - (k // 3) * s * 0.026
                    R.dome(gx, gz, s * 0.018, s * 0.018, d * 0.35, base=d * 0.5)
            else:
                R.dome(x, z, s * 0.05, s * 0.045, d * 0.55, base=d * 0.4)
                R.groove([(x - s * 0.01, z + s * 0.045), (x + s * 0.005, z + s * 0.06)], s * 0.008, d * 0.1)
        for fx in (-0.15, 0.15):
            rosette(R, fx * s, at(fx * s), s * 0.045, d * 0.55, petals=6, layers=1, base=d * 0.45, seeds=False)
    if p['ribbons']:
        for sg in (-1, 1):
            hx = sg * s / 2
            bow(R, hx, 0.02 * s, s * 0.07, d * 0.6, base=d * 0.2)
            for k in (0, 1):
                ribbon(R, [(hx, 0.0), (hx + sg * s * 0.03, -s * 0.08), (hx - sg * s * 0.02 * (k + 1), -s * 0.18),
                           (hx + sg * s * 0.02, -s * (0.27 + 0.05 * k))], s * 0.03, d * 0.35, base=d * 0.05)


@motif('laurel_wreath', 'classical', 'floral_relief',
       {**COMMON, 'berries': P(1, 0, 1, 'flag'), 'plate': P(0, 0, 1, 'flag', 'oval plate inside for initials / medallion')},
       lambda p: (-0.55 * p['width'], 0.55 * p['width'], -0.72 * p['width'], 0.55 * p['width']),
       'Laurel wreath: two branches of paired veined leaves and berries closing at the top, tied with a ribbon bow '
       'and fluttering tails at the bottom; optional medallion plate.')
def draw_wreath(R, p):
    s, d = p['width'], p['depth']
    r = 0.42 * s
    if p['plate']:
        R.plate(0, 0, r * 1.25, r * 1.45, d * 0.25, shape='ellipse', edge=s * 0.01)
    for sg in (-1, 1):
        spine = [(sg * r * math.sin(math.radians(a)), -r * math.cos(math.radians(a))) for a in range(8, 172, 6)]
        leaf_pair_branch(R, spine, s, d, s * 0.13, s * 0.055, berries=bool(p['berries']))
    bow(R, 0, -r, s * 0.1, d * 0.7, base=d * 0.3)
    for sg in (-1, 1):
        ribbon(R, [(0, -r), (sg * s * 0.06, -r - s * 0.08), (sg * s * 0.02, -r - s * 0.17), (sg * s * 0.1, -r - s * 0.27)],
               s * 0.04, d * 0.35, base=d * 0.1)


@motif('rinceau', 'classical', 'molding_enrichment',
       {'length': P(2400, 400, 20000), 'height': P(300, 80, 1500), 'depth': P(0, 0, 200)},
       lambda p: (-p['length'] / 2, p['length'] / 2, -p['height'] / 2, p['height'] / 2),
       'Rinceau frieze: an undulating acanthus stem throwing off spiral scrolls that end in rosettes, sheathed in '
       'leaves.')
def draw_rinceau(R, p):
    h, d = p['height'], p['depth']
    pitch = h * 1.6
    n = int(p['length'] / pitch)
    x0 = -n * pitch / 2
    R.plate(0, 0, n * pitch, h, d * 0.08, edge=h * 0.02)
    stem = [(x0 + k * pitch / 16, h * 0.2 * math.sin(math.pi * k / 8)) for k in range(n * 16 + 1)]
    R.stroke(stem, h * 0.065, d * 0.4, base=d * 0.1)
    for i in range(n):
        up = 1 if i % 2 == 0 else -1
        # branch leaves the stem near the crest and curls into the trough on the other side
        cx = x0 + (i + 0.62) * pitch
        cz = -up * h * 0.06
        r0 = h * 0.3
        a0 = math.radians(180 if up > 0 else 0)
        sp = spiral(cx, cz, r0, h * 0.1, 1.45, a0=a0, n=80, cw=(up > 0))
        R.stroke(sp, lambda t: h * (0.07 - 0.04 * t), d * 0.45, base=d * 0.15)
        # sheath leaves on the outside of the scroll, overlapping like acanthus
        for k in (3, 13, 23, 33, 43, 53):
            q = sp[k]
            q2 = sp[k + 3]
            tang = math.degrees(math.atan2(q2[1] - q[1], q2[0] - q[0]))
            out = math.degrees(math.atan2(q[1] - cz, q[0] - cx))
            sw = 1 if up > 0 else -1
            L = h * (0.3 - 0.03 * k / 10)
            ang = tang + (((out - tang + 540) % 360) - 180) * 0.3  # along the scroll, leaning outward
            sp2 = R.blade(q, ang, L, L * 0.42, d * 0.38, base=d * 0.3, curve=-sw * L * 0.15, p=0.55, q=0.55,
                          cross='cup', tip_lift=0.6)
            R.groove(sp2[2:-3], max(h * 0.012, R.res * 2.2), d * 0.1)
            fingers(R, sp2[len(sp2) // 2], ang + (((out - ang + 540) % 360) - 180) * 0.6, 3, L * 0.42, L * 0.14, d * 0.25, d * 0.45, spread=50,
                    curl=0.4 * sw)
        rosette(R, cx, cz, h * 0.13, d * 0.6, petals=8, layers=2, base=d * 0.4, seeds=True)
        rosette(R, cx, cz, h * 0.13, d * 0.6, petals=8, layers=2, base=d * 0.4, seeds=True) if False else None


@motif('shell', 'classical', 'floral_relief',
       {**COMMON, 'ribs': P(13, 7, 21, 'count')},
       lambda p: (-0.55 * p['width'], 0.55 * p['width'], -0.12 * p['width'], 0.55 * p['width']),
       'Scallop shell: radiating rounded ribs with channels, scalloped lip, cupped body, hinge ears and a small '
       'acanthus fan at the hinge. Niches, pediments, keystones.')
def draw_shell(R, p):
    s, d = p['width'], p['depth']
    n = int(p['ribs'])
    r = s * 0.5
    span = 168.0
    for i in range(n):
        a = 6 + i * span / (n - 1)
        ar = math.radians(a)
        tip = (math.cos(ar) * r, math.sin(ar) * r * 0.92)
        sp = catmull([(0, -s * 0.01), (tip[0] * 0.5, tip[1] * 0.5 + s * 0.02), tip], 12)
        wid = 2 * math.pi * r * span / 360.0 / n
        R.stroke(sp, lambda t: wid * (0.22 + 0.68 * t ** 0.8), lambda t: d * (0.3 + 0.32 * math.sin(math.pi * t ** 0.8)),
                 base=lambda t: d * 0.3 * math.sin(math.pi * min(1.0, t * 0.95)) ** 0.5, cross='round')
        R.groove(sp[4:-2], max(wid * 0.1, R.res * 2.5), d * 0.06, cross='round')
    for i in range(n - 1):  # channels between ribs
        a = math.radians(6 + (i + 0.5) * span / (n - 1))
        R.groove([(math.cos(a) * r * 0.15, math.sin(a) * r * 0.14), (math.cos(a) * r * 0.97, math.sin(a) * r * 0.9)],
                 max(s * 0.012, R.res * 2), d * 0.18, cross='round')
    for sg in (-1, 1):  # hinge ears
        ear = [(sg * s * 0.02, -s * 0.09), (sg * s * 0.2, -s * 0.09), (sg * s * 0.17, s * 0.04), (sg * s * 0.02, -s * 0.01)]
        R.poly_plate(ear, d * 0.32, edge=s * 0.012)
        for k in range(3):
            R.groove([(sg * s * (0.06 + 0.04 * k), -s * 0.085), (sg * s * (0.05 + 0.035 * k), -s * 0.0)], s * 0.008, d * 0.1)
    R.dome(0, -s * 0.03, s * 0.04, s * 0.035, d * 0.4, base=d * 0.25)


@motif('cartouche', 'classical', 'floral_relief',
       {**COMMON, 'height': P(0, 0, 8000, 'mm', '0 = 1.25 x width')},
       lambda p: (-0.6 * p['width'], 0.6 * p['width'], -(p['height'] or 1.25 * p['width']) * 0.66,
                  (p['height'] or 1.25 * p['width']) * 0.58),
       'Cartouche: oval field framed by a rolled border, scrolled (C-scroll) ears at the sides, shell crest on top and '
       'acanthus pendant below. Pediment tympanum, entrance crest, date / initials plaque.')
def draw_cartouche(R, p):
    s, d = p['width'], p['depth']
    h = p['height'] or 1.25 * s
    R.plate(0, 0, s * 0.62, h * 0.66, d * 0.25, shape='ellipse', edge=s * 0.03)
    ring = R.arc_spine(0, 0, s * 0.34, 0, 360, 96, rz=h * 0.36)
    R.stroke(ring, s * 0.06, d * 0.55, base=d * 0.2, cross='round')
    R.groove(ring, s * 0.012, d * 0.15)
    R.stroke(R.arc_spine(0, 0, s * 0.385, 0, 360, 96, rz=h * 0.405), s * 0.025, d * 0.35, base=d * 0.15)
    for sg in (-1, 1):
        sp = spiral(sg * s * 0.43, 0, s * 0.14, s * 0.03, 1.2, a0=math.radians(90 if sg > 0 else 90), n=40, cw=sg > 0)
        R.stroke(sp, lambda t: s * (0.05 - 0.025 * t), d * 0.6, base=d * 0.15)
        R.dome(sp[-1][0], sp[-1][1], s * 0.025, s * 0.025, d * 0.4, base=d * 0.4)
    # shell crest and acanthus pendant
    for i in range(9):
        a = 20 + i * 17.5
        R.blade((0, h * 0.36), a, s * 0.16, s * 0.045, d * 0.45, base=d * 0.3, p=0.8, q=0.5)
    acanthus_leaf(R, 0, -h * 0.33, h * 0.26, d * 0.7, lobes=1, base=d * 0.2, flip=True)


@motif('keystone', 'classical', 'keystone',
       {**COMMON, 'height': P(0, 0, 3000, 'mm', '0 = 1.5 x width'), 'carving': P('acanthus', None, None, 'enum',
        'acanthus | rosette | shell | volute | none'), 'taper': P(0.78, 0.6, 1.0, 'ratio', 'bottom / top width')},
       lambda p: (-0.55 * p['width'], 0.55 * p['width'], -(p['height'] or 1.5 * p['width']) * 0.52,
                  (p['height'] or 1.5 * p['width']) * 0.52),
       'Arch keystone: tapered voussoir with eased arrises and a carved face (acanthus, rosette, shell or volute).')
def draw_keystone(R, p):
    s, d = p['width'], p['depth']
    h = p['height'] or 1.5 * s
    tb = p['taper']
    # tapered block as horizontal slices of plates (eased arrises)
    R.poly_plate([(-s * tb / 2, -h / 2), (s * tb / 2, -h / 2), (s / 2, h / 2), (-s / 2, h / 2)], d * 0.55, edge=s * 0.04)
    R.poly_plate([(-s * tb / 2 + s * 0.06, -h / 2 + s * 0.06), (s * tb / 2 - s * 0.06, -h / 2 + s * 0.06),
                  (s / 2 - s * 0.06, h / 2 - s * 0.06), (-s / 2 + s * 0.06, h / 2 - s * 0.06)], d * 0.06, edge=s * 0.01,
                 base=d * 0.55)
    car = p['carving']
    if car == 'acanthus':
        acanthus_leaf(R, 0, -h * 0.42, h * 0.8, d * 0.45, lobes=2, base=d * 0.55)
    elif car == 'rosette':
        rosette(R, 0, 0, s * 0.33, d * 0.45, petals=8, layers=2, base=d * 0.55)
    elif car == 'shell':
        sub = dict(p)
        for i in range(11):
            a = 10 + i * 16
            R.blade((0, -h * 0.15), a, s * 0.36, s * 0.08, d * 0.35, base=d * 0.55, p=0.9, q=0.45)
    elif car == 'volute':
        for sg in (-1, 1):
            sp = spiral(sg * s * 0.18, h * 0.25, s * 0.16, s * 0.03, 1.4, a0=math.radians(-90), n=50, cw=sg < 0)
            R.stroke(sp, lambda t: s * (0.06 - 0.03 * t), d * 0.35, base=d * 0.55)
        R.stroke([(0, h * 0.4), (0, -h * 0.4)], s * 0.06, d * 0.3, base=d * 0.55)


# ============================================================================ NEOCLASSICAL
@motif('anthemion', 'neoclassical', 'molding_enrichment',
       {'length': P(2400, 300, 20000), 'height': P(260, 60, 1200), 'depth': P(0, 0, 120)},
       lambda p: (-p['length'] / 2, p['length'] / 2, -p['height'] / 2, p['height'] / 2),
       'Anthemion frieze: palmettes alternating with inverted lotus fans, joined by S-scroll tendrils - Greek Revival '
       'and Adam friezes, crestings.')
def draw_anthemion(R, p):
    h, d = p['height'], p['depth']
    pitch = h * 0.95
    n = int(p['length'] / pitch)
    x0 = -n * pitch / 2
    for i in range(n):
        cx = x0 + (i + 0.5) * pitch
        up = i % 2 == 0
        base_z = -h * 0.42 if up else h * 0.42
        ang = 90 if up else -90
        nb = 9 if up else 7
        for k in range(nb):
            f = k / (nb - 1) - 0.5
            a = ang + f * 150
            L = h * (0.86 - 0.36 * abs(f) * 2) * (1.0 if up else 0.8)
            sp = R.blade((cx, base_z), a, L, h * 0.13, d * 0.5, base=d * 0.1, curve=-f * L * 0.35 * (1 if up else -1),
                         p=0.75, q=0.55, tip_lift=0.6)
            R.groove(sp[2:-3], h * 0.012, d * 0.12)
        R.dome(cx, base_z, h * 0.09, h * 0.07, d * 0.6, base=d * 0.2)
        # S-scroll tendril to the next unit
        if i < n - 1:
            nx = cx + pitch
            sz = base_z * 0.95
            tz = -base_z * 0.95
            sp = catmull([(cx + h * 0.08, sz), (cx + pitch * 0.35, sz * 0.4), (cx + pitch * 0.65, tz * 0.4),
                          (nx - h * 0.08, tz)], 10)
            R.stroke(sp, h * 0.045, d * 0.4, base=d * 0.1)
            for end, sgn in ((sp[0], 1), (sp[-1], -1)):
                sc = spiral(end[0] + sgn * h * 0.06, end[1], h * 0.06, h * 0.015, 1.0, n=24, cw=sgn > 0)
                R.stroke(sc, h * 0.035, d * 0.4, base=d * 0.1)


@motif('patera', 'neoclassical', 'floral_relief',
       {**COMMON, 'flutes': P(24, 12, 48, 'count'), 'oval': P(1.0, 0.5, 1.0, 'ratio', 'height / width')},
       lambda p: (-0.55 * p['width'], 0.55 * p['width'], -0.55 * p['width'] * p['oval'], 0.55 * p['width'] * p['oval']),
       'Adam patera: shallow fluted dish (radial flutes), bead rim and a small rosette boss - neoclassical friezes, '
       'tablets, ceiling roundels.')
def draw_patera(R, p):
    s, d = p['width'], p['depth']
    ov = p['oval']
    R.dome(0, 0, s * 0.5, s * 0.5 * ov, d * 0.45, power=0.35)
    n = int(p['flutes'])
    for i in range(n):
        a = math.radians(i * 360.0 / n)
        R.groove([(math.cos(a) * s * 0.12, math.sin(a) * s * 0.12 * ov), (math.cos(a) * s * 0.44, math.sin(a) * s * 0.44 * ov)],
                 s * 0.85 * math.pi / n, d * 0.22, cross='round')
    for i in range(48):
        a = math.radians(i * 7.5)
        R.dome(math.cos(a) * s * 0.475, math.sin(a) * s * 0.475 * ov, s * 0.022, s * 0.022, d * 0.25, base=d * 0.2)
    rosette(R, 0, 0, s * 0.12, d * 0.5, petals=8, layers=2, base=d * 0.35, seeds=False)


@motif('husk_drop', 'neoclassical', 'floral_relief',
       {**COMMON, 'height': P(0, 0, 6000, 'mm', '0 = 4 x width'), 'husks': P(6, 3, 14, 'count')},
       lambda p: (-0.6 * p['width'], 0.6 * p['width'], -(p['height'] or 4 * p['width']), 0.45 * p['width']),
       'Husk (bellflower) drop: chain of three-petalled husks diminishing downward, hung from a ribbon bow - Adam '
       'pilasters, door cases, between windows.')
def draw_husk_drop(R, p):
    s, d = p['width'], p['depth']
    h = p['height'] or 4 * s
    n = int(p['husks'])
    bow(R, 0, s * 0.05, s * 0.32, d * 0.7, base=d * 0.1)
    z = -s * 0.15
    for i in range(n):
        g = 1 - 0.55 * i / max(n - 1, 1)
        sz = (h - s * 0.3) / n * g * 1.35
        R.stroke([(0, z), (0, z - sz * 0.25)], s * 0.05 * g, d * 0.3, base=d * 0.1)
        for a, k in ((-90, 1.0), (-90 - 38, 0.85), (-90 + 38, 0.85)):
            sp = R.blade((0, z - sz * 0.15), a, sz * 0.75 * k, s * 0.42 * g * k, d * 0.55, base=d * 0.1, p=0.7, q=0.5,
                         cross='cup', tip_lift=0.3)
            R.groove(sp[2:-2], s * 0.03 * g, d * 0.12)
        R.dome(0, z - sz * 0.1, s * 0.07 * g, s * 0.07 * g, d * 0.45, base=d * 0.35)
        z -= sz * 0.82


# ============================================================================ BIRDS & WINGS
@motif('eagle_wings', 'classical', 'bird_wing_relief',
       {**COMMON, 'primaries': P(10, 6, 14, 'count'), 'secondaries': P(9, 4, 14, 'count'),
        'center': P('shield', None, None, 'enum', 'shield | rosette | wreath | none'), 'sweep': P(25, 0, 50, 'deg', 'wing lift')},
       lambda p: (-0.52 * p['width'], 0.52 * p['width'], -0.24 * p['width'], 0.36 * p['width']),
       'Spread heraldic wings: arm (marginal coverts) as overlapping scale feathers in three rows, secondaries and long '
       'primaries with raised shafts and barb grooves, separated primary tips; central shield, rosette or wreath.')
def draw_eagle_wings(R, p):
    s, d = p['width'], p['depth']
    sw = p['sweep']
    for sg in (-1, 1):
        def X(x):
            return sg * x
        root = (X(s * 0.06), s * 0.02)
        wrist = (X(s * 0.27), s * (0.12 + 0.004 * sw))
        npri = int(p['primaries'])
        for i in range(npri):
            t = i / max(npri - 1, 1)
            b = (wrist[0] - X(s * 0.03 * t), wrist[1] - s * 0.05 * t)
            ang = (12 + sw * 0.6 - 70 * t)
            ang = ang if sg > 0 else 180 - ang
            feather(R, b, ang, s * (0.27 - 0.07 * t), s * 0.042, d * 0.55, base=d * 0.02 * i, curve=-sg * s * 0.012)
        nsec = int(p['secondaries'])
        for i in range(nsec):
            t = i / max(nsec - 1, 1)
            b = (X(s * (0.23 - 0.16 * t)), s * (0.08 - 0.05 * t))
            ang = -62 - 30 * t
            ang = ang if sg > 0 else 180 - ang
            feather(R, b, ang, s * (0.17 - 0.03 * t), s * 0.05, d * 0.55, base=d * 0.18, curve=sg * s * 0.008)
        for row, (bz, ln, k) in enumerate(((0.36, 0.085, 9), (0.52, 0.065, 8), (0.66, 0.05, 7))):
            for i in range(k):
                t = (i + 0.5) / k
                bx = root[0] + (wrist[0] - root[0]) * t
                bzv = root[1] + (wrist[1] - root[1]) * t + s * 0.02 - row * s * 0.018
                ang = -78 + row * 4
                ang = ang if sg > 0 else 180 - ang
                feather(R, (bx, bzv), ang, s * ln, s * 0.04, d * 0.5, base=d * bz, barbs=False, rounded=True)
        arm = catmull([root, (X(s * 0.16), s * 0.09 + 0.002 * sw * s), wrist], 10)
        R.stroke(arm, lambda t: s * (0.05 - 0.02 * t), d * 0.3, base=d * 0.62)
    c = p['center']
    if c == 'shield':
        R.plate(0, -s * 0.02, s * 0.14, s * 0.18, d * 0.55, radius=s * 0.05, edge=s * 0.012, base=d * 0.3)
        for k in range(5):
            R.groove([(-s * 0.05 + k * s * 0.025, s * 0.06), (-s * 0.05 + k * s * 0.025, -s * 0.09)], s * 0.008, d * 0.12)
    elif c == 'rosette':
        rosette(R, 0, s * 0.01, s * 0.09, d * 0.55, petals=8, layers=2, base=d * 0.4)
    elif c == 'wreath':
        for sg in (-1, 1):
            spine = [(sg * s * 0.08 * math.sin(math.radians(a)), s * 0.01 - s * 0.08 * math.cos(math.radians(a)))
                     for a in range(10, 175, 12)]
            leaf_pair_branch(R, spine, s * 0.3, d * 0.6, s * 0.035, s * 0.016, base=d * 0.4, berries=False)


@motif('dove', 'classical', 'bird_wing_relief',
       {**COMMON, 'branch': P(1, 0, 1, 'flag', 'olive branch in the beak'), 'mirror': P(0, 0, 1, 'flag')},
       lambda p: (-0.55 * p['width'], 0.6 * p['width'], -0.25 * p['width'], 0.55 * p['width']),
       'Dove in flight: rounded body and head, raised wing of overlapping coverts and long feathers with shafts and '
       'barbs, fanned tail, eye and beak, optional olive branch.')
def draw_dove(R, p):
    s, d = p['width'], p['depth']
    for i in range(7):  # tail fan
        feather(R, (-s * 0.2, 0), 175 + (i - 3) * 7, s * 0.24, s * 0.055, d * 0.45, base=d * 0.05, barbs=True)
    for i in range(6):  # far wing, low
        feather(R, (0, s * 0.03), 70 + i * 4, s * (0.28 - 0.02 * i), s * 0.05, d * 0.35, base=0, barbs=False)
    body = catmull([(-s * 0.22, -s * 0.01), (-s * 0.05, -s * 0.02), (s * 0.12, s * 0.02), (s * 0.24, s * 0.07)], 12)
    R.stroke(body, lambda t: s * (0.11 + 0.08 * math.sin(math.pi * t ** 0.8)), d * 0.6, base=d * 0.15, cross='round')
    R.dome(s * 0.255, s * 0.085, s * 0.065, s * 0.06, d * 0.55, base=d * 0.25)
    R.blade((s * 0.31, s * 0.085), -8, s * 0.055, s * 0.03, d * 0.25, base=d * 0.4, p=0.3, q=0.8, cross='round')
    R.dome(s * 0.272, s * 0.1, s * 0.011, s * 0.011, d * 0.15, base=d * 0.75)
    for i in range(8):  # near wing primaries + secondaries
        feather(R, (s * 0.02 - i * s * 0.012, s * 0.06), 62 + i * 9, s * (0.4 - 0.025 * i), s * 0.06, d * 0.55,
                base=d * (0.35 + 0.02 * i))
    for row in range(2):
        for i in range(6):
            feather(R, (s * (-0.06 + i * 0.03), s * (0.07 - row * 0.015)), 95 + i * 6, s * (0.09 - 0.02 * row), s * 0.045,
                    d * 0.45, base=d * (0.55 + 0.08 * row), barbs=False, rounded=True)
    if p['branch']:
        spine = catmull([(s * 0.33, s * 0.075), (s * 0.42, s * 0.0), (s * 0.5, -s * 0.12)], 10)
        leaf_pair_branch(R, spine, s * 0.5, d * 0.5, s * 0.06, s * 0.022, base=d * 0.3, berries=True)


# ============================================================================ MODERN
@motif('flutes', 'modern', 'geometric_panel',
       {'width': P(600, 100, 6000), 'height': P(1200, 100, 6000), 'depth': P(0, 0, 80),
        'count': P(0, 0, 400, 'count', '0 = one flute per 40 mm'), 'profile': P('concave', None, None, 'enum', 'concave | convex | v'),
        'gradient': P(0.0, 0.0, 1.0, 'ratio', '0 = even depth, 1 = fades to nothing at one end'), 'ends': P(1, 0, 1, 'flag', 'rounded stop ends')},
       lambda p: (-p['width'] / 2, p['width'] / 2, -p['height'] / 2, p['height'] / 2),
       'Fluted / reeded panel: vertical flutes (concave), reeds (convex) or V-grooves, optional depth gradient and '
       'rounded stops - modern facades, column cladding, feature walls.')
def draw_flutes(R, p):
    w, h, d = p['width'], p['height'], p['depth']
    n = int(p['count']) or max(3, int(w / 40))
    pitch = w / n
    g = p['gradient']
    stop = pitch * 0.5 if p['ends'] else 0
    if p['profile'] == 'convex':
        for i in range(n):
            x = -w / 2 + (i + 0.5) * pitch
            R.stroke([(x, -h / 2 + stop), (x, h / 2 - stop)], pitch * 0.94, lambda t: d * (1 - g * t), cross='round')
    else:
        R.plate(0, 0, w, h, d, edge=min(3.0, d * 0.3))
        for i in range(n):
            x = -w / 2 + (i + 0.5) * pitch
            R.stroke([(x, -h / 2 + stop), (x, h / 2 - stop)], pitch * 0.82, lambda t: d * 0.7 * (1 - g * t),
                     cross='round' if p['profile'] == 'concave' else 'v', mode='carve')


@motif('wave_panel', 'modern', 'geometric_panel',
       {'width': P(1200, 200, 6000), 'height': P(1200, 200, 6000), 'depth': P(0, 0, 120),
        'ribs': P(0, 0, 200, 'count', '0 = one rib per 60 mm'), 'waves': P(2.0, 0.5, 8, 'count', 'waves over the height'),
        'phase': P(0.25, 0, 1, 'ratio', 'phase shift from rib to rib (diagonal ripple)')},
       lambda p: (-p['width'] / 2, p['width'] / 2, -p['height'] / 2, p['height'] / 2),
       'Parametric wave panel: vertical ribs whose height ripples in a travelling sine wave - modern feature walls, '
       'GRC / EPS / MDF CNC panels.')
def draw_wave(R, p):
    w, h, d = p['width'], p['height'], p['depth']
    n = int(p['ribs']) or max(4, int(w / 60))
    pitch = w / n
    for i in range(n):
        x = -w / 2 + (i + 0.5) * pitch
        ph = p['phase'] * i * 2 * math.pi / max(1, n / 4)
        R.stroke([(x, -h / 2 + k * h / 40) for k in range(41)], pitch * 0.9,
                 lambda t, ph=ph: d * (0.55 + 0.45 * math.sin(2 * math.pi * p['waves'] * t + ph)), cross='soft')


@motif('diamond_facets', 'modern', 'geometric_panel',
       {'width': P(1200, 200, 6000), 'height': P(1200, 200, 6000), 'depth': P(0, 0, 100),
        'cell': P(150, 30, 1000, 'mm'), 'variation': P(0.35, 0, 1, 'ratio', 'apex height variation (seeded)'),
        'seed': P(3, 0, 9999, 'int')},
       lambda p: (-p['width'] / 2, p['width'] / 2, -p['height'] / 2, p['height'] / 2),
       'Faceted diamond panel: grid of crisp four-sided pyramids with seeded height variation - modern facade '
       'texture that changes with the sun.')
def draw_facets(R, p):
    w, h, d = p['width'], p['height'], p['depth']
    c = p['cell']
    nx, nz = max(1, int(w / c)), max(1, int(h / c))
    import random
    rnd = random.Random(int(p['seed']))
    H, W, res = R.H, R.w, R.res
    for a in range(nx):
        for b in range(nz):
            cx = -nx * c / 2 + (a + 0.5) * c
            cz = -nz * c / 2 + (b + 0.5) * c
            top = d * (1 - p['variation'] * rnd.random())
            ox = (rnd.random() - 0.5) * c * 0.3 * p['variation']
            oz = (rnd.random() - 0.5) * c * 0.3 * p['variation']
            i0, i1, j0, j1 = R._span(cx - c / 2, cx + c / 2, cz - c / 2, cz + c / 2)
            for j in range(j0, j1 + 1):
                z = R.pz(j) - cz
                for i in range(i0, i1 + 1):
                    x = R.px(i) - cx
                    if abs(x) > c / 2 or abs(z) > c / 2:
                        continue
                    fx = (c / 2 - abs(x)) / (c / 2 - abs(ox) * (1 if x * ox > 0 else -1) + 1e-9)
                    fz = (c / 2 - abs(z)) / (c / 2 - abs(oz) * (1 if z * oz > 0 else -1) + 1e-9)
                    v = top * max(0.0, min(fx, fz, 1.0))
                    k = j * W + i
                    if v > H[k]:
                        H[k] = v


@motif('geometric_star', 'modern', 'geometric_panel',
       {**COMMON, 'points': P(8, 5, 16, 'count'), 'band': P(0, 0, 400, 'mm', 'interlace band width, 0 = width / 18'),
        'step': P(0, 0, 7, 'count', 'star polygon {n/step}; 0 = auto (8 -> two squares)')},
       lambda p: (-0.55 * p['width'], 0.55 * p['width'], -0.55 * p['width'], 0.55 * p['width']),
       'Geometric star medallion: n-point star of two interlaced polygons with flat bands and over-under crossings, '
       'faceted central star - modern regional / Islamic-geometric reliefs, ceiling roundels.')
def draw_star(R, p):
    s, d = p['width'], p['depth']
    n = int(p['points'])
    r = s * 0.48
    bw = p['band'] or s / 18
    step = int(p['step']) or (2 if n in (4, 6, 8) else max(2, n // 2 - 1))
    pts = [(r * math.cos(math.radians(90 + k * 360.0 / n)), r * math.sin(math.radians(90 + k * 360.0 / n))) for k in range(n)]
    lines = []
    for start in range(math.gcd(n, step)):
        k = start
        for _ in range(n // math.gcd(n, step)):
            lines.append((pts[k % n], pts[(k + step) % n]))
            k += step
    for idx, (a, b) in enumerate(lines):
        seg = [(a[0] + (b[0] - a[0]) * t / 30, a[1] + (b[1] - a[1]) * t / 30) for t in range(31)]
        R.stroke(seg, bw, lambda t, idx=idx: d * (0.55 + 0.25 * math.cos(2 * math.pi * (t * 2 + idx * 0.5))), cross='flat')
        R.groove(seg, bw * 0.22, d * 0.12, cross='round')
    ring = R.arc_spine(0, 0, r * 1.0, 0, 360, 120)
    R.stroke(ring, bw * 0.8, d * 0.45, cross='flat')
    inner = r * 0.38
    for k in range(n):
        a1 = math.radians(90 + k * 360.0 / n)
        a2 = math.radians(90 + (k + 0.5) * 360.0 / n)
        tip = (inner * math.cos(a1), inner * math.sin(a1))
        val = (inner * 0.55 * math.cos(a2), inner * 0.55 * math.sin(a2))
        R.stroke([(0, 0), tip], lambda t: inner * 0.42 * (1 - t), d * 0.6, cross='v')
        R.stroke([(0, 0), val], lambda t: inner * 0.3 * (1 - t), d * 0.45, cross='v')


@motif('fins_gradient', 'modern', 'geometric_panel',
       {'width': P(2400, 300, 12000), 'height': P(1200, 200, 6000), 'depth': P(0, 0, 200),
        'fins': P(0, 0, 400, 'count', '0 = one fin per 100 mm'), 'curve': P('wave', None, None, 'enum', 'wave | ramp | dome'),
        'fin_width': P(0.35, 0.1, 0.9, 'ratio', 'fin / pitch')},
       lambda p: (-p['width'] / 2, p['width'] / 2, -p['height'] / 2, p['height'] / 2),
       'Fin screen relief: vertical fins whose projection follows a wave, ramp or dome across the facade - modern '
       'parametric facade rhythm (EPS / GRC / aluminium).')
def draw_fins(R, p):
    w, h, d = p['width'], p['height'], p['depth']
    n = int(p['fins']) or max(4, int(w / 100))
    pitch = w / n
    for i in range(n):
        u = (i + 0.5) / n
        if p['curve'] == 'ramp':
            k = 0.15 + 0.85 * u
        elif p['curve'] == 'dome':
            k = 0.15 + 0.85 * math.sin(math.pi * u)
        else:
            k = 0.575 + 0.425 * math.sin(2 * math.pi * u)
        x = -w / 2 + (i + 0.5) * pitch
        R.stroke([(x, -h / 2), (x, h / 2)], pitch * p['fin_width'], d * k, cross='flat', cap=False)


# ============================================================================ ROCOCO / BAROQUE ONLAYS (appliques)
def offset_line(sp, off):
    """Parallel of a polyline at a signed offset (mm) - for incised grooves along leafy bands."""
    out = []
    n = len(sp)
    for i in range(n):
        a = sp[max(0, i - 1)]
        b = sp[min(n - 1, i + 1)]
        dx, dz = b[0] - a[0], b[1] - a[1]
        L = math.hypot(dx, dz) or 1.0
        o = off(i / (n - 1)) if callable(off) else off
        out.append((sp[i][0] - dz / L * o, sp[i][1] + dx / L * o))
    return out


def band(R, sp, w0, w1, d, base=0.0, grooves=2, cross='round'):
    """Leafy C / S band: tapered rounded body with incised parallel veins following it."""
    def wf(t):
        return w0 + (w1 - w0) * t
    R.stroke(sp, wf, lambda t: d * (0.85 + 0.15 * math.sin(math.pi * t)), base=base, cross=cross)
    for g in range(grooves):
        f = (g + 1) / (grooves + 1) - 0.5
        ln = offset_line(sp, lambda t, f=f: f * wf(t) * 0.9)
        R.groove(ln[1:-2], lambda t: max(R.res * 2.2, wf(t) * 0.09), d * 0.16, cross='round')


def volute(R, cx, cz, r0, turns, w_out, d, base=0.0, a0=0.0, cw=False, eye=True):
    """Spiral volute (C-scroll end) thick outside, tapering to a bead eye."""
    sp = spiral(cx, cz, r0, r0 * 0.28, turns, a0=a0, n=int(40 * turns), cw=cw)
    band(R, sp, w_out, w_out * 0.45, d, base=base, grooves=1)
    if eye:
        R.dome(sp[-1][0], sp[-1][1], w_out * 0.55, w_out * 0.55, d * 0.95, base=base + d * 0.05)
    return sp


def curl_leaf(R, root, ang, length, width, d, base=0.0, bend=0.45, lobes=3, side=1):
    """Acanthus 'flame' leaf curling at the tip (rococo crest leaves): tapered band along a bent spine with
    pointed lobes on its outer edge and veins."""
    a = math.radians(ang)
    pts = []
    for k in range(13):
        t = k / 12
        th = a + side * bend * math.pi * t ** 1.6
        if k == 0:
            x, z = root
        else:
            x += math.cos(th) * length / 12
            z += math.sin(th) * length / 12
        pts.append((x, z))
    sp = catmull(pts, 3)
    band(R, sp, width, width * 0.25, d, base=base, grooves=2)
    for i in range(lobes):
        t = 0.3 + 0.55 * i / max(1, lobes - 1)
        k = int(t * (len(sp) - 2))
        p0, p1 = sp[k], sp[k + 1]
        tang = math.degrees(math.atan2(p1[1] - p0[1], p1[0] - p0[0]))
        R.blade(p0, tang - side * 30, width * (0.8 - 0.25 * t), width * 0.62, d * 0.72, base=base + d * 0.1,
                curve=-side * width * 0.15, p=0.75, q=0.42, cross='cup', tip_lift=0.5)
    R.dome(sp[-1][0], sp[-1][1], width * 0.18, width * 0.18, d * 0.7, base=base + d * 0.2)
    return sp


def daisy(R, cx, cz, r, d, base=0.0):
    """Centre flower of rococo onlays: pointed outer petals, ring of rounded petals, domed boss."""
    for i in range(12):
        a = i * 30.0
        sp = R.blade((cx + math.cos(math.radians(a)) * r * 0.45, cz + math.sin(math.radians(a)) * r * 0.45), a,
                     r * 0.5, r * 0.42, d * 0.55, base=base, p=0.85, q=0.35, cross='cup', tip_lift=0.3)
        R.groove(sp[3:-3], max(R.res * 2.2, r * 0.03), d * 0.1, cross='round')
    for i in range(18):
        a = math.radians(i * 20)
        R.dome(cx + math.cos(a) * r * 0.5, cz + math.sin(a) * r * 0.5, r * 0.11, r * 0.11, d * 0.5, base=base + d * 0.35)
    R.dome(cx, cz, r * 0.4, r * 0.4, d * 0.65, base=base + d * 0.4, power=0.6)


ONLAY_VARIANTS = {
    # reach = arm end (x / s), lift = height of the outer curl (z / s), inner = C-scroll radius, stem = stem width,
    # leaves = acanthus leaves on the stem, flames = upward flame leaves, tail = curl / double / leaf / none,
    # outer = which way the outer volute rolls, under = leaf tucked under the C-scroll
    'louis_xv': dict(reach=0.47, lift=0.03, inner=0.03, stem=0.034, leaves=3, flames=2, tail='curl', outer='up', under=True),
    'regence': dict(reach=0.40, lift=0.015, inner=0.036, stem=0.032, leaves=2, flames=1, tail='leaf', outer='up', under=True),
    'baroque': dict(reach=0.46, lift=0.04, inner=0.042, stem=0.046, leaves=4, flames=2, tail='curl', outer='up', under=True),
    'delicate': dict(reach=0.47, lift=0.035, inner=0.024, stem=0.022, leaves=3, flames=3, tail='double', outer='up', under=False),
    'long_arm': dict(reach=0.49, lift=0.05, inner=0.03, stem=0.03, leaves=5, flames=2, tail='curl', outer='down', under=True),
    'crown': dict(reach=0.44, lift=0.075, inner=0.032, stem=0.032, leaves=3, flames=3, tail='none', outer='up', under=False),
    'wave': dict(reach=0.47, lift=-0.015, inner=0.03, stem=0.03, leaves=3, flames=2, tail='curl', outer='down', under=True),
    'minimal': dict(reach=0.42, lift=0.02, inner=0.03, stem=0.028, leaves=1, flames=0, tail='none', outer='up', under=False),
}


def onlay_reach(v, tails):
    """Half-width of a drawn onlay arm as a fraction of s."""
    kr = v['reach'] / 0.47
    return (0.487 * kr) if (tails and v['tail'] != 'none') else (0.36 * kr + 0.03)


def onlay_half(R, s, d, sg, tails, center_gap, v=None):
    """One arm of a rococo onlay (sg = 1 right, -1 left), width s, shaped by the variant knobs v."""
    v = dict(ONLAY_VARIANTS['louis_xv'], **(v or {}))
    X = lambda x: sg * x  # noqa: E731
    cw = sg > 0
    kr = v['reach'] / 0.47
    lift = v['lift']
    dl = lift - 0.03
    inr = v['inner']
    # inner C-scroll: rises out of the centre, rolls down into a volute with a bead eye
    cx_in = max(0.105, center_gap / s + inr * 1.9)
    cs = catmull([(X(center_gap), s * 0.012), (X(s * (cx_in - inr * 0.7)), s * (0.005 + inr)), (X(s * (cx_in + inr * 0.8)), s * 0.0)], 6)
    band(R, cs, s * inr * 0.85, s * inr, d * 0.75, base=d * 0.1)
    volute(R, X(s * cx_in), -s * 0.002, s * inr, 1.15, s * inr * 0.85, d * 0.8, base=d * 0.1,
           a0=math.radians(0 if sg > 0 else 180), cw=cw)
    # main S-stem from under the C-scroll outward to the outer curl
    xs = [0.09, 0.17, 0.25, 0.31, 0.345]
    zs = [-0.035, -0.04, -0.02 + dl * 0.4, 0.012 + dl * 0.8, lift]
    stem = catmull([(X(s * x * kr), s * z) for x, z in zip(xs, zs)], 8)
    band(R, stem, s * v['stem'], s * v['stem'] * 0.65, d * 0.7, base=d * 0.05, grooves=3)
    up = v['outer'] == 'up'
    volute(R, X(s * 0.33 * kr), s * (lift - 0.005), s * 0.024 * (v['stem'] / 0.034) ** 0.5, 1.0, s * 0.6 * v['stem'],
           d * 0.75, base=d * 0.15, a0=math.radians((-60 if up else 60) if sg > 0 else (240 if up else 120)),
           cw=(not cw) if up else cw)
    # acanthus leaves sheathing the stem
    nl = int(v['leaves'])
    for j in range(nl):
        t = 0.15 + 0.6 * j / max(1, nl - 1) if nl > 1 else 0.4
        k = int(t * (len(stem) - 2))
        p0, p1 = stem[k], stem[k + 1]
        tang = math.degrees(math.atan2(p1[1] - p0[1], p1[0] - p0[0]))
        g = 1 - 0.3 * t
        curl_leaf(R, p0, tang + 28 * sg, s * 0.075 * g, s * 0.04 * g * (v['stem'] / 0.034) ** 0.5, d * 0.55,
                  base=d * 0.35, bend=0.35, lobes=2, side=-sg)
    # flame leaves rising over the arm
    flames = [((0.05, 0.03), 90 - 60 * sg, 0.11, 0.036, 0.55, 3), ((0.2, 0.0), 90 - 40 * sg, 0.09, 0.032, 0.6, 2),
              ((0.28, 0.02), 90 - 30 * sg, 0.07, 0.026, 0.6, 2)]
    for (fx, fz), ang, ln, wd, bend, lob in flames[:int(v['flames'])]:
        curl_leaf(R, (X(s * fx * (kr if fx > 0.1 else 1)), s * (fz + dl * fx * 2)), ang, s * ln, s * wd, d * 0.55,
                  base=d * 0.25, bend=bend, lobes=lob, side=-sg)
    if v['under']:
        curl_leaf(R, (X(s * 0.06), -s * 0.025), -90 + 70 * sg, s * 0.08, s * 0.022, d * 0.45, base=d * 0.3,
                  bend=-0.3, lobes=2, side=sg)
    tail = v['tail'] if tails else 'none'
    if tail != 'none':
        k2 = [1.0, 0.6, 0.3, 0.2]
        tp = catmull([(X(s * x * kr), s * (z + dl * kk)) for (x, z), kk in
                      zip([(0.34, 0.0), (0.39, -0.03), (0.44, -0.035), (0.475, -0.025)], k2)], 8)
        band(R, tp, s * 0.02, s * 0.012, d * 0.55, base=d * 0.05, grooves=1)
        end = tp[-1]
        if tail in ('curl', 'double'):
            volute(R, end[0] - X(s * 0.005), end[1] + s * 0.013, s * 0.014, 1.0, s * 0.011, d * 0.6, base=d * 0.1,
                   a0=math.radians(-90), cw=not cw)
        if tail == 'double':
            volute(R, X(s * 0.415 * kr), s * (-0.005 + dl * 0.3), s * 0.012, 1.0, s * 0.009, d * 0.55, base=d * 0.15,
                   a0=math.radians(90), cw=cw)
        if tail == 'leaf':
            curl_leaf(R, end, -10 if sg > 0 else 190, s * 0.06, s * 0.024, d * 0.5, base=d * 0.1, bend=0.4, lobes=2,
                      side=sg)
        curl_leaf(R, (X(s * 0.4 * kr), s * (-0.03 + dl * 0.5)), 90 - 50 * sg, s * 0.045, s * 0.016, d * 0.45,
                  base=d * 0.25, bend=0.5, lobes=2, side=-sg)
        R.dome(X(s * 0.44 * kr), s * (-0.02 + dl * 0.3), s * 0.008, s * 0.008, d * 0.5, base=d * 0.3)
ONLAY_CENTERS = ('flower', 'rosette', 'shell', 'palmette', 'acanthus', 'cartouche', 'bead')


def onlay_center(R, s, d, center):
    if center == 'shell':
        for i in range(9):
            a = 20 + i * 17.5
            sp = R.blade((0, -s * 0.01), a, s * 0.075, s * 0.024, d * 0.7, base=d * 0.3, p=0.9, q=0.45)
            R.groove(sp[3:-2], max(R.res * 2.2, s * 0.002), d * 0.1, cross='round')
        R.dome(0, -s * 0.015, s * 0.016, s * 0.014, d * 0.7, base=d * 0.5)
        return
    if center == 'acanthus':
        acanthus_leaf(R, 0, -s * 0.04, s * 0.13, d * 0.85, lobes=1, base=d * 0.1)
        return
    if center == 'cartouche':
        R.plate(0, 0, s * 0.07, s * 0.09, d * 0.35, shape='ellipse', edge=s * 0.006, base=d * 0.2)
        R.stroke(R.arc_spine(0, 0, s * 0.038, 0, 360, 64, rz=s * 0.048), s * 0.01, d * 0.5, base=d * 0.3)
        for sd in (-1, 1):
            volute(R, sd * s * 0.048, s * 0.03, s * 0.014, 1.0, s * 0.009, d * 0.6, base=d * 0.3,
                   a0=math.radians(-90), cw=sd > 0)
        R.dome(0, s * 0.062, s * 0.01, s * 0.01, d * 0.7, base=d * 0.3)
        return
    if center == 'bead':
        R.dome(0, 0, s * 0.03, s * 0.025, d * 0.9, base=d * 0.1)
        return
    # palmette fan above
    for i in range(5):
        f = i / 4 - 0.5
        sp = R.blade((0, s * 0.02), 90 + f * 120, s * (0.072 - 0.03 * abs(f)), s * 0.026, d * 0.6, base=d * 0.2,
                     p=0.6, q=0.5, cross='cup', tip_lift=0.4)
        R.groove(sp[3:-3], max(R.res * 2.2, s * 0.0025), d * 0.1)
    R.dome(0, s * 0.085, s * 0.011, s * 0.013, d * 0.7, base=d * 0.2)
    # pendant leaf below
    sp = R.blade((0, -s * 0.03), -90, s * 0.06, s * 0.026, d * 0.6, base=d * 0.2, p=0.45, q=0.6, cross='leaf')
    R.groove(sp[2:-3], max(R.res * 2.2, s * 0.003), d * 0.12)
    for sd in (-1, 1):
        R.blade((sd * s * 0.006, -s * 0.035), -90 + sd * 38, s * 0.035, s * 0.016, d * 0.5, base=d * 0.15, p=0.6)
    if center == 'flower':
        daisy(R, 0, 0, s * 0.045, d * 0.9, base=d * 0.15)
    elif center == 'rosette':
        rosette(R, 0, 0, s * 0.045, d * 0.9, petals=8, layers=2, base=d * 0.15)
    else:  # palmette: fan only, with a bud
        R.dome(0, s * 0.01, s * 0.022, s * 0.026, d * 0.8, base=d * 0.2)


def stamp(R, draw, ext, maps):
    """Draw into a scratch canvas, then copy it into R through each point map (rotations / mirrors)."""
    from .canvas import Relief as _R
    tmp = _R(ext[0], ext[1], ext[2], ext[3], R.res)
    draw(tmp)
    W = tmp.w
    for j in range(tmp.h):
        z = tmp.pz(j)
        for i in range(W):
            v = tmp.H[j * W + i]
            if v <= 0:
                continue
            x = tmp.px(i)
            for m in maps:
                tx, tz = m(x, z)
                ii = int((tx - R.x0) / R.res)
                jj = int((R.z1 - tz) / R.res)
                if 0 <= ii < R.w and 0 <= jj < R.h and v > R.H[jj * R.w + ii]:
                    R.H[jj * R.w + ii] = v
    R.min_positive += tmp.min_positive
    R.min_groove += tmp.min_groove


@motif('scroll_onlay', 'classical', 'floral_relief',
       {**COMMON, 'variant': P('louis_xv', None, None, 'enum', ' | '.join(ONLAY_VARIANTS)),
        'center': P('flower', None, None, 'enum', ' | '.join(ONLAY_CENTERS)),
        'tails': P(1, 0, 1, 'flag', 'scroll tips at both ends'),
        'mirror_halves': P(1, 0, 1, 'flag', '0 = right half only (one-sided onlay)')},
       lambda p: (-0.52 * p['width'], 0.52 * p['width'], -0.12 * p['width'], 0.16 * p['width']),
       'Rococo / Louis XV scroll onlay (applique), about 5:1: centre flower (or rosette / shell) with a palmette fan '
       'and pendant leaf, C-scrolls with bead eyes, acanthus-sheathed S-stems rolling into outer volutes, flame '
       'leaves and small scroll tips. Over doors and mirrors, bed heads, wardrobe crowns, wall panels, cornices.')
def draw_scroll_onlay(R, p):
    s, d = p['width'], p['depth']
    v = ONLAY_VARIANTS[p['variant']]
    s = s / (2 * onlay_reach(v, bool(p['tails'])))  # the finished piece is `width` wide
    onlay_center(R, s, d, p['center'])
    for sg in ((1, -1) if p['mirror_halves'] else (1,)):
        onlay_half(R, s, d, sg, bool(p['tails']), s * 0.04, v)


@motif('corner_onlay', 'classical', 'floral_relief',
       {**COMMON, 'variant': P('louis_xv', None, None, 'enum', ' | '.join(ONLAY_VARIANTS)),
        'center': P('flower', None, None, 'enum', ' | '.join(ONLAY_CENTERS))},
       lambda p: (-0.3 * p['width'], 1.0 * p['width'], -0.3 * p['width'], 1.0 * p['width']),
       'Rococo corner onlay (width = length of each arm): two scroll arms at 90 degrees from a corner flower - panel moulding corners on doors, '
       'wardrobes, walls and ceiling coffers. Origin of the motif = the corner flower.')
def draw_corner_onlay(R, p):
    s, d = p['width'] * 1.85, p['depth']  # width = length of each arm
    v = ONLAY_VARIANTS[p['variant']]
    stamp(R, lambda T: onlay_half(T, s, d, 1, True, s * 0.05, v), (-0.05 * s, 0.52 * s, -0.12 * s, 0.14 * s),
          [lambda x, z: (x, z), lambda x, z: (-z, x)])
    onlay_center(R, s * 1.3, d, p['center']) if p['center'] not in ('flower', 'rosette') else (
        daisy(R, 0, 0, s * 0.06, d * 0.9, base=d * 0.15) if p['center'] == 'flower' else
        rosette(R, 0, 0, s * 0.06, d * 0.9, petals=8, layers=2, base=d * 0.15))
    for a in (45, 225):
        R.blade((0, 0), a, s * 0.1, s * 0.035, d * 0.55, base=d * 0.1, p=0.55, q=0.6, cross='leaf')


@motif('scroll_crest', 'classical', 'floral_relief',
       {**COMMON, 'center': P('shell', None, None, 'enum', 'shell | flower | rosette | cartouche'),
        'variant': P('louis_xv', None, None, 'enum', ' | '.join(ONLAY_VARIANTS))},
       lambda p: (-0.52 * p['width'], 0.52 * p['width'], -0.18 * p['width'], 0.4 * p['width']),
       'Taller rococo crest (pediment / mirror top): a scroll onlay without tails whose inner scrolls rise into a '
       'central shell or flower cartouche with flame leaves - headboards, mirror and door crowns.')
def draw_scroll_crest(R, p):
    s, d = p['width'] / 0.79, p['depth']  # drawn content spans 0.79 s
    for sg in (1, -1):
        onlay_half(R, s * 1.1, d, sg, False, s * 0.06, ONLAY_VARIANTS[p['variant']])
        rise = catmull([(sg * s * 0.07, s * 0.03), (sg * s * 0.18, s * 0.1), (sg * s * 0.17, s * 0.19),
                        (sg * s * 0.125, s * 0.215)], 8)
        band(R, rise, s * 0.03, s * 0.016, d * 0.7, base=d * 0.1, grooves=2)
        volute(R, sg * s * 0.125, s * 0.195, s * 0.02, 1.0, s * 0.015, d * 0.7, base=d * 0.12,
               a0=math.radians(90), cw=sg > 0)
        curl_leaf(R, (sg * s * 0.19, s * 0.12), 90 - 70 * sg, s * 0.1, s * 0.03, d * 0.5, base=d * 0.3, bend=0.6,
                  lobes=3, side=-sg)
    if p['center'] == 'shell':
        for i in range(11):
            a = 15 + i * 15
            sp = R.blade((0, s * 0.05), a, s * 0.15, s * 0.038, d * 0.75, base=d * 0.15, p=0.9, q=0.45)
            R.groove(sp[3:-2], max(R.res * 2.2, s * 0.004), d * 0.12, cross='round')
        R.dome(0, s * 0.05, s * 0.03, s * 0.025, d * 0.6, base=d * 0.4)
    elif p['center'] == 'cartouche':
        onlay_center(R, s * 2.2, d, 'cartouche')
    else:
        onlay_center(R, s * 1.6, d, p['center'])


@motif('scroll_drop', 'classical', 'floral_relief',
       {**COMMON, 'height': P(0, 0, 6000, 'mm', 'length of the drop, 0 = 3.2 x width (width is nominal)'),
        'variant': P('louis_xv', None, None, 'enum', ' | '.join(ONLAY_VARIANTS)),
        'center': P('flower', None, None, 'enum', ' | '.join(ONLAY_CENTERS))},
       lambda p: (-0.2 * (p['height'] or 3.2 * p['width']), 0.2 * (p['height'] or 3.2 * p['width']),
                  -(p['height'] or 3.2 * p['width']) * 1.04, (p['height'] or 3.2 * p['width']) * 0.12),
       'Vertical rococo drop (pendant onlay): a top flower with two mirrored scroll arms hanging down, leaves both '
       'sides, ending in a curled tip - pilasters, door leaves, wardrobe stiles, between windows.')
def draw_scroll_drop(R, p):
    w, d = p['width'], p['depth']
    h = p['height'] or 3.2 * w
    s = h / 0.5  # the arm is ~0.5 s long
    v = ONLAY_VARIANTS[p['variant']]
    k = 1.0
    for sg in (1, -1):
        stamp(R, lambda T: onlay_half(T, s, d, 1, True, s * 0.05, dict(v, flames=min(v['flames'], 1))),
              (-0.05 * s, 0.52 * s, -0.14 * s, 0.16 * s), [lambda x, z, sg=sg: (sg * (z + 0.02 * s) * k, -x)])
    onlay_center(R, s * 0.6, d, p['center'])


@motif('scroll_medallion', 'classical', 'floral_relief',
       {**COMMON, 'height': P(0, 0, 6000, 'mm', '0 = 1.3 x width'),
        'center': P('rosette', None, None, 'enum', 'rosette | flower | bead | none'),
        'variant': P('delicate', None, None, 'enum', ' | '.join(ONLAY_VARIANTS))},
       lambda p: (-0.85 * p['width'], 0.85 * p['width'], -(p['height'] or 1.3 * p['width']) * 0.56,
                  (p['height'] or 1.3 * p['width']) * 0.56),
       'Rococo oval medallion: a beaded oval frame with scroll arms at the sides, a flame-leaf crest and a pendant - '
       'wall panels, door centres, ceiling coffers, bed heads.')
def draw_scroll_medallion(R, p):
    w, d = p['width'], p['depth']
    h = p['height'] or 1.3 * w
    rx, rz = w * 0.3, h * 0.33
    R.stroke(R.arc_spine(0, 0, rx, 0, 360, 120, rz=rz), w * 0.05, d * 0.6, base=d * 0.1, cross='round')
    R.groove(R.arc_spine(0, 0, rx, 0, 360, 120, rz=rz), max(R.res * 2.2, w * 0.008), d * 0.15)
    for i in range(36):
        a = 2 * math.pi * i / 36
        R.dome((rx - w * 0.045) * math.cos(a), (rz - w * 0.045) * math.sin(a), w * 0.012, w * 0.012, d * 0.4, base=d * 0.1)
    s = w * 1.2
    v = dict(ONLAY_VARIANTS[p['variant']], reach=0.4, tail='curl', flames=1, leaves=2, under=False)
    shift = rx - s * 0.07
    stamp(R, lambda T: onlay_half(T, s, d, 1, True, s * 0.03, v), (-0.05 * s, 0.52 * s, -0.14 * s, 0.16 * s),
          [lambda x, z: (x + shift, z), lambda x, z: (-(x + shift), z)])
    for sg in (1, -1):
        curl_leaf(R, (0, rz), 90 - 55 * sg, w * 0.25, w * 0.07, d * 0.6, base=d * 0.2, bend=0.55, lobes=3, side=-sg)
        curl_leaf(R, (0, -rz), -90 + 55 * sg, w * 0.18, w * 0.05, d * 0.5, base=d * 0.2, bend=-0.5, lobes=2, side=sg)
    R.dome(0, rz + w * 0.05, w * 0.03, w * 0.035, d * 0.8, base=d * 0.2)
    if p['center'] == 'rosette':
        rosette(R, 0, 0, w * 0.13, d * 0.8, petals=8, layers=3, base=d * 0.05)
    elif p['center'] == 'flower':
        daisy(R, 0, 0, w * 0.12, d * 0.8, base=d * 0.05)
    elif p['center'] == 'bead':
        R.dome(0, 0, w * 0.06, w * 0.06, d * 0.7)


@motif('scroll_pair', 'classical', 'floral_relief',
       {**COMMON, 'side': P('right', None, None, 'enum', 'right | left (order both for a matched pair)'),
        'variant': P('louis_xv', None, None, 'enum', ' | '.join(ONLAY_VARIANTS))},
       lambda p: (-0.2 * p['width'], 1.2 * p['width'], -0.3 * p['width'], 0.34 * p['width']),
       'Single rococo scroll onlay sold as a left / right pair: one acanthus S-arm rolling from a root volute with a '
       'leaf cluster - each side of a drawer, panel or headboard, asymmetric rococo compositions.')
def draw_scroll_pair(R, p):
    v = ONLAY_VARIANTS[p['variant']]
    s = p['width'] / onlay_reach(v, True)
    sg = 1 if p['side'] == 'right' else -1
    d = p['depth']
    if sg < 0:
        stamp(R, lambda T: _pair(T, s, d, v), (-0.06 * s, 0.52 * s, -0.16 * s, 0.18 * s),
              [lambda x, z: (p['width'] - x, z)])
    else:
        _pair(R, s, d, v)


def _pair(R, s, d, v):
    onlay_half(R, s, d, 1, True, s * 0.0, v)
    volute(R, s * 0.015, s * 0.02, s * 0.03, 1.2, s * 0.022, d * 0.8, base=d * 0.1, a0=math.radians(180), cw=False)
    for a, ln in ((120, 0.09), (150, 0.07), (-150, 0.06)):
        curl_leaf(R, (s * 0.02, s * 0.0), a, s * ln, s * 0.03, d * 0.5, base=d * 0.2, bend=0.4, lobes=2, side=1)


@motif('plume_corner', 'classical', 'floral_relief',
       {**COMMON, 'plumes': P(5, 3, 7, 'count'), 'arms': P(1, 0, 1, 'flag', 'short scroll arms along both edges')},
       lambda p: (-0.12 * p['width'], 1.02 * p['width'], -0.12 * p['width'], 1.02 * p['width']),
       'Plume corner onlay: a fan of curling plume (flame) leaves springing from a corner volute, with short scroll '
       'arms along both edges - door and wardrobe panel corners, mirror frames, ceiling coffers.')
def draw_plume_corner(R, p):
    w, d = p['width'], p['depth']
    n = int(p['plumes'])
    for i in range(n):
        a = 8 + i * 74.0 / max(1, n - 1)
        ln = w * (0.62 - 0.18 * abs(i / max(1, n - 1) - 0.5) * 2)
        curl_leaf(R, (w * 0.04, w * 0.04), a, ln, w * 0.11, d * 0.6, base=d * 0.1 + d * 0.05 * (i % 2),
                  bend=0.35 if i < n / 2 else -0.35, lobes=2, side=1 if i < n / 2 else -1)
    if p['arms']:
        v = dict(ONLAY_VARIANTS['delicate'], reach=0.4, flames=0, leaves=2)
        s = w * 1.35
        stamp(R, lambda T: onlay_half(T, s, d * 0.8, 1, True, s * 0.05, v), (-0.05 * s, 0.52 * s, -0.14 * s, 0.16 * s),
              [lambda x, z: (x, z * 0.7 - w * 0.0), lambda x, z: (z * 0.7, x)])
    volute(R, w * 0.04, w * 0.04, w * 0.06, 1.2, w * 0.045, d, base=d * 0.15, a0=math.radians(225), cw=False)


@motif('ribbon_bow', 'classical', 'floral_relief',
       {**COMMON, 'height': P(0, 0, 4000, 'mm', '0 = 1.4 x width'),
        'drop': P('flowers', None, None, 'enum', 'flowers | wreath | none (what hangs from the bow)')},
       lambda p: (-0.56 * p['width'], 0.56 * p['width'], -(p['height'] or 1.4 * p['width']) * 0.85,
                  (p['height'] or 1.4 * p['width']) * 0.22),
       'Louis XVI / Versailles ribbon bow onlay: a knotted bow with two loops, long fluttering tails with folds, and a '
       'hanging spray of flowers or a small laurel wreath - over mirrors, frames, door heads, bed heads.')
def draw_ribbon_bow(R, p):
    w, d = p['width'], p['depth']
    h = p['height'] or 1.4 * w
    for sg in (-1, 1):
        loop = catmull([(0, 0), (sg * w * 0.2, w * 0.17), (sg * w * 0.42, w * 0.1), (sg * w * 0.36, -w * 0.05),
                        (sg * w * 0.12, -w * 0.04), (0, 0)], 8)
        R.stroke(loop, w * 0.09, d * 0.55, base=d * 0.2, cross='soft')
        R.groove(loop[6:-6], w * 0.022, d * 0.22, cross='round')
        tail = [(sg * w * 0.04, -w * 0.03), (sg * w * 0.22, -h * 0.18), (sg * w * 0.1, -h * 0.38),
                (sg * w * 0.3, -h * 0.55), (sg * w * 0.2, -h * 0.68)]
        ribbon(R, tail, w * 0.085, d * 0.45, base=d * 0.05)
        R.blade((sg * w * 0.2, -h * 0.66), -90 - sg * 20, w * 0.09, w * 0.09, d * 0.4, base=d * 0.05, p=0.3, q=0.9,
                cross='flat')
    R.dome(0, 0, w * 0.075, w * 0.065, d * 0.8, base=d * 0.25)
    R.groove([(-w * 0.05, 0), (w * 0.05, 0)], w * 0.015, d * 0.15)
    if p['drop'] == 'flowers':
        stem = catmull([(0, -w * 0.05), (w * 0.02, -h * 0.25), (-w * 0.02, -h * 0.45), (0, -h * 0.62)], 8)
        R.stroke(stem, w * 0.025, d * 0.35, base=d * 0.05)
        for sg in (-1, 1):
            R.stroke(catmull([(0, -h * 0.3), (sg * w * 0.06, -h * 0.34), (sg * w * 0.088, -h * 0.363)], 4), w * 0.018,
                     d * 0.3, base=d * 0.05)
        for k, (x, z, r) in enumerate(((0, -0.2, 0.09), (-0.08, -0.32, 0.07), (0.08, -0.33, 0.07), (0, -0.44, 0.065),
                                       (0, -0.56, 0.05))):
            daisy(R, x * w, z * h * 1.1, r * w, d * 0.7, base=d * 0.15)
        for sg in (-1, 1):
            for z in (-0.26, -0.4, -0.52):
                curl_leaf(R, (0, z * h * 1.1), -90 + sg * 55, w * 0.16, w * 0.05, d * 0.45, base=d * 0.05, bend=0.3,
                          lobes=2, side=-sg)
    elif p['drop'] == 'wreath':
        r = w * 0.26
        cz = -h * 0.42
        for sg in (-1, 1):
            spine = [(sg * r * math.sin(math.radians(a)), cz + r * math.cos(math.radians(a))) for a in range(10, 175, 8)]
            leaf_pair_branch(R, spine, w * 1.1, d * 0.6, w * 0.11, w * 0.045, base=d * 0.1, berries=True)
        ribbon(R, [(0, -w * 0.03), (w * 0.02, cz + r * 0.6), (0, cz + r)], w * 0.04, d * 0.4, base=d * 0.1)


@motif('floral_swag', 'classical', 'floral_relief',
       {**COMMON, 'sag': P(0.28, 0.12, 0.5, 'ratio', 'drop / width'), 'flowers': P(7, 3, 15, 'count')},
       lambda p: (-0.56 * p['width'], 0.56 * p['width'], -(p['sag'] + 0.32) * p['width'], 0.1 * p['width']),
       'Light flower-and-ribbon swag onlay (Louis XVI): a garland of small open flowers and leaves on a catenary, '
       'bows at the hooks and fluttering ribbon tails - drawer fronts, overdoors, mirror heads, friezes.')
def draw_floral_swag(R, p):
    w, d = p['width'], p['depth']
    sag = p['sag'] * w

    def at(x):
        return -sag * (1 - (2 * x / w) ** 2)

    n = int(p['flowers'])
    for i in range(n * 3):
        t = (i + 0.5) / (n * 3)
        x = -w * 0.46 + t * w * 0.92
        tang = math.degrees(math.atan2(sag * 8 * x / w ** 2, 1))
        for sd in (-1, 1):
            curl_leaf(R, (x, at(x)), tang + 90 + sd * 60, w * 0.07, w * 0.026, d * 0.45, base=d * 0.05, bend=0.25 * sd,
                      lobes=1, side=sd)
    for i in range(n):
        t = (i + 0.5) / n
        x = -w * 0.44 + t * w * 0.88
        big = 1 - abs(2 * t - 1)
        r = w * (0.035 + 0.025 * big)
        if i % 2:
            rosette(R, x, at(x), r, d * 0.75, petals=6, layers=2, base=d * 0.2, seeds=False)
        else:
            daisy(R, x, at(x), r, d * 0.75, base=d * 0.2)
    for sg in (-1, 1):
        hx = sg * w * 0.48
        bow(R, hx, w * 0.02, w * 0.06, d * 0.6, base=d * 0.15)
        for k in (0, 1):
            ribbon(R, [(hx, 0), (hx + sg * w * 0.03, -w * 0.08), (hx - sg * w * 0.015 * (k + 1), -w * 0.17),
                       (hx + sg * w * 0.025, -w * (0.26 + 0.04 * k))], w * 0.028, d * 0.35, base=d * 0.05)


@motif('rocaille_cartouche', 'classical', 'floral_relief',
       {**COMMON, 'height': P(0, 0, 6000, 'mm', '0 = 1.2 x width'), 'mirror': P(0, 0, 1, 'flag')},
       lambda p: (-0.58 * p['width'], 0.58 * p['width'], -(p['height'] or 1.2 * p['width']) * 0.6,
                  (p['height'] or 1.2 * p['width']) * 0.6),
       'Asymmetric rocaille cartouche (the signature of Louis XV rococo): a cupped cabochon field framed by unequal '
       'C-scrolls, a ribbed rocaille shell spilling over one shoulder, flame leaves and scalloped rockwork fringes - '
       'overdoors, chimney pieces, panel centres, mirror crowns.')
def draw_rocaille(R, p):
    w, d = p['width'], p['depth']
    h = p['height'] or 1.2 * w
    m = -1 if p['mirror'] else 1
    X = lambda x: m * x  # noqa: E731
    # cabochon: cupped oval field with a rolled rim
    R.plate(X(-w * 0.02), 0, w * 0.44, h * 0.5, d * 0.3, shape='ellipse', edge=w * 0.06, base=d * 0.05)
    R.dome(X(-w * 0.02), 0, w * 0.19, h * 0.22, d * 0.18, base=d * 0.3, mode='carve')
    rim = R.arc_spine(X(-w * 0.02), 0, w * 0.225, 0, 360, 96, rz=h * 0.255)
    R.stroke(rim, w * 0.03, d * 0.45, base=d * 0.15)
    # unequal C-scroll frame: a big one on the left, a smaller counter-scroll on the right
    left = catmull([(X(-w * 0.02), h * 0.34), (X(-w * 0.3), h * 0.26), (X(-w * 0.36), -h * 0.08),
                    (X(-w * 0.18), -h * 0.32)], 10)
    band(R, left, w * 0.09, w * 0.05, d * 0.75, base=d * 0.1, grooves=3)
    volute(R, X(-w * 0.15), -h * 0.27, w * 0.07, 1.2, w * 0.05, d * 0.8, base=d * 0.15, a0=math.radians(-90), cw=m < 0)
    volute(R, X(-w * 0.04), h * 0.33, w * 0.045, 1.0, w * 0.035, d * 0.7, base=d * 0.15, a0=math.radians(0), cw=m > 0)
    right = catmull([(X(w * 0.02), -h * 0.32), (X(w * 0.27), -h * 0.2), (X(w * 0.29), h * 0.08), (X(w * 0.15), h * 0.24)], 10)
    band(R, right, w * 0.065, w * 0.035, d * 0.7, base=d * 0.1, grooves=2)
    volute(R, X(w * 0.15), h * 0.19, w * 0.05, 1.1, w * 0.035, d * 0.75, base=d * 0.15, a0=math.radians(90), cw=m > 0)
    # ribbed rocaille shell spilling over the upper-left shoulder
    ox, oz = X(-w * 0.16), h * 0.33
    for i in range(11):
        a = 40 + i * 12
        ln = w * (0.2 + 0.06 * math.sin(i * 0.9))
        sp = R.blade((ox, oz), a if m > 0 else 180 - a, ln, w * 0.055, d * 0.75, base=d * 0.3, curve=X(w * 0.015),
                     p=0.95, q=0.42, cross='round', tip_lift=0.3)
        R.groove(sp[3:-2], max(R.res * 2.2, w * 0.007), d * 0.12, cross='round')
    R.dome(ox, oz, w * 0.04, w * 0.035, d * 0.6, base=d * 0.5)
    # rockwork fringe at the lower right and flame leaves growing from the scrolls
    for i in range(8):
        a = -95 + i * 16
        R.blade((X(w * 0.18), -h * 0.29), a if m > 0 else 180 - a, w * 0.13, w * 0.04, d * 0.55, base=d * 0.12,
                p=0.8, q=0.5, cross='cup', tip_lift=0.5)
    for (fx, fz, ang, sd, ln) in ((0.27, 0.0, 15, 1, 0.24), (0.2, 0.22, 60, 1, 0.18), (-0.34, -0.12, 200, -1, 0.22),
                                  (-0.33, 0.1, 160, -1, 0.18), (0.0, -0.36, -80, 1, 0.2)):
        curl_leaf(R, (X(w * fx), h * fz), ang if m > 0 else 180 - ang, w * ln, w * 0.075, d * 0.6, base=d * 0.15,
                  bend=0.55, lobes=3, side=sd * m)
