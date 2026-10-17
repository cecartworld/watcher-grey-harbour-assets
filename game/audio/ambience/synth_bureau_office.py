#!/usr/bin/env python3
"""Bureau of Sand miniature office ambience — procedural DSP, CC0.
Tiny typewriter clacks, paper rustle, rubber-stamp thump, occasional phone ring.
Outputs WAVs next to this script; convert to OGG with ffmpeg.
"""
import numpy as np
import scipy.signal as ss
import scipy.io.wavfile as wf
from pathlib import Path

SR = 44100
RNG = np.random.default_rng(1840)
OUT = Path(__file__).resolve().parent


def bp(x, lo, hi, o=2):
    return ss.sosfilt(ss.butter(o, [lo, hi], "band", fs=SR, output="sos"), x)


def lp(x, f):
    return ss.sosfilt(ss.butter(2, f, "low", fs=SR, output="sos"), x)


def hp(x, f):
    return ss.sosfilt(ss.butter(2, f, "high", fs=SR, output="sos"), x)


def env_exp(n, atk=0.002, dec=0.08):
    t = np.arange(n) / SR
    a = np.minimum(t / max(atk, 1e-4), 1.0)
    return a * np.exp(-t / max(dec, 1e-4))


def tiny_reverb(x, t60=0.35, mix=0.22):
    n = max(int(SR * t60), 8)
    ir = RNG.standard_normal(n) * np.exp(-6.9 * np.arange(n) / n)
    ir = lp(ir, 4500)
    w = ss.fftconvolve(x, ir)[: len(x)]
    w /= np.max(np.abs(w)) + 1e-9
    x = x / (np.max(np.abs(x)) + 1e-9)
    return (1 - mix) * x + mix * w


def typewriter_clack(d=0.045):
    n = int(d * SR)
    t = np.arange(n) / SR
    # pitched-up click + tiny body thud (miniature)
    click = hp(RNG.standard_normal(n), 2500) * env_exp(n, 0.0008, 0.012)
    body = lp(np.sin(2 * np.pi * 980 * t + RNG.uniform(0, 6)) * env_exp(n, 0.001, 0.03), 2200)
    s = click * 0.7 + body * 0.45
    s = bp(s, 800, 7000)
    return tiny_reverb(s, 0.18, 0.15)


def paper_rustle(d=0.28):
    n = int(d * SR)
    t = np.arange(n) / SR
    noise = bp(RNG.standard_normal(n), 1200, 9000)
    # flutter AM
    am = 0.5 + 0.5 * np.sin(2 * np.pi * RNG.uniform(18, 40) * t)
    env = np.sin(np.pi * t / d) ** 0.7
    s = noise * am * env
    return tiny_reverb(lp(s, 8000), 0.25, 0.2)


def stamp_thump(d=0.16):
    n = int(d * SR)
    t = np.arange(n) / SR
    # soft rubber impact + short scrape
    thump = lp(np.sin(2 * np.pi * 140 * t) * env_exp(n, 0.002, 0.07), 600)
    slap = bp(RNG.standard_normal(n), 400, 2500) * env_exp(n, 0.001, 0.04)
    s = thump * 0.85 + slap * 0.35
    return tiny_reverb(s, 0.2, 0.12)


def phone_ring(d=1.1):
    n = int(d * SR)
    t = np.arange(n) / SR
    # tiny tinny double-ring (office phone, pitched up / thin)
    f1, f2 = 920.0, 1180.0
    tone = 0.55 * np.sin(2 * np.pi * f1 * t) + 0.45 * np.sin(2 * np.pi * f2 * t)
    # ring-ring pattern: on 0.18, off 0.08, on 0.18, off rest
    gate = np.zeros(n)
    for a, b in [(0.0, 0.18), (0.26, 0.44)]:
        i0, i1 = int(a * SR), min(int(b * SR), n)
        gate[i0:i1] = 1.0
    # soft AM warble
    tone *= gate * (0.85 + 0.15 * np.sin(2 * np.pi * 12 * t))
    tone = bp(tone, 700, 3200)
    tone *= np.exp(-t * 0.35)
    return tiny_reverb(tone, 0.4, 0.25)


def write_mono(name, x, peak_db=-18.0):
    x = np.asarray(x, dtype=np.float64)
    x = x / (np.max(np.abs(x)) + 1e-9) * (10 ** (peak_db / 20))
    # short fade ends
    fade = min(int(0.01 * SR), len(x) // 4)
    if fade > 0:
        x[:fade] *= np.linspace(0, 1, fade)
        x[-fade:] *= np.linspace(1, 0, fade)
    path = OUT / f"{name}.wav"
    wf.write(str(path), SR, x.astype(np.float32))
    print("wrote", path.name, f"{len(x)/SR:.2f}s")


def make_loop(seconds=14.0):
    """Quiet bed: room hush + sparse distant clacks, seamless loop."""
    n = int(seconds * SR)
    bed = lp(hp(RNG.standard_normal(n) * 0.08, 200), 1800)  # tiny room tone
    # occasional soft paper scrapes in the bed
    for _ in range(6):
        p = paper_rustle(RNG.uniform(0.15, 0.35)) * RNG.uniform(0.08, 0.18)
        i = int(RNG.uniform(0, seconds - 0.4) * SR)
        bed[i : i + len(p)] += p[: n - i]
    # faint metronomic typing clusters (crab clerks)
    for _ in range(14):
        start = int(RNG.uniform(0.2, seconds - 1.2) * SR)
        for k in range(int(RNG.integers(3, 9))):
            c = typewriter_clack(RNG.uniform(0.035, 0.055)) * RNG.uniform(0.12, 0.28)
            i = start + int(k * RNG.uniform(0.07, 0.14) * SR)
            if i + len(c) < n:
                bed[i : i + len(c)] += c
    bed = tiny_reverb(bed, 0.45, 0.28)
    bed = lp(hp(bed, 180), 5500)
    # seamless crossfade
    X = int(1.2 * SR)
    w = np.linspace(0, 1, X)
    out = bed[: n - X].copy()
    out[:X] = out[:X] * w + bed[n - X :] * (1 - w)
    return out


def main():
    write_mono("bureau_office_loop", make_loop(14.0), peak_db=-22)
    write_mono("bureau_typewriter", typewriter_clack(0.05), peak_db=-14)
    write_mono("bureau_paper", paper_rustle(0.32), peak_db=-16)
    write_mono("bureau_stamp", stamp_thump(0.18), peak_db=-12)
    write_mono("bureau_phone", phone_ring(1.15), peak_db=-15)
    print("done")


if __name__ == "__main__":
    main()
