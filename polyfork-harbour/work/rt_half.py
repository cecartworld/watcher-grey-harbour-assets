import bpy,sys,time
a=sys.argv[sys.argv.index('--')+1:]
sc=bpy.context.scene; sc.render.resolution_percentage=int(a[2]) if len(a)>2 else 50
for f in [int(x) for x in a[1].split(',')]:
    sc.frame_set(f); sc.render.filepath=a[0]+'_%04d.png'%f
    t=time.time(); bpy.ops.render.render(write_still=True); print("RT",f,round(time.time()-t,1))
