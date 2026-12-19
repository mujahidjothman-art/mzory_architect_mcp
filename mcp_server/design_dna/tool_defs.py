"""MCP definitions of the eleven Design DNA tools. Standard library only, so the server can always list them.

The input schemas are written by hand (short, no $ref) and validated for real by the Pydantic models of
tools.py; a test checks that both describe the same fields.
"""
from __future__ import annotations

from .lighting import TARGETS

ORDERS = ["tuscan", "doric", "ionic", "corinthian", "composite"]
PRESETS = ["tuscan_cornice", "doric_cornice", "ionic_cornice", "corinthian_cornice", "three_fascia_architrave", "attic_base",
           "neoclassical_stepped_cornice", "modern_shadow_band", "drip_sill", "parapet_coping"]
FURNITURE = ["sofa", "loveseat", "armchair", "chaise", "coffee_table", "side_table", "dining_table", "desk", "console", "wardrobe",
             "bookshelf", "nightstand", "tv_unit", "bed", "chair", "pouf", "rug", "floor_lamp", "plant", "chandelier", "pendant",
             "curtain", "mirror", "wall_art"]


def _o(props, required=(), desc=""):
    d = {"type": "object", "properties": props, "required": list(required), "additionalProperties": False}
    if desc:
        d["description"] = desc
    return d


def _num(desc="", **kw):
    return dict({"type": "number"}, **({"description": desc} if desc else {}), **kw)


def _str(desc="", enum=None):
    d = {"type": "string"}
    if enum:
        d["enum"] = list(enum)
    if desc:
        d["description"] = desc
    return d


def _bool(desc=""):
    return {"type": "boolean", "description": desc}


def _pt(desc="", n=2):
    return {"type": "array", "items": {"type": "number"}, "minItems": n, "maxItems": n, "description": desc}


def _list(items, desc=""):
    return {"type": "array", "items": items, "description": desc}


ROOM = _o({"length_mm": _num("along X"), "width_mm": _num("along Y"), "origin": _pt("south-west corner, default [0, 0]"),
           "polygon": _list(_pt(), "inside corners [[x, y], ...] instead of length / width, for any shape")},
          desc="inside of the room: length_mm + width_mm, or polygon")

TOOLS = [
    {"name": "save_analysis", "read_only": False,
     "description": "Save the Design DNA analysis of ONE reference image: validates it (honesty rule: [visible]/[inferred] need "
                    "evidence, [assumed] needs a source), writes analysis/<project>/<image>.json and its report, and rebuilds "
                    "the project's design_dna.json and the style library. Invalid data is refused with Arabic messages and "
                    "nothing is written. See analysis/README.md and any file there for the format.",
     "schema": _o({"analysis": {"type": "object", "description": "the analysis (schema mzory.design_analysis/0.1-draft)"},
                   "overwrite": _bool("replace an existing analysis of the same image (default false)")}, ["analysis"])},
    {"name": "list_styles", "read_only": True,
     "description": "List the style library: every style with its name, the reference images it comes from and its main "
                    "colours, plus the projects (reference sets) that have a design_dna.json.",
     "schema": _o({"project": _str("only the styles of this project, e.g. living_rooms")})},
    {"name": "get_style_dna", "read_only": True,
     "description": "Read the Design DNA to design with: a style (style_key), a project (shared patterns) or one image (full "
                    "analysis). Gives palettes by role with daylight hex, lighting, furniture with sizes, ceilings and "
                    "moulding profiles; every value keeps its tag [visible] / [inferred] / [assumed] - report it honestly.",
     "schema": _o({"style_key": _str("from list_styles"), "project": _str("e.g. living_rooms"),
                   "image": _str("image id, e.g. l07_majlis_wave_wall_chandelier (the project is found automatically)")})},
    {"name": "calculate_lighting", "read_only": True,
     "description": "Lumen method for a rectangular room: target lux, room index, number of luminaires and their exact plan "
                    "positions, and the cove + linear alternative used in most reference images. Give `scheme` to check the "
                    "light a real mix of sources gives. Works without SketchUp.",
     "schema": _o({"length_mm": _num("along X"), "width_mm": _num("along Y"), "ceiling_height_mm": _num(),
                   "room_type": _str(enum=TARGETS), "target_lux": _num("default = the value for the room type"),
                   "luminaire_lumens": _num("default 800"), "luminaire_watts": _num("default 9"),
                   "reflectance": _str(enum=["light", "medium", "dark"]), "maintenance_factor": _num("default 0.8"),
                   "work_plane_mm": _num(), "max_shr": _num("max spacing / mounting height, default 1.5"),
                   "suspension_mm": _num(), "origin": _pt("south-west corner of the room, for the positions"),
                   "scheme": _list(_o({"kind": _str(enum=["downlight", "track_spot", "linear", "cove", "pendant"]),
                                       "count": _num(), "lumens": _num("per fitting"), "length_m": _num(), "lm_per_m": _num()}, ["kind"]),
                                   "the general-light sources of a real design")},
                  ["length_mm", "width_mm", "ceiling_height_mm"])},
    {"name": "check_layout", "read_only": True,
     "description": "Check a furniture layout BEFORE building it (give `items`) or as built (from_model=true): inside the room, "
                    "overlaps, door swing and approach, the widest walking route from every door to every seat / bed / "
                    "wardrobe, sofa-table distance, bed and wardrobe clearances, TV and conversation distance, tall pieces in "
                    "front of windows (Neufert). Fix every error, then check again.",
     "schema": _o({"room": ROOM,
                   "items": _list(_o({"type": _str(enum=FURNITURE), "id": _str(), "name": _str(),
                                      "x": _num("centre of the footprint"), "y": _num(), "w": _num("width"), "d": _num("depth"),
                                      "h": _num("height, default 800"), "rotation_deg": _num("0 = front toward +Y, counter-clockwise"),
                                      "tv_size_in": _num()}, ["type", "x", "y", "w", "d"])),
                   "doors": _list(_o({"a": _pt("jamb on the wall line"), "b": _pt("other jamb"), "name": _str(),
                                      "swing": _str("into this room, out of it, or sliding", ["in", "out", "sliding"]),
                                      "leaves": {"type": "integer", "minimum": 1, "maximum": 2}}, ["a", "b"])),
                   "windows": _list(_o({"a": _pt(), "b": _pt(), "sill_mm": _num("default 900"), "name": _str()}, ["a", "b"])),
                   "focal_point": _pt("[x, y] the seating should face"),
                   "approach_mm": _num("clear zone in front of doors, default 600"),
                   "walkway_min_mm": _num("default 600 (915 for a wheelchair, ADA 403.5.1)"),
                   "from_model": _bool("read furniture (and doors, when none are given) from SketchUp"),
                   "level_mm": _num("floor level of the room in the model, default 0")}, ["room"])},
    {"name": "check_kitchen", "read_only": True,
     "description": "Check a kitchen against NKBA / EN 1116: work triangle (centre-front points in plan), aisle, worktop, wall "
                    "units, hood, depths, stool height. Give only what you know. Works without SketchUp.",
     "schema": _o({"sink": _pt("[x, y] centre-front, mm"), "cooktop": _pt(), "fridge": _pt(), "aisle_mm": _num(),
                   "cooks": {"type": "integer", "minimum": 1, "maximum": 4}, "island_blocks_leg": _bool(),
                   "worktop_height_mm": _num("from the floor"), "wall_unit_bottom_mm": _num("from the floor"),
                   "hood_bottom_mm": _num("from the floor"), "cooktop_type": _str(enum=["gas", "induction"]),
                   "base_depth_mm": _num(), "wall_unit_depth_mm": _num(), "stool_seat_mm": _num(),
                   "counter_height_mm": _num("of the seating counter; default = worktop")})},
    {"name": "create_column", "read_only": False,
     "description": "Build a classical column to Vignola's proportions: give the diameter OR the height, the other follows from "
                    "the order (Tuscan 7 D, Doric 8 D, Ionic 9 D, Corinthian and Composite 10 D). `positions` places several.",
     "schema": _o({"order": _str(enum=ORDERS), "diameter_mm": _num("lower shaft diameter"), "height_mm": _num("base + shaft + capital"),
                   "positions": _list(_pt(n=3), "[[x, y, z], ...] axis at the foot, default one at the origin"),
                   "pedestal": _bool(), "fluted": _bool("default true (Tuscan never)"), "entasis": _bool(),
                   "material": _str("material key, model material or #RRGGBB"), "rotation_deg": _num()}, ["order"])},
    {"name": "create_molding", "read_only": False,
     "description": "Sweep a moulding section along a plan path (follow-me): cornice, cove, skirting, band. The section is either "
                    "`points_cm` (closed outline, x = projection, y = up), a Vignola / modern `preset`, or a profile stored in an "
                    "image analysis (`from_image` + `profile_name`). It is refused when it crosses itself.",
     "schema": _o({"points_cm": _list(_pt(), "closed section in cm"), "preset": _str(enum=PRESETS),
                   "module_mm": _num("Vignola module = lower column radius, for the order presets"), "scale": _num("default 1"),
                   "from_image": _str("image id"), "profile_name": _str("part of the profile's name in that analysis"),
                   "path": _list(_pt(), "[[x, y], ...] mm in plan"), "closed": _bool("default true when the path has 3+ points"),
                   "side": _str("where the moulding projects: closed path outside / inside the loop; open path to the right / left "
                                "of the travel direction", ["outside", "inside", "right", "left"]),
                   "z_mm": _num("height of the section's y = 0"), "material": _str(), "name": _str()}, ["path", "z_mm"])},
    {"name": "place_furniture", "read_only": False,
     "description": "Place one piece of furniture at its real size, with 'mzory' attributes (type, size, style, reference). lod 3 "
                    "(default) = the realistic piece (soft cushions, folds, real cloth); lod 1 = a light stand-in for quick layout "
                    "studies only. shape round = curved sofa, barrel armchair, round table. Same coordinates as check_layout: centre of the footprint, rotation 0 = "
                    "front toward +Y. Run check_layout first.",
     "schema": _o({"type": _str(enum=FURNITURE), "x": _num(), "y": _num(), "z": _num("floor level; hanging pieces: their underside"),
                   "w": _num("width mm"), "d": _num("depth mm"), "h": _num("height mm"), "rotation_deg": _num(),
                   "shape": _str(enum=["rect", "round", "oval"]), "lod": {"type": "integer", "enum": [1, 3]}, "name": _str(),
                   "material": _str("main material: key, model material (e.g. from apply_palette), #RRGGBB, or a cloth: 'velvet #2F4F3F', 'boucle #EDE6DA', 'linen #..', 'leather #..', 'knit #..'"), "accent_material": _str("seats: cushions; bed: throw; tables: base; rug: border; lamps: metal"),
                   "style_key": _str(), "source_image": _str("reference image id"),
                   "tag": _str("honesty tag of the size", ["visible", "inferred", "assumed"]), "confidence": _num(minimum=0, maximum=1),
                   "options": {"type": "object", "description": "extra parameters of the realistic builder (lod 3): channels, pillows, throw, decor, piping, closed, seed, throw_material ..."}},
                  ["type", "x", "y", "w", "d", "h"])},
    {"name": "apply_palette", "read_only": False,
     "description": "Create SketchUp materials from a palette: of one reference image, of a style (one coherent image of it) or "
                    "given colours. Uses the daylight colour, and adds textured versions (wood, marble, travertine, bouclé, "
                    "fabric ...) at real size for the materials named in the analysis. Returns the names to use elsewhere.",
     "schema": _o({"image": _str("image id"), "style_key": _str(),
                   "palette": _list(_o({"role": _str(enum=["primary", "secondary", "accent"]), "name": _str(), "hex": _str("#RRGGBB"),
                                        "material": _str("e.g. walnut veneer"), "alpha": _num(minimum=0, maximum=1)}, ["role", "name", "hex"])),
                   "textures": _bool("default true"), "prefix": _str("start of the material names, default DNA <image or style>")})},
    {"name": "build_color_system", "read_only": False,
     "description": "House colour system from the user's OWN reference images (e.g. 34 interior photos in one folder): samples every "
                    "image, gives each colour a role (walls, upholstery, wood, accent, dark), groups similar images into 2-6 colour "
                    "families with LRV and undertone, and saves color_system.json next to the images. apply = make one family the "
                    "active palette of the open model (builder house_palette), used by varied_furniture and wall_decor. Needs Pillow.",
     "schema": _o({"folder": _str("folder with the images (jpg, png, webp) on this computer"),
                   "families": {"type": "integer", "minimum": 1, "maximum": 8, "description": "default: images / 7, between 2 and 6"},
                   "save": _bool("write color_system.json in the folder (default true)"),
                   "apply": _bool("send a family to SketchUp as the active palette (default false)"),
                   "family": _str("family id to apply; empty = the least used one in earlier projects")}, ["folder"])},
]
NAMES = {t["name"] for t in TOOLS}
