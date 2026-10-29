# Import final GLBs, verify nodes/origins vs pre_swap, render v2/v3 views. blender -b -P verify_render_glbs.py
import bpy, math, json, glob, os
from mathutils import Vector
OUT="/workspace/harbour-finish/arcade/kraken-claw"; M=OUT+"/models"; R=OUT+"/renders"
bpy.ops.wm.read_factory_settings(use_empty=True); sc=bpy.context.scene
def imp(p):
    b=set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=p); return [o for o in bpy.data.objects if o not in b]
old=imp(M+"/pre_swap/kraken_claw_cabinet.glb"); oldt={o.name:tuple(round(v,4) for v in o.matrix_world.translation) for o in old}
for o in old: bpy.data.objects.remove(o)
cab=imp(M+"/kraken_claw_cabinet.glb"); newt={o.name:tuple(round(v,4) for v in o.matrix_world.translation) for o in cab}
rep={"cabinet_names_same":sorted(oldt)==sorted(newt),"origin_diffs":{k:(oldt[k],newt.get(k)) for k in oldt if oldt[k]!=newt.get(k)}}
cr=bpy.data.objects["Cabinet_Crest"]; pts=[cr.matrix_world@Vector(c) for c in cr.bound_box]
rep["crest_bounds"]=[[round(min(p[i] for p in pts),3) for i in range(3)],[round(max(p[i] for p in pts),3) for i in range(3)]]
dims=json.load(open(M+"/props_dims.json")); props={}
for f in sorted(glob.glob(M+"/prop_*.glb")):
    ob=[o for o in imp(f) if o.type=='MESH']; o=ob[0]
    pts=[o.matrix_world@Vector(c) for c in o.bound_box]; mn=[min(p[i] for p in pts) for i in range(3)]; mx=[max(p[i] for p in pts) for i in range(3)]
    props[o.name]=o
    rep[o.name]={"n_mesh":len(ob),"dims":[round(mx[i]-mn[i],3) for i in range(3)],"box":dims.get(o.name,{}).get("dims_xyz_blender_m"),
                 "origin":[round(v,3) for v in o.matrix_world.translation],"bottom_z":round(mn[2],4),"center_xy":[round((mn[0]+mx[0])/2,3),round((mn[1]+mx[1])/2,3)]}
json.dump(rep,open(OUT+"/models/verify_report.json","w"),indent=1); print("REPORT",json.dumps(rep))
sc.render.engine='CYCLES'; sc.cycles.samples=48; sc.cycles.use_denoising=True
w=bpy.data.worlds.new("W"); sc.world=w; w.use_nodes=True; w.node_tree.nodes["Background"].inputs[0].default_value=(0.32,0.33,0.35,1)
bpy.ops.mesh.primitive_plane_add(size=12,location=(0,0,-0.002)); g=bpy.context.active_object
gm=bpy.data.materials.new("G"); gm.use_nodes=True; gm.node_tree.nodes["Principled BSDF"].inputs[0].default_value=(0.28,0.28,0.29,1); g.data.materials.append(gm)
sun=bpy.data.objects.new("Sun",bpy.data.lights.new("Sun",'SUN')); sun.data.energy=3; sun.rotation_euler=(math.radians(50),0,math.radians(30)); sc.collection.objects.link(sun)
cam=bpy.data.objects.new("Cam",bpy.data.cameras.new("Cam")); sc.collection.objects.link(cam); sc.camera=cam
def look(l,t,lens): cam.location=l; cam.data.lens=lens; cam.rotation_euler=(Vector(t)-Vector(l)).to_track_quat('-Z','Y').to_euler()
def rd(p): sc.render.filepath=p; bpy.ops.render.render(write_still=True)
def hide(objs,v):
    for o in objs: o.hide_render=v
pl=list(props.values()); hide(pl,True); sc.render.resolution_x=sc.render.resolution_y=900
for n,l in {"front":(0,-5,1.25),"side":(5,0,1.25),"back":(0,5,1.25),"34":(3.6,-3.6,1.9)}.items(): look(l,(0,0,1.15),42); rd(f"/tmp/scratch/kc3_{n}.png")
look((0.5,-1.6,2.4),(0,0,2.2),50); rd(R+"/crest_closeup_v3.png")
order=["Prop_PlushRaven","Prop_PlushOctopus","Prop_PlushWhale","Prop_SilverKelp","Prop_MessageBottle","Prop_DreamHelmet","Prop_ThorneSlate"]
hide(cab,True); hide(pl,False)
for i,n in enumerate(order): props[n].location=(-0.75+i*0.25,0,0)
sc.render.resolution_x,sc.render.resolution_y=1600,600; look((0,-2.3,0.6),(0,0,0.08),40); rd(R+"/props_lineup_v2.png")
hide(cab,False)
for o,(x,y) in zip([props[n] for n in order],[(-0.3,0.1),(-0.12,0.2),(0.05,0.05),(-0.3,-0.15),(0.1,0.25),(-0.05,-0.2),(0.3,0.2)]): o.location=(x,y,0.99)
sc.render.resolution_x=sc.render.resolution_y=1000; look((0.9,-2.4,1.7),(0,0,1.3),45); rd(R+"/props_in_cabinet_v2.png")
print("DONE_VR")
