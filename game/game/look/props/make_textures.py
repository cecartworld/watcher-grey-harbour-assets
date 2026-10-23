# Procedural textures for the MEAT Clown billboard + Marconi-Vane Aetherphone (Pillow/numpy). Re-run: python3 make_textures.py
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter
F="/usr/share/fonts/truetype/sand-box/google/"
PF=F+"Playfair Display SC/PlayfairDisplaySC-Black.ttf"
OS=F+"Old Standard TT/OldStandardTT-Bold.ttf"
OSR=F+"Old Standard TT/OldStandardTT-Regular.ttf"
FELL=F+"IM Fell French Canon/IMFellFrenchCanon-Regular.ttf"
rng=np.random.default_rng(1840)
def font(p,s):
    try: return ImageFont.truetype(p,s)
    except Exception: return ImageFont.truetype(OS,s)
def noise(w,h,sc):
    n=rng.random((h//sc+2,w//sc+2)); return np.array(Image.fromarray((n*255).astype(np.uint8)).resize((w,h),Image.BICUBIC))/255.0
def weather(img,amount=1.0,peel=True,keep=None):
    a=np.asarray(img).astype(float)/255; h,w=a.shape[:2]
    grime=noise(w,h,64)*0.6+noise(w,h,16)*0.4
    a=a*(1-0.28*amount*grime[...,None])+np.array([0.30,0.28,0.25])*0.18*amount   # fade toward murky grey-brown
    streak=noise(w,8,4)[0]; a*= (1-0.12*amount*np.tile(streak,(h,1))[...,None]*np.linspace(0.3,1,h)[:,None,None])
    if peel:
        m=noise(w,h,40)>0.86
        if keep is not None: m&=~keep
        a[m]=a[m]*0.35+np.array([0.42,0.38,0.31])*0.65   # paper peeled to boards
    a=np.clip(a+rng.normal(0,0.02,a.shape),0,1)
    return Image.fromarray((a*255).astype(np.uint8))
# ---------- billboard 2048x1024 ----------
W,H=2048,1024
b=Image.new("RGB",(W,H),(214,198,164)); d=ImageDraw.Draw(b)
d.rectangle([0,0,W,H],outline=(92,46,40),width=28); d.rectangle([40,40,W-40,H-40],outline=(140,112,74),width=6)
# clown (left): faded cream face, muted red nose/hair, top hat
cx,cy=430,520
d.ellipse([cx-300,cy-330,cx-150,cy-130],fill=(150,74,60)); d.ellipse([cx+150,cy-330,cx+300,cy-130],fill=(150,74,60))
d.ellipse([cx-230,cy-250,cx+230,cy+260],fill=(232,220,196),outline=(60,48,40),width=8)
d.rectangle([cx-150,cy-470,cx+150,cy-250],fill=(52,48,50)); d.rectangle([cx-230,cy-270,cx+230,cy-235],fill=(52,48,50))
for ex in (-95,95):  # eyes
    d.ellipse([cx+ex-60,cy-110,cx+ex+60,cy+10],fill=(250,246,236),outline=(40,34,30),width=7)
    d.ellipse([cx+ex-22,cy-70,cx+ex+22,cy-26],fill=(34,30,32))
    d.polygon([(cx+ex,cy-150),(cx+ex-14,cy-115),(cx+ex+14,cy-115)],fill=(60,72,96))
d.ellipse([cx-55,cy+10,cx+55,cy+110],fill=(176,60,50))
d.arc([cx-160,cy+40,cx+160,cy+210],20,160,fill=(150,52,46),width=22)
d.polygon([(cx-130,cy+250),(cx,cy+330),(cx+130,cy+250),(cx,cy+290)],fill=(120,88,140))
# headline
d.text((1360,170),"MEAT",font=font(PF,250),fill=(146,46,40),anchor="mm")
d.text((1360,370),"CLOWN PRODUCTS",font=font(PF,120),fill=(60,46,40),anchor="mm")
d.text((1360,500),"~ Est. 1871 · Grey Harbour ~",font=font(FELL,62),fill=(92,70,52),anchor="mm")
d.text((1360,620),"“A Smile in Every Tin!”",font=font(OS,84),fill=(72,58,46),anchor="mm")
d.text((1360,735),"Potted Meats · Brawn · Nuggets · Pressed Tongue",font=font(OSR,50),fill=(80,64,50),anchor="mm")
# small print (magnifying-glass legible): 0451
d.rectangle([980,830,1740,930],outline=(110,90,64),width=3)
d.text((1360,860),"Tune your wireless to 0451 for the MEAT Clown Radio Hour, nightly.",font=font(OSR,28),fill=(66,52,42),anchor="mm")
d.text((1360,900),"Bill posted by order of the Proprietor. No. 0451 — Posters Prosecuted.",font=font(OSR,22),fill=(80,64,50),anchor="mm")
keep=np.zeros((H,W),bool); keep[120:950,940:1780]=True; keep[330:560,240:620]=True
b=weather(b,1.0,keep=keep)
# chalked 8 over the clown's left eye (drawn after weathering so it reads as fresh chalk)
ch=Image.new("L",(W,H),0); cd=ImageDraw.Draw(ch); ex=cx-95
cd.text((ex+4,cy-40),"8",font=font(FELL,230),fill=255,anchor="mm",stroke_width=5)
cm=np.asarray(ch.filter(ImageFilter.GaussianBlur(1.2))).astype(float)/255*(0.55+0.45*(rng.random((H,W))>0.25))
ba=np.asarray(b).astype(float); sh=np.roll(np.roll(cm,5,0),5,1)*0.6; ba=ba*(1-sh[...,None]*0.7)
ba=ba*(1-cm[...,None]*0.92)+np.array([238,236,226])*cm[...,None]*0.92
Image.fromarray(ba.astype(np.uint8)).save("billboard_meat_clown.png")
# ---------- weathered board/post wood ----------
wd=np.zeros((256,256,3)); g=noise(256,256,8); s=np.tile(noise(256,4,2)[0],(256,1))
wd[...]=np.array([0.29,0.24,0.20]); wd*= (0.75+0.35*s[...,None])*(0.9+0.2*g[...,None])
Image.fromarray((np.clip(wd,0,1)*255).astype(np.uint8)).save("wood_weathered.png")
# ---------- brass maker's plate 1024x256 ----------
p=Image.new("RGB",(1024,256),(150,118,60)); d=ImageDraw.Draw(p)
d.rounded_rectangle([6,6,1018,250],radius=28,outline=(84,62,30),width=10)
for x in (40,984): d.ellipse([x-14,114,x+14,142],fill=(96,74,38))
d.text((512,92),"MARCONI-VANE AETHERPHONE",font=font(PF,54),fill=(52,36,18),anchor="mm")
d.text((512,178),"Mk. III  ·  Patent Grey Harbour",font=font(OS,52),fill=(58,40,20),anchor="mm")
p=weather(p,0.5,peel=False); p.save("plate_aetherphone.png")
# ---------- frequency dial: 4-digit drum + A/B band plate 512x256 ----------
q=Image.new("RGB",(512,256),(40,34,28)); d=ImageDraw.Draw(q)
d.rounded_rectangle([20,30,492,150],radius=12,fill=(226,214,184),outline=(120,92,46),width=8)
for i,c in enumerate("0000"): d.text((92+i*110,90),c,font=font(OS,96),fill=(36,30,26),anchor="mm")
for i in range(1,4): d.line([(37+i*110,40),(37+i*110,140)],fill=(120,92,46),width=4)
d.text((256,200),"KILOCYCLES",font=font(OS,40),fill=(196,170,110),anchor="mm")
q=weather(q,0.35,peel=False); q.save("dial_frequency.png")
s=Image.new("RGB",(256,256),(40,34,28)); d=ImageDraw.Draw(s)
d.text((70,60),"A",font=font(PF,110),fill=(206,180,120),anchor="mm"); d.text((186,60),"B",font=font(PF,110),fill=(206,180,120),anchor="mm")
d.text((128,200),"BAND",font=font(OS,56),fill=(196,170,110),anchor="mm")
weather(s,0.3,peel=False).save("band_switch.png")
print("ok")
