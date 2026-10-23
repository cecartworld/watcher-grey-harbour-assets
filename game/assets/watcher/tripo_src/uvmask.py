import bpy, numpy as np
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath="/home/box/Downloads/human character 3d model.glb")
o=[o for o in bpy.data.objects if o.type=='MESH'][0]; me=o.data; uv=me.uv_layers.active.data
tris=[[uv[li].uv[:] for li in p.loop_indices] for p in me.polygons]
np.save("/workspace/harbour-finish/tripo/watcher/work/uvtris.npy",np.array([t[:3] for t in tris if len(t)>=3]))
