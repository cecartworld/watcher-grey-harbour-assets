"""Greyscale 'ashen' copies of the Watcher's skin + brow textures (v2). Luminance only, broad tone lifted and
compressed toward pale grey, fine detail (stubble, pores, creases) boosted so features stay readable."""
from PIL import Image, ImageFilter
import numpy as np, os
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'); SRC = os.path.join(ROOT, '../3d-mpfb/work/tex')
a = np.asarray(Image.open(os.path.join(SRC, 'watcher_skin.png')).convert('RGBA')).astype(np.float32) / 255
L = 0.2126 * a[..., 0] + 0.7152 * a[..., 1] + 0.0722 * a[..., 2]
B = np.asarray(Image.fromarray((L * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(12))).astype(np.float32) / 255
out = np.clip(0.21 + 0.78 * B + 1.5 * (L - B), 0, 1)
print('mean luminance %.3f -> %.3f' % (L.mean(), out.mean()))
o = (np.dstack([out, out, out, a[..., 3]]) * 255 + 0.5).astype(np.uint8)
Image.fromarray(o, 'RGBA').save(os.path.join(ROOT, 'textures/watcher_skin_ashen.png'), optimize=True)
b = np.asarray(Image.open(os.path.join(SRC, 'watcher_brows.png')).convert('RGBA')).astype(np.float32)
l = 0.2126 * b[..., 0] + 0.7152 * b[..., 1] + 0.0722 * b[..., 2]
Image.fromarray(np.dstack([l, l, l, b[..., 3]]).astype(np.uint8), 'RGBA').save(os.path.join(ROOT, 'textures/watcher_brows_grey.png'))
