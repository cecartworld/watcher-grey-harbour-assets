import bpy, resource
for o in bpy.data.objects:
    s = f"{o.name:28s} {o.type:9s} parent={o.parent.name if o.parent else None}"
    if o.type == 'MESH':
        s += f" v={len(o.data.vertices)} f={len(o.data.polygons)} mods={[ (m.type, m.name) for m in o.modifiers]} mats={[m.name for m in o.data.materials if m]} vg={len(o.vertex_groups)}"
    print(s)
c = bpy.data.objects['Coat']
print([g.name for g in c.vertex_groups][:80])
for m in c.modifiers: print(m.name, {k: getattr(m,k) for k in ('levels','render_levels','thickness','offset','strength','vertex_group','mid_level') if hasattr(m,k)})
import mathutils
xs=[v.co for v in c.data.vertices]
print('bbox', [min(v[i] for v in xs) for i in range(3)], [max(v[i] for v in xs) for i in range(3)])
print('maxrss MB', resource.getrusage(resource.RUSAGE_SELF).ru_maxrss/1024)
