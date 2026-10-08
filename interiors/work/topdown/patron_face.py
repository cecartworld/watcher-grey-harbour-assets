import bpy, json, sys
from mathutils import Vector
out=sys.argv[sys.argv.index('--')+1]; R=[]
for o in bpy.context.scene.objects:
    if o.type=='ARMATURE':
        m=o.matrix_world; p=m.translation; f=(m.to_3x3() @ Vector((0,-1,0))).normalized()   # local Godot +Z = Blender -Y
        R.append(dict(name=o.name.replace('INT_TAVERN_Patron_','P_').replace('EVENT_MeatClown_Attendee_','EV_'), x=round(p.x,3), z=round(-p.y,3), fx=round(f.x,3), fz=round(-f.y,3), col=[255,150,40] if 'Patron' in o.name else [240,60,200], len=0.6))
json.dump(R, open(out,'w')); print('PF', len(R))
