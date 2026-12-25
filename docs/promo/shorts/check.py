"""Checks shorts.json: python3 check.py [name]. make.js runs it before every build.

No photo may be in two Shorts, and each must be in the README's list with its
licence (the page itself refuses one that would be enlarged). Each Arabic line must be the app's own text, vowel marks included; each word
needs a start time, in order. Prints the app's English and its other
translations beside the Short's plain English, to compare by eye.
"""
import json
import pathlib
import re
import sys
import unicodedata

HERE = pathlib.Path(__file__).resolve().parent
ASSETS = HERE.parents[2] / "assets"
nfc = lambda s: unicodedata.normalize("NFC", s)
ARABIC = re.compile("[\u0600-\u06ff]")

shorts = json.loads((HERE / "shorts.json").read_text(encoding="utf-8"))
bad = 0
used = {}
for n, c in shorts.items():
    for f in {p["file"] for p in c["photos"]}:
        used.setdefault(f, []).append(n)
readme = (HERE / "README.md").read_text(encoding="utf-8")
for name in sys.argv[1:] or shorts:
    c = shorts[name]
    raw = json.dumps(json.loads((ASSETS / "zikr" / c["uid"]).read_text(encoding="utf-8")), ensure_ascii=False)
    app = nfc(raw).replace("\\n", "\n").split("\n")
    last = 0
    for f in dict.fromkeys(p["file"] for p in c["photos"]):
        if len(used[f]) > 1:
            print(f"  PHOTO USED TWICE: {f} is in {', '.join(used[f])}"); bad += 1
        if f"`{f.split('/')[-1]}`" not in readme:
            print("  PHOTO NOT IN THE README's list:", f); bad += 1
    print(f"== {name} ({c['uid']})")
    for l in c["lines"]:
        at = [i for i, a in enumerate(app) if nfc(l["ar"]) in a]
        if not at:
            print("  NOT THE APP'S TEXT:", l["ar"]); bad += 1
        else:
            app_en = next((a for a in app[at[0] + 2:at[0] + 3]), "")
            print(f"  {l['ar']}\n    app:   {app_en.strip()}\n    short: {' '.join(p for p, _ in l['en'])}")
        if len(l["words"]) != len(l["ar"].split()):
            print("  WORD TIMES do not match the words:", l["ar"]); bad += 1
        if l["words"] != sorted(l["words"]) or l["words"][0] < last:
            print("  WORD TIMES out of order:", l["ar"]); bad += 1
        order = [w for _, w in l["en"]]
        if order != sorted(order) or order[-1] >= len(l["words"]):
            print("  ENGLISH phrases out of step with the Arabic:", l["ar"]); bad += 1
        last = l["words"][-1]
    if c["lines"][0]["words"][0] < c["audioFrom"]:
        print("  The audio starts after the first word"); bad += 1
sys.exit(1 if bad else 0)
