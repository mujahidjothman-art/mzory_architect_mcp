"""MCP tool handlers of the ornament engine (the server passes in its SketchUp bridge)."""
from __future__ import annotations

import base64
import os
import re

from . import engine, profiles, outputs
from .fabrication import MATERIALS
from .motifs import MOTIFS

DETAIL = {'draft': (260, 12000), 'standard': (520, 24000), 'high': (900, 60000)}


def default_dir():
    return os.environ.get('SKETCHUP_MCP_ORNAMENTS') or os.path.join(os.path.expanduser('~'), 'Documents', 'MzoryOrnaments')


def catalog(_args):
    return {
        'motifs': engine.catalog(),
        'profile_presets': {k: ({'module_based': True} if 'height_M' in v else {'height_mm': v['height_mm'], 'projection_mm': v['proj_mm']})
                            for k, v in profiles.PRESETS.items()},
        'profile_elements': profiles.ELEMENTS,
        'fabrication_materials': {k: v['label'] for k, v in MATERIALS.items()},
        'detail_levels': {k: {'max_px': v[0], 'max_faces': v[1]} for k, v in DETAIL.items()},
        'lengths': 'numbers are mm; strings like "1.5M" are modules when module_mm is given',
    }


def generate(args, call_sketchup):
    motif = args.get('motif')
    if motif not in MOTIFS:
        raise ValueError('motif must be one of %s (see ornament_catalog)' % ', '.join(sorted(MOTIFS)))
    px, faces = DETAIL.get(args.get('detail', 'standard'), DETAIL['standard'])
    cid = args.get('component_id')
    wanted = args.get('outputs') or ['preview', 'heightmap', 'stl', 'dxf', 'manifest']
    place = args.get('place', True)
    if place:
        wanted = list(wanted) + ['mesh']
    out_dir = args.get('out_dir') or os.path.join(default_dir(), re.sub(r'[^A-Za-z0-9_-]+', '-', cid or motif))
    res = engine.generate(motif, args.get('params') or {}, outputs_wanted=tuple(wanted), out_dir=out_dir,
                          max_px=px, max_faces=faces, module_mm=float(args.get('module_mm') or 0),
                          component_id=cid, backing_mm=float(args.get('backing_mm', 10)),
                          fabrication_opts=args.get('fabrication') or {}, style=args.get('style'),
                          resolution_mm=float(args.get('resolution_mm') or 0))
    mesh = res.pop('mesh', None)
    content = []
    if place and mesh:
        pl = args.get('placement') or {}
        bp = {'component_id': res['component_id'], 'vertices': mesh['vertices'], 'triangles': mesh['triangles'],
              'material': args.get('material', 'stucco_ornament')}
        for k in ('surface', 'column_diameter', 'origin', 'rotation', 'repeat', 'tag'):
            if k in pl:
                bp[k] = pl[k]
        try:
            res['sketchup'] = call_sketchup('build', {'builder': 'relief_mesh', 'params': bp})
        except Exception as e:  # noqa: BLE001 - files are still useful without SketchUp
            res['sketchup'] = 'not placed: %s' % e
        res['mesh_faces'] = mesh['faces']
        res['mesh_edge_mm'] = mesh['edge_mm']
    prev = res['files'].get('preview_png')
    if prev and args.get('return_preview', True):
        with open(prev, 'rb') as f:
            content.append({'type': 'image', 'data': base64.b64encode(f.read()).decode('ascii'), 'mimeType': 'image/png'})
    return res, content


def profile(args, call_sketchup):
    if args.get('elements'):
        els = [tuple(e) for e in args['elements']]
        k = float(args.get('module_mm') or 0) if args.get('in_modules') else 1.0
        poly = profiles.build([(e[0],) + tuple(float(v) * (k or 1.0) * float(args.get('scale', 1)) for v in e[1:]) for e in els])
        name = args.get('name') or 'custom_profile'
    else:
        name = args.get('preset', 'neoclassical_stepped_cornice')
        poly = profiles.preset(name, module_mm=float(args.get('module_mm') or 0), scale=float(args.get('scale', 1)))
    st = profiles.stats(poly)
    st['self_intersects'] = profiles.self_intersects(poly)
    out = {'profile': name, 'points': [list(p) for p in poly], 'stats': st,
           'use': 'pass points as sweep_moulding custom_profile (u = projection, v = height)'}
    if args.get('dxf', True):
        d = args.get('out_dir') or os.path.join(default_dir(), 'profiles')
        os.makedirs(d, exist_ok=True)
        path = os.path.join(d, re.sub(r'[^A-Za-z0-9_-]+', '-', name) + '.dxf')
        outputs.dxf(path, [poly], closed=True, layer='PROFILE_SECTION')
        out['dxf'] = path
        out['hot_wire_note'] = 'Section at 1:1 in mm on layer PROFILE_SECTION; wall face along x = 0. Hot-wire CNC ' \
                               'cuts EPS straight from this outline; add the coat allowance (minus 3 mm) if required.'
    sw = args.get('sweep')
    if sw:
        params = dict(sw)
        params['custom_profile'] = out['points']
        params.setdefault('name', name)
        try:
            out['sketchup'] = call_sketchup('build', {'builder': 'sweep_moulding', 'params': params})
        except Exception as e:  # noqa: BLE001
            out['sketchup'] = 'not swept: %s' % e
    return out
