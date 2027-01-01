"""The recorded voice laid on "Lo que se arregla": python voz_arreglo.py eleven-arreglo-es.npz es OUT_DIR
Writes voz.wav, sync.json (montar_arreglo.py), textos.json (when each text is said) and voz.luau (mouths, for actor.luau).
Scenes keep the length they were filmed with, except the ones in LONGER: those and the talking ones (TALK) are filmed again with voz.luau."""
import json, re, subprocess, sys, tempfile
from pathlib import Path
import numpy as np
import soundfile as sf

HERE = Path(__file__).parent
source, lang, out = sys.argv[1], sys.argv[2], Path(sys.argv[3])
FPS, SR = 30, 24000
LEN = [float(x) for x in re.search(r"local LEN=\{([^}]*)\}", (HERE / "head.luau").read_text())[1].split(",")]
ORDER = [*range(23, 33), 44, *range(33, 44)]
FILMED = {23: 89, 24: 68, 25: 78, 26: 65, 27: 71, 28: 75, 29: 81, 30: 75, 31: 60, 32: 84, 44: 57, 33: 53, 34: 80, 35: 77, 36: 71, 37: 71, 38: 83, 39: 84, 40: 78, 41: 81, 42: 75, 43: 80}
LONGER = {"es": {24: 84, 25: 96}, "en": {24: 73, 25: 90}}[lang]
TEMPO = {"es": {1: 1.08, 2: 1.08}, "en": {0: 1.1, 1: 1.08, 2: 1.08}}[lang]  # line: a little faster
# scene: (line, first word, last word or None, second of the finished scene where it starts)
SPLIT = {"es": 8, "en": 8}[lang]  # the line of the photo goes on in scene 44 from this word
PLAN = {23: (0, 0, None, 0.04), 24: (1, 0, None, 0.06), 25: (2, 0, None, 0.06), 26: (3, 0, None, 0.1), 27: (4, 0, None, 0.1), 28: (5, 0, None, 0.1), 29: (6, 0, None, 0.2), 30: (7, 0, None, 0.1),
        31: (8, 0, None, 0.12), 32: (9, 0, SPLIT, 0.1), 44: (9, SPLIT, None, 0.15), 34: (10, 0, None, 0.7), 35: (11, 0, None, 0.35), 36: (12, 0, None, 0.1), 37: (13, 0, None, 0.25), 38: (14, 0, None, 0.1),
        39: (15, 0, None, 0.08), 41: (16, 0, None, 0.1), 43: (17, 0, None, 0.6)}
LINES = [t.split() for _, t in json.loads((HERE.parent / "guiones.json").read_text())["arreglo"][lang]]
data = np.load(source)
sound, starts, ends = data["sound"], data["starts"], data["ends"]
text = " ".join(" ".join(x) for x in LINES)
assert len(text) == len(starts), "this recording is of another text"


def voice(n):
    """One line, at its own pace: sound, and start/end of every character."""
    a = sum(len(" ".join(x)) + 1 for x in LINES[:n])
    b = a + len(" ".join(LINES[n]))
    x, y = starts[a], ends[b - 1]
    piece = sound[max(0, int((x - 0.1) * SR)) : int((y + 0.3) * SR)]
    shift, q = min(0.1, x), TEMPO.get(n, 1)
    s, e = starts[a:b] - x + shift, ends[a:b] - x + shift
    # a rest inside the line of more than 0.4 s is shortened to that, from the middle of its silence
    loud = np.flatnonzero(np.array([np.abs(piece[k : k + 120]).max() for k in range(0, len(piece), 120)]) > 0.01)
    for k in np.flatnonzero(np.diff(loud) * 120 / SR > 0.4)[::-1]:
        u, v = loud[k] * 120 / SR + 0.2, loud[k + 1] * 120 / SR - 0.2
        if loud[k + 1] * 120 / SR > e[-1]:  # a breath after the last word
            continue
        print("   shorter rest:", LINES[n][0], f"{v - u:.2f} s")
        piece = np.concatenate([piece[: int(u * SR)], piece[int(v * SR) :]])
        s, e = (np.where(z > v, z - (v - u), np.minimum(z, u)) for z in (s, e))
    if q != 1:
        with tempfile.TemporaryDirectory() as d:
            sf.write(d + "/a.wav", piece, SR)
            subprocess.run(["ffmpeg", "-v", "error", "-i", d + "/a.wav", "-af", f"atempo={q}", d + "/b.wav"], check=True)
            piece = sf.read(d + "/b.wav")[0]
    return piece, s / q, e / q


OPEN = dict(a=0.62, á=0.62, e=0.42, é=0.42, i=0.24, í=0.24, y=0.24, o=0.48, ó=0.48, u=0.26, ú=0.26, m=0, b=0, p=0, v=0.04, f=0.06)
ROUND = dict(o=0.55, ó=0.55, u=0.9, ú=0.9)
track, sync, offset, spoken = np.zeros(70 * SR), [], 0, []
for scene in ORDER:
    frames, mouth = LONGER.get(scene, FILMED[scene]), []
    length = LEN[scene - 1] if scene in LONGER else frames / FPS
    rate = length / (frames / FPS)
    if scene in PLAN:
        n, a, b, where = PLAN[scene]
        piece, s, e = voice(n)
        at, W = 0, []
        for w in LINES[n]:
            W.append((at, at + len(w)))
            at += len(w) + 1
        level = lambda t: np.sqrt(np.mean(piece[max(0, int((t - 0.01) * SR)) : int((t + 0.01) * SR)] ** 2))
        quiet = lambda t: min(np.arange(t - 0.14, t + 0.1, 0.005), key=level)
        x = quiet(s[W[a][0]]) if a else 0.0
        y = quiet(s[W[b][0]]) if b else len(piece) / SR
        clip = piece[int(x * SR) : int(y * SR)]
        loud = np.flatnonzero(np.abs(clip) > 0.01)
        first, last = max(0, loud[0] - int(0.03 * SR)), min(len(clip), loud[-1] + int(0.1 * SR))
        clip = clip[first:last].copy()
        fade = np.linspace(0, 1, int(0.012 * SR))
        clip[: len(fade)] *= fade
        clip[-len(fade) :] *= fade[::-1]
        v = np.sqrt(np.mean(clip[np.abs(clip) > 0.02] ** 2))  # every line as loud as the others, and no single shout that holds the rest down
        clip = np.tanh(clip * 0.16 / v / 0.6) * 0.6
        i = int((offset / FPS + where) * SR)
        track[i : i + len(clip)] += clip
        move = where - x - first / SR
        over = where + len(clip) / SR - 0.1 - frames / FPS
        print(scene, f"{frames / FPS:.2f} s, quiet at the end {-over:.2f}")
        assert over < 0.0, (scene, "the voice does not fit")
        for w in range(a, b or len(LINES[n])):
            spoken.append((scene, LINES[n][w], max(0, float(s[W[w][0]]) + move) * rate))
            mouth += [(s[c] + move, e[c] + move, OPEN.get(k, 0.0 if not k.isalpha() else 0.17), ROUND.get(k, 0)) for c, k in zip(range(*W[w]), LINES[n][w].lower())]
    jaw, lips, on = [], [], []
    for f in range(frames):
        x = f / FPS + 0.02
        near = [(o, r) for a, b, o, r in mouth if b > x - 0.03 and a < x + 0.03]
        i = int((offset / FPS + x) * SR)
        g = min(1, float(np.sqrt(np.mean(track[max(0, i - 500) : i + 500] ** 2))) / 0.035)
        jaw.append(round(g * float(np.mean([o for o, _ in near])), 2) if near else 0)
        lips.append(round(g * float(np.mean([r for _, r in near])), 2) if near else 0)
        on.append(any(a - 0.05 < x < b + 0.05 for a, b, *_ in mouth))
    sync.append(dict(scene=scene, offset=offset, frames=frames, warp=[[0, 0], [frames / FPS, length]], jaw=jaw, lips=lips, on=on))
    offset += frames
assert len(spoken) == sum(map(len, LINES)), "a word of the script is missing"
out.mkdir(parents=True, exist_ok=True)
sf.write(out / "voz.wav", track[: int(offset / FPS * SR)], SR)
(out / "sync.json").write_text(json.dumps(sync))
(out / "dicho.json").write_text(json.dumps(spoken))
lua = lambda v: "{" + ",".join(lua(x) for x in v) + "}" if isinstance(v, (list, tuple)) else str(int(v)) if isinstance(v, bool) else f"{v:g}"
made = {s["scene"]: s for s in sync}
rows = [f"[{q}]=" + ("{n=%d,warp=%s,jaw=%s,lips=%s,on=%s}" % ((s := made[q])["frames"], lua(s["warp"]), lua(s["jaw"]), lua(s["lips"]), lua(s["on"])) if q in made else "{n=%d}" % round(LEN[q - 1] * FPS)) for q in range(1, len(LEN) + 1)]
(HERE / f"voz-{lang}.luau").write_text("-- made by voz_arreglo.py\nreturn {" + ",\n".join(rows) + "}\n")
print(f"{offset / FPS:.2f} s")
