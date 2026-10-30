# v4: markers had been exported at origin; set intended world positions (Blender Z-up).
import bpy
M="/workspace/harbour-finish/arcade/kraken-claw/models/kraken_claw_cabinet.glb"
bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=M)
P={"Marker_ClawHome":(0.3,-0.24,1.40),"Marker_DropPoint":(0.3,-0.24,1.25),"Marker_PlayMin":(-0.42,0.345,0.99),"Marker_PlayMax":(0.42,-0.345,0.99)}
for n,p in P.items():
    bpy.context.view_layer.update(); bpy.data.objects[n].matrix_world.translation=p
bpy.context.view_layer.update()
for n in P: print("MARKER",n,tuple(round(v,3) for v in bpy.data.objects[n].matrix_world.translation))
bpy.ops.export_scene.gltf(filepath=M,export_format='GLB')
