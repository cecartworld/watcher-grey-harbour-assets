import bpy
sc=bpy.context.scene
arm=bpy.data.objects['Human.rig']
act=bpy.data.actions['Watcher_Kimodo_walk_natural_A']
arm.animation_data.action=act
if arm.animation_data.nla_tracks:
    for t in list(arm.animation_data.nla_tracks): arm.animation_data.nla_tracks.remove(t)
pb=arm.pose.bones
zs={}
for f in range(1,145):
    sc.frame_set(f); zs[f]=(arm.matrix_world @ pb['foot_l'].head).z
mins=[f for f in range(26,143) if zs[f]<=zs[f-1] and zs[f]<=zs[f+1] and zs[f]<min(zs.values())+0.03]
# collapse runs
c=[]
for f in mins:
    if not c or f-c[-1]>25: c.append(f)
print("CONTACTS",c)
f0,f1=c[1],c[2]
print("CYCLE",f0,f1,f1-f0)
# keep only the armature
for o in list(bpy.data.objects):
    if o!=arm: bpy.data.objects.remove(o,do_unlink=True)
for a in list(bpy.data.actions):
    if a!=act: bpy.data.actions.remove(a)
act.name='Watcher_Walk_Kimodo'
sc.frame_start=f0; sc.frame_end=f1
bpy.ops.export_scene.gltf(filepath='/workspace/gh-kimodo-walk/watcher_walk_kimodo.glb', export_format='GLB',
    export_animations=True, export_frame_range=True, export_force_sampling=True, export_anim_single_armature=True,
    export_skins=True, export_morph=False, export_def_bones=False, export_animation_mode='ACTIONS')
print("DONE")
