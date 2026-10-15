#!/usr/bin/env python3
"""Write a GLB holding only some top-level nodes of another GLB (no Blender; data copied byte for byte).
v6 (2 Oct 2026): builds assets/harbour/harbour-set-v6.glb from Ops' full world GLB (= the pier set with the v6
palette): every node that is NOT in the expansion GLB, NOT a collider (GH_COL_*) and NOT an empty is kept.
  python3 tools/v6/glb_subset.py <full.glb> <out.glb> --minus <expansion.glb> [--drop-prefix GH_COL_] [--drop-empties]
Works on flat GLBs (no node hierarchy, no skins/animations), which is what Ops' export_v6.py writes."""
import json, struct, sys, argparse

def read(p):
    b = open(p, 'rb').read()
    assert b[:4] == b'glTF'
    l0 = struct.unpack('<I', b[12:16])[0]
    g = json.loads(b[20:20 + l0])
    o = 20 + l0
    bin_ = b''
    if o < len(b):
        l1 = struct.unpack('<I', b[o:o + 4])[0]
        bin_ = b[o + 8:o + 8 + l1]
    return g, bin_

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('src'); ap.add_argument('out')
    ap.add_argument('--minus', default=None)
    ap.add_argument('--drop-prefix', action='append', default=[])
    ap.add_argument('--drop-empties', action='store_true')
    a = ap.parse_args()
    g, bin_ = read(a.src)
    minus = set()
    if a.minus:
        gm, _ = read(a.minus)
        minus = {n.get('name') for n in gm['nodes']}
    assert not any('children' in n for n in g['nodes']), 'flat GLBs only'
    keep = []
    for i in g['scenes'][g.get('scene', 0)]['nodes']:
        n = g['nodes'][i]; nm = n.get('name', '')
        if nm in minus or any(nm.startswith(p) for p in a.drop_prefix):
            continue
        if a.drop_empties and 'mesh' not in n:
            continue
        keep.append(i)
    meshes, accs, views, mats = {}, {}, {}, {}
    def remap(d, k):
        if k not in d: d[k] = len(d)
        return d[k]
    nodes = []
    for i in keep:
        n = dict(g['nodes'][i])
        if 'mesh' in n: n['mesh'] = remap(meshes, n['mesh'])
        nodes.append(n)
    out_meshes = [None] * len(meshes)
    for old, new in list(meshes.items()):
        m = json.loads(json.dumps(g['meshes'][old]))
        for pr in m['primitives']:
            pr['attributes'] = {k: remap(accs, v) for k, v in pr['attributes'].items()}
            if 'indices' in pr: pr['indices'] = remap(accs, pr['indices'])
            if 'material' in pr: pr['material'] = remap(mats, pr['material'])
            assert 'targets' not in pr
        out_meshes[new] = m
    out_accs = [None] * len(accs)
    for old, new in accs.items():
        ac = dict(g['accessors'][old]); assert 'sparse' not in ac
        ac['bufferView'] = remap(views, ac['bufferView']); out_accs[new] = ac
    out_views = [None] * len(views); blob = bytearray()
    for old, new in sorted(views.items(), key=lambda kv: kv[1]):
        v = dict(g['bufferViews'][old])
        data = bin_[v.get('byteOffset', 0):v.get('byteOffset', 0) + v['byteLength']]
        while len(blob) % 4: blob += b'\0'
        v['byteOffset'] = len(blob); v['buffer'] = 0; blob += data; out_views[new] = v
    while len(blob) % 4: blob += b'\0'
    out_mats = [None] * len(mats)
    for old, new in mats.items():
        mt = g['materials'][old]; assert 'baseColorTexture' not in json.dumps(mt) or not g.get('textures')
        out_mats[new] = mt
    o = {k: v for k, v in g.items() if k not in ('nodes', 'meshes', 'accessors', 'bufferViews', 'buffers', 'materials', 'scenes', 'scene')}
    o.update(scene=0, scenes=[{'name': 'Scene', 'nodes': list(range(len(nodes)))}], nodes=nodes, meshes=out_meshes,
             accessors=out_accs, bufferViews=out_views, materials=out_mats, buffers=[{'byteLength': len(blob)}])
    js = json.dumps(o, separators=(',', ':')).encode()
    while len(js) % 4: js += b' '
    total = 12 + 8 + len(js) + 8 + len(blob)
    with open(a.out, 'wb') as f:
        f.write(b'glTF' + struct.pack('<II', 2, total))
        f.write(struct.pack('<I', len(js)) + b'JSON' + js)
        f.write(struct.pack('<I', len(blob)) + b'BIN\0' + bytes(blob))
    print('kept %d of %d nodes, %d meshes, %.1f MB -> %s' % (len(nodes), len(g['nodes']), len(out_meshes), total / 1e6, a.out))

main()
