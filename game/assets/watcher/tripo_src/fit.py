import bpy, bmesh, math, numpy as np, mathutils, json, sys
from mathutils import Vector, Quaternion
W='/workspace/harbour-finish/watcher-look/work/'
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath="/workspace/harbour-tripo-wt/game/assets/watcher/watcher-game.glb")
arm=bpy.data.objects["Human.rig_export"]
olds=[o for o in bpy.data.objects if o.type=='MESH' and o.parent==arm]
for o in bpy.data.objects:
    if o.name=="Icosphere": bpy.data.objects.remove(o)
arm.animation_data.action=None
for t in arm.pose.bones: t.rotation_quaternion=(1,0,0,0); t.location=(0,0,0); t.scale=(1,1,1)
bpy.context.view_layer.update()
before=set(bpy.data.objects)
bpy.ops.import_scene.gltf(filepath="/home/box/Downloads/human character 3d model.glb")
tr=[o for o in set(bpy.data.objects)-before if o.type=='MESH'][0]
root=tr.parent
# bake transform: rotate 180 about Z (Tripo faces +Y, rig faces -Y), scale to the rig's sole..crown span
co=np.array([v.co[:] for v in tr.data.vertices]); h=co[:,2].max()-co[:,2].min()
SOLE,CROWN=-0.0281,1.9255
s=(CROWN-SOLE)/h
M=mathutils.Matrix.Translation((0,0,SOLE))@mathutils.Matrix.Scale(s,4)@mathutils.Matrix.Translation((-(co[:,0].max()+co[:,0].min())/2,-(co[:,1].max()+co[:,1].min())/2,-co[:,2].min()))
tr.data.transform(M); tr.parent=None; tr.matrix_world=mathutils.Matrix.Identity(4)
bpy.data.objects.remove(root)
tr.name="WatcherTripo"; tr.data.name="WatcherTripo"
# weld the Tripo import's UV-seam vertex splits first (UVs stay per-loop): v3 decimated + smoothed ~200 loose islands,
# which pulled every seam apart into see-through cracks (14.5k open edges on LOD0 = the black/background blotches in game)
bm=bmesh.new(); bm.from_mesh(tr.data); nv=len(bm.verts); bmesh.ops.remove_doubles(bm,verts=bm.verts,dist=1e-5); print("WELD",nv,"->",len(bm.verts)); bm.to_mesh(tr.data); bm.free()
co=np.array([v.co[:] for v in tr.data.vertices])
# old rest mesh points
dg=bpy.context.evaluated_depsgraph_get()
oc=[]
for o in olds:
    e=o.evaluated_get(dg); m=e.to_mesh(); oc+= [ (o.matrix_world@v.co)[:] for v in m.vertices]; e.to_mesh_clear()
oc=np.array(oc)
def tip(c,side):
    sel=c[(c[:,2]>0.7)&(c[:,2]<1.45)]
    i=np.argmax(sel[:,0]*side); return sel[i]
rep={}
for side,suf in ((1,'l'),(-1,'r')):
    sh=arm.matrix_world@arm.data.bones['upperarm_'+suf].head_local
    a=Vector(tip(oc,side))-sh; b=Vector(tip(co,side))-sh
    rep[suf]=dict(old_tip=list(tip(oc,side)),new_tip=list(tip(co,side)),angle_deg=math.degrees(a.angle(b)),len_ratio=b.length/a.length)
print("ARMFIT",json.dumps(rep))
# --- decimate to LODs (UVs preserved) ---
def lod(name,target):
    o=tr.copy(); o.data=tr.data.copy(); o.name=name; bpy.context.collection.objects.link(o)
    bpy.context.view_layer.objects.active=o
    me=o.data; bm=bmesh.new(); bm.from_mesh(me); bmesh.ops.triangulate(bm,faces=bm.faces); bm.to_mesh(me); bm.free()
    n=len(me.polygons); d=o.modifiers.new("dec",'DECIMATE'); d.ratio=target/n; d.use_collapse_triangulate=True
    bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.ops.object.modifier_apply(modifier="dec")
    # light geometric relax: Tripo folds/inner shells read as speckled depth outlines in ink_v6
    rl=o.modifiers.new("rl",'SMOOTH'); rl.factor=0.5; rl.iterations=4
    bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active=o; bpy.ops.object.modifier_apply(modifier="rl")
    # smoothed custom normals (toon bands in watcher_ink read the raw decimated normals as blotches)
    sm=o.copy(); sm.data=o.data.copy(); bpy.context.collection.objects.link(sm)
    md=sm.modifiers.new("sm",'SMOOTH'); md.factor=1.0; md.iterations=12
    bpy.ops.object.select_all(action='DESELECT'); sm.select_set(True); bpy.context.view_layer.objects.active=sm; bpy.ops.object.modifier_apply(modifier="sm")
    bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active=o
    bpy.ops.object.shade_smooth()
    dt=o.modifiers.new("nt",'DATA_TRANSFER'); dt.object=sm; dt.use_loop_data=True; dt.data_types_loops={'CUSTOM_NORMAL'}; dt.loop_mapping='NEAREST_POLYNOR'
    bpy.ops.object.modifier_apply(modifier="nt"); bpy.data.objects.remove(sm)
    print("LOD",name,len(o.data.polygons)); return o
lod0=lod("WatcherTripo_LOD0",15000); lod1=lod("WatcherTripo_LOD1",5000)
# --- skinning: duplicate armature, pose arms to the Tripo arm angle, apply as rest, auto weights, back-pose, bake ---
tmp=arm.copy(); tmp.data=arm.data.copy(); tmp.animation_data_clear(); bpy.context.collection.objects.link(tmp)
bpy.context.view_layer.objects.active=tmp; bpy.ops.object.mode_set(mode='POSE')
qs={}
for side,suf in ((1,'l'),(-1,'r')):
    pb=tmp.pose.bones['upperarm_'+suf]; sh=tmp.matrix_world@pb.head
    a=(Vector(rep[suf]['old_tip'])-sh).normalized(); b=(Vector(rep[suf]['new_tip'])-sh).normalized()
    rw=a.rotation_difference(b)  # world/armature space
    bm_=pb.bone.matrix_local.to_3x3()
    ql=(bm_.inverted()@rw.to_matrix()@bm_).to_quaternion()
    pb.rotation_mode='QUATERNION'; pb.rotation_quaternion=ql; qs[suf]=ql
bpy.context.view_layer.update()
bpy.ops.pose.select_all(action='SELECT'); bpy.ops.pose.armature_apply(selected=False)
bpy.ops.object.mode_set(mode='OBJECT')
# old meshes posed to match (for weight transfer on coat/clothes)
src=[]
for o in olds:
    c=o.copy(); c.data=o.data.copy(); bpy.context.collection.objects.link(c)
    for md in c.modifiers:
        if md.type=='ARMATURE': md.object=arm
    src.append(c)
# pose real armature arms the same way to evaluate posed old meshes
for suf,q in qs.items():
    pb=arm.pose.bones['upperarm_'+suf]; pb.rotation_mode='QUATERNION'; pb.rotation_quaternion=q
bpy.context.view_layer.update()
for c in src:
    bpy.ops.object.select_all(action='DESELECT'); c.select_set(True); bpy.context.view_layer.objects.active=c
    for md in list(c.modifiers): bpy.ops.object.modifier_apply(modifier=md.name)
    c.parent=None
bpy.ops.object.select_all(action='DESELECT')
for c in src: c.select_set(True)
bpy.context.view_layer.objects.active=src[0]; bpy.ops.object.join(); srcj=src[0]; srcj.name="OldPosed"
for suf in qs: arm.pose.bones['upperarm_'+suf].rotation_quaternion=(1,0,0,0)
bones=[b.name for b in arm.data.bones]
ARMB=lambda n: any(k in n for k in ('clavicle','upperarm','lowerarm','hand','index','middle','pinky','ring','thumb'))
def skin(o):
    # geometric arm weights in the Tripo arm pose (tmp rest): nearest bone segment; arm chain only
    segs=[(bb.name,np.array((tmp.matrix_world@bb.head_local)[:]),np.array((tmp.matrix_world@bb.tail_local)[:])) for bb in tmp.data.bones if bb.name!='Root']
    P=np.array([v.co[:] for v in o.data.vertices]); D=[]
    for n,h,t in segs:
        d=t-h; u=np.clip(((P-h)@d)/max(d@d,1e-9),0,1); D.append(np.linalg.norm(P-(h+u[:,None]*d),axis=1))
    D=np.array(D).T; names=[x[0] for x in segs]
    auto=[]
    for row in D:
        idx=np.argsort(row)[:3]
        if not ARMB(names[idx[0]]) or (names[idx[0]][:5] in ('upper','clavi') and row[idx[0]]>0.2): auto.append({}); continue
        w=1/np.maximum(row[idx],1e-3)**2; w=w/w.sum()
        auto.append({names[i]:float(x) for i,x in zip(idx,w)})
    for b in bones: o.vertex_groups.new(name=b)
    dt=o.modifiers.new("dt",'DATA_TRANSFER'); dt.object=srcj; dt.use_vert_data=True
    dt.data_types_verts={'VGROUP_WEIGHTS'}; dt.vert_mapping='POLYINTERP_NEAREST'; dt.layers_vgroup_select_src='ALL'; dt.layers_vgroup_select_dst='NAME'
    bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active=o
    bpy.ops.object.modifier_apply(modifier="dt")
    nb=0
    for v,aw in zip(o.data.vertices,auto):
        armw=0.85*sum(w for n,w in aw.items() if ARMB(n))
        if armw>0.35:
            nb+=1
            cur={o.vertex_groups[g.group].name:g.weight for g in v.groups}
            for n in cur: o.vertex_groups[n].remove([v.index])
            mix={}
            for n,w in cur.items(): mix[n]=mix.get(n,0)+w*(1-armw)
            for n,w in aw.items(): mix[n]=mix.get(n,0)+w*armw
            for n,w in mix.items():
                if w>1e-3: o.vertex_groups[n].add([v.index],w,'REPLACE')
    print("ARMBLEND",o.name,nb)
    bpy.ops.object.mode_set(mode='WEIGHT_PAINT')
    bpy.ops.object.vertex_group_smooth(group_select_mode='ALL',factor=0.5,repeat=3)
    bpy.ops.object.vertex_group_limit_total(group_select_mode='ALL',limit=4)
    bpy.ops.object.vertex_group_normalize_all(lock_active=False)
    bpy.ops.object.mode_set(mode='OBJECT')
    # unweighted check
    zero=sum(1 for v in o.data.vertices if sum(g.weight for g in v.groups)<1e-4)
    print("UNWEIGHTED",o.name,zero)
    # bake from tmp-rest (Tripo arm pose) back to original rest via tmp armature posed with inverse
    am=o.modifiers.new("arm",'ARMATURE'); am.object=tmp
    for suf,q in qs.items():
        pb=tmp.pose.bones['upperarm_'+suf]; pb.rotation_mode='QUATERNION'; pb.rotation_quaternion=q.inverted()
    bpy.context.view_layer.update()
    bpy.ops.object.modifier_apply(modifier="arm")
    o.parent=arm; o.matrix_parent_inverse=arm.matrix_world.inverted()
    am=o.modifiers.new("Armature",'ARMATURE'); am.object=arm
skin(lod0); skin(lod1)
# material: graded albedo + normal + ORM
mat=bpy.data.materials.new("WatcherTripoMat"); mat.use_nodes=True
nt=mat.node_tree; bsdf=nt.nodes["Principled BSDF"]
def img(p,cs):
    n=nt.nodes.new('ShaderNodeTexImage'); n.image=bpy.data.images.load(W+p); n.image.colorspace_settings.name=cs; return n
a=img('watcher_tripo_albedo.png','sRGB'); nt.links.new(a.outputs[0],bsdf.inputs['Base Color'])
nm=img('watcher_tripo_normal.png','Non-Color'); nmap=nt.nodes.new('ShaderNodeNormalMap'); nt.links.new(nm.outputs[0],nmap.inputs[1]); nt.links.new(nmap.outputs[0],bsdf.inputs['Normal'])
orm=img('watcher_tripo_orm.png','Non-Color'); sp=nt.nodes.new('ShaderNodeSeparateColor'); nt.links.new(orm.outputs[0],sp.inputs[0]); nt.links.new(sp.outputs[1],bsdf.inputs['Roughness']); nt.links.new(sp.outputs[2],bsdf.inputs['Metallic'])
for o in (lod0,lod1): o.data.materials.clear(); o.data.materials.append(mat)
# cleanup scene objects not exported
for o in [tr,srcj,tmp]+olds: bpy.data.objects.remove(o)
bpy.ops.wm.save_as_mainfile(filepath=W+'watcher_tripo_rigged.blend')
out='/workspace/harbour-finish/watcher-look/work/out/'
for keep,fn in ((lod0,'watcher-tripo.glb'),(lod1,'watcher-tripo-lod1.glb')):
    other=lod1 if keep is lod0 else lod0
    other.hide_set(True); keep.hide_set(False)
    bpy.ops.object.select_all(action='DESELECT'); keep.select_set(True); arm.select_set(True)
    bpy.ops.export_scene.gltf(filepath=out+fn,use_selection=True,export_format='GLB',export_animations=True,export_animation_mode='ACTIONS',export_image_format='AUTO',export_apply=False,export_normals=True)
    print("EXPORTED",fn)
