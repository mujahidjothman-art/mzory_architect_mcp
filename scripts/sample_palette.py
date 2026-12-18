"""Sample the dominant colours of reference images (needs Pillow) and print them as JSON.

    python scripts/sample_palette.py design_refs/kitchens            # every image of a project
    python scripts/sample_palette.py design_refs/kitchens/k01_*.jpg  # some images
"""
import glob
import json
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "mcp_server"))
from design_dna.palette import sample  # noqa: E402


def main(args):
    files = []
    for a in args:
        if os.path.isdir(a):
            files += sorted(glob.glob(os.path.join(a, "*.jpg")) + glob.glob(os.path.join(a, "*.png")))
        else:
            files += sorted(glob.glob(a))
    json.dump({os.path.splitext(os.path.basename(f))[0]: sample(f) for f in files}, sys.stdout, ensure_ascii=False)
    sys.stdout.write("\n")


if __name__ == "__main__":
    main(sys.argv[1:] or ["design_refs"])
