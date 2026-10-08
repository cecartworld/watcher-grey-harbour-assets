import glob,json,colorsys
from PIL import Image,ImageDraw
def pal(files,n=12):
    ims=[Image.open(f).convert('RGB').resize((160,290)) for f in files]
    W=Image.new('RGB',(160*len(ims),290));[W.paste(im,(i*160,0)) for i,im in enumerate(ims)]
    q=W.quantize(n,method=Image.Quantize.MEDIANCUT); p=q.getpalette()[:n*3]; cnt=sorted(q.getcolors(),reverse=True)
    return [(c, tuple(p[i*3:i*3+3])) for c,i in cnt]
groups={'sora_shorts':sorted(glob.glob('frames/*/f03.jpg')),
 'empty_oar':sorted(glob.glob('frames/Empty-Oar/*.jpg'))[::4],
 'teaser':sorted(glob.glob('frames/teaser-720p/*.jpg'))[:17:3]}
out={}
S=Image.new('RGB',(12*70,len(groups)*90),(30,30,30)); d=ImageDraw.Draw(S)
for gi,(g,fs) in enumerate(groups.items()):
    P=pal([f for f in fs if 'Sora_Monster' not in f]); tot=sum(c for c,_ in P)
    out[g]=[dict(rgb=c,hex='#%02x%02x%02x'%c,share=round(n/tot,3)) for n,c in P]
    for i,(n,c) in enumerate(P):
        d.rectangle([i*70,gi*90,i*70+66,gi*90+66],fill=c); d.text((i*70+2,gi*90+68),'#%02x%02x%02x'%c,fill=(230,230,230))
    print(g,[('#%02x%02x%02x'%c,round(n/tot,2)) for n,c in P])
S.save('sheets/palette-swatches.png'); json.dump(out,open('palette.json','w'),indent=1)
