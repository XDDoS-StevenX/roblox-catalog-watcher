"""Music and sounds of "El cuadro de mi papá", all computed. Goes into montar_pintor.py."""
g = cut(g, "def sound():", 'if __name__ == "__main__"', '''def sound():
    mix = np.zeros(int((LENGTH + 5) * SR))

    def put(t, x, v):
        if t is None:
            return
        i = max(0, int(t * SR))
        mix[i : i + len(x)] += v * x[: max(0, len(mix) - i)]

    def add(scene, at, x, v):
        if when(scene, at) is not None:
            put(when(scene, at), x / np.abs(x).max(), v)

    def tone(name):
        return 440 * 2 ** (("C.D.EF.G.A.B".index(name[0]) - 9) / 12 + int(name[-1]) - 4 + (1 / 12 if "#" in name else 0))

    def piano(name, s=2.6, k=1.7):
        f, x = tone(name), clock(s)
        y = sum(np.sin(2 * np.pi * f * p * np.sqrt(1 + 0.0004 * p * p) * x) * np.exp(-x * k * p ** 0.8) / p ** 1.6 for p in range(1, 9))
        return y * np.minimum(1, x / 0.004) * np.minimum(1, (s - x) / 0.2)

    def strings(names, s, up=0.4, down=0.5):
        x = clock(s)
        y = np.zeros(len(x))
        for n in names:
            for c in (-0.006, 0.0, 0.007):
                f = tone(n) * (1 + c)
                y += sum(np.sin(2 * np.pi * f * p * x + 0.25 * np.sin(2 * np.pi * 5.1 * x + 9 * c) + p) / p ** 1.9 for p in range(1, 7))
        return y / len(names) * np.minimum(1, np.minimum(x / up, (s - x) / down))

    def hall(x, s=2.2, wet=0.35):
        t = clock(s)
        h = rng.normal(size=len(t)) * np.exp(-t * 3.2)
        h = band(h, 200, 4200)
        n = len(x) + len(h)
        y = np.fft.irfft(np.fft.rfft(x, n) * np.fft.rfft(h / np.sqrt((h ** 2).sum()), n), n)[: len(x)]
        return x + wet * y

    # --- music: a small waltz for the piano. Its tune has five notes; the last one only arrives at the end
    beat = 0.36
    LOWS = (("A2", "E3", "C4"), ("F2", "C3", "A3"), ("C3", "G3", "E4"), ("E2", "B2", "G#3"))
    TUNE = ("A4", None, "C5", "E5", None, None, "D5", None, "C5", "B4", None, None, "A4", None, "C5", "F5", None, "E5", "D5", None, "B4", "C5", None, None)

    def waltz(a, b, v, first=0, tune_=True):
        t, n = a, first
        while t < b - 0.1:
            c = LOWS[(n // 3) % 4]
            put(t, piano(c[0] if n % 3 == 0 else c[1 + (n % 3 == 2)]), v * (0.8 if n % 3 == 0 else 0.42))
            q = TUNE[n % len(TUNE)]
            if q and tune_:
                put(t, piano(q), v)
            t, n = t + beat, n + 1
        return n

    n = waltz(when(101, 0.1), when(109, 2.3), 0.085)
    put(when(109, 2.35), strings(("A2", "E3"), 3.0, 0.5, 1.2), 0.03)
    n = waltz(when(110, 0.0), when(111, 1.0), 0.07, 0)
    put(when(111, 1.1), strings(("A2", "B3", "C4"), 3.2, 1.6, 0.25), 0.05)  # it grows with what he understands

    # the fight: low strings in fives and a drum
    x = clock(0.42)
    drum = np.sin(2 * np.pi * np.cumsum(46 + 95 * np.exp(-x * 26)) / SR) * np.exp(-x * 9) + 0.15 * air(0.42, 200, 1800) * np.exp(-x * 30)
    x = clock(0.1)
    stick = air(0.1, 1500, 6000) * np.exp(-x * 60)

    def fight(a, b, v, roots):
        t, k, st = a, 0, 0.185
        while t < b - 0.05:
            r_ = roots[(k // 10) % len(roots)]
            put(t, strings((r_,), 0.2, 0.01, 0.1), v * (0.9 if k % 5 in (0, 3) else 0.45))
            if k % 5 in (0, 3):
                put(t, drum, v * 2.2)
            elif k % 5 == 4:
                put(t, stick, v * 0.5)
            t, k = t + st, k + 1

    put(when(112, 0.0), strings(("A2", "E3", "A3"), 1.5, 1.2, 0.05), 0.07)
    fight(when(112, 1.45), when(113, 0.0), 0.085, ("A2",))
    for k in range(3):
        put(when(113, 0.05) + k * 1.0, drum, 0.16)
    put(when(113, 0.0), strings(("A2", "D#3"), 3.2, 0.8, 0.2), 0.045)
    fight(when(114, 0.3), when(116, 1.15), 0.1, ("A2", "A2", "F2", "G2"))
    for a, b, c in ((114, 1.1, ("A3", "C4", "E4")), (114, 2.6, ("F3", "A3", "D4")), (115, 0.0, ("G3", "B3", "E4")), (115, 2.5, ("A3", "C4", "F4")), (115, 4.3, ("B3", "D4", "G#4"))):
        put(when(a, b), strings(c, 1.9, 0.15, 0.6), 0.055)
    put(when(116, 1.75), piano("E4"), 0.07)
    put(when(116, 3.2), strings(("A2",), 2.0, 0.3, 1.0), 0.04)
    for k, q in enumerate(("A4", "C5", "E5", "D5")):  # the tune, alone and slow: she asks
        put(when(117, 0.45) + 0.62 * k, piano(q), 0.07)
    put(when(118, 2.45), strings(("A2", "E3", "A3", "C4"), 3.15, 2.9, 0.06), 0.1)  # cut dead with the drop

    # he runs: the same tune, big, over the major chords
    t0 = when(121, 0.0)
    for k, (c, s) in enumerate(((("F2", "C3", "A3", "F4"), 1.45), (("G2", "D3", "B3", "G4"), 1.45), (("A2", "E3", "C4", "A4"), 1.45), (("F2", "C3", "A3", "C5"), 1.95))):
        put(t0 + 1.4 * k, strings(c, s + 0.3, 0.2, 0.4), 0.115)
        put(t0 + 1.4 * k, drum, 0.2)
        put(t0 + 1.4 * k + 0.7, drum, 0.12)
        for j in range(4):
            put(t0 + 1.4 * k + 0.35 * j, strings((c[2],), 0.3, 0.01, 0.15), 0.05)
    for at, q, s in ((0.0, "A4", 0.7), (0.7, "C5", 0.7), (1.4, "E5", 1.4), (2.8, "D5", 0.7), (3.5, "C5", 0.7), (4.2, "F5", 1.9)):
        put(t0 + at, strings((q,), s + 0.15, 0.06, 0.15), 0.085)
        put(t0 + at, piano(q), 0.06)
    for at, q in ((2.2, "A4"), (3.0, "C5"), (3.8, "B4")):
        put(when(122, at), piano(q), 0.05)
    for at, q in ((0.3, "F3"), (2.1, "A4"), (2.7, "C5"), (3.3, "E5"), (3.3, "C3")):
        put(when(123, at), piano(q, 3.2, 1.3), 0.06)
    for at, q in ((4.15, "D5"), (4.6, "C5"), (4.6, "C3"), (4.63, "G3")):  # and here the tune ends at last
        put(when(124, at), piano(q, 3.0, 1.2), 0.055)
    dry = np.zeros(len(mix))
    mix[:] = hall(mix)
    # the stroke takes every sound away
    a, b = int((when(119, 1.55)) * SR), int(when(120, 3.40) * SR)
    mix[a:b] *= np.maximum(0, 1 - np.arange(b - a) / (0.25 * SR)) ** 2

    # --- what is seen
    def brushing(s, v=1):
        x = clock(s)
        return air(s, 1800, 7500) * np.sin(np.pi * np.clip(x / s, 0, 1)) ** 0.7 * (0.75 + 0.25 * np.sin(2 * np.pi * 31 * x))

    def wet(s=0.5):
        x = clock(s)
        y = air(s, 250, 3000) * np.exp(-x * 9)
        for at in rng.uniform(0.02, s * 0.7, 9):
            p = pop() * rng.uniform(0.3, 1)
            i = int(at * SR)
            y[i : i + len(p)] += 0.35 * p[: len(y) - i]
        return y

    def drop():
        x = clock(0.35)
        return np.sin(2 * np.pi * np.cumsum(700 + 1500 * (1 - np.exp(-x * 30))) / SR) * np.exp(-x * 22) * np.minimum(1, x / 0.002)

    def steps(scene, a, b, gap, v):
        for at in np.arange(a, b, gap):
            add(scene, at, step_(), v)

    for at in (0.1, 0.95, 1.8, 2.7, 3.5):
        add(101, at, brushing(0.5), 0.035)
    steps(102, 0.0, 2.6, 0.36, 0.06)
    add(102, 0.3, band(rng.normal(size=int(2.5 * SR)), 300, 1200) * np.sin(np.pi * clock(2.5) / 2.5) ** 2, 0.05)
    add(103, 0.5, fall(0.9, 330, 210), 0.03)
    add(104, 0.0, blow(0.9), 0.08)
    add(104, 1.85, wet(), 0.14)
    add(104, 3.0, wet(0.3), 0.08)
    for at in (0.3, 1.7, 3.2):
        add(105, at, brushing(0.6), 0.04)
    steps(107, 1.45, 2.6, 0.3, 0.07)
    add(107, 2.75, pop(), 0.08)
    add(108, 1.1, scrape(0.5), 0.03)
    for at in (2.45, 2.85, 3.2):
        add(109, at, brushing(0.45), 0.12)
    add(109, 3.55, stamp(), 0.12)
    for at in np.sort(rng.uniform(0.0, 3.7, 70)):
        add(110, at, air(0.05, 900, 4500) * np.exp(-clock(0.05) * 70), 0.035 * rng.uniform(0.4, 1))
    for at in np.sort(rng.uniform(0.0, 0.9, 16)):
        add(111, at, air(0.05, 900, 4500) * np.exp(-clock(0.05) * 70), 0.022)
    for at, v in ((2.45, 0.1), (2.7, 0.07), (2.88, 0.05), (3.0, 0.03)):
        add(111, at, tin(1500), v)
    steps(112, 0.05, 1.2, 0.17, 0.13)
    add(112, 1.3, boom(), 0.35)
    add(112, 1.32, wet(0.8), 0.3)
    add(114, 0.3, blow(0.9), 0.25)
    for at in np.arange(1.1, 2.6, 0.5):
        add(114, at, wet(0.6), 0.12)
    add(114, 1.1, band(rng.normal(size=int(3.6 * SR)), 120, 900) * np.sin(np.pi * clock(3.6) / 3.6) ** 0.5, 0.11)
    steps(114, 1.1, 3.6, 0.19, 0.12)
    add(114, 3.65, blow(0.6), 0.14)
    add(114, 4.35, stamp(), 0.2)
    for at, v in ((0.2, 0.12), (0.5, 0.12), (2.85, 0.14), (4.4, 0.16)):
        add(115, at, brushing(0.35), v)
    for a, b in ((0.9, 2.3), (3.2, 3.95), (4.8, 6.4)):
        for at in np.arange(a, b, 0.14):
            add(115, at, step_(), 0.13)
    for at in (2.35, 3.95):
        add(115, at - 0.15, blow(0.3), 0.2)
        add(115, at, wet(0.6), 0.28)
    for at in np.arange(0.0, 1.15, 0.13):
        add(116, at, step_(), 0.15)
    add(116, 2.68, boom(), 0.55)
    add(116, 2.68, wet(0.5), 0.2)
    add(116, 3.2, stamp(), 0.28)
    add(116, 3.3, tin(700), 0.1)
    add(117, 0.25, air(0.3, 2500, 9000) * np.exp(-clock(0.3) * 9), 0.05)
    add(118, 3.5, wet(0.9), 0.3)
    add(118, 4.25, scrape(0.3), 0.06)
    add(119, 1.5, drop(), 0.14)  # the last sound
    add(120, 3.42, knock(), 0.4)
    add(120, 3.55, boom(), 0.5)
    x = clock(1.6)
    tear = band(rng.normal(size=len(x)), 90, 1400) * (0.5 + 0.5 * np.abs(np.sin(2 * np.pi * (14 + 10 * x) * x))) * np.minimum(1, x / 0.05) * np.minimum(1, (1.6 - x) / 0.5)
    add(120, 3.55, tear, 0.42)
    steps(121, 1.1, 5.2, 0.19, 0.1)
    add(121, 1.2, band(rng.normal(size=int(4.3 * SR)), 1500, 8000) * np.minimum(1, clock(4.3) / 3.5) ** 1.5, 0.07)
    add(121, 5.25, blow(0.8), 0.2)
    add(122, 0.38, stamp(), 0.45)
    add(122, 0.38, wet(0.9), 0.25)
    for at, v in ((2.05, 0.12), (2.2, 0.06)):
        add(123, at, knock(), v)
    for at in np.arange(1.15, 3.5, 0.24):  # only the crayon
        add(124, at, air(0.2, 2200, 6500) * np.sin(np.pi * clock(0.2) / 0.2), 0.045 * rng.uniform(0.7, 1))
    mix = mix[: int(LENGTH * SR)]
    mix[-int(0.35 * SR) :] *= np.linspace(1, 0, int(0.35 * SR))
    if VOICE.exists():
        said, rate = sf.read(VOICE)
        said = resample_poly(said, SR // rate, 1)[: len(mix)]
        said = np.pad(said, (0, len(mix) - len(said))) / np.abs(said).max() * 0.9
        loud = sosfilt(butter(1, 5, fs=SR, output="sos"), np.abs(said))  # music and effects step back while he talks
        mix = mix * (0.8 - 0.5 * np.clip(loud / 0.06, 0, 1)) + said
    sf.write(OUT / "efectos.wav", mix / max(1, np.abs(mix).max() / 0.95), SR)


''')
