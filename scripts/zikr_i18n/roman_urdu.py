#!/usr/bin/env python3
"""Drafts and checks Roman Urdu (assets/zikr_i18n/ur_Latn/) against the Urdu.

A ur_Latn file is its ur file respelled word for word in English letters
(docs/ROMAN_URDU.md), so the two can be lined up word by word. That is what
`check` does: a word left out, added or swapped shows up as one that has no
partner, and a word spelled two ways across the files shows up in `words`.

    # The Urdu as numbered lines, to respell: "<segment>\\t<Urdu>", and a
    # merits note as "m0", "m1"... one per paragraph.
    python3 -I scripts/zikr_i18n/roman_urdu.py dump G1 [A6:0-99 ...]

    # Files of "<segment>\\t<Roman>" lines into ur_Latn/<uid>.json. The file
    # name up to its "_" or ".tsv" is the uid (A6_1.tsv, A6_2.tsv -> A6).
    # Segments already in the json are kept unless a file replaces them.
    python3 -I scripts/zikr_i18n/roman_urdu.py build DRAFT.tsv [...]

    # Missing segments, letters outside plain English, and words that don't
    # line up. Exits non-zero on errors; "look" lines are for a person to
    # judge (a name or honorific spelled the English way is fine). It can't
    # see a wrong main/mein, is/us, tu/to...: those are for the reader.
    # A uid checks its shipped file, a DRAFT.tsv just the lines in it.
    python3 -I scripts/zikr_i18n/roman_urdu.py check [G1 DRAFT.tsv ...] [--quiet]

    # Urdu words spelled more than one way, with counts and where the rarer
    # spelling is; with --lexicon, every word's usual spelling instead.
    python3 -I scripts/zikr_i18n/roman_urdu.py words [--lexicon] [--min N]
"""
import argparse
import collections
import functools
import glob
import json
import os
import re
import sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
UR = os.path.join(ROOT, 'assets', 'zikr_i18n', 'ur')
RO = os.path.join(ROOT, 'assets', 'zikr_i18n', 'ur_Latn')

URDU_WORD = re.compile(r'[\u0620-\u065f\u0670-\u06d3\u06d5-\u06ff\ufb50-\ufdff\ufe70-\ufeff\u0610-\u061a]+')
# (ع), (ص), علیہ السلام... become (a.s.), (s.a.w.a.): not words to line up.
HONORIFIC_UR = re.compile(
    r'\((?:ع|ص|س|عج|رح|رض|ره|رہ|علیہ ?السلام|علیہا ?السلام|علیہم ?السلام|صلی اللہ علیہ و ?آلہ(?: وسلم| و سلم)?)\)|علیہ(?:ا|م|ما)? ?ال[سّ]+لام|ﷺ|[\u0610-\u0614]')
# A dropped "not" turns a verse round, and these short words are too weak for
# the alignment to miss, so they are counted.
NEGATION_UR = {'نہ', 'نہیں', 'مت'}
NEGATION_RO = {'na', 'nahin', 'mat'}
HONORIFIC_RO = re.compile(r'\((?:[a-z]\.)+\)', re.I)
ROMAN_WORD = re.compile(r"[A-Za-z']+")
ALLOWED = re.compile(r"[A-Za-z0-9 ,.?!:;()'\"/\[\]*%&+=\u2013\u2014-]")

# Letters to a consonant skeleton. Upper case: a digraph of its own.
UR_SKELETON = {
    'ب': 'b', 'پ': 'p', 'ت': 't', 'ٹ': 't', 'ط': 't', 'ة': 't', 'ث': 's', 'س': 's',
    'ص': 's', 'ج': 'j', 'چ': 'C', 'ح': 'h', 'خ': 'K', 'د': 'd', 'ڈ': 'd', 'ذ': 'z',
    'ز': 'z', 'ض': 'z', 'ظ': 'z', 'ژ': 'z', 'ر': 'r', 'ڑ': 'r', 'ش': 'S', 'غ': 'G',
    'ف': 'f', 'ق': 'q', 'ک': 'k', 'ك': 'k', 'گ': 'g', 'ل': 'l', 'م': 'm', 'ن': 'n',
    'ں': 'n', 'و': 'w', 'ؤ': 'w', 'ہ': 'h', 'ه': 'h', 'ۂ': 'h', 'ۃ': 't', 'ھ': 'h',
    'ی': 'y', 'ي': 'y', 'ى': 'y', 'ئ': '', 'ے': '', 'ۓ': '',
}
RO_DIGRAPHS = [('chh', 'C'), ('ch', 'C'), ('sh', 'S'), ('kh', 'K'), ('gh', 'G')]
WEAK = set('hwyn')


def urdu_skeleton(word):
    word = word.replace('کھ', 'خ').replace('گھ', 'غ').replace('چھ', 'چ')
    word = word.replace('للہ', 'لہ').replace('لله', 'له')
    return ''.join(UR_SKELETON.get(ch, '') for ch in word)


def roman_skeleton(word):
    word = word.lower()
    for a, b in RO_DIGRAPHS:
        word = word.replace(a, b)
    # A doubled consonant is one letter with a shadda in Urdu; two of the same
    # with a vowel between (Imam) are two.
    word = re.sub(r'(.)\1+', r'\1', word.replace('v', 'w'))
    return ''.join(ch for ch in word if ch not in "aeiou'")


@functools.lru_cache(maxsize=None)
def distance(a, b):
    """Edit distance of two skeletons, 0 (same) to 1. h, w, y and n come and
    go between the scripts (silent he, wao as a vowel), so they cost less."""
    if a == b:
        return 0.0
    cost = lambda c: 0.25 if c in WEAK else 1.0
    row = [0.0]
    for c in b:
        row.append(row[-1] + cost(c))
    for ca in a:
        new = [row[0] + cost(ca)]
        for j, cb in enumerate(b, 1):
            new.append(min(row[j] + cost(ca), new[-1] + cost(cb),
                           row[j - 1] + (0 if ca == cb else 1.0)))
        row = new
    return min(1.0, row[-1] / max(1.5, sum(map(cost, a if len(a) >= len(b) else b))))


def urdu_words(text):
    return URDU_WORD.findall(HONORIFIC_UR.sub(' ', text).replace('\u200c', ''))


def roman_words(text):
    text = HONORIFIC_RO.sub(' ', text)
    # -e- and -o- join words; the o stands for a written و, the e for nothing.
    text = re.sub(r"-e-|-i-|-ye-", ' ', text)
    text = re.sub(r'-o-', ' o ', text)
    return ROMAN_WORD.findall(text)


SKIP = 0.9


def align(urdu, roman):
    """Pairs [(urdu words, roman words)] covering both lists in order. A side
    is empty where a word has no partner; two words of one side can pair with
    one of the other (رہے گی / rahegi, جسکے / jis ke)."""
    n, m = len(urdu), len(roman)
    us = [urdu_skeleton(w) for w in urdu]
    rs = [roman_skeleton(w) for w in roman]
    best = {(0, 0): (0.0, None)}
    for i in range(n + 1):
        for j in range(max(0, i * m // max(n, 1) - 25), min(m, i * m // max(n, 1) + 25) + 1):
            if (i, j) not in best:
                continue
            base = best[i, j][0]
            moves = [(1, 0, SKIP), (0, 1, SKIP)]
            if i < n and j < m:
                moves.append((1, 1, distance(us[i], rs[j])))
            if i + 1 < n and j < m:
                moves.append((2, 1, distance(us[i] + us[i + 1], rs[j]) + 0.15))
            if i < n and j + 1 < m:
                moves.append((1, 2, distance(us[i], rs[j] + rs[j + 1]) + 0.15))
            for di, dj, c in moves:
                k = (i + di, j + dj)
                if k[0] <= n and k[1] <= m and (k not in best or base + c < best[k][0]):
                    best[k] = (base + c, (i, j))
    if (n, m) not in best:
        return [(urdu, roman)]
    out, at = [], (n, m)
    while at != (0, 0):
        prev = best[at][1]
        out.append((urdu[prev[0]:at[0]], roman[prev[1]:at[1]]))
        at = prev
    return out[::-1]


def load(folder, uid):
    path = os.path.join(folder, uid + '.json')
    if not os.path.exists(path):
        return None
    with open(path, encoding='utf-8') as f:
        return json.load(f)


def lines_of(doc):
    """{key: text} of a file: its segments, then its merits by paragraph."""
    out = dict(doc.get('segments', {}))
    if doc.get('merits'):
        for i, p in enumerate(doc['merits'].split('\n')):
            if p.strip():
                out[f'm{i}'] = p
    return out


def roman_uids():
    names = (os.path.basename(p)[:-5] for p in glob.glob(os.path.join(RO, '*.json')))
    return sorted((u for u in names if u != 'index'),
                  key=lambda u: (re.match(r'[A-Z]+', u)[0], int(re.search(r'\d+', u)[0])))


def dump(args):
    for spec in args.uids:
        uid, _, span = spec.partition(':')
        ur = load(UR, uid)
        if not ur or not re.fullmatch(r'(\d+(-\d+)?)?', span):
            sys.exit(f'{spec}: no Urdu file, or not <uid>:<from>-<to>')
        lines = lines_of(ur)
        if span:
            a, _, b = span.partition('-')
            a, b = int(a), int(b or a)
            lines = {k: v for k, v in lines.items() if k.isdigit() and a <= int(k) <= b}
        for k, v in lines.items():
            print(f'{k}\t{v}')


def read_draft(path):
    """(uid, {key: text}) of a draft; exits on a line it can't place."""
    name = re.match(r'([A-Z]+\d+(?:\.\d+)?)[._]', os.path.basename(path))
    if not name:
        sys.exit(f'{path}: name a draft <uid>.tsv or <uid>_<part>.tsv')
    uid = name[1]
    lines = {}
    with open(path, encoding='utf-8') as f:
        for number, line in enumerate(f, 1):
            line = line.rstrip('\n')
            if not line.strip():
                continue
            key, tab, text = line.partition('\t')
            if not tab or not text.strip() or not re.fullmatch(r'm?\d+', key):
                sys.exit(f'{path}:{number}: not "<segment>\\t<text>": {line[:60]!r}')
            if key in lines:
                sys.exit(f'{path}:{number}: segment {key} is there twice')
            lines[key] = text.strip()
    return uid, lines


def build(args):
    drafts = collections.defaultdict(dict)
    for path in args.files:
        uid, lines = read_draft(path)
        drafts[uid].update(lines)
    for uid, new in drafts.items():
        ur = load(UR, uid)
        ro = load(RO, uid) or {}
        if not ur:
            sys.exit(f'{uid}: no Urdu file')
        lines = {**lines_of(ro), **new}
        unknown = set(new) - set(lines_of(ur))
        if unknown:
            sys.exit(f'{uid}: not in the Urdu: {sorted(unknown)}')
        doc = {}
        if any(k.startswith('m') for k in lines):
            paragraphs = ur['merits'].split('\n')
            doc['merits'] = '\n'.join(lines.get(f'm{i}', '') if p.strip() else p
                                      for i, p in enumerate(paragraphs))
        doc['segments'] = {k: lines[k] for k in ur['segments'] if lines.get(k)}
        with open(os.path.join(RO, uid + '.json'), 'w', encoding='utf-8') as f:
            json.dump(doc, f, ensure_ascii=False, indent=2)
            f.write('\n')
        print(f"{uid}: {len(doc['segments'])}/{len(ur['segments'])} segments")


def check(args):
    errors = looks = 0
    for name in args.uids or roman_uids():
        if name.endswith('.tsv'):
            uid, b = read_draft(name)
            ur = load(UR, uid)
        else:
            uid, ur, ro = name, load(UR, name), load(RO, name)
            b = ro and lines_of(ro)
            if ur and ro and ur.get('merits') and not ro.get('merits'):
                print(f'look {uid} has no merits note; the Urdu has one')
                looks += 1
        if not ur or not b:
            print(f'ERROR {uid}: no {"ur" if not ur else "ur_Latn"} file')
            errors += 1
            continue
        a = lines_of(ur)
        for k in b:
            if k not in a:
                print(f'ERROR {uid}:{k} is not in the Urdu')
                errors += 1
        if name.endswith('.tsv'):
            # A part of the entry: from its first segment to its last.
            at = [i for i, k in enumerate(a) if k in b]
            a = dict(list(a.items())[at[0]:at[-1] + 1]) if at else {}
        for k in a:
            if k not in b:
                if not (k.startswith('m') and not any(x.startswith('m') for x in b)):
                    print(f'ERROR {uid}:{k} missing')
                    errors += 1
                continue
            odd = {c for c in b[k] if not ALLOWED.match(c)}
            if odd:
                print(f'ERROR {uid}:{k} letters {sorted(odd)}')
                errors += 1
            if re.findall(r'\d+', a[k]) != re.findall(r'\d+', b[k]):
                print(f'look {uid}:{k} numbers differ')
                looks += 1
            count_ur = sum(w in NEGATION_UR for w in urdu_words(a[k]))
            count_ro = sum(w.lower() in NEGATION_RO for w in roman_words(b[k]))
            if count_ur != count_ro:
                print(f'look {uid}:{k} "not" x{count_ur} in the Urdu, x{count_ro} in the Roman')
                looks += 1
            if b[k][0].islower():
                print(f'look {uid}:{k} starts with a small letter')
                looks += 1
            bad = [(u, r) for u, r in align(urdu_words(a[k]), roman_words(b[k]))
                   if not ((not r and urdu_skeleton(''.join(u)) in ('', 'w'))
                           or (u and r and distance(urdu_skeleton(''.join(u)),
                                                    roman_skeleton(''.join(r))) < 0.45))]
            if bad:
                looks += 1
                if not args.quiet:
                    print(f'look {uid}:{k} ' + '; '.join(
                        f"{' '.join(u) or '-'} / {' '.join(r) or '-'}" for u, r in bad))
    print(f'{errors} errors, {looks} lines to look at')
    return 1 if errors else 0


def words(args):
    seen = collections.defaultdict(lambda: collections.defaultdict(list))
    for uid in roman_uids():
        a, b = lines_of(load(UR, uid)), lines_of(load(RO, uid))
        for k in a:
            if k not in b:
                continue
            for u, r in align(urdu_words(a[k]), roman_words(b[k])):
                if u and r and distance(urdu_skeleton(''.join(u)), roman_skeleton(''.join(r))) < 0.45:
                    seen[' '.join(u)][' '.join(r).lower()].append(f'{uid}:{k}')
    order = sorted(seen.items(), key=lambda kv: -sum(map(len, kv[1].values())))
    for u, forms in order:
        ranked = sorted(forms.items(), key=lambda kv: -len(kv[1]))
        total = sum(len(v) for v in forms.values())
        if total < args.min:
            continue
        if args.lexicon:
            print(u + '\t' + ' | '.join(f for f, v in ranked if len(v) >= max(1, total // 50)))
        elif len(ranked) > 1:
            print(f'{u}\t' + '  '.join(
                f'{f} x{len(v)}' + ('' if i == 0 else f" ({', '.join(v[:4])})")
                for i, (f, v) in enumerate(ranked)))


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = parser.add_subparsers(dest='command', required=True)
    p = sub.add_parser('dump')
    p.add_argument('uids', nargs='+')
    p = sub.add_parser('build')
    p.add_argument('files', nargs='+')
    p = sub.add_parser('check')
    p.add_argument('uids', nargs='*')
    p.add_argument('--quiet', action='store_true')
    p = sub.add_parser('words')
    p.add_argument('--lexicon', action='store_true')
    p.add_argument('--min', type=int, default=1)
    args = parser.parse_args()
    sys.exit({'dump': dump, 'build': build, 'check': check, 'words': words}[args.command](args) or 0)


if __name__ == '__main__':
    main()
