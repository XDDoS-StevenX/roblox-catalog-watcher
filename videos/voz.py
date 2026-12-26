"""Script, narration, sound effects and music for one hat, only from the bot's data.
python3 voz.py datos.json carpeta_modelo carpeta   (after bajar.mjs, same folder)

Every sound effect here is computed in this file: no recordings, no samples, nobody else's rights.
The voice is Kokoro, or ElevenLabs when there is a key and a chosen voice (eleven.py)."""
import json
import re
import sys
from datetime import date
from itertools import groupby
from pathlib import Path

import numpy as np
import soundfile as sf
from kokoro_onnx import Kokoro
from scipy.signal import butter, resample_poly, sosfilt

import comprobar_voz
import eleven

SR = 24000  # Kokoro
OUT = 48000
LONGEST, LONGEST_FAMILY = 28, 27  # seconds of voice; beyond that the story loses its less important parts
SPEEDS = {"af_heart": 1.12, "am_michael": 1.2, "ef_dora": 1.15, "em_alex": 1.15}
# Narrators by language: one for Limiteds, one for the rest.
VOICES = {"en": ("am_michael", "af_heart"), "es": ("em_alex", "ef_dora")}
EN = "\x01"
BY_HAND = json.loads((Path(__file__).parent / "guiones.json").read_text())  # stories written for one item
ONES = "zero one two three four five six seven eight nine ten eleven twelve thirteen fourteen fifteen sixteen seventeen eighteen nineteen".split()
TENS = "_ _ twenty thirty forty fifty sixty seventy eighty ninety".split()


ORDINALS = [("first", "primer"), ("second", "segund"), ("third", "tercer"), ("fourth", "cuart"), ("fifth", "quint"), ("sixth", "sext"), ("seventh", "séptim"), ("eighth", "octav"), ("ninth", "noven"), ("tenth", "décim")]


def spoken(n):
    if n < 20:
        return ONES[n]
    if n < 100:
        return TENS[n // 10] + (" " + ONES[n % 10] if n % 10 else "")
    for size, word in ((1_000_000, "million"), (1000, "thousand"), (100, "hundred")):
        if n >= size:
            return f"{spoken(n // size)} {word}" + (" " + spoken(n % size) if n % size else "")


UNOS = ["cero", "uno", "dos", "tres", "cuatro", "cinco", "seis", "siete", "ocho", "nueve", "diez", "once", "doce", "trece", "catorce", "quince", "dieciséis", "diecisiete", "dieciocho", "diecinueve", "veinte",
        "veintiuno", "veintidós", "veintitrés", "veinticuatro", "veinticinco", "veintiséis", "veintisiete", "veintiocho", "veintinueve"]
DIECES = ["", "", "", "treinta", "cuarenta", "cincuenta", "sesenta", "setenta", "ochenta", "noventa"]
CIENTOS = ["", "ciento", "doscientos", "trescientos", "cuatrocientos", "quinientos", "seiscientos", "setecientos", "ochocientos", "novecientos"]


def hablado(n, one="un"):
    """A number in Spanish words. With digits, a voice once said "cinco mil" for 50000. `one` is how it ends before
    its noun: 21 is "veintiún sombreros", "veintiuna copias" or, alone, "veintiuno"."""
    if n < 30:
        text = UNOS[n]
    elif n < 100:
        text = DIECES[n // 10] + (f" y {UNOS[n % 10]}" if n % 10 else "")
    elif n < 1000:
        text = "cien" if n == 100 else CIENTOS[n // 100] + (f" {hablado(n % 100, 'uno')}" if n % 100 else "")
    elif n < 1_000_000:
        text = ("mil" if n < 2000 else f"{hablado(n // 1000)} mil") + (f" {hablado(n % 1000, 'uno')}" if n % 1000 else "")
    else:
        text = ("un millón" if n < 2_000_000 else f"{hablado(n // 1_000_000)} millones") + (f" {hablado(n % 1_000_000, 'uno')}" if n % 1_000_000 else "")
    if one == "una":
        text = text.replace("cientos", "cientas").replace("quinientos", "quinientas")
    if text.endswith("veintiuno") and one == "un":
        return text.removesuffix("uno") + "ún"
    return text.removesuffix("uno") + one if text.endswith("uno") else text


def spoken_year(y):
    return f"twenty {spoken(y - 2000)}" if y >= 2010 else f"two thousand {spoken(y - 2000)}".removesuffix(" zero")


def write_script(data, without=()):
    """Lines of words (shown, said, events that start with the word): a hook, the story, the price, a question, the game.
    Every claim comes from `item` or `facts` (historia.mjs). A fact that is missing leaves its line out: nothing is made up.
    `without` leaves out parts of the story when the video would be too long.
    Each line is written in English and in Spanish; `lang` is the one that is spoken."""
    if by_hand := BY_HAND.get(str(data["item"]["id"]), {}).get(data.get("lang", "en")):
        return handwritten(by_hand, data.get("lang", "en"))
    item, facts, lang = data["item"], data["facts"], data.get("lang", "en")
    # Only a confirmed release date (historia.mjs). `created` is when Roblox made the item, not when it came out.
    today, out = date.fromisoformat(data["today"]), item.get("released") and date.fromisoformat(item["released"])
    limited, family, gift = data["kind"] == "limited", facts.get("family"), facts.get("gift")
    pick = lambda options: options[item["id"] % len(options)]
    # Roblox type numbers: 8 is a hat, 41 is hair.
    noun, nombre = {8: ("hat", "sombrero"), 41: ("hair", "peinado")}.get(item.get("type", 8), ("item", "objeto"))
    lines = []

    def flat(parts):
        words = []
        for p in parts:
            words += [(w, w, []) for w in p.split()] if isinstance(p, str) else p if isinstance(p, list) else [p]
        return words

    def say(shot, en, es, **extra):
        """One sentence in both languages. `es` is None for words that only exist in English."""
        texts = {"en": flat(en), "es": es and flat(es)}
        if texts[lang]:
            other = texts["es" if lang == "en" else "en"]
            lines.append({"shot": shot, "words": texts[lang], "hold": 0, "translation": " ".join(w for w, _, _ in other) if other else "", **extra})

    shown = lambda n: f"{n:,}" if lang == "en" else f"{n:,}".replace(",", ".")

    def price(n, tail="."):
        return [(f"{n:,}", spoken(n), [{"type": "price", "text": shown(n)}]), (f"Robux{tail}", f"Roebucks{tail}", [{"type": "coin"}])]

    def precio(n, tail="."):
        exact = [("de", "de", [])] if n % 1_000_000 == 0 else []
        return [(f"{n:,}".replace(",", "."), hablado(n), [{"type": "price", "text": shown(n)}]), *exact, (f"Robux{tail}", f"Róbux{tail}", [{"type": "coin"}])]

    year = lambda y, tail="", events=(): (f"{y}{tail}", spoken_year(y) + tail, list(events))
    stamp = lambda text: [{"type": "stamp", "text": text}]
    on = lambda word, kind: (word, word, [{"type": kind}])
    # Names stay in English; EN marks them so the Spanish voice says them in English too.
    called = lambda text, mark="": [(w, mark + w, [{"type": "name", "text": text.rstrip(".,")}] if i == 0 else []) for i, w in enumerate(text.split())]

    # A long price is rounded down when it is said, with "at least" or "over"; the list shows it whole.
    whole = lambda n: n // 1_000_000 * 1_000_000 if n >= 10_000_000 else n // 1000 * 1000 if n >= 100_000 else n

    # 1. The hook: the strongest true fact.
    ranked = bool(family and "ranking" in family and not gift)
    traits = data.get("traits", [])
    # A family name used as the noun, when it works as one. In Spanish, "la Valkyrie".
    note = facts.get("note", {})
    she = ranked and family["title"] == "Valkyrie" or note.get("she", False)
    o = "a" if she else "o"
    age = (today - out).days // 365 if out else 0
    dear = not limited and data["kind"] != "returning" and not gift and item["price"] >= 10_000
    # A family name that people use as the noun: "this Dominus", "las Valkyries".
    known = ranked and family["title"] in ("Valkyrie", "Dominus")
    # Checked by hand for hats picked by hand (notas.json): how to call it and a line of its story.
    pair = note.get("pair", False)
    # Bought back then, it would be worth many times more today.
    times = item["lowestPrice"] // item["price"] if limited and item["price"] else 0
    rise = times >= 10 and not gift and item.get("priceChecked", False)
    if rise:
        thing, cosa = (family["title"],) * 2 if known else (noun, nombre)
        this, esto = note.get("this", (f"this {thing}", None))
        esto = [(w, (EN if w == "Dominus" else "") + w, []) for w in esto.split()] if esto else [("esta" if she else "este",) * 2 + ([],), (cosa, (EN if known else "") + cosa, [])]
        if out:
            when, cuando = ["in", year(out.year, ".")], ["en", (f"{out.year}.", hablado(out.year, "uno") + ".", [])]
        else:
            when, cuando = ["when they came out." if pair else "when it came out."], ["cuando salieron." if pair else "cuando salió."]
        say("hook", ["For", price(item["price"], ""), f"you could buy {this}", *when], ["Por", precio(item["price"], ""), "podías comprar", esto, *cuando], hold=1)
        now, tag, etiqueta, over, mas = item["lowestPrice"], price(item["lowestPrice"]), precio(item["lowestPrice"]), "", ""
        if now >= 10_000_000:
            # "618 million" is said and read much faster than 618,033,988, which stays on screen.
            n, over, mas = now // 1_000_000, "over", "más de"
            tag = [(f"{n:,}", spoken(n), [{"type": "price", "text": shown(now)}]), ("million", "million", []), ("Robux.", "Roebucks.", [{"type": "coin"}])]
            etiqueta = [(shown(n), hablado(n), [{"type": "price", "text": shown(now)}]), ("millones", "millones", []), ("de", "de", []), ("Robux.", "Róbux.", [{"type": "coin"}])]
        say("wear", [f"Today, the cheapest {'pair' if pair else 'one'} costs", over, tag], ["Hoy,", "la" if she else "el", f"{'par ' if pair else ''}más barat{o} cuesta", mas, etiqueta])
        exact = item["lowestPrice"] % item["price"] == 0
        if times >= 1000:
            times, exact = times // 1000 * 1000, exact and times % 1000 == 0
        say("effect", ["That's" + ("" if exact else " over"), (f"{times:,}", spoken(times), [{"type": "shine"}, *stamp(f"x{shown(times)}" + ("" if exact else "+"))]), "times the original price."],
            ["Eso es" + ("" if exact else " más de"), (shown(times), hablado(times, "una"), [{"type": "shine"}, *stamp(f"x{shown(times)}" + ("" if exact else "+"))]), "veces el precio original."])
    elif limited:
        n = item["quantity"]
        say("hook", ["There are only" if n <= 1000 else "There are", (f"{n:,}", spoken(n), stamp(shown(n))), "of these on all of Roblox."],
            ["En todo Roblox solo hay" if n <= 1000 else "En todo Roblox hay", (f"{n:,}".replace(",", "."), hablado(n), stamp(shown(n))), "como este."])
    elif facts.get("firstSale") and gift:
        n = (date.fromisoformat(facts["firstSale"]) - date.fromisoformat(gift["date"])).days // 365
        say("hook", ["For", (f"{n}", spoken(n), stamp(f"{n} YEARS")), f"years, you could not buy this {noun}."],
            ["Durante", (f"{n}", hablado(n), stamp(f"{n} AÑOS")), f"años, nadie pudo comprar este {nombre}."])
    elif facts.get("lastSale"):
        y = int(facts["lastSale"][:4])
        say("hook", [f"The last time you could buy this {noun} was", year(y, ".", stamp(str(y)))],
            [f"La última vez que vendieron este {nombre} fue en", (f"{y}.", hablado(y, "uno") + ".", stamp(str(y)))])
    elif data["kind"] == "returning" and age >= 2:
        say("hook", [f"This {noun} is", (f"{age}", spoken(age), stamp(str(out.year))), "years old, and it's on sale right now."],
            [f"Este {nombre} tiene", (f"{age}", hablado(age), stamp(str(out.year))), "años, y está a la venta ahora mismo."])
    elif dear:
        clear, transparente = ("see-through ", " transparente") if "clear" in traits else ("", "")
        thing, cosa = ("Valkyrie", [("esta", "esta", []), ("Valkyrie" + ("" if transparente else "?"), EN + "Valkyrie" + ("" if transparente else "?"), [])]) if she else (noun, [("este", "este", []), (nombre + ("" if transparente else "?"),) * 2 + ([],)])
        say("hook", ["Would you pay", price(item["price"], ""), f"for this {clear}{thing}?"], ["¿Pagarías", precio(item["price"], ""), "por", cosa, "transparente?" if transparente else ""])
    elif family and "ranking" in family:
        say("hook", [f"There is a new {noun} in the {family['title']} family."], [f"Hay un {nombre} nuevo en la familia", called(family["title"] + ".", EN)])
        lines[-1]["words"] = [(w, s, []) for w, s, _ in lines[-1]["words"]]
    elif noun == "hair":
        say("hook", ["Roblox just dropped new hair."], ["Roblox acaba de sacar un peinado nuevo."])
    else:
        say("hook", [pick([f"Roblox just dropped a new {noun}.", f"Stop. There is a new {noun} on Roblox."])],
            [pick([f"Roblox acaba de sacar un {nombre} nuevo.", f"Espera. Hay un {nombre} nuevo en Roblox."])])

    # 2. What it is and where it comes from.
    # What it does, while it is seen up close. Only what its 3D model really has (bajar.mjs).
    looks = {"snow": ("snow", "nieve"), "fire": ("fire", "fuego"), "smoke": ("smoke", "humo"), "mist": ("mist", "niebla"), "sparkles": ("sparkles", "destellos"), "bubbles": ("bubbles", "burbujas"),
             "lightning": ("lightning", "relámpagos"), "stars": ("stars", "estrellas"), "petals": ("petals", "pétalos"), "leaves": ("leaves", "hojas"), "hearts": ("hearts", "corazones")}
    seen = [looks[x] for x in traits if x in looks][:2]
    around, alrededor = " and ".join(x for x, _ in seen), " y ".join(x for _, x in seen)
    if dear and seen:
        # After a question about the price, a character already wears it: people see what they would get.
        say("wear", ["It's the" if she else "It's called", called(item["name"] + ","), on("with", "shine"), f"{around} around it."], ["Es la" if she else "Se llama", called(item["name"] + ",", EN), on("con", "shine"), f"{alrededor} alrededor."])
    else:
        say("wear" if dear else "item", ["They're called" if pair else "It's called", called(item["name"] + ".")], ["Se llaman" if pair else "Se llama", called(item["name"] + ".", EN)])
    if rise:
        n = item["quantity"]
        say("item", ["There are only" if n <= 1000 else "There are", (f"{n:,}", spoken(n), stamp(shown(n))), "on all of Roblox."],
            ["En todo Roblox solo hay" if n <= 1000 else "En todo Roblox hay", (f"{n:,}.".replace(",", "."), hablado(n, "uno") + ".", stamp(shown(n)))])
    if note.get("story"):
        en, es = note["story"]
        first, *rest = es.split()
        # The names inside the Spanish line are said in English.
        say("effect", [on(en.split()[0], "shine"), " ".join(en.split()[1:])], [on(first, "shine"), [(w, (EN if re.match("Clockwork|Dominus|Valkyrie", w) else "") + w, []) for w in rest]])
    if gift:
        y = int(gift["date"][:4])
        say("origin" if gift.get("id") else "item", ["Back in", year(y, ","), "it was hidden inside a gift."], ["En", (f"{y},", hablado(y, "uno") + ",", []), "venía escondido dentro de un regalo."], extra=gift.get("id"))
        if facts.get("firstSale"):
            say("reveal", [on("This", "open"), "week, Roblox put it on sale for the first time."], [on("Esta", "open"), "semana, Roblox lo puso a la venta por primera vez."])
        else:
            say("reveal", [on("And", "open"), "now, it's on sale."], [on("Y", "open"), "ahora está a la venta."])
    elif facts.get("quote") and "quote" not in without and not (dear and ranked) and not rise:
        # Roblox's own words, labeled as such on screen. Roblox only wrote them in English.
        quote = facts["quote"]
        if "quote end" in without and (end := max(quote.rfind(m, 0, -1) for m in ".?!")) > 0:
            quote = quote[: end + 1]
        first, *rest = quote.split()
        say("quote", [(first, first, [{"type": "dark"}, {"type": "name", "text": "Roblox's description"}]), " ".join(rest)], None, pause=0.3)
    if dear and seen or note.get("effect"):
        pass  # said with its name, or in the hook by how it is called there
    elif seen and "clear" in traits:
        say("effect", [on("It's", "shine"), f"see-through, with {around} around it."], [on("Es", "shine"), f"transparente, con {alrededor} alrededor."])
    elif seen:
        say("effect", [on("It", "shine"), f"has its own effects: {around}."], [on("Trae", "shine"), f"sus propios efectos: {alrededor}."])
    elif "clear" in traits:
        say("effect", [on("And", "shine"), "it's see-through."], [on("Y", "shine"), "es transparente."])
    elif "glow" in traits:
        say("effect", [on("And", "shine"), "parts of it glow."], [on("Y", "shine"), "tiene partes que brillan."])
    if ranked:
        # The family: the first one, the most expensive and one of the rarest, each on screen.
        y = family["year"]
        say("origin", ["It all started with", called(family["name"] + ","), "in", year(y, ".")], ["Todo empezó con", called(family["name"] + ",", EN), "en", (f"{y}.", hablado(y, "uno") + ".", [])], extra=family["id"])
        if (top := family.get("top")) and "top" not in without:
            say("origin", ["Today the most expensive one,", called(top["name"] + ","), "costs at least", price(whole(top["now"]))],
                ["Hoy la más cara," if she else "Hoy el más caro,", called(top["name"] + ",", EN), "cuesta al menos", precio(whole(top["now"]))], extra=top["id"])
        if (rare := family.get("rare")) and "rare" not in without:
            n = rare["copies"]
            say("origin", ["And there are only", (f"{n}", spoken(n), stamp(shown(n))), "copies of", called(rare["name"] + ".")],
                ["Y solo hay", (f"{n}", hablado(n, "una"), stamp(shown(n))), "copias de", called(rare["name"] + ".", EN)], extra=rare["id"])
    elif family and not gift and "family" not in without and out and out.year > family["year"]:
        y, gap = family["year"], out.year - family["year"]
        say("origin", ["Its family started in", year(y, ","), "with", called(family["name"] + ".")], ["Su familia empezó en", (f"{y},", hablado(y, "uno") + ",", []), "con", called(family["name"] + ".", EN)], extra=family["id"])
        say("effect", [(f"{gap}", spoken(gap), [{"type": "shine"}]), "years later, this one showed up."], [(f"{gap}", hablado(gap), [{"type": "shine"}]), "años después, apareció este."])

    # 3. The price.
    if rise:
        pass  # the hook already said it
    elif limited:
        now, before = item["lowestPrice"], item["price"] if item.get("priceChecked") else 0
        # A long original price is only shown, crossed out; a short one is also said.
        if before and before != now and len(spoken(before).split()) <= 3:
            say("price", ["It came out for", price(before)], ["Salió a", precio(before)], hold=1)
            say("change", ["Now, the cheapest one is", price(now)], ["Ahora, el más barato cuesta", precio(now)])
        else:
            tag, etiqueta = price(now), precio(now)
            if before and before != now:
                for words in (tag, etiqueta):
                    words[0][2].insert(0, {"type": "price", "text": shown(before), "early": 0.05})
            say("change", ["Right now, the cheapest one costs", tag], ["Ahora mismo, el más barato cuesta", etiqueta])
    elif ranked and dear:
        pass  # the hook already said it
    elif ranked:
        say("price", ["This one costs", price(item["price"])], ["Este cuesta", precio(item["price"])])
    else:
        say("price", ["The price?", price(item["price"])], ["¿El precio?", precio(item["price"])])
    if ranked:
        # Its place by price, and the ones right below and right above it.
        order = family["ranking"]
        ties = [x for x in order if x["now"] == item_now(order, item) and x["id"] != item["id"]]
        n, k = len(order), next(i for i, x in enumerate(order) if x["id"] == item["id"])
        number = 1 + sum(x["now"] < order[k]["now"] for x in order)  # equal prices share a number
        many, muchos = {"hat": ("hats", "sombreros"), "hair": ("hairs", "peinados")}.get(noun, ("items", "objetos"))
        plain = lambda text, mark="": [(w, mark + w, []) for w in text.split()]
        below = number - 1
        cheap, barato = "the cheapest.", f"{'la' if she else 'el'} más barat{o}."
        if 0 < below < len(ORDINALS):
            nth = {"en": ORDINALS[below][0], "es": ORDINALS[below][1] + o}
            cheap, barato = f"the {nth['en']} cheapest.", f"{'la' if she else 'el'} {nth['es']} más barat{o}."
        elif below:
            cheap, barato = f"number {spoken(number)} by price.", f"{'la' if she else 'el'} número {hablado(number, 'uno')} por precio."
        first, *others = cheap.split()
        primero, *otros = barato.split()
        group, grupo = ([], []) if she else ([family["title"]], [plain(family["title"], EN)]) if known else ([plain(family["title"]), many], [muchos, plain(family["title"], EN)])
        # "Frostfall" is enough here: the family is on screen and its whole name was just said.
        short = lambda name: name.removesuffix(f" {family['title']}") if she else name
        turn, giro = (("But of", "Pero de") if family.get("top") and "top" not in without and below < n / 2 else ("Of", "De"))
        open_rank = lambda text: [(w, w, [{"type": "rank"}] if i == 0 else []) for i, w in enumerate(text.split())]
        say("rank", [open_rank(turn), "the", (f"{n}", spoken(n), []), *group, "you can buy today,", plain(short(item["name"])), "is", (first, first, [{"type": "place"}]), " ".join(others)],
            [open_rank(giro), "las" if she else "los", (f"{n}", hablado(n, "una" if she else "un"), []), *grupo, "que puedes comprar hoy,", "la" if she else "", plain(short(item["name"]), EN), "es", (primero, primero, [{"type": "place"}]), " ".join(otros)], hold=1)
        above = next((x for x in order if x["now"] > order[k]["now"]), None)
        quiet = lambda words: [(w, said, [e for e in events if e["type"] == "coin"]) for w, said, events in words]  # the list already shows the price
        if ties:
            # Others at the same price: said out loud, or the list seems to have it wrong.
            if len(ties) == 1:
                first, *others = short(ties[0]["name"]).split()
                same = [on(first, "tie"), plain(" ".join(others)), "costs the same" + ("," if above else ".")], ["La" if she else "", (first, EN + first, [{"type": "tie"}]), plain(" ".join(others), EN), "cuesta lo mismo" + ("," if above else ".")]
            else:
                same = [(f"{len(ties)}", spoken(len(ties)), [{"type": "tie"}]), "others cost the same" + ("," if above else ".")], [f"Otr{o}s", (f"{len(ties)}", hablado(len(ties), "una" if she else "uno"), [{"type": "tie"}]), "cuestan lo mismo" + ("," if above else ".")]
            if above:
                n = whole(above["now"])
                over, mas = ("over", ["más", "de"]) if n < above["now"] else ("", [])
                same = [*same[0], "and the", on("next", "near"), "one,", over, quiet(price(n))], [*same[1], "y", "la" if she else "el", on("siguiente,", "near"), *mas, quiet(precio(n))]
            say("rank", *same)
        elif above:
            n = whole(above["now"])
            over, mas = ("over", ["más", "de"]) if n < above["now"] else ("", [])
            say("rank", [on("The", "near"), "next one up costs", over, quiet(price(n))], [on("La" if she else "El", "near"), "siguiente ya cuesta", *mas, quiet(precio(n))])
        else:
            lines[-1]["hold"] = 0

    # 4. The question, with the item on a character, and the game only at the end.
    if (item["lowestPrice"] if limited else item["price"]) >= 10_000:
        say("ask", [f"Would you buy {'them' if pair else 'it'},", on("or", "spin"), "are you too broke?"], [f"¿L{o}{'s' if pair else ''} comprarías,", on("o", "spin"), "no te alcanza?"], tail=1.0)
    elif limited:
        say("ask", ["Would you pay that,", on("or", "spin"), "is it too much?"], ["¿Pagarías eso,", on("o", "spin"), "es demasiado?"], tail=1.0)
    else:
        say("ask", ["Would you buy it,", on("or", "spin"), "not?"], ["¿Lo comprarías,", on("o", "spin"), "no?"], tail=1.0)
    say("game", [on("Search", "search"), "for", on("Sale", "typing"), "Place to discover new hats and try them on for free."],
        [on("Busca", "search"), ("Sale", EN + "Sale", [{"type": "typing"}]), ("Place", EN + "Place", []), "para enterarte de los sombreros nuevos y probártelos gratis."])
    return lines


def handwritten(lines, lang):
    """A script written by hand for one item (guiones.json): [shot, text, picture or relative]. In the text, a word like @coin
    makes that happen on the next word, @name:Two_words also carries what is shown, and ^ marks an English word in Spanish.
    SKOTN.=S,_K,_O,_T,_N. shows the first and says the second."""
    out = []
    for shot, text, *of in lines:
        words, events = [], []
        for token in text.split():
            if token[0] == "@":
                kind, _, shown = token[1:].partition(":")
                events.append({"type": kind, "text": shown.replace("_", " ")} if shown else {"type": kind})
                continue
            token, _, sounds = token.partition("=")
            word, said = token.removeprefix("^"), EN + token[1:] if token[0] == "^" else token
            if number := re.fullmatch(r"(\d+)([.,?!:]*)", word):
                n, tail = int(number[1]), number[2]
                like_year = 2000 <= n < 2100
                year = like_year and lang == "en"
                word = (str(n) if like_year else f"{n:,}".replace(",", "," if lang == "en" else ".")) + tail
                said = (spoken_year(n) if year else spoken(n) if lang == "en" else hablado(n, "un" if not tail else "uno")) + tail
            elif word.startswith("Robux"):
                said = word.replace("Robux", "Roebucks" if lang == "en" else "Róbux")
            if sounds:
                said = sounds.replace("_", " ")
            words.append((word, said, events))
            events = []
        assert not events, f"nothing to attach to in: {text}"
        line = {"shot": shot, "words": words, "hold": 0, "translation": ""}
        if of:
            line["picture" if ":" in str(of[0]) else "extra"] = of[0]
        if shot == "ask":
            line["tail"] = 0.8
        out.append(line)
    return out


def phonemes(kokoro, said, lang):
    """What the voice says. In Spanish, names marked with EN keep their English sounds."""
    if lang == "en":
        return kokoro.tokenizer.phonemize(" ".join(said), "en-us")
    parts = [(mark, " ".join(w.removeprefix(EN) for w in words)) for mark, words in groupby(said, lambda w: w.startswith(EN))]
    return " ".join(kokoro.tokenizer.phonemize(text, "en-us" if mark else "es-419") for mark, text in parts)


def narrate(kokoro, voice, lines, speed, lang):
    """Speak each line and time every shown word from the phoneme timings."""
    audio, clock = [], 0.0
    for line in lines:
        said = [s for _, s, _ in line["words"]]
        sound, sr, timings = kokoro.create_timed(phonemes(kokoro, said, lang), voice=voice, speed=speed, is_phonemes=True, clause_pause=0.04, sentence_pause=line.pop("pause", 0.12))
        assert sr == SR and timings
        groups, now = [], []
        for t in timings:
            if t.phoneme == " ":
                if now:
                    groups.append(now)
                now = []
            else:
                now.append(t)
        if now:
            groups.append(now)
        # Groups spoken up to each word. espeak joins some short words ("in the"): those share one group.
        upto = [0] + [len(phonemes(kokoro, said[: k + 1], lang).split()) for k in range(len(said))]
        scale = len(groups) / upto[-1]
        edges = [groups[min(len(groups) - 1, round(n * scale))][0].start if n < upto[-1] else groups[-1][-1].end for n in upto]
        k = 0
        while k < len(said):
            last = k
            while last + 1 < len(said) and edges[last + 1] <= edges[k]:
                last += 1
            total = sum(map(len, said[k : last + 1]))
            start, end = edges[k], edges[last + 1]
            for j in range(k, last + 1):
                edges[j] = start + (end - start) * sum(map(len, said[k:j])) / total
            k = last + 1
        spans = [(a, max(a + 0.05, b)) for a, b in zip(edges, edges[1:])]
        line["start"] = clock
        line["words"] = [{"text": w, "start": clock + a, "end": clock + b, "events": e} for (w, _, e), (a, b) in zip(line["words"], spans)]
        sound = np.concatenate([sound, np.zeros(int(line.pop("tail", 0) * SR))])
        audio.append(sound)
        clock += len(sound) / SR
        line["end"] = clock
    return np.concatenate(audio), lines


def item_now(order, item):
    return next(x["now"] for x in order if x["id"] == item["id"])


def place_events(lines):
    """Absolute times for everything that happens on screen and is heard."""
    events = [{"type": "land", "time": 0.35}]
    for i, line in enumerate(lines):
        until = lines[min(i + line.pop("hold"), len(lines) - 1)]["end"]
        for word in line["words"]:
            for e in word.pop("events"):
                if e["type"] == "typing":
                    typed = [word["start"] + 0.045 * k for k in range(len("Sale Place"))]
                    events += [{"type": "type", "time": t} for t in typed] + [{"type": "found", "time": typed[-1] + 0.12}]
                else:
                    events.append({**e, "time": word["start"] - e.pop("early", 0), "until": until})
    return sorted(events, key=lambda e: e["time"])


# ---------- Sounds, all computed ----------
noise = np.random.default_rng(7)
clock = lambda length: np.arange(int(length * OUT)) / OUT


def band(x, low, high):
    return sosfilt(butter(2, [low, high], "bandpass", fs=OUT, output="sos"), x)


def bell(freq, length, partials=((1, 1), (2.76, 0.5), (5.4, 0.25), (8.9, 0.12))):
    x = clock(length)
    return sum(g * np.sin(2 * np.pi * freq * p * x) * np.exp(-x * (3 + 2 * p) / length) for p, g in partials) * np.minimum(1, x / 0.001)


def layer(*parts):
    out = np.zeros(max(int(at * OUT) + len(x) for at, x in parts))
    for at, x in parts:
        out[int(at * OUT) : int(at * OUT) + len(x)] += x
    return out


def whoosh(length=0.45):
    x = clock(length)
    air = noise.normal(size=len(x))
    k = x / length
    return (band(air, 300, 1200) * (1 - k) + band(air, 900, 4500) * k) * np.sin(np.pi * k ** 1.6) ** 2


def thump():
    x = clock(0.3)
    return np.sin(2 * np.pi * (55 * x + 5 * (1 - np.exp(-x * 30)))) * np.exp(-x * 14) + 0.25 * band(noise.normal(size=len(x)), 200, 2500) * np.exp(-x * 60)


def cash():
    """The cash register of the classic tycoons, played by us: clunk, ding, and the drawer that opens and stops."""
    x = clock(0.12)
    clunk = lambda low: band(noise.normal(size=len(x)), low, 7500) * np.exp(-x * 45) + 0.6 * np.sin(2 * np.pi * 360 * x) * np.exp(-x * 60) + 0.5 * np.sin(2 * np.pi * 150 * x) * np.exp(-x * 40)
    x2 = clock(0.95)
    ding = sum(g * np.sin(2 * np.pi * f * x2) * np.exp(-x2 * k) for f, g, k in ((2100, 1, 4.5), (2040, 0.25, 6), (4804, 0.6, 7), (7458, 0.4, 10))) * np.minimum(1, x2 / 0.001)
    return layer((0, clunk(700)), (0.055, clunk(1500) * 0.8), (0.06, ding * 0.55), (0.26, clunk(500) * 0.8), (0.35, clunk(1800) * 0.7))


def shine():
    return layer(*[(0.055 * k, bell(f, 0.8, ((1, 1), (2, 0.25))) * 0.5) for k, f in enumerate((1047, 1319, 1568, 2093, 2637, 3136))])


def rise():
    return layer(*[(0.08 * k, bell(f, 0.35, ((1, 1), (2, 0.4), (3, 0.2))) * 0.6) for k, f in enumerate((523, 659, 784, 1047))])


def key():
    x = clock(0.04)
    return band(noise.normal(size=len(x)), 1800, 6000) * np.exp(-x * 160) + 0.3 * np.sin(2 * np.pi * 300 * x) * np.exp(-x * 120)


def deep():
    """Low swell under the item's own words."""
    x = clock(3.5)
    return sum(np.sin(2 * np.pi * f * x) for f in (55, 55.4, 82.5, 110.6)) * np.sin(np.pi * np.minimum(1, x / 3.5)) ** 0.7


def unwrap():
    x = clock(0.35)
    paper = band(noise.normal(size=len(x)), 1200, 8000) * np.exp(-x * 9) * (0.4 + 0.6 * (np.sin(2 * np.pi * 23 * x) > 0))
    return layer((0, paper * 0.7), (0.05, thump() * 0.8), (0.12, shine() * 0.9))


# Event: (sound, loudness next to a voice that peaks at 0.9, seconds it starts before the event)
SOUNDS = {
    "land": (lambda: layer((0, whoosh() * 0.6), (0.35, thump())), 0.55, 0.35),
    "stamp": (lambda: layer((0, thump()), (0.02, bell(880, 0.7) * 0.35)), 0.5, 0),
    "dark": (deep, 0.3, 0.2),
    "open": (unwrap, 0.5, 0.05),
    "coin": (cash, 0.42, 0.05),
    "up": (rise, 0.32, 0),
    "shine": (shine, 0.3, 0),
    "rank": (whoosh, 0.2, 0),
    "place": (lambda: layer((0, thump()), (0.02, bell(880, 0.7) * 0.35)), 0.4, 0),
    "spin": (whoosh, 0.28, 0.05),
    "search": (whoosh, 0.18, 0),
    "type": (key, 0.22, 0),
    "found": (lambda: layer((0, bell(1319, 0.5) * 0.7), (0.1, bell(1976, 0.8))), 0.32, 0),
}


def effects(events, seconds):
    out = np.zeros(int((seconds + 3) * OUT))
    for e in events:
        if e["type"] in SOUNDS:
            make, gain, early = SOUNDS[e["type"]]
            x = make()
            i = max(0, int((e["time"] - early) * OUT))
            out[i : i + len(x)] += x / np.abs(x).max() * gain
    return out[: int(seconds * OUT)]


def music(seconds, seed):
    """Dreamy chords, a music box and a soft beat. Key and tempo change from one hat to the next."""
    out = np.zeros(int((seconds + 6) * OUT))
    beat = 60 / (84 + 4 * (seed % 5))
    key_shift = 2 ** ((seed % 7 - 3) / 12)

    def add(at, x, gain):
        i = int(at * OUT)
        out[i : i + len(x)] += x[: len(out) - i] * gain

    chords = [(220.0, 261.63, 329.63, 392.0), (174.61, 220.0, 261.63, 329.63), (130.81, 196.0, 246.94, 329.63), (196.0, 246.94, 293.66, 440.0)]
    kick, tick = thump(), key()
    pattern = [(0, 2, 1, 3, 2, 1, 3, 2), (3, 1, 2, 0, 3, 2, 1, 2), (0, 1, 2, 3, 2, 3, 1, 2)][seed % 3]
    for b in range(int(seconds / (4 * beat)) + 1):
        at, chord = b * 4 * beat, [f * key_shift for f in chords[b % 4]]
        x = clock(4 * beat + 0.8)
        swell = np.minimum(1, x / 0.6) * np.minimum(1, (x[-1] - x) / 0.8)
        for f in chord:
            add(at, sum(np.sin(2 * np.pi * f * d * x) for d in (0.5, 0.5015, 1, 1.003)) * swell, 0.045)
        for step, note in enumerate(pattern):
            add(at + step * beat / 2, bell(chord[note] * 2, 0.9, ((1, 1), (2, 0.3), (4, 0.1))), 0.13)
        for q in range(4):
            if q % 2 == 0:
                add(at + q * beat, kick, 0.5)
            add(at + (q + 0.5) * beat, tick, 0.12)
    return out[: int(seconds * OUT)]


def misread(speech, lines, lang, model):
    """What the voice says differently from the script (comprobar_voz.py)."""
    if not Path(model, "small-encoder.int8.onnx").exists():
        print("::warning::Nobody listened to this voice: Whisper is not installed.")
        return []
    ways = (lambda n: [spoken(n), spoken_year(n)] if 2000 <= n < 2100 else [spoken(n)]) if lang == "en" else lambda n: [hablado(n), hablado(n, "una"), hablado(n, "uno")]
    check = lambda some, language: comprobar_voz.problems([" ".join(w["text"] for w in l["words"]) for l in some], comprobar_voz.listen(speech, SR, some, language, model), ways)
    if lang == "en":
        return check(lines, lang)
    # Listening in Spanish, "Frozen Horns" comes back as "hornos frios". Such a line is heard again in English before it is rejected.
    return [x for line in lines if (wrong := check([line], lang)) and check([line], "en") for x in wrong]


def main():
    data_file, model, folder = sys.argv[1:4]
    folder = Path(folder)
    data = json.loads(Path(data_file).read_text())
    data["traits"] = json.loads((folder / "objeto.json").read_text()).get("traits", [])
    lang = data.get("lang", "en")
    ranked = "ranking" in (data["facts"].get("family") or {})
    longest = LONGEST_FAMILY if ranked else LONGEST
    if str(data["item"]["id"]) in BY_HAND:
        longest = 90  # written by hand: nothing is left out
    shorter = ((), ("quote end",), ("quote",), ("quote", "rare"), ("quote", "rare", "top")) if ranked else ((), ("quote end",), ("quote",), ("quote", "family"))
    speech = None
    if voice := eleven.available(lang, data["kind"] == "limited"):
        # The length is estimated first: every recording costs credits.
        without = next((w for w in shorter if eleven.estimate(write_script(data, w), lang) <= longest), shorter[-1])
        try:
            for again in (False, True):
                speech, lines = eleven.narrate(voice, write_script(data, without), lang, folder, again)
                if not (wrong := misread(speech, lines, lang, model)):
                    break
                print("::warning::ElevenLabs said something else:", "; ".join(wrong))
                speech = None
        except Exception as e:
            speech = None
            print(f"::warning::ElevenLabs did not work, Kokoro narrates this one. {e}")
    if speech is None:
        voice = VOICES[lang][data["kind"] != "limited"]
        kokoro = Kokoro(f"{model}/kokoro-v1.0.onnx", f"{model}/voices-v1.0.bin")
        for without in shorter:
            speech, lines = narrate(kokoro, voice, write_script(data, without), SPEEDS[voice], lang)
            if len(speech) / SR <= longest:
                break
        # No video is better than one that says a wrong price.
        if wrong := misread(speech, lines, lang, model):
            sys.exit("The voice says something else: " + "; ".join(wrong))
    speech = np.concatenate([speech, np.zeros(int(0.7 * SR))])
    # Start on the first word: no silence before the hook.
    lead = max(0.0, lines[0]["words"][0]["start"] - 0.05)
    speech = speech[int(lead * SR) :]
    for line in lines:
        for part in [line, *line["words"]]:
            part["start"], part["end"] = max(0.0, part["start"] - lead), part["end"] - lead
    seconds = len(speech) / SR
    lines[-1]["end"] = seconds
    events = place_events(lines)
    # A question about the price: after the price, the character already wears it (before second 2).
    hook = lines[0]
    if len(lines) > 1 and lines[1]["shot"] == "wear" and (at := 1 + next((i for i, w in enumerate(hook["words"]) if w["text"].startswith("Robux")), -1)) and at < len(hook["words"]):
        cut = hook["words"][at]["start"]
        lines[:1] = [{**hook, "words": hook["words"][:at], "end": cut}, {**hook, "shot": "wear", "words": hook["words"][at:], "start": cut, "translation": ""}]
    spoken_track = resample_poly(speech / np.abs(speech).max() * 0.9, OUT // SR, 1)
    back = music(seconds, data["item"]["id"])
    fade = int(0.8 * OUT)
    back[-fade:] *= np.linspace(1, 0, fade)
    n = min(len(spoken_track), len(back))
    mix = spoken_track[:n] + effects(events, seconds)[:n] + back[:n] / np.abs(back).max() * 0.15
    sf.write(folder / "audio.wav", mix / np.abs(mix).max() * 0.95, OUT)
    sf.write(folder / "voz.wav", speech, SR)
    script = {"seconds": seconds, "voice": voice, "lang": lang, "subtitles": data.get("subtitles", "one"), "item": data["item"], "facts": data["facts"], "lastSky": data.get("lastSky"), "character": data.get("character"), "lines": lines, "events": events}
    (folder / "guion.json").write_text(json.dumps(script, indent=1))
    print(f"{seconds:.1f} s, {voice}:", " ".join(w["text"] for l in lines for w in l["words"]))


if __name__ == "__main__":
    main()
