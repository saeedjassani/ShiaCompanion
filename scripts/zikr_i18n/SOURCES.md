# Where the zikr translations come from

Every translated line should come from a **published** translation where
one exists. Since 2026-11-27 zikrs without one are machine translated: see
"Machine translation" at the end. These sources have been used, and these
tried and turned down. Not bundled into the app.

## Urdu

### duas.org decks (2026-10)

duas.org's PowerPoint decks put one Arabic phrase on each slide, with its
English, its Urdu (the Mafatih-style Urdu translation) and its Hindi. Each
zikr below was drafted with `deck_source.py`. Then every segment was checked
by hand against our Arabic, because the decks' Urdu often runs half a line
ahead of or behind its slide. Typos and words the deck left out were
fixed, and Urdu was divided by meaning wherever a deck line covers several
of our segments.

| uid | Zikr | Deck |
| --- | --- | --- |
| E31 | Dua Kumayl | https://www.duas.org/ppt/Dua_al_Kumayl_Eng_Urdu_Hindi.pptx |
| G4 | Ziyarat Ashura | https://www.duas.org/ppt/ziyarat-ashura-and-dua-alqama-eng-urdu.pptx |
| E24 | Dua Tawassul | https://duas.org/ppt/Dua_Tawassul_Eng_Urdu_Hindi.pptx |
| E34 | Dua Nudba | https://www.duas.org/ppt/Dua_al_Nudbah_Eng_Urdu_Hindi.pptx |
| E14 | Hadith al-Kisa | https://www.duas.org/ppt/Hadith_Kisa_Eng_Urdu_Hindi.ppt |
| E28 | Dua Mujeer | https://www.duas.org/ppt/ramppt/Dua_al_Mojeer_Eng_Urdu_Hindi.pptx |
| G2 | Ziyarat Aminullah | https://www.duas.org/ppt/Ziyarat_Aminallah_Eng_Urdu.ppt |
| AA10 | Dua Iftitah | https://www.duas.org/ppt/ramppt/Dua_al_Iftitah_Eng_Urdu_Hindi.pptx |
| E26 | Dua Simat | https://duas.org/ppt/simaat.ppt |

**Our own wording.** Instructions and headings (English-only lines) have no
deck text, so we translated them ourselves. The same goes for the few verses
where a deck has no Urdu, or repeats the next slide's Urdu:

- E31 Dua Kumayl: تَقْطَعُ الرَّجَآءَ, مِنْ سُوْٓءِ فِعْلِىْ وَاِسَآئَتِىْ,
  لِاَلِيْمِ الْعَذَابِ وَشِدَّتِهٖ
- E14 Hadith al-Kisa: the chain of narration from Jabir (the deck has none),
  and فَقَالَ لِاَبِىْ اِنَّ اللهَ قَدْ اَوْحىٰٓ اِلَيْكُمْ
- E34 Dua Nudba: وَلَا يُلْحَقُ فِىْ مَنْقَبَةٍ, فَلْيَنْدُبِ النَّادِبُوْنَ,
  وَالْيَصْرُخِ الصَّارِخُوْنَ, مُؤَلِّفُ شَمْلِ الصَّلَاحِ, and the second half of
  الْمُذَكِّرِ بِكَ وَبِنَبِيِّكَ
- E26 Dua Simat: وَانْتَقِمْ لِیْ مِنْ...

**Where a deck's Urdu was corrected:**
- Dua Mujeer: six names whose deck Urdu does not translate the Arabic (حفی,
  مقدم/مؤخر, ذارئ, مقسط, متعالی).
- Ziyarat Ashura:
  - the deck drops the "not" from وَلَا جَعَلَهُ اللهُ اٰخِرَ الْعَهْدِ;
  - it calls Ubaydullah "son of Ibn Marjana".
- Dua Nudba: eight phrases the deck mistranslates. These include شمل
  (rendered as a garment) and الْمُذَكِّرِ بِكَ.

### Urdu Mafatih al-Jinan (2026-10)

| uid | Zikr | Source |
| --- | --- | --- |
| E18 | Dua Ahad | https://mafatih.duas.co/dua-ehed (cross-checked against https://ur.wikishia.net/view/دعائے_عہد) |
| E1 | Dua Istighatha | https://mafatih.duas.co/istighasa-qayim |
| E6 | Dua al-Mahdi (a.t.f.s.) | https://mafatih.duas.co/dua-faraj-hujjat2 (segs 0, 2–30); seg 1 (Basmala) has no Urdu block on the E6 page, so it uses the translator's rendering of the identical Basmala Arabic as printed in the same published book on https://mafatih.duas.co/dua-adeela (also merged in-app as E4 Urdu seg 0) — documented cross-page sourcing, flagged for reviewer |
| E4 | Dua Adeela | https://mafatih.duas.co/dua-adeela |
| G3 | Ziyarat Arbaeen | https://mafatih.duas.co/ziarat-arbaeen (verses and merits) |
| G6 | Ziyarat Warith | https://mafatih.duas.co/ziarat-warisa (tabs 1-3); tab 4, al-Abbas, is the short ziyarat inside https://mafatih.duas.co/ziarat-qadr |
| G1 | Ziyarat Aal-e-Yasin | https://mafatih.duas.co/ziarat-aaleyasin |
| Y4 | Munajat Shabaniyah | https://mafatih.duas.co/shaban-munajat |
| E8 | Dua Alqama | https://mafatih.duas.co/dua-alqama |
| E10 | Dua Asharat | https://mafatih.duas.co/dua-asharat |
| H17 | Munajat Amir al-Mu'minin (Masjid Kufa) | https://mafatih.duas.co/munajat-kufa |

The Urdu Mafatih al-Jinan of Sheikh Abbas Qummi, translated by Allama Riaz
Husain Najafi, Allama Syed Niaz Husain Naqvi and Maulana Muhammad Ali Fazil
(mafatih.duas.co's about page names them). It was aligned to our segments
through the Arabic; source lines 9, 18, 27, 32, 42, 47 and 56 each span two
of our segments. Corrections: typos (پرودگار, مکروں گانہ, a word broken
across two lines); segment 20, where the source has "دعوت دینے والوں" for
الْمُحَامِيْنَ عَنْهُ, now reads "حمایت کرنے والوں"; and the و the source
dropped in segments 8, 14 and 15. The merits come from the same book's
introduction to the dua.

E1, E4 and G3 were asked for by readers (2026-10); G6 followed. A page's prose holds
the Mafatih's own introduction, which supplied G3's merits. Corrections to
the source:

- **E1 Dua Istighatha:**
  - 2: "بہت زیادہ" for الشامل العام, now "ہمہ گیر اور عام".
  - 8: "نبوت کی نشانی" for سلالة النبوة, now "نسل نبوت".
  - 49: "اس امر" for بأمره, now "اپنے امر".
  - Words the source dropped: القائمة (4), وانت الذي (32) and لي (45).
  - 0, 1, 44 and 54 are our earlier instruction lines.
- **E4 Dua Adeela:**
  - 2-3: قائماً بالقسط is about Allah, not the scholars. 3 uses our Urdu
    Quran's 3:18.
  - 41: "اضداد" for العلل, now "ہر عذر".
  - 48: "نام" for نيله, now "انعام".
  - 60: the source adds "جو میرا وصی ہے" and drops اشار.
  - 67: the source names علی بن الحسین for العابد.
  - 122: "یاد دلا دینا" for فرده, now "لوٹا دینا".
  - 123 (منکر و نکیر) is missing from the source, so it is our own.
  - ur.wikishia has the same اضداد and نام, so those two are in the
    printed translation.
- **G3 Ziyarat Arbaeen:**
  - 14: تَوَازَرَ عَلَيْهِ as "ظلم", now "گٹھ جوڑ".
  - 15: بَاعَ حَظَّهُ as "جانیں", now "حصہ".
  - 20: مُحْتَسِبًا, now "اجر کی امید کے ساتھ".
  - 37: the object of لَمْ تُنَجِّسْكَ, now "آپ کو".
  - 38: المدلهمات, now "تاریک".
  - 44: إيابكم read as "بزرگوں", now "واپسی".
  - Segment 0 is our earlier instruction.
- **G6 Ziyarat Warith** (not requested, but the same source had it):
  - 7: the source's Arabic lacks علی and ولی الله, and its Urdu adds
    "و جانشین". It now follows our Arabic.
  - 12-13: ثار الله / الوتر الموتور, worded as in our G4 Urdu.
  - 27: مدلهمات as "ناپاک", now "تاریک".
  - 28-29: دعائم as "نگہبان", now "ستونوں".
  - 37-38: إيابكم read as "باپ دادا", now "آپ کی واپسی" (as in G3).
  - 59: أوداء, now "دوستو".
  - 66: "تم" made "آپ", as in the rest of the ziyarat.
  - Tab labels 0, 47, 57 and 70 are our earlier ones.
- **All four:** dropped و's were restored, and ؑ/ؐ written (ع)/(ص), and (س) for Lady Fatimah, as
  in the other files.

- **H17 Munajat Amir al-Mu'minin (Masjid Kufa):**
  - Aligned to our segments through the Arabic; 69/69 segments.
  - The book prints the verses of Surah Abasa (80:34-37) and Surah
    Ma'arij (70:11-13) in six short lines where our text has four
    segments, so its lines 15 and 18 are each split across two of our
    segments (13/14 and 15/16) at the Arabic clause boundary; every word
    is the book's own.
  - Our Arabic spells اَسْئَلُكَ with ئ where the book prints اَسْاَلُكَ
    with أ — the same text, a hamza seat only.
- **G1 Ziyarat Aal-e-Yasin:**
  - 0: `سَلَامٌ عَلٰى آلِ يٰسٓ` translated directly as "سلام ہو آلِ یٰس (ع) پر" (source used "اولاد پیغمبرؐ").
  - 9-10: Slide 6 spans both segments (`اَلسَّلَامُ عَلَیْكَ یَا تَالِیَ كِتَابِ ﷲِ` / `وَتَرْجُمَانَہٗ`), divided cleanly.
  - 26: source had generic "ذکر الہیٰ کریں", rendered as "لا الہ الا اللہ کہتے ہیں اور تکبیر کہتے ہیں" for تُهَلِّلُ وَتُكَبِّرُ.
  - 85: Instruction heading "زیارت کے بعد پڑھی جانے والی دعا" following Mafatih.
  - 128 (اَللّٰهُمَّ انْصُرْهُ), 142 (وَاخْذُلْ خَاذِلِیْهِ), and 150 (وَّاَظْهِرْ بِهٖ دِیْنَ نَبِیِّكَ): the published source drops these three short phrases; the Urdu is restored against the Arabic (missing from the source, so it is our own).
  - 82-84: realigned to the source — 82 (وَنُصْرَتِىْ مُعَدَّةٌ لَكُمْ) takes the source's own line; an audit found 82-83 each carrying the next segment's translation.
- **Y4 Munajat Shabaniyah:**
  - 16: "عافیت" for لِعَاقِبَتِيْ corrected to "انجام/عاقبت".
  - 23: "رسوا کیا" for خَذَلْتَنِيْ corrected to "بے یار و مددگار چھوڑ دے".
  - 25: "عذاب" for سَخَطِكَ corrected to "ناراضگی".
  - 30: joins slides 24 & 25 (فَقُلْتَ مَا أَنْتَ أَهْلُهُ and وَتَغَمَّدْتَنِي بِعَفْوِكَ).
  - 45: Source dropped اِلٰهِيْ قَدْ اَحْسَنْتَ اِلَيَّ from its Arabic slide 40, restored in Urdu to match our Arabic segment.
  - 114: فَصَعِقَ لِجَلَالِكَ mistranslated as "نعرہ لگایا", now "جلال و ہیبت سے غش کھا گئے".
  - 118: اَسْقَطَتْنِيْ لَدَيْكَ mistranslated as "نظر انداز کر دی گئیں", now "تیری نگاہ میں گرا دیا ہے".
  - 129: وَلَا يَنْقُضُ عَهْدَكَ translated as "نافرمانی نہیں کی", now "عہد کو نہیں توڑتے".
  - 0 (opening instruction) and 139 (closing note) are our earlier instruction lines.
- **E8 Dua Alqama:**
  - Re-aligned group-by-group against the published dataset after an audit found displaced blocks.
  - 0: Standard Bismillah ("بِسْمِ اللهِ الرَّحْمٰنِ الرَّحِيْمِ.").
  - 163-164: Combined on slide 123 (ٲَسْتَوْدِعُكُمَا ﷲَ، وَلَا جَعَلَہُ ﷲُ اٰخِرَ الْعَھْدِ مِنِّیْ اِلَیْكُمَا), divided at segment break.
- **Across G1, Y4, E8:** dropped و's were restored, and ؑ/ؐ written (ع)/(ص), and (س) for Lady Fatimah.

- **E10 Dua Asharat:** the mafatih.duas.co page prints 151 numbered
  Arabic/Urdu line pairs — the dua's repeated phrase-blocks are written
  out in full at every repetition — aligned to our 61 verse segments.
  Segments 0, 52, 59, 60 and 63 are our earlier instruction lines. Its
  Persian is Ansarian's, from erfan.ir/mafatih42 (see Persian below).

**E21 Dua Ghariq** isn't in the Mafatih. Its Urdu is from a Hawzah News
article citing Kamal al-Din vol. 2 p. 351
(https://ur.hawzahnews.com/news/410402), divided at our segment breaks;
segment 0 is the Mafatih's Bismillah.

### Seasonal small gaps — W1, W3 (2026-10-25)

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| W1 | 3rd Jumada II aamal | *Mafatih al-Jinan wa Baqiyat al-Salihat* (Urdu), alhassanain.org book 193, p. 42 (chapter 10: aamal of Rabi II, Jumada I and Jumada II); mirrored at sayyid-shouhadaa-center.com | segment 3 (4 of 4) |
| W3 | Aamal in Jumada al-Akhirah | same, p. 42 | segments 6, 8, 10, 12 (14 of 14) |

The printed Urdu Mafatih interleaves the Arabic and the Urdu mid-sentence,
so each segment is assembled from the book's Urdu pieces in order (a
documented join; punctuation normalised). The book prints its honorifics
as ligature glyphs; they are written (ص)/(ع) here, as elsewhere in this
file. W1 segment 3's Arabic spans the ziyarat of Lady Fatimah (sa) and the
closing salawat; the book's Urdu for both parts is joined in order. W3
segment 12's Urdu is split by the Arabic line break in the book and is
joined in order.

- **G64 Ziyarat of Imam Zayn al-Abidin (as):** this salam set is not
  printed in the Urdu Mafatih — its Jumada I chapter (book 193, p. 39)
  only directs the reader to recite the Imams' ziyarat at Baqi, and the
  Baqi ziyarat the Mafatih prints is the joint ziyarat of the four Imams,
  a different text. The set is published in Arabic and English only
  (duas.org, *Sha'ban Amaal* booklet). No published Urdu translation
  found; all 11 segments left blank.
- **G81 Ziyarat of Lady Umm al-Baneen (sa):** this short ziyarat (source:
  ziaraat.org; duas.org "First Ziyarat") is not in *Mafatih al-Jinan*.
  Urdu publications quote its Arabic without a translation, and the
  widely translated ziyaratnameh (beginning أَشهَدُ أَن لا إلهَ إلا الله)
  is a different, longer text. No published Urdu translation of this text
  found; all 8 segments left blank and no file created.
### Urdu Mafatih al-Jinan — Firebase Batch (2026-10-26)

Published Urdu *Mafatih al-Jinan* (Sheikh Abbas Qummi, translated by Allama Riaz Husain Najafi / Allama Syed Zeeshan Haider Jawadi) on mafatih.duas.co was used to fill user-requested Urdu translations:

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| G56 | Ziyarat of the Martyrs of Karbala | https://mafatih.duas.co/ziarat-warisa | 12 of 12 (4 filled + 8 existing) |
| D2 | Dua after Namaz-e-Fajr | https://mafatih.duas.co/dua-imam-reza-fajr | 21 of 21 (20 filled + 1 existing) |
| F5 | Namaz-e-Ghufaila | https://mafatih.duas.co/namaz-ghufaila | 8 of 8 (4 filled + 4 existing) |
| I74 | Hirz of Lady Fatimah (sa) | https://mafatih.duas.co/hirz-bibi-fatima | 3 of 5 (2 filled + 1 existing; 2 left blank) |
| G5 | Ziyarat al-Haqq al-Jadid | https://mafatih.duas.co/ziarat-hujjat-3 | 32 of 32 (32 filled) |
| A3 | Dua Khatm al-Quran | Not in Mafatih al-Jinan; no published Urdu translation found | 0 filled — no file shipped (5 missing left blank) |
| D12 | Dua after Namaz for Seeking Sustenance | al-Kaf'ami al-Balad al-Amin / Ibn al-Sa'i (not in Mafatih al-Jinan); no published Urdu translation found | 0 filled — no file shipped (7 missing left blank) |

- **G56 (Ziyarat of the Martyrs of Karbala):** Sourced from the Ziyarat of the Martyrs section in `https://mafatih.duas.co/ziarat-warisa`. Segments 0 (`اے! اولیا اللہ آپ پر سلام ہو اور اے اللہ کے پیارو`), 1 (`آپ پر سلام ہو اے خدا کے برگزیدہ اور منتخب لوگو`), 5 (`آپ پر سلام ہو اے فاطمہ(س) کی حمایت کرنے والو جو تمام عورتوں کی سردار ہیں`), and 6 (`آپ پر سلام ہو اے ابو محمد حسن(ع) بن علی کے مددگارو کہ جو خدا کے ولی اور نصیحت کرنے والے ہیں`) were filled verbatim from the published text (with ؑ/ؐ standardized to (ع)/(ص) and (س) for Lady Fatimah). Existing segments 2–4 and 7–11 are preserved verbatim. 12/12 segments filled.
- **D2 (Dua after Namaz-e-Fajr):** Sourced from `https://mafatih.duas.co/dua-imam-reza-fajr` (Dua of Imam al-Rida (a.s.) narrated in *Uddat al-Da'i*). Segments 2–5 and 7–20 are verbatim from the published numbered items 1–4 and 6–20 (segment 6 = items 5+6 verbatim, including the source's `﴿خدا﴾` insertion; an earlier draft carried the E28 deck's wording for this Quran verse and was replaced with this page's own wording at audit). Source item 8 spans segment 8 (`پس ﴿مجاہد﴾ خدا کے فضل وکرم سے اس طرح آئے`) and the opening clause of segment 9 (`کہ انہیں تکلیف نہ پہنچی تھی`), divided cleanly at the Arabic phrase boundary and joined with item 9 (`جو اللہ چاہے وہ ہو گا، نہیں کوئی طاقت وقوت مگر وہ جو اللہ سے ملتی ہے`). Segment 1 (standalone basmala) keeps the corpus-standard published Urdu basmala (`عظیم اور دائمی رحمتوں والے خدا کے نام سے`, as in the A-series files) — this page merges the basmala into item 1 (= our segment 2) under a different rendering; same documented convention as E27's Persian basmala. Segment 0 is pre-existing. 21/21 segments filled.
- **F5 (Namaz-e-Ghufaila):** Sourced from `https://mafatih.duas.co/namaz-ghufaila`. Segment 2 (Surah al-Anbiya 21:87-88) takes published items 1–5; segment 4 (Surah al-An'am 6:59) takes items 6–10; segment 6 (first qunoot) takes items 11–14, with two digitization typos in the published page corrected as proven corrections against the Arabic (item 13's trailing `فرما ا` → `فرما`; item 14's `ور` → `اور`); segment 7 (second qunoot) takes items 15–18. ؐ/ؑ standardized to (ص)/(ع) in segments 6–7. Existing instruction segments 0, 1, 3, 5 are preserved verbatim. 8/8 segments filled.
- **I74 (Hirz of Lady Fatimah (sa)):** Sourced from `https://mafatih.duas.co/hirz-bibi-fatima`. Segment 2 takes the verbatim published prefix of item 2 (`اے زندہ اے پائندہ تیری رحمت کے ذریعے فریاد کر رہا ہوں`). Segment 1 (standalone basmala) keeps the corpus-standard published Urdu basmala (see D2 note above) — this page's item 1 prints a different rendering (`خدا کے نام سے جو بڑا رحم والا مہربان ہے`). Segments 3 and 4 are left blank: in the published Urdu, the adverbial clause `طَرْفَةَ عَیْنٍ أَبَدًا` ("پلک جھپکنے کے لئے بھی کبھی") is embedded in the middle of item 3 (`اور مجھے پلک جھپکنے کے لئے بھی کبھی میرے نفس کے حوالے نہ کرنا`), while the template splits `فَاَغِثْنِىْ وَلَا تَكِلْنِىْ اِلٰى نَفْسِىْ` (seg 3) and `طَرْفَةَ عَيْنٍ اَبَدًا وَاَصْلِحْ لِىْ شَاْنِىْ كُلَّهٗ.` (seg 4), preventing ordered contiguous verbatim partitioning without swapping phrases. Segment 0 is pre-existing. 3/5 segments translated (2 left blank: 3, 4).
- **G5 (Ziyarat al-Haqq al-Jadid):** Sourced from `https://mafatih.duas.co/ziarat-hujjat-3` (Third Ziyarat of Imam al-Mahdi (a.s.) in the Sardaab of Samarra). All 32 segments (0–31) mapped directly to source items 1–33. Multi-item and multi-segment blocks were partitioned cleanly at Arabic phrase boundaries: segments 0 (items 1 & 2), 8 (items 10 & 11), 13 & 14 (partitioning items 16 & 17), 20 & 21 (items 23 & 24), 23, 24 & 25 (items 26 & 27), segments 28 & 29 partition items 30–31 (segment 29 = item 30's tail + item 31 verbatim), and segment 30 takes item 32. Segment 16 drops the source item 19's bracketed editorial insertion `[سلام ہو اس پر جو]` (the Arabic has no salutation there). Honorifics normalized to (ع). 32/32 segments filled.
- **A3 (Dua Khatm al-Quran):** Not part of Sheikh Abbas Qummi's *Mafatih al-Jinan*. No published Urdu translation found in mafatih.duas.co or backstops (duas.org, ur.wikishia.net). The composite supplication lines do not match isolated Quran verses from our Urdu Quran translation. All 5 missing segments (1–5) are left blank per binding instructions; no A3 file is shipped in this batch (segment 0 remains served via its existing alias file). 1/6 segments translated (5 left blank: 1–5).
- **D12 (Dua after Namaz for Seeking Sustenance):** Supplication from al-Kaf'ami's *al-Balad al-Amin* / Ibn al-Sa'i. Not part of *Mafatih al-Jinan*, and no published Urdu translation exists on mafatih.duas.co or backstops. All 7 missing segments (1–3, 5–8) are left blank per binding instructions; no D12 file is shipped in this batch (segments 0, 4, 9 remain served via their existing alias file). 3/10 segments translated (7 left blank: 1–3, 5–8).

### Urdu Mafatih al-Jinan — reader requests (2026-11-05)

From https://mafatih.duas.co, taken from the scraped page text rather than retyped. ؑ/ؐ are normalized to (ع)/(ص), and to (س) for Lady Fatimah.

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| E11 | Dua Yastasheer | https://mafatih.duas.co/dua-yastashir | all 53, and the merits (the page's introduction) |
| L3 | Ziyarat on Sunday | https://mafatih.duas.co/sunday-ziarat-1, https://mafatih.duas.co/sunday-ziarat-2 | all 36 (34 filled + existing 0, 23) |
| E19 | Dua Faraj (اللہم کن لولیک) | https://mafatih.duas.co/ramadan-night23-dua, items 23–30 | all 8 |

- **E11:** our segments break the Arabic in different places from the page, so items were joined with `،` and divided where the Urdu allows. Item 8 (`الْعَظِیْمُ الرُّبُوْبِیَّۃِ`) straddles segments 3–4 and sits whole in 4; item 38 (اغنیت/افقرت) straddles 19–20 and sits whole in 20; item 68 (ناصر من انتصر بك) straddles 31–32 and sits whole in 32. The page breaks `پس` across items 33–34 (`پ` / `س تو`), rejoined in segment 18. Three words of our Arabic differ from the page and from what its Urdu translates, and our English agrees with the page: seg 22 الْمُبِیْنُ (page المعین), seg 31 نَاصِحُ (page ناصر), seg 12 لِمَنْ اَعْطَیْتَ (page لما). Worth checking in `assets/zikr/E11`.
- **L3:** two typos fixed (`حا ضر`, `خداکے`). Item 9 of the Fatimah ziyarat has one verb for both of its clauses, so it divides between segments 33 and 34 at `اور`, in reading order.
- **E19:** the page prints the opening with `فلان بن فلان` and tells the reader to say `الحجۃ بن الحسن` instead; segment 0 joins the two as the reader would say them.

### Urdu Mafatih al-Jinan — the most recited (2026-11-06)

The most recited zikrs (Home's `homeFamousRecitations` and the weekly
`public/community` top list) that still had no Urdu. From
https://mafatih.duas.co, scraped with `web_source.py duasco` and aligned
with `deck_source.py align`. Every segment was then read against our
Arabic. One source line covering several segments was divided at the
Arabic clause boundary, in order. ؑ/ؐ are written (ع)/(ص), and (س) for
Lady Fatimah and Lady Maryam. Each draft's full notes (every correction,
before and after) were kept with the work; the ones worth knowing are here.

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| AC12 | Dua Arafah | https://mafatih.duas.co/dua-arafa | 681 of 691 |
| E29 | Dua Jawshan Kabir | https://mafatih.duas.co/dua-joshan-kabir | 705 of 706 |
| AA12 | Dua Abu Hamza Thumali | https://mafatih.duas.co/dua-thumali | 643 of 648 |
| E27 | Dua Mashlool | https://mafatih.duas.co/dua-mashlool | all 257 |
| G14 | Ziyarat of Imam Husayn (a.s.) on the Nights of Qadr | https://mafatih.duas.co/ziarat-qadr | all 24 |
| X4 | Ziyarat Rajabiyah | https://mafatih.duas.co/ziarat-rajabiya | 22 of 27 |

The standalone Basmala (AA12 1, X4 0, E27 1) is the corpus-standard
published Urdu Basmala, as in D2 and I74; these pages have none of their own.

- **AC12 Arafah:**
  - Segment 0 is the corpus-standard Basmala; the page has none.
  - Our own (a short phrase the page drops or garbles): 32, 117 (اجل,
    "ہاں"), 202 (وهوانی), 538 (the third "اے میرے رب"), 547, 587, 594
    (بخدمة), 611 (منك), 662 (بمنك).
  - About 60 corrections, among them: 83 (the harms averted are *more
    than* the comfort, not "most of them"); 133 یضادّه as "ہمکار"
    (helper), now "مخالف"; 148 خِرْ لی; 155 الوارثین as "obedient"; 196-198
    قریب/بعید read as time, they are a near and a distant person; 306
    سترت as "پرورش کی", now "پردہ پوشی کی" (the page's own word at 160);
    474 اقلبنا; 484 آمّین; 547 السکون الی عطاء (the page says nearly the
    opposite); 644 استبانت as "grew distant", now "became clear"; 669
    ارکزتنی as "remembered". Dropped و/اگر, شر (525), عزماً (590), بعد
    (370) restored; the refrain لا اله الا انت سبحانک worded alike in all
    12 places.
  - Blank: 28, 82, 340, 552 (the Urdu puts the phrase elsewhere; the row
    sits whole on its neighbour); 585 (the page doesn't translate وحالة
    شیدتها); 603-604, 606-607 and 621 (mistranslated: بکسوة الانوار,
    عن النظر الیها / عن الاعتماد علیها, مراکز اضطراری).
  - The Ibn Tawus addition (541 onward) is the loosest part of the page;
    630, 685, 388 and 489 are kept as printed but loose.
- **E29 Jawshan Kabir:**
  - The page gives one "اے ..." phrase per يا; each section's rows were
    joined and divided at each يا.
  - The refrain (1-2) is the page's closing pair, whose Arabic matches ours.
  - Our own: 281 (the page prints "اے وہ کہ" on the row before), 455
    (a dropped اے), 494 (the page skips یا حی).
  - 333: the page reverses يَسْأَلُ وَلَا يُسْأَلُ ("مسئول ہے اور سائل
    نہیں"). It now reads "اے وہ جو باز پرس کرتا ہے اور اس سے باز پرس نہیں
    ہوتی", the sense and wording of our Urdu Quran's 21:23 (ours).
  - 262-263: the page prints section 41's four phrases in another order;
    each phrase's own Urdu sits with its Arabic.
  - Other fixes: 645 یا مرضی read as from مرض ("بیماری دینے والے"), now
    "راضی کرنے والے"; 185 لا یضام made active, now "جس پر ظلم نہیں
    ہوتا"; 681 مرتب as تربیت, now ترتیب; 682 مذکر, now "یاد دلانے
    والے"; 359 قفار, now "بیابانوں"; 315 restores "ہر"; typos in 67, 99,
    101, 154, 218, 666.
  - 71-72: our Arabic had منوّر and طبیب swapped against its own
    transliteration and English; fixed in `assets/zikr/E29`.
  - Blank: 50. Our Arabic reads الْفَضْلِ, the page الفصل, and its Urdu
    "فیصلے" translates that. Check a printed Mafatih.
- **AA12 Abu Hamza Thumali:**
  - Our own: 57 (the page drops لا اله الا انت), 195 (it skips حثنا على
    الرغبة اليك), 514 (a missing verb), 585 (it drops أعني).
  - 424: the page drops بيني and turns the clause into a request; rebuilt
    from the page's own words.
  - 465: ذل موقفي as "میرے بیان کو نرم فرما", now "میرے کھڑے ہونے کی ذلت
    پر رحم فرما".
  - Other fixes: 142 مفضل, 185 آمالنا, 407 شکرك, 507 ("what I know and
    what I don't"), 641 یقبل الیسیر (the page's own words from 642); words
    restored in 508, 645; typos.
  - 292 uses the page's own rendering of the same Arabic at 101; the page
    fuses 292 with 293.
  - Editorial insertions dropped: ﴿کعبہ﴾ (224), "(اس میں نہ آنے دے)"
    (524), an added "اے اللہ!" (232).
  - Blank: 207 (the page reads مَلَكٌ كَرِيْمٌ as مَلِك, king); 78, 97,
    551-552, where the page packs several of our lines into one clause in
    another order, so its row sits whole on the first.
  - 149: our Arabic had تَنْشُرُ twice; the second is تَسْتُرُ, as the
    page, its Urdu and our English have. Fixed in `assets/zikr/AA12`.
- **E27 Mashlool:**
  - Our own: 222 ("تمام" for اجمعين, which the page drops).
  - 198-199: the page reads الْمُؤْتَفِكَةَ as from افک ("دین میں افترا کرنے
    والے"); 199 uses our Urdu Quran's 53:53.
  - 243: سَأَلَكَ عِبَادِيْ عَنِّيْ as "مجھے پکاریں", now our Urdu Quran's
    2:186 wording.
  - 256: a repeated محمدؐ after آلؑ removed; dropped "اور" restored in
    233, 234, 250, 252.
  - 31: our Arabic had كَبِيْلُ for كَفِيْلُ; fixed in `assets/zikr/E27`.
- **G14:** the rows joined in order; two grammar fixes (11, 17). Tab 4
  (al-Abbas) matches G6, from the same page.
- **X4 Rajabiyah:**
  - Our own: 9 ("دار القرار میں", which the page skips) and 25 ("اور سلام
    ہو آپ پر", in the page's wording from 7 and 10).
  - Blank: 15 (وَاِبْرَاحِهَا as "یا ناکام کرے"); 18-20 (the page reads
    the return home to a fertile place as returning to the shrine); 22
    (وَعَلٍّ وَّنَهَلٍ as "may this month come again"). A second Urdu
    translation (e.g. Jawadi's) would fill these.

Left for a human to check, in our Arabic (not changed):
- E29: 2 خَلِصَّنَا, 292 مَنْ كُلَّ, 315 مُقَدِّرًا, 358 الثِّمَارِیَا
  (no space), 575 second یُضِلُّ (یُذِلُّ?).
- AA12: 360 (يا سيدي) and 545 اضدادي, which the page lacks.
- E27: 46 اَحَدٌا, 176 غِیَاثَا … لَاغِیَاثَ, 218 الَّعْنَۃَ, 246
  تَقْنَطَوُاْ.
- X4: 3 مُحَمَّدِ نِالْمُنْتَجَبِ, 10 عُقْبَ (Quran 13:24 has عُقْبَى).
- AC12: 22 مِنَ تُّرَابِ, 23 لِرَیْبَ الْمَنُوْنَ, 130 مُوْقِیًا (مُوْقِنًا),
  204 (سِوَاكَ lost?), 244 يعَلْمُ, 262 مَنِ سْتَنْقَذَ, 263 غَدَوْ, 274
  یَا مِنْ, 322 فَاغْفِرْ هَالِیْ, 401 وَسُبُوْعِهَا (وَسُبُوْغِهَا), 475
  تَجْعَلْنَ, 534 یَنْفَعُنِیْ / اَعْطَیْنَتِیْ, 228 كهيعص in Urdu letters,
  missing spaces in 359, 571, 593.

### Urdu Mafatih al-Jinan — Kazimayn (2026-11-30)

The verses of two Kazimayn ziyarats whose labels and instructions already
had Urdu, by the same workflow and conventions as the batch above
(`web_source.py duasco`, `deck_source.py align`, each segment read against
our Arabic, a row divided at the Arabic clause boundary in order).

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| AH2 | Ziyarat of Imam Musa al-Kazim (a.s.) | https://mafatih.duas.co/ziarat-imam-kazim (tab 1), https://mafatih.duas.co/ziarat-imam-kazim-2 (tab 2) | 178 of 179 verses |
| AH9 | Ziyarat Common to Imam al-Kazim & Imam al-Jawad (a.s.) | https://mafatih.duas.co/ziarat-kazmain-wida (the farewells, 51-57 and 59-65) | the 14 farewell verses |

- **AH2:**
  - The page's Arabic matches ours throughout; its rows were joined in order.
  - 38 (اللہ اکبر, said four times on entering) is not on the page; it
    takes the corpus-standard published "اللہ سب سے بڑا ہے".
  - Blank: 195 (شُكْرًا, said 100 times in sajdah), which the page lacks.
  - Kept as printed but loose: 7 اکرم مأتی as "بہت اچھا مہمان نواز", 50
    معدن الوحی as "وحی کے ممتاز عالم", 65 اقمت احکام as "پہنچائے", and
    اتاک الیقین as "شہید ہو گئے" (69, 87, 159). 34 drops the kunya یا ابا
    الحسن; 12 adds "پاک" to آل.
  - Fixes: 31 a dropped "اے"; spacing typos in 27 (عبدا للہ), 54, 56, 121
    (سا تھ); 71 drops the editorial "[اس سے پہلے]".
- **AH9:** the farewells' Arabic matches ours; أستودعك الله (53, 61) and
  each closing رحمة الله وبركاته (52, 60) divided off their rows. The
  rest of AH9's verses (1-30, 34-42) are not on this page.

Left for a human to check, in our Arabic (not changed): AH2 50
ٱلْوَحْي ِٱلْمُبِينِ (a stray space before the kasra).

### Urdu Mafatih al-Jinan — Karbala restorations (2026-11-30)

The verses of three restored entries whose labels and instructions already
had Urdu, by the same workflow and conventions as the batches above.

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| AG21 | Merits and Etiquettes of the Soil (Turbah) of Imam Husayn (a.s.) | https://mafatih.duas.co/khake-shifa | 35 of 37 verses, and the merits |
| G31 | Bidding Farewell (Wida) to the Holy Imams (a.s.) | https://mafatih.duas.co/ziarat-imams-wida | all 29 verses, and the merits |
| B6 | Izn-e-Dukhool (Permission to Enter) | https://mafatih.duas.co/izn-dukhool-common (first izn) | the Kaf'ami tab's 20 verses, and the merits |

- **AG21:**
  - Blank: 29 (غاشم as "فریب کار", deceiver) and 42 (حجزتُ made a
    request, "دور کر دے", and بدیع as "پرورش").
  - 27-28: the page's row ends "تیری نگہداری و تیری پناہ میں"; it is
    divided at وجوارك. 30-31 divide its "وما خلقت من خلقك" row in order.
  - Kept as printed but loose: 38 drops وفيهم وبهم; 43 has "اور ہم نے"
    for اِنَّا. 4's ناناؑ is written (ص), ماںؑ (س).
  - The page's 17:44 verse (between the eating and the rosary) is not in
    our entry; it is quoted in the merits.
  - Merits: the page's prose, in its order, without the narration
    headings, the Rumi verses or the instructions our segments already
    give. Typos fixed: جلیل القدیر, "انہوں حصول", حیات العیون (حیات
    الحیوان), راز یا نج, استعفار, فضلیت, اکھٹے, تواسے. Al-Majlisi's
    "تو بہت بہتر ہو گا" became "تو کوئی حرج نہیں" (the reviewer:
    the page turns a permission into a recommendation, against our English).
- **G31:** merits are the page's introduction without its pointers to
  other parts of the book (the Husayn farewell "already given"), with
  "سابقہ زیارت جامعہ" linked to G30.
- **B6:** the page's "(فلاں بن فلاں)" is dropped from 12 (our 13 says
  where to name the Imam); typo خداکی (22). The Majlisi tab (26) is on
  the same page, done 2026-12-02 (below). Merits are the page's introduction and
  the two izns' opening lines.

### Urdu Mafatih al-Jinan — Samarra and Qom/Rey (2026-11-30)

The verses of four ziyarats whose labels and instructions already had
Urdu, by the same workflow and conventions as the batches above. The
page's ؐ/ؑ marks are written (ص)/(ع), (س) for a woman, ﴿عج﴾ as (عج), and
the ؒ after scholars' names is dropped, as in the earlier files.

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| AL8 | Ziyarat of Lady Narjis (s.a.) — Samarra | https://mafatih.duas.co/ziarat-bibi-narjis | 67 of 69 verses |
| AL9 | Ziyarat of Lady Hakimah (s.a.) — Samarra | https://mafatih.duas.co/ziarat-bibi-hakima | all 50 verses, and the merits |
| AE17 | Ziyarat of Abd al-Azim al-Hasani | https://mafatih.duas.co/ziarat-shah-abdul-azeem, https://mafatih.duas.co/ziarat-imamzadah-hamza (merits) | all 49 verses, and the merits |
| G78 | Ziyarat of Lady Masuma (s.a.) of Qom | https://mafatih.duas.co/ziarat-bibi-masooma | 31 of 34 verses (its merits already had Urdu) |

- **AL8:**
  - Blank: 13 (الْمَخْطُوْبَةُ مِنْ رُوْحِ اللّٰهِ الْاَمِيْنِ: the page makes
    روح الله "جبرائیل امین", where our merits say Jesus asked for her hand)
    and 14 (وَمَنْ رَغِبَ فِيْ وُصْلَتِهَا مُحَمَّدٌ: the page makes her the
    one who sought the bond with Muhammad).
  - 9: the page's "کی بیٹی کی مانند ہیں" made ابنة a likeness like
    شبيهة; it now reads "کی بیٹی ہیں" (8 gets the "ہیں").
  - Divided at the Arabic comma: 19-20, 23-24, 31-32, 40-41, 44-45,
    47-48; "اور" added at 20 and 48 for the و.
  - Kept as printed but loose: 6 الحاملة as "اٹھایا", 8 adds "زچگی میں",
    29 مؤثرة هواهم as "نرم دل، نرم خو", 37 ما به اغناك as "جس کی حد
    نہیں", 38 drops وامراك, 66 adds "مہدی", 70 "پس" for و. 1's (ص) stands
    for our صلى الله عليه وآله, which the page's Arabic lacks.
  - Typo fixed: 55 "ہاں" for أن, now "کہ".
  - Merits: not translated. The page has only the line that her tomb is
    behind Imam al-Askari's; our account from Kamal al-Din and her other
    names are not on it.
- **AL9:**
  - Rows joined in order (10, 12-15, 19, 31, 40, 42, 48); 49-50 divided
    at يا ارحم الراحمين.
  - Kept as printed but loose: 22 "نور امامت و چراغ ہدایت", 40 repeats
    "اللہ کا تقرب چاہتا ہوں" for التسليم, 46 "عقیدے", 49 وسلّم as
    "درود بھیجے".
  - Typos fixed: بزگزیدہ (1), "سلام ہوعیسیٰ" (5), "وپاکیزہ" (16),
    اکھٹے (37).
  - Merits: the page's prose (Zayd al-Shahham's hadith, Qummi's note on
    her tomb), without "قبل ازیں ہم نے" and with the Masuma ziyarat linked
    to G78. "and is joined to their tombs" and "with Lady Hakimah's own
    names" are not on the page; they follow our English.
- **AE17:**
  - Rows joined in order (10, 12-14, 27, 28, 41, 47); 33-34 divided at
    صلوات الله عليكم.
  - Fixes: 28 پرودگار; 32 "آپ میں سے نبی" for نبيكم, now "آپ کے نبی"
    (as on the Masuma page); spacing in 35.
  - Kept as printed but loose: 22-23 ولي وليك as "وارث" and وصي وصيك as
    "جانشین", 39 drops التسليم, 45 "جس گروہ میں ہوں".
  - Merits: the two pages' prose in our English's order, without the
    page's note on buses from Tehran or the dream's "(اور یہ وہی جگہ ہے
    ...)". Corrections to the page: "خود کو ساربانوں میں شامل کر کے" (the
    book's سكن سربانان, a quarter of Rey) now "سربانان میں ٹھہرے"; "اسی
    روایت کا خلاصہ" (al-Shahid al-Thani's margin of al-Khulasah) now
    "خلاصہ کے حاشیہ میں"; the two books "خطب امیر المؤمنین" and "یوم و
    لیلہ" named as our English has them, not the beliefs written in the
    second; "بن عبد الوہاب", "رئیس المحدثین" and "نواسۂ رسول" added
    from our English; the orchard owner endows "یہ درخت اور اس کی جگہ", as
    our English has it (the page "یہ باغ"); فضلیت. The Hamzah paragraph keeps our Arabic for
    the two lines left out there.
- **G78:**
  - Blank: 2, 4 and 6 (the 34 takbirs, 33 tasbihs and 33 tahmids), which
    the page prints in Arabic only. AH2 38 took the corpus's
    "اللہ سب سے بڑا ہے" for the same takbir; if the owner keeps that,
    these three can follow.
  - Each of our verses joins two or three rows; 28-29 divided at
    صلوات الله عليكم. One (ع) per name as printed (علی (ع) بن ابی طالب (ع)),
    as in AH2.
  - Kept as printed but loose: 22 as AE17's, 32 drops التسليم, 33 يا سيدي
    as "اے ہمارے خدا", 35 "جس گروہ میں ہوں".
  - Fixes: 23 "رسولَ" and the و the page dropped between فاطمہ and
    خدیجہ; "ہوکہ" (27); ولئ written ولیِ.

Left for a human to check, in our text (not changed):
- G78 14's English line is a transliteration of 15
  ("alssalamu `alayka ya `aliyyu bna alhusayni...").
- AE17 merits name "Rijal al-Kashshi"; the page (and the Arabic Mafatih)
  have Rijal al-Najashi, which the Urdu follows.
- AE17 1 and G78 8 have صِفْوَةِ, AL9 1 صَفْوَةِ; AE17 27 رَسُولِ without
  the sukun the corpus writes, and a closing "." in AE17 27 and 49.
- AE17 40 has no وَبِهٖ رَاضٍ, which AL9 41 and G78 33 have (the AE17 page
  lacks it too).

### Urdu Mafatih al-Jinan — Mashhad (2026-11-30)

The verses and merits of the Ziyarat of Imam al-Reza, whose labels and
instructions already had Urdu, by the same workflow and conventions as
the batches above (the pages' rows concatenated, one `align`).

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| AE3 | Ziyarat of Imam Reza (a.s.) | https://mafatih.duas.co/izn-dukhool-common (izn), https://mafatih.duas.co/ziarat-imam-reza (first ziyarat), https://mafatih.duas.co/dua-ziarat-imam-reza (the dua after), https://mafatih.duas.co/ziarat-imam-reza-2 (other forms), https://mafatih.duas.co/ziarat-wida-imam-reza (farewell); merits from https://mafatih.duas.co/ziarat-imam-reza-merits, https://mafatih.duas.co/imam-reza-khorasan-journey, https://mafatih.duas.co/shah-abbas-mashhad-visit, https://mafatih.duas.co/imam-reza-miracles and the pages' introductions | 354 of 408 verses (izn 18/18, first ziyarat 192/192, dua 104/104, other forms 27/27, farewell 13/13), and the merits |

- **Blank:** al-Jawadiyya (335-388, 54 verses): the site has only the
  note about it (on the dua's page), not the ziyarat.
- **313** (بما تبت وتتوب على جميع خلقك): the page turns وتتوب into a
  request ("اور تمام بندوں کی توبہ بھی قبول فرما"); rebuilt from the
  rows' own words as "جیسے تو تمام بندوں کی توبہ قبول کرتا ہے" (the
  reviewer); 314 takes the row's يا ارحم الراحمين.
- **Izn:** the verses B6's Kaf'ami tab shares take B6's Urdu (same page);
  the rest divide the page's rows. 14 (علي بن موسى الرضا) is the name
  B6's 13 gives; the page prints "(فلاں بن فلاں)".
- **Divisions:** one Arabic row over two or three of our verses was
  divided at the clause boundary, in order (5-9, 29-30, 36-38, 48-49,
  54-57, 60-63, 72-79, 86-90, 95-96, 106-110, 113-144 in pairs, 163-165,
  172-183, 191-197, 203-205, 219-222, 231-237, 272-273, 279-282,
  309-324, 332-333, 393-398, 431-434). 117-118 (لسانك في خلقك الناطق
  بحكمك) and 121-123 (الرضا المرتضى عبدك) are rebuilt from the row's
  own words so each half sits with its Arabic.
- **Kept as printed but loose:** 79 بعلمك as "علم دے کر"; 143 تعجل بها
  فرجه without "hasten"; 181 اتاك اليقين as "شہید ہو گئے" (as AH2); 191 drops وافدا; 207 عليهم as "ظالموں"; 244 مليّا as "مختار";
  283, 285 (يا موصوف من وحده as "کہ جو یگانہ ہے"), 287; 433
  واسترعيك as "آپ کی توجہ چاہتا ہوں".
- **Fixes:** 181 restores مخلصا ("خلوص سے"), dropped "اور" restored in
  39, 64, 70, 147, 326; 212 الصادق as "تصدیق کرنے والے", now "صاحب صدق"
  (the page's word at 175); 290 يصرف السوء as "معاف کرنے والا" (copied
  from 292), now "دور کرنے والا" (the page's word at 264); 135 "کی طرف"
  -> "کی طرف سے"; 253 "کہ جو" -> "اے وہ جو" for يا من; typos تیری نبی
  (49), حیا درانہ (297), لگا تار (398), خدا ور (435); آلؑ محمدؐ written
  "آل محمد (ص)"; Lady Fatimah (س) in 86 and 166.
- **Merits:** our English's 31 paragraphs in order, from the four prose
  pages and the ziyarat pages' introductions and notes, without their
  book pointers ("روز جمعہ کے اعمال", "پہلے باب کی پانچویں فصل") but
  keeping the one our English keeps (the 27th of Rajab). Where the page
  and our English differ the English is followed: 4's ألف ألف حجة is
  "دس لاکھ" (the page has "ایک لاکھ"); 3's بقعة "جگہ" (page "قبہ"); 18's
  23rd of Dhul Qa'dah "تئیسویں" (page "تیسویں"); 20's "a plot of
  Paradise" (page "گھر"); al-Hamra' (page "سرخ"); Mirza Muhammad Rida
  (page "رضائی"). Shaykh al-Baha'i's and the dome's Persian are given in
  their sense, as our English does. Not from the site: 2's "a cord will
  be stretched out" (the page lacks it), and the Jawadiyya paragraph's
  last sentence (the copies' additions), both rendered from our English.

Left for a human to check, in our Arabic (not changed): 111 and 173
مُحَمَّدٍ ۟اِلصَّادِقِ and 133 ۟اِلْعَامِلِ (a stray U+06DF and a kasra on
the wasla); 19 لَهٗ where the page (and B6) have لِذٰلِكَ.

### Urdu Mafatih al-Jinan — Najaf and Kufa (2026-11-30)

The verses and merits of the session-6 Najaf and Kufa restorations, whose
labels and instructions already had Urdu, by the same workflow and
conventions as the batches above (`web_source.py duasco`, `deck_source.py
align`, each segment read against our Arabic, a row divided at the Arabic
clause boundary in order). The pages' ؐ/ؑ marks are written (ص)/(ع), (س)
for Lady Fatimah, ؒ and ؓ dropped; ﴿…﴾ glosses written (…); ئ izafat
written یِ (نبیِ, ولیِ, وصیِ, کشتیِ, ساقیِ).

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| AK4 | Rites on the Way to the Shrine of Imam Ali (a.s.) and Permission to Enter | https://mafatih.duas.co/ziarat-imam-ali (rows 1-99, the rites before the first ziyarat); merits from https://mafatih.duas.co/ziarat-imam-ali-merits and the page's introduction | 138 of 141 verses, and the merits |
| AK17 | Ziyarat of Imam Ali on the Prophet's Birthday | https://mafatih.duas.co/ziarat-ameer-maulid-nabi; merits also from https://mafatih.duas.co/imam-ali-nafs-rasool | 191 of 194 verses, and the merits |
| AK19 | Ziyarat of Imam Ali on the Mab'ath | https://mafatih.duas.co/ziarat-ameer-bethat (the third ziyarat, rows 1-226; Khidr's words, rows 227-228, quoted in the merits) | 226 of 227 verses, and the merits |
| G60 | Ziyarat of Muslim ibn Aqeel | https://mafatih.duas.co/ziarat-muslim-bin-aqeel; the dua after the prayer from https://mafatih.duas.co/ziarat-abbas (rows 56-68, the page says it is the same dua) | all 111 verses, and the merits (without the biography) |
| G61 | Ziyarat of Hani ibn Urwah | https://mafatih.duas.co/ziarat-hani-bin-urwah | all 18 verses, and the merits |
| AK7 | Ziyarat of the Head of Imam Husayn (a.s.) at Imam Ali's shrine | https://mafatih.duas.co/ziarat-imam-hussain-head (tab 1), https://mafatih.duas.co/masjid-hanana (tab 2, the Hannanah dua, and the merits) | all 35 verses (28 + the 7 of the dua), and the merits |

- **AK4:**
  - Blank: 84 (ومن فرض علي طاعته: the page's "وہ جس نے اپنی اطاعت مجھ
    پر واجب ٹھہرائی" makes the Imam the one who imposed obedience, not
    the one whose obedience Allah imposed); 96 (the three takbirs in the
    courtyard, not on the page); 136 (متوجها الى مقامك: the page's "آپ
    کے مقام بلند کے ذریعے" is "by means of your lofty station"; 137 keeps
    the rest of the row).
  - Divided at the Arabic clause boundary, in order: 3-6, 11-14, 18-25,
    29-30, 33-40, 47-50, 55-56, 59-62, 64-65, 67-68, 70-71, 75-76,
    78-79, 82-83, 85-86, 91-92, 100-107, 109-110, 114-117, 124-125,
    130-131, 133-141, 147-150. 35-36 are rebuilt from the row's own
    words ("اور مجھے عزت بخشی ہے" / "ان بزرگواروں سے محبت رکھنے کی جو
    نشان فضیلت،") so each half sits with its Arabic.
  - 52 and 150 (the salawat صلى الله عليه وآله, which the page folds into
    a (ص)) take the page's own words for it elsewhere ("خدا رحمت کرے ان
    پر اور ان کی آل (ع) پر", as in AK17 147); 51 drops its (ص).
  - Kept as printed but loose: 13-14 التسبيح as "یاد کیے جانے", 44 drops
    لهذا, 54 adds "پر نور", 70-71 (بما انت اعلم به مني ومن سري
    ونجواي as "you know my inner self and secret better than I"), 89
    عافية as "امن", 113 عزائم امره as "اسرار الہی کے شناسا", 115
    الفاتح لما استقبل as "علوم آسمانی کے بیان کرنے والے", 116 adds "مادی و
    روحانی علوم", 144 "اس سے بہتر اجازت" for افضل ما اذنت.
  - Fixes: 23 محمد مصطفیٰ took ؑ on the page, now (ص); 57 "معبود !";
    115 "کر نے"; 34 پاکیزگئ, 90 وصئ, 103 نبئ, 113 وحئ written with یِ.
  - Merits: our English's six paragraphs, from the merits page and the
    first ziyarat's introduction and note at the sight of the dome. Where
    the page and our English differ the English is followed: "مجبوراً"
    (the book's غير متجبر, misread) is "نہ سرکشی سے"; the page's gloss on
    "his right" and "the coming and going goes on till the Day" are left
    out, as our English leaves them; "for every step" (بكل خطوة) is not in
    our English and is left out of both Farhat al-Ghari hadiths (see
    below); ابن مارو is ابن مارد. "the door of the dome" is "حرم کے
    دروازے", the page's word.
- **AK17:**
  - Blank: 2 (the takbir, which the page prints in Arabic only, as G78's
    2, 4 and 6); 138-139 (عليه يعرضون وعنه يسألون: the page has "اس پر
    معترض ہوتے اور اس کے متعلق پوچھتے ہیں", "they object to him and ask
    about him", for "they shall be presented before him and questioned
    about him"). 137 takes the row's closing "ہیں".
  - Divided in order: 6-7, 16-17, 42-43, 48-49, 60-61, 94-95, 105-110,
    115-120, 123-128, 133-134, 136-137, 140-141, 148-156, 161-162,
    165-166, 171-172, 177-178, 180-181, 183-189, 192-193. 155-156 divide
    the page's "خیر خواہی میں / کوشاں رہے" (ناصحا مجتهدا) at the boundary.
  - Kept as printed but loose: 28 drops النجباء; 43 "شمعون صفا قرار پایا"
    (became, for became the match of); 46 "ترک اولی"; 58 فاصل الحكم
    الناطق بالصواب as "واضح اور بہترین فیصلہ دینے والے"; 60-61 كفى
    القتال as "مدد کی"; 67 "ہے/ہیں" for the usual "ہو/ہوں"; 107 and AK19 121 جنب الله as "طرفدار"; 114 ائمة الهدى as
    "ہدایت یافتہ"; 124 adds "پاک"; 130 التقية as "تقیہ"; 145 drops
    وحجته; 165-166 تسمع as "مشاہدہ"; 194 من همك as "اہل عنایت".
  - Fixes: 82 مورث (testator) now وارث, the page's word at 97 (خير موروث
    stays "بہترین ورثہ"); 103 the page's "سلام ہو" for و now "اور"; 75
    drops a stray trailing "آپ پر"; 140 adds "پر" to the first half;
    typos توحید پر ستوں (28), خرینہ (55), گبھراتا (173), سوپنا (176),
    اڑادی (172), درگارہ (188), اصل عنایت (194, now اہل عنایت), "آپ
    پراے" (77, 82); 36 سیدہ زہراؑ written (س); 102's mid-verse "۔" now
    "،"; 131's ﴿کعبہ﴾ written (کعبہ).
  - Merits: our English's seven paragraphs, from the birthday page's
    introduction and closing note and the "imam-ali-nafs-rasool" page
    (without Sanai's Persian verses, al-Uzri's lines and the pointer to the
    sixth ziyarat, which our English does not have). 3:61 is quoted from
    the Urdu Quran (A7 61). Where the page and our English differ the
    English is followed: "supplicate earnestly" (page: "بہت زیادہ ذکر
    الٰہی کرے") is "بہت زیادہ دعا کرے"; the page's "ایک صالح مؤمن" is
    "صالح مومنین", as our "the righteous believers".
- **AK19:**
  - Blank: 6 (the 100 takbirs, printed in Arabic only).
  - All other verses are one row each; none divided except 189-190, where
    the page's بخشش (ومغفرة) moves to 190 with its Arabic.
  - Kept as printed but loose: 44 محتسبا as "احتیاط", 45 موقيا as "آبرو
    کے لیے", 47, 49 من صديق as "صاحب صدق مسلمانوں", 61 تتعتعوا as "چپ
    تھے", 64 اولهم كلاما as "کلام میں ان سے بہتر", 69 عيالا as "ارد گرد
    جمع", 114 قتلتك as "جنگ کی" (as G60 25, 66), 119, 121, 131 فزعا as
    "روتا ہوں", 139 adds "اسرار", 162 (its "آپ کے منہ" could be read as
    the Prophet's face), 168 مستقلا as "مستقل مزاجی", 183 راسه as
    "پیشانی", 187 درجة النبوة as "نبی اکرم (ص) کے ساتھ", 210 addresses
    Allah as "آپ".
  - Fixes: 111 الى الله as "آپ کے سامنے", now "خدا کے سامنے"; 108 "خدا
    لعنت کرے آپ پر جھوٹ باندھنے والے پر" (which can read as a curse on
    the Imam) rebuilt as "خدا لعنت کرے اس پر جس نے آپ پر جھوٹ باندھا",
    the pattern of 112; 212 a dropped "اے"; 158 and 184 the gloss ﴿علیؑ﴾
    written "یعنی علی (ع)"; typos "ہوکہ" (20), "خیرخو اہی" (43), "بڑاہی"
    (117), "ہیں ،اس" (136), "رہا ،ان" (166), پرودرگار (198), "اے معبود:"
    (195); (ص) added for the salawat after رسول الله in 53 and 82.
  - Merits: our English's four paragraphs, from the page's introduction
    to the three Mab'ath ziyarats and its note on al-Khidr, whose opening
    words are the page's rows 227-228. The second form's opening is given
    in Arabic, as the page gives it. "for any time" is "زیارت مطلقہ", the
    book's term. The birthday paragraph is ours (one sentence, from the
    AK17 page's title and date).
- **G60:**
  - Divided in order: 5-6, 8-9, 10-19, 20-23, 30-41, 46-47, 55-58,
    60-64, 76-79, 81-82, 87-88, 91-92, 95-100; 103 joins the Abbas
    page's rows 57-58. 30-31 divide the page's "میں گواہی دیتا ہوں کہ
    آپ کی فرمانبرداری / اور خیر خواہی کی جو آپ نے..." in order.
  - Kept as printed but loose: 25 قتلت as "جنگ کی" and 66 قتلتكم as "آپ
    سے جنگ کی"; 29 "شہید ہو گئے" (as AH2); 30 drops الوفاء; 31 خلف as
    "فرزند"; 58 معدة as "مخصوص"; 60 "ہم"; 89 رفع ذكرك as "جگہ دی"; 94
    (وانك as "بے شک"); 99 المخبتين as "خدا سے محبت رکھنے والوں"; 109
    شمل as "پریشانی".
  - Fixes: 5 adds "پر"; 11 and 27 a dropped "اور"; 54 "اور یہ کہ" for
    وأن; 76 دشموں; 108 a dropped "کہ"; 109 مٹانہ; 31 نبئ written نبیِ.
  - Merits: paragraphs 2 and 3 of our English, from the page's notes on
    al-Mazar al-Kabir and on the dua. Paragraph 1 (who Muslim ibn Aqil
    was, his death on 9 Dhul Hijjah, his shrine by the mosque) is not on
    the site and is left out.
- **G61:** 1-2 divided at علیک; 17-18 move the row's "میں" back to 17; 11
  and 17 a dropped "اور". Kept as printed but loose: 8 قبورهم as
  "ظالموں کی قبروں". Merits: the page's line on where the ziyarat is read,
  with our link to G60.
- **AK7:** tab 1 from the head page (it had no Urdu verses either), the
  Hannanah dua (tab 2) from its own page. 15-16 move "اصلاح حال کی خاطر"
  (محتسبا) to 16; 24-27 divide two rows in order; 21-22 are rebuilt
  from the row's own words in our order ("خدا کی لعنت ہو ان پر جنہوں نے
  آپ پر ظلم ڈھایا" / "اولین و آخرین میں سے"). Kept as printed but loose: 16 محتسبا as "اصلاح حال کی
  خاطر", 20 adds "آپ پر". Fixes: 3, 24 "رسولؐ خدا" written "رسول خدا
  (ص)", 7 "ابو عبدؑ اللہ" now "ابو عبد اللہ (ع)". Merits: the Hannanah
  page's introduction; "on the old road from Najaf to Kufa" is from our
  English (the page says only that it is one of Najaf's holy mosques), and
  the page's "آنحضرتؐ" for Imam al-Sadiq is "آپ".

AG18's own dua after the prayer (76-87) took G60 102-113's Urdu on
2026-12-02 (below).

Left for a human to check, in our text (not changed):
- AK17 1 says the takbir at Bab al-Salam is 3 times; the Urdu Mafatih
  (and its source) says thirty (تیس مرتبہ).
- AK19 merits: the page (the book) says Khidr's words are fitting on the
  day of the Mab'ath too, and that they are the ziyarat of the day of
  martyrdom; our English says only the latter.
- AK4 merits: both Farhat al-Ghari hadiths give the reward "for every
  step" in the book; our English (and so the Urdu) leaves that out. "being
  neither arrogant nor conceited" is the book's غير متجبر ولا متكبر.
- AK17 merits: al-Majlisi's "authentic books" and "trustworthy scholar"
  (the page: "باوثوق صحابی", companion) for Muhammad ibn Muslim.
- AK4 96 (the three takbirs) is not in this page's text of the rites.

### Urdu Mafatih al-Jinan — Madinah and Baghdad (2026-11-30)

The verses and merits of three Madinah and Baghdad ziyarats whose labels
and instructions already had Urdu, by the same workflow and conventions
as the batches above (`web_source.py duasco`, `deck_source.py align`,
each segment read against our Arabic, a row divided at the Arabic clause
boundary in order; ؐ/ؑ written (ص)/(ع), (س) for a woman, ﴿عج﴾ as (عج),
the ؒ after scholars' names dropped). A fourth, Lady Khadijah, has no
source on the site.

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| AP8 | Ziyarat of the Imams of al-Baqi (a.s.) | https://mafatih.duas.co/ziarat-imams-baqee (izn, ziyarat, farewell), https://mafatih.duas.co/ziarat-ibrahim-bin-rasool (Ibrahim), https://mafatih.duas.co/ziarat-fatima-binte-asad (Fatimah bint Asad); merits also from https://mafatih.duas.co/ziaraat-madina-intro | all 178 verses, and the merits |
| AQ2 | Ziyarat of Hamzah (a.s.) and the Martyrs of Uhud | https://mafatih.duas.co/ziarat-hamza-uhud (Hamzah, and the merits), https://mafatih.duas.co/ziarat-shuhada-uhud (the martyrs) | 135 of 136 verses, and the merits |
| AM3 | Ziyarat of the Four Deputies of Imam al-Mahdi (a.t.f.s.) | https://mafatih.duas.co/ziarat-nawab-arba (verses, merits and al-Kulayni) | 16 of 31 verses, and the merits |
| AQ5 | Ziyarat of Lady Khadijah al-Kubra (s.a.) | none: not in the Mafatih (our text is Kashif al-Ghita's Murshid al-Anam); the site's sitemap has no Khadijah or Makkah page | 0 of 26 verses, no merits |

- **AP8:**
  - The pages' Arabic matches ours throughout. Divided at the Arabic
    boundary, in order: 6-7, 11-12, 13-14, 16-17, 19-20, 21-22, 39-40,
    51-53, 54-55, 60-62, 65-66, 67-68, 70-71, 75-76, 77-78, 124-125,
    130-131, 143-145, 173-176, 178-180. Rows joined in order: 99, 100,
    126, 136-139, 154, 184.
  - Rebuilt from the rows' own words so each part sits with its Arabic:
    17-18 (the page's "ساری بزرگی کے ساتھ سب تعریف خدا کیلئے ہے" / "وہ
    بہت زیادہ پاک ہے خدا" put كثيرا's "بہت زیادہ" on the tasbih; now "سب
    تعریف خدا کیلئے ہے بہت زیادہ" / "اور پاک ہے خدا"), 147-148 (زندہ و
    مردہ after مومنین و مومنات), 189-190 ("مجھ کو بخش دے" with اغفر لي).
  - Translation memory not used where the page has its own rendering
    (93, 121, 134, 148, 150, 161, 162, 168, 171, 181, 186, 187, 190-192).
    93 is the page's singular "ایمان رکھتا ہوں" for آمنّا.
  - Fixes: "اے" restored for يا (11, 13, 159's "آپ پر", 162 "آپ پر آپ"
    for ایتها), dropped "کے" (164, "نبیوں خاتم"), "آپ" (43), "اور" for و
    (25, 36, 38, 42, 53, 57, 62, 76, 77, 84, 146, 172, 191); 66 "دور،"
    completed "دور ہو گئے"; 91 "اس کی رحمت" -> "اللہ کی رحمت"; 136
    "اور ان کے وسیلے" -> "کہ ان کے وسیلے" (ان تجعل); brackets dropped in
    59 ("[آپ کی]"); spacing in 31 and 124.
  - Kept as printed but loose: 30, 31, 33, 34 without "اے" (ايها/يا), 33
    adds "پاک" to آل (as AH2 12), 49 drops طبتم, 52 اذن ان ترفع as
    "بلند کیا", 60 and AQ2 21's "آیا کھڑا ہے/ہوں", 63 مستنقذ الهلكى as
    "خدا", 74 and 80-82 (the page reads them of the ziyarat and the
    shrine), 101 نجي as "راز", 139 مرضية as "نیک", 166 "رسول (ص) اور
    نبیوں کے خاتم" (two persons for one), 169 ولدك as "اولاد".
  - Merits: our English's paragraphs in order, from `ziaraat-madina-intro`
    (the four narrations, reordered to our English) and the al-Baqi
    page's prose (the eight-unit prayer, the farewell's sources, Bihar's
    long ziyarat, Jamia Kabira, the Monday and Tuesday ziyarats), with
    our links (G13, M3, N3, E131-E134) and without the page's book
    pointers ("جس کا کچھ حصہ ہم بعد میں نقل کریں گے", "باب اول میں").
    Kamil's "کی زیارت کرنا ضروری ہے؟" is "کی زیارت کی جائے؟", as our
    English has it. Not from the site, rendered from our English: "شیخ
    مفید نے" naming al-Muqni'ah's author, and the last line (Ibrahim's
    ziyarat in Misbah al-Za'ir).
- **AQ2:**
  - Blank: 14 (صلى الله عليه وآله بذلك). The page's row puts the salawat
    (as ؐ) and بذلك ("[اور اسے طرح]") with 13, which takes the whole row
    as "اور اسی طرح حضرت رسول (ص) کی قربت کے لئے".
  - The separate salawat 3, 9, 46 and 90 take the corpus's published
    "خدا رحمت کرے ان پر اور ان کی آل (ع) پر" (translation memory: G1, G2,
    AH2); the page folds them into the name as ؐ, so 2 and 8 drop the
    (ص). 9's salawat is not in the page's Arabic at all.
  - Divided at the Arabic boundary, in order: 7-8, 28-29, 33-34, 35-36,
    56-57, 58-59, 61-62, 71-72, 79-80, 85-86, 92-93, 94-95 (Hamzah);
    105-106, 107-108, 113-114, 124-125, 126-127, 129-130 (the martyrs).
    Rebuilt from the row's own words: 115-116 (خوشنودی and مہربانی each
    with its مقام) and 136-137.
  - Memory not used where the page has its own (11, 43, 66, 73, 103,
    119).
  - Fixes: 117 restores الصديقين ("صدیقوں"), which the page drops; 28
    مخزون -> محزون; brackets dropped in 12 ("[خدا کی قربت کے لیے]") and
    13 ("[اور اسے طرح]", now "اسی"); "اور" for و in 8, 59, 62, 71, 110,
    112, 122; 83 "ہو نے"; 89 "چچاکی قبرکی"; 104's ﴿سلام ان پر اور ان
    کی آلؑ پر﴾ as "(سلام ان پر اور ان کی آل پر)".
  - Kept as printed but loose: 12 drops بزيارتك, 17 مثلي ("یقینی ہو
    چکی ہے"), 24 اتيت as "لایا ہوں", 47 drops سخطك ومقتك and makes it
    "مجھ کو پناہ ملے", 50 adds "ملامت", 61 "گویا" for فقد, 75 drops
    عبرتي, 85 اتعبت بدني as "تنگی و سختی اٹھائی", 88 آثرت ما عندك على
    نفسي as "اپنے لئے وہ پسند کیا", 99 "عبد اللہ (ع)" (the page's ؑ),
    131 drops الله in سلام الله.
  - Merits: the page's prose in our English's order, without "مؤلف کہتے
    ہیں" and with "اس حقیر نے" as "شیخ عباس قمی نے"; Fatimah's verse
    (اذا مات يوما ميت...) given in its Urdu inside her words; typos
    "کر رہیں ہیں", "جاتیں تھیں". The last line (Shawwal 3 AH, the 15th
    of Shawwal) is not on the page; rendered from our English with the
    calendar's "جنگ احد".
- **AM3:**
  - Blank: 1-15, the salutations on the Prophet and the Imams. The page
    gives them only as an instruction in prose ("سب سے پہلے رسولؐ اللہ پر
    سلام بھیجے ... یہاں تک کہ امام العصرؑ پر سلام بھیجے"), and no shipped
    Urdu has these Arabic lines.
  - 31-32 divided at يا حجة المولى.
  - Fixes: 17 "اے" restored; 22 پہنچانتے; 30 "ان کے دشمنوں" -> "اس
    کے دشمنوں" (اعدائه, Allah's).
  - Kept as printed but loose: 20 خالفت عليه as "ان کے نام پر غلط بات
    نہ کہی", 21 انصرفت سابقا as "رہبر و رہنما بنے", 25 ما امكنك as
    "ثابت قدم ہیں", 27 "غرضیں".
  - Merits: the page's prose in our English's order, without "مؤلف
    کہتے ہیں" or its pointer to read Hadiyyat al-Za'irin, the "اتنی
    مقدار کافی ہے" sentence or "ہم نے" (now "شیخ عباس قمی نے"). Typos
    دمیان, "فیض خاص کرنے" (now "فیض حاصل کرنے"), "حاجت" (now "حاجات").
    Not from the site, rendered from our English: that the tombs are
    near one another in Baghdad, and Ibn al-Athir counting al-Kulayni
    the reviver of the third century as Imam al-Reza of the second.
- **AQ5:** nothing done. If a published Urdu of Murshid al-Anam's
  ziyarat turns up, its 26 verses and merits are open; 26 would take the
  memory's "خدا درود بھیجے آپ پر، خدا کی رحمت ہو اور اس کی برکات ہوں۔".

Left for a human to check, in our text (not changed):
- AP8 9's English "Your statuses" is capitalised for مقامكم (the
  Imams', not Allah's).
- AP8 5 الْمُضْعَفُ; the page (and Arabic Mafatih) have الْمُضْعِفُ.
- AQ2 14 joins the salawat with بِذٰلِكَ, which belongs to 13
  (متقربا الى رسول الله ... بذلك); splitting off بذلك would let 13 carry
  the page's whole row.
- AQ2 9's صَلَّى اللّٰهُ عَلَيْهِ وَاٰلِهِ (after ونصحت رسول الله) is not
  in the page's Arabic (Mafatih row: وَجُدْتَ بِنَفْسِكَ، وَنَصَحْتَ رَسُوْلَ
  ﷲِ).
- AQ2 49 وَتَشْغَلُ; the page has the passive وَتُشْغَلُ.
- AM3 27 and 33 end with a stray "." in the Arabic.

### Urdu Mafatih al-Jinan — B6's Majlisi izn and AG18's dua (2026-12-02)

The verses left over from the Karbala and Najaf batches, by the same
workflow and conventions (`web_source.py duasco`, each row read against our
Arabic). ؐ written (ص).

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| B6 | Izn-e-Dukhool (Permission to Enter) | https://mafatih.duas.co/izn-dukhool-common (second izn, rows 27-75) | the Majlisi tab's one verse (26); every segment of B6 now has Urdu |
| AG18 | Ziyarat of Hazrat Abbas (a.s.) — Karbala | https://mafatih.duas.co/ziarat-abbas (rows 56-68), as G60 102-113 | the dua after the prayer, 76-87 (12 verses) |

- **B6:**
  - Our Majlisi izn is a single verse (26: one Arabic line, one English
    paragraph), so the page's 49 rows, which match our Arabic clause for
    clause in order, are one Urdu paragraph, with sentence breaks where
    the Arabic's sentences end. Nothing blank, nothing divided.
  - Kept as printed but loose: معالم زكيتها as "یہ مقام نصیحت ہے جسے تو
    نے چمکایا"; فطر المكلفين as "اہل دین"; ما ارأفك as "بڑی محبت کرتا
    ہے"; حكام glossed (انبیاء); لو كان حاضرا في المكان as "اگرچہ وہ کسی
    جگہ محدود نہیں ہے" (a reading of the counterfactual, not our English's
    "as if He is present therein"); الذي اجرانا على عوائده الجميلة في
    الامم السالفين as "سابقہ امتوں سے خوب تر نعمتوں سے نوازا" (better than
    the past nations, not as with them); كما وجب لوجهك البقاء السرمدي as
    "اپنی ذات میں ہمیشہ ہمیشہ کا جلوہ رکھا"; بخشوع المهابة as "اپنی
    ہیبت سے"; يوم الاعراف as "روز قیامت".
  - Fixes: وفقنا (row 61) was "توفیق دی", past, now "توفیق دے", the
    request; typo ہوی (41); کیلیے/کیلئے written "کے لیے" (31, 32, 68);
    ﴿انبیاء﴾ written (انبیاء); "جن وانس", "علم ودانش", "زمین وآسمان"
    spaced; محمدؐ و آل محمدؐ (75) written (ص).
- **AG18:** 76-87 are G60 102-113's Urdu unchanged (the same dua, our
  Arabic line for line; G60's fixes to the page's rows 63-65 carried
  over). Kept as printed but loose, as in G60: 83 شمل as "پریشانی".
  The rest of AG18's verses still have no Urdu.

### Urdu Mafatih al-Jinan — Kazimayn, the rest (2026-12-02)

The rest of AH9's verses, and the merits of AH9 and AH2, by the same
workflow and conventions as the Kazimayn batch above (`web_source.py
duasco`, `deck_source.py align`, each segment read against our Arabic, a
row divided at the Arabic clause boundary in order).

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| AH9 | Ziyarat Common to Imam al-Kazim & Imam al-Jawad (a.s.) | https://mafatih.duas.co/ziarat-kazmain-common (the second ziyarat, rows 8-30, is 1-30; the first, rows 1-7, is 34-42); merits from https://mafatih.duas.co/ziarat-kazmain-merits, the introductions of ziarat-imam-kazim and ziarat-kazmain-wida, and https://mafatih.duas.co/ali-baghdadi-story | the 38 verses, so all of AH9; and the merits |
| AH2 | Ziyarat of Imam Musa al-Kazim (a.s.) | the introductions of https://mafatih.duas.co/ziarat-imam-kazim and https://mafatih.duas.co/ziarat-imam-kazim-2 | the merits |

- **AH9:**
  - The page's Arabic matches ours throughout.
  - Divided at the Arabic clause boundary, in order: 6-7, 8-9, 10-11
    (محتسبين "ہوشمندی سے" goes to 11 with its Arabic), 14-15, 16-17,
    21-22, 25-26, 38-39, 40-41.
  - Kept as printed but loose: 3 "آپ زمین کی تاریکیوں میں دو نور ہیں"
    drops "of Allah" (نوري الله); 2 and 24 حجتي as "حجت خدا"; 5
    استودعتما as "دیا گیا"; 11 محتسبين as "ہوشمندی سے" and اتاكما
    اليقين as "شہید ہو گئے" (both as in AH2); 13 ولايت as "محبت"; 27
    لسان صدق as "سچ کہنے والا", and "ان دونوں" for a plural اوليائك; 37
    بدا لله في شانه as "جن کی شان خدا نے ظاہر فرمائی". The و the page
    drops at the head of 5, 6, 7, 8, 9 and 28 is left out, as in AH2.
  - Fixes: 20 "دنوں" now "دونوں"; 34 ولئ written ولیِ.
  - Merits: our English's four paragraphs. Where the page and our English
    differ the English is followed: the mocker tells the woman her son
    "will die" in prison (page: "مر گیا ہے", has died) and is not called
    a Hanbali; Imam al-Naqi's answer is "this one is more comprehensive
    and greater in reward" (page: "لیکن ... اجر و ثواب بھی بہت زیادہ
    ہے", without أجمع); the Prophet and Amir al-Mu'minin are two reports,
    as in our English. Hajj Ali al-Baghdadi's story is our English's
    summary in the story page's own words (سید جلیل، سبز عمامہ، شب
    جمعہ، وکیل، مالِ امام for the khums, ضامن...). G6 is linked by its
    Urdu title, زیارت وارثہ.
- **AH2:** the merits' "for visiting the Imam in Baghdad" is "بغداد میں",
  as our English (and the Arabic ببغداد); the page has "کاظمین میں".

Not on mafatih.duas.co: the Makkah ziyarats AQ6 (Abd Manaf), AQ7 (Qasim)
and AQ8 (the Hijr), and the Baqi' graves AP15-AP21. The Madinah section
(https://mafatih.duas.co/madina) lists 14 pages and none is for them; of
those, ziaraat-madina-intro, wazaef-zawaar-madina and ziarat-imams-baqee
were read and have no text for Abbas ibn Abd al-Muttalib, Aqil, the Prophet's wives, daughters or
aunts, Isma'il ibn Ja'far or Halimah; the Mafatih does not carry them, so
their Urdu needs another source.

### Urdu Mafatih al-Jinan — Mada'in and Samarra merits (2026-12-02)

The Imam's words at Taq Kasra and the merits of the Mada'in and Samarra
entries, by the same workflow and conventions as the batches above
(`web_source.py duasco` for the rows, each row read against our Arabic;
the merits are the pages' prose adapted to our English paragraph by
paragraph, our links kept). ؐ/ؑ written (ص)/(ع), (س) for a woman, ﴿عج﴾
as (عج), ؒ and ؓ dropped, ﴿…﴾ glosses written (…), کیلئے written "کے لیے".

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| AJ3 | Prayer at Taq Kasra — Mada'in | https://mafatih.duas.co/eewan-kisra-visit (rows 6-8) | the Imam's words, 8-10, and the merits; 5 is the only segment still blank |
| AJ2 | Ziyarat of Salman al-Farsi | https://mafatih.duas.co/ziarat-salman-farsi (introduction), https://mafatih.duas.co/ziarat-huzaifa-yamani | the merits |
| AL1 | Combined Ziyarat of Imam al-Naqi & Imam al-Askari — Samarra | https://mafatih.duas.co/ziarat-imams-samara (the closing note), the introduction of https://mafatih.duas.co/ziarat-imam-naqi, https://mafatih.duas.co/ziarat-syed-hussain-merits | the merits |
| AL5 | Ziyarat of Imam Ali al-Naqi — Samarra | the introduction of https://mafatih.duas.co/ziarat-imam-naqi | the merits |
| AL11 | Ziyarat at the Holy Sardab — Samarra | https://mafatih.duas.co/samara-basement-adaab, the introductions of https://mafatih.duas.co/ziarat-hujjat-2, https://mafatih.duas.co/ziarat-hujjat-3 and https://mafatih.duas.co/dua-nudba | the merits |

- **AJ3:**
  - 8-10 are the page's rows 6-8 unchanged; the page's Arabic matches
    ours (row 8 has تَحُلُّ where we have تَحِلُّ).
  - Kept as printed but loose: 8 فاصبحوا موروثين as "پھر وراثت چھوڑ
    گئے"; 10 اياكم as "اس لیے کہ تم ... نہ کرو" (reads on from 9 rather
    than as a warning).
  - 5 (Ad-Dukhan 28) stays blank: the shipped 4 already joins 27 and 28,
    as the corpus's Quran Urdu does (not changed here).
  - Merits: the page's prose in our English's three paragraphs. Where
    the page and our English differ the English is followed: the prayer
    is "مستحب" (page: "ضروری"); "ساسانی بادشاہ کسریٰ اول" and "صحن" are
    from our English; Dalaf "ابن بجیر" as our English (page: بحیر); the
    Imam asks Dalaf to come along (page: "آپ بھی چل پڑے"); "اے میرے مولا
    و آقا" for "my master and chief" (page: "اے میرے مولا"); the poem is
    the page's first half with "گویا ان کا وقت مقرر تھا" for "as if they
    had kept an appointment" (page: "اس کا مطلب یہ ہے کہ ان کا وقت مقرر
    تھا جو گزر گیا"), and its Arabic is left out, as in our English. The
    opening "مؤلف کہتے ہیں" and Khaqani's Persian verses are left out.
- **AJ2:**
  - Merits: our English's seven paragraphs from the two pages. Where
    they differ the English is followed: "خاندان نبوت میں شمار فرمایا"
    for the page's "مسلک اہل بیت و نبوت سے وابستہ ہیں"; Imam Ali
    "likened" him to Luqman (page: "لقمان حکیم قرار دیا"); المتوسمين
    glossed "نشانیوں سے پہچان لینے والوں" (page: "ایمان و جنت کے لیے
    نشان زدہ افراد"); "جنت کے تحفے" (page: "میوے"); "خدا اور اس کا رسول
    (ص)" love him (page: only the Prophet); verses revealed for him "اور
    ان جیسوں"; Gabriel's message adds "لوگوں کے انساب" (not on the page);
    "خدا کے مخزون و مکنون علم کا وہ حصہ" (page: "اسرار الٰہی"); "ایک ہی
    رات میں" from our English, "معجزانہ طور پر" and "ان گنت" left out;
    the page's "یہاں ہم نے ... کافی ہیں" left out. The four forms: our
    English makes the first the one Tusi records in Tahdhib, the page
    the fourth (see below). Hudhayfah: "visiting him is also recommended"
    (page: "لازماً"), "beside Salman's" from our English; the caliph
    "would not pray over a dead body unless Hudhayfah was there" (page:
    Hudhayfah stayed away from a hypocrite's funeral and the caliph
    followed him); the Imam wrote "to him and to the people of al-Mada'in"
    (page: only the people); he died before the army "reached Kufa"
    (page: "مدائن آمد سے قبل"), with "اہل جمل" and "بصرہ" from our
    English. His will: "pray as one bidding farewell to this world" (page:
    "یہ تصور کر کہ یہ تیری آخری نماز ہے"). The mosque: "the reason is not
    known: perhaps he built it or prayed in it" (page: he built it and
    prayed in it); "تحیت مسجد" left out. Typos: سلمانؐ for سلمانؓ,
    بزگوار, مردتھے.
- **AL1:**
  - Merits: the closing note of the combined ziyarat (paragraph 1), the
    introduction of Imam al-Naqi's ziyarat (2) and the merits of al-Husayn
    son of Imam al-Naqi (3). Where they differ the English is followed:
    the door was "sometimes" shut (page: "اکثر اوقات"); the window in the
    wall "گلی کی طرف" (page: "سامنے کی دیوار"); "گنبد، روضہ اور ایوان"
    (page: "گنبد، محراب اور کشادہ ایوان"); "if the pilgrim has the time"
    (page: "اگر ... آمادہ ہو"). The page's account of the hadith on the
    window, and of where the mosque stood, are left out, as in our
    English. Lady Narjis and Lady Hakimah's sentence, and "with other
    descendants of the Prophet", are not on these pages; they follow our
    English (AL8 and AL9 say the same).
- **AL5:** the introduction's second paragraph. "نماز زیارت کے بعد کی
  دعا" for the page's "مخصوص دعا", and "اگرچہ اس سے کتاب طویل ہو گئی"
  from our English (not on the page); "for the excellence of their
  content" kept as the page's "فوائد اور کثیر ثواب کے پیش نظر". Typo:
  مصباح الزائرین, now مصباح الزائر.
- **AL11:**
  - Merits: paragraphs 5-10 from the pages: Ibn Tawus's six ziyarats and
    the four things attached to his Sardab chapter (dua-nudba's
    introduction), the Sardab's history, the doors and the permissions,
    and the Ihtijaj report (samara-basement-adaab). The page's bracketed
    aside on the stairs, "اور اس کی وجہ یہ ہے کہ" before Dunbuli, the
    Arabic incipits of the two permissions and "استقراء" are left out, as
    in our English; "حرم اور سرداب اب دو الگ الگ قبوں کے نیچے ہیں" and
    "دونوں اماموں" for عسکریین follow our English.
  - Paragraphs 1-4 are the old per-tab source notes. 3 takes "اسے سید ...
    ابن طاؤس نے نقل کیا ہے" from ziarat-hujjat-3 and 4 "علمائے حق نے
    معتبر کتابوں" from ziarat-hujjat-2; 1 (the book Rabi' al-Anam) and 2
    (Majlisi's old copy, Bihar 102:115) are not in the Mafatih and are
    rendered from our English, as G60's last line was.

Left for the owner, in our text (not changed):
- AJ2 merits, paragraph 4: our English says the first form (the one
  given) is also in Tusi's Tahdhib; the Urdu page says the fourth, given
  in Hadiyyat al-Za'irin, is the one "شیخ نے تہذیب میں نقل کیا". The
  Urdu follows our English; check the Arabic/Persian Mafatih and correct
  whichever is wrong.
- AJ3 merits: Dalaf's father is Bujayr in our English, بحیر on the page
  The Urdu follows our English; check the Arabic.
- AJ2 merits: Hudhayfah died before the Imam "reached Kufa" in our
  English, before the army reached al-Mada'in on the Urdu page.
- AL11 merits, paragraph 3 calls Ibn Tawus's ziyarat "the first
  ziyaarat of Imam-e-Zamaan in the Holy Cellar", but it is the entry's
  third tab (and the Mafatih's third); paragraphs 1-4 read as notes left
  from the old entry and could be folded into the later paragraphs. If
  the owner rewrites them, the Urdu's 1-4 follow.
- AL11 merits 1-2 are the only Urdu here with no published source; if
  the owner wants none, delete those two paragraphs from the Urdu merits.

### Urdu Mafatih al-Jinan — AP2, the Prophet's ziyarat (2026-12-02)

The verses and merits of AP2, whose labels and instructions already had
Urdu, by the same workflow and conventions as the batches above
(`web_source.py duasco`, each row read against our Arabic, rows joined in
order where our verse is longer; ؐ/ؑ written (ص)/(ع)).

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| AP2 | Ziyarat of the Holy Prophet (s.a.w.a.) | https://mafatih.duas.co/ziarat-rasoolullah (rows 1-44: the ziyarat, Imam al-Sadiq's words, the verse, maqam Jibra'il), https://mafatih.duas.co/ziarat-madina-wida (rows 1-12: both farewells); merits from https://mafatih.duas.co/ziaraat-madina-intro, the prose of those two pages and https://mafatih.duas.co/qasida-azariya | all 15 verses, so every segment of AP2; and the merits |

- **AP2:**
  - The pages' Arabic matches ours throughout. Our verses are long, so
    the rows are joined in order: 6 (rows 1-10), 8 (11-38), 11 (39-40),
    13 (41-42), 22 (43-44); in the farewell, 26 (rows 2-3), 32 (9-10) and
    34 (11-12). Nothing divided, nothing blank.
  - 4 (اللّٰه أكبر, a hundred times) is printed untranslated on the page;
    it takes the corpus's "خدا بزرگ تر ہے" (translation memory: AE3).
    25 is the page's "اے اللہ کے رسول", not the memory's "خدا کے رسول".
  - Kept as printed but loose: 8 حتى اتاك اليقين as "یہاں تک کہ آپ کو
    اطمینان ہو گیا" with بالحكمة والموعظة الحسنة as its object ("اپنی پُر
    حکمت تبلیغ ... پر"; 6 has the same Arabic as "آپ کا وصال ہو گیا"); 8
    صفيك and صفوتك both "منتخب"; 8 وآته الوسيلة من الجنة as "ان کو جنت کی
    طرف وسیلہ بنا"; 11 هداك as "آپ کو ہادی بنایا"; 22 كريم as "مہربان"
    and ان ترد علي نعمتك as "مجھے اپنی نعمت عطا فرما"; 26 استرعيك as "آپ
    کی حرمت کا خیال رکھے".
  - Fixes: "اور" for و (8: rows 12, 15, 37); typos "عبد االلہ" (row 14),
    "پربسنے" (25), "فرمایاہے" (33), "برگذیدہ" written "برگزیدہ" (28),
    "عزت وتکریم", "اولین وآخرین" spaced; 29 "وفات دے" completed "وفات دے
    دی"; 8's Quran 4:64 put in quotation marks; 32 drops the page's ؐ
    after محمد and رسول, since the Arabic's salawat follows in the same
    verse (as AQ2 2 and 8); آلؑ written "آل (ع)".
  - Merits: our English's eleven paragraphs in order. The first five are
    `ziaraat-madina-intro`'s first three paragraphs, with Abu al-Salt's
    narration reordered to our English (the two verses, linked to A8 and
    A52, before the Prophet's saying) and the page's "سائل کا خیال یہ
    تھا" / "لہٰذا اگر اس کا کوئی ایسا مطلب ہے..." condensed to our
    English. Where the page and our English differ the English is
    followed: Imam al-Sadiq's "let him seal his hajj by visiting us"
    ("ہماری زیارت"; page: "حضرت رسولؐ کی زیارت"); Imam Ali's "Complete it
    at the graves..." as its own command (page: "تمہیں حکم دیا گیا ہے کہ
    ان مقدس ہستیوں کی زیارت کیلئے جاؤ"); the Eid narration's "to those
    with him" ("اپنے ساتھیوں سے", not on the page) and its reason, "we
    greet ... from near" (page adds "زیارت کرتے ہیں اور"); "the Imam" kept
    as the page's "امام معصوم (ع)" without "آپ کے وارث حقیقی". The minbar
    hadith, the thousand prayers and maqam Jibra'il are
    `ziarat-rasoolullah`'s prose; "my minbar is situated at one of the
    gates" is "ایک دروازے پر ہے" (page: "ایک دروازہ ہے"). The page's
    maqam Jibra'il sentence ("اجازت لیا کرتے تھے") is kept as printed; it
    says where Gabriel asked permission, which is the Mafatih's sense
    (كان مقامه إذا استأذن), not quite our English's "used to stay after
    he would ask permission". The qasida paragraph is `qasida-azariya`'s
    introduction (the wish to swap the poem into his record for al-Jawahir
    into al-Uzri's), with "شیخ محمد حسن جواہری" as our English names him.
    Not from the site, rendered from our English: "شیخ عباس قمی لکھتے
    ہیں" opening the first paragraph, the Misbah al-Mutahajjid line (the
    page has only "شیخ نے مصباح میں فرمایا ہے" before the minbar acts),
    and the farewell line (from the farewell page's "امام جعفر صادقؑ نے
    یونس بن یعقوب سے فرمایا کہ اس طرح کہو").
  - The site's other Madinah pages (`ziarat-rasoolullah-distance`, `-juma`,
    `salawat-rasool-by-imam-ali`, `wazaef-zawaar-madina`, `madina-masajid`)
    are AP5's and AP12's, not AP2's. `wazaef-zawaar-madina` puts a prayer
    in the Mosque at ten thousand, where AP2's English and
    `ziarat-rasoolullah` say a thousand; AP2 follows its own page.

Left for a human to check, in our text (not changed):
- AP2 8 وَنَجِيْبِكَ; the page has وَنَجِیِّكَ, and our English "Your
  Confidant" translates نجيّ, not نجيب. The page's Urdu "برگزیدہ" fits
  نجيب.
- AP2 8 فَبَلَغَ اللّٰهُ بِكَ; the page has فَبَلَّغَ (our English "exalted you" reads it so).
- AP2 8 ذُنُوْبِيً has a stray tanwin on the ي (ذُنُوْبِيْ).
- AP2 merits, maqam Jibra'il: our English "used to stay after he would
  ask permission" could read "this was his place when he asked permission
  to come to the Holy Prophet"; the Urdu already says the latter.

### Urdu Mafatih al-Jinan — Karbala: AG18, AG1, AG14 (2026-12-02)

The rest of AG18's verses, AG1's greeting, and the merits of all three, by
the same workflow and conventions as the batches above (`web_source.py
duasco`, each row read against our Arabic, a row divided at the Arabic
clause boundary in order). ؐ/ؑ written (ص)/(ع), (س) for Lady Fatimah;
نبئ written نبیِ.

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| AG18 | Ziyarat of Hazrat Abbas (a.s.) — Karbala | https://mafatih.duas.co/ziarat-abbas (rows 1-55, 69-112; its introduction and the note after row 55 for the merits) | the 122 verses besides 76-87, so every segment of AG18; and the merits |
| AG1 | Merits of Visiting Imam Husayn (a.s.) | https://mafatih.duas.co/ziarat-imam-hussain-merits and https://mafatih.duas.co/ziarat-imam-hussain-times (the merits); the greeting's two lines from https://mafatih.duas.co/ziarat-ashoora (row 4) and https://mafatih.duas.co/ziarat-imam-hussain-3 (row 16) | the greeting (2-3), so every segment of AG1; and the merits |
| AG14 | Ziyarat Warith — Karbala | the prose of https://mafatih.duas.co/ziarat-warisa and https://mafatih.duas.co/additions-ziarat-warisa | the merits |

- **AG18:**
  - The page's Arabic matches ours word for word, apart from our 9's صلى
    الله عليه وآله (the page puts a ؐ in its Urdu). It is not G60's text:
    57 of AG18's 134 verses share their Arabic with G60 (Muslim ibn
    Aqil's ziyarat is modelled on this one), but G60's Urdu came from the
    Muslim page, which words them differently (only 16 identical,
    12 of them the dua 76-87). So AG18 follows its own page, and the
    template's translation-memory fills from G60 were replaced.
  - 74 (the opening salutation repeated, which the page prints in Arabic
    only with "....." after the Shaykh's note) takes the page's own row
    28, as 39.
  - Divided at the Arabic clause boundary, in order: 2-3, 7-9 (rows 6-7:
    "میں گواہی دیتا ہوں آپ کی اس اطاعت، تائید، / وفاداری اور خیر خواہی
    پر / جو آپ نے نبیِ اکرم (ص) کے جانشین سے کی ہے"), 10-13, 14-15,
    16-17, 18-19 (rows 12-13), 22-23, 27-28 (rows 20-21: "آپ کا مہمان
    ہوں" goes to 27 with وافدا اليكم), 29-30, 31-32, 33-34, 44 (rows
    33-34 joined), 50-51, 53-54, 59-60, 63-64, 67-68, 69-70, 71-72,
    92-93, 95-96 (rows 74-75), 101-102, 105-106 (rows 83-84: "(ایسے عمل
    جو) بڑے اجر و ثواب" goes to 105 with الثواب الجزيل), 108 (rows 86-87
    joined), 111-112, 113-114, 116-117 (rows 93-94), 119-120, 123-124,
    128-129, 134-135.
  - 128-129: the page folds صلى الله عليه وآله into a ؐ; 129 takes the
    page's own words for it elsewhere ("خدا رحمت کرے ان پر اور ان کی آل
    (ع) پر", as AK4 52 and 150), and 128 drops its (ص).
  - Kept as printed but loose: 5 الزاكيات الطيبات as "بہترین رحمتیں"; 6
    ابن as "نور چشم"; 7 التصديق as "تائید"; 13 المهتضم as "جن کو تنگ کیا
    گیا"; 19 احتسبت as "خیر خواہی کی"; 36 (من الكافرين as "میرا کوئی تعلق
    نہیں"); 37 قتلتكم as "جنگ کی" (as G60 66); 43 adds "رحمت ہو"; 44-45
    مضيت as "جان دی"; 57-61 in the past tense (as the page); 62 حشرك as
    "ساتھ رکھے گا"; 71 المخبتين as "اہل حق"; 95 glosses اخيك as "برادر
    حسین (ع)"; 107 درجة آبائك as "ان بزرگوں کے مقام"; 113-114 drop بهم;
    121 اهل التقوى as "بچانے والا"; 123 استرعيك as "آپ کا التفات چاہتا
    ہوں"; 134-136 put the deathbed clauses as "اس وقت جب میری موت واقع
    ہو تجھ پر ایمان ... اور میرا یقین ہو".
  - Fixes: 92 "ایمان میں سے ان سے" now "ایمان میں ان سے"; 98 a dropped
    "اور"; 123 التفاف (typo) now التفات; 136 drops the page's "ان سب پر
    سلام ہو", which our Arabic (and the page's) does not have; spacing
    typos "پرحاضر" (53), "پرجس" (98), "آل محمدپر" (133, now with its
    (ص)), "پررحمت" (139); "کیلئے" written "کے لیے" (44).
  - Merits: our English's three paragraphs. The first is the page's
    introduction (Ibn Qulawayh's narration), its "یوں کہو:" ending "یہ
    کلمات کہو۔"; the second our English's one line on Ibn Tawus and al-Mufid,
    in the words of the page's note after row 55; the third links AG19 by
    its Urdu title, حضرت عباس (ع) کی قدر و منزلت. The page's "فضائل جناب
    عباسؑ" paragraph (Imam al-Sajjad's words on his two wings) belongs to
    AG19 and is not used here.
- **AG1:**
  - 2-3 (the greeting from far away, which the times page prints in
    Arabic only): 2 is the Urdu Mafatih's own for the same line at the
    head of Ziyarat Ashura ("آپ پر سلام ہو اے ابا عبد اللہ"), 3 its own
    in the third Husayn ziyarat and the adab page. The translation memory
    offered G4's "اے ابو عبد الله الحسین (ع)", which adds الحسین.
  - Merits: our English's nineteen paragraphs - the first sixteen from
    the merits page (its last sentence pointing to the special ziyarats is
    left out, as our English has "impossible to contain"), the last three
    (**خاص مواقع۔**, the time narration and **دور سے۔**) from the times
    page, without its pointers to Hajj Ali al-Baghdadi's story and to the
    "absolute ziyarat"; Y7 is linked by its Urdu title, 3 شعبان. Where the
    page and our English differ the English is followed:
    - "equal to hajj, umrah and jihad": the page adds "بلکہ اس سے بھی کئی
      درجے افضل", left out;
    - the angels who see the visitor off are "یہی فرشتے" (the page: "اتنے
      ہی فرشتے", as many);
    - the Resurrection Day paragraph gives our English's reason ("کیونکہ اس
      دن امام حسین (ع) بے پایاں فضل و نعمت کا سرچشمہ ہوں گے"); the page's
      is "ان کی عزت وتکریم کو دیکھ کر", seeing the visitors' honour;
    - "through authoritative chains" (معتبر اسناد) is ours; the page has
      none;
    - in Imam al-Sadiq's dua: "ordered us to convey His Message" is "ہمیں
      اپنا پیغام پہنچانے کی ذمہ داری سونپی" (page: "ہمیں علوم نبوت
      دیے"); "enraging our enemies. All that because they have intended
      Your pleasure" is "ہمارے دشمنوں کو غیظ دلانے آئے ہیں، اور اس سے وہ
      تیری خوشنودی چاہتے تھے" (page: "جس کے باعث ہمارے دشمن ان کے دشمن ہو
      گئے، حالانکہ وہ ... تیرے پیغمبرؐ کو راضی و خوش کرنا چاہتے تھے");
      "award them on behalf of us with ... Your pleasure" is "ہماری طرف سے
      اپنی خوشنودی" (page: "ہماری خوشنودی"); "in the best way" (بہترین
      نگہبان) and "all your created beings, strong or weak ... Satanic men
      and jinn" are added; "the best of what they hoped ... in their
      estrangement and in their homelands" is our English's (page: "اس سے
      کہیں زیادہ ... جس کی وہ تجھ سے امید رکھتے ہیں"); "they have
      preferred us to their sons, family and relatives" is its own sentence;
    - "May Allah accept me as ransom for you!" is added to Mu'awiyah's
      first reply, in the page's words from his second;
    - his birthday is "آپ کی ولادت کا دن (3 شعبان)" (page: "آپ کی ولادت
      کی رات", the night); the dates in brackets are ours; "his tomb"
      (قبر) where the page has "امام حسینؑ پر";
    - "visiting him is the best of deeds" is "بہترین عمل" (page: "ایک
      عمل خیر");
    - Sadir's answer is "perhaps once a year" (page: "کچھ سال ایسے تھے جن
      میں میں نے زیارت کی ہے"), and "five times a week, or once a day"
      is "ہفتے میں پانچ مرتبہ یا دن میں ایک مرتبہ" (page: "ہر جمعہ کو
      پانچ مرتبہ اور دن میں ایک مرتبہ"); the page's four questions
      (day, week, month, year) are one, as in our English; Ibn Abi Umayr
      is left out of Hisham's chain, as in our English.
  - Typos fixed: فضلیت (twice), "سابقہ امت" (امتوں), "پیغمبر اوصیاء"
    (a comma), کیلئے. "اے معاویہ ابن وھب" is "اے معاویہ", as our English.
- **AG14:** merits, our English's five paragraphs:
  - "Ghusl" and "Short steps" from the Warith page's instructions on the
    Euphrates and on walking; "Ghusl" leaves out the chain (Imam al-Sadiq
    from his father, from his father, from the Prophet), as our English
    does; "Short steps" leaves out "for every step" (ایک ایک قدم کے بدلے)
    and has "لکھے گا" for "shall record", as our English.
  - 13:4 is quoted from the Urdu Quran (A17 4), up to "ترجیح دیتے ہیں"
    as our English; the page cites it as سورۃ النحل، آیہ 4.
  - The last two from the additions page: G6 linked by its Urdu title,
    زیارت وارثہ; "بلند پایہ" added for our "most sublime"; متعبر (typo)
    is معتبر. The closing line's Urdu is the Warith page's own row 129; the
    added lines are given in Arabic only, as the page gives them. Shaykh
    al-Nuri's verdict is our English's one sentence in the page's words
    (without his story of the student and the Mafatih's long digression on
    Dua Mujir, Jawshan and Dua Hubbi, which our English does not have).

Left for a human to check (not changed):
- AG1 merits, the Resurrection Day paragraph: our English says all will
  wish to be among the visitors "because Imam al-Husayn shall be the source
  of inestimable favor"; the book (and the page) says it is for the honour
  they see the visitors given.
- AG1 merits, Sadiq's dua: our English's "the best of what they have hoped
  for in their estrangement and in their homelands" - the book's أفضل ما
  أمّلوا منك في غربتهم عن أوطانهم is "in their being away from their
  homelands".
- AG1 merits: the book (and the page) has the night of his birth among the
  occasions; our English has "his birthday (3 Sha'ban)".
- AG14 merits: as AK4's, our English leaves out "for every step".

- Tooling: `web_source.py duasco` silently skips rows whose Arabic has too few vowel marks; this batch checked its row counts with a parser of its own.

### Urdu for AL11 tab 1 (2026-12-02, later)

The verses of AL11's second tab, "Second Ziyarat at the Sardab" (340-571),
whose label and instructions already had Urdu, by the same workflow and
conventions as the batches above (`web_source.py duasco`, `deck_source.py
align`, each segment read against our Arabic, a row divided at the Arabic
clause boundary in order). ؐ/ؑ written (ص)/(ع), کیلئے written "کے لیے".

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| AL11 | Ziyarat at the Holy Sardab — Samarra | https://mafatih.duas.co/ziarat-hujjat-2 (rows 1-168, all of them; the scraper's 168 rows match the page's numbering with no gap) | 226 of tab 1's 227 verses (342-571 but 555); with the 5 lines already done, 231 of the tab's 232 segments |

- **AL11 tab 1:**
  - The page's Arabic matches ours row for row (but 521, below). Rows 1-98 are the gate
    (342-477), 99-149 the Sardab (481-544), 150-168 the hall (546-571).
  - Blank: 555 (وَزِيَارَةِ اَبِيهِ وَجَدِّهٖ). The page's row 156 reads it
    as a statement, "کہ میں نے ان کے باپ دادا کی زیارت بھی کی ہے" (for I
    have visited his father and grandfather too), where it is a second
    object of لا تقطع اثري (do not cut off my trace from his shrine and
    from visiting his father and grandfather). 554 takes the rest of the
    row.
  - 479 (the Bismillah before going down) is printed in Arabic only, in
    the page's instruction; it takes the corpus's Quran Urdu, "عظیم اور
    دائمی رحمتوں والے خدا کے نام سے" (translation memory), as AP2 4 took
    the memory's takbir.
  - Translation memory not used where the page has its own rendering
    (342, 351, 358, 452, 457, 458, 471, 473, 482, 484, 537, 543, 544).
  - Divided at the Arabic clause boundary, in order: 342-343, 351-352,
    353-354, 358-359, 361-362, 367-368, 369-370, 371-372, 375-376,
    383-384, 386-387, 388-389, 390-391, 392-393, 394-395, 396-397,
    402-405 (rows 45-46; "اس پر" goes to 403 with بهذا, and 404 gets a
    "ہے" so it reads alone), 407-408, 410-411, 413-414, 415-416, 420-421,
    424-425, 426-427, 428-429, 431-432, 438-439, 442-443, 444-445,
    446-447, 449-450, 454-455, 456-457, 460-461, 466-467, 468-469,
    475-476, 482-483, 491-492, 493-494, 496-497, 502-503 (rows 116-117),
    513-514, 527-528, 533-534, 535-536, 538-539, 542-543, 546-548 (rows
    150-151), 550-551, 557-558 (the row's "دنیا وآخرت میں" goes to 558
    with its Arabic), 559-560, 561-562, 566-567, 568-569 (rows 165-166).
  - 510-511 (rows 124-125): the page's "میری موت" for الموت stays in 510
    with its row; 511 is row 125.
  - 515-519 (rows 128-130) rebuilt from the rows' own words so each part
    sits with its Arabic: "کفن سمیت،" / "تاکہ میں ان کے رو برو جہاد
    کروں" / "اس صف میں جس کی تو نے تعریف فرمائی ہے" / "اپنی کتاب میں،
    جسے تو نے کہا کہ" / 61:4 in quotation marks, as the page words it.
  - Kept as printed but loose: 346 بقية الله as "خدا نے ... آپ کو باقی
    رکھا"; 348 and 425 الاعلام الباهرة as "لہراتے ہوئے جھنڈے"; 349 يا ابن
    العترة الطاهرة as "ان کے فرزند جن کی عترت پاک ہے"; 358 without "اے"
    ("جو خدا کی حجت ہیں"); 361 drops بعض (ببعض نعوتك, "وہ اوصاف"); 382
    لا تدافع as "دور نہیں ہوتے"; 385 الجاحدين المارقين as "ضدی جاہل
    دشمنوں"; 393 صدقت اقواله as "اقوال میں سچائی آتی ہے"; 404-405 ظاهره
    كباطنه read of the speaker ("میرا ظاہر میرے باطن جیسا"), where our
    English reads it of the declaration; 409 نظام الدين as "دین کے
    نگہدار"; 420 فابذل as "تاکہ" (a subjunctive reading); 422 ربي as
    "خدا"; 437 اعدائك as "دشمنوں"; 460-461 read ومغيبك as describing
    the كلمة ("جو تیری زمین پر پوشیدہ و غائب"), not as a second object;
    464 بعد الخمول as "جب وہ کمزور ہو"; 467 الغمة as "باطل کا پردہ";
    495 فابى الله as "خدا نے انہیں روکا"; 496 ايده بالحياة as "زندہ رکھ
    کر قوت دے"; 501 الجبت والطاغوت as "بت پرست و سرکش"; 506 adds "ان کے
    ہاتھوں"; 521 شمت بنا الفجار as "بدکار ہم پر زیادتی کرتے ہیں"
    (gloating, not wronging) and 522 tied to them ("جن سے بدلہ لینا"); 526
    بين يدي as "کے عہد میں"; 564 glosses the names (حسن عسکری (ع) بن علی
    نقی (ع)); 571 بحبهم as "محبت کا اجر".
  - Fixes: 427 "آپ کا امر" now "آپ کے امر"; 457 and 571 پرودگار; 503
    "اور ان کی غیبت و دوری پر" made the occultation a third thing blessed;
    now "اور ان کی غیبت و دوری میں ان کے ساتھیوں پر" (اعوانه على غيبته),
    the row's own words reordered; 512 "اس پرحاوی"; 536 "لگا تار"; 544 a
    doubled ؐ; 548 "پرفرض"; 556 "اے معبود" restored for اللهم, which the
    page drops; 558 "وآخرت" spaced; 569 the page's brackets dropped
    ("[رقم فرما]"); 537 "محمدؐ وآلؑ محمدؐ" written "محمد (ص) و آل محمد
    (ص)".

Left for a human to check, in our text (not changed):
- AL11 521 has شَمِتَ مِنَا; the page has شَمِتَ بِنَا (and مِنَا lacks
  its shadda in any case).
- AL11 458 and 537 end مُحَمَّدٍٍ with a doubled tanwin.

### Urdu for AL11 tab 2 (2026-12-02, later)

The verses of AL11's last tab (tab 2 of its `tabs`), Ibn Tawus's ziyarat (segments 572-663;
its label and two instructions already had Urdu), by the same workflow
and conventions as the batches above (`web_source.py duasco`,
`deck_source.py align`, each segment read against our Arabic, a row
divided at the Arabic clause boundary in order). ؑ written (ع).

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| AL11 | Ziyarat at the Holy Sardab — Samarra | https://mafatih.duas.co/ziarat-hujjat-3 ("تیسری زیارت", rows 1-54, all scraped; the page's Arabic matches ours row for row) | 88 of the tab's 89 verses (574-626, 628-663 but 647) |

- Blank: 647 (الوتر الموتور, "the unique whose folks have not been
  avenged yet"): the page's "انتقام لینے والے" makes him the avenger
  and drops الوتر.
- Divided at the Arabic clause boundary, in order: every "السلام على X،
  وY" row into its two lines ("سلام ہو X" / "اور Y پر"), and 591-592,
  609-610, 612-613, 614-616 (rows 25-26), 618-619, 620-623, 629-640,
  641-644, 647-650, 651-653 (rows 47-48: "ان پر" / "اور ان کے بزرگان
  پر" moved apart to follow عليه / وعلى آبائه), 655-658, 660-661,
  662-663. 637-638: the page's "حکمت و سچائی اور موعظۂ حسنہ" follows our
  Arabic's order, "اور حکمت،" / "موعظۂ حسنہ اور سچائی کی دعوت دینے
  والے ہیں".
- Kept as printed but loose: 574 الحق الجديد as "امام بر حق اور زندہ
  مجدد" (the page has "مجدد ہے زندہ"; the word order is ours); 578 مهدي
  الامم as "قوموں کے رہبر"; 579 جامع الكلم as "تمام کلمات الہی کے
  عالم" (knower, not combiner; 609 has "وحدتِ کلمہ" for يجمع به الكلم);
  583 كلمة المحمود as "تعریف کیے ہوئے کلمے" (drops that the Word is the
  Praised One's, as AH9 3 drops نوري الله); 598 adds "متکبروں"; 599
  المأثور as "مقرر شدہ"; 601 بقية الله as "آخری نمائندہ"; 606 الولي
  للامر as "صاحب حکومت"; 608 drops عز وجل; 613 drops به; 616 موالي as
  "حاکم"; 637-638 الصادع as "دعوت دینے والے".
- Fixes: 587 "او صیاء" spaced; 601 "سلام ہو جو" now "سلام ہو اس پر جو"
  (as the page's other rows); 605 the page's editorial "[سلام ہو اس پر
  جو]" unbracketed (our Arabic has the السلام); 641 "محو انتظام" (typo)
  now "محو انتظار" for المترقب, and the page's gloss "﴿تیرے جلال و
  جبروت سے﴾" on الخائف dropped (it makes him fear God's majesty; our
  English has only "the afraid", and the phrase echoes Musa's خائفا
  يترقب, fear of enemies); 643 "کشتئ" now "کشتیٔ"; 663 پرودگار now
  پروردگار.

### Urdu for AJ2, AL1, AL5 verses (2026-12-02, later)

The verses of the three entries whose merits, labels and instructions
already had Urdu, by the same workflow and conventions as the batches
above (`web_source.py duasco`, `deck_source.py align`, each segment read
against our Arabic, a row divided at the Arabic clause boundary in order;
ؐ/ؑ written (ص)/(ع), (س) for Lady Fatimah; وصئ written وصیِ, کیلئے "کے
لیے"). `web_source.py` found every row on the five pages (55, 28 and
144 on the main pages, 10 on the farewell, 14 on the salawat); a parser of
our own agreed, numbered without gaps.

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| AJ2 | Ziyarat of Salman al-Farsi | https://mafatih.duas.co/ziarat-salman-farsi (rows 1-55) | 70 of the 71 verses; 73 of 74 segments |
| AL1 | Combined Ziyarat of Imam al-Naqi & Imam al-Askari — Samarra | https://mafatih.duas.co/ziarat-imams-samara (rows 1-28), https://mafatih.duas.co/ziarat-samara-wida (rows 1-10, the farewell) | all 51 verses, so every segment of AL1 |
| AL5 | Ziyarat of Imam Ali al-Naqi — Samarra | https://mafatih.duas.co/ziarat-imam-naqi (rows 1-100: the izn, the takbir, the ziyarat and the dua at the tomb), https://mafatih.duas.co/salawat-imam-naqi (rows 1-14, the salawat tab) | all 150 verses, so every segment of AL5 |

- **AJ2:**
  - Blank: 37 (لَعَنَ اللّٰهُ مَنْ اَعْنَتَكَ فِيْ اَهْلِ بَيْتِ نَبِيِّكَ). The
    page's Arabic is فِیْ ٲَھْلِ بَیْتِكَ and its Urdu "آپ کے خاندان کے
    متعلق" translates that, not our "the Household of your Prophet".
  - The page's Arabic otherwise matches ours. Divided at the Arabic
    boundary, in order: 1-3, 4-5, 12-13, 26-27, 28-29, 30-31, 32-33, 34-35,
    40-41, 44-45, 47-48, 49-50 ("آپ سے ملا دے" stays in 49 with its verb),
    54-55 (rows 41-42), 58-59, 65-66, 68-70 (rows 52-53).
  - 44-45: the page's row 34 has no صلى الله عليه وآله in its Arabic but
    translates it ("ان پر خدا رحمت کرے اور ان کی آل (ع) پر"); that is 45,
    and 44 drops the (ص) after رسول, since the salawat follows (as AP2 32).
  - Kept as printed but loose: 6 الراشدين as "ہدایت دینے والے"; 8 puts
    الامين on the Messenger, as the page's Arabic (الْاَمِیْنِ) reads it
    (ours, ٱلامِينَ, and our English give it to Salman); 10 without "اے"; 11 بقية الله as "خدا کے مخصوص"; 15
    كما ندبك as "جیسی چاہیے تھی"; 17 "اولاد رسول (ص) کا مقام بیان کیا جو
    انہوں نے آپ کو بتایا تھا" for دعوت الى الاهتمام بذريته كما وقفك; 22
    runs on into 23 without its "ہیں"; 36 مواليك as "دوستوں" (our English
    "chiefs"); 52 without "اور"; 58 "پس" for و; 62 المؤتى منه as "جس سے
    خدا دیتا ہے"; 63 adds "ہمیشہ". The و the page drops at the head of 15,
    16, 17, 18 is left out, as in AH9.
  - Fixes: "نیکور کاروں" (11) now "نیکوکاروں"; "لیا جاتا یے" (62) now
    "ہے"; "ملا دے دے" (49) now "ملا دے"; 46 gets "اور آپ پر" for وعليك,
    which the page's Urdu drops; کیلئے (23, 31, 66).
- **AL1:**
  - The pages' Arabic matches ours, but for 36: ours has فَرَجِهِمْ, the
    page فَرَجِہٖ; the page's "اس کی کشائش" fits our English ("his
    relief") and is used.
  - Divided at the Arabic boundary, in order: 6-7, 8-9, 10-11, 12-13,
    22-23, 26-27, 31-33 (rows 24-25), 36-37; in the farewell 50-51, 55-56,
    58-59.
  - 43-44 (the addition, which repeats 26-27) take the page's own row 20,
    as 26-27; the page prints no separate addition.
  - Kept as printed but loose: 3 حجتي as "حجت خدا" (as AH9); 5 بدا لله في
    شانكما as "خدا نے جن کی شان ظاہر فرمائی" (as AH9 37); 18 "کہ" at the
    head; 29 "پہلے اور آخری ظالم" (singular); 53 "اس پر جس کی طرف ...
    رہبری فرمائی"; 57 without "اور".
  - Fixes: 5 "سلام آپ دونوں پر" now "سلام ہو آپ دونوں پر"; 53 drops the
    page's ؑ after آپ (addressed to both Imams).
- **AL5:**
  - The page's Arabic matches ours throughout (its 22-24 have the
    accusative عَلِیَّ ... الزَّكِیَّ الرَّاشِدَ, ours the nominative).
  - 19 (the takbir, a hundred times) is the page's own row 15, "خدا بزرگ
    تر ہے".
  - Divided at the Arabic boundary, in order: 4-5, 16-17, 21-22, 23-24,
    48-49, 60-61, 62-63, 65-66, 67-68, 76-77, 78-79, 80-81, 82-83, 84-85,
    86-87, 90-91, 92-93, 95-96, 98-99, 101-103 (rows 78-79: "جو ہدایت
    والے" goes to 102 with الراشد), 105-106, 107-108, 109-110, 111-112,
    113-114, 119-120, 122-123, 124-125, 128-129, 130-131; in the salawat
    137-138, 144-145, 146-147, 150-151, 152-154.
  - Kept as printed but loose: 29 آل الله as "خدا کے پیارے"; 38 عنصر as
    "جزوِ"; 40 ركن as "جزو"; 54 adds "عظیم"; 61 في بريته as "مخلوق پر";
    64 كلمة التقوى as "روح پرہیزگاری"; 72 المحبو بحجة الله as "خدا کی
    طرف سے حجت"; 77 drops مقر; 81 drops مثواي; 101 adds "امام" and the
    two Imams' titles (نقی، تقی); 103 الخلل as "پریشان خیالی"; 108 adds
    "امام"; 120 ناهضا بها as "اسے بلند کیا"; 124 كشف الغمة as "ہر پردہ
    ہٹایا"; 136 "درود بھیج", 152 "رحمت کر" (both صلّ).
  - Fixes: "ہوکہ" (51), "بیان کر نے" (55), "خطا ولغزش" (102) spaced;
    "موسٰی" (11, 12) written موسیٰ; 65 "ہدایت کے دروازہ" now "ہدایت کا
    دروازہ"; 101 "علیؑ نقیؑ" one (ع); 139 "قائم قام" now "قائم مقام".
  - The rest of the ziarat-imam-naqi page (rows 101-144, the prayer after
    the ziyarat) is not in AL5.

Left for a human to check, in our text (not changed):
- AJ2 37 اَهْلِ بَيْتِ نَبِيِّكَ, where the Urdu page (and, it seems, the
  Mafatih) has اَهْلِ بَيْتِكَ. If ours is right, 37 needs an Urdu from
  another source; if the page's, our Arabic and English change and the
  page's "خدا لعنت کرے اس پر جس نے آپ کے خاندان کے متعلق آپ کو رنجیدہ
  کیا" fills it.
- AL1 36 فَرَجِهِمْ (our English "his relief"); the page has فَرَجِہٖ.
- AJ2 8 ٱلامِينَ (Salman the "faithful companion"); the page has
  الْاَمِیْنِ, the Messenger's epithet, and its Urdu "خدا کے امین رسول (ص)
  کے صحابی" follows that. If ours stands, 8 needs another source or goes
  blank.

### Urdu Mafatih al-Jinan — AG14's verses, AK15, AH4, AH7 (2026-12-02, later)

The verses of AG14 (whose labels, instructions and merits already had
Urdu) and of three short entries linked from the Ziyarat Guide, by the
same workflow and conventions as the batches above (`web_source.py
duasco`, `deck_source.py align`, each segment read against our Arabic, a
row divided at the Arabic clause boundary in order). Each page's rows
were checked against its own numbering (1..n, none skipped). ؐ/ؑ written
(ص)/(ع), (س) for Lady Fatimah; where the page marks every name in a
nasab (محمدؑ بن علیؑ) one (ع) follows the whole name; کیلئے written
"کے لیے".

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| AG14 | Ziyarat Warith — Karbala | https://mafatih.duas.co/ziarat-warisa (rows 2-129), via G6's reviewed Urdu where the Arabic is G6's | 154 verses, so 178 of 179 segments; 142 blank |
| AK15 | Bidding Farewell to Imam Ali (a.s.) — Najaf | https://mafatih.duas.co/ziarat-najaf-wida (rows 1-33) | all 37 verses, so every segment |
| AH4 | Salawat Upon Imam Musa al-Kazim (a.s.) — Kazimayn | https://mafatih.duas.co/salawat-ziarat-imam-kazim (rows 1-32, 2-49), https://mafatih.duas.co/salawat-imam-kazim (rows 1-11, 52-63) | all 60 verses, so every segment |
| AH7 | Invocation of Blessings Upon Imam al-Jawad (a.s.) — Kazimayn | https://mafatih.duas.co/salawat-imam-taqi (rows 1-11) | all 15 verses, so every segment |

- **AG14:**
  - AG14 is G6 (Ziyarat Warith, from the same page) inside the whole
    Misbah rite: the ghusl dua, the words at the Ha'ir's door, the
    permission to enter, the ziyarat, the words at the grave and after
    the prayer, Ali al-Akbar and the martyrs. Where a segment's Arabic is
    G6's, G6's reviewed Urdu (with its fixes to the page: تاریک, ستونوں,
    واپسی, دوستو, آپ for تم) is used unchanged (67-72, 74-83, 85-95,
    102-103, 108-111, 145-148, 150-153, 163-168, 171, 174-175, 178); where
    G6 joins or splits the same Arabic differently it is divided at our
    boundary (84 = G6 18-19; 96-97 = G6 31; 98 = G6 32 and the head of
    33; 99-101 = the rest of 33-34; 106-107 = G6 41-42; 169-170 = G6
    64; 173 = the end of G6 66 and 67; 149 is G6 52
    without "شہید کے فرزند", see below). The rest is the page's rows.
  - The template's translation-memory suggestions (from AA10, AG18 and
    others) were not used: AG14 follows its own page, as AG18 does.
  - Blank: 142 (وفي وليك يا ولي المؤمنين): the page has "جب تیرے اس
    ولی اور مومنوں کے مولا کے دربار میں ہوں", "when I am at the court of
    Your wali", for "(my hope) in Your wali", and makes the vocative to
    Allah an epithet of the Imam. 141 ("جس کی میں تجھ سے امید کرتا
    ہوں") reads on without it.
  - 73: the page's "اے امیر المؤمنینؑ کے وارث و جانشین" without "و
    جانشین", as G6 7 drops it (our Arabic has only وارث).
  - Divided at the Arabic boundary, in order: 2-4 (rows 3-4; the page
    puts حرزا's "بچانے والا" at the end of row 4, so it is in 4), 15-16,
    31-32, 36-37, 38-39, 40-41, 51-52, 53-54, 60-61, 63-64, 113-114,
    115-116, 118-119, 121-122 (the "میں" ending row 86 moves to 121 with
    قصدت), 130-131, 136-138, 139-141 (rows 101-102: "اور مجھ کو اس پر
    وہ بہترین اجر دے" stays in 140 with وأجرني), 156-158 (rows
    114-115).
  - Kept as printed but loose: 15 كبيرا not rendered ("خدا بزرگ تر
    ہے"); 20 رسل ربنا as "خدا کے رسول" (the page's ؐ dropped, as the
    Arabic is plural); 30 المحجلين as "چمکتے ہوئے چہروں والوں"; 31
    فاطمة as "فاطمہ زہرا"; 38 ربي as "خدا"; 40 ابدا not rendered; 50
    بقصدك as "آپ کی تمنا کرتے ہوئے"; 52 نبي الله as "نبی"; 128 holds
    the page's "تیرے لیے" (لك opens 129 in our Arabic); 130 لأن as "یہی
    وجہ ہے کہ"; 133 "درود بھیج" where the corpus often has "رحمت فرما".
  - Fixes: 37 and 39 "رہتے ہو"/"کھڑے ہو" made "رہتے ہیں"/"کھڑے ہیں"
    (they follow "آپ پر سلام ہو"), and 39 drops the ؑ after حسین, since
    the row renders عليه السلام as "سلام ہو اس امام پر"; 40 "تم" made
    "آپ"; 104 ايابكم as "آپ کی واپسی" (the page: "آپ کے باپ دادا", G6's
    fix); 105 the page's brackets round "یقین رکھتا ہوں" dropped (موقن
    is in this row's Arabic); restored و at the head of 6, 16, 50, 63;
    155 ولئ written ولیِ; spacing typos "ومنزہ" (17), "خداکے" (57),
    "عبدا للہ" (171, as G6).
- **AK15:**
  - The page's Arabic matches ours throughout.
  - Divided at the Arabic boundary, in order: 12-21 (two names a row),
    25-27 (rows 19-20), 31-34 (rows 25-28), 37-38 (rows 31-33); 28 joins
    rows 21-22.
  - Kept as printed but loose: 3 استرعيك as "آپ کی توجہ چاہتا ہوں"; 8
    توفيتني as "میں ... مر جاؤں"; 24 رد عليهم as "ان کے حکم کو رد کیا";
    27 وانهم as "کہ وہ"; 37 المناصحة as "ان سے نصیحت حاصل کرنے" and 38
    حسن المؤازرة as "ان کے ہاں حاضر ہونے".
  - Fixes: the "اور" the page puts before 4 (آمنا) dropped, and one
    restored before 5 and 24.
- **AH4:**
  - Both pages' Arabic matches ours throughout.
  - Divided at the Arabic boundary, in order: 3-4, 5-6, 7-8, 9-10 (rows
    5-6: "صبح ہونے تک" goes to 10 with its row), 11-12, 13-14, 16-17,
    19-20, 21-22, 26-27, 28-29, 30-31, 33-34, 35-36, 37-38, 40-41, 45-46
    (rows 29-30), 47-48, 56-57, 61-62 (rows 9-10).
  - Kept as printed but loose: 4 وصي as "قائم مقام"; 7 وارث as
    "مالک"; 8 الحكم والآثار as "علوم و اعمال"; 20 المقبور بالجور as
    "ظلم کے ساتھ رکھا گیا"; 27 بإرث مغصوب as "ان کا حق غصب کیا گیا";
    28 ولاء as "حکومت"; 60 يلقى as "پھیلائیں"; 63 غفور as "پردہ پوش".
  - Fixes: 31 "آپ کو" made "ان کو" (the rest of the salawat speaks of
    him in the third person), as 60 "آپؑ کی" made "ان کی"; typos جنارے
    (24, now جنازے), پرودگار (61, now پروردگار); "وسخت", "آہ وزاری",
    "بد عت واہل" spaced; 46's "رضوان خوشنودی" written "رضوان
    (خوشنودی)"; restored و before 45 and 58.
- **AH7:**
  - The page's Arabic matches ours throughout; 4-5, 6-7, 8-9 and 14-16
    (rows 9-10) divided at the Arabic boundary, in order.
  - Kept as printed but loose: 16 بقية اوصيائك as "اوصیاء میں سے موجود
    وصی".
  - Fix: a و restored before 11.

Left for a human to check, in our text (not changed):
- AG14 149 is اَلسَّلاَمُ عَلَيْكَ أَيُّهَا ٱلشَّهِيدُ alone; the page,
  the Arabic Mafatih and G6 52 have وَابْنُ الشَّهِيدِ after it.
- AG14 73 adds عليه السلام after أمير المؤمنين; G6 7 has علي ... ولي
  الله, the page neither.
- AG14 132 لإَِنَّكَ has a doubled hamza mark (لِأَنَّكَ).
- AG14 153 فَرَضَيِتْ (فَرَضِيَتْ, as 87).

### Urdu for AP5, AI15 (2026-12-04)

The verses of two entries whose labels and instructions already had
Urdu, and AP5's merits, by the same workflow and conventions as the
batches above (`web_source.py duasco`, `deck_source.py align`, each
segment read against our Arabic, a row divided at the Arabic clause
boundary in order; ؐ/ؑ written (ص)/(ع), (س) for Lady Fatimah, Lady
Khadijah and Lady Aminah; نبئ written نبیِ, کیلئے "کے لیے").
`web_source.py` found every row on the six pages (251, 21, 20, 106, 82
and 25), numbered without gaps.

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| AP5 | Ziyarat of the Holy Prophet (s.a.w.a.) from a Distance | https://mafatih.duas.co/ziarat-rasoolullah-distance (rows 1-251: the ziyarat, the dua after the prayer, the farewell), https://mafatih.duas.co/ziarat-rasoolullah-juma (rows 1-18, the Friday ziyarat), https://mafatih.duas.co/salawat-rasool-by-imam-ali (rows 1-20); merits from the prose of those three pages | 283 of the 289 verses; with the 9 lines already done, 292 of 298 segments; and the merits |
| AI15 | Masjid al-Sahlah | https://mafatih.duas.co/masjid-sahla (rows 1-106), https://mafatih.duas.co/masjid-kufa-maqam-nuh (rows 41-76, the Maqam Nuh prayer that 151 points to, and the prostration after it) | 179 of the 181 verses; with the 22 lines already done, 201 of 203 segments |

- **AP5:**
  - The pages' Arabic matches ours row for row (one row a verse), so
    nothing is divided.
  - Blank:
    - 46 (الفائز بالسباق والفائت عن اللحاق): the page's "کسی غیر کی
      پیروی کرنے سے منع کیے گئے" (forbidden to follow another) for
      الفائت عن اللحاق, the one none can catch up with.
    - 58 (وصدعت بامره واحتملت الاذى في جنبه): "اس کے دین کے لیے پریشانی
      اٹھائی" for صدعت بامره, proclaiming His command openly; the row
      then says the second clause again.
    - 201 (بموقفي في هذا اليوم): "اس روز میری قرار گاہ پر رحم کر" makes it
      a second plea for mercy today; it is the reason for 200's (have
      mercy on my standing then for my standing today).
    - 203 (اجعل ... مع اوليائك منطلقي): "مجھے چھوڑ دے اور آزاد قرار دے"
      reads منطلقي as being released, not as my going.
    - 267 (حتى يحكم الله بدينه): the page puts "خدا ظہور قائم (ع) کا حکم
      فرمائے" in place of the words (until Allah judges by His religion).
    - 294 (وحباء السلام وشفاعة الاسلام): "صلح و نیکی کا اجر اور تبلیغ
      اسلام کا صلہ" has the intercession of Islam as a reward for
      preaching it.
  - Kept as printed but loose: 47 تسليم عارف بحقك as "آپ کے حق کو جانتا
    ہوں" (the greeting dropped); 55 رسالات as "احکام"; 57 adds
    "بہترین"; 75-76 "اس سے بہتر کہ جو کسی نبی کو ..." (the reward "better
    than" a prophet's); 101 خير خيرتك as "نیک لوگوں میں سے نیک"; 108-109
    as "اونچی شان عطا کی ..." (He gave him rank, for He immersed him in
    it); 115 العهر والسفاح as "بد نگاہوں اور برے کاموں" (a euphemism);
    119 حرمك as "اپنے گھر"; 123 قاتل as "قتل کیا"; 126-128 the verb
    (اوجبت) sits in 128 ("تو نے ہر ایک سختی و مکر کے بدلے میں ... عطا
    کی"), 126-127 its objects; 150 in the past tense; 175 الفرائص as
    "دل"; 176 الآفكة as "تہمت پر پکڑ" and الآزفة as "بدحالی"; 180
    النشر as "پرے باندھنے" and العرض as "اعمال نامے کھلنے"; 186 ينبئهم
    as "دکھائے گا"; 206 الغر الكرام as "آبرومند لوگوں"; 207 افوز
    بحسناتي as "نیکیوں تک پہنچوں"; 233 الشامخة as "بہترین"; 261 glosses
    السيدة الكبرى as Lady Khadijah ("بی بی خدیجہ کبریٰ (س)"); 265 على
    بركة الحق as "برکت حاصل کرنے کے لیے" and الخلف glossed "قائم (ع)".
  - 137 (the salawat after محمد) gets (ص), which the page's Urdu drops;
    141, 159, 161 and 242 drop the page's ؐ after محمد/رسول/نبی, since the
    Arabic's salawat follows in the same verse (as AP2 32); 75, 76 and 83
    drop it after a generic or plural prophet/messenger (کسی نبی، کسی
    رسول، اس کے رسول), and 160 after ان (its آپ (ص) stays).
  - 138-140 (4:64) and 278-279 (33:56) are the page's words, in quotation
    marks.
  - Rebuilt from the rows' own words: 252-253 (the page puts 253's
    "تحیت اور سلام" in 252 and again in 253; now "اور اپنے نبی محمد (ص)
    ... کی روح کو اس وقت" / "اور ہر وقت میری طرف سے تحیت اور سلام پہنچا
    دے"); 254-255 (the page's 254 drops السلام and puts "اور اس کی
    برکتیں" at the head of 255; now "اور آپ پر سلام ہو اے خدا کے رسول
    (ص)، اور اللہ کی رحمت اور اس کی برکتیں ہوں" / "خدا اس سلام کو ...").
  - Fixes: 62 gets "رہے" so it reads alone; 113 "حفاظت کی،" now
    "حفاظت،" (the verb is 114's معین کی); 141 and 161 "سلام ہو" for the
    page's "سلام" / its trailing salawat; 155 "اور آپ" restored for انت;
    202 a doubled "مجھے"; 204 (ع) for عليهم السلام; 214 a full stop
    mid-sentence; 217 "یا" restored for او; 218 the second "اے مہربان"
    restored (the page has one) and commas; 241 "دینا جہان" (typo) now
    "دنیا جہان"; 269 "میں" restored; 106 "نبئ آخر" written "نبیِ آخر";
    spacing typos "بھیجتاہوں" (82), "خداکے" (259), "پندو نصیحت" (56,
    60), "وآخرین" (37), "ثانی وشریک" (245), "عہدشکنی" (296), "نجیب
    وپاکیزہ" (262-263); "عبدالمطلب" written "عبد المطلب" (28, 32).
  - Merits: our English's six paragraphs, from the three pages' prose.
    The first is the distance page's introduction (Zad al-Ma'ad, 17
    Rabi al-Awwal), with al-Shahid added as our English names him (the
    page has al-Mufid and Ibn Tawus) and its last sentence, linking AP2 by
    its Urdu title, rendered from our English. The second is the Friday
    page's introduction; where it differs our English is followed: "one
    who is far away" (page: "جو شخص اپنے شہر میں ہو") and "two clean
    garments" ("دو پاکیزہ کپڑے"; page: "پاکیزہ لباس"). The third is the
    salawat page's introduction, A37 linked as the instruction 277 links
    it. The fourth and fifth are the Friday page's closing note; "as one
    who emigrated to me in my lifetime" is our English's ("میری طرف ہجرت
    کی ہو"; page: "میرے پاس آیا ہو"). The sixth points to K3 and E128 by
    their Urdu titles; the Friday page's pointer to the Saturday
    ziyarats is there, but E128's narrator (Imam al-Askari) is rendered
    from our English (the salawat page only says another salawat comes
    at the end of the ziyarat chapter).
- **AI15:**
  - The page's Arabic matches ours, but our text is unvowelled in places
    and has typos (below).
  - Blank:
    - 6 (وخير الاسماء لله): "اور خدا کے بہترین نام سے" (by God's best
      name) for the nominal sentence "the best Names are Allah's".
    - 178 (واسترني بسترك الواقي): "اپنی پہچان والی ڈھال" for the
      protecting cover.
  - 152-195 and 197-201 are the Maqam Nuh prayer in Masjid al-Kufah
    (which 151 points to) and the prostration after it, from that page's
    rows 41-76; 179-180 (the same Arabic as 147-148) take the Sahla
    page's own row 105, since the Maqam Nuh page's "اے وہ جو ہر چیز کی
    مدد وکفالت کرتا ہے اور کوئی چیز تیری مدد نہیں کرتی" says nothing
    helps Him; 194's يا كريم takes the page's "اے کریم" (row 37 of the
    same page) for its "اے بلند".
  - Divided at the Arabic boundary, in order: 3-5 (rows 1-2; row 1 drops
    ومن الله, restored as "خدا کی طرف سے" in 4), 6-7, 19-20 (rows 15-16:
    "وہ نظر جو مہربان ہو" goes to 20 with نظرة رحيمة), 24-25, 27-28,
    29-30, 31-33, 34-35, 44-45 ("پاک کر میرے دل کو" goes to 45 with
    وطهر قلبي), 54-55, 57-58, 60-61 (rebuilt "... تیرے محفوظ، پوشیدہ نام
    کے واسطے سے" / "جو زندہ و پائندہ ہے"), 62-63, 69-70, 71-72, 77-78,
    91-92, 96-97, 101-102, 105-106, 109-110, 116-117, 126-127, 128-129,
    130-131, 135-136, 137-138 (rows 98-99), 145-146, 147-148, 149-150;
    from Maqam Nuh 153-154, 155-156, 157-158, 159-160, 162-163, 164-165,
    166-167, 179-180, 182-184 (rows 63-64: "اے مہربان" goes from 182 to
    183), 187-188, 189-190, 192-193, 200-201. 37 joins rows 26-27 and 38
    rows 28-29 (the four tasbihat, each printed with "سات مرتبہ").
  - Kept as printed but loose: 8 الله العلي العظيم as "اس علی و عظیم";
    12 drops بهم; 86 and
    199 احصيت as "جانتا ہے"; 97 رفدك as "قبولیت"; 100 "مجھے پہنچا اپنی
    رحمت تک جو میں نے چاہی ہے" (His mercy as the goal, not the means);
    106 اخلقت as "آلودہ"; 122-123 خير عمري آخره as "میری آخری عمر کو
    بہتر"; 134 "ان آنکھوں"; 146 حولك as "حرکت" (as 8); 171 "خود سے میری
    ملاقات کے دن"; 176 drops ممن (from those whose worry...); 177 درعك as
    "قلعے"; 189 "اے بلند عظمت والے"; 201 كريم as "بخشنے والے".
  - Fixes: 129 "اے غالب" restored for يا قاهر, which the page drops; 65
    "اور" restored; 121 "یہ رحمت" now "یہ کہ ... رحمت"; 163 "جن پر"
    added and 57 gets "ہے" so each reads alone; typos گشائش (76,
    now کشائش), "رکھتا یے" (135), مبعود (186); "اے معبود!میری" (14),
    "چاہتاہوں" (31) spaced; 99 the page's brackets dropped ("[نماز]").
  - AI15 has no merits note in English; the page's introduction (Imam
    al-Sadiq to Abu Basir on the mosque's merits) is there for one.

Left for a human to check, in our text (not changed):
- AP5 46's English "most advanced in position, and unovertakable" fits the
  Arabic; any Urdu source for it needs الفائت عن اللحاق read so.
- AP5 65 فَبَلَغَ اللّٰهُ بِكَ, as AP2 8 (the page has the same; فَبَلَّغَ
  is the reading our English follows).
- AI15 14 مَقْبُولَهً (مَقْبُولَةً), 115-116 حيِنَ (حِينَ), 102 يَا ا رْحَمَ (a
  stray space); much of AI15's Arabic lacks hamzas and vowels (اسالك,
  احصيت, اعمالي), where the page has them.
- AI15 1's Urdu (already reviewed) ends "تمام آڈیو ایک ساتھ", carried from
  "All Audio together" at the end of our English instruction - a stray
  label in both.

### Urdu for AI3 (2026-12-04)

The verses and merits of the acts of Masjid al-Kufa, whose labels and
instructions already had Urdu, by the same workflow and conventions as the
batches above (`web_source.py duasco`, each row read against our Arabic, a
row divided at the Arabic clause boundary in order). Every page's row
count matched its own numbering (none skipped). ؐ/ؑ written (ص)/(ع), (س)
for Lady Fatimah and Hawwa; نبئ written نبیِ; "کیلئے"/"لئے" written "کے
لیے"/"لیے". The salawat صلى الله عليه وآله, which the pages fold into a
ؐ, takes the pages' own words for it elsewhere ("خدا رحمت کرے ان پر اور ان
کی آل (ع) پر", as AK4 52), and the name before it drops its (ص) (5, 46,
61, 123).

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| AI3 | Recommended Acts (Aamal) of Masjid al-Kufah | https://mafatih.duas.co/masjid-kufa-entry (2-63), https://mafatih.duas.co/masjid-kufa-pillar4 (68-117), https://mafatih.duas.co/masjid-kufa-pillar7 (121-244, and 366, 368, 370), https://mafatih.duas.co/dua-amn (236, row 2), https://mafatih.duas.co/masjid-kufa-pillar5 (248-280), https://mafatih.duas.co/masjid-kufa-pillar3 (286-364), https://mafatih.duas.co/masjid-kufa-maqam-nuh (376-500), https://mafatih.duas.co/masjid-kufa-mehrab (506-519); merits from the pillar7, pillar5 and pillar3 pages' prose | 452 of 456 verses, and the merits |

- The other Kufa pages in the sitemap are other entries: dakka-qada (AI4),
  center (AI5), maqam-imam6 (Imam al-Sadiq's seat), namaz-hajat and merits
  (prose only, not in AI3's English); kufa is the index.
- Blank:
  - 216 (وهو يريد ان يعذبهم, "while He intended to punish them"): the
    page has "کہ وہ ان پر عذاب کی دعا کر چکے تھے", Yunus having prayed
    for their punishment.
  - 390 (لعلمي بوحدانيتك وصمدانيتك, "because I know Your oneness"): the
    page has "تاکہ تیری یکتائی ... کے ساتھ وابستہ ہو جاؤں", "so that I may
    be bound to Your oneness".
  - 413: our Arabic is ولا حائف في عدلك ("nor unjust"); the page's is
    خائف, and its Urdu "اور نہ عدل کرنے میں خائف ہے" (afraid) follows it.
  - 461 (واسترني بسترك الواقي): the page's "اپنی پہچان والی ڈھال" (a
    recognising shield) for الواقي, perhaps a typo.
- Divided at the Arabic clause boundary, in order: 2-3, 13-14, 15-16 (row
  9 joins 16), 17-19 (rows 10-11: "اور ان کی حکمت کے مقام پر، سلام ہو
  ان کے بزرگوں" / "آدم (ع) و نوح (ع) ..."), 24-25, 28-29, 30-31, 32-34
  (rows 21-22), 38-39, 40-41, 45-46, 47-49 (rows 31-32), 50-51, 55-56,
  58-59, 60-61, 70-71, 79-80, 81-82, 83-85, 86-87, 88-89, 91-92, 95-97,
  102-104, 105-106, 110-111, 121-123, 124-125, 129-130, 134-135, 139-140,
  144-145, 150-151, 153-154, 159-160, 162-163, 171-174, 175-178 (rows
  88-92), 187-194, 201-202, 205-206, 213-214, 222-223, 227-230, 232-233,
  239-240, 243-244, 250-251, 275-278, 292-294 (the page's "اے میرے
  مالک", يا سيدي, opens its next row and goes back to 294), 296-299,
  300-301, 311-318, 322-323, 325-326, 327-328, 331-333 (the page's
  "مالک" for the third يا سيدي opens its next row), 343-344, 350-351,
  353-354, 361-362, 377-379 (the page's "اے اللہ" for يا الله opens its
  next row), 383-384, 392-393, 395-396, 401-403, 406-409, 412, 415-416,
  418-419, 422-423, 425-427, 429-433, 436-450, 465-467 (يا شفيق يا رفيق
  falls across two rows), 470-476, 483-484, 486-490, 506-517.
- 83-85 (صلى الله عليه وآله وعليك وعلى جميع المرسلين...): the page has
  "ہم ایمان رکھتے ہیں آپ پر، تمام رسولوں، پیغمبروں اور صادقین پر" ("we
  believe in you ..."), a misreading of the blessing. Rebuilt from the
  page's words: 83 the salawat as above, 84 "اور آپ پر اور تمام رسولوں،",
  85 "پیغمبروں اور صادقین پر".
- 235-236 (Sahifa 7's first two lines, which the pillar7 page stops after
  one): 235 is the pillar7 page's (without its اللهم, which our text does
  not have), 236 the Dua Amn page's row 2. 364, 366, 368 and 370 (the
  lines the Abu Hamza story points to, which the pillar3 page names in
  Arabic only) take the page's own rows 80+82 and the pillar7 page's rows
  for the same words, so 225/370 and 208/366 read alike.
- 416 (عليه السلام, which the page folds into a ؑ after Yunus) is "ان پر
  سلام ہو", the page's words at 62.
- Kept as printed but loose: 6 مباركا as "بہترین"; 18 drops آثار; 29
  خاصة نفس المنتجبين as "پاک اصل لوگوں کی روحانی خاصیت"; 37 مهيمن
  القاضي الاعلى as "تسلط رکھنے والے منصف"; 39 زلفى as "بلند تر"; 79-80
  (المرسلين والصديقين as one group, "خدا کے مامور کیے ہوئے حق گو"); 98-99
  (اولياء وموالي and قسمي dropped); 102-104 (فصل المقام وفصل الخطاب as
  places, اعين الحي الذي لا ينام as "کھلی آنکھیں ... جو سوتی نہیں");
  109; 113 وليا as "مالک"; 128 على مواهب الله as "خدا کی بخششوں ...
  والے"; 135; 152 and 342 احب الاشياء as "پسندیدہ چیزوں"; 160 drops
  البيان; 164 رجاء عفوك as "پردہ پوشی"; 219 مكاني as "کھڑے"; 231-232;
  250-251 (four names as two); 261 كفيته as "مدد"; 397-400 وضعته as
  "نازل کیا"; 401-403 عند as "کی خاطر"; 459; 460 درع as "قلعے"; 462-463
  (يكفي من كل شيء ولا يكفي منه شيء as "help"); 482 احصيت as "جانتا ہے";
  484, 494, 500 يا كريم as "اے بخشنے والے"; 493 فليحسن العفو as "تو
  بہترین پردہ پوشی کرنے والا ہے".
- Fixes: 21 "ان ائمہؑ" (plural, for الامام) now "امام (ع)"; 10 "کہ خدا
  پاک تر ہے" now "اور"; 14 adds "پاکیزہ" (الطاهرين, which the row drops);
  72, 152, 351, 353 a dropped "اور"; 95 drops a stray "اور" (علي is
  وصيه); 105 "حکمائے الٰہی میں" now "ہیں"; 124 adds "اور" (ولا اله);
  175, 301 "خزانہ" now "خزانے"; 198, 323 add "تک" (منتهى رضاك); 203
  "اس بارے میں"; 240 "چھپی باتوں کا جانتا ہے" now "کو جانتا ہے"; 443
  "پیمانہ کو" now "پیمانے کو"; 477 يا كريم as "اے بلند" now "اے کریم",
  the page's word at 427; typos پرودگار (227), مبعود (469), "تا لے"
  (409), "توبہت" (487), "بے چار گی" (497), "برلانے" (474), "مانگتاہوں"
  (291, 359), "والاہوں" (299); 87 نبئ written نبیِ.
- Merits: our English's paragraphs 1, 3-5 and 7-15 (of 15). Left out,
  not on the site: 2 (Bab al-Thu'ban, where the serpent came to Imam
  Ali) and 6 (Gabriel's visit to Imam Ali at the fifth column). 1 and 5
  are ours in the pages' words (the entry page's "مصباح الزائر وغیرہ میں
  ہے", the pillar5 page's "حضرت جبرئیل علیہ السلام کا مقام نماز" and "سید
  بن طاؤس نے فرمایا ہے"); 3 the pillar7 page's opening line; 4 its closing
  paragraph; 7-12 the pillar5 page's introduction and its note after row
  29; 13-15 the pillar3 page's last two paragraphs, linking AK5 by its
  Urdu title. Where the page and our English differ the English is
  followed: 4 "one could hardly pass" (page: "بمشکل بکری گذر سکتی تھی",
  a goat), the angels' second night left out, al-Kafi's "صحیح سند" left
  out, "this is the place where Imam Ali used to be" without "where he
  prayed", and Imam al-Hasan's taking his place "at the seventh column"
  (page: "وہاں"); 10 attributed to Imam al-Sadiq (page: "ایک حدیث میں");
  13 without the tasbih; 14 "a turban, a shirt and a jubbah" (page: "سر
  پر عمامہ، جسم پر زرہ", a coat of mail) and the sixth column (page:
  seventh); the page's closing sentences (the Amir's seventh ziyarat, and
  Abu Hamza going on with the Imam) are our pointer to AK5.

Left for a human to check, in our text (not changed):
- AI3 413: our ولا حائف في عدلك against the Urdu Mafatih's خائف.
- AI3 merits, Abu Hamza's story: our English has the Imam stop at the
  sixth column and wear "a shirt and a jubbah"; the Urdu Mafatih (the
  book) has the seventh column and a coat of mail (زرہ).
- AI3 merits: the Imam Ali narration's "one could hardly pass" is the
  book's "a goat could hardly pass"; our English also leaves out the
  angels who come the next night.

### Urdu for AC1 (2026-12-04)

The verses and merits of the Ghadir ziyarat, by the same workflow and
conventions as the batches above (`web_source.py duasco`, `deck_source.py
align`, each segment read against our Arabic). ؐ/ؑ written (ص)/(ع), (س)
for Lady Fatimah; ﴿…﴾ glosses written (…); ئ izafat written یِ; "کیلئے"
written "کے لیے".

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| AC1 | Ziyarat on the Day of Ghadir | https://mafatih.duas.co/ziarat-ghadeer (the second ziyarat, rows 1-463, all scraped: 494 rows numbered 1-494; rows 464-494 are the page's third, short ziyarat, not ours); its introduction for the merits | 509 of the 513 untranslated (1, 3-189, 191-468, 470-482, 485-514), so 511 of 515; and the merits |

- **Blank:** 190 (من عدل بك من فرض الله عليه ولايتك: the page's "جو ...
  آپ کی ولایت سے منہ موڑے رہا" reads عدل عن, "turned away from your
  wilayah", for "equated with you one on whom your wilayah was made
  obligatory", as our English has it); 469 (our 468 has ولا يحيط, "nor
  can the maligner comprehend", as our English; the page's Arabic and
  Urdu have يحبط, "چھپا نہیں سکتا"); 483-484 (ولما رأيت ان قتلت
  الناكثين...: the page has "آپ سے لڑتے ہیں", "they fight you", for "you
  had killed / fought them"; 485 takes the next row).
- **Divided:** our lines are the old English Mafatih's wrapped lines,
  which break mid-clause (امين الله / على وحيه, آل / محمد), so nearly
  every row is divided at our line breaks, in order. A row whose phrase
  straddles a break sits whole in the segment that holds most of its
  Arabic (e.g. 6 takes "اس کی وحی اور محکم امر کے امانت دار" for امين
  الله على وحيه; 29, 43, 57, 63, 72, 124, 133, 206, 289, 329); where Urdu
  word order allowed, a row is cut into its own phrases instead (98-99
  "آپ نے اپنی رضا مندی کا اظہار نہیں کیا / رضائے الہی کے خلاف سہل
  پسندی سے"; 147-148; 401-402 "اور سب سے عجیب اور بڑی مصیبت / آپ کے
  حق کا انکار کیے جانے کے بعد یہ ہے"; 486-487; 490-492; 506-508).
- **Left out of a row** (the rest of it kept): 85, the gloss ﴿علیؑ﴾
  after صراط مستقیم; 101, "دیکھنے، سننے" for مراقبا, so مراقبا has no
  Urdu; 360, "ان کا عذر و بہانہ سن کر" (بعد الاعذار misread as "on
  hearing their excuses"; our English: "after completing the argument");
  455, "اور نافرمانی کی" (والجور عن القصد read as a second act; our
  English: "their mistakes and tyranny").
- **Fixes:** 161 جحدك "آپ سے جنگ کرنے والا" now "آپ کا منکر", the
  page's own word in row 140 (154); 255 عارضه "ان کے مخالف" now "اس کے";
  452 "آپ کو ... خواہش کی" now "آپ سے"; 140 "اقوال میں مختلف نہیں" now
  "اختلاف نہیں"; 146 a stray leading "کہ" dropped; typos مؤونوں (32),
  "صبر تحمل" (116), "روشن تردلیل" (332), "پرحملہ" (337), "چکیں تھیں"
  (371), "تقررکی" (452), جنہم (494); بلندئ written بلندیِ (407);
  brackets dropped in 78 ([خدا]), 347 ([آپ نے فرمایا]), 378 ([یاسر]),
  513 ([اور کامیاب افراد]); ﴿بن عبدود﴾ (299) and ﴿تحکیم﴾ (457) written
  (…); dropped "اور" for و restored in some 25 places (39, 55, 88, 104,
  107, 135, 150, 155, 221, 236, 288, 297, 353, 374, 446, 449, 460, ...),
  and "یا" for او in 393.
- **Kept as printed but loose:** 16 "سلام ہو" before the رحمة; 25
  مشركون as "مشرک ہو گئے"; 29 محتسبا as "خیر خواہ" (also 127); 38 in
  the third person; 49-50 address the Imam as "تو"; 75 العادل بك غيرك as
  "who accepts another than you"; 85 فاهدنا as "قائم رکھ ہمیں"; 103
  احتسبت ربك as "صبر کیا"; 125-126 واولى لمن عند عنك as "these [faults]
  belong to your enemies" (our English: "he certainly perished who
  intentionally opposed you"); 224 نهض as "رک گئے"; 318-319 كفيتهم
  المؤنة as "نان و نفقہ کا انتظام کیا" (as our English, "arranged for
  their provisions"); 349-351 (فيدعها رأي العين وينتهز فرصتها...); 416
  ظلمك as "who does not recognise your right"; 425-426 leave out كما
  اجاب; 437 جل ذكره as "واضح"; 471-475 the present tenses as past; 503
  لعنا وبيلا as "لعنت اور انہیں عذاب دے"; 506-508 خص ... باللعن as
  "مخصوص اظہار بیزاری کر" (our English: "mark out ... with curse"); 513
  drops الآمنين.
- **Merits:** our English's one sentence. "یہ زیارت معتبر اسناد کے ساتھ
  امام علی نقی (ع) سے نقل کی گئی ہے" is the page's introduction; the
  rest (he recited it at the tomb on Ghadir day when al-Mu'tasim had
  summoned him to Iraq) is ours, from our English, as the page does not
  have it. The page's narration from Imam al-Rida on visiting the tomb
  on Ghadir day and the author's note after row 463 (it may be recited
  any day, near or far) are not in our English and are not used.

Left for a human to check, in our Arabic (not changed; the Urdu follows
the page and our English where they agree):
- 468 ولا يحيط (the Mafatih: ولا يُحْبِطُ, "cannot annul"); 469 is blank
  until this is settled.
- Apparent typos: 40 اَنْزَلْتَہٗ (page and English: أنزله, "revealed"),
  82 التَّبَعَ (اتبع), 82 and 126 عِنْدَ (عَنَدَ), 279 یَعْلَمُوْنَ
  (یعملون, "for what they have done"), 305 بُهَمَ (page بِهِمُ), 338
  لِخَرْمِكَ (لحزمك), 396 اللهَ (اللهُ), 420 "اَجْرَ یَا" (أجريا), 441
  غُرِفَ (page عُزِفَ; our English "covered"), 458 خَطَرْتَہٗ (حظرته,
  "you warned") and "وَاَبَاحُوَاذَنْبَهُمُ" (two words run together).
- 27 has no فی الله, 177 السيف without ب, 357 no فلما (the page has
  each; our English has "Then when" at 357, so 357's Urdu keeps "جب").

### Urdu for AL6 (2026-12-04, PM)

The verses of the Samarra ziyarat of Imam al-Hasan al-Askari, whose
labels and instructions already had Urdu, by the same workflow and
conventions as the batches above (`web_source.py duasco`, `deck_source.py
align`, each segment read against our Arabic, a row divided at the Arabic
clause boundary in order). ؐ/ؑ written (ص)/(ع), (س) for Lady Fatimah, one
(ع) after a whole nasab (the page's "حسنؑ ابن علیؑ" is "حسن ابن علی
(ع)"); ولئ/وصئ written ولیِ/وصیِ; "کیلئے"/"لئے" written "کے لیے"/"لیے".
`web_source.py` found every row on the three pages (150, 11 and 9),
numbered without gaps (each page's highest number is its row count).

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| AL6 | Ziyarat of Imam al-Hasan al-Askari (a.s.) — Samarra | https://mafatih.duas.co/ziarat-imam-askari (rows 1-67, the ziyarat and the salawat after it; rows 68-150, the dua after the prayer), https://mafatih.duas.co/thursday-ziarat (rows 1-11, the Thursday ziyarat), https://mafatih.duas.co/salawat-imam-askari (rows 1-9, the salawat tab) | 236 of the 239 verses; with the 5 lines already done, 241 of 244 segments |

- The pages' Arabic matches ours row for row (ours is the old English
  Mafatih's, unhamzated: ابا, اوليائه, ٱلائمة).
- AL6 has no merits note in English. The ziyarat page's introduction
  (the Shaykh's narration from Imam al-Askari that his grave in Samarra is
  a safety for both sides, with al-Majlisi I's gloss) and the salawat
  page's (Abu Muhammad al-Yamani asking the Imam for his own salawat) are
  there for one.
- Blank:
  - 72 (اللهم فكما اناب بحسن الاخلاص في توحيدك): "پس اے معبود جیسے وہ
    دنیا سے گئے تیری توحید میں خلوص کے ساتھ" reads اناب (he turned to
    You) as departing this world. 73-74 and 75's "اسی طرح" read on
    without it.
  - 189 (واتحفنا بولايته): "ان کی سلطنت دکھانا" (show us his kingdom)
    for "grant us, as a gift, loyalty to him".
  - 220 (ومشاويه الفطرة): the page makes it a second object, "اور فطری
    بدیاں بھی ان کے سروں پر ڈال دے" (cast the natural evils too on their
    heads), where it is a second place the curses are kept (in the evil
    parts of creation and the deformities of nature); 221 keeps the
    row's "ان کے سروں پر ڈال دے" for دائرة عليهم.
- Divided at the Arabic boundary, in order: 1-3 (rows 1-2: "اے ابو محمد"
  goes to 2 with its name), 35-36, 37-38, 39-40, 41-42, 44-45, 47-49
  (rows 41-42: "اور مجھے قرار دے حق کے مددگاروں،" / "پیروکاروں، حق کے
  ساتھیوں،" / "دوستوں اور چاہنے والوں میں"), 53-54, 55-56, 57-58,
  59-60, 61-62, 64-65, 75-76, 77-78, 80-81, 89-90, 91-92, 93-94, 102-103,
  104-105, 106-107, 110-111, 114-115, 118-119, 123-124, 125-126, 128-130
  (rows 85-86), 134-135, 137-139, 141-142, 146-147, 148-150, 151-152,
  153-154, 155-156, 161-162, 171-172, 173-174, 175-176, 177-178,
  179-180, 181-182, 183-184, 188-189, 191-192, 195-196 (rows 130-131:
  row 131's "تو تُو نے [مہلت] دی" goes to 195 with فامهلته, without the
  brackets), 197-198, 202-203, 204-205, 210-211, 212-213, 216-217,
  218-219, 220-222, 225-226, 227-228; in the salawat 231-232, 233-234,
  235-236, 237-238, 240-242 (rows 7-8).
- Rebuilt from the rows' own words, where Urdu order put them across our
  boundary: 83-84 ("کہ بے شک تو بڑے فضل و احسان والا ہے" now "کہ بے شک
  تو بڑے فضل والا" / "اور احسان والا ہے"); 121-122 ("وہ رحمت جو ہمیشہ
  ہمیشہ رہے جب تک ..." now "... وہ رحمت جو ہمیشہ رہے" / "ہمیشہ ہمیشہ جب
  تک زمانہ قائم و باقی ہے"); 168-169 (the row's "کے مساوی و برابر" is
  كفاء ... وإزاء, so "... صبر کرنے والوں کے اجر کے مساوی" / "اور کامیاب
  ہونے والوں کے ثواب کے برابر"); 214-215 ("اور ابلیس اور اس کے دوستوں کے
  مقبوضہ شہر اپنے دوستوں کو دلا" now "اور ابلیس کے مقبوضہ شہر" / "اور
  اس کے دوستوں کے شہر اپنے دوستوں کو دلا"); 223-224 (the verb "ان پر
  پھٹکاریں پڑتی رہیں", جارية فيهم, moves to 223; 224 "اور ہر چاشت و ظہر
  میں"); 241-242 ("بہترین رحمت جو تو نے کسی پر کی ہے" / "اپنے برگزیدوں،
  اپنی حجتوں اور اپنے نبیوں کی اولاد میں سے").
- Kept as printed but loose: 3 الهادي as "الہادی"; 14 الراشدين as
  "ہدایت کرنے والے" (as 13's الهادين); 21 الداعي بحكم الله as "حکم خدا
  سے تبلیغ کرنے والے"; 22 الناطق بكتاب الله as "قرآن کریم کی تشریح کرنے
  والے"; 25 ولي النعم as "نعمتوں کے وسیلے"; 27 سفينة الحلم as "بردباری
  کے جامع"; 30 "یقین والوں کو ان کی معرفت حاصل ہے"; 33 الانطماس as
  "فراموش ہونے"; 45 يشكر سعيي as "حاضری کو پسند کرے"; 54 adds "سیدھے";
  78 جده as "نانا"; 80 drops من لدنك; 82 مغفرة as "نجات"; 89 المرسلين
  as "انبیاء"; 94 adds the titles "عسکری" and "نقی"; 95 مولى as
  "غلام"; 113 الطلائع as "پیش گوئیوں"; 115 يشهد بها as "اپنی آنکھوں سے
  دیکھیں"; 128 الخيرين as "پسند کردہ"; 136 المحجوب as "گوشہ نشین"; 141
  مفتاحي as "ذریعہ"; 152 الكافيين as "پوری طرح رہبری کرنے والے"; 153
  ملك as "فرشتے" (plural); 167 الاحن المائلة as "مصیبتوں"; 172 محقق
  زماننا as "ہمارے آج کے زمانے میں حق نما"; 173 اليوم الموعود as "وعدہ
  شدہ" (without "day"); 177 المنصور بالرعب as "رعب و دبدبہ والے"; 181
  المدر as "ریت"; 182 الوبر as "پروں"; 188 احرسنا بدولته as "ان کی حکومت
  آنے تک باقی رکھنا" (keep us until his rule, not guard us by it); 194
  استنظرك/انظرته as "زندگی مانگی"/"زندگی دی"; 197 adds "یہاں"; 201
  حرفوا الكلم عن مواضعه as "کلام و احکام کو تبدیل کیا"; 204 نقض بنيانه as
  "جڑ سے اکھاڑے گا", و as "لیکن"; 207 "ان کی" for his; 209 اجعل دائرة
  السوء عليهم as "شیطانوں کا گھیرا تنگ کر"; 219 المستودعة في مناحس
  الخلقة as "مخلوق میں سے نجس چیزوں کے لیے قرار دے رکھی ہیں"; 221-222
  دائرة/موكلة as "سروں پر ڈال دے"/"چھائی رہیں"; 224 غدو ورواح as "چاشت و
  ظہر"; 235 المذكر as "اعلان کرنے والے"; 242 رسلك as "نبیوں".
- Fixes: a dropped "اور" for و restored at the head of 30, 33, 37, 39,
  45, 46, 77, 97, 110, 117, 123, 134, 145, 157, 163, 195, 198; 148 "کو" added (the row
  has "وسیلہ بناتا ہوں موسٰیؑ بن جعفرؑ جو"); 21 "ہوکہ" spaced; 34 "ہو نے"
  and 99 "د یتا" joined; 98 "بہتر ین" now "بہترین"; 159 a comma between
  "دونوں پاک ہیں" and "دونوں پاک اصل ہیں"; 162 "تیرے جنت" now "تیری
  جنت"; 233 "چمکتا ہوں نور" (typo) now "چمکتا ہوا نور"; 240 پرودگار now
  پروردگار; موسٰی written موسیٰ (148, 157). The ؐ/ؑ the page puts after a
  plural or dual (19 "نبیوںؑ", 140 "امامؑ") or after آپ (86-95) is
  dropped; 9 and 78 keep (ص) after خاتم الانبیاء, the Prophet.

Left for a human to check: nothing in our Arabic; AL6's Persian (from
Ansarian, above) has 225-226 blank, while here the page's row 149 divides
cleanly at "فلاح" / "اور آخرت میں کامیابی دے".

Independent review (another agent, every new segment read against our
Arabic and the page's rows):
- No changes: no misaligned, mistranslated or mistyped segment found; the
  three blanks and the loose renderings above stand.

### Urdu for G30 (2026-12-04, PM)

The comprehensive ziyarat of the Imams from Misbah al-Za'ir, which had no
translation in any language, by the same workflow and conventions as the
batches above (`web_source.py duasco`, `deck_source.py align`, each segment
read against our Arabic, a row divided at the Arabic clause boundary in
order; ؐ/ؑ written (ص)/(ع); ﴿…﴾ written (…); ئ izafat written یِ;
"کیلئے" written "کے لیے"). `web_source.py` found all 250 rows, numbered
1-250 without gaps. Its instructions and merits come from the page's prose
between the rows.

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| G30 | The Comprehensive Ziyarat of the Imams (a.s.) | https://mafatih.duas.co/ziarat-jamia-mulhiqat (زیارت جامعہ ائمہ معصومینؑ, in the Mafatih's appendix: rows 1-250, the instructions between them, its introduction for the merits) | 239 of the 249 verses, 10 of the 18 labels and instructions (249 of 267 segments), and the merits |

- The other `ziarat-jamia*` pages are other texts: jamia-3 (the eighth
  Jamia of Tuhfat al-Za'irin, from the Arafah duas), jamia-4 (a pointer to
  Aminullah), jamia-5 (a pointer to the Rajabiyya), jamia-saghira, and
  jamia-kabira (G13).
- Blank:
  - 44 (وآمنها من عوارض الغفلة وصفاها من سوء الفترة): "فطری برائی سے
    پاک کر دیا" reads الفترة (languor) as فطرة, innate evil.
  - 97 (وانكروا منزلتكم ...): "آپ کے مقام پر حسد کیا", envied your
    position, for denied it.
  - 103 (وقمع الآثام) and 138 (وزرعت في قلوب اهلها الآثام): the page has
    "بتوں" (idols) for الآثام, sins, both times ("بتوں کو توڑنے", "بتوں
    کی محبت"); 119's بالآثام is "گناہوں".
  - 114 (اختطفوا الغرة وانتهزوا الفرصة): "تو دھوکے باز جمع ہو گئے"
    (the deceivers gathered) for seizing the unguarded moment.
  - 163 (قد رضت بالحديد اعضاؤه): "اعضاء بند لوہے کی زہر سے زخم زخم ہیں",
    wounded by the "poison" of iron, for limbs crushed by iron.
  - 194 (ولا لوحشة دخلت عليك اذ لا غيرك): "بوجہ خوف", out of fear, for
    the loneliness that "since there was none but You" explains.
  - 226 (وطهرني للموت وما بعده): "اور اس کے بعد پاک رکھ" (keep me pure
    after it) leaves out للموت, purify me for death.
  - 244 (وانعم العيش عيشي): the row has only "اور میری زندگی", the
    most pleasant living left out ("اور میری زندگی اور میری ہدایت کو
    بہترین ہدایت"; 245 takes the second half).
  - 265 (والسلام عليك ورحمة الله وبركاته): "اور تجھ پر سلام ہو" says it
    in the تو of the dua before it, as a greeting to God; it is the
    closing greeting to the Imam.
  - Not on the page: the tab labels 9, 19, 66, 91, 172, 187 and 210, and
    266 (the pointer to Dua Aliyat al-Madhamin, E3). 0 is the page's
    "غسل".
- Instructions: 1, 2, 10, 20, 67, 92, 173, 188 and 211 are the page's own
  lines before each step ("جب زیارت کیلئے غسل کرے تو کہے:", ...). 1 is the
  first sentence of the page's introduction; our English's second
  sentence (the steps follow the tabs) is not on the page and is left out.
- Divided at the Arabic boundary, in order: 37-38 (row 31), 48-50 (rows
  42-43; "اس کے فرشتوں" goes to 49 with ملائكته), 73-74, 75-76, 89-90
  (rows 81-82; "اور آپ تعریف والے ہیں" goes to 89 with وانت حميد),
  117-118 (rows 107-108; "تو انہوں نے اسے اٹھانے سے انکار کیا" goes to
  117 with وابت ان تحملها), 122-123 (rows 112-113), 145-146, 182-183
  (rows 170-171), 197-198 (rows 185-186; "کہ تو اس مخلوق سے جدا و الگ
  ہے" goes to 197), 246-247 (the verb "بنا دے" in 247, as 243 takes
  242's), 252-253. Joined: 45 (rows 38-39), 57 (50-51), 71 (63-64, with
  "اور" restored), 83 (74-75), 136 (126-127), 185 (173-174), 191
  (178-179), 238 (225-226).
- Moved between rows: row 23's last word "میں" opens 30 ("میں گواہ ہوں"),
  so 29 is "آپ پر سلام، خدا کی رحمت اور اس کی برکات ہوں"; row 213's
  closing "اے معبود!" opens 227, for its اللهم; rows 215-216 break a word
  ("بارونق ک" / "ر مجھ کو"), so 228 ends "کر".
- The salawat after the Prophet's name, which the page writes out at 89
  and 113 ("ان پر اور ان کی آل (ع) پر خدا رحمت کرے"), takes the name
  before it without its ؐ ("حضرت رسول", as AI3); 184's عليه السلام is the
  page's "ان پر ہمارا سلام ہو", so حسین drops its ؑ; 139 "سلمانِ محمدی"
  drops the page's ؐ (Salman's epithet, not the Prophet's name).
- Kept as printed but loose: 10 "جب حرم مبارک کے قریب پہنچے" (our English:
  at the gate of the shrine); 17 "جو میں لے کے آیا تھا"; 18 عافيته as
  "لباسِ امن"; 29 adds "آپ پر سلام"; 35 and 39 ودائع as "علوم"; 48 drops
  خالقي; 50 موالي as "سردار"; 62 حملتم as "باخبر کیا"; 69 "نور اسلام کے
  بدلے آپ کی دودھ بڑھائی ہوئی"; 101 سد الخلل as "تفرقہ مٹانے"; 104 drops
  نقع; 107 الساخرين as "ظالم افراد"; 112 اضبوا على النفاق as "نفاق میں
  محفوظ"; 115 "آپ (ص) کی میت چھوڑ کے چل دیے" for leaving him on his
  deathbed; 121 بقايا الاحزاب as "دیگر قبائل"; 123 مستقر سلطان الولاية as
  "حکومت اسلامی کے مرکز"; 124 names Imam Ali for معدن الوصية ("کے حامل علی
  (ع) پر حملہ آور ہوئے"); 125 "اپنے بھائی"; 132 اخوته as "مومن بھائی";
  137 عم شؤمها as "جگ ہنسائی"; 139 عقت as "نظر انداز کیا"; 140 فتقت بطن as
  "پیٹ پر لاتیں ماریں"; 142 غيرت المقام as "خلافت غیروں نے لے لی" (our
  English: changed the place of al-Maqam); 143 drops الدماء; 149 اهل
  الشبهة as "منافق افراد"; 158 ابناء العواهر as "زنازادوں کے بدکار بیٹے";
  160 فلق as "زخمی کیا"; 164 امعاؤه as "دل و جگر"; 179 شيعتكم as "محبوں";
  183 القاسطين as "تفرقہ ڈالنے والوں"; 184 drops يوم كربلاء and has
  "بدلہ لینے"; 190; 193 على شيء as "کے بعد"; 213 فجاءة as "حادثاتی"; 220
  الايناس as "قوت"; 234 اوثق الاشياء as "ذریعہ اعتماد"; 251 توفيقي as
  "مددگار"; 252 حولي as "محرک".
- Fixes: 76 شریعیت now شریعت; 121 "بّدو"; 124 "جانشینئ" written
  "جانشینیِ", "پرحملہ" spaced; 125 "کے بارے" now "کے بارے میں"; 208 "ور"
  now "اور"; 231 a leading "کہ" dropped; 248 پرودگار, and "اور" restored for
  و; 251 "پنا،ہ" now "پناہ"; 262 "مجھے" restored for لي ("اور بخش دے مجھے،
  میرے ماں باپ کو ..."); 106 ﴿خمس﴾ written (خمس); spacing in 3-4
  ("خداکی", "خداکے"), 26, 36, 58 ("سفیدپر"), 101-102, 118, 150, 186
  ("ہماراسلام"), 202; commas between clauses in 128, 130-133, 136, 251.
- Merits: our English's one paragraph is the page's introduction ("یہ وہ
  زیارت جامعہ ہے ... تحریر فرمائے ہیں۔"); where our English has
  "supplications and a prayer" at setting out, the page has the dua at
  setting out and the ghusl.

Left for a human to check, in our text (not changed):
- G30's bracketed variants: 44 [شَوَاغِلِ‏], 60 [اشْتَرَطَهٗ‏], 135
  مُقْذِعَةً [مُشْرِعَةً], 139 [وَعَنَّفَتْ‏], 147 [وَالسَّوْءَةِ]; the page
  prints the first reading in each, except 135 (مشرعة only) and 44 (سوء
  الفترة, without شواغل).
- G30 142 غيرت المقام: the Urdu Mafatih reads it as the caliphate taken
  by others, our English as moving al-Maqam; the Urdu is kept as printed.

Independent review (another agent, every new segment read against our
Arabic and the page's rows):
- No changes. Two more loose renderings, kept as printed: 182 المتقدمين
  as "جنگ آزما" (battle-tried, for those who came before), and 201
  "تعلقِ حرمت" (the page's, for حرمة التعلق, the sanctity of holding to).

### Urdu for AE19 (2026-12-04, PM)

The verses of the other forms of Imam al-Reza's ziyarat, whose labels and
instructions already had Urdu, by the same workflow and conventions as the
batches above (`web_source.py duasco`, each segment read against our
Arabic, a row divided or trimmed at the Arabic clause boundary; ؐ/ؑ written
(ص)/(ع), (س) for Lady Fatimah; ولئ written ولیِ, "لئے" "لیے"). AE19's
forms all come from al-Sahifa al-Radawiyya, not the Mafatih, so the
candidate pages (ziarat-imam-reza-2, dua-ziarat-imam-reza,
ziarat-wida-imam-reza) are other forms; every page in the sitemap (697)
was scraped and AE19's verses matched against all 23,860 rows. Only where
one of our forms runs, verse after verse, through a passage the Mafatih
also prints is its Urdu used; a lone stock phrase (يا ارحم الراحمين,
اللهم صل على محمد وآل محمد, the shahadah) found on an unrelated page is
not used in a form that is otherwise not on the site. Every page used
numbers its rows without gaps (web_source.py skipped none).

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| AE19 | Ziyarat of Imam Ali al-Reza (a.s.) — Other Forms | From Rawdat al-Adhkar: https://mafatih.duas.co/ziarat-imam-reza (rows 30-34 and 100-146, the Mafatih's first ziyarat, which this form follows), https://mafatih.duas.co/ziarat-imam-reza-2 (rows 7-8, 21-25), https://mafatih.duas.co/ziarat-ashoora (rows 76-86, the Imam Husayn passage), and for single verses of the same passage ziarat-imam-hussain-3 (11), ziarat-imam-hussain-adaab (14), ziarat-rajab15 (37), ziarat-imam-ali-6 (145), munajat-kufa (71). From Tuhfat al-Za'ir: https://mafatih.duas.co/namaz-ziarat-imam9 (rows 24-42, the dua after Imam al-Jawad's ziyarat prayer), https://mafatih.duas.co/dua-after-ziarat-imams-2 (rows 1-24) | 80 of the 416 verses; with the 31 lines already done, 111 of 447 segments. No merits (the note is about al-Sahifa al-Radawiyya's sources, which the site does not have) |

- **Not on the site, left empty:** the forms from al-Kitab al-Atiq
  al-Gharawi (2-53), Ziyarat-e Haft Hadith (169-251) and Imam al-Zaman in
  the shrine (440-446); of Rawdat al-Adhkar, the greeting on seeing the
  dome (56-63, Jamia-Kabira-like but worded differently) and the asking
  of permission (65-81); of Tuhfat al-Za'ir, everything but 390-419 (the
  greetings 255-373, the opening names of God 375-389, and the farewell
  423-437). Pieces of them are on the site (the four tasbihat, single
  greetings of Ziyarat Jamia and of Imam Ali's ziyarats, names from
  Jawshan Kabir and Dua Mashlool), but not as these passages.
- **Blank in the filled passages** (our Arabic differs from the page's):
  - 92 نجي الله ("confidant"): the page has نبي الله, "جو نبئ خدا ہیں".
  - 99 (وارث سيدة نساء العالمين فاطمة الزهراء), 103 (... الامين), 104
    (... الكاظم), 105 (الغريب المسموم المقتول), 106 (اشهد بالله): the
    page's rows lack سيدة نساء العالمين, الامين, الكاظم, the last three
    epithets, and بالله.
  - 110 and 135 (عليك سلام الله يا مولاي ...), 130 (صلى الله عليك يا ابن
    رسول الله), 146 (ولعنة الله على قاتل الحسين), 152-154, 157-160, 163:
    on no page.
  - 118 (فان لك عند الله مقاما محمودا وجاها وجيها في الدنيا والآخرة):
    the page's فلك عند الله مقام محمود وانت عنده وجيه.
  - 119 (وصلى الله على محمد وآله اجمعين): only Dua Mashlool has it, with
    "آلؑ محمدؐ" for its آله.
  - 121 (... واتوسل اليك بولايتهم): the page has بحبهم وبولايتهم, without
    the second verb.
  - 132 (روحك الطيب وبدنك الزكي), 133 (صبرت واحتسبت), 134 (ولعن الله من
    ظلمك): the page's rows lack الطيب/الزكي, واحتسبت, and the second
    curse.
  - 144 (السلام على الحسن والحسين ...): Ziyarat Ashura's row has only
    الحسين.
  - 420 (وترزقني توبة نصوحا ...): the page's وأسألك يا رب توبة نصوحا;
    its Urdu ("اور تجھ سے سوال کرتا ہوں ... سچی توبہ کا") does not read
    without the verb.
- **Small differences kept:** 90 عماد الدين (the page عمود الدين, both
  "pillar"); 91 صفي الله (صفوة الله); 113 حوائجي (حاجتي, "میری حاجت
  روائی"); 136 امام الهدى and 161 الامام الهادي both take the page's "امام،
  رہبر، سرپرست، رہنما" (reza-2 row 22, الامام الهادي); 137 and 162
  بموالاتك take the page's "آپ کی ولایت سے" (بولايتك); 143 has no مني
  ("میرے لیے" kept, as our English "my last visit"); 390 وان ترحم takes
  the page's imperative وارحم ("اور رحم کر"); 398 حاسدا ولا عدوا (the
  page's عدوا ولا حاسدا ابدا); 409 اولى حاجاتي (اول حاجتي).
- **Trimmed or joined** (the rows' own words, at our boundaries): 83
  rows 30-31 without the "اور" our على lacks; 85 rows 33-34, "اور"
  restored for و; 98 rows 109-110 without علی and "اور رب کائنات کے رسولؐ
  کے جانشین" (our verse has neither); 102, 112, 116, 124-125 (rows 138-139
  divided at واتهموا نبيك / وجحدوا), 127 (rows 141-142 without the row's
  يا رحمن, since our 128 is يا ارحم الراحمين, taken from
  ziarat-imam-ali-6), 147, 148; 115 row 130 without يا مولاي; 141
  ziarat-imam-hussain-3 row 11 without its السلام عليك (our verse
  continues 140); 151 ziarat-rajab15 row 37 and reza-2 row 21's ورحمة
  الله وبركاته; 390-400 namaz-ziarat-imam9 rows 24-42 (يا كريم, which the
  page leaves untranslated at the end of row 25, is its "اے داتا و سخی" at
  the head of row 26, our 391; rows 37-39 are not in ours); 405 rows 5-6
  without راجيا رحمتك ("امید رکھتا ہوں تیری رحمت کی"), which ours lacks;
  419 rows 24-25 without والمواظبة عليها وتنشطني لها and ومحارمك وتدفعني
  عنها.
- **Kept as printed but loose:** 108 مخلصا as "خلوص سے" (restored, as AE3
  181 has it) and اليقين as "شہید ہو گئے"; 116 drops وافدا; 124 بدلوا
  نعمتك as "نعمت کو اس کی جگہ سے ہٹایا"; 127 عليهم as "ظالموں پر"; 141
  اناخت برحلك as "یہاں اپنی سواریاں کھڑی کرتی ہیں"; 145 begins "سلام ہو"
  (its row continues Ashura's السلام على الحسين); 147 العن as "محروم کر
  اپنی رحمت سے" and على ذلك dropped; 148 شايعت وبايعت وتابعت as "شریک
  اور ہم رائے"; 394 تغفر as "پردہ پوشی کر دے"; 395 "فرمانبرداری دے"; 405
  ركنك as "رحمت کے ستون"; 417 drops برهم; 418 ذلك as "میری یہ دعا".
- **Fixes:** 396 "اس کا بدلے" now "اس کے بدلے"; 398 "مو قع", 148 "پربھی",
  140 "آپ پراے" spaced; 416 "دوستی ومحبت" spaced; 418 پرودگار now
  پروردگار; 117 "لئے" now "لیے"; 87 ولئ written ولیِ; 126 آلِ محمدؑ
  written "آل محمد (ص)" as AE3 206; 95-96 موسٰیؑ/عیسٰیؑ written موسیٰ
  (ع)/عیسیٰ (ع), as AE3.

Left for a human to check, in our text (not changed):
- AE19 92 نَجِيِّ اللّٰهِ: the Mafatih's parallel (Ziyarat Warith, the
  first Mashhad ziyarat) has نبي الله; our English follows نجي.

Independent review (another agent, every new segment read against our
Arabic and the page's rows):
- 98: "امیر المؤمنین (ع)" - the page's ؑ sat on علی, which was cut with it,
  leaving the title bare; AE3 215 and AL6 11 write it with (ع).

### Dua Sanamay Quraish — ShianeAli.com booklet (2026-11-16)

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| E37 | Dua Sanamay Quraish | *دعائے صنمی قریش اردو ترجمہ*, ShianeAli.com, https://archive.org/details/20220820_20220820_1028 (PDF dated 2021-12-13) | all 64 (63 filled + existing 61) |

A nine-page booklet (an introduction, then the dua in Arabic and Urdu rows
that alternate); it names no translator, only the publisher (ShianeAli.com). Its introduction cites
*Misbah* of al-Kaf'ami p. 552 and *Bihar al-Anwar* vol. 82/85 p. 260, and
has the merits (not used yet). The scan has no text layer, so the Urdu was
transcribed by eye from the page images. Each Urdu row runs about half a
line ahead of the Arabic row above it, so the Urdu was read as one text and
divided at our segment breaks through the Arabic, in order. 16 ends with
no verb: its "ملا ڈالا" closes 17. Bracketed glosses that explain a word
(تبدیل, نشانیوں, خانہ نبوت, دوزخ, خراج, ...) are kept as printed;
glosses naming people are left out, as in the Persian. Honorifics are
written (ص)/(ع), as the booklet has them.

- **Segment 0** is the corpus-standard Urdu Basmala, as in D2 and I74; the
  booklet's is "شروع اللہ کے پاک نام سے جو بڑا مہربان نہایت رحم والا ہے".
- **Our own, or changed from the booklet:**
  - 3: the booklet's Arabic adds وابنيهما ("دونوں کے بیٹوں اور بیٹیوں پر");
    ours has only the daughters, so "دونوں کی بیٹیوں پر".
  - 38 (second half) and 39: the booklet has "معصومہ عالم کو شہید کرنے"
    for بطن فتقوه, "حضرت محسن کو شہید کرنے" for جنين اسقطوه and "معصومہ
    عالم کے پہلو کو زخمی کرنے" for ضلع دقوه, which name people instead of
    translating. Ours, in its "... کے عوض" pattern: "پیٹ کو چاک کرنے",
    "جنین کو ساقط کرنے", "پسلی کو توڑنے".
  - 50 (first half): the booklet's "وہ معین راہیں جنہیں چھوڑ دیا گیا"
    doesn't translate دباب دحرجوها; ours is "وہ کپے جنہیں لڑھکایا گیا"
    (the Gujarati has કુપ્પા too). Its second half (کجی) is the booklet's.
  - 44: the booklet's Arabic is العنهم, ours العنهما, so "ان دونوں پر".
  - Left out: "نبی (ص) کی" before تحریر (40), "(رسول کے)" before
    دھتکارے ہوئے (26), and "جان بچانے کے لیے" in 49 (the Arabic has only
    "the hill they climbed").
  - 28: the booklet prints "اور واجب میں تغیر کرنے کے عوض" twice; it is
    kept once. 54: the booklet brackets its whole first clause; the
    brackets are dropped.
- **Kept as printed but worth knowing:** 35 has "ظلم" while the booklet's
  own Arabic, like ours, reads وَظِلٍّ (the Persian does the same); 47
  نكثوها is "بھلا ڈالا"; 22 renders the Quran's وما ادراك as "اور تو خوب
  جانتا ہے"; 63 آمین رب العالمین is "اے عالمین کے پروردگار میری دعا کو
  قبول فرما"; 60 adds "باطل" before احکام.
- An Urdu reader should still check this one against the scan.

### The Quran translation, reused

- **A4 Ayat al-Kursi** (ur, fa, gu): segments 1-3 are 2:255-257, copied from
  each language's Al-Baqarah (A6 segments 257-259). Its opening narration
  is untranslated.
- **D1 General Taqibaat** (ur): the page has no Arabic, only an English
  introduction. The Quran quotes in it (2:186, 3:191, 27:62) are copied from
  the Urdu Quran; everything else is our own wording.

### mafatih.net Urdu Mafatih — G52 (2026-10-25)

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| G52 | Ziyarat of Lady Fatimah al-Zahra (sa) | https://mafatih.net/?p=2985 (Urdu *Mafatih al-Jinan*) | all 64 (61 filled + existing 0, 12, 63) |

- **G52:** Published on mafatih.net under زیارتِ حضرت فاطمہ زہراءؑ (Urdu Mafatih
  al-Jinan). The 25 published translation blocks were partitioned into
  consecutive verbatim slices across the 61 Arabic segments; every slice is an
  exact substring of its block and the slices jointly reproduce each block
  word-for-word (100% per-anchor audit: anchors verified in order against each
  block's Arabic; monotonic, no drift). Two published word-order interleaves
  are documented rather than silently reordered: in block 5–8 the Urdu renders
  the salawat (segment 7's Arabic) at the end of the sentence, so the
  consecutive partition places the wasi clause slice on 7 and the salawat slice
  on 8; blocks 19–21 and 22–24 are single-phrase renderings split mid-phrase
  (20/21, 23/24). Segment 56's Arabic (مُتَبَرِّئٌ) is spelled by mafatih.net
  with U+06CC ی where the app anchor normalizes the hamza letter away.
  Existing segments 0, 12, 63 and the merits text are preserved as-is.

### duas.org / ur.wikishia.net Urdu — G11 (2026-10-26)

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| G11 | Ziyarat Nahiya (Ziyarat al-Nahiya al-Muqaddasa) | https://www.duas.org/ppt/Ziyarat-Nahiya_Ara_Eng_Urdu_Transliteration.pptx (cross-checked against https://ur.wikishia.net/view/زیارت_ناحیہ_مقدسہ) | 380/493 (362 filled + 18 preserved) |

- **G11:** Ziyarat al-Nahiya al-Muqaddasa (the ziyarat of Imam Husayn (as)
  attributed to Imam al-Mahdi (atfs)). The primary source `mafatih.duas.co`
  lacks Ziyarat Nahiya (verified across its 697-page sitemap and search index;
  Sheikh Abbas Qummi's standard *Mafatih al-Jinan* does not contain this
  ziyarat). The text was sourced from the published bilingual/trilingual Urdu
  presentation on `duas.org` (`Ziyarat-Nahiya_Ara_Eng_Urdu_Transliteration.pptx`,
  211 slides covering segments 1 to 368) and cross-checked against the published
  Urdu text on `ur.wikishia.net/view/زیارت_ناحیہ_مقدسہ`.
  - **Segments 1–368 (Ziyarat proper):** All 368 segments were filled verbatim
    from the 211 published deck slides. Multi-anchor slides were partitioned
    into contiguous verbatim substrings matching each anchor boundary;
    concatenating the split slices reproduces the published Urdu slide verbatim
    (modulo whitespace).
  - **Preserved anchors (18 segments):** Preserved byte-for-byte from existing
    master/template translations:
    - Opening heading: 0 ("زیارت")
    - Text anchors: 269 ("تو رحمت فرما محمد (ص) و آلِ محمد (ص) پر"), 270 ("مجھے ان کے گروہ میں محشور فرما"), 289 ("ہم چاہتے ہیں کہ رحمت فرما محمد (ص) و آلِ محمد (ص) پر"), 295 ("اور میرے لئے آئندہ نسلوں میں سچی زبان اور ذکر خیر قرار دے"), 302 ("اپنی رحمت سے اے سب سے زیادہ رحم کرنے والے۔"), 368 ("اپنی رحمت سے اے سب سے زیادہ رحم کرنے والے۔")
    - Post-ziyarat ritual headings and instructions: 369 ("نماز زیارت اور دعائے قنوت"), 370, 487, 489, 490, 492
    - Post-ziyarat prayer anchors: 388, 425, 426, 432, 481
  - **Segments 207/208 (auditor correction, 2026-10-26):** slide 126 of the
    deck prints its two Urdu phrases in the opposite order to its Arabic
    (swords phrase first, horses phrase second). The two segments were
    assigned by meaning so each matches its own Arabic anchor; each is a
    verbatim substring of that slide's published Urdu.
  - **Unfilled segments (113 segments):** Segments 371–387, 389–424, 427–431,
    433–480, 482–486, 488, 491 (all within the post-ziyarat two-rak'ah prayer
    and Qunoot supplication) were left blank (`""`) per prompt guidelines
    because no published Urdu translation exists in *Mafatih al-Jinan*,
    `mafatih.duas.co`, `duas.org`, or `ur.wikishia.net`. No machine translation
    or original composition was used.

### Turned down

- **duas.org's Ziyarat Jamia Kabira and Dua Alqama decks**: their Urdu is
  machine-translated from the English. For example, عيبة علمه comes out as
  "اس کے علم کی شرمندگی" and المستغيثين as "مدد کے لئے فون کرنے والوں".
- **duas.pro** (the first batch, never merged): its Persian is a machine
  translation of the English.

## Roman Urdu

`ur_Latn/` is not from a source: each file is the matching `ur/` file
respelled in English letters by `docs/ROMAN_URDU.md`, so its source is
whatever the Urdu's is, listed above. Done (2026-12-28): the
Quran (A2-A118) with its merits, and Kumayl (E31),
Ziyarat Ashura (G4), Hadith al-Kisa (E14), Tawassul (E24), Ahad (E18),
Ziyarat Warith (G6), Aminullah (G2), Aal-e-Yasin (G1), Arbaeen (G3), Jamia
Kabira (G13), Mashlool (E27), Mujeer (E28), Alqama (E8), Jawshan Kabir (E29),
Munajat Shabaniyah (Y4), Nudba (E34), Simat (E26), Iftitah (AA10), Sabah (E35),
the taqibaat of the five prayers (D1-D10) and D12, the seven weekday duas (J4,
K1, L1, M1, N1, O1, Q1), the short duas E1, E4 (Adeela), E5, E16, E19 (Faraj),
E20, E21, E33 (Noor) and E160 (Nad-e-Ali), and the short ziyarats G12 and G76,
each with its merits note where the Urdu has one. Added 2026-12-29: the
ziyarats of the weekdays (J3, K3, L3, M3, N3, O3, Q3), the fifteen Whispered
Prayers (H1-H15) and Munajat Amir al-Mu'minin (H17), Dua Amaan (E9), Asharat
(E10), Yastasheer (E11), Sanamay Quraish (E37), Marifat (E155), Sad Subhan
(E36), the short duas E6, E7, E12, E22, E38 and E45, the ziyarats G5, G7
(Hazrat Abbas), G52 (Lady Fatimah), G68 (Imam Reza), G72 and G77 (Imam
al-Mahdi), G73 (Lady Zainab) and G82 (Lady Ruqayya), and for Rajab and Shaban
X17, Y2, Y3, Y7 and Y11.

Added 2026-12-30, for Shaban and Ramazan: the rest of Shaban (Y1, Y5, Y6, Y9,
Y10), the ziyarat of 15 Shaban (G74) and Namaz of Jafar Tayyar (F11); the
Ramazan aamaal and duas (AA1-AA5, AA9, AA11-AA27, AA29-AA49, Abu Hamza being
AA12), the daily duas of its days (Z1-Z31), G14, G51, G53, G79, and Eid
al-Fitr (AD1-AD5, AS46). Jawshan Saghir (E30) and AS31 are not done.

Added 2026-12-30, for the last week of Rajab: X1-X5 (with their daily and
general aamaal), Namaz-e-Salman (X10), the Mab'ath night and day (X15, X18)
and Imam Ali's ziyarat of that day (AK19), and for 25 Rajab the ziyarats of
Imam al-Kazim (G67, AH2) and his salawat (E135). The first night and the
13th-15th (X6, X7, X11-X14) are not done.

Also 2026-12-30, the most-opened still in English: Namaz-e-Ghufaila (F5),
Namaz-e-Shab and its short form (F2, F3), E2, E3, E15, E25, E61, E154, E156
and the ziyarats G64, G65, G69, G70 and G81.

Left from that pass: AA1's merits lack the English's opening paragraph in Urdu
(Persian, Arabic and Gujarati too); Y9:11-13 reads as one person where the
Arabic speaks of the Imams; AA19:12 ان کے بدلے and 18 کے بجائے could be clearer;
AA22:234 الْمَعْصِيَة may be a source slip for الْمُصِيْبَة; G74:73 uses آپ among
تم (the published wording).

Doubts left in the Urdu as they are: E26:32 سنگسار بنایا (the Arabic is رُجُومًا,
missiles), E4:26 دلیل for وَالْعِلَّةِ, E34:249 ہم پر and ہمارے لیے together, G72:12
سمیٹیں گے (the Arabic's subject is Allah, سمیٹے گا), G5:12 (the Urdu follows a
source without our Arabic's صاحب), H17:7-8 (لَا يَجْزِي is "won't avail", not
"won't be punished for"), Y11:12 صرف (not in the Arabic), E6:28 ادا کر دے (perhaps
ادا کرا دے).

Slips in the Urdu found while respelling are fixed in `ur/` too (typos, lost
words, agreement; each checked against the Arabic). The Quran's Urdu is Allama
Zeeshan Haider Jawadi's; Tanzil's copy (`tanzil.net/trans/ur.jawadi`) has the
same slips, so it can't settle them, and a fresh import from it would bring
them back.
Three verses are mended from the scanned *Anwar-ul-Quran*
(archive.org, `anwaar-ul-quran-para-01-10-...`, `-11-20-...`, `-21-30-...`),
which prints another translator's text outside Al-Baqarah, and the Arabic: 5:110
is that book's translation whole (Jawadi's copies repeat 5:116 there), 9:94
regains "کرو ہم تصدیق" and 41:47 has شگوفوں for the meaningless تِوروں
(owner, 2026-12-28: no need to keep to Jawadi where he is wrong).

Added 2027-01-01 (5.0.0), respelled from the Urdu and each read beside it by
an independent reviewer: the zikr titles and recording names (`index.json`),
the Aamaal Tracker, Learn Namaz, the Ziyarat Guide, the calendar events and
the hadith of the day. Surah titles stay in English.

## Persian

### erfan.ir — AH2, AL5 (2026-10-25)

Ostad Hossein Ansarian's published *Mafatih al-Jinan* translation on erfan.ir
(cross-checked against valasr.app) was used to fill Persian translations for these two
Kazimayn and Samarra ziyaraat. Per-anchor audit 2026-10-25: every filled segment is a
verbatim substring of the erfan.ir published Persian block containing that segment's
Arabic anchor (AH2 190/190, AL5 149/149; block order monotonic within each tab). Where published blocks spanned adjacent template segments,
they were divided cleanly by meaning at the Arabic phrase boundaries into verbatim
substrings without altering or composing any words.

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| AH2 | Ziyarat of Imam Musa al-Kazim (a.s.) — Kazimayn | https://erfan.ir/mafatih282 (cross-checked at https://valasr.app/library/mafatih/زیارت-مخصوص-امام-موسی-کاظمع) | 195 of 201 |
| AL5 | Ziyarat of Imam Ali al-Naqi al-Hadi (a.s.) — Samarra | https://erfan.ir/mafatih303 and https://erfan.ir/mafatih674 (cross-checked at https://valasr.app/library/mafatih/زیارت-مخصوص-امام-هادی and https://valasr.app/library/mafatih/صلوات-بر-علی-بن-محمدعلیهالسلام) | 157 of 158 |

- **AH2 (Ziyarat of Imam Musa al-Kazim):** 190 verse segments (95 segments each across
  Tab 1 and Tab 2) were filled from Ostad Hossein Ansarian's published Mafatih al-Jinan
  translation on erfan.ir (`mafatih282`). Segments 0, 1, 100, 101, and 200
  (headings and instruction lines) were preserved verbatim from the shipped file.
  Tab 2 (segments 101–200) contains the exact same Arabic verses as Tab 1 (segments 0–100),
  so segments 102–199 match segments 2–99 verbatim.
  Segments left blank:
  - Segments 21–22 and 121–122 (`اَلسَّلاَمُ عَلَيْكَ يَا مَوْلاَيَ مُوسَىٰ بْنَ جَعْفَرٍ` /
    `وَرَحْمَةُ ٱللَّهِ وَبَرَكَاتُهُ`) are left blank: in Ansarian's published Persian
    the salutation and benediction are merged and inverted
    («سلام و رحمت و برکات خدا بر تو ای مولای من موسی بن جعفر»), with the benediction preceding
    the vocative name, preventing contiguous ordered partitioning without reordering or
    swapping phrases.
  - Segments 99 and 199 (`وَرَحْمَةُ ٱللَّهِ وَبَرَكَاتُهُ`) are left blank: in published
    Ansarian combines the terminal benediction into the opening salutation
    («پس درود و رحمت و برکات خدا بر تو و پدران و اجداد و فرزندان و شیعیان و دوستدارانت باد.»),
    leaving four Arabic segments with only three published Persian clauses and no distinct
    clause of its own for segment 99/199.
  - Recension-variant alignment: segment 87 restores the published Ansarian reading «گواهی می‌دهم...»
    as printed on erfan.ir (the valasr.app digitization drops the initial letter «گ»).
  - 195/201 segments translated (6 segments left blank: 21, 22, 99, 121, 122, 199).
- **AL5 (Ziyarat of Imam Ali al-Naqi al-Hadi):** 149 verse segments were filled from
  published Mafatih al-Jinan on erfan.ir: segments 4–136 from `mafatih303`, and
  segments 138–157 from `mafatih674`. Segments 0, 1, 2, 3, 20, 22, 90,
  and 137 (tab labels, headings, and instruction lines) were preserved verbatim from the
  shipped file.
  Segments left blank:
  - Segment 21 (`اَللّٰهُ اكْبَرُ`) is left blank: in the published source,
    the Takbir recitation is embedded within untranslated instructional prose
    («...و صد مرتبه «اللّٰهُ أَکْبَرُ» بگو و بخوان:») without a dedicated Persian translation.
  - Multi-segment published blocks were divided cleanly at anchor boundaries into contiguous
    ordered substrings.
  - 157/158 segments translated (1 segment left blank: 21).


### Mafatih al-Jinan (Sheikh Abbas Qomi, Hossein Ansarian)

Canonical translations from published editions of *Mafatih al-Jinan* (Sheikh Abbas
Qomi, Hossein Ansarian, Allameh Majlesi) were used to translate the 9 famous duas
and ziyaraat that already had 1-to-1 Urdu segment mappings in `assets/zikr_i18n/ur/`.
Each segment was checked and aligned against the Arabic text and English references
to preserve exact verse correspondence:

| uid | Zikr | Translation Source | Segments |
| --- | --- | --- | --- |
| E24 | Dua Tawassul | Mafatih al-Jinan | 88 + merits |
| E10 | Dua Asharat | Mafatih al-Jinan (erfan.ir/mafatih42) | 66 |
| G2 | Ziyarat Aminullah | Mafatih al-Jinan | 62 + merits |
| E28 | Dua Mujeer | Mafatih al-Jinan | 96 + merits |
| G4 | Ziyarat Ashura | Mafatih al-Jinan | 128 + merits |
| E14 | Hadith al-Kisa | Mafatih al-Jinan | 132 |
| AA10 | Dua Iftitah | Mafatih al-Jinan | 189 + merits |
| E31 | Dua Kumayl | Mafatih al-Jinan | 271 |
| E26 | Dua Simat | Mafatih al-Jinan | 194 |
| E34 | Dua Nudba | Mafatih al-Jinan | 284 + merits |

Heading and instructional lines (e.g. in Dua Simat and Dua Nudba) were translated
into standard Persian corresponding to the original *Mafatih* directives.

### valasr.app — Persian Mafatih (2026-10)

valasr.app's Mafatih library pairs each Arabic passage with exactly one Persian
line of the published *Mafatih al-Jinan* translation — the same Ansarian text as
hawzah.net's serialized Mafatih (collection 79461). Where one published line
covers two of our segments it was divided by meaning at the Arabic phrase
boundary.

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| G1 | Ziyarat Aal-e-Yasin | https://valasr.app/library/mafatih/زیارت-ال-یاسینیس-امام-زمان | 159 |
| Y4 | Munajat Shabaniyah | hawzah.net Mafatih (collection 79461, item 11183) | 140 |
| E8 | Dua Alqama | valasr.app/library/mafatih (دعای علقمه); cross-checked at https://hawzah.net/fa/pray/View/79461/7195/دعاى_علقمه_بعد_از_نماز_زیارت_عاشوراء | 185 of 186 |
| E27 | Dua Mashlool | https://valasr.app/library/mafatih/دعای-مشلول; cross-checked at https://erfan.ir/mafatih44/دعای-مشلول-کلیات-مفاتیح-الجنان-با-ترجمه-استاد-حسین-انصاریان | 257 + merits |

- **E27:** valasr.app's published Persian pairs with Arabic blocks (85 blocks for 257 segments); clauses were mapped verbatim to segments 0–256 at the Arabic phrase boundaries. Published Persian merits text from block 0 of valasr.app (cross-checked with erfan.ir) was populated into `merits`. Per-anchor audit corrections and documented exceptions: segments 4, 28, 96, 115, 119, 120, 135, 199 and 220 take the exact wording of their own valasr block (an earlier draft carried cross-zikr template wording for the same Arabic phrases); segments 102–103 are a documented verbatim split of the single published phrase «ای برآورنده خواسته‌ها و نیازها،» (valasr block 30; identical merged phrasing in erfan.ir and hawzah.net 79461/6420) at the الطلبات/الحاجات anchor boundary; segment 94's Arabic (يَا ذَا الْعِزَّةِ وَالسُّلْطَانِ) is absent from valasr's Arabic blocks but its Persian «ای دارای توانمندی و سلطنت،» is verbatim in the erfan.ir/hawzah.net rendering of the same published translation; segments 1 and 3 (standalone basmala) keep the corpus-standard published basmala «به نام خداوند بخشنده بخشایشگر» — valasr merges the basmala into block 1 under a different rendering; segment 255 keeps «ستایش» where the valasr/hawzah digitization prints the non-word «ستایس» — the segment is byte-identical to E28's already-shipped closing segment for this same Arabic line, and the same published translation prints «ستایش ویژه» for this phrase elsewhere in Mafatih (cf. E31/G4 in this repo).
- **G1:** valasr's page repeats one salutation in its Persian (the
  «سلام بر تو وقتی که می‌خوانی و بیان می‌کنی» line appears again at the head of
  the نماز/قنوت passage); we follow the Arabic — segment 24 carries only the
  نماز/قنوت line. valasr prints no separate Persian for segment 151
  (صَلَّى اللّٰهُ عَلَيْهِ وَآلِهِ) and its Arabic omits the
  وَاجْعَلْنِي اللّٰهُمَّ مِنْ أَنْصَارِهِ passage; segments 151–153 follow the
  same published translation as printed in other editions of this dua.
- **E8:** segment 87 (وَمُغِيثٌ لَامُغِيثَ سِوَاكَ) is left untranslated: the
  published Persian gives the کافی/مفرّج/مغیث/جار sequence three clauses for
  its four Arabic phrases, with no clause of its own for مغیث. Left blank
  rather than composed.

### Ziyarat Jamia Saghira (erfan.ir)

| uid | Zikr | Source |
| --- | --- | --- |
| G12 | Ziyarat Jamia Saghira | https://erfan.ir/mafatih317/ (Hossein Ansarian's Kulliyat Mafatih al-Jinan) |

Ansarian's translation, as published; one long sentence of his is divided
across segments 10-20 by meaning. A4 reuses the Persian Quran (see Urdu).

erfan.ir's per-dua pages (`erfan.ir/mafatih<N>/...`, indexed from
`erfan.ir/farsi/mafatih`) load from a local machine with a browser
User-Agent; cloud sessions could not reach them.

### Ziyarat Jamia Kabira (valasr.app)

| uid | Zikr | Source |
| --- | --- | --- |
| G13 | Ziyarat Jamia Kabira | https://valasr.app/library/mafatih/زیارت-جامعه-کبیره (published Persian Mafatih al-Jinan translation) |

The published page pairs each Arabic passage with exactly one Persian line,
matching the app's segments; 414 segments.

### valasr.app — E144, G6, E18 (2026-10)

Ostad Hossein Ansarian's published *Mafatih al-Jinan* translation on valasr.app
was used to fill Persian translations for these three zikrs. Where published
sentences spanned adjacent template segments, they were divided cleanly by meaning
at the Arabic phrase boundaries without altering or composing any words.

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| E144 | Salawat of Abul Hasan al-Zarrab al-Isfahani | https://valasr.app/library/mafatih/صلوات-ابوالحسن-ضراب-اصفهانی | 168 of 170 + merits |
| G6 | Ziyarat Warith | https://valasr.app/library/mafatih/زیارت-هفتم-زیارت-وارث (tabs 1-3); tab 4 (Hazrat Abbas) from https://valasr.app/library/mafatih/زیارت-امام-حسینع-در-شبهای-قدر | 80 of 80 |
| E18 | Dua Ahad | https://valasr.app/library/mafatih/دعای-عهد | 38 of 42 + merits |

- **E144 (Salawat Abul Hasan al-Zarrab al-Isfahani):** 166 verse segments
  were filled from Ostad Hossein Ansarian's published Mafatih translation on valasr.app.
  Segments 0 and 169 (introductory and concluding instructions) were preserved verbatim
  from the shipped file. The published introductory narration provided the full merits
  text. Segments 122 (`وَبَلِّغْهُ اَفْضَلَ مَا اَمَّلَهٗ`) and 166 (`وَبَلِّغْهُمْ اَقْصٰى آمَالِهِمْ`)
  are left blank (deleted): in Ansarian's Persian, the adverbial/prepositional complements
  (`در دنیا و آخرت` in 123; `دینی و دنیوی و آخرتی‌شان` in 167) precede the governing verb
  (`برسان`), preventing contiguous, ordered partitioning without dropping or reordering words.
  Segments 132–133 (`وَلَا بَاطِلَ عِنْدَهٗ` / `وَلَا بِدْعَةَ لَدَيْهِ`) partition the published
  line `و باطل و بدعتی همراه آن نماند` into contiguous slices `و باطل` and `و بدعتی همراه آن نماند`.
  Recension-variant mappings: seg 14 (`وَاَفْلِحْ حُجَّتَهٗ` maps to published line with `وَأَفْلِجْ`);
  seg 16 (`وَاَضِءْ نُوْرَهٗ` maps to published line with `وَأَضِئْ`). Segment 96 follows the
  published line ending at `پیوسته` (omitting composed `و خوشایند`); seg 158 uses verbatim published
  `و دستاویز` (omitting composed `محکم`); seg 161 uses verbatim start `و بر ولیت`; seg 168 uses
  verbatim published `زیرا تو بر هر کاری توانایی.`. 168/170 segments translated (2 blank segments).
- **G6 (Ziyarat Warith):** 76 verse segments were filled from published Mafatih al-Jinan
  on valasr.app. Tabs 1–3 (Imام Husain, Ali Akbar, Shuhada) are from the Ziyarat Warith
  chapter; tab 4 (Hazrat Abbas) is the short ziyarat from the Qadr nights chapter (matching
  the same structure used in Urdu G6). Tab labels 0, 47, 57, and 70 were preserved verbatim
  from the shipped file. G6 has no merits note in the English source, so merits remains absent.
  Recension-variant mappings and verbatim alignment:
  - Tab 1: Seg 7 (`اَلسَّلَامُ عَلَيْكَ يَا وَارِثَ عَلِىٍّ اَمِيْرِ الْمُؤْمِنِيْنَ وَلِىِّ اللهِ`)
    maps to published line `سلام بر تو ای وارث امیرمؤمنان ولی خدا،` (published Arabic recension
    reads `السَّلامُ عَلَيْكَ يَا وارِثَ أَمِيرِ الْمُؤْمِنِينَ عَلَيْهِ السَّلاٰمُ`). Segments 7-8
    and 9-10 cleanly partition blocks 31 and 32 into verbatim contiguous slices. Seg 11 takes the
    verbatim first slice of block 33. Segments 14-15 map to block 34 (`الصَّلوٰةَ` vs `الصَّلاةَ`),
    partitioned cleanly.
  - Segments 33-34 use verbatim published `ریشه تقوا و نشانه‌های هدایت` and `و دستاویز محکم و حجّت بر اهل دنیا هستند،`
    (restoring published `ریشه` and `دستاویز`). Segments 35-36 partition block 42 into `و گواه می‌گیرم خدا و فرشتگان`
    and `و پیامبران و رسولانش را`. Segments 38-40 take verbatim published slices `و بر یقین به بازگشت شمایم،`,
    `براساس قوانین دینم`, and `و پایان‌های عملم`. Seg 41 takes verbatim `و دلم تسلیم دل شما`.
    Segments 43-44 take `درود خدا بر شما و بر ارواح` and `و اجساد و پیکرهایتان`. Segments 45-46 take
    `و بر حاضر و غایب` and `و آشکار و باطنتان.`.
  - Tab 2 (Ali Akbar): Segments 48-49 and 50-51 partition blocks 62 and 63. Seg 52 takes verbatim
    published `سلام بر تو ای شهید،` (omitting composed `و فرزند شهید`).
  - Tab 3 (Shuhada): Segments 58-59 and 63-64 follow verbatim published lines (mapping slight
    orthographic differences in `أَوِدَّاءَهُ` and `نِساءِ`).
  - Tab 4 (Abbas): Seg 71 takes verbatim opening `سلام بر تو ای فرزند امیرمؤمنان،`; Seg 76 takes
    verbatim remainder `تا آن‌که مرگ به سویت آمد`; Seg 79 takes verbatim published `و به هلاکت‌گاه دوزخ واردتان کند.`
    (matching published `واردتان` character-for-character). 80/80 segments translated (0 blank segments).
- **E18 (Dua Ahad):** 37 verse segments were filled from the published Mafatih al-Jinan on valasr.app.
  Segment 40 (instruction to strike thigh 3 times) was preserved verbatim from the shipped file.
  The published introductory narration provided the merits text.
  - Seg 0 (Bismillah): The valasr Dua Ahad page has no basmala block; uses the exact published Ansarian
    basmala line from valasr (cf. E144 seg 1): «به نام خدا که رحمتش بسیار و مهربانی‌اش همیشگی است».
  - Seg 4: takes verbatim published slice `و پروردگار فرشتگان مقرّب و پیامبران و رسولان.` from block 2
    (mapping recension-variant space in `وَ الْمُرْسَلِينَ`).
  - Segments 5-6 and 7-8 cleanly partition blocks 3 and 4: seg 6 takes the remainder of block 3
    (`و فرمانروایی دیرینه‌ات، ای زنده و پا برجای دائم،`); seg 7 takes the opening of block 4
    (`از تو می‌خواهم به حق نامت که به آن آسمان‌ها و زمین‌ها روشن شد`).
  - Segments 16 and 17 take verbatim published blocks 10 and 11: seg 16 takes full block 10
    (`خدایا در صبح این روز و تا زندگی کنم از روزهایم، برای آن حضرت بر عهده‌ام، عهد و پیمان و بیعت تجدید می‌کنم`);
    seg 17 takes full block 11 (`که از آن‌، رو نگردانم و هیچ‌گاه دست برندارم.`).
  - Seg 25 takes the verbatim second slice of block 16 (`و با نگاهی از من به او، دیده‌ام را سرمه بنه`).
  - Segments 28, 29, 30, 31 left blank (deleted): The template's Arabic verse cuts cross-cut
    published Mafatih blocks 18–22; in Persian, the Quran quotation (30:41) and surrounding invocations
    invert verb-object order (`ظَهَرَ الْفَسَادُ` rendered at the end of the Persian clause; `فَأَظْهِرِ`
    at the end of block 20), preventing any contiguous ordered partitioning without splicing across
    blocks or dropping words from the middle. Left blank rather than composed or spliced across blocks.
  - Segments 35 and 36 cleanly partition block 25 into contiguous, ordered, non-overlapping slices:
    seg 35 takes `خدایا پیامبرت محمّد (درود خدا بر او و خاندانش) را به دیدار او`; seg 36 takes
    `و کسانی که بر پایه دعوتش از او پیروی کردند شاد کن و پس از او به درماندگی ما رحم فرما،`.
  38/42 segments translated (4 blank segments).

### Batch E37, H17, E141, Q3, E16 (2026-10)

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| Q3 | Ziyarat on Thursday (Imam Hasan al-Askari) | https://valasr.app/library/mafatih/زیارت-روز-پنجشنبه-امام-حسن-عسکری-ع | all 13 (12 filled + existing 0) |
| H17 | Munajat of Amir al-Mu'minin (Masjid Kufa) | https://valasr.app/library/mafatih/مناجات-حضرت-امیرالمومنین-2 | all 69 (68 filled + existing 0) |
| E16 | Dua during Occultation (short version) | https://erfan.ir/mafatih569/دعای-اللهم-عرفنی-نفسک-برای-زمان-غیبت-کلیات-مفاتیح-الجنان-با-ترجمه-استاد-حسین-انصاریان (Ansarian translation, Kulliyat Mafatih al-Jinan; cross-checked with opening of Friday occultation prayer at https://valasr.app/library/mafatih/دعایی-بسیار-با-عظمت-که-در-عصر-غیبت-باید-خواند) | all 10 (9 filled + existing 0) |
| E37 | Dua Sanamay Quraish | Not in Mafatih al-Jinan; see "Dua Sanamay Quraish (2026-11-05)" below | all 64 |
| E141 | Istighfar before Sleep (Istighfar-e-Maujiz-e-Aasaa) | Not in Mafatih al-Jinan (source: al-Kaf'ami al-Balad al-Amin, Bihar al-Anwar); not found in published Mafatih al-Jinan translations (valasr.app, hawzah.net, mafatih.anhar.ir, ghbook.ir book 19344, erfan.ir) | 4 of 38 (34 missing left blank) |

- **Q3:** Published on valasr.app under زیارت روز پنجشنبه امام حسن عسکری (ع) (Ansarian translation). The 6 published translation blocks were cleanly partitioned at Arabic phrase boundaries across the 12 Arabic segments (1/2, 3/4/5, 6, 7, 8/9/10, 11/12). Segment 0 ("امام حسن عسکری (ع)") is preserved as-is.
- **H17:** Published on valasr.app under مناجات حضرت امیرالمومنین (مناجات مسجد کوفه) in 33 translation blocks (Ansarian translation). Segments 1–18 cleanly partition the 8 Quranic verses at the Arabic phrase boundaries (1/2, 3/4, 5/6, 7/8, 9/10, 11/12, 13/14, 15–18). Segments 19–64 correspond to the 23 pairs, each cleanly split into the statement (مولایم ای مولای من...) and question (آیا رحم می‌کند...). Segments 65–68 partition the closing duas (65/66 and 67/68). Segment 0 ("مناجات امام علی (ع)") is preserved as-is.
- **E16:** Published on erfan.ir under item mafatih569 («دعای اللهم عرفنی نفسک برای زمان غیبت» از کلیات مفاتیح الجنان با ترجمه استاد حسین انصاریان). The 3 published translation blocks were cleanly partitioned across segments 1–3, 4–6, and 7–9. Segment 0 (the introductory narration note) is preserved as-is.
- **E37:** Dua Sanamay Quraish is not part of Sheikh Abbas Qomi's *Mafatih al-Jinan*, so this batch found nothing on the Mafatih sites and left it blank. Filled later; see "Dua Sanamay Quraish (2026-11-05)" below.
- **E141:** Istighfar before Sleep (Istighfar-e-Maujiz-e-Aasaa) is from al-Kaf'ami's *al-Balad al-Amin* and *Bihar al-Anwar*, and is not part of *Mafatih al-Jinan*. No published translation exists on valasr.app or backstops. Per binding instruction, all 34 missing segments (2–32, 35–37) are left blank. Existing segments 0, 1, 33, 34 are preserved as-is.

### Dua Sanamay Quraish — Wikishia and setare.com (2026-11-05)

E37, all 64 segments, for four reader requests. One human Persian translation, printed in two copies that each have faults of their own, and neither has its own translator's name:

- https://fa.wikishia.net/view/دعای_صنمی_قریش (section «متن و ترجمه»): the better wording, but its fourth paragraph runs out of the Arabic's order, and it has typos (`شکستد`, `ضایع گردند`, a stray full stop in `دشمنی کردند. با`).
- https://setare.com/fa/news/654352/ : the same translation, in the Arabic's order, chunk by chunk. Its weaknesses are `نعمت رسولت` for إنعامك and `دختران` for the dual ابنتيهما, and that it inserts glosses naming people.

Segments follow Setare's order and take whichever copy is closer to the Arabic. Wikishia supplies segments 2–6, 11, 14, 33 (`باطلی`) and 51; the rest are Setare's.

- **Left out, because neither the Arabic nor our English has them:** Setare's bracketed glosses naming individuals, its «صلی‌الله‌علیه‌وآله‌وسلم» after segment 1, Wikishia's `(وحی)` in segment 14, and the gloss on segment 49. Setare's `و هر امامی که مخالفتش کردند` is left out too, since our text doesn't have that phrase.
- **Segment 7** (وَاَحَبَّا اَعْدَآئَكَ وَجَحَدَا اٰلَآئَكَ) is in neither copy, so it is our own wording. The first half follows https://dorar.ir/7077/ (`دشمنانت را دوست داشته`); the second uses segment 5's `انکار کردند`, because that page's `روزی` doesn't translate آلاء. dorar.ir's translation was not used elsewhere: it follows a different Arabic recension and paraphrases heavily.
- **Segment 35:** our Arabic reads وَظِلٍّ; the Persian follows the commoner reading ظلم («هر ستمی»).
- **Segment 0** is the corpus-standard Persian basmala.
- A Persian reader should still check this one.

### erfan.ir — AH5, AL6 (2026-10-26)

Ostad Hossein Ansarian's published *Mafatih al-Jinan* translation on erfan.ir
(cross-checked against valasr.app library chapters) was used to fill Persian
translations for the Kazimayn and Samarra ziyaraat of Imam al-Jawad and Imam al-Askari.
Every filled segment is a verbatim substring of the published Persian translation of
its own Arabic segment. Multi-segment sentences were partitioned cleanly at Arabic phrase
boundaries without altering or composing any words.

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| AH5 | Ziyarat of Imam Muhammad al-Jawad (a.s.) — Kazimayn | https://erfan.ir/mafatih282, https://erfan.ir/mafatih284, https://erfan.ir/mafatih999, https://erfan.ir/mafatih673 (cross-checked at https://valasr.app/library/mafatih/زیارت-مخصوص-امام-جواد, https://valasr.app/library/mafatih/زیارتى-دیگر-حضرت-امام-محمدتقیع, https://valasr.app/library/mafatih/صلوات-بر-محمد-بن-علیعلیهالسلام-2) | 231 of 254 (23 blank: 38 and 169–190) |
| AL6 | Ziyarat of Imam Hasan al-Askari (a.s.) — Samarra | https://erfan.ir/mafatih304, https://erfan.ir/mafatih38, https://erfan.ir/mafatih675 (cross-checked at https://valasr.app/library/mafatih/زیارت-مخصوص-امام-حسن-عسکریع, https://valasr.app/library/mafatih/زیارت-روز-پنجشنبه-امام-حسن-عسکری-ع, https://valasr.app/library/mafatih/صلوات-بر-حسن-بن-علیعلیهالسلام) | 242 of 244 (237 filled + 5 shipped; 225–226 blank, see below) |

- **AH5 (Ziyarat of Imam Muhammad al-Jawad):**
  - Segments 0, 1, 17, 24, 37, 39, 60, 63, 66, 70, 72, 107, 143, 145, 167, 168,
    191, 192, 193, 253 (20 headings and instruction lines) were preserved verbatim
    from the shipped file.
  - Entrance recitation and steps (segments 2–16, 18–23) and Izn Dukhool questions
    (segments 25–36) were filled from erfan.ir `mafatih282`.
  - Segment 38 (`ٱللَّهُ اكْبَرُ`) is left blank: in published Ansarian the Takbir
    recitation is embedded in instructional prose (««چهار مرتبه» بگو: «اللّٰه أکْبَرُ»»)
    without a dedicated Persian translation (following the AL5 segment 21 precedent).
  - First Ziyarah (segments 40–59), prostrations (segments 61–62, 64–65, 67–69, 71),
    Ibn Tawus ziyarat (segments 73–106), Salawat (segments 108–142), segment 144,
    and Shaykh al-Saduq ziyarat (segments 146–166) were filled from erfan.ir `mafatih284`
    (cross-checked with valasr.app library chapters).
  - Segments 169–190 (Tab 0: Ziyarat from Baqiyat al-Salihat, `اَلسَّلاَمُ عَلَىٰ ٱلْبَابِ ٱلأَقْصَدِ...`):
    Not present in the published Ansarian *Mafatih al-Jinan* translation on erfan.ir
    or valasr.app. Left blank (22 segments) per binding published-source instructions.
  - Dua After Ziyarat (segments 194–252, `اَللَّهُمَّ أَنْتَ ٱلرَّبُّ وَأَنَا ٱلْمَرْبُوبُ...`):
    Filled from erfan.ir `mafatih999` (linked directly from `mafatih284`).
  - 231/254 segments translated (23 segments left blank: 38 and 169–190).
  - Per-anchor audit corrections (Pip, 2026-10-26): izn-dukhool segments
    31, 32, 34, 35 spacing/wording aligned to erfan's exact printed list
    (e.g. 34 «ای مولایم ای ابا الحسن»), and segments 46, 86, 89, 106, 124
    punctuation/wording aligned to the exact published substrings.

- **AL6 (Ziyarat of Imam Hasan al-Askari):**
  - Segments 0, 85, 100, 101, 229 (5 headings and instruction lines) were preserved
    verbatim from the shipped file.
  - Ziyarat Makhsoos (segments 1–84) and Dua After Ziyarat (segments 102–228) were
    filled from erfan.ir `mafatih304` (cross-checked with valasr.app `زیارت-مخصوص-امام-حسن-عسکریع`).
  - Thursday Ziyarat (segments 86–99) was filled from erfan.ir `mafatih38`
    (cross-checked with valasr.app `زیارت-روز-پنجشنبه-امام-حسن-عسکری-ع`).
  - Salawat Upon Imam al-Askari (segments 230–243) was filled from erfan.ir `mafatih675`
    (cross-checked with valasr.app `صلوات-بر-حسن-بن-علیعلیهالسلام`).
  - 242/244 segments translated. Segments 225–226 are blank: the published
    translation merges both anchors (رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً /
    وَفِي الْآخِرَةِ حَسَنَةً) into one sentence («پروردگارا در دنیا و آخرت،
    به ما حسنه عطا کن») that cannot be split verbatim in anchor order.
  - Segment 47 is a verbatim partition of the published merged list
    («و مرا از یاران و پیروان و شیعیان و دوستان حق قرار دهد» across
    segments 47–49, with حق carried in segment 49).
  - Documented departure (1): segment 171 reads «به پیشوایمان» where
    erfan.ir prints «به پیشوای ایمان» — the Arabic anchor is
    بِإِمَامِنَا ("by our Imam"), so the printed form is a web typo and
    the corrected reading is kept with this evidence.
### Seasonal small gaps — W1, W3, G64, G81 (2026-10-25)

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| W1 | 3rd Jumada II aamal | erfan.ir, *Kulliyat Mafatih al-Jinan* (Ansarian), chapter اعمال ماه جمادی الآخر (mafatih180); cross-checked against hawzah.net collection 79461, اعمال روز سوم جمادى الآخر (6996) | segment 3 (4 of 4) |
| W3 | Aamal in Jumada al-Akhirah | same chapter (erfan.ir mafatih180; hawzah.net 79461) | segments 6, 8, 10, 12 (14 of 14) |

W1 segment 3's Arabic is a single segment spanning two consecutive
published blocks — the ziyarat salams and the closing salawat — and the
two Ansarian blocks are joined in order. W3's four segments are the
chapter's dhikr lines, each printed with its own translation directly
under its Arabic.

- **G64 Ziyarat of Imam Zayn al-Abidin (as):** this salam set is not in
  *Mafatih al-Jinan* — the Persian Mafatih's ziyarat listings (hawzah.net
  collection 79461; erfan.ir) carry the joint Tuesday/Baqi ziyarat of the
  Imams, a different text. The set is published in Arabic and English
  only (duas.org, *Sha'ban Amaal* booklet; ABNA English). No published
  Persian translation found; all 11 segments left blank.
- **G81 Ziyarat of Lady Umm al-Baneen (sa):** this short ziyarat (source:
  ziaraat.org; duas.org "First Ziyarat") is not in *Mafatih al-Jinan*;
  Persian and Urdu publications carry the longer ziyaratnameh (a
  different text) or quote this one's Arabic without a translation. No
  published Persian translation found; all 8 segments left blank and no
  file created.
### valasr.app — G52 (2026-10-25)

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| G52 | Ziyarat of Lady Fatimah al-Zahra (sa) | https://valasr.app/library/mafatih/زیارت-حضرت-فاطمهع (Ansarian translation; cross-checked against hawzah.net/fa/pray/View/79461/7040) | all 64 (61 filled + existing 0, 12, 63) |

- **G52:** Published on valasr.app under زیارت حضرت فاطمه(ع) (Ansarian
  translation). The 24 published translation blocks were partitioned into
  consecutive verbatim slices across the 61 Arabic segments; every slice is an
  exact substring of its block and the slices jointly reproduce each block
  word-for-word (100% per-anchor audit: anchors verified in order against each
  block's Arabic; monotonic, no drift). One published word-order interleave is
  documented rather than silently reordered: segments 37–39 are rendered by
  valasr (and hawzah) as a single Persian sentence whose order interleaves
  anchors 37 and 38 («سلام و رحمت و برکات خدا بر تو ای فاطمه دختر رسول خدا»), so
  the consecutive partition places the salutation-and-mercy slice on 37 and the
  vocative slice on 38. Segment 56's Arabic (مُتَبَرِّئٌ) is spelled by valasr
  with U+0626 ئ where the app anchor normalizes the hamza letter away.
  Existing segments 0, 12, 63 and the merits text are preserved as-is.

### erfan.ir — E4, AH9 (2026-10-26)

Ostad Hossein Ansarian's published *Mafatih al-Jinan* translation on erfan.ir
was used to fill Persian translations for Dua Adeela (E4) and the
common ziyarat of Imam al-Kazim and Imam al-Jawad (AH9). Every filled segment is
an exact verbatim substring of the published translation of its own Arabic block.
Where published sentences spanned adjacent template segments, they were divided
cleanly by meaning at the Arabic phrase boundaries into contiguous, non-overlapping
slices without altering or composing any words. Per-anchor audit (2026-10-26):
E4 120/120 new segments verified as an ordered contiguous partition of the
erfan.ir Persian stream (117 strict own-block; segments 38, 60, 93 located by
their Persian at the exact monotonic slot in their own block — their Arabic
anchors differ from erfan's printed Arabic in spelling/word-order/recension as
noted below); AH9 38/38 strict own-block and ordered-partition verified.
Only split-boundary punctuation gaps (single «،») remain in the E4 partition,
plus the documented 250-character gap for blank segments 1–5.

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| E4 | Dua Adeela | https://erfan.ir/mafatih47 (Ansarian Mafatih; the valasr.app دعای-عدیله chapter ships Arabic-only contents — 51 Arabic / 3 Persian items — so erfan.ir is the operative Persian source, as with AH2/AL5) | 120 of 126 |
| AH9 | Ziyarat Common to Imam al-Kazim & Imam al-Jawad (a.s.) — Kazimayn | https://erfan.ir/mafatih285 | 50 of 94 |

- **E4 (Dua Adeela):** 120 verse segments were filled from Ostad Hossein Ansarian's
  published *Mafatih al-Jinan* translation on erfan.ir (`mafatih47`, 12 published
  blocks). The published translation blocks were cleanly partitioned
  into consecutive verbatim substrings matching the fine-grained app anchors.
  Audit notes: segment 38's anchor spells مَنجىٰ where erfan prints مَنْجٰا;
  segment 60's anchor orders اِلَيْهِ بِقَوْلِهٖ where erfan prints بِقَوْلِهِ... إِلَيْهِ;
  segment 93's anchor adds مُنْكَرٍ وَنَكِيرٍ فِي where erfan prints مُساءَلَةَ الْقَبْرِ
  alone, and erfan's Persian itself shares one «حق است» across segments 93–94
  («و سؤال قبر و برانگیخته شدن حق است»), so segment 93 ships «و سؤال قبر» exactly
  as published. Segment 82 restores the published leading «و» («و گواهی می‌دهم که
  گفتار آنان حجّت») dropped in the initial draft.
  Segments left blank:
  - Segments 1–5 (`شَهِدَ اللَّهُ اَنَّهٗ لَا اِلٰهَ اِلَّا هُوَ` through `اِنَّ الدِّينَ عِنْدَ اللَّهِ الاِسْلَامُ`)
    are left blank: in Ansarian's published Persian, the Quran 3:18–19 quotation places
    the adverbial hal clause «درحالی که... قائم به عدالت است» (segment 3) directly after the subject
    and prior to the governing verb «گواهی می دهد» (segment 1), and merges the second
    «لا اله الا هو» into segment 2, preventing contiguous, ordered partitioning without
    reordering or swapping phrases.
  - Segment 123 (`وَعِنْدَ مُسَاءَلَةِ مُنْكَرٍ وَنَكِيرٍ`) is left blank: this clause
    is absent from the published *Mafatih al-Jinan* editions (erfan.ir and
    hawzah.net), which conclude directly with «فَرُدَّهُ عَلَىَّ وَقْتَ حُضُورِ مَوْتِى، بِرَحْمَتِكَ يَا أَرْحَمَ الرَّاحِمِينَ».
  - Segment 0 takes the published opening basmala «به نام خدا که رحمتش بسیار و مهربانی‌اش همیشگی است؛».
  - Segment 125 takes the published closing supplication «خدایا من از عدیله به هنگام مرگ به تو پناه می‌آورم.» from the final erfan.ir block.
  - 120/126 segments translated (6 segments left blank: 1, 2, 3, 4, 5, 123).

- **AH9 (Ziyarat Common to Imam al-Kazim & Imam al-Jawad — Kazimayn):** 38 verse
  segments were filled from Ostad Hossein Ansarian's published *Mafatih al-Jinan* translation
  on erfan.ir (`mafatih285`).
  The 12 pre-existing segments (22, 30, 31, 32, 42, 43, 47, 89, 90, 91, 92, 93), comprising
  all chapter headings and instructional directives, were preserved byte-for-byte from the
  shipped file.
  - Segments 0–21 (22 segments) and 23–29 (7 segments) cleanly partition the two parts of
    Passage B (بخش دوم: زیارتی است که به قرائتش، آن دو امام زیارت می‌شوند) into contiguous verbatim
    slices matching the app anchors.
  - Segments 33–41 (9 segments) cleanly partition Passage A (بخش اوّل: آنکه برای هر کدام جداگانه باید خواند)
    into contiguous verbatim slices.
  - Segments 44–46 (3 segments) and 48–88 (41 segments) are left blank: this extended common
    farewell (wida) text does not appear in published *Mafatih al-Jinan* editions for Kazimayn
    (which only include the individual wida from Tahdhib, `mafatih971`). In accordance with the
    verbatim published-source mandate, no translation was invented or composed.
  - 50/94 segments translated (44 segments left blank: 44–46, 48–88).

## Gujarati

| uid | Zikr | Deck | Segments |
| --- | --- | --- | --- |
| E31 | Dua Kumayl | https://www.duas.org/ppt/Dua_Kumayl_5languages.pptx | all 271 |
| G13 | Ziyarat Jamia Kabira | https://www.duas.org/ppt/Ziyarat-jamia-kabira-eng-urdu-hindi-guj.pptx | 0-98 of 414 |
| G1 | Ziyarat Aal-e-Yasin | Jafri Library book 6687 (Hadi Library / Haji Naji) | all 159 |
| E24 | Dua Tawassul | https://mafatihuljinan.org/daily-dua-gujarati/duatawassul/ (read via its archived capture; the live site was in maintenance) | all 88 |

**Dua Tawassul.** The page prints the dua as 48 timed Arabic /
transliteration / Gujarati blocks. The app's 88 segments were mapped
onto those blocks in order; where one block carries two or three
segments its Gujarati is split at the exact clause boundary. Repeated
refrain segments (يا حجة الله على خلقه يا سيدنا ومولانا) take only the
vocative printed in their own block; the vocative's continuation is
printed at the head of the next block and belongs to that block's
segment. Segments 81 and 83 each span two blocks and join the two
printed halves. Segment 78 (the "state your need" instruction) was
already in the app and is unchanged. Zero-width joiners in the page
text are dropped, as in every other Gujarati file.

Both decks set their Gujarati in the legacy LMG-Arun font.
`lmg_arun.py rows` decodes it into rows for `deck_source.py align`; the
rest of the workflow is the Urdu one.

The Gujarati was typed by hand, unlike these decks' Urdu, and reads as a
human translation. It is looser and more explanatory than the Urdu.

**Dua Kumayl.** Where a slide's Gujarati ran onto its neighbour's Arabic
(segments 54/55, 60/61 and 73-81), it was moved back. Two mistranslations
were corrected: 167 had "flames" for زَبَانِيَتُهَا, and 172 was
rephrased to match the Arabic.

Some segments are our own Gujarati. Most fill a line the deck skipped or
a split's second half: 61, 74, 79, 80, 87, 88, 106, 107, 133, 148, 149,
166, 167, 169, 170, 172.

**Ziyarat Jamia Kabira.** The deck's Gujarati stops after segment 98, so
the rest of the ziyarat shows in Arabic alone. Segments 29/30 had each
half on the other's slide, and are our own. In 73, the deck's "વિદ્વાન"
(learned) for الرَّاشِدُوْنَ is corrected.

Not to use: the Haji Naji Trust's "Mukhtasar Mafatih al-Jinan" PDF
(Tohafa-e-Saiyada). Its translations are Urdu written in Gujarati script,
not Gujarati.

Not to use, for the same reason: "Muntakhab Mafateehul Jinan" (Jafri 5859,
Allama Haji Naji, 2,077 pp). Its "Gujarati" column is likewise Urdu
written in Gujarati script throughout (checked on page renders of the
Thursday supplication, Dua Simat and Dua Ihtijab sections, 2026-10). So
E154 (Dua Ihtijab) stays untranslated in Gujarati until a genuine Gujarati
source turns up. E26 (Dua Simat) now has one: mafatihuljinan.org (see
"mafatihuljinan.org — the most recited" above). Q1 (Thursday supplication) is now our
own Gujarati; see "Our own Gujarati" below. The
Salawat of Abul Hasan al-Zarrab (E144) is not in the book at all, and no
other Gujarati source for it is known.

### mafatihuljinan.org — the most recited (2026-11-06)

The site Dua Tawassul (E24) came from. Its pages print timed blocks of
Arabic, a Gujarati transliteration and the Gujarati translation;
`web_source.py mafatihuljinan` turns a saved page into rows for
`deck_source.py align`. Every segment was read against our Arabic; one
block covering several segments was divided at the Arabic clause
boundary, in order. Its text came from a legacy-font conversion, so
spelling slips (અન્લીયા for અવલીયા, the digit ૫ for the letter પ) were
corrected throughout.

| uid | Zikr | Page | Segments |
| --- | --- | --- | --- |
| E34 | Dua Nudba | daily-dua-gujarati/dua-e-nudba/ | 282 of 284 |
| AA10 | Dua Iftitah | amaal-namaz-gujarati/dua-iftitah/ (rows 1-237) | 188 of 189 |
| G11 | Ziyarat Nahiya | ziyarat-gujarati/ziyarat-nahiya/ | 372 of 493 |
| G14 | Ziyarat of Imam Husayn (a.s.) on the Nights of Qadr | daily-dua-gujarati/imam-hussainlayatul-qadrshab-e-jummaziyarat/ | 23 of 24 |
| Y4 | Munajat Shabaniyah | amaal-namaz-gujarati/મુનાજાતે-શાઅબાનીય્યાહ/ (rows 1-124) | 131 of 140 |
| E28 | Dua Mujeer | amaal-namaz-gujarati/dua-mujeer/ | all 96 |
| E26 | Dua Simat | daily-dua-gujarati/duasimatfriday/ | 182 of 194 |
| AC12 | Dua Arafah | amaal-namaz-gujarati/દોઆએ-અરફા-ઈમામ-હુસૈન-અ-સ/ | 635 of 691 |

- **E34 Nudba:**
  - Our own: 169 («નજીબોના», for النجباء, which the page drops).
  - Fixes: 109 (a letter missing in «કતએ રહેમ»), 170 «અને» -> «અય» for
    يا, 237 plural -> singular (عبيدك), 242 «તમે» -> «અમે», 106 an
    editor's stray Latin «check spelling» dropped.
  - Blank: 35 and 108, whose rows put their clauses in another order;
    each row sits whole on its neighbour (34, 107).
- **AA10 Iftitah:**
  - The page prints the dua twice; its second copy (rows 238-441) is Urdu
    in Gujarati script («ઔર તૂ અપને એહસાન સે…») and was not used.
  - Fixes: 4-5 (the page's lines run one phrase off the Arabic), 18-19
    (بجميع محامده moved back to 18), 125 and 151 (a line printed twice),
    178 «તારા નબી» -> «અમારા નબી» (نبينا).
  - Blank: 110 (Gujarati word order puts its salawat after 109's epithets).
- **G11 Nahiya:**
  - The page ends at the ziyarat's last line (368); it has no Gujarati for
    the prayer and qunut after it (371-486, 488, 491).
  - Our own (each a correction or a few missing words): 6 تَوَّجَهُ read
    as تَوَجَّهَ («turned towards»), now «crowned»; 51 المضرّجات as «torn»,
    now blood-stained; 67 the salam was on «him whose brother was
    poisoned», now on the poisoned brother; 136 تحوط الهدى as «had control
    over guidance», now «guarded»; 189 مجالدا as «eager» and «Ali of the
    age» for علي المختار; 351 خاشعا as «clear», now «humble»; rows cut
    off in the page completed in 60, 99-100, 118, 242, 256, 275, 362.
  - 295 uses our Gujarati Quran's 26:84 (A30); the page's row is cut off.
  - Blank: 208 and 210 (the page mistranslates them), 217 (its rows cross
    the Arabic; the row sits whole on 216).
  - 324: our Arabic had a stray غ in اَللّٰهُمَّ; fixed in `assets/zikr/G11`.
  - To check: 248 «સુનાની સંભળાવનારે સુનાની સંભળાવી» (a real phrase or a
    conversion slip?).
- **G14:**
  - Our own: 5 («સવાબની ઉમ્મીદ રાખીને», for محتسبا, which the page skips)
    and 22 (the page states where they are in Hell; the Arabic asks Allah
    to send them there).
  - Fixes: 6 (the curse on those who opposed him), 20 «અને» -> «અય».
  - Blank: 13, the salam to Ali ibn al-Husayn, which the page has no
    Gujarati for.

- **Y4 Munajat Shabaniyah:**
  - Rows 125-260 repeat the munajat in Urdu in Gujarati script («જબ મૈં
    તુઝ સે દુઆ કરૂં»); not used.
  - Our own: 59 (أبدا أبدا دائما سرمدا, which the page skips).
  - Fixes: 48 بسط أملي («greater than my hope», now «expanded»); 63 «I
    was Your lover», now «I am» (أحبك); 116-117 two statements the page
    turns into requests; 137 a garbled «સુબ્હાનલ્લાહ વ તઆલા» dropped. Rows
    running half a line ahead moved back (4, 14-19, 126-127, 134-135).
  - Blank: 6 and 25 (fused into 5 and 24); 29, 74-75, 79, 82-83, 114
    (the page drops أتنصل, reverses who calls whom, or renders صعق as a
    cry).
- **E28 Mujeer:**
  - Our own: 18 «કદરદાન» (شكور; the page has «worthy of thanks») and 46
    «આગળ કરનાર / પાછળ રાખનાર» (مقدم/مؤخر; the page repeats 47's First/Last).
  - Fixes: 6 عزيز and 70 شريف («giver of honour», now «ઇઝ્ઝતવાળા»), 53
    (no «my» in يا سيد), 89 (a stray «તું પાક છે»), 94 «તેં» -> «તે».
- **E26 Simat:**
  - Real Gujarati, but loose, and often a clause ahead of or behind its
    Arabic; realigned throughout (e.g. 26-32, 158-161, 174-175). Two Urdu
    instruction tails («ફીર યે પડોઃ») dropped.
  - Our own: 1 (the verb «સવાલ કરૂં છું»), 15 («તારી રજા વગર», إلا
    بإذنك), 122 («પોતાના હબીબ», حبيبك).
  - Fixes: 74 «Bayt al-Muqaddas» for بيت إيل, now «બયતે ઈલ»; 48 and 55
    rebuilt from the garbled «મુકસવાદીના»; 140-141 تأويل and ظاهر, which
    our Arabic lacks, dropped; 147-148 use the page's clean wording of the
    same Arabic at its rows 140-143; 92 «કદર» -> «કુદરત» (جبروت); «તે» ->
    «તેં» in about 14 places.
  - Blank: 52 («above» the pillar of fire), 70 and 83 (fused into their
    neighbours), 100 (خفقت), 104 (garbled, drops وذريته بالرحمة),
    184-185 and 188-192 (no Gujarati on the page).

- **AC12 Arafah:** the loosest of these. The page is a free, often
  explanatory paraphrase in long paragraphs, each covering many of our
  segments. Gujarati puts the verb last, so some segments end on a
  fragment whose verb is in the next (e.g. 27-29, 125-130). A native
  reader should go through it.
  - Our own: 50 («દર વર્ષે»), 107 («અને તમામ અંગો»), 223 (Ishaq, whom
    the page drops from the prophets), 288 (فلك الحمد والشكر, in the
    page's wording from 319-320), 458 (the Prophet's name, which the page
    leaves out), 536 (لك الملك), 619 («તારી»), 416 (below).
  - The refrain لا اله الا انت سبحانك: the page's repeats (375-395) read
    «તું એકલો અને બેનિયાઝ છે» (You are One and Self-sufficient). All take
    its own wording at 373, without its added «બેનિયાઝ»: «તારા સિવાય કોઈ
    ખુદા નથી, તું પાક છે»; 416 (the two phrases reversed) matches.
  - About 70 lines differ from the page: typos (હજ્જત, અચ્યુબ, ઝબ્ડ,
    મબ્લુકો, અર્થ for અર્શ) and meaning fixes, among them 189 (the page
    asks not to be made low in myself; the Arabic asks for humility), 533
    (a missing "not"), 557 فبعدلك, 372 جود read as وجود, 217 حلم as
    God's "humility", 201 غربتي as "poverty", 455, 655 اولياء as
    "prophets", 665 العوالم as "sorrows", 581 القاهرة as "gracious"; 590
    (printed twice, once wrongly) kept once.
  - Blank (56): lines the page skips (17, 82, 144, 222, 242, 263, 272,
    278-279, 322, 363, 389-390, 413, 436, 504, 615-616, 658); lines whose
    Gujarati doesn't match the Arabic (24-26, 87-88, the list of limbs
    91-104, 147, 180-181, 187, 193, 245, 303, 329, 408-410, 438, 457,
    559, 596, 635, 643, 675-676); and lines fused into a neighbour (56,
    58, 251, 254, 340, 445, 466).
  - Kept as printed but worth a look: 206, 212, 523; from 415 on the page
    often says "me" for the Arabic's "us" (and the reverse in 520-525).

Turned down on the same site:
- **E8 Dua Alqama** (dua-gujarati/દુઆ-એ-અલ્કમાં/): Urdu in Gujarati script
  («ઓર અય વોહ જો ઝિયાદા કરીબ હય મુજસે»).
- **E29 Jawshan Kabir and E27 Mashlool:** their pages print only the
  transliteration (and, for E29, each section's benefit), no translation.
- **AA12 Abu Hamza** (amaal-namaz-gujarati/દુઆ-અબુ-હમઝા-તુમાલી/): real
  Gujarati, but the page prints the translation alone, in long timed
  blocks with no Arabic, so it could only be aligned by meaning. Not
  attempted yet.
- **AC12 Arafah, X4 Rajabiyah, G3 Arbaeen** under `dua-gujarati/`,
  `sahifas-gujarati/` and `date-gujarati/`: these pages render empty
  without signing in. AC12's `amaal-namaz-gujarati/` page does load.

### Our own Gujarati — Q1 (2026-11-05)

**Q1 The Supplication of Thursday, all 26 segments, is our own translation,
not a published one.** The owner asked for this on 2026-11-05 for the top
Gujarati request. It was written from the Arabic in the wording of the
app's other Gujarati duas (E31, E18, H17, E24, G1), not word for word, and
checked by a separate reviewer against the Arabic and those files.

A native Gujarati Shia reader should still check three phrases that aren't
used anywhere else in the app's Gujarati: `માન્ય રાખ` (13), `પહોંચી વળતી` (17)
and `કુશાદગી (મોકળાશ)` (20).

A published text does exist: *Jannat ni Chaavio* (web.hajinaji.com) lists
«ગુરૂવારના દિવસે પઢવાની દુઆ», behind its sign-in. If its text turns up,
prefer it over ours.

### Jafri Library (jafrilibrary.com)

Jafri Library hosts Gujarati booklets of the Haji Naji Trust and
hadilibrary.org (Bhavnagar) as free PDFs. Its listing filters by language
(`/books/browse/all?language=5` is Gujarati) and category, and
`/api/books/<id>` gives a book's metadata. A download needs the site's
reCAPTCHA token, so it works from a browser (10 a day without an account)
but not from curl or a cloud session.

| uid | Zikr | Book | Segments |
| --- | --- | --- | --- |
| E14 | Hadith al-Kisa | 6666 *Hadees E Kisa* (Ishaat-e-Ilm-e-Deen Committee, Bhavnagar; ed. Nasirhusain G. Nurani), pp. 21-44 | all 132 |
| G4 | Ziyarat Ashura | 6685 *Ziarat E Ashura Arabic Gujarati* (Haji Naji / hadilibrary.org) | all 128 |
| G6 | Ziyarat Warith | 6684 *Ziarat E Warisa* (Haji Naji; typeset by Maulana Rizwanali Palsaniya) | all 80 |
| E37 | Dua Sanamay Quraish | 118431 *Dua E Sanam E Quraish* (Allama Haji Naji; *Tohfa-e-Mahdi* pp. 226-229) | all 64 |
| H17 | Munajat of Amir al-Mu'minin | 6678 *Munajaat E Ali* (typeset by Maulana Rizwanali Palsaniya) | all 69 |
| G1 | Ziyarat Aal-e-Yasin | 6687 *Ziarat E Ale Yasin* (Hadi Library / Haji Naji), 36 pp | all 159 |
| E18 | Dua Ahad | 118429 *Dua E Ahad* (Allama Haji Naji), 25 pp | 41 of 42 (40 already in the app) |
| Q3 | Thursday ziyarat (Imam Hasan al-Askari) | 6693 *Weekly Ziarat* (Haji Naji), p. 16 | 12 of 13 (0 already in the app) |

These were asked for by readers (2026-10). Unlike the Mukhtasar Mafatih
above, they are real Gujarati. None of the PDFs' Gujarati copies out as
Unicode:

- **6684 and 6678** use Arial Unicode MS glyph ids with no Unicode map;
  `gu_pdf.py arialunicode` maps them back through the system font.
- **6666 and 6685** use the LMG-Arun key layout (fonts LMG ArunA and
  InvGuj); `gu_pdf.py legacy` decodes them with `lmg_arun.py` plus the
  keys these PDFs add. In 6685 InvGuj holds the Arabic spelled in
  Gujarati letters and LMG ArunA the translation; in 6666 it is the other
  way round.
- **118431** is in Shree-Lipi, which `gu_pdf.py` does not decode. It was
  transcribed by hand from the page images (220 dpi), and every word was
  checked against the PDF's raw Shree-Lipi keys. No word was unclear.
- **118429** uses the same LMG-Arun layout (LMG ArunA and InvGuj);
  `gu_pdf.py legacy` decodes it, and InvGuj holds the translation. The
  decoded wording was checked against the page images, which fixed a
  handful of decoder slips (long ઈ in થઈ and ફેલાઈ, and કાઢજે, which the
  decoder splits).
- **6693** was read from the page images (Thursday section, p. 16).

Each zikr was then aligned to our segments by reading our Arabic, and every
segment was checked by hand, as with the Urdu decks. Throughout, honorifics
are in our style ((અ.સ.), (સ.અ.વ.), (સ.અ.)), decoding slips were fixed
against the page images, and Quran citations and intention lines ("હું ...
પઢું છું કુર્બતન એલલ્લાહ") were dropped. None of the five books gives merits
for these zikrs.

- **E18 Dua Ahad.** Book 118429 prints each Arabic phrase with its
  Gujarati gloss; the segments tile the book's gloss passage end to end,
  in order, with nothing skipped. Quote marks are the book's own ('…'
  round a quoted epithet, "…" round the Quran verse in 28/29, where the
  cut falls inside the quote). Three splits sit next to the anchor
  boundary because the book's word order fuses clauses: 16 keeps
  "મારી ગરદન ઉપર રહેલ વાયદા-કરાર" and 17 opens with the book's "અને
  બયઅતને" (the shipped Urdu splits the same way); 21 keeps the book's
  relative clause whole, so it also carries "નિશ્ચિત મુકર્રર કરી છે"
  (حتما مقضيا, the head of our 22); 28/29 splits the Quran quote after
  "સમુદ્રમાં", as the Urdu does. Segment 40 (the thigh-striking
  instruction) was already in the app from another source and is
  unchanged; the book's own wording for it differs. The book prints a
  merits hadith (p. 3); our E18 has no merits field filled, and none was
  taken.
- **Q3 Thursday ziyarat.** Book 6693, p. 16 (Imam Hasan al-Askari). The
  page's eight Gujarati lines tile segments 1-12 exactly. The book
  prints a doubled comma in segment 2, written once here, and bare
  "અ.સ." honorifics, written in our (અ.સ.) style. The book gives no
  Gujarati for its Basmala or closing salawat, and Q3 has no segments
  for them.
- **E14 Hadith al-Kisa.**
  - The booklet's chain starts at Fatimah. Segments 1-4 add Jabir and
    "daughter of the Messenger" in its wording.
  - Our own: 34 (يا من اختاره الله), 48 (a dropped السلام عليك), 95
    (وعزتي وجلالي; the booklet has "about you" for يقول لك), and 119 and
    131 (ورب الكعبة).
  - 77-80 and 96-99 follow the booklet: "I made the sky ... only for their
    love". The Arabic says "I did not create the sky ... except for their
    love".
  - The booklet's quotation marks, which open in one segment and close in
    another, were removed, as the Urdu has none.
- **G4 Ziyarat Ashura.**
  - The booklet says it gives the sense (ભાવાર્થ), not word for word.
  - Our own:
    - 14 (في السماوات);
    - 32: تنقبت is "નકાબ પહેર્યા", where the booklet has "advanced";
    - 34, 59 and 61: الذي اكرم / اكرمني / رزقني in the past tense, where
      the booklet makes them requests;
    - 67: امام هدى, where the booklet has "ઇમામે ઝમાના" from the reading
      امام مهدي;
    - 93: "them", where the booklet has "your enemies" in a line addressed
      to Allah;
    - 96, 102, 112 and 121: our earlier instruction lines.
  - Dua Alqama is not in the booklet.
- **G6 Ziyarat Warith.**
  - Our own: 31, where الْمَهْدِىُّ is "હિદાયત પામેલા" (the booklet has
    "guide" twice), and 68, where عَظِيْمًا is missing in the booklet.
  - The booklet's three salutations before وارث آدم are not in our G6.
- **E37 Dua Sanamay Quraish.**
  - The booklet follows a slightly different Arabic and skips some
    phrases. Our own: 17, 19, 23, 26, 31, 32, 45, 47, 50, 54 and 61.
  - 47: the booklet's "made false claims" reverses دعوى أبطلوها.
  - 45: its "changed" is "abandoned" for تركوها.
- **H17 Munajat of Amir al-Mu'minin.** 66: كرمك is "તારા કરમ", where the
  booklet has "mercy".

- **G1 Ziyarat Aal-e-Yasin.** Book 6687's PDF has a full text layer set
  in the legacy LMG-Arun font, decoded with `lmg_arun.py`. Each
  translation block was aligned via the booklet's Gujarati
  transliteration block (a phonetic anchor for its Arabic segment) and
  cross-checked against the Arabic and the verified Urdu. Segment 85
  ("ઝિયારત પછી પઢવાની દુઆ") is preserved from the existing heading.
  Multi-segment sentences are partitioned cleanly across segment
  boundaries (1/2, 3/4, 5/6, 7/8, 9/10, 11/12, 18/19, 29/30, 34/35,
  38/39, 40/41, 42/43, 44/45, 46/47, 48/49, 50/51, 52/53, 54-56, 59/60,
  66/67, 69/70, 72/73, 74/75, 78/79, 86/87, 97/98, 99/100, 121/122,
  128/129, 130/131, 135/136, 145/146, 147/148, 150/151, 152/153). Two
  split second halves are restored in our own Gujarati to complete the
  Arabic: 98 ("હઝરત મોહમ્મદ(સ.) અને તેમની આલ (અ.સ.) માટે") and 151
  ("સલ્લલ્લાહો અલય્હે વ આલેહ"). Hand-corrected legacy-decode artifacts:
  - `Ò` (dropped by `lmg_arun.py`'s `DROP` set): represented `જી` in the
    font, hand-restored in `રાજી` (74), `ફરજિયાત` (125), and `વાજિબ` (126);
  - `Ô` (Latin character representing `જા` / `જો` glyph in the font):
    hand-corrected in `દરવાજા` (3), `છવાઇ જાય છે` (29), `પ્રકાશિત થઇ જાય છે.`
    (30), `સજા` (68), `રહેજો` (71), `માનવજાતની` (118), `ઈજાથી` (134),
    `વંશજોનું` (138), `જાહેર` (139), and `કમજોર` (143);
  - Vocalic r / ru-matra (decoded as apostrophe `'`): corrected in
    `મૃત્યુ` (57);
  - Ligature `Þ` (glyph for `ક્ક` conjunct): corrected in `'મક્કમ'` (90, 91);
  - Ligature `w` (glyph for half-dha): corrected in `ધ્વજ` (16);
  - Conjunct `ચ્ચ` (typed as `rR`, decoded with `ઇ` for `r`): corrected in
    `સચ્ચાઇના` (93) and `સચ્ચાઇની` (112);
  - Conjunct `ક્ત` (LMG-Arun sequence decoded as `કિત`): corrected in
    `પરખશક્તિ` (94), `મુક્તિની` (116) and `શક્તિશાળી` (140);
  - Opening/closing quotation marks (decoded as `—` and dropped `˜`):
    restored in `'મુન્કર'` (77) and `'મક્કમ ઇરાદા'` (90);
  - Original book typo: duplicated `અને અને` corrected to single `અને` (137).

  One correction to the book itself: segment 114. Book 6687 prints
  "ડરી ગયેલાઓનું રક્ષણ કરનાર છે" (protector of the frightened) for
  الْمُرْتَقِبِ الْخَائِفِ, but the Arabic describes the Imam himself, as
  do the published Urdu ("نگراں اور خوفِ خدا رکھنے والے"), Persian and
  English translations. Corrected to "નિગરાન અને ખૌફે ખુદા રાખનાર છે"
  (watchful, and God-fearing).

Other Gujarati books in the listing, by number:
- 84725 Munajat Shabaniyah. An earlier search found it as scanned
  images; its PDF was likewise obtained, and its text layer is a
  different legacy font ("Gujrati"), decode pending.
- 6690 and 122353 Jamia Kabira (60 and 41 pages; our G13 has only
  segments 0-98).
- 90862 Ziyarat Nahiya.
- 6663 Dua Tauba.

Its Dua category has no Gujarati Dua Tawassul, and the catalog has no Dua
Alqama.


### Seasonal small gaps (2026-10-25)

- **W1 segment 3; W3 segments 6, 8, 10, 12:** no Gujarati text of the
  Jumada II aamal could be verified in the sources this project uses.
  mafatihuljinan.org carries dated Gujarati aamal pages, but the text of
  these chapters could not be retrieved for verification in this pass,
  and Jafri Library's *Muntakhab Mafateeh* is Urdu in Gujarati script
  (see "Not to use" above), not a Gujarati translation. Left blank.
- **G64 Ziyarat of Imam Zayn al-Abidin (as) (11 segments) and G81
  Ziyarat of Lady Umm al-Baneen (sa) (8 segments):** neither text is in
  *Mafatih al-Jinan*, and no published Gujarati translation was found in
  mafatihuljinan.org or the Jafri Library books used by this project.
  Left blank; no G81 Gujarati file created.
### Jannat ni Chaavio (web.hajinaji.com) — G52 attempted, not usable (2026-10-25)

- **G52:** The only Ziyarat of Lady Fatimah (sa) in Haji Naji Memorial
  Trust's *Jannat ni Chaavio* (compiled by Maulana Rizwan Ali Palsaniya;
  genuine Gujarati *Mafatih al-Jinan*) is the weekly chapter «રવિવારના
  દિવસે ઝિયારતે બીબી ફાતેમા ઝહરા સ.» (Sunday Ziyarat, in the topic
  «અઠવાડીયાની 14 માસૂમીન (અ.) ની ઝીયારતો»). The book's full chapter list
  (63 chapters, checked on the web.hajinaji.com overview page,
  2026-10-25) contains no tomb ziyarat and no shahadat/wiladat chapter
  for her — no fuller version exists in this book.
  The Sunday chapter is a shorter, divergent recension of the app's
  *Mafatih* text. Its two Arabic blocks were mapped against all 64 app
  anchors (folded-text matching): only anchors 1 and 4 occur verbatim.
  Anchor 3 (قَبْلَ اَنْ يَخْلُقَكِ) is absent; anchor 2 is printed without
  اللّٰهُ; anchors 5, 6, 7, 8, 9 and 10 are reworded or fused (6 and 8
  merge as صَابِرٌ عَلَىٰ مَا أَتَىٰ بِهِ أَبُوكِ وَوَصِيُّهُ); anchor 11 is
  replaced by لِتُسَرَّ نَفْسِىْ; the chapter closes with فَاشْهَدِىْ اَنِّىْ
  ظَاهِرٌ بِوِلَايَتِكِ, which has no app anchor; anchors 12-63 have no
  counterpart in the chapter at all.
  The Gujarati also fails the split/partition gate: anchors 1 and 2 are
  rendered as one fused relative clause («જેમનું ઈમ્તેહાન ખુદાએ લીધું»)
  with no clause boundary between them, so no verbatim split exists; and
  with anchors 1-2 unassignable, the block's translation cannot be
  jointly partitioned in order — anchor 4's clause («તો તે ઈમ્તેહાનમાં
  તમને સબર કરવાવાળા જોયા») cannot be taken alone without orphaning the
  text before it. **Result: 0 segments filled; Gujarati G52 stays at
  3/64 (existing 0, 12, 63).** Do not re-extract this chapter for G52.
  The remaining segments need the mafatihuljinan.org Gujarati *Mafatih*
  page (post 2285), whose body is JS-rendered and still unextracted.

## French

### The Quran: Fakhri (2026-11-20)

`fr/A5.json` ... `fr/A118.json` are Dr. G.H. Abolqasemi Fakhri's *Le
Coran* (Ansariyan, Qom, 2008), a Shia translation by a Tabriz professor
who worked from the Shia commentaries. The text is the "Lecture en ligne"
HTML from lenoblecoran.fr (https://www.lenoblecoran.fr/docteur-fakhri/,
electronic version 1.2, 07/13), which offers the book as a free download;
the site states no licence for reuse, so the owner has to decide whether
that is enough to ship it. `quran_fr.py` builds the files from that HTML;
its docstring lists every change made to Fakhri's text (two verses the
export split in two, six mismatched brackets, two chat-alphabet digits,
curly quotes). Fakhri's style is kept: "DIEU" in capitals, his
[bracketed additions] and (glosses).

Each surah's Bismillah is the one the edition prints above it ("[Commencer]
par le Nom de DIEU..."), the same wording as its 1:1. Al-Baqarah's two
notes (segments 0 and 1) are our own wording from the English. The surahs'
merits notes are not translated, so French readers, like Urdu ones, see no
merits on a surah yet.

### Duas and ziyarats: lechiisme.com's French Mafatih (2026-11-20)

lechiisme.com's "Mafatih al-Jinan en Français" (category 1798, ~274
posts; "Les Clés du Paradis") prints each phrase of Qummi's Mafatih as a
box: the Arabic, a French phonetic transliteration and the French, with
the book's own introductions and instructions as prose between the boxes.
The site names no translator. The wording looks like the Éditions B.A.A.
*Clés du Paradis*, whose app ASR publishes, but that is not confirmed. The
site states no licence. As with Fakhri, the owner decides whether that is
enough to ship it. al-islam.org's French "Anthologie des Clés des Paradis"
(al-Bostani) is behind Cloudflare: 403 from a cloud session and from the
owner's Mac.

The posts come from the WordPress API and need no sign-in:
`/wp-json/wp/v2/posts/<id>?_fields=id,link,title,content`, with the ids
from `/wp-json/wp/v2/posts?categories=1798&per_page=100&page=N`. Their
rows come from `web_source.py lechiisme`; after that, the workflow is
`deck_source.py`'s, with `--lang fr`.

| uid | Zikr | Post |
| --- | --- | --- |
| E31 | Dua Kumayl | 47909 invocation-kumayl-ziyad |
| G4 | Ziyarat Ashura | 82771 ziyarat-achoura-imam-hussein |
| E24 | Dua Tawassul | 71054 invocation-tawassul |
| E14 | Hadith al-Kisa | 71247 hadith-al-kisa |
| E34 | Dua Nudba | 71287 invocation-lamentation-nudbat |
| AA10 | Dua Iftitah | 71157 invocation-ouverture-iftitah |
| AA12 | Dua Abu Hamza Thumali | 71163 invocation-abu-hamzeh-thumali |
| E35 | Dua Sabah | 47901 invocation-matin |
| G6 | Ziyarat Warith | 83208 ziyarat-warith; tabs 2-3 (Ali al-Akbar, the martyrs) from 71273, tab 4 (al-Abbas) from 71277 |
| G1 | Ziyarat Aal-e-Yasin | 87042 ziyarat-al-yasin-imam-mahdi |
| G3 | Ziyarat Arbaeen | 83867 ziyarat-arbain-imam-hussein |
| G13 | Ziyarat Jamia Kabira | 97932 ziyarate-jamiah-2-al-jamiah-al-kabirah |

Each zikr was drafted by its own agent, and the "own" lines and merits
were then reviewed by a different one. The book's spellings and style are
kept: Dieu, Mohammed, Hussein, ziyârat, the honorifics (a) and (s),
{braces} around Quran quotations with "(verse/SURAH)" references, and
"tu" in instructions. The typography is the Quran's: ’, « », and U+00A0
before `: ; ! ? »` and after `«`. Every Basmala reads « Par [la Grâce du]
Nom de Dieu, le Tout-Miséricordieux, le Très-Miséricordieux ! », the
book's own wording on the duas that print one.

Our own wording (not the book's):
- instructions and tab labels the book words differently or leaves out;
- phrases our Arabic has and the book's lacks (e.g. E31 تقطع الرجاء,
  G4 يا خيرة الله, G13 أنتم السبيل الأعظم);
- the merits notes of G4 (all but the Alqama narration), E34, E24 and
  AA10, which the book doesn't have in this form.

Where the book's French plainly contradicts the Arabic, we corrected it:
- E31 184 الإنعام read as الأنعام (« troupeaux »), 187 « la Question » for
  القضية (now « la Sentence », which agrees with 188);
- G4 61 « l’innocence de vos ennemis » for البراءة من;
- AA12 96/285 (عائذ), 199-201 (rendered as commands though the Arabic is
  past tense), 242 (العادلون بالله), 289 (تستزلني), 545 (meaning reversed),
  625 (منطقي);
- AA10 39 (the "by mistake" half), 43 (إجابتك), 124 (سيدة نساء العالمين);
- E35 3 (« globe terrestre » for الفلك), 52 (توحد);
- E34 91 (« ô Ali » left out), 237-240 (made plural though the Arabic is
  singular), 242.

Looser renderings were kept as the book has them. The drafts' notes list
them for a French-reading reviewer, e.g. E31 72 « Tu as l’argument »,
which follows a variant reading فلك الحجة.

Still on the site, not yet used: Jawshan Kabir (51397) and Saghir
(71047), Mujeer (50510), Simat (48653), Asharat (48414), Adeela (51183),
Mashlool (48888), Arafah (71181), the fifteen Munajat (71074-71103),
Faraj (71068), Sahifa Sajjadiya (category 2347, 54 posts), and the Rajab,
Sha'ban and Ramadan aamal. Mujeer and Asharat align mostly one row to
one segment; the Jawshans need care (the book prints each section's
refrain once).

French for the restored entries (2026-12-23): AA24, AA36, AA41, AA42, AA44,
AA45, AD1, AD5, I102, I114, I42, I45, I46, I48, I50, I59, I71, I73, I84, I89,
I91, S3, S6, T1, T3, U1, X12, X17 and X18 are machine-drafted from the Arabic
and read by independent agents; Quran verses are the app's Fakhri text.

### Turned down

- Hamidullah (Tanzil's `fr.hamidullah`), Rashid Maash and the other
  QuranEnc French translations: Sunni.
- al-islam.org's copy of Fakhri: it refuses scripted downloads (403), also
  from the owner's Mac.

## Machine translation

Arabic instructions (2026-12-23): the 310 instruction lines and tab labels
that Arabic readers did not see, in 33 entries (AA18 ... Y11), are
machine-drafted from the English and read against the Arabic Mafatih by an
independent agent. Arabic then lacked only merits (see the 2026-12-25 review).

From 2026-11-27 the owner machine-translated zikrs that no published source
covers, with Gemini 4 Hydrogen (High) via Antigravity, translating each
segment from its Arabic with the English as a gloss. The first batches are PRs
#456, #461-#465, #469, #471, #475, #481 and #482 (batches 1-8 and 10-12);
batch 9 (#473) and batches 13-47 followed from 2026-12-10 to 12-18. The model audited its own
output, so a published translation should replace any of these when one is
found. Merits notes of the same zikrs are MT too.

These zikrs are MT as of batch 47 (2026-12-18), plus the calendar pages and E98, E145
and G32 of 2026-12-22, counted from
every MT commit, so a line a later review corrected still counts. "Partly" lists the MT segments out of the
file's translated segments; the rest came from the sources above. Where a
batch corrected an already-sourced line (shifted into the next segment, or
misread), its PR names the line: Persian E17 (hawzah.net) had 14 lines
rewritten this way, and Persian E8 (Dua Alqama) 36, a run shifted by one.

- **Urdu**, wholly MT (208): A2, A3, AA9, AA11, AA13, AA18, AA22, AA31, AA32, AA33, AA35, AA37, AA38, AA40, AA43, AA47, AA48, AA49, AC6, AS2, AS3, AS4, AS5, AS6, AS8, AS9, AS10, AS11, AS12, AS13, AS14, AS15, AS16, AS17, AS18, AS19, AS20, AS21, AS22, AS23, AS24, AS25, AS26, AS27, AS28, AS29, AS30, AS31, AS32, AS33, AS34, AS35, AS36, AS37, AS38, AS39, AS40, AS41, AS42, AS46, AS47, AS48, AS49, AS50, AS51, AS52, AS53, AS54, D12, E9, E13, E15, E20, E25, E36, E41, E43, E57, E63, E64, E82, E84, E91, E93, E98, E102, E103, E112, E116, E119, E120, E121, E122, E123, E124, E125, E126, E128, E129, E130, E131, E132, E133, E134, E135, E140, E145, E146, E150, E153, E154, E155, E156, F14, F15, G10, G13, G32, G50, G51, G53, G54, G55, G57, G58, G59, G62, G64, G65, G66, G67, G68, G69, G70, G71, G72, G73, G77, G79, G80, G81, G82, H1, H2, H4, H5, H6, H7, H8, H9, H10, H11, H12, H13, H14, H15, H18, H20, H21, H22, H23, H24, H25, H26, H27, I52, J4, K1, L1, M1, N1, O1, Q1, X10, X14, X15, Y7, Y11, Z2, Z3, Z4, Z5, Z6, Z7, Z8, Z9, Z10, Z11, Z12, Z13, Z14, Z15, Z16, Z17, Z18, Z19, Z20, Z21, Z22, Z23, Z24, Z25, Z26, Z27, Z28, Z29, Z30, Z31.
  Partly MT (MT segments / translated segments): B3 (1/49), C15 (12/24), C16 (4/11), D3 (100/129), D4 (21/35), D5 (12/13), D6 (10/13), D7 (31/32), D9 (6/7), D10 (33/35), E2 (5/11), E3 (1/71), E5 (17/18), E7 (9/10), E10 (4/66), E11 (4/53), E12 (3/107), E16 (9/10), E17 (57/58), E22 (21/22), E23 (5/6), E28 (3/96), E29 (1/706), E30 (486/488), E32 (1/3), E33 (17/18), E35 (64/65), E37 (6/64), E38 (20/23), E39 (6/18), E42 (186/187), E44 (1/4), E45 (32/34), E46 (5/8), E51 (1/3), E52 (1/3), E54 (1/3), E55 (13/15), E58 (1/2), E59 (4/10), E60 (4/12), E61 (1/2), E62 (4/7), E65 (2/4), E67 (1/3), E68 (1/3), E69 (1/3), E70 (1/3), E71 (1/3), E72 (1/3), E73 (1/3), E74 (1/3), E75 (1/3), E76 (1/3), E77 (1/3), E78 (1/3), E79 (13/17), E80 (1/2), E81 (5/7), E83 (1/3), E85 (26/27), E87 (67/98), E88 (2/4), E89 (25/39), E90 (83/84), E92 (10/18), E94 (6/16), E95 (4/5), E96 (21/23), E97 (1/3), E100 (5/6), E101 (47/63), E104 (3/6), E105 (1/3), E107 (1/2), E108 (5/7), E109 (1/2), E110 (3/7), E111 (2/5), E113 (7/15), E114 (22/23), E115 (2/3), E117 (1/3), E136 (1/13), E141 (34/38), E142 (13/27), E143 (9/10), E144 (168/170), E147 (1/2), E152 (18/24), F2 (77/97), F3 (53/75), F6 (2/6), F7 (50/55), F9 (2/10), F10 (3/6), F11 (51/84), F12 (2/12), F13 (18/19), F16 (14/15), F17 (102/103), F18 (16/17), F19 (21/22), F20 (15/16), F21 (24/25), F22 (10/11), F23 (14/15), F24 (15/16), F25 (43/44), F26 (1/3), F34 (6/14), F35 (1/4), F36 (16/19), F37 (17/19), F38 (3/8), F39 (7/9), F40 (1/3), F41 (1/12), F42 (9/12), F43 (1/2), F44 (2/8), F45 (1/8), F47 (2/13), F48 (3/8), F49 (2/5), F50 (1/5), F51 (2/9), F52 (1/4), F53 (4/9), F55 (5/6), F56 (1/3), F57 (29/32), F60 (2/6), F61 (2/4), F63 (3/8), F65 (10/15), G1 (1/159), G2 (8/62), G7 (1/51), G11 (164/493), G30 (19/268), G76 (13/16), H3 (40/41), H16 (64/68), H19 (44/46), I1 (41/47), I2 (24/34), I4 (28/42), I5 (23/26), I6 (3/7), I7 (12/36), I14 (57/85), I17 (15/35), I20 (34/60), I21 (5/30), I22 (7/29), I23 (1/9), I24 (8/26), I28 (2/6), I29 (4/8), I31 (2/6), I32 (6/16), I33 (1/3), I38 (4/22), I39 (1/2), I41 (1/2), I43 (1/3), I44 (4/9), I51 (1/2), I53 (2/5), I54 (4/15), I56 (2/3), I58 (2/3), I60 (11/18), I61 (2/5), I62 (1/2), I63 (5/11), I64 (6/9), I65 (1/5), I66 (1/3), I67 (6/20), I68 (3/9), I69 (4/11), I70 (2/4), I72 (43/51), I74 (2/5), I75 (28/29), I76 (8/9), I77 (27/29), I78 (3/4), I80 (3/4), I81 (8/9), I82 (6/7), I83 (6/7), I85 (9/10), I94 (1/3), I97 (2/7), I98 (1/5), I99 (1/2), I104 (3/6), I105 (7/13), I109 (1/5), I111 (4/8), I112 (1/2), I115 (4/8), I119 (1/14), J3 (32/33), J6 (29/58), J7 (37/56), J8 (21/34), K3 (41/44), L3 (10/36), M3 (53/55), N3 (29/30), O3 (28/29), P1 (434/487), Q3 (12/13), R1 (1/11), R6 (5/15), R7 (12/28), R9 (9/32), S1 (9/10), X1 (5/9), X2 (9/10), X3 (178/186), X4 (7/27), X5 (38/66), X6 (5/18), X7 (78/99), X13 (4/9), Y2 (3/7), Y3 (53/54), Y4 (4/140), Y9 (61/91), Y10 (1/5), AA3 (4/17), AA4 (8/17), AA5 (56/60), AA12 (5/648), AA14 (15/16), AA15 (13/21), AA17 (1/5), AA19 (20/33), AA20 (3/7), AA21 (50/51), AA23 (2/13), AA27 (1/4), AA29 (13/30), AA30 (3/8), AA34 (18/36), AA39 (1/2), AB1 (5/10), AB3 (74/84), AC1 (4/515), AC2 (1/30), AC3 (2/154), AC5 (70/80), AC7 (7/15), AC10 (305/312), AC11 (137/172), AC12 (10/691), AC13 (46/48), AC14 (7/8), AC15 (1/14), AC18 (6/32), AC20 (8/12), AC21 (118/128), AC23 (7/9), AD2 (3/15), AD3 (4/24), AD4 (25/43), AE3 (54/438), AE19 (336/447), AG5 (30/201), AG6 (123/144), AG8 (3/191), AG14 (1/179), AG19 (2/4), AG21 (2/53), AH5 (1/254), AI3 (4/521), AI4 (7/37), AI15 (2/203), AI16 (1/44), AI18 (21/22), AJ2 (1/74), AJ3 (1/11), AK4 (3/154), AK5 (664/703), AK6 (4/117), AK17 (3/202), AK19 (1/232), AL6 (3/244), AL7 (1/86), AL8 (2/71), AL11 (329/663), AL15 (3/73), AL17 (31/33), AM3 (15/35), AM6 (43/45), AN1 (73/74), AP4 (3/8), AP5 (6/298), AP15 (15/18), AP16 (11/12), AP17 (6/7), AP18 (22/23), AP19 (6/7), AP20 (16/17), AP21 (8/9), AP22 (38/41), AP23 (6/7), AQ2 (1/142), AQ5 (26/27), AQ6 (10/11), AQ7 (8/9), AQ8 (28/30), AQ9 (14/15), AS1 (115/116).
- **Persian**, wholly MT (221): A2, A3, AA9, AA11, AA13, AA18, AA22, AA24, AA31, AA32, AA33, AA35, AA37, AA38, AA40, AA43, AA47, AA48, AA49, AC6, AS2, AS3, AS4, AS5, AS6, AS8, AS9, AS10, AS11, AS12, AS13, AS14, AS15, AS16, AS17, AS18, AS19, AS20, AS21, AS22, AS23, AS24, AS25, AS26, AS27, AS28, AS29, AS30, AS31, AS32, AS33, AS34, AS35, AS36, AS37, AS38, AS39, AS40, AS41, AS42, AS46, AS47, AS48, AS49, AS50, AS51, AS52, AS53, AS54, D12, E3, E9, E11, E13, E15, E19, E20, E21, E25, E36, E41, E43, E57, E63, E64, E82, E84, E91, E93, E98, E102, E103, E112, E116, E119, E120, E121, E122, E123, E124, E125, E126, E128, E129, E130, E131, E132, E133, E134, E135, E136, E140, E145, E146, E150, E153, E154, E155, E156, F14, F15, G5, G10, G30, G32, G50, G51, G53, G54, G55, G56, G57, G58, G59, G62, G64, G65, G66, G67, G68, G69, G70, G71, G72, G73, G74, G77, G79, G80, G81, G82, H1, H2, H4, H5, H6, H7, H8, H9, H10, H11, H12, H13, H14, H15, H18, H20, H21, H22, H23, H24, H25, H26, H27, I52, J4, K1, L1, M1, N1, O1, Q1, T1, T3, U1, X4, X10, X14, X15, Y7, Y11, Z2, Z3, Z4, Z5, Z6, Z7, Z8, Z9, Z10, Z11, Z12, Z13, Z14, Z15, Z16, Z17, Z18, Z19, Z20, Z21, Z22, Z23, Z24, Z25, Z26, Z27, Z28, Z29, Z30, Z31.
  Partly MT (MT segments / translated segments): B1 (27/63), B3 (2/49), B6 (21/28), C15 (12/24), C16 (4/11), D2 (20/21), D3 (101/129), D4 (21/35), D5 (12/13), D6 (10/13), D7 (31/32), D9 (6/7), D10 (33/35), E1 (51/55), E2 (5/11), E4 (6/126), E5 (17/18), E6 (30/31), E7 (9/10), E8 (37/186), E10 (4/66), E12 (106/107), E17 (14/58), E18 (4/42), E22 (21/22), E23 (5/6), E26 (1/194), E30 (486/488), E32 (1/3), E33 (17/18), E35 (64/65), E37 (2/64), E38 (20/23), E39 (6/18), E42 (186/187), E44 (1/4), E45 (32/34), E46 (5/8), E51 (1/3), E52 (1/3), E54 (1/3), E55 (13/15), E58 (1/2), E59 (4/10), E60 (4/12), E61 (1/2), E62 (4/7), E65 (2/4), E67 (1/3), E68 (1/3), E69 (1/3), E70 (1/3), E71 (1/3), E72 (1/3), E73 (1/3), E74 (1/3), E75 (1/3), E76 (1/3), E77 (1/3), E78 (1/3), E79 (13/17), E80 (1/2), E81 (5/7), E83 (1/3), E85 (26/27), E87 (67/98), E88 (2/4), E89 (25/39), E90 (83/84), E92 (10/18), E94 (6/16), E95 (4/5), E96 (21/23), E97 (1/3), E100 (5/6), E101 (46/63), E104 (3/6), E105 (1/3), E107 (1/2), E108 (5/7), E109 (1/2), E110 (3/7), E111 (2/5), E113 (7/15), E114 (22/23), E115 (2/3), E117 (1/3), E141 (34/38), E142 (13/27), E143 (9/10), E144 (9/170), E147 (1/2), E152 (18/24), F2 (77/97), F3 (53/75), F5 (4/8), F6 (2/6), F7 (50/55), F9 (2/10), F10 (3/6), F11 (51/84), F12 (2/12), F13 (18/19), F16 (14/15), F17 (102/103), F18 (16/17), F19 (21/22), F20 (15/16), F21 (24/25), F22 (10/11), F23 (14/15), F24 (15/16), F25 (43/44), F26 (1/3), F34 (6/14), F35 (1/4), F36 (16/19), F37 (17/19), F38 (3/8), F39 (7/9), F40 (1/3), F41 (1/12), F42 (9/12), F43 (1/2), F44 (2/8), F45 (1/8), F47 (2/13), F48 (3/8), F49 (2/5), F50 (1/5), F51 (2/9), F52 (1/4), F53 (4/9), F55 (5/6), F56 (1/3), F57 (29/32), F60 (2/6), F61 (2/4), F63 (3/8), F65 (10/15), G1 (9/159), G3 (50/51), G7 (49/51), G11 (486/493), G13 (9/414), G14 (18/24), G26 (6/13), G29 (6/20), G31 (29/30), G60 (111/115), G61 (18/21), G75 (152/165), G76 (13/16), G78 (34/39), G83 (163/168), H3 (40/41), H16 (64/68), H19 (44/46), I1 (41/47), I2 (24/34), I4 (28/42), I5 (23/26), I6 (3/7), I7 (12/36), I9 (25/54), I14 (57/85), I17 (15/35), I20 (34/60), I21 (5/30), I22 (7/29), I23 (1/9), I24 (8/26), I28 (2/6), I29 (4/8), I31 (2/6), I32 (6/16), I33 (1/3), I38 (4/22), I39 (1/2), I41 (1/2), I43 (1/3), I44 (4/9), I51 (1/2), I53 (2/5), I54 (4/15), I56 (2/3), I58 (2/3), I60 (11/18), I61 (2/5), I62 (1/2), I63 (5/11), I64 (6/9), I65 (1/5), I66 (1/3), I67 (6/20), I68 (3/9), I69 (4/11), I70 (2/4), I72 (43/51), I74 (4/5), I75 (28/29), I76 (8/9), I77 (27/29), I78 (3/4), I80 (3/4), I81 (8/9), I82 (6/7), I83 (6/7), I85 (9/10), I94 (1/3), I97 (2/7), I98 (1/5), I99 (1/2), I104 (3/6), I105 (7/13), I109 (1/5), I111 (4/8), I112 (1/2), I115 (4/8), I119 (1/14), J3 (32/33), J6 (29/58), J7 (37/56), J8 (21/34), K3 (41/44), L3 (34/36), M3 (53/55), N3 (29/30), O3 (28/29), P1 (434/487), R1 (1/11), R6 (5/15), R7 (12/28), R9 (9/32), S1 (9/10), X1 (5/9), X2 (9/10), X3 (178/186), X5 (38/66), X6 (5/18), X7 (78/99), X13 (5/9), Y2 (3/7), Y3 (53/54), Y4 (4/140), Y9 (61/91), Y10 (1/5), AA3 (4/17), AA4 (8/17), AA5 (56/60), AA14 (15/16), AA15 (13/21), AA17 (1/5), AA19 (20/33), AA20 (3/7), AA21 (50/51), AA23 (2/13), AA27 (1/4), AA29 (13/30), AA30 (3/8), AA34 (18/36), AA39 (1/2), AB1 (5/10), AB3 (74/84), AC1 (513/515), AC2 (27/30), AC3 (135/154), AC5 (70/80), AC7 (7/15), AC10 (305/312), AC11 (137/172), AC12 (687/691), AC13 (46/48), AC14 (7/8), AC15 (1/14), AC18 (6/32), AC20 (8/12), AC21 (118/128), AC23 (7/9), AD2 (3/15), AD3 (4/24), AD4 (25/43), AE3 (408/438), AE17 (49/50), AE19 (416/447), AG1 (2/4), AG2 (8/47), AG5 (177/201), AG6 (139/144), AG8 (160/191), AG14 (155/179), AG18 (133/140), AG19 (2/4), AG21 (37/53), AH2 (77/197), AH4 (60/64), AH5 (23/254), AH7 (15/18), AH9 (14/65), AI3 (456/521), AI4 (32/37), AI5 (11/14), AI11 (14/18), AI15 (181/203), AI16 (39/44), AI18 (21/22), AJ2 (71/74), AJ3 (3/11), AK4 (141/154), AK5 (664/703), AK6 (104/117), AK7 (35/40), AK15 (37/39), AK17 (194/202), AK19 (227/232), AL1 (51/61), AL5 (1/156), AL6 (2/244), AL7 (80/86), AL8 (69/71), AL9 (50/51), AL11 (643/663), AL15 (65/73), AL17 (31/33), AM3 (31/35), AM6 (43/45), AN1 (73/74), AP2 (15/35), AP4 (4/8), AP5 (289/298), AP8 (178/194), AP12 (8/28), AP15 (15/18), AP16 (11/12), AP17 (6/7), AP18 (22/23), AP19 (6/7), AP20 (16/17), AP21 (8/9), AP22 (38/41), AP23 (6/7), AQ2 (136/142), AQ5 (26/27), AQ6 (10/11), AQ7 (8/9), AQ8 (28/30), AQ9 (14/15), AS1 (115/116).
- **Gujarati**, wholly MT (210): A2, A3, AA9, AA11, AA13, AA18, AA22, AA24, AA31, AA32, AA33, AA35, AA37, AA38, AA40, AA43, AA47, AA48, AA49, AC6, AS2, AS3, AS4, AS5, AS6, AS8, AS9, AS10, AS11, AS12, AS13, AS14, AS15, AS16, AS17, AS18, AS19, AS20, AS21, AS22, AS23, AS24, AS25, AS26, AS27, AS28, AS29, AS30, AS31, AS32, AS33, AS34, AS35, AS36, AS37, AS38, AS39, AS40, AS41, AS42, AS46, AS47, AS48, AS49, AS50, AS51, AS52, AS53, AS54, D12, E3, E4, E8, E9, E11, E13, E15, E19, E20, E21, E25, E36, E41, E43, E57, E63, E64, E82, E84, E91, E93, E98, E102, E103, E112, E116, E119, E120, E121, E122, E123, E124, E125, E126, E128, E129, E130, E131, E132, E133, E134, E135, E136, E140, E145, E146, E150, E153, E154, E155, E156, F14, F15, G10, G12, G30, G32, G53, G54, G55, G56, G57, G64, G67, G68, G69, G74, G77, G80, G81, G82, H1, H2, H4, H5, H6, H7, H8, H9, H10, H11, H12, H13, H14, H15, H18, H20, H21, H22, H23, H24, H25, H26, H27, I52, J4, K1, L1, M1, N1, O1, T1, T3, U1, X4, X10, X14, X15, Y7, Y11, Z2, Z3, Z4, Z5, Z6, Z7, Z8, Z9, Z10, Z11, Z12, Z13, Z14, Z15, Z16, Z17, Z18, Z19, Z20, Z21, Z22, Z23, Z24, Z25, Z26, Z27, Z28, Z29, Z30, Z31.
  Partly MT (MT segments / translated segments): B1 (27/63), B3 (2/49), B6 (21/28), C15 (12/24), C16 (4/11), D2 (20/21), D3 (100/129), D4 (21/35), D5 (12/13), D6 (10/13), D7 (31/32), D9 (6/7), D10 (33/35), E1 (51/55), E2 (5/11), E5 (17/18), E6 (30/31), E7 (9/10), E10 (61/66), E12 (106/107), E16 (9/10), E17 (57/58), E18 (4/42), E22 (21/22), E23 (5/6), E26 (9/194), E27 (256/257), E28 (5/96), E29 (605/706), E30 (486/488), E32 (1/3), E33 (17/18), E34 (2/284), E35 (64/65), E37 (3/64), E38 (20/23), E39 (6/18), E42 (186/187), E44 (1/4), E45 (32/34), E46 (5/8), E51 (1/3), E52 (1/3), E54 (1/3), E55 (13/15), E58 (1/2), E59 (4/10), E60 (4/12), E61 (1/2), E62 (4/7), E65 (2/4), E67 (1/3), E68 (1/3), E69 (1/3), E70 (1/3), E71 (1/3), E72 (1/3), E73 (1/3), E74 (1/3), E75 (1/3), E76 (1/3), E77 (1/3), E78 (1/3), E79 (13/17), E80 (1/2), E81 (5/7), E83 (1/3), E85 (26/27), E87 (67/98), E88 (2/4), E89 (25/39), E90 (83/84), E92 (10/18), E94 (6/16), E95 (4/5), E96 (21/23), E97 (1/3), E100 (5/6), E101 (46/63), E104 (3/6), E105 (1/3), E107 (1/2), E108 (5/7), E109 (1/2), E110 (3/7), E111 (2/5), E113 (7/15), E114 (22/23), E115 (2/3), E117 (1/3), E141 (34/38), E142 (13/27), E143 (9/10), E144 (168/170), E147 (1/2), E152 (18/24), F2 (77/97), F3 (53/75), F5 (4/8), F6 (2/6), F7 (50/55), F9 (2/10), F10 (3/6), F11 (51/84), F12 (2/12), F13 (18/19), F16 (14/15), F17 (102/103), F18 (16/17), F19 (21/22), F20 (15/16), F21 (24/25), F22 (10/11), F23 (14/15), F24 (15/16), F25 (43/44), F26 (1/3), F34 (6/14), F35 (1/4), F36 (16/19), F37 (17/19), F38 (3/8), F39 (7/9), F40 (1/3), F41 (1/12), F42 (9/12), F43 (1/2), F44 (2/8), F45 (1/8), F47 (2/13), F48 (3/8), F49 (2/5), F50 (1/5), F51 (2/9), F52 (1/4), F53 (4/9), F55 (5/6), F56 (1/3), F57 (29/32), F60 (2/6), F61 (2/4), F63 (3/8), F65 (10/15), G2 (59/62), G3 (50/51), G7 (49/51), G11 (123/493), G13 (319/414), G14 (1/24), G26 (6/13), G29 (6/20), G31 (29/30), G51 (4/22), G52 (61/64), G60 (91/115), G66 (2/12), G72 (2/26), G75 (152/165), G76 (13/16), G78 (34/39), G79 (24/29), G83 (163/168), H3 (40/41), H16 (64/68), H19 (44/46), I1 (41/47), I2 (24/34), I4 (28/42), I5 (23/26), I6 (3/7), I7 (12/36), I9 (25/54), I14 (57/85), I17 (15/35), I20 (34/60), I21 (5/30), I22 (7/29), I23 (1/9), I24 (8/26), I28 (2/6), I29 (4/8), I31 (2/6), I32 (6/16), I33 (1/3), I38 (4/22), I39 (1/2), I41 (1/2), I43 (1/3), I44 (4/9), I51 (1/2), I53 (2/5), I54 (4/15), I56 (2/3), I58 (2/3), I60 (11/18), I61 (2/5), I62 (1/2), I63 (5/11), I64 (6/9), I65 (1/5), I66 (1/3), I67 (6/20), I68 (3/9), I69 (4/11), I70 (2/4), I72 (43/51), I74 (4/5), I75 (28/29), I76 (8/9), I77 (27/29), I78 (3/4), I80 (3/4), I81 (8/9), I82 (6/7), I83 (6/7), I85 (9/10), I94 (1/3), I97 (2/7), I98 (1/5), I99 (1/2), I104 (3/6), I105 (7/13), I109 (1/5), I111 (4/8), I112 (1/2), I115 (4/8), I119 (1/14), J3 (32/33), J6 (29/58), J7 (37/56), J8 (21/34), K3 (41/44), L3 (34/36), M3 (53/55), N3 (29/30), O3 (28/29), P1 (434/487), R1 (1/11), R6 (5/15), R7 (12/28), R9 (9/32), S1 (9/10), W1 (1/4), W3 (4/14), X1 (5/9), X2 (9/10), X3 (179/186), X5 (38/66), X6 (5/18), X7 (78/99), X13 (4/9), Y2 (3/7), Y3 (53/54), Y4 (15/140), Y9 (61/91), Y10 (1/5), AA3 (4/17), AA4 (8/17), AA5 (56/60), AA10 (1/189), AA12 (646/648), AA14 (15/16), AA15 (13/21), AA17 (1/5), AA19 (20/33), AA20 (3/7), AA21 (50/51), AA23 (2/13), AA27 (1/4), AA29 (13/30), AA30 (3/8), AA34 (18/36), AA39 (1/2), AB1 (5/10), AB3 (74/84), AC1 (513/515), AC2 (27/30), AC3 (135/154), AC5 (70/80), AC7 (7/15), AC10 (305/312), AC11 (137/172), AC12 (56/691), AC13 (46/48), AC14 (7/8), AC15 (1/14), AC18 (6/32), AC20 (8/12), AC21 (118/128), AC23 (7/9), AD2 (3/15), AD3 (4/24), AD4 (25/43), AE3 (408/438), AE17 (49/50), AE19 (416/447), AG1 (2/4), AG2 (8/47), AG5 (177/201), AG6 (139/144), AG8 (160/191), AG14 (87/179), AG18 (133/140), AG19 (2/4), AG21 (37/53), AH2 (159/197), AH4 (60/64), AH5 (234/254), AH7 (15/18), AH9 (52/65), AI3 (456/521), AI4 (32/37), AI5 (11/14), AI11 (14/18), AI15 (181/203), AI16 (39/44), AI18 (21/22), AJ2 (58/74), AJ3 (3/11), AK4 (141/154), AK5 (664/703), AK6 (104/117), AK7 (35/40), AK15 (37/39), AK17 (194/202), AK19 (227/232), AL1 (51/61), AL5 (130/156), AL6 (210/244), AL7 (80/86), AL8 (69/71), AL9 (50/51), AL11 (643/663), AL15 (65/73), AL17 (31/33), AM3 (31/35), AM6 (43/45), AN1 (73/74), AP2 (15/35), AP4 (3/8), AP5 (289/298), AP8 (178/194), AP12 (8/28), AP15 (15/18), AP16 (11/12), AP17 (6/7), AP18 (22/23), AP19 (6/7), AP20 (16/17), AP21 (8/9), AP22 (38/41), AP23 (6/7), AQ2 (136/142), AQ5 (22/27), AQ6 (10/11), AQ7 (8/9), AQ8 (28/30), AQ9 (14/15), AS1 (115/116).
- **French**, wholly MT (619): A2, A3, A4, AA1, AA2, AA3, AA4, AA5, AA9, AA11, AA13, AA14, AA15, AA16, AA17, AA18, AA19, AA20, AA21, AA22, AA23, AA25, AA26, AA27, AA29, AA30, AA31, AA32, AA33, AA34, AA35, AA37, AA38, AA39, AA40, AA43, AA46, AA47, AA48, AA49, AB1, AB2, AB3, AC1, AC2, AC3, AC5, AC6, AC7, AC10, AC11, AC12, AC13, AC14, AC15, AC17, AC18, AC20, AC21, AC22, AC23, AD2, AD3, AD4, AE3, AE17, AE19, AG1, AG2, AG5, AG6, AG8, AG14, AG18, AG19, AG21, AH2, AH4, AH5, AH7, AH9, AI3, AI4, AI5, AI11, AI12, AI15, AI16, AI18, AJ2, AJ3, AK4, AK5, AK6, AK7, AK15, AK17, AK19, AL1, AL5, AL6, AL7, AL8, AL9, AL11, AL15, AL17, AM3, AM6, AN1, AP2, AP4, AP5, AP8, AP12, AP15, AP16, AP17, AP18, AP19, AP20, AP21, AP22, AP23, AQ2, AQ5, AQ6, AQ7, AQ8, AQ9, AS1, AS2, AS3, AS4, AS5, AS6, AS8, AS9, AS10, AS11, AS12, AS13, AS14, AS15, AS16, AS17, AS18, AS19, AS20, AS21, AS22, AS23, AS24, AS25, AS26, AS27, AS28, AS29, AS30, AS31, AS32, AS33, AS34, AS35, AS36, AS37, AS38, AS39, AS40, AS41, AS42, AS46, AS47, AS48, AS49, AS50, AS51, AS52, AS53, AS54, B1, B3, B6, C15, C16, D1, D2, D3, D4, D5, D6, D7, D8, D9, D10, D12, E1, E2, E3, E4, E5, E6, E7, E8, E9, E10, E11, E12, E13, E15, E16, E17, E18, E19, E20, E21, E22, E23, E25, E26, E27, E28, E29, E30, E32, E33, E36, E37, E38, E39, E41, E42, E43, E44, E45, E46, E51, E52, E54, E55, E57, E58, E59, E60, E61, E62, E63, E64, E65, E66, E67, E68, E69, E70, E71, E72, E73, E74, E75, E76, E77, E78, E79, E80, E81, E82, E83, E84, E85, E86, E87, E88, E89, E90, E91, E92, E93, E94, E95, E96, E97, E100, E101, E102, E103, E104, E105, E107, E108, E109, E110, E111, E112, E113, E114, E115, E116, E117, E119, E120, E121, E122, E123, E124, E125, E126, E128, E129, E130, E131, E132, E133, E134, E135, E136, E140, E141, E142, E143, E144, E146, E147, E149, E150, E152, E153, E154, E155, E156, F2, F3, F4, F5, F6, F7, F8, F9, F10, F11, F12, F13, F14, F15, F16, F17, F18, F19, F20, F21, F22, F23, F24, F25, F26, F34, F35, F36, F37, F38, F39, F40, F41, F42, F43, F44, F45, F46, F47, F48, F49, F50, F51, F52, F53, F54, F55, F56, F57, F60, F61, F62, F63, F64, F65, G2, G5, G7, G10, G11, G12, G14, G26, G29, G30, G31, G50, G51, G52, G53, G54, G55, G56, G57, G58, G59, G60, G61, G62, G64, G65, G66, G67, G68, G69, G70, G71, G72, G73, G74, G75, G76, G77, G78, G79, G80, G81, G82, G83, H1, H2, H3, H4, H5, H6, H7, H8, H9, H10, H11, H12, H13, H14, H15, H16, H17, H18, H19, H20, H21, H22, H23, H24, H25, H26, H27, I1, I2, I4, I5, I6, I7, I9, I11, I14, I17, I19, I20, I21, I21.5, I22, I23, I24, I28, I29, I31, I32, I33, I34, I35, I36, I37, I38, I39, I41, I43, I44, I51, I52, I53, I54, I55, I56, I57, I58, I60, I61, I62, I63, I64, I65, I66, I67, I68, I69, I70, I72, I74, I75, I76, I77, I78, I80, I81, I82, I83, I85, I87, I88, I94, I97, I98, I99, I104, I105, I109, I110, I111, I112, I115, I119, J1, J3, J4, J6, J7, J8, J9, K1, K2, K3, L1, L2, L3, M1, M2, M3, N1, N2, N3, O1, O2, O3, P1, Q1, Q2, Q3, R1, R4, R6, R7, R9, S1, S5, T2, W1, W2, W3, X1, X2, X3, X4, X6, X7, X10, X11, X13, X14, X15, Y1, Y2, Y3, Y4, Y5, Y6, Y7, Y9, Y10, Y11, Z1, Z2, Z3, Z4, Z5, Z6, Z7, Z8, Z9, Z10, Z11, Z12, Z13, Z14, Z15, Z16, Z17, Z18, Z19, Z20, Z21, Z22, Z23, Z24, Z25, Z26, Z27, Z28, Z29, Z30, Z31.
  Partly MT (MT segments / translated segments): G13 (15/414), X5 (65/66).

I9's last two tabs and I14's last three (2026-12-23): Persian, Gujarati and
French are machine-drafted from the Arabic and reviewed by independent
agents; Urdu is adapted from the Urdu Mafatih (mafatih.duas.co, `taqibat-*`,
`dua-after-tasbih`).

E160 (Nad-e-Ali) and F66 (Azan & Iqamah) (2026-12-23), added for reader
requests: machine-drafted in all five languages from the Arabic and reviewed by
an independent agent.

E161 (Nad-e-Ali Kabir) (2026-12-30): the Arabic follows the longer form
attributed to Majlisi's Zad al-Ma'ad as printed on znaki.fm and an Arabic
forum (alsh3er.com); duas.org's `naad-e-ali` page was the second witness (it
drops lines and reads "كلما رميت متقاضي في الله" for lines 3-4). Vowels and
English are ours; the translations are machine-drafted from the Arabic and
reviewed by an independent agent. Zad al-Ma'ad itself was not seen.
Line 4 (كلما أمرته) is vowelled كُلُّ مَا, so that it is a whole sentence.

The owner's review decisions (2026-12-25), machine-drafted in every language
that shows the line and read by an independent agent per language: AL11's
restored clauses and moved instructions, AG2's link lines, AH5's tab labels,
the corrected lines of AE3, AE19 and AN1, and the notes added to the merits of
AE3 and AK19. AG5's restored qunoot takes G11 tab 2's translations. B6 tab 2's
are the old single block divided by verse; three lines were corrected against
the Arabic (Urdu "sabiqa ummaton", Gujarati "your laws", French "where").
AK8's and AK13's overlays are gone: they are aliases of G2 and AK5. The
segment counts above for AL11, AG5, AG2, AH5 and B6 are from before this change.

### Independent review (2026-12-01)

A reviewer that did not write the batches read about 125 consecutive
segments in each language against the Arabic:

- **Meaning errors:** 2/127 in Urdu, 1/122 in Persian, 5/132 in Gujarati and
  2/128 in French. All ten are fixed.
- **Minor issues:** another 7-11% of the sampled segments have minor issues
  (wording, small glosses or additions); the clear-cut ones are fixed.

The errors MT is most likely to repeat elsewhere:

- **Rare words loosened into generic pious ones.** المنتجبين became "pure",
  منتهى الرحمة "the last mercy", بقية "a leftover trace", صمد "a needy aim".
- **Gujarati grammar.** A relative clause like كل مكروه أوّله سخطه is
  rendered as a restrictive "જે... હોય" clause. Perfect verbs with a general
  sense, such as ما شاء ربي كان, are put in the past tense.
- **Honorifics differ between batches.** Bare "محمد اور آلِ محمد" and
  "آلِ محمد (ص)" appear. MT lines now use (ص) for the Prophet and (ع) for
  his Household. Sourced files keep their source's own convention.
- **French typography and the Basmala.** #462 and #465 used plain spaces
  before `! ? ; :`; these are now no-break spaces, as in the rest of the
  corpus. A dua's standalone Basmala is now lechiisme's «Par [la Grâce du]
  Nom de Dieu, le Tout-Miséricordieux, le Très-Miséricordieux !».
  «[Commencer] par le Nom de DIEU...» stays Fakhri's Quran wording only.
  E33 and E85 keep «Au Nom de Dieu», because the litany that follows repeats
  it.

### Independent review of batches 9 and 13-47 (2026-12-20)

The same procedure as 2026-12-01, on the ~62,000 segments and ~1,260 merits
texts those batches wrote (titles too). Automated checks over all of them
found no wrong script, no leftover English, no shifted or duplicated
segments, and links that match the English; numbers differ only where words
spell them out (two English slips the MT had silently corrected are fixed in
the English: F52 "verses 81-19" is 3:18-19, H17's citation is 80:36-37).
One French plain space before `!` (AS11 3) is now a no-break space.

A fresh reviewer per language (opus) read three runs of consecutive
segments from different batches, plus merits:

- **Urdu** (130; D7, AE19, AE3, surah merits A32/A48): 2 meaning errors -
  AE3 377 ابتعثهم بولايتهم (He sent *them*, not "the people"), A48 merits
  "Thursday nights" (شبِ جمعہ, not جمعرات کی راتوں) - and 15 minor.
- **Persian** (153; G3, AC10, AK6): no meaning errors, 18 minor (dropped
  "Your" on حسن بلائك, causative بالابرنده for صاعدًا, «دوست صمیمی» for خليل).
- **Gujarati** (150; G52, AC21, P1): no meaning errors, 12 minor.
- **French** (183, with 30 titles; AJ2, E30, AL11): 1 meaning error - AL11
  246 كل نار وقيد, «tout feu ardent», not «et son combustible» - and 13 minor.

All the meaning errors and the clear minor points are fixed. The patterns
were then swept across every batch:

- **Bare salawat in Urdu and Gujarati** (the AA18 pattern of #492): 71 Urdu
  and 13 Gujarati salawat lines (E30 alone had 23) now carry (ص)/(ع) and
  (સ.અ.વ.)/(અ.સ.). Persian MT, like the Persian sources, writes the salawat
  without them, and is left so.
- **French «authentique»** for the English "valid", "authoritative" and
  "reliable" chains (the X1/E17 precedent), in ~45 merits and notes: now
  «valide(s)», «rapporté(e) de manière valide», «fiable(s)». "Authentic"
  and "authenticated" stay «authentique», «authentifiée».
- **French القائم paraphrased** (G5 7 «(celui qui se lèvera)», E4 75 «le
  Résurgent»), أعزّ as «glorifier» (AL11, now «rendre puissant»), and
  بقية as «vestige» (AJ2 11, AH7 16, AM6 16, G53 0, R9 24). آثار stays
  «vestiges».
- **Gujarati منتهى الرحمة** as «અંતિમ રહમત» (F11 15), the E154 error again.
- **Persian خليل as «دوست صمیمی»** (9 more lines; حميم and وليجة keep it),
  مهجة as «خون دل» (G11 27, G58 5), «نعمت‌دهی» (AC12 517), «هم‌چنان».
- **Urdu "X (ع) بن Y (ع)"** (G82 13-20, as AE3 351-354), and "ہر جمعرات کی
  رات" in the surah merits (A21, A22, A30), now «ہر شبِ جمعہ».
- **"English translation by William C. Chittick."** closed 193 MT Sahifa
  merits notes (AS*, in all four languages). Outside English the reader sees
  the MT, not Chittick, so the line is dropped there; the English keeps it.

Left for the owner (judgement calls): Urdu «پائندہ» for قيوم (as #492);
Gujarati imperative after «સવાલ કરું છું કે તું ...» («મોકલ,» for
اَنْ تُصَلِّيَ, ~50 lines - the subjunctive «મોકલે» reads better but the
imperative is common usage); (અ.મુ.સ.) vs (અ.સ.) on «આલ»; Persian
G3 27 فقيدًا as «غریب»; French AL11 248 أقم as «soumets»; French titles in
«Le 3 de Muharram» form (~53) and spelled-out vs (a)/(s) honorifics; Urdu
AE3 341-347 "اے X (ع) کے وارث جو ..." (the relative clause can attach to the
wrong person; Najafi's Urdu Mafatih has the same pattern).

The owner chose the Gujarati house spellings મોહમ્મદ, રહેમત and ઇમામ
(over મુહમ્મદ, રહમત and ઈમામ); every Gujarati file now uses them (see
"Gujarati" in `docs/TRANSLATIONS.md`).

### Independent review of batches 49 and 56-84 (2026-12-25)

These batches added Persian merits for A5-A61, Arabic merits for ~300
entries (173 still have none), the merits of E27 and I62, audio labels in
every language, and French for the calendar events, the hadith of the day
and the Ziyarat Guide. French for the 29 restored zikrs is #629's, not
batch 57's. Automated checks over every merits text found no changed
segments, and links and numbers that match the English.

Five fresh reviewers (opus) read a sample from every batch: 126 Arabic
merits texts (~26,000 of 68,000 words), 30 Persian, all the new Gujarati and
French hadith and all the labels, all 87 French events, and 281 of the
guide's 999 French entries. About 60 points were fixed. The ones worth
sweeping for in the next batches:

- **"Thursday night" as «ليلة الخميس»** (A21, A77): it is ليلة الجمعة. The
  same slip as Urdu A48 above.
- **Names spelled back from the English**: بزيع (not بزيغ), هلقام (not حلقم),
  القاسم بن العلاء, العلاء بن رزين, مهج الدعوات (not منهاج), الإشراف.
- **Well-known Arabic back-translated instead of quoted**: Sudair's lament
  in E34, the verse in AJ3. Two more of E34's quoted lines after the one
  fixed are still back-translated: they need a printed Kamal al-Din.
- **"harem" as حرم** (S5: the Imam's family, not his shrine) and
  "impregnable shield" as الحصن (E87's dua says دِرْعِكَ الْحَصِينَةِ).
- **«أن الإمام علي»** for «أن الإمام علياً».

The English was wrong too, and is fixed, in Y11 (124,000 prophets), Y7 and
G4 (narrators' names), I17 (Hilqam) and the guide (al-Radi was
al-Murtada's younger brother).

Left open: the reciter "Adel Elsheaf" (AL17) is عادل الشواف in Arabic and
Persian but «الشیف» in Urdu; the French for أمير المؤمنين varies (Prince,
Commandeur or Émir des croyants).

### Urdu for AC3 (2026-12-04, night)

The verses and merits of Imam al-Husayn's ziyarat on the nights of the two
Eids, whose instructions already had Urdu, by the same workflow and
conventions as the batches above (`web_source.py duasco`, `deck_source.py
align`, each segment read against our Arabic; ؐ/ؑ written (ص)/(ع), (س) for
Lady Fatimah; ولئ/کشتئ written ولیِ/کشتیِ; "کیلئے" written "کے لیے").
`web_source.py` found every row on the page (137, numbered 1-137 without
gaps).

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| AC3 | Ziyarat on the Days of Eid al-Fitr and Eid al-Adha | https://mafatih.duas.co/ziarat-eids (زیارت امام حسینؑ در عید الفطر و عید قربان: rows 1-137, all of them ours); its introduction and closing note for the merits | 133 of the 135 verses (the 12 the template pre-filled from other zikrs are the page's rows here); with the 19 instructions already done, 152 of 154 segments; and the merits |

- Our lines are the old English Mafatih's wrapped lines, which break
  mid-clause (عَلٰی / مِلَّۃِ, وَاَمِیْنُ / اﷲِ), so most rows are divided
  at our line breaks, in order. A row whose phrase straddles a break sits
  whole in the segment that holds most of its Arabic (4, 5, 7, 8, 10, 21,
  34, 36, 49, 54, 57, 63, 66, 67, 69, 82, 91, 92, 96, 97, 99, 100, 103,
  118, 124, 138, 139, 140, 141); where Urdu word order allowed, a row is
  cut into its own phrases instead (13-14 "اے معبود! جگہ دے مجھ کو" /
  "بابرکت مکان میں ..."; 17-18 at "جو تنہا،"; 19-20 "وہ جس کی عطا" / "اور
  احسان سے ..."; 50-52; 56-57 ("اے میرے مولا میں" ends 56); 60-61;
  83-84 (the vocative "اے مومنوں کے سرپرست" in 84); 86-87 and 113-114 at
  "ستم رسیدہ" / "شہید ہیں"; 93-94; 130-131 "... اور جب تک رات" / "اور دن
  باقی ہیں"; 136-137; 151-152 "... اور نہیں حرکت" / "اور نہیں قوت ...").
- From G6 (Ziyarat Warith, already reviewed), where our Arabic is the same
  passage: 24, 26-28 (the page's own words, as G6), 33 (the page has ثار
  الله as "قربان خدا"; G6 "وہ بزرگوار جس کے خون کا طالب خدا ہے ..."), 46-47
  (the page's 47 "اور نہ اس نے آپ پر برے اثرات ڈالے" for the dark garments
  of ignorance), 57-60 (the page reads موقن with بشرايع: "میں یقین رکھتا
  ہوں اپنے دین کے احکام ... پر"; G6 "اور آپ کی واپسی کا یقین رکھتا ہوں،
  اپنے دین کے احکام کے ساتھ").
- **Blank:**
  - 101 (وحملة الاوزار المستوجبين النار): the page reads حملة as a verb,
    "اور ان گناہوں کا بوجھ اٹھا لیا کہ ان کا جہنم میں جانا لازم ٹھہرا" (and
    they took up the burden), where it is a second object of اطاع: they
    obeyed the people of discord and the bearers of burdens who deserve
    the Fire.
  - 133 (اللهم اني صليت...): the pointer to the prayer's dua; the page
    prints the same truncated line with no Urdu.
- 29-30: our Arabic has صلى الله عليه وآله after محمد, the page does not;
  29 is "اے محمد (ص) کے وارث", the (ص) for the salawat, and 30 "جو خدا کے
  حبیب ہیں". 80's عليهما السلام is the page's "ان دونوں پر سلام", so حسین
  and علی drop their ؑ.
- **Fixes:** 12 "خدا نے نام سے" now "خدا کے نام سے"; 67 "حکمت اور" restored
  (the page's Urdu drops بالحكمة); 78 "دعا سلامتی" now "دعائے سلامتی"; 105
  "لعنت کہ وہ لعنت" now "لعنت کر وہ لعنت"; 118 "گھ" (cut off) now "گھر";
  123 "خدا کے پر" now "خدا پر"; 136 "آقام" now "آقا،"; 106 "درد ناک", 152
  "خدا ئے" joined; 103 the bracketed "[جہاد سے]" dropped; 125 the page's
  "پس" dropped (our Arabic has no ف); "اور" restored for و at the head of
  17, 21, 35, 36, 65, 66, 72, 98, 122, 124, 131; موسٰی/عیسٰی
  written موسیٰ/عیسیٰ; "رسولؐ خدا" written "رسول خدا (ص)".
- **Kept as printed but loose:** 7 the first ءادخل without "کیا"; 8
  ملائكة الله as "اے فرشتو"; 32 "اے وصی نیک پرہیز گار"; 37 حرمك as "آپ کی
  بے احترامی"; 43 بطل as "بڑے بہادر"; 49 اركان as "سرداروں"; 53 adds
  "خدا کی"; 61 فآمني as "مجھے تسلی دیں"; 77 التحية as "درود"; 82 اجزني
  عليهما as "پوری کر ان کی خاطر"; 87 اسير الكربات as "جن پر مصیبتیں آ
  پڑیں"; 95 بذل مهجته as "گردن کٹا دی"; 96 حتى as "تاکہ"; 98 drops حظه
  and has بالادنى as "دنیا کے بدلے"; 99 تردى as "پیچھے چل پڑے"; 102
  محتسبا as "احتیاط" (also names حسین for the pronoun); 125 التحية as
  "رحمت"; 128 الصديق read with حسین; 144 باب المقام as "اہل ایمان کے
  مقام کے دروازہ".
- **Merits:** our English's six paragraphs are the page's introduction
  (the scholars' two Eid ziyarats; al-Sadiq's, al-Kazim's, al-Sadiq's and
  al-Baqir's narrations) and its closing sentence (Ibn Tawus and
  al-Mashhadi), adapted to our English: the first paragraph drops "قبل
  ازیں" (earlier in the book); al-Kazim's narration has "ان تین راتوں میں"
  for the page's "تین راتوں میں سے کسی ایک رات", and al-Baqir's "روز عرفہ
  بھی وہیں رہے" for the page's "روز عید قربان تک وہیں رہے", as our English
  has them; al-Sadiq's thousand requests "پوری کرتا ہے" (the page:
  "پوری ہوتی ہیں").

Left for a human to check, in our text (not changed):
- Merits, al-Baqir's narration: our English has the visitor stay "to
  spend the 'Arafat Day" in Karbala; the Urdu Mafatih (and the Arabic
  Mafatih's حتى يعيّد) has him stay until Eid al-Adha. Al-Kazim's: our
  English "at these three nights", the page "on any one of the three".
- 117 اَلسَّلَامُ عَلَیْكَ with the plural الذّٰابُونَ (the page: عَلَیْكُمْ).
- 92 اَعْظَمْتَه (the page: اَعْطَیْتَہٗ, "granted", as our English).

### Urdu for AK6 (2026-12-04, night)

The verses of the prayer and duas after Imam Ali's ziyarat in Najaf, whose
labels and instructions already had Urdu, by the same workflow and
conventions (`web_source.py duasco`, `deck_source.py align` on the two
pages' rows together, each segment read against our Arabic; ؐ/ؑ written
(ص)/(ع), one (ع) after a whole name ("آلؑ محمدؐ" is "آل محمد (ع)" or, where
the page marks only محمد, "(ص)"); "لئے"/"کیلئے" written "لیے"/"کے لیے").
`web_source.py` found every row on both pages (43 and 49, numbered without
gaps). None of AK6's passages is in AK4, AK17 or G60.

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| AK6 | Duas After Ziyarat of Imam Ali (a.s.) & After Nafilah — Najaf | https://mafatih.duas.co/ziarat-adam-nuh (نماز و زیارت آدمؑ و نوحؑ: rows 19-43, the six-unit prayer, its dua and the sajdah; rows 1-18 are the ziyarat of Adam and Noah, not in AK6), https://mafatih.duas.co/haram-najaf-after-namaz (حرم امیر المومنینؑ میں ہر نماز کے بعد کی دعا: rows 1-48, the dua after every prayer; row 49 is the pointer to Dua Alqama) | 100 of the 104 verses (the 16 the template pre-filled from other zikrs are the pages' rows here); with the 13 lines already done, 113 of 117 segments |

- The pages' Arabic matches ours row for row; the after-prayer page has
  والكرامة اذا توفيتنا where ours has والمغفرة, and its Urdu ("بخشش سے
  نواز") is ours.
- AK6 has no merits note in English.
- **Blank:**
  - 50 (شكراً): the page prints the word without a number or an Urdu
    line ("سو مرتبہ کہے: شُکْرًا").
  - 61 (فاعطنا معه صبرا يقهره ويدمغه): "ایسا صبر عطا فرما جو خواہشوں
    پرغالب ہو اور ان کو دبائے" makes the patience overcome desires, where
    it overcomes the decree (71's "جو اس پر غالب رہے" has it right).
  - 75 (وكرامتك في الدنيا والآخرة): the page's "اور ہماری عزتوں میں" is
    كرامتنا, "our honour"; ours, and our English, has كرامتك, "Your
    honouring". 74 "ہماری بزرگیوں، نعمتوں" leaves نعمائك without a
    possessive.
  - 103 (والثبات على ما طوقتنا): "جو طاقت ہمیں دی ہے اسے قائم رکھ" reads
    طوقتنا as طاقة (keep the strength You gave us), for steadfastness in
    what You have laid on us.
- **Divided at the Arabic boundary, in order:** 4-7 (rows 19-20: "میری
  طرف سے یہ ہدیہ ہے" goes to 5 with هدية مني), 8-10, 12-13, 14-16, 22-23,
  27-29, 33-35, 36-37, 39-40 (the verb "رحم فرما" in 39 with ارحم), 41-42,
  56-57, 64-66 (rows 109-110), 69-70, 73-75, 76-78 (rows 118-119), 80-81,
  90-91, 92-93, 98-99, 101-102, 104-105, 108-109, 110-111, 113-114.
  Rebuilt from the row's own words: 18-19 "لہذا نماز،" / "رکوع اور سجدہ
  تیرے سوا کسی کے لیے نہیں کیا جا سکتا".
- **Fixes:** "اور" restored for و at the head of 12, 15, 22, 35, 56, 62,
  72, 85, 87, 91, 92, 98-102, 105, 107, 110; 33 "ہے" after "تیری پناہ
  بڑی" for the divided row; 82 and 89 "آل و
  محمدؐ" now "آل محمد (ص)"; 90 "بدل کر دے" now "بدل دے"; 91 بلندئ written
  بلندیِ; 9 drops علیؑ's and ابیطالبؑ's marks, as 10 writes the salawat out
  ("ابیطالب" written "ابی طالب").
- **Kept as printed but loose:** 18 لانه as "لہذا"; 27 توجهت as "تیری
  بارگاہ میں حاضر ہوں"; 28 اعتصمت as "تعلق جوڑا"; 31 ما اهمني وما لا
  يهمني as "سب چھوٹے بڑے کاموں" and اكفني as "مدد فرما"; 37 فرجهم as
  "ظہور"; 41-42 as "میں لوگوں سے دور اور تیرے قریب ہوا ہوں"; 43 and 48
  كريم as "مہربان"; 45 حقا حقا as "سچا"; 62 and 72 صاعدا في رضوانك as
  "وسیلہ ... کہ تیری خوشنودی حاصل کریں"; 73 adds "جو اضافے کا ذریعہ بن
  جائے" (as 63's ينمي); 77 drops مقتا; 83 في الممات as "موت کے بعد"; 84
  حسرات as "بدکرداریاں"; 106 لا تستدرجنا as "عذاب میں اضافہ نہ کر"; 112
  لا يخشع as "نہ ڈرنے والے".

Left for a human to check, in our text (not changed):
- 74-75 وَنَعْمَائِكَ / وَكَرَامَتِكَ (the Urdu Mafatih: نعمائنا وكرامتنا,
  "our", as in 65-66's parallel); 75 is blank until this is settled.

### Urdu for G83 (2026-12-04, night)

The verses and merits of the second (lesser-known) Ziyarat Ashura, whose
instructions already had Urdu, by the same workflow and conventions as the
Urdu batches above (`web_source.py duasco`, `deck_source.py align`, each
segment read against our Arabic, a row divided at the Arabic clause
boundary in order; ؐ/ؑ written (ص)/(ع), (س) for Lady Fatimah; "کیلئے"
written "کے لیے"). `web_source.py` found all 143 rows, numbered 1-143
without gaps (each number twice on the page, none skipped).

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| G83 | Ziyarat Ashura Ghair Maroofa | https://mafatih.duas.co/ziarat-ashoora-2 (زیارت عاشورا غیر معروف: rows 1-127, the ziyarat; rows 128-143, the prostration; its introduction for the merits) | all 163 verses; with the 5 lines already done, 168 of 168 segments; and the merits |

- Blank: none.
- Divided at the Arabic boundary, in order: 5-6, 7-8, 14-15, 16-17, 22-23
  (rows 15-16), 33-34 (rows 26-27: "ان (ظالموں) سے" goes to 33 with
  منهم), 37-38 (rows 30-31), 39-40 (rows 32-33), 46-47 (rows 39-40: the
  row's "بہترین اجر دے" goes to 47 with افضل), 49-50 (rows 42-43), 63-64,
  68-70 (rows 59-60), 73-74, 75-77 (rows 64-65), 79-81 (rows 67-68),
  83-84, 85-86, 88-89, 94-96 (rows 78-79), 97-98 (rows 80-81), 103-104
  (rows 86-87), 108-109, 111-112, 115-117 (rows 96-97), 135-136, 152-153
  (rows 130-131), 156-158 (rows 134-135), 159-160 (rows 136-137), 164-165,
  166-167. Joined: 163 (rows 140-141).
- Rebuilt from the rows' own words, where Urdu order put them across our
  boundary: 22-23 ("خدا کی رحمتیں اور اس کی برکتیں ہوں" / "اور سلام ہوں
  آپ پر اے ابا عبد اللہ حسین" now "... اور سلام ہوں آپ پر" / "اے ابا عبد
  اللہ حسین (ع)"); 55-56 ("اور مجھے قرار دے اپنے حضور باعزت اور مقربین
  میں سے دنیا اور آخرت میں" now "... باعزت دنیا اور آخرت میں" / "اور
  مقربین میں سے"); 159-160 ("جو حسن و حسین کے اصحاب کے ہمراہ وہم رکاب ہو"
  now "... جو حسین (ع) کے ہمراہ" / "اور حسین (ع) کے اصحاب کے ہمراہ و ہم
  رکاب ہو").
- Kept as printed but loose: 10 ثار الله as "قربان خدا" (as the famous
  Ziyarat Ashura's Urdu); 13 حلت as "اترتی ہیں"; 24 آبائك as "بزرگوں";
  30 تحيفكم as "بے گھر کرنے"; 32 عز وجل as "تعالیٰ"; 39 البر الرحيم as
  one "بڑا مہربان"; 43 عند الله as "جو اس نے آپ کے لیے خاص کیا ہے"; 47
  مصابا بمصيبة as "آپ کے کسی عزادار" (any mourner of yours, for anyone
  afflicted); 54 صلوات as "سلامتی"; 59 present-tense اتوسل واتوجه as
  past; 75 اوجب عليهم as "ضرور لعنت کر ان پر"; 78 adds "اپنی ہر لعنت کا
  راستہ" and has ذلك as "ان کے ظلم"; 91 اول ظالم as "ان پہلے ظالموں"
  (plural, where 87 has the singular "اس پہلے ظالم"); 98 سلبوا حريمه as
  "خیمے تاراج کرنے"; 108 لقهم as "ملاقات کر ان سے"; 117 تحية as "درود",
  with "بہت بہت" added; 131-145 احسن الله لك العزاء as "بہترین اجر دے"
  (reward, for consolation); 150 جميع ما ناب من خطب as "اس بڑی مصیبت";
  153 بخيرتك واوليائك as one "برگزیدہ دوستوں"; 157 المقام المشهود as
  "مقام معین"; 159 قدم صدق as "بہترین آمد"; 162 مهجهم as "گردنیں"; 165
  وعيدك as "سخت گیری".
- Fixes: a dropped "اور" for و restored at the head of 14, 27, 31, 36, 71
  (second clause), 73, 74, 78, 96, 106, 112, 113, 116, 137, 140, 144,
  151, 158, 164; 157 "پر" added ("مقام معین پر"); 57 a stray "کہ" dropped ("چاہتا ہوں کہ محمد ... کے صدقے"); 70
  "زیاد" now "اولاد زیاد" for آل زياد, as the row's own "اولاد یزید" for
  آل يزيد; 97 "پر" added ("لوٹنے والوں پر"); 136 پرودگار now پروردگار;
  154 فضلیت now فضیلت; 160 the row's "حسنؑ" (a typo; the Arabic is
  الحسين) now "حسین (ع)"; spacing in 10 ("پراے"), 29 ("پرستم"), 42
  ("دنیا وآخرت"), 46 ("عزا داری"), 69 ("ولعنتی"), 133 ("پرسلام"); 98
  "(امامؑ)" written "(امام)"; the ؐ/ؑ after آپ (130) and after اہل بیت
  (88) dropped; trailing commas dropped (28, 29, 166).
- Merits: the second paragraph is the page's introduction ("یہ زیارت
  عاشورا غیر معروف ہے ... جو اہم کاموں میں مشغول رہتے ہیں۔"), with its
  "زیارت مشہورہ" as our English's link to [Ziyarat Ashura](G4) and its
  last clause following our English (those whom a more important matter
  keeps from G4). The first is the page's "مزار قدیم میں اس کا جو طریقہ
  درج ہے"; our English's "without the explanatory introduction" is not on
  the page and is left out.

Left for a human to check, in our text (not changed):
- G83 21 reads فَاِنَّ لِلّٰهِ وَاِنَّ اِلَيْهِ رَاجِعُوْنَ (no alif after
  each نّ); the page, our English and 48/51 have فَاِنَّا ... وَاِنَّا.

### Urdu for G75 (2026-12-04, night)

The verses and merits of Imam al-Husayn's ziyarat on the Day of Arafah,
whose instructions already had Urdu, by the same workflow and conventions
as G83 above (ؐ/ؑ written (ص)/(ع), (س) for Lady Fatimah and Lady
Khadijah, one (ع) after a whole nasab as AL6; ولئ/وصئ/نبئ written
ولیِ/وصیِ/نبیِ; "کیلئے"/"لئے" written "کے لیے"/"لیے"). `web_source.py`
found all 154 rows, numbered 1-154 without gaps (none skipped).

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| G75 | Ziyarat of Imam Husayn (a.s.) on the Day of Arafah | https://mafatih.duas.co/ziarat-arafa (زیارت روز عرفہ: rows 1-87, the ziyarat; 88-99, the dua after the prayer; 100-128, Ali al-Akbar and the martyrs; 129-154, al-Abbas; its introduction for the merits) | 151 of the 152 verses; with the 13 lines already done, 164 of 165 segments; and the merits |

- Blank:
  - 3 (اللّٰهُ اَكْبَرُ, at the shrine's gate): the page prints it
    ("ﷲُ ٲَكْبَر۔") as an unnumbered line with no Urdu.
- Divided at the Arabic boundary, in order: 44-46 (rows 39-41), 49-52
  (rows 45-49), 53-55 (rows 50-51), 75-77 (rows 74-75), 83-85 (rows
  81-82), 92-93 (rows 88-89), 94-96 (rows 90-91), 100-102 (rows 95-96),
  103-106 (rows 97-99), 118-119, 122-123, 131-132 (rows 121-122), 134-136
  (rows 125-128), 142-144 (rows 131-132), 151-153 (rows 142-145), 155-157
  (rows 146-148), 159-163 (rows 150-154). Joined: 47 (rows 42-43), 61
  (57-58), 62 (59-60), 64 (62-63), 114 (106-107), 133 (123-124), 145
  (133-134), 146 (135-136), 150 (140-141). 79 and 80 are rows 77 and 78
  (`align` put both on row 78, the words being the same).
- Rebuilt from the rows' own words, where Urdu order put them across our
  boundary: 50-51 (the row's "میں آپ پر اور آپ کی رجعت پر ایمان رکھتا" /
  "اور یقین رکھتا ہوں احکام دین پر" now "... کہ میں آپ پر ایمان رکھتا
  ہوں" / "اور آپ کی رجعت پر، اور یقین رکھتا ہوں احکام دین پر", as our
  English pairs the return with belief); 76-77 ("اور آپ کے حبداروں کی
  دعاؤں کی قبولیت کے لیے آمین کہتے ہیں": "آمین کہتے ہیں", المؤمّنين, goes
  to 76); 92-93 ("تیرے لیے" goes to 93 with سجدت لك); 155-157 ("چل کے
  آیا ہوں", قصدت, opens 156); 162-163 (the row's "کسی کو لوٹایا" goes to
  163 after "ان کی طرف آنے والوں میں سے").
- Kept as printed but loose: 5 drops كثيرا; 9 adds "سبھی"; 27 بمشهدك as
  "روضہ"; 46 حتى اتاك اليقين as "حتیٰ کہ شہید ہو گئے"; 52 خواتيم عملي as
  "اپنے عمل کی جزا"; 58 قائد ... الى جنات النعيم as "... کے پیشوا ...
  نعمتوں والی جنت میں داخلے تک"; 60 امام التقى as "پرہیزگاروں کے امام";
  62 ثدي as "سرچشمہ"; 64 النفس as "یہ دل"; 70 رسول الله as "رسول عربی"
  and بك موتورا as "آپ کے خون کا بدلہ لینے کے دعویدار" (our English:
  "became cut off"); 77 شيعتك as "حبداروں"; 84 تهيأت as "گھوڑے تیار
  کیے"; 94 لان as "یہی وجہ ہے کہ"; 98 التحية as "دعا"; 120 المؤمنين as
  "مسلمانوں"; 122 منهم as "ان کے اس عمل پر"; 135 فافوز as "پہنچتا" and
  مع الشهداء والصالحين as "جو شہیدوں اور نیک لوگوں کا مقام ہے"; 146 the
  second امة as "اس"; 149 third person "وہ"; 152 آبائك as "اپنے بزرگوں";
  157 جزيل احسانك as "مہربانی".
- Fixes: a dropped "اور" for و restored at the head of 6, 29, 46, 47
  (second clause), 57, 58, 62 (second clause), 75, 134, 143, 155 (second clause);
  56 the row's opening "رحمتیں ہوں" (the end of row 50's salawat) dropped;
  58 a trailing "سلام" dropped (it would make الى جنات النعيم a greeting);
  50 "سولوں" now "رسولوں", and "ایمان رکھتا" given its "ہوں"; 78 "برکات
  ہو" now "برکات ہوں"; 143 "ہے" dropped before the row's "تھا" in 144;
  34 (ع) added after موسیٰ, as the page has for the other prophets; موسٰی
  written موسیٰ; spacing in 53 ("آپ پر ،آپ"), 57 ("پرہیز گاروں"), 114
  ("پرجس"), 119 ("لیےناقابل"), 140 ("اباالفضل"); the ؐ/ؑ after a plural
  (9 "رسولؐ", 73 "ائمہؑ") dropped; 14-21 and 102 one (ع) after the nasab.
- Merits: our English's ten paragraphs are the page's introduction, in its
  words, split as our English is. Left out, as our English has them not:
  the page's "لیکن یہاں ہم زائرین کا شوق بڑھانے کے لیے ..." after the first
  paragraph, and in Bashir's narration the reward of a visit on the day of
  Eid (a hundred hajj, umrah and campaigns).

Left for a human (or the owner) to check:
- G75 76 is vowelled الْمُؤْمِنِيْنَ (believers; transliteration
  "MOMENEENA"), while our English ("praying for the acceptance") and the
  page (الْمُؤَمِّنِیْنَ, "آمین کہتے ہیں") read al-mu'ammineen, those who
  say amen; the Urdu follows the English.
- G75 merits, paragraph 3: our English has Bashir ask "What shall I be
  awarded if I present myself at Mount 'Arafat on that day?"; the page has
  "مجھ کو وقوف عرفات کا ثواب کہاں مل سکتا ہے؟" (how can I get the reward
  of standing at Arafat?), which is the Urdu kept.

### Urdu for AG8 (2026-12-04, night)

The verses and merits of the six general ziyarats of Imam al-Husayn in
Karbala, whose labels and instructions already had Urdu, by the same
workflow and conventions as the batches above (`web_source.py duasco`,
`deck_source.py align` over the six pages' rows, each segment read
against our Arabic, a row divided at the Arabic clause boundary in order;
ؐ/ؑ written (ص)/(ع), (س) for Lady Fatimah, one mark after a whole name
("فاطمہ زہرا (س)", "عیسیٰ بن مریم (ع)"); "کیلئے"/"لئے" written "کے
لیے"/"لیے"; ئ izafat written یِ; موسٰی/عیسٰی written موسیٰ/عیسیٰ).
`web_source.py` found every row on the six pages (64, 18, 17, 7, 8 and
21), numbered without gaps.

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| AG8 | Ziyarat of Imam Husayn (a.s.) — Karbala (All 6 General Forms) | https://mafatih.duas.co/ziarat-imam-hussain-1 (rows 1-64, and its prose for the merits), https://mafatih.duas.co/ziarat-imam-hussain-2 (rows 1-18), https://mafatih.duas.co/ziarat-imam-hussain-3 (rows 1-8, 10-17; its introduction for the merits), https://mafatih.duas.co/ziarat-imam-hussain-4 (rows 1-7), https://mafatih.duas.co/ziarat-imam-hussain-5 (rows 1-8), https://mafatih.duas.co/ziarat-imam-hussain-6 (rows 1-21) | 157 of the 160 verses; with the 31 lines already done, 188 of 191 segments; and the merits |

- The pages' Arabic matches ours row for row, except: page 3's row 9
  (السلام عليك ايها الصديق الاكبر) is not in our text and is not used;
  our 137 has في سمائه وأرضه where page 3's row 17 has only في ارضه;
  page 1's row 54 prints انّا for our أنا (its Urdu "میں" is ours).
- The template's translation-memory suggestions (from G6, AG1 and
  others) were not used: AG8 follows its own pages, as AG14 and AG18 do.
  The third ziyarat's opening greetings (119-123) are the same Arabic as
  G6 1-5, and G6's reviewed Urdu (from the Ziyarat Warith page) is word
  for word the page's there; from 124 on (سيد رسل الله, وخير الوصيين)
  the Arabic differs from G6's.
- Blank:
  - 41 (من اراد الله بدأ بكم): "کہ خدا اپنا ارادہ آپ کے ذریعے ظاہر
    کرتا ہے", God shows His will through you, for "whoever seeks God
    begins with you". 42 takes "خدا" from the row before it so it reads
    on alone ("آپ کے ذریعے خدا جھوٹ کو آشکار کرتا ہے").
  - 137 (السلام عليك يا حجة الله في سمائه وأرضه): the page's row is
    only في ارضه, "اے خدا کی زمین پر اس کی حجت"; في سمائه is not
    rendered.
  - 183 (واشهد انك ومن قتل معك): "میں گواہی دیتا ہوں کہ جو افراد آپ کے
    ساتھ قتل ہوئے وہ شہید ہیں" leaves out انك, the Imam himself; 184
    takes the row's "وہ شہید ہیں" with شهداء and the next row ("وہ شہید
    ہیں، رب کے ہاں زندہ ہیں، رزق پاتے ہیں").
- Divided at the Arabic boundary, in order: 10-11, 24-25 (rows 16-17),
  30-32 (rows 22-23), 33-34 (rows 24-25), 35-37 (rows 26-27; "اور اس
  لیے آیا ہوں" goes to 36 with الوافد اليك), 39-40 (rows 29-30), 44-45,
  56-57 (rows 44-45), 59-60, 61-62, 65-66, 77-79, 85-87, 88-90, 109-110;
  in the third ziyarat 125-126, 127-128; in the fifth 152-153, 154-155,
  156-157; in the sixth 172-173, 175-176, 177-178, 179-180, 181-182.
- Rebuilt from the rows' own words, where Urdu order put them across our
  boundary: 24-25 ("اور ہمارے رب کی مخلوق سے جو کچھ جنت و جہنم میں
  حرکت کرتا ہے وہ رویا" / "وہ جو نظر آتا ہے یا نظر نہیں آتا"); 39-40
  ("اور وہ راستہ پانا چاہتا ہوں جس میں رکاوٹ نہ ہو" / "آپ کی قربت اور
  کفالت کے حصول میں، جس کا آپ نے مجھے حکم فرمایا"); 181-182 ("اور آپ
  نے اپنے رب کے راستے کی طرف دعوت دی" / "دانش مندی اور بہترین نصیحت کے
  ساتھ").
- 81-82: the page prints لعن الله من قتلك once and says to repeat it
  three times; its row's Urdu is used for all three, as 77-79 and 85-90
  divide the rows that print the repetition.
- Kept as printed but loose: 17 without "اے" (ثار الله as "جن کے خون
  کا بدلہ خدا لے گا"); 18 and 29 الموتور في السماوات والارض as "آپ کا
  خون آسمانوں اور زمین پر برسا"; 20 اظلة as "پردے"; 33 مضيت للذي كنت
  عليه as "آپ اس ذات کے مطیع رہے", مستشهدا as "گواہی لیتے رہے"; 35
  مولاك as "محب"; 36 في طاعتك as "آپ کی خدمت میں"; 40 التي امرت بها as
  "جس کا آپ نے مجھے حکم فرمایا" (our English: that you have been
  ordered to give); 43 يباعد in the past ("نجات دی"); 46 erasing and
  writing in reverse order; 50 ثمارها as "خزانے"; 56-57 تهبط/تصدر as
  "آتے ہیں"/"گھروں میں صادر ہوتے ہیں", and the page's تم; 71 بريء as
  "الگ"; 91 فليت as "اگر"; 104, 134 اتاك اليقين as "شہید ہو گئے"; 116
  adds "میرے"; 170-171 رضاه من رضا الرحمن as "خدا کی رضا سے راضی ہونے
  والے"; 174 الدليل على الله as "خدا کی طرف لے جانے والے"; 186 ادين الله
  بالبراءة as "میں خدا کے دین پر ہوں، اس سے بیزار ہوں".
- Fixes: a dropped "اور" for و restored at the head of 21, 27-30, 36,
  38, 43-55 (each وبكم line), 60-63, 69, 103, 134, 145, 146, 153, 154,
  156, 158, 169, 173, 177-179, 181, 185, 187, and before زکوٰۃ in 102
  and 132; 42 (بكم without و) takes "خدا" for الله, see 41 above;
  22 "اور" between the seven heavens and the seven earths; 28 "کہ"
  restored; 27 "خد" now "خدا"; 44 the row's doubled subject ("خدا نے آپ
  کے ذریعے اللہ نے") now "اور خدا نے آپ کے ذریعے افتتاح کیا"; 67 "پس"
  for و now "اور"; 76 "سلام ہو آپ اے" now "سلام ہو آپ پر اے"; 11 نبئ
  written نبیِ; 100 مرتضیؑ written "مرتضیٰ (ع)"; 88 the row's leading
  "کہ" dropped; 186 a comma between
  its two clauses. "رسولؐ خدا" is written "رسول خدا (ص)" (73, 99, 151,
  165), "اے فرزند رسولؐ خدا" "اے فرزند رسول خدا (ص)" (110).
- Merits: our English's six paragraphs. The first four are page 1's
  prose around rows 1-3 and after row 64: its "یونس بن ظبیان اور میرے
  درمیان گفتگو ہو رہی تھی" is "یونس بن ظبیان ہماری طرف سے گفتگو کر رہے
  تھے", Yunus as our spokesman (وكان المتكلم منا يونس); the two formulas
  are "پہلی دعا" and "دوسرا جملہ تین مرتبہ", as our English points to
  the segments; the second question is Husayn ibn Thuwayr's ("پھر میں
  نے عرض کی"), as our English has it, not the page's "اس نے کہا"; the
  third paragraph ends at the question, with "آپ نے مجھے یوں ہدایت
  فرمائی۔" for our "instructed me to do as follows"; the page's "مؤلف
  کہتے ہیں" is left out, and "بھی" added for "also reported". The last
  two are page 3's introduction, its "فضلیت" written "فضیلت", "یے" "ہے";
  "ایک ہزار فرشتے" is "چار ہزار فرشتے", our English's four thousand
  angels (Mafatih's Arabic, أربعة آلاف ملك). Our English's "having
  overlooked the chain of authority" is not on the page and is left out.

Left for a human to check: the merits' number of angels (the Urdu
Mafatih has one thousand, our English and the Arabic four); 33 and 18/29,
the page's renderings of مضيت للذي كنت عليه and الموتور; and in our
Arabic, 137's في سمائه (not in the Mafatih) and 147's مَنْ ذٰلِكَ (for مِنْ).

### Urdu for AG6 (2026-12-04, night)

The farewell to Imam al-Husayn, whose instructions and headings already
had Urdu, by the same workflow and conventions as AG8 above.
`web_source.py` found all 121 rows of the Karbala shrine's aamal page,
numbered without gaps; the farewell is its section 8, rows 108-121.

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| AG6 | Bidding Farewell (Wida) to Imam Husayn (a.s.) — Karbala | https://mafatih.duas.co/karbala-haram-amaal (rows 108-121, and section 8's opening line for the merits) | 16 of the 139 verses; with the 5 lines already done, 21 of 144 segments; and the merits |

- The page's Arabic matches our 1-16 row for row (ours is unhamzated:
  امض, اقم, اسال).
- Not on any page: 19-142, the farewells our text adds from Nibras
  al-Za'ir (Imam al-Sadiq's, Shaykh al-Mufid's and the prayers after
  them). The Urdu Mafatih has no Nibras al-Za'ir, and none of its 138
  ziyarat and aamal pages carries these farewells; a few lines recur
  elsewhere (استودعك الله واقرأ عليك السلام in the Kazimayn farewell,
  اجعل لي لسان صدق in the Kazimayn ziyarat), but piecemeal, so they are
  left blank, and the template's translation-memory suggestions for them
  (19, 30, 35, 42, 51, 56, 85-86, 100-121, ...) were not used.
- Divided at the Arabic boundary, in order: 7-8 (row 114), 13-14 (row
  119).
- Kept as printed but loose: 4 خالصة الله as "مقرب خاص"; 6 غريب الغرباء
  as "تنہاؤں سے تنہا"; 9 ملالة as "رنج"; 13 المقام بفنائك as "آستان پر
  حاضر ہونا".
- Fixes: 2 "اسے خدا کی حجت" (typo) now "اے خدا کی حجت".
- Merits: our English's one sentence is the page's opening of section 8
  ("سید بن طاؤس نے فرمایا: مستحب ہے ..."), with "امام حسین (ع)" and "حرم
  مبارک سے" from our English, and "اور یہ کلمات کہے۔" for the page's
  "اور کہے:".

### Review of the (2026-12-04, night) sections

The six sections above were read by two independent Urdu reviewers
(opus). Their fixes supersede the "kept as printed but loose" lists
there: G83 47, 49, 54, 91, 93, 94, 108-109, 150, 153, 157, 159-160 and
the merits' first paragraph; G75 3 (filled "خدا بزرگ تر ہے", on the
owner's review list), 5, 9, 24, 52, 58, 60, 70, 79, 84, 94, 98-99, 108,
109, 118, 120, 122, 125, 130, 135, 146, 149-152, 156-157 and merits
paragraphs 2, 5, 9; AG8 43, 50, 57, 71, 91 and the merits; AC3 8, 42,
62, 100, 102, 103, 118; AK6 18, 77, 84. AG6 unchanged. The blanks stand;
the reviewers' suggested wording for them is on the owner's review list
(`docs/ZIYARAT_GUIDE_REVIEW.md`, "Session 30").

### Urdu for AH5 (2026-12-05)

The verses of the Kazimayn ziyarats of Imam Muhammad al-Jawad, whose
labels and instructions already had Urdu, by the same workflow and
conventions as AG8 above (`web_source.py duasco`, `deck_source.py align`
over the pages' rows, each segment read against our Arabic and English, a
row divided at our Arabic clause boundary in order; ؐ/ؑ written (ص)/(ع),
(س) for Lady Fatimah, one mark after a whole name ("محمد بن علی (ع)",
"محمد و آل محمد (ص)"); "کیلئے" written "کے لیے"; ئ izafat written یِ
("ولیِ خدا"); موسٰی written موسیٰ). `web_source.py` found every row on the
six pages (25 of the Kazim page's 91 used; 21, 54, 15, 14 and 51),
numbered without gaps. AH5 has no merits note.

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| AH5 | Ziyarat of Imam Muhammad al-Jawad (a.s.) — Kazimayn | https://mafatih.duas.co/ziarat-imam-kazim (rows 1-25, the entrance and permission shared with Imam al-Kazim), https://mafatih.duas.co/ziarat-imam-taqi (rows 1-21), https://mafatih.duas.co/ziarat-imam-taqi-2 (rows 1-54), https://mafatih.duas.co/ziarat-imam-taqi-3 (rows 1-15), https://mafatih.duas.co/ziarat-imam-taqi-4 (rows 1-14), https://mafatih.duas.co/namaz-ziarat-imam9 (rows 1-51, "نماز زیارت امام محمد تقیؑ کے بعد کی دعا") | 233 of the 234 verses; with the 20 lines already done, 253 of 254 segments |

- Where the text is: 2-36 is the Kazim page's opening (the same Arabic as
  AH2 2-36), 40-71 the taqi page, 73-144 taqi-2 (its row 54 is the dua's
  first line and "تا آخر"), 146-166 taqi-3, 169-190 taqi-4 (Baqiyat
  al-Salihat's ziyarat), 194-252 the dua after the ziyarat prayer, found
  by searching all 697 pages of the sitemap; no other page carries it.
- The pages' Arabic matches ours row for row, except: the dua's row 26
  has no ثُمَّ (our 222); its row 27 prints تَهْدِیْ بِہَا قَلْبِیْ
  ("guide my heart") for our تُهَدِّئُ بِهَا قَلْبِي ("calm my heart",
  223); its row 38 has no أَعْطَيْتِنِيهِ (238); its row 22 prints
  غَیْرَكَ for our غَيْرُكَ (215); its row 31 فِیْمَا for our فِي مَا;
  taqi-3's row 2 prints الرَّضِیِّ for our ٱلرِّضِيِّ (148); taqi-4's
  row 3 يَنْبُوع for our يُنْبُوعِ (172).
- 38 (اَللَّهُ اكْبَرُ, said four times on entering): the Kazim page
  prints it in its prose with no Urdu; filled with "خدا بزرگ تر ہے", the
  page's own rendering of the same words in row 1 (2-3). AH2's 38 has
  "اللہ سب سے بڑا ہے".
- Blank:
  - 223 (بِرَحْمَةٍ مِنْ عِنْدِكَ تُهَدِّئُ بِهَا قَلْبِي): the page reads
    تَهْدِي, "اپنی خاص رحمت سے کہ تو اس سے میرے دل کو ہدایت دے", guiding
    the heart, for our calming it.
- Divided at the Arabic boundary, in order: 2-3 (Kazim row 1), 6-7, 8-9,
  10-11, 13-14, 18-19, 20-21 (row 12, صلى الله عليه وآله), 22-23; 47-48,
  49-50, 55-56, 57-58, 61-62, 64-65, 68-69 (taqi row 20, يا كريم); 73-74,
  75-76, 97-98, 103-104, 109-110, 111-112, 113-114, 115-117, 120-122,
  123-124, 126-127, 128-129, 136-137, 139-140 (rows 51-52, the row
  boundary falling before وإحسانا), 141-142; 147-148, 149-150, 151-152,
  159-160, 162-163, 164-165; 170-171, 172-173, 177-178, 179-181, 182-183,
  186-187, 188-189; 216-217, 218-219, 220-221, 222-223 (223 blank),
  225-226, 227-228, 231-232, 242-243.
- Rebuilt from the rows' own words, where Urdu order put them across our
  boundary: 57-58 ("آپ کے دوستوں سے دوستی رکھتا ہوں" / "آپ کے دشمنوں سے
  دشمنی رکھتا ہوں"); 149-150 ("اور تیری حجت ہیں ان سب پر جو زمین کے اوپر
  رہتے ہیں" / "اور جو زمین کے نیچے ہیں"); 220-221 ("اور رحم کر مجھ پر کہ
  میں لوگوں سے دور" / "اور تیرے قریب ہوں، اے داتا و سخی": the page puts
  "اے داتا و سخی", its يا كريم, at the head of the next row's Urdu);
  231-232 ("نیز ان باتوں میں" / "مجھے اپنی فرمانبرداری دے کہ جس سے تو
  مجھ پر راضی ہے": تستعملني is rendered in 232, كله not at all).
- Kept as printed but loose: 7 أكرم مأتي as "بہت اچھا مہمان نواز"; 16
  in Urdu order (the near ones first); 42, 161 نور الله في ظلمات الأرض as
  "کہ آپ ... خدا کا نور ہیں"; 54, 185 أتاك اليقين as "شہید ہو گئے"; 68
  فليحسن العفو as "درگذر ہی مناسب ہے"; 69 يا كريم as "اے بخشنے والے",
  221 as "اے داتا و سخی"; 83 سناء الله as "خدا سے روشن شدہ"; 93
  المنزه عن المعضلات as "منزہ ہیں اس سے کہ مشکل مسئلہ حل نہ کر پائیں";
  99 جنب الله as "خدا کے طرفدار"; 117 قائد البركة as "بابرکت رہنما"; 119
  واحد الأوصياء as "اوصیاء میں صاحب مرتبہ"; 133 "پس" for و; 134 استوفى
  as "حاصل کیا"; 135 أضعاف as "دگنی"; 136-137 طاعته/خدمته as
  "بندگی"/"محنت"; 139-140 موالاته as "محبت", فضلا as "بزرگی", رضوانا as
  "ہم سے خوشنود ہو جا"; 144 "پالنے والا ... پالا ہوا" where 194 has
  "پروردگار ... پروردہ" (the two pages' renderings of the same line);
  169 الأقصد as "قریب ترین"; 172 the row's "سلام ہو جو" (the greeting
  repeated); 177 مولاي as "اے آقا" (vocative, no "میرے"); 188 يا ليتني as
  "ہائے افسوس کہ"; 198 المرزوق as "لینے والا"; 211 الباعث/المبعوث as
  "بھیجنے والا"/"بھیجا ہوا"; 212 الغني as "مالک اموال"; 228 تحط as
  "ہلکا کر دے"; 229 تغفر as "پردہ پوشی کر دے"; 238 "اس نیک روی" with no
  ابدا, and 239-240 with no ابدا; 249 "بلکہ" for و; 250 خذ رضا نفسك من
  نفسي as "میرے نفس کو اپنی رضا کا تابع بنا". In the epithet lists
  (110-123, 147-148, 151-153, 159, 172-176) the rows' commas stand for
  و, as our English has them; a dropped "اور" is restored only at the
  head of a clause.
- Fixes: a dropped "اور" for و restored at the head of 3 (before the
  second تکبیر), 14, 19, 49, 51, 52, 99, 100, 102, 106, 126-129, 131,
  142, 170, 182, 184, 190, 195-199, 202, 204, 205, 207-209 (the وأنت
  lines the page left without it), 218, 219, 224-229, 233, 235, 236,
  238, 240, 242, 250; 8 "پس" for وقد now "اور"; 222
  "پھر" for our ثُمَّ, which the page lacks; 242 "نہ اس سے کم اور زیادہ"
  now "اور نہ اس سے کم اور نہ زیادہ"; 31 "اے" restored before ابو محمد
  (يا, as AH2 has it); 34 "اے ابو الحسن" restored (the row leaves out يا
  ابا الحسن); 44 "پاکیزہ" (not in آبائك) dropped; 58 "دشمن" now "دشمنوں"
  (أعدائك); 51 "قران" written "قرآن"; 27 "عبدا للہ" written "عبد اللہ",
  104 "ہلا کت" "ہلاکت", 153 "لگا تار" "لگاتار", 240 "مو قع" "موقع", 234
  "بدلے" "بدلہ", 176 "الہی" "الٰہی", 77/89 "وپاکیزہ"/"ہوکہ" spaced; "ولئ
  خدا" written "ولیِ خدا" (40, 78, 155, 179); 27 "محمدؐ بن عبد اللہ"
  written "محمد بن عبد اللہ (ص)", 31-33, 36, 74, 109, 146, 178 one (ع)
  after the whole name, 216 "محمد و آل محمد (ص)".
- Merits: AH5 has none.

Left for a human to check: 223, our تُهَدِّئُ against the Urdu Mafatih's
تَهْدِي; in our Arabic, 238's أَعْطَيْتِنِيهِ (kasra on the ت, for
أَعْطَيْتَنِيهِ), 215's غَيْرُكَ (the page غَيْرَكَ), 148's ٱلرِّضِيِّ (the
page الرَّضِيِّ), 187's شَهَِيداً (two vowels on the ه); 211's
"بھیجنے والا", the page's rendering of الباعث.

### Urdu for AG5 (2026-12-05)

The verses and merits of the prayers, dua and salawat after the ziyarat
of Imam al-Husayn in Karbala, whose labels and instructions already had
Urdu, by the same workflow and conventions as AG8 above (`web_source.py
duasco`, `deck_source.py align` over the two pages' rows, each segment
read against our Arabic, a row divided at the Arabic clause boundary in
order; ؐ/ؑ written (ص)/(ع), (س) for Lady Fatimah, one mark after a whole
name; ؒ dropped; "کیلئے"/"لئے" written "کے لیے"/"لیے"). `web_source.py`
found every row on both pages (121 and 39), numbered without gaps.

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| AG5 | Post-Ziyarat Prayers, Dua & Salawat — Karbala | https://mafatih.duas.co/karbala-haram-amaal (rows 1-105, and its items 1-7 for the merits; also the source of AG6), https://mafatih.duas.co/ziarat-imam-hussain-adaab (rows 27-39, and its item 11 for the merits) | 146 of the 176 verses; with the 25 lines (24 already done, 107 new), 171 of 201 segments; and the merits |

- Tab by tab: the tasbih (4-18) is the adaab page's rows 27-39; the
  salawat (22-106) rows 24-93; Allahumma Qad Tara Makani (111-142) rows
  1-23; the dua of the oppressed (145-158) rows 94-101; the short dua
  (162-166) rows 102-105. The pages' Arabic matches ours row for row.
- Not done: tab 7, the istikhara (197, 200), left out of this batch as
  asked although the Karbala page has both lines (rows 106-107: "اور حمد
  ہے خدا کیلئے، خدا کے سوا کوئی معبود نہیں اور خدا پاک و پاکیزہ ہے۔" and
  "خدا سے بہتری کا طالب ہوں اس کی رحمت سے وہ بہتری جس میں آسائش ہو۔");
  tab 6, the longer dua at the head side (169-192, and 194 the
  tasbihat said forty times), from Bihar al-Anwar 98:324: no page of the
  Urdu Mafatih has it (searched all 697 pages in the sitemap, folded for
  diacritics, for كنه عظمته, خلافا لاعدائه, تصديقي رسولك, الاول بغير
  اول), so it is blank and the template's translation-memory suggestions
  for it (169, 170, 189, 191, 194) were not used. In this branch the
  tab's qunoot still ends at وإيماني به.
- The template's other translation-memory suggestions (22, 27, 29, 40,
  104, 121, 127, 142, 153, 162) were not used: AG5 follows its own
  pages, as AG8 does.
- Blank:
  - 119 (وقد اتيتك متقربا به اليك والى رسولك): "تیرا اور تیرے رسولؐ کا
    قرب چاہتا ہوں" leaves out اتيتك (I have come to You) and به (by
    him).
  - 146 (واكرم بهدايتك): "اور اس روضہ سے شرف ملا", honoured by this
    shrine, for "by Your guidance"; 145 takes the row's first clause.
  - 157 (مظلوم استعدى على ظالمه): rows 100-101 read the Imam as the
    wronged one ("میرا مولا و امامؑ ہے جس پر ظلم ہوا" / "میں ان پر ظلم
    کرنے والے کی شکایت کرتا ہوں"), where our text (and English) has the
    pilgrim, wronged, asking help against his own oppressor. 156 is
    "اے میرے مولا و امام" from row 100's words; 158 row 101's "مدد
    فرما، مدد فرما".
- Divided at the Arabic boundary, in order: 39-40, 41-42, 64-65 (row
  62), 79-80, 82-83, 84-85, 89-90, 103-104, 111-112, 117-118, 122-123,
  125-126, 127-128, 147-148, 149-150, 151-152, 163-164 (row 103, with
  row 102's "میں گواہ ہوں کہ").
- Rebuilt from the rows' own words, where Urdu order put them across our
  boundary: 17-18 ("پاک ہے وہ جو پتھر پر چلتی چیونٹی کا نقش پا دیکھتا
  ہے" / "اور ہوا میں اڑتے پرندے کو۔"); 27-28 ("وہ بہترین رحمت جو تو نے
  کسی پر کی ہو" / "نبیوں اور رسولوں کی اولاد میں سے", with "کسی" for
  احد and "میں سے" for من, which the row leaves out); 43-45 (row 42's
  سرا وعلانية goes to 44 with يدعو العباد: "انہوں نے تیرے بارے میں عذر
  نہ مانا" / "نہاں و عیاں طور پر لوگوں کو تیری طرف بلاتے رہے" / "اور
  تیری طرف ان کی رہنمائی کرتے رہے"); 70-72 (rows 67-68); 73-75 (rows
  69-70: "اور ان کو بلندی، بڑائی" / "اور ہمیشہ رہنے والی پائیدار بزرگی
  دے"); 77-78 (rows 72-73); 92-96 (rows 83-85: "ایسا وسیلہ" stays in
  92, "خدا کے نزدیک سوائے آپ کے اے اہل بیت (ع)" is 96); 101-102 ("اے
  معبود! میرے سردار اور مولا کو پہنچا" / "بہت بہت درود و سلام");
  113-114 ("اور میرا مقام دیکھ رہا ہے، میری زاری کو بھی" / "اور میری
  پناہ طلبی کو جو ... کرتا ہوں"); 131-133 (rows 16-17: "جن سے تو نے
  مصیبتیں اور بیماریاں دور کیں" / "اور آزمائشیں اور تکلیفیں");
  134-135; 138-139 ("اور مجھے بھی اپنی طرف سے عطا فرما" / "وہ بہتری
  جس کی امید کرتا ہوں اپنے لیے،"); 141-142.
- Kept as printed but loose: 4 لا تنفد in the past ("ختم نہیں ہوئے");
  9 مدته as "زندگی کا سلسلہ"; 18 وقع الطير as "اڑتے پرندے"; 24 قتيل
  العبرات واسير الكربات as "جن پر لوگ روتے ہیں کہ ان پر بڑی سختیاں
  ہوئیں"; 25 without نامية; 46 بين يديك as "تیرے لیے"; 47 بالصواب as
  "اچھی طرح"; 48 بالكتاب as "قرآن کے ساتھ ساتھ"; 51 مفقودا as "جان سے
  گزر کر"; 63 adds "حسین (ع)"; 75 الجزيلة as "ہمیشہ رہنے والی پائیدار";
  86 "نظر انداز نہ کریں" and 87's "یعنی"; 94 ولا اوجب without "زیادہ";
  98 جنة عدن as "جنت کے باغوں"; 105 كلما ذكر السلام as "جب ان کا ذکر
  ہو"; 129 عرفني الاجابة as "قبول فرما"; 134-137 عافية as "امن"،
  "آسان"، "آسائش"، "اچھی طرح", and the future tense; 141 "ان نعمتوں
  میں اضافہ کر" for the betterment of all that You have bestowed; 150
  يبهتني بدعواه as "ناروا باتوں سے مجھے مبہوت کر دیا"; 154 أعدني as
  "غلبہ دے".
- Fixes: a dropped "اور" for و restored at the head of 32, 33, 35, 40,
  41, 46, 48, 51, 61, 65, 66, 68, 69, 70, 73, 85, 90, 94, 112, 113, 115,
  117, 123, 125-129, 131, 140, 148, 150, 151, 165, and before ومضى in 56
  ("، اور وہ"); 42 the row's "وہ" now "اور"; 122 "پس" and 136 "پھر" for
  و now "اور"; 58 (وابن من زكى وعبد) "زکوٰۃ دینے والے کا بیٹا ہوں، آپ عبادت
  میں مشغول تھے", which reads عبد as the Imam at worship, now "اور زکوٰۃ
  دینے والے اور عبادت گزار کا بیٹا ہوں" (on the owner's review list);
  59 the row's leading "کہ" dropped; 77 "میرے" for سيدي; 115 the row's
  doubled "جانتا ہے" now "اور تو اے میرے سردار میری حاجات کو جانتا ہے";
  16 "وقارکی" spaced; 33 "وجانشین" spaced; 37 بتولؑ written "بتول (س)";
  96 "اہلبیتؑ" written "اہل بیت (ع)".
- 107, the instruction not to neglect the short salawat (E131), had no
  Urdu: it is the page's sentence after row 93 ("... حرم مبارک میں اس کا
  پڑھنا بھی ترک نہ کرے"), with the link to E131 under its Urdu title.
- Merits: our English's nineteen paragraphs. The two-unit prayer is page
  item 5's last sentence; the tasbih is the adaab page's item 11 (to "بہت
  عظیم اجر ہو گا"; our English's epithets for the Imam, "the most
  immaculate of all the immaculate ones..., the most munificent", are
  not on the page and are left out), with links to A40 and A59 as our
  English has; the salawat is item 2 ("مصباح الزائرین" written "مصباح
  الزائر", the book's name); Allahumma Qad Tara Makani is item 1's first
  paragraph without its opening "جاننا چاہیے کہ ... سب سے بہتر عمل دعا
  مانگنا ہے کہ" (not in our English), "امام حسین (ع)" moved to the dome
  and "آپ" to the grant; the oppressed is item 3, "اس کیلئے ضروری ہے"
  written "اسے چاہیے" (our English: is advised) and "شیخ الطائفہ" "شیخ
  طوسی", its last sentence (a repetition) left out; the short dua is
  item 4 and its closing line, with "ان شاء اللہ" from our English; the
  longer dua's source line is ours; the istikhara is item 6, with row
  106's Urdu for the praise; the weeping is item 7, divided into our
  English's paragraphs, "ابوا القاسم" written "ابو القاسم", "۵۱ شعبان"
  (digits reversed) "پندرہ شعبان", the closing gloss in ﴿ ﴾ left out,
  and "میرے ماں باپ آپ پر قربان ہوں حضرت امام حسینؑ پر" without the
  doubled "آپ پر". The page's "ہمارے دشمنوں پر لعن طعن کرتے ہیں، ان کے
  فعل کو برا سمجھتے ہیں اور اس پر انہیں ڈراتے دھمکاتے ہیں" has the
  mourners cursing our enemies, where the Arabic (وجعل عدونا من يطعن
  عليهم من قرابتنا أو غيرهم) and our English have the mourners' critics
  as the enemies: rebuilt from the page's words as "اور ایسے لوگ بھی
  پیدا کیے جو ان پر لعن طعن کرتے ہیں، ان کے فعل کو برا سمجھتے ہیں اور
  اس پر انہیں ڈراتے دھمکاتے ہیں؛ یہ ہمارے دشمن ہیں، خواہ ہمارے رشتہ دار
  ہوں یا کوئی اور۔" (on the owner's review list).

Left for a human to check: 58 and the merits' enemies sentence (rebuilt
from the page's words), 141 and 150 (kept loose), the blanks 119, 146,
157; and whether to fill tab 7 from rows 106-107.

### Urdu for E12 (2026-12-05)

The verses and merits of Imam al-Reza's dua for Imam al-Mahdi
(اللهم ادفع عن وليك), recited in the Sardab at Samarra, whose
instruction line already had Urdu, by the same workflow and conventions
as AG8 above (`web_source.py duasco`, `deck_source.py align`, each
segment read against our Arabic and English, a row divided at the Arabic
clause boundary in order; ؐ/ؑ written (ص)/(ع), one mark after a whole
name; "کیلئے" written "کے لیے"). `web_source.py` found all 119 rows of
the page, numbered without gaps. The Urdu Mafatih prints the dua once,
on its own page under the Imam of the Age's ziyarats; the Samarra and
Sardab pages (`samara-basement-adaab`, `ziaraat-hujjat`,
`ziarat-hujjat-2`, `-3`) do not carry it.

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| E12 | Dua of Imam al-Mahdi (a.t.f.s.) اَللّٰهُمَّ ادْفَعْ عَنْ وَلِيِّكَ... | https://mafatih.duas.co/dua-hujjat-imam-reza (rows 1-119, and its two opening paragraphs for the merits) | 103 of the 106 verses; with the line already done, 104 of 107 segments; and the merits |

- The page's Arabic matches ours row for row, except: our 15 has
  وَاٰبَاۤئَهٗ اَئِمَّتَكَ where the page has وَاٰبَائَہٗ وَٲَئِمَّتَكَ;
  33 عَمَدَهٗ (page عُمُدَھٗ); 68 تُجْرِيَ حُكْمُهٗ (page حُكْمَہٗ, the
  object); 69 عَلٰي كُلِّ بَاطِلٍ (page كُلَّ بَاطِلٍ); 99 عِلْمَكَ (page
  عِلْمِكَ). The Urdu reads the same either way.
- Blank:
  - 40 (حتى لا تدع منهم ديارا ولا تبقي لهم آثارا): "یہاں تک کہ باقی
    نہ رہے ان کا کوئی شہر اور کوئی بستی باقی نہ رہے" reads ديارا
    (anyone, a single inhabitant) as دیار, homes, and آثارا as "بستی";
    our English: not leave a single one of them, nor a single trace.
  - 91-92 (اللهم صل على ولاة عهده والأئمة من بعده): "اے معبود رحمت
    فرما اپنے پیغمبرؐ کے والیانِ امر پر / جو ان کے بعد امامؑ ہوئے" makes
    عهده the Prophet's; the Arabic and our English ("his
    representatives ... the leaders after him") keep the Imam of the Age
    of the whole dua. 92 is the relative clause of 91 and is left with it.
- Divided at the Arabic boundary, in order: 1-2 (rows 1-2), 3-4 (row
  3), 6-7 (rows 5-6), 14-15 (rows 13-14), 28-29 (rows 29-31), 34-36
  (rows 37-39), 45-47 (rows 50-52), 51-53 (rows 56-58), 56-58 (rows
  63-66), 76-78 (rows 88-91), 79-80 (rows 92-93), 89-90 (rows 102-103),
  96-97 (rows 110-111), 105-106 (row 119).
- Rebuilt from the rows' own words, where Urdu order put them across our
  boundary: 3-4 ("اور وہ تیری زبان ہیں جو تیری طرف سے بولتی ہے" / "اور
  علم و حکمت کا درس دیتی ہے"; "بولتی ہے" added for المعبر عنك); 46-47
  (row 52's "ان کے ذریعے" goes to 46 with به, row 51's "ان کے ہاتھوں" to
  47 with وعلى يديه); 51-52 (row 56's "سلجھ جائیں" given to both
  معاقد الحق and مجهول العدل); 75-76 (rows 87-88 swapped: row 87's "جو
  ان کے ہمراہ ڈٹی رہے" is الصابرين معه, row 88's "ان کے حکم پر مطمئن
  رہے" is القوامين بأمره); 77-78 ("یہاں تک کہ قیامت کے روز تو ہمیں
  اٹھائے" / "ان کے مددگاروں، ان کے ساتھیوں اور ان کی حکومت کے
  طرفداروں میں"); 79-80 ("کہ اس میں نہ ہمیں کوئی شک ہو" / "اور نہ شبہ،
  اور نہ نمائش و شہرت کی خواہش ہو"); 89-90 ("تو یہ تجھ پر آسان ہے" /
  "لیکن ہمارے لیے گراں ہے").
- Kept as printed but loose: 7 "پارسا" (not in the Arabic) beside
  العابد عندك; 15 آباءه as "ان کے دیگر بزرگوں"; 16 "اپنی وہ امانت"
  (make him Your deposit, for place him in it); 17 لا يخفر as "ختم نہیں
  ہوتی"; 18 منعك وعزك as "نگاہ و نگہبانی"; 21 العزيز as "محیط"; 27
  اشعب به الصدع as "تکلیف دور فرما"; 31 خاذليه as "باغیوں"; 41 طهر
  منهم بلادك as "ان کا نشان مٹا دے"; 42 اشف as "بچا لے"; 44 دارس
  ("obliterated") not rendered, احي as "ظاہر فرما"; 58 حوبا as "دین کی
  مخالفت"; 59 put positively ("تیرے ہر حکم پر عمل پیرا رہے"); 70 على
  يديه as "ان کی معیت میں"; 75 القوامين as "مطمئن"; 82 لا نطلب به الا
  وجهك as "صرف تیری ذات کے مطیع ہوں"; 83 "ایسے میں" for وحتى; 87
  تعز به نصر وليك as "تیرے ولی کی نصرت کر کے عزت پائیں" (the subject
  moves from God to us); 94 أعز نصرهم as "ان کے مددگاروں کو قوت دے"; 98
  معادن as "حفاظت کرنے والے".
- Fixes: a dropped "اور" for و restored at the head of 3, 5, 6, 10-12,
  17, 19-22, 24, 25, 28-37, 42-44, 49, 50, 54, 59, 60, 66, 71, 73, 74,
  93, 96, 99-103, 105, and inside 11, 24, 28-29, 65; 7 "مجاہد" restored for المجاهد; 22
  "اپنے" for بجندك; 23 the verb for قوه ("ان کو قوت دے", row 23's words)
  restored; 24 "اس کا دوست" now "ان کا دوست", as the row's "ان کا
  دشمن"; 37 and 64 "تمام" for جميع; 54 "تو نے اپنے گناہوں سے پاک قرار
  دیا" now "تو نے انہیں گناہوں سے"; 60 "فریضہ میں" now "فریضے میں";
  96 "ان کے ساتھ بنا" now "ان کے ساتھی بنا" (أعوانا); 85 "تو ہمیں" now
  "اور ہمیں"; commas in 33, 39, 47, 67; the rows' closing "۔" dropped.
  "رسولؐ" is written "رسول (ص)" (14), "نبیؐ" "نبی (ص)" (104), "امامؑ"
  "امام (ع)" (15), "ولیؑ" "ولی (ع)" (42), "پیغمبروںؑ" "پیغمبروں (ع)"
  (44), "امام مہدیؑ"/"مہدیؑ" "امام مہدی (ع)"/"مہدی (ع)" (52, 105).
- Merits: our English's four paragraphs, from the page's two opening
  paragraphs. The first two are its Sayyid Ibn Tawus paragraph, divided
  where our English is: "واپس ہونا چاہیے" (typo) is "واپس ہونا چاہے",
  "امام مہدی (عج) کے" added from our English, "(درج ذیل) دعا" is "یہ
  دعا", and "اس دعا کو آخر تک نقل کرنے کے بعد فرمایا کہ اب" is "اس دعا
  کے بعد"; our "leave with happiness, Allah willing" is not on the page
  and is left out. The last two are its second paragraph: "مؤلف کہتے
  ہیں" left out, "شیخؒ" written "شیخ طوسی" and "مصباح" "مصباح
  المتہجد", as our English names them, "﴿عج﴾" written "(عج)".  Our
  English's "his companions and adherents" and "Besides, it is strongly
  recommended to say it after the ziyarah of Imam al-Mahdi" are not on
  the page and are left out.

Left for a human to check: the blanks 40 and 91-92 (whose successors,
ولاة عهده); 87, where the page makes us the ones honoured; and in our
Arabic, 68's حُكْمُهٗ and 99's عِلْمَكَ (the page's حُكْمَهٗ and
عِلْمِكَ look right) and 15's missing و before اَئِمَّتَكَ.

### Urdu for AL7 (2026-12-05)

The dua after the ziyarat of the two Imams at Samarra (يا ذا القدرة
الجامعة), the prayer to repeat after it (يا عدتي عند العدد) and the
farewell, whose headings and instructions already had Urdu, by the same
workflow and conventions as AG8 above. The farewell is the Urdu
Mafatih's Samarra farewell page; the dua is not on it, nor on the joint
ziyarat page (`ziarat-imams-samara`), but closes Ibn Tawus's ziyarat of
Imam Ali al-Naqi, as the Mafatih has it. `web_source.py` found all 144
rows of the Imam al-Naqi page and all 10 of the farewell page, numbered
without gaps.

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| AL7 | Dua after the Ziyarat and Farewell (Wida) — Samarra | https://mafatih.duas.co/ziarat-imam-naqi (rows 101-144, and the line after row 144 for the merits), https://mafatih.duas.co/ziarat-samara-wida (rows 1-10) | 79 of the 80 verses; with the 6 lines already done, 85 of 86 segments; and the merits |

- The pages' Arabic matches ours row for row (ours is unhamzated: اعطني,
  اسالك, احد; ours has شَعْثِي for the page's شَعَثِیْ and تُزِلَّ for
  تُزِلْ).
- Blank:
  - 16 (ولا تخيب طمعي): "مجھے بری خواہش سے بچا", keep me from evil
    desire, for do not disappoint my hope.
- Divided at the Arabic boundary, in order: 2-3, 4-5, 6-7 (rows
  101-103), 9-10, 11-12 (rows 105-106), 16-17 (row 110), 18-20 (rows
  111-112), 21-24 (rows 113-115), 26-27 (row 117), 32-33, 34-35 (rows
  122-123), 36-40 (rows 124-125), 41-42 (row 126), 48-49, 50-51, 52-53,
  54-55 (rows 132-135), 56-57 (row 136's "اے پروردگار" goes to 57 with
  يا رب), 57-58, 59-60 (rows 137-138), 64-65, 66-67 (rows 140-141);
  in the farewell 74-75 (row 2), 79-80 (row 6), 82-83 (row 8).
- Rebuilt from the rows' own words, where Urdu order put them across our
  boundary: 21-23 (row 113's "پاک و صاف رکھ" divided as "پاک رکھ" for
  زكني and "صاف رکھ" for طهرني; row 114's "مجھے پسندیدہ بنا" with
  صفني); 57-58 ("اے پروردگار، سختیوں کے حملے میں میری مدد کر" / "اور
  زمانے کی مصیبتوں میں"); 79-80 ("اے معبود آخری زیارت قرار نہ دے" / "ان
  دونوں کے لیے میری اس زیارت کو", the row's words in two halves, in the
  page's inverted order).
- Kept as printed but loose: 10 اجمع شملي as "مجھے سکون بخش"; 19
  توحشني as "خوفزدہ نہ کر"; 22 صفني as "پسندیدہ بنا"; 23 استخلصني as
  "نجات عطا فرما"; 31 وجهك as "ذات"; 46 الناجين به as "پیروکاروں"; 52
  ما اهمني as "جس کا ڈر ہے"; 57 اكفني شر الشرور as "سختیوں کے حملے میں
  میری مدد کر"; 63 "اے ذخیروں کے شمار میں میرے ذخیرہ"; 67 يا قل هو
  الله احد as "اے وہ جو خدائے یگانہ ہے"; 73 وليي (dual) as "اولیائے
  خدا".
- Fixes: a dropped "اور" for و restored at the head of 3-6, 10, 11, 14,
  15, 17-28, 31, 32, 34, 36-40, 45 (and inside it), 46, 48, 50, 51, 59,
  64, 65, 67, 81, 82; 29 "جو
  تجھ سے مانگا ہے" (the negation dropped) now "جو تجھ سے نہیں مانگا";
  41 the page's "و قائم" (not in the Arabic) left out; 44 "ان کے" for
  قائمهم; 69 "اپنی" for خلقك; 77 "آپؑ" now "آپ"; the rows' closing "۔"
  dropped. "محمدؐ و آلؑ محمدؐ" is written "محمد (ص) و آل محمد (ص)" (8),
  as the other zikrs have it; "آلؑ" "آل (ع)" (33); "رسولؐ کے اہل بیتؑ"
  "رسول (ص) کے اہل بیت (ع)" (34); "علیؑ" and the other Imams' names
  each with "(ع)" (35-40), "موسٰیؑ" "موسیٰ (ع)" (38); "﴿عج﴾" "(عج)"
  (41); "حجتؑ قائم" "حجت قائم (ع)" (84).
- Merits: our English's one sentence is the page's line after row 144
  ("روایت ہے کہ حضرتؑ نے فرمایا ..."), with "امام علی نقی (ع)" for
  "حضرتؑ", from our English, and "جو اوپر ذکر ہوئی ہے" left out.

Left for a human to check: the blank 16, and 29's restored negation.

### Review of the (2026-12-05) sections

The four sections above were read by two independent Urdu reviewers
(opus). Their fixes supersede the "kept as printed but loose" lists
there: AH5 135, 172, 177, 188, 231; E12 7, 31, 44, 75, 82, 83, 87; AG5
4, 25, 47, 48, 75, 87, 94, 95, 98, 99, 105, 106, 134-137, 141, 150 and
merits paragraph 3; AL7 46, 52, 57, 58. The blanks stand; the reviewers'
suggested wording for them is on the owner's review list
(`docs/ZIYARAT_GUIDE_REVIEW.md`, "Session 31").

### Urdu for E3 (2026-12-05, night)

Dua Aliyat al-Madhamin, the dua after the ziyarat of any of the Imams,
which had no Urdu at all, by the same workflow and conventions as AH5
above (`web_source.py duasco`, `deck_source.py align`, each segment read
against our Arabic and English, a row divided at the Arabic clause
boundary in order; ؐ/ؑ written (ص)/(ع), one mark after a whole name;
"کیلئے" written "کے لیے"; ئ izafat written یِ). `web_source.py` found all
124 rows of the page (124 Arabic and 124 Urdu boxes), numbered without
gaps. The page is `dua-after-ziarat-imams-2` ("زیارت ائمہؑ کے بعد دعا");
`dua-after-ziarat-imams` is a different, shorter dua. AE19 390-419 (Tuhfat
al-Za'ir's copy of the dua's opening) already has rows 1-24 of the same
page; E3's choices for those rows follow AE19's, as reviewed.

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| E3 | Dua Aliyat al-Madhamin - Dua to be Recited after the Ziyarat of Every Masoom (a.s.) | https://mafatih.duas.co/dua-after-ziarat-imams-2 (rows 1-122, and its opening paragraph for the merits and line 0) | 68 of the 69 verses; with the 2 lines (none done before), 70 of 71 segments; and the merits |

- Where the text is: the whole dua, 1-62 rows 1-115, 64-70 rows 116-124;
  the page has no prose but its opening paragraph.
- The pages' Arabic matches ours row for row (orthography aside: the
  page's لَاجِیًا for our لَاجِئًا, 3; وَتُحْیِیَنِ for وَتُحْیِیَنِیْ, 11;
  وَلَا تَنْزِعْ for our وَلَا تَنْزِعَ, 26; وَٲَقْرِبَائِیْ for our
  وَاَقْرَبَاۤئِیْ, 55; a stray fatha before row 83's فَاِنَّ, and row 89's
  "وَافْعَلْبِیْ" run together). Ours has a stray "،" after الزَّكَاةِ (17).
- Lines: 0 is the page's opening paragraph ("اسے ہر امامؑ کی زیارت کے بعد
  پڑھا جا سکتا ہے") as "ہر امام (ع) کی زیارت کے بعد پڑھیں:"; 63 (name the
  Imam) is ours, "یہاں اس امام (ع) کا نام لیں جن کی زیارت کر رہے ہیں۔":
  the page prints row 115's "اے فلاں بن فلاں" with no note.
- Blank:
  - 70 (وَاجْعَلْ ذٰلِكَ كُلَّهٗ لِیْ وَلَا تَجْعَلْهُ عَلَیَّ بِرَحْمَتِكَ
    یَاۤ اَرْحَمَ الرَّاحِمِیْنَ): row 123's "اور یہ سب اوصاف مجھ کو عنایت
    کر اور مجھ پر تکلیف نہ آنے دے" reads ولا تجعله علي as "let no
    hardship come upon me", for "do not make it count against me" (our
    English: "decide all these to be for my good, but do not make them
    stand against me"). Row 124 (بِرَحْمَتِكَ...) is left with it.
- Divided at the Arabic boundary, in order: 38-39 (rows 75-78; row 77,
  وَبِاسْمِكَ الْاَعْظَمِ الْاَعْظَمِ لَمَّا قَضَیْتَہَا كُلَّہَا, divided
  after "جو بڑے سے بڑا ہے"); 53-54 (rows 100-103; row 101, واغفر لي
  ولوالدي ولإخواني وأخواتي, divided after "میرے ماں باپ کو").
- Rebuilt from the rows' own words, where Urdu order put them across our
  boundary: 53-54 (row 102's "بخش دے" given to both: "اور مجھ کو اور میرے
  ماں باپ کو بخش دے" / "اور میرے بھائیوں بہنوں کو، ... بخش دے"); 42 (row
  81's "میں سوال کرتا ہوں کہ خدائے عز وجل کے حضور کہ وہ میری شفاعت کریں",
  with the doubled "کہ" and the Imam in the third person, now "آپ سے
  سوال کرتا ہوں کہ خدائے عز و جل کے حضور ان تمام حاجتوں کے بارے میں
  میری شفاعت کریں"); 17 (rows 29-31: "اور آل محمد علیہم السلام کے
  پیروکاروں کے ساتھ اچھا برتاؤ کروں، نیکی و بھلائی میں کوشاں رہوں اور ان
  سے ہمدردی کروں": the row's "ان کے ہمدردوں کے ساتھ" read مواساتهم as
  "their sympathisers"; on the owner's review list).
- Kept as printed but loose: 2 وما تعرفه مني as a relative clause ("جن
  کو تو خوب جانتا ہے"); 3 ركنك as "رحمت کے ستون" (as AE19 405); 5 the
  row's doubled "اپنی رحمت" ("اپنی رحمت کا وسیلہ قرار دیا اپنی رحمت اور
  خوشنودی کی طرف", as AE19 408); 9 الريب as "آمیزش"; 12 without برهم (as
  AE19 417); 13 ذلك as "میری یہ دعا" (as AE19 418) and تنشطني لها as "میرے
  لیے خوشی کا ذریعہ بنا"; 16 خضوعا وخشوعا before the salawat (the row's
  Urdu order, within the segment); 22 غزيرا as "جاری"; 23 العاهات as
  "سختیوں"; 26 the first two clauses' verbs swapped (سلب as "واپس نہ لے",
  استرد as "محروم نہ کر"); 27 "بلکہ" for و (our English: "rather"); 28
  كافيا not rendered, وافيا as "ختم نہ ہونے والی", سابغة عامة as "عمدہ و
  زیادہ"; 29 المطالب المنكدة والموارد الصعبة as "سخت محنتوں اور مشکل
  وقتوں"; 32 نهاية أملي as "میری آرزوئیں"; 34 ترسخ as "پیدا کر دے"; 35
  أهل حزانتي as "میرے خاندان"; 36 شحي as "کمی"; 38 سائر not rendered and
  أوليائك المخلصين من عبادك as two groups ("اپنے دوستوں اور اپنے پاک دل
  بندوں"); 43 المنتجبين as "پاک نسل"; 44 الجاه العريض as "ظاہر و نمایاں
  عزت و آبرو"; 45 "دوسرے لوگ" for من; 48 the row's reading ("جو حاجات
  میں نے طلب کیں وہ اس سے بہت کمتر ہیں") of ما قصرت عنه مسألتي; 50 أو
  ظالم أو باغ as "ظالم اور فسادی"; 51 شياطينه as "ساتھیوں"; 54 أجدادي
  وجداتي as "دادا اور دادیوں"; 57 علمني خيرا as "علم سیکھا"; 66 حق
  موالاتي وتأميلي as "آپ کی محبت میں آرزو کا حق"; 67 عز وجل as "بلند و
  برتر".
- Fixes: a dropped "اور" for و restored at the head of 8-11, 14-16,
  23-26, 31, 33-35, 57, and inside 4 (before the last pair), 13, 17,
  19-25, 28, 32, 36, 37, 51; 36 the row's "کہ" for وقد now "اور"; 21
  وآله restored ("محمد مصطفیٰ (ص) اور ان کی آل کے گروہ میں"; the row has
  only "محمد مصطفےٰؐ کے گروہ میں"); 31 "میرے دل کو" (مالي) now "میرے مال
  کو"; 37 ما أوجبت لهم "جو تو نے ان پر واجب کیا" now "ان کے لیے" (on the
  owner's review list); 46 "اپنے سفارشی بناتا ہوں ... واسطہ دیتا" now
  "اپنا سفارشی بناتا اور ... واسطہ دیتا" (the conditional); 49 "مجھ پر
  کرم" now "مجھ پر کرم کر"; 54 عماتي "چچیوں" (uncles' wives) now
  "پھوپھیوں" (on the owner's review list); 60 the missing verb restored
  ("سلام پہنچا", for بلغ); 13, 19 "پرودگار" written "پروردگار"; 39
  "آرزؤں" written "آرزوؤں"; 21 "مصطفےٰ" written "مصطفیٰ"; 8 "بد نما",
  23 "نا گہانی" closed up; commas in 3, 28, 33, 35; the rows' closing "۔"
  dropped. "رسولؐ" is written "رسول (ص)" (10, 16), "نبیؐ" "نبی (ص)" (18),
  "امامؑ" "امام (ع)" (1, 45), "آلؑ" "آل (ع)" (16), "ائمہ کرامؑ" "ائمہ
  کرام (ع)" (21), "محمدؐ و آل محمدؑ"/"محمدؐ وآل محمدؐ" "محمد و آل محمد
  (ص)" (34, 37, 53), "حجتؑ اور ... ولیؑ" "حجت اور ... ولی (ع)" (58, one
  person); "ولیّ خدا" written "ولیِ خدا" (41).
- Merits: our English's one sentence, from the page's opening paragraph
  ("سید بن طاؤس نے اس دعا کو مصباح الزائر میں اسی زیارت جامعہ کے بعد
  فرمایا ہے"), with "اس زیارت جامعہ کے فوراً بعد ... جو زیارت ائمۃ
  المؤمنین کے نام سے معروف ہے" from our English (the page's "اسی" points
  to the previous page); its "یہ دعا مضامین عالیہ پر مشتمل ہے" is not in
  our English and is left out.

Left for a human to check: the blank 70; the fixes 17, 37 and 54; 48 and
66 (kept loose).

### Urdu for G74 (2026-12-05, night)

The ziyarat of Imam al-Husayn for the 1st and 15th of Rajab and the 15th
of Sha'ban, with the ziyarats of Ali al-Akbar and the martyrs, which had
no Urdu at all, by the same workflow and conventions as AH5 above.
`web_source.py` found all 98 rows of the page (98 Arabic and 98 Urdu
boxes), numbered without gaps; the instructions and the merits are the
page's prose between them.

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| G74 | Ziyarat of Imam Husayn (a.s.) | https://mafatih.duas.co/ziarat-rajab (rows 1-98; its paragraphs for the 12 lines and the merits) | 68 of the 68 verses; with the 12 lines (none done before), 80 of 80 segments; and the merits |

- Where the text is: 4 row 1, 6-53 rows 2-64, 57-64 rows 65-81, 66-67
  rows 82-86, 70-78 rows 87-98. Searched all 697 pages for its opening
  (folded for diacritics): `ziarat-arafa`, `ziarat-eids`,
  `ziarat-ashoora`... share single greetings; only `ziarat-rajab` has
  this ziyarat ("یہ یکم رجب، پندرہ رجب اور پندرہ شعبان کی زیارت ہے").
- The page's Arabic matches ours row for row; ours has two bracketed
  variants the page does not print (42 [فِيْهَا], 73 [مِنَ]).
- Lines, from the page's prose in the app's imperative: 1 ("غسل کرے،
  پاکیزہ لباس پہنے"), 2 (the page names only the Prophet and Amir
  al-Mu'minin and points to the Arafah ziyarat's permission; Lady Fatimah,
  Imam al-Hasan, Imam al-Husayn, the Imams and the asking of permission
  are from our English; the link title is the one the Urdu calendar
  already uses for G75), 3, 5, 54, 56 (the page's "شیخ مفیدؒ فرماتے ہیں
  کہ" left out, as our English has it in the merits), 65, 69 (without the
  page's "دیگر"), 79 ("دو رکعت" from our English); the tab labels 0
  "امام حسین (ع)" (as G76 0), 55 "حضرت علی اکبر (ع)", 68 "شہداء" are ours.
- Blank: none.
- Divided at the Arabic boundary, in order: 40-41 (row 45, طَاھِرٍ،
  مُطَہَّرٍ، طَھُرْتَ وَطَھُرَتْ بِكَ الْبِلَادُ: its "اصل سے" goes to 40);
  70-71 (row 88, the "طرفدارو" of Ali to 70, the "خادمو" of Fatimah to 71).
- Rebuilt from the rows' own words, where Urdu order put them across our
  boundary: 40-41 ("میں گواہی دیتا ہوں کہ آپ پاک پاکیزہ ہیں، پاک پاکیزہ
  اصل اور خاندان سے ہیں" / "آپ پاک ہیں، اور آپ کے ذریعے شہر پاک ہوئے
  ہیں"); 31 (rows 29-30 in Urdu order within the segment: "جس نے آپ اہل
  بیت نبوت پر ظلم و ستم کی بنیاد رکھی"); 28 (row 24's "اور ان کی روحوں
  پر" with row 25's "کہ جو": "اور ان روحوں پر کہ جو"); 66 (row 84's "جیسی
  آپ کو یہاں سعادت بخشی", which reads كما أسعد بكم as "as He made you
  happy here", now "جیسی آپ کے ذریعے سعادت بخشی", with the page's own "آپ
  کے ذریعے" of row 45; on the owner's review list).
- Kept as printed but loose: 18 خازن as "حامل"; 27 ثار الله as "قربان
  خدا" (45 has "آپ کا ہی خون ہے جس کا بدلہ خدا لے"); 35 السماء والأرض as
  "آسمان و زمین کے رہنے والے"; 36 صلى as "رحمت کرے"; 39 إن كان as
  "کیونکہ"; 40 طهر طاهر مطهر as "پاک پاکیزہ"; 47 أتاك اليقين as "شہید ہو
  گئے" (as AH5 54); 48 خير جزاء السابقين as "اس سے بڑھ کر جو پہلے والوں
  کو دی"; 51 الرشيد as "دانشمند"; 52 يصعد أولها as "آغاز ہی سے بڑھنے
  لگے"; 53 المرسلين not rendered; 57 "حسین (ع) کے فرزند" added; 58 محتسب
  as "خیر اندیش"; 60 وفي الغرف السامية as "آپ کو بلند ترین قصر عطا
  ہوئے"; 71 أنصار فاطمة as "خادمو"; 73 "آپ" where the rest of the
  martyrs' ziyarat has "تم".
- Fixes: 30 أهل الإسلام "تمام انسانوں" now "تمام اہل اسلام" and the
  row's leading "کہ" dropped (on the owner's review list); 46 row 50's
  stray leading "گا" dropped; 48 "خد" written "خدا", "پہلے والوں کی دی"
  "پہلے والوں کو دی"; 70 "مددگار" written "مددگارو" (vocative, as the
  others); 23, 25 the vocatives "دروازہ"/"خزینہ" written
  "دروازے"/"خزینے"; a dropped "اور" for و restored at the head of 35, 44,
  46, 47, 49, 67, and inside 58, 60; 32 "پرجس" spaced, "کیلئے" written
  "کے لیے"; 67 "خداکی" spaced; the rows' closing "۔" dropped. "رسولؐ
  خدا"/"رسولؐ اللہ" written "رسول خدا (ص)"/"رسول اللہ (ص)" (6, 46, 57),
  "رسولؐ" "رسول (ص)" (70), "حسینؑ ابن علیؑ" "حسین ابن علی (ع)" (11),
  "امیر المؤمنینؑ" (46), "حسنؑ" (46), "حسینؑ" (51, 57) each with "(ع)",
  "اہلؑ بیت" "اہل بیت (ع)" (61), "علیؑ ابن ابی طالبؑ" "علی ابن ابی طالب
  (ع)" (70), "سیدہ فاطمہؑ" "سیدہ فاطمہ (س)" (71), "حسنؑ و حسینؑ" "حسن و
  حسین (ع)" (71), "محمدؐ و آل محمدؐ" "محمد و آل محمد (ص)" (50); 33's
  "ابا عبد اللہؑ" without the mark, as 10 and 29; "ولئ خدا" written "ولیِ
  خدا" (13).
- Merits: our English's five paragraphs. The first four are the page's
  two opening paragraphs, divided where our English is ("ؒ" dropped,
  "شیخؒ مفیدؒ" written "شیخ مفید", "جس کا ذکر ہورہا ہے" left out,
  "کیلئے" "کے لیے"); our English's "night and day of" in the first is
  not on the page and is left out; the page's "ابن ابی نصر" is kept
  (our English: "Abu-Nasr"). The fifth is ours from the page's words:
  "یہ دونوں زیارتیں شیخ مفید نے بڑھائی ہیں" (our English; the page's
  "شیخ مفیدؒ فرماتے ہیں کہ اس کے بعد ... علی اکبر") and its closing
  paragraph ("سید ابن طاؤسؒ نے حضرت علی اکبرؑ اور دیگر شہدا کیلئے ایک
  اور زیارت نقل کی ہے جس میں ان کے نام ذکر ہوئے ہیں"), without "لیکن ہم
  نے بغرض اختصار ... اسے یہاں نقل نہیں کیا".

Left for a human to check: the rebuilt 66 and the fix 30; 27 and 58
(kept loose).

### Urdu for AN1 (2026-12-05, night)

The ziyarat of Sayyid Muhammad, son of Imam Ali al-Hadi, at Balad, whose
instruction line already had Urdu. The Urdu Mafatih has no text of this
ziyarat: its page on Sayyid Muhammad (`ziarat-syed-muhammad-merits`,
prose only, no Arabic/Urdu boxes) ends "ان بزرگوار سید محمد کےلیے کوئی
خاص زیارت وارد نہیں ہوئی" and sends the pilgrim to the general ziyarat
of the Imams' descendants; and none of the 697 pages in the sitemap,
searched folded for diacritics (يا من عنده تستجاب الدعوات, الحافظ
للجيران, الآخذ بالنار, المهذب النبيل, صدرا للعلوم, سبع الدجيل),
carries any of it. So only the merits are done.

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| AN1 | Ziyarat of Sayyid Muhammad, Son of Imam Ali al-Hadi (a.s.) — Balad | https://mafatih.duas.co/ziarat-syed-muhammad-merits (its four paragraphs, for the merits) | 0 of the 73 verses; with the line already done, 1 of 74 segments; and the merits (4 of our English's 6 paragraphs) |

- Blank: every verse, 1-73: not in the Urdu Mafatih. The template's
  translation-memory suggestion (69, "آپ پر سلام ہو، خدا کی رحمت ہو اور
  اس کی برکات ہوں") was not used, nor were the Mafatih's renderings of
  the stock lines it shares (the Bismillah 1, 15, 32; the salawat 11, 19;
  ورحمة الله وبركاته 31): a scatter of five or six lines in an otherwise
  Arabic-only ziyarat.
- Merits: our English's paragraphs 3-6 (Mafatih al-Jinan) are the page's
  four paragraphs: 3 is its first, with "شیخ عباس قمی مفاتیح الجنان میں
  لکھتے ہیں:" from our English; 4 is its second to "اپنا گریبان چاک
  کیا"; 5 is the rest of its second and its third (the inscription); 6 is
  its fourth, without the ﴿ ﴾. Our English's paragraphs 1-2 (his kunya,
  dates, "Sabu' al-Dujayl", Balad 50 km south of Samarra; from
  WikiShia, not the Mafatih) are not on the page and are left out.
  Fixes: the inscription's "جب نو فرسخ چل کر کربلا پہنچے تو بیمار ہوئے"
  now "جب نو فرسخ چلے تو بیمار ہوئے" (he died at Balad, nine farsakhs
  from Samarra, not at Karbala; our English has no place; on the owner's
  review list); "امامت کا علان" written "اعلان"; "کیلئے"/"کےلیے" written
  "کے لیے"; "امام علی نقیؑ ہادی" written "امام علی نقی ہادی (ع)", "امام
  حسن عسکریؑ", "امام علی نقیؑ" with "(ع)"; "موسٰیؑ"/"ہارونؑ" written
  "موسیٰ (ع)"/"ہارون (ع)"; "﴿خدا ان کی قبر کو منور کرے﴾" in round
  brackets.

Left for a human to check: whether to ship AN1's merits without our
English's first two paragraphs, and the Karbala fix; the ziyarat itself
needs another source (or machine translation, under "Machine
translation").

### Urdu for AL15 (2026-12-05, night)

The salawat on Imam al-Mahdi and the dua after the twelve-unit prayer in
the Sardab at Samarra, whose heading and instructions already had Urdu,
by the same workflow and conventions as AH5 above (`web_source.py
duasco`, `deck_source.py align`, each segment read against our Arabic and
English, a row divided at our Arabic clause boundary in order; ؐ/ؑ
written (ص)/(ع), one mark after a whole name; ئ izafat written یِ).
`web_source.py` found every row of the three pages (38, 20 and 54),
numbered without gaps. AL15 has no merits note.

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| AL15 | Salawat upon Imam al-Mahdi (a.t.f.s.) — Sardab, Samarra | https://mafatih.duas.co/salawat-imam-zamaan (rows 1-38, and its prose between rows 23 and 24, which is our 42-51), https://mafatih.duas.co/dua-faraj-hujjat1 (rows 1, 3 and 12), https://mafatih.duas.co/ziarat-hujjat-3 (rows 1-2) | 62 of the 65 verses; with the 8 lines already done, 70 of 73 segments |

- Where the text is: the salawat page is AL15 whole, in our order: the
  salawat (1-41) is its rows 1-23, then Shaykh al-Mufid's citations in
  prose, then the dua (52-71) as its rows 24-38, then the closing note
  (our 72). The dua is also on its own page, Dua Faraj
  (`dua-faraj-hujjat1`, from Kaf'ami's Balad al-Amin), in a longer
  version; that page is used only where its Arabic, not the salawat
  page's, is ours: 52-53 (row 1, إِلٰهِي where the salawat page has
  اَللّٰهُمَّ), 55-56 (row 3, مُنِعَتِ where it has مَنَعَتِ) and 68
  (row 12, كَافِيَانِ where it has كَافِيَايَ).
- 43-44 (the opening of al-Mufid's ziyarah, cited) are printed in the
  page's prose with no Urdu, and the ziyarah itself is not on the site
  (the Imam of the Age's index links no "first ziyarah" page; searched
  all 697 pages for the takbir line): filled with the Urdu Mafatih's own
  rendering of the same words, `masjid-kufa-entry` row 4 ("خدا بزرگ تر
  ہے، اللہ کے سوا کوئی معبود نہیں"), "…" as ours. 47-48 (السلام على
  الحق الجديد ..., cited "تا آخر") are `ziarat-hujjat-3` rows 1-2, the
  ziyarah Ibn Tawus gives in full, with "…" as ours.
- The pages' Arabic matches ours row for row, except as above and: the
  salawat page's row 32 has مِنْ ذٰلِكَ after أَقْرَبُ (our 64 has not);
  its row 13 prints فِرْعَوْنًا (our 22 فِرْعَوْنَ); our 40 has
  وَلاَكَنْزاً (no space); our 43 has three takbirs, the page's prose
  two and a tahlil.
- Blank:
  - 11 (وَٱكْشِفْ عَنْ بَأْسِهِ حِجَابَ ٱلْغَيْبَةِ): "ان کی سختی دور
    کر، غیبت کا پردہ ہٹا دے" reads بأسه as a second object ("remove his
    hardship") where the Arabic lifts the veil of occultation from his
    might.
  - 19 (وَلاَ هَاماً إِلاَّ قَدَّهُ): "ان کے شر کو دبا دیں", their evil
    suppressed, for no head but he splits it.
  - 37 (وَلاَ مَسْكَناً إِلاَّ فَتَّشَهُ): "ان کے مورچے توڑ دیں", their
    trenches broken, for no dwelling but he searches it.
- Divided at the Arabic boundary, in order: 2-3 (row 2), 4-6 (row 3),
  7-8 (row 4), 9-10 (row 5), 13-15 (row 8), 19-20 to 39-40 (rows 12-22,
  two clauses each), 62-63 (row 31), 65-66 (row 33); faraj rows 1
  (52-53) and 3 (55-56).
- Rebuilt from the rows' own words, where Urdu order put them across our
  boundary: 2-3 ("اور حسن عسکری (ع) کے ولی" / "وصی اور وارث پر رحمت
  کر", the row's verb with the last of the three titles); 4-6 ("ہیں"
  once, at the end of 6).
- Kept as printed but loose: 12 أظهر بظهوره صحائف المحنة as "ان کے
  ظہور سے مشکلوں کا دور ختم کر دے"; 13 قدم أمامه الرعب as "دشمنوں پر
  ان کا رعب بٹھا دے"; 16 مسومين as "جن کے ساتھ نشان قدرت الٰہی ہو"; 18
  ألهمه as "حکم دے", ركنا as "سردار"; 25 كسبه as "زیردست کر لیں"; 35
  بابا as "راستے"; 38 أوطأه as "قابض ہو جائیں"; 39 صعده as "تسلط
  جمائیں"; 40 أخرجه as "قبضہ کر لیں"; 47 الحق الجديد as "امام بر حق اور
  مجدد ہے زندہ"; 56 مُنعت السماء as "آسمان نے رکاوٹ ڈال دی ہے"; 63
  "جلدی" alone for فرجا عاجلا; 68 اكفياني as "سرپرستی فرمائیے"; 69
  صاحب الزمان as "امام وقت"; 70 الغوث as "اے دادرس".
- Fixes: a dropped "اور" for و restored at the head of 5, 8-10, 13-16,
  20-40 (each ولا clause; the rows join two with a comma), 53-55, 57; 61
  "ہمیں" restored (فعرفتنا, as the faraj page has it); 6 "انتطار" (typo)
  written "انتظار"; 16 "الہی" "الٰہی"; 27 "کرڈالیں" spaced; the rows'
  closing "۔" dropped. "حضرت محمدؐ اور ان کے اہلبیتؑ" is written "حضرت
  محمد (ص) اور ان کے اہل بیت (ع)" (1), "حسن عسکریؑ" "حسن عسکری (ع)" (2),
  "محمدؐ ... آلؑ" "محمد (ص) ... آل (ع)" (59), "اے محمدؐ اے علیؑ" "اے
  محمد (ص)، اے علی (ع)" (65-66).

Left for a human to check: the blanks 11, 19, 37; 47's "مجدد ہے زندہ"
(the row's word order); and whether 52-53, 55-56 and 68 should rather
take the salawat page's Urdu for one voice through the dua.

### Urdu for G7 (2026-12-05, night)

The ziyarat of al-Abbas narrated from Imam al-Sadiq, whose two
instructions already had Urdu. It is the Urdu Mafatih's ziyarat of
al-Abbas, rows 1-55, which AG18 1-72 already carries (reviewed); G7's
Urdu is AG18's, line for line, joined or divided where G7's lines break
elsewhere, by the same conventions as AH5 above. `web_source.py` found
all 112 rows of the page, numbered without gaps. G7 has no merits note.

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| G7 | Ziyarat of Hazrat Abbas (a.s.) | https://mafatih.duas.co/ziarat-abbas (rows 1-55), through AG18's reviewed Urdu (AG18 1-37, 39-72) | 48 of the 49 verses; with the 2 lines already done, 50 of 51 segments |

- Where the text is: G7 1-24 is the page's rows 1-27 (AG18 1-37), G7
  26-50 its rows 28-55 (AG18 39-72).
- G7's Arabic differs from the page (and AG18) in places: 6 has no صلى
  الله عليه وآله after النبي (as the page; AG18 9 has it); 27 closes
  with عليهم السلام where the page has صلى الله عليهم وسلم (row 30); 29
  has no ورضوانه and no و before على (row 32 has both, and our English
  has "pleasure"); 30 has مضى without به (row 34); 35 reads واوفر
  الجزاء احد ممن وفى ببيعته where the page has واكثر الجزاء واوفر
  الجزاء واوفى جزاء احد (rows 40-41; our English has four epithets); 48
  has جمع without ف; 49 المحسنين where the page has المخبتين (row 55).
- Blank:
  - 49 (وَاَوْلِيَآئِهٖ فِى مَنَازِلِ الْمُحْسِنِيْنَ): the row's "اہل حق
    کی منزلوں میں" renders the page's المخبتين; ours is المحسنين,
    "the doers of good".
- Joined, where one G7 line is several of AG18's: 1 (AG18 1-2), 2 (3-4),
  7 (10-11), 8 (12-13), 10 (15-16), 11 (17-19), 13 (21-23), 17 (27), 18
  (28-30), 21 (33-34), 34 (48-49), 36 (53-54), 41 (59-60).
- Rebuilt from the rows' own words, where G7's boundary falls elsewhere:
  3-4 (AG18 6's "آپ پر" goes to 3 with عليك, "اے امیر المؤمنین (ع) کے
  نور چشم" is 4); 5-6 (AG18 7-9, divided at والوفاء: "میں گواہی دیتا
  ہوں آپ کی اس اطاعت، تائید" / "اور وفاداری اور خیر خواہی پر جو ...");
  26-27 (row 29's "آپ اللہ کے اطاعت گذار ہیں" goes to 26 with المطيع
  لله); 30-31 ("... کہ آپ نے اس مقصد کے لیے جان دی جس کے لیے" /
  "شہدائے بدر نے اور خدا کی راہ میں جہاد کرنے والے مجاہدوں نے جانیں
  دیں", AG18 44-45's one "جانیں دیں" kept at the end); 43-44 (AG18 62
  divided after "نبیوں": "... آپ کو ساتھ رکھے گا نبیوں کے" / "اور
  صدیقوں، شہیدوں اور نیکوکاروں کے، ..."); 45-46 (AG18 65-67: "اپنے عمل
  کا", من امرك, goes to 46); 48 ("خدا ہمیں آپ کے ساتھ اور اپنے رسول
  (ص) کے ساتھ جمع کرے": AG18 69's "پس" left out, there being no ف, and
  the verb brought up from AG18 70).
- For G7's own Arabic: 27's عليهم السلام is "ان پر سلام ہو", the Urdu
  Mafatih's words for it (AI3 416); 29 "اور اس کی بخشش ہو آپ کی روح
  اور بدن پر", AG18 43 without "اور خوشنودی" (ورضوانه) and "رحمت"; 35
  "اور فراواں تر جزا دے جو اس شخص کو دی جس نے اس کی بیعت کا حق ادا
  کیا", AG18 51's "فراواں تر جزا" (اوفر) with AG18 52's clause.
- Kept as AG18 has it (reviewed), though loose: 11 احتسبت as "خیر خواہی
  کی"; 16 منجز as "جزا دے گا"; 23 من الكافرين as "میرا کوئی تعلق
  نہیں"; 39-42 in the past; 45-46 بصيرة as "شعور".
- Fixes against AG18: a dropped "اور" for و restored at the head of 2,
  6, 10, 14, 18 (and inside 13 and 18), 28, 29; the closing "۔" (24, 50)
  and trailing commas dropped.

Left for a human to check: the blank 49; G7's Arabic at 29 (no
ورضوانه, which our English translates), 35 (اوفر الجزاء احد) and 49
(المحسنين) against the book; 45-46's divided "شعور رکھتے ہوئے / اپنے
عمل کا".

### Urdu for AI16 (2026-12-05, night)

The verses and merits of the acts of Masjid Zayd, whose instructions
already had Urdu, by the same workflow and conventions as AH5 above.
`web_source.py` found all 37 rows of the page, numbered without gaps.

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| AI16 | Recommended Acts (Aamal) of Masjid Zayd | https://mafatih.duas.co/masjid-zaid (rows 1-37, and its closing paragraph for the merits), https://mafatih.duas.co/masjid-saasa (its prose, for the merits) | 38 of the 39 verses; with the 5 lines already done, 43 of 44 segments; and the merits |

- The page's Arabic matches ours row for row (ours is unhamzated: ارحم,
  اعتصم, اسوء ...), except: our 11 has وَعِزَّ تِكَ (a stray space); the
  page's row 35 prints ظُمَ for عَظُمَ.
- Blank:
  - 19 (وَبَحَبْلِ مَنْ اعْتَصِمُ إِنْ قَطَعْتَ حَبْلَكَ عَنِّي؟): "جس
    رسی کو میں پکڑے ہوئے ہوں اگر تو اس رسی کو کاٹ دے" drops the question
    (whose rope shall I hold to, if You cut Your rope from me?) and runs
    on into row 22 ("تو ہائے افسوس ...") as a condition.
- Divided at the Arabic boundary, in order: 15-16 (row 18), 21-22 (row
  23), 26-27 (row 28), 29-30 (row 30), 36-37 (row 34), 40-41 (row 36);
  joined: 1 (rows 1-2), 4 (rows 6-7), 23 (rows 24-25).
- Rebuilt from the rows' own words: 2-3 (row 4's "جو اپنی بد عملی کا
  اقرار کرتے ہوئے" now "کرتا ہے", so that 3, row 5, stands with its own
  verb: "اور تجھ سے اپنی لغزشوں پر چشم پوشی کی امید رکھتا ہے"); 20 the
  row's "تو" (then, after row 21's condition) now "پس" (فيا), 19 being
  blank; 41 the row's second vocative "اے بخشنے والے", not in the Arabic,
  left out.
- Kept as printed but loose: 9 رفع اليك طرفه حذرا as "تیری طرف نیچی
  نظروں سے دیکھتا ہے"; 11 عزتك وجلالك as "بڑائی اور مرتبے"; 13 متعرض as
  "روک لوں گا"; 16 أعانتني as "اکسایا" (على ذلك not rendered); 17 غرني
  as "دلیر کر دیا" (المرخى علي not rendered); 20 سوأتاه as "افسوس"; 21-23
  المخفين/المثقلين as "نیک لوگ"/"گنہگار", حطوا as "جہنم میں جاؤ"; 27
  "لوٹ آؤں" (to sin, unsaid); 31 خير الغافرين as "سب سے زیادہ معاف کرنے
  والے"; 34 استكان as "بے چارہ"; 40 فليحسن العفو as "تو تیری بخشش بھی
  حسین ہے" (a statement, not a plea).
- Fixes: a dropped "اور" for و restored at the head of 3, 9, 10, 12, 34;
  "امید وار" written "امیدوار", "افرادکے" "افراد کے", "جارہی" "جا رہی";
  the rows' closing "۔" dropped; "محمدؐ وآل محمدؑ" written "محمد و آل
  محمد (ص)" (29).
- Merits: our English's six paragraphs. The first is the Zayd page's
  closing paragraph, "مؤلف کہتے ہیں کہ یہ" written "مسجد زید" and "جو دعا
  اوپر ذکر ہوئی ہے وہ" "یہ دعا". The other five are the Sa'sa'a page's
  prose (`masjid-saasa`, the mosque next door, which our English
  describes), divided where our English is: "حضرت زید کی مسجد کے قریب"
  is "اس مسجد کے قریب"; the third paragraph's "آپؑ" (Imam Ali) is
  "امیر المؤمنین (ع)" and the fourth's opening "آپ" (Sa'sa'a)
  "صعصعہ", as each now opens a paragraph; the dua's opening line as
  printed, without "..... الخ" (our English quotes its first words);
  the last paragraph's "اور ہم نے بھی اسے رجب کے اعمال میں نقل کیا ہے،
  پس ... ہم یہاں تکرار نہیں کرتے" left out (not in our English);
  "علیہ السلام" and ؑ written (ع); ﴿ ﴾ written ( ).

Left for a human to check: the blank 19; 13's "روک لوں گا" and 40's
statement for a plea.

### Urdu for AI4 (2026-12-05, night)

The verses and merits of the acts at Dikkat al-Qadha and Bayt al-Tasht in
Masjid al-Kufa, whose instructions already had Urdu, by the same workflow
and conventions as AI3 and AH5 above. `web_source.py` found all 25 rows
of the page, numbered without gaps.

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| AI4 | Acts at the Seat of Judgement (Dikkat al-Qadha) & Place of the Wash-Tub — Masjid al-Kufah | https://mafatih.duas.co/masjid-kufa-dakka-qada (rows 1-25, and its prose for the merits); 2 is our Urdu Quran's 16:90 (A20) | 25 of the 32 verses; with the 5 lines already done, 30 of 37 segments; and the merits |

- Where the text is: 5-20 is rows 1-12 (the dua at the seat), 22-36 rows
  13-25 (the washtub). The page prints only the verse's opening (16:90,
  "اِنَّ ﷲَ یَأْمُرُ بِالْعَدْلِ وَالْاِحْسَانِ") in its prose; our 2,
  the whole verse, is our Urdu Quran's 16:90 (A20 segment 90), as
  earlier sections used it for Quran text.
- The page's Arabic matches ours row for row (ours is unhamzated: احدا,
  مسالة, سالتك ...), except: our 2 has وَٱلْبَغْيِيَعِظُكُمْ (no space);
  row 5 الشَّٲْفَۃِ for our ٱلشَّافَةِ.
- Blank:
  - 8-9 (وَجْهِي خَاضِعٌ لِمَا تَعْلُوهُ ٱلاقْدَامُ / لِجَلاَلِ وَجْهِكَ
    ٱلْكَرِيمِ): row 3, "میرا چہرا جھکا ہوا ہے چونکہ تیرے با عزت اور با
    برکت جلوے نے اسے زیر کیا ہے", leaves out لما تعلوه الاقدام (my face,
    which feet tread over) and makes Your face's majesty the one that
    subdued it; 9 is left with 8.
  - 22-25 (اللهم اني ذخرت توحيدي اياك ... وذخرت ولاية من انعمت علي
    بمعرفتهم من بريتك): rows 13-16 read ذخرت, "I have stored up (as
    provision)", as "اقرار کیا" and "تسلیم کیا", so the tawhid and
    wilayah are no longer stored for the day of terror; 23-24, the
    objects of 22's ذخرت, are left with it.
  - 27 (لِيَوْمِ فَزَعِي إِلَيْكَ عَاجِلاً وَآجِلاً): "جس دن تیرے سامنے
    خوفزدہ ہوں گا دنیا و آخرت میں" drops the "for" (ل) and reads فزعي
    اليك, my fleeing to You for refuge, as being afraid before You (row
    18 renders the same verb "فریاد کرتا ہوں" in 28).
- Divided at the Arabic boundary, in order: 6-7 (row 2), 12-13 (row 6),
  14-15 (row 7), 17-18 (rows 9-10: row 9's third clause, زك عملي, goes
  to 18), 34-35 (row 24); 26 is row 16's second half (its first half is
  25's, blank).
- Rebuilt from the rows' own words, where Urdu order put them across our
  boundary: 6-7 ("اور مجھے بڑی بڑی نعمتوں سے نوازنے والے" / "میرے حقدار
  ہونے کے بغیر"); 12-13 (row 6's verb "دے" goes to 12 with وامنحني:
  "اور مجھے اپنے فضل سے دے" / "وہ چیز جو تو نے ...").
- 26 (صلى الله عليهم): the salawat is in words ("خدا رحمت کرے ان پر"),
  so the names before it drop their marks, as AI3: "محمد اور ان کی
  عترت، خدا رحمت کرے ان پر".
- Kept as printed but loose: 10-11 (row 4's "لگاتار جاری نہ رکھ" carries
  متصلة, row 5's "بالکل ہی تباہ و برباد" استيصال الشافة); 14 الاول as
  "سابق"; 15 لا تزال as "ہمیشہ سے ہے"; 17 اغفر لي as "پردہ پوشی کر"; 19
  عتقائك وطلقائك as one "آزاد کیا"; 30 ما زكا as "حصہ"; 31 as a plea
  ("دور کر دے") where the Arabic goes on with the objects of سألتك; 34
  جائحة as "ناگواری".
- Fixes: a dropped "اور" for و restored at the head of 6, 18, 30, 32
  and inside 17-18; 28 "پس" for وقد now "اور"; 20 "رحم کرنے والا" now
  "والے" (vocative); "نا فرمانی" written "نافرمانی"; the rows' closing
  "۔" and 5's trailing comma dropped; "محمدؐ وآل محمدؑ" written "محمد و
  آل محمد (ص)" (16).
- Merits: our English's six paragraphs, from the page's prose. The first
  is its opening sentence, "مسجد" written "مسجد کوفہ" (our English's
  "shop-like structure" and "for 4 years" are not on the page and are
  left out). The next three are its Bayt al-Tasht paragraph, divided
  where our English is, its "اور اس لڑکی کا پاک دامن ہونا ثابت ہو گیا"
  moved from the end of the ice narration to the end of the third, where
  our English has it. The last two are its order paragraph in our
  English's order: "ہم نے وہ طریقہ اختیار کیا ہے ..." without its
  "لیکن", then "یاد رکھنا چاہیے ..."; its closing "ہاں اگر کوئی شخص
  ..." and the page's last line (Imam al-Sadiq's prayer at Bayt al-Tasht)
  are not in our English and are left out. "علیہ السلام" and ؑ written
  (ع), "شیخ حضرمیؒ" "شیخ حضرمی", "﴿تھال﴾" "(تھال)", "کیلئے"/"لئے" "کے
  لیے"/"لیے", "چاہئے" "چاہیے", "لہذا" "لہٰذا".

Left for a human to check: the blanks 8-9, 22-25 and 27; the merits'
"شیخ حضرمی", which our English calls "Shaykh Khazir"; and in our
Arabic, 2's missing space (وَٱلْبَغْيِ يَعِظُكُمْ).

### Urdu for B1 (2026-12-05, night)

The verses and merits of the etiquettes of travel, whose headings,
instructions and Quran lines (Al-Qasas 22-28, the app's Urdu Quran)
already had Urdu, by the same workflow and conventions as AH5 above
(`web_source.py duasco`, `deck_source.py align`, each segment read
against our Arabic and English, a row divided at our Arabic clause
boundary in order; ؐ/ؑ written (ص)/(ع), one mark after a whole name;
"کیلئے" written "کے لیے"). `web_source.py` found all 50 rows of the
page, numbered without gaps.

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| B1 | Etiquettes of Travel | https://mafatih.duas.co/ziarat-journey-adaab (rows 1-50, and its prose for the merits) | all 27 untranslated verses, so every segment of B1; and the merits |

- The page's Arabic matches ours row for row, except: 46 عَبْرًا and
  صُمْتِیْ (ours عِبَرًا, صَمْتِي); its row 28 has no عليه السلام (35).
  Its row 14 (یَا ٲَرْحَمَ الرَّاحِمِیْنَ, "ہوں اے سب سے زیادہ رحم کرنے
  والے") is row 13's end printed a second time, with the instruction
  before it repeated; not used.
- Joined, the rows of one segment in order: 6 (rows 1-2), 9 (5-6), 10
  (7, 8's first half), 11 (8's second half, 9), 12 (10-11), 13 (12-13),
  15 (15-16), 17 (18-19), 18 (20-21), 21 (23-24), 22 (25-26), 35
  (28-29), 46 (31-32), 48 (33-34), 49 (35-37), 50 (38-40), 51 (41-42),
  62 (49-50). Row 8 divided at our boundary (وسوء المنظر opens 11).
- Not rows: 39 (محمد وعلي) is the page's prose "محمدؐ و علیؑ"; 41 (الله
  الملك) is printed in the prose with no Urdu and is ours, "اللہ بادشاہ
  ہے"; 43 (الملك لله الواحد القهار) is from the app's Urdu Quran at
  40:16 ("بس خدائے واحد و قہار کا ملک ہے"), "ملک خدائے واحد و قہار کا
  ہے".
- Kept as printed but loose: 8 بحفظ الإيمان as "ہمارا ایمان ... محفوظ
  رکھ"; 11 سوء المنظر as "برے انجام"; 19 نفسي as "میری خواہش"; 21
  اشتريت as "حاصل کرنا چاہتا ہوں"; 48 من الله as "خدا کے اذن سے".
- Fixes: 51 حولك "بخشش" now "طاقت" (row 42's own word for حول); 37 the
  row's comma moved ("جو خدا چاہے، نہیں کوئی قوت"); a dropped "اور" for
  و restored at the head of 16 and 22, and in 49 and 62; "مال ومتاع" spaced; "حسینؑ"
  written "حسین (ع)" (35), "حضرت محمدؐ اور ان کی آلؑ" "حضرت محمد (ص)
  اور ان کی آل (ع)" (18).
- Merits: our English's eleven paragraphs, from the page's prose (the
  charity story, the almond staff, Safi's rings, Ayat al-Kursi, Imam Zayn
  al-Abidin's words, its items 1-8 "دورانِ سفر", Ibn A'tham's verses with
  rows 43-48 as their translation), divided where our English is:
  "مؤلف کہتے ہیں" written "شیخ عباس قمی لکھتے ہیں"; the almond staff
  attributed to the Holy Prophet (s.a.w.a.), as our English has it (the
  page "روایت ہے"); row 45's "جو مرد و زن وہاں ہوں" (الإخوان) written
  "جو بھائی وہاں موجود ہوں"; "اشرفی" kept for دينار. Not from the page,
  rendered from our English: the opening paragraph (the chapter and the
  link to B3), the days-to-avoid line (the page prints the Persian
  couplets), and in the prayer paragraph "riding or in litters, with
  tayammum, with impure body or clothes" (the page has "گاڑی و موٹر
  وغیرہ پر تیمم کر کے مشکوک کپڑوں میں") and "This comes from taking
  prayer lightly" (the page: they do not know the rulings).

Left for a human to check: 41, ours; 8 and 19 as above.

### Urdu for AC2 (2026-12-05, night)

The verses of the second Ghadir ziyarat from Iqbal al-A'mal, whose
instructions already had Urdu, by the same workflow and conventions as
AH5 above. `web_source.py` found all 494 rows of the Ghadir page; AC2 is
rows 464-494, the page's "مختصر زیارت" (its third Ghadir ziyarat).

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| AC2 | Another Ziyarat on the Day of Ghadir | https://mafatih.duas.co/ziarat-ghadeer (rows 464-494) | 26 of the 27 verses; with the 3 lines already done, 29 of 30 segments |

- The page's Arabic matches ours row for row.
- Blank:
  - 19 (والقاسطين والمارقين عن أمرك): "تفرقہ ڈالنے والوں اور تیرے حکم
    کو نہ سمجھنے والوں کے ساتھ" renders القاسطين (the unjust) as those
    who sow division and المارقين (who swerved from Your command) as
    those who do not understand it.
- Divided at the Arabic boundary, in order: 7-8 (rows 468-469), 8-9
  (470-471), 9-10 (472-473), 24-25 (row 481), 27-28 (row 482).
- Rebuilt from the rows' own words, where Urdu order put them across our
  boundary: 13-14 ("... کہ انہوں نے تیرے نبی (ص) کی طرف سے لوگوں تک
  پہنچائے" / "وہ احکام جو انہوں نے حاصل کیے، ..."; the page's row has
  "جو تیرے نبیؐ سے حاصل کیے" under عن نبيك ... ما حمل).
- Kept as printed but loose: 4 خيرته as "بہترین شخص"; 18 الناكثين عن
  سبيلك as "تیری بیعت توڑنے والوں"; 20 محتسبا as "خیر خواہی"; 23 مجتهدا
  not rendered, اتاه اليقين as "شہادت واقع ہوئی"; 14 ما حمل as "جو ...
  حاصل کیے".
- Fixes: 22 "تیری خاص عبادت" now "خالص" (مخلصا); a dropped "اور" for و
  restored at the head of 3-10, 15, 17, 18; 26 "اور ان ﴿علیؑ ﴾ پر"
  written "اور ان پر، یعنی علی (ع) پر"; "نبیؐ" "نبی (ص)" (2, 13), "نبی
  اکرمؐ" "نبی اکرم (ص)" (6), "حضرت محمدؐ" "حضرت محمد (ص)" (26); the
  rows' trailing commas and closing "۔" dropped.
- Merits: AC2 has none.

Left for a human to check: the blank 19; 13-14 as rebuilt.

### Urdu for I9 (2026-12-05, night)

The verses and merits of the general taqibat (Tasbih al-Zahra, the
takbir and its dua, the istighfar, the three Quls, the Noble Face, every
good, salawat and Paradise, the four passages of the Quran, Shaybah
al-Hudhali's dua), whose headings and instructions already had Urdu, by
the same workflow and conventions as AH5 above. `web_source.py` found 106
of the 108 rows of the page; rows 3 and 4 (ﷲ اكبر, الحمد ﷲ, printed
without vowels) are skipped by it and were read off the page.

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| I9 | General Taqibaat - 1 | https://mafatih.duas.co/taqibat-common-2 (rows 3-33, 48-51, and its prose for the merits), https://mafatih.duas.co/taqibat-after-salam (rows 9-10, 19-22); the Quran from the app's Urdu Quran (A6 257-259, A7 18, 19, 26, 27) | all 25 untranslated verses, so every segment of I9; and the merits |

- The page's Arabic matches ours row for row, except 13: its takbir dua
  ends يحيي ويميت وهو على كل شيء قدير; ours, after يحيي ويميت, has
  ويميت ويحيي وهو حي لا يموت بيده الخير وهو على كل شيء قدير, which is
  taqibat-after-salam's rows 9-10 (whose row 7 has هزم for our غلب). 13
  is rows 6-9 of the common page and rows 9-10 of the after-salam page.
- 27 is the after-salam page's rows 19-22 (the same Arabic as the common
  page's rows 27-30): the common page's row 30 renders خزي الدنيا وعذاب
  الآخرة as "دنیا و آخرت کی ہر رسوائی", dropping the punishment, and
  its row 29 عافيتك as "سہولت".
- 9 (لا اله الا الله after the tasbih) is printed in the prose with no
  Urdu; filled with "اللہ کے سوا کوئی معبود نہیں", the page's own
  rendering of the same words in row 52.
- The Quran passages (36-38: 2:255-257; 40-41: 3:18-19; 43-44: 3:26-27)
  are copied from the app's Urdu Quran, as A4 and B1 have them, not from
  the page's rows 34-47.
- Joined, the rows of one segment in order: 16 (rows 11-12), 19 (13-22),
  22 (23-25), 32 (32-33).
- Divided at the Arabic boundary, in order: 29 (row 31's first half;
  its "اے معبود میں تجھ سے سوال کرتا ہوں ... تا آخر" is 27); 50-51 (row
  50), 52-53 (row 51).
- Kept as printed but loose: 16 ذو الجلال والإكرام as "عزت و دبدبے
  والا"; 19 الخناس as "گھات لگانے"; 22 لا يمتنع منها as "انکار نہیں کر
  سکتی"; 24 حول as "حرکت"; 51 أفض as "جاری رکھ"; 52 انشر as "رحمت کی چادر
  تان دے".
- Fixes: "یے" written "ہے" (13, 19); "کیلئے"/"لئے" written "کے لیے"; a
  dropped "اور" for و restored in 13, 19, 22 and at the head of 48, 51, 52;
  16 and 22 "میں" restored at the head (as the after-salam page has it);
  "ہم پلا" written "ہم پلہ", "خداسے" "خدا سے", "چھاجائے" "چھا جائے";
  "محمدؐ وآل محمدؐ" written "محمد (ص) و آل محمد (ص)" (29, 32).
- Merits: our English's twenty-four paragraphs, from the page's prose,
  divided where our English is, with its labels in the words of the
  zikr's Urdu headings. Where the page and our English differ, our
  English is followed: the Fatihah/Kursi narration is Imam al-Sadiq's
  (the page: Imam al-Baqir); its second form without the page's extra
  step (seventy looks a day); the merits of Tasbih al-Zahra "after every
  obligatory prayer" (the page: after every prayer); Shaybah is spared
  "blindness, lunacy, leprosy, poverty and senility" (the page: "اندھے
  پن، دیوانگی، برص، جذام، پریشانی اور فضول گوئی"). The takbir narration
  names "علی بن ابراہیم، سید ابن طاؤس اور ابن بابویہ", as the page does,
  for our English's "Ali ibn Tawus and Ibn Baabwayh". "خطیرۂ قدس" is
  written "حظیرۂ قدس". The page's paragraph on Husayni clay prayer beads
  is not in our English and is left out; the 33:41 line keeps our
  Arabic (فَاذْكُرُوْا; the page prints وَاذْكُرُوا), with the page's Urdu.

Left for a human to check: 13, built from two pages; the merits' points
where the page and our English differ (above).

### Urdu for G12 (2026-12-05, night)

The verses of Ziyarat Jamia Saghira, which had no Urdu, by the same
workflow and conventions as AH5 above. `web_source.py` found all 23 rows
of the page, numbered without gaps. G12 has no merits note.

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| G12 | Ziyarat Jamia Saghira | https://mafatih.duas.co/ziarat-jamia-saghira (rows 1-23) | all 21 verses, so every segment of G12 |

- The page's Arabic matches ours row for row. 17 is rows 18-19, 20 rows
  22-23.
- Kept as printed but loose: 3 محال معرفة الله as "معرفت کے نشانوں"; 14
  اعتصم as "تعلق رکھے"; 0 "برگزیدہ" (for أصفيائه, a plural).
- Fixes: 10-11 (من والاهم فقد والى الله / ومن عاداهم فقد عادى الله) "خدا
  اس سے محبت کرتا ہے" / "خدا اس سے دشمنی رکھتا ہے" (God befriends
  him) now "وہ خدا سے محبت رکھتا ہے" / "وہ خدا سے دشمنی رکھتا ہے", in
  the words and form of rows 13-16; 12 row 13's repeated "سلام ہو ان پر
  کہ" (not in the Arabic) left out; a dropped "اور" for و restored at
  the head of 12, 14, 16 and in 20; 4 "الہی" written "الٰہی"; "جن وانس"
  spaced; "محمدؐ اور ان کی آلؑ" written "محمد (ص) اور ان کی آل (ع)" (20).
- Merits: G12 has none.

Left for a human to check: 10-11 as fixed.

### Urdu for AI11 (2026-12-05, night)

The dua at Imam al-Sadiq's bench in Masjid al-Kufah (يا صانع كل
مصنوع), whose instructions already had Urdu, by the same workflow and
conventions as AH5 above. `web_source.py` found all 10 rows of the page,
numbered without gaps. AI11 has no merits note.

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| AI11 | Devotional Acts at Imam al-Sadiq's Bench — Masjid al-Kufah | https://mafatih.duas.co/masjid-kufa-maqam-imam6 (rows 1-10) | all 14 verses, so every segment of AI11 |

- The page's Arabic matches ours row for row (ours ٱلْقَائِمُ, the page
  الْقَائِمَ). https://mafatih.duas.co/namaz-imam-sadiq prints the same
  dua in another order with its own Urdu; not used.
- Divided at the Arabic boundary, in order: 4-5 (row 2), 6-7 (row 3), 8-9
  (row 4), 10-11 (row 5).
- Kept as printed but loose: 14 القائم على كل نفس بما كسبت as "ہر نفس کو
  اس کے کردار کے ساتھ باقی رکھنے والے" (namaz-imam-sadiq: "ہر نفس کو اس
  کے کیے کا بدلہ دینے والے"); 6 نجوى as "راز".
- Fixes: 4 "ہر" restored (كل كسير); a dropped "اور" for و restored at
  the head of 4-7, 9, 10, 12; "محمدؐ وآلؑ محمدؐ" written "محمد (ص) و آل محمد (ص)"
  (16).
- Merits: AI11 has none.

### Urdu for E136 (2026-12-05, night)

Imam al-Hasan al-Askari's salawat upon Imam al-Reza, which had no Urdu,
by the same workflow and conventions as AH5 above. `web_source.py` found
all 10 rows of the page, numbered without gaps.

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| E136 | Salawat upon Imam al-Reza (a.s.) | https://mafatih.duas.co/salawat-imam-reza (rows 1-10), https://mafatih.duas.co/salawat-14-intro (the merits) | 12 of the 13 verses; and the merits |

- The page's Arabic matches ours row for row.
- Blank:
  - 1 (الذي ارتضيته ورضيت به من شئت من خلقك): "کہ جن کو تو نے پسند
    فرمایا، تو اپنی مخلوق میں سے جس کو چاہے پسند کر لیتا ہے" reads the
    second clause as You choose whom You will, for "through whom You
    have satisfied whomever of Your creatures You wish".
- Divided at the Arabic boundary, in order: 3-4 (row 4), 7-8 (row 7),
  9-10 (row 8), 10-11 (row 9).
- Rebuilt from the rows' own words, where Urdu order put them across our
  boundary: 7-8 ("اور ان کو تیرے راستے کی طرف بلایا" / "دانش مندی اور
  بہترین نصیحت کے ساتھ"); 10-11 ("وہ بہترین رحمت جو تو نے کسی ایک پر کی
  ہے" / "اپنے والیوں اور مخلوقات میں سے اپنے برگزیدوں میں سے").
- Kept as printed but loose: 3 قائما بأمرك as "قائم کیا اپنے امر پر";
  11 أوليائك as "والیوں".
- Fixes: a dropped "اور" for و restored at the head of 2-4; "علیؑ بن
  موسٰیؑ" written "علی بن موسیٰ (ع)" (0).
- Merits: our English's two sentences, from the intro page's first
  paragraph ("ائمہ طاہرین علیہ السلام پر صلوات کے ضمن میں شیخ طوسیؒ نے
  مصباح میں اعمال روز جمعہ میں فرمایا ہے ...") with Lady Fatimah, "in
  turn" and "This is its part upon Imam al-Reza" from our English; the
  page's narrator (Abu Muhammad Abdullah ibn Muhammad, Samarra, 255 AH)
  is not in our English and is left out.

Left for a human to check: the blank 1. E136 is a new translation file:
it needs `zikr_i18n.py rebase` to be pinned (the check reports
"translated but not pinned").

### Urdu for AI5 (2026-12-05, night)

The dua at the centre of Masjid al-Kufah (اللهم انت السلام), whose
instructions already had Urdu, by the same workflow and conventions as
AH5 above. `web_source.py` found all 8 rows of the page, numbered without
gaps. AI5 has no merits note.

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| AI5 | Prayers & Supplications at the Centre of Masjid al-Kufah | https://mafatih.duas.co/masjid-kufa-center (rows 1-8) | all 11 verses, so every segment of AI5 |

- The page's Arabic matches ours row for row.
- Divided at the Arabic boundary, in order: 2-3 (row 1), 4-5 (row 2), 7-8
  (row 4), 8-9 (row 5).
- Kept as printed but loose: 5 دارك as "تیری بارگاہ"; 6 حينا as "زندہ
  رکھ" (our English "greet us"); 9 the row's "یہ نماز پڑھی ہے" restating
  7's verb.
- Fixes: 6 "اپنی طرف سے" restored (منك); 11 "ان کو" now "اسے" (ها, the
  prayer); a dropped "اور" for و restored at the head of 5; "کیلئے"
  written "کے لیے" (9); "محمدؐ و آل محمدؐ" written "محمد (ص) و آل محمد
  (ص)" (10).
- Merits: AI5 has none.

Left for a human to check: 6, حيّنا as "keep us alive".

### Urdu for AP12 (2026-12-05, night)

The dua of Masjid al-Fath (يا صريخ المكروبين) and the merits of the
acts of Madinah and its mosques, whose headings and instructions already
had Urdu, by the same workflow and conventions as AH5 above.
`web_source.py` found all 4 rows of the mosques page, numbered without
gaps.

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| AP12 | Recommended Acts (Aamal) in Madinah and Its Mosques | https://mafatih.duas.co/madina-masajid (rows 1-4, and its prose on Quba and Mashrabat Umm Ibrahim), https://mafatih.duas.co/wazaef-zawaar-madina (its prose and row 1, for the merits) | all 8 verses, so every segment of AP12; and the merits |

- The page's Arabic matches ours row for row.
- Divided at the Arabic boundary, in order: 15-16 (row 1), 17-18 (row
  2), 19-20 (row 3), 21-22 (row 4).
- Kept as printed but loose: 18 four nouns rendered as five ("سختی، تنگی،
  پریشانی، تکلیف اور رنج و غم"); 20 كفيته هول عدوه as "دشمن سے خوف میں
  ان کا مددگار ہوا"; 21 "اور مدد کر" (not in the Arabic).
- Fixes: a dropped "اور" for و restored at the head of 16 and 21; 19
  "(ص)" for صلى الله عليه وآله, which the row leaves out.
- Merits: our English's nine paragraphs, from wazaef-zawaar-madina's
  prose and madina-masajid's Quba and Mashraba lines: "مؤلف کہتے ہیں"
  written "شیخ عباس قمی لکھتے ہیں"; "ہمارے شیخ" written "ان کے استاد";
  "شہید ... قواعد" written "شہید اول ... القواعد والفوائد"; "کہ کہ" (typo)
  "کہ"; "ایک روپیہ ... دس ہزار روپے" written "ایک درہم ... دس ہزار
  درہم", as our English has it; the poet's line is row 1's Urdu; "پھر
  انسان کو آخرت کے امور میں کیوں نہ تیز طرار ہونا چاہیے" written "تو پھر
  اس کا کیا کہنا جو آخرت کے امور میں تیز طرار ہو؟". Not from the page,
  rendered from our English: Quba's verse reference (9:108, linked to
  A13) and that Shaykh Abbas al-Qummi leaves the long dua out for
  brevity (the page: "اس کیلئے بحار الانوار کی طرف رجوع کریں").

### Urdu for AG2 (2026-12-05, night)

The verses and merits of the etiquettes of the journey to Imam al-Husayn
and inside his shrine, whose headings and instructions already had Urdu,
by the same workflow and conventions as AH5 above. `web_source.py` found
all 39 rows of the etiquettes page and all 121 of the shrine-acts page,
numbered without gaps.

| uid | Zikr | Source | Segments |
| --- | --- | --- | --- |
| AG2 | Etiquettes to be Observed During the Journey to Imam Husayn (a.s.)'s Tomb and Inside His Holy Shrine | https://mafatih.duas.co/ziarat-imam-hussain-adaab (rows 1-39, and its prose items 1-12 for the merits), https://mafatih.duas.co/karbala-haram-amaal (rows 1-23, and its item 1 for the merits) | all 8 untranslated verses, so every segment of AG2; and the merits |

- The pages' Arabic matches ours row for row, except: our 3 has the
  variant [بِحِفْظِكَ‏] and وُلْدِيْ (the page وَلَدِیْ); our 46 has the
  variants [مَكَانِيْ] and [بِسُؤْلِيْ], which the page does not print.
- Joined, the rows of one segment in order: 3 (rows 1-7), 28 (9-25), 34
  (27-33), 36 (34-39), 46 (karbala rows 1-23).
- 24 (الله اكبر، لا اله الا الله، اللهم صل على محمد وآل محمد, a hundred
  times each at the Euphrates) is in the prose with no Urdu: filled from
  the pages' own renderings of the same words, row 8 ("اللہ بزرگ تر ہے",
  "اللہ کے سوا کوئی معبود نہیں") and karbala row 24 ("اے معبود! محمدؐ و
  آل محمدؐ پر رحمت نازل فرما").
- Kept as printed but loose: 3 بحفظ الإيمان as "اپنی نگہبانی سے ہمارے
  ایمان کی"; 28 أتاك اليقين as "شہید ہو گئے"; 46 عرّفني الإجابة as
  "قبول فرما", the عافية clauses as "امن کی زندگی ... آسان موت ... جنت
  میں آسائش ... اچھی طرح پناہ".
- Fixes: 46 row 23's "اور ان نعمتوں میں اضافہ کر جو مجھے دی ہیں" (an
  increase not in the Arabic) now "اور ان سب نعمتوں کے لیے جو تو نے مجھے
  دی ہیں", in row 22's form; 46 row 7 "ان کے ذریعے" restored (به); 28
  "خلوص کے ساتھ" restored (مخلصا); 34 row 27's "ختم نہیں ہوئے" now "ختم
  نہیں ہوتے" (لا تنفد); 3 "چاہے" added before row 3's "وہ اس وقت حاضر
  ہے یا غائب"; a dropped "اور" for و restored in 5, 28 (rows 23-24) and 46 (rows 9, 14, 16, 21), and row 10's "پس" for و written "اور"; 46 row 4's "تو جانتا ہے اے میرے سردار میری حاجات کو جانتا ہے" written "اے میرے سردار! تو میری حاجات کو جانتا ہے"; "کیلئے"
  written "کے لیے"; each prophet and Imam with one mark, "فاطمہؑ"
  written "فاطمہ (س)", "رسولؐ خدا" "رسول خدا (ص)" (28).
- Merits: our English's thirty-two paragraphs, from the etiquettes
  page's items 1-12 and the shrine-acts page's item 1, divided where our
  English is. The Tasbih paragraph is AG5's Urdu merits paragraph, word
  for word (the same English). Where the page and our English differ,
  our English is followed: seventy thousand angels from each drop of
  sweat (the page: a thousand); Imam al-Sadiq's "sad, grieved, shaggy,
  covered with dust, hungry and thirsty" (the page leaves out sad and
  grieved); to visit is better than not, and not better than to visit,
  in that order (the page reverses it); Nineveh for "کربلائے معلیٰ" (Abu
  Hamza); "روٹی اور دہی" (the page adds milk). Muhammad ibn Muslim's
  question names Imam al-Husayn "آپ کے جد بزرگوار", as the page has it,
  for our English's "your father". Not from the page, rendered from our
  English: the paragraph on the rich and businessmen refusing banquets
  (the page's item 4 speaks of trains and aeroplanes instead).

Left for a human to check: the merits' points where the page and our
English differ (above).

No page: none. Every entry's text is on mafatih.duas.co.

### Review of the (2026-12-05, night) sections

The sixteen sections above were read by two independent Urdu reviewers
(opus), who found no shifted alignment. Their fixes supersede the "kept
as printed but loose" lists there: E3 5 (a doubled "اپنی رحمت"), G7 46,
AI16 2, 40, AI4 15, B1 19, AC2 20, 23, AI11 14, E136 11, AI5 6, AP12 21
and AG2's merits paragraphs 8 and 25. The blanks stand; the reviewers'
questions are on the owner's review list (`docs/ZIYARAT_GUIDE_REVIEW.md`,
"Session 33").

### Urdu for G26, G29 and B3 18 (2026-12-11)

The last small guide-linked entries without Urdu verses, from the Urdu
Mafatih (`web_source.py duasco`), joined row by row into our segments:

- G26 (supplications after the ziyarat): 1, 3, 5, 7 from
  `dua-after-ziarat-imams` rows 1-18, 19-29, 30-32, 33-47; 10 (the short
  dua for Imam al-Mahdi) from `ramadan-night23-dua` rows 23-30, without
  its "فلان بن فلان" and row 24's doubled "اپنے ولی" (the page's own
  pointer for this dua); 12 (an incipit ending in "...") is the opening of
  AG2 46's reviewed Urdu. Merits from the page's prose (Ibn Tawus, al-Mufid,
  al-Nuri's Najm al-Thaqib), divided as our English is; the al-Mufid line
  follows our English ("added the second supplication after the farewell
  words"; the page: after «بِالْجَمِيْلِ تُشِيْرُ»).
- G29 (graves of the believers): 2, 5, 8, 11, 14, 19 from `ziarat-quboor`
  rows 1-2, 3-6, 8-18 (row 7, the basmala, is not in our Arabic), 19-20,
  21-25, 26-32. Merits: our English's ten paragraphs from the page's
  prose, with our English's labels (the tab labels' Urdu); "امام کا ظم"
  written "امام موسیٰ کاظم (ع)"; the Fuzayl paragraph follows our English
  where the page differs (all horrors made easy, not "no fear will touch
  him"); "انسانوں" for الخلق written "مخلوق", as our English has it.
- B3 18 (the verses before entering): `ziarat-imams-adaab`'s five couplets
  (its rows 1-5), one sentence each.

Fixes to the page's wording: G26 1 "تو بھی سوال کرتا ہوں" read "تو میں
سوال کرتا ہوں"; its second clause "اگرچہ" (the Arabic «وَاِنْ») read "اور
اگر"; 3 «حَاشَاكَ» as "تجھ سے بعید ہے" (the page "ایسا نہ ہو"); 5 «قَالٍ»
"بیزار" (the page "جھگڑالو"); 7 «تَلَافَنِيْ» "میری دستگیری کیجیے" (the
page "مجھے بچائیں") and «اَسْاَلِ اللّٰهَ فِيْ اَمْرِيْ» "میرے معاملے میں
... سوال کیجیے"; G29 19 «جَافِ الْاَرْضَ عَنْ جُنُوْبِهِمْ» "زمین کو ان کے
پہلوؤں سے کشادہ رکھ" (the page "خالی کر دے", which inverts it); 14
«غُرْبَتَهٗ» "غریب الوطنی" (the page "تنہائی", which it then repeats for
«وَحْدَتَهٗ»); 11 «وَلِّهِمْ مَا تَوَلَّوْا» "انہیں انہی کا ساتھی بنا جن سے
انہوں نے دوستی رکھی" (the page "ان کے دوستوں کو دوست رکھ", another
meaning). Imam al-Mahdi's honorific in G26 10 is "(عج)".

An independent Urdu reviewer (opus) read every new segment and the merits:
no misalignment; its fixes are in (G26 1 «بِوَجْهِكَ» "کے ساتھ", «اَوْلَاهُمْ
بِكَ» "تجھ سے سب سے زیادہ قریب", the closing «رَحْمَةً مِنْكَ» clause; G26 7;
G29 11, 14 and 19 «وَحْشَة» "وحشت"; B3 18 "حرم کے دیار" for "حرم سرا").

Left for a human to check: B3 17 calls these verses al-Sakhawi's; the
Urdu Mafatih introduces them as "یہ اشعار" and gives al-Sakhawi's as the
next three («هَا عَبْدُكَ وَاقِفٌ ذَلِيْلٌ ...»), which B3 does not have
(on the review list).

### Gujarati from mafatihuljinan.org's ziyarat pages: Samarra, Madinah, Iran and the rest (2026-12-11)

The site's 34 `ziyarat-gujarati/…` pages (listed in its
`wp-sitemap-posts-ziyarat-gujarati-1.xml`) were not surveyed before this
run. Read and divided the same way as "the most recited" above, filling
only empty segments. Legacy-font slips were fixed throughout: મલ્લૂક,
હજત/ગુજ્જનોના, બન્હા/બત્લા, અબ્દુિલ્લાહ, છું./૯. for હ., અન્ય/અથ for અય,
હેમત, ખાનૂન, ખુત્તુદી, મહઘૂર, રફૂલો; ઈમામ/ઈબ્ને/ઈલ્મ became ઇ-.

| uid | Page | Segments |
| --- | --- | --- |
| G70 | ziyarateimamalinaqia-s/ | all 25 |
| AL5 | same page | 21-41 except 36 (زين الابرار is not on the page) |
| G71 | ziyarateimamhasanaskaria-s/ | all 31 |
| AL6 | same page | 1-4, 6-30 |
| G72 | ziyarateimamzamanaa-s/ | 25 of 26 |
| G66 | ziyarateimamjafaresadiqa-s/ | 11 of 12 |
| G65 | ziyaratimammohammadbakir/ | all 11 |
| G73 | ziyaratejanabezainabsa/ (row 7 from Umm Kulthum's page) | all 21 |
| G50 | ziyarathazratrasoolekhudaa-s/ | all 15 |
| AP8 | Fatimah bint Asad's page | 154-192 (her tab, every verse) |
| AJ2 | ziyaratejanabesalmanefarsia-s/ | 1-13 |
| AE3 | ziyarateimamalirezaa-s/ | 120-125, 175-183, 355, 357, 392-397, 399 |
| G79 | Abu Talib's page (a shorter form) | 0-2, 4-5 of 29 |
| AQ5 | Khadijah's page (a shorter form) | 3, 6, 16-17 of 26 |

- Not used: Sakina's and Umm Kulthum's pages (no entry in the corpus,
  but Umm Kulthum's row 7 completes G73 6, cut off on Zainab's page);
  Zayn al-Abidin's (G64 already complete); Imam Reza's also matches G68,
  already complete; the Prophet's page shares only scattered lines with
  AP2/AP5.
- The Askari page prints some lines as transliteration and Gujarati
  without Arabic; read against our Arabic and placed in order.
- Blank: G66 10 and G72 10 (fused into the row before); AL6 5, AE3
  398 (the page's Arabic differs: متوافرة for مترادفة).
- Our own wording: AJ2 9 «અમીરૂલ મોઅમેનીનના દોસ્ત» (the row is cut off);
  AE3 181 and 357 «ખુલૂસ સાથે» (مخلصا); G72 16 «અને મારા મૌલા», 22 «દીનમાં»;
  G73 9 «પરહેઝગાર».
- Meaning fixes: G71 26 «ઈલ્મો નઝરથી» -> «યકીનમાં»; G71 16 and AL6 20 add
  the Messenger (وصي رسول الله); G71 2 singular (حجته); G73 17 المأسورة
  «કેદ કરવામાં આવેલી»; AP8 167 drops the page's «વહીના», 192 «મને» ->
  «અમને»; G65 10 «ન મોકલી» -> «મોકલી હોય»; AE3 397 «કામિલ».
- Small Arabic differences adapted: G79 2 drops «મદદગાર»; AQ5 3 drops the
  سيدة نساء العالمين epithet; G72 8 drops the page's extra salam.

### Gujarati from mafatihuljinan.org's ziyarat pages: Iraq (2026-12-11)

Pages under `ziyarat-gujarati/`, parsed with `web_source.py mafatihuljinan` and aligned with `deck_source.py align`. Every segment was read against our Arabic. Where one row covers two segments, its Gujarati is divided at the Arabic clause boundary, and Gujarati word order sometimes moves the verb into the second segment. The page's Bismillah and closing salawat rows are not used. Legacy-font slips are fixed: ખુસ્જીદ → ખુશનૂદ, ખુલ્તુદી → ખુશનૂદી, ઈમ્બ્લાસ → ઇખ્લાસ, મલ્લૂક → મખ્લૂક, હજ્જત → હુજ્જત, ઝબ્ડ → ઝબ્હ, મતબેદો → મતભેદો, ઈન્તુહાઈ → ઇન્તેહાઈ, અસ્ફાબે તત્ઝીર → અસ્હાબે કિસા. Spelling follows the gu files (ઇમામ, ઇબ્ને, ઇઝ્ઝત, રસૂલ, આપ for તમે).

| uid | Page | Segments |
| --- | --- | --- |
| G62 | ziyaratefarzandanejanabemuslima-s/ | all 23 |
| G61 | ziyaratejanabehaaniibneurwaah/ | 1-18 (0, 19, 20 already in the app) |
| G60 | ziyaratehazratmuslima-s/ (the short form) | 10-18, 68-70, 93-100 |
| G59 | ziyaratejanabehura-s/ | all 17 |
| G58 | ziayaratejanabehabibibnemazahira-s/ | all 10 |
| G5 | ઝિયારતે-હક્કુલ-।-જદીદ/ | all 32 |
| AH2 | ziyarateimammusakaazima-s/ | 148-167 |
| AH5 | ziyarateimammohammadtakia-s/ | 73-80, 84-106 |
| AG14 | ziyarat-e-warisa/ | 67-111, 145-153, 163-175, 178 |
| G51 | ziyaartameerulmoamenin/ | 18 of 22 |
| G53 | ziyaarthazratimamhasan/ | all 11 |

- Our own (completions or corrections): G62 15-17 (بحقكما, الأوصياء, which the page drops); G60 12 (المرسلين); G58 1 (Fatimah, which the page drops); G5 4 (كلمة المحمود; the page has «વખણાયેલ મલ્લૂક»), 7 «મસ્તૂર» → «મશહૂર» (المشتهر), 16 (our Arabic has no السلام here), 26 (the opening «I ask you, O my master»), 31 «તું» → «તે» (إنه); AH2 161 (حقا); G51 «હદોથી આગળ ન વધ્યા» (the page says «respected Allah's limits»); G53 0 بقية المؤمنين («saver of the believers» → «the believers' remnant»).
- AG14: the page has extra Arabic (وابن الشهيد in 149, «અલ્લાહના વલી» in 73), which was dropped. Its rows 56-61 (al-Abbas) are not in AG14.
- Blank: AH5 81-83 (the page has no سر الله or ضياء, and gives سناء as «નિશાની»); G60 19; G51 2 (the page's Arabic is الشهيد), 10 (باب المقام as «Paradise's door»), 15 (fused into 14), 18 (the page's Arabic is أقمت where ours is أتممت).
- Not done: AK5 (open MT PR #498): the Amir al-Mu'minin page is AK5's third ziyarat, rows 2-19 = segments 232-258; usable as they stand 232, 233, 235-240, 242, 245-249, 251-258 (236 needs «રસૂલના વસી» completed, row 6 is cut off); not 234 (الشهيد for الرشيد), 243 (حجة الله على الأنام for حجة الخصام), 244 (باب المقام), 250 (fused into 249). G69 also matches the Imam al-Taqi page and is not done.

### Review of the two (2026-12-11) Gujarati sections

Each section was read by its own independent Gujarati reviewer (opus): no
shifted alignment, no decode slips left. Their fixes supersede the lists
above: G5 0 «હક્કે જદીદ (તાજા હક)» (the Imam is the new truth; «તમામ થનાર»
was Urdu), 11 «તેજ તલવારના માલિક ... માથા ચીરનાર» (صمصام is any sharp
sword), 12; G60 100; G62 1, 13-14 (the superlatives); AG14 99 أعلام
«નિશાન»; G73 6, 9, 15 «સિદ્દીકા», 18; G70 1 and AL5 24 الثاقب «ચમકતું
નૂર»; G71 14 and AL6 18 فرج; AE3 124; G50 9 ربك; G72 9; AP8 160 (third
person), 164; AL6 1, 2, 4 filled from the page's row 2 (as G71 0-1). The
reviewers' questions are on the review list (`docs/ZIYARAT_GUIDE_REVIEW.md`,
"Session 34").

### The restored calendar pages: AA24, T1, T3, U1 (2026-12-22)

These have no Arabic verse, so without a translation they are blank outside
English and French. Every segment and the merits are in Urdu, Persian,
Arabic and Gujarati; the titles of all 15 restored calendar entries are in
every language, French too. AC5's merits have the new line on 7 Dhul Hijjah
in Urdu, Persian, Gujarati and French (its Arabic merits are not translated).

- **Persian and Gujarati** are MT from our English, checked against the
  Arabic Mafatih (alseraj.net).
- **Urdu** takes its wording from the Urdu Mafatih where the instruction is
  the same, put in the app's "کریں" form and in our English's order; the rest
  is MT. Pages: https://mafatih.duas.co/ramadan-day6 (AA24),
  /rabi-awal-1to14 (T1), /rabi-awal-17 (T3), /rabi-sani (U1), /zilhajj-day7
  (AC5). The verse in T1's merits (2:207) is the app's Quran translation.
- **Arabic** follows the wording of the Arabic Mafatih (alseraj.net) where
  our English has the same sentence; the rest is MT.
- ramadan-day6 prints the year of the allegiance as 102; it is AH 201, as
  our English has it. On the 9th of Rabi al-Awwal, the page's claim about
  the death of Umar ibn Sa'd is left out, as in our English.

### The restored rites, taweez and calendar entries, all four languages (2026-12-22)

I42, I45, I46, I48, I50, I59, I71, I73, I84, I89, I91, I102, I114, AA36,
AA41, AA42, AA44, AA45, AD1, AD5, S3, S6, X12, X17 and X18, every segment,
title and merits note (AA36, AA41, AA42 and AA44 have no merits), and the
paragraph since added to the merits of I78 and E81. Quran verses are the
app's own translation in each language.

**Urdu** is mostly the published Urdu Mafatih on mafatih.duas.co, aligned by
hand; the gaps are machine translation.

| uid | Page(s) on mafatih.duas.co | Machine |
| --- | --- | --- |
| I42 | taweez-toothache | some merits |
| I45 | taweez-qolanj | |
| I46 | taweez-deafness, taweez-swelling, taweez-dahdar | some merits |
| I48 | taweez-childbirth | |
| I50 | taweez-fever, taweez-dysentery, taweez-farting, taweez-bars | |
| I59 | protection-from-jinns, taweez-epilepsy | parts of the merits |
| I71, I73 | duas-hajaat-1; duas-hajaat-3 | |
| I84 | qunoot-imam-hussain | |
| I89 | suras-ayas-merits-p1 | |
| I91 | misc-purpose-duas | merits |
| I102 | aqeeqa | 5, 6, 23, 27, parts of the merits |
| I114 | muhtazar, ghusl-kafan, wasiyyat, namaz-janaza, tashee-janaza, burial, talqeen, death-prep | a few instructions, parts of the merits |
| AA36, AA41, AA42, AA44 | ramadan-night24, -night28, -night29, -night30-dua | |
| AA45 | ramadan-day-last | |
| AD1 | shawal-night1 | |
| AD5 | eidfitr-khutba1, eidfitr-khutba2 | |
| S3 | safar-day3, safar-day1 | one line on the poet |
| S6 | safar-day28, safar-day7, safar-day-last | some merits |
| X12 | rajab-night15, rajab-day15 | |
| X17, X18 | rajab-night27; rajab-day27 | some of X18's merits |
| E81 (new paragraph) | dua-better-memory | a few phrases |
| I78 (new paragraph) | none | all |

- Tab labels are ours. The woman's talqeen (I114, 181-238) is the man's
  published text put into the feminine: no published Urdu was found.
- The published Urdu was corrected where it contradicted its own Arabic or
  our text: I50, I73, I84, I102 (the midwife), AA36-AA44, AD5 (heavily; the
  zakat measure is a صاع), S6's couplets, X12, X17, X18.

**Persian** is machine translation; no published Persian Mafatih was
reachable. AA36, AA41, AA42 and AA44 follow the wording of AA33 and AA38 for
the formula they share, and lines whose Arabic is elsewhere in the app reuse
that Persian. **Gujarati** is machine translation, with the same reuse.

**Arabic** (instructions, labels, titles and merits only) mostly shortens the
Arabic Mafatih on alseraj.net. Our own wording: I48, I50, I59, I84, the
instruction in AA36, AA41, AA42 and AA44, I114's notes on the woman's
talqeen, and parts of I45 and I46.

The forty believers' words in I114's merits are al-Kafi's (vol. 3).

Each language was then read whole against the Arabic and English by an agent
that had not written it. No native speaker has read them.
