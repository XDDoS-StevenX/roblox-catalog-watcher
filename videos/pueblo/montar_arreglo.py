"""Mounts "Lo que se arregla" (23-43): montar.py with its own texts and sounds. Same arguments."""
import os
D = os.path.dirname(os.path.abspath(__file__))
g = open(D + "/montar.py").read()


def cut(s, a, b, new):
    i = s.index(a)
    return s[:i] + new + s[s.index(b, i):]


g = g.replace("list(range(1, 17))", "[*range(23, 33), 44, *range(33, 44)]").replace("Pueblo-", "Lo-que-se-arregla-")
g = cut(g, "TEXTS = [\n", "TEXTS = [(*t", '''TEXTS = [
    (23, 0.0, 1.25, LOW, "En este pueblo,/si *arreglas* algo", "In this town,/if you *fix* something"),
    (23, 1.25, 3.0, LOW, "vuelve a su/*primer día*", "it goes back to/its *first day*"),
    (24, 0.0, 1.3, LOW, "El cartero/arregló su bolsa", "The mailman/fixed his bag"),
    (24, 1.3, 2.3, LOW, "Volvió *vacía*", "It came back *empty*"),
    (25, 0.0, 1.3, LOW, "Ana y Leo arreglaron/su *matrimonio*", "Ana and Leo fixed/their *marriage*"),
    (25, 1.3, 2.6, LOW, "Ahora se hablan/de *usted*", "Now they/*shake hands*"),
    (26, 0.0, 2.2, LOW, "Nadie arreglaba/como *mi abuelo*", "Nobody fixed things/like *my grandpa*"),
    (27, 0.0, 2.4, LOW, "Hasta que un día/*dejó de arreglar*", "Until one day/*he stopped*"),
    (28, 0.0, 2.5, LOW, "En mi casa/*todo está roto*", "In my house/*everything is broken*"),
    (29, 0.15, 1.2, LOW, "«¡Qué *grande* estás!»", "“You're so *big*!”"),
    (29, 1.2, 2.7, LOW, "«*Otra vez*»", "“*Again*”"),
    (30, 0.0, 2.5, LOW, "Una noche busqué/*su martillo*", "One night I looked/for *his hammer*"),
    (31, 0.0, 2.0, LOW, "Y encontré/*una foto*", "And I found/*a photo*"),
    (32, 0.0, 1.2, LOW, "Éramos él *y yo*", "It was him *and me*"),
    (32, 1.2, 2.8, LOW, "Yo era *más grande*", "I was *bigger*"),
    (44, 0.0, 1.9, LOW, "*que ahora*", "*than I am now*"),
    (34, 0.6, 2.7, LOW, "«Hace ocho años/*te rompiste*»", "“Eight years ago/*you broke*”"),
    (35, 0.3, 2.6, LOW, "«Y yo *te arreglé*»", "“And I *fixed you*”"),
    (36, 0.0, 2.4, LOW, "«Quedaste/*como nuevo*»", "“You were/*like new*”"),
    (37, 0.2, 2.4, LOW, "«No sabías/*quién era yo*»", "“You didn't know/*who I was*”"),
    (38, 0.0, 2.8, LOW, "«Así que te enseñé/*todo otra vez*»", "“So I taught you/*everything again*”"),
    (39, 0.0, 1.4, LOW, "«Esa silla/la rompiste tú»", "“You broke/that chair”"),
    (39, 1.4, 2.8, LOW, "«*El tú de antes*»", "“*The old you*”"),
    (41, 0.0, 2.7, LOW, "Ya no quiero/que *la arregle*", "I don't want him/to *fix it* anymore"),
    (43, 0.5, 2.7, LOW, "¿Tú me habrías/*arreglado*?", "Would *you*/have fixed me?"),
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
    guitar(0.0, when(27, 0.9), (C, a, F, G), ("E5", o, "G5", o, "E5", o, "D5", "C5", o, o, "E5", o, "D5", o, o, o, "A4", o, "C5", o, "D5", "C5", o, o, "B4", o, "D5", o, o, o, o, o))
    guitar(when(28, 0.0), when(29, 1.2), (a, F), (o, o, "E5", o, o, o, "C5", o, o, o, "A4", o, o, o, o, o), 0.38, 0.08)
    # the photo: the music is gone. Only the night and one low note
    for s in (30, 31, 32, 33, 34, 39):
        for n in range(int(SYNC[s]["frames"] / FPS / 0.45)):
            x = clock(0.16)
            add(s, 0.05 + 0.45 * n, np.sin(2 * np.pi * 4300 * x) * (np.sin(2 * np.pi * 32 * x) > 0) * np.sin(np.pi * x / 0.16), 0.02)
    x = clock(3.2)
    put(when(32, 0.9), sum(np.sin(2 * np.pi * f * x) for f in (110, 130.81, 164.81)) * np.sin(np.pi * x / 3.2) ** 0.7, 0.05)
    # what he tells: the same melody, slow
    guitar(when(35, 0.0), when(39, 0.0) - 0.2, (F, G, a, F), ("E5", o, o, "G5", o, o, "E5", o, "D5", o, o, "C5", o, o, o, o, "E5", o, o, "D5", o, o, "C5", o, "A4", o, o, "C5", o, o, o, o), 0.33, 0.1)
    guitar(when(40, 0.0), LENGTH - 1.6, (C, G, a, F), ("E5", o, "G5", o, "C6", o, "B5", "G5", "A5", o, "G5", o, "E5", o, o, o, "E5", o, "G5", o, "A5", o, "G5", "E5", "D5", o, "C5", o, o, o, o, o), 0.32, 0.12)
    for n, f in enumerate(("C3", "G3", "C4", "E4")):
        put(LENGTH - 1.6 + 0.05 * n, pluck(tone(f), 2.4, 1.6), 0.13)
    # what is seen
    add(23, 1.25, knock(), 0.5)
    for n in range(4):  # the drawings go
        add(23, 1.31 + 0.05 * n, blow(0.18), 0.09)
    add(23, 1.45, bell(1568, 0.8, 5), 0.07)
    add(24, 1.3, blow(0.3), 0.07)
    for at in TAPS[26]:
        add(26, at, knock(), 0.42)
    add(27, 0.8, knock(), 0.22)
    add(28, 0.6, knock(), 0.3)
    add(28, 1.85, knock(), 0.2)
    add(30, 0.1, pop(), 0.07)
    add(31, 0.65, scrape(0.25), 0.05)
    for at in (0.55, 1.1):
        add(34, at, step_(), 0.12)
    for at in TAPS[35]:
        add(35, at, knock(), 0.3)
    add(41, 0.95, knock(), 0.2)
    add(42, 0.58, knock(), 0.2)
    mix = mix[: int(LENGTH * SR)]
    if VOICE.exists():
        said, rate = sf.read(VOICE)
        said = resample_poly(said, SR // rate, 1)[: len(mix)]
        said = np.pad(said, (0, len(mix) - len(said))) / np.abs(said).max() * 0.9
        loud = sosfilt(butter(1, 5, fs=SR, output="sos"), np.abs(said))  # music and effects step back while he talks
        mix = mix * (0.8 - 0.5 * np.clip(loud / 0.06, 0, 1)) + said
    sf.write(OUT / "efectos.wav", mix / max(1, np.abs(mix).max() / 0.95), SR)


TAPS = {26: (0.45, 0.95, 1.45), 35: (0.6, 1.35)}
''')
exec(compile(g, "montar_arreglo", "exec"))
