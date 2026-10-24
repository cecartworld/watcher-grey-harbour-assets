# Restore Selkie's green skin on Watcher's murky albedo: mask from Tripo 4K source (saturated green-teal, mid value), boost chroma toward murky sea-green only there.
import numpy as np
from PIL import Image, ImageFilter
from scipy import ndimage
W='/workspace/harbour-finish/tripo/selkie/clean/work/'; N=2048
src=Image.open(W+'selkie_basecolor_4k.png').convert('RGB').resize((N,N),Image.LANCZOS)
h=np.asarray(src.convert('HSV')).astype(np.float32)
m=((h[...,1]>=42)&(h[...,0]>=80)&(h[...,0]<=135)&(h[...,2]<175)&(h[...,2]>40)).astype(np.float32)
m=ndimage.binary_opening(m>0,iterations=2).astype(np.float32)
m=np.asarray(Image.fromarray((m*255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(2))).astype(np.float32)/255
g=np.asarray(Image.open(W+'selkie_albedo.png').convert('RGB')).astype(np.float32)/255
lum=(g@np.array([0.299,0.587,0.114]))[...,None]
target=np.array([0.62,1.0,0.80])        # murky sea-green tint (keeps luminance)
tint=target/(target@np.array([0.299,0.587,0.114]))
green=lum*tint*0.94                     # slightly darker so skin never glows
green=lum+(green-lum)*0.55             # moderate chroma: clearly green, still murky
out=g*(1-m[...,None])+np.clip(green,0,1)*m[...,None]
Image.fromarray((out*255).astype(np.uint8)).save('selkie_albedo_green.png')
Image.fromarray((m*255).astype(np.uint8)).save('skin_mask.png')
print('mask frac',m.mean(),'max lum',float((out@np.array([0.299,0.587,0.114])).max()))
