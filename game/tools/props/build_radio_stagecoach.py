# Blender 4.5: builds Vane's steampunk shortwave radio + the Tin-Pan Troupe stagecoach home (low-poly, flat murky materials).
# blender -b -P build_radio_stagecoach.py -- <outdir>
import bpy, sys, math
out = sys.argv[sys.argv.index('--')+1]
def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
M = {}
def mat(n, rgb, metal=0.0, rough=0.8, emit=None):
    if n in M: return M[n]
    m = bpy.data.materials.new(n); m.use_nodes = True
    b = m.node_tree.nodes['Principled BSDF']
    b.inputs['Base Color'].default_value = (*rgb, 1); b.inputs['Metallic'].default_value = metal; b.inputs['Roughness'].default_value = rough
    if emit: b.inputs['Emission Color'].default_value = (*emit, 1); b.inputs['Emission Strength'].default_value = 1.5
    M[n] = m; return m
def box(n, loc, size, m, rot=(0,0,0)):
    bpy.ops.mesh.primitive_cube_add(size=1, location=loc, rotation=rot); o = bpy.context.object; o.name = n
    o.scale = size; o.data.materials.append(m); return o
def cyl(n, loc, r, d, m, rot=(0,0,0), v=10):
    bpy.ops.mesh.primitive_cylinder_add(vertices=v, radius=r, depth=d, location=loc, rotation=rot); o = bpy.context.object; o.name = n
    o.data.materials.append(m); return o
def sph(n, loc, r, m, s=(1,1,1)):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=8, ring_count=5, radius=r, location=loc); o = bpy.context.object; o.name = n
    o.scale = s; o.data.materials.append(m); return o
def finish(path):
    for o in bpy.context.scene.objects: o.select_set(True)
    bpy.context.view_layer.objects.active = bpy.context.scene.objects[0]
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
    t = sum(sum(len(p.vertices)-2 for p in o.data.polygons) for o in bpy.context.scene.objects if o.type == 'MESH')
    bpy.ops.export_scene.gltf(filepath=path, export_format='GLB', export_apply=True)
    print("BUILT", path, "tris", t)
# murky palette (COLOR_THEORY_GUIDE: grey / brown / blue, low saturation)
WOOD = (0.16, 0.11, 0.075); WOOD_D = (0.09, 0.065, 0.05); BRASS = (0.30, 0.24, 0.13); IRON = (0.10, 0.11, 0.12)
GLASS = (0.12, 0.13, 0.13); DIAL = (0.42, 0.40, 0.34); BLUE = (0.12, 0.16, 0.20); RED = (0.24, 0.09, 0.07); CANVAS = (0.30, 0.29, 0.26)

# ---------------- Vane's radio: walnut cabinet, brass dials, valve row, horn speaker, Morse key, aerial lead (~0.45 m tall)
reset()
w, br, ir = mat('radio_wood', WOOD), mat('radio_brass', BRASS, 0.8, 0.45), mat('radio_iron', IRON, 0.6, 0.6)
box('cabinet', (0, 0, 0.13), (0.50, 0.26, 0.26), w)
box('panel', (0, -0.132, 0.14), (0.46, 0.01, 0.20), mat('radio_panel', WOOD_D))
for i, x in enumerate((-0.15, 0.0, 0.15)):
    cyl('dial%d' % i, (x, -0.142, 0.17), 0.045, 0.012, mat('radio_dial', DIAL, 0.2, 0.6), rot=(math.pi/2, 0, 0), v=12)
    cyl('knob%d' % i, (x, -0.152, 0.07), 0.02, 0.025, br, rot=(math.pi/2, 0, 0), v=8)
for i, x in enumerate((-0.16, -0.08, 0.0, 0.08)):
    cyl('valve%d' % i, (x, 0.04, 0.30), 0.025, 0.08, mat('radio_valve', GLASS, 0.0, 0.2, emit=(0.10, 0.06, 0.03)), v=8)
    cyl('vbase%d' % i, (x, 0.04, 0.265), 0.03, 0.012, br, v=8)
cyl('coil', (0.17, 0.04, 0.31), 0.04, 0.09, br, v=10)
cyl('horn_neck', (0.30, 0.0, 0.30), 0.015, 0.22, br, rot=(0, math.radians(-20), 0), v=6)
bpy.ops.mesh.primitive_cone_add(vertices=12, radius1=0.10, radius2=0.015, depth=0.16, location=(0.30, -0.08, 0.42), rotation=(math.radians(-70), 0, 0))
bpy.context.object.data.materials.append(br)
box('key_base', (-0.33, -0.05, 0.012), (0.09, 0.06, 0.024), w)
box('key_arm', (-0.33, -0.05, 0.035), (0.08, 0.012, 0.008), br)
cyl('aerial_post', (-0.22, 0.10, 0.36), 0.006, 0.20, ir, v=4)
finish(out + '/vane_radio.glb')

# ---------------- Stagecoach home: Concord-style coach body on thoroughbraces, 4 spoked wheels, roof rack with trunks,
# tin stove-pipe chimney (they live in it), driver's box, painted lettering panel left blank (troupe name TBD)
reset()
body, trim, ir2, wh = mat('coach_body', RED), mat('coach_trim', BRASS, 0.6, 0.6), mat('coach_iron', IRON, 0.5, 0.7), mat('coach_wheel', WOOD_D)
# body: 1.6 long (y), 1.3 wide (x), curved-ish by stacking
box('body', (0, 0, 1.45), (1.25, 1.7, 1.15), body)
box('belly', (0, 0, 0.88), (1.10, 1.45, 0.20), body)
box('roof', (0, 0, 2.06), (1.35, 1.85, 0.08), mat('coach_roof', (0.10, 0.09, 0.08)))
box('rail', (0, 0, 2.16), (1.30, 1.80, 0.05), ir2)
for i, (x, y) in enumerate(((0, 0.3), (0.2, -0.4))):
    box('trunk%d' % i, (x, y, 2.33), (0.70, 0.45, 0.30), mat('coach_trunk', WOOD))
box('tarp', (-0.25, 0.5, 2.28), (0.6, 0.6, 0.18), mat('coach_tarp', CANVAS))
cyl('chimney', (0.45, -0.75, 2.55), 0.06, 0.90, ir2, v=8)
cyl('chimney_cap', (0.45, -0.75, 3.02), 0.12, 0.05, ir2, v=8)
for sx in (-1, 1):
    box('win%d' % sx, (sx*0.63, 0.25, 1.62), (0.02, 0.55, 0.42), mat('coach_glass', GLASS, 0, 0.3, emit=(0.22, 0.14, 0.06)))
    box('door%d' % sx, (sx*0.63, -0.35, 1.38), (0.02, 0.50, 0.95), mat('coach_door', (0.20, 0.08, 0.06)))
    box('panel%d' % sx, (sx*0.635, 0.25, 1.15), (0.01, 0.9, 0.18), mat('coach_sign', (0.34, 0.31, 0.24)))
    box('brace%d' % sx, (sx*0.45, 0, 0.62), (0.05, 2.4, 0.05), ir2)
box('boot_rear', (0, 1.05, 1.15), (1.1, 0.45, 0.65), mat('coach_boot', CANVAS))
box('driver_box', (0, -1.05, 1.95), (1.0, 0.45, 0.10), mat('coach_wood', WOOD))
box('driver_back', (0, -0.85, 2.1), (1.0, 0.06, 0.3), mat('coach_wood', WOOD))
box('footboard', (0, -1.35, 1.55), (1.0, 0.3, 0.05), mat('coach_wood', WOOD))
box('pole', (0, -2.3, 0.55), (0.08, 1.8, 0.08), mat('coach_wood', WOOD), rot=(math.radians(-8), 0, 0))
for i, (x, y, r) in enumerate(((-0.72, -0.85, 0.48), (0.72, -0.85, 0.48), (-0.72, 0.85, 0.66), (0.72, 0.85, 0.66))):
    cyl('rim%d' % i, (x, y, r), r, 0.07, wh, rot=(0, math.pi/2, 0), v=14)
    cyl('hub%d' % i, (x, y, r), 0.10, 0.16, ir2, rot=(0, math.pi/2, 0), v=8)
    box('axle%d' % i, (0, y, r), (1.45, 0.06, 0.06), ir2)
box('step', (0.75, -0.35, 0.55), (0.25, 0.4, 0.04), ir2)
sph('lamp_l', (-0.62, -0.9, 1.9), 0.07, trim)
sph('lamp_r', (0.62, -0.9, 1.9), 0.07, trim)
finish(out + '/troupe_stagecoach.glb')
