"""The user's own library of SketchUp models (.skp furniture, decor, fixtures) on this computer.

Standard library only. The MCP server runs on the same computer as SketchUp, so it can read the folder directly:

    library_index       walk a folder once, remember every .skp (name, folder, size, SketchUp version, duplicates)
    library_categories  what the library holds, by folder
    library_search      find models by words, in Arabic or English ("كنبة", "قنفة", "sofa", "سرير مزدوج")
    library_preview     the thumbnail SketchUp keeps inside the .skp, so Claude can SEE a model before using it
    library_insert      place a model in the open model as a component (one undo step), sized and tagged

The index lives in ~/.mzory_architect/library_index/, never inside the user's library folder, and is
refreshed file by file (only new or changed files are read again).
"""
from __future__ import annotations

import hashlib
import json
import os
import re
import time
import unicodedata

INDEX_VERSION = 1  # change when the entries change, so old indexes are rebuilt
HOME_DIR = os.environ.get("SKETCHUP_MCP_LIBRARY_HOME") or os.path.join(os.path.expanduser("~"), ".mzory_architect",
                                                                        "library_index")
SKIP_DIRS = {"$recycle.bin", "system volume information", ".git", "__macosx", "temp", "tmp"}

# ---------------------------------------------------------------------------------------------- words
# One concept per line: English words first, then Arabic (standard and Iraqi / Kurdish-Arabic usage).
_CONCEPTS = [
    ("sofa", "couch settee sectional loveseat chesterfield كنبة كنب كنبات قنفة قنفات قنفه صوفا كنباية"),
    ("armchair", "armchair lounge_chair recliner كرسي_استرخاء كرسي_مفرد فوتيه فوتيل"),
    ("chair", "chair chairs stool bench كرسي كراسي مقعد مقاعد كرسي_بار تابوريه سكملة"),
    ("table", "table tables desk ميز ميزات طاولة طاولات طاوله مكتب"),
    ("coffee_table", "coffee_table side_table end_table tea_table طاولة_وسط طاولة_قهوة ميز_وسط طاولة_جانبية كومدينة_جانبية"),
    ("dining", "dining dinner طعام سفرة سفره طاولة_طعام ميز_طعام"),
    ("bed", "bed beds bedroom headboard سرير سراير أسرة غرفة_نوم غرفة_النوم تخت"),
    ("nightstand", "nightstand bedside commode كومدينة كومودينو كومدينه"),
    ("wardrobe", "wardrobe closet cabinet cupboard armoire كنتور كناتير دولاب دواليب خزانة خزانه خزائن"),
    ("dresser", "dresser vanity_table dressing_table تسريحة تسريحه مراية_تسريحة"),
    ("tv", "tv television tv_unit tv_wall media_unit تلفزيون تلفاز شاشة طاولة_تلفزيون ستاند_تلفزيون"),
    ("shelf", "shelf shelves bookcase bookshelf library_shelf رف رفوف مكتبة مكتبه"),
    ("kitchen", "kitchen cabinets countertop worktop island مطبخ مطابخ كاونتر جزيرة_مطبخ"),
    ("appliance", "appliance fridge refrigerator oven stove cooker hob hood microwave dishwasher washer ثلاجة براد فرن طباخ "
                  "شفاط مايكرويف غسالة جلاية"),
    ("bathroom", "bathroom bath wc toilet basin sink shower bathtub jacuzzi vanity حمام حمامات تواليت مرحاض مغسلة "
                 "مغسله دش شاور بانيو جاكوزي"),
    ("lamp", "lamp light lighting pendant chandelier sconce spotlight downlight floor_lamp ثريا ثريات نجفة إنارة اضاءة "
             "إضاءة اباجورة أباجورة سبوت مصباح"),
    ("curtain", "curtain curtains drape drapes blind blinds ستارة ستائر برده بردة برادي"),
    ("rug", "rug carpet mat سجادة سجاد زولية زوالي موكيت"),
    ("plant", "plant plants tree trees flower flowers pot vase نبات نباتات زرع شجرة أشجار ورد زهور سندانة مزهرية"),
    ("decor", "decor decoration accessory accessories vase frame painting art sculpture mirror ديكور ديكورات اكسسوار "
              "إكسسوار تحفة تحف لوحة لوحات مراية مرآة"),
    ("door", "door doors gate باب أبواب ابواب بوابة"),
    ("window", "window windows شباك شبابيك نافذة نوافذ"),
    ("stair", "stair stairs staircase railing handrail balustrade درج سلم سلالم درابزين محجر"),
    ("column", "column columns capital pillar عمود أعمدة اعمدة تاج"),
    ("ornament", "ornament moulding molding cornice classic classical زخرفة زخارف كورنيش كرانيش كلاسيك كلاسيكي"),
    ("majlis", "majlis arabic_seating floor_seating مجلس مجالس جلسة_عربية جلسة_أرضية"),
    ("outdoor", "outdoor garden pool pergola gazebo swing حديقة حدائق مسبح بركة برجولة مظلة مرجوحة"),
    ("car", "car cars vehicle سيارة سيارات"),
    ("person", "person people human man woman child شخص أشخاص ناس رجل امرأة طفل"),
    ("office", "office workstation meeting conference مكتب مكاتب اجتماعات"),
    ("kids", "kids child children baby crib أطفال اطفال طفل سرير_أطفال"),
    ("fireplace", "fireplace mantel مدفأة مدفاة موقد"),
    ("ceiling", "ceiling gypsum سقف سقوف جبس جبسن"),
    ("modern", "modern contemporary minimal minimalist مودرن حديث عصري"),
]
_ARABIC_MARKS = re.compile("[\u0610-\u061a\u064b-\u065f\u0670\u06d6-\u06ed\u0640]")  # harakat and tatweel


def norm(word: str) -> str:
    """Lower case; Arabic without diacritics, one alef, ya and ta marbuta; Persian/Kurdish letters as Arabic."""
    w = unicodedata.normalize("NFKC", word).lower()
    w = _ARABIC_MARKS.sub("", w)
    for a, b in (("أ", "ا"), ("إ", "ا"), ("آ", "ا"), ("ٱ", "ا"), ("ى", "ي"), ("ی", "ي"), ("ئ", "ي"), ("ة", "ه"),
                 ("ک", "ك"), ("ؤ", "و"), ("ە", "ه"), ("ھ", "ه")):
        w = w.replace(a, b)
    return w


def _build_synonyms():
    """word or 'word word' (from phrases written with _) -> concepts."""
    out = {}
    for key, words in _CONCEPTS:
        for phrase in [key] + words.split():
            ws = tokens(phrase.replace("_", " "))
            if ws:
                out.setdefault(" ".join(ws), set()).add(key)
    return out


_CAMEL = re.compile(r"(?<=[a-z])(?=[A-Z])|(?<=[A-Z])(?=[A-Z][a-z])|(?<=[A-Za-z])(?=\d)|(?<=\d)(?=[A-Za-z])")
_SPLIT = re.compile(r"[^\w]+|_", re.U)
_STOP = {"skp", "the", "and", "of", "model", "models", "3d", "new", "copy", "final", "sketchup", "su", "v", "مودل", "موديل"}


def tokens(text: str) -> list[str]:
    """Words of a file or folder name: 'ModernSofa_3seat-2' -> modern, sofa, 3, seat, 2."""
    out = []
    for part in _SPLIT.split(_CAMEL.sub(" ", text)):
        for w in part.split():
            w = norm(w)
            if w and w not in _STOP and not (len(w) == 1 and w.isascii() and w.isalpha()):
                out.append(w)
    return out


SYNONYMS = _build_synonyms()


def concepts(words) -> set[str]:
    words = list(words)
    found = set()
    for a, b in zip(words, words[1:]):  # two-word names: "غرفة نوم", "coffee table"
        found |= SYNONYMS.get(a + " " + b, set())
    for w in words:
        found |= SYNONYMS.get(w, set())
        if w.endswith("s") and len(w) > 3:  # plural English
            found |= SYNONYMS.get(w[:-1], set())
        if w.startswith("ال") and len(w) > 3:  # Arabic article
            found |= SYNONYMS.get(w[2:], set())
    return found


# ---------------------------------------------------------------------------------------------- files
_VERSION_RE = re.compile(r"\{(\d{1,2})\.(\d+)\.(\d+)\}")


def skp_version(path: str) -> str | None:
    """SketchUp version that saved the file, from the header ("{22.0.354}"); None when it cannot be read.

    Best effort: the header is text in UTF-16 at the start of the file; a file without it is reported as unknown."""
    try:
        with open(path, "rb") as f:
            head = f.read(512)
    except OSError:
        return None
    for enc in ("utf-16-le", "latin-1"):
        m = _VERSION_RE.search(head.decode(enc, errors="ignore"))
        if m:
            return "%s.%s.%s" % m.groups()
    return None


def quick_hash(path: str, size: int) -> str:
    """Same size and the same first and last 64 KB: almost certainly the same model (Telegram packs repeat a lot)."""
    h = hashlib.sha1(str(size).encode())
    with open(path, "rb") as f:
        h.update(f.read(65536))
        if size > 131072:
            f.seek(-65536, os.SEEK_END)
            h.update(f.read(65536))
    return h.hexdigest()[:16]


def _index_path(root: str) -> str:
    key = hashlib.sha1(os.path.normcase(os.path.abspath(root)).encode("utf-8")).hexdigest()[:12]
    return os.path.join(HOME_DIR, "library_%s.json" % key)


def _load(root: str) -> dict | None:
    p = _index_path(root)
    if not os.path.isfile(p):
        return None
    with open(p, encoding="utf-8") as f:
        data = json.load(f)
    return data if data.get("version") == INDEX_VERSION else None


def known_roots() -> list[str]:
    out = []
    if os.path.isdir(HOME_DIR):
        for name in sorted(os.listdir(HOME_DIR)):
            if name.startswith("library_") and name.endswith(".json"):
                try:
                    with open(os.path.join(HOME_DIR, name), encoding="utf-8") as f:
                        out.append(json.load(f)["root"])
                except (OSError, ValueError, KeyError):
                    pass
    return out


class LibraryError(ValueError):
    pass


def _root(args: dict) -> str:
    root = (args.get("root") or os.environ.get("SKETCHUP_MCP_LIBRARY") or "").strip()
    if not root:
        roots = known_roots()
        if len(roots) == 1:
            return roots[0]
        if roots:
            raise LibraryError("Several libraries are indexed; give root, one of: " + " | ".join(roots))
        raise LibraryError("No library indexed yet: call library_index with root, the folder of the models, e.g. "
                           "D:\\SketchUp_Library.\nلم تتم فهرسة أي مكتبة بعد: استدعِ library_index مع مسار مجلد النماذج.")
    return root


def index(args: dict) -> dict:
    root = (args.get("root") or os.environ.get("SKETCHUP_MCP_LIBRARY") or "").strip()
    if not root:
        raise LibraryError("root is required: the folder that holds the .skp models (e.g. D:\\SketchUp_Library).")
    if not os.path.isdir(root):
        raise LibraryError("Folder not found: %s\nالمجلد غير موجود: %s" % (root, root))
    root = os.path.abspath(root)
    old = {} if args.get("rebuild") else {e["rel"]: e for e in (_load(root) or {}).get("items", [])}
    items, read, errors = [], 0, []
    started = time.monotonic()
    for dirpath, dirnames, filenames in os.walk(root):
        dirnames[:] = sorted(d for d in dirnames if d.lower() not in SKIP_DIRS and not d.startswith("."))
        for fn in sorted(filenames):
            if not fn.lower().endswith(".skp") or fn.startswith("~") or fn.lower().endswith("~.skp"):
                continue
            full = os.path.join(dirpath, fn)
            rel = os.path.relpath(full, root)
            try:
                st = os.stat(full)
            except OSError as e:
                errors.append("%s: %s" % (rel, e))
                continue
            prev = old.get(rel)
            if prev and prev["size"] == st.st_size and prev["mtime"] == int(st.st_mtime):
                items.append(prev)
                continue
            try:
                h = quick_hash(full, st.st_size)
            except OSError as e:
                errors.append("%s: %s" % (rel, e))
                continue
            read += 1
            folders = os.path.dirname(rel).split(os.sep) if os.path.dirname(rel) else []
            name = os.path.splitext(fn)[0]
            words = tokens(name)
            folder_words = [w for f in folders for w in tokens(f)]
            items.append({
                "rel": rel, "name": name, "category": folders[0] if folders else "(root)",
                "folders": folders, "size": st.st_size, "mtime": int(st.st_mtime), "hash": h,
                "version": skp_version(full), "words": words, "folder_words": folder_words,
                "concepts": sorted(concepts(words)), "folder_concepts": sorted(concepts(folder_words)),
            })
    data = {"version": INDEX_VERSION, "root": root, "indexed_at": time.strftime("%Y-%m-%d %H:%M:%S"), "items": items}
    os.makedirs(HOME_DIR, exist_ok=True)
    tmp = _index_path(root) + ".tmp"
    with open(tmp, "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False)
    os.replace(tmp, _index_path(root))
    s = summary(data)
    s.update({"files_read": read, "files_unchanged": len(items) - read, "seconds": round(time.monotonic() - started, 1),
              "errors": errors[:20], "index_file": _index_path(root)})
    return s


def _major(v: str | None) -> int | None:
    try:
        return int(v.split(".")[0]) if v else None
    except ValueError:
        return None


def summary(data: dict) -> dict:
    items = data["items"]
    by_cat, by_concept, hashes, newer, unknown = {}, {}, {}, 0, 0
    for e in items:
        by_cat[e["category"]] = by_cat.get(e["category"], 0) + 1
        for c in set(e["concepts"]) | set(e["folder_concepts"]):
            by_concept[c] = by_concept.get(c, 0) + 1
        hashes[e["hash"]] = hashes.get(e["hash"], 0) + 1
        m = _major(e["version"])
        if m is None:
            unknown += 1
        elif m > 22:
            newer += 1
    return {
        "root": data["root"], "models": len(items), "unique_models": len(hashes),
        "duplicate_copies": len(items) - len(hashes),
        "saved_in_newer_sketchup": newer, "version_unknown": unknown,
        "categories": dict(sorted(by_cat.items(), key=lambda kv: -kv[1])),
        "kinds": dict(sorted(by_concept.items(), key=lambda kv: -kv[1])),
        "note": "kinds are guessed from file and folder names (Arabic and English). Files saved by SketchUp 2023 or "
                "later are loaded with allow_newer and may lose newer features in SketchUp 2022.",
    }


def categories(args: dict) -> dict:
    root = _root(args)
    data = _load(root)
    if not data:
        raise LibraryError("This library is not indexed yet: call library_index with root %s." % root)
    s = summary(data)
    s["indexed_at"] = data["indexed_at"]
    return s


def search(args: dict) -> dict:
    root = _root(args)
    data = _load(root)
    if not data:
        raise LibraryError("This library is not indexed yet: call library_index with root %s." % root)
    query = (args.get("query") or "").strip()
    q_words = tokens(query)
    q_concepts = concepts(q_words)
    cat = norm(args.get("category") or "")
    limit = max(1, min(int(args.get("limit") or 20), 100))
    newer_ok = args.get("include_newer", True)
    scored = []
    for e in data["items"]:
        if cat and cat not in norm(e["category"]):
            continue
        if not newer_ok and (_major(e["version"]) or 0) > 22:
            continue
        name_w, fold_w = set(e["words"]), set(e["folder_words"])
        score = 0.0
        for w in q_words:
            if w in name_w:
                score += 3
            elif any(w in n for n in name_w if len(w) >= 3):
                score += 1.5
            if w in fold_w:
                score += 1.5
        score += 2 * len(q_concepts & set(e["concepts"])) + len(q_concepts & set(e["folder_concepts"]))
        if not q_words and not q_concepts:
            score = 1  # no words: list the category
        if score > 0:
            scored.append((score, e))
    scored.sort(key=lambda se: (-se[0], se[1]["rel"]))
    seen, results = {}, []
    for score, e in scored:
        if e["hash"] in seen:  # a duplicate of a model already listed
            seen[e["hash"]]["copies"] += 1
            continue
        r = {"path": os.path.join(data["root"], e["rel"]), "name": e["name"], "category": e["category"],
             "folders": e["folders"], "size_kb": round(e["size"] / 1024), "sketchup_version": e["version"],
             "kinds": sorted(set(e["concepts"]) | set(e["folder_concepts"])), "score": round(score, 1), "copies": 1}
        seen[e["hash"]] = r
        if len(results) < limit:
            results.append(r)
    return {"query": query, "matched_concepts": sorted(q_concepts), "found": len(seen), "results": results,
            "hint": "library_preview shows a model's own thumbnail; library_insert places it (one undo step)."}


# ---------------------------------------------------------------------------------------------- tools
_ROOT = {"type": "string", "description": "library folder, e.g. D:\\SketchUp_Library (optional once one is indexed)"}
_PATH = {"type": "string", "description": "full path of the .skp, from library_search"}
TOOLS = [
    {"name": "library_index", "read_only": False,
     "description": "Index the user's own folder of SketchUp models (furniture, decor, fixtures, people, plants ...) once: "
                    "every .skp with its folder, words from its name (Arabic and English), the SketchUp version that saved "
                    "it and duplicate copies. Run again after adding models: only new or changed files are read. The "
                    "index is kept in the user's profile, not in the library folder. Read the skill 'model-library'.",
     "schema": {"type": "object", "properties": {"root": _ROOT,
                                                 "rebuild": {"type": "boolean", "description": "read every file again"}},
                "required": ["root"]}},
    {"name": "library_categories", "read_only": True,
     "description": "What the indexed model library holds: models by folder, by kind (sofa, bed, wardrobe, lamp, plant ...), "
                    "duplicates and files saved by a newer SketchUp.",
     "schema": {"type": "object", "properties": {"root": _ROOT}}},
    {"name": "library_search", "read_only": True,
     "description": "Find models in the user's library by words in Arabic or English, including Iraqi words (قنفة = sofa, "
                    "ميز = table, كنتور = wardrobe, برده = curtain, زولية = rug). Duplicates are shown once with their count.",
     "schema": {"type": "object", "properties": {
         "query": {"type": "string", "description": "e.g. 'كنبة مودرن', 'double bed', 'ثريا كلاسيك'"},
         "category": {"type": "string", "description": "only this top folder (part of its name)"},
         "limit": {"type": "integer", "minimum": 1, "maximum": 100, "description": "default 20"},
         "include_newer": {"type": "boolean", "description": "include files saved by SketchUp 2023+ (default true)"},
         "root": _ROOT}}},
    {"name": "library_preview", "read_only": True,
     "description": "Show the thumbnail stored inside a library .skp (SketchUp writes it when the file is saved), so you "
                    "can check the model looks right before inserting it.",
     "schema": {"type": "object", "properties": {"path": _PATH}, "required": ["path"]}},
    {"name": "library_insert", "read_only": False,
     "description": "Place a model from the library in the open SketchUp model as a component, in one undo step: at origin "
                    "(mm) with its footprint centre there (anchor center) or its min corner (anchor min), turned by "
                    "rotation degrees about Z, scaled uniformly to fit fit_mm [length, depth, height] or by scale, on the "
                    "tag I03-Furniture by default. The same file twice reuses one definition. Returns its size in mm, "
                    "face count and warnings (wrong units, heavy model, newer SketchUp file).",
     "schema": {"type": "object", "properties": {
         "path": _PATH,
         "origin": {"type": "array", "items": {"type": "number"}, "minItems": 2, "maxItems": 3, "description": "[x, y, z] mm"},
         "rotation": {"type": "number", "description": "degrees about Z, default 0"},
         "anchor": {"type": "string", "enum": ["center", "min", "origin"],
                    "description": "which point of the model goes to origin: footprint centre at its bottom (default), "
                                   "min corner, or the model's own axes origin"},
         "fit_mm": {"type": "array", "items": {"type": ["number", "null"]}, "minItems": 3, "maxItems": 3,
                    "description": "largest [length X, depth Y, height Z] in mm; null = free; the model keeps its proportions"},
         "scale": {"type": "number", "description": "uniform scale instead of fit_mm"},
         "tag": {"type": "string", "description": "tag key or name, default furniture (I03-Furniture)"},
         "name": {"type": "string", "description": "instance name, default the file name"}},
         "required": ["path"]}},
]
NAMES = {t["name"] for t in TOOLS}


def _check_skp(path: str) -> str:
    path = (path or "").strip()
    if not path.lower().endswith(".skp"):
        raise LibraryError("path must be a .skp file")
    if not os.path.isfile(path):
        raise LibraryError("File not found: %s\nالملف غير موجود." % path)
    return os.path.abspath(path)


def handle(name: str, args: dict, call) -> tuple[list, dict]:
    """Returns (images, result)."""
    if name == "library_index":
        return [], index(args)
    if name == "library_categories":
        return [], categories(args)
    if name == "library_search":
        return [], search(args)
    if name == "library_preview":
        path = _check_skp(args.get("path"))
        r = call("library_preview", {"path": path})
        b64 = r.pop("png_base64", None)
        images = [{"type": "image", "data": b64, "mimeType": "image/png"}] if b64 else []
        r["version"] = skp_version(path)
        return images, r
    if name == "library_insert":
        params = dict(args, path=_check_skp(args.get("path")))
        r = call("library_insert", params)
        v = skp_version(params["path"])
        if (_major(v) or 0) > 22:
            r.setdefault("warnings", []).append(
                "Saved by SketchUp %s: loaded into 2022 with allow_newer, newer features may be missing." % v)
        return [], r
    raise LibraryError("unknown library tool %s" % name)
