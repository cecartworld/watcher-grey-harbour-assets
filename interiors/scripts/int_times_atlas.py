"""INT_TIMES sign / print atlas (2048 x 1024): every lettered or printed face of the Grey Harbour Times office, one texture, one material.
v6 ink look from the start: black ink on muted paper, muted paint, no saturated colour. Crimson Text (OFL).
Writes glb/INT_TIMES_atlas.png + scripts/int_times_atlas.json (UV rects 0..1, origin top-left)."""
import json, os, random, math
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageEnhance
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.dirname(HERE)
FD = '/usr/share/fonts/truetype/sand-box/google/Crimson Text/'
def F(sz, w='Bold'): return ImageFont.truetype(FD + 'CrimsonText-%s.ttf' % w, sz)
W, H = 2048, 1024
img = Image.new('RGB', (W, H), (34, 30, 32)); d = ImageDraw.Draw(img)
random.seed(5)
R = {}
PAPER = (214, 208, 192); INK = (22, 20, 22); GREYL = (120, 116, 112)
def rect(name, x, y, w, h): R[name] = [x / W, y / H, (x + w) / W, (y + h) / H]; return (x, y, x + w, y + h)
def fit(txt, font, maxw):
    tw = d.textlength(txt, font=font)
    if tw > maxw: font = ImageFont.truetype(font.path, max(8, int(font.size * maxw / tw)))
    return font
def ctext(box, y, txt, font, fill):
    x0, _, x1, _ = box; font = fit(txt, font, (x1 - x0) * 0.92); tw = d.textlength(txt, font=font)
    d.text(((x0 + x1 - tw) / 2, y), txt, font=font, fill=fill); return font
def wrap_lines(txt, font, maxw):
    words = txt.split(); lines = []; cur = ''
    for w_ in words:
        t = (cur + ' ' + w_).strip()
        if d.textlength(t, font=font) <= maxw or not cur: cur = t
        else: lines.append(cur); cur = w_
    lines.append(cur); return lines
def speckle(box, base, amp=10, n_div=50):
    x0, y0, x1, y1 = box; d.rectangle(box, fill=base)
    for i in range(int((x1 - x0) * (y1 - y0) / n_div)):
        x = random.randint(x0, x1 - 1); y = random.randint(y0, y1 - 1); k = random.randint(-amp, amp)
        d.point((x, y), fill=tuple(max(0, min(255, v + k)) for v in base))
def columns(x0, y0, x1, y1, ncol=3, lh=7, gap=10, img_box=None):
    """grey 'text' lines in columns (unreadable body copy), an optional engraving box"""
    cw = (x1 - x0 - gap * (ncol - 1)) / ncol
    for c in range(ncol):
        cx = x0 + c * (cw + gap); y = y0
        while y + 3 < y1:
            if img_box and img_box[0] - 4 < cx + cw and cx < img_box[2] + 4 and img_box[1] - 4 < y < img_box[3] + 4: y += lh; continue
            ln = cw * (0.55 + 0.45 * random.random()) if random.random() < 0.15 else cw
            d.line((cx, y, cx + ln, y), fill=GREYL, width=2); y += lh
        if c < ncol - 1: d.line((cx + cw + gap / 2, y0, cx + cw + gap / 2, y1), fill=(150, 146, 140), width=1)
def engraving(box):
    """a small hatched 'woodcut' picture: horizon, sea, a hump (whale / boat / crowd)"""
    x0, y0, x1, y1 = box; d.rectangle(box, fill=(196, 190, 176), outline=INK, width=2)
    hy = y0 + (y1 - y0) * 0.55
    for yy in range(int(hy), int(y1), 4): d.line((x0 + 2, yy, x1 - 2, yy), fill=(70, 68, 70), width=1)
    for xx in range(int(x0), int(x1), 7): d.line((xx, y0 + 2, xx + (y1 - y0) * 0.3, hy), fill=(160, 154, 146), width=1)
    cx = (x0 + x1) / 2 + random.uniform(-0.2, 0.2) * (x1 - x0); r = (x1 - x0) * 0.22
    d.chord((cx - r, hy - r * 0.6, cx + r, hy + r * 0.6), 180, 360, fill=(40, 38, 40))
def page(box, headline, sub=None, small=False, today=False):
    x0, y0, x1, y1 = box; w = x1 - x0; h = y1 - y0
    speckle(box, PAPER, 8, 40)
    m = int(w * 0.05)
    ctext((x0 + m, 0, x1 - m, 0), y0 + int(h * 0.02), 'GREY HARBOUR TIMES', F(int(h * 0.085)), INK)
    yb = y0 + int(h * 0.125)
    d.line((x0 + m, yb, x1 - m, yb), fill=INK, width=2)
    df = F(max(9, int(h * 0.026)), 'Italic')
    d.text((x0 + m, yb + 2), 'Price 1 Groten', font=df, fill=INK)
    t = 'Grey Harbour' ; tw = d.textlength(t, font=df); d.text((x1 - m - tw, yb + 2), t, font=df, fill=INK)
    yb2 = yb + int(h * 0.04); d.line((x0 + m, yb2, x1 - m, yb2), fill=INK, width=1)
    hf = F(int(h * (0.07 if not today else 0.085)))
    lines = wrap_lines(headline, hf, w - 2 * m)
    if len(lines) > 3:
        hf = F(int(h * 0.055)); lines = wrap_lines(headline, hf, w - 2 * m)
    y = yb2 + int(h * 0.02)
    for ln in lines:
        f_ = fit(ln, hf, w - 2 * m); tw = d.textlength(ln, font=f_); d.text(((x0 + x1 - tw) / 2, y), ln, font=f_, fill=INK); y += int(hf.size * 1.05)
    if sub:
        sf = F(int(h * 0.032), 'Italic'); f_ = fit(sub, sf, w - 2 * m); tw = d.textlength(sub, font=f_); d.text(((x0 + x1 - tw) / 2, y + 2), sub, font=f_, fill=INK); y += int(sf.size * 1.4)
    d.line((x0 + m, y + 2, x1 - m, y + 2), fill=INK, width=1)
    ib = (x0 + m, y + 8, x0 + m + int((w - 2 * m) * 0.6), y + 8 + int(h * 0.26))
    engraving(ib)
    columns(x0 + m, y + 8, x1 - m, y1 - m, 3, 6 if not small else 5, 8, ib)
    d.rectangle(box, outline=(150, 144, 132), width=1)
# 1. seven framed front pages (wall), 240 x 320 each, row 0
HEAD = [('SALVOLTAR FAN CLUB QUEUE REACHES THE PIER', 'Fortunes for Groten', 'Ep94'),
        ('"IT IS ALL GONNA CHANGE" SAYS SALVOLTAR', 'Salvoltar says so!', 'Ep18'),
        ('PSY-CORP SPONSORS FROG RAIN FORECAST', None, 'Ep115'),
        ('JELLY JOY BLIMP DROPS CANDY ON THE HARBOUR', 'PSY-CORP mood candy', 'Ep121'),
        ('PSY-CORP SCIENTISTS THROWN FROM TAVERN', None, 'Ep154'),
        ('MEAT CLOWN CONVENTION COMES TO TOWN', 'Angel Wings 10 Groten', 'Ep64'),
        ('ATLANTEANS SEARCH MARKET FOR SELKIE', '"They won\'t find you."', 'Ep137')]
for i, (hd, sb, ep) in enumerate(HEAD):
    page(rect('front_%d' % i, i * 240 + 4, 4, 232, 312), hd, sb, small=True)
# 2. today's issue, open on the reading stand (two-page spread) 600 x 400
b = rect('today', 0, 330, 600, 400)
page((0, 330, 300, 730), 'WHALE SEEN OFF THE PIER', None, today=True)
page((300, 330, 600, 730), 'BUREAU OF SAND RAISES FEES', None)
d.line((300, 330, 300, 730), fill=(110, 104, 98), width=3)
# 3. masthead board over the counter: GREY HARBOUR TIMES, painted board (muted dark green-grey, cream letters)
b = rect('masthead', 610, 330, 1020, 150); speckle(b, (46, 54, 50), 6, 60); d.rectangle(b, outline=(150, 140, 110), width=8)
ctext(b, 342, 'GREY HARBOUR TIMES', F(110), (206, 198, 172))
# 4. ENQUIRIES card over the counter flap
b = rect('enquiries', 610, 490, 500, 150); speckle(b, (200, 194, 178), 8); d.rectangle(b, outline=(60, 54, 56), width=6)
ctext(b, 498, 'ENQUIRIES', F(80), INK); ctext(b, 586, "Today's paper 1 Groten", F(40, 'Italic'), INK)
# 5. STAFF chain plate, EDITOR plate, LINOTYPE plate, BACK ISSUES labels
b = rect('staff', 1120, 490, 250, 90); speckle(b, (200, 194, 178), 8); d.rectangle(b, outline=INK, width=4); ctext(b, 498, 'STAFF', F(64), INK)
b = rect('editor', 1380, 490, 250, 90); speckle(b, (150, 128, 74), 6); d.rectangle(b, outline=(60, 50, 30), width=4); ctext(b, 500, 'EDITOR', F(60), (30, 24, 16))
b = rect('linotype', 1120, 590, 250, 50); d.rectangle(b, fill=(40, 40, 44)); ctext(b, 592, 'LINOTYPE', F(40), (176, 160, 110))
b = rect('backissues', 1380, 590, 250, 50); speckle(b, (196, 190, 172), 6); d.rectangle(b, outline=INK, width=2); ctext(b, 594, 'BACK ISSUES', F(36), INK)
# 6. PSY-CORP classified poster (eye logo), muted
b = rect('psycorp', 1640, 330, 260, 340); speckle(b, (206, 200, 186), 8); d.rectangle(b, outline=INK, width=5)
ctext(b, 344, 'PSY-CORP', F(66), INK); ctext(b, 414, 'PHARMACEUTICALS', F(30), INK)
cx, cy = 1770, 520; d.ellipse((cx - 70, cy - 38, cx + 70, cy + 38), outline=INK, width=6); d.ellipse((cx - 26, cy - 26, cx + 26, cy + 26), fill=INK); d.ellipse((cx - 8, cy - 14, cx + 4, cy - 2), fill=(206, 200, 186))
ctext(b, 580, 'JELLY JOY', F(52), INK); ctext(b, 634, 'mood candy', F(28, 'Italic'), INK)
# 7. generic printed sheet (drying rack, press bed, back-issue rack, fly-board) 300 x 400
page(rect('sheet', 1910, 330, 134, 180), 'GREY HARBOUR TIMES', None, small=True)
b = rect('sheet2', 1910, 520, 134, 150); speckle(b, PAPER, 8, 40); columns(1916, 526, 2038, 664, 2, 6, 6)
# 8. bundle top (masthead of a folded paper, string across) 260 x 170
b = rect('bundle', 0, 740, 260, 170); speckle(b, PAPER, 8, 40); ctext(b, 750, 'GREY HARBOUR TIMES', F(30), INK); columns(10, 800, 250, 900, 3, 6, 6)
d.line((130, 740, 130, 910), fill=(120, 100, 70), width=6); d.line((0, 825, 260, 825), fill=(120, 100, 70), width=6)
# 9. typewriter sheet: the Watcher's one line
b = rect('typesheet', 270, 740, 170, 220); speckle(b, (220, 216, 204), 6, 40)
tf = ImageFont.truetype(FD + 'CrimsonText-Regular.ttf', 22) if os.path.exists(FD + 'CrimsonText-Regular.ttf') else F(22, 'Italic')
d.text((284, 760), 'I am the news.', font=tf, fill=INK)
for k in range(6): d.line((284, 800 + k * 18, 284 + random.randint(60, 140), 800 + k * 18), fill=(160, 156, 150), width=2)
# 10. ticker tape + rumour
b = rect('ticker', 450, 740, 600, 44); speckle(b, (210, 204, 186), 6); d.text((460, 746), 'SALVOLTAR SAYS SO!  ...  WHALE SEEN OFF THE PIER  ...', font=F(26, 'Italic'), fill=INK)
# 11. type case top: compartments
b = rect('typecase', 450, 794, 400, 220); d.rectangle(b, fill=(58, 46, 50))
for i in range(12):
    for j in range(6):
        x = 456 + i * 32.5; y = 800 + j * 35
        d.rectangle((x, y, x + 28, y + 30), fill=(30, 26, 28), outline=(96, 80, 82))
        for k in range(5): d.point((x + random.randint(3, 25), y + random.randint(3, 27)), fill=(150, 150, 156))
# 12. wall clock face
b = rect('clock', 860, 794, 200, 200); d.rectangle(b, fill=(34, 30, 32)); d.ellipse((866, 800, 1054, 988), fill=(210, 204, 188), outline=INK, width=6)
for k in range(12):
    a = k * math.pi / 6; d.line((960 + 80 * math.sin(a), 894 - 80 * math.cos(a), 960 + 90 * math.sin(a), 894 - 90 * math.cos(a)), fill=INK, width=4)
d.line((960, 894, 960 + 45, 894 - 30), fill=INK, width=6); d.line((960, 894, 960 - 10, 894 - 72), fill=INK, width=4)
# 13. morgue cabinet drawer fronts with card holders
b = rect('drawers', 1070, 660, 500, 350); d.rectangle(b, fill=(58, 46, 50))
for i in range(5):
    for j in range(5):
        x = 1076 + i * 99; y = 666 + j * 68
        d.rectangle((x, y, x + 92, y + 62), fill=(74, 60, 64), outline=(30, 24, 26), width=2)
        d.rectangle((x + 30, y + 10, x + 62, y + 24), fill=(196, 190, 172), outline=(120, 110, 80))
        d.text((x + 32, y + 10), 'No.%d' % (i * 5 + j + 1), font=F(11), fill=INK)
        d.ellipse((x + 40, y + 36, x + 52, y + 48), fill=(120, 106, 70))
# 14. rack papers (hung on rods: folded, masthead edge)
b = rect('rackpaper', 1580, 680, 460, 330); speckle(b, PAPER, 8, 40)
for k in range(5):
    y = 690 + k * 64; ctext((1590, 0, 2030, 0), y, 'GREY HARBOUR TIMES', F(30), INK); columns(1590, y + 34, 2030, y + 58, 4, 5, 6)
img = img.filter(ImageFilter.GaussianBlur(0.5))
img = ImageEnhance.Color(img).enhance(0.6)
img.save(os.path.join(ROOT, 'glb', 'INT_TIMES_atlas.png'))
json.dump(dict(size=[W, H], rects=R, headlines=[dict(text=h, sub=s, source=e) for h, s, e in HEAD]), open(os.path.join(HERE, 'int_times_atlas.json'), 'w'), indent=1)
print('atlas', len(R))
