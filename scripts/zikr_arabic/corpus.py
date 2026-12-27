# -*- coding: utf-8 -*-
"""Shared helpers: load rules, walk the zikr corpus, Arabic character classes."""
import json, os, re

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
RULES = json.load(open(os.path.join(ROOT, 'scripts/zikr_arabic/rules.json'), encoding='utf-8'))
ZIKR_DIR = os.path.join(ROOT, 'assets/zikr')
# Where backup.js/restore.js keep their point-in-time snapshots of ZIKR_DIR -
# the revert safety net apply_patch.js requires before it will write. Not an
# alternate content source: assets/zikr/* is read directly below, since it is
# the corpus's source of truth (see scripts/RESTORING_MISSING_ZIKRS.md).
BACKUP_DIR = os.path.join(ROOT, '.zikr-backups')

HA = 'هہھ'
ULTA, KHARI = 'ٗ', 'ٖ'          # ulta pesh, khari zer
DAMMA, KASRA, FATHA, SUKUN, SHADDA = 'ُ', 'ِ', 'َ', 'ْ', 'ّ'
TANWEEN, DAGGER = 'ًٌٍ', 'ٰ'
SHORT = FATHA + DAMMA + KASRA + TANWEEN
MARKS = set(ULTA + KHARI + SHORT + SUKUN + SHADDA + DAGGER + 'ٕٓٔۡ')
PUNCT = '“”"‏‎,.:;!?،۔ۚۖۗۙۘۛ()[]'

def is_arabic(ch):
    o = ord(ch)
    return (0x600 <= o <= 0x6FF or 0x750 <= o <= 0x77F or 0x8A0 <= o <= 0x8FF
            or 0xFB50 <= o <= 0xFDFF or 0xFE70 <= o <= 0xFEFF)

AR = re.compile(r'[؀-ۿݐ-ݿࢠ-ࣿﭐ-﷿ﹰ-﻿]')

def skeleton(w):
    return ''.join(c for c in w if c not in MARKS)

def iter_strings(obj, path=()):
    """Yield (json_path, string) for every string in a loaded zikr document."""
    if isinstance(obj, str):
        yield path, obj
    elif isinstance(obj, dict):
        for k, v in obj.items():
            yield from iter_strings(v, path + (k,))
    elif isinstance(obj, list):
        for i, v in enumerate(obj):
            yield from iter_strings(v, path + (i,))

QURAN_UID = re.compile(r'^A\d+$')
QURAN_TITLE = re.compile(r'^\d+\s*:')

def is_quran(uid, title=''):
    """Quran surah text — a separate lineage, copied from a mushaf rather than
    authored here. Excluded from every editing pass; still audited, because it
    ships and still has to render."""
    return bool(QURAN_UID.match(uid) or QURAN_TITLE.match(str(title)))

def uid_key(uid):
    """Sort key giving natural order: E1, E2, … E10 rather than E1, E10, E2."""
    m = re.match(r'^([A-Za-z]*)(\d*)', uid)
    return (m.group(1), int(m.group(2) or 0), uid)

def load_corpus(uids=None, include_quran=False):
    """Yield (uid, document) in natural uid order, reading assets/zikr/<uid>
    directly - the corpus's source of truth."""
    for fn in sorted(os.listdir(ZIKR_DIR), key=uid_key):
        if uids and fn not in uids:
            continue
        if not include_quran and not uids and QURAN_UID.match(fn):
            continue
        p = os.path.join(ZIKR_DIR, fn)
        if not os.path.isfile(p):
            continue
        try:
            doc = json.load(open(p, encoding='utf-8'))
        except (ValueError, UnicodeDecodeError):
            continue
        if not include_quran and is_quran(fn, doc.get('title', '')):
            continue
        yield fn, doc

def arabic_strings(uids=None, include_quran=False):
    """Yield (uid, json_path, string) for strings that contain Arabic."""
    for uid, doc in load_corpus(uids, include_quran):
        for path, s in iter_strings(doc):
            if AR.search(s):
                yield uid, path, s

def font_cmaps():
    """{font_name: set(codepoints)} for the bundled fonts."""
    from fontTools.ttLib import TTFont
    out = {}
    for name, rel in RULES['fonts'].items():
        f = TTFont(os.path.join(ROOT, rel), fontNumber=0, lazy=True)
        cps = set()
        for t in f['cmap'].tables:
            cps |= set(t.cmap.keys())
        out[name] = cps
    return out

def _clean(d):
    return {k: v for k, v in d.items() if not k.startswith('_')}

AYAH_NUMBER = re.compile(r'\((\d+)\)\s*$')
ARABIC_INDIC = '٠١٢٣٤٥٦٧٨٩'

def render_for_font(s, font):
    """Mirror of ZikrContentParser.formatArabicText for `font`.

    The per-font substitution tables are gone with MeQuran and Uthmani; what
    remains applies everywhere, plus the ayah medallion for the fonts that
    compose U+06DD. Applied per line, because the medallion is anchored to the
    end of a line so that leading list numbering is left alone.
    """
    for a, b in _clean(RULES['font_runtime']['common']).items():
        s = s.replace(a, b)
    if font in RULES['font_runtime']['end_of_ayah_fonts']:
        s = '\n'.join(
            AYAH_NUMBER.sub(
                lambda m: '۝' + ''.join(ARABIC_INDIC[int(d)]
                                             for d in m.group(1)),
                line)
            for line in s.split('\n'))
    return s

LAM_ALIF = re.compile('\u0644\u0627([\u064E\u0651]+)')

def fix_lam_alif(s):
    """Move fatha/shadda written after a lam-alif to before the alif.

    لاَ -> لَا and لاَّ -> لَّا. The mark belongs to the lam; left after the alif
    the ligature draws it on the wrong stroke. Output is shadda-first.
    """
    def swap(m):
        marks = m.group(1)
        ordered = ''.join(sorted(marks, key=lambda c: c != '\u0651'))
        return '\u0644' + ordered + '\u0627'
    return LAM_ALIF.sub(swap, s)

# The article before a word that opens with a vowelled hamza: ٱلأَرْضِ, ٱلإِيمَانِ,
# لِلأَرْضِ, and ٱلاَرْضِ / الاَْرْضِ where the import already lost the hamza.
_NOT_IN_WORD = '(?<![\u0621-\u0652\u0670\u0671\uFB50])'
_ANY_MARK = '[\u064B-\u0653\u0656\u0657\u0670\u06E4]'
_LETTER = '[\u0621-\u064A\u0679-\u06D3]'
ARTICLE_LAM = re.compile(
    _NOT_IN_WORD + '((?:[وف]' + _ANY_MARK + '?)?'
    '(?:(?:[بك]' + _ANY_MARK + '?)?[اٱﭐ]\u064E?|\u0644\u0650?)\u0644)(\u0652?)'
    '([أإاٱ])(' + _ANY_MARK + '*)(?=((?:' + _LETTER + _ANY_MARK + '*)+))')
# Nouns whose own alif is a joining one (forms VII, VIII, X; ism, ibn, ithnan).
# After the article it is silent and the lam takes the kasra: الِاغْتِبَاط.
# Matched on the letters after the alif, so إِنْعَام and إِنْسَان (hamzat al-qaṭʿ)
# stay out: their long ا comes one letter sooner.
WASL_NOUN = re.compile('^(?:ست|ن[^ا][^ا]ا.|[^ا]ت[^ا]ا.|[صض]ط|زد'
                       '|سم(?:ه|ها|ك|ي|نا|هم)?$|بن(?:ة|ه|ها|ك|ي|نا|هم|ت.*)?$|ثن[اىي])')
WASL_DOUBLED = re.compile('^[تدطذ]' + _ANY_MARK + '*\u0651')
# وَالاَهُمْ "befriended them" is a verb, not وَ + the article.
_WALA_SUFFIX = {'ه', 'ها', 'هم', 'هما', 'ك', 'كم', 'كما', 'ني', 'نا'}
# Any other lam with no vowel of its own before a hamza. لأَمْرِكُمْ is li- but
# لأَخْلَفَ is la-, so the lam's vowel is a reading, not a spelling.
OPEN_LAM_HAMZA = re.compile('(?<=\u0644)[أإ]')
_HELD = {'أ': '\uFFF0', 'إ': '\uFFF1'}
REPEATED_MARK = re.compile('([\u064B-\u0652\u0670])\\1+')
FATHA_AND_TANWEEN = re.compile('ا(?:\u064E\u064B|\u064B\u064E)')

# وَاْلاِنْسِ, اْلَارْضِ: the article's sukun typed on its alif, and there the
# hamza's fatha on the lam. مَاْلُوه keeps its own: that alif is a hamza.
SUKUN_ON_ARTICLE = re.compile(
    _NOT_IN_WORD + '((?:[وف]' + _ANY_MARK + '?)?(?:[بك]' + _ANY_MARK + '?)?)'
    'ا\u0652ل(\u064Eا)?')

def fix_article_sukun(s):
    return SUKUN_ON_ARTICLE.sub(
        lambda m: m.group(1) + 'الْ' + ('اَ' if m.group(2) else ''), s)

def fix_article_lam(s):
    """ٱلأَرْضِ -> ٱلْأَرْضِ: the lam of the article takes a sukun and the hamza
    keeps its vowel. Before a joining alif the lam takes a kasra and the alif
    stays bare, also where the text already reads الْاِسْتِغْفَار. Without this fix_lam_alif moves that vowel onto the lam
    and writes الَارْضِ, a different reading."""
    def mark(m):
        lam, sukun, alif, marks, rest = m.groups()
        vowels = [c for c in marks if c in FATHA + DAMMA + KASRA]
        if not vowels:
            return m.group(0)
        letters = skeleton(rest).replace('\u06E4', '')
        if KASRA in vowels and (WASL_NOUN.match(letters)
                                or WASL_DOUBLED.match(rest)):
            return lam + KASRA + 'ا'
        if sukun:
            return m.group(0)
        if alif == 'ٱ':
            return m.group(0)
        if (alif == 'ا' and lam[0] in 'وف' and 'ٱ' not in lam
                and skeleton(rest) in _WALA_SUFFIX):
            return m.group(0)
        return lam + SUKUN + alif + marks.replace(SUKUN, '')
    return ARTICLE_LAM.sub(mark, s)

def normalize_source(s):
    """Apply the source-normalization rules. Returns (new_string, [(old,new),...]).

    A hamza after an unvowelled lam (لأَمْرِ) is left as it is, so it is counted
    with the other أ/إ that need a human decision."""
    changes = []
    fixed = REPEATED_MARK.sub(r'\1', s)
    if fixed != s:
        changes.append(('ََ', 'َ')); s = fixed
    fixed = FATHA_AND_TANWEEN.sub('اً', s)
    if fixed != s:
        changes.append(('اًَ', 'اً')); s = fixed
    fixed = fix_article_sukun(s)
    if fixed != s:
        changes.append(('اْل', 'الْ')); s = fixed
    fixed = fix_article_lam(s)
    if fixed != s:
        changes.append(('ٱلأَ', 'الْاَ')); s = fixed
    s = OPEN_LAM_HAMZA.sub(lambda m: _HELD[m.group(0)], s)
    for a, b in _clean(RULES['source_normalization']['sequence']).items():
        if a in s:
            changes.append((a, b)); s = s.replace(a, b)
    for a, b in _clean(RULES['source_normalization']['single']).items():
        if a in s:
            changes.append((a, b)); s = s.replace(a, b)
    fixed = fix_lam_alif(s)
    if fixed != s:
        changes.append(('لاَ', 'لَا')); s = fixed
    for hamza, held in _HELD.items():
        s = s.replace(held, hamza)
    return s, changes
