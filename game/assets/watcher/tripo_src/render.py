import bpy, math
from mathutils import Vector
W='/workspace/harbour-finish/tripo/watcher/work/'
bpy.ops.wm.open_mainfile(filepath=W+'watcher_tripo_rigged.blend')
sc=bpy.context.scene; sc.render.engine='CYCLES'; sc.cycles.samples=24; sc.cycles.device='CPU'
sc.render.resolution_x=400; sc.render.resolution_y=640
for o in bpy.data.objects:
    if o.name=="WatcherTripo_LOD1": o.hide_render=True
    if o.name=="WatcherTripo_LOD0": o.hide_render=False
w=bpy.data.worlds.new("w"); w.use_nodes=True; w.node_tree.nodes["Background"].inputs[0].default_value=(0.35,0.38,0.42,1); sc.world=w
L=bpy.data.objects.new("sun",bpy.data.lights.new("sun",'SUN')); L.data.energy=3; L.rotation_euler=(0.8,0,0.6); sc.collection.objects.link(L)
cam=bpy.data.objects.new("cam",bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera=cam; cam.data.lens=50
arm=bpy.data.objects["Human.rig_export"]
def shot(ang,fn,action=None,frame=1):
    arm.animation_data_create(); arm.animation_data.action=bpy.data.actions[action] if action else None
    if not action:
        for pb in arm.pose.bones: pb.rotation_quaternion=(1,0,0,0); pb.location=(0,0,0)
    sc.frame_set(frame)
    r=4.2; cam.location=(r*math.sin(ang),-r*math.cos(ang),1.0)
    cam.rotation_euler=(Vector((0,0,0.95))-cam.location).to_track_quat('-Z','Y').to_euler()
    sc.render.filepath=W+fn; bpy.ops.render.render(write_still=True)
for i,a in enumerate((0,90,180,270)): shot(math.radians(a),f"tt_{i}.png")
print([ (a.name,a.frame_range[:]) for a in bpy.data.actions])
wa=[a for a in bpy.data.actions if 'Walk' in a.name][0]
fr=wa.frame_range
for i,f in enumerate((fr[0],(fr[0]+fr[1])/2)): shot(math.radians(30),f"walk_{i}.png",wa.name,int(f))
