"""Sand-plane scene with MeatClown_Flyer_Beach + ink preview.
blender -b -t 2 --factory-startup --python scripts/render_flyer_beach.py
-> glb/MeatClown_Flyer_Beach_preview.png, work/chk/flyer_beach_wb.png"""
import bpy, os, math, sys
from mathutils import Vector
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, 'scripts'))
import ink_v6_comp
OUT = os.path.join(ROOT, 'glb', 'MeatClown_Flyer_Beach_preview.png')
GLB = os.path.join(ROOT, 'glb', 'MeatClown_Flyer_Beach.glb')
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
bpy.ops.mesh.primitive_plane_add(size=4.0, location=(0, 0, 0))
sand = bpy.context.active_object; sand.name = 'Sand'
mat = bpy.data.materials.new('SandM'); mat.use_nodes = True
bsdf = mat.node_tree.nodes['Principled BSDF']
bsdf.inputs['Base Color'].default_value = (0.72, 0.62, 0.42, 1)
bsdf.inputs['Roughness'].default_value = 0.95
sand.data.materials.append(mat)
before = set(bpy.data.objects)
bpy.ops.import_scene.gltf(filepath=GLB)
for o in bpy.data.objects:
    if o not in before and o.parent is None:
        o.location.z = 0.01
# emission for textured flyer mats (ink path expects emit)
for m in bpy.data.materials:
    if not m.use_nodes: continue
    nt = m.node_tree; b = nt.nodes.get('Principled BSDF')
    if not b: continue
    src = b.inputs['Base Color']
    em = nt.nodes.new('ShaderNodeEmission'); em.inputs['Strength'].default_value = 1.0
    if src.links: nt.links.new(src.links[0].from_socket, em.inputs['Color'])
    else: em.inputs['Color'].default_value = src.default_value
    out = [n for n in nt.nodes if n.type == 'OUTPUT_MATERIAL'][0]
    nt.links.new(em.outputs['Emission'], out.inputs['Surface'])
w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True
w.node_tree.nodes['Background'].inputs['Color'].default_value = (0.55, 0.62, 0.72, 1)
w.node_tree.nodes['Background'].inputs['Strength'].default_value = 0.7
cd = bpy.data.cameras.new('c'); cam = bpy.data.objects.new('c', cd); sc.collection.objects.link(cam)
p = Vector((0.55, -0.85, 0.55)); t = Vector((0.0, 0.0, 0.08))
cam.location = p; cam.rotation_euler = (t - p).to_track_quat('-Z', 'Y').to_euler(); sc.camera = cam; cd.lens = 50
sc.render.engine = 'BLENDER_EEVEE_NEXT' if 'BLENDER_EEVEE_NEXT' in [e.identifier for e in bpy.types.RenderSettings.bl_rna.properties['engine'].enum_items] else 'BLENDER_EEVEE'
sc.eevee.taa_render_samples = 16
sc.render.resolution_x, sc.render.resolution_y = 960, 540
sc.render.filepath = OUT; sc.render.image_settings.file_format = 'PNG'
ink_v6_comp.setup(sc, fog_k=0.01)
bpy.ops.render.render(write_still=True); print('FLYER_BEACH', OUT)
# workbench top check
sc.render.engine = 'BLENDER_WORKBENCH'
sc.display.shading.light = 'FLAT'; sc.display.shading.color_type = 'TEXTURE'
cam.location = (0.0, 0.0, 0.95); cam.rotation_euler = (0, 0, 0); cd.type = 'ORTHO'; cd.ortho_scale = 0.75
wb = os.path.join(ROOT, 'work', 'chk', 'flyer_beach_wb.png'); os.makedirs(os.path.dirname(wb), exist_ok=True)
sc.render.filepath = wb; sc.render.resolution_x = sc.render.resolution_y = 700
bpy.ops.render.render(write_still=True); print('FLYER_WB', wb)
