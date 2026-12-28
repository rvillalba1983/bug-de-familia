#!/usr/bin/env python3
"""Genera las voces de los personajes: 40 acentos humanos que dicen palabras inventadas.

Uso: python3 tools/audio/gen_voces.py <carpeta_de_trabajo> [--descargar] [--solo acento,acento]

Los modelos de voz son de Piper (https://huggingface.co/rhasspy/piper-voices) y todo se calcula en
este equipo: no se manda nada a ningún servicio. `--descargar` baja a la carpeta de trabajo los
modelos (unos 2,5 GB) y los diccionarios con los que se descartan las palabras reales.
Necesita numpy, scipy, onnxruntime y ffmpeg con libvorbis. Ver docs/adr/0087-voces-con-acentos.md.

Cada acento tiene TAKES tomas de susurro para los vecinos. Los de `ai_voices`, además, tomas en voz
normal. El susurro conserva la forma de la boca (LPC) y cambia las cuerdas vocales por aire.
"""
import io
import json
import re
import subprocess
import sys
import tarfile
import unicodedata
import urllib.parse
import urllib.request
from multiprocessing import Pool
from pathlib import Path

import numpy as np
from scipy.linalg import solve_toeplitz
from scipy.signal import butter, lfilter, sosfilt

SR = 22050
ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "audio" / "voices"
LIBRARY = ROOT / "data" / "audio" / "library.json"
PIPER = "https://huggingface.co/rhasspy/piper-voices/resolve/main/"
WHISPER_TAKES = 4
NORMAL_TAKES = 5
RMS = 0.11
MAX_PEAK = 0.7
## Duraciones admitidas, en segundos: fuera de ellas se inventa otra frase.
SECONDS = (1.1, 4.5)

ENGLISH = ("p t k b d ɡ m n l s z ʃ dʒ tʃ f v w h st bl tɹ ɡɹ", "æ ɛ ɪ ɒ ʌ iː uː eɪ aɪ əʊ ɔː", "n s l m", "n s t k d z l", 0.5)
ENGLISH_US = ("p t k b d ɡ m n l ɹ s z ʃ dʒ tʃ f v w h st bl tɹ ɡɹ", "æ ɛ ɪ ɑː ʌ iː uː eɪ aɪ oʊ ɔː", "n s l m", "n s t k d z l", 0.5)
## acento: (modelo, hablante, diccionario, (inicios, vocales, cierres internos, finales, cuánto se cierra))
ACCENTS = {
    "espanol": ("es_ES-davefx-medium", 0, "es", ("p t k b d ɡ m n l r s θ x tʃ ɾ pɾ tɾ fl ɲ f", "a e i o u a e o je we", "n s ɾ l", "n s ɾ l", 0.25)),
    "italiano": ("it_IT-paola-medium", 0, "it", ("p t k b d ɡ m n l r s ts tʃ dʒ v f pr tr ʎ ɲ", "a e i o ɛ ɔ u", "n l r s", "", 0.3)),
    "aleman": ("de_DE-thorsten-medium", 0, "de", ("p t k b d ɡ m n l ʁ z ʃ ts h v f ʃt ʃp kʁ pf", "aː eː iː oː uː a ɛ ɪ ɔ ʊ aɪ aʊ øː yː", "n l s x ç", "n t ç x ŋ ts st k", 0.55)),
    "frances": ("fr_FR-gilles-medium", 0, "fr", ("p t k b d ɡ m n l ʁ z s ʃ ʒ v f pl tʁ bʁ", "a e i o u y ø ɛ ɔ ɑ̃ ɔ̃ ɛ̃", "ʁ s l", "ʁ z ʒ l t", 0.35)),
    "portugues": ("pt_PT-tugão-medium", 0, "pt-pt", ("p t k b d ɡ m n l ʁ z s ʃ ʒ v f ʎ ɲ tɾ", "a ɐ ɛ e i o u ɔ ɐ̃ ʊ̃ ɐj ew", "ʃ ɾ l", "ʃ ɾ ʃ l", 0.45)),
    "brasileno": ("pt_BR-faber-medium", 0, "pt", ("p t k b d ɡ m n l x z s ʃ ʒ v f ʎ ɲ tɾ dʒ tʃ", "a ɛ e i o u ɔ æ̃ ʊ̃ aɪ eʊ", "s ɾ", "s x", 0.25)),
    "ruso": ("ru_RU-denis-medium", 0, "ru", ("p t k b d ɡ m n l r z s ʃ ʒ v x mʲ nʲ lʲ tɕ zd vr", "a e i o u ɨ", "n r s l", "j t k ʃ x m", 0.4)),
    "polaco": ("pl_PL-gosia-medium", 0, "pl", ("p t k b d ɡ m n l r z s ʃ ʒ v f x tʃ ts pʃ kʃ ɕ ʑ j", "a ɛ i ɔ u ɨ", "n r s l ʃ", "j t k ʃ x ɕ tʃ", 0.4)),
    "checo": ("cs_CZ-jirka-medium", 0, "cs", ("p t k b d ɡ m n l r z s ʃ ʒ v f x tʃ ts ɟ ɲ ɦ j", "a ɛ ɪ o u aː ɛː iː uː oʊ", "n r s l", "t k ʃ x m l", 0.35)),
    "eslovaco": ("sk_SK-lili-medium", 0, "sk", ("p t k b d ɡ m n l r z s ʃ ʒ v f x tʃ ts ɟ ɲ ɦ j", "a ɛ i ɔ u aː iː uː", "n r s l", "t k ʃ x m l", 0.3)),
    "hungaro": ("hu_HU-imre-medium", 0, "hu", ("p t k b d ɡ m n l r z s ʃ ʒ v f h tʃ ts ɟ ɲ j", "ɒ aː ɛ eː i o øː y u iː", "n r l ʃ", "k t n l ʃ z", 0.45)),
    "rumano": ("ro_RO-mihai-medium", 0, "ro", ("p t k b d ɡ m n l r z s ʃ ʒ v f h tʃ ts dʒ pr tr", "a e i o u ə ɨ", "n r s l", "n r t ʃ l", 0.35)),
    "bulgaro": ("bg_BG-dimitar-medium", 0, "bg", ("p t k b d ɡ m n l r z s ʃ ʒ v f x tʃ ts", "a ɛ i ɔ u", "n r s l", "t k x ʃ n", 0.35)),
    "griego": ("el_GR-rapunzelina-medium", 0, "el", ("p t k f θ x v ð ɣ m n l r s z ks ps", "a e i o u", "r n s l", "s n", 0.45)),
    "finlandes": ("fi_FI-harri-medium", 0, "", ("p t k m n l r s h j v", "ɑ e i o u æ ø y ɑː iː uː ɑi uo yø", "n l r s h", "n s", 0.35)),
    "noruego": ("no_NO-talesyntese-medium", 0, "nb", ("p t k b d ɡ m n l r s ʃ f v h j st sk", "ɑː eː iː uː oː ɑ ɛ ɪ ɔ øː yː", "n r l s", "n t r l s", 0.45)),
    "sueco": ("sv_SE-nst-medium", 0, "sv", ("p t k b d ɡ m n l r s ɧ ɕ f v h j st", "ɑː eː iː uː oː a ɛ ɪ ɔ øː yː", "n r l s", "n t r l s", 0.45)),
    "islandes": ("is_IS-talromur-medium", 0, "is", ("p t k m n l r s f v h j θ ð", "aː ɛː ɪ iː ɔ uː œ ai ou", "n r l s", "r n s t", 0.45)),
    "holandes": ("nl_NL-ronnie-medium", 0, "nl", ("p t k b d m n l r s z f v ʋ ɣ x h j st", "aː eː iː oː uː ɑ ɛ ɪ ɔ ɛi", "n r l s", "n t x s k", 0.5)),
    "flamenco": ("nl_BE-nathalie-medium", 0, "nl", ("p t k b d m n l r s z f v ʋ ɣ x h j", "aː eː iː oː uː ɑ ɛ ɪ ɔ ɛi", "n r l s", "n t x s k", 0.45)),
    "albanes": ("sq_AL-edon-medium", 0, "", ("p t k b d ɡ m n l r z s ʃ ʒ v f h tʃ ts θ ð j", "a ɛ i ɔ u y ə", "n r l", "n t r ʃ k", 0.35)),
    "nepali": ("ne_NP-chitwan-medium", 0, "", ("p t k b d ɡ m n l r s h ɟ c ʈ ɖ j", "a e i o u ʌ aː", "n r l", "n k r l", 0.3)),
    "persa": ("fa_IR-amir-medium", 0, "", ("p t k b d ɡ m n l r s z ʃ x f v h dʒ tʃ j", "æ e i o u ɒ", "n r s ʃ", "n r d m ʃ", 0.4)),
    "estadounidense": ("en_US-joe-medium", 0, "en", ENGLISH_US),
    "escoces": ("en_GB-vctk-medium", 102, "en", ENGLISH),
    "irlandes": ("en_GB-vctk-medium", 97, "en", ENGLISH),
    "indio": ("en_GB-vctk-medium", 92, "en", ENGLISH),
    "sudafricano": ("en_GB-vctk-medium", 35, "en", ENGLISH),
    "australiano": ("en_GB-vctk-medium", 71, "en", ENGLISH),
    "vasco": ("eu_ES-antton-medium", 0, "eu", ("p t k b d ɡ m n l r s ʃ tʃ ts ɾ", "a e i o u ai au", "n r s l", "k n r ts", 0.4)),
    "ucraniano": ("uk_UA-ukrainian_tts-medium", 1, "uk", ("п т к б д г м н л р с з ш ж ч ц х в", "а е и і о у я ю", "н р с л", "к т й х ш", 0.35)),
    "gales": ("cy_GB-bu_tts-medium", 2, "cy", ("p t k b d ɡ m n l r s ɬ χ v ð h ɡw", "a ɛ ɪ ɔ ʊ aː iː uː oː ai", "n r s l", "n r ð s d", 0.45)),
    "arabe": ("ar_JO-clartts-medium", 0, "", ("t k b d m n l r s z ʃ x ħ ʕ f h dʒ j w q", "a i u aː iː uː", "n r s l m", "n r b d m", 0.5)),
    "estonio": ("et_EE-news-medium", 0, "et", ("p t k m n l r s h j v", "ɑ e i o u æ ø y ɑː iː uː eː", "n l r s", "s t n l", 0.4)),
    "tartaro": ("tt_RU-issai_female-medium", 0, "", ("p t k b d ɡ m n l r s z ʃ ʒ j q", "a e i o u æ y ø", "n r l s", "n r k ʃ", 0.45)),
    "asames": ("as_IN-rasa_male-medium", 0, "", ("p t k b d ɡ m n l ɹ s z x h", "a e i o u ɔ", "n l", "n k l", 0.25)),
    "oriya": ("or_IN-rasa_female-medium", 0, "", ("p t k b d ɡ m n l r s h dʒ tʃ ʈ ɖ", "a e i o u ɔ", "n r l", "", 0.2)),
    "kazajo": ("kk_KZ-issai-high", 0, "", ("p t k b d m n l r s z ʃ ʒ j q", "a e i o u ə y", "n r l s", "n r k s", 0.45)),
    "norirlandes": ("en_GB-vctk-medium", 61, "en", ENGLISH),
    "japones": ("ja_JP-kokoro-medium", 0, "", ("k ɡ s z t d n h b p m ɾ w j ɕ ʑ ɸ", "a i ɯ e o", "ɴ", "ɴ", 0.15)),
}
## Quien habla en voz normal: cada IA, y el protagonista.
AI_VOICES = {
    "panico": "brasileno", "dr_desprecio": "aleman", "mama": "italiano", "troll": "noruego",
    "abuela": "polaco", "arbitro": "holandes", "pesimo_optimus": "finlandes", "matriz": "griego",
    "cupido": "frances", "rencorosa": "eslovaco", "friki": "estadounidense", "compost": "vasco",
    "conspi": "ruso", "siestaware": "espanol", "sargento_bit": "bulgaro", "narcisa": "flamenco",
    "nihil": "checo", "burocrata": "hungaro", "lumi": "tartaro", "chef": "rumano",
    "protagonista": "albanes",
}
BAD = (
    "puta puto cul con cag mierd pol jod nazi fuk shit bit kunt nig negr zor pen pis kak tet hur fot kaz fig merd "
    "pid suk blat pizd kurv jeb vit dik kok fag rap sex hitl ala jesu kona koiu"
).split()
_words: dict[str, set[str]] = {}


def download(work: Path) -> None:
    """Baja lo que falte. Los modelos se dejan fuera del repositorio."""
    (work / "voices.json").exists() or _fetch(PIPER + "voices.json", work / "voices.json")
    catalog = json.loads((work / "voices.json").read_text(encoding="utf-8"))
    for model in sorted({accent[0] for accent in ACCENTS.values()}):
        for path in catalog[model]["files"]:
            suffix = ".onnx.json" if path.endswith(".json") else ".MODEL_CARD" if path.endswith("CARD") else ".onnx"
            target = work / (model + suffix)
            target.exists() or _fetch(PIPER + urllib.parse.quote(path), target)
    for code in sorted({accent[2] for accent in ACCENTS.values()} - {""}):
        target = work / ("%s.dic" % code)
        if not target.exists():
            with urllib.request.urlopen("https://registry.npmjs.org/dictionary-%s/latest" % code) as answer:
                tarball = json.load(answer)["dist"]["tarball"]
            with urllib.request.urlopen(tarball) as answer:
                package = tarfile.open(fileobj=io.BytesIO(answer.read()))
            target.write_bytes(package.extractfile("package/index.dic").read())


def _fetch(url: str, target: Path) -> None:
    print("bajando", target.name)
    partial = target.with_suffix(".parcial")
    urllib.request.urlretrieve(url, partial)
    partial.rename(target)


CYRILLIC = dict(zip("абвгґдежзийклмнопрстуфхцчшщъыьэюяіїєѝ", "a b b g g d e s s i i k l m n o p r s t u f j s s s s a i  e u a i i e i".split(" ")))
GREEK = dict(zip("αβγδεζηθικλμνξοπρσςτυφχψω", "a b g d e s i t i k l m n ks o p r s s t i f j ps o".split(" ")))
PHONES = {
    "θ": "t", "ð": "d", "x": "j", "χ": "j", "ħ": "j", "ɦ": "", "h": "", "ʃ": "s", "ʒ": "s", "ɕ": "s", "ʑ": "s",
    "z": "s", "ç": "s", "ɧ": "s", "ɲ": "n", "ŋ": "n", "ɴ": "n", "ʎ": "l", "ɬ": "l", "ɾ": "r", "ʁ": "r", "ɹ": "r",
    "ɡ": "g", "ɣ": "g", "ɟ": "d", "ɖ": "d", "ʈ": "t", "ɸ": "f", "v": "b", "w": "u", "ʋ": "b", "j": "i", "q": "k",
    "ʕ": "", "ɛ": "e", "ə": "e", "æ": "a", "ɐ": "a", "ɑ": "a", "ɒ": "a", "ʌ": "a", "ɔ": "o", "ø": "o", "œ": "o",
    "ɪ": "i", "ɨ": "i", "y": "i", "ʊ": "u", "ɯ": "u", "ʲ": "", "ː": "", "ˈ": "", "↑": "", "↓": "",
}
## Con qué se cambia un sonido que la voz casi no oyó al entrenarse.
NEAREST = {
    "ʁ": "ɾr", "ɹ": "ɾr", "l": "ɭɫ", "ɛ": "e", "ɔ": "o", "o": "ɔ", "ɪ": "i", "ʊ": "u", "a": "ɑæ", "ɑ": "a", "ɒ": "ɑa",
    "æ": "aɛ", "ø": "œ", "ɨ": "yi", "ɦ": "h", "ɟ": "d", "v": "ʋ", "χ": "x", "x": "χh", "z": "s",
}
SEEN_ENOUGH = 30
DIPHTHONGS = re.compile("aɪ|aʊ|ɔɪ|eɪ|oʊ|.")


def rough(text: str) -> str:
    """Forma tosca de una palabra: junta lo que suena parecido, para rechazar de más y no de menos."""
    text = unicodedata.normalize("NFD", text.lower())
    text = "".join(c for c in text if not unicodedata.combining(c))
    text = "".join(CYRILLIC.get(c, GREEK.get(c, c)) for c in text)
    for old, new in (("sch", "s"), ("tch", "s"), ("ch", "s"), ("sh", "s"), ("cz", "s"), ("sz", "s"), ("ts", "s"),
                     ("ph", "f"), ("qu", "k"), ("ou", "u"), ("ij", "i"), ("ß", "s"), ("ł", "l"), ("đ", "d")):
        text = text.replace(old, new)
    text = text.translate(str.maketrans({"c": "k", "q": "k", "z": "s", "v": "b", "w": "b", "y": "i", "h": "", "x": "ks"}))
    return re.sub(r"(.)\1+", r"\1", text)


def rough_phones(phones: str) -> set[str]:
    text = "".join(PHONES.get(c, c) for c in unicodedata.normalize("NFD", phones) if not unicodedata.combining(c))
    text = re.sub(r"(.)\1+", r"\1", text)
    short = re.sub(r"(.)\1+", r"\1", text.replace("ts", "s").replace("ds", "s"))
    return {text, short, short.replace("j", ""), short.replace("j", "g"), short.replace("i", "j")}


def words(work: Path, code: str) -> set[str]:
    if code not in _words:
        lines = (work / ("%s.dic" % code)).read_text(encoding="utf-8").splitlines()
        _words[code] = {rough(re.split(r"[/\t ]", line)[0]) for line in lines}
    return _words[code]


def is_real(phones: str, dictionaries: list[set[str]]) -> bool:
    for form in rough_phones(phones):
        # Con y sin las terminaciones más corrientes.
        for candidate in (form, form + "a", form + "o", form + "e", form[:-1], form[:-2]):
            if len(candidate) > 2 and any(candidate in known for known in dictionaries):
                return True
        if any(bad in form for bad in BAD):
            return True
    return False


def make_word(accent: str, inventory: tuple, rng: np.random.Generator, dictionaries: list[set[str]]) -> str:
    starts, vowels, inner, ends, closing = inventory
    starts, vowels, inner, ends = starts.split(), vowels.split(), inner.split(), ends.split()
    # Sin diccionario propio, palabras más largas: es más difícil acertar una de verdad.
    lengths = [2, 3, 3, 4] if ACCENTS[accent][2] else [3, 3, 4]
    while True:
        size = int(rng.choice(lengths))
        stressed = size - 1 if accent in ("frances", "persa", "tartaro", "kazajo") else max(0, size - 2)
        if accent in ("finlandes", "checo", "eslovaco", "hungaro", "islandes", "estonio"):
            stressed = 0
        word = ""
        for index in range(size):
            last = index == size - 1
            if accent == "japones":
                word += "↓" if last else ""
            elif accent != "ucraniano" and index == stressed:
                word += "ˈ"
            word += str(rng.choice(starts)) + str(rng.choice(vowels))
            closers = ends if last else inner
            if closers and rng.random() < (closing if last else closing * 0.5):
                word += str(rng.choice(closers))
            if accent == "japones" and index == 0:
                word += "↑"
        plain = "".join(CYRILLIC.get(c, c) for c in word)
        if not is_real(plain, dictionaries):
            return word


def make_phrase(accent: str, inventory: tuple, rng: np.random.Generator, dictionaries: list[set[str]], size: int) -> str:
    made = [make_word(accent, inventory, rng, dictionaries) for _ in range(size)]
    gap = "#" if accent == "japones" else " "
    cut = max(1, size // 2)
    text = gap.join(made[:cut]) + ", " + gap.join(made[cut:]) + str(rng.choice([".", "?", "!"]))
    return unicodedata.normalize("NFD", text)


def familiar(inventory: tuple, config: dict) -> tuple:
    """El inventario del acento, con los sonidos que esa voz conoce bien."""
    counts = config.get("phoneme_counts", {})
    swap = {}
    for phone in set("".join(inventory[:4])) & set(NEAREST) if counts else ():
        if counts.get(phone, 0) < SEEN_ENOUGH:
            swap[phone] = next((other for other in NEAREST[phone] if counts.get(other, 0) >= SEEN_ENOUGH), phone)
    parts = [DIPHTHONGS.sub(lambda found: swap.get(found[0], found[0]), part) for part in inventory[:4]]
    return (*parts, inventory[4])


def speak(session, config: dict, speaker: int, phrase: str, speed: float) -> np.ndarray:
    ids = config["phoneme_id_map"]
    sequence = ids["^"] + ids["_"]
    # Los diptongos que el modelo conoce van como un solo sonido.
    for phone in DIPHTHONGS.findall(phrase) if "aɪ" in ids else phrase:
        sequence = sequence + ids[phone] + ids["_"]
    sequence = sequence + ids["$"]
    inputs = {
        "input": np.array([sequence], np.int64),
        "input_lengths": np.array([len(sequence)], np.int64),
        "scales": np.array([0.6, speed, 0.7], np.float32),
    }
    if config["num_speakers"] > 1:
        inputs["sid"] = np.array([speaker], np.int64)
    return trim(session.run(None, inputs)[0].squeeze().astype(np.float64))


def trim(sound: np.ndarray) -> np.ndarray:
    level = np.convolve(np.abs(sound), np.ones(220) / 220, "same")
    loud = np.flatnonzero(level > level.max() * 0.03)
    return sound[max(0, loud[0] - 400):loud[-1] + 1100]


def whisper(sound: np.ndarray, rng: np.random.Generator, order: int = 22, size: int = 512, hop: int = 128) -> np.ndarray:
    sound = np.pad(np.append(sound[0], sound[1:] - 0.95 * sound[:-1]), size)
    window = np.hanning(size + 1)[:-1]
    breath = rng.standard_normal(len(sound))
    out = np.zeros(len(sound))
    for start in range(0, len(sound) - size, hop):
        frame = sound[start:start + size] * window
        corr = np.correlate(frame, frame, "full")[size - 1:size + order]
        if corr[0] < 1e-7:
            continue
        corr[0] *= 1.0005
        mouth = solve_toeplitz(corr[:-1], -corr[1:])
        gain = np.sqrt(max(corr[0] + mouth @ corr[1:], 0.0) / (window @ window))
        blown = lfilter([gain], np.append(1.0, mouth), breath[max(0, start - size):start + size])[-size:]
        out[start:start + size] += blown * window / 2.0
    out = sosfilt(butter(2, [180, 8500], "band", fs=SR, output="sos"), out[size:-size])
    # Acerca lo flojo a lo fuerte, como al hablar bajito, y calla el soplido de las pausas.
    level = np.sqrt(np.convolve(out**2, np.ones(1100) / 1100, "same"))
    return out / (level + 0.12 * level.max()) ** 0.35 * np.clip(level / (0.06 * level.max()), 0.0, 1.0) ** 2


def finish(sound: np.ndarray) -> np.ndarray:
    edge = int(0.03 * SR)
    sound[:edge] *= np.linspace(0.0, 1.0, edge)
    sound[-edge:] *= np.linspace(1.0, 0.0, edge)
    active = np.abs(sound) > np.abs(sound).max() * 0.02
    sound = sound * RMS / np.sqrt((sound[active] ** 2).mean())
    return np.tanh(sound / MAX_PEAK) * MAX_PEAK


def save(name: str, sound: np.ndarray) -> None:
    subprocess.run(
        ["ffmpeg", "-y", "-loglevel", "error", "-f", "s16le", "-ar", str(SR), "-ac", "1", "-i", "-",
         "-map_metadata", "-1", "-flags", "+bitexact", "-c:a", "libvorbis", "-q:a", "2", str(OUT / (name + ".ogg"))],
        input=(sound * 32767).astype("<i2").tobytes(), check=True)


def generate(job: tuple[str, str]) -> str:
    import onnxruntime

    accent, work = job[0], Path(job[1])
    model, speaker, code, inventory = ACCENTS[accent]
    options = onnxruntime.SessionOptions()
    options.intra_op_num_threads = 1
    options.log_severity_level = 3
    session = onnxruntime.InferenceSession(str(work / (model + ".onnx")), options)
    config = json.loads((work / (model + ".onnx.json")).read_text(encoding="utf-8"))
    counts = config.get("phoneme_counts", {})
    inventory = familiar(inventory, config)
    used = {phone for part in inventory[:4] for phone in DIPHTHONGS.findall(part.replace(" ", ""))}
    odd = sorted(p for p in used if p not in config["phoneme_id_map"] or (counts and counts.get(p, 0) < SEEN_ENOUGH))
    dictionaries = [words(work, c) for c in dict.fromkeys(["es", "en", code]) if c]
    rng = np.random.default_rng(list(ACCENTS).index(accent) + 8600)
    lengths = []
    jobs = [("susurro", WHISPER_TAKES)]
    if accent in AI_VOICES.values():
        jobs.append(("voz", NORMAL_TAKES))
    log = []
    for kind, takes in jobs:
        for take in range(takes):
            while True:
                phrase = make_phrase(accent, inventory, rng, dictionaries, int(rng.integers(3, 6)))
                sound = speak(session, config, speaker, phrase, 1.0)
                if SECONDS[0] <= len(sound) / SR <= SECONDS[1]:
                    break
            if kind == "susurro":
                sound = whisper(sound, rng)
            save("%s_%s_%d" % (accent, kind, take), finish(sound))
            lengths.append(len(sound) / SR)
            log.append(phrase)
    return "%-15s %.1f-%.1f s  raros: %s  %s" % (accent, min(lengths), max(lengths), " ".join(odd) or "-", " | ".join(log[:2]))


def main() -> None:
    work = Path(sys.argv[1]).resolve()
    only = sys.argv[sys.argv.index("--solo") + 1].split(",") if "--solo" in sys.argv else list(ACCENTS)
    if "--descargar" in sys.argv:
        download(work)
    OUT.mkdir(parents=True, exist_ok=True)
    with Pool(4) as pool:
        for line in pool.imap_unordered(generate, [(accent, str(work)) for accent in only], 1):
            print(line, flush=True)
    library = json.loads(LIBRARY.read_text(encoding="utf-8"))
    library.pop("takes", None)
    library["voices"] = {
        "origin": "tools/audio/gen_voces.py, Claude, modelos Piper en local, 28-dic-2026, sin servicios externos",
        "credits": "docs/creditos_voces.md",
        "whispers": list(ACCENTS), "whisper_takes": WHISPER_TAKES, "normal": AI_VOICES, "normal_takes": NORMAL_TAKES,
    }
    LIBRARY.write_text(json.dumps(library, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
