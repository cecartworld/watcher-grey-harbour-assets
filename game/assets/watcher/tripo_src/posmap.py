import numpy as np
from glbio import tris
from PIL import Image
P,U,T=tris('/workspace/harbour-tripo-wt/game/assets/watcher/watcher-tripo.glb')
N=2048; pm=np.full((N,N,3),np.nan,np.float32)
for t in T:
    uv=U[t]*[N,N]; uv[:,1]=uv[:,1]  # glTF uv: v down already (top-left origin)
    x0,y0=np.floor(uv.min(0)).astype(int); x1,y1=np.ceil(uv.max(0)).astype(int)
    xs,ys=np.meshgrid(np.arange(max(x0,0),min(x1+1,N)),np.arange(max(y0,0),min(y1+1,N)))
    px=np.stack([xs.ravel()+.5,ys.ravel()+.5],1)
    a,b,c=uv; M=np.array([b-a,c-a]).T
    if abs(np.linalg.det(M))<1e-9: continue
    l=np.linalg.solve(M,(px-a).T).T; w=np.c_[1-l.sum(1),l]
    ok=(w>=-0.02).all(1)
    pm[ys.ravel()[ok],xs.ravel()[ok]]=w[ok]@P[t]
np.save('posmap.npy',pm); print(np.isfinite(pm[...,0]).mean())
