"""Tests for mcp_server/design_dna: every stored analysis validates, and each rule rejects bad data in Arabic."""
import copy
import glob
import json
import os
import sys

import pytest

pytest.importorskip("pydantic")
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
sys.path.insert(0, os.path.join(ROOT, "mcp_server"))
from design_dna import validate, validate_file  # noqa: E402
from design_dna.models import _self_intersects  # noqa: E402

ANALYSES = sorted(p for p in glob.glob(os.path.join(ROOT, "analysis", "*", "*.json")) if "design_dna" not in p)
TEMPLATE = os.path.join(ROOT, "analysis", "living_rooms", "l07_majlis_wave_wall_chandelier.json")


def template():
    with open(TEMPLATE, encoding="utf-8") as fh:
        return json.load(fh)


def errors(data, kind="analysis"):
    r = validate(data, kind)
    assert not r["ok"], "should have been rejected"
    return " | ".join(f"{e['path']}: {e['message']}" for e in r["errors"])


@pytest.mark.parametrize("path", ANALYSES, ids=lambda p: os.path.basename(p))
def test_every_stored_analysis_is_valid(path):
    r = validate_file(path)
    assert r["ok"], r["errors"][:5]


def test_project_dna_and_styles_are_valid():
    files = glob.glob(os.path.join(ROOT, "analysis", "*", "design_dna.json")) + glob.glob(os.path.join(ROOT, "styles", "*.json"))
    assert files
    for p in files:
        assert validate_file(p)["ok"], p


def test_assumed_value_without_source_is_rejected_in_arabic():
    d = template()
    d["room"]["room_length_mm"].pop("source")
    msg = errors(d)
    assert "room.room_length_mm" in msg and "[افتراض] بلا مرجع" in msg


def test_visible_value_without_evidence_is_rejected():
    d = template()
    d["style"]["why_it_works"][0].pop("evidence")
    assert "بلا دليل" in errors(d)


def test_visible_with_very_low_confidence_is_rejected():
    d = template()
    d["style"]["why_it_works"][0]["confidence"] = 0.1
    assert "أقل من 30%" in errors(d)


def test_confidence_out_of_range_and_bad_tag():
    d = template()
    d["style"]["name"]["confidence"] = 1.5
    d["style"]["concept"]["tag"] = "guess"
    msg = errors(d)
    assert "style.name.confidence" in msg and "الحد الأعلى" in msg
    assert "style.concept.tag" in msg and "قيمة غير مسموحة" in msg


def test_palette_rules():
    d = template()
    d["palette"][0]["hex_material"] = "D8D0C6"
    assert "#RRGGBB" in errors(d)
    d = template()
    for p in d["palette"]:
        p["role"] = "secondary"
    assert "لون أساسي" in errors(d)
    d = template()
    d["palette"][0]["share_pct"] = 20
    assert "مجموع نسب الألوان" in errors(d)


def test_profiles_must_be_clean_closed_sections():
    d = template()
    d["profiles"][0]["points"] = [[0, 0], [10, 10], [10, 0], [0, 10]]
    assert "يقطع نفسه" in errors(d)
    d = template()
    d["profiles"][0]["points"] = [[0, 0], [5, 0], [10, 0]]
    assert "مساحته صفر" in errors(d)


def test_intersection_check_cases():
    assert _self_intersects([(0, 0), (90, 0), (76.8, 0), (76.8, 3.6), (82.8, 3.6), (82.8, 0), (90, 0), (90, 50), (0, 70)])  # spur
    assert not _self_intersects([(0, 0), (10, 0), (10, 10), (0, 10)])
    assert not _self_intersects([(0, 0), (4, 0), (4, 2), (6, 2), (6, 0), (10, 0), (10, 10), (0, 10)])  # groove


def test_unknown_field_and_missing_axis():
    d = template()
    d["colour"] = "red"
    assert "حقل غير معروف" in errors(d)
    d = template()
    del d["style"]
    assert "حقل مطلوب غير موجود" in errors(d)


def test_kitchen_needs_lighting_and_empty_analysis_is_rejected():
    d = template()
    d["kitchen"] = {"layout": {"value": "L", "tag": "visible", "confidence": 0.8, "evidence": "two runs"}}
    d["lighting"] = None
    assert "الإنارة" in errors(d)
    d = template()
    for k in ("facade", "layout", "lighting", "kitchen"):
        d[k] = None
    assert "التحليل فارغ" in errors(d)


def test_lumen_method_must_reach_the_target():
    d = copy.deepcopy(json.load(open(os.path.join(ROOT, "analysis", "kitchens", "k01_u_beige_glass_cabinets.json"), encoding="utf-8")))
    d["lighting"]["lumen_method"]["fixtures"] = 3
    assert "طريقة اللومن غير متسقة" in errors(d)


def test_ornament_presets_have_no_spurs():
    from ornament import profiles
    for name in profiles.PRESETS:
        pts = profiles.preset(name, module_mm=200)
        assert not _self_intersects(pts), name
