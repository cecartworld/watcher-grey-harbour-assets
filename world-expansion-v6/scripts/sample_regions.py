import sys
from PIL import Image, ImageStat
im=Image.open(sys.argv[1]).convert('RGB'); W,H=im.size
for spec in sys.argv[2:]:
    l,b=spec.split('='); x0,y0,x1,y1=[float(v) for v in b.split(',')]
    m=ImageStat.Stat(im.crop((int(x0*W),int(y0*H),int(x1*W),int(y1*H)))).median
    print(l.ljust(10),'#%02x%02x%02x'%tuple(m))
