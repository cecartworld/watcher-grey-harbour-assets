"""print each townsperson's world position every N frames (for choosing preview frames)"""
import bpy, sys
a = sys.argv[sys.argv.index('--') + 1:]; step = int(a[0]) if a else 48
sc = bpy.context.scene
rigs = [o for o in bpy.data.collections['V4_Townsfolk'].all_objects if o.type == 'ARMATURE']
for f in range(1, sc.frame_end + 1, step):
    sc.frame_set(f)
    print("POS %4d " % f + " ".join("%s(%.1f,%.1f,%.1f)" % (r.name[:6], *r.matrix_world.translation) for r in rigs))
