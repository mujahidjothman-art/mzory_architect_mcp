"""Tests for the Architectural Ornamentation Engine (run: python -I tests/python/test_ornament_engine.py)."""
import glob
import json
import os
import re
import struct
import sys
import tempfile
import zlib

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.join(HERE, "..", "..")
sys.path.insert(0, os.path.join(ROOT, "mcp_server"))
from ornament import engine, profiles, outputs, mcp_tools  # noqa: E402
from ornament.canvas import Relief  # noqa: E402
from ornament.motifs import MOTIFS  # noqa: E402

TMP = tempfile.mkdtemp()


def small_params(name):
    spec = MOTIFS[name]['params']
    if 'length' in spec:
        return {'length': spec['height']['default'] * 4}
    return {}


def test_every_motif_builds_grounded_mesh():
    for name in MOTIFS:
        r = engine.generate(name, small_params(name), outputs_wanted=('mesh',), max_px=140)
        m = r['mesh']
        assert m['faces'] > 50, name
        ys = [v[1] for v in m['vertices']]
        assert max(ys) <= 0.0 and min(ys) < -2, (name, min(ys), max(ys))
        assert r['overall']['depth_mm'] > 2, name


def test_stl_is_closed_and_files_are_valid():
    r = engine.generate('rosette', {'width': 200}, out_dir=TMP, max_px=60,
                        outputs_wanted=('preview', 'heightmap', 'stl', 'dxf', 'manifest'))
    data = open(r['files']['stl'], 'rb').read()
    n = struct.unpack('<I', data[80:84])[0]
    assert len(data) == 84 + 50 * n
    edges = {}
    for k in range(n):
        vals = struct.unpack('<12f', data[84 + 50 * k:84 + 50 * k + 48])
        tri = [tuple(round(c, 3) for c in vals[3 + 3 * i:6 + 3 * i]) for i in range(3)]
        for a, b in ((0, 1), (1, 2), (2, 0)):
            key = tuple(sorted((tri[a], tri[b])))
            edges[key] = edges.get(key, 0) + 1
    assert all(c == 2 for c in edges.values()), 'STL must be watertight'
    png = open(r['files']['heightmap_png16'], 'rb').read()
    assert png[:8] == b'\x89PNG\r\n\x1a\n' and png[24] == 16 and png[25] == 0, '16-bit greyscale'
    dxf = open(r['files']['dxf_outline'], encoding='utf-8').read()
    assert 'POLYLINE' in dxf and dxf.strip().endswith('EOF')
    man = json.load(open(r['files']['manifest'], encoding='utf-8'))
    assert man['units'] == 'mm' and man['unresolved_checks']
    try:
        import jsonschema
    except ImportError:
        return
    sch = json.load(open(os.path.join(ROOT, 'skills', 'architectural-ornamentation', 'templates',
                                      'ornament-parameters.schema.json'), encoding='utf-8'))
    jsonschema.validate(man, sch)


def test_module_lengths_and_validation():
    r = engine.generate('rosette', {'width': '0.5M'}, module_mm=400, outputs_wanted=(), max_px=60)
    assert r['parameters']['width'] == 200
    for bad in ({'width': 10}, {'colour': 3}):
        try:
            engine.generate('rosette', bad, outputs_wanted=(), max_px=40)
        except ValueError:
            continue
        raise AssertionError('expected ValueError for %r' % bad)


def test_fabrication_review_and_split():
    r = engine.generate('festoon', {'width': 2600}, outputs_wanted=(), max_px=120,
                        fabrication_opts={'material': 'eps', 'max_piece': [1200, 1000]})
    f = r['fabrication']
    assert f['tiles']['pieces'] >= 3 and len(f['tiles']['cut_lines_mm']['x']) >= 2
    assert any('coat' in w for w in r['warnings'])
    g = engine.generate('flutes', {'width': 600, 'height': 600}, outputs_wanted=(), max_px=80,
                        fabrication_opts={'material': 'grc'})
    assert g['fabrication']['weight_kg'] > 5


def test_profiles():
    vign = {'tuscan_cornice': (4 / 3, 4 / 3), 'doric_cornice': (1.5, 2.0), 'ionic_cornice': (1.75, 1 + 13 / 18),
            'corinthian_cornice': (2.0, 2 + 2 / 18)}
    for name in profiles.PRESETS:
        poly = profiles.preset(name, module_mm=200)
        assert not profiles.self_intersects(poly), name
        assert min(p[0] for p in poly) >= -0.01, name
        st = profiles.stats(poly)
        if name in vign:
            assert abs(st['height_mm'] - vign[name][0] * 200) < 0.6, name
            assert abs(st['projection_mm'] - vign[name][1] * 200) < 0.6, name
    custom = profiles.build([('fillet', 40, 20), ('ovolo', 30, 30), ('corona', 60, 40), ('cyma_recta', 50, 40), ('wash', 20, 130)])
    assert not profiles.self_intersects(custom)
    try:
        profiles.build([('banana', 1, 1)])
    except ValueError:
        pass
    else:
        raise AssertionError('unknown element accepted')


def test_rococo_onlay_family():
    from ornament.motifs import ONLAY_VARIANTS, ONLAY_CENTERS
    n = 0
    for v in ONLAY_VARIANTS:
        for c in ONLAY_CENTERS:
            r = engine.generate('scroll_onlay', {'width': 600, 'variant': v, 'center': c}, outputs_wanted=(), max_px=70)
            assert 0.8 * 600 < r['overall']['width_mm'] < 1.15 * 600, (v, c, r['overall'])
            n += 1
    assert n == len(ONLAY_VARIANTS) * len(ONLAY_CENTERS) >= 50
    r = engine.generate('scroll_onlay', {'width': 800}, outputs_wanted=(), max_px=60)
    assert r['parameters']['depth'] == 50.0, 'onlay default depth = width / 16'
    right = engine.generate('scroll_pair', {'width': 400}, outputs_wanted=(), max_px=90)
    left = engine.generate('scroll_pair', {'width': 400, 'side': 'left'}, outputs_wanted=(), max_px=90)
    assert abs(right['overall']['width_mm'] - left['overall']['width_mm']) < 25, 'left is the mirror of right'
    for m in ('corner_onlay', 'plume_corner', 'scroll_crest', 'scroll_drop', 'scroll_medallion', 'ribbon_bow',
              'floral_swag', 'rocaille_cartouche'):
        r = engine.generate(m, {'width': 300}, outputs_wanted=('mesh',), max_px=90)
        assert r['mesh']['faces'] > 100, m


def test_catalog_doc_in_sync():
    doc = open(os.path.join(ROOT, 'skills', 'architectural-ornamentation', 'references', 'motif-catalog.md'), encoding='utf-8').read()
    for name in MOTIFS:
        assert '`%s`' % name in doc, name
    assert set(mcp_tools.catalog({})['motifs']) == set(MOTIFS)


def _examples():
    """ornament_generate / ornament_profile calls in every SKILL.md and recipe template."""
    calls = []
    for path in glob.glob(os.path.join(ROOT, 'skills', '*', 'SKILL.md')):
        for block in re.findall(r'```json\n(.*?)```', open(path, encoding='utf-8').read(), re.S):
            dec = json.JSONDecoder()
            pos = 0
            block = block.strip()
            while pos < len(block):
                d, end = dec.raw_decode(block, pos)
                pos = end
                while pos < len(block) and block[pos] in ' \n\r\t':
                    pos += 1
                if isinstance(d, dict) and d.get('tool') in ('ornament_generate', 'ornament_profile'):
                    calls.append((path, d))
    for path in glob.glob(os.path.join(ROOT, 'skills', '*', 'templates', '*.recipe.json')):
        for st in json.load(open(path, encoding='utf-8'))['steps']:
            if st['tool'] in ('ornament_generate', 'ornament_profile'):
                calls.append((path, st))
    return calls


def test_skill_and_recipe_examples_run():
    sent = []

    def fake(cmd, params, timeout=None):
        sent.append(params['builder'])
        return {'created': [1]}

    calls = _examples()
    assert len(calls) >= 25, len(calls)
    for path, d in calls:
        args = {k: v for k, v in d.items() if k not in ('tool', 'why', 'approval_gate')}
        args['out_dir'] = os.path.join(TMP, 'ex')
        if d['tool'] == 'ornament_generate':
            args['detail'] = 'draft'
            args['outputs'] = ['manifest']
            args['return_preview'] = False
            res, _ = mcp_tools.generate(args, fake)
            assert res['overall']['width_mm'] > 0, path
        else:
            out = mcp_tools.profile(args, fake)
            assert not out['stats']['self_intersects'], path
    assert 'relief_mesh' in sent and 'sweep_moulding' in sent


if __name__ == '__main__':
    for fn in [v for k, v in sorted(globals().items()) if k.startswith('test_')]:
        fn()
        print('ok', fn.__name__)
    print('OK')
