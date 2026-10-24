import numpy as np;from PIL import Image
from scipy import ndimage
pm=np.load('posmap.npy');x,y,z=pm[...,0],pm[...,1],pm[...,2]
al=np.asarray(Image.open('/workspace/harbour-tripo-wt/game/assets/watcher/watcher-tripo_watcher_tripo_albedo.png')).astype(np.float32)
lum=al@[.299,.587,.114]
f=np.isfinite(x); x,y,z=[np.nan_to_num(a,nan=-9) for a in (x,y,z)]
coat=f&(y>0.46)&(y<1.78)&(np.abs(x)<0.50)&(lum>118)
tn=(np.abs(x)<0.062)&(y>0.95)&(y<1.70)&(z>0.02)
head=(y>1.64)&(np.abs(x)<0.105)&(z>-0.02)
coat&=~tn&~head
coat=ndimage.binary_opening(coat,iterations=1); reg=f&(y>0.46)&(y<1.78)&(np.abs(x)<0.50)&~tn&~head&(lum>70); coat=ndimage.binary_closing(coat,iterations=3)&reg
np.save('coat.npy',coat)
def splat(rgb,fn,back=False):
    m=f;X=pm[m];C=rgb[m];zz=X[:,2]*(-1 if back else 1);o=np.argsort(zz)
    img=np.zeros((800,700,3),np.uint8);u=(((-X[o,0] if back else X[o,0])+0.65)*500).astype(int);v=((1.95-X[o,1])*400).astype(int);img[v.clip(0,799),u.clip(0,699)]=C[o];return img
if __name__=='__main__':
    vis=al.copy();vis[coat]=vis[coat]*.5+np.array([255,0,0])*.5
    Image.fromarray(np.hstack([splat(vis.astype(np.uint8),0),splat(vis.astype(np.uint8),0,True)])).save('/tmp/mask.png')
    print(coat.mean(), np.percentile(z[f],[1,50,99]))
