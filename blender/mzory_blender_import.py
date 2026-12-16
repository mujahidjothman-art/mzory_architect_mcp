"""Mzory Architect MCP - SketchUp (.glb from export_blender) -> Blender, ready to render.

Works in Blender 3.6 to 5.x (uses only the built-in glTF importer; Collada is gone
from Blender 5.0). What it does after the import, without changing any dimension:

  * merges coincident vertices (SketchUp triangles -> clean meshes, shared meshes
    stay shared) and shades smooth by angle (30 deg) so curves render smooth
  * adds a non-destructive Bevel modifier (1.5 mm architecture, 3 mm furniture)
    so edges catch the light; the mesh itself is untouched
  * adds a subtle bump from the texture on stone, plaster, wood, concrete, brick
  * swaps every SketchUp render proxy ("MZ PROXY <name>") for the full-detail
    asset <name> from your asset library (.blend file or folder of .blend files)
  * sorts objects into collections by SketchUp tag, keeps SketchUp scenes as
    cameras, the SketchUp sun as a sun lamp plus a matching sky
  * optional Cycles setup tuned for a 6 GB GPU (GTX 1660 Ti): OptiX/CUDA, adaptive
    sampling, OpenImageDenoise, AgX

Use it three ways:
  1. Add-on: Edit > Preferences > Add-ons > Install > this file; then
     File > Import > Mzory SketchUp (.glb)
  2. Command line:
     blender --python mzory_blender_import.py -- --glb C:/path/villa.glb
             [--library C:/assets] [--no-render-setup] [--save villa.blend] [--render out.png]
  3. From Blender MCP / the Python console:
     exec(open(r"...\\mzory_blender_import.py").read()); import_mzory(r"...\\villa.glb", library=r"...")
"""

bl_info = {
    "name": "Mzory SketchUp import (.glb)",
    "author": "Mzory Architect MCP",
    "version": (1, 0, 0),
    "blender": (3, 6, 0),
    "location": "File > Import > Mzory SketchUp (.glb)",
    "description": "Imports export_blender .glb files and prepares them for rendering",
    "category": "Import-Export",
}

import math
import os
import sys

import bpy

FURNITURE_TAGS = ("I01", "I02", "I03", "I04", "A04", "A06", "Furniture", "Kitchen", "Bathroom", "Decor")
NO_BEVEL_WORDS = ("glass", "mirror", "water", "light", "emitter", "glow", "grass", "foliage", "fabric", "rug",
                  "curtain", "sheer")
BUMP_WORDS = ("stone", "plaster", "concrete", "brick", "travertine", "limestone", "rubble", "oak", "walnut",
              "wood", "parquet", "stucco", "paver", "block", "bark", "roof_tile")


def _kwargs(op, **wanted):
    """Only pass the options this Blender version's operator knows."""
    try:
        props = {p.identifier for p in op.get_rna_type().properties}
    except Exception:  # very old API
        return wanted
    return {k: v for k, v in wanted.items() if k in props}


def _set_input(node, names, value):
    for n in names:
        if n in node.inputs:
            try:
                node.inputs[n].default_value = value
                return True
            except Exception:
                pass
    return False


# ----------------------------------------------------------------------------- import

def import_glb(path):
    before = set(bpy.data.objects)
    op = bpy.ops.import_scene.gltf
    op(**_kwargs(op, filepath=path, merge_vertices=True, import_shading="NORMALS",
                 export_import_convert_lighting_mode="SPEC", guess_original_bind_pose=False))
    return [o for o in bpy.data.objects if o not in before]


def clean_meshes(objects, angle_deg=30.0):
    """Merge coincident vertices once per mesh datablock, then smooth by angle."""
    import bmesh

    done = set()
    for ob in objects:
        if ob.type != "MESH" or ob.data in done:
            continue
        me = ob.data
        done.add(me)
        bm = bmesh.new()
        bm.from_mesh(me)
        bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-6)  # 0.001 mm: only truly coincident points
        bm.to_mesh(me)
        bm.free()
        smooth_by_angle(me, angle_deg)
    return len(done)


def smooth_by_angle(me, angle_deg):
    ang = math.radians(angle_deg)
    if hasattr(me, "set_sharp_from_angle"):  # Blender 4.1+
        me.set_sharp_from_angle(angle=ang)
        if hasattr(me, "shade_smooth"):
            me.shade_smooth()
        else:
            for p in me.polygons:
                p.use_smooth = True
    else:  # Blender <= 4.0
        for p in me.polygons:
            p.use_smooth = True
        if hasattr(me, "use_auto_smooth"):
            me.use_auto_smooth = True
            me.auto_smooth_angle = ang
    me.update()


def material_names(ob):
    return " ".join((s.material.name.lower() for s in ob.material_slots if s.material))


def add_bevels(objects):
    n = 0
    for ob in objects:
        if ob.type != "MESH" or ob.get("mz_proxy") or any(m.type == "BEVEL" for m in ob.modifiers):
            continue
        mats = material_names(ob)
        if any(w in mats for w in NO_BEVEL_WORDS):
            continue
        tag = effective_tag(ob)
        width = 0.003 if tag.startswith(FURNITURE_TAGS) else 0.0015
        bv = ob.modifiers.new("Mzory bevel", "BEVEL")
        bv.width = width
        bv.segments = 2
        bv.limit_method = "ANGLE"
        bv.angle_limit = math.radians(30)
        if hasattr(bv, "harden_normals"):
            bv.harden_normals = True
        n += 1
    return n


def add_bumps(materials):
    n = 0
    for mat in materials:
        if not mat or not mat.use_nodes or not any(w in mat.name.lower() for w in BUMP_WORDS):
            continue
        nt = mat.node_tree
        bsdf = next((x for x in nt.nodes if x.type == "BSDF_PRINCIPLED"), None)
        if not bsdf or bsdf.inputs["Normal"].is_linked:
            continue
        link = next((l for l in bsdf.inputs["Base Color"].links), None)
        img = link.from_node if link and link.from_node.type == "TEX_IMAGE" else None
        if not img:
            continue
        bump = nt.nodes.new("ShaderNodeBump")
        bump.location = (bsdf.location.x - 250, bsdf.location.y - 300)
        _set_input(bump, ["Strength"], 0.15)
        _set_input(bump, ["Distance"], 0.002)
        nt.links.new(img.outputs["Color"], bump.inputs["Height"])
        nt.links.new(bump.outputs["Normal"], bsdf.inputs["Normal"])
        n += 1
    return n


# ----------------------------------------------------------------------------- proxies

def _library_files(library):
    if not library:
        return []
    if os.path.isfile(library) and library.lower().endswith(".blend"):
        return [library]
    if os.path.isdir(library):
        out = []
        for base, _dirs, files in os.walk(library):
            out += [os.path.join(base, f) for f in files if f.lower().endswith(".blend")]
        return sorted(out)
    return []


def _find_asset(name, files, cache):
    if name in cache:
        return cache[name]
    for f in files:
        with bpy.data.libraries.load(f, link=True) as (src, dst):
            if name in src.collections:
                dst.collections = [name]
            elif name in src.objects:
                dst.objects = [name]
            else:
                continue
        item = dst.collections[0] if dst.collections else dst.objects[0]
        cache[name] = item
        return item
    cache[name] = None
    return None


def _local_bounds(points):
    xs, ys, zs = zip(*points)
    return (min(xs), min(ys), min(zs)), (max(xs), max(ys), max(zs))


def _asset_bounds(item):
    """Bounds in the asset's own space: a collection's world space minus its
    instance offset, or an object's local (mesh) space."""
    from mathutils import Vector

    if isinstance(item, bpy.types.Collection):
        pts = []
        for o in item.all_objects:
            if o.type in {"MESH", "CURVE", "SURFACE", "FONT"}:
                pts += [tuple(o.matrix_world @ Vector(c)) for c in o.bound_box]
        if not pts:
            return (0, 0, 0), (0, 0, 0)
        lo, hi = _local_bounds(pts)
        off = item.instance_offset
        return (lo[0] - off[0], lo[1] - off[1], lo[2] - off[2]), (hi[0] - off[0], hi[1] - off[1], hi[2] - off[2])
    return _local_bounds([tuple(c) for c in item.bound_box])


def swap_proxies(objects, library, report):
    from mathutils import Matrix

    files = _library_files(library)
    cache = {}
    target = bpy.data.collections.get("Mzory assets") or bpy.data.collections.new("Mzory assets")
    if target.name not in bpy.context.scene.collection.children:
        bpy.context.scene.collection.children.link(target)
    for ob in objects:
        name = ob.get("mz_proxy")
        if not name or ob.type != "MESH":
            continue
        item = _find_asset(str(name), files, cache) if files else None
        if item is None:
            report["proxies_missing"].append(str(name))
            continue
        plo, phi = _local_bounds([tuple(c) for c in ob.bound_box])
        alo, ahi = _asset_bounds(item)
        # centre in plan, sit on the proxy's bottom; the asset keeps its own real size
        dx = (plo[0] + phi[0]) / 2 - (alo[0] + ahi[0]) / 2
        dy = (plo[1] + phi[1]) / 2 - (alo[1] + ahi[1]) / 2
        dz = plo[2] - alo[2]
        if isinstance(item, bpy.types.Collection):
            inst = bpy.data.objects.new(f"{name} (asset)", None)
            inst.instance_type = "COLLECTION"
            inst.instance_collection = item
        else:
            inst = bpy.data.objects.new(f"{name} (asset)", item.data)
        target.objects.link(inst)
        inst.matrix_world = ob.matrix_world @ Matrix.Translation((dx, dy, dz))
        ps = [phi[i] - plo[i] for i in range(3)]
        as_ = [ahi[i] - alo[i] for i in range(3)]
        if any(p > 0 and abs(a - p) / p > 0.05 for p, a in zip(ps, as_)):
            report["proxy_size_mismatch"].append(
                f"{name}: proxy {[round(v * 1000) for v in ps]} mm vs asset {[round(v * 1000) for v in as_]} mm")
        for part in [ob] + list(ob.children_recursive if hasattr(ob, "children_recursive") else ob.children):
            part.hide_render = True
            part.display_type = "WIRE"
        report["proxies_swapped"] += 1


# ----------------------------------------------------------------------------- scene

def effective_tag(ob):
    """The object's SketchUp tag, or its nearest parent's when untagged."""
    p = ob
    while p is not None:
        t = str(p.get("mz_tag", "") or "")
        if t and t not in ("Layer0", "Untagged"):
            return t
        p = p.parent
    return ""


def sort_by_tag(objects):
    root = bpy.context.scene.collection
    made = 0
    for ob in objects:
        if ob.type == "LIGHT":
            tag = "Lights"
        elif ob.type == "CAMERA":
            tag = "Cameras"
        else:
            tag = effective_tag(ob) or "Untagged"
        coll = bpy.data.collections.get(tag)
        if coll is None:
            coll = bpy.data.collections.new(tag)
            root.children.link(coll)
            made += 1
        for c in list(ob.users_collection):
            c.objects.unlink(ob)
        coll.objects.link(ob)
    return made


def setup_sky(objects, strength=0.3):
    sun = next((o for o in objects if o.type == "LIGHT" and o.data.type == "SUN"), None)
    world = bpy.context.scene.world or bpy.data.worlds.new("World")
    bpy.context.scene.world = world
    world.use_nodes = True
    nt = world.node_tree
    bg = next((n for n in nt.nodes if n.type == "BACKGROUND"), None) or nt.nodes.new("ShaderNodeBackground")
    sky = nt.nodes.new("ShaderNodeTexSky")
    for t in ("MULTIPLE_SCATTERING", "NISHITA", "HOSEK_WILKIE"):
        try:
            sky.sky_type = t
            break
        except Exception:
            continue
    if sun is not None:
        d = sun.matrix_world.to_3x3() @ __import__("mathutils").Vector((0, 0, 1))  # towards the sun
        elev = math.asin(max(-1.0, min(1.0, d.z)))
        rot = math.atan2(d.x, d.y)  # Blender sky: rotation 0 = sun towards +Y, 90 deg = +X (tested)
        for attr, val in (("sun_elevation", elev), ("sun_rotation", rot), ("sun_disc", False)):
            if hasattr(sky, attr):
                try:
                    setattr(sky, attr, val)
                except Exception:
                    pass
        if hasattr(sky, "sun_direction"):
            sky.sun_direction = d
    nt.links.new(sky.outputs["Color"], bg.inputs["Color"])
    _set_input(bg, ["Strength"], strength)
    out = next((n for n in nt.nodes if n.type == "OUTPUT_WORLD"), None) or nt.nodes.new("ShaderNodeOutputWorld")
    if not out.inputs["Surface"].is_linked:
        nt.links.new(bg.outputs["Background"], out.inputs["Surface"])
    return sun is not None


def setup_render(resolution=(1920, 1080), samples=256):
    sc = bpy.context.scene
    sc.render.engine = "CYCLES"
    sc.render.resolution_x, sc.render.resolution_y = resolution
    gpu = False
    try:
        prefs = bpy.context.preferences.addons["cycles"].preferences
        for kind in ("OPTIX", "CUDA", "HIP", "METAL", "ONEAPI"):
            try:
                prefs.compute_device_type = kind
                prefs.get_devices()
                devs = [d for d in prefs.devices if d.type == kind]
                if devs:
                    for d in prefs.devices:
                        d.use = d.type == kind
                    gpu = True
                    break
            except Exception:
                continue
    except Exception:
        pass
    sc.cycles.device = "GPU" if gpu else "CPU"
    sc.cycles.samples = samples
    if hasattr(sc.cycles, "use_adaptive_sampling"):
        sc.cycles.use_adaptive_sampling = True
        sc.cycles.adaptive_threshold = 0.01
    sc.cycles.use_denoising = True
    if hasattr(sc.cycles, "denoiser"):
        try:
            sc.cycles.denoiser = "OPENIMAGEDENOISE"
        except Exception:
            pass
    sc.cycles.max_bounces = 8
    sc.cycles.caustics_reflective = False
    sc.cycles.caustics_refractive = False
    sc.cycles.blur_glossy = 1.0
    sc.cycles.sample_clamp_indirect = 10.0
    if hasattr(sc.render, "use_persistent_data"):
        sc.render.use_persistent_data = True
    for vt in ("AgX", "Filmic"):
        try:
            sc.view_settings.view_transform = vt
            break
        except Exception:
            continue
    return "GPU" if gpu else "CPU"


def first_camera(objects):
    cams = [o for o in objects if o.type == "CAMERA"]
    if cams:
        pref = next((c for c in cams if c.name != "Current view"), cams[0])
        bpy.context.scene.camera = pref
        return pref.name
    return None


# ----------------------------------------------------------------------------- main entry

def import_mzory(glb, library=None, render_setup=True, bevel=True, bump=True, sky=True):
    report = {"file": glb, "objects": 0, "meshes_cleaned": 0, "bevels": 0, "bumps": 0, "proxies_swapped": 0,
              "proxies_missing": [], "proxy_size_mismatch": [], "lights": 0, "cameras": 0, "collections": 0,
              "device": None, "camera": None, "sky": False}
    objs = import_glb(glb)
    report["objects"] = len(objs)
    report["meshes_cleaned"] = clean_meshes(objs)
    swap_proxies(objs, library, report)
    if bevel:
        report["bevels"] = add_bevels(objs)
    if bump:
        mats = {s.material for o in objs for s in getattr(o, "material_slots", []) if s.material}
        report["bumps"] = add_bumps(mats)
    report["lights"] = sum(1 for o in objs if o.type == "LIGHT")
    report["cameras"] = sum(1 for o in objs if o.type == "CAMERA")
    report["collections"] = sort_by_tag(objs)
    report["camera"] = first_camera(objs)
    if sky:
        report["sky"] = setup_sky(objs)
    if render_setup:
        report["device"] = setup_render()
    return report


# ----------------------------------------------------------------------------- add-on UI

try:
    from bpy.props import BoolProperty, StringProperty
    from bpy_extras.io_utils import ImportHelper

    class IMPORT_OT_mzory_glb(bpy.types.Operator, ImportHelper):
        """Import a SketchUp export_blender .glb and prepare it for rendering"""

        bl_idname = "import_scene.mzory_glb"
        bl_label = "Import Mzory SketchUp (.glb)"
        bl_options = {"REGISTER", "UNDO"}
        filename_ext = ".glb"
        filter_glob: StringProperty(default="*.glb", options={"HIDDEN"})
        library: StringProperty(name="Asset library", description=".blend file or folder for proxy swap",
                                subtype="FILE_PATH", default="")
        render_setup: BoolProperty(name="Set up Cycles", default=True)
        bevel: BoolProperty(name="Bevel edges", default=True)

        def execute(self, context):
            r = import_mzory(self.filepath, self.library or None, self.render_setup, self.bevel)
            self.report({"INFO"}, f"Mzory: {r['objects']} objects, {r['proxies_swapped']} proxies swapped, "
                                  f"{len(r['proxies_missing'])} missing, device {r['device']}")
            return {"FINISHED"}

    def _menu(self, _context):
        self.layout.operator(IMPORT_OT_mzory_glb.bl_idname, text="Mzory SketchUp (.glb)")

    def register():
        bpy.utils.register_class(IMPORT_OT_mzory_glb)
        bpy.types.TOPBAR_MT_file_import.append(_menu)

    def unregister():
        bpy.types.TOPBAR_MT_file_import.remove(_menu)
        bpy.utils.unregister_class(IMPORT_OT_mzory_glb)
except Exception:  # running without the UI modules
    pass


def _cli():
    if "--" not in sys.argv:
        return
    args = sys.argv[sys.argv.index("--") + 1:]

    def opt(name, default=None):
        return args[args.index(name) + 1] if name in args and args.index(name) + 1 < len(args) else default

    glb = opt("--glb")
    if not glb:
        return
    r = import_mzory(glb, opt("--library"), "--no-render-setup" not in args)
    print("MZORY_REPORT", r)
    if opt("--save"):
        bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath(opt("--save")))
    if opt("--render"):
        bpy.context.scene.render.filepath = os.path.abspath(opt("--render"))
        bpy.ops.render.render(write_still=True)


if __name__ == "__main__":
    _cli()
