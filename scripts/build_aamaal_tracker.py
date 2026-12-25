"""Builds assets/aamaal_tracker.json from the checked month files.

    python3 -I scripts/build_aamaal_tracker.py DIR

DIR holds the reviewed files (a.json ... d.json), each with `occasions` and
`periods` as described in docs/AAMAAL_TRACKER.md. This puts them in calendar
order, adds Ramazan's short dua of each day (Z2 to Z31), turns `open.tab` from a
position in the asset (0 = `data`) into one among the tabs the reader shows,
and checks every act against the zikr it quotes.
"""
import json
import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))
from check_aamaal_tracker import check  # noqa: E402

ORDER = ["id", "kind", "insteadOf", "main", "auto", "uid", "n", "ar", "label", "open",
         "every", "weekdays", "when", "from"]


def zikr(uid):
    return json.loads((ROOT / "assets/zikr" / uid).read_text())


def key(plan):
    first = plan["when"][0]
    month, day = first.lstrip("N").split("-")[:2]
    # The first Thursday and Friday fall in the first week.
    return month, 3 if day == "*" else int(day), not first.startswith("N")


def main(folder):
    out = {"occasions": [], "periods": []}
    for path in sorted(pathlib.Path(folder).glob("?.json")):
        part = json.loads(path.read_text())
        for group in out:
            out[group] += part.get(group, [])

    index = json.loads((ROOT / "assets/zikr.json").read_text())
    ramazan = next(p for p in out["periods"] if p["id"] == "ramazan")
    for day in range(1, 31):
        uid, pattern = f"Z{day + 1}", f"09-{day:02}"
        assert index[uid]["day"] == pattern, uid
        ramazan["acts"].insert(day - 1, {
            "id": f"short-dua-{day}", "kind": "custom", "main": True,
            "label": "Today's short dua", "open": {"uid": uid},
            "every": "day", "when": [pattern],
            "from": {"uid": uid, "day": pattern}})

    # "19th Night of Ramazan (Laylat al-Qadr)": the brackets are a line of
    # their own on screen.
    for plan in out["occasions"]:
        name, _, note = plan["name"].partition(" (")
        if note:
            plan["name"], plan["note"] = name, note.removesuffix(")")
    for group in out:
        out[group] = [{k: plan[k] for k in ("id", "when", "name", "note", "acts")
                       if k in plan} for plan in out[group]]

    errors = check(out)
    if errors:
        sys.exit("\n".join(errors))

    for group in out:
        out[group].sort(key=key)
        for plan in out[group]:
            for i, act in enumerate(plan["acts"]):
                where = act.get("open")
                if where and "tab" in where:
                    entry = zikr(where["uid"])
                    if not entry.get("tabs"):
                        del where["tab"]
                    elif not entry.get("data"):
                        where["tab"] -= 1
                plan["acts"][i] = {k: act[k] for k in ORDER if act.get(k)}
    path = ROOT / "assets/aamaal_tracker.json"
    path.write_text(json.dumps(out, ensure_ascii=False, indent=1) + "\n")
    print(len(out["occasions"]), "occasions,", len(out["periods"]), "periods,",
          sum(len(p["acts"]) for g in out.values() for p in g), "acts")


if __name__ == "__main__":
    main(sys.argv[1])
