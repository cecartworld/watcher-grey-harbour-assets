import bpy
from mathutils import Vector
sc=bpy.context.scene
R=bpy.data.objects['RopeRail']; cu=R.data
print('ROPE', cu.dimensions, cu.bevel_depth, cu.bevel_resolution, cu.resolution_u, [m.name for m in cu.materials], len(cu.splines), R.matrix_world.translation[:], 'bevel_obj', cu.bevel_object, cu.bevel_mode)
for i,s in enumerate(cu.splines):
    pts=[R.matrix_world@(p.co.xyz) for p in (s.points if s.type!='BEZIER' else s.bezier_points)]
    near=[ (j,tuple(round(c,2) for c in p)) for j,p in enumerate(pts) if p.x<-1 and 22<p.y<29]
    print('SPL',i,s.type,len(pts), 'first',tuple(round(c,2) for c in pts[0]),'last',tuple(round(c,2) for c in pts[-1]), 'near', near[:12])
P=bpy.data.objects['PierPosts']; me=P.data; mw=P.matrix_world
vs=[mw@v.co for v in me.vertices if abs((mw@v.co).x+1.415)<0.2 and abs((mw@v.co).y-23.95)<0.2]
print('POST', [m.name for m in me.materials], 'x',round(min(v.x for v in vs),3),round(max(v.x for v in vs),3),'y',round(min(v.y for v in vs),3),round(max(v.y for v in vs),3),'z',round(min(v.z for v in vs),3),round(max(v.z for v in vs),3), len(vs))
for o in bpy.data.objects:
    if o.type!='MESH' or o.hide_render or o.name.startswith('COL') or o.name in ('Water','GroundMist') or 'Mist' in o.name: o.hide_viewport=True
bpy.context.view_layer.update(); dg=bpy.context.evaluated_depsgraph_get()
for p in ((-1.8,24.62),(-2.22,24.62),(-2.22,25.22),(-2.3,26.93),(-1.8,26.0),(-2.2,26.0)):
    h,loc,n,i,ob,m=sc.ray_cast(dg,Vector((p[0],p[1],-0.2)),Vector((0,0,-1))); print('BED',p,round(loc.z,3) if h else None, ob.name if h else '')
d=bpy.data.objects.get('PierDeck') or next((o for o in bpy.data.objects if o.name.startswith('PierDeck')),None); print('DECK',d.name if d else None,[m.name for m in d.data.materials] if d else '')
