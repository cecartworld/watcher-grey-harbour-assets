import bpy, math, sys
dst=sys.argv[sys.argv.index('--')+1]
def mat(n,c,r=0.85,m=0.0):
  M=bpy.data.materials.new(n); M.use_nodes=True; b=M.node_tree.nodes['Principled BSDF']; b.inputs['Base Color'].default_value=(*c,1); b.inputs['Roughness'].default_value=r; b.inputs['Metallic'].default_value=m; return M
def save(name):
  bpy.ops.object.select_all(action='SELECT'); bpy.ops.export_scene.gltf(filepath=f'{dst}/{name}.glb',export_format='GLB',use_selection=True)
  print('GAP',name,sum(len(p.vertices)-2 for o in bpy.context.scene.objects if o.type=='MESH' for p in o.data.polygons))
def clear(): bpy.ops.wm.read_factory_settings(use_empty=True)
# lobster pot: half-cylinder creel of slats + net
clear(); wood=mat('creel_wood',(0.24,0.19,0.14)); net=mat('creel_net',(0.32,0.32,0.30))
bpy.ops.mesh.primitive_cube_add(size=1); b=bpy.context.object; b.scale=(0.75,0.45,0.03); b.location=(0,0,0.015); b.data.materials.append(wood)
for i in range(5):
  bpy.ops.mesh.primitive_torus_add(major_radius=0.22,minor_radius=0.012,major_segments=12,minor_segments=4,location=(-0.3+i*0.15,0,0.03),rotation=(0,math.pi/2,0)); bpy.context.object.data.materials.append(wood)
bpy.ops.mesh.primitive_cylinder_add(vertices=10,radius=0.21,depth=0.62,location=(0,0,0.03),rotation=(0,math.pi/2,0)); c=bpy.context.object; c.data.materials.append(net)
bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='DESELECT'); bpy.ops.object.mode_set(mode='OBJECT')
for v in c.data.vertices: v.select = v.co.x < -0.01*0 and False
import bmesh
bm=bmesh.new(); bm.from_mesh(c.data); bmesh.ops.delete(bm,geom=[v for v in bm.verts if (c.matrix_world@v.co).z< 0.02],context='VERTS'); bm.to_mesh(c.data); bm.free()
save('lobster_pot')
# coiled rope: stacked tori
clear(); rope=mat('rope',(0.36,0.31,0.24),0.95)
for i,(r,z) in enumerate([(0.3,0.03),(0.26,0.08),(0.22,0.13),(0.18,0.17)]):
  bpy.ops.mesh.primitive_torus_add(major_radius=r,minor_radius=0.03,major_segments=16,minor_segments=5,location=(0,0,z)); bpy.context.object.data.materials.append(rope)
save('coiled_rope')
# ship's bell + bracket
clear(); brass=mat('bell_brass',(0.42,0.36,0.24),0.45,0.8); iron=mat('bell_iron',(0.16,0.16,0.17),0.7,0.6)
bpy.ops.mesh.primitive_cone_add(vertices=14,radius1=0.17,radius2=0.09,depth=0.26,location=(0,0,0.13)); bpy.context.object.data.materials.append(brass)
bpy.ops.mesh.primitive_torus_add(major_radius=0.17,minor_radius=0.015,major_segments=14,minor_segments=4,location=(0,0,0.005)); bpy.context.object.data.materials.append(brass)
bpy.ops.mesh.primitive_cylinder_add(vertices=6,radius=0.02,depth=0.08,location=(0,0,0.3)); bpy.context.object.data.materials.append(iron)
bpy.ops.mesh.primitive_cube_add(size=1,location=(0,0,0.36)); o=bpy.context.object; o.scale=(0.05,0.36,0.04); o.data.materials.append(iron)
bpy.ops.mesh.primitive_cube_add(size=1,location=(0,-0.18,0.2)); o=bpy.context.object; o.scale=(0.04,0.04,0.36); o.data.materials.append(iron)
save('ships_bell')
