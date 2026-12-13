#!/usr/bin/env python3
"""Package the SketchUp extension as an .rbz file.

    python scripts/build_rbz.py            ->  dist/mzory_architect_mcp.rbz

An .rbz is a zip whose root holds the loader (mzory_architect_mcp.rb) and the
support folder (mzory_architect_mcp/). Install it in SketchUp 2022 with
Extensions > Extension Manager > Install Extension.
"""
import os
import sys
import zipfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
EXT = os.path.join(ROOT, "extension")
OUT_DIR = os.path.join(ROOT, "dist")
OUT = os.path.join(OUT_DIR, "mzory_architect_mcp.rbz")


def main() -> int:
    loader = os.path.join(EXT, "mzory_architect_mcp.rb")
    folder = os.path.join(EXT, "mzory_architect_mcp")
    if not (os.path.isfile(loader) and os.path.isdir(folder)):
        print("extension/ folder not found next to scripts/", file=sys.stderr)
        return 1
    os.makedirs(OUT_DIR, exist_ok=True)
    count = 0
    with zipfile.ZipFile(OUT, "w", zipfile.ZIP_DEFLATED) as z:
        z.write(loader, "mzory_architect_mcp.rb")
        count += 1
        for base, dirs, files in os.walk(folder):
            dirs[:] = [d for d in dirs if not d.startswith(".") and d != "__pycache__"]
            for name in sorted(files):
                if name.startswith(".") or name.endswith((".pyc", ".skb")):
                    continue
                full = os.path.join(base, name)
                arc = os.path.relpath(full, EXT).replace(os.sep, "/")
                z.write(full, arc)
                count += 1
    size = os.path.getsize(OUT) / 1e6
    print(f"Wrote {OUT} ({count} files, {size:.1f} MB)")
    print("SketchUp 2022: Extensions > Extension Manager > Install Extension > choose this .rbz")
    return 0


if __name__ == "__main__":
    sys.exit(main())
