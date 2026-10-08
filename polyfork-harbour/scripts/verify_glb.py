"""re-import harbour-set.glb in an empty scene: count meshes/tris, confirm COLOR_0 arrived and is not white."""
import bpy, sys
f = sys.argv[sys.argv.index('--') + 1:][0]
bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=f)
ms = [o for o in bpy.data.objects if o.type == 'MESH']; tris = 0; white = 0; nocol = 0; tot = 0; lum = 0
for o in ms:
    me = o.data; me.calc_loop_triangles(); tris += len(me.loop_triangles)
    if not me.color_attributes: nocol += 1; continue
    for d in me.color_attributes[0].data:
        c = d.color; tot += 1; lum += (c[0] + c[1] + c[2]) / 3
        if min(c[:3]) > 0.9: white += 1
xs = [v for o in ms for v in [ (o.matrix_world @ o.data.vertices[0].co) ]]
print("VERIFY meshes %d  tris %d  no-colour %d  white corners %d / %d  mean linear lum %.3f  materials %s" %
      (len(ms), tris, nocol, white, tot, lum / max(1, tot), sorted({m.name for m in bpy.data.materials})))
