import bpy,sys,math
a=sys.argv[sys.argv.index('--')+1:]
sc=bpy.context.scene
for n in ('EyeLight','SkyFill'):
    l=bpy.data.lights[n]; l.use_custom_distance=True; l.cutoff_distance=40.0
bpy.data.lights['EyeLight'].energy=float(a[0])
sc.render.use_border=True; sc.render.use_crop_to_border=True
for f,(x,y) in ((60,(527,941)),(150,(561,801))):
    sc.frame_set(f); sc.render.border_min_x=(x-110)/1080; sc.render.border_max_x=(x+110)/1080
    sc.render.border_min_y=1-(y+110)/1920; sc.render.border_max_y=1-(y-110)/1920
    sc.render.filepath='/workspace/watcher-grey-harbour/polyfork-harbour/work/test/eyeB_%s_%d.png'%(a[0],f); bpy.ops.render.render(write_still=True)
