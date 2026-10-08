"""stitch the tiles listed by check_clips.py: python3 stitch_sheet.py <out.png.json>"""
import json, sys
from PIL import Image, ImageDraw
d = json.load(open(sys.argv[1])); NFR = d['nfr']; tiles = d['tiles']
W, Hh = 200 * NFR, 600
sheet = Image.new('RGB', (W, Hh * len(tiles)), (40, 40, 40)); dr = ImageDraw.Draw(sheet)
for i, (nm, row) in enumerate(tiles):
    for k, p in enumerate(row):
        sheet.paste(Image.open(p).convert('RGB'), ((k % NFR) * 200, i * Hh + (k // NFR) * 300))
    dr.text((5, i * Hh + 5), nm, fill=(255, 255, 0))
sheet.save(d['out']); print('SHEET', d['out'], sheet.size)
