import bpy
e=bpy.context.scene.eevee
for k in ('shadow_pool_size','shadow_resolution_scale','use_shadows','use_gtao','use_raytracing','volumetric_tile_size','gi_diffuse_bounces','fast_gi_resolution','use_fast_gi'):
    print('EV',k,getattr(e,k,'n/a'))
print('IMGS',[(i.name,i.size[:],bool(i.packed_file)) for i in bpy.data.images])
