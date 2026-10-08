"""v6 ink-look preview of an interior blend (INT_TAVERN, INT_TIMES, ...); render-only, the blend is not saved.
The baked vertex colour is shown unlit (Emission), as Godot shows it with an unshaded / full-ambient material; glow and window
materials emit. On top runs the v6 compositor (ink_v6_comp.py: ink, depth fog, hatch, cross-hatch, paper grain; AgX High Contrast,
exposure 0.3), i.e. what the room should look like under Watcher's ink_v6 post shader.
args: <out.png> <cam empty or px,py,pz,tx,ty,tz (godot)> <lens> [w h] [fog_k]"""
import bpy, sys, os
from mathutils import Vector
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import ink_v6_comp
a = sys.argv[sys.argv.index('--') + 1:]; OUT, CAM, LENS = a[0], a[1], float(a[2])
W, H = (int(a[3]), int(a[4])) if len(a) > 4 else (960, 540); FOGK = float(a[5]) if len(a) > 5 else 0.03
sc = bpy.context.scene
EMIT_K = float(os.environ.get('EMIT_K', '1.0')); EMS = []      # test only: scale the vertex-colour emission (brightness sweep)
SWEEP = [float(t) for t in os.environ.get('SWEEP', '').split(',') if t]
def g(x, y, z): return Vector((x, -z, y))
for m in bpy.data.materials:
    if not m.use_nodes: continue
    nt = m.node_tree; b = nt.nodes.get('Principled BSDF')
    if not b or not b.inputs['Base Color'].links: continue
    src = b.inputs['Base Color'].links[0].from_socket
    em = nt.nodes.new('ShaderNodeEmission'); nt.links.new(src, em.inputs['Color']); em.inputs['Strength'].default_value = EMIT_K; EMS.append(em)
    out = [n for n in nt.nodes if n.type == 'OUTPUT_MATERIAL'][0]; nt.links.new(em.outputs['Emission'], out.inputs['Surface'])
for o in bpy.data.objects:
    if o.name.startswith('COL_'): o.hide_render = True
import re as _re
if os.environ.get('HIDE'):                 # preview state toggles: HIDE=regex hides matching objects and everything parented under them
    _h = _re.compile(os.environ['HIDE'])
    for o in bpy.data.objects:
        p_ = o
        while p_ is not None:
            if _h.search(p_.name): o.hide_render = True; break
            p_ = p_.parent
for spec in [t for t in os.environ.get('ANIM', '').split(';') if t]:      # pose an armature for the still: ANIM='obj:action:frame;...'
    on, an, fr = spec.split(':'); ob = bpy.data.objects[on]; ob.animation_data_create()
    for tr in ob.animation_data.nla_tracks: tr.mute = True
    ob.animation_data.action = bpy.data.actions[an]; sc.frame_set(int(fr))
for m in bpy.data.materials:                                           # glass (arcade_kit.mat_glass): see-through in the preview
    if 'glass_alpha' in m.keys() and m.use_nodes:
        nt = m.node_tree; out = [n for n in nt.nodes if n.type == 'OUTPUT_MATERIAL'][0]; b = nt.nodes.get('Principled BSDF')
        em = nt.nodes.new('ShaderNodeEmission'); em.inputs['Color'].default_value = b.inputs['Base Color'].default_value; em.inputs['Strength'].default_value = 0.6
        tr_ = nt.nodes.new('ShaderNodeBsdfTransparent'); mx = nt.nodes.new('ShaderNodeMixShader'); mx.inputs[0].default_value = float(m['glass_alpha'])
        nt.links.new(tr_.outputs[0], mx.inputs[1]); nt.links.new(em.outputs[0], mx.inputs[2]); nt.links.new(mx.outputs[0], out.inputs['Surface'])
w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; w.node_tree.nodes['Background'].inputs['Color'].default_value = (0.02, 0.02, 0.022, 1)
cd = bpy.data.cameras.new('c'); cd.lens = LENS; cd.clip_start = 0.05; cd.clip_end = 400.0; cam = bpy.data.objects.new('c', cd); sc.collection.objects.link(cam)
if ',' in CAM:
    v = [float(t) for t in CAM.split(',')]; p, t = g(*v[:3]), g(*v[3:6])
else:
    e = bpy.data.objects[CAM]; p = e.location.copy(); t = p + e.matrix_world.to_3x3() @ Vector((0, 1, 0)) * 3 + Vector((0, 0, -0.25))
cam.location = p; cam.rotation_euler = (t - p).to_track_quat('-Z', 'Y').to_euler(); sc.camera = cam
sc.render.engine = 'BLENDER_EEVEE_NEXT' if 'BLENDER_EEVEE_NEXT' in [e.identifier for e in bpy.types.RenderSettings.bl_rna.properties['engine'].enum_items] else 'BLENDER_EEVEE'
sc.eevee.taa_render_samples = 16
sc.render.resolution_x, sc.render.resolution_y = W, H; sc.render.resolution_percentage = 100
sc.render.filepath = OUT; sc.render.image_settings.file_format = 'PNG'
if os.environ.get('RAW'):            # test only: raw linear radiance (what an unshaded Godot material outputs before tonemap)
    sc.view_settings.view_transform = 'Standard'; sc.view_settings.look = 'None'; sc.view_settings.exposure = 0.0
    sc.render.image_settings.file_format = 'OPEN_EXR'; sc.render.image_settings.color_depth = '32'; OUT = OUT.replace('.png', '.exr'); sc.render.filepath = OUT
else:
    ink_v6_comp.setup(sc, fog_k=FOGK)
if SWEEP:
    for k in SWEEP:
        for em in EMS: em.inputs['Strength'].default_value = k
        sc.render.filepath = OUT.replace('.png', '_k%.2f.png' % k); bpy.ops.render.render(write_still=True); print('SAVED', sc.render.filepath)
else:
    bpy.ops.render.render(write_still=True); print('SAVED', OUT)
