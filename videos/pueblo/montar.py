"""Frames of every scene -> finished "The Town Nobody Fixes", with Roblox's own letters (Builder Sans) and computed sounds.
python montar.py FRAMES_DIR OUT_DIR es|en [frame ...]   (with frame numbers: only those stills, for checking)
Without OUT_DIR/sync.json (voz_a_escena.py writes it) the scenes keep their own length and there is no voice."""
import json, os, re, subprocess, sys
from functools import lru_cache
from multiprocessing import Pool
from pathlib import Path
import numpy as np
import soundfile as sf
from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont
from scipy.signal import butter, resample_poly, sosfilt

SRC, OUT = map(Path, sys.argv[1:3])
LANG = sys.argv[3]
FPS, SR = 30, 48000
W, H = 1080, 1920
VOICE = OUT / "voz.wav"  # made by voz_a_escena.py, with sync.json
ORDER = list(range(1, 17))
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
LOW = 1560  # over the legs, above TikTok's own caption
# scene, from, to, centre height, Spanish, English (*yellow*, / new line). What is written is what is said, while it is said.
TEXTS = [
    (1, 0.0, 2.6, LOW, "En este pueblo,/todo está *roto*", "In this town,/everything is *broken*"),
    (2, 0.0, 1.3, LOW, "Si se cae tu casa", "If your house falls"),
    (2, 1.3, 2.8, LOW, "*se queda así*", "*it stays like that*"),
    (3, 0.0, 1.3, LOW, "El cartero/toca puertas", "The mailman/knocks on doors"),
    (3, 1.3, 3.3, LOW, "que ya *no tienen casa*", "that have *no house*"),
    (4, 0.0, 1.3, LOW, "El alcalde maneja", "The mayor drives"),
    (4, 1.3, 2.9, LOW, "un carro/*sin ruedas*", "a car with/*no wheels*"),
    (5, 0.0, 2.6, LOW, "Y todos le echamos/*la culpa*", "And we all/*blame him*"),
    (6, 0.0, 1.5, LOW, "Hace *tres años*", "*Three years* ago"),
    (6, 1.5, 3.2, LOW, "se perdió el botón/*REGEN*", "the *REGEN* button/got lost"),
    (7, 0.0, 2.6, LOW, "El que *arma*/*todo el pueblo*", "The one that/*rebuilds the town*"),
    (8, 0.0, 1.35, LOW, "Lo buscamos/en *los árboles*", "We looked/*in the trees*"),
    (8, 1.35, 2.7, LOW, "en *los techos*", "*on the roofs*"),
    (8, 2.7, 4.2, LOW, "y hasta en/*mi cereal*", "and even in/*my cereal*"),
    (9, 0.0, 1.0, LOW, "Y hoy", "And today"),
    (9, 1.0, 2.9, LOW, "se me cayó/*la cuchara*", "I dropped/*my spoon*"),
    (10, 0.0, 2.4, LOW, "Estaba debajo/de *mi silla*", "It was under/*my chair*"),
    (11, 0.0, 2.6, LOW, "*Tres años*/sentado encima", "*Three years*/sitting on it"),
    (13, 0.0, 2.6, LOW, "Todos abrazaron/al *alcalde*", "Everyone hugged/the *mayor*"),
    (14, 0.0, 2.8, LOW, "Y yo volví/a *desayunar*", "And I went back/to *breakfast*"),
    (16, 0.5, 2.8, LOW, "¿Se lo *digo*?", "Should I *tell them*?"),
]
TEXTS = [(*t[:4], t[4 if LANG == "es" else 5], "") for t in TEXTS]
if VOICE.exists():
    # every text appears with its first word and stays until the next one or the end of its scene; the words must be the ones he says
    said, done, plain_ = json.loads((OUT / "dicho.json").read_text()), 0, lambda t: re.sub(r"[^\w']+", " ", t.lower()).split()
    timed = []
    for s, _, _, y, text, small in TEXTS:
        words = plain_(text.replace("*", "").replace("/", " "))
        mine = said[done : done + len(words)]
        assert [w for x in mine for w in plain_(x[1])] == words and all(x[0] == s for x in mine), (s, text, mine)
        timed.append([s, 0.0 if mine[0][2] < 0.2 else mine[0][2] - 0.04, 99, y, text, small])
        done += len(words)
    assert done == len(said), "something he says is not written"
    for a, b in zip(timed, timed[1:]):
        if a[0] == b[0]:
            a[2] = b[1]
    TEXTS = [tuple(x) for x in timed]
FONTS = Path(os.environ.get("ROBLOX_FONTS", "/mnt/user-data/uploads/fonts"))  # BuilderSans, from the person's own Roblox Studio; not kept here


def pieces(line):
    """A line of text -> (words, color)."""
    for part in re.split(r"(\*[^*]+\*)", line):
        if part:
            yield part.strip("*"), "#FFD42A" if part[:1] == "*" else "white"


@lru_cache(None)
def card(text, small):
    lines = [list(pieces(l)) for l in text.split("/")]
    size, top = 116, 930

    def long(q, f, size):
        return f.getlength(q)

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
                d.text((x, base), q, font=f, fill=color if turn else "#0b1020", stroke_width=0 if turn else 9, stroke_fill="#0b1020", anchor="ls")
                x += long(q, f, size)
    if small:
        g = ImageFont.truetype(str(FONTS / "BuilderSans-Bold.otf"), 50)
        d.text((W / 2, 30 + len(lines) * step + 40), small, font=g, fill="white", stroke_width=6, stroke_fill="#0b1020", anchor="mm")
    shade = Image.new("RGBA", ink.size)
    shade.putalpha(ink.getchannel("A").filter(ImageFilter.GaussianBlur(9)).point(lambda v: int(v * 0.55)))
    return Image.alpha_composite(shade, ink), step * len(lines)


def frame(n):
    scene, i = LIST[n]
    im = Image.open(SRC / f"s{scene}" / f"{i:04d}.jpg").convert("RGB")
    t = acting(scene, i)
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


def knock():
    x = clock(0.12)
    return np.sin(2 * np.pi * 240 * x) * np.exp(-x * 60) + 0.5 * air(0.12, 600, 3000) * np.exp(-x * 90)


def scrape(s):
    """Something heavy dragged over the ground."""
    x = clock(s)
    return air(s, 180, 1500) * (0.55 + 0.45 * np.sin(2 * np.pi * 9 * x) ** 2) * np.minimum(1, np.minimum(x, s - x) / 0.06)


def tin(f=2300):
    return bell(f, 0.45, 9) + 0.4 * bell(f * 1.37, 0.45, 14)


def rebuild(s):
    """The town comes back: bricks that click into place, faster and higher, and a rising chord."""
    out = np.zeros(int((s + 1) * SR))
    for n, at in enumerate(np.sort(rng.uniform(0.1, s, 70) ** 0.9)):
        x = knock() * rng.uniform(0.3, 1)
        i = int(at * SR)
        out[i : i + len(x)] += x[: len(out) - i]
    for n, f in enumerate((261.63, 329.63, 392, 523.25, 659.25, 783.99, 1046.5)):
        x = bell(f, 1.0, 3)
        i = int((0.15 + n * s / 8) * SR)
        out[i : i + len(x)] += 0.9 * x[: len(out) - i]
    return out


def tune(s):
    """A sleepy town: a small guitar, a bass and a shaker in G, its own melody."""
    out = np.zeros(int((s + 4) * SR))
    beat = 0.36
    N = {n: 196 * 2 ** (q / 12) for n, q in zip("GABCDEFgabcde", (0, 2, 4, 5, 7, 9, 11, 12, 14, 16, 17, 19, 21))}
    song = "D.B.D.g. E..D.B.. C.E.g.E. D...B.A. B.D.g.b. a..g.E.. C.B.A.F. G.......".split()
    roots = (("G", "BDg"), ("E", "GBE"), ("C", "CEg"), ("D", "ADF"), ("G", "BDg"), ("E", "GBE"), ("C", "CEg"), ("G", "GBD"))

    def pluck(f, k, soft=1.5):
        x = clock(0.8)
        return sum(np.sin(2 * np.pi * f * p * x) * np.exp(-x * k * p ** 0.7) / p ** soft for p in range(1, 7)) * np.minimum(1, x / 0.004)

    def put(at, x, g):
        i = int(at * SR)
        out[i : i + len(x)] += g * x[: max(0, len(out) - i)]

    for bar in range(int(s / (4 * beat)) + 1):
        low, chord = roots[bar % 8]
        put(bar * 4 * beat, pluck(N[low] / 2, 3.5), 0.8)
        put((bar * 4 + 2.5) * beat, pluck(N[low] / 2, 5), 0.45)
        for n in (1, 3):
            for j, c in enumerate(chord):
                put((bar * 4 + n) * beat + j * 0.018, pluck(N[c], 7), 0.26)
        for n in range(8):
            put((bar * 4 + n / 2) * beat, air(0.04, 5000, 10000) * np.exp(-clock(0.04) * 80), 0.05 if n % 2 else 0.09)
        for n, c in enumerate(song[bar % 8]):
            if c != ".":
                put((bar * 4 + n / 2) * beat, pluck(N[c] * 2, 5), 0.42)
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
    # the music stops when he finds the button, and when the wall falls again
    level = np.full(len(x), 0.9)
    for a, b in ((when(1, 0), when(1, 1.1)), (when(9, 0.7), when(12, 1.2)), (when(15, 0.2), when(16, 2.75))):
        level = np.minimum(level, curve(x, 0, 0.9, max(0, a - 0.1), 0.9, a, 0.05, b, 0.05, b + 0.3, 0.9))
    level[x < when(1, 1.1)] = 0.05
    mix[: int(LENGTH * SR)] += tune(LENGTH) * level[: int(LENGTH * SR)] * 0.2
    for s, at in ((1, 0.72), (15, 0.94)):  # the wall
        add(s, at - 0.6, blow(0.6), 0.16)
        add(s, at, boom(), 0.6)
        add(s, at + 0.02, knock(), 0.3)
    for at in (1.5, 1.75):
        add(1, at, tin(), 0.07)
    for at in (0.08, 0.39, 0.7):
        add(3, at, knock(), 0.4)
    add(3, 1.4, scrape(0.5), 0.06)
    add(4, 0.0, scrape(2.9), 0.16)
    for at in np.arange(0.3, 2.9, 0.48):
        add(4, at, step_(), 0.12)
    for at in (0.1, 0.3, 0.55, 0.7):
        add(5, at, pop(), 0.14)
    add(5, 0.8, notes((392, 369.99, 349.23), 0.16, 0.6), 0.1)
    add(6, 0.1, notes((440, 523.25), 0.14, 0.7), 0.09)
    add(6, 1.7, pop(), 0.12)
    add(7, 0.35, notes((587.33, 783.99, 987.77), 0.08, 0.8), 0.11)
    for at in np.arange(0.05, 1.3, 0.2):
        add(8, at, air(0.14, 1500, 7000) * np.exp(-clock(0.14) * 18), 0.07)
    add(8, 1.45, scrape(0.6), 0.09)
    add(8, 2.85, tin(1900), 0.08)
    add(9, 0.75, blow(0.25), 0.1)
    for at, g in ((1.13, 0.22), (1.41, 0.16), (1.61, 0.1)):  # the spoon
        add(9, at, tin(), g)
    add(10, 1.1, notes((233.08, 220), 0.3, 1.0), 0.16)
    add(11, 0.95, pop(), 0.07)
    add(11, 1.75, pop(), 0.07)
    add(12, 0.1, scrape(0.45), 0.2)
    add(12, 1.18, stamp(), 0.45)
    add(12, 1.5, rebuild(2.4), 0.4)
    for n in range(4):
        add(12, 4.4 + 0.08 * n, stamp(), 0.25)
    add(12, 4.9, notes((783.99, 1046.5), 0.08, 0.5), 0.14)
    add(13, 0.1, notes((523.25, 659.25, 783.99, 1046.5), 0.08, 0.9), 0.15)
    for at in np.sort(rng.uniform(0.2, 2.4, 26)):
        add(13, at, air(0.05, 900, 4500) * np.exp(-clock(0.05) * 70), 0.05)
    add(14, 0.25, scrape(0.7), 0.2)
    add(14, 1.7, step_(), 0.15)
    add(15, 1.75, notes((392, 311.13), 0.2, 0.7), 0.13)
    add(16, 1.7, pop(), 0.14)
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
    if len(sys.argv) > 4:
        for n in map(int, sys.argv[4:]):
            frame(n).save(OUT / f"p{n:04d}.jpg")
        sys.exit()
    sound()
    full = OUT / f"Pueblo-{LANG}-{'CON' if VOICE.exists() else 'SIN'}-VOZ.mp4"
    p = subprocess.Popen(["ffmpeg", "-nostdin", "-y", "-v", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(FPS), "-i", "-", "-i", str(OUT / "efectos.wav"), "-af", "loudnorm=I=-16:TP=-1.5:LRA=11", "-ar", "48000", "-c:v", "libx264", "-preset", "medium", "-crf", "17", "-pix_fmt", "yuv420p", "-colorspace", "bt709", "-color_primaries", "bt709", "-color_trc", "bt709", "-c:a", "aac", "-b:a", "192k", "-shortest", "-movflags", "+faststart", str(full)], stdin=subprocess.PIPE)
    with Pool() as pool:
        for data in pool.imap(raw, range(len(LIST)), 8):
            p.stdin.write(data)
    p.stdin.close()
    p.wait()
    subprocess.run(["ffmpeg", "-nostdin", "-y", "-v", "error", "-i", str(full), "-vf", "scale=540:-2:flags=lanczos", "-c:v", "libx264", "-preset", "slow", "-b:v", "480k", "-maxrate", "900k", "-bufsize", "1800k", "-c:a", "aac", "-b:a", "80k", "-movflags", "+faststart", str(OUT / f"Pueblo-{LANG}-LIGERA.mp4")], check=True)
