# CEC 10-16: natural rocky peninsula + bushes under the lighthouse (replaces the GH_PF_Headland "stone icicle").
# Blender -b --factory-startup -P build_lighthouse_peninsula.py -- <out.glb>
# Origin = lighthouse axis at sea level; Godot places it at (-12.5, SEA_Y, -47). Plateau top = TOP (tower base).
import bpy, bmesh, math, random, sys
from mathutils import Vector, noise
out = sys.argv[sys.argv.index("--") + 1]
TOP = 9.54            # tower base 7.84 above y=-1.7 sea  -> 9.54 m above the water
random.seed(1840)
bpy.ops.wm.read_factory_settings(use_empty=True)
def mat(name, col, rough=0.95):
    m = bpy.data.materials.new(name); m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]; b.inputs["Base Color"].default_value = (*col, 1); b.inputs["Roughness"].default_value = rough
    return m
rock = mat("GH_LH_PeninsulaRock", (0.23, 0.22, 0.2))
bushm = [mat("GH_LH_Bush_%d" % i, c) for i, c in enumerate([(0.11, 0.13, 0.09), (0.14, 0.15, 0.10), (0.09, 0.11, 0.09)])]
# height field: plateau r<3.2 at TOP, rough falloff, a long tongue running toward the shore (+X in Godot = toward the pier)
def h(x, y):
    # stretch along +x (tongue)
    tx = x / (1.5 if x < 0 else 0.8)   # short tongue out to sea (-X), clear of the pier
    r = math.hypot(tx, y * 1.15)
    n = noise.noise(Vector((x * 0.25, y * 0.25, 3.1))) * 1.6 + noise.noise(Vector((x * 0.9, y * 0.9, 7.7))) * 0.5
    if r < 3.0:
        return TOP + n * 0.08
    u = min(max((r - 3.0) / 8.0, 0.0), 1.0)
    v = TOP * (1 - u * u * (3 - 2 * u)) + n * (0.4 + u)       # broad natural shoulder, not a spike
    return max(v, -2.5)
bm = bmesh.new()
N, S = 90, 0.4
vs = {}
for i in range(N):
    for j in range(N):
        x = (i - N * 0.58) * S; y = (j - N / 2) * S
        vs[i, j] = bm.verts.new((x, y, h(x, y)))
for i in range(N - 1):
    for j in range(N - 1):
        bm.faces.new((vs[i, j], vs[i + 1, j], vs[i + 1, j + 1], vs[i, j + 1]))
me = bpy.data.meshes.new("GH_LH_Peninsula"); bm.to_mesh(me); bm.free()
ob = bpy.data.objects.new("GH_LH_Peninsula", me); bpy.context.collection.objects.link(ob)
me.materials.append(rock)
for p in me.polygons: p.use_smooth = True
SRC = __import__("os").path.join(__import__("os").path.dirname(out), "src_polyhaven")
def template(name, ratio, tint):
    bpy.ops.import_scene.gltf(filepath=f"{SRC}/{name}/{name}_1k.gltf")
    objs = [o for o in bpy.context.selected_objects if o.type == "MESH"]
    bpy.context.view_layer.objects.active = objs[0]
    if len(objs) > 1: bpy.ops.object.join()
    t = bpy.context.view_layer.objects.active
    t.parent = None
    d = t.modifiers.new("dec", "DECIMATE"); d.ratio = ratio
    bpy.ops.object.modifier_apply(modifier="dec")
    for m in t.data.materials:      # retint to the archive palette: murky, desaturated
        b = m.node_tree.nodes.get("Principled BSDF")
        tx = b.inputs["Base Color"].links[0].from_node if b.inputs["Base Color"].links else None
        mix = m.node_tree.nodes.new("ShaderNodeMix"); mix.data_type = "RGBA"; mix.blend_type = "MULTIPLY"
        mix.inputs[0].default_value = 1.0; mix.inputs[7].default_value = (*tint, 1)
        if tx: m.node_tree.links.new(tx.outputs[0], mix.inputs[6])
        m.node_tree.links.new(mix.outputs[2], b.inputs["Base Color"])
    for o in list(bpy.data.objects):
        if o.type == "EMPTY": bpy.data.objects.remove(o)
    bpy.ops.object.origin_set(type="ORIGIN_GEOMETRY", center="BOUNDS"); t.location = (0, 0, 0)
    k = 1.0 / max(t.dimensions); t.scale = (k, k, k)         # unit size: the Poly Haven sets come at their real scale
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    return t
# boulders round the plateau rim and waterline
for k in range(22):
    a = random.uniform(0, math.tau); r = random.uniform(3.2, 10.0)
    x, y = math.cos(a) * r * (1.5 if math.cos(a) < 0 else 1), math.sin(a) * r
    z = h(x, y)
    if z < -1.6: continue
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2, radius=random.uniform(0.6, 1.5), location=(x, y, z - 0.2))
    b = bpy.context.object; b.name = "GH_LH_Boulder_%02d" % k
    for v in b.data.vertices: v.co *= 1 + noise.noise(v.co * 2 + Vector((k, 3, 0))) * 0.3
    b.scale = (random.uniform(0.9, 1.4), random.uniform(0.8, 1.2), random.uniform(0.5, 0.8)); b.rotation_euler = (0, 0, a)
    b.data.materials.append(rock)
# bushes: clumps on the slopes and plateau edge (keep the tower footprint r<2.3 clear)
bi = 0
for k in range(160):
    if bi >= 34: break
    a = random.uniform(0, math.tau); r = random.uniform(2.6, 9.0)
    x, y = math.cos(a) * r * (1.4 if math.cos(a) < 0 else 1), math.sin(a) * r
    z = h(x, y)
    if z < 1.0: continue
    s = random.uniform(0.6, 1.3)
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=3, radius=s, location=(x, y, z + s * 0.3))
    b = bpy.context.object; b.name = "GH_LH_Bush_%02d" % bi; bi += 1
    for v in b.data.vertices:   # lumpy gorse/heather clump
        v.co *= 1 + noise.noise(v.co * 2.5 + Vector((k, 0, 0))) * 0.45 + noise.noise(v.co * 9) * 0.12
    b.scale = (1.4, 1.2, 0.75); b.data.materials.append(bushm[k % 3])
bpy.ops.object.select_all(action="SELECT")
bpy.ops.export_scene.gltf(filepath=out, export_format="GLB", export_yup=True, export_apply=True)
print("PENINSULA_OK", out, bi, "bushes")
