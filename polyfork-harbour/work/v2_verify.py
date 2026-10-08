import bpy
sc=bpy.context.scene
print('VV fp',sc.render.filepath,sc.render.resolution_x,sc.render.resolution_y,sc.render.resolution_percentage,sc.eevee.taa_render_samples,sc.frame_start,sc.frame_end)
imgs=[i for i in bpy.data.images if i.source=='FILE']; print('VV images',len(imgs),'packed',sum(1 for i in imgs if i.packed_file))
print('VV skin',bpy.data.materials['Human.body'].node_tree.nodes['DiffuseTexture'].image.name, 'objs',len(bpy.data.objects))
