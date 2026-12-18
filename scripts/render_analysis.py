"""Render Design DNA analyses (JSON) as English Markdown reports.

    python scripts/render_analysis.py                     # every analysis/*/*.json
    python scripts/render_analysis.py analysis/kitchens   # one project
    python scripts/render_analysis.py path/to/one.json

Writes <id>.md next to each JSON. The JSON is the source of truth; the report is a view of it.
Every value carries its tag: [visible] seen in the image, [inferred] professional inference from
evidence in the image, [assumed] not visible, taken from a professional standard (source given).
"""
import glob
import json
import os
import sys

TAG = {"visible": "visible", "inferred": "inferred", "assumed": "assumed"}
AR_TAGS = {"[مرئي]": "[visible]", "[مستنتج]": "[inferred]", "[افتراض]": "[assumed]"}


def en(text):
    for a, b in AR_TAGS.items():
        text = text.replace(a, b)
    return text
AXES = ["Style and concept", "Colours and materials", "Furniture - design", "Furniture - construction", "Furniture layout",
        "Lighting", "Ceilings", "Kitchen", "Facade", "Columns and ornament", "Exterior", "Gaps"]


def is_val(x):
    return isinstance(x, dict) and "tag" in x and "value" in x


def short(v):
    """A compact one-line text for any JSON value."""
    if v is None:
        return "n/a"
    if isinstance(v, dict):
        return "; ".join(f"{k}: {short(x)}" for k, x in v.items())
    if isinstance(v, list):
        return ", ".join(short(x) for x in v)
    if isinstance(v, float):
        return f"{v:g}"
    return en(str(v))


def val(x):
    """'value [tag, 70 %] - evidence/source' for a tagged value, plain text otherwise."""
    if not is_val(x):
        return short(x)
    why = x.get("evidence") or x.get("source") or ""
    conf = x.get("confidence")
    c = f", {round(conf * 100)} %" if isinstance(conf, (int, float)) and conf else ""
    tail = f" - {why}" if why else ""
    return f"{short(x['value'])} **[{TAG.get(x['tag'], x['tag'])}{c}]**{tail}"


def bullets(items):
    return "\n".join(f"- {val(i)}" for i in items if i is not None) or "- n/a"


def section(n, title, body):
    return f"\n## {n}. {title}\n{body.strip()}\n"


def render(d):
    im = d["image"]
    out = [f"# Design DNA - {im['id']}\n",
           f"- **Project:** {im['project']}  \n- **Image:** `{im['file']}` ({im['size_px'][0]}×{im['size_px'][1]} px)  ",
           f"- **Space:** {im.get('space_type', '')}  \n- **Source:** {im.get('source', '')}  ",
           f"- **Data:** [{im['id']}.json]({im['id']}.json) (schema `{d.get('schema')}`)\n",
           "> Tags: **[visible]** seen in the image · **[inferred]** professional inference from evidence in the image · "
           "**[assumed]** not visible, from a professional standard (source given). Percentages are confidence.\n"]

    sc = d.get("scale") or {}
    room = d.get("room") or {}
    body = f"- Method: {sc.get('method', 'n/a')}\n- Reference: {val(sc.get('reference'))}\n- Warning: {sc.get('warning', '')}\n"
    for k, v in room.items():
        body += f"- {k.replace('_', ' ')}: {val(v)}\n"
    out.append(section(0, "Scale and room size (basis of every dimension)", body))

    st = d.get("style") or {}
    body = f"- **Style:** {val(st.get('name'))}\n- **Style key:** `{st.get('style_key')}`\n- **Concept:** {val(st.get('concept'))}\n"
    body += "- **Why it works:**\n" + "\n".join(f"  - {val(w)}" for w in st.get("why_it_works", []))
    out.append(section(1, AXES[0], body))

    rows = ["| Role | Colour | Sampled HEX | Material HEX | Share | Material | Finish | Tag |", "|---|---|---|---|---|---|---|---|"]
    for p in d.get("palette", []):
        share = f"{p['share_pct']} %" if p.get("share_pct") is not None else "-"
        tag = f"{TAG.get(p['tag'], p['tag'])} {round(p['confidence'] * 100)} %"
        rows.append(f"| {p['role']} | {p['name']} | `{p['hex_sampled']}` | `{p.get('hex_material') or '-'}` | {share} | "
                    f"{p.get('material') or '-'} | {p.get('finish') or '-'} | {tag} |")
    body = "\n".join(rows) + f"\n\n{d.get('palette_note', '')}\n"
    ps = d.get("palette_sampled")
    if ps:
        body += "\n**Dominant colours measured on the pixels [visible]:** " + ", ".join(
            f"`{c['hex']}` {c['share_pct']:g} %" for c in ps["colours"]) + "\n"
    if d.get("materials"):
        body += "\n**Materials:**\n" + bullets(d["materials"])
    out.append(section(2, AXES[1] + " (60-30-10)", body))

    fu = d.get("furniture") or []
    if fu:
        rows = ["| Piece | Count | Style | Size (mm) | Details | Materials |", "|---|---|---|---|---|---|"]
        for x in fu:
            rows.append(f"| {x['type']} | {x['count']} | {x.get('style', '')} | {val(x['dims_mm'])} | {val(x['details'])} | {val(x['materials'])} |")
        body = "\n".join(rows)
    else:
        body = "n/a (no furniture in the image)"
    out.append(section(3, AXES[2], body))

    co = d.get("construction") or {}
    body = f"_{co.get('note', '')}_\n"
    for it in co.get("items", []):
        body += f"\n**{it.get('piece')}**\n"
        for k, v in it.items():
            if k == "piece":
                continue
            body += f"- {k}: {' → '.join(v) if k == 'sequence' else val(v)}\n"
    out.append(section(4, AXES[3], body))

    lay = d.get("layout")
    if lay:
        body = f"- Type: {val(lay.get('type'))}\n- Zones: {'; '.join(val(z) for z in lay.get('zones') or [])}\n"
        body += f"- Circulation: {val(lay.get('circulation'))}\n- Doors / windows: {val(lay.get('doors_windows'))}\n"
        cl = lay.get("clearances_mm") or {}
        for k, v in cl.items():
            body += f"- {k.replace('_', ' ')}: {val(v)}\n"
    else:
        body = "n/a"
    out.append(section(5, AXES[4] + " (vs. Neufert)", body))

    li = d.get("lighting")
    if li:
        body = ""
        for layer, items in (li.get("layers") or {}).items():
            body += f"- **{layer}:** " + ("; ".join(val(i) for i in items) if items else "none") + "\n"
        body += f"- **CCT:** {val(li.get('cct_k'))} K\n"
        lm = li.get("lumen_method")
        if lm:
            inp = lm.get("inputs", {})
            body += (f"\n**Lumen method** (`{lm.get('calculator')}`, {TAG.get(lm.get('tag', 'assumed'))}): target **{lm.get('target_lux', 200)} lx** "
                     f"({lm.get('source', '')}).  \nRoom {inp.get('L_mm')}×{inp.get('W_mm')} mm, ceiling {inp.get('H_mm')} mm, "
                     f"work plane {inp.get('work_plane_mm')} mm, reflectance {inp.get('reflectance')}, MF {inp.get('MF')}.  \n"
                     f"K = {lm.get('room_index_K')}, UF = {lm.get('UF')} → required **{lm.get('required_lm', '?')} lm** → "
                     f"**{lm.get('fixtures', '')}** × {inp.get('luminaire_lm', 900)} lm downlights ({lm.get('grid', '')}), "
                     f"achieved {lm.get('achieved_lux', '')} lx, {lm.get('power_density_w_m2', '')} W/m².\n")
            if lm.get("downlight_equivalent"):
                body += f"- Downlight equivalent: {lm['downlight_equivalent']}\n"
        sch = li.get("scheme_matching_image")
        if sch:
            body += "\n**Scheme matching the image:**\n" + "\n".join(f"- {k}: {short(v)}" for k, v in sch.items()) + "\n"
    else:
        body = "n/a"
    out.append(section(6, AXES[5], body))

    ce = d.get("ceiling")
    if ce:
        body = "- Levels: " + "; ".join(val(x) for x in ce.get("levels", [])) + "\n- Details: " + \
               "; ".join(val(x) for x in ce.get("details", [])) + f"\n- Cornices: {val(ce.get('cornices'))}\n"
    else:
        body = "n/a"
    out.append(section(7, AXES[6], body))

    ki = d.get("kitchen")
    if ki:
        body = f"- Layout: {val(ki.get('layout'))}\n"
        tri = ki.get("work_triangle")
        if tri:
            r = tri.get("result") or {}
            legs = r.get("legs_mm", {})
            body += (f"- Work triangle (`{tri['calculator']}`, positions estimated **[inferred {round(tri.get('confidence', 0.4) * 100)} %]**): "
                     f"sink-hob {legs.get('sink_cooktop')} mm, hob-fridge {legs.get('cooktop_fridge')} mm, fridge-sink {legs.get('fridge_sink')} mm, "
                     f"total {r.get('total_mm')} mm → {'OK' if r.get('ok') else 'outside NKBA limits'}\n")
            for c in tri.get("checks", []):
                body += f"  - {c['rule']}: {c['value']} ({c['limit']}) {'✓' if c['ok'] else '✗'}\n"
            body += f"  - _{tri.get('note', '')}_\n"
        for k, v in (ki.get("dimensions") or {}).items():
            body += f"- {k.replace('_', ' ')}: {val(v)}\n"
        for k in ("materials", "appliances", "storage"):
            if ki.get(k):
                body += f"- {k}: " + "; ".join(val(x) for x in ki[k]) + "\n"
    else:
        body = "n/a"
    out.append(section(8, AXES[7], body))

    fa = d.get("facade")
    body = "\n".join(f"- {k.replace('_', ' ')}: {val(v)}" for k, v in fa.items()) if fa else "n/a"
    out.append(section(9, AXES[8], body))

    co = d.get("columns_ornament") or {}
    body = f"- Classical order: {val(co.get('classical_order'))}\n"
    body += "- Ornament: " + ("; ".join(val(x) for x in co.get("ornament") or []) or "none") + "\n"
    for p in d.get("profiles", []):
        pts = " ".join(f"({x[0]:g},{x[1]:g})" for x in p["points"])
        size = f", {p['height_cm']} × {p['projection_cm']} cm" if p.get("height_cm") else ""
        src = f" (preset `{p['preset']}`" + (f", module {p['module_mm']} mm" if p.get("module_mm") else "") + ")" if p.get("preset") else ""
        body += (f"\n**Profile - {p['name']}**{src}{size} **[{TAG.get(p['tag'], p['tag'])} {round(p['confidence'] * 100)} %]**  \n"
                 f"Origin: {p.get('origin', '')}. Path (followme): {p.get('path', '')}.  \nPoints (cm, closed):\n\n```\n{pts}\n```\n")
    out.append(section(10, AXES[9] + " (sections in cm, ready for followme)", body))

    ex = d.get("exterior")
    body = "\n".join(f"- {k.replace('_', ' ')}: {val(v)}" for k, v in ex.items()) if ex else "n/a"
    out.append(section(11, AXES[10], body))

    body = "**Cannot be known from the image:**\n" + bullets(d.get("gaps", []))
    body += "\n\n**To raise the accuracy, please provide:**\n" + "\n".join(f"{i + 1}. {x}" for i, x in enumerate(d.get("to_raise_accuracy", [])))
    out.append(section(12, AXES[11], body))
    return "\n".join(out)


def main(args):
    files = []
    for a in args or ["analysis"]:
        if os.path.isdir(a):
            files += sorted(glob.glob(os.path.join(a, "**", "*.json"), recursive=True))
        else:
            files.append(a)
    files = [p for p in files if not os.path.basename(p).startswith(("design_dna", "_"))]
    for p in files:
        with open(p, encoding="utf-8") as fh:
            d = json.load(fh)
        if "image" not in d:
            continue
        md = os.path.splitext(p)[0] + ".md"
        with open(md, "w", encoding="utf-8", newline="\n") as fh:
            fh.write(en(render(d)))
    print(f"{len(files)} reports written")


if __name__ == "__main__":
    main(sys.argv[1:])
