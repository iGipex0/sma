"""Crea los sonidos originales del juego por sintesis, sin muestras de terceros.
   python3 herramientas/sonidos.py"""
import os, wave
import numpy as np
R = 44100
rng = np.random.default_rng(7)
OUT = os.path.join(os.path.dirname(__file__), "..", "audio")

def t(s): return np.arange(int(R * s)) / R
def env(n, a, d): x = np.arange(n) / R; return np.minimum(x / a, 1) * np.exp(-x / d)
def low(x, f):  # filtro paso bajo por FFT
    X = np.fft.rfft(x); fr = np.fft.rfftfreq(len(x), 1 / R); return np.fft.irfft(X / (1 + (fr / f) ** 4), len(x))
def band(x, a, b): return low(x, b) - low(x, a)
def noise(s): return rng.standard_normal(int(R * s))
def sweep(f): return np.sin(2 * np.pi * np.cumsum(f) / R)
def loop(x, s):  # funde el final con el principio para que el bucle no se note
    n = int(R * s); k = np.linspace(0, 1, n); y = x[:-n].copy(); y[:n] = y[:n] * np.sqrt(k) + x[-n:] * np.sqrt(1 - k); return y
def save(name, x, peak=.8):
    x = x / (np.abs(x).max() + 1e-9) * peak
    with wave.open(os.path.join(OUT, name + ".wav"), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(R); w.writeframes((x * 32767).astype("<i2").tobytes())
def place(total, parts):
    y = np.zeros(int(R * total))
    for at, x in parts:
        i = int(at * R); n = min(len(x), len(y) - i); y[i:i + n] += x[:n]
    return y

a = t(18); save("sea", loop(band(noise(18), 60, 700) * (.55 + .45 * np.sin(2 * np.pi * a / 6) ** 2) + low(noise(18), 90) * .8, 2), .6)
a = t(18); save("night", loop(sum(np.sin(2 * np.pi * f * a + k) * (.6 + .4 * np.sin(2 * np.pi * a * r)) for k, (f, r) in enumerate([(55, .07), (58.3, .05), (82.4, .11), (116, .09)])) + band(noise(18), 200, 500) * .5, 2), .5)
def woof(f, s=.2):
    a = t(s); fr = f * (1 + .5 * np.exp(-a / .03)) * (1 - .35 * a / s); ph = 2 * np.pi * np.cumsum(fr) / R
    return (sum(np.sin(ph * k) / k ** .8 for k in range(1, 12)) + band(noise(s), 500, 2500) * 1.3) * env(len(a), .008, .06)
save("bark", low(place(.8, [(0, woof(330)), (.32, woof(300, .24))]), 3200))
a = t(1.1); save("whine", sweep(700 + 260 * np.sin(np.pi * a / 1.1) + 18 * np.sin(2 * np.pi * 9 * a)) * np.sin(np.pi * a / 1.1) ** .7, .5)
def thud(f, d, s=.4): a = t(s); return np.sin(2 * np.pi * f * a * (1 - .3 * a)) * env(len(a), .002, d) + low(noise(s), 900) * env(len(a), .001, .018) * .8
save("knock", thud(120, .07) + thud(260, .03) * .5)
a = t(5); save("bell", sum(np.sin(2 * np.pi * 196 * k * a) * np.exp(-a / d) * g for k, d, g in [(.5, 3, .6), (1, 2.4, 1), (1.19, 1.8, .6), (1.56, 1.2, .4), (2, 1, .5), (2.74, .6, .3), (4.1, .3, .2)]) * np.minimum(a / .003, 1))
a = t(1.9); f = np.interp(a, [0, .25, .5, .9, 1.4, 1.9], [1500, 2350, 2300, 1750, 2420, 1450]); save("whistle", (sweep(f + 14 * np.sin(2 * np.pi * 26 * a)) + band(noise(1.9), 1500, 3000) * .06) * np.sin(np.pi * a / 1.9) ** .4, .5)
a = t(12); save("choir", band(sum(sweep(f * (1 + .006 * np.sin(2 * np.pi * (4 + k * .3) * a + k))) * (.6 + .4 * np.sin(2 * np.pi * a / (5 + k) + k)) + .4 * sweep(2 * f * (1 + .006 * np.sin(2 * np.pi * 4.6 * a + k))) for k, f in enumerate([146.8, 155.6, 220, 233.1, 293.7])), 100, 1200) * np.minimum(a / 2, 1) * np.minimum((12 - a) / 2, 1), .6)
a = t(1.4); save("scare", (low(np.sign(sweep(np.linspace(210, 70, len(a)))), 1800) + sweep(np.linspace(930, 380, len(a))) * .5 + band(noise(1.4), 300, 3000) * .5) * env(len(a), .01, .4), .75)
a = t(3); keys = (np.repeat(rng.integers(0, 2, 30), len(a) // 30 + 1)[:len(a)]).astype(float); save("radio", band(noise(3), 700, 2600) * .35 + np.sin(2 * np.pi * 760 * a) * low(keys, 60) * .6, .5)
# Melodia original para el gramofono: un vals sencillo en re menor
def pluck(f, s=.9): a = t(s); return sum(np.sin(2 * np.pi * f * k * a) * np.exp(-a * k / .32) / k for k in range(1, 6)) * np.minimum(a / .004, 1)
N = lambda m: 440 * 2 ** ((m - 69) / 12)
mel = [(0, 74), (1, 72), (1.5, 70), (2, 69), (3, 65), (4, 67), (5, 70), (6, 69), (7.5, 64), (8, 65), (9, 62), (10, 69), (11, 67), (12, 65), (13, 64), (14, 61), (15, 62), (18, 74), (19, 77), (20, 76), (21, 73), (22.5, 69), (24, 70), (25, 67), (26, 64), (27, 62)]
bass = [38, 38, 43, 45, 46, 45, 43, 45, 38, 38]
b = .42; parts = [(q * b, pluck(N(m))) for q, m in mel] + [(i * 3 * b, pluck(N(n), 1.2) * .7) for i, n in enumerate(bass)] + [((i * 3 + j) * b, pluck(N(n + c), .4) * .22) for i, n in enumerate(bass) for j in (1, 2) for c in (12, 19)]
x = place(13.5, parts); save("gramophone", band(x, 260, 3400) + (rng.random(len(x)) > .9997) * .5 + band(noise(13.5), 1000, 3000) * .025, .65)
save("crank", place(1.9, [(i * .13, thud(380 + 60 * (i % 2), .02, .1)) for i in range(14)]), .5)
save("ui", thud(900, .012, .08), .35)
save("good", place(2.4, [(i * .14, pluck(N(m), 1.6)) for i, m in enumerate([62, 66, 69, 74, 78])]), .6)
a = t(3.4); save("drag", (band(noise(3.4), 90, 900) * (.3 + .7 * np.abs(np.sin(2 * np.pi * .9 * a)) ** 3) + np.sin(2 * np.pi * 43 * a) * .5 + band(noise(3.4), 1800, 2600) * .12) * np.sin(np.pi * a / 3.4) ** .5, .75)
a = t(.8); save("rope", place(.9, [(0, band(noise(.35), 400, 2600) * env(int(R * .35), .05, .08)), (.3, thud(170, .06)), (.34, sweep(np.linspace(300, 520, int(R * .4))) * env(int(R * .4), .02, .1) * .35)]), .65)
print("Sonidos creados:", len([f for f in os.listdir(OUT) if f.endswith(".wav")]))
