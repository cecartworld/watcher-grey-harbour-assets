"""reference-vs-v6 comparison sheets (PIL). Reference panels are scaled to 540 px high; v6 renders are 960x540."""
import os
from PIL import Image, ImageDraw
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
F = lambda *p: os.path.join(R, *p)
def panel(path, label, h=540):
    im = Image.open(path).convert('RGB'); im = im.resize((round(im.width * h / im.height), h), Image.LANCZOS)
    d = ImageDraw.Draw(im); d.rectangle((0, 0, im.width, 18), fill=(0, 0, 0)); d.text((4, 3), label, fill=(255, 255, 255)); return im
def sheet(name, items):
    ps = [panel(p, l) for p, l in items]
    S = Image.new('RGB', (sum(p.width for p in ps) + 8 * (len(ps) - 1), 540), (255, 255, 255)); x = 0
    for p in ps: S.paste(p, (x, 0)); x += p.width + 8
    S.save(F('compare', name), quality=90); print(name, S.size)
ref = lambda c, f: F('reference', 'frames', c, f)
sheet('compare-street.jpg', [(F('reference', 'drive', 'Arcade_front.jpeg'), 'REF Arcade_front.jpeg (Drive)'), (F('preview-v6-street.png'), 'v6 PreviewCam_Street'),
                             (F('preview-v6-tavern.png'), 'v6 tavern: period timber canopy')])
sheet('compare-pier.jpg', [(ref('The_Dock_Feels', 'f03.jpg'), 'REF The_Dock_Feels 3.0 s'), (ref('Ebb_and_Flow', 'f03.jpg'), 'REF Ebb_and_Flow 3.0 s (gull on post)'),
                           (F('preview-v6-gulls-pier.png'), 'v6 pier deck: gulls on posts, one pecking a fish bit'), (F('preview-v6-water.png'), 'v6 PreviewCam_Water')])
sheet('compare-beach.jpg', [(ref('That_Little_Fortress', 'f01.jpg'), 'REF That_Little_Fortress 0 s'), (ref('Empty-Oar', 'f05.jpg'), 'REF Empty-Oar (ink wash)'),
                            (F('preview-v6-beach.png'), 'v6 PreviewCam_BeachBooth')])
sheet('compare-townsfolk.jpg', [(ref('Feathered_Pilgrim', 'f02.jpg'), 'REF Feathered_Pilgrim 1.5 s'), (F('reference', 'drive', 'Watcher_walks.jpeg'), 'REF Watcher_walks.jpeg'),
                                (F('preview-v6-townsfolk.png'), 'v6 PreviewCam_V5Chat (townsfolk blend)')])
sheet('compare-sea-whale.jpg', [(ref('Salt_and_Wind', 'f03.jpg'), 'REF Salt_and_Wind 3.0 s'), (F('preview-v6-whale.png'), 'v6 distant whale blowing + fluking (render-only staging)'),
                                (F('preview-v6-gulls-flying.png'), 'v6 gulls flying')])
sheet('compare-v5-vs-v6.jpg', [(F('..', 'world-expansion-v5-townsfolk', 'preview-v5-chat.png'), 'v5 PreviewCam_V5Chat'), (F('preview-v6-townsfolk.png'), 'v6 same camera')])
