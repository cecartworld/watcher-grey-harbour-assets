"""Brightness calibration helper (test only): reads raw linear renders (render_interior_v6.py with RAW=1 = what an unshaded
Godot material outputs) and emulates the godot-pier display chain: x bake_gain x tonemap_exposure 1.05 -> Godot 4 Filmic
(white 1.0) -> sRGB -> ink_post grade (desaturate 0.35, tint 0.93/0.97/1.04). Hatching / ink lines / vignette are ignored.
blender -b -P game_emulate.py -- <exr> [<exr> ...]   prints luminance percentiles for gains 1.0 / 1.6 / ..."""
import bpy, sys, numpy as np, json
def filmic(x, w=1.0):
    A, B, C, D, E, F = 0.22 * 4, 0.30 * 2, 0.10, 0.20, 0.01, 0.30
    f = lambda c: ((c * (A * c + C * B) + D * E) / (c * (A * c + B) + D * F)) - E / F
    return f(x) / f(w)
def srgb(x):
    x = np.clip(x, 0, 1); return np.where(x <= 0.0031308, 12.92 * x, 1.055 * np.power(x, 1 / 2.4) - 0.055)
out = {}
for p in sys.argv[sys.argv.index('--') + 1:]:
    im = bpy.data.images.load(p); a = np.array(im.pixels[:], dtype=np.float32).reshape(-1, 4)[:, :3]
    res = {}
    lin_l = a @ np.array([0.2126, 0.7152, 0.0722]); res['raw_lin'] = [round(float(np.percentile(lin_l, q)), 4) for q in (25, 50, 75, 90)]
    for gain in (1.0, 1.6, 2.5, 3.0, 4.0):
        c = srgb(filmic(a * gain * 1.05)); l = c @ np.array([0.2126, 0.7152, 0.0722])
        c = c * (1 - 0.35) + l[:, None] * 0.35; c = c * np.array([0.93, 0.97, 1.04]); l = c @ np.array([0.2126, 0.7152, 0.0722])
        res['game_x%.1f' % gain] = [round(float(np.percentile(l, q)), 3) for q in (25, 50, 75, 90)]
    out[p] = res; print('EMU', p, json.dumps(res))
