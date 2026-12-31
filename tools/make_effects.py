"""Short sounds for the activities, synthesised here: nothing is recorded or copied."""
import math, random, struct, wave
R = 22050
random.seed(4)
def save(name, seconds, f, gain=.8):
    n = int(R * seconds); s = [f(i / R) for i in range(n)]
    top = max(map(abs, s)) or 1
    fade = int(R * .01)
    with wave.open("assets/audio/%s.wav" % name, "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(R)
        w.writeframes(b"".join(struct.pack("<h", int(32767 * gain * v / top * min(1, i / 40, (n - i) / fade))) for i, v in enumerate(s)))
sin = lambda f, t: math.sin(2 * math.pi * f * t)
low = [0.0]
def noise(k):
    low[0] += (random.uniform(-1, 1) - low[0]) * k
    return low[0]
save("drum", .7, lambda t: sin(78 - 30 * t, t) * math.exp(-7 * t) + noise(.3) * math.exp(-60 * t))
save("gong", 2.2, lambda t: sum(sin(f, t) * a * math.exp(-d * t) for f, a, d in ((110, 1, 1.4), (167, .6, 1.9), (243, .5, 2.6), (318, .3, 3.4), (451, .2, 5))))
save("splash", .7, lambda t: noise(.5 * math.exp(-3 * t) + .05) * math.exp(-5 * t) * min(1, t * 40))
save("kick", .18, lambda t: sin(150 - 420 * t, t) * math.exp(-22 * t) + noise(.4) * math.exp(-90 * t) * .5)
save("bump", .3, lambda t: sin(95 - 90 * t, t) * math.exp(-14 * t) + noise(.2) * math.exp(-25 * t) * .8)
save("ding", .9, lambda t: sum(sin(f, t) * a * math.exp(-d * t) for f, a, d in ((1047, 1, 5), (1568, .6, 6), (2093, .3, 9))))
save("horn", .5, lambda t: sum(sin(f * h, t) / h for f in (392, 494) for h in (1, 3, 5)) * min(1, t * 30) * (1 if t < .42 else (0.5 - t) / .08))
save("siren", 1.9, lambda t: sum(sin(f * h, t) / h ** 1.6 for f in ((587, 440)[int(t / .475) % 2],) for h in (1, 2, 3)) * min(1, (t % .475) * 40, (.475 - t % .475) * 40) * min(1, (1.9 - t) * 3), .45)
save("engine", .46, lambda t: (sin(62, t) + .6 * sin(124, t) + .35 * sin(186, t) + noise(.15) * .5) * math.sin(math.pi * t / .46) ** .6, .5)
save("pop", .12, lambda t: sin(520 + 1400 * t, t) * math.exp(-26 * t), .6)
save("shutter", .16, lambda t: noise(.9) * (math.exp(-60 * t) + (math.exp(-70 * (t - .08)) if t > .08 else 0)), .6)
save("bell", .8, lambda t: sum(sin(f, t) * a * math.exp(-d * t) for f, a, d in ((2093, 1, 7), (2794, .6, 9), (4186, .3, 12))) + (sum(sin(f, t - .18) * math.exp(-8 * (t - .18)) for f in (2093, 2794)) if t > .18 else 0), .6)
save("thunder", 3.2, lambda t: noise(.035) * min(1, t * 9) * math.exp(-1.25 * t) * (1 + .7 * math.sin(9 * t) * math.sin(4.1 * t + 1)), .7)
