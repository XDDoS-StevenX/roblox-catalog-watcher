"""The test shots of the grandfather story (17-22): montar.py with its own texts and sounds. Same arguments."""
import os
D = os.path.dirname(os.path.abspath(__file__))
g = open(D + "/montar.py").read()


def cut(s, a, b, new):
    i = s.index(a)
    return s[:i] + new + s[s.index(b, i):]


g = g.replace("range(1, 17)", "range(17, 23)").replace("Pueblo-", "Abuelo-prueba-")
g = cut(g, "TEXTS = [\n", "TEXTS = [(*t", '''TEXTS = [
    (17, 0.0, 2.8, LOW, "Cada noche mi abuelo/busca *el botón REGEN*", "Every night my grandpa/looks for *the REGEN button*"),
    (18, 0.0, 2.2, LOW, "Arregla *mi silla*", "He fixes *my chair*"),
    (19, 0.0, 2.4, LOW, "y me sirve/*el cereal*", "and serves me/*my cereal*"),
    (20, 0.0, 1.0, LOW, "Hoy se me cayó/*la cuchara*", "Today I dropped/*my spoon*"),
    (21, 0.9, 1.6, LOW, "*Ya sé*", "*I know*"),
    (21, 1.6, 2.8, LOW, "Yo *lo puse ahí*", "I *put it there*"),
]
''')
g = cut(g, "def sound():", 'if __name__ == "__main__"', '''def sound():
    mix = np.zeros(int((LENGTH + 2) * SR))

    def add(scene, at, x, gain):
        i = int(when(scene, at) * SR)
        x = x / np.abs(x).max() * gain
        mix[i : i + len(x)] += x[: len(mix) - i]

    # a music box in A minor that stops when he sees the button, and one low chord for the confession
    N = {"a": 440, "c": 523.25, "d": 587.33, "e": 659.25, "g": 783.99, "A": 880, "f": 698.46, "b": 493.88}
    stop = when(20, 0.3)
    for n, c in enumerate("a.e.c.e.f.c.A.c.g.e.c.e.d.b.g.e."):
        if c != "." and n * 0.24 < stop:
            i = int(n * 0.24 * SR)
            b = bell(N[c], 1.6, 2.2) * 0.07
            mix[i : i + len(b)] += b[: len(mix) - i]
    for n in range(9):  # crickets
        x = clock(0.16)
        add(17, 0.05 + 0.3 * n, np.sin(2 * np.pi * 4300 * x) * (np.sin(2 * np.pi * 32 * x) > 0) * np.sin(np.pi * x / 0.16), 0.025)
    add(17, 1.15, blow(0.3), 0.05)
    for at in (0.42, 0.84, 1.26):
        add(18, at, knock(), 0.5)
    add(18, 1.5, blow(0.3), 0.05)
    add(19, 0.55, tin(900), 0.14)
    for at, v in ((0.3, 0.3), (0.55, 0.17), (0.78, 0.09)):
        add(20, at, tin(), v)
    x = clock(1.3)
    add(20, 1.1, sum(np.sin(2 * np.pi * f * x) for f in (110, 116.54)) * np.sin(np.pi * x / 1.3) ** 0.6, 0.2)
    for f, v in ((220, 0.12), (261.63, 0.09), (329.63, 0.09)):
        add(21, 1.6, bell(f, 3.0, 0.8), v)
    for n, f in enumerate((659.25, 523.25, 440)):
        add(22, 0.15 + 0.42 * n, bell(f, 1.6, 2), 0.09)
    sf.write(OUT / "efectos.wav", mix[: int(LENGTH * SR)] / max(1, np.abs(mix).max() / 0.95), SR)


''')
exec(compile(g, "montar_prueba", "exec"))
