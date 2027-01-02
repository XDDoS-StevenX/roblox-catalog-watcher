"""The recorded voice laid on "El hueco de la foto" (version 4: one line per scene, said without rests, 1 Jan 2027):
voz_arreglo.py with its own plan. python voz_hueco.py FOLDER es|en OUT_DIR   FOLDER/LANG/eleven-hueco-LANG.npz
Each scene is cut, in each language, as soon as he has finished speaking, unless something is still happening.
Only 91 (he speaks to us) is filmed with voz-hueco-es.luau / voz-hueco-en.luau."""
import json, os, sys
import numpy as np
D = os.path.dirname(os.path.abspath(__file__))
folder, lang, out = sys.argv[1:4]
sys.argv = [sys.argv[0], f"{folder}/{lang}/eleven-hueco-{lang}.npz", lang, out]
# scene: the voice starts at, rest after it, shortest, longest (as filmed)
SHAPE = {71: (.05, .1, 1.9, 3), 72: (.05, .1, 1.8, 2.7), 73: (.05, .15, 3.0, 4.1), 74: (.06, .1, 2.25, 2.6), 75: (.06, .15, 2.5, 3.4), 76: (.06, .2, 1.9, 2.5), 77: (.05, .1, 1.5, 2.3), 78: (.05, .15, 1.5, 2.2), 79: (.06, .15, 3.4, 4.7),
         80: (.05, .15, 3.0, 4), 81: (.12, .1, 1.6, 2), 82: (.25, 0, 4.6, 4.6), 83: (.08, .15, 2.0, 3.6), 84: (.35, .2, 3.1, 3.84), 85: (.06, .15, 2.2, 3.27), 86: (.08, .05, 1.2, 1.67), 87: (1.0, .25, 3.1, 4.5), 88: (.06, .3, 3.0, 4),
         89: (.08, .15, 1.7, 2.8), 90: (.1, .3, 2.55, 3), 91: (.15, .5, 2.6, 2.97)}
g = open(D + "/voz_arreglo.py").read()
a, b = g.index("ORDER = ["), g.index("data = np.load(source)")
g = g[:a] + '''ORDER = [*range(71, 92)]
LEN = [1.0] * 70 + [3, 2.7, 4.1, 2.6, 3.4, 2.5, 2.3, 2.2, 4.7, 4.0, 2, 4.6, 1.2, 3.85, 3.3, 1.7, 4.5, 4.0, 2.8, 3.0, 3]
LONGER, TEMPO = {}, {}
PLAN = {q: (q - 71, 0, None, SHAPE[q][0]) for q in ORDER}
LINES = [t.split() for _, t in json.loads((HERE.parent / "guiones.json").read_text())["hueco"][lang]]
''' + g[b:]
g = g.replace("* 120 / SR > 0.4)", "* 120 / SR > 0.26)").replace("* 120 / SR + 0.2,", "* 120 / SR + 0.12,").replace("* 120 / SR - 0.2\n", "* 120 / SR - 0.12\n")  # hardly any rest inside a line
g = g.replace("OPEN = dict", '''def said_(n):  # seconds from the first sound to the last
    x = np.flatnonzero(np.abs(voice(n)[0]) > 0.01)
    return (x[-1] - x[0]) / SR


FILMED = {q: round(min(z, max(y, w + said_(q - 71) + .1 + r)) * FPS) for q, (w, r, y, z) in SHAPE.items()}
OPEN = dict''', 1)
g = g.replace('f"voz-{lang}.luau"', 'f"voz-hueco-{lang}.luau"')
exec(compile(g, "voz_hueco", "exec"))
