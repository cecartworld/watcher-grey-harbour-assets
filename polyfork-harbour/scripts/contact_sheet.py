"""6-frame contact sheet (3 x 2) of the harbour walk, with frame / time labels.
Usage: contact_sheet.py [frames_dir_rel out_png_rel]   (defaults = v1: work/frames -> watcher-harbour-walk-contact-sheet.png)"""
from PIL import Image, ImageDraw, ImageFont
import os, sys
FD = sys.argv[1] if len(sys.argv) > 2 else 'work/frames'
OUTN = sys.argv[2] if len(sys.argv) > 2 else 'watcher-harbour-walk-contact-sheet.png'
root = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
FR = [1, 30, 60, 90, 120, 150]
W, H = 432, 768; PAD = 12; LAB = 34
sheet = Image.new('RGB', (3 * W + 4 * PAD, 2 * (H + LAB) + 3 * PAD), (14, 16, 20))
try: font = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 20)
except Exception: font = ImageFont.load_default()
d = ImageDraw.Draw(sheet)
for k, f in enumerate(FR):
    im = Image.open(os.path.join(root, FD + '/f_%04d.png' % f)).convert('RGB').resize((W, H), Image.LANCZOS)
    x = PAD + (k % 3) * (W + PAD); y = PAD + (k // 3) * (H + LAB + PAD)
    sheet.paste(im, (x, y + LAB))
    d.text((x + 4, y + 6), 'frame %d   %.2f s' % (f, (f - 1) / 24), fill=(200, 205, 215), font=font)
out = os.path.join(root, OUTN)
sheet.save(out); print('contact sheet', out, sheet.size)
