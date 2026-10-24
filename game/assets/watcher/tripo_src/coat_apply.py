import numpy as np;from PIL import Image
from scipy import ndimage
SRC='/workspace/harbour-tripo-wt/game/assets/watcher/watcher-tripo_watcher_tripo_albedo.png'
import shutil,os
if not os.path.exists('albedo_before.png'): shutil.copy(SRC,'albedo_before.png')
al=np.asarray(Image.open('albedo_before.png')).astype(np.float32)/255
pm=np.load('posmap.npy');coat=np.load('coat.npy');f=np.isfinite(pm[...,0])
x,y,z=[np.nan_to_num(pm[...,i],nan=-9) for i in range(3)]
lum=al@np.array([.299,.587,.114])
rng=np.random.default_rng(7)
def noise(s): n=rng.standard_normal((2048//s+1,2048//s+1)).astype(np.float32); return ndimage.zoom(n,s,order=1)[:2048,:2048]
wool=0.5*noise(2)+0.3*noise(6)+0.2*noise(24)
fog=np.array([0.68,0.655,0.61])  # warm fog-bone
m=np.median(lum[coat])
shade=np.clip(lum/m,0.35,1.35)[...,None]
new=fog*shade*(1+0.045*wool[...,None])
# grime fading up from hem (y~0.47) to ~0.80, blotchy
g=np.clip((0.80-y)/0.33,0,1)**1.6*np.clip(0.75+0.5*(0.6*noise(40)+0.4*noise(10)),0,1)
grime=np.array([0.36,0.30,0.24])
new=new*(1-0.7*g[...,None])+grime*0.7*g[...,None]*shade
# sparse speckle grime all over (ref has flecks)
sp=(noise(3)>2.1)&coat; new[sp]*=0.82
# feather mask edge
w=ndimage.gaussian_filter(coat.astype(np.float32),1.0)[...,None]
out=al*(1-w)+new*w
# brass buttons at the two front button spots (3D centres found from dark blobs)
keep=np.zeros_like(coat)
d=None
for cx,cy in ((-0.073,1.214),(-0.081,1.047)):
    r=np.sqrt((x-cx)**2+(y-cy)**2); b=f&(r<0.012)&(z>0.12); keep|=b
    d=r if d is None else np.minimum(d,r)
brass=np.array([0.60,0.46,0.22]); rim=np.clip(1.15-(d/0.012)**2*0.55,0.5,1.2)[...,None]
out[keep]=np.clip(brass*rim[keep]*(0.85+0.3*np.clip(lum[keep,None]/0.5,0,1.2)),0,1)
n=2
print('coat px',coat.sum(),'button px',keep.sum(),'buttons',n)
Image.fromarray((np.clip(out,0,1)*255+.5).astype(np.uint8)).save('albedo_after.png')
