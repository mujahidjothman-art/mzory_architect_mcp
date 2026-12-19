#!/usr/bin/env python3
"""Generates the seamless material textures used by the SketchUp extension.

Every texture is made from mathematics (filtered noise, grids, veins), so the
repository holds no third-party images and no licence questions. Each image
tiles seamlessly: noise is created in the frequency domain (FFT), which is
periodic by nature, and every pattern repeats exactly at the image edge.

Each image represents a REAL physical size, set in core/materials.rb, e.g.
tile_600.png = 1200 x 1200 mm = 2 x 2 porcelain tiles of 600 mm with 3 mm joints.

Usage:  python scripts/generate_textures.py   (needs Pillow and numpy)
"""
from __future__ import annotations

import os
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

OUT = os.path.join(os.path.dirname(__file__), "..", "extension", "mzory_architect_mcp", "assets", "textures")
RNG = np.random.default_rng(20261212)
N = 512


def noise(shape=(N, N), scale=8.0, power=2.0, seed=None):
    """Seamless fractal noise in [0,1]. Larger scale = bigger blobs."""
    rng = np.random.default_rng(seed) if seed is not None else RNG
    h, w = shape
    white = rng.standard_normal((h, w))
    fy = np.fft.fftfreq(h)[:, None]
    fx = np.fft.fftfreq(w)[None, :]
    f = np.sqrt(fx ** 2 + fy ** 2)
    f[0, 0] = 1.0
    amp = 1.0 / (f * scale * 10 + 1.0) ** power
    out = np.real(np.fft.ifft2(np.fft.fft2(white) * amp))
    out -= out.min()
    out /= out.max() + 1e-12
    return out


def colorize(n, c1, c2):
    c1 = np.array(c1, float)
    c2 = np.array(c2, float)
    return (c1[None, None, :] * (1 - n[..., None]) + c2[None, None, :] * n[..., None])


def save(name, arr):
    arr = np.clip(arr, 0, 255).astype(np.uint8)
    Image.fromarray(arr, "RGB").save(os.path.join(OUT, name), optimize=True)
    print("  ", name, arr.shape[1], "x", arr.shape[0])


def grain(arr, amount=10, seed=None):
    return arr + (noise(arr.shape[:2], scale=0.2, power=0.6, seed=seed)[..., None] - 0.5) * amount


# ---------------------------------------------------------------- stone-like
def concrete(name, base, dark, holes=True, size=N):
    n = noise((size, size), 6, 1.6) * 0.7 + noise((size, size), 0.5, 0.8) * 0.3
    a = colorize(n, dark, base)
    if holes:
        pores = noise((size, size), 0.15, 0.5) > 0.86
        a[pores] *= 0.78
    save(name, grain(a, 12))


def aniso_noise(shape, sx, sy, power=1.6, seed=None):
    """Seamless noise stretched along X (sx >> sy gives long streaks)."""
    rng = np.random.default_rng(seed) if seed is not None else RNG
    h, w = shape
    white = rng.standard_normal((h, w))
    fy = np.fft.fftfreq(h)[:, None]
    fx = np.fft.fftfreq(w)[None, :]
    f = np.sqrt((fx * sx) ** 2 + (fy * sy) ** 2)
    f[0, 0] = 1.0
    out = np.real(np.fft.ifft2(np.fft.fft2(white) / (f * 10 + 1.0) ** power))
    out -= out.min()
    return out / (out.max() + 1e-12)


def smooth_noise(cycles=4.0, seed=None, shape=(N, N)):
    """Seamless noise with Gaussian low-pass: features about N/cycles px wide."""
    rng = np.random.default_rng(seed) if seed is not None else RNG
    h, w = shape
    fy = np.fft.fftfreq(h, 1.0 / h)[:, None]
    fx = np.fft.fftfreq(w, 1.0 / w)[None, :]
    amp = np.exp(-((fx ** 2 + fy ** 2) / (cycles ** 2)))
    out = np.real(np.fft.ifft2(np.fft.fft2(rng.standard_normal((h, w))) * amp))
    out -= out.min()
    return out / (out.max() + 1e-12)


def marble(name, base, vein, vein_strength=0.6, turb=5.0):
    """Veins = thin iso-lines of domain-warped noise (seamless)."""
    seed = sum(map(ord, name))
    field = smooth_noise(2.5, seed) + smooth_noise(6.0, seed + 1) * 0.35 + smooth_noise(14.0, seed + 2) * 0.08
    y, x = np.mgrid[0:N, 0:N] / N
    # main veins: a diagonal flow (integer cycles keep it seamless) bent by the field
    lines = np.abs(np.sin(np.pi * (2 * x + 1 * y) + field * 1.6 * np.pi))
    major = np.clip(1 - lines / 0.10, 0, 1) ** 1.8
    side = smooth_noise(4.0, seed + 9)
    lines2 = np.abs(np.sin(np.pi * (3 * x - 2 * y) + side * 2.2 * np.pi))
    minor = np.clip(1 - lines2 / 0.05, 0, 1) ** 2 * 0.45 * (smooth_noise(3.0, seed + 5) > 0.45)
    veins = np.clip((major + minor) * vein_strength, 0, 1)
    veins = np.array(Image.fromarray((veins * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(0.8))) / 255.0
    cloud = noise(scale=3, power=1.5)
    a = colorize(cloud * 0.35, base, np.array(base) * 0.92)
    a = a * (1 - veins[..., None]) + np.array(vein)[None, None, :] * veins[..., None]
    save(name, grain(a, 4))


def speckle(name, base, colors, density=0.25, size_px=2, h=N, w=N):
    a = np.ones((h, w, 3)) * np.array(base, float)
    a = a + (noise((h, w), 2, 1.2)[..., None] - 0.5) * 20
    for c in colors:
        m = noise((h, w), 0.05 * size_px, 0.3) > (1 - density / len(colors))
        a[m] = np.array(c, float)
    save(name, grain(a, 6))


# ---------------------------------------------------------------- grids
def tiles(name, cols, rows, joint_px, tile_cols, joint_col, w=N, h=N, bond=0.0, bevel=True, varied=0.06):
    """Grid of tiles/blocks. bond = horizontal shift of every other row (0..1)."""
    a = np.zeros((h, w, 3))
    tw = w / cols
    th = h / rows
    img_n = noise((h, w), 3, 1.4)
    for r in range(rows):
        shift = (tw * bond) if (r % 2 == 1) else 0.0
        for c in range(-1, cols + 1):
            x0 = c * tw + shift
            col = np.array(tile_cols[RNG.integers(len(tile_cols))], float) * (1 + RNG.uniform(-varied, varied))
            xs = np.arange(int(np.floor(x0)), int(np.ceil(x0 + tw)))
            ys = np.arange(int(r * th), int((r + 1) * th))
            xs_w = xs % w
            a[np.ix_(ys, xs_w)] = col
    a = a * (0.9 + 0.2 * img_n[..., None])
    # joints
    mask = np.zeros((h, w), bool)
    for r in range(rows + 1):
        y = int(round(r * th)) % h
        mask[max(0, y - joint_px // 2):y + (joint_px + 1) // 2, :] = True
    for r in range(rows):
        shift = (tw * bond) if (r % 2 == 1) else 0.0
        for c in range(cols + 1):
            x = int(round(c * tw + shift)) % w
            ys = slice(int(r * th), int((r + 1) * th))
            for dx in range(-(joint_px // 2), (joint_px + 1) // 2):
                mask[ys, (x + dx) % w] = True
    a[mask] = np.array(joint_col, float)
    if bevel:
        edge = Image.fromarray((mask * 255).astype(np.uint8)).filter(ImageFilter.MaxFilter(3))
        e = (np.array(edge) > 0) & ~mask
        a[e] *= 0.85
    save(name, grain(a, 8))


def wood(name, light, dark, planks=None, w=1024, h=256, rows=1, ring=40):
    out = np.zeros((h, w, 3))
    row_h = h / rows
    for r in range(rows):
        ys = slice(int(r * row_h), int((r + 1) * row_h))
        streak = aniso_noise((h, w), 0.6, 14, 1.5, seed=r + 11)[ys]     # long grain
        fig = aniso_noise((h, w), 3, 10, 1.8, seed=r + 51)[ys]          # flame figure
        rings = (np.sin(fig * 10 * np.pi) + 1) / 2
        n = np.clip(streak * 0.55 + rings ** 3 * 0.45, 0, 1)
        tone = RNG.uniform(-0.07, 0.07)
        out[ys] = colorize(n, np.array(light) * (1 + tone), np.array(dark) * (1 + tone))
    if planks:
        # plank end joints, staggered per row, and long joints between rows
        for r in range(rows):
            y0 = int(r * row_h)
            out[y0:y0 + 2, :] *= 0.6
            off = (r * w / planks / 2.7) % (w / planks)
            for k in range(planks):
                xj = int((k * w / planks + off)) % w
                out[y0:int((r + 1) * row_h), xj:xj + 2] *= 0.6
    save(name, grain(out, 5))


def basketweave(name, light, dark, cells=4, strips=3):
    size = N
    out = np.zeros((size, size, 3))
    cs = size // cells
    for i in range(cells):
        for j in range(cells):
            horiz = (i + j) % 2 == 0
            for s in range(strips):
                tone = RNG.uniform(-0.08, 0.08)
                sub = np.zeros((cs, cs))
                lo = int(s * cs / strips)
                hi = int((s + 1) * cs / strips)
                g = noise((cs, cs), 0.6, 0.8, seed=i * 31 + j * 7 + s)
                if horiz:
                    stripes = (np.sin(np.linspace(0, 18 * np.pi, cs))[:, None] + 1) / 2
                    patch = colorize(np.clip(g * 0.5 + stripes * 0.5, 0, 1), np.array(light) * (1 + tone), np.array(dark) * (1 + tone))
                    out[i * cs + lo:i * cs + hi, j * cs:(j + 1) * cs] = patch[lo:hi]
                    out[i * cs + lo, j * cs:(j + 1) * cs] *= 0.6
                else:
                    stripes = (np.sin(np.linspace(0, 18 * np.pi, cs))[None, :] + 1) / 2
                    patch = colorize(np.clip(g * 0.5 + stripes * 0.5, 0, 1), np.array(light) * (1 + tone), np.array(dark) * (1 + tone))
                    out[i * cs:(i + 1) * cs, j * cs + lo:j * cs + hi] = patch[:, lo:hi]
                    out[i * cs:(i + 1) * cs, j * cs + lo] *= 0.6
    save(name, grain(out, 5))


def fabric(name, base, var=18, weave=2):
    y, x = np.mgrid[0:N, 0:N]
    wv = ((np.sin(x * np.pi / weave) * np.sin(y * np.pi / weave)) + 1) / 2
    n = noise(scale=1.5, power=1.2)
    a = np.ones((N, N, 3)) * np.array(base, float)
    a += (wv[..., None] - 0.5) * var + (n[..., None] - 0.5) * var
    save(name, a)


def boucle(name, base):
    a = np.ones((N, N, 3)) * np.array(base, float)
    loops = noise(scale=0.12, power=0.6)
    a += (loops[..., None] - 0.5) * 70
    save(name, a)


def emboss(height, strength):
    """Light from the upper left on a seamless height map: 1.0 = flat."""
    gx = np.roll(height, -1, 1) - np.roll(height, 1, 1)
    gy = np.roll(height, -1, 0) - np.roll(height, 1, 0)
    return 1.0 - strength * (gx + gy)


def band(lo, hi, seed, stretch=(1.0, 1.0)):
    """Seamless noise with features between 1/hi and 1/lo of the image (cycles), in [0,1]."""
    rng = np.random.default_rng(seed)
    f = np.hypot(np.fft.fftfreq(N)[:, None] * N * stretch[1], np.fft.fftfreq(N)[None, :] * N * stretch[0])
    keep = np.exp(-((f - (lo + hi) / 2) / ((hi - lo) / 2)) ** 2)
    out = np.real(np.fft.ifft2(np.fft.fft2(rng.standard_normal((N, N))) * keep))
    return (out - out.min()) / (out.max() - out.min())


def neutral(name, shade):
    """Grey-white cloth, mean 205, so SketchUp can tint it to any colour (materials 'velvet #2F4F3F' ...)."""
    v = 205.0 * shade / shade.mean()
    save(name, np.repeat(v[..., None], 3, axis=2))


def soft_fabrics():
    y, x = np.mgrid[0:N, 0:N].astype(float)
    cloud = smooth_noise(3, seed=41) - 0.5
    # velvet: the pile lies in soft patches that catch the light
    neutral("cloth_velvet.png", 1 + 0.075 * (band(2, 6, 1, (1, 2.2)) - 0.5) * 2 + 0.05 * (band(60, 160, 2) - 0.5) + 0.04 * cloud)
    # boucle: raised loops with dark gaps between them
    loops = np.abs(band(26, 44, 3) - 0.5) * 2
    h = np.sqrt(np.clip(loops, 0, 1))
    neutral("cloth_boucle.png", np.clip((0.66 + 0.42 * h) * emboss(h, 0.9), 0.45, 1.35) + 0.05 * cloud)
    # linen: plain weave with thicker threads (slubs)
    n = 64
    warp, weft = np.sin(2 * np.pi * x * n / N), np.sin(2 * np.pi * y * n / N)
    over = np.where(((x * n / N).astype(int) + (y * n / N).astype(int)) % 2 == 0, np.abs(warp), np.abs(weft))
    slub = 0.5 * band(10, 60, 5, (8, 0.6)) + 0.5 * band(10, 60, 6, (0.6, 8))
    neutral("cloth_linen.png", 0.80 + 0.16 * over + 0.42 * (slub - 0.5) + 0.05 * cloud)
    # cotton / percale: almost plain, very soft creases
    neutral("cloth_cotton.png", 1 + 0.075 * (band(2, 5, 8) - 0.5) + 0.03 * (band(90, 200, 9) - 0.5))
    # leather: pebble grain and a worn, cloudy tone
    cells = band(34, 60, 11)
    g = np.clip(np.abs(cells - 0.5) * 5, 0, 1)
    neutral("cloth_leather.png", (0.84 + 0.16 * g) * emboss(g, 0.16) + 0.22 * (smooth_noise(4, seed=12) - 0.5))
    # chunky knit: rows of V stitches
    c, r = x * 16 / N, y * 22 / N
    v = np.abs((c % 1) - 0.5) * 2
    st = np.abs(((r + 0.5 * v) % 1) - 0.5) * 2
    neutral("cloth_knit.png", 0.62 + 0.46 * np.sqrt(np.clip(1 - st ** 2, 0, 1)) * (0.6 + 0.4 * np.sin(np.pi * np.clip(v, 0, 1)) ** 0.5) + 0.05 * cloud)


def rug(name, field, border, accent):
    """Soft wool with a faint lattice (seamless: 4 repeats across)."""
    y, x = np.mgrid[0:N, 0:N] / N
    lat = (np.abs(np.sin(2 * np.pi * 4 * (x + y))) < 0.05) | (np.abs(np.sin(2 * np.pi * 4 * (x - y))) < 0.05)
    a = np.ones((N, N, 3)) * np.array(field, float)
    a[lat] = a[lat] * 0.7 + np.array(accent, float) * 0.3
    a += (noise(scale=0.1, power=0.5)[..., None] - 0.5) * 26
    save(name, a)


def grass(name):
    a = colorize(noise(scale=3, power=1.4), (62, 98, 40), (122, 160, 72))
    blades = noise(scale=0.05, power=0.2)
    a += (blades[..., None] - 0.5) * np.array([30, 50, 20])
    save(name, a)


def gravel(name):
    a = np.ones((N, N, 3)) * 120.0
    cells = noise(scale=0.25, power=0.4)
    stones = noise(scale=0.35, power=0.5, seed=5)
    a = colorize(cells, (110, 104, 96), (196, 188, 176))
    a *= (0.75 + 0.35 * (stones > 0.45)[..., None])
    save(name, grain(a, 12))


def roof_tiles(name, c1, c2, cols=6, rows=6):
    a = np.zeros((N, N, 3))
    th = N / rows
    tw = N / cols
    y, x = np.mgrid[0:N, 0:N]
    for r in range(rows):
        ys = slice(int(r * th), int((r + 1) * th))
        local = (y[ys] - r * th) / th
        shift = (tw / 2) if r % 2 else 0
        across = ((x[ys] - shift) % tw) / tw
        shade = 0.65 + 0.35 * np.sin(np.pi * across)        # barrel curve
        shade *= 0.8 + 0.2 * local                          # overlap shadow
        col = colorize(noise((N, N), 2, 1.3, seed=r)[ys], c1, c2)
        a[ys] = col * shade[..., None]
    save(name, grain(a, 8))


def mosaic(name, cols_list):
    tiles(name, 16, 16, 3, cols_list, (230, 232, 230), bevel=False, varied=0.1)


def main():
    if "--fabrics" in sys.argv:  # only the tintable cloths
        return soft_fabrics()
    os.makedirs(OUT, exist_ok=True)
    print("writing textures to", os.path.abspath(OUT))
    concrete("concrete.png", (176, 174, 168), (132, 130, 124))
    concrete("concrete_smooth.png", (192, 190, 184), (160, 158, 152), holes=True)
    save("soil.png", grain(colorize(noise(scale=1.0, power=1.0), (92, 70, 50), (146, 116, 86)), 25))
    gravel("gravel.png")
    tiles("block.png", 2, 2, 6, [(150, 148, 142), (142, 140, 134), (158, 156, 150)], (120, 118, 112), bond=0.5)
    tiles("brick.png", 4, 8, 5, [(156, 74, 52), (140, 64, 46), (168, 86, 60), (128, 58, 42)], (196, 190, 178), bond=0.5)
    tiles("brick_yellow.png", 4, 8, 5, [(204, 172, 120), (190, 158, 108), (214, 184, 132)], (222, 214, 196), bond=0.5)
    tiles("limestone.png", 2, 2, 4, [(216, 200, 170), (206, 190, 160), (224, 210, 182)], (196, 186, 166), bond=0.5, varied=0.03)
    tiles("travertine.png", 2, 2, 3, [(226, 210, 182), (218, 202, 174)], (204, 192, 170), bond=0.5, varied=0.02)
    speckle("rubble.png", (160, 146, 124), [(120, 108, 92), (190, 176, 154)], density=0.4, size_px=6)
    save("plaster.png", grain(colorize(noise(scale=2, power=1.2), (226, 224, 218), (246, 244, 238)), 6))
    marble("marble_white.png", (238, 238, 236), (150, 150, 156), 0.55)
    marble("marble_black.png", (30, 30, 32), (210, 206, 196), 0.75)
    marble("marble_beige.png", (228, 212, 188), (176, 150, 116), 0.45)
    speckle("granite.png", (52, 52, 54), [(20, 20, 22), (110, 110, 114), (150, 150, 150)], density=0.5, size_px=4)
    speckle("quartz.png", (242, 241, 238), [(214, 212, 208), (200, 198, 194)], density=0.12)
    tiles("tile_600.png", 2, 2, 3, [(216, 210, 200), (212, 206, 196)], (196, 190, 180), varied=0.01)
    tiles("tile_600_grey.png", 2, 2, 3, [(150, 148, 144), (146, 144, 140)], (120, 118, 114), varied=0.01)
    tiles("tile_300x600.png", 1, 2, 3, [(242, 242, 240)], (214, 214, 212), varied=0.01)
    mosaic("mosaic.png", [(64, 130, 168), (54, 116, 154), (84, 150, 186), (44, 100, 140)])
    speckle("terrazzo.png", (220, 214, 204), [(160, 150, 140), (98, 96, 94), (196, 160, 130), (236, 232, 226)], density=0.35, size_px=5)
    wood("oak.png", (204, 168, 122), (150, 110, 72))
    wood("oak_light.png", (226, 200, 162), (184, 150, 110))
    wood("walnut.png", (124, 86, 58), (72, 46, 30))
    wood("oak_floor.png", (204, 166, 120), (146, 106, 70), planks=2, w=1024, h=344, rows=4)
    basketweave("basketweave.png", (196, 154, 108), (140, 100, 64))
    fabric("linen.png", (214, 204, 186))
    boucle("boucle.png", (236, 230, 218))
    rug("rug.png", (196, 182, 160), (120, 92, 70), (150, 120, 92))
    roof_tiles("roof_tile.png", (184, 96, 62), (150, 74, 48))
    roof_tiles("roof_tile_grey.png", (110, 112, 116), (84, 86, 90))
    grass("grass.png")
    concrete("asphalt.png", (72, 72, 74), (44, 44, 46))
    tiles("paver.png", 6, 12, 4, [(180, 172, 160), (168, 160, 148), (188, 180, 168)], (150, 142, 130), bond=0.5)
    print("done")


if __name__ == "__main__":
    sys.exit(main())
