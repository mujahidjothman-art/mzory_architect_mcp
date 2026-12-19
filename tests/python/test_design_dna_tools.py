"""Tests of the eleven Design DNA MCP tools (mcp_server/design_dna/tools.py) without SketchUp.

SketchUp is replaced by `FakeSketchUp`, which records every command; the library is a copy in a temporary
folder, so the repository's own analyses are never changed.
"""
import json
import os
import re
import shutil
import sys

import pytest

pytest.importorskip("pydantic")
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
sys.path.insert(0, os.path.join(ROOT, "mcp_server"))
import sketchup_mcp_server as server  # noqa: E402
from design_dna import kitchen, layout, library, lighting, tool_defs, tools  # noqa: E402
from design_dna.palette import texture_kinds  # noqa: E402

RUBY = os.path.join(ROOT, "extension", "mzory_architect_mcp", "standards")
ARABIC = re.compile(r"[\u0600-\u06FF]")


class FakeSketchUp:
    def __init__(self, scan=None):
        self.calls, self.scan, self.n = [], scan or {}, 0

    def __call__(self, command, params=None):
        self.calls.append((command, params))
        if command == "qc_scan":
            return self.scan
        if command == "define_material":
            return {"material": params["name"]}
        self.n += 1
        return {"created": [{"id": self.n}], "notes": [], "warnings": []}

    def builds(self):
        return [p for c, p in self.calls if c == "build"]


@pytest.fixture
def su():
    return FakeSketchUp()


@pytest.fixture
def lib(tmp_path, monkeypatch):
    for d in ("analysis", "styles"):
        shutil.copytree(os.path.join(ROOT, d), tmp_path / d)
    monkeypatch.setenv("SKETCHUP_MCP_DNA_ROOT", str(tmp_path))
    return tmp_path


def ok(name, args, call=None):
    res, failed = tools.handle(name, args, call or FakeSketchUp())
    assert not failed, res
    return res


def refused(name, args, call=None):
    call = call or FakeSketchUp()
    res, failed = tools.handle(name, args, call)
    assert failed and isinstance(res, str) and ARABIC.search(res), res
    assert not [c for c in call.calls if c[0] != "qc_scan"], "nothing may be sent to SketchUp after a refused input"
    return res


# ---------------------------------------------------------------- definitions
def test_the_eleven_tools_are_served_with_schemas_that_match_the_models():
    served = {t["name"]: t for t in server.TOOLS}
    assert len(tool_defs.TOOLS) == 11 and set(tools.INPUTS) == set(tools.HANDLERS) == tool_defs.NAMES <= set(served)
    for t in tool_defs.TOOLS:
        model, schema = tools.INPUTS[t["name"]], served[t["name"]]["inputSchema"]
        assert set(schema["properties"]) == set(model.model_fields), t["name"]
        assert set(schema["required"]) == {k for k, f in model.model_fields.items() if f.is_required()}, t["name"]
    items = tool_defs.TOOLS[4]["schema"]["properties"]["items"]["items"]
    assert set(items["properties"]) == set(tools.Item.model_fields)


def test_the_furniture_types_are_those_of_the_ruby_builder():
    src = open(os.path.join(ROOT, "extension", "mzory_architect_mcp", "builders", "58_design_dna.rb"), encoding="utf-8").read()
    ruby = set(" ".join(re.findall(r"%w\[([^\]]+)\]", src.split("TAGS =")[0])).split())
    assert ruby == set(tool_defs.FURNITURE)


def test_server_call_returns_an_error_result_not_an_exception():
    r = server.call_tool("check_kitchen", {})
    assert r["isError"] and "لا يوجد ما يُفحص" in r["content"][0]["text"]
    assert not server.call_tool("list_styles", {})["isError"]


def test_save_model_waits_for_the_background_write(tmp_path, monkeypatch):
    f = tmp_path / "m.skp"
    f.write_bytes(b"")
    monkeypatch.setattr(server, "call_sketchup", lambda *_: {"saved": str(f)})
    monkeypatch.setattr(server.time, "sleep", lambda _: f.write_bytes(b"x" * 2_500_000))  # the write ends while we wait
    assert json.loads(server.call_tool("save_model", {})["content"][0]["text"])["size_mb"] == 2.5
    assert "still being written" in server.wait_for_file(str(tmp_path / "never.skp"), 0.01)["warning"]


def test_every_tool_refuses_unknown_fields_in_arabic():
    for name in tools.INPUTS:
        assert "حقل غير معروف" in refused(name, {"colour": 1}), name


def test_sketchup_errors_are_arabic():
    def down(*_):
        raise server.SketchUpError("Cannot reach SketchUp on 127.0.0.1:9877")
    msg, failed = tools.handle("create_column", {"order": "doric", "height_mm": 3200}, down)
    assert failed and "غير متصل" in msg


# ---------------------------------------------------------------- library
def analysis(lib, image="l07_majlis_wave_wall_chandelier"):
    return json.loads((lib / "analysis" / "living_rooms" / f"{image}.json").read_text(encoding="utf-8"))


def test_save_analysis_writes_the_json_the_report_and_the_library(lib):
    d = analysis(lib)
    d["image"]["id"], d["style"]["style_key"] = "l99_test_room", "test_style"
    r = ok("save_analysis", {"analysis": d})
    assert r["saved"] == "analysis/living_rooms/l99_test_room.json" and r["new_style"]
    assert (lib / "analysis/living_rooms/l99_test_room.md").read_text(encoding="utf-8").startswith("# Design DNA - l99")
    assert "l99_test_room" in json.loads((lib / "analysis/living_rooms/design_dna.json").read_text(encoding="utf-8"))["images"]
    assert json.loads((lib / "styles/test_style.json").read_text(encoding="utf-8"))["images"] == [{"project": "living_rooms", "id": "l99_test_room"}]
    assert "يوجد تحليل محفوظ" in refused("save_analysis", {"analysis": d})
    assert not ok("save_analysis", {"analysis": d, "overwrite": True})["new_style"]


def test_save_analysis_keeps_hand_written_patterns(lib):
    before = json.loads((lib / "analysis/kitchens/design_dna.json").read_text(encoding="utf-8"))["patterns"]
    ok("save_analysis", {"analysis": analysis(lib), "overwrite": True})
    assert json.loads((lib / "analysis/kitchens/design_dna.json").read_text(encoding="utf-8"))["patterns"] == before


def test_save_analysis_refuses_dishonest_or_dangerous_data(lib):
    d = analysis(lib)
    d["image"]["id"] = "l98_bad"
    del d["style"]["name"]["evidence"]
    assert "بلا دليل" in refused("save_analysis", {"analysis": d})
    assert not (lib / "analysis/living_rooms/l98_bad.json").exists()
    d = analysis(lib)
    d["image"]["project"] = "../../outside"
    assert "أحرفاً إنجليزية صغيرة" in refused("save_analysis", {"analysis": d})


def test_list_and_get_styles(lib):
    r = ok("list_styles", {})
    assert len(r["styles"]) == len(library.style_keys()) and r["projects"]["living_rooms"] == 14
    assert {s["style_key"] for s in ok("list_styles", {"project": "bedrooms"})["styles"]} == {"japandi_wabi_sabi"}
    st = ok("get_style_dna", {"style_key": "gulf_modern_majlis"})
    assert len(st["images"]) == 3 and st["furniture"] and st["profiles_available"]
    assert all(p["tag"] in ("visible", "inferred", "assumed") for p in st["profiles_available"])
    assert ok("get_style_dna", {"project": "kitchens"})["patterns"]
    img = ok("get_style_dna", {"image": "l07_majlis_wave_wall_chandelier"})
    assert img["palette"][0]["role"] == "primary" and "palette_sampled" not in img


def test_unknown_names_suggest_the_nearest(lib):
    assert "gulf_modern_majlis" in refused("get_style_dna", {"style_key": "gulf_majlis"})
    assert "living_rooms" in refused("get_style_dna", {"project": "living_room"})
    assert "style_key" in refused("get_style_dna", {})


# ---------------------------------------------------------------- lighting
def test_lighting_tables_are_those_of_the_extension():
    src = open(os.path.join(RUBY, "lighting.rb"), encoding="utf-8").read()
    ruby = {m[0]: (int(m[1]), m[2], int(m[3])) for m in
            re.findall(r"'(\w+)' => \{ lux: (\d+), range: '([\d-]+)', plane: (\d+)", src)}
    assert ruby == {k: v[:3] for k, v in lighting.TARGETS.items()}
    uf = re.search(r"UF_LIGHT = \[(.*?)\]\.freeze", src, re.S).group(1)
    assert [(float(a), float(b)) for a, b in re.findall(r"\[([\d.]+), ([\d.]+)\]", uf)] == lighting.UF_LIGHT


def test_lighting_matches_the_majlis_of_the_analysis():
    r = ok("calculate_lighting", {"length_mm": 9000, "width_mm": 6000, "ceiling_height_mm": 4000, "room_type": "reception",
                                  "luminaire_lumens": 900, "reflectance": "medium"})
    dl = r["downlights"]
    assert (r["room_index_K"], r["UF"], dl["fixtures"], dl["rows"], dl["cols"]) == (1.108, 0.477, 32, 4, 8)
    assert dl["achieved_lux"] == pytest.approx(203.3, abs=0.2) and len(dl["positions_mm"]) == 32
    assert dl["positions_mm"][0] == [562, 750] and dl["positions_mm"][-1] == [8438, 5250]


def test_lighting_scheme_of_the_image_and_its_gap():
    args = {"length_mm": 9000, "width_mm": 6000, "ceiling_height_mm": 4000, "room_type": "reception", "reflectance": "medium"}
    full = [{"kind": "linear", "lumens": 10800, "count": 2}, {"kind": "cove", "length_m": 22, "lm_per_m": 800}]
    s = ok("calculate_lighting", dict(args, scheme=full))["scheme"]
    assert s["total_lux"] == pytest.approx(204.7, abs=0.5) and s["meets_target"] and s["extra_downlights"] == 0
    s = ok("calculate_lighting", dict(args, scheme=full[1:]))["scheme"]
    assert not s["meets_target"] and s["extra_downlights"] > 0
    assert "lumens" in refused("calculate_lighting", dict(args, scheme=[{"kind": "cove"}]))


def test_lighting_alternative_reaches_the_target_and_positions_follow_the_origin():
    r = ok("calculate_lighting", {"length_mm": 6000, "width_mm": 5000, "ceiling_height_mm": 3000, "room_type": "reception",
                                  "origin": [1000, 2000]})
    alt = r["linear_cove_alternative"]
    assert alt["meets_target"] and alt["cove"]["rectangle_mm"] == [[1600, 2600], [6400, 6400]]
    xs, ys = zip(*r["downlights"]["positions_mm"])
    assert 1000 < min(xs) and max(xs) < 7000 and 2000 < min(ys) and max(ys) < 7000
    assert "مستوى العمل" in refused("calculate_lighting", {"length_mm": 6000, "width_mm": 5000, "ceiling_height_mm": 2000,
                                                             "work_plane_mm": 1900})


# ---------------------------------------------------------------- layout
ROOM = {"length_mm": 6000, "width_mm": 5000}
DOOR = {"a": [4800, 0], "b": [5700, 0]}


def rules(args):
    r = ok("check_layout", dict({"room": ROOM}, **args))
    return r, {(i["level"], i["rule"]) for i in r["issues"]}


def test_layout_a_good_living_room_passes():
    r, _ = rules({"doors": [DOOR], "items": [
        {"type": "sofa", "x": 2500, "y": 3900, "w": 2400, "d": 950, "rotation_deg": 180},
        {"type": "coffee_table", "x": 2500, "y": 2700, "w": 1200, "d": 600, "h": 400},
        {"type": "tv_unit", "x": 2500, "y": 225, "w": 2000, "d": 420, "h": 600, "tv_size_in": 65},
        {"type": "rug", "x": 2500, "y": 2800, "w": 3000, "d": 2000, "h": 12}]})
    assert r["ok"], r["issues"]
    route = [m for m in r["measurements"] if m["measure"] == "route"][0]
    assert 800 <= route["width_mm"] <= 900  # limited by the 900 mm door
    gap = [m for m in r["measurements"] if m["measure"] == "front_clearance"][0]
    assert gap["mm"] == 425 and gap["to"].startswith("coffee_table")


def test_layout_sofa_in_the_door_is_an_error():
    sofa = {"type": "sofa", "x": 4800, "y": 600, "w": 2200, "d": 900}
    r, found = rules({"doors": [DOOR], "items": [sofa]})
    assert not r["ok"] and ("error", "door_swing") in found and "مسار دوران" in r["issues"][0]["message"]
    _, found = rules({"doors": [dict(DOOR, swing="out")], "items": [sofa]})
    assert ("error", "door_approach") in found and ("error", "door_swing") not in found


def test_layout_outside_overlap_and_rotation():
    _, found = rules({"items": [{"type": "sofa", "x": 5500, "y": 2500, "w": 2400, "d": 950}]})
    assert ("error", "inside_room") in found
    a = {"type": "armchair", "x": 2000, "y": 2000, "w": 800, "d": 800}
    _, found = rules({"items": [a, dict(a, x=2700)]})
    assert ("error", "overlap") in found
    # 2400 x 900 turned by 90 degrees fits where the unturned one would hit the neighbour
    t = {"type": "sofa", "x": 1000, "y": 2500, "w": 2400, "d": 900}
    n = {"type": "pouf", "x": 1900, "y": 2500, "w": 500, "d": 500}
    assert ("error", "overlap") in rules({"items": [t, n]})[1]
    assert ("error", "overlap") not in rules({"items": [dict(t, rotation_deg=-90), n]})[1]


def test_layout_blocked_route_is_found():
    # a wall of cabinets across the room leaves 300 mm on one side: the bed cannot be reached
    items = [{"type": "bookshelf", "x": 2850, "y": 2000, "w": 5700, "d": 400, "h": 2000},
             {"type": "bed", "x": 3000, "y": 3950, "w": 1600, "d": 2100, "rotation_deg": 180}]
    r, found = rules({"doors": [DOOR], "items": items})
    assert ("error", "route") in found
    msg = next(i for i in r["issues"] if i["rule"] == "route")
    assert "لا يوجد ممر" in msg["message"] and msg["width_mm"] <= 350
    items[0].update(x=2400, w=4800)
    assert ("error", "route") not in rules({"doors": [DOOR], "items": items})[1]


def test_layout_distances_of_bed_wardrobe_table_and_window():
    _, found = rules({"items": [{"type": "bed", "x": 1000, "y": 3950, "w": 1800, "d": 2100, "rotation_deg": 180}]})
    assert ("error", "bed_side") in found or ("warning", "bed_side") in found
    _, found = rules({"items": [{"type": "wardrobe", "x": 3000, "y": 300, "w": 2400, "d": 600, "h": 2400},
                                {"type": "bed", "x": 3000, "y": 2200, "w": 1600, "d": 2000}]})
    assert ("error", "wardrobe_front") in found
    _, found = rules({"items": [{"type": "sofa", "x": 3000, "y": 1000, "w": 2400, "d": 950},
                                {"type": "coffee_table", "x": 3000, "y": 2000, "w": 1200, "d": 600, "h": 400}]})
    assert ("error", "sofa_table") in found  # 225 mm
    _, found = rules({"items": [{"type": "sofa", "x": 5500, "y": 2500, "w": 2400, "d": 950, "rotation_deg": 90},
                                {"type": "coffee_table", "x": 4500, "y": 2500, "w": 1200, "d": 600, "h": 400, "rotation_deg": 90}]})
    assert ("error", "sofa_table") in found  # the same 225 mm with the group turned toward -X
    win = [{"a": [1000, 0], "b": [2500, 0], "sill_mm": 900}]
    _, found = rules({"windows": win, "items": [{"type": "wardrobe", "x": 1800, "y": 300, "w": 1200, "d": 600, "h": 2400}]})
    assert ("error", "window") in found
    assert ("warning", "window") in rules({"windows": win, "items": [{"type": "console", "x": 1800, "y": 200, "w": 1200, "d": 350, "h": 1000}]})[1]


def test_layout_conversation_tv_and_focal_point():
    pair = [{"type": "sofa", "x": 500, "y": 2500, "w": 2400, "d": 900, "rotation_deg": -90},
            {"type": "sofa", "x": 5500, "y": 2500, "w": 2400, "d": 900, "rotation_deg": 90}]
    r, found = rules({"items": pair})
    assert ("warning", "conversation") in found  # 4100 mm
    assert [m["mm"] for m in r["measurements"] if m["measure"] == "conversation"] == [4100]
    assert ("warning", "focal_point") in rules({"items": pair, "focal_point": [3000, 20000]})[1]
    assert ("warning", "focal_point") not in rules({"items": pair, "focal_point": [5900, 2500]})[1]
    _, found = rules({"items": [pair[0], {"type": "tv_unit", "x": 2000, "y": 2500, "w": 1600, "d": 400, "rotation_deg": 90, "tv_size_in": 85}]})
    assert ("warning", "tv") in found


def test_layout_from_the_model_reads_rotated_pieces_and_doors():
    sofa = {"id": 5, "name": "Sofa 3_seat 2310x950", "bounds_mm": {"min": [4950, 1000, 0], "max": [5900, 3310, 880]},
            "center_mm": [5425, 2155], "origin_mm": [5900, 2155, 0], "rotation_deg": 90, "local_size_mm": [2310, 950, 880]}
    dna = {"id": 6, "name": "Main sofa", "bounds_mm": {"min": [1000, 4000, 0], "max": [3400, 4950, 780]}, "center_mm": [2200, 4480],
           "origin_mm": [2200, 4475, 0], "rotation_deg": 180, "local_size_mm": [2400, 940, 780],
           "mzory": {"type": "sofa", "width_mm": 2400, "depth_mm": 950, "height_mm": 780}}
    upstairs = dict(dna, id=7, bounds_mm={"min": [1000, 4000, 3600], "max": [3400, 4950, 4380]})
    door = {"id": 9, "name": "Door D1 900x2100", "bounds_mm": {"min": [500, -150, 0], "max": [1400, 0, 2100]}}
    call = FakeSketchUp({"furniture": [sofa, dna, upstairs], "doors": [door]})
    r = ok("check_layout", {"room": ROOM, "from_model": True}, call)
    assert r["items"] == 2 and r["ok"], r["issues"]
    assert {m["to"] for m in r["measurements"] if m["measure"] == "route"} == {"5", "6"}
    assert any("باب من النموذج" in n for n in r["notes"])
    assert "أقدم من هذا الخادم" in refused("check_layout", {"room": ROOM, "from_model": True},
                                            FakeSketchUp({"furniture": [{"id": 1, "bounds_mm": sofa["bounds_mm"]}], "doors": []}))


def test_layout_input_errors():
    assert "items" in refused("check_layout", {"room": ROOM})
    assert "أبعاد الغرفة" in refused("check_layout", {"room": {}, "items": [{"type": "sofa", "x": 0, "y": 0, "w": 1, "d": 1}]})
    assert "عرض الفتحة" in refused("check_layout", {"room": ROOM, "doors": [{"a": [0, 0], "b": [10, 0]}],
                                                      "items": [{"type": "sofa", "x": 3000, "y": 2000, "w": 2000, "d": 900}]})


def test_geometry_helpers():
    it = {"type": "sofa", "x": 0, "y": 0, "w": 2000, "d": 1000, "rotation_deg": 90}
    assert layout.front(it) == pytest.approx((-1, 0))
    assert layout.dist_to_item(it, (-600, 0)) == pytest.approx(100) and layout.dist_to_item(it, (0, 1000)) == pytest.approx(0)
    square = [(0, 0), (10, 0), (10, 10), (0, 10)]
    assert layout.penetration(square, [(10, 0), (20, 0), (20, 10), (10, 10)]) <= 0
    assert layout.penetration(square, [(7, 0), (20, 0), (20, 10), (7, 10)]) == pytest.approx(3)


# ---------------------------------------------------------------- kitchen
def test_kitchen_triangle_matches_the_extension_calculator():
    d = json.load(open(os.path.join(ROOT, "analysis", "kitchens", "k05_small_u_olive_walnut.json"), encoding="utf-8"))
    t = d["kitchen"]["work_triangle"]
    i = t["inputs"]
    r = kitchen.check(i["sink"], i["cooktop"], i["fridge"], aisle_mm=i.get("aisle_width"))
    assert r["result"]["total_mm"] == t["result"]["total_mm"] and r["result"]["ok"] == t["result"]["ok"]
    assert [c["ok"] for c in r["checks"][:4]] == [c["ok"] for c in t["checks"][:4]]


def test_kitchen_heights():
    good = {"worktop_height_mm": 900, "wall_unit_bottom_mm": 1450, "hood_bottom_mm": 1600, "base_depth_mm": 600, "wall_unit_depth_mm": 350,
            "stool_seat_mm": 650, "aisle_mm": 1200}
    assert ok("check_kitchen", good)["result"]["ok"]
    r = ok("check_kitchen", dict(good, worktop_height_mm=1000))
    assert not r["result"]["ok"] and "ارتفاع سطح العمل" in r["summary"]
    assert not ok("check_kitchen", dict(good, cooks=2))["result"]["ok"]  # 1200 < 1219 for two cooks
    assert "النقاط الثلاث" in refused("check_kitchen", {"sink": [0, 0]})


# ---------------------------------------------------------------- columns and mouldings
def test_column_proportions(su):
    src = open(os.path.join(RUBY, "classical.rb"), encoding="utf-8").read()
    assert {k: float(v) for k, v in re.findall(r"'(\w+)' => \{ col: ([\d.]+)", src)} == {k: float(v) for k, v in tools.VIGNOLA_MODULES.items()}
    r = ok("create_column", {"order": "corinthian", "diameter_mm": 450, "positions": [[0, 0, 0], [600, 0, 0]]}, su)
    assert r["height_mm"] == 4500 and len(r["created"]) == 2
    b = su.builds()[1]
    assert b["builder"] == "classical_column" and b["params"]["height"] == 4500 and b["params"]["origin"] == [600, 0, 0]
    assert ok("create_column", {"order": "tuscan", "height_mm": 3150})["diameter_mm"] == 450
    assert "Vignola" in refused("create_column", {"order": "tuscan", "diameter_mm": 450, "height_mm": 5000})
    assert "diameter_mm" in refused("create_column", {"order": "doric"})


SQUARE = [[0, 0], [5000, 0], [5000, 4000], [0, 4000]]


def test_molding_direction_units_and_closing(su):
    sec = [[0, 0], [5, 0], [5, 8], [0, 8]]
    ok("create_molding", {"points_cm": sec, "path": SQUARE + [[0, 0]], "z_mm": 2900, "side": "inside"}, su)
    ok("create_molding", {"points_cm": sec, "path": SQUARE, "z_mm": 2900}, su)
    inside, outside = (b["params"] for b in su.builds())
    assert outside["path"] == SQUARE and outside["closed"] and outside["custom_profile"][2] == [50, 80]
    assert inside["path"] == SQUARE[::-1]  # clockwise: the moulding projects into the room
    ok("create_molding", {"points_cm": sec, "path": SQUARE[:2], "z_mm": 0, "side": "left"}, su)
    assert su.builds()[2]["params"]["path"] == SQUARE[:2][::-1] and not su.builds()[2]["params"]["closed"]


def test_molding_from_preset_and_from_an_analysis(su, lib):
    r = ok("create_molding", {"preset": "tuscan_cornice", "module_mm": 225, "path": SQUARE, "z_mm": 3000}, su)
    assert r["height_cm"] == pytest.approx(30, abs=0.2) and r["projection_cm"] == pytest.approx(30, abs=0.2)
    assert "module_mm" in refused("create_molding", {"preset": "tuscan_cornice", "path": SQUARE, "z_mm": 3000})
    img = "l07_majlis_wave_wall_chandelier"
    r = ok("create_molding", {"from_image": img, "profile_name": "cove", "path": SQUARE, "z_mm": 3800}, su)
    assert r["honesty"]["tag"] == "inferred" and r["height_cm"] == 21
    assert "profile_name" in refused("create_molding", {"from_image": img, "path": SQUARE, "z_mm": 3800})


def test_molding_refuses_bad_sections_and_paths():
    p = {"path": SQUARE, "z_mm": 0}
    assert "يقطع نفسه" in refused("create_molding", dict(p, points_cm=[[0, 0], [10, 10], [10, 0], [0, 10]]))
    assert "مصدراً واحداً" in refused("create_molding", p)
    assert "outside" in refused("create_molding", dict(p, preset="drip_sill", side="left"))
    assert "متطابقتان" in refused("create_molding", {"path": [[0, 0], [0, 0], [10, 10]], "z_mm": 0, "preset": "drip_sill"})


# ---------------------------------------------------------------- furniture and palette
def test_place_furniture_sends_size_position_and_attributes(su, lib):
    r = ok("place_furniture", {"type": "sofa", "x": 2500, "y": 4000, "w": 2400, "d": 950, "h": 780, "rotation_deg": 180, "tag": "inferred",
                               "confidence": 0.5, "style_key": "gulf_modern_majlis", "source_image": "l07_majlis_wave_wall_chandelier"}, su)
    b = su.builds()[0]
    assert b["builder"] == "dna_furniture" and b["params"]["position"] == [2500, 4000, 0] and b["params"]["size"] == [2400, 950, 780]
    assert b["params"]["lod"] == 3 and b["params"]["meta"]["source_image"].startswith("l07") and "[مستنتج]" in r["summary"]
    assert b["params"]["material"].startswith("boucle #"), "a sofa without a named material gets real cloth, not a flat colour"
    assert "الطراز" in refused("place_furniture", {"type": "sofa", "x": 0, "y": 0, "w": 2400, "d": 950, "h": 780, "style_key": "nope"})
    assert "قيمة غير مسموحة" in refused("place_furniture", {"type": "spaceship", "x": 0, "y": 0, "w": 100, "d": 100, "h": 100})


def test_apply_palette_uses_daylight_colours_and_textures(su, lib, monkeypatch, tmp_path):
    import textures
    painted, paint = [], textures.make_texture
    monkeypatch.setattr(textures, "default_dir", lambda: str(tmp_path))
    monkeypatch.setattr(textures, "make_texture", lambda *a: painted.append(a[0]) or paint(*a[:4], 32, 7))  # small = fast
    r = ok("apply_palette", {"image": "l07_majlis_wave_wall_chandelier"}, su)
    plain = [m for m in r["materials"] if not m["texture"]]
    assert plain[0]["hex"] == "#D8D0C6" and plain[0]["role"] == "primary"  # hex_material, not the sampled #B1A89F
    assert {m["texture"] for m in r["materials"]} >= {"boucle", "wood", "marble"}
    assert any("ضوء" in n for n in r["notes"])  # the warm light is not a material
    sent = [p for c, p in su.calls if c == "define_material"]
    assert len(sent) == len(r["materials"]) and all(os.path.isfile(p["texture_path"]) for p in sent if "texture_path" in p)
    n = len(painted)
    ok("apply_palette", {"image": "l07_majlis_wave_wall_chandelier"})
    assert n > 0 and len(painted) == n  # the second time every texture is reused
    assert ok("apply_palette", {"style_key": "gulf_modern_majlis", "textures": False})["from_image"].startswith("l")


def test_apply_palette_with_given_colours():
    c = {"role": "primary", "name": "Walls", "hex": "#EDE8E2"}
    r = ok("apply_palette", {"palette": [c, c], "prefix": "X"})
    assert [m["material"] for m in r["materials"]] == ["X primary Walls", "X primary Walls b"]
    assert "#RRGGBB" in refused("apply_palette", {"palette": [dict(c, hex="EDE8E2")]})
    assert "مصدراً واحداً" in refused("apply_palette", {})


def test_texture_words():
    assert texture_kinds("matt emulsion / bouclé / wool-viscose rug") == ["boucle", "fabric"]
    assert texture_kinds("PVD bronze stainless steel") == []
