"""Rebuild analysis/<project>/design_dna.json and styles/<style_key>.json from the analyses.

    python scripts/build_design_dna.py
"""
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "mcp_server"))
from design_dna import library  # noqa: E402

if __name__ == "__main__":
    dna, styles = library.build_all()
    print(len(dna), "project files,", len(styles), "style files")
