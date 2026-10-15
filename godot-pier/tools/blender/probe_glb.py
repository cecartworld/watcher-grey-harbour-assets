import bpy, sys
p = sys.argv[sys.argv.index('--')+1]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=p)
tot=0
for o in bpy.data.objects:
    if o.type=='MESH':
        me=o.data; me.calc_loop_triangles(); n=len(me.loop_triangles); tot+=n
        print("MESH %-28s tris %7d verts %6d mats %s vg %d mods %s parent %s" % (o.name, n, len(me.vertices), [m.name for m in me.materials if m], len(o.vertex_groups), [m.type for m in o.modifiers], o.parent.name if o.parent else None))
    else:
        print("OBJ", o.type, o.name)
print("TOTAL TRIS", tot)
for a in bpy.data.actions: print("ACTION", a.name, a.frame_range[:], len(a.fcurves) if hasattr(a,'fcurves') else '')
arm=[o for o in bpy.data.objects if o.type=='ARMATURE']
if arm: print("BONES", len(arm[0].data.bones), [b.name for b in arm[0].data.bones])
