# Review slice 1 (AE3 .. AK7/G60/G61)

### AE3 Imam Reza, AE6 and G68 (session 3)
- FIXED  | AE3 tab 1 (izn), ending | «فَاَنْتَ اَهْلٌ لَهٗ» -> «فَاَنْتَ اَهْلٌ لِذٰلِكَ» (translit "...AHLUN LIDHAALIK") in assets/zikr/AE3: mafatih.duas.co `izn-dukhool-common` row 22, duas.org `izn-e-dukhool` and our own B6 all read لِذٰلِكَ; nothing has لَهٗ. Meaning unchanged, translations stand (segment 19's Arabic changed: rebase).
- OPEN   | AE3 tab 4 (al-Jawadiyya) | Now compared with a book: Bihar al-Anwar (OpenITI, PageV99P052-54, the 746 AH manuscript "from Abu Ja'far al-Jawad") has a shorter text than duas.org's: no «سفير الله/سفرائه», no heirs Nuh, Isma'il, Fatimah, fewer epithets («العالم الحفي» not «...الكاظم الحفي الحليم»), it reads «السلام عليك من إمام عصيب وإمام نجيب وبعيد قريب ومسموم غريب» (عصيب, "hard-pressed", not «يا اِمَامَ قَصِيْبٍ»), and has lines duas.org lacks (two lines of poetry, «كهوف الكائنات وظلها»). duas.org's fuller text is a different recension, not a slip. Recommend: keep duas.org's text as the tab, but change «قَصِيْبٍ» to Bihar's «عَصِيْبٍ» (and its English "the great Imam" to "the hard-pressed Imam"), and say in the merits that Bihar's copy is shorter.
- CLOSED | AE3 tab 6, first line | mafatih.duas.co `ziarat-wida-imam-reza` row 1 is «لَا جَعَلَهُ اللهُ اٰخِرَ تَسْلِيْمِيْ عَلَيْكَ», "May Allah not make this my last greeting to you", word for word; Bihar 99:52 (al-Balad al-Amin) gives the same line as "the farewell to the Prophet".
- FIXED  | AE3's salawat (AE6's, tab 5) also in G68 | AE3 tab 5's «تَآمَّةً … مُتَرَادِفَةً» is the Arabic Mafatih's (OpenITI, p. 770) and Kamil al-Ziyarat's (Bihar 99, no. 7). G68 segment 17 had «نَامِيَةً … مُتَوَافِرَةً», a slip from Imam al-Jawad's salawat, so it now reads «صَلوٰۃً كَثِیْرَۃً تَامَّۃً زَاكِیَۃً مُتَوَاصِلَۃً مُتَوَاتِرَۃً مُتَرَادِفَۃً», with matching transliteration and English "complete … successive" (assets/zikr/G68 and its ur/fa/gu/fr segment 17).
- CLOSED | AE3's instruction "pray the two-unit prayer of the ziyarat, glorify Allah, and offer them as a gift" | The source (Bihar 99:54) says only «ثم صلّ صلاة الزيارة وسبّح واهدها إليه». It does not name the Tasbih of Lady Fatimah, so "glorify Allah" and the translations' تسبیح/سبّح follow it exactly. Naming the Tasbih would add to the source.

### AP8 al-Baqi and AP2 (session 3)
- CLOSED | AP8 / AP2 history | AP8 tab 1 matches mafatih.duas.co `ziarat-imams-baqee` word for word, apart from spelling (جاۤئكم, ءَاَدْخُلُ, صلوتنا); tab 4 (Fatimah bint Asad) matches `ziarat-fatima-binte-asad` and the Arabic Mafatih (OpenITI p. 513).
- FIXED  | AP13's "to send blessings upon you" | AP2 segment 26 («اَسْتَوْدِعُكَ اللّٰهَ وَاَسْتَرْعِيْكَ وَاَقْرَاُ عَلَيْكَ السَّلَامَ»), English now "I entrust you with Allah, ask Him to keep you under His custody, and greet you with peace." (assets/zikr/AP2; the segment has no translations).
- CLOSED | Fatimah bint Asad's variants «الْمَرْضِيَّةُ» and «مُؤْثِرَةً هَوَاهُ» | AP8 tab 4 already reads «الصِّدِّيْقَةُ الْمَرْضِيَّةُ» and «مُخْتَارَةً رِضَاهُ», which is what the Arabic Mafatih (OpenITI p. 513) and mafatih.duas.co have. Neither gives «مُؤْثِرَةً هَوَاهُ» as a variant.
- FIXED  | `silah.py` skips words ending in «اله» | Other words were missed: «وَاٰلِهِ» and «بِاِفْضَالِهِ» without silah where the next word is not wasl. The corpus elsewhere writes «وَاٰلِهٖ» (36 line-final cases against 22). Fixed to «وَاٰلِهٖ»/«بِاِفْضَالِهٖ» in this slice's entries: AE3 (3), AE17 (2), AQ2 (4), AK17 (1), AK19 (9). Transliteration unchanged. Still missed elsewhere in the corpus (left for the silah.py follow-up, item 8): A2 (حَلَالَهُ too), AA18, AA19, AA22, AA23, AA27, AA34, AA48, AA49, AD2, AD3, AG5, AK13, AL11, AP4, E3, E5, E10, E17, E22, E23, E42, E45, E90, E95, E102, E108, E130, E140, E155, F5, G13 (also «جَلاَلَهِ», a likely slip for «جَلَالِهٖ»), G26, G30, I60, X15 (scanner: /tmp/claude-0/-home-user-ShiaCompanion/6f7f1d0b-844b-5991-85b7-38cd588e8d6b/scratchpad/r1tools/silah_ale.py). Some are old-orthography «اٰلِهِ وَ» lines that need a look before changing.
- CLOSED | Not added: ziaratbaqi.htm's wives, daughters, Aqil, Abdullah ibn Ja'far | Already done in session 17/batch 19: AP16 (Aqil and Abdullah ibn Ja'far), AP17 (the wives), AP18 (the daughters), plus AP15 and AP19-AP22.

### AQ2 Uhud (session 3)
- CLOSED | AQ2 | Both phrases are in mafatih.duas.co `ziarat-hamza-uhud` («اَتَيْتُكَ مُتَقَرِّبًا اِلَى اللّٰهِ عَزَّ وَجَلَّ بِزِيَارَتِكَ وَمُتَقَرِّبًا اِلٰى رَسُوْلِ اللّٰهِ…», «لِيُجِيْرَنِيْ مِنْ نِقْمَتِكَ وَسَخَطِكَ وَمَقْتِكَ»); the Arabic Mafatih (OpenITI p. 516) also has «وسخطك ومقتك». The Arabic Mafatih (p. 519) puts al-Qadr after the martyrs' ziyarat («وتكرر سورة انا انزلناه… ما تمكنت»), as the app does. The whole entry matches mafatih.duas.co (98.7% word match; the only gaps are a repeated «صلى الله عليه وآله» and Lady Fatimah's line of poetry, which is narration, not recitation). The battle of Uhud is in mid-Shawwal (15th), so `day` 10-15 stands.

### AQ5 Lady Khadijah (session 3)
- CLOSED | Sources and readings | alkafeel's post of Murshid al-Anam (forums.alkafeel.net/node/1062588, citing vol. 1, p. 134) has the whole text, first four salutations included. Where it differs, the app keeps duas.org's (`ziyarat-lady-khadija`) reading, and that is the one that makes sense: «وَمَلِكَةَ الْبَطْحَاۤءِ» (alkafeel's «وَمَلائِكَةَ», "angels", can't describe her), «الْعِقْيَانِ» (gold, paired with rubies; alkafeel's «الْعِقْبانِ» means "eagles"), and «وَاَنَّ اللّٰهَ» after «اَشْهَدُ» (alkafeel's «اِنَّ» breaks the clause).
- CLOSED | «الْمُزَوَّجَةِ» may want a fatha | Both sources (duas.org «الْمُزَّوَّجَةِ», alkafeel/Kashif al-Ghita «اَلْمُزَوَّجَةِ») have kasra. Grammar would allow «الْمُزَوَّجَةَ» (agreeing with «يَا قَرِيْنَةَ»), but no source has it, so the kasra stays.
- OPEN   | A second tab? | Muhsin al-Amin's short form (forums.alkafeel.net/node/1005886, from al-Anwar al-Sati'a p. 406) is eight salutations, mostly the same phrases as the Kashif al-Ghita form, by a 20th-century scholar with no narration behind it. Add it? Recommend: no; the current form already covers it.
- CLOSED | Its four `index.json` titles | ur «زیارت حضرت خدیجۃ الکبریٰ (س)», fa «زیارت حضرت خدیجه کبری (س)», ar «زيارة السيدة خديجة الكبرى (ع)», gu «જનાબે ખદીજતુલ કુબ્રા (સ.અ.)ની ઝિયારત» follow the reviewed pattern of AP4 (Lady Fatimah) and G78 (Lady Masuma) in each file. The 10 Ramadan `day` matches alkafeel's post and the merits.

### AM3 Four Deputies (session 3, 12)
- CLOSED | Opening salutations (session 3) | The Arabic Mafatih (OpenITI p. 763-764, from al-Tusi's Tahdhib and Ibn Tawus's Misbah al-Za'ir) tells the visitor to greet the Prophet, Amir al-Mu'minin, Khadijah al-Kubra, Fatimah al-Zahra, al-Hasan, al-Husayn and each Imam up to Sahib al-Zaman, then say «السلام عليك يا فلان بن فلان», naming the deputy and his father. The app's 15 spelled-out salutations (duas.org) follow that list, and "O (name) son of (name)" is that line. The rest of the entry matches mafatih.duas.co `ziarat-nawab-arba` (only spelling differences: البراءة/البرائة).
- CLOSED | Al-Kulayni's tomb links AM3 after G29 (session 12) | Mafatih puts the visit to al-Kulayni inside its Four Deputies section (OpenITI p. 764, «وينبغي ايضا أن يزار في بغداد… الكليني»), and AM3's merits carry that paragraph. The link's note already says it is for al-Samarri, whose grave is near. Source-backed; keep.
- CLOSED | AM4 (al-Kulayni), Ibn al-Athir's line | The Arabic Mafatih has it (p. 764: «وقد عده ابن الاثير مجدد مذهب الامامية… بعدما عد مولانا ثامن الائمة… مجددا للمذهب في القرن الثاني»); only the Urdu leaves it out. Keep.

### AE17 Abd al-Azim (session 3)
- CLOSED | AE17 | Matches mafatih.duas.co `ziarat-shah-abdul-azeem` word for word (98.3%; the gaps are spelling and a «صلى الله عليه وآله» after the Prophet's name). Segment 28's English "Peace be upon the righteous servant, obedient to Allah…" renders «اَلسَّلَامُ عَلَى الْعَبْدِ الصَّالِحِ الْمُطِيْعِ…» exactly, and the Arabic has no «وبه راض», so dropping that clause is right. The Urdu agrees.

### AK4 rites on the way to Najaf (session 6)
- CLOSED | AK4: the opening praise's «وَسُبْحَانَ… وَلَا…» | The Arabic Mafatih (OpenITI p. 528: «الحمد لله وسبحان الله ولا اله الا الله») has both wa's, as mafatih.duas.co does. Keep.
- CLOSED | AK4: «تَنْعَشُنِيْ» or «تُنْعِشُنِيْ» | mafatih.duas.co `ziarat-imam-ali` has «تَنْعَشُنِیْ». نَعَشَهُ يَنْعَشُهُ (form I, "raise up, revive") is standard (Lisan al-Arab), so the app's form I stands.
- FIXED  | AK4: "gate of Najaf" / "first door of the shrine" | The Arabic Mafatih (p. 530) says «فاذا بلغت باب حصن النجف» and «فاذا بلغت العتبة الاولى». Ansariyan follows it; the Urdu loosens it. Segment 43 is now "At the gate in the walls of Najaf, say:" and segment 58 "At the first threshold, say:" (the old wording put the threshold at the shrine, which comes later, after the courtyard gate). Updated in assets/zikr/AK4 and the ur/fa/ar/gu segments 43 and 58 (listed below).
- CLOSED | AK4 English | Read line by line against the Arabic: every line renders its Arabic, and the merged opening praise ("All praise be to Allah, glory be to Allah, and there is no god but Allah.") is exact.
- CLOSED | AK4 source | The whole entry matches mafatih.duas.co `ziarat-imam-ali` rows 1-99 word for word (spelling aside: لو لا, ءَاَدْخُلُ, جاۤئك) and the Arabic Mafatih pp. 528-531. The 112 "not in source" flags only mean our history has no Arabic to compare against, so accept them.

### AK17 the Prophet's birthday (session 6)
- CLOSED | «وَكَانَ شُهُوْدُهَا الْمَلَاۤئِكَةَ الْاَصْفِيَاۤءَ» | History's reading (شهودُها as kana's subject, الملائكةَ as predicate) is plain grammar. mafatih.duas.co's «…الْمَلَائِكَۃُ الْاَصْفِیَاءُ» works only with an implied pronoun subject. The consonants are the same in every source (Arabic Mafatih, OpenITI), so keep history's.
- CLOSED | Sham'un al-Safa is now "(Simon Peter)" | Sham'un al-Safa ("the rock", Cephas) is Simon Peter, not Simon the Zealot. Correct.
- CLOSED | «خَاتِمَ الْحَصٰى» "sealer of the pebbles", lines 179-184 in the third person | Literal and right: it refers to the reports of the Imam sealing a pebble with his ring (Umm Ghanim/Habbaba al-Walibiyya). The third person follows the Arabic. The whole text matches mafatih.duas.co `ziarat-ameer-maulid-nabi` (99% word match, spelling only).
- CLOSED | No surahs or dua after the six-unit prayer | The Arabic Mafatih (OpenITI p. 587): «ثم صل ست ركعات للزيارة ركعتين للامير وركعتين لادم وركعتين لنوح وادع الله كثيرا». No surahs and no set dua; the app's two lines say exactly this.

### AK19 the Mab'ath (session 6)
- CLOSED | Mafatih's third form, «وَاَمْرُكَ حِلْمٌ وَعَزْمٌ» | It is in the Arabic Mafatih too (OpenITI p. 592: «وقولك حكم وحتم، وامرك حلم وعزم، ورأيك علم وحزم»). Keep.
- OPEN   | The merits' second form («اَلسَّلَامُ عَلٰى اَبِي الْاَئِمَّةِ وَمَعْدِنِ النُّبُوَّةِ», al-Majlisi's "seventh" in Tuhfat al-Za'ir), not linked | Mafatih names it only by that opening, which nobody has seen elsewhere (not in Bihar on OpenITI). AK5's Fourth Ziyarat («اَلسَّلَامُ عَلٰى اَبِي الْاَئِمَّةِ وَخَلِيْلِ النُّبُوَّةِ…») comes, in Mafatih, from al-Mazar al-Qadim (via Mustadrak), the same book Mafatih cites for tying the second form to the Mab'ath night. So it is probably the same ziyarat, with «معدن» a slip of memory for «خليل», but that is not proven. Recommend: link AK5 tab 4 from the merits, worded "probably the form Mafatih means", or leave it unlinked until someone checks Tuhfat al-Za'ir.
- FIXED  | Loose source English kept | assets/zikr/AK19 (these segments have no translations): segment 11 "O inheritor of Moses, to whom Allah spoke." («كَلِيْمِ اللّٰهِ»); segment 49 "on behalf of Islam and its people, with the best reward of a truthful one." («وَعَنِ الْاِسْلَامِ وَاَهْلِهٖ مِنْ صِدِّيْقٍ اَفْضَلَ الْجَزَاۤءِ», following segment 48's "may Allah reward you on behalf of His Messenger,"); segment 220 "and call on You in hope and in fear," («رَغَبًا وَرَهَبًا», as Quran 21:90).

### AK7 tab 2, G60 and G61 (session 6)
- CLOSED | AK7 tab 2, Masjid al-Hannanah | Identical to mafatih.duas.co `masjid-hanana`, word for word (100%); tab 1 matches `ziarat-imam-hussain-head` (spelling only).
- CLOSED | G60 «وَمَنْ اَلَّبَ عَلَيْكَ» | duas.org (`ziyarat-muslim-ibn-aqeel-hani-e-urwa`) has «وَمَنْ أَلَّبَ عَلَيْكَ وَلَمْ يُعِنْكَ», form II. The consonants are the same in the Arabic Mafatih. أَلَّبَ عليه ("rallied people against him") is the verb that fits; mafatih.duas.co's «اَلَبَّ» gives no fitting sense. Source-backed; keep.
- CLOSED | G60: the dua after the prayer copied in | The Arabic Mafatih itself (OpenITI p. 625) quotes the dua's opening at Muslim's grave («اللهم صل على محمد وآل محمد ولا تدع لي ذنبا… وهذا هو الدعاء الذي يدعى به في مرقد العباس») and sends the farewell to al-Abbas's ziyarat. Rule 5 ("one text lives in one place") covers named texts with their own entry; this dua has none, and AG18 has no tab to link. Keep it copied in and the farewell linked.
- FIXED  | G60/G61 titles say "Aqeel" | Titles now "Ziyarat of Muslim ibn Aqil (a.s.)" (G60) and "Ziyarat of the Sons of Muslim ibn Aqil (a.s.)" (G62), in assets/zikr.json and assets/zikr/G60, G62; slugs unchanged. The entries' own text, AP16's title and wikishia already spell it Aqil. Also changed: AP16's merits and every "ibn Aqeel" in assets/ziyarat_guide.json (17, English only; ids such as `muslim_ibn_aqeel_shrine` unchanged; the overlays have no Latin spelling). The (a.s.) on Muslim and Hani stays, as the house uses it for Hamzah (AQ2) and al-Abbas; the guide and the translated titles use (ع) too. If the owner wants (r.a.) for Hani, as in Mafatih's «رحمة الله ورضوانه عليه», that is a one-word change.

## Files changed
- assets/zikr/AE3: izn ending لَهٗ -> لِذٰلِكَ (+translit); silah «وَاٰلِهٖ» x2 and «بِاِفْضَالِهٖ»
- assets/zikr/G68: segment 17 salawat («تَامَّۃً … مُتَرَادِفَۃً»), transliteration, English
- assets/zikr_i18n/{ur,fa,gu,fr}/G68.json: segment 17
- assets/zikr/AP2: segment 26 English ("greet you with peace")
- assets/zikr/AE17, AQ2, AK17, AK19: silah «وَاٰلِهِ» -> «وَاٰلِهٖ» (Arabic lines only)
- assets/zikr/AK19: English of segments 11, 49, 220
- assets/zikr/AK4: English instructions, segments 43 and 58
- assets/zikr_i18n/{ur,fa,ar,gu}/AK4.json: segments 43 and 58
- assets/zikr.json and assets/zikr/G60, G62: titles "Aqeel" -> "Aqil" (slugs unchanged)
- assets/zikr/AP16: merits "Muslim ibn Aqeel" -> "Aqil"
- assets/ziyarat_guide.json: "ibn Aqeel" -> "ibn Aqil" (17 English strings; ids unchanged)

## Structure changed (rebase needed)
No line was added, removed or split. Content changed inside segments of translated zikrs, so the anchors may drift: AE3 (segment 19 Arabic; silah marks in tabs 2 and 4), G68 (segment 17), AQ2, AE17, AK17, AK19 (silah marks; AK19 English), AK4 and AP2 (English only). Run `zikr_i18n.py rebase`.
source_check: AE3 now flags «فَاِنْ لَمْ اَكُنْ اَهْلًا لِذٰلِكَ فَاَنْتَ اَهْلٌ لِذٰلِكَ» (the Mafatih reading, accept it with `baseline`; the old لَهٗ line's entry will stop firing). G60, G62, G68 and AP16 are not restored uids (not in the snapshot), so their flags don't count toward the test.

## Translated strings changed (for the independent reviewer)
- assets/zikr_i18n/ur/G68.json seg 17: «کثیر، نشوونما پانے والی، پاکیزہ، پیہم، مسلسل اور فراوان رحمتیں نازل فرما» -> «کثیر، کامل، پاکیزہ، پیہم، مسلسل اور پے در پے رحمتیں نازل فرما»
- assets/zikr_i18n/fa/G68.json seg 17: «درودی بسیار، بالنده، پاکیزه، پیوسته، پیاپی و فراوان،» -> «درودی بسیار، کامل، پاکیزه، پیوسته، پیاپی و پشت سر هم،»
- assets/zikr_i18n/gu/G68.json seg 17: «પુષ્કળ, વધતી રહેનારી, પાકીઝા, સતત, નિરંતર અને ભરપૂર સલવાત,» -> «પુષ્કળ, સંપૂર્ણ, પાકીઝા, સતત, નિરંતર અને એક પછી એક આવતી સલવાત,»
- assets/zikr_i18n/fr/G68.json seg 17: «d’une multitude de prières croissantes, pures, continues, successives et abondantes,» -> «d’une multitude de prières parfaites, pures, continues, ininterrompues et successives,»
- assets/zikr_i18n/ur/AK4.json seg 43: «نجف کے دروازے پر کہیں:» -> «نجف کی فصیل کے دروازے پر کہیں:»; seg 58: «روضے کے پہلے دروازے پر کہیں:» -> «پہلی چوکھٹ پر کہیں:»
- assets/zikr_i18n/fa/AK4.json seg 43: «بر دروازهٔ نجف بگو:» -> «بر دروازهٔ باروی نجف بگو:»; seg 58: «بر نخستین در حرم بگو:» -> «بر نخستین آستانه بگو:»
- assets/zikr_i18n/ar/AK4.json seg 43: «فإذا بلغت باب النجف فقل:» -> «فإذا بلغت باب حصن النجف فقل:»; seg 58: «فإذا بلغت الباب الأول من المرقد فقل:» -> «فإذا بلغت العتبة الأولى فقل:» (Mafatih's own words)
- assets/zikr_i18n/gu/AK4.json seg 43: «નજફના દરવાજે કહો:» -> «નજફના કોટના દરવાજે કહો:»; seg 58: «રોઝાના પહેલા દરવાજે કહો:» -> «પહેલા ઉંબરે કહો:»

Checks run: guide_keys.py check ur/fa/ar/gu (0 missing, 0 stale); flutter test test/ziyarat_guide_test.dart (all passed); all edited JSON parses.
