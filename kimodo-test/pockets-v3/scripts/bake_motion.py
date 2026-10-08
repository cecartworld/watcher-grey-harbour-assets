"""Bake the coat cloth for one action to a disk cache and save a per-motion .blend.
blender -b model/watcher_v3_cloth.blend -P bake_motion.py -- <action_stem> <out_dir>
-> <out_dir>/v3_<stem>.blend + <out_dir>/blendcache_v3_<stem>/ (light-compressed point cache) + bake_<stem>.json"""
import bpy, sys, os, time, json, resource
STEM, OUTD = sys.argv[sys.argv.index('--') + 1:][:2]
os.makedirs(OUTD, exist_ok=True)
sc = bpy.context.scene; rig = bpy.data.objects['Human.rig']
act = bpy.data.actions['Watcher_Kimodo_' + STEM]
rig.animation_data.action = act
for a in list(bpy.data.actions):             # one motion per file keeps the cache unambiguous
    if a != act and a.name.startswith('Watcher_Kimodo_'): a.use_fake_user = False
f0, f1 = int(act.frame_range[0]), int(act.frame_range[1])
sc.frame_start, sc.frame_end = f0, f1
sim = bpy.data.objects['CoatSim']; cl = sim.modifiers['ClothSim']
pc = cl.point_cache
pc.frame_start, pc.frame_end = f0, f1
blend = os.path.abspath(os.path.join(OUTD, 'v3_%s.blend' % STEM))
bpy.ops.wm.save_as_mainfile(filepath=blend)
pc.use_disk_cache = True; pc.compression = 'LIGHT'; pc.name = 'coat_' + STEM
sc.frame_set(f0)
t0 = time.time()
with bpy.context.temp_override(point_cache=pc):
    bpy.ops.ptcache.free_bake(); bpy.ops.ptcache.bake(bake=True)
dt = time.time() - t0
bpy.ops.wm.save_mainfile()
info = dict(stem=STEM, frames=f1 - f0 + 1, bake_s=round(dt, 1), s_per_frame=round(dt / (f1 - f0 + 1), 3),
            cache_baked=pc.is_baked, cache_info=pc.info, maxrss_MB=round(resource.getrusage(resource.RUSAGE_SELF).ru_maxrss / 1024))
json.dump(info, open(os.path.join(OUTD, 'bake_%s.json' % STEM), 'w'), indent=1)
print('BAKED', json.dumps(info))
