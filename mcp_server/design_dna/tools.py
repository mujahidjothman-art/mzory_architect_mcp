"""The ten Design DNA tools: Pydantic inputs, Arabic messages, and the calls to SketchUp.

`handle(name, args, call_sketchup)` returns (result, is_error). Nothing is sent to SketchUp, and no file is
written, before the input has been validated.
"""
from __future__ import annotations

import difflib
import json
import math
import os
from typing import Any, Literal, Optional

from pydantic import BaseModel, ConfigDict, Field, ValidationError, field_validator, model_validator

from . import kitchen, layout, library, lighting, report, tool_defs
from .models import SCHEMA_ANALYSIS, TAG_AR, Profile
from .palette import ROLE_ORDER, shade, slug, texture_kinds
from .validation import arabic_errors, validate

Point = tuple[float, float]
VIGNOLA_MODULES = {"tuscan": 14, "doric": 16, "ionic": 18, "corinthian": 20, "composite": 20}  # column height in modules


class ToolError(Exception):
    """A message for the user, in Arabic."""


class Input(BaseModel):
    model_config = ConfigDict(extra="forbid")


# ------------------------------------------------------------------ inputs
class SaveAnalysis(Input):
    analysis: dict[str, Any]
    overwrite: bool = False


class ListStyles(Input):
    project: Optional[str] = None


class GetStyleDna(Input):
    style_key: Optional[str] = None
    project: Optional[str] = None
    image: Optional[str] = None

    @model_validator(mode="after")
    def _one(self):
        if not (self.style_key or self.project or self.image):
            raise ValueError("حدّد واحداً: style_key (طراز) أو project (مشروع) أو image (صورة).")
        return self


class Source(Input):
    kind: Literal["downlight", "track_spot", "linear", "cove", "pendant"]
    count: int = Field(default=1, ge=1, le=500)
    lumens: Optional[float] = Field(default=None, gt=0)
    length_m: Optional[float] = Field(default=None, gt=0)
    lm_per_m: Optional[float] = Field(default=None, gt=0)

    @model_validator(mode="after")
    def _output(self):
        if not self.lumens and not (self.length_m and self.lm_per_m):
            raise ValueError("أعطِ خرج الضوء: lumens لكل وحدة، أو length_m مع lm_per_m للشريط.")
        return self


class CalculateLighting(Input):
    length_mm: float = Field(ge=500, le=60000)
    width_mm: float = Field(ge=500, le=60000)
    ceiling_height_mm: float = Field(ge=2000, le=20000)
    room_type: Literal[tuple(lighting.TARGETS)] = "living"
    target_lux: Optional[float] = Field(default=None, gt=0, le=3000)
    luminaire_lumens: float = Field(default=800, ge=50)
    luminaire_watts: float = Field(default=9, gt=0)
    reflectance: Literal["light", "medium", "dark"] = "light"
    maintenance_factor: float = Field(default=0.8, ge=0.3, le=1)
    work_plane_mm: Optional[float] = Field(default=None, ge=0)
    max_shr: float = Field(default=1.5, ge=0.5, le=3)
    suspension_mm: float = Field(default=0, ge=0)
    origin: Point = (0, 0)
    scheme: Optional[list[Source]] = None


class Room(Input):
    length_mm: Optional[float] = Field(default=None, gt=500)
    width_mm: Optional[float] = Field(default=None, gt=500)
    origin: Point = (0, 0)
    polygon: Optional[list[Point]] = Field(default=None, min_length=3)

    @model_validator(mode="after")
    def _shape(self):
        if not self.polygon and not (self.length_mm and self.width_mm):
            raise ValueError("أعطِ أبعاد الغرفة: length_mm و width_mm، أو polygon لزواياها.")
        return self

    def corners(self):
        if self.polygon:
            return [tuple(p) for p in self.polygon]
        x, y = self.origin
        return [(x, y), (x + self.length_mm, y), (x + self.length_mm, y + self.width_mm), (x, y + self.width_mm)]


class Item(Input):
    type: Literal[tuple(tool_defs.FURNITURE)]
    id: Optional[str] = None
    name: Optional[str] = None
    x: float
    y: float
    w: float = Field(gt=0, le=20000)
    d: float = Field(gt=0, le=20000)
    h: float = Field(default=800, gt=0, le=10000)
    rotation_deg: float = 0
    tv_size_in: Optional[float] = Field(default=None, gt=10, le=150)


class Opening(Input):
    a: Point
    b: Point
    name: Optional[str] = None

    @model_validator(mode="after")
    def _width(self):
        if math.dist(self.a, self.b) < 300:
            raise ValueError("عرض الفتحة أقل من 30 سم: a و b هما حافتا الباب أو الشباك على خط الجدار.")
        return self


class Door(Opening):
    swing: Literal["in", "out", "sliding"] = "in"
    leaves: int = Field(default=1, ge=1, le=2)


class Window(Opening):
    sill_mm: float = Field(default=900, ge=0)


class CheckLayout(Input):
    room: Room
    items: Optional[list[Item]] = None
    doors: list[Door] = []
    windows: list[Window] = []
    focal_point: Optional[Point] = None
    approach_mm: float = Field(default=600, ge=0, le=2000)
    walkway_min_mm: float = Field(default=600, ge=400, le=2000)
    from_model: bool = False
    level_mm: float = 0

    @model_validator(mode="after")
    def _items(self):
        if not self.items and not self.from_model:
            raise ValueError("أعطِ قائمة الأثاث items، أو from_model = true لقراءتها من سكتش أب.")
        return self


class CheckKitchen(Input):
    sink: Optional[Point] = None
    cooktop: Optional[Point] = None
    fridge: Optional[Point] = None
    aisle_mm: Optional[float] = Field(default=None, gt=0)
    cooks: int = Field(default=1, ge=1, le=4)
    island_blocks_leg: bool = False
    worktop_height_mm: Optional[float] = Field(default=None, gt=0)
    wall_unit_bottom_mm: Optional[float] = Field(default=None, gt=0)
    hood_bottom_mm: Optional[float] = Field(default=None, gt=0)
    cooktop_type: Literal["gas", "induction"] = "gas"
    base_depth_mm: Optional[float] = Field(default=None, gt=0)
    wall_unit_depth_mm: Optional[float] = Field(default=None, gt=0)
    stool_seat_mm: Optional[float] = Field(default=None, gt=0)
    counter_height_mm: Optional[float] = Field(default=None, gt=0)

    @model_validator(mode="after")
    def _something(self):
        pts = [self.sink, self.cooktop, self.fridge]
        if any(pts) and not all(pts):
            raise ValueError("مثلث العمل يحتاج النقاط الثلاث معاً: sink و cooktop و fridge.")
        if not any(pts) and not any(getattr(self, k) for k in ("aisle_mm", "worktop_height_mm", "wall_unit_bottom_mm", "hood_bottom_mm",
                                                               "base_depth_mm", "wall_unit_depth_mm", "stool_seat_mm")):
            raise ValueError("لا يوجد ما يُفحص: أعطِ نقاط مثلث العمل أو ارتفاعاً أو عمقاً واحداً على الأقل.")
        return self


class CreateColumn(Input):
    order: Literal[tuple(tool_defs.ORDERS)]
    diameter_mm: Optional[float] = Field(default=None, ge=120, le=3000)
    height_mm: Optional[float] = Field(default=None, ge=800, le=30000)
    positions: list[tuple[float, float, float]] = Field(default=[(0, 0, 0)], min_length=1, max_length=40)
    pedestal: bool = False
    fluted: bool = True
    entasis: bool = True
    material: str = "stone_limestone"
    rotation_deg: float = 0

    @model_validator(mode="after")
    def _proportion(self):
        k = VIGNOLA_MODULES[self.order] / 2.0
        if not self.diameter_mm and not self.height_mm:
            raise ValueError("أعطِ قطر العمود diameter_mm أو ارتفاعه height_mm، والآخر يُحسب من نسب Vignola.")
        if self.diameter_mm and self.height_mm and abs(self.height_mm / self.diameter_mm - k) > 0.05 * k:
            raise ValueError(f"النسبة لا تطابق الطراز: العمود {self.order} ارتفاعه {k:g} أمثال قطره (Vignola). للقطر "
                             f"{self.diameter_mm:g} مم الارتفاع {self.diameter_mm * k:.0f} مم، وللارتفاع {self.height_mm:g} مم القطر "
                             f"{self.height_mm / k:.0f} مم. أعطِ أحدهما فقط.")
        return self


class CreateMolding(Input):
    path: list[Point] = Field(min_length=2, max_length=500)
    z_mm: float
    points_cm: Optional[list[Point]] = Field(default=None, min_length=3, max_length=400)
    preset: Optional[Literal[tuple(tool_defs.PRESETS)]] = None
    module_mm: Optional[float] = Field(default=None, gt=0)
    scale: float = Field(default=1.0, gt=0.05, le=10)
    from_image: Optional[str] = None
    profile_name: Optional[str] = None
    closed: Optional[bool] = None
    side: Optional[Literal["outside", "inside", "right", "left"]] = None
    material: str = "stucco_ornament"
    name: str = "Moulding"

    @model_validator(mode="after")
    def _section(self):
        given = [k for k in ("points_cm", "preset", "from_image") if getattr(self, k)]
        if len(given) != 1:
            raise ValueError("حدّد مصدراً واحداً للمقطع: points_cm أو preset أو from_image"
                             + (f" (وصل: {' و '.join(given)})." if given else "."))
        if self.closed is None:
            self.closed = len(self.path) >= 3
        if self.closed and len(self.path) < 3:
            raise ValueError("المسار المغلق يحتاج 3 نقاط على الأقل.")
        allowed = ("outside", "inside") if self.closed else ("right", "left")
        if self.side is None:
            self.side = allowed[0]
        if self.side not in allowed:
            raise ValueError(f"side = {self.side} لا يناسب مساراً {'مغلقاً' if self.closed else 'مفتوحاً'}: المسموح {' أو '.join(allowed)}.")
        return self


class PlaceFurniture(Input):
    type: Literal[tuple(tool_defs.FURNITURE)]
    x: float
    y: float
    z: float = 0
    w: float = Field(ge=50, le=20000)
    d: float = Field(ge=10, le=20000)
    h: float = Field(ge=3, le=10000)
    rotation_deg: float = 0
    shape: Literal["rect", "round", "oval"] = "rect"
    lod: Literal[1, 3] = 3
    name: Optional[str] = None
    material: Optional[str] = None
    accent_material: Optional[str] = None
    style_key: Optional[str] = None
    source_image: Optional[str] = None
    tag: Optional[Literal["visible", "inferred", "assumed"]] = None
    confidence: Optional[float] = Field(default=None, ge=0, le=1)
    options: dict[str, Any] = {}


class Colour(Input):
    role: Literal["primary", "secondary", "accent"]
    name: str = Field(min_length=1)
    hex: str
    material: Optional[str] = None
    alpha: Optional[float] = Field(default=None, ge=0, le=1)

    @field_validator("hex")
    @classmethod
    def _hex(cls, v):
        from .models import _hex
        return _hex(v, "hex")


class ApplyPalette(Input):
    image: Optional[str] = None
    style_key: Optional[str] = None
    palette: Optional[list[Colour]] = Field(default=None, min_length=1, max_length=12)
    textures: bool = True
    prefix: Optional[str] = None

    @model_validator(mode="after")
    def _one(self):
        if sum(1 for v in (self.image, self.style_key, self.palette) if v) != 1:
            raise ValueError("حدّد مصدراً واحداً للألوان: image أو style_key أو palette.")
        return self


class BuildColorSystem(Input):
    folder: str = Field(min_length=1)
    families: Optional[int] = Field(default=None, ge=1, le=8)
    save: bool = True
    apply: bool = False
    family: Optional[str] = None


INPUTS = {"save_analysis": SaveAnalysis, "list_styles": ListStyles, "get_style_dna": GetStyleDna,
          "calculate_lighting": CalculateLighting, "check_layout": CheckLayout, "check_kitchen": CheckKitchen,
          "create_column": CreateColumn, "create_molding": CreateMolding, "place_furniture": PlaceFurniture,
          "apply_palette": ApplyPalette, "build_color_system": BuildColorSystem}


# ------------------------------------------------------------------ library helpers
def _unknown(what, key, known):
    near = difflib.get_close_matches(key, known, n=3, cutoff=0.4)
    raise ToolError(f"{what} غير موجود: {key}. " + (f"هل تقصد: {'، '.join(near)}؟ " if near else "") +
                    (f"الموجود: {'، '.join(known[:30])}." if known else "المكتبة فارغة: احفظ تحليلاً أولاً بـ save_analysis."))


def _images():
    return {d["image"]["id"]: d for d in library.load()}


def _image(image_id):
    docs = _images()
    if image_id not in docs:
        _unknown("تحليل الصورة", image_id, sorted(docs))
    return docs[image_id]


def _style(key):
    st = library.read_json("styles", key + ".json") if key in library.style_keys() else None
    if st is None:
        _unknown("الطراز", key, library.style_keys())
    return st


# ------------------------------------------------------------------ handlers
def save_analysis(a, _call):
    data = dict(a.analysis)
    data.setdefault("schema", SCHEMA_ANALYSIS)
    img = data.get("image") if isinstance(data.get("image"), dict) else {}
    filled = []
    if not data.get("palette_sampled") and img.get("file"):
        src = os.path.join(library.root(), *str(img["file"]).split("/"))
        if os.path.isfile(src) and os.path.realpath(src).startswith(os.path.realpath(library.root())):
            try:
                from .palette import sample
                data["palette_sampled"] = sample(src)
                filled.append("palette_sampled: قيست الألوان السائدة من بكسلات الصورة.")
            except ImportError:
                pass  # Pillow is optional
    res = validate(data, "analysis")
    if not res["ok"]:
        raise ToolError("لم يُحفظ شيء، لأن التحليل فيه " + f"{len(res['errors'])} خطأ:\n" +
                        "\n".join(f"- {e['path']}: {e['message']}" for e in res["errors"][:25]))
    project, image_id = data["image"]["project"], data["image"]["id"]
    other = _images().get(image_id)
    if other and other["image"]["project"] != project:
        raise ToolError(f"المعرّف {image_id} مستخدم في مشروع آخر ({other['image']['project']}): اختر معرّفاً مختلفاً للصورة.")
    folder = os.path.join(library.root(), "analysis", project)
    path = os.path.join(folder, image_id + ".json")
    if os.path.exists(path) and not a.overwrite:
        raise ToolError(f"يوجد تحليل محفوظ لهذه الصورة: analysis/{project}/{image_id}.json. لاستبداله مرّر overwrite = true.")
    new_style = data["style"]["style_key"] not in library.style_keys()
    os.makedirs(folder, exist_ok=True)
    with open(path, "w", encoding="utf-8", newline="\n") as fh:
        json.dump(data, fh, ensure_ascii=False, indent=1)
    md = report.write_report(path)
    library.build_all()
    tags = _count_tags(data)
    return {"saved": os.path.relpath(path, library.root()).replace("\\", "/"),
            "report": os.path.relpath(md, library.root()).replace("\\", "/"),
            "style_key": data["style"]["style_key"], "new_style": new_style, "filled": filled, "values": tags,
            "summary": f"حُفظ تحليل {image_id}: {tags['visible']} قيمة [مرئي]، {tags['inferred']} [مستنتج]، {tags['assumed']} [افتراض]."
                       + (" وأُضيف طراز جديد إلى المكتبة." if new_style else " وحُدّث الطراز الموجود.")}


def _count_tags(x):
    n = {"visible": 0, "inferred": 0, "assumed": 0}

    def walk(v):
        if isinstance(v, dict):
            if v.get("tag") in n:
                n[v["tag"]] += 1
            for q in v.values():
                walk(q)
        elif isinstance(v, list):
            for q in v:
                walk(q)
    walk(x)
    return n


def list_styles(a, _call):
    projects = {p: len(library.load(p)) for p in library.projects()}
    if a.project and a.project not in projects:
        _unknown("المشروع", a.project, sorted(projects))
    out = []
    for key in library.style_keys():
        st = library.read_json("styles", key + ".json")
        if a.project and not any(i["project"] == a.project for i in st["images"]):
            continue
        out.append({"style_key": key, "name": " / ".join(st["names"]), "images": [f"{i['project']}/{i['id']}" for i in st["images"]],
                    "main_colours": [p.get("hex_material") or p["hex_sampled"] for p in st["palette_by_role"].get("primary", [])][:4],
                    "has_rules": bool(st.get("rules"))})
    return {"styles": out, "projects": projects, "summary": f"{len(out)} طراز من {sum(projects.values())} صورة في {len(projects)} مشاريع."}


def get_style_dna(a, _call):
    if a.image:
        d = _image(a.image)
        keep = {k: d.get(k) for k in ("image", "scale", "room", "style", "palette", "palette_note", "materials", "furniture", "layout",
                                      "lighting", "ceiling", "kitchen", "facade", "columns_ornament", "profiles", "exterior") if d.get(k)}
        return dict(keep, files={"analysis": f"analysis/{d['image']['project']}/{a.image}.json"}, honesty=HONESTY)
    if a.style_key:
        st = _style(a.style_key)
        docs = _images()
        st = dict(st, furniture=[dict({"image": i["id"]}, **{k: f.get(k) for k in ("type", "count", "style", "dims_mm")})
                                 for i in st["images"] if i["id"] in docs for f in docs[i["id"]].get("furniture", [])],
                  ceilings=[{"image": i["id"], "levels": docs[i["id"]]["ceiling"].get("levels"), "details": docs[i["id"]]["ceiling"].get("details")}
                            for i in st["images"] if docs.get(i["id"], {}).get("ceiling")],
                  profiles_available=[{"image": i["id"], "name": p["name"], "tag": p["tag"]} for i in st["images"] if i["id"] in docs
                                      for p in docs[i["id"]].get("profiles", [])], honesty=HONESTY)
        st.pop("schema", None)
        return st
    if a.project not in library.projects():
        _unknown("المشروع", a.project, library.projects())
    dna = library.read_json("analysis", a.project, "design_dna.json")
    if dna is None:
        raise ToolError(f"المشروع {a.project} ليس له design_dna.json بعد: احفظ تحليلاً واحداً على الأقل بـ save_analysis.")
    return dict(dna, honesty=HONESTY)


HONESTY = ("كل قيمة تحمل وسمها: " + "، ".join(f"{t} = {k}" for k, t in TAG_AR.items()) +
           ". انقل الوسم إلى المستخدم، ولا تقدّم [افتراض] أو [مستنتج] كأنه حقيقة مقيسة.")


def calculate_lighting(a, _call):
    args = a.model_dump()
    args["scheme"] = [s for s in args["scheme"]] if args["scheme"] else None
    r = lighting.calculate(**args)
    dl = r["downlights"]
    txt = (f"المطلوب {r['target_lux']:g} لوكس على {r['room']['area_m2']:g} م² = {r['required_lm']} لومن. بالسبوتات: {dl['fixtures']} وحدة "
           f"({dl['rows']}×{dl['cols']}) تعطي {dl['achieved_lux']:g} لوكس.")
    alt = r["linear_cove_alternative"]
    if alt:
        txt += (f" البديل: إنارة مخفية {alt['cove']['length_m']:g} م + خطّان طول كل منهما {alt['linear']['length_each_m']:g} م = "
                f"{alt['total_lux']:g} لوكس" + ("." if alt["meets_target"] else " (أقل من الهدف: أضف سبوتات)."))
    if r.get("scheme"):
        s = r["scheme"]
        txt += f" المخطط المعطى يعطي {s['total_lux']:g} لوكس: " + ("يحقق الهدف." if s["meets_target"]
                                                                    else f"ينقصه {s['missing_lux']:g} لوكس (≈{s['extra_downlights']} سبوت إضافي).")
    r["summary"] = txt
    r["honesty"] = "قيمة اللوكس للبيوت توصية تصميمية وليست حدّاً إلزامياً: EN 12464-1 لأماكن العمل فقط."
    return r


MODEL_TYPES = [("sofa", "sofa"), ("armchair", "armchair"), ("coffee table", "coffee_table"), ("bed ", "bed"), ("wardrobe", "wardrobe"),
               ("tv unit", "tv_unit"), ("rug", "rug"), ("dining", "dining_table"), ("nightstand", "nightstand"), ("bookshelf", "bookshelf"),
               ("chandelier", "chandelier"), ("curtain", "curtain"), ("mirror", "mirror"), ("planter", "plant"), ("floor lamp", "floor_lamp"),
               ("chair", "chair")]


def _from_model(a, call, room):
    scan = call("qc_scan", {})
    items, skipped = [], 0
    for f in scan.get("furniture", []):
        b = f.get("bounds_mm")
        if not b or "local_size_mm" not in f:
            raise ToolError("إضافة سكتش أب أقدم من هذا الخادم: ثبّت الإضافة 1.3.0 وأعد تشغيل سكتش أب.")
        if not a.level_mm - 300 <= b["min"][2] <= a.level_mm + 1800:
            skipped += 1
            continue
        m = f.get("mzory") or {}
        if m.get("type"):
            it = {"type": m["type"], "x": f["origin_mm"][0], "y": f["origin_mm"][1], "w": m["width_mm"], "d": m["depth_mm"], "h": m["height_mm"]}
        else:
            name = (f.get("name") or f.get("definition") or "").lower() + " "
            it = {"type": next((t for word, t in MODEL_TYPES if word in name), "other"), "x": f["center_mm"][0], "y": f["center_mm"][1],
                  "w": f["local_size_mm"][0], "d": f["local_size_mm"][1], "h": f["local_size_mm"][2]}
        if not layout.inside((it["x"], it["y"]), room):
            skipped += 1
            continue
        it.update(id=str(f["id"]), name=f.get("name") or it["type"], rotation_deg=f.get("rotation_deg", 0))
        items.append(it)
    doors = []
    for dr in scan.get("doors", []):
        mn, mx = dr["bounds_mm"]["min"], dr["bounds_mm"]["max"]
        if abs(mn[2] - a.level_mm) > 400:
            continue
        c = ((mn[0] + mx[0]) / 2, (mn[1] + mx[1]) / 2)
        w = max(mx[0] - mn[0], mx[1] - mn[1])
        for p, q in layout.edges(room):
            L = math.dist(p, q)
            u = ((q[0] - p[0]) / L, (q[1] - p[1]) / L)
            t = (c[0] - p[0]) * u[0] + (c[1] - p[1]) * u[1]
            if layout.dist_to_segment(c, p, q) <= 350 and w / 2 - 50 <= t <= L - w / 2 + 50:
                doors.append({"a": (p[0] + u[0] * (t - w / 2), p[1] + u[1] * (t - w / 2)), "b": (p[0] + u[0] * (t + w / 2), p[1] + u[1] * (t + w / 2)),
                              "swing": "in", "leaves": 2 if w >= 1100 else 1, "name": dr.get("name")})
                break
    return items, doors, skipped


def check_layout(a, call):
    room = a.room.corners()
    items = [{k: v for k, v in i.model_dump().items() if v is not None} for i in a.items or []]
    doors = [d.model_dump() for d in a.doors]
    notes = []
    if a.from_model:
        found, model_doors, skipped = _from_model(a, call, room)
        items += found
        if not doors and model_doors:
            doors = model_doors
            notes.append(f"{len(doors)} باب من النموذج: اتجاه الفتح غير مسجّل فيه، ففُحص كأنه يفتح إلى داخل الغرفة.")
        notes.append(f"قُرئت {len(found)} قطعة من سكتش أب" + (f"، وتُركت {skipped} خارج هذه الغرفة أو الطابق." if skipped else "."))
        if not items:
            raise ToolError("لا يوجد أثاث داخل حدود هذه الغرفة في النموذج: راجع room و level_mm.")
    if not doors:
        notes.append("لم تُعطَ أبواب: لم يُفحص مسار الأبواب ولا الممرات.")
    r = layout.check(room, items, doors, [w.model_dump() for w in a.windows], a.focal_point, a.approach_mm, a.walkway_min_mm)
    r["notes"] = notes
    return r


def check_kitchen(a, _call):
    return kitchen.check(**a.model_dump())


def _ids(res):
    return [c.get("id") for c in (res or {}).get("created", [])]


def create_column(a, call):
    k = VIGNOLA_MODULES[a.order] / 2.0
    h = a.height_mm or a.diameter_mm * k
    ids, res = [], {}
    for p in a.positions:
        res = call("build", {"builder": "classical_column", "params": {
            "order": a.order, "height": round(h, 1), "origin": list(p), "pedestal": a.pedestal, "fluted": a.fluted, "entasis": a.entasis,
            "material": a.material, "rotation": a.rotation_deg}})
        ids += _ids(res)
    return {"created": ids, "order": a.order, "diameter_mm": round(h / k), "height_mm": round(h), "module_mm": round(h / k / 2, 1),
            "ratio": f"1:{k:g}", "notes": res.get("notes", []), "warnings": res.get("warnings", []), "source": "Vignola, Regola delli cinque ordini (1562)",
            "summary": f"{len(ids)} عمود {a.order}: القطر {h / k:.0f} مم والارتفاع {h:.0f} مم (نسبة 1:{k:g} حسب Vignola)."}


def _section(a):
    """(points in cm, where they come from, tag)"""
    if a.points_cm:
        return [tuple(p) for p in a.points_cm], "points_cm", None
    if a.preset:
        from ornament import profiles
        if a.preset.endswith("_cornice") and not a.preset.startswith("neoclassical") or a.preset in ("three_fascia_architrave", "attic_base"):
            if not a.module_mm:
                raise ToolError(f"المقطع {a.preset} نسبه بالموديول: أعطِ module_mm (= نصف قطر العمود من الأسفل، مثلاً 225 لعمود قطره 45 سم).")
        pts = profiles.preset(a.preset, module_mm=a.module_mm or 0)
        return [(u / 10, v / 10) for u, v in pts], f"preset {a.preset}" + (f", module {a.module_mm:g} mm" if a.module_mm else ""), None
    d = _image(a.from_image)
    names = [p["name"] for p in d.get("profiles", [])]
    if not names:
        raise ToolError(f"تحليل {a.from_image} لا يحتوي مقاطع محفوظة.")
    hit = [p for p in d["profiles"] if not a.profile_name or a.profile_name.lower() in p["name"].lower()]
    if not hit:
        _unknown("المقطع", a.profile_name, names)
    if len(hit) > 1 and a.profile_name is None:
        raise ToolError(f"في تحليل {a.from_image} أكثر من مقطع. حدّد profile_name من: {'، '.join(names)}.")
    p = hit[0]
    return [tuple(q) for q in p["points"]], f"{a.from_image}: {p['name']}", {"tag": p["tag"], "confidence": p["confidence"], "path": p.get("path")}


def create_molding(a, call):
    pts, source, honesty = _section(a)
    pts = [(x * a.scale, y * a.scale) for x, y in pts]
    _parse(Profile, {"name": a.name, "points": pts, "tag": "assumed", "confidence": 1}, "المقطع غير صالح")
    path = [tuple(p) for p in a.path]
    if a.closed and math.dist(path[0], path[-1]) < 1:
        path = path[:-1]
    if any(math.dist(p, q) < 1 for p, q in zip(path, path[1:])):
        raise ToolError("المسار فيه نقطتان متتاليتان متطابقتان.")
    # The builder projects the section to the right of the travel direction = outside of a counter-clockwise loop.
    if a.closed:
        area = sum(p[0] * q[1] - q[0] * p[1] for p, q in zip(path, path[1:] + path[:1]))
        if abs(area) < 1:
            raise ToolError("المسار المغلق مساحته صفر: النقاط على خط واحد.")
        if (area > 0) != (a.side == "outside"):
            path.reverse()
    elif a.side == "left":
        path.reverse()
    res = call("build", {"builder": "sweep_moulding", "params": {
        "shape": "path", "custom_profile": [[round(x * 10, 2), round(y * 10, 2)] for x, y in pts], "path": [list(p) for p in path],
        "closed": a.closed, "z": a.z_mm, "material": a.material, "name": a.name}})
    run = sum(math.dist(p, q) for p, q in zip(path, path[1:] + (path[:1] if a.closed else [])))
    xs, ys = [p[0] for p in pts], [p[1] for p in pts]
    out = {"created": _ids(res), "profile": source, "height_cm": round(max(ys) - min(ys), 1), "projection_cm": round(max(xs) - min(xs), 1),
           "length_m": round(run / 1000, 2), "side": a.side, "notes": res.get("notes", []), "warnings": res.get("warnings", []),
           "summary": f"كرنيش بارتفاع {max(ys) - min(ys):.1f} سم وبروز {max(xs) - min(xs):.1f} سم على مسار {run / 1000:.2f} م."}
    if honesty:
        out["honesty"] = honesty
        out["summary"] += f" المقطع من {source}، ووسمه {TAG_AR[honesty['tag']]} بثقة {honesty['confidence'] * 100:.0f}%."
    return out


# main and accent material when the caller names none: warm neutral cloths, real stone and wood
DEFAULT_MATERIALS = {
    "sofa": ("boucle #E9E1D3", "velvet #6E7B5E"), "loveseat": ("boucle #E9E1D3", "velvet #6E7B5E"), "armchair": ("velvet #8C6A55", "linen #D8CDBA"),
    "chaise": ("linen #D8CDBA", "velvet #6E7B5E"), "bed": ("boucle #E4D9C8", "velvet #6E7B5E"), "chair": ("velvet #7C8468", "walnut"),
    "pouf": ("velvet #B07A56", "walnut"), "coffee_table": ("marble_carrara", "walnut"), "side_table": ("marble_nero", "walnut"),
    "dining_table": ("walnut", "walnut"), "rug": ("boucle #DDD3C2", "#8C7B6B"), "plant": ("#55704A", "#D8CFC2"), "floor_lamp": ("linen #E9DEC9", "brass_brushed"),
    "chandelier": ("glass_clear", "brass_brushed"), "pendant": ("#E9E3D8", "brass_brushed"), "mirror": ("mirror", "brass_brushed"),
    "curtain": ("linen #D9CDB8", "linen #D9CDB8"), "wall_art": ("#B5562F", "walnut")}


def _real_height(a, res):
    """A hanging lamp is made as long as it takes to reach the ceiling."""
    size = next((c["bounds_mm"]["size"] for c in res.get("created", []) if c.get("bounds_mm")), None)
    if a.type not in ("chandelier", "pendant") or not size or abs(size[2] - a.h) < 5:
        return ""
    return f" طولها الفعلي {size[2] / 10:.0f} سم لتصل إلى السقف."


def place_furniture(a, call):
    mat, acc = DEFAULT_MATERIALS.get(a.type, ("walnut", "oak"))
    if a.style_key:
        _style(a.style_key)
    if a.source_image:
        _image(a.source_image)
    meta = {k: v for k, v in (("style_key", a.style_key), ("source_image", a.source_image), ("tag", a.tag), ("confidence", a.confidence)) if v is not None}
    res = call("build", {"builder": "dna_furniture", "params": {
        "type": a.type, "position": [a.x, a.y, a.z], "rotation": a.rotation_deg, "size": [a.w, a.d, a.h], "shape": a.shape, "lod": a.lod,
        "name": a.name or "", "material": a.material or mat, "accent_material": a.accent_material or acc, "meta": meta, "options": a.options}})
    ar = layout.NAMES_AR.get(a.type, a.type)
    return {"created": _ids(res), "type": a.type, "size_mm": [a.w, a.d, a.h], "position_mm": [a.x, a.y, a.z], "rotation_deg": a.rotation_deg,
            "attributes": dict(meta, type=a.type), "notes": res.get("notes", []), "warnings": res.get("warnings", []),
            "summary": f"وُضعت {ar} بأبعاد {a.w / 10:g}×{a.d / 10:g}×{a.h / 10:g} سم" + (f"، ومقاسها {TAG_AR[a.tag]}." if a.tag else ".")
                       + _real_height(a, res)}


def _palette_source(a):
    """(entries, image id or None, label)"""
    if a.palette:
        return [{"role": c.role, "name": c.name, "hex_material": c.hex, "hex_sampled": c.hex, "material": c.material, "alpha": c.alpha}
                for c in a.palette], None, "custom"
    if a.image:
        return _image(a.image)["palette"], a.image, a.image.split("_")[0]
    st = _style(a.style_key)
    docs = _images()
    have = [docs[i["id"]] for i in st["images"] if i["id"] in docs]
    if not have:
        raise ToolError(f"الطراز {a.style_key} ليس له تحليلات صور محفوظة.")
    best = max(have, key=lambda d: sum(p["confidence"] for p in d["palette"]) / len(d["palette"]))
    return best["palette"], best["image"]["id"], a.style_key


TEXTURE_PX = 384


def _texture(textures, kind, hex_):
    """Texture file of that kind and colour: painted once (a few seconds), then reused."""
    path = os.path.join(textures.default_dir(), f"dna_{kind}_{hex_[1:].upper()}.png")
    if not os.path.isfile(path):
        part = path + ".part"  # an interrupted paint never leaves a broken file behind
        textures.make_texture(kind, part, hex_, shade(hex_, 0.72 if kind in ("wood", "marble") else 0.86), TEXTURE_PX, 7)
        os.replace(part, path)
    return path, textures.KINDS[kind][2]


def apply_palette(a, call):
    entries, image_id, label = _palette_source(a)
    prefix = (a.prefix or f"DNA {label}").strip()
    made, notes, used = [], [], set()
    for e in sorted(entries, key=lambda p: ROLE_ORDER[p["role"]]):
        hex_ = e.get("hex_material")
        if not hex_:
            if not e.get("material") or "led" in (e.get("material") or "").lower():
                notes.append(f"'{e['name']}' ضوء أو عنصر بلا مادة: لم تُنشأ له مادة.")
                continue
            hex_ = e["hex_sampled"]
            notes.append(f"'{e['name']}': لا يوجد لون نهاري مقدّر، فاستُخدم لون البكسلات (أغمق وأدفأ من الحقيقي).")
        name = f"{prefix} {e['role']} {slug(e['name'])}"
        while name in used:
            name += " b"
        used.add(name)
        args = {"name": name, "color": hex_}
        if e.get("alpha") is not None:
            args["alpha"] = e["alpha"]
        call("define_material", args)
        made.append({"material": name, "role": e["role"], "hex": hex_, "share_pct": e.get("share_pct"), "for": e.get("material"), "texture": None})
        if not a.textures:
            continue
        import textures
        for kind in texture_kinds(e.get("material"))[:3]:
            tname = f"{name} {kind}"
            path, tile = _texture(textures, kind, hex_)
            call("define_material", {"name": tname, "texture_path": path, "tile_mm": tile})
            made.append({"material": tname, "role": e["role"], "hex": hex_, "for": e.get("material"), "texture": kind, "tile_mm": tile})
    if not made:
        raise ToolError("لا توجد ألوان لها مادة في هذه اللوحة.")
    return {"materials": made, "from_image": image_id, "notes": notes,
            "summary": f"أُنشئت {len(made)} مادة" + (f" من لوحة {image_id}" if image_id else "") +
                       ": " + "، ".join(f"{m['hex']} ({m['role']})" for m in made if not m["texture"]) + "."}


def build_color_system(a, call):
    from . import color_system
    folder = os.path.expanduser(a.folder)
    if not os.path.isdir(folder):
        raise ToolError(f"المجلد غير موجود: {a.folder}. ضع صورك (jpg أو png) في مجلد واحد وأعطني مساره الكامل.")
    try:
        res = color_system.build(folder, a.families)
    except ImportError:
        raise ToolError("قراءة ألوان الصور تحتاج مكتبة Pillow: نفّذ  python -m pip install pillow  ثم أعد تشغيل Claude.") from None
    path = None
    if a.save:
        path = os.path.join(folder, "color_system.json")
        with open(path, "w", encoding="utf-8") as f:
            json.dump(res, f, ensure_ascii=False, indent=1)
    keep = ("id", "name", "images", "walls", "ceiling", "upholstery", "deep", "accent", "wood", "dark", "metal", "proportions_pct", "notes")
    fams = [{k: f[k] for k in keep} for f in res["families"]]
    applied = None
    if a.apply:
        r = call("build", {"builder": "house_palette", "params": {"palette": {"families": fams}, "family": a.family or ""}})
        applied = (r.get("data") or {}).get("palette", {}).get("id") if isinstance(r, dict) else None
    elif a.family and a.family not in [f["id"] for f in fams]:
        _unknown("العائلة اللونية", a.family, [f["id"] for f in fams])
    return {"families": fams, "images": res["images"], "saved": path, "applied_family": applied, "notes": res["notes"],
            "summary": f"{res['images']} صورة ← {len(fams)} عائلات لونية: " + "؛ ".join(f"{f['id']} ({len(f['images'])} صور)" for f in fams)
                       + (f". العائلة الفعّالة في النموذج: {applied}." if applied else ".")}


HANDLERS = {f.__name__: f for f in (save_analysis, list_styles, get_style_dna, calculate_lighting, check_layout, check_kitchen,
                                    create_column, create_molding, place_furniture, apply_palette, build_color_system)}


def _parse(model, args, head="المدخلات غير صحيحة"):
    try:
        return model.model_validate(args)
    except ValidationError as e:
        errs = arabic_errors(e)
        raise ToolError(head + ":\n" + "\n".join(f"- {x['path']}: {x['message']}" if x["path"] else f"- {x['message']}" for x in errs)) from None


def handle(name, args, call_sketchup):
    """Run a tool. Returns (result dict or Arabic error text, is_error)."""
    try:
        return HANDLERS[name](_parse(INPUTS[name], args or {}), call_sketchup), False
    except ToolError as e:
        return str(e), True
    except ValueError as e:
        return f"تعذّر تنفيذ {name}: {e}", True
    except Exception as e:  # noqa: BLE001 - SketchUpError lives in the server module
        if type(e).__name__ == "SketchUpError":
            txt = str(e)
            if "reach" in txt.lower() or "refused" in txt.lower() or "connect" in txt.lower():
                return "سكتش أب غير متصل: افتح سكتش أب وتأكد أن إضافة Architect MCP تعمل (Extensions > Architect MCP > Start). " + txt, True
            return f"رفض سكتش أب التنفيذ: {txt}", True
        raise
