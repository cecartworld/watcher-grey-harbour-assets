import bpy, bmesh
from collections import defaultdict
me = bpy.data.objects['Coat'].data
bm = bmesh.new(); bm.from_mesh(me); bm.verts.ensure_lookup_table()
# boundary edge loops summary: cluster by position
bnd = [e for e in bm.edges if e.is_boundary]
print('boundary', len(bnd))
# group boundary verts into loops
import bpy
seen=set(); loops=[]
for e in bnd:
    if e.index in seen: continue
    # walk
    loop=[e]
    seen.add(e.index)
    # simple: collect connected
# connected components of boundary
from collections import deque
adj=defaultdict(list)
for e in bnd:
    adj[e.verts[0].index].append(e); adj[e.verts[1].index].append(e)
vis=set(); comps=[]
for e in bnd:
    if e.index in vis: continue
    q=deque([e]); vis.add(e.index); comp=[]
    while q:
        ee=q.popleft(); comp.append(ee)
        for v in ee.verts:
            for e2 in adj[v.index]:
                if e2.index not in vis:
                    vis.add(e2.index); q.append(e2)
    comps.append(comp)
print('boundary components', len(comps))
for c in sorted(comps, key=len, reverse=True)[:12]:
    vs=set()
    for e in c:
        vs |= set(e.verts)
    xs=[v.co.x for v in vs]; ys=[v.co.y for v in vs]; zs=[v.co.z for v in vs]
    print(f'  nE={len(c)} nV={len(vs)} x {min(xs):.2f}..{max(xs):.2f} y {min(ys):.2f}..{max(ys):.2f} z {min(zs):.2f}..{max(zs):.2f}')

def section(z0, tol=0.01):
    pts=[]
    for e in bm.edges:
        a,b=e.verts
        za,zb=a.co.z,b.co.z
        if (za-z0)*(zb-z0) > 0 and abs(za-z0)>tol and abs(zb-z0)>tol: continue
        if abs(zb-za)<1e-9: continue
        t=(z0-za)/(zb-za)
        if -0.02<=t<=1.02:
            p=a.co.lerp(b.co, max(0,min(1,t)))
            pts.append((round(p.x,3), round(p.y,3)))
    return pts
for z0 in (1.45, 1.25, 1.05, 0.85, 0.65):
    pts=section(z0)
    # keep front half y<0
    fr=sorted([p for p in pts if p[1] < -0.05], key=lambda p: p[0])
    print('Z', z0, 'front pts', len(fr))
    # print a sparse polyline
    step=max(1,len(fr)//24)
    print('  ', fr[::step])
