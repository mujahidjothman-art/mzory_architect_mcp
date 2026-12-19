"""Tests for mcp_server/qc.py (furniture vs doors, furniture vs furniture)."""
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "..", "mcp_server"))
import qc  # noqa: E402


def item(name, x0, y0, x1, y1, z0=0, z1=800, id_=1):
    return {"id": id_, "name": name, "bounds_mm": {"min": [x0, y0, z0], "max": [x1, y1, z1]}}


def door(x0, y0, x1, y1, z0=0):
    return {"id": 99, "name": "Door D1 900x2100", "bounds_mm": {"min": [x0, y0, z0], "max": [x1, y1, z0 + 2100]}}


def test_overlap():
    assert qc.overlap([0, 0, 10, 10], [5, 5, 20, 20]) == (5, 5)
    assert qc.overlap([0, 0, 10, 10], [20, 0, 30, 10])[0] < 0


def test_model_door_zones_both_sides_conservative():
    # 900 mm door in a wall along x (box 900 wide, 150 deep): zones 900 deep on both sides
    zones = qc.zones_from_model_doors([door(1000, 0, 1900, 150)])
    assert len(zones) == 2
    assert zones[0]["box"] == [1000, -900, 1900, 0]
    assert zones[1]["box"] == [1000, 150, 1900, 1050]


def test_double_door_uses_half_width_but_at_least_approach():
    zones = qc.zones_from_model_doors([door(0, 0, 1600, 200)], approach=600)
    assert zones[1]["box"][3] - zones[1]["box"][1] == 800  # leaf 800 > approach 600


def test_sofa_in_front_of_door_is_reported():
    zones = qc.zones_from_model_doors([door(1000, 0, 1900, 150)])
    issues = qc.check([item("Sofa 3_seat", 800, 200, 3100, 1150)], zones)
    assert any(i["type"] == "door_door" for i in issues)
    assert "Sofa" in issues[0]["message"]


def test_furniture_clear_of_door_passes():
    zones = qc.zones_from_model_doors([door(1000, 0, 1900, 150)])
    assert qc.check([item("Bed", 2500, 200, 4300, 2300)], zones) == []


def test_other_level_is_ignored():
    zones = qc.zones_from_model_doors([door(1000, 0, 1900, 150, z0=3600)])
    assert qc.check([item("Sofa", 800, 200, 3100, 1150)], zones) == []


def test_rugs_are_ignored_and_overlaps_found():
    rug = item("Rug", 0, 0, 3000, 2000, z1=12, id_=2)
    a = item("Wardrobe", 0, 0, 600, 1500, z1=2400, id_=3)
    b = item("Bed", 400, 1000, 2400, 3000, z1=1100, id_=4)
    issues = qc.check([rug, a, b], [])
    assert len(issues) == 1 and issues[0]["type"] == "furniture_overlap"
    assert {issues[0]["item"], issues[0]["other"]} == {"Wardrobe", "Bed"}


def test_plan_zones_exact_swing_and_approach():
    plan = {"floors": {"GF": {
        "door_swings": [{"hinge": [1000, 150], "leaf": 900, "box": [1000, 150, 1900, 1050]}],
        "walls": [{"kind": "int", "dir": "h", "c": 75, "t": 150, "a": 0, "b": 4000,
                   "openings": [{"type": "door", "from": 1000, "to": 1900}]}],
        "rooms": []}}}
    zones = qc.zones_from_plan(plan, origin=(0, 0), levels={"GF": 0})
    kinds = sorted(z["kind"] for z in zones)
    assert kinds == ["approach", "swing"]
    appr = [z for z in zones if z["kind"] == "approach"][0]["box"]
    assert appr == [1000, -600, 1900, 750]
    # a chair on the non-swing side, beyond 600 mm, is fine
    assert qc.check([item("Chair", 1000, -1500, 1600, -800)], zones) == []
    # a chair inside the swing is not
    assert qc.check([item("Chair", 1200, 400, 1700, 900)], zones)


def test_run_uses_scan(monkeypatch):
    calls = []

    def fake(cmd, params=None):
        calls.append(cmd)
        return {"doors": [door(1000, 0, 1900, 150)], "furniture": [item("Sofa", 800, 200, 3100, 1150)]}

    res = qc.run({}, fake)
    assert calls == ["qc_scan"] and not res["ok"] and res["door_source"] == "model"


def test_floating_pieces_are_named_with_their_gap():
    scan = {"doors": [], "furniture": [], "floating": [{"id": 5, "name": "Chandelier 950x950x850", "side": "ceiling", "gap_mm": 290.0},
                                                       {"id": 6, "name": "Mirror", "side": None, "gap_mm": None}]}
    r = qc.run({}, lambda cmd, params=None: scan)
    assert not r["ok"] and [i["type"] for i in r["issues"]] == ["floating", "floating"]
    assert "السقف على بُعد 290 مم" in r["issues"][0]["message"] and "لا يوجد أي سند" in r["issues"][1]["message"]
    assert qc.run({}, lambda cmd, params=None: {"doors": [], "furniture": []})["ok"], "an older extension sends no floating list"
