"""INT_TAVERN sign atlas (v6 ink look: colours muted at the end) (2048 x 2048): every lettered / painted face in the room, one texture, one material.
Writes glb/INT_TAVERN_signs_atlas.png + scripts/int_tavern_atlas.json (UV rects, 0..1, origin top-left)."""
import json, os, random, math
from PIL import Image, ImageDraw, ImageFont, ImageFilter
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.dirname(HERE)
FD = '/usr/share/fonts/truetype/sand-box/google/Crimson Text/'
def F(sz, w='Bold'): return ImageFont.truetype(FD + 'CrimsonText-%s.ttf' % w, sz)
GF = '/usr/share/fonts/truetype/sand-box/google/'
def AF(sz): return ImageFont.truetype(GF + 'Abril Fatface/AbrilFatface-Regular.ttf', sz)
def SF(sz): return ImageFont.truetype(GF + 'Alfa Slab One/AlfaSlabOne-Regular.ttf', sz)
def HF(sz): return ImageFont.truetype(GF + 'Homemade Apple/HomemadeApple-Regular.ttf', sz)
def FS(sz): return ImageFont.truetype(GF + 'IM Fell English SC/IMFellEnglishSC-Regular.ttf', sz)
W, H = 2048, 2048   # v4: doubled height (default tavern sign, convention-only cards, playing cards below y 1024)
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
# 1. MEAT Clown Convention banner (EVENT only, spelled 'MEAT Clown': MEAT bigger and heavier than Clown): red cloth, cream letters, bunting edge
b = rect('banner', 0, 0, 1536, 358); grain(b, (128, 30, 26), 10, streak=False)
for i in range(0, 1536, 64): d.polygon([(i, 0), (i + 64, 0), (i + 32, 34)], fill=(196, 160, 60) if (i // 64) % 2 else (230, 214, 178))
mw_ = d.textlength('MEAT ', font=AF(170)); cw_ = d.textlength('Clown', font=F(120)); x_ = (1536 - mw_ - cw_) / 2
d.text((x_, 44), 'MEAT ', font=AF(170), fill=(236, 222, 190)); d.text((x_ + mw_, 92), 'Clown', font=F(120, 'Italic'), fill=(236, 222, 190))
ctext(b, 248, 'Convention', F(84, 'SemiBold'), (236, 222, 190))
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
# 4. sandwich board face (MEAT Clown, Ep71 Angel Wings)
b = rect('sandwich', 728, 368, 480, 400); grain(b, (230, 216, 186), 12); frame(b, (150, 36, 30), 16)
mw_ = d.textlength('MEAT ', font=AF(80)); cw_ = d.textlength('Clown', font=F(62)); x_ = 728 + (480 - mw_ - cw_) / 2
d.text((x_, 384), 'MEAT ', font=AF(80), fill=(160, 30, 26)); d.text((x_ + mw_, 400), 'Clown', font=F(62, 'Italic'), fill=(160, 30, 26)); ctext(b, 486, 'presents', F(44, 'Italic'), (40, 30, 26))
ctext(b, 548, 'Angel Wings', F(86), (30, 26, 24)); ctext(b, 660, '\u2013 10 Groten \u2013', F(64), (160, 30, 26))
# 5. notice board: cork + pinned papers
b = rect('notice', 1216, 368, 600, 480); grain(b, (150, 112, 70), 22, streak=False); frame(b, (80, 56, 34), 18)
papers = [((1240, 392, 1480, 600), (236, 228, 204), [('GREY HARBOUR', 30), ('TIMES', 52), ('WHALE SEEN', 26), ('OFF THE PIER', 26)]),
          ((1500, 386, 1790, 560), (240, 214, 200), [('MEAT Clown', 40), ('Cutlets 2 Groten', 28), ('now & then', 26)]),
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
# ---------------- v4 (2 Oct, CEC tavern design) ----------------
# 11. DEFAULT tavern sign (replaces the convention banner in the normal 1840s-1920s tavern): bottle-green cloth, gilt letters, rope edge
b = rect('sign_default', 0, 1040, 1536, 358); grain(b, (34, 58, 44), 9, streak=False)
for i in range(0, 1536, 48): d.ellipse((i + 6, 1046, i + 36, 1066), outline=(176, 146, 80), width=4)      # rope edge
for i in range(0, 1536, 48): d.ellipse((i + 6, 1372, i + 36, 1392), outline=(176, 146, 80), width=4)
ctext((190, 0, 1346, 0), 1092, 'ALES \u00b7 PORTER \u00b7 GROG', SF(118), (214, 180, 98))
ctext((190, 0, 1346, 0), 1256, 'Grey Harbour Tavern  \u2013  est. 1841  \u2013  Sailors Welcome', F(64, 'SemiBold'), (214, 196, 150))
for cx in (110, 1426):                                                       # anchor emblems
    d.line((cx, 1130, cx, 1300), fill=(214, 180, 98), width=12); d.arc((cx - 60, 1220, cx + 60, 1320), 10, 170, fill=(214, 180, 98), width=12)
    d.line((cx - 40, 1160, cx + 40, 1160), fill=(214, 180, 98), width=10); d.ellipse((cx - 16, 1104, cx + 16, 1136), outline=(214, 180, 98), width=8)
# 12. EVENT: sign-in table front card
b = rect('signin', 0, 1408, 1024, 240); grain(b, (230, 216, 186), 12); frame(b, (150, 36, 30), 14)
mw_ = d.textlength('MEAT ', font=AF(96)); cw_ = d.textlength('Clown Convention', font=F(72)); x_ = (1024 - mw_ - cw_) / 2
d.text((x_, 1420), 'MEAT ', font=AF(96), fill=(150, 30, 26)); d.text((x_ + mw_, 1444), 'Clown Convention', font=F(72, 'Italic'), fill=(150, 30, 26))
ctext(b, 1548, 'DELEGATES SIGN IN HERE  \u2013  noses provided', FS(52), (40, 30, 26))
# 13. EVENT: 5 name tags ("HELLO my name is" + a meaty name, handwritten)
for k, nm in enumerate(('Brisket', 'Saveloy', 'Chuckles', 'Gristle', 'Mortadella')):
    b = rect('tag_%d' % k, 1032 + (k % 3) * 336, 1408 + (k // 3) * 172, 328, 164); d.rectangle(b, fill=(236, 230, 214))
    d.rectangle((b[0], b[1], b[2], b[1] + 52), fill=(170, 34, 30)); ctext(b, b[1] + 6, 'HELLO my name is', F(34, 'SemiBold'), (240, 230, 214))
    ctext(b, b[1] + 64, nm, HF(40), (30, 26, 40))
# 14. EVENT: open register book (two pages of signatures)
b = rect('register', 0, 1656, 640, 320); d.rectangle(b, fill=(226, 216, 190)); d.line((320, 1656, 320, 1976), fill=(120, 100, 80), width=6)
ctext((0, 0, 320, 0), 1672, 'Delegates', F(40, 'Italic'), (60, 40, 30)); ctext((320, 0, 640, 0), 1672, '1931', F(40, 'Italic'), (60, 40, 30))
for k, nm in enumerate(('Mr. Brisket', 'Saveloy & Son', 'Chuckles (again)', 'M. Gristle', 'Mortadella', 'a Big Sausage', 'The Watcher?', 'Pinchley (crab)')):
    x0_ = 18 + (k // 4) * 320; d.text((x0_, 1730 + (k % 4) * 58), nm, font=HF(26), fill=(40, 36, 60))
# 15. playing cards (card-sharp's hand / the table): 5 cards side by side
for k, (rank, suit, red) in enumerate((('A', '\u2660', False), ('A', '\u2665', True), ('A', '\u2666', True), ('K', '\u2663', False), ('A', '\u2663', False))):
    b = rect('card_%d' % k, 648 + k * 132, 1760, 124, 180); d.rounded_rectangle(b, 10, fill=(238, 232, 214), outline=(90, 80, 70), width=3)
    col = (170, 30, 30) if red else (24, 22, 24)
    d.text((b[0] + 10, b[1] + 6), rank, font=F(44), fill=col); ctext(b, b[1] + 62, suit, ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 70), col)
b = rect('card_back', 648 + 5 * 132, 1760, 124, 180); d.rounded_rectangle(b, 10, fill=(120, 30, 34), outline=(230, 220, 200), width=6)
for k in range(8): d.line((b[0] + 12, b[1] + 20 + k * 20, b[2] - 12, b[1] + 20 + k * 20), fill=(170, 60, 60), width=3)
img = img.filter(ImageFilter.GaussianBlur(0.6))
# v6 ink look (2 Oct): mute the painted colours toward the v6 palette (saturation x0.55, a touch of mauve, slightly darker);
# lettering and layout are unchanged - only the colours move.
from PIL import ImageEnhance
img = ImageEnhance.Color(img).enhance(0.55)
img = Image.merge('RGB', [ch.point(lambda v, k=k: int(min(255, v * k))) for ch, k in zip(img.split(), (0.95, 0.9, 0.94))])
img.save(os.path.join(ROOT, 'glb', 'INT_TAVERN_signs_atlas.png'))
json.dump(dict(size=[W, H], rects=R), open(os.path.join(HERE, 'int_tavern_atlas.json'), 'w'), indent=1)
print('atlas', len(R))
