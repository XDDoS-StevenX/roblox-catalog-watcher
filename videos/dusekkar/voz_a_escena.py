"""The voice sets the pace: python voz_a_escena.py eleven-*.npz lang out_folder
Writes voz.wav (the clips placed on the finished video), sync.json (for montar.py) and voz.luau (for actor.luau: when each frame
of a take happens in the acting, and how the mouth is). The acting of every scene keeps its own clock; the words below pull it."""
import json
import sys
from pathlib import Path

import numpy as np
import soundfile as sf

sys.path.insert(0, str(Path(__file__).parent.parent))
import eleven

FPS, SR = 24, 24000
source, lang, out = sys.argv[1:4]
out = Path(out)
story = json.loads((Path(__file__).parent.parent / "guiones.json").read_text())["1474657"][lang]
import types  # voz.py imports Kokoro, which is not needed here

for name in ("kokoro_onnx",):
    sys.modules.setdefault(name, types.SimpleNamespace(Kokoro=None))
import voz

LINES = [[eleven.spelled(s) for _, s, _ in line["words"]] for line in voz.handwritten(story, lang)]
data = np.load(source)
sound, starts, ends = data["sound"], data["starts"], data["ends"]
text = " ".join(" ".join(x) for x in LINES)
assert len(text) == len(starts), "this recording is of another text"
at, WORDS = 0, []  # per line: (first character, last character)
for line in LINES:
    WORDS.append([])
    for w in line:
        WORDS[-1].append((at, at + len(w)))
        at += len(w) + 1

# Order of the video. say: line, {word: second of the acting where it starts}, second where the line ends. go: silent seconds and
# where the acting gets to. cut: the acting jumps. In a say, a pair (a, b) means: arrive at a and jump to b.
PLAN = {
    "es": [
        (1, 0.0, [("say", 0, {1: 0.4, 5: 1.6, 6: 2.0, 8: 2.75}, 3.35), ("go", 0.3, 3.7)]),
        (2, 0.0, [("say", 1, {3: 0.75, 8: (1.6, 1.7), 10: 2.5}, 4.9)]),
        (3, 0.0, [("say", 2, {6: 1.0}, 1.95)]),
        (11, 0.0, [("say", 3, {7: 1.45}, 2.0), ("go", 0.4, 2.6)]),
        (4, 0.0, [("say", 4, {2: 0.8, 7: 1.65, 12: 3.15}, 4.3), ("go", 0.35, 4.9)]),
        (5, 0.0, [("say", 5, {3: 0.7, 5: 1.1}, 2.0), ("go", 0.3, 2.3)]),
        (12, 0.0, [("say", 6, {2: 0.6, 4: 1.1}, 1.75), ("go", 0.55, 2.4)]),
        (6, 0.0, [("say", 7, {}, 2.95), ("cut", 3.25), ("say", 8, {3: (4.2, 4.72)}, 6.8)]),
        (9, 2.4, [("say", 9, {6: 3.36, 7: 4.0}, 5.55)]),
        (10, 0.0, [("say", 10, {6: 1.7}, 2.7), ("go", 0.9, 3.72), ("go", 0.45, 4.5)]),
        (8, 0.0, [("say", 11, {2: 1.05, 4: 2.4}, 3.35)]),
        (13, 0.0, [("say", 12, {4: 1.5, 7: 2.3, 12: 3.4, 17: 4.6, 23: 5.9}, 6.9), ("go", 0.185, 7.06)]),
    ],
    "en": [
        (1, 0.0, [("say", 0, {1: 0.4, 3: 1.2, 7: 1.6, 8: 2.0, 10: 2.6}, 3.35), ("go", 0.3, 3.7)]),
        (2, 0.0, [("say", 1, {4: 0.75, 8: (1.6, 1.7), 10: 2.5}, 4.9)]),
        (3, 0.0, [("say", 2, {4: 1.0}, 1.95)]),
        (11, 0.0, [("say", 3, {8: 1.45}, 2.0), ("go", 0.4, 2.6)]),
        (4, 0.0, [("say", 4, {1: 0.8, 5: 1.65, 12: 3.15}, 4.3), ("go", 0.35, 4.9)]),
        (5, 0.0, [("say", 5, {1: 0.7, 4: 1.1}, 2.0), ("go", 0.3, 2.3)]),
        (12, 0.0, [("say", 6, {1: 0.6, 3: 1.1}, 1.75), ("go", 0.55, 2.4)]),
        (6, 0.0, [("say", 7, {}, 2.95), ("cut", 3.25), ("say", 8, {3: (4.2, 4.72)}, 6.8)]),
        (9, 2.4, [("say", 9, {3: 3.0, 5: 3.36, 6: 4.0}, 5.55)]),
        (10, 0.0, [("say", 10, {6: 1.7}, 2.7), ("go", 0.9, 3.72), ("go", 0.45, 4.5)]),
        (8, 0.0, [("say", 11, {2: 1.05, 4: 2.4}, 3.35)]),
        (13, 0.0, [("say", 12, {4: 1.5, 7: 2.3, 15: 3.4, 19: 4.6, 26: 5.9}, 6.9), ("go", 0.35, 7.2)]),
    ],
}[lang]
BEFORE, AFTER = 0.05, 0.17  # air around a line, counted from where it really sounds


def heard(n):
    """Start and end of a line by its sound: the letters of the recording can end a little earlier or later."""
    a, b = starts[WORDS[n][0][0]], ends[WORDS[n][-1][1] - 1]
    i = int(a * SR)
    loud = np.flatnonzero(np.abs(sound[i : int((b + 0.25) * SR)]) > 0.006)
    return (i + loud[0]) / SR, (i + loud[-1]) / SR


OPEN = dict(a=0.62, á=0.62, e=0.42, é=0.42, i=0.24, í=0.24, y=0.24, o=0.48, ó=0.48, u=0.26, ú=0.26, m=0, b=0, p=0, v=0.04, f=0.06)
ROUND = dict(o=0.55, ó=0.55, u=0.9, ú=0.9)

track, sync, offset = np.zeros(int(90 * SR)), [], 0
for scene, begin, steps in PLAN:
    T, t, warp, mouth = 0.0, begin, [(0.0, begin)], []
    for kind, *step in steps:
        if kind == "cut":
            t = step[0]
            warp.append((T, t))
        elif kind == "go":
            T, t = T + step[0], step[1]
            warp.append((T, t))
        else:
            n, pins, last = step
            a, b = heard(n)
            before, after = min(BEFORE, a), AFTER
            move = T + before - a  # recording -> take
            clip = sound[int((a - before) * SR) : int((b + after) * SR)].copy()
            fade = np.linspace(0, 1, int(0.008 * SR))
            clip[: len(fade)] *= fade
            clip[-len(fade) :] *= fade[::-1]
            i = int((offset / FPS + T) * SR)
            track[i : i + len(clip)] += clip
            for word, pin in pins.items():
                x = starts[WORDS[n][word][0]] + move - 0.04
                for value in pin if isinstance(pin, tuple) else (pin,):
                    warp.append((x, value))
            for c in range(WORDS[n][0][0], WORDS[n][-1][1]):
                k = text[c].lower()
                mouth.append((starts[c] + move, ends[c] + move, OPEN.get(k, 0.0 if not k.isalpha() else 0.17), ROUND.get(k, 0)))
            T, t = T + before + (b - a) + after, last
            warp.append((T, t))
    frames = round(T * FPS)
    jaw, lips, speaking = [], [], []
    for f in range(frames):
        x = f / FPS + 0.02
        near = [(o, r) for a, b, o, r in mouth if b > x - 0.03 and a < x + 0.03]
        # how loud it is right then closes the mouth in the pauses
        i = int((offset / FPS + x) * SR)
        loud = float(np.sqrt(np.mean(track[max(0, i - 500) : i + 500] ** 2)))
        g = min(1, loud / 0.035)
        jaw.append(round(g * float(np.mean([o for o, _ in near])), 2) if near else 0)
        lips.append(round(g * float(np.mean([r for _, r in near])), 2) if near else 0)
        speaking.append(any(a - 0.05 < x < b + 0.05 for a, b, *_ in mouth))
    sync.append(dict(scene=scene, offset=offset, frames=frames, warp=[[round(float(a), 3), b] for a, b in warp], jaw=jaw, lips=lips, speaking=speaking))
    offset += frames
seconds = offset / FPS
track = track[: int(seconds * SR)]
out.mkdir(parents=True, exist_ok=True)
sf.write(out / "voz.wav", track, SR)
(out / "sync.json").write_text(json.dumps(sync))
lua = lambda v: "{" + ",".join(lua(x) for x in v) + "}" if isinstance(v, (list, tuple)) else str(int(v)) if isinstance(v, bool) else f"{v:g}"
(out / "voz.luau").write_text("-- made by voz_a_escena.py\nreturn {" + ",\n".join(f"[{s['scene']}]={{n={s['frames']},warp={lua(s['warp'])},jaw={lua(s['jaw'])},lips={lua(s['lips'])},on={lua(s['speaking'])}}}" for s in sync) + "}\n")
print(f"{seconds:.2f} s", [(s["scene"], round(s["frames"] / FPS, 2)) for s in sync])
