"""Manufacturability review of a relief: weight, tool reach, coating loss, steep walls, piece splitting,
machine time. Values marked 'estimate' are planning figures - the fabricator's data governs."""
from __future__ import annotations

import math

MATERIALS = {
    # density kg/m3, cast/skin thickness (mm, None = solid), default process, default max piece [w, h] mm,
    # default ball-nose tool mm, finishing feed mm/min (estimate), protective coat mm
    'eps': {'density': 20, 'skin': None, 'process': 'cnc_3axis', 'piece': [1200, 1000], 'tool': 10, 'feed': 6000, 'coat': 3,
            'label': 'EPS (EN 13163) + glass-fibre mesh + polymer-cement coat'},
    'pu_foam': {'density': 240, 'skin': None, 'process': 'cnc_3axis', 'piece': [1200, 2400], 'tool': 6, 'feed': 3000, 'coat': 0.5,
                'label': 'high-density polyurethane foam (carving / mould master)'},
    'grc': {'density': 2000, 'skin': 13, 'process': 'casting', 'piece': [2000, 1500], 'tool': 6, 'feed': 3000, 'coat': 0,
            'label': 'GRC / GFRC cast skin from a mould (master milled from this model)'},
    'gypsum': {'density': 1200, 'skin': 20, 'process': 'casting', 'piece': [1200, 1200], 'tool': 4, 'feed': 3000, 'coat': 0,
               'label': 'fibrous plaster / gypsum cast (interior)'},
    'stone': {'density': 2500, 'skin': None, 'process': 'cnc_3axis', 'piece': [1000, 800], 'tool': 6, 'feed': 800, 'coat': 0,
              'label': 'natural stone (limestone / marble), CNC + hand finishing'},
    'mdf': {'density': 750, 'skin': None, 'process': 'cnc_3axis', 'piece': [1220, 2440], 'tool': 6, 'feed': 3000, 'coat': 0.2,
            'label': 'MDF (interior only), primed and painted'},
    'wood': {'density': 650, 'skin': None, 'process': 'cnc_3axis', 'piece': [600, 2400], 'tool': 3, 'feed': 2500, 'coat': 0.1,
             'label': 'hardwood carving (interior)'},
}


def best_cut(profile, nominal, window):
    """Index near `nominal` where the summed relief height is lowest (joints in quiet zones)."""
    lo = max(1, int(nominal - window))
    hi = min(len(profile) - 2, int(nominal + window))
    if lo >= hi:
        return int(nominal)
    return min(range(lo, hi + 1), key=lambda i: profile[i])


def review(R, p, opts, backing):
    mat = opts.get('material', 'eps')
    if mat not in MATERIALS:
        raise ValueError('fabrication.material must be one of %s' % ', '.join(MATERIALS))
    m = MATERIALS[mat]
    process = opts.get('process', m['process'])
    tool = float(opts.get('tool_diameter', m['tool']))
    feed = float(opts.get('feed', m['feed']))
    stepover = float(opts.get('stepover_ratio', 0.1)) * tool
    piece = opts.get('max_piece', m['piece'])
    coat = float(opts.get('coat_mm', m['coat']))
    res = R.res
    W, Hh = R.w, R.h
    area_px = sum(1 for v in R.H if v > 0.05)
    vol = sum(R.H) * res * res  # mm3
    width = W * res
    height = Hh * res
    zmax = R.max_h()
    warnings, pending, notes = [], [], []
    # weight
    if m['skin']:
        # surface area of the relief, roughly: plan area x (1 + mean slope factor)
        sa = width * height * 1.25
        kg = sa * m['skin'] * m['density'] / 1e9
        weight_note = 'cast skin %d mm (estimate)' % m['skin']
    else:
        kg = (vol + width * height * backing) * m['density'] / 1e9
        weight_note = 'solid relief + %g mm backing' % backing
    # slopes
    steep = 0
    maxs = 0.0
    for j in range(1, Hh - 1):
        for i in range(1, W - 1):
            k = j * W + i
            gx = (R.H[k + 1] - R.H[k - 1]) / (2 * res)
            gz = (R.H[k + W] - R.H[k - W]) / (2 * res)
            sl = math.degrees(math.atan(math.hypot(gx, gz)))
            if sl > maxs:
                maxs = sl
            if sl > 75:
                steep += 1
    steep_pct = 100.0 * steep / max(1, area_px)
    # feature sizes
    min_pos = min(R.min_positive) if R.min_positive else 0
    min_grv = min(R.min_groove) if R.min_groove else 0
    if min_grv and min_grv < tool:
        warnings.append('Finest groove %.1f mm is narrower than the %.0f mm ball-nose tool: it will be cut wider / '
                        'shallower. Use a %.1f mm tool for finishing or accept the softer detail.'
                        % (min_grv, tool, max(1.0, min_grv * 0.8)))
    if coat and min_grv and min_grv < 2.5 * coat:
        warnings.append('A %.1f mm coat (mesh + render) will fill grooves under ~%.1f mm: finest groove here is %.1f mm. '
                        'Enlarge the ornament, deepen the grooves or choose PU foam / GRC.' % (coat, 2.5 * coat, min_grv))
    if coat and min_pos and min_pos < 4 * coat:
        warnings.append('Raised details down to %.1f mm wide: under ~%.0f mm they round off under a %.1f mm coat.'
                        % (min_pos, 4 * coat, coat))
    if steep_pct > 8:
        warnings.append('%.0f %% of the carved area is steeper than 75 deg: mould release / machining needs care '
                        '(draft or silicone mould for casting, smaller stepover for CNC).' % steep_pct)
    # splitting
    tiles = {}
    nx = max(1, int(math.ceil(width / float(piece[0]))))
    nz = max(1, int(math.ceil(height / float(piece[1]))))
    if nx > 1 or nz > 1:
        colsum = [sum(R.H[j * W + i] for j in range(Hh)) for i in range(W)]
        rowsum = [sum(R.H[j * W:(j + 1) * W]) for j in range(Hh)]
        xs = [R.px(best_cut(colsum, W * k / nx, W / nx * 0.15)) for k in range(1, nx)]
        zs = [R.pz(best_cut(rowsum, Hh * k / nz, Hh / nz * 0.15)) for k in range(1, nz)]
        tiles = {'pieces': nx * nz, 'grid': [nx, nz], 'cut_lines_mm': {'x': [round(v, 1) for v in xs],
                                                                         'z': [round(v, 1) for v in zs]},
                 'rule': 'joints placed in the lowest-relief band within +/-15 % of the even split'}
        notes.append('Split into %d pieces (max piece %d x %d mm); joints follow the quiet zones.' % (nx * nz, piece[0], piece[1]))
    # machine time (estimate)
    finish_min = (width * height) / max(stepover, 0.1) / max(feed, 1)
    rough_min = vol / max(tool * tool * 0.5 * feed * 1.5, 1)
    pending = ['Fabricator tolerances and finishing allowance',
               'Fixing / attachment design by the responsible engineer (not approved by this model)',
               'Exposure, water shedding and drip details at the top edge',
               'Fire performance documentation for the chosen material and location',
               'Manufacturer system approval (coating, adhesive, anchors)']
    if mat == 'eps':
        pending.append('Coated EPS: confirm mesh, base coat and finish as one tested system')
    return {
        'material': mat, 'material_label': m['label'], 'process': process,
        'tool_diameter_mm': tool, 'stepover_mm': round(stepover, 2),
        'relief_volume_dm3': round(vol / 1e6, 2), 'weight_kg': round(kg, 1), 'weight_basis': weight_note,
        'max_slope_deg': round(maxs, 1), 'steep_area_pct': round(steep_pct, 1),
        'finest_raised_detail_mm': round(min_pos, 1), 'finest_groove_mm': round(min_grv, 1),
        'block_thickness_mm': round(zmax + backing, 1),
        'machining_minutes_estimate': {'roughing': round(rough_min), 'finishing': round(finish_min)},
        'tiles': tiles, 'notes': notes, 'pending': pending, 'warnings': warnings,
    }
