"""Tests for mcp_server/textures.py (run: python -I tests/python/test_textures.py)."""
import os
import struct
import sys
import tempfile
import zlib

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "..", "mcp_server"))
import textures  # noqa: E402


def read_png(path):
    data = open(path, "rb").read()
    assert data[:8] == b"\x89PNG\r\n\x1a\n", "not a PNG"
    w, h = struct.unpack(">II", data[16:24])
    pos, idat = 8, b""
    while pos < len(data):
        n = struct.unpack(">I", data[pos:pos + 4])[0]
        tag = data[pos + 4:pos + 8]
        if tag == b"IDAT":
            idat += data[pos + 8:pos + 8 + n]
        pos += 12 + n
    raw = zlib.decompress(idat)
    rows = [raw[1 + r * (3 * w + 1): (r + 1) * (3 * w + 1)] for r in range(h)]
    return w, h, rows


def test_all_kinds_seamless():
    tmp = tempfile.mkdtemp()
    for kind in textures.KINDS:
        info = textures.make_texture(kind, os.path.join(tmp, kind + ".png"), size=128, seed=3)
        w, h, rows = read_png(info["path"])
        assert (w, h) == (128, 128), kind
        assert len(info["tile_mm"]) == 2 and info["tile_mm"][0] > 0
        # seamless: the noise wraps, so the left and right columns stay close in colour (not exact for joints/chips)
        if kind not in ("terrazzo", "wood"):
            diff = sum(abs(rows[y][0] - rows[y][3 * (w - 1)]) for y in range(h)) / h
            assert diff < 40, (kind, diff)


def test_colours_and_errors():
    tmp = tempfile.mkdtemp()
    info = textures.make_texture("plaster", os.path.join(tmp, "p.png"), base="#EDE8DF", size=64)
    assert info["base"] == "#EDE8DF"
    w, h, rows = read_png(info["path"])
    avg = sum(rows[32][0:3]) / 3
    assert 200 < avg < 245, avg
    for bad in (("stone", None), ("wood", "#12")):
        try:
            textures.make_texture(bad[0], os.path.join(tmp, "x.png"), base=bad[1], size=64)
        except ValueError:
            continue
        raise AssertionError("expected ValueError for %r" % (bad,))


if __name__ == "__main__":
    test_all_kinds_seamless()
    test_colours_and_errors()
    print("OK")
