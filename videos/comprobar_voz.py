"""Listens to a finished narration and compares it with its script. Nobody else hears the video before it is posted,
and a voice once said "cinco mil" for 50.000. Whisper runs on this machine: nothing is sent anywhere."""

import re
import unicodedata
from difflib import SequenceMatcher
from pathlib import Path

SIZES = {"mil": 1000, "thousand": 1000, "millon": 1_000_000, "millones": 1_000_000, "million": 1_000_000}
ALIKE = 0.7  # letters in common; names like Blackvalk are written in many ways


def plain_marks(text):
    """Lower case, without accents."""
    return "".join(c for c in unicodedata.normalize("NFD", text.lower()) if not unicodedata.combining(c))


def plain(text):
    text = plain_marks(text)
    text = re.sub(r"(?<=\d)[.,](?=\d{3}(?!\d))", "", text)
    return re.sub(r"[^a-z0-9]+", " ", text).strip()


def numbers(text):
    """The numbers written with digits: "70 millones" is 70000000, "3nine 44799" is not 314799."""
    # Whisper sometimes glues the word before: "a 99 Robux" came back as "A99 Robux".
    text = re.sub(r"\b([a-z])(?=\d)", r"\1 ", plain_marks(text))
    # "2,5 millones" is 2500000, not 2 and 5000000.
    text = re.sub(r"(?<![\d.,])(\d+)[.,](\d{1,2}) (?=(?:millon|millones|million)\b)", lambda m: f"{int(m[1] + m[2].ljust(6, '0'))} de ", text)
    return {int(n) * SIZES.get(size, 1) for n, size in re.findall(r"(?<![a-z0-9])(\d+)(?:st|nd|rd|th)?(?![a-z0-9])(?: (mil|thousand|millon|millones|million)\b)?", plain(text))}


def problems(lines, heard, say):
    """`lines` are the shown texts, `heard` what was understood, and `say(n)` the ways to say a number."""
    found = []
    for line, sound in zip(lines, heard):
        there = f" {plain(sound)} "
        for n in sorted(numbers(line)):
            if n not in numbers(sound) and not any(f" {plain(way)} " in there for way in say(n)):
                found.append(f'{n} is not heard in "{line}": "{sound}"')
        letters = lambda text: re.sub(r"[\d ]|\b(mil|millones|million|thousand|de)\b", "", plain(text))
        if SequenceMatcher(None, letters(line), letters(sound)).ratio() < ALIKE:
            found.append(f'"{line}" sounds like "{sound}"')
    return found


def listen(speech, rate, lines, lang, model):
    """What is heard in each sentence."""
    import sherpa_onnx
    from scipy.signal import resample_poly

    part = lambda name: str(Path(model) / f"small-{name}")
    ear = sherpa_onnx.OfflineRecognizer.from_whisper(encoder=part("encoder.int8.onnx"), decoder=part("decoder.int8.onnx"), tokens=part("tokens.txt"), language=lang, task="transcribe", num_threads=4)
    heard = []
    for line in lines:
        stream = ear.create_stream()
        stream.set_option("max_tokens_per_second", "20")  # the usual limit cuts short sentences
        piece = speech[int(max(0, line["start"] - 0.05) * rate) : int((line["end"] + 0.05) * rate)]
        stream.accept_waveform(16000, resample_poly(piece, 16000, rate).astype("float32"))
        ear.decode_stream(stream)
        heard.append(stream.result.text.strip())
    return heard
