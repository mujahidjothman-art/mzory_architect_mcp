"""Build the house colour system from your own reference images (needs Pillow).

    python scripts/build_color_system.py design_refs/house_palette            # all images in the folder
    python scripts/build_color_system.py design_refs/house_palette --families 5 --out design_refs/house_palette/color_system.json

Prints a short summary and writes the JSON that the SketchUp builder `house_palette` takes as its "palette".
"""
import argparse
import json
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "mcp_server"))
from design_dna.color_system import build  # noqa: E402


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("sources", nargs="*", default=["design_refs/house_palette"], help="folders or image globs")
    ap.add_argument("--families", type=int, default=None, help="number of colour families (default: images / 7, 2-6)")
    ap.add_argument("--out", default=None, help="JSON file (default: color_system.json in the first folder)")
    a = ap.parse_args(argv)
    res = build(a.sources, a.families)
    out = a.out or os.path.join(a.sources[0] if os.path.isdir(a.sources[0]) else ".", "color_system.json")
    with open(out, "w", encoding="utf-8") as f:
        json.dump(res, f, ensure_ascii=False, indent=1)
    print(f"{res['images']} images -> {len(res['families'])} families -> {out}")
    for fam in res["families"]:
        print(f"  {fam['id']}: {fam['name']} ({len(fam['images'])} images)")
        for k in ("walls", "upholstery", "wood", "accent", "deep"):
            print(f"    {k:<11}" + " ".join(fam[k]))


if __name__ == "__main__":
    main()
