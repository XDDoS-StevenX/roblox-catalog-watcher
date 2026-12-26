"""Cuts out a take filmed in Studio with filmar.lua: python recortar.py take.mp4 folder  ->  folder/0000.webp, 0001.webp...
Each frame was shot over black and over white: what changes between the two is see-through. Needs numpy, pillow and ffmpeg."""
import os
import subprocess
import sys

import numpy as np
from PIL import Image

source, folder = sys.argv[1:3]
os.makedirs(folder, exist_ok=True)
size = subprocess.run(["ffprobe", "-v", "error", "-select_streams", "v:0", "-show_entries", "stream=width,height", "-of", "csv=p=0", source], capture_output=True, text=True, check=True).stdout
W, H = map(int, size.strip().split(",")[:2])
SCREEN = (1507.2, 690.4)  # of the Studio window, where the squares with the frame number were placed
sx, sy = W / SCREEN[0], H / SCREEN[1]
corner = (slice(8, 40), slice(1700, 1780))  # always background


def number(frame):
    value = 0
    for bit in range(13):
        y = 4 + bit * 28 + 11 if bit < 6 else SCREEN[1] - 26 - (bit - 6) * 28 + 11
        r, g, b = frame[int(y * sy), int((SCREEN[0] - 15) * sx)].astype(int)
        if bit == 12:
            if not (r > 150 and g < 90):  # the red square: without it this is not a frame of the take
                return None
        elif r + g + b > 380:
            value |= 1 << bit
    return value


def cut(i, black, white, level):
    if black is None or white is None:
        return print("missing", i)
    black, white = black.astype(np.float32), white.astype(np.float32)
    alpha = 1 - np.clip((white - black) / level, 0, 1).min(2)
    alpha = np.maximum(alpha, black.max(2) / 255)  # light over black needs some opacity of its own
    alpha[alpha < 0.02] = 0
    color = np.where(alpha[..., None] > 0, black / np.maximum(alpha[..., None], 1e-3), 0).clip(0, 255)
    picture = Image.fromarray(np.dstack([color, alpha * 255]).round().astype("uint8"))
    # Without the squares, and upright: the camera was lying on its side.
    picture.crop((0, 0, int((SCREEN[0] - 34) * sx), H)).transpose(Image.ROTATE_90).save(f"{folder}/{i:04d}.webp", quality=92, method=2)


video = subprocess.Popen(["ffmpeg", "-nostdin", "-v", "error", "-i", source, "-map", "0:v:0", "-f", "rawvideo", "-pix_fmt", "rgb24", "-"], stdout=subprocess.PIPE, bufsize=1 << 24)
current, black, white, level, count = None, None, None, 224.0, 0
while len(data := video.stdout.read(W * H * 3)) == W * H * 3:
    frame = np.frombuffer(data, np.uint8).reshape(H, W, 3)
    i = number(frame)
    if i is None:
        continue
    if i != current:
        if current is not None:
            cut(current, black, white, level)
            count += 1
        current, black, white = i, None, None
    back = frame[corner].mean()
    if back < 12:
        black = frame  # the last black one and the first white one: the closest in time
    elif back > 200 and white is None:
        white, level = frame, float(np.median(frame[corner]))
print(source, count, "frames")
