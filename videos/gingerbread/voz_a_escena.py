"""The voice on the approved acting: python voz_a_escena.py eleven-*.npz es|en out_folder
Writes voz.wav, sync.json (for montar.py) and voz.luau (for actor.luau). Every scene keeps its whole acting, only a little faster, always
at one speed, and the phrases are laid where they belong. It never cuts where he is not pausing."""
import json, sys, types
from pathlib import Path
import numpy as np
import soundfile as sf

sys.path.insert(0, str(Path(__file__).parent.parent))
sys.modules.setdefault("kokoro_onnx", types.SimpleNamespace(Kokoro=None))  # voz.py wants it; not used here
import eleven, voz

FPS, SR = 30, 24000
source, lang, out = sys.argv[1], sys.argv[2], Path(sys.argv[3])
LEN = {1: 3.4, 2: 5.6, 3: 2.6, 4: 3.9, 5: 2.4, 12: 2.9, 6: 4.6, 7: 4.4, 8: 2.3, 9: 5.2, 10: 3.4, 11: 6.2}
# scene, speed of the acting, [(line, first word, last word, second of the finished scene where it starts)]
PLAN = {
    "es": [(1, 1.2, [(0, 0, 7, 0.08)]), (2, 1.35, [(1, 0, 3, 0.1), (1, 4, 13, 1.38)]), (3, 1.0, [(2, 0, 4, 0.06)]), (4, 1.2, [(3, 0, 7, 0.15)]),
           (5, 1.15, [(4, 0, 4, 0.06)]), (12, 1.25, [(5, 0, 5, 0.14)]), (6, 1.1, [(6, 0, 5, 0.1), (7, 0, 5, 1.95)]), (7, 1.25, [(8, 0, 3, 0.15), (9, 0, 4, 1.66)]),
           (8, 1.25, [(10, 0, 4, 0.12)]), (9, 1.25, [(11, 0, 3, 0.2), (12, 0, 4, 1.72)]), (10, 1.25, [(13, 0, 8, 0.1)]),
           (11, 1.25, [(14, 0, 2, 0.08), (14, 3, 9, 1.15), (14, 10, 12, 3.2)])],
    "en": [(1, 1.15, [(0, 0, 9, 0.08)]), (2, 1.3, [(1, 0, 13, 0.1)]), (3, 0.95, [(2, 0, 1, 0.05), (2, 2, 7, 1.12)]), (4, 1.2, [(3, 0, 10, 0.15)]),
           (5, 1.25, [(4, 0, 4, 0.06)]), (12, 1.25, [(5, 0, 5, 0.14)]), (6, 1.2, [(6, 0, 4, 0.1), (7, 0, 6, 1.75)]), (7, 1.07, [(8, 0, 5, 0.15), (9, 0, 5, 1.85)]),
           (8, 1.25, [(10, 0, 4, 0.12)]), (9, 1.3, [(11, 0, 2, 0.2), (12, 0, 6, 1.8)]), (10, 1.25, [(13, 0, 10, 0.1)]),
           (11, 1.25, [(14, 0, 2, 0.08), (14, 3, 12, 1.15), (14, 13, 17, 3.2)])],
}[lang]
LINES = [[eleven.spelled(s) for _, s, _ in line["words"]] for line in voz.handwritten(voz.BY_HAND["11459567378"][lang], lang)]
data = np.load(source)
sound, starts, ends = data["sound"], data["starts"], data["ends"]
text = " ".join(" ".join(x) for x in LINES)
assert len(text) == len(starts), "this recording is of another text"
at, WORDS = 0, []
for line in LINES:
    WORDS.append([])
    for w in line:
        WORDS[-1].append((at, at + len(w)))
        at += len(w) + 1

used = sorted((n, w) for _, _, parts in PLAN for n, a, b, _ in parts for w in range(a, b + 1))
assert used == [(n, w) for n, line in enumerate(LINES) for w in range(len(line))], "a word of the script is missing or said twice"


def heard(n, a, b):
    """Start and end of some words by their sound; where the cut falls between two sentences, at the quietest point."""
    x, y = starts[WORDS[n][a][0]], ends[WORDS[n][b][1] - 1]
    quiet = lambda t: min(np.arange(t - 0.14, t + 0.14, 0.005), key=lambda q: np.sqrt(np.mean(sound[max(0, int((q - 0.01) * SR)) : int((q + 0.01) * SR)] ** 2)))
    if a:
        x = quiet(starts[WORDS[n][a][0]])
    y = quiet(starts[WORDS[n][b + 1][0]]) if b + 1 < len(WORDS[n]) else y + 0.25
    i = int(x * SR)
    part = np.abs(sound[i : int(y * SR)])
    loud = np.flatnonzero(np.array([part[k : k + 120].max() for k in range(0, len(part), 120)]) > 0.007)
    for k in np.flatnonzero(np.diff(loud) > 66)[::-1]:  # a breath or click long after the last word is not speech
        if loud[-1] - loud[k + 1] < 30:
            loud = loud[: k + 1]
    return x + loud[0] * 120 / SR, min(y, x + (loud[-1] + 1) * 120 / SR)


OPEN = dict(a=0.62, á=0.62, e=0.42, é=0.42, i=0.24, í=0.24, y=0.24, o=0.48, ó=0.48, u=0.26, ú=0.26, m=0, b=0, p=0, v=0.04, f=0.06)
ROUND = dict(o=0.55, ó=0.55, u=0.9, ú=0.9)
track, sync, offset = np.zeros(70 * SR), [], 0
for scene, rate, parts in PLAN:
    frames, mouth, said, last = round(LEN[scene] / rate * FPS), [], {}, 0
    for n, a, b, where in parts:
        x, y = heard(n, a, b)
        before, after = min(0.03, x), 0.09
        clip = sound[int((x - before) * SR) : int((y + after) * SR)].copy()
        fade = np.linspace(0, 1, int(0.012 * SR))
        clip[: len(fade)] *= fade
        clip[-len(fade) :] *= fade[::-1]
        assert where >= last + 0.05, (scene, n, where, last)
        i = int((offset / FPS + where - before) * SR)
        track[max(0, i) : max(0, i) + len(clip)] += clip
        move = where - x
        for w in range(a, b + 1):
            said[f"{n},{w}"] = round(float(starts[WORDS[n][w][0]] + move) * rate, 3)
        for c in range(WORDS[n][a][0], WORDS[n][b][1]):
            k = text[c].lower()
            mouth.append((starts[c] + move, ends[c] + move, OPEN.get(k, 0.0 if not k.isalpha() else 0.17), ROUND.get(k, 0)))
        last = y + move
    assert last < frames / FPS + 0.02, (scene, last, frames / FPS)
    jaw, lips, speaking = [], [], []
    for f in range(frames):
        x = f / FPS + 0.02
        near = [(o, r) for a, b, o, r in mouth if b > x - 0.03 and a < x + 0.03]
        i = int((offset / FPS + x) * SR)
        g = min(1, float(np.sqrt(np.mean(track[max(0, i - 500) : i + 500] ** 2))) / 0.035)  # the pauses close the mouth
        jaw.append(round(g * float(np.mean([o for o, _ in near])), 2) if near else 0)
        lips.append(round(g * float(np.mean([r for _, r in near])), 2) if near else 0)
        speaking.append(any(a - 0.05 < x < b + 0.05 for a, b, *_ in mouth))
    sync.append(dict(scene=scene, offset=offset, frames=frames, warp=[[0, 0], [frames / FPS, LEN[scene]]], said=said, jaw=jaw, lips=lips, speaking=speaking))
    print(scene, f"{frames / FPS:.2f} s, silent at the end {frames / FPS - last:.2f}")
    offset += frames
track = track[: int(offset / FPS * SR)]
out.mkdir(parents=True, exist_ok=True)
sf.write(out / "voz.wav", track, SR)
(out / "sync.json").write_text(json.dumps(sync))
lua = lambda v: "{" + ",".join(lua(x) for x in v) + "}" if isinstance(v, (list, tuple)) else str(int(v)) if isinstance(v, bool) else f"{v:g}"
(out / "voz.luau").write_text("-- made by voz_a_escena.py\nreturn {" + ",\n".join(f"[{s['scene']}]={{n={s['frames']},warp={lua(s['warp'])},jaw={lua(s['jaw'])},lips={lua(s['lips'])},on={lua(s['speaking'])}}}" for s in sync) + "}\n")
print(f"{offset / FPS:.2f} s")
