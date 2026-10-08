"""Read-only GLB skeleton inspector (no Blender needed).
Usage: python3 inspect_watcher_skeleton.py <file.glb> [out.json]
Prints joint count, names, hierarchy depth, animations; writes JSON summary."""
import json, struct, sys
path = sys.argv[1]
with open(path, 'rb') as f:
    magic, ver, length = struct.unpack('<III', f.read(12))
    clen, ctype = struct.unpack('<II', f.read(8))
    gltf = json.loads(f.read(clen))
nodes = gltf['nodes']
parent = {}
for i, n in enumerate(nodes):
    for c in n.get('children', []):
        parent[c] = i
out = {'file': path, 'skins': [], 'animations': []}
for s in gltf.get('skins', []):
    joints = s['joints']; jset = set(joints)
    def depth(j):
        d = 0
        while j in parent and parent[j] in jset:
            j = parent[j]; d += 1
        return d
    names = [nodes[j].get('name') for j in joints]
    roots = [nodes[j]['name'] for j in joints if not (j in parent and parent[j] in jset)]
    par = {nodes[j]['name']: (nodes[parent[j]]['name'] if j in parent and parent[j] in jset else None) for j in joints}
    out['skins'].append({'name': s.get('name'), 'joint_count': len(joints), 'roots': roots,
                         'max_depth': max(depth(j) for j in joints), 'joints': names, 'parents': par,
                         'skeleton_root_node': nodes[s['skeleton']]['name'] if 'skeleton' in s else None})
for a in gltf.get('animations', []):
    acc = gltf['accessors']
    tmax = max(acc[sm['input']].get('max', [0])[0] for sm in a['samplers'])
    tgt = sorted({nodes[c['target']['node']]['name'] for c in a['channels'] if 'node' in c['target']})
    out['animations'].append({'name': a.get('name'), 'duration_s': round(tmax, 3), 'channels': len(a['channels']), 'animated_nodes': len(tgt)})
out['meshes'] = [m.get('name') for m in gltf.get('meshes', [])]
print(json.dumps({k: v for k, v in out.items()}, indent=1)[:6000])
if len(sys.argv) > 2:
    json.dump(out, open(sys.argv[2], 'w'), indent=1)
