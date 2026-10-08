"""compact review sheet: walk side + walk front rows, then the side row of every other clip.  python3 sum_sheet.py <cc.png.json> <out.png>"""
import json, sys
from PIL import Image, ImageDraw
d = json.load(open(sys.argv[1])); N = d['nfr']; rows = []
for nm, row in d['tiles']:
    if nm.endswith('_Walk'): rows += [(nm + ' side', row[:N]), (nm + ' front', row[N:2 * N])]
    else: rows.append((nm, row[:N]))
sh = Image.new('RGB', (200 * N, 300 * len(rows)), (40, 40, 40)); dr = ImageDraw.Draw(sh)
for i, (nm, row) in enumerate(rows):
    for k, p in enumerate(row): sh.paste(Image.open(p).convert('RGB'), (k * 200, i * 300))
    dr.text((5, i * 300 + 5), nm, fill=(255, 255, 0))
sh = sh.resize((sh.width * 4 // 7, sh.height * 4 // 7)); sh.save(sys.argv[2]); print(sys.argv[2], sh.size)
