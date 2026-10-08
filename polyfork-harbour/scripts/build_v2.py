"""v2 of the Grey Harbour set: ashen-grey Watcher skin, small head-up nudge, and the Pier Thing in the fog.
Run: blender -b harbour-set.blend -P scripts/build_v2.py -- [save]   (writes harbour-set-v2.blend; v1 untouched)"""
import bpy, sys, os, math
from mathutils import Quaternion
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
import creature
args = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []
sc = bpy.context.scene
CX = float(os.environ.get('PT_X', 1.2)); CY = float(os.environ.get('PT_Y', 22.0))

# ---------------------------------------------------------------- 1. ashen grey skin (+ grey brows), textures swapped so it exports
def swap(matname, nodename, path):
    m = bpy.data.materials[matname]
    n = m.node_tree.nodes.get(nodename) if nodename else next(n for n in m.node_tree.nodes if n.type == 'TEX_IMAGE')
    img = bpy.data.images.load(path, check_existing=True); img.colorspace_settings.name = 'sRGB'
    old = n.image; n.image = img; print('V2 swap', matname, old.name if old else None, '->', img.name); return m
skin = swap('Human.body', 'DiffuseTexture', os.path.join(ROOT, 'textures/watcher_skin_ashen.png'))
bsdf = next(n for n in skin.node_tree.nodes if n.type == 'BSDF_PRINCIPLED')
if not bsdf.inputs['Roughness'].is_linked: bsdf.inputs['Roughness'].default_value = max(0.5, bsdf.inputs['Roughness'].default_value)
bm = bpy.data.materials['Human.eyebrow009']
for n in bm.node_tree.nodes:
    if n.type == 'TEX_IMAGE' and n.image and 'brow' in n.image.name.lower():
        n.image = bpy.data.images.load(os.path.join(ROOT, 'textures/watcher_brows_grey.png'), check_existing=True); print('V2 brows grey')
# hair under the beanie: desaturate so nothing warm peeks out
for mn in ('Human.short02',):
    m = bpy.data.materials.get(mn)
    if not m: continue
    nt = m.node_tree; b = next(n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED'); inp = b.inputs['Base Color']
    if inp.is_linked:
        src = inp.links[0].from_socket; hs = nt.nodes.new('ShaderNodeHueSaturation'); hs.inputs['Saturation'].default_value = 0.0
        nt.links.new(src, hs.inputs['Color']); nt.links.new(hs.outputs['Color'], inp); print('V2 hair desat')

# ---------------------------------------------------------------- 2. head-up nudge (mocap holds the head ~12 deg down early on)
rig = bpy.data.objects['Human.rig']; act = rig.animation_data.action
fcs = [act.fcurves.find('pose.bones["head"].rotation_quaternion', index=i) for i in range(4)]
def nudge(f):   # radians of pitch-up (negative local X on this rig): stronger while the face is far, eased off near camera
    t = min(1, max(0, (f - 70) / 50.0)); t = t * t * (3 - 2 * t)
    return math.radians(8.0 - 3.0 * t)
for k in range(len(fcs[0].keyframe_points)):
    f = fcs[0].keyframe_points[k].co.x
    q = Quaternion([fcs[i].keyframe_points[k].co.y for i in range(4)]) @ Quaternion((1, 0, 0), -nudge(f))
    for i in range(4): fcs[i].keyframe_points[k].co.y = q[i]
for fc in fcs: fc.update()
print('V2 head nudge applied to', len(fcs[0].keyframe_points), 'keys')
# eye light: a touch more on the face (still cold, still camera-parented)
el = bpy.data.objects['EyeLight']; el.data.color = (0.82, 0.86, 0.95)   # a hair more neutral so the ashen skin reads grey, not blue
for f, e in ((1, 270.0), (60, 260.0), (115, 200.0), (150, 190.0)):   # more on the face while it is far and head-down
    el.data.energy = e; el.data.keyframe_insert('energy', frame=f)

# ---------------------------------------------------------------- 3. the Pier Thing
coll = bpy.data.collections.new('PierThing'); sc.collection.children.link(coll)
root = creature.build(coll, (CX, CY, 0.0), math.radians(float(os.environ.get('PT_RZ', -4.0))), (sc.frame_start, sc.frame_end))
S = float(os.environ.get('PT_S', 1.15)); root.scale = (S, S, S)
print('V2 creature at', tuple(root.location), 'scale', S)

# ---------------------------------------------------------------- output paths + save
sc.render.filepath = '//work/frames_v2/f_'
if 'save' in args:
    bpy.ops.file.pack_all()
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(ROOT, 'harbour-set-v2.blend'), compress=True)
    print('V2 saved')
