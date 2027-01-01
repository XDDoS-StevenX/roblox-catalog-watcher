"""Narration with ElevenLabs, timed by its own character timings. Used only when the key exists and a voice was chosen in
voces.json; on any failure voz.py goes on with Kokoro, which is free and runs here.
python3 eleven.py muestras carpeta   records the same sentence with every candidate of voces.json, to choose by ear.
python3 eleven.py populares          lists the most used voices of the public library, with how much each is used."""
import base64
import hashlib
import json
import os
import sys
import urllib.error
import urllib.request
from pathlib import Path

import numpy as np

SR = 24000
URL = os.environ.get("ELEVENLABS_URL", "https://api.elevenlabs.io")
CHOICES = json.loads((Path(__file__).parent / "voces.json").read_text())


def spelled(said):
    """What is sent: the words themselves, without the spellings that only help Kokoro."""
    return said.replace("\x01", "").replace("Roebucks", "Robux").replace("Róbux", "Robux")


def request(voice, text, lang, **more):
    """Audio at 24 kHz and when each character of `text` starts and ends."""
    body = {"text": text, "model_id": CHOICES["model"], "voice_settings": CHOICES["settings"], **more}
    if CHOICES["model"] != "eleven_multilingual_v2":
        body["language_code"] = lang
    ask = urllib.request.Request(f"{URL}/v1/text-to-speech/{voice}/with-timestamps?output_format=pcm_24000", json.dumps(body).encode(),
                                 {"xi-api-key": os.environ["ELEVENLABS_API_KEY"].strip(), "content-type": "application/json"})
    try:
        with urllib.request.urlopen(ask, timeout=120) as r:
            answer = json.load(r)
    except urllib.error.HTTPError as e:
        raise RuntimeError(f"ElevenLabs {e.code}: {e.read()[:300].decode(errors='replace')}") from None
    sound = np.frombuffer(base64.b64decode(answer["audio_base64"]), "<i2") / 32768
    times = answer["alignment"]
    if "".join(times["characters"]) != text:
        raise RuntimeError("ElevenLabs timed a different text")
    return sound, times["character_start_times_seconds"], times["character_end_times_seconds"]


def available(lang, limited):
    """The chosen voice, or None to stay with Kokoro."""
    chosen = CHOICES["chosen"][lang]
    return (chosen.get("limited" if limited else "rest") or None) if os.environ.get("ELEVENLABS_API_KEY") else None


def estimate(lines, lang):
    """Seconds it will take, without spending credits. Numbers are spelled out."""
    return sum(len(spelled(s)) + 1 for l in lines for _, s, _ in l["words"]) / 21 + sum(l.get("tail", 0) for l in lines)


def narrate(voice, lines, lang, folder, again=False):
    """Like narrate() in voz.py: one recording for the whole script, so it sounds like one person telling it."""
    text, spans = "", []
    for line in lines:
        for _, said, _ in line["words"]:
            word = spelled(said)
            text += " " if text else ""
            spans.append((len(text), len(text) + len(word)))
            text += word
    # The same words with the same voice are paid for once, unless they came out wrong.
    saved = Path(folder) / f"eleven-{hashlib.sha256(json.dumps([voice, text, CHOICES['model'], CHOICES['settings']]).encode()).hexdigest()[:16]}.npz"
    if saved.exists() and not again:
        sound, starts, ends = (np.load(saved)[k] for k in ("sound", "starts", "ends"))
    else:
        sound, starts, ends = request(voice, text, lang)
        np.savez_compressed(saved, sound=sound, starts=starts, ends=ends)
    times = [(float(starts[a]), float(ends[b - 1])) for a, b in spans]
    audio, clock, k = [], 0.0, 0
    for line in lines:
        mine = times[k : k + len(line["words"])]
        # These voices rest up to a second between sentences. A short video needs less: what is longer is cut from the silence.
        before = min(0.12, (mine[0][0] - times[k - 1][1]) / 2) if k else mine[0][0]
        k += len(mine)
        after = min(0.2, (times[k][0] - mine[-1][1]) / 2) if k < len(times) else 0.3
        a, b = int(max(0.0, mine[0][0] - before) * SR), int((mine[-1][1] + after) * SR)
        move = clock - a / SR
        line.pop("pause", None)
        line["start"] = clock
        line["words"] = [{"text": w, "start": x + move, "end": max(x + 0.05, y) + move, "events": e} for (w, _, e), (x, y) in zip(line["words"], mine)]
        piece = sound[a:b].copy()
        fade = np.linspace(0, 1, int(0.01 * SR))
        piece[: len(fade)] *= fade
        piece[-len(fade) :] *= fade[::-1]
        piece = np.concatenate([piece, np.zeros(int(line.pop("tail", 0) * SR))])
        audio.append(piece)
        clock += len(piece) / SR
        line["end"] = clock
    return np.concatenate(audio), lines


def apart(voice, texts, lang, gap=0.5, speed=None):
    """Every line recorded on its own, knowing what goes before and after it. In one long recording the voice runs some
    sentences together, and no cut between them is clean. Same shape as request(), with `gap` seconds of silence between lines."""
    more = {"voice_settings": {**CHOICES["settings"], "speed": speed}} if speed else {}
    pieces, starts, ends, clock = [], [], [], 0.0
    for n, text in enumerate(texts):
        sound, a, b = request(voice, text, lang, previous_text=" ".join(texts[:n])[-300:], next_text=" ".join(texts[n + 1 :])[:300], **more)
        if n:
            starts.append(clock - gap)
            ends.append(clock)
        starts += [clock + x for x in a]
        ends += [clock + x for x in b]
        pieces += [sound, np.zeros(int(gap * SR))]
        clock += (len(sound) + int(gap * SR)) / SR
    return np.concatenate(pieces), np.array(starts), np.array(ends)


def samples(folder):
    import soundfile as sf

    folder = Path(folder)
    folder.mkdir(parents=True, exist_ok=True)
    worked = 0
    for lang, people in CHOICES["candidates"].items():
        for name, voice in people.items():
            try:
                sf.write(folder / f"{lang}-{name}.mp3", request(voice, CHOICES["sample"][lang], lang)[0], SR)
                worked += 1
                print(f"{lang} {name}: ok")
            except Exception as e:  # one voice that is gone must not stop the others
                print(f"::warning::{lang} {name}: {e}")
    if not worked:
        sys.exit("No voice could be recorded.")


def popular():
    """The library's own numbers: characters spoken with each voice in the last 7 days and in the last year."""
    for lang, extra in (("en", ""), ("en", "&use_cases=social_media"), ("es", ""), ("es", "&use_cases=social_media")):
        for sort in ("usage_character_count_7d", "usage_character_count_1y"):
            url = f"{URL}/v1/shared-voices?page_size=25&language={lang}&sort={sort}{extra}"
            try:
                with urllib.request.urlopen(url, timeout=60) as r:
                    found = json.load(r)["voices"]
            except urllib.error.HTTPError as e:
                print(f"::warning::{lang} {sort}: {e.code} {e.read()[:300].decode(errors='replace')}")
                continue
            print(f"== {lang}{extra} {sort}")
            for v in found:
                print("|".join(str(v.get(k)) for k in ("name", "voice_id", "gender", "age", "accent", "use_case", "usage_character_count_7d", "usage_character_count_1y", "cloned_by_count", "notice_period", "rate", "free_users_allowed")))


if __name__ == "__main__":
    popular() if sys.argv[1] == "populares" else samples(sys.argv[2])
