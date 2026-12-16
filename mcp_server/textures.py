"""Procedural, tileable material textures for SketchUp 2022 (standard library only).

SketchUp 2022 has no PBR materials, so realism comes from good colour textures at the right real-world
scale. This module paints seamless PNG textures - wood, marble, fabric, boucle, plaster, concrete,
terrazzo, travertine, leather - from one or two colours, and returns the size in millimetres the
image should cover so the material can be defined with define_material(texture_path, tile_mm).

    python textures.py wood "#8A6A4A" out.png        # quick manual test
"""
from __future__ import annotations

import math
import os
import random
import struct
import zlib

# kind -> (default base, default second colour, real-world tile size [w, h] mm, description)
KINDS = {
    "wood": ("#9A7656", "#6E4F36", [1200, 600], "oak/walnut plank grain, boards along the width"),
    "marble": ("#EEEAE3", "#8E8A86", [1200, 1200], "white marble with soft veins"),
    "travertine": ("#D7C6AA", "#B9A584", [600, 600], "travertine with horizontal bands and pores"),
    "terrazzo": ("#E6E1D8", "#7D746A", [600, 600], "terrazzo with stone chips"),
    "concrete": ("#A9A49C", "#8C877F", [1000, 1000], "fair-face concrete with pores"),
    "plaster": ("#EDE8DF", "#D9D2C6", [1500, 1500], "limewash / tadelakt plaster mottling"),
    "fabric": ("#C9BCA8", "#A89A85", [150, 150], "linen-like plain weave"),
    "boucle": ("#EDE6DA", "#CFC6B6", [120, 120], "boucle loops"),
    "leather": ("#8A5A3C", "#5E3B26", [300, 300], "grained leather"),
}


def hex_rgb(h: str) -> tuple[int, int, int]:
    h = h.strip().lstrip("#")
    if len(h) == 3:
        h = "".join(c * 2 for c in h)
    if len(h) != 6:
        raise ValueError("colour must be #RRGGBB, got %r" % h)
    return int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16)


class Noise:
    """Periodic value noise: tileable over `period` cells."""

    def __init__(self, period: int, seed: int):
        rnd = random.Random(seed)
        self.p = period
        self.g = [[rnd.random() for _ in range(period)] for _ in range(period)]

    def __call__(self, x: float, y: float) -> float:
        p = self.p
        xi, yi = int(math.floor(x)), int(math.floor(y))
        fx, fy = x - xi, y - yi
        fx = fx * fx * (3 - 2 * fx)
        fy = fy * fy * (3 - 2 * fy)
        x0, y0 = xi % p, yi % p
        x1, y1 = (x0 + 1) % p, (y0 + 1) % p
        g = self.g
        a = g[y0][x0] + (g[y0][x1] - g[y0][x0]) * fx
        b = g[y1][x0] + (g[y1][x1] - g[y1][x0]) * fx
        return a + (b - a) * fy


def fbm(noises: list[Noise], u: float, v: float) -> float:
    """Fractal noise 0..1 from octaves; u, v in 0..1 (one tile)."""
    total, amp, norm = 0.0, 1.0, 0.0
    for n in noises:
        total += amp * n(u * n.p, v * n.p)
        norm += amp
        amp *= 0.5
    return total / norm


def write_png(path: str, w: int, h: int, rows: list[bytes]) -> None:
    raw = b"".join(b"\x00" + r for r in rows)

    def chunk(tag: bytes, data: bytes) -> bytes:
        return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)

    png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0))
    png += chunk(b"IDAT", zlib.compress(raw, 6)) + chunk(b"IEND", b"")
    with open(path, "wb") as f:
        f.write(png)


def mix(a, b, t):
    t = 0.0 if t < 0 else (1.0 if t > 1 else t)
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))


def shade(c, k):
    return tuple(max(0, min(255, int(v * k))) for v in c)


def make_texture(kind: str, path: str, base: str | None = None, second: str | None = None,
                 size: int = 512, seed: int = 7) -> dict:
    if kind not in KINDS:
        raise ValueError("kind must be one of %s" % ", ".join(sorted(KINDS)))
    d_base, d_second, tile_mm, desc = KINDS[kind]
    c1 = hex_rgb(base or d_base)
    c2 = hex_rgb(second or d_second)
    size = max(64, min(int(size), 2048))
    rnd = random.Random(seed)
    oct_ = [Noise(p, seed + i) for i, p in enumerate((4, 8, 16, 32))]
    fine = [Noise(p, seed + 50 + i) for i, p in enumerate((32, 64))]
    chips = []
    if kind == "terrazzo":
        for _ in range(int(size * size / 900)):
            chips.append((rnd.random(), rnd.random(), rnd.uniform(0.004, 0.018), rnd.random()))
    boards = 4 if kind == "wood" else 1
    rows = []
    for j in range(size):
        v = j / size
        row = bytearray()
        board = int(v * boards)
        bshift = (board * 0.37) % 1.0
        btone = 0.92 + 0.16 * ((board * 0.61) % 1.0)
        for i in range(size):
            u = i / size
            n = fbm(oct_, u, v)
            f = fbm(fine, u, v)
            if kind == "wood":
                lv = (v * boards) % 1.0
                # grain runs along the board (u): stretched noise across, long streaks along
                warp = fbm(oct_, (u + bshift) % 1.0, v * 0.25)
                streak = fbm(fine, (u * 0.08 + bshift) % 1.0, v)
                lines = math.sin((lv * 11 + warp * 6.0 + streak * 3.0) * math.pi * 2)
                t = 0.45 + 0.12 * lines + 0.75 * (streak - 0.5) + 0.25 * (n - 0.5)
                c = shade(mix(c1, c2, t), btone)
                if lv < 0.008 or lv > 0.992:  # board joint
                    c = shade(c, 0.55)
            elif kind == "marble":
                # classic turbulence marble: veins where a warped sine crosses zero
                turb = fbm(oct_, u, v)
                main = 1 - abs(math.sin((u * 2 + v * 1 + turb * 0.9) * math.pi * 2))
                minor = 1 - abs(math.sin((u * 1 - v * 3 + fbm(fine, v, u) * 1.4) * math.pi * 2))
                cloud = fbm(oct_, (u * 3) % 1.0, (v * 3) % 1.0)
                inten = 0.35 + 0.9 * fbm(oct_, (u + 0.5) % 1.0, (v + 0.3) % 1.0)  # veins fade in and out
                t = inten * (0.85 * main ** 40 + 0.22 * main ** 8) + 0.3 * minor ** 60 + 0.18 * (cloud - 0.5)
                c = mix(c1, c2, t)
            elif kind == "travertine":
                band = math.sin((v * 9 + n * 1.5) * math.pi * 2)
                t = 0.35 + 0.25 * band + 0.3 * (f - 0.5)
                c = mix(c1, c2, t)
                if f > 0.86:  # pores
                    c = shade(c, 0.78)
            elif kind == "terrazzo":
                c = mix(c1, c2, 0.1 * n)
            elif kind == "concrete":
                c = mix(c1, c2, 0.6 * n + 0.4 * (f - 0.2))
                if f > 0.9:
                    c = shade(c, 0.7)
            elif kind == "plaster":
                c = mix(c1, c2, (n - 0.3) * 1.2 + (f - 0.5) * 0.15)
            elif kind == "fabric":
                warp = 0.5 + 0.5 * math.sin(u * size * math.pi / 2)
                weft = 0.5 + 0.5 * math.sin(v * size * math.pi / 2)
                t = 0.45 * warp * weft + 0.25 * (f - 0.5) + 0.15 * (n - 0.5)
                c = mix(c1, c2, t)
            elif kind == "boucle":
                loops = abs(math.sin(u * 60 * math.pi + n * 8)) * abs(math.sin(v * 60 * math.pi + f * 8))
                c = shade(mix(c1, c2, 0.5 * (1 - loops) + 0.3 * (f - 0.5)), 0.92 + 0.12 * loops)
            else:  # leather
                cell = abs(math.sin(u * 90 + f * 6)) * abs(math.sin(v * 90 + n * 6))
                c = shade(mix(c1, c2, 0.4 * n + 0.2 * (1 - cell)), 0.9 + 0.12 * cell)
            row += bytes(c)
        rows.append(bytes(row))
    if chips:
        grid = [bytearray(r) for r in rows]
        palette = [c2, shade(c2, 1.3), mix(c1, (255, 255, 255), 0.5), shade(c2, 0.7)]
        for cx, cy, r, k in chips:
            col = palette[int(k * len(palette)) % len(palette)]
            rad = int(r * size) + 1
            for dy in range(-rad, rad + 1):
                for dx in range(-rad, rad + 1):
                    if dx * dx + dy * dy * 1.4 <= rad * rad:
                        x = (int(cx * size) + dx) % size
                        y = (int(cy * size) + dy) % size
                        grid[y][3 * x:3 * x + 3] = bytes(col)
        rows = [bytes(r) for r in grid]
    os.makedirs(os.path.dirname(os.path.abspath(path)), exist_ok=True)
    write_png(path, size, size, rows)
    return {"path": os.path.abspath(path), "kind": kind, "pixels": size, "tile_mm": tile_mm, "description": desc,
            "base": "#%02X%02X%02X" % c1, "second": "#%02X%02X%02X" % c2}


def default_dir() -> str:
    return os.environ.get("SKETCHUP_MCP_TEXTURES",
                          os.path.join(os.path.expanduser("~"), "Documents", "MzoryTextures"))


if __name__ == "__main__":  # pragma: no cover
    import sys
    k = sys.argv[1] if len(sys.argv) > 1 else "wood"
    col = sys.argv[2] if len(sys.argv) > 2 else None
    out = sys.argv[3] if len(sys.argv) > 3 else os.path.join(default_dir(), k + ".png")
    print(make_texture(k, out, col))
