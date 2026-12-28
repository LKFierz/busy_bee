#!/usr/bin/env python3
"""Build the Busy Bee content database (assets/db/content.db.gz).

Run from anywhere with Python 3.10+ (standard library only):

    python3 tools/build_db.py            # downloads sources once into tools/.cache/
    python3 tools/build_db.py --offline  # fail instead of downloading

Sources (see README.md for licenses):
  * Words: English Wiktionary's Spanish entries, via kaikki.org (wiktextract)
  * Expressions ("desde luego"): Wiktionary too, plus tools/data/expressions.tsv (hand-written)
  * Word frequencies: OpenSubtitles 2018 list from hermitdave/FrequencyWords
  * Phrases: Tatoeba Spanish-English sentence pairs
  * Conjugations: Fred Jehle's Spanish verb database (+ Wiktionary tables)
  * Theory: tools/data/theory.json (hand-written grammar cards)
  * Starter books: public-domain classics from Project Gutenberg

The schema lives in lib/data/content/content_schema.drift and is shared with
the app (drift generates its Dart API from the same file).
"""
from __future__ import annotations

import argparse
import bisect
import bz2
import collections
import csv
import gzip
import hashlib
import json
import random
import re
import shutil
import sqlite3
import sys
import time
import urllib.request
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CACHE = ROOT / "tools" / ".cache"
SCHEMA = ROOT / "lib" / "data" / "content" / "content_schema.drift"
THEORY = ROOT / "tools" / "data" / "theory.json"
EXPRESSIONS = ROOT / "tools" / "data" / "expressions.tsv"
OUT_GZ = ROOT / "assets" / "db" / "content.db.gz"
OUT_VERSION = ROOT / "assets" / "db" / "content.version"
SCHEMA_VERSION = 1

SOURCES = {
    "kaikki": "https://kaikki.org/dictionary/Spanish/kaikki.org-dictionary-Spanish.jsonl.gz",
    "freq": "https://raw.githubusercontent.com/hermitdave/FrequencyWords/master/content/2018/es/es_full.txt",
    "jehle": "https://raw.githubusercontent.com/ghidinelli/fred-jehle-spanish-verbs/master/jehle_verb_database.csv",
    "spa": "https://downloads.tatoeba.org/exports/per_language/spa/spa_sentences.tsv.bz2",
    "eng": "https://downloads.tatoeba.org/exports/per_language/eng/eng_sentences.tsv.bz2",
    "links": "https://downloads.tatoeba.org/exports/per_language/spa/spa-eng_links.tsv.bz2",
}

# --------------------------------------------------------------------------
# Normalisation. Must match lib/core/normalize.dart exactly (answer keys are
# compared with the normalised user input in the app).
# --------------------------------------------------------------------------

ACCENTS = str.maketrans({
    "á": "a", "à": "a", "â": "a", "ä": "a", "ã": "a", "å": "a",
    "é": "e", "è": "e", "ê": "e", "ë": "e",
    "í": "i", "ì": "i", "î": "i", "ï": "i",
    "ó": "o", "ò": "o", "ô": "o", "ö": "o", "õ": "o",
    "ú": "u", "ù": "u", "û": "u", "ü": "u",
    "ñ": "n", "ç": "c",
})
EN_LEADING = {"to", "a", "an", "the"}
# Expanded before comparing ("don't" == "do not"); whole words first, then endings.
CONTRACTIONS = [
    ("won't", "will not"), ("can't", "can not"), ("cannot", "can not"), ("shan't", "shall not"),
    ("let's", "let us"), ("it's", "it is"), ("that's", "that is"), ("what's", "what is"),
    ("there's", "there is"), ("here's", "here is"), ("he's", "he is"), ("she's", "she is"),
    ("who's", "who is"), ("where's", "where is"), ("how's", "how is"),
    ("n't", " not"), ("'re", " are"), ("'m", " am"), ("'ll", " will"), ("'ve", " have"), ("'d", " would"),
]


def strip_accents(s: str) -> str:
    return s.translate(ACCENTS)


def norm_en(s: str) -> str:
    """Lower case, no accents/punctuation, contractions expanded, no leading 'to'/'a'/'an'/'the'."""
    s = strip_accents(s.lower().replace("’", "'").replace("‘", "'"))
    for a, b in CONTRACTIONS:
        s = s.replace(a, b)
    s = s.replace("'", "")
    s = re.sub(r"[^a-z0-9 ]+", " ", s)
    words = s.split()
    while len(words) > 1 and words[0] in EN_LEADING:
        words.pop(0)
    return " ".join(words)


# --------------------------------------------------------------------------
# Helpers
# --------------------------------------------------------------------------


def log(msg: str) -> None:
    print(f"[{time.strftime('%H:%M:%S')}] {msg}", flush=True)


def fetch(name: str, offline: bool) -> Path:
    url = SOURCES[name]
    path = CACHE / url.rsplit("/", 1)[1]
    if path.exists():
        return path
    if offline:
        sys.exit(f"Missing {path} (run without --offline to download it)")
    CACHE.mkdir(parents=True, exist_ok=True)
    log(f"Downloading {url}")
    req = urllib.request.Request(url, headers={"User-Agent": "busy-bee-data-builder"})
    tmp = path.with_suffix(path.suffix + ".part")
    with urllib.request.urlopen(req) as resp, open(tmp, "wb") as out:
        shutil.copyfileobj(resp, out)
    tmp.rename(path)
    return path


def load_frequencies(path: Path) -> dict[str, int]:
    counts: dict[str, int] = {}
    with open(path, encoding="utf-8") as f:
        for line in f:
            parts = line.split()
            if len(parts) == 2 and parts[1].isdigit():
                counts.setdefault(parts[0], int(parts[1]))
    return counts


# --------------------------------------------------------------------------
# Words (Wiktionary via kaikki.org)
# --------------------------------------------------------------------------

KEEP_POS = {
    "noun", "verb", "adj", "adv", "pron", "prep", "conj", "intj", "det", "num",
    "article", "contraction", "particle", "phrase", "prep_phrase",
}
POS_LABEL = {
    "noun": "noun", "verb": "verb", "adj": "adjective", "adv": "adverb", "pron": "pronoun",
    "prep": "preposition", "conj": "conjunction", "intj": "interjection", "det": "determiner",
    "num": "numeral", "article": "article", "contraction": "contraction", "particle": "particle",
    "phrase": "phrase", "prep_phrase": "phrase",
}
SPAIN = {
    "Spain", "Canary-Islands", "Andalusia", "Aragon", "Asturias", "Galicia", "Valencia",
    "Navarre", "Tenerife", "Seville", "Catalonia", "Mallorca", "Southern-Spain", "Basque",
    "Murcia", "Madrid", "Extremadura", "Cantabria", "Leon", "Castile", "Balearic-Islands",
    "Peninsular",
}
LATAM = {
    "Latin-America", "Mexico", "El-Salvador", "Chile", "Honduras", "Venezuela", "Rioplatense",
    "Peru", "Nicaragua", "Colombia", "Bolivia", "Guatemala", "Argentina", "Cuba",
    "Dominican-Republic", "Ecuador", "Costa-Rica", "Puerto-Rico", "Paraguay", "Central-America",
    "Panama", "South-America", "Uruguay", "Caribbean", "Antilles", "Lunfardo",
    "Northwestern-Argentina", "Guerrero", "Puebla", "Bogota", "Llanos", "Andes", "Belize",
    "Americas", "Yucatan",
}
OTHER_REGION = {
    "Philippines", "Equatorial-Guinea", "Morocco", "Western-Sahara", "Angola", "Manila", "US",
    "Louisiana", "California", "Texas", "New-Mexico", "New-York-City", "Southwestern-US",
}
REGISTER_LABELS = {
    "colloquial", "informal", "formal", "slang", "vulgar", "derogatory", "offensive",
    "figuratively", "literary", "humorous", "euphemistic", "dated", "obsolete", "archaic",
    "rare", "uncommon", "historical", "poetic", "regional", "dialectal", "childish",
}
RARE_TAGS = {"obsolete", "archaic", "dated", "rare", "uncommon", "historical", "poetic"}
SKIP_SENSE_TAGS = {"form-of", "alt-of", "misspelling", "no-gloss", "abbreviation", "initialism",
                   "acronym", "pronunciation-spelling", "nonstandard", "proscribed"}
SKIP_FORM_TAGS = {"table-tags", "inflection-template", "class", "romanization"}


SHORT_FORM = re.compile(r"^(?:apocopic form|contraction) of [^,“]+?,\s*(?:literally\s*)?[“\"]?([^”\"]+)[”\"]?\.?$")
LETTER_NAME = re.compile(r"\b(Latin[- ]script|Greek|Cyrillic) letter\b|^the letter\b|^the name of the letter", re.IGNORECASE)


def real_senses(entry: dict) -> list[dict]:
    """Senses with an English meaning of their own (no 'form of', letter names...).

    Apocopic forms and contractions keep their meaning: "mi" (apocopic form of
    mío, my) becomes "my", "al" becomes "at the, to the".
    """
    out = []
    word = entry.get("word", "")
    for s in entry.get("senses", []):
        glosses = s.get("glosses")
        if not glosses:
            continue
        tags = set(s.get("tags", []))
        short = SHORT_FORM.match(glosses[-1])
        if short and ("apocopic" in tags or "contraction" in tags):
            s = dict(s, glosses=[short.group(1).strip()], tags=sorted(tags - SKIP_SENSE_TAGS - {"apocopic"}))
        elif s.get("form_of") or s.get("alt_of") or SKIP_SENSE_TAGS & tags:
            continue
        if "letter" in tags or LETTER_NAME.search(glosses[-1]) or norm_en(s["glosses"][-1]) == norm_en(word):
            continue
        out.append(s)
    return out


def sense_region(tags: set[str]) -> int:
    es = bool(tags & SPAIN)
    la = bool(tags & LATAM)
    if es and not la:
        return 1
    if la and not es:
        return 2
    if not es and not la and tags & OTHER_REGION:
        return 0  # only used outside Spain and Latin America: dropped
    return 3


def clean_gloss(gloss: str) -> str:
    gloss = re.sub(r"\s+", " ", gloss).strip()
    return gloss.rstrip(":").strip()


def answer_keys(gloss: str) -> set[str]:
    g = re.sub(r"\([^()]*\)", " ", gloss)
    g = re.sub(r"\[[^\[\]]*\]", " ", g)
    keys = set()
    for part in re.split(r"[;,]", g):
        k = norm_en(part)
        if k and len(k.split()) <= 5:
            keys.add(k)
    full = norm_en(g)
    if full and len(full.split()) <= 8:
        keys.add(full)
    return keys


def prompt_text(gloss: str) -> str | None:
    g = re.sub(r"\([^()]*\)", " ", gloss)
    g = re.sub(r"\[[^\[\]]*\]", " ", g)
    g = re.sub(r"\s+", " ", g).strip(" ;,.")
    g = re.sub(r"\s+([;,])", r"\1", g)
    if not g:
        return None
    if len(g) > 70:
        parts = [p.strip() for p in re.split(r"[;,]", g) if p.strip()]
        g = ", ".join(parts[:2])
        if len(g) > 70:
            return None
    return g


def labels_for(tags: set[str]) -> str:
    region = sorted(t.replace("-", " ") for t in tags if t in SPAIN | LATAM)
    register = sorted(t for t in tags if t in REGISTER_LABELS)
    return ", ".join(region + register)


def gender_of(entry: dict) -> str | None:
    for t in entry.get("head_templates", []):
        g = str(t.get("args", {}).get("1", ""))
        if g.startswith("mf") or g.startswith("m-f") or g == "fm":
            return "mf"
        if g in ("m", "m-p", "m-s"):
            return "m"
        if g in ("f", "f-p", "f-s"):
            return "f"
    return None


def iter_kaikki(path: Path):
    with gzip.open(path, "rt", encoding="utf-8") as f:
        for line in f:
            e = json.loads(line)
            if e.get("lang_code") == "es":
                yield e


def load_words(kaikki: Path, freq: dict[str, int], limit: int):
    log("Words: pass 1 (headwords)")
    heads: set[str] = set()
    several_words = []  # entries for load_expressions, to read the big file less often
    for e in iter_kaikki(kaikki):
        if real_senses(e):
            heads.add(e["word"])
            if " " in e["word"]:
                several_words.append(e)

    log("Words: pass 2 (scores and senses)")
    by_word: dict[str, list[dict]] = collections.defaultdict(list)
    for e in iter_kaikki(kaikki):
        w = e["word"]
        if e.get("pos") not in KEEP_POS or w != w.lower() or " " in w or "-" in w[1:-1]:
            continue
        senses = real_senses(e)
        if not senses:
            continue
        forms = [
            (f["form"], set(f.get("tags", [])), f.get("source"))
            for f in e.get("forms", [])
            if f.get("form") and not SKIP_FORM_TAGS & set(f.get("tags", []))
        ]
        if w not in freq and not any(f in freq for f, _, _ in forms):
            continue
        by_word[w].append({"pos": e["pos"], "senses": senses, "forms": forms, "gender": gender_of(e)})

    # An inflected form counts towards its lemma's frequency. When several
    # lemmas share a form ("pienso": pensar and the rare piensar), it goes to
    # the lemma that is itself the most frequent.
    owner: dict[str, str] = {}
    forms_of: dict[str, set[str]] = {}
    for w, entries in by_word.items():
        forms = {f for en in entries for f, _, _ in en["forms"] if f != w and " " not in f and f not in heads}
        forms_of[w] = forms
        for f in forms:
            if f in freq and (f not in owner or (freq.get(w, 0), w) > (freq.get(owner[f], 0), owner[f])):
                owner[f] = w
    scored = []
    for w, forms in forms_of.items():
        score = freq.get(w, 0) + sum(freq[f] for f in forms if owner.get(f) == w)
        if score > 0:
            scored.append((score, w))
    scored.sort(key=lambda x: (-x[0], x[1]))
    log(f"Words: {len(scored)} candidates with a frequency, keeping {limit}")
    return [(w, by_word[w]) for _, w in scored[:limit]], [score for score, _ in scored], several_words


# --------------------------------------------------------------------------
# Expressions: dictionary entries of several words (desde luego, echar de menos)
# --------------------------------------------------------------------------

EXPRESSION_POS = KEEP_POS | {"proverb", "adv_phrase"}
POS_LABEL |= {"proverb": "proverb", "adv_phrase": "phrase"}
EXPRESSION = re.compile(r"[^\W\d_]+(?:(?:, |[ '-])[^\W\d_]+)+")
# Expression ids start here. They come from the text, not from the position in
# the list: the learner's cards refer to them, so they must survive changes.
EXPRESSION_ID = 1_000_000
# Rank of expressions that are only looked up, never asked in Explore (see
# randomWord in content_queries.drift).
LOOKUP_ONLY_RANK = 100_000
MIN_EXPRESSION_COUNT = 2
# Mostly met with their literal meaning, not the dictionary's: lookup only.
LITERAL = set("""
a ellas|a la|a la cabeza|a la de|a la sombra|a lo|a mano|a matar|a medida|a por|a punto|a que no|a ti|a un lado|al aire
al igual|así de|bien como|bien que|buenas noticias|camino de|cara a|caso de|como para|con mucho|cuando no|de abajo
de acero|de altura|de antes|de arriba|de buenas|de camino|dar cuenta de|de color|de corazón|de costumbre|de cabeza|de días|de esta
de forma|de hierro|de huevos|de la|de la casa|de la tierra|de lo más|de mañana|de mi vida|de miedo|de muerte|de peso
de perros|de piedra|de punta|de segunda|de servicio|de todo|de tránsito|de una|de valor|del alma|del mismo|del tiempo
en blanco|en dos|en el aire|en el armario|en ello|en eso|en estado|en la cama|en nada|en su vida|es que|eso que
favor de|hacer de|hasta aquí|ir de|lo de|los más|mal que|mi alma|mi vida|nada de eso|no es nada|para eso|por algo
por el suelo|por horas|por hoy|por mucho|por nada|por que|por todo|primera vez|que lo que|que sepa|que si|que su
qué cosa|qué fue|qué tiene|qué tienes|quién va|se come|se puede|ser como|ser de|si eso|supuesto que|te veo|tiempo ha
toki pona|tu madre|un huevo|una de|verdad es que|y eso|y todo|y ya
""".strip().replace("\n", "|").split("|"))
LITERAL_SENSE = re.compile(r"^Used other than figuratively or idiomatically:\s*(?:see [^.;:]*[.;:]*,?\s*)?")
SYNONYM_SENSE = re.compile(r"^synonym of [^:]*(?::\s*|$)")
USAGE_SENSE = re.compile(r"^(?:used|an? .* (?:used|retort)|expresses|indicates|introduces)\b", re.IGNORECASE)


def load_expressions(kaikki_entries: list[dict], nouns: set[str]) -> dict[str, list[dict]]:
    found: dict[str, list[dict]] = collections.defaultdict(list)
    for e in kaikki_entries:
        w = e["word"]
        if e.get("pos") not in EXPRESSION_POS or w != w.lower() or not EXPRESSION.fullmatch(w):
            continue
        senses = []
        for s in real_senses(e):
            gloss = SYNONYM_SENSE.sub("", LITERAL_SENSE.sub("", clean_gloss(s["glosses"][-1])))
            if gloss:
                senses.append(dict(s, glosses=[gloss]))
        if senses:
            plurals = [(f["form"], set(f.get("tags", [])), f.get("source")) for f in e.get("forms", [])
                       if e["pos"] in ("noun", "adj") and {"plural", "feminine"} & set(f.get("tags", []))]
            found[w].append({"pos": e["pos"], "senses": senses, "forms": plurals, "gender": gender_of(e)})
    # "la vida" must find vida (life), not the slang meaning of "la vida".
    for w in list(found):
        article, _, rest = w.partition(" ")
        if article in ("el", "la", "los", "las") and rest in nouns:
            del found[w]
    for line in EXPRESSIONS.read_text(encoding="utf-8").splitlines():
        if line and not line.startswith("#"):
            w, pos, english = line.split("\t")
            senses = [{"glosses": [g.strip()]} for g in english.split(";")]
            found[w] = [{"pos": pos, "senses": senses, "forms": [], "gender": None}]
    return found


def expression_forms(w: str, entries: list[dict], verb_forms: dict[str, set[str]]) -> set[str]:
    """The ways [w] shows up in a text: "darse cuenta" → "me doy cuenta", …"""
    forms = {w} | {f.lower() for en in entries for f, _, _ in en["forms"]}
    if any(en["pos"] == "verb" for en in entries):
        verb, rest = w.split(" ", 1)
        if verb in verb_forms:
            forms |= {f"{f} {rest}" for f in verb_forms[verb]}
        elif verb.endswith("se"):
            forms |= {f"{p} {f} {rest}" for f in verb_forms.get(verb[:-2], ()) for p in ("me", "te", "se", "nos", "os")}
    return {f.replace(",", "") for f in forms}


def rank_expressions(expressions, verb_forms, spa: Path, freq: dict[str, int], scores: list[int]) -> dict[str, int]:
    """Ranks expressions among the words. The frequency list has only single
    words, so expressions are counted in Tatoeba and scaled to its size."""
    owners: dict[str, list[str]] = collections.defaultdict(list)
    for w, entries in expressions.items():
        for f in expression_forms(w, entries, verb_forms):
            owners[f].append(w)
    longest = max(len(f.split()) for f in owners)
    counts: collections.Counter[str] = collections.Counter()
    total = 0
    with bz2.open(spa, "rt", encoding="utf-8") as f:
        for line in f:
            for part in re.split(r"[^\w\s'-]+", line.rstrip("\n").split("\t")[-1].lower()):
                tokens = part.split()
                total += len(tokens)
                for i in range(len(tokens)):
                    for j in range(i + 2, min(i + longest, len(tokens)) + 1):
                        for w in owners.get(" ".join(tokens[i:j]), ()):
                            counts[w] += 1
    scale = sum(freq.values()) / total
    ascending = scores[::-1]
    return {
        w: LOOKUP_ONLY_RANK if w in LITERAL or counts[w] < MIN_EXPRESSION_COUNT
        else len(scores) - bisect.bisect_right(ascending, counts[w] * scale) + 1
        for w in expressions
    }


# --------------------------------------------------------------------------
# Conjugations
# --------------------------------------------------------------------------

PERSONS = [("first-person", "singular"), ("second-person", "singular"), ("third-person", "singular"),
           ("first-person", "plural"), ("second-person", "plural"), ("third-person", "plural")]
JEHLE_TENSES = {
    ("Indicativo", "Presente"): "present",
    ("Indicativo", "Pretérito"): "preterite",
    ("Indicativo", "Imperfecto"): "imperfect",
    ("Indicativo", "Futuro"): "future",
    ("Indicativo", "Condicional"): "conditional",
    ("Subjuntivo", "Presente"): "present_subjunctive",
    ("Subjuntivo", "Imperfecto"): "imperfect_subjunctive",
    ("Imperativo Afirmativo", "Presente"): "imperative",
    ("Imperativo Negativo", "Presente"): "imperative_negative",
}


def wiktionary_tense(tags: set[str]) -> str | None:
    if "imperative" in tags:
        return "imperative_negative" if "negative" in tags else "imperative"
    if "conditional" in tags:
        return "conditional"
    if "subjunctive" in tags:
        if "present" in tags:
            return "present_subjunctive"
        if "imperfect" in tags:
            return "imperfect_subjunctive"
        return None  # future subjunctive: not drilled
    if "indicative" in tags:
        for t in ("present", "preterite", "imperfect", "future"):
            if t in tags:
                return t
    return None


def person_of(tags: set[str]) -> int | None:
    for i, (p, n) in enumerate(PERSONS):
        if p in tags and n in tags:
            return i
    return None


def wiktionary_conjugation(forms: list[tuple[str, set[str], str | None]]):
    table: dict[str, dict[int, list[str]]] = collections.defaultdict(lambda: collections.defaultdict(list))
    gerund = participle = None
    for form, tags, source in forms:
        if source != "conjugation" or form in ("-", "—") or " " in form:
            continue
        if tags & {"vos-form", "with-vos", "with-voseo", "combined-form"}:
            continue
        if tags == {"gerund"}:
            gerund = gerund or form
            continue
        if "participle" in tags and "past" in tags and "feminine" not in tags and "plural" not in tags:
            participle = participle or form
            continue
        if "second-person-semantically" in tags or ("formal" in tags and "imperative" in tags):
            continue
        tense = wiktionary_tense(tags)
        person = person_of(tags)
        if tense is None or person is None:
            continue
        cell = table[tense][person]
        if form not in cell:
            cell.append(form)
    return table, gerund, participle


def ra_to_se(form: str) -> str | None:
    for ra, se in (("ramos", "semos"), ("rais", "seis"), ("ras", "ses"), ("ran", "sen"), ("ra", "se")):
        if form.endswith(ra):
            return form[: -len(ra)] + se
    return None


def load_jehle(path: Path):
    verbs: dict[str, dict] = {}
    with open(path, encoding="utf-8") as f:
        for row in csv.DictReader(f):
            inf = row["infinitive"].strip()
            v = verbs.setdefault(inf, {
                "english": row["infinitive_english"].strip(),
                "gerund": row["gerund"].strip(),
                "participle": row["pastparticiple"].strip(),
                "table": collections.defaultdict(dict),
            })
            tense = JEHLE_TENSES.get((row["mood"], row["tense"]))
            if not tense:
                continue
            for p, col in enumerate(["form_1s", "form_2s", "form_3s", "form_1p", "form_2p", "form_3p"]):
                val = row[col].strip()
                if tense == "imperative_negative" and val.startswith("no "):
                    val = val[3:]
                if not val or val == "no":
                    continue
                v["table"][tense][p] = [x.strip() for x in re.split(r"[/,]", val) if x.strip()]
    return verbs


# --------------------------------------------------------------------------
# Phrases (Tatoeba)
# --------------------------------------------------------------------------

TOKEN = re.compile(r"[a-záéíóúüñ]+", re.IGNORECASE)


def load_phrases(spa_path: Path, eng_path: Path, links_path: Path, rank_of, limit: int):
    log("Phrases: reading Tatoeba")
    links: dict[int, list[int]] = collections.defaultdict(list)
    with bz2.open(links_path, "rt", encoding="utf-8") as f:
        for line in f:
            a, b = line.rstrip("\n").split("\t")[:2]
            links[int(a)].append(int(b))
    need_eng = {e for es in links.values() for e in es}
    eng: dict[int, str] = {}
    with bz2.open(eng_path, "rt", encoding="utf-8") as f:
        for line in f:
            parts = line.rstrip("\n").split("\t")
            if len(parts) >= 3 and int(parts[0]) in need_eng:
                eng[int(parts[0])] = parts[2].strip()

    candidates: dict[str, tuple[int, list[str]]] = {}
    with bz2.open(spa_path, "rt", encoding="utf-8") as f:
        for line in f:
            parts = line.rstrip("\n").split("\t")
            if len(parts) < 3:
                continue
            sid, text = int(parts[0]), re.sub(r"\s+", " ", parts[2]).strip()
            translations = [eng[e] for e in links.get(sid, []) if e in eng]
            if not translations or len(text) > 60 or any(ch.isdigit() for ch in text):
                continue
            tokens = list(TOKEN.finditer(text))
            if not 2 <= len(tokens) <= 8:
                continue
            worst = 0
            for i, m in enumerate(tokens):
                tok = m.group(0)
                if i > 0 and tok[0].isupper():
                    continue  # a name (Tom, María...)
                r = rank_of(tok.lower())
                if r is None:
                    worst = None
                    break
                worst = max(worst, r)
            if worst is None:
                continue
            if text in candidates:
                old_rank, old_tr = candidates[text]
                candidates[text] = (old_rank, old_tr + [t for t in translations if t not in old_tr])
            else:
                candidates[text] = (worst, list(dict.fromkeys(translations)))
    log(f"Phrases: {len(candidates)} candidates")

    rng = random.Random(42)
    buckets = [1000, 3000, 6000, 12000, 10**9]
    pools = []
    lo = 0
    for hi in buckets:
        pool = [(t, r, tr) for t, (r, tr) in candidates.items() if lo < r <= hi]
        rng.shuffle(pool)
        pool.sort(key=lambda x: -min(len(x[2]), 3))  # prefer several accepted translations
        pools.append(pool)
        lo = hi
    # Spread the phrases evenly over the difficulty buckets; a bucket that runs
    # short hands its share to the others.
    chosen = []
    remaining = limit
    open_pools = [p for p in pools if p]
    while remaining > 0 and open_pools:
        share = max(1, remaining // len(open_pools))
        for pool in list(open_pools):
            take, pool[:] = pool[:share], pool[share:]
            chosen.extend(take)
            remaining -= len(take)
            if not pool:
                open_pools.remove(pool)
            if remaining <= 0:
                break
    chosen.sort(key=lambda x: (x[1], x[0]))
    return chosen


VOSOTROS_WORDS = {"vosotros", "vosotras", "os", "vuestro", "vuestra", "vuestros", "vuestras"}
CLITICS = re.compile(r"(?:me|nos|se)?(?:lo|la|los|las)$|(?:me|nos|le|les)$")
UNACCENT = str.maketrans("áéíóú", "aeiou")


def vosotros_test(conj_rows, dictionary: set[str]):
    """Returns a function telling whether a phrase speaks to "vosotros" (used only in Spain).

    That is: a vosotros pronoun, a verb form no other person has (habláis,
    comed), or a vosotros command with pronouns attached (sentaos, decidme).
    Dictionary words are left alone (libertad, correos, la sed).
    """
    own, others, commands = set(), set(), set()
    for _, tense, person, _, form in conj_rows:
        f = form.lower()
        (own if person == 4 else others).add(f)
        if person == 4 and tense == "imperative":
            commands.add(f.translate(UNACCENT))
    own -= others | dictionary | {"parís"}  # the city, not "parir"

    def test(text: str) -> bool:
        for i, m in enumerate(TOKEN.finditer(text)):
            tok = m.group(0).lower()
            if i > 0 and m.group(0)[0].isupper():
                continue  # a name
            if tok in VOSOTROS_WORDS or tok in own or (i == 0 and tok == "sed"):
                return True
            if tok in dictionary:
                continue
            plain = tok.translate(UNACCENT)
            if plain.endswith("os") and plain[:-2] + "d" in commands:  # sentad + os
                return True
            clitic = CLITICS.search(plain)
            if clitic and plain[:clitic.start()] in commands:
                return True
        return False

    return test


# --------------------------------------------------------------------------
# Starter books (Project Gutenberg)
# --------------------------------------------------------------------------

BOOKS = [
    {
        "gutenberg": 13507, "title": "Cuentos de amor de locura y de muerte", "author": "Horacio Quiroga",
        "year": "1917", "level": "B1",
        "description": "Short stories from the jungles of Misiones: clear, modern prose in short pieces.",
        "start": r"^#UNA ESTACION DE AMOR#", "end": None,
    },
    {
        "gutenberg": 53552, "title": "Leyendas", "author": "Gustavo Adolfo Bécquer", "year": "1858–1864",
        "level": "B1",
        "description": "Twelve romantic legends: ghosts, enchanted lakes and haunted organs. Each one is short.",
        "start": r"^MAESE PÉREZ EL ORGANISTA$", "end": r"^DESDE MI CELDA",
    },
    {
        "gutenberg": 29506, "title": "El sombrero de tres picos", "author": "Pedro Antonio de Alarcón",
        "year": "1874", "level": "B2",
        "description": "A comic tale of a miller, his clever wife and a lovesick magistrate in Andalusia.",
        "start": r"^PREFACIO DEL AUTOR$", "end": r"^NOTES$", "start_occurrence": 2,
    },
    {
        "gutenberg": 17340, "title": "Marianela", "author": "Benito Pérez Galdós", "year": "1878",
        "level": "B2",
        "description": "A moving short novel about a poor girl who guides a blind young man.",
        "start": r"^-I-$", "end": None,
    },
    {
        "gutenberg": 320, "title": "Lazarillo de Tormes", "author": "Anónimo", "year": "1554",
        "level": "C1",
        "description": "The first picaresque novel: a boy's sharp-witted life among masters. Old Spanish.",
        "start": r"^Prólogo$", "end": None,
    },
]


def clean_book(raw: str, cfg: dict) -> str:
    lines = raw.splitlines()
    s = next(i for i, l in enumerate(lines) if l.startswith("*** START"))
    e = next(i for i, l in enumerate(lines) if l.startswith("*** END"))
    lines = lines[s + 1:e]
    hits = [i for i, l in enumerate(lines) if re.search(cfg["start"], l.strip())]
    start = hits[cfg.get("start_occurrence", 1) - 1]
    lines = lines[start:]
    if cfg.get("end"):
        end = next(i for i, l in enumerate(lines) if i > 0 and re.search(cfg["end"], l.strip()))
        lines = lines[:end]
    text = "\n".join(lines)
    text = re.sub(r"\[p\. ?[0-9ivxlc]+\]", "", text)
    text = re.sub(r"\[(Ilustración|\*|Illustration[^\]]*)\]", "", text)
    text = text.replace("--", "—").replace("_", "").replace("#", "").replace("=", "")
    paragraphs = []
    for block in re.split(r"\n\s*\n", text):
        para = re.sub(r"\s+", " ", block).strip()
        if not para or re.fullmatch(r"[*\s.]+", para):
            continue
        paragraphs.append(para)
    return "\n\n".join(paragraphs)


def load_books(offline: bool):
    out = []
    folder = CACHE / "gutenberg"
    folder.mkdir(parents=True, exist_ok=True)
    for cfg in BOOKS:
        path = folder / f"pg{cfg['gutenberg']}.txt"
        if not path.exists():
            if offline:
                sys.exit(f"Missing {path}")
            url = f"https://www.gutenberg.org/cache/epub/{cfg['gutenberg']}/pg{cfg['gutenberg']}.txt"
            log(f"Downloading {url}")
            req = urllib.request.Request(url, headers={"User-Agent": "busy-bee-data-builder"})
            with urllib.request.urlopen(req) as resp:
                path.write_bytes(resp.read())
            time.sleep(1)
        body = clean_book(path.read_text(encoding="utf-8"), cfg)
        out.append((cfg, body))
        log(f"Book: {cfg['title']} ({len(body) // 1000}k chars)")
    return out


# --------------------------------------------------------------------------
# Build
# --------------------------------------------------------------------------


def schema_sql() -> str:
    lines = [l for l in SCHEMA.read_text(encoding="utf-8").splitlines() if not l.strip().startswith("--")]
    return "\n".join(lines)


def build(args) -> None:
    paths = {name: fetch(name, args.offline) for name in SOURCES}
    freq = load_frequencies(paths["freq"])
    log(f"Frequency list: {len(freq)} words")

    db_path = CACHE / "content.db"
    if db_path.exists():
        db_path.unlink()
    db = sqlite3.connect(db_path)
    db.executescript(schema_sql())

    # ---- words -------------------------------------------------------------
    words, scores, several_words = load_words(paths["kaikki"], freq, args.words)
    word_rank: dict[str, int] = {}
    word_id_of: dict[str, int] = {}
    form_rank: dict[str, int] = {}
    verb_entries: dict[str, list] = {}
    sense_id = 0
    n_answers = 0

    def add_word(wid: int, rank: int, w: str, entries: list[dict]) -> bool:
        """Stores a word with its meanings and answers; False if none are usable."""
        nonlocal sense_id, n_answers
        senses_rows, answer_rows = [], []
        by_gloss: dict[str, int] = {}
        pos_list = []
        for en in entries:
            for s in en["senses"]:
                tags = set(s.get("tags", []))
                region = sense_region(tags)
                if region == 0:
                    continue
                gloss = clean_gloss(s["glosses"][-1])
                keys = answer_keys(gloss)
                if not gloss or not keys:
                    continue
                rare = int(bool(tags & RARE_TAGS))
                key = norm_en(gloss)
                if key in by_gloss:  # same meaning listed twice: merge regions and labels
                    i = by_gloss[key]
                    row = list(senses_rows[i])
                    row[6] |= region
                    labels = [l for l in (row[5] + ", " + labels_for(tags)).split(", ") if l]
                    row[5] = ", ".join(dict.fromkeys(labels))
                    row[7] = min(row[7], rare)
                    senses_rows[i] = tuple(row)
                    continue
                prompt = None if rare or (" " in w and USAGE_SENSE.match(gloss)) else prompt_text(gloss)
                sense_id += 1
                by_gloss[key] = len(senses_rows)
                senses_rows.append((sense_id, wid, len(senses_rows) + 1, POS_LABEL[en["pos"]], gloss,
                                    labels_for(tags), region, rare, prompt))
                answer_rows.extend((k, sense_id, wid) for k in sorted(keys))
                if POS_LABEL[en["pos"]] not in pos_list:
                    pos_list.append(POS_LABEL[en["pos"]])
        if not senses_rows:
            return False
        # A word belongs to the regions of its everyday meanings; obsolete or
        # rare meanings only count when there is nothing else.
        common = [r for r in senses_rows if not r[7]] or senses_rows
        region_mask = 0
        for r in common:
            region_mask |= r[6]
        promptable = int(any(r[8] for r in senses_rows))
        if " " in w and not promptable:
            rank = LOOKUP_ONLY_RANK
        gender = next((en["gender"] for en in entries if en["pos"] == "noun" and en["gender"]), None)
        db.execute("INSERT INTO words VALUES (?,?,?,?,?,?,?)",
                   (wid, w, rank, ", ".join(pos_list), gender, region_mask, promptable))
        db.executemany("INSERT INTO senses VALUES (?,?,?,?,?,?,?,?,?)", senses_rows)
        db.executemany("INSERT INTO answers VALUES (?,?,?)", answer_rows)
        n_answers += len(answer_rows)
        return True

    for rank, (w, entries) in enumerate(words, start=1):
        wid = rank
        if not add_word(wid, rank, w, entries):
            continue
        word_rank[w] = rank
        word_id_of[w] = wid
        forms_seen = set()
        for en in entries:
            if en["pos"] == "verb":
                verb_entries[w] = en["forms"]
                continue
            for form, tags, _ in en["forms"]:
                f = form.lower()
                if f != w and " " not in f and f not in forms_seen:
                    forms_seen.add(f)
                    db.execute("INSERT INTO word_forms VALUES (?,?)", (f, wid))
                    form_rank[f] = min(form_rank.get(f, 10**9), rank)
    log(f"Words: {len(word_rank)} words, {sense_id} senses, {n_answers} answers")

    # ---- verbs ---------------------------------------------------------------
    jehle = load_jehle(paths["jehle"])
    conj_rank: dict[str, int] = {}
    verb_rows, conj_rows = [], []
    infinitives = [w for w in word_rank if w in verb_entries and not w.endswith("se")]
    extra = sorted((v for v in jehle if v not in word_rank), key=lambda v: -freq.get(v, 0))
    for vid, inf in enumerate(infinitives + extra, start=1):
        wik_table, gerund, participle = wiktionary_conjugation(verb_entries.get(inf, []))
        j = jehle.get(inf)
        table: dict[str, dict[int, list[str]]] = {}
        for tense in JEHLE_TENSES.values():
            table[tense] = {}
            for p in range(6):
                forms = list(j["table"].get(tense, {}).get(p, [])) if j else []
                for alt in wik_table.get(tense, {}).get(p, []):
                    if not forms or (tense == "imperfect_subjunctive" and alt not in forms):
                        forms.append(alt)
                if tense == "imperfect_subjunctive":
                    for f in list(forms):
                        se = ra_to_se(f)
                        if se and se not in forms:
                            forms.append(se)
                if forms:
                    table[tense][p] = forms
        if not table["present"] or len(table["present"]) < 6:
            continue
        rank = word_rank.get(inf, 100000 + vid)
        english = j["english"] if j else ""
        if not english:
            glosses = []
            for en_ in words_by_inf(words, inf):
                for s in en_["senses"]:
                    g = prompt_text(clean_gloss(s["glosses"][-1]))
                    if g and g not in glosses:
                        glosses.append(g)
            english = glosses[0] if glosses else ""
            if len(glosses) > 1 and len(english) + len(glosses[1]) < 60:
                english += "; " + glosses[1]
        gerund = (j["gerund"] if j else None) or gerund or ""
        participle = (j["participle"] if j else None) or participle or ""
        if not participle:
            continue
        verb_rows.append((vid, inf, word_id_of.get(inf), english, rank, gerund, participle,
                          "jehle" if j else "wiktionary"))
        for tense, persons in table.items():
            for p, forms in persons.items():
                for alt, form in enumerate(forms):
                    conj_rows.append((vid, tense, p, alt, form))
                    f = form.lower()
                    conj_rank[f] = min(conj_rank.get(f, 10**9), rank)
        for f in (gerund.lower(), participle.lower()):
            if f:
                conj_rank[f] = min(conj_rank.get(f, 10**9), rank)
    db.executemany("INSERT INTO verbs VALUES (?,?,?,?,?,?,?,?)", verb_rows)
    db.executemany("INSERT OR IGNORE INTO conjugations VALUES (?,?,?,?,?)", conj_rows)
    log(f"Verbs: {len(verb_rows)} verbs ({sum(1 for v in verb_rows if v[7] == 'jehle')} from Jehle), "
        f"{len(conj_rows)} forms")

    # ---- expressions ---------------------------------------------------------
    verb_forms: dict[str, set[str]] = {}
    infinitive_of = {}
    for vid, inf, _, _, _, gerund, participle, _ in verb_rows:
        infinitive_of[vid] = inf
        verb_forms[inf] = {inf, gerund.lower(), participle.lower()}
    for vid, _, _, _, form in conj_rows:
        verb_forms[infinitive_of[vid]].add(form.lower())
    expressions = load_expressions(several_words, {w for w, entries in words if any(en["pos"] == "noun" for en in entries)})
    ranks = rank_expressions(expressions, verb_forms, paths["spa"], freq, scores)
    used_ids: set[int] = set()
    n_expressions = n_asked = 0
    for w in sorted(expressions):
        wid = EXPRESSION_ID + zlib.crc32(w.encode())
        while wid in used_ids:
            wid += 1
        if not add_word(wid, ranks[w], w, expressions[w]):
            continue
        used_ids.add(wid)
        n_expressions += 1
        n_asked += ranks[w] < LOOKUP_ONLY_RANK
        plurals = {f.lower() for en in expressions[w] for f, _, _ in en["forms"]} - {w}
        db.executemany("INSERT INTO word_forms VALUES (?,?)", [(f, wid) for f in sorted(plurals)])
    log(f"Expressions: {n_expressions}, about {n_asked} of them common enough for Explore")

    # ---- phrases -------------------------------------------------------------
    def rank_of(token: str):
        best = None
        for table in (word_rank, form_rank, conj_rank):
            r = table.get(token)
            if r is not None and r <= args.words:
                best = r if best is None else min(best, r)
        return best

    phrases = load_phrases(paths["spa"], paths["eng"], paths["links"], rank_of, args.phrases)
    uses_vosotros = vosotros_test(conj_rows, set(word_rank) | set(form_rank))
    n_spain = 0
    for pid, (text, rank, translations) in enumerate(phrases, start=1):
        region = 1 if uses_vosotros(text) else 3
        n_spain += region == 1
        db.execute("INSERT INTO phrases VALUES (?,?,?,?)", (pid, text, rank, region))
        db.executemany("INSERT INTO phrase_translations VALUES (?,?)", [(pid, t) for t in translations])
    log(f"Phrases: {len(phrases)} kept, {n_spain} of them with vosotros (Spain)")

    # ---- theory --------------------------------------------------------------
    if THEORY.exists():
        theory = json.loads(THEORY.read_text(encoding="utf-8"))
        card_id = 0
        for t_ord, topic in enumerate(theory["topics"], start=1):
            db.execute("INSERT INTO theory_topics VALUES (?,?,?,?,?)",
                       (topic["id"], topic["level"], t_ord, topic["title"], topic.get("summary", "")))
            for c_ord, card in enumerate(topic["cards"], start=1):
                card_id += 1
                table = card.get("table")
                db.execute("INSERT INTO theory_cards VALUES (?,?,?,?,?,?,?)", (
                    card_id, topic["id"], c_ord, card["title"], card.get("body", ""),
                    json.dumps(table, ensure_ascii=False) if table else None,
                    json.dumps(card.get("examples", []), ensure_ascii=False),
                ))
        log(f"Theory: {len(theory['topics'])} topics, {card_id} cards")
    else:
        log("Theory: tools/data/theory.json not found, skipping")

    # ---- books ---------------------------------------------------------------
    for b_ord, (cfg, body) in enumerate(load_books(args.offline), start=1):
        db.execute("INSERT INTO starter_books VALUES (?,?,?,?,?,?,?,?,?)", (
            b_ord, b_ord, cfg["title"], cfg["author"], cfg["year"], cfg["level"], cfg["description"],
            f"Project Gutenberg eBook #{cfg['gutenberg']}", body,
        ))

    # ---- finish --------------------------------------------------------------
    # No build time here: the same sources must give the same file (and version).
    db.executemany("INSERT INTO meta VALUES (?,?)", [
        ("words", str(len(word_rank))),
        ("expressions", str(n_expressions)),
        ("phrases", str(len(phrases))),
        ("verbs", str(len(verb_rows))),
    ])
    db.execute(f"PRAGMA user_version = {SCHEMA_VERSION}")
    db.commit()
    db.execute("ANALYZE")
    db.execute("VACUUM")
    db.close()

    OUT_GZ.parent.mkdir(parents=True, exist_ok=True)
    raw = db_path.read_bytes()
    # mtime=0 and no file name keep the archive byte-for-byte reproducible.
    with open(OUT_GZ, "wb") as f, gzip.GzipFile(filename="", mode="wb", fileobj=f, compresslevel=9, mtime=0) as out:
        out.write(raw)
    version = hashlib.sha256(raw).hexdigest()[:16]
    OUT_VERSION.write_text(version + "\n")
    log(f"Done: {db_path} ({len(raw) / 1e6:.1f} MB) -> {OUT_GZ.relative_to(ROOT)} "
        f"({OUT_GZ.stat().st_size / 1e6:.1f} MB), version {version}")


_WORDS_INDEX: dict[str, list] = {}


def words_by_inf(words, inf):
    if not _WORDS_INDEX:
        for w, entries in words:
            _WORDS_INDEX[w] = [e for e in entries if e["pos"] == "verb"]
    return _WORDS_INDEX.get(inf, [])


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--words", type=int, default=25000, help="number of most common words to keep")
    parser.add_argument("--phrases", type=int, default=20000, help="number of Tatoeba phrases to keep")
    parser.add_argument("--offline", action="store_true", help="never download; use tools/.cache only")
    build(parser.parse_args())


if __name__ == "__main__":
    main()
