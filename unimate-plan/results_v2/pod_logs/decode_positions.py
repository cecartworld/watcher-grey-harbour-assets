"""Decode UniMate .npy motion features -> FK joint positions (canonical units / scale_factor) + simple metrics.
Run on pod inside the unimate venv from the repo root."""
import sys, os, glob, json
import numpy as np
sys.path.insert(0, '/workspace/unimate')
from unimate.utils.motion_utils import recover_unimate_joint_pos_from_rot, recover_unimate_root_quat_and_pos
cond_path, out_dir = sys.argv[1], sys.argv[2]
files = sys.argv[3:]
cond = np.load(cond_path, allow_pickle=True).item()['Watcher']
parents = np.asarray(cond['parents']); offsets = cond['tpos_offsets']; sf = float(cond.get('scale_factor', 1.0))
names = list(cond.get('joint_names', []))
os.makedirs(out_dir, exist_ok=True)
summary = {}
for f in files:
    d = np.load(f)
    pos = recover_unimate_joint_pos_from_rot(d, parents, offsets) / sf
    q, rpos = recover_unimate_root_quat_and_pos(d[:, 0])
    stem = os.path.splitext(os.path.basename(f))[0]
    np.savez(os.path.join(out_dir, stem + '_pos.npz'), positions=pos.astype(np.float32), parents=parents, joint_names=np.array(names), scale_factor=sf, fps=30)
    def j(n):
        return names.index(n) if n in names else None
    root = pos[:, 0]
    disp = root[-1] - root[0]
    path_len = float(np.linalg.norm(np.diff(root[:, [0, 2]], axis=0), axis=1).sum())
    # facing yaw from thighs
    m = {}
    li, ri = j('thigh_l'), j('thigh_r')
    if li is not None and ri is not None:
        v = pos[:, li] - pos[:, ri]
        yaw = np.degrees(np.unwrap(np.arctan2(v[:, 0], v[:, 2])))
        m['pelvis_yaw_change_deg'] = float(yaw[-1] - yaw[0])
        m['pelvis_yaw_range_deg'] = float(yaw.max() - yaw.min())
    hi, ni = j('head'), j('neck_01')
    if j('clavicle_l') is not None:
        v = pos[:, j('clavicle_l')] - pos[:, j('clavicle_r')]
        syaw = np.degrees(np.unwrap(np.arctan2(v[:, 0], v[:, 2])))
        m['shoulder_yaw_change_deg'] = float(syaw[-1] - syaw[0])
        if 'pelvis_yaw_change_deg' in m:
            m['shoulder_minus_pelvis_yaw_max_deg'] = float(np.abs(syaw - yaw).max())
    height = pos[..., 1].max(axis=1) - pos[..., 1].min(axis=1)
    m.update(dict(frames=int(d.shape[0]), joints=int(d.shape[1]), root_disp_xz=float(np.linalg.norm(disp[[0, 2]])),
                  root_path_len_xz=path_len, root_y_range=float(root[:, 1].max() - root[:, 1].min()),
                  body_height_min=float(height.min()), body_height_max=float(height.max()),
                  finite=bool(np.isfinite(pos).all())))
    for foot in ('foot_l', 'foot_r'):
        if j(foot) is not None:
            fp = pos[:, j(foot)]
            m[foot + '_travel_xz'] = float(np.linalg.norm(np.diff(fp[:, [0, 2]], axis=0), axis=1).sum())
    summary[stem] = m
json.dump(summary, open(os.path.join(out_dir, 'metrics.json'), 'w'), indent=1)
for k, v in summary.items():
    print(k, {a: (round(b, 3) if isinstance(b, float) else b) for a, b in v.items()})
