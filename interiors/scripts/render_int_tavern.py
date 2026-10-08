"""Preview renders of INT_TAVERN (render-only, the blend is not saved): the baked vertex colour is shown unlit (Emission), which is
what Godot shows with an unshaded / full-ambient material; *_Glow and the window cards emit. args: <out.png> <cam empty or px,py,pz,tx,ty,tz (godot)> <lens> [w h]"""
import bpy, sys, math
from mathutils import Vector
a = sys.argv[sys.argv.index('--') + 1:]; OUT, CAM, LENS = a[0], a[1], float(a[2]); W, H = (int(a[3]), int(a[4])) if len(a) > 4 else (1280, 720)
sc = bpy.context.scene
def g(x, y, z): return Vector((x, -z, y))
for m in bpy.data.materials:
    if m.name in ('INT_TAVERN_VC', 'INT_TAVERN_Signs'):
        nt = m.node_tree; b = nt.nodes['Principled BSDF']; src = b.inputs['Base Color'].links[0].from_socket
        em = nt.nodes.new('ShaderNodeEmission'); nt.links.new(src, em.inputs['Color']); em.inputs['Strength'].default_value = 1.0
        out = [n for n in nt.nodes if n.type == 'OUTPUT_MATERIAL'][0]; nt.links.new(em.outputs['Emission'], out.inputs['Surface'])
for o in bpy.data.objects:
    if o.name.startswith('COL_'): o.hide_render = True
w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; w.node_tree.nodes['Background'].inputs['Color'].default_value = (0.02, 0.02, 0.02, 1)
cd = bpy.data.cameras.new('c'); cd.lens = LENS; cd.clip_start = 0.05; cam = bpy.data.objects.new('c', cd); sc.collection.objects.link(cam)
if ',' in CAM:
    v = [float(t) for t in CAM.split(',')]; p, t = g(*v[:3]), g(*v[3:6])
else:
    e = bpy.data.objects[CAM]; p = e.location.copy(); t = p + e.matrix_world.to_3x3() @ Vector((0, 1, 0)) * 3 + Vector((0, 0, -0.25))
cam.location = p; cam.rotation_euler = (t - p).to_track_quat('-Z', 'Y').to_euler(); sc.camera = cam
sc.render.engine = 'BLENDER_EEVEE_NEXT' if 'BLENDER_EEVEE_NEXT' in [e.identifier for e in bpy.types.RenderSettings.bl_rna.properties['engine'].enum_items] else 'BLENDER_EEVEE'
sc.eevee.taa_render_samples = 16
try: sc.eevee.use_bloom = True
except Exception: pass
sc.view_settings.view_transform = 'Standard'; sc.view_settings.look = 'None'
sc.render.resolution_x, sc.render.resolution_y = W, H; sc.render.filepath = OUT; sc.render.image_settings.file_format = 'PNG'
bpy.ops.render.render(write_still=True); print('SAVED', OUT)
