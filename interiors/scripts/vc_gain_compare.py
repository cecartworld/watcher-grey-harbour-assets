"""Median vertex-colour luminance (linear) of the baked VC in two GLBs -> in-game multiplier equivalent of the re-bake."""
import json, struct, sys
import numpy as np
def vc(p):
    b = open(p, 'rb').read(); n = struct.unpack('<I', b[12:16])[0]; j = json.loads(b[20:20 + n]); bin0 = 20 + n + 8
    out = []
    for m in j['meshes']:
        for pr in m['primitives']:
            if 'COLOR_0' not in pr['attributes']: continue
            mat = j['materials'][pr['material']]['name'] if 'material' in pr else ''
            if 'Glow' in mat or 'glow' in mat: continue
            a = j['accessors'][pr['attributes']['COLOR_0']]; bv = j['bufferViews'][a['bufferView']]
            nc = {'VEC3': 3, 'VEC4': 4}[a['type']]; ct = a['componentType']
            dt = {5126: np.float32, 5123: np.uint16, 5121: np.uint8}[ct]
            off = bin0 + bv.get('byteOffset', 0) + a.get('byteOffset', 0); st = bv.get('byteStride', 0) or nc * np.dtype(dt).itemsize
            raw = np.frombuffer(b, dtype=np.uint8, count=st * a['count'], offset=off).reshape(a['count'], st)
            arr = raw[:, :nc * np.dtype(dt).itemsize].copy().view(dt).reshape(a['count'], nc).astype(np.float64)
            if ct == 5123: arr /= 65535.0
            if ct == 5121: arr /= 255.0
            out.append(arr[:, :3])
    c = np.concatenate(out); return c @ [0.2126, 0.7152, 0.0722]
R = {}
for name, old, new in (('INT_TAVERN', 'work/tavern_v2/INT_TAVERN.glb', 'glb/INT_TAVERN.glb'), ('INT_TIMES', 'work/times_v1/INT_TIMES.glb', 'glb/INT_TIMES.glb')):
    a, b = vc(old), vc(new)
    R[name] = dict(old_median=round(float(np.median(a)), 4), new_median=round(float(np.median(b)), 4), ratio_median=round(float(np.median(b) / np.median(a)), 2),
                   old_p75=round(float(np.percentile(a, 75)), 4), new_p75=round(float(np.percentile(b, 75)), 4), ratio_mean=round(float(b.mean() / a.mean()), 2))
print(json.dumps(R, indent=1)); json.dump(R, open('glb/compare/vc_gain_compare.json', 'w'), indent=1)
