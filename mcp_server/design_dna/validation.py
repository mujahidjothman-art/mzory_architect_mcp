"""Validation with Arabic error messages (the path to the field stays in English, e.g. palette[2].hex_material)."""
from __future__ import annotations

import json
import os

from pydantic import ValidationError

from .models import DesignAnalysis, DesignDNA, StyleDNA

KINDS = {"analysis": DesignAnalysis, "design_dna": DesignDNA, "style": StyleDNA}

AR = {
    "missing": "حقل مطلوب غير موجود",
    "extra_forbidden": "حقل غير معروف في هذا الموضع (تحقق من الاسم أو احذفه)",
    "literal_error": "قيمة غير مسموحة",
    "string_type": "يجب أن يكون نصاً",
    "int_type": "يجب أن يكون عدداً صحيحاً",
    "int_from_float": "يجب أن يكون عدداً صحيحاً",
    "float_type": "يجب أن يكون رقماً",
    "float_parsing": "يجب أن يكون رقماً",
    "list_type": "يجب أن يكون قائمة",
    "dict_type": "يجب أن يكون كائناً (object)",
    "model_type": "يجب أن يكون كائناً (object)",
    "tuple_type": "يجب أن يكون قائمة بعدد عناصر محدد",
    "too_short": "عدد العناصر أقل من المطلوب",
    "too_long": "عدد العناصر أكثر من المسموح",
    "greater_than_equal": "القيمة أصغر من الحد الأدنى",
    "greater_than": "القيمة يجب أن تكون أكبر من",
    "less_than_equal": "القيمة أكبر من الحد الأعلى",
    "bool_type": "يجب أن تكون true أو false",
}


def _path(loc):
    out = ""
    for p in loc:
        out += f"[{p}]" if isinstance(p, int) else (("." if out else "") + str(p))
    return out.replace("schema_", "schema")


def _message(err):
    t = err.get("type", "")
    if t == "value_error":  # our own validators: already Arabic, strip pydantic's prefix
        return str(err.get("msg", "")).removeprefix("Value error, ")
    base = AR.get(t, "قيمة غير صحيحة")
    ctx = err.get("ctx") or {}
    if t == "literal_error" and ctx.get("expected"):
        base += f": المسموح {ctx['expected']}"
    for k in ("ge", "gt", "le", "lt", "min_length", "max_length"):
        if k in ctx:
            base += f" ({ctx[k]:g})" if isinstance(ctx[k], (int, float)) else f" ({ctx[k]})"
    return base


def arabic_errors(e):
    """[{path, message, type}] of a pydantic ValidationError, messages in Arabic."""
    return [{"path": _path(x["loc"]), "message": _message(x), "type": x.get("type")} for x in e.errors()]


def validate(data, kind="analysis"):
    """Returns {"ok": bool, "errors": [{"path", "message", "type"}], "model": the model or None}."""
    model_cls = KINDS[kind]
    try:
        model = model_cls.model_validate(data)
        return {"ok": True, "errors": [], "model": model}
    except ValidationError as e:
        return {"ok": False, "errors": arabic_errors(e), "model": None}


def validate_file(path, kind=None):
    name = os.path.basename(path)
    if kind is None:
        kind = "design_dna" if name.startswith("design_dna") else ("style" if os.path.basename(os.path.dirname(path)) == "styles"
                                                                    else "analysis")
    with open(path, encoding="utf-8") as fh:
        return validate(json.load(fh), kind)
