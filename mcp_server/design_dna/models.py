"""Pydantic models of the Design DNA data (schema mzory.design_analysis/0.1-draft).

The honesty rule of the analysis is enforced here, not only written in the skills:
  * every value is a Tagged value: {value, tag, confidence, evidence | source};
  * tag "visible" / "inferred" needs `evidence` (what in the image shows it);
  * tag "assumed" needs `source` (the standard or practice it comes from);
  * confidence is 0..1.
Error messages are Arabic (the user's language); field names stay English.
"""
from __future__ import annotations

import math
import re
from typing import Any, Literal, Optional, Union

from pydantic import BaseModel, ConfigDict, Field, field_validator, model_validator

SCHEMA_ANALYSIS = "mzory.design_analysis/0.1-draft"
SCHEMA_DNA = "mzory.design_dna/0.1-draft"
SCHEMA_STYLE = "mzory.style/0.1-draft"

Tag = Literal["visible", "inferred", "assumed"]
TAG_AR = {"visible": "[مرئي]", "inferred": "[مستنتج]", "assumed": "[افتراض]"}
HEX = re.compile(r"^#[0-9A-Fa-f]{6}$")
KEY = re.compile(r"^[a-z0-9_]+$")


class Strict(BaseModel):
    model_config = ConfigDict(extra="forbid")


class Tagged(Strict):
    """One value with its honesty tag."""
    value: Any = None
    tag: Tag
    confidence: float = Field(ge=0, le=1)
    evidence: Optional[str] = None
    source: Optional[str] = None

    @model_validator(mode="after")
    def _honesty(self):
        if self.tag == "assumed" and not (self.source or "").strip():
            raise ValueError("قيمة موسومة [افتراض] بلا مرجع: أضف source (المعيار أو الممارسة المهنية التي أُخذت منها).")
        if self.tag != "assumed" and not (self.evidence or "").strip():
            raise ValueError(f"قيمة موسومة {TAG_AR[self.tag]} بلا دليل: أضف evidence (ما الذي في الصورة يدل عليها).")
        if self.tag == "visible" and self.confidence < 0.3:
            raise ValueError("قيمة [مرئي] بثقة أقل من 30%: إن لم تكن ظاهرة بوضوح فوسمها [مستنتج] أو [افتراض].")
        return self


def _hex(v, field):
    if v is not None and not HEX.match(v):
        raise ValueError(f"اللون في {field} يجب أن يكون بصيغة #RRGGBB (وصل: {v!r}).")
    return v


class ImageInfo(Strict):
    project: str
    id: str
    file: str
    size_px: tuple[int, int]
    source: str
    space_type: str

    @field_validator("project", "id")
    @classmethod
    def _key(cls, v):
        if not KEY.match(v):
            raise ValueError(f"المعرّف {v!r} يجب أن يكون أحرفاً إنجليزية صغيرة وأرقاماً وشرطة سفلية فقط.")
        return v


class Scale(Strict):
    method: str
    reference: Tagged
    warning: str = ""


class Style(Strict):
    name: Tagged
    style_key: str
    concept: Tagged
    why_it_works: list[Tagged] = Field(min_length=1)

    @field_validator("style_key")
    @classmethod
    def _key(cls, v):
        if not KEY.match(v):
            raise ValueError(f"style_key {v!r} يجب أن يكون snake_case إنجليزياً (مثل gulf_modern_majlis).")
        return v


class PaletteEntry(Strict):
    role: Literal["primary", "secondary", "accent"]
    name: str
    hex_sampled: str
    hex_material: Optional[str] = None
    share_pct: Optional[float] = Field(default=None, ge=0, le=100)
    material: Optional[str] = None
    finish: Optional[str] = None
    tag: Tag
    confidence: float = Field(ge=0, le=1)
    evidence: str

    @field_validator("hex_sampled")
    @classmethod
    def _hs(cls, v):
        return _hex(v, "hex_sampled")

    @field_validator("hex_material")
    @classmethod
    def _hm(cls, v):
        return _hex(v, "hex_material")


class SampledColour(Strict):
    hex: str
    share_pct: float = Field(ge=0, le=100)
    luminance: int = Field(ge=0, le=255)

    @field_validator("hex")
    @classmethod
    def _h(cls, v):
        return _hex(v, "palette_sampled")


class PaletteSampled(Strict):
    size_px: tuple[int, int]
    colours: list[SampledColour] = Field(min_length=1)


class Furniture(Strict):
    id: str
    type: str
    count: int = Field(ge=0)
    style: str = ""
    dims_mm: Tagged
    details: Tagged
    materials: Tagged


class ConstructionItem(BaseModel):
    """`piece` + any number of Tagged aspects (frame, joints, finish ...) + an optional `sequence`."""
    model_config = ConfigDict(extra="allow")
    piece: str
    sequence: list[str] = []

    @model_validator(mode="after")
    def _aspects(self):
        for k, v in (self.model_extra or {}).items():
            try:
                Tagged.model_validate(v)
            except Exception as e:  # noqa: BLE001 - re-raised with the aspect name
                raise ValueError(f"الجزء '{k}' من تصنيع '{self.piece}' ليس قيمة موسومة صحيحة: {e}") from None
        return self


class Construction(Strict):
    note: str
    items: list[ConstructionItem] = []


class Layout(Strict):
    type: Tagged
    zones: list[Tagged] = []
    circulation: Tagged
    clearances_mm: Optional[dict[str, Union[Tagged, str]]] = None
    doors_windows: Tagged


class LumenMethod(BaseModel):
    model_config = ConfigDict(extra="allow")
    calculator: str
    inputs: dict[str, Any]
    room_index_K: float = Field(gt=0)
    UF: float = Field(gt=0, le=1)
    required_lm: float = Field(gt=0)
    target_lux: Optional[float] = Field(default=None, gt=0)
    fixtures: Optional[int] = Field(default=None, ge=0)

    @model_validator(mode="after")
    def _formula(self):
        """N·φ·UF·MF / A must give back the target (lumen method), within rounding."""
        if self.target_lux and self.fixtures and self.inputs.get("luminaire_lm"):
            area = self.inputs["L_mm"] * self.inputs["W_mm"] / 1e6
            achieved = self.fixtures * self.inputs["luminaire_lm"] * self.UF * self.inputs.get("MF", 0.8) / area
            if achieved < 0.95 * self.target_lux:
                raise ValueError(f"طريقة اللومن غير متسقة: {self.fixtures} وحدة تعطي {achieved:.0f} لوكس فقط والهدف "
                                 f"{self.target_lux:.0f} لوكس.")
        return self


class Lighting(Strict):
    layers: dict[Literal["general", "task", "accent", "decorative"], list[Tagged]]
    cct_k: Tagged
    lumen_method: Optional[LumenMethod] = None
    target: Optional[dict[str, Any]] = None
    scheme_matching_image: Optional[dict[str, Any]] = None


class Ceiling(Strict):
    levels: list[Tagged] = []
    details: list[Tagged] = []
    cornices: Tagged


class WorkTriangle(Strict):
    calculator: str
    inputs: dict[str, Any]
    result: Optional[dict[str, Any]] = None
    checks: list[dict[str, Any]] = []
    tag: Tag
    confidence: float = Field(ge=0, le=1)
    note: str = ""


class Kitchen(Strict):
    layout: Tagged
    work_triangle: Optional[WorkTriangle] = None
    dimensions: dict[str, Tagged] = {}
    materials: list[Tagged] = []
    appliances: list[Tagged] = []
    storage: list[Tagged] = []


class Facade(Strict):
    composition: Tagged
    axes_symmetry: Tagged
    storeys: Tagged
    storey_height_mm: Tagged
    proportions: Tagged
    openings: Tagged
    massing: Tagged


class ColumnsOrnament(Strict):
    classical_order: Optional[Tagged] = None
    ornament: list[Tagged] = []


def _self_intersects(poly):
    """True if the closed outline crosses itself, doubles back on itself (a spur) or has two
    non-adjacent edges overlapping on one line. Touching at a vertex is allowed."""
    n = len(poly)
    eps = 1e-9

    def cross(o, a, b):
        return (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0])

    def overlap_1d(a, b, c, d):
        ax = 0 if abs(b[0] - a[0]) >= abs(b[1] - a[1]) else 1
        lo1, hi1 = sorted((a[ax], b[ax]))
        lo2, hi2 = sorted((c[ax], d[ax]))
        return min(hi1, hi2) - max(lo1, lo2) > 1e-6

    for i in range(n):
        a, b, c = poly[i - 1], poly[i], poly[(i + 1) % n]
        if abs(cross(a, b, c)) < eps and (b[0] - a[0]) * (c[0] - b[0]) + (b[1] - a[1]) * (c[1] - b[1]) < 0:
            return True  # spur: the outline goes out and comes back on the same line
    for i in range(n):
        a, b = poly[i], poly[(i + 1) % n]
        for j in range(i + 2, n):
            if i == 0 and j == n - 1:
                continue
            c, d = poly[j], poly[(j + 1) % n]
            d1, d2, d3, d4 = cross(c, d, a), cross(c, d, b), cross(a, b, c), cross(a, b, d)
            if ((d1 > eps and d2 < -eps) or (d1 < -eps and d2 > eps)) and ((d3 > eps and d4 < -eps) or (d3 < -eps and d4 > eps)):
                return True  # proper crossing
            if max(abs(d1), abs(d2), abs(d3), abs(d4)) < eps and overlap_1d(a, b, c, d):
                return True  # two edges on one line overlapping
    return False


class Profile(Strict):
    """A closed 2D section in cm, ready to be swept with followme."""
    name: str
    units: Literal["cm"] = "cm"
    closed: bool = True
    tag: Tag
    confidence: float = Field(ge=0, le=1)
    origin: str = ""
    points: list[tuple[float, float]] = Field(min_length=3)
    path: str = ""
    evidence: Optional[str] = None
    preset: Optional[str] = None
    module_mm: Optional[float] = None
    height_cm: Optional[float] = None
    projection_cm: Optional[float] = None
    led: Optional[str] = None

    @model_validator(mode="after")
    def _polygon(self):
        pts = self.points
        if any(math.dist(pts[i], pts[i + 1]) < 1e-6 for i in range(len(pts) - 1)):
            raise ValueError(f"المقطع '{self.name}' فيه نقطتان متتاليتان متطابقتان.")
        area = 0.5 * abs(sum(pts[i][0] * pts[(i + 1) % len(pts)][1] - pts[(i + 1) % len(pts)][0] * pts[i][1]
                             for i in range(len(pts))))
        collinear = all(abs((pts[1][0] - pts[0][0]) * (q[1] - pts[0][1]) - (pts[1][1] - pts[0][1]) * (q[0] - pts[0][0])) < 1e-6
                        for q in pts)
        if collinear:
            raise ValueError(f"المقطع '{self.name}' مساحته صفر: كل النقاط على خط واحد.")
        if _self_intersects(pts):
            raise ValueError(f"المقطع '{self.name}' يقطع نفسه: followme سيعطي سطحاً خاطئاً. رتّب النقاط حول المحيط.")
        if area < 0.01:
            raise ValueError(f"المقطع '{self.name}' مساحته صفر تقريباً.")
        return self


class Exterior(Strict):
    entrance: Tagged
    fence_gate: Tagged
    landscape: Tagged
    lighting: Tagged


class DesignAnalysis(Strict):
    """The analysis of one reference image on the 12 axes."""
    schema_: Literal["mzory.design_analysis/0.1-draft"] = Field(alias="schema")
    image: ImageInfo
    tags_legend: dict[str, str] = {}
    scale: Scale
    room: Optional[dict[str, Tagged]] = None
    style: Style
    palette: list[PaletteEntry] = Field(min_length=1)
    palette_sampled: Optional[PaletteSampled] = None
    palette_note: str = ""
    materials: list[Tagged] = []
    furniture: list[Furniture] = []
    construction: Construction
    layout: Optional[Layout] = None
    lighting: Optional[Lighting] = None
    ceiling: Optional[Ceiling] = None
    kitchen: Optional[Kitchen] = None
    facade: Optional[Facade] = None
    columns_ornament: Optional[ColumnsOrnament] = None
    profiles: list[Profile] = []
    exterior: Optional[Exterior] = None
    gaps: list[Tagged] = Field(min_length=1)
    to_raise_accuracy: list[str] = Field(min_length=1)

    model_config = ConfigDict(extra="forbid", populate_by_name=True)

    @model_validator(mode="after")
    def _rules(self):
        roles = [p.role for p in self.palette]
        if "primary" not in roles:
            raise ValueError("لوحة الألوان بلا لون أساسي (role = primary): قاعدة 60-30-10 تحتاج لوناً أساسياً.")
        shares = [p.share_pct for p in self.palette if p.share_pct is not None]
        if shares and not 90 <= sum(shares) <= 110:
            raise ValueError(f"مجموع نسب الألوان {sum(shares):g}% وليس ≈100% (قاعدة 60-30-10).")
        if not any([self.facade, self.layout, self.lighting, self.kitchen]):
            raise ValueError("التحليل فارغ: لا واجهة ولا توزيع ولا إنارة ولا مطبخ. حلّل محوراً واحداً على الأقل.")
        if self.kitchen and not self.lighting:
            raise ValueError("تحليل المطبخ يحتاج محور الإنارة أيضاً (الإنارة الوظيفية فوق سطح العمل).")
        return self


class DesignDNA(BaseModel):
    """Patterns shared by the images of one project (design_dna.json)."""
    model_config = ConfigDict(extra="allow", populate_by_name=True)
    schema_: Literal["mzory.design_dna/0.1-draft"] = Field(alias="schema")
    project: str
    images: list[str] = Field(min_length=1)
    styles: dict[str, int]
    palette_by_role: dict[str, list[dict[str, Any]]]
    patterns: Optional[dict[str, Any]] = None


class StyleDNA(BaseModel):
    """One style accumulated over every project (styles/<style_key>.json)."""
    model_config = ConfigDict(extra="allow", populate_by_name=True)
    schema_: Literal["mzory.style/0.1-draft"] = Field(alias="schema")
    style_key: str
    names: list[str] = Field(min_length=1)
    images: list[dict[str, str]] = Field(min_length=1)
    rules: Optional[list[str]] = None
