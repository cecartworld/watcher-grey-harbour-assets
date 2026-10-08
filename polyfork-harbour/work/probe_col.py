import bpy,os
from collections import Counter
for n in ['dock-lantern-post-5e58a4','sailboat-3ee283','dive-marker-buoy-21beb7','beach-hut-fc7649','mooring-post-2b83a4','drying-net-rack-93ec3b','bottle-ca0f79','sea-stack-369791']:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath='../polyfork/%s.glb'%n)
    for o in bpy.context.scene.objects:
        if o.type!='MESH': continue
        ca=o.data.color_attributes[0]
        c=Counter()
        for d in ca.data:
            col=tuple(round(x,2) for x in d.color[:3]); c[col]+=1
        print("COL",n,o.name,ca.domain,ca.data_type,len(ca.data),c.most_common(8))
        # bounding info
        zs=[v.co.z for v in o.data.vertices]; print("  Z",round(min(zs),2),round(max(zs),2), "loc",tuple(round(x,2) for x in o.matrix_world.translation), "parent",o.parent.name if o.parent else None)
