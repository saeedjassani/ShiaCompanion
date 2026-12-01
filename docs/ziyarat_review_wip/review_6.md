# Review slice 6: Translations (docs/ZIYARAT_GUIDE_REVIEW.md, "## Translations")

Local copy of the Urdu Mafatih (mafatih.duas.co, 146 pages: all ziyarat sections, Kufa/Sahla mosques, weekly aamal, Masoomeen namaz) scraped to text for counting.

### Translations
- FIXED  | Urdu Jamkaran tahiyyat label | Urdu Mafatih writes «نماز تحیت مسجد» 3 times (Sahla, Madina mosques, Mada'in) to «تحیۃ المسجد» once; the guide's tips (5) and the Persian label already do. Guide label `site.jamkaran_mosque.ziyarat.0.label` and F41 0, 1 and AI15 49 now say «نماز تحیت مسجد».
- CLOSED | Session 9, Gujarati | Re-read in this pass: AH2's two labels and 16 instruction lines and the Kazimayn guide keys (`site.kazimayn_shrine.*`, `plan.kazimayn_haram.*`) are correct, idiomatic and in the corpus's wording (રોઝા, પઢો, ઝિયારતની બે રકાત, સૈયદ ઇબ્ને તાઉસ / શૈખ મુફીદ મુજબ); the one open point, ઇમામ/ઈમામ, is settled below.
- FIXED  | Session 11, Urdu and Persian: the soil | Urdu now says خاک شفا: the Urdu Mafatih's chapter is «خاک شفا کے فوائد» (خاک شفا 11 times, تربت never), and in Urdu تربت mostly means the grave (as G11 102 and Y7 17 use it). Changed: AG21 labels/lines 0, 1, 10, 11, 12, 18, 21, 22, 26 and its merits' link to I11, B1 34's link text, R1 10's gloss, and the index titles of I11 and AG21. Persian keeps تربت, the standard Persian word (Ansarian's Mafatih: «آداب تربت امام حسین»). Left alone: Urdu I7 16 (تربت = a prayer tablet), G11 102 and Y7 17 (= grave).
- FIXED  | Session 11, Arabic «برواية الشيخ الكفعمي» | Now «إذن الدخول كما أورده الشيخ الكفعمي» and «… كما أورده العلامة المجلسي» (both compilers recorded the form; matches ur «سے منقول», fa «به نقل», gu «નકલ થયેલ»): ar B6 0, 24 and guide `site.sardab_al_ghayba.ziyarat.0.label`, `plan.samarra_haram.sardab.ziyarat.0.label`.
- CLOSED | Session 11, Arabic «تربة قبره (تربة الشفاء)» | The note sits on Imam Husayn's shrine, so «تربة قبره» is unambiguous; «تربة الشفاء» is the Arabic sources' own name and parallels ur/fa «(خاک شفا)»; «التربة الحسينية» would add nothing.
- CLOSED | Session 11, B6.13 | Keep: the (ع) inside the quoted name tells the reader to add the salutation, as the English line does; all four languages agree.
- FIXED  | Session 11, Gujarati ઇમામ / ઈમામ | Standardised on ઇમામ, the standard Gujarati spelling (Arabic loans take initial short ઇ: ઇસ્લામ, ઇનામ, ઇમારત) and what the reviewed UI text already used everywhere (guide gu.json 394, app_gu.arb 6, events gu.json 101, zikr index, 0 ઈમામ). One exact pass ઈમામ -> ઇમામ over `assets/zikr_i18n/gu/*.json`: 717 occurrences in 199 files (incl. derived forms ઇમામો, ઇમામે, ઇમામત...; six Quran surah files A4, A6, A10, A21, A25, A36 among them). No ઈમામ left in assets/ or lib/l10n.
- CLOSED | Session 13, Persian AP12 25 مسجد ردّالشمس | Both names are attested and each place follows its own source: AP12 follows the Mafatih (Urdu Mafatih, Madinah mosques: «مسجد فضیح ... اس کو مسجد رد شمس بھی کہا جاتا ہے»; Urdu AP12 25 says the same), the guide's tip follows its English «Masjid al-Fadikh (Masjid al-Shams)», the name in Samhudi's Wafa al-Wafa.
- FIXED  | Session 13, Gujarati Mubahalah | Standardised on મુબાહલા (closest to مباهلة; already in AC21 8, the index title of AC21 and the two events): gu AC22 1 (twice, મુબાહિલા -> મુબાહલા) and AP12 27 (મુબાહેલામાં -> મુબાહલામાં).
- CLOSED | Session 13, Gujarati AP5 257's "desert" | Keep ખુલ્લા મેદાન: the corpus's own word for the same instruction (F11 'કોઈ ખુલ્લા મેદાનમાં જાઓ', AD4's Eid prayer 'ખુલ્લા મેદાનમાં'); સહરા is an Urdu loan fewer Gujarati readers know.

### Session 18, batch 17's titles and labels
- FIXED  | Hajar's honorific | Guide aligned to AQ8's title, as every other "Lady X" burial name in the guide carries (s.a.): `site.masjid_al_haram.buried.ismail_and_hajar.name` en «Lady Hajar (s.a.)», ar «والسيدة هاجر (ع)» (Arabic's convention for women: Aminah, Khadijah, Hakimah all (ع)), fa «حضرت هاجر (س)», ur «حضرت ہاجرہ (س)», gu «જનાબે હાજરા (સ.અ.)».
- CLOSED | (r.a.) for women and pairs, Persian (ره) | Keep: Persian uses (ره) as the abbreviation of رحمة الله علیه/علیها/علیهما alike; the Persian files never use (رض) (11 (ره), 5 (رح), 0 (رض)), and the guide's Persian burial names for Halimah and for Aqil/Abdullah carry none. Arabic and Urdu (رض) follow their own conventions.
- CLOSED | Arabic AQ8 title «...في حجر إسماعيل» | Keep: «حجر إسماعيل» is the place's standard Arabic name (and the Persian/Urdu titles say the same); «الحِجر» alone is less clear to a reader.
- FIXED  | Arabic AP18 0 | Now «عند قبور بنات النبي (صلى الله عليه وآله) في البقيع اقرأ هذه الزيارة رجاءَ ثوابها:» (the old «قل رجاءً لثوابها» had no antecedent for the pronoun; matches fa «به امید ثواب آن، بخوان»).
- FIXED  | Arabic مئة/مائة | Standardised on مئة (the modern recommended spelling, a slight majority already, and the guide's): one exact pass مائة -> مئة over `assets/zikr_i18n/ar/*.json`, 34 occurrences in 24 files (AA19 AA26 AA29 AA34 AA4 AD4 AI16 AK6 E113 E89 F11 F26 F3 F41 F47 F48 F50 F63 I23 I32 I33 R1 R6 Y9; incl. المئة, ثلاثمئة, خمسمئة, سبعمئة).
  (and F63 2, 5 «مائتي مرة» -> «مئتي مرة», 2 more.)
- FIXED  | Urdu "100 times" | Standardised on سو مرتبہ, as the Urdu Mafatih writes it (26 times, «۱۰۰ مرتبہ» once): regex pass `100 مرتبہ` -> `سو مرتبہ` (not after another digit) over `assets/zikr_i18n/ur/*.json`, 61 occurrences in 25 files (AA3 AA30 AA46 AC11 AG2 AH2 AK19 D3 D4 E142 E79 F2 G4 I17 I20 I29 I67 J6 J8 P1 R9 X1 X14 X5 Y9); F2's «درج ذیل 70 یا 100 مرتبہ» became «درج ذیل ستر یا سو مرتبہ». Other counts are left to the digits question below.
- FIXED  | Urdu AG5 194 | Now «کسی معاملے میں اللہ سے طلب خیر کرنا چاہیں تو امام حسین (ع) کے سرہانے کی طرف کھڑے ہوں اور کہیں:» - «طلب خیر» is the Urdu Mafatih's own term for this istikhara (Karbala haram aamal, item 6).
- CLOSED | Urdu AP21 رضاعی ماں | Keep: the guide's note says «دایہ (رضاعی ماں)»; title and guide agree.
- FIXED  | Urdu AQ8 0 | Now «خانۂ کعبہ کے پہلو میں واقع حجر اسماعیل میں یہ پڑھیں:» (two bare locatives in a row read as two places).
- FIXED  | Gujarati ઇમામ in AH9/AK15 | Settled by the ઇમામ pass above.
- FIXED  | Gujarati "head side" સરહાના / માથા તરફ | Standardised on માથા તરફ, plain Gujarati and the zikr files' wording (~22 lines: AC3, AE3, AE19, AG2, AG5, AH2, AK5, G75...); સરહાના is an Urdu loan. «સરહાના તરફ» -> «માથા તરફ» in all 12 guide strings (gu.json: `site.imam_ali_shrine.tips.2`, `site.imam_ali_shrine.ziyarat.6.note`, `plan.najaf_haram.ali_tomb.ziyarat.5.note`, `site.imam_husayn_shrine.tips.1`, `.tips.2`, `.ziyarat.8.note`, `.ziyarat.22.label`, `site.abbas_shrine.tips.2`, `plan.karbala_haramayn.husayn_tomb.ziyarat.4.note`, `.ziyarat.5.label`, `site.imam_reza_shrine.tips.0`, `site.masuma_shrine.buried.ayatollah_borujerdi.note`) and AG5 193 («માથા તરફ ઇસ્તિખારા»).
- CLOSED | Gujarati AQ8 29 «સવાબ ... હદિયો કરો» | Keep: «હદિયો/હદિયા કરો» is the corpus's phrase for gifting a reward (21 times; e.g. the guide and AC/AG files); «બક્ષો» is used for forgiving.

### Session 20, batch 19's titles, labels and guide keys
- CLOSED | "Ziyarat of the Seven Hadith" | Keep: «زیارت هفت حدیث» is the established Persian name (Tasnim news, beytoote.com, Sahifa-ye Razaviyya), so Urdu/Gujarati borrowing it is natural; Arabic has no established name and «زيارة الأحاديث السبعة» says it plainly.
- CLOSED | Lady Aminah's honorific (Arabic (ع)) | Keep: the Arabic files give revered women (ع) throughout (Khadijah, Hakimah, Hajar, Aminah) and never (س).
- OPEN   | Abdullah ibn Abd al-Muttalib's honorific (AP22 title) | The guide gives Abd al-Muttalib and Abu Talib (a.s.)/حضرت, AP22's title gives his son none in any language. Add it? Recommend: yes - English title "Ziyarat of Hazrat Abdullah ibn Abd al-Muttalib (a.s.), Father of ..." (assets/zikr.json + assets/zikr/AP22) and حضرت ... (ع) / હઝરત ... (અ.સ.) in the four index titles, matching his father in the guide; the Urdu of G78 11 and now AE17 9 already write «محمد (ص) بن عبد اللہ (ع)».
- CLOSED | Persian digits | No pass needed: `ZikrDocumentTranslation.fromJson` runs every segment and merits through `AppLanguage.nativeDigits` (lib/services/zikr_translations.dart), so ASCII digits in fa/ur/ar/gu overlays already show as ۰-۹ / ٠-٩ / ૦-૯. The mix in the files is invisible to readers.
- CLOSED | Fakhkh, Imam al-Jawad's saying | Keep: the Arabic quotes the saying's own known wording; a Persian paraphrase is fine for a note.
- CLOSED | Added glosses (تحت الحنک in ur/fa B1 33; અલ્લામા in gu AE19) | Keep: تحت الحنک is the standard name for the turban's tail, and the guide already calls Majlisi અલ્લામા.
- CLOSED | Urdu/Arabic A116 link text توحید vs اخلاص | Keep: each link translates its English line (≈190 "al-Tawhid/Tawheed", 26 "al-Ikhlas"); both are the surah's standard names (Urdu Mafatih: توحید 30, اخلاص 4).
- FIXED  | Gujarati સૂરએ ફાતિહા vs ફાતેહા | Standardised on ફાતેહા, the surah's own title in the app (gu index A5 «૧: સૂરતુલ ફાતેહા», which the Quran screens show), app_gu.arb (3) and the guide (8): pass ફાતિહા -> ફાતેહા over `assets/zikr_i18n/gu/*.json`, 166 occurrences in 76 files (AA15 AA22 AA23 AA25 AA26 AA29 AA34 AA46 AB1 AB3 AC11 AC18 AC7 AD2 AD4 AG2 AG5 AH2 AI12 AI3 AI5 AK6 C15 C16 D4 D6 D8 F10 F11 F26 F3 F40 F41 F45 F46 F5 F50 F51 F52 F53 F6 F60 F62 F63 F65 F9 G29 G83 I105 I21.5 I21 I22 I23 I38 I44 I60 I7 I9 J7 J9 K2 M2 P1 Q2 R1 R6 R9 W1 W3 X10 X11 X5 X7 Y5 Y6 Y9).
- FIXED  | Persian آیة الکرسی / آیت‌الکرسی / آیةالکرسی | Standardised on «آیت‌الکرسی» (with ZWNJ; the Persian title of A4 in the index and standard Persian spelling): regex `آیة ?الکرسی|آیت ?الکرسی` -> `آیت‌الکرسی` over `assets/zikr_i18n/fa/*.json`, 40 occurrences (28 آیة الکرسی, 9 آیةالکرسی, 3 آیت الکرسی).

### Session 21, the independent reviews of batch 19's translations
- FIXED  | English Quran 28:27 | "you will find me to a righteous person" -> "you will find me to be a righteous person" in assets/zikr/A32 and its copy in assets/zikr/B1 (Qarai's sense; "be" was dropped). Not a translation string.
- FIXED  | Gujarati Quran «નથા», «શાક્ષિ» | Typos of the decoded Gujarati Quran: «નથા» -> «નથી» before punctuation/space (4: A26, A32 ×2, B1) and «શાક્ષિ»/«શાક્ષી» -> «સાક્ષી» (23: 7 શાક્ષિ(એ) + 16 શાક્ષી(ઓ/ને)) in A104 A28 A32 A33 A45 A49 A50 A54 A6 A63 A89 B1. Standard spelling સાક્ષી already appears 122 times.
- OPEN   | Gujarati Quran 28:28 «સચ્ચાઈ» (A32, B1 copy) | «મારા પર કોઈ જાતની સચ્ચાઈ થવી ન જોઈએ» ('truth') for «فَلَا عُدْوَانَ عَلَيَّ» makes no sense; probably a decode slip for «સખ્તાઈ» (the same Quran says «મારા પર સખ્તાઈ» in A20), but the printed Quran was not seen. Recommend: «સખ્તાઈ» (or «ઝ્યાદતી»), after checking the printed Gujarati Quran if one is at hand.
- CLOSED | Digits in Urdu/Gujarati zikr instructions | Same as the Persian digits item: the loader shows native digits whatever the file has; no rule or pass needed.
- CLOSED | Gujarati farewell «(Imam)ને વિદાય આપો» | Keep the house style: 17 lines use it consistently and it mirrors the community's Urdu «امام کو وداع کرنا»; «વિદાય લો» stays where the traveller takes leave of family (B1) or as G31/G75 have it.
- FIXED  | Arabic guide labels «الزيارة من …» | Now the indefinite «زيارة من الكتاب العتيق الغروي», «زيارة من روضة الأذكار», «زيارة من تحفة الزائر للمجلسي» (one of several ziyarats at the shrine, not "the" ziyarat): `site.imam_reza_shrine.ziyarat.12/13/15.label` and `plan.mashhad_haram.reza_tomb.ziyarat.7/8/10.label`.
- FIXED  | Arabic B1 61 «صلاة مقصورة (صلاة القصر)» | Now Mafatih's plain «وبعد كل صلاة مقصورة قل ثلاثين مرة:».
- CLOSED | Arabic AE19 438 (عج) beside 439 (عجل الله فرجه) | Keep: the Arabic files abbreviate in labels and titles ((عج) 71, (ع) 779) and spell out in instruction sentences ((عليه السلام) 356, (عجل الله فرجه) 16); 438 is a label, 439 a sentence.
- FIXED  | Persian I9/A4 link texts | آیت‌الکرسی unified (above); the bare I9 links «[تسبیح حضرت زهرا](I9)» (14) and «[تسبیح زهرا](I9)» (1) -> «[تسبیح حضرت زهرا (س)](I9)», the form with the corpus's honorific. Links that translate "the famous tasbih"/"Fatimah al-Zahra"/"common taqibat" keep their wording.

### Session 21, Urdu from the Urdu Mafatih
- CLOSED | AG21 merits, "seven times for each bead" | Keep the published Urdu (استغفار): the Arabic «ففي كل حبة منها سبع مرات» does not name what is counted, and the sentence's subject is istighfar; the Urdu is the Mafatih's own text. (The English "glorified" is one reading; a neutral English "counted seven times for each bead" would fit both - for the English owner.)
- FIXED  | AH2 31-33, (ع) after every kunya | One (ع) after each Imam's name, not after the kunya, as 30 and 34 do: 31 «اے ابو محمد علی (ع) ابن الحسین (ع)», 32 «اے ابو جعفر محمد (ع) بن علی (ع)», 33 «اے ابو عبد اللہ جعفر (ع) بن محمد (ع)».
- CLOSED | AH2 38 «اللہ سب سے بڑا ہے» | Keep: the corpus's standard rendering of اللہ اکبر.
- FIXED  | AH2 195 (شُكْرًا شُكْرًا) left empty | Filled «شکر ہے، شکر ہے», the Urdu Mafatih's own rendering of the same phrase (Imam al-Jawad's ziyarat page, item 21). New segment in an existing structure (no rebase).
- CLOSED | AG21 29 and 42 left empty | Leave empty: the page's renderings are wrong (غاشم as «فریب کار»; حجزتُ as a request), and the Urdu policy is the page's text or nothing (Arabic shows alone). If the owner wants them filled later, drafts: 29 «ہر ظالم اور رات کو آزار پہنچانے والے کے شر سے», 42 «میں نے آسمانوں اور زمین کے پیدا کرنے والے کے واسطے سے دشمنوں کو خود سے روک دیا».

### Session 22, Urdu from the Urdu Mafatih: AL8, AL9, AE17, G78
- CLOSED | AL8 13 and 14 left empty | Leave empty: the page makes روح الله Jibra'il and reverses who sought the bond, against our Arabic and merits; the Urdu policy is the page's text or nothing.
- CLOSED | AL8's merits not translated | Nothing to translate from: the page has only the line on where her tomb is, not the Kamal al-Din account; merits stay hidden in Urdu as in every untranslated entry.
- FIXED  | G78 2, 4, 6 (takbir/tasbih/tahmid) left empty | Filled with the corpus's standard renderings (D3's Tasbih al-Zahra 9/11/13; AH2 38): 2 «اللہ سب سے بڑا ہے», 4 «اللہ پاک ہے», 6 «تمام تعریفیں اللہ کے لیے ہیں».
- FIXED  | AE17 merits "Rijal al-Kashshi" | English now "Rijal al-Najashi", as the Arabic Mafatih and the Urdu Mafatih page («رجال نجاشی») say (assets/zikr/AE17). The Urdu already followed Najashi.
- CLOSED | G78 14 English was a transliteration | Already fixed by another pass: segment 14 now reads "Peace be upon both of you, O grandsons of the Prophet of Mercy ...".
- FIXED  | Arabic صِفْوَةِ (AE17 1) | Now صَفْوَةِ, as the Urdu Mafatih page for Abd al-Azim prints it («اٰدَمَ صَفْوَۃِ ﷲِ») and as AL9 1 and G78 8 have it.
- FIXED  | Arabic AE17 27 رَسُولِ without sukun | Now رَسُوْلِ (the file's own spelling everywhere else).
- CLOSED | Stray "." ending AE17 27 and 49 | Keep: a verse-final full stop is the corpus's common style (818 Arabic lines end with one).
- CLOSED | AE17 40 lacks وَبِهٖ رَاضٍ | Keep: Abd al-Azim's own page in the Urdu Mafatih ends that verse at «مَا ٲَتٰی بِہٖ مُحَمَّدٌ» (item 46); only Lady Masuma's (AL9/G78) adds «وَبِہٖ رَاضٍ».
- CLOSED | Short merits phrases written from our English (AL9, AE17) | Fine: they are linking phrases faithful to the English, and the reviewer read them.
- CLOSED | AE3 313 rebuilt from the page's own words | Keep: same method as 117-118, and it gives the Arabic's sense (وتتوب as a statement); blanking would hide a correct line.
- OPEN   | Al-Jawadiyya (54 verses) has no Urdu | Not on mafatih.duas.co. Recommend: leave hidden in Urdu and look for it in the next published-translation run (item 3), not draft it.
- CLOSED | AE3 merits where the page disagrees with the English | The English is right and the Urdu follows it: Imam al-Jawad's «ألف ألف حجة» is a million (the page's لاکھ is a slip), the Mafatih's date is «بیست و سوم ذی‌القعده» (23rd; the page's تیسویں is a slip), بقعہ/قبہ is immaterial. The two bits rendered from the English are faithful.
- FIXED  | AE17 6, 9, 10, 27 carry no (ص)/(ع) | Honorifics added as in G78's Urdu of the same ziyarat (and the corpus's normalisation of ؑ/ؐ): AE17 1-6, 9-20 and 27 (19 lines; see the list below).
- FIXED  | AE3 Arabic stray U+06DF and kasra on the wasla | All three now plain «ال»: «مُحَمَّدٍ الصَّادِقِ» (one line), «الْعَامِلِ بِاَمْرِكَ», «الصَّادِقِ الْبَآرِّ» (assets/zikr/AE3). Seg 19 «لِذٰلِكَ» was already changed by another agent; `source_check.py . AE3` now flags that line (+NOT IN SOURCE «فَاِنْ لَمْ اَكُنْ اَهْلًا لِذٰلِكَ ...») - the coordinator's baseline step should accept it.

## Counts
60 verdict lines: CLOSED 29, FIXED 28, OPEN 3 (Abdullah's honorific in AP22; Gujarati Quran 28:28 «સચ્ચાઈ»; Al-Jawadiyya's missing Urdu).

## Files changed
- Guide: assets/ziyarat_guide.json (1 English name), assets/ziyarat_guide_i18n/{ur,fa,ar,gu}.json
- Zikr English/Arabic: assets/zikr/A32, assets/zikr/B1 (English 28:27), assets/zikr/AE17 (English merits; Arabic 1, 27), assets/zikr/AE3 (Arabic, 3 lines)
- Urdu overlays: assets/zikr_i18n/ur/{F41,AI15,AG21,B1,R1,index,AG5,AQ8,AH2,G78,AE17}.json + the 25 files of the سو مرتبہ pass
- Persian overlays: 46 files of the آیت‌الکرسی / I9-link pass (A4 AC11 AC18 AC21 AC23 AC7 AD2 AI12 AI15 AI3 AL11 D4 D6 E87 E89 E94 F3 F41 F45 F46 F48 F51 F6 F65 F9 G29 I11 I21 I22 I24 I54 I67 I68 I69 I88 I9 J6 K2 R6 W3 X14 X15 X5)
- Arabic overlays: assets/zikr_i18n/ar/{B6,AP18,B1,F63}.json + the 24 files of the مئة pass
- Gujarati overlays: 199 files (ઇમામ pass), 76 files (ફાતેહા pass), AC22, AP12, AG5, and the Quran-typo files A104 A26 A28 A32 A33 A45 A49 A50 A54 A6 A63 A89 B1

## Structure changed (rebase needed)
None. No zikr segment was added, removed or split. (Overlay segments newly filled in existing slots: ur AH2 195, ur G78 2, 4, 6.) Note: AE3's Arabic changed in 3 lines without structure change; AE3 seg 19 (another agent's change) needs `source_check.py . baseline`.

## Translated strings changed
Bulk passes (pattern, count):
- gu `assets/zikr_i18n/gu/*.json`: ઈમામ -> ઇમામ, 717 in 199 files.
- gu `assets/zikr_i18n/gu/*.json`: ફાતિહા -> ફાતેહા, 166 in 76 files.
- gu Quran: «નથા» -> «નથી» before space/punctuation, 4 (A26, A32 ×2, B1); «શાક્ષિ»/«શાક્ષી» -> «સાક્ષી», 23 (A104 A28 A32 A33 A45 A49 A50 A54 A6 A63 A89 B1).
- gu guide `gu.json`: «સરહાના તરફ» -> «માથા તરફ», 12 keys (listed above under Session 18).
- ur `assets/zikr_i18n/ur/*.json`: `100 مرتبہ` -> `سو مرتبہ` (not after a digit), 61 in 25 files; F2 «درج ذیل 70 یا 100 مرتبہ» -> «درج ذیل ستر یا سو مرتبہ».
- ar `assets/zikr_i18n/ar/*.json`: مائة -> مئة, 34 in 24 files; F63 2, 5 «مائتي مرة» -> «مئتي مرة».
- fa `assets/zikr_i18n/fa/*.json`: `آیة ?الکرسی|آیت ?الکرسی` -> «آیت‌الکرسی» (ZWNJ), 40; «[تسبیح حضرت زهرا](I9)» (14) and «[تسبیح زهرا](I9)» (1) -> «[تسبیح حضرت زهرا (س)](I9)».

Single strings (file, key/segment: old -> new):
- ur guide `site.jamkaran_mosque.ziyarat.0.label`: «تحیۃ المسجد (۲ رکعت)» -> «نماز تحیت مسجد (۲ رکعت)»
- ur F41 0: «تحیۃ المسجد (2 رکعت)» -> «نماز تحیت مسجد (2 رکعت)»; F41 1: «تحیۃ المسجد کے طور پر دو رکعت نماز پڑھیں۔» -> «دو رکعت نماز تحیت مسجد پڑھیں۔»
- ur AI15 49: «پھر تحیۃ المسجد کے طور پر دو رکعت نماز پڑھنے کے لیے کھڑے ہوں۔» -> «پھر دو رکعت نماز تحیت مسجد پڑھنے کے لیے کھڑے ہوں۔»
- ur AG21 0: «شفا کے لیے تربت لینا» -> «شفا کے لیے خاک لینا»; 1: «تربت کا ایک ٹکڑا،…» -> «خاک شفا کا ایک ٹکڑا،…»; 10: «تربت پر [سورہ قدر](A101)…» -> «خاک شفا پر [سورہ قدر](A101)…»; 11: «تربت کھانا» -> «خاک شفا کھانا»; 12: «تربت صرف شفا کی نیت سے کھائیں…» -> «خاک شفا کو صرف شفا کی نیت سے کھائیں…»; 18: «بہتر ہے کہ تربت منہ میں رکھیں…» -> «بہتر ہے کہ خاک شفا منہ میں رکھیں…»; 21: «تربت کی تسبیح پر ذکر» -> «خاک شفا کی تسبیح پر ذکر»; 22, 26: «تربت سے بنی تسبیح…» -> «خاک شفا سے بنی تسبیح…»; merits: «([تربت امام حسین (ع) کی تسبیح](I11) دیکھیں)» -> «([خاک شفا کی تسبیح](I11) دیکھیں)»
- ur B1 34: «کچھ [تربت امام حسین (ع)](AG21) ساتھ رکھیں…» -> «کچھ [خاک شفا](AG21) ساتھ رکھیں…»
- ur R1 10: «(تربتِ حسین؛ …)» -> «(خاکِ شفا؛ …)»
- ur index I11: «تربت امام حسین (ع) کی تسبیح» -> «امام حسین (ع) کی خاک شفا کی تسبیح»; AG21: «تربت امام حسین (ع) کے فضائل اور آداب» -> «امام حسین (ع) کی خاک شفا کے فضائل اور آداب»
- ar B6 0: «إذن الدخول برواية الشيخ الكفعمي» -> «إذن الدخول كما أورده الشيخ الكفعمي»; B6 24 and guide `site.sardab_al_ghayba.ziyarat.0.label`, `plan.samarra_haram.sardab.ziyarat.0.label`: «إذن الدخول برواية العلامة المجلسي» -> «إذن الدخول كما أورده العلامة المجلسي»
- gu AC22 1: «[દુઆએ મુબાહિલા](AC21)» -> «[દુઆએ મુબાહલા](AC21)», «મુબાહિલાનો દિવસ» -> «મુબાહલાનો દિવસ»; gu AP12 27: «મસ્જિદે મુબાહેલામાં» -> «મસ્જિદે મુબાહલામાં»
- `site.masjid_al_haram.buried.ismail_and_hajar.name`: en «… and Lady Hajar» -> «… and Lady Hajar (s.a.)»; ar «… والسيدة هاجر» -> «… والسيدة هاجر (ع)»; fa «… و حضرت هاجر» -> «… و حضرت هاجر (س)»; ur «… اور حضرت ہاجرہ» -> «… اور حضرت ہاجرہ (س)»; gu «… અને જનાબે હાજરા» -> «… અને જનાબે હાજરા (સ.અ.)»
- ar AP18 0: «… في البقيع قل رجاءً لثوابها:» -> «… في البقيع اقرأ هذه الزيارة رجاءَ ثوابها:»
- ur AG5 194: «کسی معاملے میں اللہ سے اپنے لیے بہتر انتخاب چاہیں تو…» -> «کسی معاملے میں اللہ سے طلب خیر کرنا چاہیں تو…»
- ur AQ8 0: «خانۂ کعبہ کے پہلو میں حجر اسماعیل میں یہ پڑھیں:» -> «خانۂ کعبہ کے پہلو میں واقع حجر اسماعیل میں یہ پڑھیں:»
- gu AG5 193: «સરહાના તરફ ઇસ્તિખારા» -> «માથા તરફ ઇસ્તિખારા»
- ar guide `site.imam_reza_shrine.ziyarat.12/13/15.label`, `plan.mashhad_haram.reza_tomb.ziyarat.7/8/10.label`: «الزيارة من …» -> «زيارة من …» (الكتاب العتيق الغروي / روضة الأذكار / تحفة الزائر للمجلسي)
- ar B1 61: «وبعد كل صلاة مقصورة (صلاة القصر) قل ثلاثين مرة:» -> «وبعد كل صلاة مقصورة قل ثلاثين مرة:»
- ur AH2 31: «اے ابو محمد (ع) علی (ع) ابن الحسین (ع)» -> «اے ابو محمد علی (ع) ابن الحسین (ع)»; 32: «اے ابو جعفر (ع) محمد (ع) بن علی (ع)» -> «اے ابو جعفر محمد (ع) بن علی (ع)»; 33: «اے ابو عبد اللہ (ع) جعفر (ع) بن محمد (ع)» -> «اے ابو عبد اللہ جعفر (ع) بن محمد (ع)»
- ur AH2 195 (new, was empty): «شکر ہے، شکر ہے»
- ur G78 2 (new): «اللہ سب سے بڑا ہے»; 4 (new): «اللہ پاک ہے»; 6 (new): «تمام تعریفیں اللہ کے لیے ہیں»
- ur AE17 honorifics: 1 آدم (ع), 2 نوح (ع), 3 ابراہیم (ع), 4 موسیٰ (ع), 5 عیسیٰ (ع), 6 «اے خدا کے رسول (ص)», 9 «محمد (ص) بن عبد اللہ (ع)», 10 «علی (ع) ابن ابی طالب (ع) … رسول خدا (ص)» (was «علی بن ابی طالب»), 11 «فاطمہ (س)», 12 «پیغمبر رحمت (ص)», 13 «علی (ع) بن الحسین (ع)», 14 «محمد (ع) بن علی (ع) … بعد پیغمبر (ص)», 15 «جعفر (ع) بن محمد (ع)», 16 «موسیٰ (ع) بن جعفر (ع)», 17 «علی (ع) بن موسیٰ (ع)», 18 «محمد (ع) بن علی (ع)», 19 «علی (ع) بن محمد (ع)», 20 «حسن (ع) بن علی (ع)», 27 «خدا کے رسول (ص) پر، اور خدا کے رسول (ص) کی اولاد پر»
