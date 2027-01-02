"""Brush strokes for the painted world of "El cuadro de mi papá". Magenta in the mask take = real, stays as filmed."""
import cv2
import numpy as np

cv2.setNumThreads(1)
W, H = 1080, 1920
_r = np.random.default_rng(8)


def _bristles():
    """A still relief: long soft hairs in two directions, like paint on canvas."""
    out = np.zeros((H, W), np.float32)
    for ang, g in ((18, 1.0), (-35, 0.7)):
        n = _r.normal(size=(H, W)).astype(np.float32)
        k = np.zeros((41, 41), np.float32)
        c, s = np.cos(np.radians(ang)), np.sin(np.radians(ang))
        cv2.line(k, (int(20 - 20 * c), int(20 - 20 * s)), (int(20 + 20 * c), int(20 + 20 * s)), 1, 1, cv2.LINE_AA)
        n = cv2.GaussianBlur(cv2.filter2D(n, -1, k / k.sum()), (0, 0), 1.1)
        out += g * n / n.std()
    return out / out.std()


RELIEF = _bristles()


def kuwahara(a, r):
    """Each point takes the calmest of its four corners: flat daubs with clean edges."""
    g = cv2.cvtColor(a, cv2.COLOR_RGB2GRAY)
    k = (r + 1, r + 1)
    m, q, c = cv2.boxFilter(g, -1, k), cv2.boxFilter(g * g, -1, k), cv2.boxFilter(a, -1, k)
    v = q - m * m
    best, out = None, None
    h = (r + 1) // 2
    for dx, dy in ((h, h), (-h, h), (h, -h), (-h, -h)):
        M = np.float32([[1, 0, dx], [0, 1, dy]])
        vv = cv2.warpAffine(v, M, (a.shape[1], a.shape[0]), borderMode=cv2.BORDER_REPLICATE)
        cc = cv2.warpAffine(c, M, (a.shape[1], a.shape[0]), borderMode=cv2.BORDER_REPLICATE)
        w = 1 / (1e-5 + np.maximum(vv, 0)) ** 2
        out = cc * w[..., None] if out is None else out + cc * w[..., None]
        best = w if best is None else best + w
    return out / best[..., None]


def real(mask):
    """Mask take -> 1 where the picture stays as filmed."""
    a = mask.astype(np.float32)
    m = np.minimum(a[..., 0], a[..., 2]) - a[..., 1]
    k = np.clip((m - 150) / 50, 0, 1) * (np.minimum(a[..., 0], a[..., 2]) > 200)
    k = cv2.morphologyEx(k.astype(np.float32), cv2.MORPH_CLOSE, np.ones((7, 7), np.uint8))
    return cv2.GaussianBlur(k, (0, 0), 1.6)


def paint(im, amount=1.0):
    """The whole picture as thick paint."""
    a = im.astype(np.float32) / 255
    s = cv2.resize(a, (W * 2 // 3, H * 2 // 3), interpolation=cv2.INTER_AREA)
    b, f = kuwahara(kuwahara(s, 7), 5), kuwahara(s, 3)
    far = cv2.GaussianBlur(np.abs(f - b).max(2), (0, 0), 2.0)  # eyes, letters and horns keep a finer brush
    k = np.clip((far - 0.05) / 0.12, 0, 1)[..., None]
    s = b + (f - b) * k
    p = cv2.resize(s, (W, H), interpolation=cv2.INTER_CUBIC)
    g = cv2.GaussianBlur(cv2.cvtColor(p, cv2.COLOR_RGB2GRAY), (0, 0), 1.5)
    light = cv2.Sobel(g, -1, 1, 1, ksize=3)  # the edge of each daub catches the light
    p = p * (1 + 0.03 * RELIEF[..., None]) - 0.35 * np.clip(light, -0.12, 0.12)[..., None]
    return np.clip((a + (p - a) * amount) * 255, 0, 255)


def finish(im, k):
    k = k[..., None]
    return im * k + paint(im) * (1 - k)
