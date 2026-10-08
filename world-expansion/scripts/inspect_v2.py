import bpy
from mathutils import Vector
sc=bpy.context.scene
print("SCENE", sc.name, sc.frame_start, sc.frame_end, sc.render.engine, sc.unit_settings.scale_length)
for c in bpy.data.collections: print("COLL", c.name, len(c.all_objects), [ch.name for ch in c.children])
print("SCENE-ROOT", [o.name for o in sc.collection.objects])
for o in sorted(bpy.data.objects, key=lambda o:o.name):
    bb=[o.matrix_world@Vector(c) for c in o.bound_box] if o.type in('MESH','CURVE','FONT') else [o.matrix_world.translation]
    mn=Vector([min(v[i] for v in bb) for i in range(3)]); mx=Vector([max(v[i] for v in bb) for i in range(3)])
    tri=0
    if o.type=='MESH':
        o.data.calc_loop_triangles(); tri=len(o.data.loop_triangles)
    print("OBJ %-28s %-7s %-14s tri=%6d min=(%.1f,%.1f,%.1f) max=(%.1f,%.1f,%.1f) par=%s" % (o.name,o.type,(o.users_collection[0].name if o.users_collection else '-'),tri,*mn,*mx,o.parent.name if o.parent else ''))
for l in bpy.data.lights: print("LIGHT", l.name, l.type, l.energy, tuple(round(c,2) for c in l.color))
print("CAM", sc.camera.name, sc.camera.data.lens, sc.render.resolution_x, sc.render.resolution_y)
print("EEVEE", sc.render.engine, sc.eevee.taa_render_samples, sc.view_settings.view_transform, sc.view_settings.look, sc.view_settings.exposure)
