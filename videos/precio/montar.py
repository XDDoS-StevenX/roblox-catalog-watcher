"""Frames of every scene -> finished "The price you see can be a lie" video, with Roblox's own letters (Builder Sans), its Robux symbol and its Limited label.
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
ORDER = list(range(1, 11))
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
LOW = 1610  # over the legs
# scene, from, to, centre height, text (*yellow*, / new line, {R} Robux, {L} Limited), small line under it
# What is written is what is said, while it is said.
TEXTS = [
    (1, 0.0, 1.45, LOW, "El precio que ves", ""),
    (1, 1.45, 3.3, LOW, "puede ser/*mentira*", ""),
    (2, 0.0, 2.1, LOW, "El *precio promedio*/de este casco {L}", "Black Iron Warhelm of Pwnage"),
    (2, 2.1, 4.3, LOW, "es de unos/*5,800 Robux {R}*", "el 1 de enero, en la tienda de Roblox"),
    (3, 0.0, 1.3, LOW, "¿Y si alguien paga", ""),
    (3, 1.3, 3.8, LOW, "*{R}100,000*/por uno?", "ejemplo inventado"),
    (4, 0.0, 1.5, LOW, "Con esa/*sola venta*", "siguiendo el ejemplo"),
    (4, 1.5, 4.3, LOW, "el promedio sube a/*más del doble*", "en el ejemplo, queda en 2.6 veces lo que era"),
    (5, 0.0, 1.2, 1660, "Pero el casco", ""),
    (5, 1.2, 3.5, 1660, "sigue siendo/*el mismo*", ""),
    (6, 0.0, 2.3, LOW, "A esto le dicen/*\"projected\"*", ""),
    (6, 2.3, 4.9, LOW, "un promedio/*inflado*", ""),
    (7, 0.0, 2.3, LOW, "A veces lo hacen/*a propósito*", ""),
    (7, 2.3, 4.7, LOW, "para que/*pagues de más*", ""),
    (8, 0.0, 1.4, 1750, "Antes de comprar", ""),
    (8, 1.4, 3.7, 1740, "mira la *gráfica*/*de precios*", ""),
    (9, 0.0, 1.8, 1750, "¿Un pico solo?", ""),
    (9, 1.8, 4.3, LOW, "*Desconfía*", ""),
    (10, 0.0, 1.6, LOW, "¿Tú lo habrías/*notado?*", ""),
    (10, 1.6, 3.7, LOW, "Ponte a prueba en/*Spot the Scam*", ""),
    (10, 3.7, 6.4, LOW, "*gratis*, en/*Sale Place*", "búscalo en Roblox"),
]
CHART = ("Precio promedio por día", "últimos 180 días, página de Roblox, 1 de enero", "ejemplo: se sale")
# Real pictures that float over the actors: scene, from, to, file, crop, width, centre height, tilt, label, marker (box in the crop, second)
CARDS = [
    (10, 1.6, 3.7, "scam.png", None, 1000, 510, -1.5, "Spot the Scam, un juego de Sale Place", None),
    (10, 3.7, 6.4, "icono.png", None, 400, 560, -2, "Sale Place", None),
]
if LANG == "en":
    SAY = [("The price you see", ""), ("can be/*a lie*", ""), ("The *average price*/of this helmet {L}", "Black Iron Warhelm of Pwnage"), ("is about/*5,800 Robux {R}*", "January 1, Roblox store"),
           ("What if someone pays", ""), ("*{R}100,000*/for one?", "made-up example"), ("With that/*single sale*", "same example"), ("the average/*more than doubles*", "in the example, 2.6 times what it was"),
           ("But the helmet", ""), ("is still/*the same*", ""), ("People call this/*\"projected\"*", ""), ("an *inflated*/average", ""), ("Some do it/*on purpose*", ""), ("so you/*overpay*", ""),
           ("Before you buy", ""), ("check the/*price chart*", ""), ("Just one spike?", ""), ("*Be suspicious*", ""), ("Would *you*/have noticed?", ""), ("Test yourself in/*Spot the Scam*", ""), ("*free*, in/*Sale Place*", "search for it on Roblox")]
    assert len(SAY) == len(TEXTS)
    TEXTS = [(*t[:4], *q) for t, q in zip(TEXTS, SAY)]
    CHART = ("Average price per day", "last 180 days, Roblox page, January 1", "example: off the chart")
    CARDS[0] = (*CARDS[0][:8], "Spot the Scam, a game in Sale Place", None)
if VOICE.exists():
    sys.exit("write the first word of each text here before using the voice")
# The helmet's real chart, read point by point on its Roblox page: x of 863, y of 83 (10,000 at 0, 2,500 at 83)
LINE = [float(v) for v in """-6,44.3 4,47.9 9,45.4 13,45.4 33,45.5 52,50.4 57,52.4 66,49.8 76,55.3 80,53.7 119,63.2 124,52.2 143,50.9 148,50.9 152,55.3 162,54.0 172,50.9 186,46.5 196,60.9 200,60.9 205,66.4 210,61.7 215,46.5 224,48.7 229,46.5 263,27.7 277,31.8 306,50.6 315,49.8 325,59.8 335,66.4 339,55.4 349,60.9 368,53.1 373,51.5 378,39.4 397,42.6 402,42.2 421,54.0 430,49.2 483,54.2 488,53.1 531,58.9 565,59.8 584,55.3 589,46.5 603,44.3 613,44.3 641,47.6 651,49.8 656,31.6 665,55.3 733,49.8 742,49.8 800,53.1 809,55.3 824,55.3 828,52.8 833,49.8 838,53.1 848,34.3 852,33.4 857,32.1""".replace(",", " ").split()]
LINE = list(zip(LINE[::2], LINE[1::2]))
SPIKE = 1.0  # the made-up sale, second of scene 9
FONTS = Path(os.environ.get("ROBLOX_FONTS", "/mnt/user-data/uploads/fonts"))  # BuilderSans, from the person's own Roblox Studio; not kept here
SIGNS = {"{R}": ("robux-blanco.png", 0.84), "{L}": ("limited.png", 1.05)}  # Roblox's own, and their height in letters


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


@lru_cache(3)
def graph(drawn, spike):
    """The price chart as a white card, 1000 px wide. drawn, spike: 0 to 20."""
    w, h, k = 1000, 560, 2
    big = Image.new("RGB", (w * k, h * k), "white")
    d = ImageDraw.Draw(big)
    f = lambda z, b="Bold": ImageFont.truetype(str(FONTS / f"BuilderSans-{b}.otf"), z * k)
    x0, x1, y0, y1 = 138, 975, 150, 480
    d.text((34 * k, 48 * k), CHART[0], font=f(50, "ExtraBold"), fill="#191b1d", anchor="lm")
    d.text((34 * k, 98 * k), CHART[1], font=f(32), fill="#5a5f66", anchor="lm")
    for v in (2500, 5000, 7500, 10000):
        y = y1 - (v - 2500) / 7500 * (y1 - y0)
        d.line((x0 * k, y * k, x1 * k, y * k), fill="#e0e2e5", width=2 * k)
        d.text(((x0 - 14) * k, y * k), f"{v:,}", font=f(30), fill="#5a5f66", anchor="rm")
    for n, q in ((0, "07/13"), (4, "09/07"), (8, "11/02"), (12, "12/28")):
        d.text(((x0 + 20 + n * 62.3) * k, 516 * k), q, font=f(30), fill="#5a5f66", anchor="mm")
    at = [((x0 + (x + 6) / 869 * (x1 - x0)) * k, (y0 + y / 83 * (y1 - y0)) * k) for x, y in LINE]
    far = at[0][0] + (at[-1][0] - at[0][0]) * drawn / 20
    seen = [p for p in at if p[0] <= far]
    d.line(seen, fill="#02b757", width=7 * k, joint="curve")
    if spike:
        x, y = 205 * k, np.interp(205 * k, *zip(*at))
        top = y + (-20 * k - y) * spike / 20
        d.polygon(((x - 13 * k, y), (x, top), (x + 13 * k, y)), fill="#e8352c")
        if spike > 12:
            d.rounded_rectangle((230 * k, 128 * k, 485 * k, 222 * k), 14 * k, fill="#e8352c")
            im = sign("{R}", 46 * k, "white")
            big.paste(im, (245 * k, round(160 * k - im.height / 2)), im)
            d.text((295 * k, 160 * k), "100,000", font=f(46, "ExtraBold"), fill="white", anchor="lm")
            d.text((357 * k, 200 * k), CHART[2], font=f(32), fill="white", anchor="mm")
    sheet = big.resize((w, h), Image.LANCZOS)
    out = Image.new("RGBA", (w + 80, h + 80))
    mask = Image.new("L", out.size)
    ImageDraw.Draw(mask).rounded_rectangle((40, 40, 40 + w, 40 + h), 28, fill=255)
    out.putalpha(mask.filter(ImageFilter.GaussianBlur(16)).point(lambda v: int(v * 0.6)))
    top = Image.new("RGBA", out.size)
    top.paste(sheet, (40, 40))
    top.putalpha(mask)
    return Image.alpha_composite(out, top)


def frame(n):
    scene, i = LIST[n]
    im = Image.open(SRC / f"s{scene}" / f"{i:04d}.jpg").convert("RGB")
    t = acting(scene, i)
    if (scene == 8 and t >= 1.35) or (scene == 9 and t < 4.0):
        age = (t - 1.35) * FPS if scene == 8 else 99
        ease = lambda u: round(20 * (1 - (1 - max(0, min(1, u))) ** 2))
        c = graph(ease((t - 1.45) / 1.1) if scene == 8 else 20, ease((t - SPIKE) / 0.3) if scene == 9 else 0)
        z = (0.8, 1.03, 1.01)[int(age + 1e-6)] if age < 2.9 else 1
        if scene == 9 and t > 3.8:
            z = 1 - (t - 3.8) * 0.6
        c = c.resize((round(c.width * z), round(c.height * z)), Image.BICUBIC) if z != 1 else c
        im.paste(c, ((W - c.width) // 2, round(520 - c.height / 2 - (600 * ((t - 3.8) / 0.2) ** 2 if scene == 9 and t > 3.8 else 0))), c)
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


def pop():
    x = clock(0.09)
    return np.sin(2 * np.pi * np.cumsum(420 + 5200 * x) / SR) * np.exp(-x * 45) * np.minimum(1, x / 0.002)


def blow(s):
    x = clock(s)
    return air(s, 500, 2600) * np.sin(np.pi * x / s) ** 0.8


def boom():
    x = clock(0.6)
    return np.sin(2 * np.pi * np.cumsum(50 + 110 * np.exp(-x * 22)) / SR) * np.exp(-x * 8) + 0.6 * air(0.6, 200, 3500) * np.exp(-x * 9)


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


def fall(s, a, b):
    """A cartoon whistle from one note to another."""
    x = clock(s)
    return np.sin(2 * np.pi * np.cumsum(np.geomspace(a, b, len(x))) / SR) * np.sin(np.pi * x / s) ** 0.5


def coins(n=7):
    out = np.zeros(int(0.9 * SR))
    for at in np.cumsum(rng.uniform(0.02, 0.09, n)):
        b = bell(rng.uniform(2600, 4200), 0.3, 14) * rng.uniform(0.4, 1)
        i = int(at * SR)
        out[i : i + len(b)] += b[: len(out) - i]
    return out


def step_():
    x = clock(0.12)
    return air(0.12, 150, 1400) * np.exp(-x * 45)


def creak(s, f=190):
    """Wood that bends: a rough, slow note."""
    x = clock(s)
    f = f * (1 + 0.25 * np.sin(np.pi * x / s))
    saw = 2 * ((np.cumsum(f) / SR) % 1) - 1
    return band(saw * (0.6 + 0.4 * rng.normal(size=len(x))), 300, 2400) * np.sin(np.pi * x / s)


def tune(s):
    """A market in the square: a small lute and a hand drum in D dorian, its own melody."""
    out = np.zeros(int((s + 4) * SR))
    beat = 0.33
    N = {n: 293.66 * 2 ** (q / 12) for n, q in zip("DEFGABCdefg", (0, 2, 3, 5, 7, 9, 10, 12, 14, 15, 17))}
    song = "D.FGA.d. C.AGA... G.ABC.A. G.FEF... D.FGA.d. e.dCA... G.FEF.D. E.CED...".split()
    roots = ("DA", "CG", "GD", "FC", "DA", "CG", "GD", "DA")

    def pluck(f, k, soft=1.3):
        x = clock(0.8)
        return sum(np.sin(2 * np.pi * f * p * x) * np.exp(-x * k * p ** 0.6) / p ** soft for p in range(1, 7)) * np.minimum(1, x / 0.003)

    def put(at, x, g):
        i = int(at * SR)
        out[i : i + len(x)] += g * x[: max(0, len(out) - i)]

    for bar in range(int(s / (4 * beat)) + 1):
        a, b = roots[bar % 8]
        put(bar * 4 * beat, pluck(N[a] / 4, 4), 0.7)
        put((bar * 4 + 2) * beat, pluck(N[b] / 4, 5), 0.5)
        for n in (0, 1.5, 2.5, 3):
            x = clock(0.16)
            put((bar * 4 + n) * beat, np.sin(2 * np.pi * np.cumsum(90 + 110 * np.exp(-x * 60)) / SR) * np.exp(-x * 28), 0.55 if n == 0 else 0.3)
        for n in (1, 3):
            put((bar * 4 + n) * beat, air(0.05, 4000, 9000) * np.exp(-clock(0.05) * 90), 0.1)
        for n, c in enumerate(song[bar % 8]):
            if c != ".":
                put((bar * 4 + n / 2) * beat, pluck(N[c] * (1 if bar % 16 < 8 else 2), 6), 0.5 if bar % 16 < 8 else 0.33)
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
    # the music stops when the price jumps, when he turns round and with the lonely spike, and comes back
    level = np.full(len(x), 0.9)
    for a, b in ((when(4, 0.8), when(5, 0.2)), (when(7, 1.85), when(8, 0)), (when(9, SPIKE), when(10, 0))):
        level = np.minimum(level, curve(x, 0, 0.9, a, 0.9, a + 0.1, 0.12, b, 0.12, b + 0.3, 0.9))
    level *= curve(x, LENGTH - 0.4, 1, LENGTH, 0.45)
    mix[: int(LENGTH * SR)] += tune(LENGTH) * level[: int(LENGTH * SR)] * 0.2
    for at in (0.17, 0.5, 0.83, 1.15, 1.5):
        add(1, at, step_(), 0.16)
    add(1, 1.5, notes((587.33, 698.46, 880), 0.07, 0.8), 0.13)
    add(2, 2.15, notes((1174.66, 1760), 0.07, 0.8), 0.13)
    for at in (0.3, 0.65):
        add(3, at, step_(), 0.15)
    add(3, 1.33, boom(), 0.5)  # the sack lands
    add(3, 1.36, coins(12), 0.25)
    add(4, 0.72, fall(0.75, 380, 1500), 0.14)  # the price climbs
    add(4, 1.45, stamp(), 0.35)
    add(4, 1.47, bell(1318.5), 0.14)
    add(4, 2.3, step_(), 0.15)
    add(5, 0.3, blow(0.35), 0.1)
    add(5, 0.95, pop(), 0.25)  # he knocks on the helmet
    add(5, 0.97, bell(1046.5, 0.5, 12), 0.13)
    add(5, 1.2, bell(1046.5, 0.5, 12), 0.13)
    add(5, 1.6, blow(0.5), 0.12)
    add(5, 2.7, notes((392, 349.23), 0.16, 0.6), 0.13)
    add(6, 1.28, pop(), 0.25)  # one finger
    add(6, 1.35, creak(0.8), 0.17)
    add(6, 2.3, creak(0.7, 160), 0.13)
    add(6, 3.1, stamp(), 0.18)
    add(7, 0.4, coins(5), 0.1)
    add(7, 1.5, coins(6), 0.12)
    add(7, 1.9, blow(0.25), 0.12)
    add(7, 2.5, notes((783.99, 739.99), 0.13, 0.5), 0.1)  # nothing happened here
    add(8, 1.35, blow(0.28), 0.2)
    for q in np.linspace(1.5, 2.45, 12):
        add(8, q, pop(), 0.05 + 0.03 * rng.random())
    add(9, SPIKE - 0.05, fall(0.35, 500, 2400), 0.16)
    add(9, SPIKE + 0.28, stamp(), 0.4)
    add(9, 1.85, notes((311.13, 233.08), 0.18, 0.6), 0.16)
    for at in (3.3, 3.65, 4.0):
        add(9, at, step_(), 0.14)
    add(10, 0.5, pop(), 0.15)
    add(10, 1.6, blow(0.3), 0.18)
    add(10, 1.65, notes((587.33, 698.46, 880), 0.07, 0.8), 0.15)
    add(10, 3.7, pop(), 0.25)
    add(10, 3.72, notes((880, 1174.66, 1396.9, 1760), 0.07, 0.9), 0.17)
    # far away behind the host (scenes.luau, backstage)
    for s, sec, y, gain in ((2, 1.72, blow(0.3), 0.06), (2, 2.42, stamp(), 0.07), (6, 0.5, boom(), 0.22), (6, 0.65, fall(1.2, 500, 1100), 0.05), (6, 1.95, fall(0.9, 1100, 350), 0.05)):
        add(s, sec, y, gain)
    for s, at, *_ in TEXTS:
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
    full = OUT / f"Precio-inflado-{LANG}-{'CON' if VOICE.exists() else 'SIN'}-VOZ.mp4"
    p = subprocess.Popen(["ffmpeg", "-nostdin", "-y", "-v", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(FPS), "-i", "-", "-i", str(OUT / "efectos.wav"), "-af", "loudnorm=I=-16:TP=-1.5:LRA=11", "-ar", "48000", "-c:v", "libx264", "-preset", "medium", "-crf", "17", "-pix_fmt", "yuv420p", "-colorspace", "bt709", "-color_primaries", "bt709", "-color_trc", "bt709", "-c:a", "aac", "-b:a", "192k", "-shortest", "-movflags", "+faststart", str(full)], stdin=subprocess.PIPE)
    with Pool() as pool:
        for data in pool.imap(raw, range(len(LIST)), 8):
            p.stdin.write(data)
    p.stdin.close()
    p.wait()
    subprocess.run(["ffmpeg", "-nostdin", "-y", "-v", "error", "-i", str(full), "-vf", "scale=540:-2:flags=lanczos", "-c:v", "libx264", "-preset", "slow", "-b:v", "480k", "-maxrate", "900k", "-bufsize", "1800k", "-c:a", "aac", "-b:a", "80k", "-movflags", "+faststart", str(OUT / f"Precio-inflado-{LANG}-LIGERA.mp4")], check=True)
