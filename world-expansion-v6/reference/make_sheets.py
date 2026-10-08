import os,sys,glob
from PIL import Image,ImageDraw
def sheet(items,out,cols,th=240,label=True):
    ims=[]
    for p,l in items:
        im=Image.open(p).convert('RGB'); s=th/im.height; im=im.resize((max(1,int(im.width*s)),th)); ims.append((im,l))
    cw=max(i.width for i,_ in ims); rows=(len(ims)+cols-1)//cols
    S=Image.new('RGB',(cols*cw+ (cols+1)*4, rows*(th+18)+4),(20,20,22)); d=ImageDraw.Draw(S)
    for k,(im,l) in enumerate(ims):
        x=4+(k%cols)*(cw+4); y=4+(k//cols)*(th+18)
        S.paste(im,(x+(cw-im.width)//2,y)); d.text((x+2,y+th+2),l[:48],fill=(220,220,200))
    S.save(out,quality=88); print(out,S.size)
short=sorted([d for d in os.listdir('frames') if d not in('Empty-Oar','teaser-720p','watcher-pier-walk','Sea_Monster')])
# per-group sheets of short clips: 3 frames each
items=[]
for d in short:
    fs=sorted(glob.glob(f'frames/{d}/*.jpg'))
    for f in fs[::2]: items.append((f,f'{d} {os.path.basename(f)}'))
half=len(items)//2
sheet(items[:half],'sheets/contact-shorts-a.jpg',9,220)
sheet(items[half:],'sheets/contact-shorts-b.jpg',9,220)
for d,c in (('Empty-Oar',6),('teaser-720p',5),('Sea_Monster',4),('watcher-pier-walk',4)):
    fs=sorted(glob.glob(f'frames/{d}/*.jpg')); sheet([(f,f'{d} {os.path.basename(f)}') for f in fs],f'sheets/contact-{d}.jpg',c,200)
imgs=sorted(glob.glob('drive/*.jp*g')+glob.glob('drive/*.png'))
sheet([(f,os.path.basename(f)) for f in imgs],'sheets/contact-stills.jpg',5,300)
