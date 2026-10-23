# Procedural pen-hatch tile (CEC crosshatch style): R = 45deg strokes, G = -45deg cross, B = horizontal third layer.
# Hand-drawn feel: jittered spacing, wobble, varying weight, broken strokes. Seamless 512px. Pillow + numpy only.
import numpy as np
from PIL import Image
N = 512; rng = np.random.default_rng(1955)
y, x = np.mgrid[0:N, 0:N].astype(np.float32)
def layer(u_of, v_of, period=32):
    u = u_of(x, y); v = v_of(x, y)  # u across strokes, v along
    k = np.floor(u / period); f = u / period - k
    jit = (np.sin(k * 12.9898) * 43758.5453) % 1.0
    wob = 0.08 * np.sin(v * 2 * np.pi / N * 3 + k * 1.7) + 0.05 * np.sin(v * 2 * np.pi / N * 11 + k)
    w = 0.20 + 0.10 * ((np.sin(k * 78.233) * 12345.678) % 1.0)
    d = np.abs(f - 0.5 - (jit - 0.5) * 0.25 - wob)
    ink = np.clip(1.0 - (d - w * 0.5) / 0.04, 0, 1)
    gap = (np.sin(v * 2 * np.pi / N * (2 + (k % 3)) + k * 3.1) > -0.85).astype(np.float32)
    return ink * gap
P = N  # seamless: diagonals with integer wrap over N
r = layer(lambda x, y: (x + y) % P * 1.0, lambda x, y: (x - y) % P)
g = layer(lambda x, y: (x - y) % P * 1.0, lambda x, y: (x + y) % P)
b = layer(lambda x, y: y, lambda x, y: x, period=32)
img = np.stack([r, g, b], -1)
Image.fromarray((img * 255).astype(np.uint8)).save("hatch_tile.png")
