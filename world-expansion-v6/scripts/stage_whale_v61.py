"""v6.1 render-only whale re-stage (Watcher: 'nearly invisible, spout reads as a speckled teardrop'):
opens work/render/fauna_whale.blend (render-only staging, never exported), hides the whale's spout-card faces for this
preview and puts a soft misty plume there instead: 4 stacked volume puffs (Principled Volume, density = spherical falloff x
noise, plus a faint matching self-glow (preview only) so the mist reads pale against the fog instead of as smoke). Saves work/render/fauna_whale61.blend.
In Godot the plume should be a GPUParticles3D / billboard puffs from the 'spout' bone (see NOTES), not the card."""
import bpy, math, json, os
from mathutils import Vector
sc = bpy.context.scene
rigs = [o for o in bpy.data.objects if o.type == 'ARMATURE' and o.name.startswith('WhaleRig') and not o.hide_render]
print('RIGS', [r.name for r in rigs])
def puff_mat():
    m = bpy.data.materials.get('PREVIEW_SpoutPlume') or bpy.data.materials.new('PREVIEW_SpoutPlume'); m.use_nodes = True
    nt = m.node_tree; N = nt.nodes; L = nt.links; N.clear()
    out = N.new('ShaderNodeOutputMaterial'); vol = N.new('ShaderNodeVolumePrincipled')
    vol.inputs['Color'].default_value = (0.93, 0.94, 0.96, 1); vol.inputs['Anisotropy'].default_value = 0.2
    vol.inputs['Emission Color'].default_value = (0.9, 0.92, 0.95, 1)
    tc = N.new('ShaderNodeTexCoord'); gr = N.new('ShaderNodeTexGradient'); gr.gradient_type = 'SPHERICAL'
    cr = N.new('ShaderNodeValToRGB'); cr.color_ramp.elements[0].position = 0.0; cr.color_ramp.elements[1].position = 0.75
    nz = N.new('ShaderNodeTexNoise'); nz.inputs['Scale'].default_value = 2.6; nz.inputs['Detail'].default_value = 4.0; nz.inputs['Roughness'].default_value = 0.6
    nr = N.new('ShaderNodeMapRange'); nr.inputs['From Min'].default_value = 0.35; nr.inputs['From Max'].default_value = 0.75
    mul = N.new('ShaderNodeMath'); mul.operation = 'MULTIPLY'; k = N.new('ShaderNodeMath'); k.operation = 'MULTIPLY'; k.inputs[1].default_value = 2.4
    L.new(tc.outputs['Object'], gr.inputs['Vector']); L.new(gr.outputs['Fac'], cr.inputs['Fac'])
    L.new(tc.outputs['Object'], nz.inputs['Vector']); L.new(nz.outputs['Fac'], nr.inputs['Value'])
    L.new(cr.outputs['Color'], mul.inputs[0]); L.new(nr.outputs['Result'], mul.inputs[1]); L.new(mul.outputs[0], k.inputs[0])
    L.new(k.outputs[0], vol.inputs['Density']); em = N.new('ShaderNodeMath'); em.operation = 'MULTIPLY'; em.inputs[1].default_value = 3.0
    L.new(mul.outputs[0], em.inputs[0]); L.new(em.outputs[0], vol.inputs['Emission Strength']); L.new(vol.outputs['Volume'], out.inputs['Volume'])
    return m
PM = puff_mat()
for m in bpy.data.materials:                       # hide the card for this preview only
    if m.name.startswith('GH_V6Whale_Spout') and m.use_nodes:
        nt = m.node_tree; outn = next(n for n in nt.nodes if n.type == 'OUTPUT_MATERIAL')
        tp = nt.nodes.new('ShaderNodeBsdfTransparent'); nt.links.new(tp.outputs['BSDF'], outn.inputs['Surface'])
info = []
for r in rigs:
    if 'spout' not in r.pose.bones: continue
    pb = r.pose.bones['spout']; p = r.matrix_world @ pb.head
    # the blowhole = the lowest point of the spout card's faces in the posed mesh (the bone head can sit off the hole)
    dg = bpy.context.evaluated_depsgraph_get()
    for ch in r.children:
        if ch.type != 'MESH': continue
        ev = ch.evaluated_get(dg); me = ev.to_mesh(); idx = [i for i, m in enumerate(me.materials) if m and m.name.startswith('GH_V6Whale_Spout')]
        vs = [ch.matrix_world @ me.vertices[v].co for poly in me.polygons if poly.material_index in idx for v in poly.vertices]
        if vs:
            lo = min(vs, key=lambda v: v.z); cx = sum(v.x for v in vs) / len(vs); cy = sum(v.y for v in vs) / len(vs)
            p = Vector((cx, cy, lo.z)); print('CARD', [round(c, 2) for c in p], 'top', round(max(v.z for v in vs), 2))
        ev.to_mesh_clear()
    # only the blowing whale gets a plume (the fluking one has no blow)
    blowing = any(m.name.startswith('GH_V6Whale_Spout') for ch in r.children if ch.type == 'MESH' for m in ch.data.materials) and r.name == rigs[0].name
    if not blowing: continue
    wind = Vector((0.12, 0.06, 0))
    for i, (h, rad, zs) in enumerate(((0.45, 0.4, 1.4), (1.3, 0.7, 1.1), (2.3, 1.0, 0.95), (3.3, 1.3, 0.8), (4.2, 1.45, 0.65))):
        me = bpy.data.meshes.new('pl'); import bmesh; bm = bmesh.new(); bmesh.ops.create_uvsphere(bm, u_segments=16, v_segments=8, radius=1.0); bm.to_mesh(me); bm.free()
        me.materials.append(PM); o = bpy.data.objects.new('PREVIEW_SpoutPuff_%d' % i, me); sc.collection.objects.link(o)
        o.location = Vector((p.x, p.y, p.z - 0.2)) + Vector((0, 0, h)) + wind * h; o.scale = (rad, rad * 0.9, rad * zs * 1.2)
    info.append(dict(rig=r.name, spout=[round(v, 2) for v in p]))
print('PLUME', json.dumps(info))
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(os.path.dirname(bpy.data.filepath), 'fauna_whale61.blend'), compress=True)
