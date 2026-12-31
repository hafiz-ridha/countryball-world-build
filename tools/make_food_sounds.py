"""Writes munch, slurp, stir and sizzle to assets/audio. Run: python tools/make_food_sounds.py"""
import wave
import numpy as np
R = 22050; g = np.random.default_rng(5)
def keep(name, x):
    x = x / np.abs(x).max() * .8; n = 200; x[:n] *= np.linspace(0, 1, n); x[-n:] *= np.linspace(1, 0, n)
    with wave.open("assets/audio/%s.wav" % name, "wb") as f: f.setnchannels(1); f.setsampwidth(2); f.setframerate(R); f.writeframes((x * 32767).astype("<i2").tobytes())
def soft(x, k): return np.convolve(x, np.hanning(k) / np.hanning(k).sum(), "same")
def t(s): return np.arange(int(R * s)) / R
a = t(.34); m = np.zeros(len(a))
for at, w in ((.02, 1), (.09, .7), (.19, .9), (.25, .5)): m += w * np.exp(-((a - at) / .018) ** 2)
keep("munch", soft(g.normal(size=len(a)), 14) * m)
a = t(.45); f = 420 + 900 * (a / .45) ** 1.5
keep("slurp", (np.sin(2 * np.pi * np.cumsum(f) / R) * .25 + soft(g.normal(size=len(a)), 6) * .5) * np.sin(np.pi * a / .45) ** .8 * (1 + .6 * np.sin(2 * np.pi * 26 * a)))
a = t(.5); keep("stir", soft(g.normal(size=len(a)), 30) * np.abs(np.sin(2 * np.pi * 2 * a)) + .12 * np.sin(2 * np.pi * 1850 * a) * np.exp(-((a - .12) / .03) ** 2))
a = t(1.2); keep("sizzle", (g.normal(size=len(a)) - soft(g.normal(size=len(a)), 9)) * np.sin(np.pi * a / 1.2) * (.6 + .4 * soft(g.random(len(a)), 300)))
