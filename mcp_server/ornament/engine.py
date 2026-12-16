"""Generate an ornament: draw the motif, then write the requested outputs and fabrication checks."""
from __future__ import annotations

import json
import math
import os
import re
import time

from .canvas import Relief
from .motifs import MOTIFS
from . import outputs
from . import fabrication

STRIP_KEYS = ('length', 'height')
ONLAYS = ('scroll_onlay', 'corner_onlay', 'scroll_crest', 'scroll_drop', 'scroll_medallion', 'scroll_pair',
          'plume_corner', 'ribbon_bow', 'floral_swag', 'rocaille_cartouche')


def parse_len(v, module_mm):
    """Numbers are mm; strings may be '1.5M' (modules) or '300mm'."""
    if isinstance(v, (int, float)):
        return float(v)
    if isinstance(v, str):
        t = v.strip().lower().replace(' ', '')
        m = re.fullmatch(r'([0-9.]+)m', t)
        if m and module_mm:
            return float(m.group(1)) * float(module_mm)
        m = re.fullmatch(r'([0-9.]+)(mm)?', t)
        if m:
            return float(m.group(1))
    return v


def resolve(name, params, module_mm=0.0):
    if name not in MOTIFS:
        raise ValueError('unknown motif %r; known: %s' % (name, ', '.join(sorted(MOTIFS))))
    spec = MOTIFS[name]
    p = {}
    for k, s in spec['params'].items():
        v = params.get(k, s['default'])
        if s['unit'] in ('mm',):
            v = parse_len(v, module_mm)
        if isinstance(s['default'], (int, float)) and not isinstance(v, (int, float)):
            raise ValueError('%s.%s must be a number (or "<n>M" with module_mm), got %r' % (name, k, v))
        if isinstance(v, (int, float)) and s['min'] is not None and v < s['min'] and not (k in ('depth', 'height', 'pitch', 'count', 'ribs', 'fins', 'band') and v == 0):
            raise ValueError('%s.%s = %s is below the minimum %s' % (name, k, v, s['min']))
        if isinstance(v, (int, float)) and s['max'] is not None and v > s['max']:
            raise ValueError('%s.%s = %s is above the maximum %s' % (name, k, v, s['max']))
        p[k] = v
    unknown = set(params) - set(spec['params'])
    if unknown:
        raise ValueError('%s does not take %s; it takes %s' % (name, ', '.join(sorted(unknown)), ', '.join(spec['params'])))
    if not p.get('depth'):
        if 'length' in p and spec['category'] == 'molding_enrichment':
            p['depth'] = round(p['height'] / 4.0, 1)
        elif spec['category'] == 'geometric_panel':
            p['depth'] = round(min(60.0, max(12.0, min(p.get('width', 600), p.get('height', 600)) / 25.0)), 1)
        elif name in ONLAYS:
            p['depth'] = round(min(60.0, max(6.0, p['width'] / 16.0)), 1)  # onlays: ~1/7-1/15 of the width in catalogues
        else:
            p['depth'] = round(min(120.0, max(8.0, p['width'] / 10.0)), 1)
    return spec, p


def generate(name, params=None, outputs_wanted=('preview', 'heightmap', 'stl', 'dxf', 'manifest', 'mesh'),
             out_dir=None, resolution_mm=0.0, max_px=520, module_mm=0.0, component_id=None, backing_mm=10.0,
             fabrication_opts=None, style=None, max_faces=24000):
    t0 = time.time()
    spec, p = resolve(name, params or {}, module_mm)
    x0, x1, z0, z1 = spec['extents'](p)
    longest = max(x1 - x0, z1 - z0)
    # pixel budget ~ max_px^2, long strips capped at 4 x max_px along their length
    res = max(float(resolution_mm or 0), math.sqrt((x1 - x0) * (z1 - z0)) / float(max_px), longest / (4.0 * max_px))
    R = Relief(x0, x1, z0, z1, res)
    spec['draw'](R, p)
    R.blur(1)
    R.crop(2 * res)
    zmax = R.max_h()
    cid = component_id or ('AO-%s-%d' % (name.upper().replace('_', '-'), int(p.get('width') or p.get('length'))))
    cid = re.sub(r'[^A-Z0-9_-]+', '-', cid.upper())
    result = {
        'component_id': cid, 'motif': name, 'style': style or spec['style'], 'category': spec['category'],
        'parameters': p, 'units': 'mm',
        'overall': {'width_mm': round(R.x1 - R.x0, 1), 'height_mm': round(R.z1 - R.z0, 1), 'depth_mm': round(zmax, 1)},
        'grid': {'resolution_mm': round(res, 3), 'pixels': [R.w, R.h]},
        'files': {}, 'warnings': [], 'notes': [],
    }
    fab = fabrication.review(R, p, fabrication_opts or {}, backing_mm)
    result['fabrication'] = fab
    result['warnings'] += fab.pop('warnings')
    if out_dir:
        os.makedirs(out_dir, exist_ok=True)
        base = os.path.join(out_dir, cid)
        if 'preview' in outputs_wanted:
            outputs.preview_png(R, base + '_preview.png')
            result['files']['preview_png'] = base + '_preview.png'
        if 'heightmap' in outputs_wanted:
            outputs.heightmap_png16(R, base + '_heightmap16.png')
            with open(base + '_heightmap.json', 'w') as f:
                json.dump({'width_mm': result['overall']['width_mm'], 'height_mm': result['overall']['height_mm'],
                           'z_max_mm': round(zmax, 3), 'white_is_high': True, 'bit_depth': 16}, f, indent=2)
            result['files']['heightmap_png16'] = base + '_heightmap16.png'
            result['files']['heightmap_json'] = base + '_heightmap.json'
        if 'stl' in outputs_wanted:
            step = max(1, int(math.ceil(max(R.w, R.h) / 420.0)))
            n = outputs.stl_solid(R, base + '.stl', backing=backing_mm, step=step)
            result['files']['stl'] = base + '.stl'
            result['notes'].append('STL: closed solid, %d triangles, relief on a %g mm backing, z = out of the block.'
                                   % (n, backing_mm))
        if 'dxf' in outputs_wanted:
            loops = outputs.contours(R, level=0.3, step=max(1, R.w // 300))
            tiles = fab.get('tiles', {}).get('cut_lines_mm', [])
            extra = [('ORNAMENT_JOINTS', [[(x, R.z0), (x, R.z1)] for x in tiles.get('x', [])] +
                      [[(R.x0, z), (R.x1, z)] for z in tiles.get('z', [])], False)] if tiles else None
            outputs.dxf(base + '_outline.dxf', loops, extra=extra)
            result['files']['dxf_outline'] = base + '_outline.dxf'
    if 'mesh' in outputs_wanted:
        verts, tris, step = outputs.sketchup_mesh(R, max_faces=max_faces)
        result['mesh'] = {'vertices': verts, 'triangles': tris, 'step_px': step,
                          'faces': len(tris), 'edge_mm': round(step * res, 2)}
    if out_dir and 'manifest' in outputs_wanted:
        keep = ('component_id', 'style', 'category', 'parameters', 'units', 'overall')
        man = {k: result[k] for k in keep}
        man['component_name'] = '%s %s' % (spec['style'].capitalize(), name.replace('_', ' '))
        man['engine'] = {'motif': name, 'grid': result['grid'], 'files': result['files'],
                         'warnings': result['warnings'], 'notes': result['notes']}
        mat = fab['material']
        man['material'] = {
            'primary_material': fab['material_label'],
            'finish': {'eps': 'mesh-reinforced polymer-cement base coat + compatible exterior finish',
                       'grc': 'as cast, sealed / painted', 'gypsum': 'primed and painted (interior)',
                       'stone': 'honed / tooled', 'pu_foam': 'primed and painted', 'mdf': 'primed and painted (interior)',
                       'wood': 'oiled / lacquered (interior)'}[mat],
            'manufacturer_system': None,
            'exposure': (fabrication_opts or {}).get('exposure') or (
                'interior' if mat in ('gypsum', 'mdf', 'wood') else 'exterior_exposed')}
        method = {'cnc_3axis': 'cnc', 'casting': 'casting', 'hot_wire': 'hot_wire', '3d_print': '3d_print',
                  'carving': 'stone_carving' if mat == 'stone' else 'artisan'}.get(fab['process'], 'unspecified')
        man['fabrication'] = dict(fab, method=method,
                                  max_piece_length_mm=max((fabrication_opts or {}).get('max_piece') or
                                                          fabrication.MATERIALS[mat]['piece']),
                                  tolerance_source='To be confirmed by the selected fabricator',
                                  joint_strategy='joints in the lowest-relief band (see tiles)' if fab['tiles'] else 'single piece')
        man['status'] = 'concept'
        man['assumptions'] = ['Nominal design dimensions; fabrication allowances, tolerances and site measures are '
                              'separate and must be confirmed with the fabricator.']
        man['unresolved_checks'] = fab.get('pending', [])
        with open(os.path.join(out_dir, cid + '_manifest.json'), 'w') as f:
            json.dump(man, f, indent=2, ensure_ascii=False)
        result['files']['manifest'] = os.path.join(out_dir, cid + '_manifest.json')
    result['seconds'] = round(time.time() - t0, 2)
    return result


def catalog():
    out = {}
    for name, s in sorted(MOTIFS.items()):
        out[name] = {'style': s['style'], 'category': s['category'], 'description': s['description'],
                     'params': {k: {kk: vv for kk, vv in v.items() if vv not in (None, '')} for k, v in s['params'].items()}}
    return out
