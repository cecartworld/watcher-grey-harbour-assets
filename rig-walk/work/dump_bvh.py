import bpy, json, sys
args=sys.argv[sys.argv.index('--')+1:]
out={}
for name,a,b in [x.split(':') for x in args]:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_anim.bvh(filepath=f'/workspace/watcher-grey-harbour/rig-walk/mocap/{name}.bvh', global_scale=1.0, frame_start=1, use_fps_scale=False)
    ob=bpy.context.object; sc=bpy.context.scene
    fr=[]
    for i in range(int(a),int(b),5):
        sc.frame_set(i)
        fr.append({pb.name:[list(ob.matrix_world@pb.head), list(ob.matrix_world@pb.tail)] for pb in ob.pose.bones})
    out[name]=fr
json.dump(out,open('/workspace/watcher-grey-harbour/rig-walk/work/dump.json','w'))
