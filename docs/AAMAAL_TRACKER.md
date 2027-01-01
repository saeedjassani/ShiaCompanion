# Aamaal Tracker

Checklists of the recommended acts of special nights and days (the Nights of
Qadr, 15 Shaban, Mab'ath, Arafah, Ghadir) and of the months that have daily
ones (Rajab, Shaban, Ramazan, the first ten days of Dhul Hijjah). How it looks
and behaves is in `docs/DESIGN_SPEC.md`, "Aamaal Tracker"; this page is about
the content, which is religious and must not be edited casually.

## Rules for the content

1. **Every act quotes the app.** `from` in `assets/aamaal_tracker.json` names
   the zikr, tab and exact line an act comes from, or, where only the entry's
   date says so, its `day` pattern. `test/aamaal_tracker_test.dart` fails when a
   quoted line is no longer there, so changing a zikr's text means looking at
   its acts again.
2. **Every act was then checked against Mafatih al-Jinan** (or Iqbal al-A'mal),
   by someone other than who extracted it, on pages actually opened. An act in
   doubt is left out: a missing act is fine, a wrong one is not.
3. **Not listed:** what is obligatory (the daily prayers, Ramazan's fasts, zakat
   al-fitr), fasts on either Eid, what can only be done at a shrine, and acts
   of every month or of an ordinary day.
4. **Ashura** is a day of mourning and has no fast: the texts say to go without
   food and drink until after Asr, *without* the intention of fasting.
5. Disputed or sensitive days have neutral names (the date).

## The file

`assets/aamaal_tracker.json` has `occasions` (one night or one day each, never
both: a night is `N09-19`, the evening before the 19th) and `periods`. An act:

- `id`: stored with the reader's ticks and synced. **Never rename or reuse one**,
  nor a plan's `id`.
- `kind`: `ghusl`, `fast`, `vigil`, `prayer` (`n` rakaat), `read` and `surah`
  (`uid`), `dhikr` (`ar`), `istighfar`, `salawat`, `sadaqah` or `custom`
  (`label`). `n` is how many times; the source line must state it.
- `insteadOf`: the `id` of an act of the same plan this one stands in for when
  that cannot be done. Only where the source says so. Put it right after it.
- `ar`: the words, a line to each line in the zikr. Shown on the counter, which
  any act with an `n` (but a prayer) opens.
- `main`: one of the few shown first. The rest wait under "more".
- `label`: a custom act's name; under any other kind, a second line that tells
  two alike apart ("Half an hour before Zuhr").
- `open`: the zikr, and the tab as the reader counts them, that explains it.
- `auto`: finishing `uid` in the reader ticks it. Only where reading is the
  whole act: never a prayer or a page of instructions.
- In periods, `every`: `day`, `night`, `month` (once, any time), `evening` (the
  day's, but still listed in the night after it) or `prayer` (after each
  obligatory prayer: counted out of five, or of those the month's first night
  and last day have; no `n`, and the source line must say so;
  the count is stored as `<id>-prayers`, which 4.5.0 ignores). `when` limits an
  act to some days. A night's `when` is the day it leads into.

Names, notes and labels are translated in `assets/aamaal_tracker_i18n/<code>.json`
by `name.<plan id>`, `note.<plan id>` and `label.<English label>`; everything else
an act shows comes from the zikr titles and the ARB files. A change to one needs
the other five languages, checked by an independent agent as strings are.

`python3 scripts/check_aamaal_tracker.py assets/aamaal_tracker.json` checks an
edit.

## Where the content was checked (2026-12-25)

Mainly the Urdu Mafatih al-Jinan with its Arabic, `https://mafatih.duas.co/<page>`:

| Dates | Pages |
|---|---|
| Muharram, Safar | `muharram-day3`, `shabe-ashoor`, `ashoor-amaal`, `ziarat-ashoor-end`, `safar-day3`, `safar-day20`; the Arabic text at forums.alkafeel.net/node/1044239 |
| Rabi al-Awwal to Jumada al-Akhirah | `rabi-awal-1to14`, `rabi-awal-17`, `rabi-sani`, `jamadi-awal`, `jamadi-sani-day3`, `jamadi-sani-day20` |
| Rajab | `rajab-merits`, `rajab-daily-duas`, `rajab-regular-dua`, `rajab-common2`, `raghaib`, `umm-daud`, `rajab-night1`, `-day1`, `-night13`, `-day13`, `-night15`, `-day15`, `-night27`, `-day27`, `-day-last` |
| Shaban | `shaban-common`, `shaban-roza`, `shaban-night1`, `-day1`, `-day3`, `-night13`, `-night15`, `-day15`, `-end` |
| Ramazan | `ramadan-common`, `ramadan-nights-common1` to `3`, `dua-sahar-mafza`, `ramadan-days-common1` to `3`, `shabe-qadr`, `ramadan-night19`, `-night21`, `-night23`, `-night27`, `-night-last`, `-day-last` |
| Shawwal | `shawal-night1`, `shawal-day1`, `ziarat-eids` |
| Dhul Qa'dah, Dhul Hijjah | `zeeqad-common`, `zeeqad-day23`, `zeeqad-day25`, `zilhajj-first10`, `zilhajj-day1` to `-day25`, `amaal-roz-arafa`, `zilhajj-day-last` |

Only two acts rest on the app's own choice of text, on days Mafatih says to
visit that Imam without naming one: G54 on 3 Shaban and G72 on 15 Shaban.

Left out on purpose, so nobody adds them back without a source: a fast on 15
Shaban and a ziyarat of Imam Ali on 13 Rajab (Mafatih gives neither for the
day), 28 Safar and 7 Dhul Hijjah (days of mourning for which it gives no act),
F63 on the night of Eid al-Adha and I97 in Ramazan (no source found), and
Ziyarat Rajabiyah (for someone at a shrine).
