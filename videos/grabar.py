"""Records a story of guiones.json once with ElevenLabs and saves it with its timings: python3 grabar.py id lang folder
Nobody listens to it here: comprobar_voz.py does that afterwards, on another machine."""
import json
import sys
import types
from pathlib import Path

sys.modules.setdefault("kokoro_onnx", types.SimpleNamespace(Kokoro=None))  # voz.py wants it; not used here
import eleven
import voz

number, lang, folder = sys.argv[1:4]
Path(folder).mkdir(parents=True, exist_ok=True)
lines = voz.handwritten(voz.BY_HAND[number][lang], lang)
sound, _ = eleven.narrate(eleven.available(lang, True), lines, lang, folder)
print(f"{len(sound) / eleven.SR:.1f} s")
