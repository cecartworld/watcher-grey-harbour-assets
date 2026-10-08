import bpy, time
sc=bpy.context.scene
print("ENGINES", [e for e in ('BLENDER_EEVEE_NEXT','BLENDER_EEVEE')])
sc.render.engine='BLENDER_EEVEE_NEXT'
sc.render.resolution_x=540; sc.render.resolution_y=960; sc.render.resolution_percentage=100
sc.render.filepath='/workspace/watcher-grey-harbour/rig-walk/work/eevee_test.png'
t=time.time(); bpy.ops.render.render(write_still=True); print("EEVEE_TIME", time.time()-t)
