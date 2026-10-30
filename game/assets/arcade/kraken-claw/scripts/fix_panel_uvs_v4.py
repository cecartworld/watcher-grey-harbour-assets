# v4: re-project Painted_Octopus UVs per panel: upright (head up), aspect-kept cover fit. Names/transforms untouched.
import bpy, bmesh, math
from mathutils import Vector
OUT="/workspace/harbour-finish/arcade/kraken-claw"; M=OUT+"/models"; R=OUT+"/renders"; A=864/1152
bpy.ops.wm.read_factory_settings(use_empty=True); sc=bpy.context.scene
bpy.ops.import_scene.gltf(filepath=M+"/v3/kraken_claw_cabinet.glb")
before={o.name:(tuple(o.matrix_world.translation),o.parent.name if o.parent else None) for o in bpy.data.objects}
for o in [o for o in bpy.data.objects if o.type=='MESH']:
    idx=[i for i,m in enumerate(o.data.materials) if m and m.name.startswith("Painted_Octopus")]
    if not idx: continue
    bm=bmesh.new(); bm.from_mesh(o.data); uv=bm.loops.layers.uv.active; mw=o.matrix_world
    faces=set(f for f in bm.faces if f.material_index in idx); n_isl=0
    while faces:
        f0=faces.pop(); isl=[f0]; st=[f0]
        while st:
            f=st.pop()
            for e in f.edges:
                for g in e.link_faces:
                    if g in faces: faces.remove(g); isl.append(g); st.append(g)
        n_isl+=1; groups={}
        for f in isl:
            n=(mw.to_3x3()@f.normal).normalized(); groups.setdefault(tuple(round(c) for c in n),[]).append(f)
        for k,fs in groups.items():
            n=Vector(k)
            if abs(n.z)>0.5: right=Vector((1,0,0)); up=Vector((0,1,0))
            else: right=(-n).cross(Vector((0,0,1))).normalized(); up=Vector((0,0,1))
            pts=[mw@l.vert.co for f in fs for l in f.loops]
            s=[p.dot(right) for p in pts]; t=[p.dot(up) for p in pts]
            w=max(s)-min(s) or 1e-4; h=max(t)-min(t) or 1e-4; H=max(w/A,h)
            cs=(max(s)+min(s))/2; ct=(max(t)+min(t))/2
            for f in fs:
                for l in f.loops:
                    p=mw@l.vert.co; l[uv].uv=(0.5+(p.dot(right)-cs)/(H*A), 0.5+(p.dot(up)-ct)/H)
    bm.to_mesh(o.data); bm.free(); print("UVFIX",o.name,"islands",n_isl)
after={o.name:(tuple(o.matrix_world.translation),o.parent.name if o.parent else None) for o in bpy.data.objects}
print("NODES_SAME",before==after)
bpy.ops.export_scene.gltf(filepath=M+"/kraken_claw_cabinet.glb",export_format='GLB')
sc.render.engine='CYCLES'; sc.cycles.samples=32; sc.cycles.use_denoising=True; sc.render.resolution_x=sc.render.resolution_y=512
w=bpy.data.worlds.new("W"); sc.world=w; w.use_nodes=True; w.node_tree.nodes["Background"].inputs[0].default_value=(0.32,0.33,0.35,1)
sun=bpy.data.objects.new("Sun",bpy.data.lights.new("Sun",'SUN')); sun.data.energy=3; sun.rotation_euler=(math.radians(50),0,math.radians(30)); sc.collection.objects.link(sun)
cam=bpy.data.objects.new("Cam",bpy.data.cameras.new("Cam")); sc.collection.objects.link(cam); sc.camera=cam
def look(l,t,lens): cam.location=l; cam.data.lens=lens; cam.rotation_euler=(Vector(t)-Vector(l)).to_track_quat('-Z','Y').to_euler()
def rd(p): sc.render.filepath=p; bpy.ops.render.render(write_still=True)
for n,l in {"front":(0,-5,1.25),"side":(5,0,1.25),"back":(0,5,1.25),"34":(3.6,-3.6,1.9)}.items(): look(l,(0,0,1.15),42); rd(f"/tmp/scratch/kc4_{n}.png")
sc.render.resolution_x=800; sc.render.resolution_y=1000; look((2.6,0,1.2),(0,0,1.15),45); rd(R+"/side_panel_v4.png")
