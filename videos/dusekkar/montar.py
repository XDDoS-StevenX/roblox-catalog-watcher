"""Frames of every scene -> finished video with Spanish texts and computed sounds (no voice).
python montar.py FRAMES_DIR OUT_DIR IMAGES_DIR [frame ...]   (with frame numbers: only those stills, for checking)"""
import json, re, subprocess, sys
from functools import lru_cache
from multiprocessing import Pool
from pathlib import Path
import numpy as np
import soundfile as sf
from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont
from scipy.signal import butter, resample_poly, sosfilt

SRC, OUT, PICS = map(Path, sys.argv[1:4])
FPS, SR = 24, 48000
W, H = 1080, 1920
# scene, from, to (seconds of the take that stay; frame 0 of a take is never used)
CUTS = [(1, 0, 4.6), (2, 0, 1.4), (2, 1.6, 4.7), (3, 0, 1.96), (11, 0, 2.6), (4, 0, 5.0), (5, 0.9, 1.98), (5, 3.15, 6.0),
        (6, 0, 2.95), (6, 4.72, 6.75), (7, 0, 2.3), (9, 0.75, 2.1), (9, 3.2, 5.55), (10, 0, 4.6), (8, 0, 6.1)]
LIST = [(s, i) for s, a, b in CUTS for i in range(max(1, round(a * FPS)), round(b * FPS))]
VOICE = OUT / "voz.wav"  # made by voz_a_escena.py, with sync.json; without them, the silent version
SYNC = {x["scene"]: x for x in json.loads((OUT / "sync.json").read_text())} if VOICE.exists() else {}
if SYNC:
    LIST = [(s, i) for s, x in SYNC.items() for i in range(1, x["frames"] + 1)]


def acting(scene, i):
    """Second of the acting for a frame of a take."""
    if not SYNC:
        return i / FPS
    T, a = (i - 1) / FPS, None
    for b in SYNC[scene]["warp"]:
        if b[0] > T + 1e-6:
            return a[1] + (b[1] - a[1]) * (T - a[0]) / (b[0] - a[0])
        a = b
    return a[1]


def when(scene, at):
    """Second of the finished video for a second of a take; None if that part was cut."""
    if SYNC:
        w = SYNC[scene]["warp"]
        for (T, a), (U, b) in zip(w, w[1:]):
            if U > T and a - 1e-6 <= at <= b + 1e-6:
                return SYNC[scene]["offset"] / FPS + T + (U - T) * (at - a) / (b - a)
        return None
    i = max(1, round(at * FPS))
    return LIST.index((scene, i)) / FPS if (scene, i) in LIST else None


LENGTH = len(LIST) / FPS
LOW, TOP = 1530, 300  # 1600 behind the counter, under the pumpkin
# scene, from, to, centre height, text (*yellow*, / new line), small line under it
TEXTS = [
    (1, 0.0, 2.0, TOP, "Esta calabaza/esconde un *fuego*", ""),
    (1, 2.0, 3.35, TOP, "Y *solo una persona*/en todo Roblox", ""),
    (1, 3.35, 5.0, TOP, "podía *encenderlo*", ""),
    (2, 0.0, 1.45, 1600, "Es la *Dusekkar*", "un sombrero de Roblox"),
    (2, 1.45, 2.85, 1600, "La hicieron para/*Matt Dusek*", ""),
    (2, 2.85, 5.0, 1600, "uno de los *primeros*/empleados de Roblox", "según la wiki de Roblox"),
    (3, 0.0, 1.96, 1600, "En la foto salía/*con llamas*", ""),
    (11, 0.0, 1.45, LOW, "Te la ponías/en un juego y...", ""),
    (11, 1.45, 2.84, LOW, "*nada*", ""),
    (4, 0.0, 0.8, LOW, "*¿Por qué?*", ""),
    (4, 0.8, 3.15, LOW, "Llevaba un código que/*apagaba el fuego* a todos", ""),
    (4, 3.15, 5.21, LOW, "menos a *Matt*", ""),
    (5, 0.9, 2.0, 1600, "¿Y si la enciendo *yo*?", ""),
    (5, 3.95, 6.25, 1600, "También escondía/*humo azul*", "así se vería sin el código"),
    (6, 0.0, 3.1, 1600, "En 2025, los jugadores/pidieron que *lo arreglaran*", "en el foro de Roblox"),
    (6, 4.72, 7.21, 1600, "Y quitaron el fuego/*de la foto también*", ""),
    (7, 0.0, 1.3, TOP, "El fuego sigue/*ahí dentro*", ""),
    (7, 1.3, 2.59, 180, "apagado", ""),
    (9, 0.75, 2.2, 1600, "Salió en un *regalo*/de 2010", ""),
    (9, 3.2, 5.59, TOP, "El *28 de diciembre*/se volvió *limited*", "ya solo la venden otros jugadores"),
    (10, 0.0, 1.7, 1600, "Hoy, la más barata/pasa de", ""),
    (10, 1.7, 2.75, 1600, "*7 millones*/de Robux", "la moneda de Roblox"),
    (10, 3.75, 4.71, 1600, "*7 millones*/de Robux", "la moneda de Roblox"),  # none while the fainted face is down there
    (8, 0.0, 1.05, TOP, "Si fuera tuya", ""),
    (8, 1.05, 2.4, TOP, "¿querrías fuego/*para todos*", ""),
    (8, 2.4, 4.1, TOP, "o *solo para Matt*?", ""),
    (8, 4.2, 6.3, 1600, "Busca *Sale Place*/en Roblox", "un juego sobre sombreros raros"),
]
if SYNC:  # what is written follows what is said
    TEXTS = [x for x in TEXTS if x[:2] not in ((6, 4.72), (9, 0.75), (9, 3.2), (10, 0.0))] + [
        (6, 3.25, 4.7, 1600, "¿Y qué *pasó*?", ""),
        (6, 4.72, 7.21, 1600, "Quitaron el fuego/*de la foto también*", ""),
        (9, 2.4, 5.59, TOP, "El *28 de diciembre*/se volvió *limited*", "ya solo la venden otros jugadores"),
        (10, 0.0, 1.7, 1600, "Y la más barata/pasa de", ""),
    ]
# Real pictures that float over the actors: scene, from, to, file, crop, width, centre height, tilt, label, marker (box in the crop, second)
CARDS = [
    (2, 1.6, 5.0, "f1.png", (0, 0, 1017, 510), 860, 310, -1.5, "la tienda de Roblox en 2024", None),
    (3, 0.0, 1.96, "f4.png", None, 560, 400, 2, "la foto de la tienda en 2011", None),
    (4, 0.8, 3.15, "f2.png", (0, 98, 754, 420), 960, 340, -1, "el código que venía dentro", None),
    (6, 0.0, 4.7, "f6.png", (30, 50, 516, 330), 860, 345, -2, "un perfil en enero de 2025", None),
    (6, 4.72, 7.21, "cat.png", None, 560, 390, 2, "la foto de hoy", None),
    (10, 0.0, 4.71, "now.png", (486, 10, 1085, 322), 930, 330, -1.5, "la tienda de Roblox hoy", ((178, 110, 312, 146), 1.7)),
    (8, 4.2, 6.3, "icono.png", None, 440, 370, -2, "", None),
]
FONTS = Path(__file__).parent.parent / "recursos"


@lru_cache(None)
def card(text, small):
    lines = [re.split(r"(\*[^*]+\*)", l) for l in text.split("/")]
    plain = [l.replace("*", "") for l in text.split("/")]
    size = 100
    while max((f := ImageFont.truetype(str(FONTS / "Inter-ExtraBold.otf"), size)).getlength(l) for l in plain) > 930:
        size -= 2
    step = int(size * 1.17)
    tall = step * len(lines) + (70 if small else 0) + 80
    ink = Image.new("RGBA", (W, tall))
    d = ImageDraw.Draw(ink)
    for n, (parts, p) in enumerate(zip(lines, plain)):
        for turn in (0, 1):  # every outline first, then the letters
            x = (W - f.getlength(p)) / 2
            for part in parts:
                if not part:
                    continue
                t = part.strip("*")
                color = "#FFD42A" if part[0] == "*" else "white"
                d.text((x, 30 + n * step), t, font=f, fill=color if turn else "#0b1020", stroke_width=0 if turn else 9, stroke_fill="#0b1020")
                x += f.getlength(t)
    if small:
        g = ImageFont.truetype(str(FONTS / "Inter-SemiBold.otf"), 44)
        d.text((W / 2, 30 + len(lines) * step + 36), small, font=g, fill="white", stroke_width=5, stroke_fill="#0b1020", anchor="mm")
    shade = Image.new("RGBA", ink.size)
    shade.putalpha(ink.getchannel("A").filter(ImageFilter.GaussianBlur(9)).point(lambda v: int(v * 0.55)))
    return Image.alpha_composite(shade, ink), step * len(lines)


@lru_cache(None)
def picture(k, marked):
    file, crop, wide, tilt, label, marker = [CARDS[k][i] for i in (3, 4, 5, 7, 8, 9)]
    im = Image.open(PICS / file).convert("RGBA")
    if crop:
        im = im.crop(crop)
    back = Image.new("RGBA", im.size, "#eceef1" if file == "cat.png" else "#232527")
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
    g = ImageFont.truetype(str(FONTS / "Inter-SemiBold.otf"), 42)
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


def tune(s):
    """Curious pizzicato on A minor: one bar of two seconds, bass and plucks."""
    out = np.zeros(int((s + 3) * SR))
    beat = 0.25
    bass = [110, 87.31, 98, 82.41]
    line = [[440, 0, 523.25, 0, 659.25, 0, 523.25, 0], [349.23, 0, 440, 0, 523.25, 440, 0, 0], [392, 0, 493.88, 0, 587.33, 0, 493.88, 0], [329.63, 0, 415.3, 0, 493.88, 415.3, 0, 0]]

    def pluck(f, k):
        x = clock(0.9)
        return sum(np.sin(2 * np.pi * f * p * x) * np.exp(-x * k * p ** 0.7) / p ** 1.4 for p in (1, 2, 3, 4, 5)) * np.minimum(1, x / 0.003)

    for bar in range(int(s / 2) + 1):
        b = bar % 4
        for step in range(8):
            i = int((bar * 2 + step * beat) * SR)
            if step in (0, 3, 6):
                p = pluck(bass[b] * (1.5 if step == 6 else 1), 5)
                out[i : i + len(p)] += 0.8 * p
            if f := line[b][step]:
                p = pluck(f, 9)
                out[i : i + len(p)] += 0.45 * p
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
    a, b, c, d = when(5, 0.9), when(6, 0), when(6, 4.72), when(7, 0)
    # the music stops for the joke and comes back; low under the end so that the loop is clean
    level = curve(x, 0, 0.9, a - 0.05, 0.9, a + 0.15, 0, b, 0, b + 0.05, 0.9, c - 0.05, 0.9, c, 0, d, 0, d + 0.1, 0.8, LENGTH - 0.4, 0.9, LENGTH, 0.4)
    mix[: int(LENGTH * SR)] += tune(LENGTH) * level[: int(LENGTH * SR)] * 0.17

    z = when(1, 1.62)
    f = fire(z + 0.8)
    add(1, 0, f * curve(np.arange(len(f)) / SR, 0, 1, z, 1, z + 0.8, 0), 0.34)
    add(1, 1.62, out_(), 0.35)
    add(11, 1.45, notes((196, 155.56), 0.16, 0.5), 0.2)
    z = when(4, 0)
    f = fire((when(5, 0.9) or when(4, 4.95)) - z)
    t = np.arange(len(f)) / SR
    add(4, 0, f * curve(t, 0, 1, when(4, 1.7) - z, 1, when(4, 3.05) - z, 0.45, len(f) / SR, 0.45), 0.36)
    for at in (1.7, 2.15, 2.6, 3.05):
        add(4, at, out_(), 0.4)
    add(4, 3.2, notes((659.25, 880), 0.1), 0.16)
    add(5, 0.75, blow(0.35), 0.1)  # breath in
    add(5, 1.2, blow(0.72), 0.3)
    add(5, 2.12, notes((659.25, 783.99, 987.77), 0.08, 0.4), 0.13)
    add(5, 2.6, notes((392, 311.13), 0.14, 0.4), 0.12)
    r = clock(0.3)
    add(5, 3.55, np.sin(2 * np.pi * 45 * r) * (0.5 + 0.5 * np.sin(2 * np.pi * 15 * r)) * r, 0.25)
    add(5, 3.83, boom(), 0.6)
    add(5, 3.9, blow(1.3), 0.2)
    add(5, 5.5, cough(), 0.32)
    for s, at, *_ in CARDS:
        add(s, at, blow(0.28), 0.2)
    add(8, 4.2, notes((783.99, 1046.5, 1318.5), 0.07, 0.8), 0.15)
    add(6, 4.75, out_(), 0.5)
    add(6, 5.45, notes((233.08, 196, 155.56), 0.2, 0.6), 0.14)
    add(7, 1.3, out_(), 0.2)
    add(9, 0.9, blow(0.35), 0.12)
    add(9, 1.25, stamp(), 0.35)
    add(9, 1.28, notes((1046.5, 1318.5, 1568, 2093), 0.055, 0.7), 0.16)
    add(9, 3.56, stamp(), 0.55)
    add(9, 3.58, bell(880), 0.18)
    add(10, 1.7, stamp(), 0.4)
    add(10, 1.72, notes((2093, 2637), 0.07, 0.8), 0.14)
    add(10, 2.75, notes((587.33, 440, 329.63, 220), 0.07, 0.4), 0.16)  # he faints
    add(10, 3.04, boom(), 0.4)
    add(8, 3.5, ignite(), 0.5)
    left = LENGTH - when(8, 3.6)
    add(8, 3.6, fire(left + 0.06), 0.34)
    for s, at, *_ in TEXTS:
        if when(s, at):
            add(s, at, pop(), 0.07)
    mix = mix[: int(LENGTH * SR)]
    if SYNC:
        said, rate = sf.read(VOICE)
        said = resample_poly(said, SR // rate, 1)[: len(mix)]
        said = np.pad(said, (0, len(mix) - len(said))) / np.abs(said).max() * 0.9
        loud = sosfilt(butter(1, 5, fs=SR, output="sos"), np.abs(said))  # music and effects step back while he talks
        mix = mix * (0.8 - 0.45 * np.clip(loud / 0.06, 0, 1)) + said
    sf.write(OUT / "efectos.wav", mix / max(1, np.abs(mix).max() / 0.95), SR)


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    if len(sys.argv) > 4:
        for n in map(int, sys.argv[4:]):
            frame(n).save(OUT / f"p{n:04d}.jpg")
        sys.exit()
    sound()
    full = OUT / ("Dusekkar-fuego-CON-VOZ.mp4" if SYNC else "Dusekkar-fuego-SIN-VOZ.mp4")
    p = subprocess.Popen(["ffmpeg", "-nostdin", "-y", "-v", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(FPS), "-i", "-", "-i", str(OUT / "efectos.wav"), "-af", "loudnorm=I=-16:TP=-1.5:LRA=11", "-ar", "48000", "-c:v", "libx264", "-preset", "medium", "-crf", "17", "-pix_fmt", "yuv420p", "-colorspace", "bt709", "-color_primaries", "bt709", "-color_trc", "bt709", "-c:a", "aac", "-b:a", "192k", "-shortest", "-movflags", "+faststart", str(full)], stdin=subprocess.PIPE)
    with Pool() as pool:
        for data in pool.imap(raw, range(len(LIST)), 8):
            p.stdin.write(data)
    p.stdin.close()
    p.wait()
    subprocess.run(["ffmpeg", "-nostdin", "-y", "-v", "error", "-i", str(full), "-vf", "scale=540:-2:flags=lanczos", "-c:v", "libx264", "-preset", "slow", "-b:v", "480k", "-maxrate", "900k", "-bufsize", "1800k", "-c:a", "aac", "-b:a", "80k", "-movflags", "+faststart", str(OUT / "Dusekkar-fuego-LIGERA.mp4")], check=True)
