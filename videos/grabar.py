"""Records a story of guiones.json with ElevenLabs, line by line, and saves it with its timings:
python3 grabar.py id lang folder [speed] [line,line]   (the numbers of the lines, from 0, to record only those)
Nobody listens to it here: comprobar_voz.py does that afterwards, on another machine."""
import sys
import types
from pathlib import Path

import numpy as np

sys.modules.setdefault("kokoro_onnx", types.SimpleNamespace(Kokoro=None))  # voz.py wants it; not used here
import eleven
import voz

FAST = {"hueco": 1.2}  # Steven, 1 Jan 2027: slow, too many pauses
number, lang, folder, speed, only = (*sys.argv[1:], "", "")[:5]
Path(folder).mkdir(parents=True, exist_ok=True)
texts = [" ".join(eleven.spelled(s) for _, s, _ in line["words"]) for line in voz.handwritten(voz.BY_HAND[number][lang], lang)]
voice = eleven.available(lang, True)
if only:  # each one by itself: elsewhere the end of a line can come cut off
    for take, n in enumerate(only.split(",")):
        sound, starts, ends = eleven.apart(voice, [texts[int(n)]], lang, speed=float(speed or FAST.get(number, 1.1)))
        np.savez_compressed(Path(folder) / f"eleven-{number}-{lang}-linea{n}-{take}.npz", sound=sound, starts=starts, ends=ends)
    sys.exit()
sound, starts, ends = eleven.apart(voice, texts, lang, speed=float(speed or FAST.get(number, 1.1)))
np.savez_compressed(Path(folder) / f"eleven-{number}-{lang}.npz", sound=sound, starts=starts, ends=ends)
print(f"{len(sound) / eleven.SR:.1f} s, {sum(map(len, texts))} characters")
