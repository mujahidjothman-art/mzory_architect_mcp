"""Render Design DNA analyses (JSON) as English Markdown reports.

    python scripts/render_analysis.py                     # every analysis/*/*.json
    python scripts/render_analysis.py analysis/kitchens   # one project
    python scripts/render_analysis.py path/to/one.json
"""
import os
import sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
sys.path.insert(0, os.path.join(ROOT, "mcp_server"))
from design_dna import report  # noqa: E402

if __name__ == "__main__":
    print(len(report.render_all(sys.argv[1:], ROOT)), "reports written")
