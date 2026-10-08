import bpy, numpy as np
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath='/workspace/watcher-grey-harbour/rig-walk/watcher-walk-anim.glb')
a=[o for o in bpy.data.objects if o.type=='ARMATURE'][0]; sc=bpy.context.scene
a.animation_data.action=bpy.data.actions['Watcher_WalkCycle_InPlace']
def J(f):
    sc.frame_set(f); return np.array([list(a.matrix_world@pb.head) for pb in a.pose.bones])
P={f:J(f) for f in (1,2,34,35,36)}
print("LOOP step 34->35 max %.4f  35->36 %.4f  36->1(wrap) %.4f  1->2 %.4f" % tuple(np.abs(P[b]-P[a_]).max() for a_,b in ((34,35),(35,36),(36,1),(1,2))))
