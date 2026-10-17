#!/usr/bin/env python3
"""Booth helpline / pier booth / lookout SFX — procedural DSP, CC0."""
import numpy as np, scipy.signal as ss, scipy.io.wavfile as wf
from pathlib import Path

SR = 44100
RNG = np.random.default_rng(1901)
OUT = Path(__file__).resolve().parent

def bp(x, lo, hi, o=2):
    return ss.sosfilt(ss.butter(o, [lo, hi], "band", fs=SR, output="sos"), x)
def lp(x, f): return ss.sosfilt(ss.butter(2, f, "low", fs=SR, output="sos"), x)
def hp(x, f): return ss.sosfilt(ss.butter(2, f, "high", fs=SR, output="sos"), x)
def env(n, atk=0.005, dec=0.2):
    t = np.arange(n)/SR
    return np.minimum(t/max(atk,1e-4), 1.0) * np.exp(-t/max(dec,1e-4))

def write(name, x, peak_db=-16.0, loop_xfade=0.0):
    x = np.asarray(x, dtype=np.float64)
    if loop_xfade > 0:
        X = int(loop_xfade*SR); w = np.linspace(0,1,X)
        out = x[:len(x)-X].copy(); out[:X] = out[:X]*w + x[-X:]*(1-w); x = out
    x = x/(np.max(np.abs(x))+1e-9) * 10**(peak_db/20)
    fade = min(int(0.008*SR), len(x)//8)
    if fade>0 and loop_xfade<=0:
        x[:fade]*=np.linspace(0,1,fade); x[-fade:]*=np.linspace(1,0,fade)
    wf.write(str(OUT/f"{name}.wav"), SR, x.astype(np.float32))
    print("wrote", name, f"{len(x)/SR:.2f}s")

def phone_bell_loop(sec=2.4):
    """Old exchange bell: ding-ding ... pause, seamless loop."""
    n = int(sec*SR); t = np.arange(n)/SR
    out = np.zeros(n)
    # two strikes of a metallic bell (formant-ish partials)
    def strike(t0, f0=920.0):
        i0 = int(t0*SR); d = 0.55; nn = int(d*SR); tt = np.arange(nn)/SR
        s = sum(np.sin(2*np.pi*f0*h*tt)*np.exp(-tt*(3.5+h*1.2))/h**0.7 for h in range(1,8))
        s += 0.15*bp(RNG.standard_normal(nn), 2000, 6000)*np.exp(-tt*12)
        s = lp(s, 4500)*env(nn, 0.001, 0.35)
        out[i0:i0+nn] += s[:n-i0]
    # ring-ring pattern within 2.4s period (matches booth flash ~)
    strike(0.05, 880); strike(0.32, 910)
    # quiet gap to 2.4
    out = lp(out, 5000)
    return out

def door_open():
    n = int(0.55*SR); t = np.arange(n)/SR
    # wood scrape + hinge squeak + latch release
    scrape = bp(RNG.standard_normal(n), 200, 1800)*env(n, 0.02, 0.35)
    squeak = np.sin(2*np.pi*(180+40*t)*t)*env(n, 0.05, 0.4)*0.4
    latch = bp(RNG.standard_normal(int(0.08*SR)), 800, 4000)*env(int(0.08*SR), 0.001, 0.05)
    s = scrape*0.7 + squeak; s[:len(latch)] += latch*0.9
    return lp(s, 6000)

def door_close():
    n = int(0.45*SR); t = np.arange(n)/SR
    whoosh = bp(RNG.standard_normal(n), 150, 1200)*env(n, 0.01, 0.25)
    slam = lp(np.sin(2*np.pi*90*t)*env(n, 0.002, 0.08), 400)
    latch = bp(RNG.standard_normal(int(0.06*SR)), 1000, 5000)*env(int(0.06*SR), 0.001, 0.04)
    s = whoosh*0.5 + slam*0.8; s[-len(latch):] += latch*1.1
    return s

def stair_creak(seed):
    rng = np.random.default_rng(1901+seed)
    d = rng.uniform(0.18, 0.35); n = int(d*SR); t = np.arange(n)/SR
    f0 = rng.uniform(120, 220)
    s = np.sin(2*np.pi*(f0+rng.uniform(20,60)*t)*t)
    s += 0.5*np.sin(2*np.pi*(f0*1.7)*t)
    s *= env(n, 0.01, d*0.55)
    s += bp(rng.standard_normal(n), 300, 2500)*env(n, 0.005, 0.12)*0.35
    return lp(s, 3500)

def gate_chain():
    n = int(1.1*SR); t = np.arange(n)/SR
    s = np.zeros(n)
    for k in range(7):
        i = int((0.05+k*0.09)*SR); nn = int(0.12*SR); tt = np.arange(nn)/SR
        clink = bp(RNG.standard_normal(nn), 1500, 7000)*env(nn, 0.001, 0.06)
        clink += np.sin(2*np.pi*RNG.uniform(800,1600)*tt)*env(nn, 0.001, 0.05)*0.4
        s[i:i+nn] += clink[:n-i]*(1.0-k*0.08)
    # final pile dump
    dump = lp(RNG.standard_normal(int(0.25*SR)), 800)*env(int(0.25*SR), 0.01, 0.15)
    s[-len(dump):] += dump*0.7
    return s

def handset_pickup():
    n = int(0.22*SR)
    click = bp(RNG.standard_normal(int(0.04*SR)), 1000, 5000)*env(int(0.04*SR), 0.0005, 0.02)
    plastic = lp(RNG.standard_normal(n), 2000)*env(n, 0.01, 0.1)*0.4
    s = plastic; s[:len(click)] += click
    return s

def line_hum(sec=4.0):
    n = int(sec*SR); t = np.arange(n)/SR
    hum = 0.15*np.sin(2*np.pi*50*t) + 0.08*np.sin(2*np.pi*100*t)
    hiss = bp(RNG.standard_normal(n), 300, 3400)*0.04
    s = lp(hum+hiss, 3400)
    return s

def main():
    write("phone_bell_loop", phone_bell_loop(2.4), peak_db=-14, loop_xfade=0.15)
    write("booth_door_open", door_open(), -12)
    write("booth_door_close", door_close(), -12)
    for i in range(4):
        write(f"stair_creak_{i+1:02d}", stair_creak(i), -14)
    write("gate_chain_drop", gate_chain(), -12)
    write("handset_pickup", handset_pickup(), -14)
    write("line_hum", line_hum(3.5), -22, loop_xfade=0.4)
    print("SFX_DONE")

if __name__ == "__main__":
    main()
