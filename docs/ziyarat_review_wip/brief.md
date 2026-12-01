# Brief: work through a slice of the Ziyarat Guide review list

Repo: /home/user/ShiaCompanion (Flutter app; a Shia prayer/zikr companion).
Read first: `CLAUDE.md`, `docs/ZIYARAT_GUIDE.md` (especially "Status and
resume here"), the top of `docs/ZIYARAT_GUIDE_REVIEW.md`, and for any
translation work `docs/TRANSLATIONS.md`. Zikr structure rules:
`docs/ZIKR_STRUCTURE.md`. Source tools: `scripts/zikr_arabic/duas_org.py`,
`scripts/zikr_arabic/translit.py`, `scripts/zikr_i18n/web_source.py duasco`,
`scripts/zikr_arabic/source_check.py`.

## The owner's decision (applies to every item)

The owner chose: **close the source-backed ones**. For each `- [ ]` item in
your slice:

- Re-check the choice it describes against sources (mafatih.duas.co - the
  Urdu Mafatih, reachable; duas.org; al-islam.org; the Arabic Mafatih;
  shrine sites; wikishia; OpenITI texts where the docs mention them).
- If the sources back what the app has now -> **CLOSED**, with a one-line
  reason naming the source.
- If a fix is clear (a typo, a slip, a reading the sources agree on, a
  missing link, a mismatch between two places that should agree) -> make
  the fix in the repo and mark **FIXED**, one line saying what changed.
- Only a genuine owner decision (taste, policy, adding new content,
  sources truly disagreeing with no way to settle it, something needing the
  owner's device or a printed book) stays **OPEN**, rewritten as a short
  question **with your recommendation** ("Recommend: ...").
- The device-check item and anything only a human with the app/book can do
  stays OPEN.

Be conservative with religious text: never invent Arabic; change Arabic
only where a source shows it; keep English faithful to the Arabic.

## Rules for editing (several agents work in this same checkout at once)

- Edit only the files your items concern (`assets/zikr/<uid>`,
  `assets/zikr.json`, `assets/ziyarat_guide.json`,
  `assets/ziyarat_guide_i18n/*.json`, `assets/zikr_i18n/<code>/...`).
  Use small, exact Edit replacements; never rewrite a whole shared file
  with a script (other agents are editing other parts of
  `assets/ziyarat_guide.json` and the i18n files at the same time).
- **Do NOT edit `docs/ZIYARAT_GUIDE_REVIEW.md` or `docs/ZIYARAT_GUIDE.md`.**
  The coordinator rewrites them from your report.
- **Do NOT run** `zikr_i18n.py rebase`, `source_check.py . baseline`,
  `git commit`, `git push`, `git checkout`/`stash`/`reset`, or the full
  test suite. The coordinator does those once at the end. You may run
  `python3 -I scripts/zikr_arabic/source_check.py . <uids>`,
  `python3 -I scripts/ziyarat_maps/guide_keys.py check <code>` and
  `flutter test test/ziyarat_guide_test.dart`.
- If you change a zikr's segment structure (add/remove/split a line) note
  the uid in your report - the coordinator runs the rebase.
- If you add or change any **translated** string (ur/fa/ar/gu/fr), list
  each one (file, key or uid+segment, old -> new) in your report: the
  coordinator has an independent reviewer read them.
- New English strings in a guide key need all four languages
  (`guide_keys.py check`); if you cannot write them well, don't add the key
  - leave the item OPEN.

## Report (write as you go)

Append each item's verdict to your report file (given in your prompt) as
soon as you decide it, so nothing is lost if you are cut off:

```
### <section heading>
- CLOSED | <item's bold title> | <one-line reason + source>
- FIXED  | <item's bold title> | <what changed, which file>
- OPEN   | <item's bold title> | <short question>. Recommend: <...>
```

For OPEN items keep the substance the owner needs (the readings in Arabic,
the uid/tab/segment), but shorter than now. Finish with a "Files changed",
"Structure changed (rebase needed)" and "Translated strings changed" list.
Your final message back: counts (closed/fixed/open) and those three lists -
not the whole report.
