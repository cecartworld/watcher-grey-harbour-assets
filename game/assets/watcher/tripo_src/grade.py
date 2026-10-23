import numpy as np
from PIL import Image
S='../src/tripo_convert_54fc1f18-f72a-40eb-a5dc-cfd9b6ca985b.fbm/'
im=np.asarray(Image.open(S+'Color.jpg').convert('RGB')).astype(np.float32)/255
lum=(im@np.array([0.299,0.587,0.114]))[...,None]
# murky archive palette: mostly desaturated, shadows toward slate blue, lights toward warm grey-brown
desat=lum+(im-lum)*0.35
shadow=np.array([0.36,0.40,0.46]); light=np.array([0.74,0.71,0.66])
tone=shadow*(1-lum)+light*lum
out=desat*0.6+tone*lum*0.4/np.maximum(lum.mean(),0.3)
out=0.04+out*0.9   # lift blacks slightly, keep it from going too dark
out=np.clip(out,0,1)
Image.fromarray((out*255).astype(np.uint8)).resize((2048,2048),Image.LANCZOS).save('watcher_tripo_albedo.png')
Image.fromarray((im*255).astype(np.uint8)).resize((2048,2048),Image.LANCZOS).save('watcher_tripo_albedo_orig2k.png')
Image.open(S+'Normal.png').resize((2048,2048),Image.LANCZOS).save('watcher_tripo_normal.png')
r=Image.open(S+'human_character_3d_model_roughness.JPEG').resize((2048,2048)); m=Image.open(S+'human_character_3d_model_metallic.JPEG').resize((2048,2048))
z=Image.new('L',(2048,2048),0)
Image.merge('RGB',(z,r,m.point(lambda v:v//4))).save('watcher_tripo_orm.png')
Image.fromarray(np.hstack([np.asarray(Image.open('watcher_tripo_albedo_orig2k.png').resize((768,768))),np.asarray(Image.open('watcher_tripo_albedo.png').resize((768,768)))])).save('albedo_compare.png')
# --- dilate islands into the atlas gaps (stops dark mip bleed at UV seams in Godot) ---
from PIL import ImageDraw
from scipy import ndimage
N=2048; T=np.load('uvtris.npy')
mk=Image.new('L',(N,N),0); d=ImageDraw.Draw(mk)
for t in T: d.polygon([(u*N,(1-v)*N) for u,v in t],fill=255)
m=np.asarray(mk)>0; m=ndimage.binary_erosion(m,iterations=1)
_,idx=ndimage.distance_transform_edt(~m,return_indices=True)
for fn in ('watcher_tripo_albedo.png','watcher_tripo_normal.png','watcher_tripo_orm.png'):
    a=np.asarray(Image.open(fn)); Image.fromarray(a[idx[0],idx[1]]).save(fn)
mk.save('uvmask.png'); print('dilated, coverage',m.mean())
