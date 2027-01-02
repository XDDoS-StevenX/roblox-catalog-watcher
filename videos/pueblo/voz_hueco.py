"""The recorded voice laid on "El hueco de la foto": voz_arreglo.py with its own plan. python voz_hueco.py FOLDER es|en OUT_DIR
FOLDER: eleven-hueco-LANG.npz and the lines recorded again, eleven-hueco-LANG-lineaN-TAKE.npz (TAKES says which take).
Only 91 (he speaks to us) is filmed again with voz-es.luau / voz-en.luau."""
import json, os, sys
from pathlib import Path
import numpy as np
D = os.path.dirname(os.path.abspath(__file__))
folder, lang, out = Path(sys.argv[1]), sys.argv[2], Path(sys.argv[3])
TAKES = {"es": {13: 0, 14: 1}, "en": {2: 0, 13: 1, 14: 2}}[lang]
texts = [t for _, t in json.loads(open(D + "/../guiones.json").read())["hueco"][lang]]
old = np.load(folder / f"eleven-hueco-{lang}.npz")
SR, S, B, E, at, i = 24000, [], [], [], 0.0, 0
marks = [0]
OLD = {"es": {13: "Me llega uno cada año.", 14: "Nunca supe de dónde."}, "en": {2: "In this town, if you miss the photo... it leaves your hole.", 13: "I get one every year.", 14: "I never knew from where."}}[lang]
for n, t in enumerate(texts):
    size = len(OLD.get(n, t))
    if n in TAKES:
        d = np.load(folder / f"eleven-hueco-{lang}-linea{n}-{TAKES[n]}.npz")
        x, b, e = d["sound"], d["starts"], d["ends"]
        assert len(b) == len(t), (n, len(b), len(t))
    else:
        b, e = old["starts"][i : i + size], old["ends"][i : i + size]
        u = max(0, b[0] - 0.12)
        nxt = old["starts"][i + size + 1] - 0.05 if i + size + 1 < len(old["starts"]) else 1e9
        x = old["sound"][int(u * SR) : int(min(e[-1] + 0.35, nxt) * SR)]
        b, e = b - u, e - u
    i += size + 1
    S += [x, np.zeros(SR)]
    B += [*(b + at), e[-1] + at]
    E += [*(e + at), e[-1] + at]
    at += len(x) / SR + 1
out.mkdir(parents=True, exist_ok=True)
np.savez(out / "joined.npz", sound=np.concatenate(S), starts=np.array(B[:-1]), ends=np.array(E[:-1]))
sys.argv[1] = str(out / "joined.npz")
g = open(D + "/voz_arreglo.py").read()
a, b = g.index("ORDER = ["), g.index("data = np.load(source)")
g = g[:a] + '''ORDER = [*range(71, 92)]
FILMED = {71: 90, 72: 74, 73: {"es": 99, "en": 105}[lang], 74: 76, 75: 84, 76: 75, 77: 68, 78: 62, 79: 89, 80: 74, 81: 60, 82: 138, 83: {"es": 60, "en": 48}[lang], 84: 115, 85: 98, 86: 50, 87: 90, 88: 88, 89: 84, 90: 87, 91: 89}
LEN = [1.0] * 70 + [3, 2.5, 3.5, 2.6, 2.8, 2.5, 2.3, 2.2, 3, 2.5, 2, 4.6, 1.2, 3.85, 3.3, 1.7, 3, 3, 2.8, 2.9, 3]
LONGER, TEMPO = {}, {}
PLAN = {71: (0, 0, None, 0.05), 72: (1, 0, None, 0.5), 73: (2, 0, None, 0.06), 74: (3, 0, None, 0.15), 75: (4, 0, None, 0.2), 76: (5, 0, None, 0.15), 77: (6, 0, None, 0.2), 78: (7, 0, None, 0.3), 79: (8, 0, None, 0.2),
        80: (9, 0, None, 0.2), 81: (10, 0, None, 0.25), 83: (11, 0, None, 0.1), 84: (12, 0, None, 2.5), 85: [(13, 0, None, 0.3), (14, 0, None, 1.95)], 86: (15, 0, None, 0.2), 87: (16, 0, None, {"es": 1.85, "en": 1.1}[lang]),
        88: (17, 0, None, 0.3), 89: (18, 0, None, 0.4), 90: (19, 0, None, 0.45), 91: (20, 0, None, 0.2)}
LINES = [t.split() for _, t in json.loads((HERE.parent / "guiones.json").read_text())["hueco"][lang]]
''' + g[b:]
i, j = g.index("    if scene in PLAN:\n"), g.index("    jaw, lips, on = [], [], []")
body = g[i:j].split("\n", 2)
g = g[:i] + "    for n, a, b, where in (PLAN[scene] if isinstance(PLAN.get(scene), list) else [PLAN[scene]] if scene in PLAN else []):\n" + body[2] + g[j:]
g = g.replace('f"voz-{lang}.luau"', 'f"voz-hueco-{lang}.luau"')
exec(compile(g, "voz_hueco", "exec"))
