"""v6.1 layered-cloth clipping probe (radial rays from the body axis). For each (inner, outer) pair and each sampled frame:
  mode 'in'  (inner vertex must stay INSIDE the outer garment): poke = the ray from the axis to the vertex crosses the outer garment
             by more than TOL before reaching the vertex (e.g. trousers through coat tails, boots through a hem, skirt through an apron).
  mode 'out' (vertex must stay OUTSIDE the garment): poke = the outward ray from the vertex hits the garment more than TOL further out
             (e.g. hands sinking into the bodice / skirt / shawl, an apron sinking into the skirt).
Axis = pelvis (below the pelvis head) or spine_02 (above), x/y at the vertex height, so it follows the walk.
Usage (library): import clip_probe_v61 as CP; CP.run(name, clips=('Walk',), step=1) -> dict"""
import bpy, json
from mathutils import Vector
from mathutils.bvhtree import BVHTree
TOL = 0.004
HANDS = ('hand_', 'index_', 'middle_', 'ring_', 'pinky_', 'thumb_')
PAIRS = {
 'GentlemanTopHat': [('Trousers', 'CoatTails', 'in'), ('Trousers', 'Coat', 'in'), ('HANDS', 'Coat', 'out'), ('HANDS', 'CoatTails', 'out'), ('Cane', 'CoatTails', 'out')],
 'GirlPinafore':    [('Skirt', 'Apron', 'in'), ('Apron', 'Skirt', 'out'), ('Boots', 'Skirt', 'in'), ('HANDS', 'Skirt', 'out'), ('HANDS', 'Apron', 'out'), ('HANDS', 'Bodice', 'out')],
 'BoyCap':          [('Breeches', 'Coat', 'in'), ('HANDS', 'Coat', 'out')],
 'DockWorker':      [('Shirt', 'Waistcoat', 'in'), ('Trousers', 'Apron', 'in'), ('HANDS', 'Apron', 'out'), ('HANDS', 'Waistcoat', 'out')],
 'FishermanKnit':   [('Trousers', 'CoatSkirt', 'in'), ('HANDS', 'CoatSkirt', 'out'), ('HANDS', 'Coat', 'out')],
 'FishermanOilskin':[('Trousers', 'CoatSkirt', 'in'), ('HANDS', 'CoatSkirt', 'out'), ('HANDS', 'Coat', 'out')],
 'SailorStriped':   [('Trousers', 'Jersey', 'in'), ('HANDS', 'Jersey', 'out')],
 'WomanBonnet':     [('Boots', 'Skirt', 'in'), ('HANDS', 'Bodice', 'out'), ('HANDS', 'Skirt', 'out'), ('HANDS', 'Shawl', 'out'), ('Bodice', 'Shawl', 'in')],
}
def _verts(o, dg):
    e = o.evaluated_get(dg); me = e.to_mesh(); mw = o.matrix_world
    vs = [mw @ v.co for v in me.vertices]; fs = [tuple(p.vertices) for p in me.polygons]; e.to_mesh_clear(); return vs, fs
def hand_idx(body, rig):
    out = []
    for v in body.data.vertices:
        gs = [g for g in v.groups if body.vertex_groups[g.group].name in rig.data.bones]
        if gs:
            g = max(gs, key=lambda g: g.weight)
            if body.vertex_groups[g.group].name.startswith(HANDS): out.append(v.index)
    return out
def run(NAME, clips=('Walk',), step=1, pairs=None):
    sc = bpy.context.scene; rig = [o for o in bpy.data.objects if o.type == 'ARMATURE'][0]; ad = rig.animation_data
    O = lambda n: bpy.data.objects.get(NAME + '_' + n)
    pairs = pairs or PAIRS[NAME]; body = O('Body'); hidx = hand_idx(body, rig) if body else []
    res = {}
    saved = (ad.action, [t.mute for t in ad.nla_tracks])
    for clip in clips:
        tr = [t for t in ad.nla_tracks if t.name == f'{NAME}_{clip}']
        if not tr: continue
        act = tr[0].strips[0].action
        for t in ad.nla_tracks: t.mute = True
        ad.action = act
        if hasattr(ad, 'action_slot') and act.slots: ad.action_slot = act.slots[0]
        f0, f1 = int(act.frame_range[0]), int(act.frame_range[1])
        for (a, b, mode) in pairs:
            res[f'{clip}:{a}>{b}:{mode}'] = dict(frames=0, frames_poking=0, sum=0, max=0, depth=0.0)
        for f in range(f0, f1, step):
            sc.frame_set(f); dg = bpy.context.evaluated_depsgraph_get()
            pel = rig.matrix_world @ rig.pose.bones['pelvis'].head; sp = rig.matrix_world @ rig.pose.bones['spine_02'].head
            cache = {}
            def get(n):
                if n not in cache: cache[n] = _verts(body if n == 'HANDS' else O(n), dg)
                return cache[n]
            for (a, b, mode) in pairs:
                if (a != 'HANDS' and not O(a)) or not O(b): continue
                vs, _ = get(a); idx = hidx if a == 'HANDS' else range(len(vs))
                bv, bf = get(b); bvh = BVHTree.FromPolygons(bv, bf)
                zlo = min(p.z for p in bv) - 0.01; zhi = max(p.z for p in bv) + 0.01
                cnt = 0; dmax = 0.0
                for i in idx:
                    v = vs[i]
                    if not (zlo <= v.z <= zhi): continue
                    ax = pel if v.z <= pel.z else sp
                    A = Vector((ax.x, ax.y, v.z)); d = v - A; L = d.length
                    if L < 1e-4: continue
                    d /= L
                    if mode == 'in':
                        loc, nrm, fi, dist = bvh.ray_cast(A, d, L)
                        if loc is not None and L - dist > TOL: cnt += 1; dmax = max(dmax, L - dist)
                    else:
                        loc, nrm, fi, dist = bvh.ray_cast(v, d, 0.6)
                        if loc is not None and dist > TOL:
                            # only count a real overlap: the garment must be within 6 cm outside the vertex
                            if dist < 0.06: cnt += 1; dmax = max(dmax, dist)
                r = res[f'{clip}:{a}>{b}:{mode}']; r['frames'] += 1; r['sum'] += cnt; r['max'] = max(r['max'], cnt)
                r['frames_poking'] += 1 if cnt else 0; r['depth'] = round(max(r['depth'], dmax), 4)
    ad.action = saved[0]
    for t, m in zip(ad.nla_tracks, saved[1]): t.mute = m
    return res
if __name__ == '__main__':
    import sys
    a = sys.argv[sys.argv.index('--') + 1:]
    r = run(a[0], clips=tuple(a[1].split(',')), step=int(a[2]) if len(a) > 2 else 1)
    print('PROBE', a[0], json.dumps(r))
