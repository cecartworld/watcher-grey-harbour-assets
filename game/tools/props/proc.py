import bpy, sys, os, math, numpy as np, bmesh
a=sys.argv[sys.argv.index('--')+1:]; src,dst,target=a[0],a[1],int(a[2]); mode=a[3] if len(a)>3 else 'grade'
bpy.ops.wm.read_factory_settings(use_empty=True)
if src.endswith('.fbx'): bpy.ops.import_scene.fbx(filepath=src)
else: bpy.ops.import_scene.gltf(filepath=src)
meshes=[o for o in bpy.context.scene.objects if o.type=='MESH']
tris=lambda: sum(sum(len(p.vertices)-2 for p in o.data.polygons) for o in meshes)
t0=tris()
if t0>target:
  r=target/t0
  for o in meshes:
    if o.data.shape_keys: o.shape_key_clear()
    m=o.modifiers.new('d','DECIMATE'); m.ratio=r
    bpy.context.view_layer.objects.active=o
    with bpy.context.temp_override(object=o): bpy.ops.object.modifier_apply(modifier='d')
def murk(rgb, k):
  g=rgb@np.array([.3,.59,.11]); g=g[...,None] if np.ndim(g) else g
  out=rgb*(1-k)+g*k
  return out*np.array([0.95,0.93,0.92])*(1.0 if mode!='rust' else 1.0)
k=0.55
for img in list(bpy.data.images):
  if img.size[0]==0: continue
  if max(img.size)>512: img.scale(512,512) if img.size[0]==img.size[1] else img.scale(512,int(512*img.size[1]/img.size[0]))
  n=img.name.lower()
  if 'nor' in n or 'rough' in n or 'arm' in n or 'metal' in n: 
    img.pack(); continue
  px=np.array(img.pixels[:]).reshape(-1,4)
  px[:,:3]=murk(px[:,:3],k)
  if mode=='rust': px[:,:3]=px[:,:3]*np.array([0.85,0.72,0.6])+np.array([0.05,0.03,0.02])
  if mode=='dark': px[:,:3]=px[:,:3]*np.array([0.5,0.48,0.46])
  img.pixels=px.ravel().tolist(); img.pack()
for mat in bpy.data.materials:
  if not mat.use_nodes: continue
  for nd in mat.node_tree.nodes:
    if nd.type=='BSDF_PRINCIPLED':
      bc=nd.inputs['Base Color']
      if not bc.is_linked:
        c=np.array(bc.default_value[:3]); c=murk(c,k)
        if mode=='rust': c=c*np.array([0.8,0.65,0.5])+np.array([0.08,0.05,0.03])
        bc.default_value=(*c,1)
      if mode=='rust': nd.inputs['Roughness'].default_value=0.9
for o in meshes:
  for ca in o.data.color_attributes:
    n=len(ca.data)
    if n==0: continue
    px=np.zeros(n*4); ca.data.foreach_get('color',px); px=px.reshape(-1,4)
    px[:,:3]=murk(px[:,:3],k)
    if mode=='rust': px[:,:3]=px[:,:3]*np.array([0.85,0.72,0.6])+np.array([0.05,0.03,0.02])
    ca.data.foreach_set('color',px.ravel())
bpy.ops.export_scene.gltf(filepath=dst, export_format='GLB', export_image_format='JPEG', export_jpeg_quality=80, export_animations=True)
print('PROC',os.path.basename(dst),t0,tris())
