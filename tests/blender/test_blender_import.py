"""End-to-end check of blender/mzory_blender_import.py.

Needs Blender's Python module:  pip install bpy   (or run inside Blender:
blender -b --python tests/blender/test_blender_import.py -- path/to/file.glb)
Make a test .glb with:  ruby -Itests/ruby tests/blender/make_sample_glb.rb /tmp/sample.glb
"""
import os
import sys
import tempfile

try:
    import bpy  # noqa: F401
except ImportError:
    print("SKIP: bpy not available (pip install bpy, or run inside Blender)")
    sys.exit(0)

import bmesh
import bpy
from mathutils import Vector

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, os.path.join(ROOT, "blender"))
import mzory_blender_import as mz  # noqa: E402


def make_library(path):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    coll = bpy.data.collections.new("test_cube")
    bpy.context.scene.collection.children.link(coll)
    me = bpy.data.meshes.new("cube")
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=0.6)
    bm.to_mesh(me)
    bm.free()
    coll.objects.link(bpy.data.objects.new("cube_hi", me))
    bpy.ops.wm.save_as_mainfile(filepath=path)


def main():
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else sys.argv[1:]
    glb = args[0] if args else "/tmp/sample.glb"
    if not os.path.exists(glb):
        print(f"SKIP: {glb} not found (see the docstring)")
        return 0
    lib = os.path.join(tempfile.mkdtemp(), "library.blend")
    make_library(lib)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    r = mz.import_mzory(glb, library=lib, render_setup=True)
    print("REPORT", r)
    fails = []
    if r["objects"] < 10:
        fails.append("too few objects")
    if r["proxies_swapped"] != 2 or r["proxies_missing"]:
        fails.append("proxy swap")
    if r["lights"] < 1:
        fails.append("no lamp from the pendant")
    if not r["sky"]:
        fails.append("no sun/sky")
    sun = next((o for o in bpy.data.objects if o.type == "LIGHT" and o.data.type == "SUN"), None)
    if sun is None:
        fails.append("no sun lamp")
    else:
        to_sun = sun.matrix_world.to_3x3() @ Vector((0, 0, 1))
        # SketchUp (-0.45, -0.55, 0.70) normalised: sun to the south-west, above the horizon
        if not (to_sun.x < 0 and to_sun.y < 0 and to_sun.z > 0.6):
            fails.append(f"sun direction wrong {tuple(round(v, 2) for v in to_sun)}")
    if r["bevels"] < 1:
        fails.append("no bevels")
    for inst in [o for o in bpy.data.objects if o.name.startswith("test_cube (asset)")]:
        if abs(inst.matrix_world.translation.z - 0.3) > 1e-4:
            fails.append("asset not standing on the proxy bottom")
    for p in [o for o in bpy.data.objects if o.get("mz_proxy")]:
        size = [max(c[i] for c in p.bound_box) - min(c[i] for c in p.bound_box) for i in range(3)]
        # 600 mm in SketchUp -> 0.600 m to 0.01 mm (plan size; the test mock draws no box sides)
        if any(abs(v - 0.6) > 1e-5 for v in size[:2]):
            fails.append(f"proxy size changed {size}")
        if not p.hide_render or any(not c.hide_render for c in p.children):
            fails.append("proxy still renders")
    print("FAIL: " + "; ".join(fails) if fails else "OK")
    return 1 if fails else 0


if __name__ == "__main__":
    sys.exit(main())
