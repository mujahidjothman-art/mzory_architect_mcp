#!/usr/bin/env python3
"""Architect MCP server for SketchUp 2022.

Claude (Desktop or Code) starts this program and talks to it over stdin/stdout
using the Model Context Protocol (JSON-RPC 2.0, one message per line). The
program forwards each tool call to the SketchUp extension over a local TCP
socket (127.0.0.1:9877 by default) and returns the answer.

It needs ONLY the Python standard library (Python 3.8+): nothing to pip-install.

    python sketchup_mcp_server.py            # normal use (started by Claude)
    python sketchup_mcp_server.py --check    # quick test: is SketchUp reachable?

Environment variables:
    SKETCHUP_MCP_HOST     default 127.0.0.1
    SKETCHUP_MCP_PORT     default 9877 (9876 is taken by other SketchUp MCP bridges)
    SKETCHUP_MCP_TIMEOUT  seconds to wait for SketchUp, default 180
    SKETCHUP_MCP_SKILLS   folder with skills, default ../skills next to this file
"""
from __future__ import annotations

import json
import os
import re
import socket
import sys
import time
import traceback

SERVER_NAME = "sketchup-architect"
SERVER_VERSION = "1.3.0"
SUPPORTED_PROTOCOLS = ["2025-06-18", "2025-03-26", "2024-11-05"]

HOST = os.environ.get("SKETCHUP_MCP_HOST", "127.0.0.1")
PORT = int(os.environ.get("SKETCHUP_MCP_PORT", "9877"))
SERVER_ID = "mzory_architect"  # every reply of the SketchUp extension carries it
TIMEOUT = float(os.environ.get("SKETCHUP_MCP_TIMEOUT", "180"))
HERE = os.path.dirname(os.path.abspath(__file__))
SKILLS_DIR = os.environ.get("SKETCHUP_MCP_SKILLS", os.path.join(HERE, "..", "skills"))

INSTRUCTIONS = """You are connected to SketchUp 2022 through the Architect MCP extension.
Work like a senior architect and engineer:
1. Before building anything, call list_skills and read the 'architect-workflow' skill, then the
   skill for each element you will build (foundations, walls, doors-windows, kitchen, lighting ...).
   Skills hold the engineering standards (with sources) and the exact builder parameters.
2. All lengths are millimetres, angles degrees. Plan origin [0,0,0] = finished ground floor level
   at the building's south-west corner unless the user says otherwise.
3. Prefer `build` with a named builder over run_ruby. Use calculate for sizing (lighting lux,
   stairs, footings, beams, kitchen triangle) and quote the result to the user.
4. After each major step call capture_view to SEE the result and fix problems before going on.
5. Every build is one undo step; use undo if something is wrong.
"""


# ----------------------------------------------------------------------------
# SketchUp bridge
# ----------------------------------------------------------------------------
class SketchUpError(Exception):
    pass


_next_id = 0


def call_sketchup(command: str, params: dict | None = None, timeout: float | None = None) -> dict:
    """Sends one command to the extension and returns its `result` dict."""
    global _next_id
    _next_id += 1
    req = {"id": _next_id, "command": command, "params": params or {}}
    data = (json.dumps(req, ensure_ascii=False) + "\n").encode("utf-8")
    try:
        sock = socket.create_connection((HOST, PORT), timeout=5)
    except OSError as e:
        raise SketchUpError(
            "Cannot reach SketchUp on %s:%d (%s).\n"
            "Open SketchUp 2022 and make sure the server is running: "
            "Extensions > Architect MCP (Claude) > Start server.\n"
            "لا يمكن الوصول إلى سكتش أب: افتح سكتش أب 2022 ثم من قائمة Extensions اختر "
            "Architect MCP (Claude) ثم Start server." % (HOST, PORT, e)
        )
    try:
        sock.settimeout(timeout or TIMEOUT)
        sock.sendall(data)
        buf = b""
        while b"\n" not in buf:
            chunk = sock.recv(1 << 20)
            if not chunk:
                break
            buf += chunk
    except socket.timeout:
        raise SketchUpError(
            "SketchUp did not answer within %d s. A very large build may still be running; "
            "check SketchUp, then call model_info." % (timeout or TIMEOUT)
        )
    finally:
        try:
            sock.close()
        except OSError:
            pass
    line = buf.split(b"\n", 1)[0]
    if not line:
        raise SketchUpError("SketchUp closed the connection without an answer.")
    try:
        resp = json.loads(line.decode("utf-8"))
    except ValueError:
        resp = None
    if not isinstance(resp, dict) or resp.get("server") != SERVER_ID:
        raise SketchUpError(
            "Port %d on %s answers, but not as Architect MCP: another program (often another SketchUp MCP "
            "extension) is using it.\nIn SketchUp: Extensions > Architect MCP (Claude) > Change port..., then "
            "give Claude the same port with the environment variable SKETCHUP_MCP_PORT.\n"
            "المنفذ %d مستخدم من برنامج آخر غير Architect MCP: غيّر المنفذ من قائمة الإضافة." % (PORT, HOST, PORT)
        )
    if not resp.get("ok"):
        where = resp.get("where") or []
        raise SketchUpError(resp.get("error", "unknown error") + ("\n  at " + "\n  at ".join(where) if where else ""))
    return resp.get("result", {})


# ----------------------------------------------------------------------------
# Skills (read locally; no SketchUp needed)
# ----------------------------------------------------------------------------
def _parse_front_matter(text: str) -> dict:
    meta = {}
    m = re.match(r"^---\s*\n(.*?)\n---\s*\n", text, re.S)
    if not m:
        return meta
    for line in m.group(1).splitlines():
        if ":" in line:
            k, v = line.split(":", 1)
            meta[k.strip()] = _yaml_scalar(v.strip())
    return meta


def _yaml_scalar(v: str) -> str:
    """One-line YAML value: "double quoted" (JSON escapes), 'single quoted' ('' is ') or plain."""
    if len(v) >= 2 and v[0] == v[-1] == '"':
        try:
            return json.loads(v)
        except ValueError:
            return v[1:-1]
    if len(v) >= 2 and v[0] == v[-1] == "'":
        return v[1:-1].replace("''", "'")
    return v


def list_skills() -> list[dict]:
    out = []
    if not os.path.isdir(SKILLS_DIR):
        return out
    for name in sorted(os.listdir(SKILLS_DIR)):
        path = os.path.join(SKILLS_DIR, name, "SKILL.md")
        if os.path.isfile(path):
            with open(path, encoding="utf-8") as f:
                meta = _parse_front_matter(f.read(4000))
            out.append({"name": meta.get("name", name), "folder": name, "description": meta.get("description", "")})
    return out


def read_skill(name: str) -> str:
    name = (name or "").strip()
    if not re.fullmatch(r"[A-Za-z0-9_\-]+", name):
        raise ValueError("skill name may only contain letters, digits, '-' and '_'")
    path = os.path.join(SKILLS_DIR, name, "SKILL.md")
    if not os.path.isfile(path):
        names = ", ".join(s["folder"] for s in list_skills())
        raise ValueError("No skill '%s'. Available: %s" % (name, names))
    with open(path, encoding="utf-8") as f:
        text = f.read()
    # include extra reference files that sit next to SKILL.md
    folder = os.path.dirname(path)
    extras = [x for x in sorted(os.listdir(folder)) if x.endswith(".md") and x != "SKILL.md"]
    for x in extras:
        with open(os.path.join(folder, x), encoding="utf-8") as f:
            text += "\n\n---\n# " + x + "\n\n" + f.read()
    return text


# ----------------------------------------------------------------------------
# Tool definitions
# ----------------------------------------------------------------------------
PT = {"type": "array", "items": {"type": "number"}, "minItems": 2, "maxItems": 3,
      "description": "[x, y, z] in millimetres"}
IDS = {"type": "array", "items": {"type": "integer"}, "description": "entity ids (persistent ids from build/list_entities)"}


def tool(name, description, properties=None, required=None, read_only=False, destructive=False):
    return {
        "name": name,
        "description": description,
        "inputSchema": {"type": "object", "properties": properties or {}, "required": required or [],
                        "additionalProperties": False},
        "annotations": {"readOnlyHint": read_only, "destructiveHint": destructive, "openWorldHint": False},
    }


TOOLS = [
    tool("list_skills", "List the architect skills (engineering standards + how to build each element). "
         "Read 'architect-workflow' first.", read_only=True),
    tool("read_skill", "Read one skill in full (standards, sources, builder parameters, checks).",
         {"name": {"type": "string", "description": "skill folder name, e.g. 'foundations'"}}, ["name"], read_only=True),
    tool("sketchup_status", "Check that SketchUp 2022 and the extension are reachable; shows versions and "
         "how many builders/calculators are loaded.", read_only=True),
    tool("model_info", "Current model: units, bounds (mm), tags, materials, scenes, selection, camera.", read_only=True),
    tool("set_units", "Set model display units.",
         {"unit": {"type": "string", "enum": ["mm", "cm", "m", "inch", "feet"]},
          "precision": {"type": "integer", "minimum": 0, "maximum": 6}}, ["unit"]),
    tool("list_builders", "List the architectural builders (name, category, parameters with defaults). "
         "Filter by category: general, foundations, structure, walls, openings, stairs, roofs, facade, "
         "kitchen, bathroom, interior, ceilings, classical, lighting, electrical, site.",
         {"category": {"type": "string"}}, read_only=True),
    tool("build", "Run a named builder to create realistic, standards-based geometry (one undo step). "
         "All lengths in mm. Returns created entity ids, sizes, engineering notes and warnings. "
         "Furniture and fixtures built again with identical params become copies of one shared component "
         "(full detail, stored once); add \"unique\": true to params for an independent piece.",
         {"builder": {"type": "string", "description": "builder name from list_builders"},
          "params": {"type": "object", "description": "builder parameters (see list_builders / the skill)"}},
         ["builder"]),
    tool("list_calculators", "List engineering calculators (lighting lumen method, stairs, footing size, "
         "beam/slab depth, kitchen triangle, room checks ...).", {"category": {"type": "string"}}, read_only=True),
    tool("calculate", "Run an engineering calculator. No geometry is created.",
         {"calculator": {"type": "string"}, "params": {"type": "object"}}, ["calculator"], read_only=True),
    tool("list_entities", "List top-level entities with ids, names, tags, materials and bounds (mm).",
         {"tag": {"type": "string"}, "type": {"type": "string", "description": "Group, ComponentInstance, Face ..."},
          "name_contains": {"type": "string"}, "limit": {"type": "integer"}}, read_only=True),
    tool("get_entity", "Details of one entity: children, volume (m3), attributes.",
         {"id": {"type": "integer"}}, ["id"], read_only=True),
    tool("delete_entities", "Delete entities by id (one undo step).", {"ids": IDS}, ["ids"], destructive=True),
    tool("transform_entities", "Move (mm), rotate (deg about vertical axis) and/or scale entities.",
         {"ids": IDS, "move": PT, "rotate_deg": {"type": "number"}, "rotate_center": PT,
          "scale": {"type": "number"}}, ["ids"]),
    tool("list_materials", "Material library keys (concrete, marble_carrara, oak_floor, glass_clear ...) with "
         "real-world texture sizes, plus materials already in the model.", read_only=True),
    tool("set_material", "Paint entities with a library material key, model material name, or '#RRGGBB'.",
         {"ids": IDS, "material": {"type": "string"}, "back": {"type": "boolean"}}, ["ids", "material"]),
    tool("define_material", "Create/update a custom material (colour, optional texture image path and its real "
         "tile size in mm, transparency).",
         {"name": {"type": "string"}, "color": {"description": "[r,g,b] or '#RRGGBB'"},
          "texture_path": {"type": "string"}, "tile_mm": {"type": "array", "items": {"type": "number"}},
          "alpha": {"type": "number", "minimum": 0, "maximum": 1}}, ["name"]),
    tool("list_tags", "List tags (layers) and the standard tag set.", read_only=True),
    tool("set_tag", "Put entities on a tag (standard key like 'walls' or any name).",
         {"ids": IDS, "tag": {"type": "string"}}, ["ids", "tag"]),
    tool("set_tag_visibility", "Show or hide a tag.",
         {"tag": {"type": "string"}, "visible": {"type": "boolean"}}, ["tag", "visible"]),
    tool("view_preset", "Point the camera: top, front, back, left, right, iso, iso_back, eye_level.",
         {"preset": {"type": "string", "enum": ["top", "front", "back", "left", "right", "iso", "iso_back", "eye_level"]}},
         ["preset"]),
    tool("set_camera", "Set the camera from eye and target points (mm).",
         {"eye": PT, "target": PT, "perspective": {"type": "boolean"}, "fov": {"type": "number"}}),
    tool("create_scene", "Save the current (or given) camera as a named scene (page).",
         {"name": {"type": "string"}, "description": {"type": "string"}, "eye": PT, "target": PT}, ["name"]),
    tool("set_shadows", "Sun & shadows. Defaults: Duhok (36.867N, 42.988E, UTC+3), 21 June 14:00.",
         {"on": {"type": "boolean"}, "month": {"type": "integer"}, "day": {"type": "integer"},
          "hour": {"type": "integer"}, "minute": {"type": "integer"}, "latitude": {"type": "number"},
          "longitude": {"type": "number"}, "tz_offset": {"type": "number"}}),
    tool("capture_view", "Render the current SketchUp view to PNG and return it so you can SEE the model. "
         "Use after each major step to check your work.",
         {"width": {"type": "integer"}, "height": {"type": "integer"}, "zoom_extents": {"type": "boolean"},
          "path": {"type": "string", "description": "optional .png path to also keep the file"}}, read_only=True),
    tool("quantities", "Bill of quantities: volume (m3) of every solid group/component, totals by tag and "
         "by material. Filter by tag name.", {"tag": {"type": "string"}, "limit": {"type": "integer"}}, read_only=True),
    tool("select", "Select entities in SketchUp so the user can see them highlighted.", {"ids": IDS}, ["ids"]),
    tool("undo", "Undo the last N operations (each build is one).", {"steps": {"type": "integer", "minimum": 1}}),
    tool("save_model", "Save the model (.skp). Without path: save in place. copy=true saves a copy.",
         {"path": {"type": "string"}, "copy": {"type": "boolean"}}),
    tool("export_model", "Export to .dae .obj .fbx .3ds .dwg .dxf .stl .ifc .kmz .png .jpg .pdf "
         "(some formats need SketchUp Pro).", {"path": {"type": "string"}}, ["path"]),
    tool("export_blender", "Export the model for rendering in Blender as ONE .glb (glTF 2.0): exact geometry in "
         "metres, components as shared meshes, real-size textures, PBR materials, lamps from light fittings, "
         "SketchUp scenes as cameras, the SketchUp sun, and each object's tag/proxy name as custom properties. "
         "Then run blender/mzory_blender_import.py in Blender. Read skill sketchup-to-blender first.",
         {"path": {"type": "string", "description": "output .glb path on this computer"},
          "tags": {"type": "array", "items": {"type": "string"}, "description": "only these tags (default: all visible)"},
          "include_hidden": {"type": "boolean"}, "selection_only": {"type": "boolean"},
          "lights": {"type": "boolean"}, "cameras": {"type": "boolean"}}, ["path"]),
    tool("make_texture", "Paint a seamless, realistic texture image (wood, marble, travertine, terrazzo, concrete, "
         "plaster, fabric, boucle, leather) from one or two colours on this computer, then (by default) define it "
         "as a SketchUp material at its real-world size (e.g. wood 1200x600 mm with 150 mm boards, marble slab "
         "1200 mm, fabric 150 mm). Use it for anything that must look real before rendering.",
         {"kind": {"type": "string", "enum": ["wood", "marble", "travertine", "terrazzo", "concrete", "plaster",
                                              "fabric", "boucle", "leather"]},
          "name": {"type": "string", "description": "material name, e.g. WOOD_WALNUT_NATURAL_MATTE"},
          "base": {"type": "string", "description": "main colour #RRGGBB (optional)"},
          "second": {"type": "string", "description": "grain / vein / weave colour #RRGGBB (optional)"},
          "tile_mm": {"type": "array", "items": {"type": "number"}, "description": "[w, h] mm the image covers"},
          "size": {"type": "integer", "description": "pixels, 256-2048, default 512"},
          "seed": {"type": "integer"}, "define": {"type": "boolean", "description": "default true"}},
         ["kind"]),
    tool("ornament_catalog", "Architectural Ornamentation Engine catalogue: every relief motif (classical, "
         "neoclassical, bird / wing, modern) with its parameters, defaults and ranges; moulding profile presets and "
         "elements; fabrication materials; detail levels. Read it before ornament_generate.", read_only=True),
    tool("ornament_generate", "Sculpt a professional relief ornament (acanthus, rosette, egg-and-dart, bead-and-reel, "
         "guilloche, Greek key, festoon, laurel wreath, rinceau, shell, cartouche, keystone, anthemion, patera, husk "
         "drop, eagle wings, dove, rococo / Louis XV onlays - scroll centre onlays in 8 variants x 7 centres, "
         "scroll pairs, corners, plume corners, crests, drops, medallions, ribbon bows, flower swags, rocaille "
         "cartouches - flutes, wave panel, diamond facets, geometric star, fin screen) at real size, place "
         "it in SketchUp as one smooth component (wall / ceiling / column, optional frieze repeat) and write the "
         "fabrication package: raking-light preview PNG, 16-bit CNC heightmap + JSON, closed STL, DXF outline with "
         "joint lines, parameter manifest, manufacturability review (tool reach, coat loss, steep walls, weight, "
         "piece split, machining time). Returns the preview image.",
         {"motif": {"type": "string"}, "params": {"type": "object", "description": "motif parameters (mm or \"1.5M\")"},
          "component_id": {"type": "string", "description": "stable ID, e.g. AO-ENTRANCE-CREST-01"},
          "style": {"type": "string", "enum": ["classical", "neoclassical", "modern", "hybrid"]},
          "module_mm": {"type": "number", "description": "order module M for \"nM\" lengths"},
          "detail": {"type": "string", "enum": ["draft", "standard", "high"]},
          "place": {"type": "boolean", "description": "build it in SketchUp (default true)"},
          "placement": {"type": "object", "description": "surface (wall|ceiling|column), origin [x,y,z] mm, rotation, "
                        "repeat [count, spacing], column_diameter, tag (facade|ceiling|interior|column)"},
          "material": {"type": "string", "description": "SketchUp material, default stucco_ornament"},
          "fabrication": {"type": "object", "description": "material (eps|pu_foam|grc|gypsum|stone|mdf|wood), "
                          "process, tool_diameter, max_piece [w,h], coat_mm, feed, stepover_ratio"},
          "backing_mm": {"type": "number"}, "outputs": {"type": "array", "items": {"type": "string"}},
          "out_dir": {"type": "string"}, "resolution_mm": {"type": "number"},
          "return_preview": {"type": "boolean"}},
         ["motif"]),
    tool("ornament_profile", "Compose a moulding section from classical elements (fillet, ovolo, cavetto, cyma recta / "
         "reversa, torus, astragal, scotia, corona with drip, chamfer, wash, reveal) or a preset (Vignola-proportioned "
         "Tuscan / Doric / Ionic / Corinthian cornices by module, three-fascia architrave, attic base, neoclassical "
         "stepped cornice, modern shadow band, drip sill, parapet coping). Returns closed points, area / perimeter, a "
         "1:1 DXF for hot-wire cutting and, with `sweep`, sweeps it in SketchUp via sweep_moulding.",
         {"preset": {"type": "string"}, "elements": {"type": "array", "description": "[[type, height, projection], ...]"},
          "in_modules": {"type": "boolean"}, "module_mm": {"type": "number"}, "scale": {"type": "number"},
          "name": {"type": "string"}, "dxf": {"type": "boolean"}, "out_dir": {"type": "string"},
          "sweep": {"type": "object", "description": "sweep_moulding params (shape, path, opening, origin, z, ...)"}}),
    tool("qc_check", "Quality control after placing furniture (run it before showing the user any interior): "
         "every furniture piece is checked against door swing areas and the 600 mm approach zone in front of each "
         "door, and against the other furniture on its level. Door swings come from the model (both sides, "
         "conservative) or, exact, from the plan JSON written by import_dxf_plan. Returns issues with Arabic messages.",
         {"plan_json": {"type": "string", "description": "door swings from import_dxf_plan (exact swing side)"},
          "approach_mm": {"type": "number", "description": "clear zone in front of doors, default 600 (Neufert); "
                          "1220-1525 for wheelchair users (ADA 404.2.4)"},
          "furniture_tags": {"type": "array", "items": {"type": "string"}},
          "overlaps": {"type": "boolean", "description": "also check furniture against furniture (default true)"}},
         read_only=True),
    tool("import_dxf_plan", "Read an AutoCAD plan saved as DXF: walls drawn as double lines become wall runs with "
         "thickness, gaps become doors / windows / openings (door arcs and window symbols decide), door arcs give "
         "the swing side, room names are read from text. Writes a plan JSON (mm) used by qc_check and, with "
         "build=true, builds every wall with its openings. Opening heights are assumptions (plans have none).",
         {"path": {"type": "string", "description": "DXF file (save DWG as DXF in AutoCAD first)"},
          "floors": {"type": "array", "description": "[{name, window:[x0,y0,x1,y1] drawing units, offset:[dx,dy]}] "
                     "when several floors are drawn in one file; default one floor"},
          "layers": {"type": "object", "description": "{ext, int, door, window, text} layer names; "
                     "default A-WALL-EXT, A-WALL-INT, A-DOOR, A-WIND, A-TEXT"},
          "unit_mm": {"type": "number", "description": "mm per drawing unit (default from $INSUNITS)"},
          "origin": PT, "levels": {"type": "object", "description": "{floor: base z mm}"},
          "heights": {"type": "object", "description": "{floor: wall height mm}"},
          "wall_height": {"type": "number"}, "rules": {"type": "object", "description": "override OPENING_RULES"},
          "build": {"type": "boolean"}, "out_json": {"type": "string"}},
         ["path"]),
    tool("run_ruby", "Run a short Ruby snippet in SketchUp (one undo step). Helpers: model, ents, mm(v), "
         "pt(x,y,z) in mm, mat(key), tag(key), build(name, params). File/system/network calls are blocked. "
         "Prefer builders; use this only for what no builder covers. Ids returned by the tools are "
         "PERSISTENT ids: use model.find_entity_by_persistent_id(id), not find_entity_by_id.",
         {"code": {"type": "string"}}, ["code"]),
]

sys.path.insert(0, HERE)
import plugin_tools  # noqa: E402 - standard-library only
from design_dna import tool_defs as dna_tools  # noqa: E402 - standard-library only

TOOLS[-1:-1] = [dict(tool(t["name"], t["description"], read_only=t["read_only"]), inputSchema=t["schema"]) for t in plugin_tools.TOOLS + dna_tools.TOOLS]

TOOL_TO_COMMAND = {
    "sketchup_status": "ping", "model_info": "model_info", "set_units": "set_units",
    "list_builders": "list_builders", "build": "build", "list_calculators": "list_calculators",
    "calculate": "calc", "list_entities": "list_entities", "get_entity": "get_entity",
    "delete_entities": "delete_entities", "transform_entities": "transform_entities",
    "list_materials": "list_materials", "set_material": "set_material", "define_material": "define_material",
    "list_tags": "list_tags", "set_tag": "set_tag", "set_tag_visibility": "set_tag_visibility",
    "view_preset": "view_preset", "set_camera": "set_camera", "create_scene": "create_scene",
    "set_shadows": "set_shadows", "capture_view": "capture_view", "quantities": "quantities",
    "select": "select", "undo": "undo", "save_model": "save_model", "export_model": "export_model",
    "export_blender": "export_blender",
    "run_ruby": "run_ruby",
}


def text_content(obj) -> list[dict]:
    if isinstance(obj, str):
        return [{"type": "text", "text": obj}]
    return [{"type": "text", "text": json.dumps(obj, ensure_ascii=False, indent=1)}]


def wait_for_file(path: str, seconds: float = 20.0) -> dict:
    """SketchUp writes the .skp in the background: wait until it is there and has stopped growing."""
    last, end = -1, time.monotonic() + seconds
    while time.monotonic() < end:
        size = os.path.getsize(path) if os.path.isfile(path) else 0
        if size > 0 and size == last:
            return {"size_mb": round(size / 1e6, 2)}
        last = size
        time.sleep(0.3)
    return {"warning": "SketchUp accepted the save but the file is still being written: check %s before using it." % path}


def make_texture_tool(args: dict) -> dict:
    """Paint a texture PNG locally, then define it as a SketchUp material at real-world size."""
    sys.path.insert(0, HERE)
    import textures  # standard-library only

    kind = args.get("kind", "wood")
    name = args.get("name") or ("TEX_%s_%s" % (kind.upper(), (args.get("base") or "default").lstrip("#").upper()))
    safe = re.sub(r"[^A-Za-z0-9_-]+", "_", name)
    path = os.path.join(textures.default_dir(), safe + ".png")
    info = textures.make_texture(kind, path, args.get("base"), args.get("second"),
                                 int(args.get("size") or 512), int(args.get("seed") or 7))
    tile = args.get("tile_mm") or info["tile_mm"]
    info["tile_mm"] = tile
    info["material"] = None
    if args.get("define", True):
        res = call_sketchup("define_material", {"name": name, "texture_path": info["path"], "tile_mm": tile})
        info["material"] = res.get("material") if isinstance(res, dict) else name
    return {"content": text_content(info), "isError": False}


def call_tool(name: str, args: dict) -> dict:
    args = args or {}
    try:
        if name == "list_skills":
            return {"content": text_content({"skills": list_skills(),
                                             "hint": "read_skill('architect-workflow') first"}), "isError": False}
        if name == "read_skill":
            return {"content": text_content(read_skill(args.get("name", ""))), "isError": False}
        if name == "make_texture":
            return make_texture_tool(args)
        if name in ("ornament_catalog", "ornament_generate", "ornament_profile"):
            sys.path.insert(0, HERE)
            from ornament import mcp_tools  # standard-library only
            if name == "ornament_catalog":
                return {"content": text_content(mcp_tools.catalog(args)), "isError": False}
            if name == "ornament_profile":
                return {"content": text_content(mcp_tools.profile(args, call_sketchup)), "isError": False}
            res, images = mcp_tools.generate(args, call_sketchup)
            return {"content": images + text_content(res), "isError": False}
        if name in dna_tools.NAMES:
            try:
                from design_dna import tools as dna  # needs pydantic
            except ImportError as e:
                if (e.name or "").split(".")[0] not in ("pydantic", "pydantic_core"):
                    raise
                return {"content": text_content("أدوات Design DNA تحتاج مكتبة pydantic: نفّذ  %s -m pip install pydantic  ثم أعد "
                                                "تشغيل Claude." % os.path.basename(sys.executable)), "isError": True}
            result, failed = dna.handle(name, args, call_sketchup)
            return {"content": text_content(result), "isError": failed}
        if name in plugin_tools.NAMES:
            return {"content": text_content(plugin_tools.handle(name, args, call_sketchup)), "isError": False}
        if name == "qc_check":
            sys.path.insert(0, HERE)
            import qc  # standard-library only
            return {"content": text_content(qc.run(args, call_sketchup)), "isError": False}
        if name == "import_dxf_plan":
            sys.path.insert(0, HERE)
            import dxf_plan  # needs the optional package ezdxf
            try:
                return {"content": text_content(dxf_plan.import_plan(args, call_sketchup)), "isError": False}
            except dxf_plan.PlanError as e:
                return {"content": text_content(str(e)), "isError": True}
        if name not in TOOL_TO_COMMAND:
            return {"content": text_content("Unknown tool: %s" % name), "isError": True}
        command = TOOL_TO_COMMAND[name]
        if name == "calculate":
            params = {"calculator": args.get("calculator"), "params": args.get("params") or {}}
        elif name == "build":
            params = {"builder": args.get("builder"), "params": args.get("params") or {}}
        else:
            params = args
        result = call_sketchup(command, params)
        if name == "save_model" and isinstance(result, dict) and result.get("saved"):
            result.update(wait_for_file(result["saved"]))
        if name == "capture_view" and isinstance(result, dict) and result.get("png_base64"):
            b64 = result.pop("png_base64")
            return {"content": [{"type": "image", "data": b64, "mimeType": "image/png"}] + text_content(result),
                    "isError": False}
        return {"content": text_content(result), "isError": False}
    except SketchUpError as e:
        return {"content": text_content("SketchUp error: %s" % e), "isError": True}
    except Exception as e:  # noqa: BLE001 - report anything to the model instead of crashing
        return {"content": text_content("Server error: %s: %s" % (type(e).__name__, e)), "isError": True}


# ----------------------------------------------------------------------------
# JSON-RPC over stdio
# ----------------------------------------------------------------------------
def handle(msg: dict) -> dict | None:
    if not isinstance(msg, dict):
        return {"jsonrpc": "2.0", "id": None, "error": {"code": -32600, "message": "Invalid Request: expected an object"}}
    method = msg.get("method")
    mid = msg.get("id")
    params = msg.get("params") or {}
    if not isinstance(params, dict):
        params = {}
    is_request = "id" in msg

    def ok(result):
        return {"jsonrpc": "2.0", "id": mid, "result": result}

    def err(code, message):
        return {"jsonrpc": "2.0", "id": mid, "error": {"code": code, "message": message}}

    if method == "initialize":
        asked = params.get("protocolVersion")
        version = asked if asked in SUPPORTED_PROTOCOLS else SUPPORTED_PROTOCOLS[0]
        return ok({
            "protocolVersion": version,
            "capabilities": {"tools": {"listChanged": False}, "resources": {"listChanged": False},
                             "prompts": {"listChanged": False}},
            "serverInfo": {"name": SERVER_NAME, "version": SERVER_VERSION},
            "instructions": INSTRUCTIONS,
        })
    if method in ("notifications/initialized", "notifications/cancelled") or (method or "").startswith("notifications/"):
        return None
    if method == "ping":
        return ok({})
    if method == "tools/list":
        return ok({"tools": TOOLS})
    if method == "tools/call":
        return ok(call_tool(params.get("name", ""), params.get("arguments") or {}))
    if method == "resources/list":
        return ok({"resources": [
            {"uri": "skill://%s" % s["folder"], "name": s["folder"], "description": s["description"],
             "mimeType": "text/markdown"} for s in list_skills()]})
    if method == "resources/read":
        uri = params.get("uri", "")
        if not uri.startswith("skill://"):
            return err(-32602, "unknown resource %s" % uri)
        try:
            text = read_skill(uri[len("skill://"):])
        except ValueError as e:
            return err(-32602, str(e))
        return ok({"contents": [{"uri": uri, "mimeType": "text/markdown", "text": text}]})
    if method == "prompts/list":
        return ok({"prompts": [
            {"name": s["folder"], "description": "Load the '%s' skill: %s" % (s["folder"], s["description"][:150])}
            for s in list_skills()]})
    if method == "prompts/get":
        try:
            text = read_skill(params.get("name", ""))
        except ValueError as e:
            return err(-32602, str(e))
        return ok({"description": params.get("name"),
                   "messages": [{"role": "user", "content": {"type": "text", "text": text}}]})
    if is_request:
        return err(-32601, "Method not found: %s" % method)
    return None


def serve():
    stdin = sys.stdin.buffer
    stdout = sys.stdout.buffer
    for raw in stdin:
        raw = raw.strip()
        if not raw:
            continue
        try:
            msg = json.loads(raw.decode("utf-8"))
        except ValueError:
            out = {"jsonrpc": "2.0", "id": None, "error": {"code": -32700, "message": "Parse error"}}
            stdout.write((json.dumps(out) + "\n").encode("utf-8"))
            stdout.flush()
            continue
        if msg == []:  # JSON-RPC: an empty batch is one invalid request
            msg = None
        batch = msg if isinstance(msg, list) else [msg]
        replies = []
        for m in batch:
            try:
                r = handle(m)
            except Exception as e:  # noqa: BLE001
                traceback.print_exc(file=sys.stderr)
                r = {"jsonrpc": "2.0", "id": m.get("id") if isinstance(m, dict) else None,
                     "error": {"code": -32603, "message": str(e)}}
            if r is not None:
                replies.append(r)
        if not replies:
            continue
        out = replies if isinstance(msg, list) else replies[0]
        stdout.write((json.dumps(out, ensure_ascii=False) + "\n").encode("utf-8"))
        stdout.flush()


def check():
    # The Windows console is often cp1252: printing the Arabic message would crash.
    for stream in (sys.stdout, sys.stderr):
        try:
            stream.reconfigure(encoding="utf-8", errors="replace")
        except (AttributeError, ValueError):
            pass
    print("Skills folder:", os.path.abspath(SKILLS_DIR), "-", len(list_skills()), "skills")
    try:
        r = call_sketchup("ping", timeout=10)
        print("SketchUp OK:", json.dumps(r))
        return 0
    except SketchUpError as e:
        print(str(e))
        return 1


if __name__ == "__main__":
    if "--check" in sys.argv:
        sys.exit(check())
    serve()
