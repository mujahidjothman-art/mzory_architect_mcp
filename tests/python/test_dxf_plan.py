"""Tests for mcp_server/dxf_plan.py: a small DXF is drawn with ezdxf, read back and turned into walls."""
import os
import sys

import pytest

ezdxf = pytest.importorskip("ezdxf")
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "..", "mcp_server"))
import dxf_plan  # noqa: E402


def make_plan(path):
    """A 6 x 4 m room in metres: 250 mm exterior walls; a 900 door with a swing arc in the south wall,
    a 1.2 m window in the north wall, a 150 mm partition at x = 3 m and a room label."""
    doc = ezdxf.new("R2010")
    doc.units = 6  # metres
    for name in ("A-WALL-EXT", "A-WALL-INT", "A-DOOR", "A-WIND", "A-TEXT"):
        doc.layers.add(name)
    m = doc.modelspace()

    def line(a, b, layer):
        m.add_line(a, b, dxfattribs={"layer": layer})

    # south wall y 0..0.25 with a door gap 1.0..1.9
    for y in (0.0, 0.25):
        line((0, y), (1.0, y), "A-WALL-EXT")
        line((1.9, y), (6.0, y), "A-WALL-EXT")
    m.add_arc((1.0, 0.25), 0.9, 0, 90, dxfattribs={"layer": "A-DOOR"})
    # north wall y 3.75..4.0 with a window gap 2.0..3.2
    for y in (3.75, 4.0):
        line((0, y), (2.0, y), "A-WALL-EXT")
        line((3.2, y), (6.0, y), "A-WALL-EXT")
    line((2.0, 3.875), (3.2, 3.875), "A-WIND")
    # west and east walls
    for x in (0.0, 0.25):
        line((x, 0), (x, 4.0), "A-WALL-EXT")
    for x in (5.75, 6.0):
        line((x, 0), (x, 4.0), "A-WALL-EXT")
    # partition x 2.925..3.075
    for x in (2.925, 3.075):
        line((x, 0.25), (x, 3.75), "A-WALL-INT")
    m.add_text("LIVING", dxfattribs={"layer": "A-TEXT", "insert": (1.2, 2.0)})
    doc.saveas(path)


def test_read_plan_walls_openings_swings(tmp_path):
    p = str(tmp_path / "room.dxf")
    make_plan(p)
    plan = dxf_plan.read_plan(p)
    assert plan["unit_mm"] == 1000.0
    fl = plan["floors"]["F0"]
    ext = [w for w in fl["walls"] if w["kind"] == "ext"]
    inn = [w for w in fl["walls"] if w["kind"] == "int"]
    assert len(ext) == 4 and len(inn) == 1
    assert all(abs(w["t"] - 250) < 1 for w in ext) and abs(inn[0]["t"] - 150) < 1
    south = [w for w in ext if w["dir"] == "h" and w["c"] < 1000][0]
    north = [w for w in ext if w["dir"] == "h" and w["c"] > 3000][0]
    assert south["openings"] == [{"type": "door", "from": 1000.0, "to": 1900.0}]
    assert north["openings"] == [{"type": "window", "from": 2000.0, "to": 3200.0}]
    assert fl["door_swings"][0]["box"] == [1000.0, 250.0, 1900.0, 1150.0]
    assert fl["rooms"][0]["text"] == "LIVING"


def test_wall_params_exterior_on_the_right(tmp_path):
    p = str(tmp_path / "room.dxf")
    make_plan(p)
    fl = dxf_plan.read_plan(p)["floors"]["F0"]
    params = dxf_plan.wall_params(fl, origin=(10000, 0), base_z=750, height=3000)
    south = [w for w in params if w["start"][1] == w["end"][1] and w["start"][1] < 1000][0]
    assert south["start"][0] < south["end"][0]          # runs +x: outside (-y) on the right
    door = south["openings"][0]
    assert door["type"] == "door" and door["width"] == 900 and door["offset"] == 1000 - 0
    north = [w for w in params if w["start"][1] == w["end"][1] and w["start"][1] > 3000][0]
    assert north["start"][0] > north["end"][0]          # runs -x: outside (+y) on the right
    win = north["openings"][0]
    assert win["sill"] == 600 and win["arched"] is True  # 1.2 m <= 1.6 m


def test_import_plan_writes_json_and_builds(tmp_path):
    p = str(tmp_path / "room.dxf")
    make_plan(p)
    calls = []
    res = dxf_plan.import_plan({"path": p, "build": True, "levels": {"F0": 0}},
                               lambda c, prm=None: calls.append((c, prm)) or {"ok": True})
    assert os.path.isfile(res["plan_json"])
    assert res["built_walls"] == 5 and res["errors"] == []
    assert all(c == "build" and prm["builder"] == "wall" for c, prm in calls)


def test_missing_file_message_is_arabic():
    with pytest.raises(dxf_plan.PlanError) as e:
        dxf_plan.read_plan("no_such_file.dxf")
    assert "غير موجود" in str(e.value)
