"""The Design DNA library on disk: analyses, project DNA and the style files. Standard library only.

    analysis/<project>/<image>.json    one per reference image (source of truth)
    analysis/<project>/design_dna.json patterns shared by the images of the project
    styles/<style_key>.json            one file per style, accumulated over every project

Everything but the analyses is recomputed from them, so rebuilding never duplicates anything.
Hand-written fields ("patterns" in design_dna.json, "rules" in a style file) are kept.
The folder is the repository root, or SKETCHUP_MCP_DNA_ROOT. Command line: python scripts/build_design_dna.py
"""
import glob
import json
import os
import statistics
from collections import Counter, defaultdict

REPO = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
SCHEMA_DNA = "mzory.design_dna/0.1-draft"
SCHEMA_STYLE = "mzory.style/0.1-draft"


def root():
    return os.path.abspath(os.environ.get("SKETCHUP_MCP_DNA_ROOT") or REPO)


def load(project=None):
    pat = os.path.join(root(), "analysis", project or "*", "*.json")
    out = []
    for p in sorted(glob.glob(pat)):
        if os.path.basename(p).startswith(("design_dna", "_")):
            continue
        with open(p, encoding="utf-8") as fh:
            d = json.load(fh)
        if "image" in d:
            out.append(d)
    return out


def v(x):
    return x.get("value") if isinstance(x, dict) and "value" in x else x


def num(x):
    x = v(x)
    return x if isinstance(x, (int, float)) and not isinstance(x, bool) and x else None


def rng(values):
    vals = [x for x in values if x is not None]
    if not vals:
        return None
    return {"min": min(vals), "median": statistics.median(vals), "max": max(vals), "n": len(vals)}


def palette_by_role(docs):
    roles = defaultdict(list)
    for d in docs:
        for p in d.get("palette", []):
            roles[p["role"]].append({"image": d["image"]["id"], "name": p["name"], "hex_material": p.get("hex_material"),
                                     "hex_sampled": p["hex_sampled"], "share_pct": p.get("share_pct"),
                                     "material": p.get("material"), "finish": p.get("finish")})
    return dict(roles)


def words(texts, top=12):
    stop = set("a an the and or of with on in to at by for as is are from into over under each one two its it be".split())
    c = Counter()
    for t in texts:
        for w in str(t).lower().replace("/", " ").replace(",", " ").replace(";", " ").split():
            w = w.strip(".()[]:'\"+-")
            if len(w) > 3 and w not in stop and not w.isdigit():
                c[w] += 1
    return [w for w, _ in c.most_common(top)]


def lighting_summary(docs):
    lm = [d["lighting"]["lumen_method"] for d in docs if d.get("lighting") and d["lighting"].get("lumen_method")]
    layers = Counter()
    for d in docs:
        for layer, items in ((d.get("lighting") or {}).get("layers") or {}).items():
            if items and any(v(i) not in ("-", None) for i in items):
                layers[layer] += 1
    ccts = Counter(str(v(d["lighting"].get("cct_k"))) for d in docs if d.get("lighting"))
    return {"images_with_lighting": len(lm), "layers_used": dict(layers), "cct_k": dict(ccts),
            "target_lux": dict(Counter(x.get("target_lux") for x in lm)),
            "power_density_w_m2": rng([x.get("power_density_w_m2") for x in lm]),
            "downlight_equivalent_per_m2": rng([round(x["fixtures"] / (x["inputs"]["L_mm"] * x["inputs"]["W_mm"] / 1e6), 2)
                                                for x in lm if x.get("fixtures")])}


def furniture_summary(docs):
    by_type = defaultdict(list)
    for d in docs:
        for f in d.get("furniture", []):
            dims = v(f.get("dims_mm")) or {}
            by_type[f["type"]].append({"image": d["image"]["id"], "count": f.get("count"), "dims_mm": dims, "style": f.get("style")})
    return {k: {"images": len(x), "examples": x} for k, x in sorted(by_type.items(), key=lambda kv: -len(kv[1]))}


def kitchen_summary(docs):
    ks = [d for d in docs if d.get("kitchen")]
    if not ks:
        return None
    tri = [d["kitchen"]["work_triangle"]["result"] for d in ks if d["kitchen"].get("work_triangle")]
    return {"layouts": [{"image": d["image"]["id"], "layout": v(d["kitchen"]["layout"])} for d in ks],
            "triangle_total_mm": rng([t.get("total_mm") for t in tri]),
            "triangle_ok": sum(1 for t in tri if t.get("ok")), "triangle_checked": len(tri),
            "note": "triangle positions are estimated from images (low confidence); use check on real plans"}


def facade_summary(docs):
    fs = [d for d in docs if d.get("facade")]
    if not fs:
        return None
    return {"storeys": dict(Counter(v(d["facade"].get("storeys")) for d in fs)),
            "storey_height_mm": rng([num(d["facade"].get("storey_height_mm")) for d in fs]),
            "symmetry": [{"image": d["image"]["id"], "value": v(d["facade"].get("axes_symmetry"))} for d in fs],
            "orders": [{"image": d["image"]["id"], "order": v((d.get("columns_ornament") or {}).get("classical_order"))}
                       for d in fs if v((d.get("columns_ornament") or {}).get("classical_order"))]}


def profiles_summary(docs):
    c = Counter()
    for d in docs:
        for p in d.get("profiles", []):
            c[p.get("preset") or p["name"]] += 1
    return dict(c)


def build_project(project):
    docs = load(project)
    if not docs:
        return None
    path = os.path.join(root(), "analysis", project, "design_dna.json")
    keep = {}
    if os.path.isfile(path):
        with open(path, encoding="utf-8") as fh:
            keep = {k: x for k, x in json.load(fh).items() if k in ("patterns", "notes")}
    rooms = [d.get("room") or {} for d in docs]
    dna = {"schema": SCHEMA_DNA, "project": project, "images": [d["image"]["id"] for d in docs],
           "styles": dict(Counter(d["style"]["style_key"] for d in docs)),
           "palette_by_role": palette_by_role(docs),
           "frequent_words": {"materials": words(p.get("material") for d in docs for p in d.get("palette", [])),
                              "concepts": words(v(d["style"].get("concept")) for d in docs)},
           "room_mm": {"length": rng([num(r.get("length_mm")) for r in rooms]), "width": rng([num(r.get("width_mm")) for r in rooms]),
                       "ceiling_height": rng([num(r.get("ceiling_height_mm")) for r in rooms])},
           "lighting": lighting_summary(docs), "furniture": furniture_summary(docs), "kitchen": kitchen_summary(docs),
           "facade": facade_summary(docs), "profiles": profiles_summary(docs),
           "honesty": {"note": "every number above comes from per-image values that carry their own tag (visible / inferred / "
                               "assumed) and confidence; read them in the image analyses before using a value as fact"}}
    dna.update(keep)
    with open(path, "w", encoding="utf-8", newline="\n") as fh:
        json.dump(dna, fh, ensure_ascii=False, indent=1)
    return path


def build_styles():
    docs = load()
    by_style = defaultdict(list)
    for d in docs:
        by_style[d["style"]["style_key"]].append(d)
    os.makedirs(os.path.join(root(), "styles"), exist_ok=True)
    out = []
    for key, ds in sorted(by_style.items()):
        path = os.path.join(root(), "styles", key + ".json")
        keep = {}
        if os.path.isfile(path):
            with open(path, encoding="utf-8") as fh:
                keep = {k: x for k, x in json.load(fh).items() if k == "rules"}
        st = {"schema": SCHEMA_STYLE, "style_key": key,
              "names": sorted({v(d["style"]["name"]) for d in ds}),
              "images": [{"project": d["image"]["project"], "id": d["image"]["id"]} for d in ds],
              "concepts": [v(d["style"]["concept"]) for d in ds],
              "why_it_works": sorted({v(w) for d in ds for w in d["style"].get("why_it_works", [])}),
              "palette_by_role": palette_by_role(ds), "lighting": lighting_summary(ds),
              "furniture_types": sorted({f["type"] for d in ds for f in d.get("furniture", [])}),
              "profiles": profiles_summary(ds),
              "materials": sorted({p.get("material") for d in ds for p in d.get("palette", []) if p.get("material")})}
        st.update(keep)
        with open(path, "w", encoding="utf-8", newline="\n") as fh:
            json.dump(st, fh, ensure_ascii=False, indent=1)
        out.append(path)
    return out


def build_all():
    base = os.path.join(root(), "analysis")
    dna = [build_project(p) for p in projects()] if os.path.isdir(base) else []
    return [x for x in dna if x], build_styles()


def projects():
    base = os.path.join(root(), "analysis")
    return sorted(p for p in os.listdir(base) if os.path.isdir(os.path.join(base, p))) if os.path.isdir(base) else []


def style_keys():
    return sorted(os.path.splitext(os.path.basename(p))[0] for p in glob.glob(os.path.join(root(), "styles", "*.json")))


def read_json(*parts):
    """JSON under the library folder, or None when there is no such file."""
    path = os.path.join(root(), *parts)
    if not os.path.isfile(path):
        return None
    with open(path, encoding="utf-8") as fh:
        return json.load(fh)
