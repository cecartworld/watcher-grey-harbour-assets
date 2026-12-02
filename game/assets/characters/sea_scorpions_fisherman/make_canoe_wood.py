#!/usr/bin/env python3
"""Tileable weathered-wood maps for the Sea Scorpions canoe.

Murky grey-brown driftwood: long grain, plank seams, pale salt streaks.
No orange. 1024 px, seamless. Run from anywhere:

    python3 make_canoe_wood.py
"""
from pathlib import Path

import numpy as np
from PIL import Image

SIZE = 1024
PLANKS = 8
SEED = 20261202
OUT = Path(__file__).resolve().parent


def tile_noise(rng: np.random.Generator, cells_y: int, cells_x: int, height: int, width: int) -> np.ndarray:
    grid = rng.random((cells_y + 1, cells_x + 1)).astype(np.float32)
    grid[-1, :] = grid[0, :]
    grid[:, -1] = grid[:, 0]
    ys = np.linspace(0, cells_y, height, endpoint=False)
    xs = np.linspace(0, cells_x, width, endpoint=False)
    y0 = np.floor(ys).astype(np.int32)
    x0 = np.floor(xs).astype(np.int32)
    fy = (ys - y0)[:, None]
    fx = (xs - x0)[None, :]
    y1 = (y0 + 1) % cells_y
    x1 = (x0 + 1) % cells_x
    n00 = grid[y0[:, None], x0[None, :]]
    n10 = grid[y0[:, None], x1[None, :]]
    n01 = grid[y1[:, None], x0[None, :]]
    n11 = grid[y1[:, None], x1[None, :]]
    sx = fx * fx * (3.0 - 2.0 * fx)
    sy = fy * fy * (3.0 - 2.0 * fy)
    return n00 * (1 - sx) * (1 - sy) + n10 * sx * (1 - sy) + n01 * (1 - sx) * sy + n11 * sx * sy


def fbm(rng: np.random.Generator, height: int, width: int) -> np.ndarray:
    acc = np.zeros((height, width), np.float32)
    weight = 0.0
    amp = 1.0
    for cells in (4, 8, 16, 32, 64):
        acc += amp * tile_noise(rng, cells, cells * 2, height, width)
        weight += amp
        amp *= 0.5
    return acc / weight


def main() -> None:
    rng = np.random.default_rng(SEED)
    h = w = SIZE
    grain = fbm(rng, h, w)
    # Stretch a second octave along the plank so the grain reads as long fibres.
    fine = tile_noise(rng, 48, 8, h, w)
    v = np.linspace(0.0, 1.0, h, endpoint=False)[:, None]
    plank = (v * PLANKS) % 1.0
    seam = np.clip((0.045 - np.minimum(plank, 1.0 - plank)) / 0.045, 0.0, 1.0)
    seam = seam * seam
    salt = np.clip(tile_noise(rng, 6, 3, h, w) - 0.62, 0.0, 1.0) * 2.2
    scuff = np.clip(tile_noise(rng, 12, 10, h, w) - 0.55, 0.0, 1.0)

    # Driftwood grey-brown, a little blue in the grain, never a warm orange.
    base = np.array([0.45, 0.43, 0.40], np.float32)
    dark = np.array([0.30, 0.29, 0.28], np.float32)
    seam_c = np.array([0.22, 0.22, 0.23], np.float32)
    salt_c = np.array([0.62, 0.61, 0.58], np.float32)
    fibre = (0.55 * grain + 0.45 * fine)[..., None]
    rgb = base * (0.78 + 0.28 * fibre) 
    rgb = rgb * (1.0 - 0.55 * seam[..., None]) + seam_c * (0.55 * seam[..., None])
    rgb = rgb * (1.0 - 0.22 * scuff[..., None]) + dark * (0.22 * scuff[..., None])
    rgb = rgb * (1.0 - np.clip(salt, 0, 1)[..., None]) + salt_c * np.clip(salt, 0, 1)[..., None]
    rgb = np.clip(rgb, 0.0, 1.0)
    Image.fromarray((rgb * 255.0).astype(np.uint8), "RGB").save(OUT / "canoe_wood_albedo.png")

    rough = 0.86 + 0.10 * (1.0 - grain) - 0.08 * salt + 0.06 * seam
    rough = np.clip(rough, 0.72, 1.0)
    Image.fromarray((rough * 255.0).astype(np.uint8), "L").save(OUT / "canoe_wood_roughness.png")
    print("wrote", OUT / "canoe_wood_albedo.png", OUT / "canoe_wood_roughness.png")


if __name__ == "__main__":
    main()
