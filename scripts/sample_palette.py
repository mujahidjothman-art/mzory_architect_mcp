"""Sample the dominant colours of reference images (median-cut on a reduced copy).

    python scripts/sample_palette.py design_refs/kitchens            # every image of a project
    python scripts/sample_palette.py design_refs/kitchens/k01_*.jpg  # some images

Prints, per image, up to 8 colours with their share of the pixels. These are [visible] values:
the average colour of real pixels, so they include the render's light (usually warm 2700-3000 K)
and are darker / warmer than the material in daylight. Needs Pillow.
"""
import glob
import json
import os
import sys

from PIL import Image


def palette(path, colors=8, width=240):
    im = Image.open(path).convert("RGB")
    w, h = im.size
    small = im.resize((width, max(1, int(width * h / w))))
    q = small.quantize(colors=colors, method=Image.Quantize.MEDIANCUT)
    pal = q.getpalette()
    counts = sorted(q.getcolors(), reverse=True)
    total = sum(c for c, _ in counts)
    out = []
    for c, i in counts:
        r, g, b = pal[i * 3:i * 3 + 3]
        lum = round(0.2126 * r + 0.7152 * g + 0.0722 * b)
        out.append({"hex": "#%02X%02X%02X" % (r, g, b), "share_pct": round(100 * c / total, 1), "luminance": lum})
    return {"size_px": [w, h], "colours": out}


def main(args):
    files = []
    for a in args:
        if os.path.isdir(a):
            files += sorted(glob.glob(os.path.join(a, "*.jpg")) + glob.glob(os.path.join(a, "*.png")))
        else:
            files += sorted(glob.glob(a))
    result = {os.path.splitext(os.path.basename(f))[0]: palette(f) for f in files}
    json.dump(result, sys.stdout, ensure_ascii=False, indent=None)
    sys.stdout.write("\n")


if __name__ == "__main__":
    main(sys.argv[1:] or ["design_refs"])
