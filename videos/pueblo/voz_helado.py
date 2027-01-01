"""The recorded voice laid on "El helado de mi papa": voz_arreglo.py with its own plan. python voz_helado.py eleven-helado-es.npz es OUT_DIR
45, 50, 51, 59, 60, 62 and 65 (longer, or somebody talks on screen) are filmed again with voz-es.luau / voz-en.luau."""
import os
D = os.path.dirname(os.path.abspath(__file__))
g = open(D + "/voz_arreglo.py").read()
a, b = g.index("ORDER = ["), g.index("data = np.load(source)")
g = g[:a] + '''ORDER = [*range(45, 66)]
FILMED = {45: 90, 46: 71, 47: 77, 48: 77, 49: 84, 50: 66, 51: 84, 52: 84, 53: 72, 54: 78, 55: 77, 56: 65, 57: 65, 58: 66, 59: 72, 60: 75, 61: 89, 62: 90, 63: 84, 64: 83, 65: 84}
LONGER = {"es": {45: 96, 51: 118}, "en": {45: 96, 51: 93}}[lang]
TEMPO = {}
SPLIT = {"es": 8, "en": 7}[lang]  # "if it melts..." goes on in 47 from this word
PLAN = {45: (0, 0, None, 0.06), 46: (1, 0, SPLIT, 0.1), 47: (1, SPLIT, None, 0.25), 48: (2, 0, None, 0.1), 49: (3, 0, None, 0.25), 50: (4, 0, None, {"es": 0.95, "en": 0.7}[lang]), 51: (5, 0, None, 0.06),
        52: (6, 0, None, 0.7), 53: (7, 0, None, 0.3), 54: (8, 0, None, 0.15), 55: (9, 0, None, 0.2), 56: (10, 0, None, 0.08), 57: (11, 0, None, 0.4), 58: (12, 0, None, 0.35), 59: (13, 0, None, 0.65),
        60: (14, 0, None, 0.95), 61: (15, 0, None, 0.5), 62: [(16, 0, None, {"es": 0.15, "en": 0.1}[lang]), (17, 0, None, {"es": 1.95, "en": 1.8}[lang])], 63: (18, 0, None, 1.3), 64: (19, 0, None, 0.3), 65: (20, 0, None, 0.7)}
LINES = [t.split() for _, t in json.loads((HERE.parent / "guiones.json").read_text())["helado"][lang]]
''' + g[b:]
# two people may talk in one scene
i, j = g.index("    if scene in PLAN:\n"), g.index("    jaw, lips, on = [], [], []")
body = g[i:j].split("\n", 2)
assert body[1].strip() == "n, a, b, where = PLAN[scene]"
g = g[:i] + "    for n, a, b, where in (PLAN[scene] if isinstance(PLAN[scene], list) else [PLAN[scene]]):\n" + body[2] + g[j:]
exec(compile(g, "voz_helado", "exec"))
