"""INT_TAVERN sign atlas (v6 ink look: colours muted at the end) (2048 x 1024): every lettered / painted face in the room, one texture, one material.
Writes glb/INT_TAVERN_signs_atlas.png + scripts/int_tavern_atlas.json (UV rects, 0..1, origin top-left)."""
import json, os, random, math
from PIL import Image, ImageDraw, ImageFont, ImageFilter
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.dirname(HERE)
FD = '/usr/share/fonts/truetype/sand-box/google/Crimson Text/'
def F(sz, w='Bold'): return ImageFont.truetype(FD + 'CrimsonText-%s.ttf' % w, sz)
W, H = 2048, 1024
img = Image.new('RGB', (W, H), (40, 30, 24)); d = ImageDraw.Draw(img)
random.seed(7)
R = {}
def rect(name, x, y, w, h): R[name] = [x / W, y / H, (x + w) / W, (y + h) / H]; return (x, y, x + w, y + h)
def grain(box, base, amp=14, streak=True):
    x0, y0, x1, y1 = box
    d.rectangle(box, fill=base)
    for i in range(int((x1 - x0) * (y1 - y0) / 60)):
        x = random.randint(x0, x1 - 1); y = random.randint(y0, y1 - 1); k = random.randint(-amp, amp)
        c = tuple(max(0, min(255, v + k)) for v in base)
        if streak: d.line((x, y, min(x1 - 1, x + random.randint(4, 30)), y), fill=c)
        else: d.point((x, y), fill=c)
def ctext(box, y, txt, font, fill, spacing=0):
    x0, _, x1, _ = box; tw = d.textlength(txt, font=font)
    if tw > (x1 - x0) * 0.94:
        font = ImageFont.truetype(font.path, int(font.size * (x1 - x0) * 0.94 / tw)); tw = d.textlength(txt, font=font)
    d.text(((x0 + x1 - tw) / 2, y), txt, font=font, fill=fill); return font
def frame(box, c, wd):
    d.rectangle(box, outline=c, width=wd)
# 1. MEAT CLOWN CONVENTION banner: red cloth, cream letters, bunting edge
b = rect('banner', 0, 0, 1536, 358); grain(b, (128, 30, 26), 10, streak=False)
for i in range(0, 1536, 64): d.polygon([(i, 0), (i + 64, 0), (i + 32, 34)], fill=(196, 160, 60) if (i // 64) % 2 else (230, 214, 178))
ctext(b, 70, 'MEAT CLOWN', F(150), (236, 222, 190)); ctext(b, 230, 'C O N V E N T I O N', F(88), (236, 222, 190))
d.ellipse((60, 140, 180, 260), fill=(236, 222, 190)); d.ellipse((1356, 140, 1476, 260), fill=(236, 222, 190))
for cx in (120, 1416):
    d.ellipse((cx - 22, 186, cx + 22, 214), fill=(170, 30, 30)); d.arc((cx - 40, 160, cx + 40, 240), 20, 160, fill=(40, 20, 20), width=6)
# 2. NO HARPOONS ALLOWED INSIDE (Ep201: weathered cream board, black serif caps)
b = rect('harpoons', 1544, 0, 480, 360); grain(b, (214, 204, 178), 18); frame(b, (70, 52, 36), 14)
for k, t in enumerate(('NO', 'HARPOONS', 'ALLOWED', 'INSIDE')): ctext(b, 22 + k * 80, t, F(84), (24, 20, 18))
# 3. menu chalkboard
b = rect('chalkboard', 0, 368, 720, 480); grain(b, (34, 40, 36), 8, streak=False); frame(b, (96, 66, 40), 22)
ch = (226, 226, 214)
ctext(b, 384, 'MENU', F(60), ch)
lines = [('Ocean-Sourced fish-like', 'meat food cutlets \u2013 2 Groten'), ('Special Meat Pie \u2013 7 Groten', None), ('Bottomless Stew', None),
         ('"The Watcher" \u2013 it watches', 'you drink it')]
y = 456
for a, bb in lines:
    ctext(b, y, a, F(38, 'Italic'), ch); y += 41
    if bb: ctext(b, y, bb, F(38, 'Italic'), ch); y += 41
    y += 6
d.rectangle((40, y + 4, 680, y + 84), outline=(220, 120, 110), width=4)
ctext((40, 0, 680, 0), y + 12, 'MEAT-like PRODUCTS 20% OFF', F(54), (232, 140, 128))
# 4. sandwich board face (Meat Clown, Ep71 Angel Wings)
b = rect('sandwich', 728, 368, 480, 400); grain(b, (230, 216, 186), 12); frame(b, (150, 36, 30), 16)
ctext(b, 386, 'MEAT CLOWN', F(84), (160, 30, 26)); ctext(b, 486, 'presents', F(44, 'Italic'), (40, 30, 26))
ctext(b, 548, 'Angel Wings', F(86), (30, 26, 24)); ctext(b, 660, '\u2013 10 Groten \u2013', F(64), (160, 30, 26))
# 5. notice board: cork + pinned papers
b = rect('notice', 1216, 368, 600, 480); grain(b, (150, 112, 70), 22, streak=False); frame(b, (80, 56, 34), 18)
papers = [((1240, 392, 1480, 600), (236, 228, 204), [('GREY HARBOUR', 30), ('TIMES', 52), ('WHALE SEEN', 26), ('OFF THE PIER', 26)]),
          ((1500, 386, 1790, 560), (240, 214, 200), [('MEAT CLOWN', 40), ('Cutlets 2 Groten', 28), ('every evening', 26)]),
          ((1250, 620, 1460, 820), (230, 224, 200), [('ROOMS', 40), ('TO LET', 40), ('ask at the bar', 24)]),
          ((1490, 584, 1792, 824), (226, 222, 210), [('LOST:', 34), ('one harpoon', 28), ('(see sign)', 26), ('BUREAU OF SAND', 22)])]
for (x0, y0, x1, y1), col, tl in papers:
    d.rectangle((x0, y0, x1, y1), fill=col, outline=(150, 140, 120), width=2); yy = y0 + 14
    for t, s in tl: ctext((x0, y0, x1, y1), yy, t, F(s), (36, 30, 28)); yy += int(s * 1.25)
    d.ellipse(((x0 + x1) / 2 - 7, y0 - 2, (x0 + x1) / 2 + 7, y0 + 12), fill=(170, 30, 30))
# 6. dartboard
b = rect('dartboard', 1820, 368, 224, 224); cx, cy = 1932, 480; d.rectangle(b, fill=(30, 24, 20))
for r, c in ((110, (24, 22, 20)), (100, (140, 32, 28)), (92, (226, 214, 180)), (62, (140, 32, 28)), (54, (226, 214, 180)), (14, (40, 120, 60)), (6, (140, 32, 28))):
    d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=c)
for k in range(20):
    a = k * math.pi / 10; d.line((cx, cy, cx + 100 * math.cos(a), cy + 100 * math.sin(a)), fill=(20, 20, 20), width=2)
# 7. shove-ha'penny board top
b = rect('shove', 1820, 600, 160, 240); grain(b, (176, 132, 84), 14)
for k in range(10): d.line((1830, 640 + k * 18, 1970, 640 + k * 18), fill=(70, 46, 30), width=2)
# 8. back-bar sign: canon spelling
b = rect('barsign', 0, 856, 1152, 168); grain(b, (30, 40, 34), 8); frame(b, (176, 140, 70), 10)
ctext(b, 872, 'Grey Harbour Tavern', F(116), (214, 178, 96))
# 9. framed ship painting
b = rect('ship', 1160, 856, 252, 168); d.rectangle(b, fill=(110, 120, 124))
d.rectangle((1160, 950, 1412, 1024), fill=(52, 66, 74))
d.polygon([(1210, 960), (1360, 960), (1344, 982), (1226, 982)], fill=(36, 28, 24))
for mx, top in ((1250, 878), (1290, 870), (1330, 884)):
    d.line((mx, 960, mx, top), fill=(30, 24, 20), width=3)
    d.polygon([(mx - 22, top + 10), (mx + 22, top + 10), (mx + 18, 950), (mx - 18, 950)], fill=(214, 206, 186))
# 10. PRIVATE sign on the stair rope
b = rect('private', 1420, 856, 448, 168); grain(b, (214, 204, 178), 14); frame(b, (70, 52, 36), 10)
ctext(b, 878, 'PRIVATE \u2013 ROOMS', F(78), (30, 24, 20))
img = img.filter(ImageFilter.GaussianBlur(0.6))
# v6 ink look (2 Oct): mute the painted colours toward the v6 palette (saturation x0.55, a touch of mauve, slightly darker);
# lettering and layout are unchanged - only the colours move.
from PIL import ImageEnhance
img = ImageEnhance.Color(img).enhance(0.55)
img = Image.merge('RGB', [ch.point(lambda v, k=k: int(min(255, v * k))) for ch, k in zip(img.split(), (0.95, 0.9, 0.94))])
img.save(os.path.join(ROOT, 'glb', 'INT_TAVERN_signs_atlas.png'))
json.dump(dict(size=[W, H], rects=R), open(os.path.join(HERE, 'int_tavern_atlas.json'), 'w'), indent=1)
print('atlas', len(R))
