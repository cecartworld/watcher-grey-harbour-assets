"""Before/after sheets for the interior brightness pass (before left, after right, median/p75 luminance labelled)."""
import sys, os, json
from PIL import Image, ImageDraw, ImageFont
import numpy as np
G = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'glb')
F = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 18) if os.path.exists('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf') else ImageFont.load_default()
def lum(im):
    a = np.asarray(im.convert('RGB')).astype(np.float32) / 255.0
    l = 0.2126 * a[..., 0] + 0.7152 * a[..., 1] + 0.0722 * a[..., 2]
    return float(np.median(l)), float(np.percentile(l, 75))
def sheet(rows, out, title):
    W, H = 640, 360
    S = Image.new('RGB', (W * 2 + 30, (H + 10) * len(rows) + 50), (20, 20, 22)); d = ImageDraw.Draw(S)
    d.text((10, 12), title, fill=(235, 230, 215), font=F)
    stats = {}
    for i, (b, a, name) in enumerate(rows):
        for j, p in enumerate((b, a)):
            im = Image.open(p).convert('RGB'); m, p75 = lum(im)
            stats.setdefault(name, {})['before' if j == 0 else 'after'] = [round(m, 3), round(p75, 3)]
            t = im.resize((W, H), Image.LANCZOS); x = 10 + j * (W + 10); y = 45 + i * (H + 10); S.paste(t, (x, y))
            lab = f"{'BEFORE' if j == 0 else 'AFTER'}  {name}  median {m:.3f}  p75 {p75:.3f}"
            d.rectangle([x, y, x + 9 * len(lab) + 16, y + 26], fill=(0, 0, 0)); d.text((x + 6, y + 3), lab, fill=(255, 240, 200), font=F)
    S.save(out, quality=88); return stats
st = {}
st['INT_TAVERN'] = sheet([(f'{G}/compare/INT_TAVERN_preview{s}_v2_before.png', f'{G}/INT_TAVERN_preview{s}.png', 'preview' + s) for s in ('', '_b', '_c')],
                         f'{G}/compare/INT_TAVERN_before_after_v3.jpg', 'INT_TAVERN  v2 (left)  ->  v3 bright ink bake (right)   target: v6 street median 0.255 / p75 0.344')
st['INT_TIMES'] = sheet([(f'{G}/compare/INT_TIMES_preview{s}_v1_before.png', f'{G}/INT_TIMES_preview{s}.png', 'preview' + s) for s in ('', '_b', '_c', '_d', '_e')],
                        f'{G}/compare/INT_TIMES_before_after_v2.jpg', 'INT_TIMES  v1 (left)  ->  v2 bright ink bake (right)   target: v6 street median 0.255 / p75 0.344')
json.dump(st, open(f'{G}/compare/brightness_stats.json', 'w'), indent=1); print(json.dumps(st))
