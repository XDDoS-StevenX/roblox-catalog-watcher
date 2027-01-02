"""Takes the empty silences out of a voiced story without filming again (Steven, 1 Jan 2027: the voice is slow, with too many pauses).
python acortar.py OLD_OUT_DIR NEW_OUT_DIR arreglo|helado   Then mount again with montar_arreglo.py / montar_helado.py.
Each scene ends REST seconds after his last word, never before KEEP: what has to be seen, and the silences that carry a feeling or a joke."""
import json, sys
from pathlib import Path
import numpy as np
import soundfile as sf

old, new, story = Path(sys.argv[1]), Path(sys.argv[2]), sys.argv[3]
REST, FPS = 0.2, 30
KEEP = {"arreglo": {23: 2.9, 26: 1.7, 27: 2.0, 28: 1.7, 29: 2.15, 30: 1.6, 31: 1.5, 32: 2.1, 44: 1.5, 33: 1.3, 34: 2.1, 35: 1.55, 36: 1.5, 37: 1.6, 38: 2.0, 39: 2.3, 40: 1.9, 41: 1.5, 42: 1.5, 43: 2.3},
        "helado": {45: 2.8, 46: 1.75, 47: 1.55, 48: 1.7, 49: 2.1, 50: 1.75, 52: 1.9, 53: 1.5, 54: 1.95, 55: 1.8, 56: 1.9, 57: 1.5, 58: 1.6, 59: 1.65, 60: 2.1, 61: 2.45, 62: 2.5, 63: 2.4, 64: 2.25, 65: 2.5}}[story]
voice, rate = sf.read(old / "voz.wav")
out, parts, at = [], [], 0
for x in json.loads((old / "sync.json").read_text()):
    a, n = round(x["offset"] / FPS * rate), x["frames"]
    piece = voice[a : a + round(n / FPS * rate)]
    loud = np.flatnonzero(np.abs(piece) > 0.004)
    end = loud[-1] / rate + REST if len(loud) else 0
    m = min(n, round(max(end, KEEP.get(x["scene"], 0)) * FPS))
    last = np.interp(m / FPS, *zip(*x["warp"]))
    out.append({**x, "offset": at, "frames": m, "warp": [w for w in x["warp"] if w[0] < m / FPS] + [[m / FPS, float(last)]], **{k: x[k][:m] for k in ("jaw", "lips", "on")}})
    clip = piece[: round(m / FPS * rate)]
    parts.append(np.pad(clip, (0, round((at + m) / FPS * rate) - round(at / FPS * rate) - len(clip))) if len(clip) <= round((at + m) / FPS * rate) - round(at / FPS * rate) else clip[: round((at + m) / FPS * rate) - round(at / FPS * rate)])
    at += m
new.mkdir(parents=True, exist_ok=True)
sf.write(new / "voz.wav", np.concatenate(parts), rate)
(new / "sync.json").write_text(json.dumps(out))
(new / "dicho.json").write_text((old / "dicho.json").read_text())
print(f"{len(voice) / rate:.1f} s -> {at / FPS:.1f} s")
