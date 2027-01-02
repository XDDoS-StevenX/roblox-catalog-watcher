"""Mounts "El hueco de la foto" (71-91): montar.py with its own texts and sounds, and the holes of the photos.
Same arguments. FRAMES/plate/sN: the same take without the photo (ReplicatedStorage.plate=true); it is what is seen through the hole."""
import os
D = os.path.dirname(os.path.abspath(__file__))
g = open(D + "/montar.py").read()


def cut(s, a, b, new):
    i = s.index(a)
    return s[:i] + new + s[s.index(b, i):]


g = g.replace("list(range(1, 17))", "list(range(71, 92))").replace("Pueblo-", "El-hueco-")
g = cut(g, "TEXTS = [\n", "TEXTS = [(*t", '''TEXTS = [
    (71, 0.0, 9, LOW, "En la foto de mi familia/siempre *falta alguien*", "In my family photo,/someone is *always missing*"),
    (72, 0.0, 9, LOW, "Y lo raro es/que *estamos todos*", "And the weird part is,/*we're all here*"),
    (73, 0.0, 9, LOW, "Es que en este pueblo,/si *no llegas* a la foto", "See, in this town,/if you *miss* the photo"),
    (73, 0.0, 9, LOW, "sale un *hueco*/con *tu forma*", "it leaves a *hole*/shaped like *you*"),
    (74, 0.0, 9, LOW, "Mi tío faltó por ir/por una *hamburguesa*", "My uncle missed his/because he went/to get *a burger*"),
    (75, 0.0, 9, LOW, "Y días después,/el *pedazo que falta*", "And days later,/the *missing piece*"),
    (75, 0.0, 9, LOW, "te llega/*por correo*", "comes *in the mail*"),
    (76, 0.0, 9, LOW, "Pero nadie sabía/de quién era/*nuestro hueco*", "But nobody knew/*whose hole*/was in ours"),
    (77, 0.0, 9, LOW, "Probamos con *el gato*,/y nada", "We tried *the cat*,/and nothing"),
    (78, 0.0, 9, LOW, "Con *el alcalde*,/y tampoco", "We tried *the mayor*,/and no"),
    (79, 0.0, 9, LOW, "Y cada año/el hueco *crecía*/igual que yo", "And every year/the hole *grew*/just like me"),
    (79, 0.0, 9, LOW, "¡Tenía que ser alguien/de *mi edad*!", "It had to be/a kid *my age*!"),
    (80, 0.0, 9, LOW, "Un día llegó/una niña *sin familia*", "One day, a girl/with *no family*/came to town"),
    (80, 0.0, 9, LOW, "con una *caja*/que no soltaba", "with a *box*/she never let go of"),
    (81, 0.0, 9, LOW, "¡Y un ladrón/*se la quitó*!", "And a thief/*took it*!"),
    (82, 0.0, 9, LOW, "No sabía/con quién *se metía*", "He picked/the *wrong girl*"),
    (83, 0.0, 9, 960, "¡Yo conocía/*esa patada*!", "I knew/*that kick*!"),
    (83, 0.0, 9, 960, "¡Era la forma/*del hueco*!", "It was the shape/of *the hole*!"),
    (84, 0.0, 9, LOW, "¡La caja estaba llena/de *recortes de ella*!", "That box was full/of *cutouts of her*!"),
    (85, 0.0, 9, LOW, "Le llegaba uno *por correo*/cada año", "One came *in the mail*/every year"),
    (85, 0.0, 9, LOW, "y *nunca supo*/de dónde venían", "and she *never knew*/where from"),
    (86, 0.0, 9, LOW, "*Corrí* por nuestras fotos", "I *ran* to get our photos"),
    (87, 0.0, 9, LOW, "¡Y *encajó*!", "And *it fit*!"),
    (87, 0.0, 9, LOW, "La que nos faltaba/*era ella*", "The one we were missing/*was her*"),
    (88, 0.0, 9, LOW, "Esa noche pusimos/*otro plato*", "That night we set/*one more plate*"),
    (88, 0.0, 9, LOW, "y se quedó a vivir/*con nosotros*", "and she stayed to live/*with us*"),
    (89, 0.0, 9, LOW, "Al año siguiente,/salió *otro hueco*", "The next year,/there was *another hole*"),
    (90, 0.0, 9, LOW, "Uno *chiquito*,/en los brazos/de mi mamá", "A *tiny* one,/in my mom's arms"),
    (91, 0.0, 9, LOW, "Mándaselo al que siempre/*llega tarde* a la foto", "Send this to the one/who's *always late*/for the photo"),
]
''')
g = g.replace('''    im = Image.open(SRC / f"s{scene}" / f"{i:04d}.jpg").convert("RGB")
    t = acting(scene, i)
''', '''    t = acting(scene, i)
    im = picture(scene, i, t)
''')
g = g.replace("def frame(n):", '''# scene: from, to (seconds) with a photo in somebody's hands, a magenta hole in it
HOLES = {71: (0, 9), 73: (1.49, 9), 74: (0, 9), 75: (1.29, 9), 76: (0, 9), 87: (0, 9), 90: (0, 1.44)}
FLASH = {73: 0.55, 89: 0.5}


def through(im, back):
    """The magenta of the hole -> what the same camera saw without the photo. The white edge of the paper stays."""
    a = np.asarray(im, np.float32)
    m = np.minimum(a[..., 0], a[..., 2]) - a[..., 1]
    core = m > 150
    if core.sum() < 30:
        return im
    key = np.median(a[core], 0)
    full = np.minimum(key[0], key[2]) - key[1]
    near = np.asarray(Image.fromarray((core * 255).astype(np.uint8)).filter(ImageFilter.MaxFilter(13)).filter(ImageFilter.GaussianBlur(1.5)), np.float32) / 255
    k = np.clip((m - 8) / (full * 0.9 - 8), 0, 1) * np.clip(near * 1.6, 0, 1)
    k = k[..., None]
    front = np.clip(a - k * key, 0, 255)
    # what is left of the key's colour in the edge
    extra = np.clip(np.minimum(front[..., 0], front[..., 2]) - front[..., 1], 0, None) * (near > 0.02)
    front[..., 0] -= extra
    front[..., 2] -= extra
    # the thickness of the paper: a soft shadow inside the hole, from above on the left
    edge = Image.fromarray((k[..., 0] * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(7))
    dark = 1 - 0.5 * np.roll(1 - np.asarray(edge, np.float32) / 255, (9, 6), (0, 1))[..., None]
    b = np.asarray(back, np.float32) * dark * 0.56  # in the shade of the photo: the shape is read at once
    return Image.fromarray(np.clip(front + k * b, 0, 255).astype(np.uint8))


def still_(scene, i):
    return Image.open(SRC / f"s{scene}" / f"{i:04d}.jpg").convert("RGB")


def picture(scene, i, t):
    if scene == 83:  # above, the kick; below, the hole of the mayor's year
        top, low = still_(83, min(17, 1 + (i - 1) // 2)), still_(83, min(36, 20 + (i - 1) // 2))
        im = Image.new("RGB", (W, H), "#f6f0e2")
        z = 1 - 0.07 * min(1, i / 90)  # a slow way in
        a, b = round(W * (1 - z) / 2), round(952 * (1 - z) / 2)
        im.paste(top.crop((a, 480 + b, W - a, 480 + 952 - b)).resize((W, 952), Image.LANCZOS), (0, 0))
        im.paste(low.crop((a, 484 + b, W - a, 484 + 952 - b)).resize((W, 952), Image.LANCZOS), (0, 968))
        return im
    im = still_(scene, i)
    a, b = HOLES.get(scene, (9, 9))
    if a <= t < b:
        back = SRC / "plate" / f"s{scene}"
        im = through(im, Image.open(next(p for p in (back / f"{j:04d}.jpg" for j in (i, i - 1, i - 2)) if p.exists())).convert("RGB"))
    if scene in FLASH:
        n = round((t - FLASH[scene]) * FPS)
        if 0 <= n < 6:
            im = Image.blend(im, Image.new("RGB", im.size, "#fffdf4"), (0.92, 0.8, 0.55, 0.34, 0.18, 0.07)[n])
    return im


def frame(n):''')
g = cut(g, "def sound():", 'if __name__ == "__main__"', '''def sound():
    mix = np.zeros(int((LENGTH + 4) * SR))

    def put(t, x, v):
        i = int(t * SR)
        mix[i : i + len(x)] += v * x[: max(0, len(mix) - i)]

    def add(scene, at, x, v):
        if when(scene, at) is not None:
            put(when(scene, at), x / np.abs(x).max(), v)

    def pluck(f, s=1.6, k=3.0):
        """A small ukulele."""
        x = clock(s)
        return sum(np.sin(2 * np.pi * f * p * x) * np.exp(-x * k * p ** 0.7) / p ** 1.45 for p in range(1, 8)) * np.minimum(1, x / 0.003)

    def tone(name):
        return 440 * 2 ** (("C.D.EF.G.A.B".index(name[0]) - 9) / 12 + int(name[1]) - 4)

    def whistle(f, s):
        x = clock(s)
        return np.sin(2 * np.pi * f * x + 5 * np.sin(2 * np.pi * 5.5 * x) * np.minimum(1, x / 0.2) * 0.12) * np.minimum(1, np.minimum(x / 0.03, (s - x) / 0.08))

    def strum(a, b, chords, tune_, beat=0.25, v=0.07, lead=True):
        """Down, up, down, up, and a whistled tune of its own (note, beats)."""
        n, t = 0, a
        while t < b - 0.05:
            c = chords[(n // 8) % len(chords)]
            if n % 8 in (0, 3, 4, 6, 7):
                for j, q in enumerate(c if n % 8 in (0, 4) else c[::-1]):
                    put(t + j * 0.014, pluck(tone(q)), v * (1 if n % 8 in (0, 4) else 0.55))
            n, t = n + 1, t + beat
        t, n = a, 0
        while lead and t < b - 0.3:
            q, d = tune_[n % len(tune_)]
            if q:
                put(t, whistle(tone(q), min(d * beat * 0.92, b - t)), v * 0.42)
            n, t = n + 1, t + d * beat

    F, B, C, D = ("F3", "A3", "C4", "F4"), ("D3", "F3", "A4", "D4"), ("C3", "E3", "G3", "C4"), ("D3", "A3", "D4", "F4")
    o = None
    tune1 = (("C5", 2), ("F5", 3), ("E5", 1), ("D5", 2), (o, 1), ("C5", 2), ("A4", 3), (o, 2), ("D5", 2), ("E5", 2), ("F5", 1), ("G5", 3), ("E5", 2), ("C5", 4), (o, 2))
    tune2 = (("A5", 3), ("G5", 1), ("F5", 2), ("C5", 2), ("D5", 3), ("F5", 3), (o, 2), ("E5", 2), ("F5", 1), ("G5", 1), ("A5", 4), ("F5", 4), (o, 4))
    strum(when(71, 0.0), when(77, 0.0) - 0.3, (F, D, C, F), tune1, 0.25, 0.062)
    strum(when(77, 0.0), when(81, 0.8), (D, C, F, C), tune1[7:] + tune1[:7], 0.25, 0.055)
    # the chase and the fight: a drum and a low string, no tune
    x = clock(0.3)
    drum = np.sin(2 * np.pi * np.cumsum(52 + 90 * np.exp(-x * 30)) / SR) * np.exp(-x * 13)
    x = clock(0.12)
    stick = air(0.12, 1800, 7000) * np.exp(-x * 55)
    def beat_(a, b, step, v):
        t, n = a, 0
        while t < b - 0.02:
            put(t, drum if n % 4 in (0, 3) else stick, v * (1 if n % 4 in (0, 3) else 0.4))
            if n % 2 == 0:
                put(t, pluck(tone(("D2", "D2", "F2", "C2")[(n // 4) % 4]) * 1, 0.5, 6), v * 0.5)
            n, t = n + 1, t + step
    KICK = 4.53
    beat_(when(81, 0.95), when(82, 1.9), 0.2, 0.2)
    beat_(when(82, 2.9), when(82, KICK) - 0.35, 0.3, 0.12)
    strum(when(84, 2.5), when(86, 0.0), (D, F), ((o, 4),), 0.45, 0.045, False)
    beat_(when(86, 0.0), when(87, 0.0), 0.2, 0.16)
    strum(when(87, 0.75), LENGTH - 1.3, (F, C, D, F), tune2, 0.25, 0.07)
    for n, f in enumerate(("F3", "C4", "F4", "A4")):
        put(LENGTH - 1.3 + 0.04 * n, pluck(tone(f), 2.0, 2), 0.1)
    # what is seen
    def shutter():
        y = np.zeros(int(0.3 * SR))
        for at in (0, 0.09):
            k = knock()
            i = int(at * SR)
            y[i : i + len(k)] += k
        return y
    def paper(s):
        x = clock(s)
        return air(s, 2500, 9000) * np.exp(-x * 9) * (0.5 + 0.5 * np.sin(2 * np.pi * 23 * x) ** 2)
    for s, at in FLASH.items():
        add(s, at - 0.05, shutter(), 0.3)
        add(s, at, bell(3100, 0.5, 9), 0.03)
    for s, at, v in ((79, 0.7, 0.07), (79, 1.36, 0.07), (73, 1.5, 0.07), (74, 0.9, 0.05), (75, 0.35, 0.09), (85, 0.5, 0.06), (85, 0.7, 0.06), (75, 1.35, 0.06), (76, 1.55, 0.05), (85, 0.3, 0.07), (89, 1.2, 0.07), (90, 0.05, 0.05)):
        add(s, at, paper(0.3), v)
    for s, a, b, gap, v in ((73, 0.6, 1.45, 0.19, 0.08), (81, 1.05, 1.95, 0.17, 0.12), (86, 0.62, 0.98, 0.09, 0.14), (91, 0.05, 0.95, 0.19, 0.06)):
        for at in np.arange(a, b, gap):
            add(s, at, step_(), v)
    for at in (0.62, 1.2, 1.75):
        add(72, at, pop(), 0.07)
    add(74, 2.05, scrape(0.16), 0.08)
    add(77, 0.45, knock(), 0.12)
    add(77, 0.8, knock(), 0.09)
    add(78, 0.75, notes((392, 369.99, 349.23), 0.16, 0.6), 0.05)
    add(80, 0.0, blow(0.7), 0.08)
    add(81, 0.8, blow(0.22), 0.16)
    # the fight: 1.33 top of the jump, 1.9 lands, 4.6 the kick
    add(86, 0.25, paper(0.2), 0.09)
    add(86, 0.6, blow(0.4), 0.26)
    for at in (0.75, 1.0, 1.25):
        add(86, at, knock(), 0.07)
    add(80, 0.55, notes((587.33, 880), 0.12, 0.9), 0.05)
    for at, f in ((0.1, 660), (0.78, 880), (1.44, 1174.66)):
        add(79, at, notes((f,), 0.1, 0.6), 0.05)
    add(82, 1.0, blow(0.4), 0.2)
    add(82, 1.88, stamp(), 0.2)
    add(82, KICK - 0.16, blow(0.22), 0.3)
    add(82, KICK, boom(), 0.5)
    add(82, KICK + 0.01, knock(), 0.3)
    add(83, 0.0, boom(), 0.35)
    add(83, 0.0, bell(1174.66, 1.0, 3.5), 0.05)
    # he flies like a top, sits down, the box is his hat, a paper on his face
    add(84, 0.0, blow(0.55), 0.24)
    for n in range(4):
        add(84, 0.05 + 0.13 * n, blow(0.12), 0.1)
    add(84, 0.58, stamp(), 0.3)
    add(84, 1.15, knock(), 0.24)
    add(84, 1.9, paper(0.25), 0.1)
    for at in np.sort(np.random.default_rng(3).uniform(0.05, 1.9, 16)):
        add(84, at, paper(0.16), 0.035)
    add(87, 0.75, pop(), 0.2)
    add(87, 1.9, pop(), 0.2)
    add(87, 1.92, notes((698.46, 880, 1046.5, 1396.9), 0.07, 1.1), 0.1)
    add(88, 1.0, tin(1500), 0.12)
    add(90, 0.5, bell(2093, 0.8, 5), 0.06)
    add(90, 1.9, blow(0.45), 0.07)
    add(90, 1.45 + 0.45 + 0.62, stamp(), 0.35)
    mix = mix[: int(LENGTH * SR)]
    if VOICE.exists():
        said, rate = sf.read(VOICE)
        said = resample_poly(said, SR // rate, 1)[: len(mix)]
        said = np.pad(said, (0, len(mix) - len(said))) / np.abs(said).max() * 0.9
        loud = sosfilt(butter(1, 5, fs=SR, output="sos"), np.abs(said))  # music and effects step back while he talks
        mix = mix * (0.8 - 0.5 * np.clip(loud / 0.06, 0, 1)) + said
    sf.write(OUT / "efectos.wav", mix / max(1, np.abs(mix).max() / 0.95), SR)


''')
exec(compile(g, "montar_hueco", "exec"))
