import bpy, sys
v=sys.argv[sys.argv.index('--')+1]
sc=bpy.context.scene; ee=sc.eevee
if v=='nort': ee.use_raytracing=False
if v=='fast': ee.use_raytracing=False; ee.volumetric_tile_size='16'; ee.volumetric_samples=32; ee.taa_render_samples=8
if v=='cycles':
    sc.render.engine='CYCLES'; sc.cycles.device='CPU'; sc.cycles.samples=16; sc.cycles.use_denoising=True; sc.cycles.denoiser='OPENIMAGEDENOISE'
    sc.cycles.max_bounces=4; sc.cycles.volume_bounces=1; sc.cycles.volume_step_rate=4
sc.render.filepath=f'//test/v_{v}.png'
import time; t=time.time(); bpy.ops.render.render(write_still=True); print("VTIME",v,round(time.time()-t,1))
