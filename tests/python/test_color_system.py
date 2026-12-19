"""House colour system from the user's reference images: roles, families, the MCP tool."""
import json
import os
import sys

import pytest

ROOT = os.path.join(os.path.dirname(__file__), "..", "..")
sys.path.insert(0, os.path.join(ROOT, "mcp_server"))
pytest.importorskip("pydantic")
PIL = pytest.importorskip("PIL.Image")

from design_dna import color_system as cs  # noqa: E402
from design_dna import tools  # noqa: E402

# wall, sofa, wood floor, accent, dark - four kinds of interior
PALETTES = [("#EFE9DF", "#CBBBA5", "#6B4B33", "#B5653E", "#2B2B2B"), ("#F4F2EE", "#DAD6CF", "#A98B6B", "#1F3A5F", "#3A3A3A"),
            ("#EDE2CF", "#C9AE8A", "#5C3E2B", "#6E2233", "#B99A59"), ("#E9ECE6", "#A7ADA2", "#8A6A4E", "#2F5D50", "#30302F")]


def rgb(h, k=1.0):
    return tuple(int(int(h[i:i + 2], 16) * k) for i in (1, 3, 5))


def photo(path, pal, k):
    from PIL import ImageDraw
    im = PIL.new("RGB", (400, 300), rgb(pal[0], k))
    d = ImageDraw.Draw(im)
    d.rectangle([0, 210, 400, 300], fill=rgb(pal[2], k))   # floor
    d.rectangle([50, 140, 320, 235], fill=rgb(pal[1], k))  # sofa
    d.rectangle([110, 150, 175, 195], fill=rgb(pal[3], k))  # cushion
    d.rectangle([330, 40, 385, 130], fill=rgb(pal[4], k))  # dark frame
    im.save(path, quality=92)


@pytest.fixture
def refs(tmp_path):
    for i in range(12):
        photo(str(tmp_path / f"ref{i:02d}.jpg"), PALETTES[i % 4], 0.84 + 0.03 * (i % 3))
    return tmp_path


def test_lab_round_trip_and_lrv():
    for h in ("#EFE9DF", "#1F3A5F", "#B5653E", "#000000", "#FFFFFF"):
        assert cs.lab_to_hex(cs.hex_to_lab(h)) == h
    assert cs.lrv("#FFFFFF") == 100 and cs.lrv("#000000") == 0


def test_roles():
    role = lambda h: cs.role_of(cs.hex_to_lab(h))  # noqa: E731
    assert role("#EFE9DF") == "light"
    assert role("#6B4B33") == "wood"
    assert role("#1F3A5F") == "accent", "a navy cushion is an accent even though it is dark"
    assert role("#B5653E") == "accent"
    assert role("#2B2B2B") == "dark"
    assert role("#9A948C") == "mid"


def test_small_accents_survive_sampling(refs):
    p = cs.profile(str(refs / "ref01.jpg"))
    accents = [x["hex"] for x in p["swatches"] if x["role"] == "accent"]
    assert accents, "the 2.5 % navy cushion must not disappear"
    L, C, h = cs.lch(cs.hex_to_lab(accents[0]))
    assert 230 < h < 300


def test_images_group_into_families(refs):
    res = cs.build(str(refs), families=4)
    assert res["schema"] == cs.SCHEMA and res["images"] == 12
    fams = res["families"]
    assert len(fams) == 4
    for f in fams:
        assert f["walls"] and len(f["upholstery"]) == 3 and f["accent"] and f["wood"]
        assert cs.lrv(f["walls"][0]) > cs.lrv(f["upholstery"][0]), "the sofa must not vanish into the wall"
        assert f["metal"] in ("brass_brushed", "steel_black", "bronze_antique")
    pure = sum(1 for f in fams if len({int(i[3:]) % 4 for i in f["images"]}) == 1)
    assert pure >= 3
    hues = sorted(round(cs.lch(cs.hex_to_lab(f["accent"][0]))[2]) for f in fams)
    assert hues[-1] - hues[0] > 90, "the families keep their different accents"


def test_the_tool_saves_and_applies(refs):
    calls = []

    def call(cmd, params):
        calls.append((cmd, params))
        return {"data": {"palette": {"id": params["params"]["palette"]["families"][0]["id"]}}, "notes": []}

    res, failed = tools.handle("build_color_system", {"folder": str(refs), "families": 3, "apply": True}, call)
    assert not failed, res
    assert os.path.isfile(res["saved"]) and json.load(open(res["saved"], encoding="utf-8"))["images"] == 12
    assert calls[0][0] == "build" and calls[0][1]["builder"] == "house_palette"
    assert res["applied_family"] == res["families"][0]["id"]
    assert "عائلات لونية" in res["summary"]


def test_the_tool_refuses_a_missing_folder_in_arabic(tmp_path):
    res, failed = tools.handle("build_color_system", {"folder": str(tmp_path / "nope")}, lambda *a: None)
    assert failed and "المجلد غير موجود" in res
    with pytest.raises(ValueError):
        cs.build(str(tmp_path))
