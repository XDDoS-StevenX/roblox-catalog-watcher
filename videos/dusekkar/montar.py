"""Frames of every scene -> finished video with Spanish texts and computed sounds (no voice).
python montar.py FRAMES_DIR OUT_DIR [frame ...]   (with frame numbers: only those stills, for checking)"""
import re, subprocess, sys
from functools import lru_cache
from multiprocessing import Pool
from pathlib import Path
import numpy as np
import soundfile as sf
from PIL import Image, ImageDraw, ImageFilter, ImageFont
from scipy.signal import butter, sosfilt

SRC, OUT = Path(sys.argv[1]), Path(sys.argv[2])
FPS, SR = 24, 48000
W, H = 1080, 1920
# scene, frames
CUTS = [(1, 120), (2, 120), (3, 47), (11, 68), (4, 125), (5, 150), (6, 173), (7, 62), (9, 134), (10, 89), (8, 110)]
START, LIST = {}, []
for s, n in CUTS:
    START[s] = len(LIST) / FPS
    LIST += [(s, i) for i in range(n)]
LENGTH = len(LIST) / FPS
LOW, TOP = 1530, 300
# scene, from, to, centre height, text (*yellow*, / new line), small line under it
TEXTS = [
    (1, 0.0, 2.1, TOP, "Esta calabaza/esconde un *fuego*", ""),
    (1, 2.1, 3.55, TOP, "Y *solo una persona*/en todo Roblox", ""),
    (1, 3.55, 5.0, TOP, "podía *encenderlo*", ""),
    (2, 0.0, 1.35, LOW, "Es la *Dusekkar*", ""),
    (2, 1.35, 2.75, LOW, "La hicieron para/*Matt Dusek*", ""),
    (2, 2.75, 5.0, TOP, "uno de los *primeros*/empleados de Roblox", "según la wiki de Roblox"),
    (3, 0.0, 1.96, LOW, "En la foto salía/*con llamas*", ""),
    (11, 0.0, 1.55, LOW, "Te la ponías/en un juego y...", ""),
    (11, 1.55, 2.84, LOW, "*nada*", ""),
    (4, 0.0, 0.8, LOW, "*¿Por qué?*", ""),
    (4, 0.8, 3.15, LOW, "Llevaba un código que/*apagaba el fuego* a todos", ""),
    (4, 3.15, 5.21, LOW, "menos a *Matt*", ""),
    (6, 0.0, 3.1, LOW, "En 2025, los jugadores/pidieron que *lo arreglaran*", "foro de Roblox"),
    (6, 3.2, 4.65, LOW, "*¿Y qué pasó?*", ""),
    (6, 4.75, 7.21, LOW, "Quitaron el fuego/*de la foto también*", ""),
    (7, 0.0, 1.45, TOP, "El fuego sigue/*ahí dentro*", ""),
    (7, 1.45, 2.59, TOP, "apagado", ""),
    (9, 0.0, 2.0, LOW, "En 2010 salió de/un regalo del *Giftsplosion*", "la fiesta de regalos de Roblox"),
    (9, 2.0, 3.5, TOP, "Y el *28 de diciembre*/en el nuevo Giftsplosion", ""),
    (9, 3.5, 5.59, TOP, "Roblox la volvió/*limited*", "ya solo la venden otros jugadores"),
    (10, 0.0, 1.7, TOP, "Hoy, la más barata/pasa de", ""),
    (10, 1.7, 3.71, TOP, "*7 millones*/de Robux", ""),
    (8, 0.0, 1.2, TOP, "Si fuera tuya", ""),
    (8, 1.2, 2.75, TOP, "¿querrías fuego/*para todos*", ""),
    (8, 2.75, 4.59, TOP, "o *solo para Matt*?", ""),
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


def frame(n):
    scene, i = LIST[n]
    im = Image.open(SRC / f"s{scene}" / f"{i:04d}.jpg").convert("RGB")
    t = i / FPS
    for s, a, b, y, text, small in TEXTS:
        if s != scene or not a <= t + 1e-6 < b:
            continue
        c, tall = card(text, small)
        age = (t - a) * FPS
        z = 1 if n < 3 else (0.86, 1.05, 1.02, 1)[min(3, int(age + 1e-6))]
        if z != 1:
            c = c.resize((int(c.width * z), int(c.height * z)), Image.LANCZOS)
        im.paste(c, ((W - c.width) // 2, int(y - (30 + tall / 2) * z)), c)
    if scene == 8 and t >= 2.75:
        g = ImageFont.truetype(str(FONTS / "Inter-SemiBold.otf"), 40)
        ImageDraw.Draw(im).text((W / 2, 1600), "Game pick · Sale Place", font=g, fill="white", stroke_width=4, stroke_fill="#0b1020", anchor="mm")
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
        i = int((START[scene] + at) * SR)
        x = x / np.abs(x).max() * gain
        mix[i : i + len(x)] += x[: len(mix) - i]

    x = np.arange(len(mix)) / SR
    a, b = START[5], START[6]
    # the music stops for the joke and comes back; low under the end so that the loop is clean
    level = curve(x, 0, 0.9, a - 0.05, 0.9, a + 0.15, 0, b, 0, b + 0.05, 0.9, START[6] + 4.7, 0.9, START[6] + 4.8, 0, START[7], 0, START[7] + 0.1, 0.8, LENGTH - 0.4, 0.9, LENGTH, 0.4)
    mix[: int(LENGTH * SR)] += tune(LENGTH) * level[: int(LENGTH * SR)] * 0.17

    f = fire(2.4)
    add(1, 0, f * curve(np.arange(len(f)) / SR, 0, 1, 1.6, 1, 2.4, 0), 0.34)
    add(1, 1.62, out_(), 0.35)
    add(3, 0, fire(1.96), 0.3)
    add(11, 0, out_(), 0.35)
    add(11, 1.55, notes((196, 155.56), 0.16, 0.5), 0.2)
    f = fire(5.2)
    t = np.arange(len(f)) / SR
    add(4, 0, f * curve(t, 0, 1, 1.7, 1, 3.05, 0.45, 5.2, 0.45), 0.36)
    for at in (1.7, 2.15, 2.6, 3.05):
        add(4, at, out_(), 0.4)
    add(4, 3.2, notes((659.25, 880), 0.1), 0.16)
    add(5, 0.75, blow(0.35), 0.1)  # breath in
    add(5, 1.2, blow(0.75), 0.3)
    add(5, 2.12, notes((659.25, 783.99, 987.77), 0.08, 0.4), 0.13)
    add(5, 2.6, notes((392, 311.13), 0.14, 0.4), 0.12)
    r = clock(0.3)
    add(5, 3.55, np.sin(2 * np.pi * 45 * r) * (0.5 + 0.5 * np.sin(2 * np.pi * 15 * r)) * r, 0.25)
    add(5, 3.83, boom(), 0.6)
    add(5, 3.9, blow(1.3), 0.2)
    add(5, 5.5, cough(), 0.32)
    f = fire(4.75)
    add(6, 0, f, 0.24)
    add(6, 4.75, out_(), 0.5)
    add(6, 5.45, notes((233.08, 196, 155.56), 0.2, 0.6), 0.14)
    add(7, 1.45, out_(), 0.2)
    add(9, 0.9, blow(0.35), 0.12)
    add(9, 1.25, stamp(), 0.35)
    add(9, 1.28, notes((1046.5, 1318.5, 1568, 2093), 0.055, 0.7), 0.16)
    add(9, 3.56, stamp(), 0.55)
    add(9, 3.58, bell(880), 0.18)
    add(10, 1.7, stamp(), 0.4)
    add(10, 1.72, notes((2093, 2637), 0.07, 0.8), 0.14)
    add(8, 3.65, ignite(), 0.5)
    left = LENGTH - START[8] - 3.75
    add(8, 3.75, fire(left + 0.06), 0.34)
    for s, at, *_ in TEXTS:
        if START[s] + at > 0:
            add(s, at, pop(), 0.07)
    mix = mix[: int(LENGTH * SR)]
    sf.write(OUT / "efectos.wav", mix / max(1, np.abs(mix).max() / 0.95), SR)


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    if len(sys.argv) > 3:
        for n in map(int, sys.argv[3:]):
            frame(n).save(OUT / f"p{n:04d}.jpg")
        sys.exit()
    sound()
    full = OUT / "Dusekkar-fuego-SIN-VOZ.mp4"
    p = subprocess.Popen(["ffmpeg", "-nostdin", "-y", "-v", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(FPS), "-i", "-", "-i", str(OUT / "efectos.wav"), "-af", "loudnorm=I=-16:TP=-1.5:LRA=11", "-ar", "48000", "-c:v", "libx264", "-preset", "medium", "-crf", "17", "-pix_fmt", "yuv420p", "-colorspace", "bt709", "-color_primaries", "bt709", "-color_trc", "bt709", "-c:a", "aac", "-b:a", "192k", "-shortest", "-movflags", "+faststart", str(full)], stdin=subprocess.PIPE)
    with Pool() as pool:
        for data in pool.imap(raw, range(len(LIST)), 8):
            p.stdin.write(data)
    p.stdin.close()
    p.wait()
    subprocess.run(["ffmpeg", "-nostdin", "-y", "-v", "error", "-i", str(full), "-vf", "scale=540:-2:flags=lanczos", "-c:v", "libx264", "-preset", "slow", "-b:v", "480k", "-maxrate", "900k", "-bufsize", "1800k", "-c:a", "aac", "-b:a", "80k", "-movflags", "+faststart", str(OUT / "Dusekkar-fuego-LIGERA.mp4")], check=True)
