import bpy,sys
a=sys.argv[sys.argv.index('--')+1:]
sc=bpy.context.scene; e=bpy.data.lights['EyeLight']; e.energy=float(a[0]); e.spot_size=__import__('math').radians(float(a[1]))
sc.render.use_border=True; sc.render.use_crop_to_border=True
for f,(x,y) in ((60,(527,941)),(100,(555,887)),(150,(561,801))):
    sc.frame_set(f); sc.render.border_min_x=(x-110)/1080; sc.render.border_max_x=(x+110)/1080
    sc.render.border_min_y=1-(y+110)/1920; sc.render.border_max_y=1-(y-110)/1920
    sc.render.filepath='/workspace/watcher-grey-harbour/polyfork-harbour/work/test/eye_%s_%d.png'%(a[0],f); bpy.ops.render.render(write_still=True)
