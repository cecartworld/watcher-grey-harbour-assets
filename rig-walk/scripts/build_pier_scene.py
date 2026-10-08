"""
Build the foggy dusk harbour pier around the animated Watcher and set up camera + EEVEE render.
Run:  blender -b work/char_anim.blend -P build_pier_scene.py -- <out.blend> [res_pct] [samples]
Camera: LOW ANGLE (lens 0.42 m above the deck, tilted up 8 deg) + TRACKING SHOT, lead variant
(camera on a track retreating ahead of him, fixed 30 mm lens, no zoom) so he slowly gains on camera.
"""
import bpy, bmesh, sys, math, random
from mathutils import Vector, Matrix

argv = sys.argv[sys.argv.index('--') + 1:]
OUT = argv[0]; RES = int(argv[1]) if len(argv) > 1 else 100; SAMPLES = int(argv[2]) if len(argv) > 2 else 24
random.seed(7)
sc = bpy.context.scene
NF = sc.frame_end
rig = bpy.data.objects['Human.rig']

def new_obj(name, me, coll=None):
    ob = bpy.data.objects.new(name, me); (coll or sc.collection).objects.link(ob); return ob
env = bpy.data.collections.new('Harbour'); sc.collection.children.link(env)

# ------------------------------------------------------------------ materials
def mat(name):
    m = bpy.data.materials.new(name); m.use_nodes = True
    return m, m.node_tree.nodes, m.node_tree.links, m.node_tree.nodes['Principled BSDF']

# weathered wet wood, per-plank tint from a colour attribute
wood, N, L, bs = mat('PierWood')
tc = N.new('ShaderNodeTexCoord'); att = N.new('ShaderNodeAttribute'); att.attribute_name = 'plank_tint'
wave = N.new('ShaderNodeTexWave'); wave.inputs['Scale'].default_value = 3.0; wave.inputs['Distortion'].default_value = 6.0
wave.inputs['Detail'].default_value = 4; wave.bands_direction = 'X'
noise = N.new('ShaderNodeTexNoise'); noise.inputs['Scale'].default_value = 14; noise.inputs['Detail'].default_value = 8
gm = N.new('ShaderNodeMapping'); gm.inputs['Scale'].default_value = (0.35, 9.0, 9.0)
L.new(tc.outputs['Object'], gm.inputs['Vector']); L.new(gm.outputs['Vector'], wave.inputs['Vector']); L.new(tc.outputs['Object'], noise.inputs['Vector'])
wave.wave_type = 'RINGS'; wave.inputs['Scale'].default_value = 0.6; wave.inputs['Distortion'].default_value = 2.0
ramp = N.new('ShaderNodeValToRGB')
ramp.color_ramp.elements[0].color = (0.030, 0.028, 0.026, 1); ramp.color_ramp.elements[1].color = (0.11, 0.10, 0.09, 1)
mix1 = N.new('ShaderNodeMix'); mix1.data_type = 'FLOAT'; mix1.inputs[0].default_value = 0.5
L.new(wave.outputs['Fac'], mix1.inputs[2]); L.new(noise.outputs['Fac'], mix1.inputs[3]); L.new(mix1.outputs[0], ramp.inputs['Fac'])
mul = N.new('ShaderNodeMix'); mul.data_type = 'RGBA'; mul.blend_type = 'MULTIPLY'; mul.inputs[0].default_value = 1.0
L.new(ramp.outputs['Color'], mul.inputs[6]); L.new(att.outputs['Color'], mul.inputs[7])
L.new(mul.outputs[2], bs.inputs['Base Color'])
rr = N.new('ShaderNodeMapRange'); rr.inputs['To Min'].default_value = 0.38; rr.inputs['To Max'].default_value = 0.85
L.new(noise.outputs['Fac'], rr.inputs['Value']); L.new(rr.outputs['Result'], bs.inputs['Roughness'])
bump = N.new('ShaderNodeBump'); bump.inputs['Strength'].default_value = 0.35
L.new(wave.outputs['Fac'], bump.inputs['Height']); L.new(bump.outputs['Normal'], bs.inputs['Normal'])

post_m, N, L, bs = mat('PierPost')
bs.inputs['Base Color'].default_value = (0.035, 0.034, 0.033, 1); bs.inputs['Roughness'].default_value = 0.7
nz = N.new('ShaderNodeTexNoise'); nz.inputs['Scale'].default_value = 30; bp = N.new('ShaderNodeBump'); bp.inputs['Strength'].default_value = 0.4
L.new(nz.outputs['Fac'], bp.inputs['Height']); L.new(bp.outputs['Normal'], bs.inputs['Normal'])

rope_m, N, L, bs = mat('Rope')
bs.inputs['Base Color'].default_value = (0.07, 0.062, 0.05, 1); bs.inputs['Roughness'].default_value = 0.85

iron_m, N, L, bs = mat('LanternIron')
bs.inputs['Base Color'].default_value = (0.02, 0.02, 0.02, 1); bs.inputs['Metallic'].default_value = 0.8; bs.inputs['Roughness'].default_value = 0.5

glass_m, N, L, bs = mat('LanternGlow')
bs.inputs['Base Color'].default_value = (1.0, 0.62, 0.3, 1)
bs.inputs['Emission Color'].default_value = (1.0, 0.55, 0.22, 1); bs.inputs['Emission Strength'].default_value = 18.0

water_m, N, L, bs = mat('HarbourWater')
bs.inputs['Base Color'].default_value = (0.006, 0.009, 0.012, 1); bs.inputs['Roughness'].default_value = 0.07
bs.inputs['IOR'].default_value = 1.33
tc = N.new('ShaderNodeTexCoord'); wn = N.new('ShaderNodeTexNoise'); wn.noise_dimensions = '4D'
wn.inputs['Scale'].default_value = 1.6; wn.inputs['Detail'].default_value = 6; wn.inputs['Roughness'].default_value = 0.6
mp = N.new('ShaderNodeMapping'); mp.inputs['Scale'].default_value = (1.0, 2.5, 1.0)
L.new(tc.outputs['Object'], mp.inputs['Vector']); L.new(mp.outputs['Vector'], wn.inputs['Vector'])
drv = wn.inputs['W'].driver_add('default_value'); drv.driver.expression = 'frame/60'
wb = N.new('ShaderNodeBump'); wb.inputs['Strength'].default_value = 0.18
L.new(wn.outputs['Fac'], wb.inputs['Height']); L.new(wb.outputs['Normal'], bs.inputs['Normal'])

# ------------------------------------------------------------------ pier geometry
PIER_Y0, PIER_Y1 = -16.0, 46.0     # he walks toward -y (toward camera)
HALF_W = 1.35; PLANK_W = 0.19; GAP = 0.014; PLANK_T = 0.05; DECK_Z = 0.0
bm = bmesh.new(); tint = bm.loops.layers.color.new('plank_tint')
def box(b, c, s, rot_z=0.0, col=None):
    ret = bmesh.ops.create_cube(b, size=1.0)
    vs = ret['verts']
    M = Matrix.Translation(c) @ Matrix.Rotation(rot_z, 4, 'Z') @ Matrix.Diagonal((s[0], s[1], s[2], 1))
    bmesh.ops.transform(b, matrix=M, verts=vs)
    if col is not None:
        faces = {f for v in vs for f in v.link_faces}
        for f in faces:
            for lp in f.loops: lp[tint] = col
    return vs
y = PIER_Y0
while y < PIER_Y1:
    w = random.uniform(0.94, 1.06)
    t = random.uniform(0.55, 1.0); col = (t * random.uniform(0.9, 1.05), t, t * random.uniform(0.9, 1.0), 1)
    length = 2 * HALF_W + random.uniform(-0.03, 0.05)
    zc = DECK_Z - PLANK_T / 2 + random.uniform(-0.004, 0.003)
    box(bm, Vector((random.uniform(-0.02, 0.02), y + PLANK_W / 2, zc)), (length, PLANK_W * w - 0.004, PLANK_T),
        rot_z=math.radians(random.uniform(-0.6, 0.6)), col=col)
    y += PLANK_W + GAP
# stringers + cross beams under the deck
for x in (-HALF_W + 0.12, -0.35, 0.35, HALF_W - 0.12):
    box(bm, Vector((x, (PIER_Y0 + PIER_Y1) / 2, DECK_Z - PLANK_T - 0.11)), (0.12, PIER_Y1 - PIER_Y0, 0.22), col=(0.6, 0.6, 0.6, 1))
deck_me = bpy.data.meshes.new('PierDeck'); bm.to_mesh(deck_me); bm.free()
deck = new_obj('PierDeck', deck_me, env); deck.data.materials.append(wood)
for p in deck.data.polygons: p.use_smooth = False

# posts (railing posts + pilings), rope railing sagging between them
posts_bm = bmesh.new()
POST_R = 0.1; POST_TOP = 1.02; POST_BOT = -2.6; POST_STEP = 3.0
post_pos = []
yy = PIER_Y0 + 1.0
while yy < PIER_Y1 - 0.5:
    for side in (-1, 1):
        x = side * (HALF_W + 0.06)
        top = POST_TOP + random.uniform(-0.05, 0.05)
        ret = bmesh.ops.create_cone(posts_bm, cap_ends=True, segments=10, radius1=POST_R * random.uniform(0.9, 1.1),
                                    radius2=POST_R * random.uniform(0.8, 1.0), depth=top - POST_BOT)
        tilt = Matrix.Rotation(math.radians(random.uniform(-1.5, 1.5)), 4, 'Y') @ Matrix.Rotation(math.radians(random.uniform(-1.5, 1.5)), 4, 'X')
        bmesh.ops.transform(posts_bm, matrix=Matrix.Translation((x, yy, (top + POST_BOT) / 2)) @ tilt, verts=ret['verts'])
        post_pos.append((side, yy, top))
    yy += POST_STEP
posts_me = bpy.data.meshes.new('PierPosts'); posts_bm.to_mesh(posts_me); posts_bm.free()
posts = new_obj('PierPosts', posts_me, env); posts.data.materials.append(post_m)
for p in posts.data.polygons: p.use_smooth = True

cu = bpy.data.curves.new('RopeRail', 'CURVE'); cu.dimensions = '3D'; cu.bevel_depth = 0.014; cu.bevel_resolution = 2
for side in (-1, 1):
    pts = [(yv, top) for s, yv, top in post_pos if s == side]
    sp = cu.splines.new('POLY'); samples = []
    for (y0, t0), (y1, t1) in zip(pts[:-1], pts[1:]):
        for k in range(12):
            u = k / 12; sag = 0.16 * 4 * u * (1 - u)
            samples.append((side * (HALF_W + 0.06), y0 + (y1 - y0) * u, (t0 + (t1 - t0) * u) - 0.08 - sag))
    samples.append((side * (HALF_W + 0.06), pts[-1][0], pts[-1][1] - 0.08))
    sp.points.add(len(samples) - 1)
    for p, c in zip(sp.points, samples): p.co = (*c, 1)
rope = new_obj('RopeRail', cu, env); rope.data.materials.append(rope_m)

# a couple of mooring bollards / crates for silhouette interest
for (x, yv) in ((0.95, 9.0), (-1.0, 17.5), (0.9, -9.5)):
    bpy.ops.mesh.primitive_cylinder_add(radius=0.16, depth=0.45, location=(x, yv, 0.225)); b = bpy.context.object
    b.name = 'Bollard'; b.data.materials.append(iron_m)
    for c in b.users_collection: c.objects.unlink(b)
    env.objects.link(b)
bpy.ops.mesh.primitive_cube_add(size=1, location=(-0.95, 5.5, 0.28)); crate = bpy.context.object; crate.name = 'Crate'
crate.scale = (0.55, 0.7, 0.56); crate.rotation_euler.z = math.radians(8); crate.data.materials.append(post_m)
for c in crate.users_collection: c.objects.unlink(crate)
env.objects.link(crate)

# water
bpy.ops.mesh.primitive_plane_add(size=400, location=(0, 40, -1.7)); water = bpy.context.object; water.name = 'Water'
water.data.materials.append(water_m)
for c in water.users_collection: c.objects.unlink(water)
env.objects.link(water)

# ------------------------------------------------------------------ the one warm lamp: hanging lantern on a post
LAMP = Vector((-1.18, 3.2, 0.0))
bpy.ops.mesh.primitive_cylinder_add(radius=0.07, depth=2.6, location=(LAMP.x - 0.12, LAMP.y, 1.3)); pole = bpy.context.object
bpy.ops.mesh.primitive_cube_add(size=1, location=(LAMP.x + 0.12, LAMP.y, 2.55)); arm_ = bpy.context.object; arm_.scale = (0.5, 0.05, 0.05)
bpy.ops.mesh.primitive_cube_add(size=1, location=(LAMP.x + 0.3, LAMP.y, 2.18)); cage = bpy.context.object; cage.scale = (0.2, 0.2, 0.3)
bpy.ops.object.modifier_add(type='WIREFRAME'); cage.modifiers[-1].thickness = 0.025
bpy.ops.mesh.primitive_cube_add(size=1, location=(LAMP.x + 0.3, LAMP.y, 2.18)); glow = bpy.context.object; glow.scale = (0.17, 0.17, 0.26)
bpy.ops.mesh.primitive_cone_add(radius1=0.17, radius2=0.03, depth=0.12, location=(LAMP.x + 0.3, LAMP.y, 2.39)); cap = bpy.context.object
for o, m in ((pole, post_m), (arm_, iron_m), (cage, iron_m), (glow, glass_m), (cap, iron_m)):
    o.data.materials.append(m)
    for c in o.users_collection: c.objects.unlink(o)
    env.objects.link(o)
pole.name = 'LampPost'; arm_.name = 'LampArm'; cage.name = 'LanternCage'; glow.name = 'LanternGlass'; cap.name = 'LanternCap'
glow.visible_shadow = False
ld = bpy.data.lights.new('LanternLight', 'POINT'); ld.energy = 95; ld.color = (1.0, 0.58, 0.28); ld.shadow_soft_size = 0.12
ld.use_soft_falloff = True
lamp_l = new_obj('LanternLight', ld, env); lamp_l.location = (LAMP.x + 0.3, LAMP.y, 2.18)
try: ld.volume_factor = 1.1
except Exception: pass
# subtle lantern flicker (+-5 %), noise modifier on the energy curve
ld.keyframe_insert('energy', frame=1)
fcu = ld.animation_data.action.fcurves.find('energy')
nm = fcu.modifiers.new('NOISE'); nm.scale = 6.0; nm.strength = 9.0; nm.phase = 3.0

# ------------------------------------------------------------------ cold dusk: sky + low backlight + soft cold front fill
world = sc.world; world.use_nodes = True
wn_ = world.node_tree.nodes; wl = world.node_tree.links
for n in list(wn_):
    if n.type != 'OUTPUT_WORLD': wn_.remove(n)
out = [n for n in wn_ if n.type == 'OUTPUT_WORLD'][0]
bg = wn_.new('ShaderNodeBackground'); tcw = wn_.new('ShaderNodeTexCoord'); sep = wn_.new('ShaderNodeSeparateXYZ')
grad = wn_.new('ShaderNodeValToRGB')
grad.color_ramp.elements[0].position = 0.45; grad.color_ramp.elements[0].color = (0.05, 0.065, 0.085, 1)
grad.color_ramp.elements[1].position = 0.62; grad.color_ramp.elements[1].color = (0.17, 0.21, 0.28, 1)
mr = wn_.new('ShaderNodeMapRange'); mr.inputs['From Min'].default_value = -1; mr.inputs['From Max'].default_value = 1
wl.new(tcw.outputs['Generated'], sep.inputs[0]); wl.new(sep.outputs['Z'], mr.inputs['Value'])
wl.new(mr.outputs['Result'], grad.inputs['Fac']); wl.new(grad.outputs['Color'], bg.inputs['Color'])
bg.inputs['Strength'].default_value = 1.0
wl.new(bg.outputs['Background'], out.inputs['Surface'])
# fog: homogeneous cool-grey world volume
vol = wn_.new('ShaderNodeVolumePrincipled')
vol.inputs['Color'].default_value = (0.62, 0.68, 0.76, 1); vol.inputs['Density'].default_value = 0.055
vol.inputs['Anisotropy'].default_value = 0.45
vol.inputs['Emission Color'].default_value = (0.30, 0.40, 0.55, 1); vol.inputs['Emission Strength'].default_value = 0.012   # ambient dusk scatter
wl.new(vol.outputs['Volume'], out.inputs['Volume'])

sun_d = bpy.data.lights.new('DuskBacklight', 'SUN'); sun_d.energy = 1.6; sun_d.color = (0.62, 0.72, 0.9); sun_d.angle = math.radians(6)
sun = new_obj('DuskBacklight', sun_d, env); sun.rotation_euler = (math.radians(78), 0, math.radians(200))   # low, from behind him
try: sun_d.volume_factor = 0.6
except Exception: pass
fill_d = bpy.data.lights.new('SkyFill', 'AREA'); fill_d.shape = 'RECTANGLE'; fill_d.size = 2.5; fill_d.size_y = 1.5
fill_d.energy = 55; fill_d.color = (0.58, 0.68, 0.86)
fill = new_obj('SkyFill', fill_d, env)
fill_d.use_shadow = False
try: fill_d.volume_factor = 0.0
except Exception: pass

# ------------------------------------------------------------------ camera: low angle, lead tracking dolly on a track
cam_d = bpy.data.cameras.new('ShotCam'); cam_d.lens = 30; cam_d.sensor_fit = 'VERTICAL'; cam_d.sensor_height = 24
cam_d.clip_start = 0.05; cam_d.clip_end = 200
cam_d.dof.use_dof = True; cam_d.dof.aperture_fstop = 2.8
cam_d.dof.focus_object = rig; cam_d.dof.focus_subtarget = 'spine_03'
cam = new_obj('ShotCam', cam_d); sc.camera = cam
cam.rotation_mode = 'XYZ'
PITCH = math.radians(90 + 8)
def camkey(f, y, z, x=0.12, yaw=0.0):
    cam.location = (x, y, z); cam.rotation_euler = (PITCH, 0, math.radians(yaw))
    cam.keyframe_insert('location', frame=f); cam.keyframe_insert('rotation_euler', frame=f)
# character pelvis y at start/end
sc.frame_set(1); y_start = (rig.matrix_world @ rig.pose.bones['pelvis'].head).y
sc.frame_set(NF); y_end = (rig.matrix_world @ rig.pose.bones['pelvis'].head).y
print("SCENE walk y %.2f -> %.2f" % (y_start, y_end))
camkey(1, y_start - 4.6, 0.42, 0.14, 1.2)
camkey(NF, y_end - 3.35, 0.46, 0.10, 0.0)
for fc in cam.animation_data.action.fcurves:
    for kp in fc.keyframe_points: kp.interpolation = 'BEZIER'; kp.easing = 'AUTO'
    # gentle ease: only in at the start, linear-ish end
    fc.keyframe_points[0].handle_right_type = 'AUTO_CLAMPED'
fill.parent = cam; fill.location = (1.3, 1.9, -0.3)   # camera-local: right, up, behind the lens
fill.rotation_euler = (math.radians(-18), math.radians(22), 0)
# ------------------------------------------------------------------ render settings (EEVEE Next)
sc.render.engine = 'BLENDER_EEVEE_NEXT'
ee = sc.eevee
ee.taa_render_samples = SAMPLES
ee.use_volumetric_shadows = True
ee.volumetric_tile_size = '8'; ee.volumetric_samples = 32; ee.volumetric_start = 0.1; ee.volumetric_end = 80
ee.volumetric_ray_depth = 8 if hasattr(ee, 'volumetric_ray_depth') else 0
ee.use_shadows = True
ee.shadow_resolution_scale = 0.5 if hasattr(ee, 'shadow_resolution_scale') else 1
ee.use_raytracing = False
ee.ray_tracing_options.resolution_scale = '2'
ee.fast_gi_method = 'GLOBAL_ILLUMINATION' if hasattr(ee, 'fast_gi_method') else None
sc.render.resolution_x = 1080; sc.render.resolution_y = 1920; sc.render.resolution_percentage = RES
sc.render.fps = 24
sc.view_settings.view_transform = 'AgX'; sc.view_settings.look = 'AgX - Medium High Contrast'
sc.view_settings.exposure = 0.3
sc.render.film_transparent = False
# light film grain + vignette in the compositor, and a little glare bloom on the lantern
sc.use_nodes = True
nt = sc.node_tree; nt.nodes.clear()
rl = nt.nodes.new('CompositorNodeRLayers'); comp = nt.nodes.new('CompositorNodeComposite')
gl = nt.nodes.new('CompositorNodeGlare'); gl.glare_type = 'FOG_GLOW'; gl.quality = 'MEDIUM'; gl.threshold = 1.2; gl.size = 8
try: gl.mix = -0.4
except Exception: pass
ell = nt.nodes.new('CompositorNodeEllipseMask'); ell.width = 0.95; ell.height = 0.9
blur = nt.nodes.new('CompositorNodeBlur'); blur.size_x = 200; blur.size_y = 200; blur.filter_type = 'FAST_GAUSS'
vm = nt.nodes.new('CompositorNodeMixRGB'); vm.blend_type = 'MULTIPLY'; vm.inputs[0].default_value = 1
vr = nt.nodes.new('CompositorNodeMapRange'); vr.inputs['To Min'].default_value = 0.72; vr.inputs['To Max'].default_value = 1.0
nt.links.new(rl.outputs['Image'], gl.inputs['Image'])
nt.links.new(ell.outputs['Mask'], blur.inputs['Image']); nt.links.new(blur.outputs['Image'], vr.inputs['Value'])
nt.links.new(gl.outputs['Image'], vm.inputs[1]); nt.links.new(vr.outputs['Value'], vm.inputs[2])
nt.links.new(vm.outputs['Image'], comp.inputs['Image'])
sc.render.image_settings.file_format = 'PNG'; sc.render.image_settings.color_mode = 'RGB'
sc.render.filepath = '//work/frames/f_'
sc.frame_set(1)
bpy.ops.wm.save_as_mainfile(filepath=OUT)
print("SCENE saved", OUT)
