"""Seat the tavern characters into blend/INT_TAVERN.blend (one Blender job).
Regulars: each glb/chars/INT_TAVERN_Patron_*.glb is instanced as a child of its INT_TAVERN_Seat_* empty with an identity
transform (the empty's +Z faces the table), its default idle clip playing, its COL_ box left as its own node.
Attendees: the same, parented under the EVENT_MeatClown empty (so the whole convention group hides together).
Run: blender -b blend/INT_TAVERN.blend -P seat_patrons.py  -> blend/INT_TAVERN_preview_seated.blend (previews only) + scripts/patrons.json.
The characters are NOT baked into INT_TAVERN.glb: each one is its own GLB (own AnimationPlayer, so every patron loops its own clip);
Watcher instances them at the seat empties exactly as done here."""
import bpy, os, json, sys
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.dirname(HERE)
REP = json.load(open(os.path.join(HERE, 'tavern_chars_build.json')))
B = json.load(open(os.path.join(HERE, 'int_tavern_build.json')))
sc = bpy.context.scene; sc.render.fps = 24
EV = bpy.data.objects['EVENT_MeatClown']
def place(nm, parent, seat_name):
    r = REP[nm]; path = os.path.join(ROOT, r['file'])
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=path)
    new = [o for o in bpy.data.objects if o not in before]
    root = next(o for o in new if o.type == 'ARMATURE')
    while root.parent: root = root.parent
    root.parent = parent; root.matrix_parent_inverse.identity(); root.location = (0, 0, 0); root.rotation_euler = (0, 0, 0); root.rotation_mode = 'XYZ'
    clip = r['default_clip']
    act = bpy.data.actions[clip]; root.animation_data_create(); root.animation_data.action = act
    root.animation_data.action_slot = act.slots[0] if act.slots else None
    for o in new:
        if o.name.startswith('COL_'): o.parent = root; o.matrix_parent_inverse.identity()
    return dict(node=root.name, clip=r['default_clip'], tris=r['tris'], clips=r['clips'], title=r['title'])
OUT = {}
for nm, seat in B['seats'].items():
    e = bpy.data.objects[seat['empty']]; OUT[nm] = place(nm, e, seat['empty']); OUT[nm]['seat'] = seat
for nm in ('Brisket', 'Saveloy', 'Chuckles', 'Gristle', 'Mortadella'):
    e = bpy.data.objects['EVENT_MeatClown_Seat_' + nm]; OUT[nm] = place(nm, e, e.name); OUT[nm]['seat'] = dict(B['empties'][e.name], empty=e.name); OUT[nm]['event'] = True
bpy.context.view_layer.update()
os.makedirs(os.path.join(ROOT, 'blend'), exist_ok=True)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(ROOT, 'blend', 'INT_TAVERN_preview_seated.blend'))
json.dump(OUT, open(os.path.join(HERE, 'patrons.json'), 'w'), indent=1)
print('SEATED', len(OUT))
