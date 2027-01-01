#!/usr/bin/env python3
"""How the reader's controls, favorites and search are used, from GA4.

Read-only. Needs scripts/serviceAccountKey.json (not in git) and the openssl
command; nothing to install. What each event means is in docs/analytics.md.

Usage: python3 -I scripts/usage_report.py [--days 30] [--end 2027-01-25]
           [--versions 5.0.0,5.0.1] [--infer] [--key PATH]

--end defaults to yesterday: GA4 is still adding to today. Android and iOS
only, as CI and link checkers are among the web's users.

--key is the service account key, for a worktree, which has no copy of it.

--infer works out which zikr the counter and auto-scroll were opened on for
releases that don't report it (before 2027-01): the zikr opened last, up to
30 minutes before, on the same phone model, app version and country. Only
totals are printed. It tests itself on shares and bookmarks, which do say.
"""

import argparse
import base64
import bisect
import collections
import concurrent.futures
import datetime as dt
import json
import re
import subprocess
import sys
import tempfile
import time
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PROPERTY = "150802150"
SCOPE = "https://www.googleapis.com/auth/analytics.readonly"
API = "https://analyticsdata.googleapis.com/v1beta/properties"
UNSET = ("", "(not set)")

CONTROLS = [
    ("zikr_audio_opened", "Listen"),
    ("zikr_counter_shown", "Tasbeeh shown"),
    ("zikr_counter_used", "Tasbeeh counted on"),
    ("zikr_text_opened", "Text sheet"),
    ("zikr_auto_scroll_started", "Auto-scroll"),
    ("zikr_slideshow_started", "Slideshow"),
    ("zikr_shared", "Share"),
    ("zikr_bookmark_saved", "Bookmark"),
    ("zikr_reminder_entry_point_opened", "Reminder bell"),
    ("zikr_reminder_added", "Reminder saved"),
    ("favorite_added", "Favorite added"),
]


def access_token(key_file):
    key = json.loads(key_file.read_text())

    def b64(raw):
        return base64.urlsafe_b64encode(raw).rstrip(b"=")

    now = int(time.time())
    claims = {
        "iss": key["client_email"],
        "scope": SCOPE,
        "aud": "https://oauth2.googleapis.com/token",
        "iat": now,
        "exp": now + 3600,
    }
    header = {"alg": "RS256", "typ": "JWT"}
    message = b".".join(b64(json.dumps(p).encode()) for p in (header, claims))
    # The message goes in a file so that the key never has to.
    with tempfile.NamedTemporaryFile() as unsigned:
        unsigned.write(message)
        unsigned.flush()
        signature = subprocess.run(
            ["openssl", "dgst", "-sha256", "-sign", "/dev/stdin", unsigned.name],
            input=key["private_key"].encode(), capture_output=True, check=True,
        ).stdout
    body = urllib.parse.urlencode({
        "grant_type": "urn:ietf:params:oauth:grant-type:jwt-bearer",
        "assertion": (message + b"." + b64(signature)).decode(),
    }).encode()
    with urllib.request.urlopen("https://oauth2.googleapis.com/token", body) as r:
        return json.load(r)["access_token"]


class Ga4:
    def __init__(self, key_file, start, end, versions):
        self.start, self.end, self.versions = start, end, versions
        self.headers = {
            "Authorization": "Bearer " + access_token(key_file),
            "Content-Type": "application/json",
        }
        self.known = self._dimensions()

    def _get(self, url, body=None):
        request = urllib.request.Request(
            url, json.dumps(body).encode() if body else None, self.headers)
        try:
            with urllib.request.urlopen(request) as response:
                return json.load(response)
        except urllib.error.HTTPError as error:
            sys.exit(f"GA4 refused the request: {error.read().decode()[:600]}")

    def _dimensions(self):
        listed = self._get(f"{API}/{PROPERTY}/metadata")["dimensions"]
        return {d["apiName"] for d in listed}

    def has(self, name):
        """Whether a custom dimension is registered (docs/analytics.md)."""
        return name in self.known

    def rows(self, dimensions, metrics=("totalUsers", "eventCount"), **where):
        """Rows as [dimension..., number...], the biggest first."""
        where = {"platform": ["Android", "iOS"], **where}
        if self.versions:
            where["appVersion"] = self.versions
        filters = [
            {"filter": {
                "fieldName": name.replace("__", ":"),
                "inListFilter": {
                    "values": [value] if isinstance(value, str) else value},
            }}
            for name, value in where.items()
        ]
        rows, page = [], 100000
        while True:
            report = self._get(f"{API}/{PROPERTY}:runReport", {
                "dateRanges": [
                    {"startDate": str(self.start), "endDate": str(self.end)}],
                "dimensions": [{"name": name} for name in dimensions],
                "metrics": [{"name": name} for name in metrics],
                "dimensionFilter": {"andGroup": {"expressions": filters}},
                "orderBys": [
                    {"metric": {"metricName": metrics[0]}, "desc": True}],
                "limit": page,
                "offset": len(rows),
            })
            found = report.get("rows", [])
            rows += [
                [v["value"] for v in row.get("dimensionValues", [])]
                + [int(v["value"]) for v in row["metricValues"]]
                for row in found
            ]
            if not found or len(rows) >= report.get("rowCount", 0):
                return rows

    def feature(self, name, dimensions, **where):
        return self.rows(dimensions, eventName="feature_use",
                         customEvent__feature=name, **where)


# --- What kind of zikr ------------------------------------------------------

WORDS = {
    "three": 3, "four": 4, "five": 5, "six": 6, "seven": 7, "eight": 8,
    "nine": 9, "ten": 10, "eleven": 11, "twelve": 12, "fourteen": 14,
    "fifteen": 15, "twenty": 20, "thirty": 30, "forty": 40, "fifty": 50,
    "sixty": 60, "seventy": 70, "hundred": 100, "thousand": 1000,
}
TIMES = re.compile(
    r"\b(\d+|%s)[\s-]*(hundred|thousand)?\s*times\b" % "|".join(WORDS), re.I)
ARABIC_WORD = re.compile(r"[\u0621-\u064a]\S*")
_kinds = {}


def kind(uid):
    """Surahs by length; any other zikr by the repeats its English asks for."""
    if uid not in _kinds:
        _kinds[uid] = _kind(uid)
    return _kinds[uid]


def _kind(uid):
    if uid.upper().startswith("JUZ"):
        return "Quran: juz"
    try:
        entry = json.loads((ROOT / "assets/zikr" / uid).read_text("utf-8"))
    except (OSError, ValueError):
        return "not in the app now"
    parts = [entry.get("data") or ""] + (entry.get("tabs") or [])
    text = "\n".join(str(part) for part in parts)
    if re.fullmatch(r"A\d+", uid) and 5 <= int(uid[1:]) <= 118:
        words = len(ARABIC_WORD.findall(text))
        if words <= 60:
            return "Quran: up to 60 words"
        return f"Quran: {'61-400' if words <= 400 else 'over 400'} words"
    most = max((
        (int(n) if n.isdigit() else WORDS[n.lower()])
        * (WORDS[unit.lower()] if unit else 1)
        for n, unit in TIMES.findall(text)
    ), default=0)
    if most >= 10:
        return "Zikr: 10 or more repeats"
    return "Zikr: 3-9 repeats" if most >= 3 else "Zikr: no repeats"


def canonical(uid):
    return uid.split("|")[-1].strip()


def title(uid):
    found = TITLES.get(uid)
    if isinstance(found, dict):
        found = found.get("title")
    return f"{uid} {found or ''}".strip()[:44]


TITLES = json.loads((ROOT / "assets/zikr.json").read_text("utf-8"))


# --- Printing ---------------------------------------------------------------

def heading(text):
    print(f"\n{text}\n{'-' * len(text)}")


def table(rows, empty="Nothing yet."):
    if not rows:
        print(empty)
        return
    rows = [[f"{c:,}" if isinstance(c, int) else str(c) for c in r] for r in rows]
    widths = [max(len(row[i]) for row in rows) for i in range(len(rows[0]))]
    for row in rows:
        cells = [row[0].ljust(widths[0])]
        cells += [cell.rjust(width) for cell, width in zip(row[1:], widths[1:])]
        print("  " + "  ".join(cells))


def percent(part, whole):
    return f"{100 * part / whole:.1f}%" if whole else "-"


def by_kind(name, opens, views):
    """[opens] of one control by zikr uid, against all [views]."""
    used, seen = collections.Counter(), collections.Counter()
    for uid, count in opens.items():
        used[kind(uid)] += count
    for uid, count in views.items():
        seen[kind(uid)] += count
    total = sum(used.values())
    print(f"{name}: {total:,} uses with the zikr known")
    table([["", "uses", "share", "per 1,000 opens"]] + [
        [group, count, percent(count, total),
         f"{1000 * count / seen[group]:.1f}" if seen[group] else "-"]
        for group, count in used.most_common()
    ] if total else [])
    if total:
        print("  Most: " + "; ".join(
            f"{title(uid)} ({n})" for uid, n in opens.most_common(8)))


# --- Working out the zikr for older releases ---------------------------------

PHONE = ["mobileDeviceModel", "appVersion", "country"]
WINDOW = 30


def minute(stamp):
    return dt.datetime.strptime(stamp, "%Y%m%d%H%M").timestamp() / 60


class LastOpened:
    def __init__(self, views):
        self.by_phone = collections.defaultdict(list)
        for stamp, *phone, uid, _ in views:
            if len(stamp) == 12:
                self.by_phone[tuple(phone)].append((minute(stamp), canonical(uid)))
        for opened in self.by_phone.values():
            opened.sort()

    def at(self, stamp, phone):
        """The zikr open then, or None if none or more than one could be."""
        if len(stamp) != 12:
            return None
        opened = self.by_phone.get(tuple(phone), [])
        now = minute(stamp)
        i = bisect.bisect_right(opened, (now, "\U0010ffff"))
        if i == 0 or now - opened[i - 1][0] > WINDOW:
            return None
        last, uids = opened[i - 1][0], set()
        while i and opened[i - 1][0] == last:
            i -= 1
            uids.add(opened[i][1])
        return uids.pop() if len(uids) == 1 else None


def infer(ga, pool, views_by_uid):
    heading("Worked out from the zikr opened last (--infer)")
    uid, count = "customEvent:zikr_uid", ("eventCount",)
    jobs = {
        "views": pool.submit(ga.rows, ["dateHourMinute", *PHONE, uid], count,
                             eventName="zikr_view"),
    }
    for name, dims in [
        ("zikr_shared", [uid]), ("zikr_bookmark_saved", [uid]),
        ("zikr_counter_shown", []), ("zikr_auto_scroll_started", []),
    ]:
        jobs[name] = pool.submit(
            ga.rows, ["dateHourMinute", *PHONE, *dims], count,
            eventName="feature_use", customEvent__feature=name)
    last = LastOpened(jobs["views"].result())
    right = known = 0
    for name in ("zikr_shared", "zikr_bookmark_saved"):
        for stamp, *phone, said, _ in jobs[name].result():
            guess = last.at(stamp, phone)
            if guess and said not in UNSET:
                known += 1
                right += guess == canonical(said)
    print(f"Right for {percent(right, known)} of {known:,} shares and bookmarks.")
    for name, label in [("zikr_counter_shown", "Tasbeeh"),
                        ("zikr_auto_scroll_started", "Auto-scroll")]:
        # One minute on one phone model is one use, however often it was
        # switched on and off.
        opens, phones, missed = collections.Counter(), collections.defaultdict(set), 0
        for stamp, *phone, _ in jobs[name].result():
            guess = last.at(stamp, phone)
            if guess:
                opens[guess] += 1
                phones[guess].add(tuple(phone))
            else:
                missed += 1
        print()
        by_kind(label, opens, views_by_uid)
        print(f"  Could not be placed: {missed:,}. Phone models behind the "
              "most used: " + "; ".join(
                  f"{u} {len(phones[u])}" for u, _ in opens.most_common(8)))


# --- The report -------------------------------------------------------------

def main():
    parser = argparse.ArgumentParser(
        description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--days", type=int, default=30)
    parser.add_argument("--end", type=dt.date.fromisoformat,
                        default=dt.date.today() - dt.timedelta(days=1))
    parser.add_argument("--versions", help="comma-separated, all by default")
    parser.add_argument("--infer", action="store_true")
    parser.add_argument("--key", type=Path,
                        default=ROOT / "scripts/serviceAccountKey.json")
    args = parser.parse_args()
    if args.days < 1:
        parser.error("--days must be at least 1")
    if not args.key.is_file():
        parser.error(f"no service account key at {args.key}; pass --key")

    start = args.end - dt.timedelta(days=args.days - 1)
    versions = [v.strip() for v in args.versions.split(",")] if args.versions else None
    ga = Ga4(args.key, start, args.end, versions)
    uid, source = "customEvent:zikr_uid", "customEvent:source"
    print(f"{start} to {args.end}, Android and iOS, "
          f"{'versions ' + args.versions if versions else 'all versions'}")

    with concurrent.futures.ThreadPoolExecutor(6) as pool:
        ask = pool.submit
        jobs = {
            "versions": ask(ga.rows, ["appVersion"], ("activeUsers",)),
            "readers": ask(ga.rows, [], eventName="zikr_view"),
            "views": ask(ga.rows, [uid], ("eventCount",), eventName="zikr_view"),
            "sources": ask(ga.rows, [source], eventName="zikr_view"),
            "reporting": ask(ga.feature, "zikr_text_opened", ["appVersion"]),
            "features": ask(ga.rows, ["customEvent:feature"],
                            eventName="feature_use"),
            "counter": ask(ga.feature, "zikr_counter_shown", [uid]),
            "scroll": ask(ga.feature, "zikr_auto_scroll_started", [uid]),
            "scroll_from": ask(ga.feature, "zikr_auto_scroll_started", [source]),
            "hearts": ask(ga.feature, "favorite_added", [source]),
            "results": ask(ga.rows, ["customEvent:result_count"],
                           eventName="search"),
            "nothing": ask(ga.rows, ["searchTerm"], eventName="search",
                           customEvent__result_count="0"),
        }
        if ga.has("customEvent:counted"):
            jobs["counted"] = ask(ga.feature, "zikr_counter_used",
                                  ["customEvent:counted"])
        if ga.has("customUser:favorites_count"):
            jobs["kept"] = ask(ga.rows, ["customUser:favorites_count"],
                               ("activeUsers",))
            jobs["kept_tab"] = ask(ga.feature, "home_menu_favorites",
                                   ["customUser:favorites_count"])
        got = {name: job.result() for name, job in jobs.items()}

        def said(rows):
            return [row for row in rows if row[0] not in UNSET]

        def per_uid(rows):
            uses = collections.Counter()
            for row in said(rows):
                uses[canonical(row[0])] += row[-1]
            return uses

        views = per_uid(got["views"])
        readers, opens = got["readers"][0] if got["readers"] else (0, 0)

        heading("App versions")
        table([["", "people"]] + got["versions"][:6])

        if not versions:
            newer = sorted({row[0] for row in said(got["reporting"])})
            print("\nThe text sheet, counting on the tasbeeh, and which zikr the "
                  "tasbeeh and\nauto-scroll were for are only sent by: "
                  + (", ".join(newer) or "no release yet") + ".")
            if newer:
                print("Older ones are among the readers below and make these look "
                      "less used.\nTo leave them out: --versions " + ",".join(newer))

        heading("Reader controls")
        print(f"{readers:,} people opened {opens:,} zikrs and surahs.")
        used = {row[0]: row[1:] for row in got["features"]}
        table([["", "people", "of readers", "uses"]] + [
            [label, used[name][0], percent(used[name][0], readers), used[name][1]]
            for name, label in CONTROLS if name in used
        ])

        heading("Which zikrs the tasbeeh and auto-scroll are for")
        by_kind("Tasbeeh", per_uid(got["counter"]), views)
        print()
        by_kind("Auto-scroll", per_uid(got["scroll"]), views)

        heading("How far the tasbeeh is counted")
        if "counted" in got:
            table([["taps", "people", "uses"]] + said(got["counted"])
                  if said(got["counted"]) else [])
        else:
            print("Register the event dimension `counted` in GA4 first.")

        heading("Where auto-scroll is started")
        found = said(got["scroll_from"])
        table([["", "people", "uses"]] + found if found else [])

        heading("Where favorites are added")
        found = said(got["hearts"])
        table([["", "people", "uses"]] + found if found else [])

        heading("How many favorites people have")
        if "kept" in got:
            tab = {row[0]: row[1] for row in got["kept_tab"]}
            found = said(got["kept"])
            table([["", "people", "opened the tab"]] + [
                [*row, tab.get(row[0], 0)] for row in found] if found else [])
        else:
            print("Register the user dimension `favorites_count` in GA4 first.")

        heading("Where zikrs are opened from")
        table([["", "people", "opens"]] + said(got["sources"])[:12])

        heading("Search")
        found = said(got["results"])
        table([["results", "people", "searches"]] + found if found else [])
        terms = said(got["nothing"])
        print("Found nothing, by people: " + (
            "; ".join(f"{term} ({n})" for term, n, _ in terms[:30]) or "none yet"))

        if args.infer:
            infer(ga, pool, views)


if __name__ == "__main__":
    main()
