import bpy,glob,os
for f in sorted(glob.glob('../polyfork/*.glb')):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=f)
    obs=[o for o in bpy.context.scene.objects]
    ms=[o for o in obs if o.type=='MESH']
    info=[]
    for o in ms:
        me=o.data
        info.append((o.name,len(me.polygons),[a.name for a in me.color_attributes],[m.name for m in me.materials], tuple(round(v,2) for v in o.dimensions)))
    print("GLB",os.path.basename(f),len(obs),[o.type for o in obs if o.type!='MESH'],info)
