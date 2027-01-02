"""Mounts "El helado de mi papa" (45-65): montar.py with its own texts and sounds. Same arguments."""
import os
D = os.path.dirname(os.path.abspath(__file__))
g = open(D + "/montar.py").read()


def cut(s, a, b, new):
    i = s.index(a)
    return s[:i] + new + s[s.index(b, i):]


g = g.replace("list(range(1, 17))", "list(range(45, 66))").replace("Pueblo-", "El-helado-")
g = cut(g, "TEXTS = [\n", "TEXTS = [(*t", '''TEXTS = [
    (45, 0.0, 1.5, LOW, "En este pueblo,/si *peleas* con alguien", "In this town,/if you *fight* with someone"),
    (45, 1.5, 3.0, LOW, "les dan un *helado*", "you each get an *ice cream*"),
    (46, 0.0, 2.4, LOW, "Si se *derrite* antes/de hacer las paces", "If it *melts*/before you make up"),
    (47, 0.0, 2.6, LOW, "no se hablan/*nunca más*", "you never/*speak again*"),
    (48, 0.0, 2.6, LOW, "Por eso aquí las peleas/duran *diez minutos*", "So our fights last/*ten minutes*"),
    (49, 0.0, 2.8, LOW, "La de mi papá y *su hermano*/lleva *once años*", "My dad's fight/has lasted *eleven years*"),
    (50, 0.9, 2.2, LOW, "«Ese *no se toca*»", "“*Don't touch* that one”"),
    (51, 0.0, 1.4, LOW, "Su hermano es *mi tío*,/el de al lado", "It's with his brother,/*my uncle* next door"),
    (51, 1.4, 2.8, LOW, "que compra *hielo*/todos los días", "who buys *ice*/every day"),
    (52, 0.0, 2.8, LOW, "Y ni se *miran*", "They don't even/*look* at each other"),
    (53, 0.0, 2.4, LOW, "Yo creía que era/por *orgullo*", "I thought/it was *pride*"),
    (54, 0.0, 2.6, LOW, "Hasta que una noche/*se fue la luz*", "Until one night/*the power went out*"),
    (55, 0.0, 2.6, LOW, "Y el helado empezó/a *derretirse*", "And the ice cream/started *melting*"),
    (56, 0.0, 2.2, LOW, "Nunca vi a mi papá/con *tanto miedo*", "I had never seen my dad/*so scared*"),
    (57, 0.0, 2.2, LOW, "*Salió corriendo*", "*He ran*"),
    (58, 0.0, 2.2, LOW, "Y mi tío/*ya venía*", "And my uncle was/*already coming*"),
    (59, 1.1, 2.4, LOW, "«Se me *derrite*»", "“It's *melting*”"),
    (60, 0.9, 2.5, LOW, "«Traje *hielo*,/hermano»", "“I brought *ice*,/brother”"),
    (61, 0.0, 3.0, LOW, "Once años/*guardándole un lugar*", "Eleven years/*saving him a spot*"),
    (62, 0.3, 1.65, LOW, "«Creí que seguías/*enojado*»", "“I thought you/were *still mad*”"),
    (62, 1.65, 3.0, LOW, "«*Yo también*»", "“*Me too*”"),
    (63, 1.3, 2.8, LOW, "Y volvió *la luz*", "And *the lights* came back"),
    (64, 0.0, 1.1, LOW, "Se los *comieron*", "They *ate them*"),
    (64, 1.1, 2.8, LOW, "Sabían *horrible*", "They tasted *awful*"),
    (65, 0.7, 2.8, LOW, "¿Con quién tienes/un helado *guardado*?", "Who are you keeping/an *ice cream* for?"),
]
''')
g = cut(g, "def sound():", 'if __name__ == "__main__"', '''def sound():
    mix = np.zeros(int((LENGTH + 4) * SR))

    def put(t, x, v):
        i = int(t * SR)
        mix[i : i + len(x)] += v * x[: max(0, len(mix) - i)]

    def add(scene, at, x, v):
        if when(scene, at) is not None:  # None: that part was cut (acortar.py)
            put(when(scene, at), x / np.abs(x).max(), v)

    def pluck(f, s=1.8, k=2.6):
        """A soft nylon string."""
        x = clock(s)
        return sum(np.sin(2 * np.pi * f * p * x) * np.exp(-x * k * p ** 0.8) / p ** 1.7 for p in range(1, 7)) * np.minimum(1, x / 0.005)

    def tone(name):
        return 440 * 2 ** (("C.D.EF.G.A.B".index(name[0]) - 9) / 12 + int(name[1]) - 4)

    def guitar(a, b, chords, tune_, beat=0.34, v=0.1):
        """Broken chords and, on top, a few notes of its own melody."""
        n, t = 0, a
        while t < b:
            c = chords[(n // 8) % len(chords)]
            put(t, pluck(tone(c[(0, 2, 1, 3, 2, 1, 3, 2)[n % 8] % len(c)])), v * (1 if n % 8 == 0 else 0.6))
            m = tune_[n % len(tune_)]
            if m:
                put(t, bell(tone(m), 1.6, 2.4), v * 0.5)
            n, t = n + 1, t + beat

    C, G, a, F = ("C3", "G3", "E4", "C4"), ("G2", "D3", "B3", "G3"), ("A2", "E3", "C4", "A3"), ("F2", "C3", "A3", "F3")
    o = None
    tune1 = ("G5", o, "E5", "C5", o, "D5", "E5", o, "G5", o, "A5", "G5", o, "E5", o, o, "F5", o, "D5", "B4", o, "C5", "D5", o, "C5", o, o, o, o, o, o, o)
    guitar(0.0, when(50, 1.1), (C, F, G, C), tune1, 0.27, 0.1)
    guitar(when(51, 0.0), when(54, 0.7), (a, F, C, G), ("E5", o, o, "C5", o, o, "A4", o, "B4", o, "C5", o, o, o, o, o), 0.33, 0.09)
    # the lamps go and the music goes with them
    def click():
        x = clock(0.5)
        return np.sin(2 * np.pi * 180 * x * np.exp(-x * 3)) * np.exp(-x * 9)
    for at in (0.75, 1.15, 1.55):
        add(54, at, click(), 0.3)
    for s in (55, 56, 59, 60):
        for n in range(int(SYNC[s]["frames"] / FPS / 0.45)):
            x = clock(0.16)
            add(s, 0.05 + 0.45 * n, np.sin(2 * np.pi * 4300 * x) * (np.sin(2 * np.pi * 32 * x) > 0) * np.sin(np.pi * x / 0.16), 0.015)
    def drop():
        x = clock(0.16)
        return np.sin(2 * np.pi * (700 * x + 2600 * x ** 2)) * np.exp(-x * 26)
    for s, ats in DROPS.items():
        for at in ats:
            add(s, at, drop(), 0.16 if s in (55, 56) else 0.1)
    # a heart while they run, two notes that climb
    t, end = when(56, 0.2), when(59, 0.9)
    while t < end:
        for d, v in ((0, 0.3), (0.16, 0.2)):
            x = clock(0.22)
            put(t + d, np.sin(2 * np.pi * 58 * x) * np.exp(-x * 16), v)
        t += 0.62 if t < when(57, 0.0) else 0.44
    for s in (57, 58):
        for n in range(8):
            add(s, 0.1 + 0.26 * n, step_(), 0.16)
    guitar(when(60, 1.0), when(63, 0.0) - 0.1, (F, G, a, F), ("E5", o, o, "G5", o, o, "E5", o, "D5", o, o, "C5", o, o, o, o), 0.33, 0.1)
    guitar(when(63, 0.0), LENGTH - 1.6, (C, G, a, F), ("E5", o, "G5", o, "C6", o, "B5", "G5", "A5", o, "G5", o, "E5", o, o, o, "E5", o, "G5", o, "A5", o, "G5", "E5", "D5", o, "C5", o, o, o, o, o), 0.3, 0.12)
    for n, f in enumerate(("C3", "G3", "C4", "E4")):
        put(LENGTH - 1.6 + 0.05 * n, pluck(tone(f), 2.4, 1.6), 0.13)
    # what is seen
    for n, f in enumerate((1568, 1318, 1568, 2093)):  # the bell of the cart
        add(45, 1.05 + 0.1 * n, bell(f, 0.7, 6), 0.09)
        add(65, 1.5 + 0.1 * n, bell(f, 0.7, 6), 0.05)
    add(49, 0.3, pop(), 0.08)
    add(50, 1.13, knock(), 0.35)
    add(60, 0.55, scrape(0.3), 0.06)
    add(61, 2.25, scrape(0.2), 0.07)
    for at in (1.3, 1.5, 1.75):  # the light comes back
        add(63, at, bell(1046, 1.2, 3), 0.06)
    mix = mix[: int(LENGTH * SR)]
    if VOICE.exists():
        said, rate = sf.read(VOICE)
        said = resample_poly(said, SR // rate, 1)[: len(mix)]
        said = np.pad(said, (0, len(mix) - len(said))) / np.abs(said).max() * 0.9
        loud = sosfilt(butter(1, 5, fs=SR, output="sos"), np.abs(said))  # music and effects step back while he talks
        mix = mix * (0.8 - 0.5 * np.clip(loud / 0.06, 0, 1)) + said
    sf.write(OUT / "efectos.wav", mix / max(1, np.abs(mix).max() / 0.95), SR)


DROPS = {46: (0.95, 1.6, 2.2), 48: (0.7, 1.1), 55: (0.6, 1.2, 1.7, 2.15), 56: (0.7, 1.45, 2.0), 59: (0.9, 1.7), 60: (1.2, 2.1)}
''')
exec(compile(g, "montar_helado", "exec"))
