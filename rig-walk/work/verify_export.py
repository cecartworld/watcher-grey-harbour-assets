import bpy, sys, math
f=sys.argv[sys.argv.index('--')+1]
bpy.ops.wm.read_factory_settings(use_empty=True)
if f.endswith('.glb'): bpy.ops.import_scene.gltf(filepath=f)
else: bpy.ops.import_scene.fbx(filepath=f, use_anim=True)
arms=[o for o in bpy.data.objects if o.type=='ARMATURE']; meshes=[o for o in bpy.data.objects if o.type=='MESH']
print("VER file",f.split('/')[-1],"armatures",len(arms),"bones",[len(a.data.bones) for a in arms],"meshes",len(meshes),"verts",sum(len(m.data.vertices) for m in meshes))
for a in bpy.data.actions: print("VER action",a.name, tuple(a.frame_range), len(a.fcurves))
a=arms[0]; sc=bpy.context.scene
if a.animation_data and a.animation_data.action:
    act=a.animation_data.action
else:
    act=[x for x in bpy.data.actions if 'Walk' in x.name and 'Cycle' not in x.name][0]; a.animation_data_create(); a.animation_data.action=act
for fr in (1,75,150):
    sc.frame_set(fr); p=a.matrix_world@a.pose.bones[[b.name for b in a.pose.bones if 'pelvis' in b.name][0]].head
    print("VER",act.name,"frame",fr,"pelvis world",tuple(round(v,3) for v in p))
