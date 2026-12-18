"""Colours: sampling them from a reference image, and turning a palette into SketchUp materials.

Sampling (needs Pillow) gives [visible] values: the average colour of real pixels, so they include the
render's light and are darker / warmer than the material in daylight. Materials are therefore made from
`hex_material`, the probable daylight colour, and only fall back to the sampled one.
Command line: python scripts/sample_palette.py design_refs/kitchens
"""
from __future__ import annotations

import re

ROLE_ORDER = {"primary": 0, "secondary": 1, "accent": 2}

# words in a palette entry's material text -> texture kind of mcp_server/textures.py
TEXTURE_WORDS = [
    ("boucle", ("boucle", "bouclé")), ("leather", ("leather",)), ("travertine", ("travertine",)),
    ("terrazzo", ("terrazzo",)), ("marble", ("marble", "calacatta", "pietra", "marquina", "onyx")),
    ("concrete", ("concrete", "micro-cement", "microcement")),
    ("wood", ("walnut", "oak", "wood", "timber", "cedar", "veneer", "ipe")),
    ("fabric", ("fabric", "linen", "velvet", "wool", "viscose", "jacquard", "curtain", "upholster")),
    ("plaster", ("plaster", "tadelakt", "limewash")),
]


def texture_kinds(text):
    """Texture kinds named in a material text, e.g. 'matt emulsion / bouclé / wool rug' -> [boucle, fabric]."""
    t = (text or "").lower()
    return [k for k, words in TEXTURE_WORDS if any(w in t for w in words)]


def slug(text, limit=40):
    s = re.sub(r"[^A-Za-z0-9]+", " ", text or "").strip()
    return s[:limit].strip() or "colour"


def shade(hex_colour, factor):
    rgb = [int(hex_colour[i:i + 2], 16) for i in (1, 3, 5)]
    return "#" + "".join("%02X" % max(0, min(255, round(c * factor))) for c in rgb)


def sample(path, colors=8, width=240):
    from PIL import Image  # optional dependency
    im = Image.open(path).convert("RGB")
    w, h = im.size
    q = im.resize((width, max(1, int(width * h / w)))).quantize(colors=colors, method=Image.Quantize.MEDIANCUT)
    pal = q.getpalette()
    counts = sorted(q.getcolors(), reverse=True)
    total = sum(c for c, _ in counts)
    out = []
    for c, i in counts:
        r, g, b = pal[i * 3:i * 3 + 3]
        out.append({"hex": "#%02X%02X%02X" % (r, g, b), "share_pct": round(100 * c / total, 1),
                    "luminance": round(0.2126 * r + 0.7152 * g + 0.0722 * b)})
    return {"size_px": [w, h], "colours": out}
