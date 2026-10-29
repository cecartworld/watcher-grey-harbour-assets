# Swap a Tripo GLB into the Kraken Claw set. NOT yet run.
# Prop:  blender -b -P swap_tripo_prop.py -- --tripo in.glb --prop DreamHelmet
#        -> models/prop_dreamhelmet.glb (node Prop_DreamHelmet, fit to props_dims.json box, origin bottom centre)
# Crest: blender -b -P swap_tripo_prop.py -- --tripo in.glb --crest
#        -> models/kraken_claw_cabinet.glb with Cabinet_Crest mesh replaced, fit to old crest bounds
# Old outputs are copied to models/pre_swap/ first (never deleted). Tripo GLBs are Y-up; the importer converts to Z-up.
import bpy, sys, os, json, shutil, argparse
from mathutils import Vector
OUT = "/workspace/harbour-finish/arcade/kraken-claw"; M = OUT + "/models"
ap = argparse.ArgumentParser(); ap.add_argument("--tripo", required=True); ap.add_argument("--prop"); ap.add_argument("--crest", action="store_true")
ap.add_argument("--keep-aspect", action="store_true", default=True)
ap.add_argument("--max-faces", type=int, default=40000); ap.add_argument("--tex", type=int, default=1024)
a = ap.parse_args(sys.argv[sys.argv.index("--")+1:] if "--" in sys.argv else [])
bpy.ops.wm.read_factory_settings(use_empty=True)

def bounds(objs):
    pts = [o.matrix_world @ Vector(c) for o in objs if o.type == 'MESH' for c in o.bound_box]
    mn = Vector([min(p[i] for p in pts) for i in range(3)]); mx = Vector([max(p[i] for p in pts) for i in range(3)]); return mn, mx
def import_tripo(path):
    before = set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=path)
    new = [o for o in bpy.data.objects if o not in before]; meshes = [o for o in new if o.type == 'MESH']
    bpy.ops.object.select_all(action='DESELECT')
    for o in meshes: o.select_set(True)
    bpy.context.view_layer.objects.active = meshes[0]
    if len(meshes) > 1: bpy.ops.object.join()
    o = bpy.context.active_object; o.parent = None
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    nf = len(o.data.polygons)
    if nf > a.max_faces:
        md = o.modifiers.new("dec", 'DECIMATE'); md.ratio = a.max_faces / nf
        bpy.ops.object.modifier_apply(modifier="dec")
    for m in o.data.materials:
        if m and m.use_nodes:
            for n in m.node_tree.nodes:
                if n.type == 'TEX_IMAGE' and n.image and max(n.image.size) > a.tex:
                    w, h = n.image.size; f = a.tex / max(w, h); n.image.scale(int(w*f), int(h*f))
    print("FACES", nf, "->", len(o.data.polygons))
    for e in new:
        if e != o and e.name in bpy.data.objects: bpy.data.objects.remove(e)
    return o
def fit(o, target_size, keep=True):
    mn, mx = bounds([o]); size = mx - mn
    s = [target_size[i]/size[i] if size[i] > 1e-6 else 1 for i in range(3)]
    s = [min(s)]*3 if keep else s
    me = o.data
    c = Vector(((mn.x+mx.x)/2, (mn.y+mx.y)/2, mn.z))
    for v in me.vertices: v.co = Vector(((v.co.x-c.x)*s[0], (v.co.y-c.y)*s[1], (v.co.z-c.z)*s[2]))
    me.update()
def backup(p):
    os.makedirs(M + "/pre_swap", exist_ok=True)
    if os.path.exists(p): shutil.copy2(p, M + "/pre_swap/" + os.path.basename(p))
def export(objs, p):
    bpy.ops.object.select_all(action='DESELECT')
    for o in objs: o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=p, use_selection=True, export_yup=True, export_format='GLB', export_apply=True, export_image_format='JPEG')

if a.prop:
    name = "Prop_" + a.prop
    dims = json.load(open(M + "/props_dims.json"))[name]["dims_xyz_blender_m"]
    o = import_tripo(a.tripo); fit(o, dims, a.keep_aspect)
    o.name = name; o.data.name = name; o.location = (0, 0, 0)
    out = M + f"/prop_{a.prop.lower()}.glb"; backup(out); export([o], out); print("SWAPPED", out, [round(x, 3) for x in o.dimensions])
elif a.crest:
    cab = M + "/kraken_claw_cabinet.glb"; backup(cab)
    bpy.ops.import_scene.gltf(filepath=cab)
    old = bpy.data.objects["Cabinet_Crest"]; mn, mx = bounds([old])
    piv = old.matrix_world.translation.copy()
    n = import_tripo(a.tripo); fit(n, list(mx - mn), a.keep_aspect)   # n now origin bottom-centre at world 0
    # move mesh so bottom-centre lands on old bounds' bottom-centre, expressed relative to old origin
    off = Vector(((mn.x+mx.x)/2, (mn.y+mx.y)/2, mn.z)) - piv
    for v in n.data.vertices: v.co += off
    old_me = old.data; old.data = n.data; n.data.name = "Cabinet_Crest"
    for m in n.data.materials: pass
    bpy.data.objects.remove(n)
    export(list(bpy.data.objects), cab); print("SWAPPED crest", cab)
else:
    sys.exit("need --prop <Name> or --crest")
