"""Mounts "El cuadro de mi papá" (101-124): montar.py with its own texts, music and the stroke that cuts the painted world.
Same arguments. FRAMES/mask/sN: the same take with ReplicatedStorage.mask=true (real = magenta); the rest is painted by pincel.py."""
import os, sys
D = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, D)
g = open(D + "/montar.py").read()


def cut(s, a, b, new):
    i = s.index(a)
    return s[:i] + new + s[s.index(b, i):]


g = g.replace("list(range(1, 17))", "list(range(101, 125))").replace("Pueblo-", "El-cuadro-")
g = g.replace("LIST = [(s, i)", """CUT = {119: 108}  # the stillness after the stroke
SKIP = {122: 7, 123: 20}  # he comes through the cloth in those frames
if not VOICE.exists():
    at = 0
    for q in ORDER:
        n = CUT.get(q, SYNC[q]["frames"]) - SKIP.get(q, 0)
        z = SKIP.get(q, 0) / FPS
        SYNC[q] = {"scene": q, "offset": at, "frames": n, "warp": [[0, z], [n / FPS, n / FPS + z]]}
        at += n
LIST = [(s, i)""", 1)
g = cut(g, "TEXTS = [\n", "TEXTS = [(*t", '''TEXTS = [
    (101, 0.0, 2.1, LOW, "Mi papá solo miraba/*su cuadro*", "My dad only looked/at *his painting*"),
    (101, 2.1, 9, LOW, "Así que *me metí*/en el cuadro", "So I *got inside*/the painting"),
    (102, 0.0, 9, LOW, "En este pueblo,/a lo que él pinta/*se puede entrar*", "In this town, you can/*walk into* anything/he paints"),
    (103, 0.0, 9, LOW, "El alcalde duerme ahí/*la siesta*", "The mayor takes/*his naps* in there"),
    (104, 0.0, 1.7, LOW, "Y lo que sale mal", "And if something/goes wrong"),
    (104, 1.7, 9, LOW, "lo tapa de blanco/y *se borra*", "he paints it white/and *it's gone*"),
    (105, 0.0, 2.3, LOW, "Yo le pedía/*dibujar conmigo*", "I kept asking him/to *draw with me*"),
    (105, 2.3, 9, LOW, 'Siempre decía:/*"Mañana"*', 'He always said/*"Tomorrow"*'),
    (106, 0.0, 1.9, LOW, "*Diez años*/con el mismo cuadro", "*Ten years*/on the same painting"),
    (106, 1.9, 9, LOW, "Decía que/*algo le faltaba*", "He said *something*/*was missing*"),
    (107, 0.2, 9, LOW, "Yo sabía *qué*", "I knew *what*"),
    (108, 0.0, 1.5, LOW, "Adentro había/*otro papá*", "There was/*another dad* in there"),
    (108, 1.5, 9, LOW, "Ese sí/*me miró*", "That one/*looked at me*"),
    (109, 0.0, 1.3, LOW, "Pero nunca soltaba/*el pincel*", "But he never/put *the brush* down"),
    (109, 1.3, 3.1, LOW, "Para él, yo era/lo que *le faltaba*/al cuadro", "To him, I was/what the painting/was *missing*"),
    (109, 3.1, 9, LOW, "Por eso *tapó*/la salida", "So he *painted over*/the way out"),
    (110, 0.0, 1.9, LOW, "Afuera todos/*aplaudían*", "Outside, everyone/was *clapping*"),
    (110, 1.9, 9, LOW, "Por fin estaba/*completo*", "It was finally/*complete*"),
    (111, 1.1, 9, LOW, "Solo él/*me vio gritar*", "Only he/*saw me screaming*"),
    (115, 2.45, 4.35, LOW, "Lo que mi papá/*borraba*", "Whatever my dad/*erased*"),
    (115, 4.35, 9, LOW, "él lo volvía/*a pintar*", "he *painted again*"),
    (116, 1.2, 2.72, LOW, "Para ganar tenía/que *borrarlo todo*", "To win, he had/to *erase it all*"),
    (116, 2.95, 9, LOW, "*Diez años*", "*Ten years* of it"),
    (117, 0.5, 9, LOW, "¿Mañana?", "Tomorrow?"),
    (118, 2.45, 3.95, 1500, "*Hoy*", "*Today*"),
    (121, 3.5, 5.3, LOW, "Y la salida/*volvió a abrirse*", "And the way out/*opened again*"),
    (122, 1.5, 9, LOW, "No quedó *nada*", "There was *nothing* left"),
]
''')
g = g.replace('''    im = Image.open(SRC / f"s{scene}" / f"{i:04d}.jpg").convert("RGB")
    t = acting(scene, i)
''', '''    t = acting(scene, i)
    im = picture(scene, i, t)
''')
g = g.replace("size, top = 116, 930", 'size, top = 210 if text in ("*Hoy*", "*Today*") else 116, 930')
g = g.replace("def frame(n):", '''import cv2
import pincel

SWING, TOUCH = 59, 103  # frame of 119 where the stroke starts; frame of 120 where his brush touches the ground
X_ = np.arange(W, dtype=np.float32)
LINE = 1190 - 0.27 * X_ + 9 * np.sin(X_ / 190)  # the stroke, from the brush of the real one to the chest of the painted one
NEAR = 1035 - 0.1 * X_ + 6 * np.sin(X_ / 150)  # the same stroke seen from up close
_q = np.random.default_rng(21)
ROUGH = np.stack([np.convolve(np.pad(_q.normal(size=W), 6, mode="edge"), np.ones(13) / 13, "valid") for _ in range(2)]).astype(np.float32)
YY = np.arange(H, dtype=np.float32)[:, None]
DRIPS = [(int(x), float(l), float(w)) for x, l, w in zip(_q.uniform(20, W - 20, 15), _q.uniform(60, 330, 15), _q.uniform(5, 11, 15))]


def load(scene, i, folder=""):
    for j in (i, i - 1, i + 1, i - 2, i + 2):
        p = SRC / folder / f"s{scene}" / f"{j:04d}.jpg"
        if p.exists():
            return np.asarray(Image.open(p).convert("RGB"))
    return None


def stroke(line, thick, tip):
    """A dry white brush stroke, alpha 0-1, drawn from the right as far as x = tip."""
    up, down = line - thick * (1 + 0.5 * ROUGH[0]), line + thick * (1 + 0.5 * ROUGH[1])
    a = np.clip(YY - up, 0, 1) * np.clip(down - YY, 0, 1)
    v = (YY - line) / thick
    hair = np.sin(v * 9 + 0.6 * np.sin(X_ / 240)) * 0.5 + 0.5  # the hairs of the brush run along it
    dry = np.clip((420 - X_) / 420, 0, 1) * 0.3  # less paint towards the end
    a = a * (1 - dry * hair)
    return (a * np.clip((X_ - tip - 60 * np.abs(v) ** 2) / 26, 0, 1)).astype(np.float32)


def sketch(im):
    """What is under the paint: a pencil drawing on paper."""
    e = cv2.GaussianBlur(cv2.cvtColor(im.astype(np.float32), cv2.COLOR_RGB2GRAY), (0, 0), 2)
    m = np.hypot(cv2.Sobel(e, -1, 1, 0), cv2.Sobel(e, -1, 0, 1))
    k = np.clip((m - 14) / 60, 0, 1)[..., None]
    return np.array((250, 247, 238), np.float32) * (1 - k) + np.array((70, 66, 74), np.float32) * k


def split(world, k, n):
    """The painted world, cut along LINE, opens. k: where the real one is (kept), n: frames since the cut."""
    hole = cv2.dilate((k > 0.02).astype(np.uint8), np.ones((15, 15), np.uint8))
    small = cv2.inpaint(cv2.resize(world, (W // 4, H // 4), interpolation=cv2.INTER_AREA).clip(0, 255).astype(np.uint8), cv2.resize(hole, (W // 4, H // 4), interpolation=cv2.INTER_NEAREST), 5, cv2.INPAINT_TELEA)
    big = cv2.resize(small, (W, H), interpolation=cv2.INTER_CUBIC).astype(np.float32)
    soft = cv2.GaussianBlur(hole.astype(np.float32), (0, 0), 3)[..., None]
    world = world * (1 - soft) + big * soft
    u = min(1, n / 46)
    d = 16 * min(1, n / 2) + 175 * u ** 2.2  # a jolt, then it slides slower than one would like
    gap = 10 * min(1, n / 2) + 46 * u ** 1.6
    out = np.empty((H, W, 3), np.float32)
    out[:] = (252, 250, 244)
    for side, v in ((-1, 1.0), (1, 0.4)):
        dx, dy = -side * d * v, side * d * v * 0.27 + side * gap
        M = np.float32([[1, 0, dx], [0, 1, dy]])
        edge = LINE + side * (8 + 6 * ROUGH[0 if side < 0 else 1])
        a = np.clip((YY - edge) * side, 0, 1).astype(np.float32)
        a = cv2.warpAffine(a, M, (W, H), borderMode=cv2.BORDER_REPLICATE)[..., None]
        q = cv2.warpAffine(world, M, (W, H), borderValue=(252, 250, 244))
        out = out * (1 - a) + q * a
    fall = np.zeros((H, W), np.float32)  # white paint runs down from the cut
    for x, l, w in DRIPS:
        y0 = LINE[x] + gap + 0.27 * d * 0.4 - 6
        y1 = y0 + l * min(1, max(0, n - 4) / 34) ** 0.8
        if y1 > y0 + 2:
            cv2.line(fall, (x, int(y0)), (x, int(y1)), 1, int(w), cv2.LINE_AA)
            cv2.circle(fall, (x, int(y1)), int(w * 0.85), 1, -1, cv2.LINE_AA)
    return out * (1 - fall[..., None]) + np.float32((252, 250, 244)) * fall[..., None]


def shake(a, n, size):
    if not 0 <= n < 9:
        return a
    z = size * (1 - n / 9) ** 1.5
    dx, dy = z * np.sin(n * 2.6 + 1), z * np.cos(n * 3.3)
    e = 1 + 2 * size / W * 1.05 * (1 - n / 9)
    return cv2.warpAffine(a.astype(np.float32), np.float32([[e, 0, W / 2 * (1 - e) + dx], [0, e, H / 2 * (1 - e) + dy]]), (W, H), borderMode=cv2.BORDER_REPLICATE)


def picture(scene, i, t):
    i = round(t * FPS) + 1  # the frame of the take
    a = load(scene, i).astype(np.float32)
    m = load(scene, i, "mask") if scene <= 121 and scene != 111 else None
    if m is not None:
        k = pincel.real(m)
        world = pincel.paint(a)
        if scene == 119 and i >= SWING:
            s = stroke(LINE, 23, W - (i - SWING + 1) / 4 * (W + 90))[..., None]
            world = world * (1 - s) + 255 * s
        if scene == 120:
            if i <= 82:
                s = stroke(NEAR, 17, -99)[..., None]
                world = world * (1 - s) + 255 * s
            elif i < TOUCH:
                s = stroke(LINE, 23, -99)[..., None]
                world = world * (1 - s) + 255 * s
            else:
                world = shake(split(world, k, i - TOUCH + 1), i - TOUCH, 26)
        if scene == 121 and i <= 37:  # the world stays cut
            world = split(world, k, 20)
        a = a * k[..., None] + world * (1 - k[..., None])
    if scene == 116 and i > 92:  # a corner of the sleeve comes out of his palm
        b = a[1300:1560, 430:720]
        n, lab, st, _ = cv2.connectedComponentsWithStats((b.max(2) < 165).astype(np.uint8), connectivity=8)
        spot = np.zeros(b.shape[:2], np.uint8)
        for q in range(1, n):
            x, y, w, h, area = st[q]
            if 30 < area < 4000 and x > 0 and y > 0 and x + w < b.shape[1] and y + h < b.shape[0]:
                spot[lab == q] = 1
        if spot.any():
            a[1300:1560, 430:720] = cv2.inpaint(np.clip(b, 0, 255).astype(np.uint8), cv2.dilate(spot, np.ones((9, 9), np.uint8)), 5, cv2.INPAINT_TELEA)
    if scene == 116:
        a = shake(a, i - 82, 30)
    if scene == 112:
        a = shake(a, i - 43, 16)
    if scene == 122:
        a = shake(a, i - 12, 16)
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8))


def frame(n):''')
exec(compile(open(D + "/sonido_pintor.py").read(), "sonido_pintor", "exec"))
if __name__ == "__main__":
    exec(compile(g, "montar_pintor", "exec"))
