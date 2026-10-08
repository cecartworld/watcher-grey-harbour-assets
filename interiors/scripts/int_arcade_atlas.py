"""INT_ARCADE sign / screen atlas (2048 x 1024): every lettered, printed or glowing picture face of the Grey Harbour Arcade and the
Salvoltar cabinet, one texture. Used by two materials: INT_ARCADE_Signs (atlas x baked vertex colour) and INT_ARCADE_Screen_Glow
(atlas as emission: lantern screens, pinball backglasses, score boxes, crane neon). Muted ink-look palette, Crimson Text / IM Fell (OFL).
Writes glb/INT_ARCADE_atlas.png + scripts/int_arcade_atlas.json (UV rects 0..1, origin top-left)."""
import json, os, random, math
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageEnhance
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.dirname(HERE)
G = '/usr/share/fonts/truetype/sand-box/google/'
def F(sz, w='Bold'): return ImageFont.truetype(G + 'Crimson Text/CrimsonText-%s.ttf' % w, sz)
def FELL(sz): return ImageFont.truetype(G + 'IM Fell English SC/IMFellEnglishSC-Regular.ttf', sz)
def FAT(sz): return ImageFont.truetype(G + 'Abril Fatface/AbrilFatface-Regular.ttf', sz)
W, H = 2048, 1024
img = Image.new('RGB', (W, H), (30, 26, 28)); d = ImageDraw.Draw(img)
random.seed(11)
R = {}
CREAM = (222, 210, 178); INK = (24, 20, 22); GILT = (196, 160, 86); GILTD = (120, 92, 44); RED = (128, 40, 34); TEAL = (40, 86, 84)
PURP = (150, 70, 190); BRASS = (176, 144, 80)
def rect(name, x, y, w, h): R[name] = [x / W, y / H, (x + w) / W, (y + h) / H]; return (x, y, x + w, y + h)
def fit(txt, font, maxw):
    tw = d.textlength(txt, font=font)
    if tw > maxw: font = ImageFont.truetype(font.path, max(8, int(font.size * maxw / tw)))
    return font
def ctext(box, yc, txt, font, fill, maxw=None):
    x0, y0, x1, y1 = box; font = fit(txt, font, maxw or (x1 - x0) * 0.9); tw = d.textlength(txt, font=font)
    bb = d.textbbox((0, 0), txt, font=font); th = bb[3] - bb[1]
    d.text(((x0 + x1 - tw) / 2, yc - th / 2 - bb[1]), txt, font=font, fill=fill); return font
def speckle(box, base, amp=10, n_div=50):
    x0, y0, x1, y1 = box; d.rectangle(box, fill=base)
    for i in range(int((x1 - x0) * (y1 - y0) / n_div)):
        x = random.randint(x0, x1 - 1); y = random.randint(y0, y1 - 1); k = random.randint(-amp, amp)
        d.point((x, y), fill=tuple(max(0, min(255, v + k)) for v in base))
def plate(box, fill, edge, r=10, w=6):
    d.rounded_rectangle(box, r, fill=fill, outline=edge, width=w)
    x0, y0, x1, y1 = box
    for (sx, sy) in ((x0 + 14, y0 + 14), (x1 - 14, y0 + 14), (x0 + 14, y1 - 14), (x1 - 14, y1 - 14)):
        d.ellipse((sx - 5, sy - 5, sx + 5, sy + 5), fill=edge)
# ---- row 1 (y 0..140): the indoor marquee board (bulbs are geometry)
b = rect('marquee', 0, 0, 1024, 140); speckle(b, RED, 8); d.rectangle((6, 6, 1018, 134), outline=GILT, width=6)
ctext(b, 70, 'GREY HARBOUR ARCADE', F(96), CREAM)
# Salvoltar crest plaque (cabinet) + alcove plaque
b = rect('salv_plaque', 1024, 0, 512, 140); d.rounded_rectangle(b, 30, fill=CREAM, outline=GILTD, width=8)
d.rounded_rectangle((1040, 14, 1520, 126), 22, outline=GILT, width=3); ctext(b, 66, 'Salvoltar', F(104, 'Bold'), INK)
b = rect('alcove_plaque', 1536, 0, 512, 140); d.rectangle(b, fill=GILTD); d.rectangle((1542, 6, 2042, 134), fill=GILT, outline=(90, 66, 30), width=4)
ctext((1536, 0, 2048, 100), 58, 'Salvoltar', F(92, 'Bold'), INK); ctext((1536, 90, 2048, 140), 114, 'FORTUNES  \u00b7  2 GROTEN', F(30, 'SemiBold'), INK)
# ---- row 2 (y 140..260): brass plates
b = rect('insert_groten', 0, 140, 384, 110); plate(b, BRASS, GILTD); ctext(b, 168, 'INSERT GROTEN', F(46), INK); d.rounded_rectangle((60, 200, 324, 222), 8, fill=(26, 22, 20))
b = rect('fortune', 384, 140, 256, 110); d.ellipse((392, 146, 632, 244), fill=BRASS, outline=GILTD, width=6); ctext(b, 195, 'FORTUNE', F(48), INK, 190)
b = rect('groten_plate', 640, 140, 256, 110); plate(b, BRASS, GILTD); ctext(b, 195, '1 GROTEN', F(54), INK)
b = rect('exchange', 896, 140, 640, 110); speckle(b, (52, 40, 44), 6); d.rectangle((902, 146, 1530, 244), outline=GILT, width=4)
ctext((896, 140, 1536, 215), 180, 'GROTEN EXCHANGE', F(66), CREAM); ctext((896, 210, 1536, 250), 228, 'CHANGE  \u00b7  TOKENS  \u00b7  NO CREDIT', F(24, 'Italic'), CREAM)
b = rect('prizes', 1536, 140, 512, 110); speckle(b, TEAL, 6); d.rectangle((1542, 146, 2042, 244), outline=CREAM, width=4); ctext(b, 195, 'PRIZES  \u00b7  TICKETS', F(60), CREAM)
# ---- row 3 (y 260..400): mutoscope title cards x3, skee-ball hood numbers
for i, t in enumerate(("THE SELKIE'S FAREWELL", 'SIRENA SINGS', 'THE GALLEON RETURNS')):
    b = rect('muto_%d' % i, i * 320, 260, 320, 140); speckle(b, CREAM, 8, 40); d.rectangle((i * 320 + 6, 266, i * 320 + 314, 394), outline=INK, width=4)
    ctext((i * 320, 260, i * 320 + 320, 300), 284, 'MUTOSCOPE', FELL(30), RED); ctext((i * 320, 300, i * 320 + 320, 360), 330, t, F(40), INK)
    ctext((i * 320, 360, i * 320 + 320, 400), 376, 'TURN THE CRANK  \u00b7  1 GROTEN', F(20, 'Italic'), INK)
b = rect('skee_hood', 960, 260, 320, 140); speckle(b, (60, 46, 48), 6); d.rectangle((966, 266, 1274, 394), outline=GILT, width=4)
ctext((960, 260, 1280, 330), 300, 'SKEE-BALL', FAT(64), CREAM); ctext((960, 330, 1280, 400), 362, '10 \u00b7 20 \u00b7 30 \u00b7 40 \u00b7 50', F(38), GILT)
b = rect('claws', 1280, 260, 512, 140); d.rectangle(b, fill=(18, 14, 20))
for k in (8, 5, 3):
    ctext(b, 330, 'CLAWS R US', FAT(84 + k), (110 + 10 * k, 50, 120 + 8 * k))
ctext(b, 330, 'CLAWS R US', FAT(84), (240, 160, 230))
b = rect('nerve', 1792, 260, 256, 140); speckle(b, RED, 6); ctext((1792, 260, 2048, 330), 296, 'TEST YOUR', F(44), CREAM); ctext((1792, 320, 2048, 400), 356, 'NERVE', FAT(60), CREAM)
# ---- row 4 (y 400..656): GLOW pictures: 3 magic-lantern screens, 2 pinball backglasses, score boxes
def lantern(box, kind):
    x0, y0, x1, y1 = box; d.rectangle(box, fill=(232, 196, 120))
    for r_ in range(0, 120, 6):                         # warm vignette
        d.rectangle((x0 + r_ // 3, y0 + r_ // 3, x1 - r_ // 3, y1 - r_ // 3), outline=(232 - r_, 190 - r_, 116 - r_ // 2))
    cx, cy = (x0 + x1) / 2, (y0 + y1) / 2; S = (x1 - x0) / 256
    d.rectangle((x0 + 20, y0 + 20, x1 - 20, y1 - 20), fill=(236, 210, 150))
    d.line((x0 + 24, cy + 40 * S, x1 - 24, cy + 40 * S), fill=(60, 44, 30), width=3)
    if kind == 'whale':
        d.chord((cx - 80 * S, cy - 10 * S, cx + 60 * S, cy + 70 * S), 180, 360, fill=(40, 34, 36)); d.polygon([(cx + 55 * S, cy + 30 * S), (cx + 95 * S, cy - 5 * S), (cx + 90 * S, cy + 35 * S)], fill=(40, 34, 36))
        for k in range(5): d.line((cx - 40 * S + k * 6, cy - 14 * S, cx - 50 * S + k * 12, cy - 50 * S), fill=(60, 60, 70), width=2)
    elif kind == 'ship':
        d.polygon([(cx - 70 * S, cy + 30 * S), (cx + 70 * S, cy + 30 * S), (cx + 50 * S, cy + 50 * S), (cx - 55 * S, cy + 50 * S)], fill=(40, 34, 36))
        for k, hgt in ((-30, 90), (10, 110), (45, 70)):
            d.line((cx + k * S, cy + 30 * S, cx + k * S, cy + (30 - hgt) * S), fill=(40, 34, 36), width=3)
            d.polygon([(cx + k * S + 2, cy + (34 - hgt) * S), (cx + (k + 30) * S, cy + (20 - hgt * 0.4) * S), (cx + k * S + 2, cy + (24) * S)], fill=(214, 200, 170), outline=(40, 34, 36))
    else:   # lighthouse + beam
        d.polygon([(cx - 18 * S, cy + 40 * S), (cx + 18 * S, cy + 40 * S), (cx + 10 * S, cy - 50 * S), (cx - 10 * S, cy - 50 * S)], fill=(40, 34, 36))
        d.rectangle((cx - 14 * S, cy - 66 * S, cx + 14 * S, cy - 50 * S), fill=(250, 236, 180), outline=(40, 34, 36), width=2)
        d.polygon([(cx + 14 * S, cy - 62 * S), (x1 - 22, cy - 100 * S), (x1 - 22, cy - 20 * S)], fill=(250, 232, 170))
    d.rectangle(box, outline=(30, 24, 20), width=8)
for i, k in enumerate(('whale', 'ship', 'lighthouse')): lantern(rect('lantern_%d' % i, i * 256, 400, 256, 256), k)
def backglass(box, title, sub):
    x0, y0, x1, y1 = box; d.rectangle(box, fill=(60, 26, 70))
    for k in range(14): d.line((x0, y0 + k * 18, x1, y0 + k * 18 + 40), fill=(80 + k * 3, 34, 92), width=6)
    d.ellipse(((x0 + x1) / 2 - 70, y0 + 96, (x0 + x1) / 2 + 70, y0 + 236), fill=(120, 196, 120), outline=(240, 220, 140), width=5)   # a jelly sweet
    d.ellipse(((x0 + x1) / 2 - 30, y0 + 120, (x0 + x1) / 2 + 30, y0 + 180), fill=(190, 240, 180))
    ctext((x0, y0, x1, y0 + 60), y0 + 34, 'PSY-CORP', FAT(52), (250, 226, 150)); ctext((x0, y0 + 50, x1, y0 + 100), y0 + 78, title, FAT(46), (255, 200, 230))
    ctext((x0, y1 - 30, x1, y1), y1 - 16, sub, F(22, 'Italic'), (250, 236, 200)); d.rectangle(box, outline=(240, 200, 110), width=6)
backglass(rect('backglass_0', 768, 400, 256, 256), 'JELLY JOY', 'mood candy for the whole family')
backglass(rect('backglass_1', 1024, 400, 256, 256), 'JELLY JOY', 'SMILE! IT IS GOOD FOR YOU')
b = rect('score', 1280, 400, 256, 72); d.rectangle(b, fill=(20, 12, 10))
for k, ch in enumerate('00350'):
    x = 1290 + k * 48; d.rounded_rectangle((x, 408, x + 42, 464), 6, fill=(44, 24, 16)); ctext((x, 404, x + 42, 468), 436, ch, F(54), (255, 150, 60))
b = rect('score_b', 1280, 472, 256, 72); d.rectangle(b, fill=(20, 12, 10))
for k, ch in enumerate('00120'):
    x = 1290 + k * 48; d.rounded_rectangle((x, 480, x + 42, 536), 6, fill=(44, 24, 16)); ctext((x, 476, x + 42, 540), 508, ch, F(54), (255, 150, 60))
b = rect('shell_reels', 1280, 544, 256, 112); d.rectangle(b, fill=(150, 30, 30))
for k in range(3):
    x = 1292 + k * 82; d.rectangle((x, 552, x + 72, 648), fill=(236, 226, 200), outline=(40, 30, 20), width=3)
    cx, cy = x + 36, 600; d.pieslice((cx - 26, cy - 22, cx + 26, cy + 30), 200, 340, fill=(214, 168, 70), outline=(110, 80, 30), width=2)
    for r_ in range(-3, 4): d.line((cx, cy + 22, cx + r_ * 7, cy - 18), fill=(150, 110, 40), width=2)
b = rect('orb_swirl', 1536, 400, 256, 256); d.rectangle(b, fill=(20, 10, 30))
for k in range(220):
    a = k * 0.18; r_ = 4 + k * 0.52; x = 1664 + r_ * math.cos(a); y = 528 + r_ * math.sin(a)
    d.ellipse((x - 5, y - 5, x + 5, y + 5), fill=(40 + k // 3, 20, 70 + k // 2))
b = rect('claw_neon_strip', 1792, 400, 256, 64); d.rectangle(b, fill=(30, 10, 30))
for k in range(8): d.ellipse((1800 + k * 31, 414, 1824 + k * 31, 450), fill=(250, 200, 120) if k % 2 else (240, 140, 220))
# ---- row 5 (y 656..1024): playfields, tickets, posters (on the baked Signs material)
def playfield(box, kind):
    x0, y0, x1, y1 = box; speckle(box, (70, 90, 110) if kind == 'pin' else (60, 84, 58), 6)
    d.rectangle((x0 + 6, y0 + 6, x1 - 6, y1 - 6), outline=(210, 190, 140), width=4)
    if kind == 'pin':
        for (cx, cy, r_) in ((0.3, 0.3, 26), (0.7, 0.3, 26), (0.5, 0.5, 30), (0.35, 0.68, 18), (0.65, 0.68, 18)):
            X, Y = x0 + (x1 - x0) * cx, y0 + (y1 - y0) * cy; d.ellipse((X - r_, Y - r_, X + r_, Y + r_), fill=(230, 120, 140), outline=(250, 236, 200), width=4)
        d.line((x0 + 30, y1 - 40, (x0 + x1) / 2 - 20, y1 - 16), fill=(240, 220, 160), width=8); d.line((x1 - 30, y1 - 40, (x0 + x1) / 2 + 20, y1 - 16), fill=(240, 220, 160), width=8)
        ctext((x0, y0 + 10, x1, y0 + 50), y0 + 28, 'JELLY JOY', FAT(30), (250, 226, 150))
    else:
        for row in range(7):
            for col in range(9):
                X = x0 + 24 + col * (x1 - x0 - 48) / 8 + (12 if row % 2 else 0); Y = y0 + 40 + row * (y1 - y0 - 70) / 6
                d.ellipse((X - 3, Y - 3, X + 3, Y + 3), fill=(220, 210, 180))
        for k, (cx, cy) in enumerate(((0.25, 0.35), (0.5, 0.25), (0.75, 0.35), (0.38, 0.6), (0.62, 0.6), (0.5, 0.82))):
            X, Y = x0 + (x1 - x0) * cx, y0 + (y1 - y0) * cy; d.ellipse((X - 16, Y - 16, X + 16, Y + 16), fill=(30, 30, 26), outline=(214, 170, 90), width=3)
            ctext((X - 16, Y - 30, X + 16, Y - 16), Y - 23, str((k + 1) * 10), F(16), (240, 220, 170))
playfield(rect('playfield_pin', 0, 656, 256, 368), 'pin')
playfield(rect('playfield_bag', 256, 656, 256, 368), 'bag')
b = rect('ticket', 512, 656, 128, 200); speckle(b, CREAM, 6, 30); d.rectangle((516, 660, 636, 852), outline=INK, width=2)
for k, t in enumerate(('THE', 'HIDDEN', 'COVE.', '', 'STEP WITH', 'COURAGE.')):
    ctext((512, 676 + k * 26, 640, 700 + k * 26), 688 + k * 26, t, F(24 if k < 3 else 18, 'Bold' if k < 3 else 'Italic'), INK)
b = rect('poster_says', 640, 656, 256, 368); speckle(b, CREAM, 8, 40); d.rectangle((648, 664, 888, 1016), outline=INK, width=4)
ctext((640, 676, 896, 736), 706, 'IT IS ALL', FELL(52), INK); ctext((640, 736, 896, 796), 766, 'GONNA', FELL(52), INK); ctext((640, 796, 896, 856), 826, 'CHANGE!', FELL(58), RED)
d.ellipse((720, 862, 816, 958), fill=(40, 22, 48), outline=INK, width=3); d.ellipse((744, 886, 792, 934), fill=(150, 80, 180))
ctext((640, 958, 896, 1010), 984, 'SALVOLTAR SAYS SO!', F(30), INK)
b = rect('poster_jelly', 896, 656, 256, 368); speckle(b, (210, 196, 170), 8, 40); d.rectangle((904, 664, 1144, 1016), outline=INK, width=4)
ctext((896, 680, 1152, 730), 704, 'PSY-CORP', FAT(50), RED); ctext((896, 730, 1152, 780), 754, 'PHARMACEUTICALS', F(28), INK)
d.ellipse((960, 790, 1088, 918), fill=(120, 170, 120), outline=INK, width=4); ctext((896, 930, 1152, 980), 952, 'JELLY JOY', FAT(48), INK)
ctext((896, 980, 1152, 1012), 994, 'mood candy  \u00b7  2 Groten', F(22, 'Italic'), INK)
b = rect('rules', 1152, 656, 256, 368); speckle(b, CREAM, 8, 40); d.rectangle((1160, 664, 1400, 1016), outline=INK, width=4)
ctext((1152, 676, 1408, 726), 700, 'HOUSE RULES', FELL(40), INK)
for k, t in enumerate(('No Gulls on the Machines', 'No Harpoons', 'Tokens Only', 'One Fortune per Visit', 'The Management sees all')):
    ctext((1152, 740 + k * 52, 1408, 780 + k * 52), 760 + k * 52, t, F(26, 'Italic'), INK)
b = rect('crane_prizes', 1408, 656, 384, 192); d.rectangle(b, fill=(40, 46, 52))
for k in range(9):
    x = 1424 + (k % 5) * 72 + (36 if k >= 5 else 0); y = 690 + (k // 5) * 70
    d.rounded_rectangle((x, y, x + 56, y + 30), 12, fill=(120, 150, 140), outline=(200, 220, 210), width=2); d.rectangle((x + 52, y + 10, x + 64, y + 20), fill=(150, 110, 70))
    d.line((x + 12, y + 22, x + 40, y + 22), fill=(60, 40, 30), width=2); d.line((x + 26, y + 6, x + 26, y + 22), fill=(60, 40, 30), width=2)
b = rect('bag_card', 1408, 848, 384, 176); speckle(b, (60, 46, 48), 6); d.rectangle((1414, 854, 1786, 1018), outline=GILT, width=4)
ctext((1408, 860, 1792, 930), 896, 'BAGATELLE', FAT(56), CREAM); ctext((1408, 930, 1792, 1010), 966, 'SIX BALLS  \u00b7  1 GROTEN', F(34), GILT)
b = rect('pinball_card', 1792, 656, 256, 176); speckle(b, (60, 46, 48), 6); d.rectangle((1798, 662, 2042, 826), outline=GILT, width=4)
ctext((1792, 664, 2048, 744), 704, 'PIN-BALL', FAT(54), CREAM); ctext((1792, 744, 2048, 820), 780, 'NEW! 1 GROTEN', F(32), GILT)
b = rect('lantern_card', 1792, 832, 256, 192); speckle(b, (60, 46, 48), 6); d.rectangle((1798, 838, 2042, 1018), outline=GILT, width=4)
ctext((1792, 846, 2048, 916), 880, 'MAGIC', FAT(50), CREAM); ctext((1792, 900, 2048, 960), 930, 'LANTERN', FAT(50), CREAM); ctext((1792, 960, 2048, 1010), 986, 'VIEWS OF THE HARBOUR', F(22, 'Italic'), GILT)
img = img.filter(ImageFilter.GaussianBlur(0.5))
img = ImageEnhance.Color(img).enhance(0.72)
# v2 (Watcher B6): the playfields read very dark under the glass -> lift them (gamma 0.6 + a little saturation), they now carry
# their own constant 'GI-lamp' vertex colour in the room GLB (INT_ARCADE_Playfields) instead of the dark enclosure bake
from PIL import ImageEnhance
for k_ in ('playfield_pin', 'playfield_bag'):
    u0_, v0_, u1_, v1_ = [int(round(c_ * (img.width if i_ % 2 == 0 else img.height))) for i_, c_ in enumerate(R[k_])] if max(R[k_]) <= 1.01 else R[k_]
    cr = img.crop((u0_, v0_, u1_, v1_)).convert('RGB'); cr = cr.point(lambda v: int(255 * (v / 255.0) ** 0.6)); cr = ImageEnhance.Color(cr).enhance(1.25)
    img.paste(cr, (u0_, v0_))
img.save(os.path.join(ROOT, 'glb', 'INT_ARCADE_atlas.png'))
json.dump(dict(size=[W, H], rects=R), open(os.path.join(HERE, 'int_arcade_atlas.json'), 'w'), indent=1)
print('atlas', len(R))
