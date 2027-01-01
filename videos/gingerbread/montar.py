"""Frames of every scene -> finished Gingerbread Pal video with Roblox's own letters (Builder Sans), its Robux symbol and its Limited label.
python montar.py FRAMES_DIR OUT_DIR IMAGES_DIR es|en [frame ...]   (with frame numbers: only those stills, for checking)
Without OUT_DIR/sync.json (voz_a_escena.py writes it) the scenes keep their own length and there is no voice."""
import json, os, re, subprocess, sys
from functools import lru_cache
from multiprocessing import Pool
from pathlib import Path
import numpy as np
import soundfile as sf
from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont
from scipy.signal import butter, resample_poly, sosfilt

SRC, OUT, PICS = map(Path, sys.argv[1:4])
LANG = sys.argv[4]
FPS, SR = 30, 48000
W, H = 1080, 1920
VOICE = OUT / "voz.wav"  # made by voz_a_escena.py, with sync.json
ORDER = [1, 2, 3, 4, 5, 12, 6, 7, 8, 9, 10, 11]
if (OUT / "sync.json").exists():
    SYNC = {x["scene"]: x for x in json.loads((OUT / "sync.json").read_text())}
else:
    SYNC, at = {}, 0
    for q in ORDER:
        n = max(int(f[:4]) for f in os.listdir(SRC / f"s{q}"))
        SYNC[q] = {"scene": q, "offset": at, "frames": n, "warp": [[0, 0], [n / FPS, n / FPS]]}
        at += n
LIST = [(s, i) for s, x in SYNC.items() for i in range(1, x["frames"] + 1)]


def acting(scene, i):
    """Second of the acting for a frame of a take."""
    T, a = (i - 1) / FPS, None
    for b in SYNC[scene]["warp"]:
        if b[0] > T + 1e-6:
            return a[1] + (b[1] - a[1]) * (T - a[0]) / (b[0] - a[0])
        a = b
    return a[1]


def when(scene, at):
    """Second of the finished video for a second of a take; None if that part was cut."""
    w = SYNC[scene]["warp"]
    for (T, a), (U, b) in zip(w, w[1:]):
        if U > T and a - 1e-6 <= at <= b + 1e-6:
            return SYNC[scene]["offset"] / FPS + T + (U - T) * (at - a) / (b - a)
    return None


LENGTH = len(LIST) / FPS
LOW, TOP = 1610, 250  # over the legs; over the sky or the arch, above the fight
# scene, from, to, centre height, text (*yellow*, / new line, {R} Robux, {L} Limited), small line under it
# What is written is what is said, while it is said.
TEXTS = [
    (1, 0.0, 1.75, LOW, "Quizás tienes un/{L}", ""),
    (1, 1.75, 3.5, LOW, "y *no lo sabes*", ""),
    (2, 0.0, 1.7, LOW, "Es el/*Gingerbread Pal*", "en español, Amigo Pan de Jengibre"),
    (2, 1.7, 3.7, LOW, "una galleta que va/en tu *hombro*", ""),
    (2, 3.7, 5.7, LOW, "y suelta *caramelos*", ""),
    (3, 0.0, 0.95, 1700, "En *2022*", ""),
    (3, 0.95, 2.7, 1700, "Roblox/lo *regalaba*", ""),
    (4, 0.0, 2.05, TOP, "Y esta Navidad/*volvió*", ""),
    (4, 2.05, 4.0, TOP, "pero por *{R}200*", ""),
    (5, 0.0, 1.2, TOP, "Días después", ""),
    (5, 1.2, 2.5, TOP, "se volvió *limited*", ""),
    (12, 0.0, 3.0, TOP, "ya solo lo venden/*otros jugadores*", ""),
    (6, 0.0, 2.0, TOP, "Se hicieron más de/*nueve millones*", "9.047.989, según el catálogo de Roblox"),
    (6, 2.0, 4.7, TOP, "ningún otro limited/tiene *tantas copias*", "contando las que ya tienen los jugadores"),
    (7, 0.0, 2.0, TOP, "Con tantas,/¿será *barato*?", ""),
    (7, 2.0, 4.5, TOP, "Hoy piden *cientos*/*de Robux {R}*", ""),
    (8, 0.0, 2.4, LOW, "por algo/que fue *gratis*", ""),
    (9, 0.0, 2.3, TOP, "Búscalo en/tu *inventario*", ""),
    (9, 2.3, 5.3, TOP, "para revenderlo/necesitas *Roblox Plus*", "la suscripción de pago de Roblox"),
    (10, 0.0, 1.7, TOP, "Si lo tienes,/*¿lo vendes*", ""),
    (10, 1.7, 3.5, TOP, "o te *lo quedas?*", ""),
    (11, 0.0, 1.4, LOW, "¿No lo tienes?", ""),
    (11, 1.4, 2.35, LOW, "En *Sale Place*", ""),
    (11, 2.35, 4.2, LOW, "te lo pruebas/*gratis*", ""),
    (11, 4.2, 6.3, LOW, "Búscalo/en *Roblox*", ""),
]
CARD_EN = "the Roblox store on January 1"
# Real pictures that float over the actors: scene, from, to, file, crop, width, centre height, tilt, label, marker (box in the crop, second)
CARDS = [
    (7, 2.0, 4.5, "tienda.png", None, 1000, 1470, -1.5, "la tienda de Roblox el 1 de enero", ((378, 98, 768, 232), 2.3)),
    (11, 1.4, 6.3, "icono.png", None, 290, 235, -2, "Sale Place", None),
]
if LANG == "en":
    SAY = [("You might own a/{L}", ""), ("and *not even*/*know it*", ""), ("It's the/*Gingerbread Pal*", ""), ("a cookie that sits/on your *shoulder*", ""), ("and drops *candy*", ""),
           ("In *2022*", ""), ("Roblox gave it/away for *free*", ""), ("And this Christmas/it *came back*", ""), ("but for *{R}200*", ""), ("Days later", ""), ("it went *limited*", ""),
           ("now only *other*/*players* sell it", ""), ("Over *nine million*/were made", "9,047,989 copies, Roblox catalog"), ("No other limited has/that *many copies*", "counting copies players already own"),
           ("With that many,/is it *cheap*?", ""), ("Today, sellers want/*hundreds of Robux {R}*", ""), ("for something/that was *free*", ""), ("Check your/*inventory*", ""),
           ("To resell it,/you need *Roblox Plus*", "Roblox's paid subscription"), ("If you have it,/would you *sell it*", ""), ("or *keep it?*", ""), ("Don't have it?", ""), ("In *Sale Place*", ""),
           ("you can try it on/for *free*", ""), ("Search for it/on *Roblox*", "")]
    assert len(SAY) == len(TEXTS)
    TEXTS = [(*t[:4], *q) for t, q in zip(TEXTS, SAY)]
    CARDS[0] = (7, 2.0, 4.5, *CARDS[0][3:8], CARD_EN, CARDS[0][9])
if VOICE.exists():  # with the voice, each text comes in with its first word: (line, word)
    FIRST = {"es": "0,0 0,4 1,0 1,4 1,11 2,0 2,2 3,0 3,4 4,0 4,2 5,0 6,0 7,0 8,0 9,0 10,0 11,0 12,0 13,0 13,5 14,0 14,3 14,6 14,10",
             "en": "0,0 0,5 1,0 1,4 1,11 2,0 2,2 3,0 3,6 4,0 4,2 5,0 6,0 7,0 8,0 9,0 10,0 11,0 12,0 13,0 13,8 14,0 14,3 14,6 14,13"}[LANG].split()
    came = [max(0, SYNC[t[0]]["said"][w] - 0.06) for t, w in zip(TEXTS, FIRST)]
    came = [0 if k == 0 or TEXTS[k - 1][0] != t[0] else came[k] for k, t in enumerate(TEXTS)]
    TEXTS = [(t[0], came[k], came[k + 1] if k + 1 < len(TEXTS) and TEXTS[k + 1][0] == t[0] else 99, *t[3:]) for k, t in enumerate(TEXTS)]
    CARDS = [(c[0], next(t[1] for t in TEXTS if t[0] == c[0] and t[1] > 0.5), *c[2:]) for c in CARDS]
FONTS = Path(os.environ.get("ROBLOX_FONTS", "/mnt/user-data/uploads/fonts"))  # BuilderSans, from the person's own Roblox Studio; not kept here
SIGNS = {"{R}": ("robux-blanco.png", 0.84), "{L}": ("limited-u.png", 1.05)}  # Roblox's own, and their height in letters


@lru_cache(None)
def sign(name, size, color):
    f, z = SIGNS[name]
    im = Image.open(PICS / f).convert("RGBA")
    h = round(size * z)
    im = im.resize((round(im.width * h / im.height), h), Image.LANCZOS)
    if name == "{R}":
        flat = Image.new("RGBA", im.size, color)
        flat.putalpha(im.getchannel("A"))
        im = flat
    return im


def pieces(line):
    """A line of text -> (words or sign, color)."""
    for part in re.split(r"(\*[^*]+\*)", line):
        color = "#FFD42A" if part[:1] == "*" else "white"
        for q in re.split(r"(\{[RL]\})", part.strip("*")):
            if q:
                yield q, color


@lru_cache(None)
def card(text, small):
    lines = [list(pieces(l)) for l in text.split("/")]
    size, top = 116, 930

    def long(q, f, size):
        return sign(q, size, "white").width + size * 0.14 if q in SIGNS else f.getlength(q)

    while max(sum(long(q, f, size) for q, _ in l) for l in lines if (f := ImageFont.truetype(str(FONTS / "BuilderSans-ExtraBold.otf"), size))) > top:
        size -= 2
    f = ImageFont.truetype(str(FONTS / "BuilderSans-ExtraBold.otf"), size)
    step = int(size * 1.08)
    tall = step * len(lines) + (76 if small else 0) + 90
    ink = Image.new("RGBA", (W, tall))
    d = ImageDraw.Draw(ink)
    for turn in (0, 1):  # every outline first, then the letters
        for n, parts in enumerate(lines):
            x = (W - sum(long(q, f, size) for q, _ in parts)) / 2
            base = 30 + n * step + round(size * 0.86)
            for q, color in parts:
                if q in SIGNS:
                    im = sign(q, size, color)
                    place = (round(x), round(base - size * 0.35 - im.height / 2))
                    if turn:
                        ink.alpha_composite(im, place)
                    else:
                        edge = Image.new("L", ink.size)
                        edge.paste(im.getchannel("A"), place)
                        ink.paste("#0b1020", mask=edge.filter(ImageFilter.MaxFilter(17)))
                else:
                    d.text((x, base), q, font=f, fill=color if turn else "#0b1020", stroke_width=0 if turn else 9, stroke_fill="#0b1020", anchor="ls")
                x += long(q, f, size)
    if small:
        g = ImageFont.truetype(str(FONTS / "BuilderSans-Bold.otf"), 50)
        d.text((W / 2, 30 + len(lines) * step + 40), small, font=g, fill="white", stroke_width=6, stroke_fill="#0b1020", anchor="mm")
    shade = Image.new("RGBA", ink.size)
    shade.putalpha(ink.getchannel("A").filter(ImageFilter.GaussianBlur(9)).point(lambda v: int(v * 0.55)))
    return Image.alpha_composite(shade, ink), step * len(lines)


@lru_cache(None)
def picture(k, marked):
    file, crop, wide, tilt, label, marker = [CARDS[k][i] for i in (3, 4, 5, 7, 8, 9)]
    im = Image.open(PICS / file).convert("RGBA")
    if crop:
        im = im.crop(crop)
    back = Image.new("RGBA", im.size, "#ffffff" if "tienda" in file else "#232527")
    im = Image.alpha_composite(back, im)
    z = wide / im.width
    im = im.resize((wide, round(im.height * z)), Image.LANCZOS)
    if marked:
        a, b, c, e = [v * z for v in marker[0]]
        pen = Image.new("RGB", im.size, "white")
        ImageDraw.Draw(pen).rounded_rectangle((a, b, a + (c - a) * marked / 4, e), 8, fill="#ffe14d")
        im = ImageChops.multiply(im.convert("RGB"), pen).convert("RGBA")
    big = Image.new("RGBA", (im.width + 80, im.height + 150))
    mask = Image.new("L", big.size)
    ImageDraw.Draw(mask).rounded_rectangle((40, 40, 40 + im.width, 40 + im.height), 28, fill=255)
    big.putalpha(mask.filter(ImageFilter.GaussianBlur(16)).point(lambda v: int(v * 0.6)))
    sheet = Image.new("RGBA", big.size)
    sheet.paste(im, (40, 40))
    sheet.putalpha(mask)
    big = Image.alpha_composite(big, sheet)
    g = ImageFont.truetype(str(FONTS / "BuilderSans-Bold.otf"), 48)
    ImageDraw.Draw(big).text((big.width / 2, 40 + im.height + 42), label, font=g, fill="white", stroke_width=5, stroke_fill="#0b1020", anchor="mm")
    return big.rotate(tilt, Image.BICUBIC, expand=True)


def frame(n):
    scene, i = LIST[n]
    im = Image.open(SRC / f"s{scene}" / f"{i:04d}.jpg").convert("RGB")
    t = acting(scene, i)
    for j, (s, a, b, *_, y, _, _, marker) in enumerate(CARDS):
        if s != scene or not a <= t + 1e-6 < b:
            continue
        age = (t - a) * FPS
        c = picture(j, max(0, min(4, int((t - marker[1]) * FPS) + 1)) if marker else 0)
        z = (0.8, 1.04, 1.01)[int(age + 1e-6)] if age < 2.9 else 1 + 0.03 * (t - a) / (b - a)
        c = c.resize((round(c.width * z), round(c.height * z)), Image.BICUBIC)
        im.paste(c, ((W - c.width) // 2, round(y - c.height / 2 - (60, 0)[age >= 0.9])), c)
    for s, a, b, y, text, small in TEXTS:
        if s != scene or not a <= t + 1e-6 < b:
            continue
        c, tall = card(text, small)
        age = (t - a) * FPS
        z = 1 if n < 3 else (0.86, 1.05, 1.02, 1)[min(3, int(age + 1e-6))]
        if z != 1:
            c = c.resize((int(c.width * z), int(c.height * z)), Image.LANCZOS)
        im.paste(c, ((W - c.width) // 2, int(y - (30 + tall / 2) * z)), c)
    return im


def raw(n):
    return frame(n).tobytes()


# ---------- Sounds, all computed here: no recordings, nobody else's rights ----------
rng = np.random.default_rng(5)
clock = lambda s: np.arange(int(s * SR)) / SR
curve = lambda x, *p: np.interp(x, p[::2], p[1::2])


def band(x, lo, hi):
    return sosfilt(butter(2, [lo, hi], "bandpass", fs=SR, output="sos"), x)


def air(s, lo, hi):
    x = band(rng.normal(size=int(s * SR)), lo, hi)
    return x / np.abs(x).max()


def fire(s):
    """Low roar that breathes, and dry crackles."""
    x = clock(s)
    roar = air(s, 60, 420) * (0.7 + 0.3 * np.interp(x, np.arange(0, s + 0.3, 0.11), rng.random(len(np.arange(0, s + 0.3, 0.11)))))
    crack = np.zeros(len(x))
    for at in rng.uniform(0, max(0.01, s - 0.03), int(s * 16)):
        c = clock(0.02)
        c = rng.normal(size=len(c)) * np.exp(-c * rng.uniform(250, 700)) * rng.uniform(0.1, 1) ** 2
        i = int(at * SR)
        crack[i : i + len(c)] += c[: len(crack) - i]
    crack = band(crack, 1200, 9000)
    edge = np.minimum(1, np.minimum(x / 0.06, (s - x) / 0.06))
    return (0.75 * roar + 0.9 * crack / (np.abs(crack).max() + 1e-9)) * np.clip(edge, 0, 1)


def ignite():
    x = clock(0.7)
    return (air(0.7, 90, 900) + 0.5 * air(0.7, 900, 4000)) * curve(x, 0, 0, 0.12, 1, 0.3, 0.55, 0.7, 0)


def out_():
    """A flame put out: short puff and a falling note."""
    x = clock(0.32)
    f = 520 * np.exp(-x * 5)
    return 0.7 * air(0.32, 700, 6000) * np.exp(-x * 14) + 0.6 * np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-x * 12)


def pop():
    x = clock(0.09)
    return np.sin(2 * np.pi * np.cumsum(420 + 5200 * x) / SR) * np.exp(-x * 45) * np.minimum(1, x / 0.002)


def blow(s):
    x = clock(s)
    return air(s, 500, 2600) * np.sin(np.pi * x / s) ** 0.8


def boom():
    x = clock(0.6)
    return np.sin(2 * np.pi * np.cumsum(50 + 110 * np.exp(-x * 22)) / SR) * np.exp(-x * 8) + 0.6 * air(0.6, 200, 3500) * np.exp(-x * 9)


def cough():
    out = np.zeros(int(0.4 * SR))
    for at, g in ((0, 1), (0.17, 0.6)):
        x = clock(0.15)
        v = sum(np.sin(2 * np.pi * (165 - 180 * x) * k * x) / k for k in range(1, 9))
        c = g * (0.5 * v + 0.9 * air(0.15, 600, 2600)) * np.exp(-x * 26) * np.minimum(1, x / 0.006)
        out[int(at * SR) : int(at * SR) + len(c)] += c
    return out


def bell(f, s=0.9, k=5):
    x = clock(s)
    return sum(g * np.sin(2 * np.pi * f * p * x) * np.exp(-x * (k + 2 * p)) for p, g in ((1, 1), (2.76, 0.4), (5.4, 0.18))) * np.minimum(1, x / 0.001)


def notes(fs, gap, s=0.8):
    out = np.zeros(int((gap * len(fs) + s) * SR))
    for n, f in enumerate(fs):
        b = bell(f, s)
        out[int(n * gap * SR) : int(n * gap * SR) + len(b)] += b
    return out


def stamp():
    x = clock(0.35)
    out = np.sin(2 * np.pi * np.cumsum(60 + 90 * np.exp(-x * 40)) / SR) * np.exp(-x * 14) + 0.5 * air(0.35, 300, 4000) * np.exp(-x * 60)
    return out


def clang():
    """Two blades: uneven high partials, short."""
    x = clock(0.5)
    return sum(g * np.sin(2 * np.pi * f * x) * np.exp(-x * k) for f, g, k in ((1870, 1, 9), (2790, 0.8, 12), (4130, 0.6, 16), (5660, 0.4, 22), (7350, 0.25, 30))) + 0.7 * air(0.5, 2500, 9000) * np.exp(-x * 60)


def ice():
    """Freezing: many tiny bells that climb."""
    out = np.zeros(int(1.2 * SR))
    for n, at in enumerate(np.linspace(0, 0.5, 14)):
        b = bell(1500 * 1.09 ** n * rng.uniform(0.97, 1.03), 0.4, 10)
        out[int(at * SR) : int(at * SR) + len(b)] += b * (0.5 + n / 20)
    return out


def smash():
    """The ice breaks: noise and falling pieces of glass."""
    out = np.zeros(int(1.4 * SR))
    x = clock(0.3)
    out[: len(x)] += 2.2 * air(0.3, 900, 9000) * np.exp(-x * 20)
    for _ in range(34):
        b = bell(rng.uniform(2200, 6500), 0.25, 16) * rng.uniform(0.1, 0.5)
        i = int(rng.exponential(0.22) * SR)
        b = b[: max(0, len(out) - i)]
        out[i : i + len(b)] += b
    return out


def fall(s, a, b):
    """A cartoon whistle from one note to another."""
    x = clock(s)
    return np.sin(2 * np.pi * np.cumsum(np.geomspace(a, b, len(x))) / SR) * np.sin(np.pi * x / s) ** 0.5


def candy():
    return notes((1318.5, 1760), 0.05, 0.5)


def tune(s):
    """A music box waltz in G, its own melody, over soft plucked chords."""
    out = np.zeros(int((s + 4) * SR))
    beat = 0.42
    song = [(587.33, 0, 493.88), (523.25, 587.33, 659.25), (587.33, 0, 392), (440, 0, 0), (493.88, 0, 587.33), (783.99, 739.99, 659.25), (587.33, 493.88, 440), (392, 0, 0)]
    chords = [(98, 246.94, 293.66), (130.81, 261.63, 329.63), (98, 246.94, 293.66), (146.83, 220, 369.99), (82.41, 246.94, 329.63), (130.81, 261.63, 329.63), (146.83, 220, 261.63), (98, 246.94, 293.66)]

    def pluck(f, k):
        x = clock(0.9)
        return sum(np.sin(2 * np.pi * f * p * x) * np.exp(-x * k * p ** 0.7) / p ** 1.6 for p in (1, 2, 3, 4)) * np.minimum(1, x / 0.004)

    def put(at, x, g):
        i = int(at * SR)
        out[i : i + len(x)] += g * x[: max(0, len(out) - i)]

    for bar in range(int(s / (3 * beat)) + 1):
        root, third, fifth = chords[bar % 8]
        put(bar * 3 * beat, pluck(root, 4), 0.8)
        for n in (1, 2):
            put((bar * 3 + n) * beat, pluck(third, 8), 0.28)
            put((bar * 3 + n) * beat, pluck(fifth, 8), 0.28)
        for n, f in enumerate(song[bar % 8]):
            if f:
                put((bar * 3 + n) * beat, bell(f * 2, 1.1, 3.5), 0.3)
    return out[: int(s * SR)] / np.abs(out).max()


def sound():
    mix = np.zeros(int((LENGTH + 2) * SR))

    def add(scene, at, x, gain):
        at = when(scene, at)
        if at is None:
            return
        i = int(at * SR)
        x = x / np.abs(x).max() * gain
        mix[i : i + len(x)] += x[: len(mix) - i]

    x = np.arange(len(mix)) / SR
    # the music stops when the price lands and when the cookies bury him, and comes back
    level = np.full(len(x), 0.9)
    for a, b in ((when(5, 0.9), when(12, 0)), (when(6, 1.1), when(7, 0)), (when(7, 2.0), when(8, 0.2))):
        level = np.minimum(level, curve(x, 0, 0.9, a, 0.9, a + 0.1, 0.12, b, 0.12, b + 0.3, 0.9))
    level *= curve(x, LENGTH - 0.4, 1, LENGTH, 0.45)
    mix[: int(LENGTH * SR)] += tune(LENGTH) * level[: int(LENGTH * SR)] * 0.2
    for at in (0.42, 0.85, 1.22, 1.62):  # hats out of the box
        add(1, at, blow(0.3), 0.22)
        add(1, at, fall(0.25, 500, 900), 0.05)
    add(1, 2.3, notes((783.99, 987.77, 1174.66, 1567.98), 0.06, 0.9), 0.2)  # here it is
    add(2, 1.9, fall(0.55, 700, 1300), 0.09)
    add(2, 2.46, pop(), 0.3)
    add(2, 2.5, candy(), 0.14)
    add(2, 3.75, notes((1318.5, 1567.98, 1975.5, 2637), 0.07, 0.6), 0.14)
    add(3, 0.3, blow(0.4), 0.15)  # the present comes down
    add(3, 0.87, stamp(), 0.4)
    add(3, 1.0, notes((783.99, 1046.5, 1318.5), 0.07, 0.8), 0.17)
    add(4, 0.38, pop(), 0.3)
    add(4, 0.4, candy(), 0.1)
    add(4, 1.86, blow(0.25), 0.15)
    add(4, 2.1, stamp(), 0.4)
    add(4, 2.12, notes((2093, 2637), 0.07, 0.8), 0.14)
    add(5, 1.0, blow(0.3), 0.18)
    add(5, 1.3, stamp(), 0.45)
    add(5, 1.32, bell(880), 0.18)
    for q in rng.uniform(0.35, 3.4, 150):  # it rains cookies: each one knocks
        add(6, q, pop() if rng.random() < 0.6 else stamp()[: int(0.12 * SR)], 0.038 + 0.1 * rng.random())
    add(6, 1.0, air(2.6, 200, 2200) * np.sin(np.pi * np.linspace(0, 1, int(2.6 * SR))), 0.12)
    add(6, 4.0, pop(), 0.35)
    add(6, 4.05, notes((1046.5, 1318.5), 0.08, 0.6), 0.13)
    add(7, 2.0, blow(0.28), 0.2)
    add(7, 2.3, stamp(), 0.4)
    add(7, 2.32, notes((2093, 2637), 0.07, 0.8), 0.13)
    add(8, 0.9, notes((311.13, 233.08), 0.18, 0.6), 0.15)
    for at in (0.1, 0.45):
        add(9, at, air(0.14, 2500, 8000) * np.hanning(int(0.14 * SR)), 0.06)  # his finger on the paper
    add(9, 1.0, pop(), 0.25)
    add(9, 1.02, notes((783.99, 1046.5), 0.08, 0.7), 0.16)
    add(10, 0.5, blow(0.5), 0.07)
    add(10, 2.2, notes((659.25, 783.99, 1046.5), 0.08, 0.8), 0.16)
    add(11, 1.5, notes((783.99, 1046.5, 1318.5), 0.07, 0.8), 0.17)
    for at, f in ((2.6, 987.77),):
        add(11, at, pop(), 0.2)
        add(11, at, bell(f), 0.12)
    # the lives behind the host (actor.luau, back[]), far away and in real seconds
    BACK = [(3, 0.55, blow(0.3), 0.05), (4, 0.92, clang(), 0.17), (4, 1.42, blow(0.22), 0.1), (4, 1.95, clang(), 0.17), (4, 2.18, boom(), 0.13), (4, 3.0, ice(), 0.15),
            (5, 0.3, blow(0.2), 0.1), (5, 0.45, smash(), 0.3), (12, 0.66, clang(), 0.17), (12, 1.0, blow(0.2), 0.08), (12, 1.22, clang(), 0.17), (12, 1.6, ice(), 0.15),
            (12, 2.12, smash(), 0.3), (11, 4.3, fall(0.3, 500, 900), 0.05)]
    for s, sec, y, gain in BACK:
        i = int((when(s, sec) or 0) * SR)
        mix[i : i + len(y)] += (y / np.abs(y).max() * gain)[: len(mix) - i]
    for s, at, *_ in TEXTS:
        if when(s, at):
            add(s, at, pop(), 0.05)
    mix = mix[: int(LENGTH * SR)]
    if not VOICE.exists():
        sf.write(OUT / "efectos.wav", mix / max(1, np.abs(mix).max() / 0.95), SR)
        return
    said, rate = sf.read(VOICE)
    said = resample_poly(said, SR // rate, 1)[: len(mix)]
    said = np.pad(said, (0, len(mix) - len(said))) / np.abs(said).max() * 0.9
    loud = sosfilt(butter(1, 5, fs=SR, output="sos"), np.abs(said))  # music and effects step back while he talks
    mix = mix * (0.8 - 0.5 * np.clip(loud / 0.06, 0, 1)) + said
    sf.write(OUT / "efectos.wav", mix / max(1, np.abs(mix).max() / 0.95), SR)


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    if len(sys.argv) > 5:
        for n in map(int, sys.argv[5:]):
            frame(n).save(OUT / f"p{n:04d}.jpg")
        sys.exit()
    sound()
    full = OUT / f"Gingerbread-Pal-{LANG}-{'CON' if VOICE.exists() else 'SIN'}-VOZ.mp4"
    p = subprocess.Popen(["ffmpeg", "-nostdin", "-y", "-v", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(FPS), "-i", "-", "-i", str(OUT / "efectos.wav"), "-af", "loudnorm=I=-16:TP=-1.5:LRA=11", "-ar", "48000", "-c:v", "libx264", "-preset", "medium", "-crf", "17", "-pix_fmt", "yuv420p", "-colorspace", "bt709", "-color_primaries", "bt709", "-color_trc", "bt709", "-c:a", "aac", "-b:a", "192k", "-shortest", "-movflags", "+faststart", str(full)], stdin=subprocess.PIPE)
    with Pool() as pool:
        for data in pool.imap(raw, range(len(LIST)), 8):
            p.stdin.write(data)
    p.stdin.close()
    p.wait()
    subprocess.run(["ffmpeg", "-nostdin", "-y", "-v", "error", "-i", str(full), "-vf", "scale=540:-2:flags=lanczos", "-c:v", "libx264", "-preset", "slow", "-b:v", "480k", "-maxrate", "900k", "-bufsize", "1800k", "-c:a", "aac", "-b:a", "80k", "-movflags", "+faststart", str(OUT / f"Gingerbread-Pal-{LANG}-LIGERA.mp4")], check=True)
