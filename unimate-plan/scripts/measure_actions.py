"""Measure simple prompt-adherence numbers for every Watcher_UniMate_* action in a retarget .blend.
Run: blender -b <retarget.blend> -P measure_actions.py -- <out.json>"""
import bpy, sys, json, math
from mathutils import Vector
OUT = sys.argv[sys.argv.index('--') + 1:][0]
sc = bpy.context.scene; rig = bpy.data.objects['Human.rig']
def fwd_yaw(pb):
    M = rig.matrix_world @ pb.matrix
    # bones' rest forward = -Y in armature space at rest; take the bone-space vector that maps to -Y at rest
    v = M.to_3x3() @ (pb.bone.matrix_local.to_3x3().inverted() @ Vector((0, -1, 0)))
    return math.degrees(math.atan2(v.x, -v.y)), v
def unwrap(a):
    out = [a[0]]
    for x in a[1:]:
        d = (x - out[-1] + 180) % 360 - 180; out.append(out[-1] + d)
    return out
res = {}
for a in sorted([a for a in bpy.data.actions if a.name.startswith('Watcher_UniMate_')], key=lambda a: a.name):
    rig.animation_data.action = a
    f0, f1 = int(a.frame_range[0]), int(a.frame_range[1])
    py, hy, sy, hp, pz, pxy = [], [], [], [], [], []
    for f in range(f0, f1 + 1):
        sc.frame_set(f)
        pb = rig.pose.bones
        y1, _ = fwd_yaw(pb['pelvis']); y2, hv = fwd_yaw(pb['head']); y3, _ = fwd_yaw(pb['spine_03'])
        py.append(y1); hy.append(y2); sy.append(y3)
        hp.append(math.degrees(math.atan2(-hv.z, math.hypot(hv.x, hv.y))))   # + = head looking down
        P = (rig.matrix_world @ pb['pelvis'].matrix).to_translation(); pz.append(P.z); pxy.append((P.x, P.y))
    py, hy, sy = unwrap(py), unwrap(hy), unwrap(sy)
    rel = [h - p for h, p in zip(hy, py)]
    trav = math.hypot(pxy[-1][0] - pxy[0][0], pxy[-1][1] - pxy[0][1])
    path = sum(math.hypot(pxy[i + 1][0] - pxy[i][0], pxy[i + 1][1] - pxy[i][1]) for i in range(len(pxy) - 1))
    # speed over the last 0.5 s (stop check)
    k = 12; tail = math.hypot(pxy[-1][0] - pxy[-1 - k][0], pxy[-1][1] - pxy[-1 - k][1]) / (k / 24)
    head = math.hypot(pxy[k][0] - pxy[0][0], pxy[k][1] - pxy[0][1]) / (k / 24)
    res[a.name[len('Watcher_UniMate_'):]] = dict(
        frames=f1 - f0 + 1, pelvis_yaw_change=round(py[-1] - py[0], 1),
        head_minus_pelvis_yaw_maxabs=round(max(abs(x) for x in rel), 1),
        head_minus_pelvis_yaw_end=round(rel[-1], 1),
        spine3_minus_pelvis_yaw_maxabs=round(max(abs(s - p) for s, p in zip(sy, py)), 1),
        head_pitch_down_mean=round(sum(hp) / len(hp), 1), head_pitch_down_end=round(hp[-1], 1),
        pelvis_travel_m=round(trav, 2), pelvis_path_m=round(path, 2),
        speed_first_0p5s=round(head, 2), speed_last_0p5s=round(tail, 2),
        pelvis_z_range=[round(min(pz), 3), round(max(pz), 3)])
json.dump(res, open(OUT, 'w'), indent=1)
for k, v in res.items(): print('MEASURE', k, json.dumps(v))
