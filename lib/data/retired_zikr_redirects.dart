/// Uids retired from the live corpus - almost always because they turned
/// out to duplicate another entry word-for-word - but still reachable
/// through a favorite or a shared/deep-linked URL saved before the
/// retirement. A favorite's uid is never rewritten once saved (see
/// [UidTitleData.getFirstUId]), so simply dropping a uid from the corpus
/// reproduces the "Unable to open this dua." bug documented for the 2026-04
/// zikr.json purge: the content load is a literal asset lookup by uid, with
/// nothing to fall back to.
///
/// Retiring a uid safely means adding it here instead of just deleting its
/// content: [ZikrPage] consults this map when the direct uid lookup would
/// otherwise fail, and opens [targetUid] - landing on tab index [tabIndex]
/// of it (into its `tabs` array, not counting the main `data` slot) when
/// the retired uid's content now lives in one tab specifically rather than
/// covering the whole entry. When its content is a run of the target's tabs
/// instead, [tabs] shows just those, and the rest of the target is hidden.
class RetiredZikrRedirect {
  const RetiredZikrRedirect(this.targetUid, {this.tabIndex, this.tabs})
    : assert(tabIndex == null || tabs == null);

  /// The uid whose content now covers what this retired uid used to.
  final String targetUid;

  /// Index into the target's `tabs` array to land on, or null to land on
  /// the target's main `data` (tab index 0 in the reader's own numbering).
  final int? tabIndex;

  /// Indexes into the target's `tabs` array - numbered as [tabIndex] is - of
  /// the only tabs to show, or null to show the whole target.
  final List<int>? tabs;
}

/// D11 duplicated D12 word-for-word (D12 now carries the fuller ending).
/// The other nine were identified during the 2026-09 missing-zikr recovery
/// as already covered by an existing tab and deliberately never restored as
/// standalone entries - see fav-migration-missing-zikrs in project memory.
const Map<String, RetiredZikrRedirect> retiredZikrRedirects = {
  'D11': RetiredZikrRedirect('D12'),
  'AA6': RetiredZikrRedirect('AA5', tabIndex: 0),
  'AA7': RetiredZikrRedirect('AA5', tabIndex: 1),
  'I26': RetiredZikrRedirect('I24', tabIndex: 1),
  'E48': RetiredZikrRedirect('I20', tabIndex: 0),
  'I25': RetiredZikrRedirect('I24', tabIndex: 0),
  'E56': RetiredZikrRedirect('I17', tabIndex: 1),
  'E106': RetiredZikrRedirect('I9', tabIndex: 7),
  'E151': RetiredZikrRedirect('I21', tabIndex: 1),
  'I16': RetiredZikrRedirect('I14', tabIndex: 6),

  /// Found during the top-20 favorited-missing-zikr restoration pass: E53's
  /// old content ("Ya 'Imada man la 'Imada lahu...", from al-Khisal, taught
  /// to Imam Ali by the Prophet) is the same nineteen-phrase supplication
  /// E38 already carries in full (from Kaf'ami's al-Balad al-Ameen, plus a
  /// bonus dua from Imam al-Jawad) - restoring it standalone would just
  /// duplicate E38. Several other live entries (E27 Dua Mashlool, E29
  /// Jawshan al-Kabeer, E96 Dua for Solving Difficulties, R1) quote the same
  /// "Ya 'imada man la 'imada lahu..." opening formula as part of otherwise
  /// distinct content - checked side by side and kept standalone, per the
  /// false-positive warning in RESTORING_MISSING_ZIKRS.md Step 1.5.
  'E53': RetiredZikrRedirect('E38'),

  /// Found while restoring the per-Imam supplication set: E118's old content
  /// ("Ya man azharal jameela wa sataral qabeeha...") is word-for-word the
  /// dua F11 ("Namaz of Jafar-e-Tayyaar") already carries in its first tab
  /// ("Special Namaz") - taught there by Imam al-Sadiq for a request to be
  /// granted, rather than as one of the Imams' own supplications. Restoring
  /// it standalone would just duplicate that tab.
  'E118': RetiredZikrRedirect('F11', tabIndex: 0),

  /// Found in a "low hanging fruit" restoration pass: E148's old content
  /// ("Thanksgiving Prostration - Sajdah al Shukr") is already fully
  /// covered live - the "shukran shukran"/"afwan afwan" (100x) formula is
  /// in I20 ("Supplicatory Utterances of the Thanksgiving Prostration")
  /// and the "shukran lillah" (3x) formula is in I19's own merits field,
  /// both under the same Imam al-Rida narrations E148 quotes. I19 is the
  /// closer title match and carries the exact phrase E148 leads with.
  'E148': RetiredZikrRedirect('I19'),

  /// Found during the 2026-09-14 restoration pass: I15's old content (the
  /// ten-times tahlil statement, Prophet Joseph's dua, the "Your forgiveness
  /// is more hopeful than my deeds" dua, etc.) is word-for-word already live
  /// inside I14 ("General Ta'qeebaat-2"), where it opened under the inline
  /// heading "Virtues of the 'Effective Veneration'" - I15's exact title.
  /// Restoring it standalone would just duplicate those tabs; the redirect
  /// lands on I14's "Tahleel x10 (Effective Veneration)" tab, where that
  /// run of duas begins.
  'I15': RetiredZikrRedirect('I14', tabIndex: 1),

  /// Caught in review of the 2026-09-14 sixth restoration pass: I10's title
  /// ("General Ta'qeebaat - 1") is the same entry as the already-live I9's
  /// ("General Ta'qeebaat-1"), and I10's content is the same Tasbih
  /// al-Zahra' method-and-merits text as I9's main `data` field, just
  /// reworded/retranslated - restoring it standalone would just duplicate
  /// I9.
  'I10': RetiredZikrRedirect('I9'),

  /// Caught in the same review sweep: I18's entire content ("Merit of
  /// reciting Bismillah along with La Haula Wa La Quwwata") is word-for-word
  /// already live inside I17 ("Ta'qeebaat of the Dawn (Fajr) Prayers")'s
  /// "Tasbih & La Hawla" tab (the Bismillah+la-hawla doxology; the Sayyid
  /// Ibn Tawus / Imam al-Rida narration is in I17's merits).
  'I18': RetiredZikrRedirect('I17', tabIndex: 0),

  /// E99's entire content ("Dua of Covenant with Almighty Allah") is
  /// word-for-word already live inside I17: the Prophet's morning/evening
  /// covenant is I17's "Dua of the Covenant" tab, and the post-fajr
  /// salutation formula is the next tab, "Salawat after Fajr".
  'E99': RetiredZikrRedirect('I17', tabIndex: 2),

  /// E40's entire content ("Dua for delaying death (Ajal)") is the same
  /// Prophetic hadith and the same "Subhaanallaahi mil'al meezaan..."
  /// glorification as in I17's "Tasbih & La Hawla" tab - I17 additionally
  /// carries a "wa sa'atal kursiyy" tail and a follow-on Alhamdulillah
  /// variant that E40 lacks, but it's the same narration and the same core
  /// dhikr.
  'E40': RetiredZikrRedirect('I17', tabIndex: 0),

  /// Found in a full-corpus duplicate sweep (2026-09-17), unrelated to the
  /// missing-zikr restoration project - these are old, previously-live
  /// entries that turned out to duplicate other old, previously-live
  /// entries.
  ///
  /// AH10's entire content ("Entrance Permission & Farewell - Kazimayn") is
  /// verbatim the entrance/Izn-Dukhool preamble already embedded at the top
  /// of AH5 (now its first tab, "Entering the Shrine").
  /// AH10 also never actually delivers on its own title: it has zero
  /// farewell/wida content despite promising it. Its farewell (Ansariyan's,
  /// from the old item) is now AH9's last tab, so it shows that tab alone.
  'AH10': RetiredZikrRedirect('AH9', tabs: [1]),

  /// I12 ("Merits of reciting Ayah Kursi, Ayah Al Shahadah, Ayah Al Mulk
  /// after every Namaz") is a reworded/retranslated duplicate of I9's
  /// "Fatihah, Kursi, Shahadah & Mulk" tab, which carries the identical Imam
  /// al-Sadiq hadith (in its merits) and the same four-verse list
  /// (al-Faatehah, Ayat al-Kursi, Ayah al-Shahadah, Ayah al-Mulk) - the same
  /// reworded-duplicate shape as the already-retired I10/I9 pair. Restored
  /// standalone in "batch 3 of top-20" (commit d72bc84) without the
  /// duplicate being caught.
  'I12': RetiredZikrRedirect('I9', tabIndex: 6),

  /// E49 ("Dua for Pardoning of sins") is the bare "Ya man laa
  /// yashghaluhu sam'un..." supplication with none of its narrative frame.
  /// I14's "Dua Ya Man La Yashghaluhu" tab carries the same dua, with the
  /// full context in its merits (Imam Ali's encounter with Prophet Khizr at
  /// the Ka'bah, per Muhammad ibn al-Hanafiyyah, also reported by al-Kaf'ami
  /// in al-Balad al-Ameen).
  'E49': RetiredZikrRedirect('I14', tabIndex: 8),

  /// E47 ("Dua for Longevity") is the bare "Allaahumma salli ala
  /// Muhammadin..." supplication with no narrative. I14's "Dua for a Long
  /// Life" tab carries the same dua, with the full frame it's missing in its
  /// merits: an old, lonely man asking Imam al-Sadiq for a way to live longer
  /// (Jameel ibn Darraaj, via Sayyid Ibn Tawus) - matching E47's own title
  /// exactly.
  'E47': RetiredZikrRedirect('I14', tabIndex: 10),

  /// E50 ("Dua for Protection of the house from damage & theft") is
  /// verbatim I24's tabs[2] ("Fear of House Collapse") *and* tabs[3]
  /// ("Fear of Thieves") concatenated - the sibling entries I24 tabs[0] and
  /// tabs[1] were already retired above as I25/I26; E50 is the same
  /// pattern for the other two tabs, just missed at the time. It spans two
  /// tabs, so rather than landing on one it shows those two alone.
  'E50': RetiredZikrRedirect('I24', tabs: [2, 3]),

  /// G20 was restored standalone ("Restore a third low-hanging-fruit
  /// batch...", commit cd2b3c6) without noticing that 'G20|N3' already
  /// existed as a proper alias to N3's identical "Ziyarat on Tuesday"
  /// content - the corpus ended up with both a stale plain 'G20' entry
  /// (its own rougher, non-transliterated text) and the correct alias,
  /// double-listing the same ziyarah in the general Ziyarat list. The
  /// 'G20|N3' alias stays; this retires the leftover plain 'G20'.
  'G20': RetiredZikrRedirect('N3'),

  /// R10 ("Ziyarah of Condolence to Holy Prophet (s) and His Immaculate
  /// progeny") is a word-for-word duplicate of G10 ("Ziyarat e Taziyah
  /// Condolence to Holy Prophet (s) and His Immaculate progeny").
  'R10': RetiredZikrRedirect('G10'),

  /// Y8 ("Thirteenth Night Of Shaban") contains only a cross-reference
  /// pointing back to the Rajab White Nights prayers (X11).
  'Y8': RetiredZikrRedirect('X11'),

  /// Y12 ("Last Night of Shaban") contains only an introductory sentence
  /// pointing to the last night of Shaban / first night of Ramadan dua (AA20).
  'Y12': RetiredZikrRedirect('AA20'),

  /// G24 ("Story of Sayyid Al Rashti") is al-Nuri's story of al-Rashti, lost
  /// on the hajj road, being told by the Imam of the Age to recite Ziyarat
  /// Jamia Kabira and Ziyarat Ashura; Mafatih places it after Jamia Kabira
  /// (G13).
  'G24': RetiredZikrRedirect('G13'),

  /// G25 ("The Comprehensive Ziyarat Can be recited at any Shrine") only
  /// pointed to the ziyarat of Rajab that opens "al-hamdu lillah alladhi
  /// ashhadana", which is X4. G27 ("Visiting the Tombs of The Prophets") is
  /// Mafatih al-Jinan's note that the prophets are visited with Ziyarat
  /// Jamia Saghira, G12.
  'G25': RetiredZikrRedirect('X4'),
  'G27': RetiredZikrRedirect('G12'),

  /// The last Karbala, Kufah and Najaf pages with nothing to recite: AG7 is
  /// one sentence introducing Imam al-Husayn's ziyarats (AG8); AG16 and AG17
  /// are Mafatih al-Jinan's essay on additions to Ziyarat Warith (AG14); AI2
  /// is the merits of Masjid al-Kufah, summarised in AI3's merits now, and
  /// AI1 a few lines on the city's; AK2 and AK3 are stories of Imam Ali's
  /// shrine (AK5); AK16 introduces his ziyarats for the Day of Ghadir, whose
  /// narration is in AC18's merits.
  'AG7': RetiredZikrRedirect('AG8'),
  'AG16': RetiredZikrRedirect('AG14'),
  'AG17': RetiredZikrRedirect('AG14'),
  'AI1': RetiredZikrRedirect('AI3'),
  'AI2': RetiredZikrRedirect('AI3'),
  'AK2': RetiredZikrRedirect('AK5'),
  'AK3': RetiredZikrRedirect('AK5'),
  'AK16': RetiredZikrRedirect('AC18'),

  /// I86 ("Ten duas for fufillment of petitions (requests)") contains only
  /// the introductory hadith narrative without the 10 duas.
  'I86': RetiredZikrRedirect('I83'),

  /// R11 ("Ziyarah on the day of Ashura") is an alias to the famous Ziyarat
  /// Ashura (G4).
  'R11': RetiredZikrRedirect('G4'),

  /// R14 ("More Confirmations") is al-Nuri's commentary on the merits of
  /// Ziyarat Ashura (G4), drawn from the same al-Rashti story.
  'R14': RetiredZikrRedirect('G4'),

  /// F1 ("Merits of Namaz e Shab") is the merits/preamble to Namaz e Shab (F2).
  'F1': RetiredZikrRedirect('F2'),

  /// AA28 ("Aamal of Shab Qadr") points to the Common Aamal of Qadr Nights (AA29).
  'AA28': RetiredZikrRedirect('AA29'),

  /// I96 ("Merits of Surah Zilzal") points to Surah al-Zalzalah (A103 -
  /// surah n is uid A(n+4); this used to say A99, which is At-Tin).
  'I96': RetiredZikrRedirect('A103'),

  /// X8 ("(c) First Day of Rajab") points to the First Night/Day of Rajab rites (X7).
  'X8': RetiredZikrRedirect('X7'),

  /// E127 ("Salawat upon The Holy Infallibles") is only the isnad introducing
  /// Imam al-Hasan al-'Askari's salawat; its source content stops at "Write
  /// down the following:". The salawat itself ships as E128 (upon the Holy
  /// Prophet), E129 (upon the Commander of the Faithful), and onward.
  'E127': RetiredZikrRedirect('E128'),

  /// Found in the 2026-10-03 sweep of the *unfavorited* missing uids (see
  /// scripts/unfavorited_missing_zikrs.json). Each was checked side by side
  /// against its target, not just matched by script. Most are the old
  /// one-form-per-uid ziyarat pages that were later folded into a live
  /// "All Forms" compilation (AG8, AK5, AI3) or a weekday entry's tab.
  ///
  /// R2/R3 ("The First Night/Day Of Muharram") are R1's main data and first
  /// tab. R8 ("Forgeries of the Enemies of Imam Husayn") was R7's first tab
  /// until the owner review moved that history into R7's merits; it opens R7.
  /// R13 (Safwan's discourse on the merit of Ziyarat Ashura) is in G4's
  /// merits.
  'R2': RetiredZikrRedirect('R1'),
  'R3': RetiredZikrRedirect('R1', tabIndex: 0),
  'R8': RetiredZikrRedirect('R7'),
  'R13': RetiredZikrRedirect('G4'),

  /// AC9 ("The 8th Day Of Zilhajj" - the Tarwiyah Day) is a paragraph of
  /// AC5's merits ("First Ten Days of Dhul Hijjah").
  'AC9': RetiredZikrRedirect('AC5'),

  /// I27 ("Etiquettes of applying Kohl") is I24's "Applying Kohl" tab.
  'I27': RetiredZikrRedirect('I24', tabIndex: 4),

  /// The weekday ziyarat of Lady Fatimah (Sunday) and Imam Husayn (Monday)
  /// were each stored twice, once under the general Ziyarat list (G17,
  /// G19) and once under the weekday (L4, M4). Both now live as the second
  /// ziyarah of L3 ("Ziyarat on Sunday") and M3 ("Ziyarat on Monday").
  'G17': RetiredZikrRedirect('L3', tabIndex: 0),
  'L4': RetiredZikrRedirect('L3', tabIndex: 0),
  'G19': RetiredZikrRedirect('M3', tabIndex: 0),
  'M4': RetiredZikrRedirect('M3', tabIndex: 0),

  /// Second through Sixth forms of the general Ziyarat of Imam Husayn,
  /// now AG8's tabs. AG4 (salawat on Imam Husayn, "Fourteenth:") is
  /// AG5's second tab ("Salawat on Imam Husayn (a.s.)").
  'AG9': RetiredZikrRedirect('AG8', tabIndex: 0),
  'AG10': RetiredZikrRedirect('AG8', tabIndex: 1),
  'AG11': RetiredZikrRedirect('AG8', tabIndex: 2),
  'AG12': RetiredZikrRedirect('AG8', tabIndex: 3),
  'AG13': RetiredZikrRedirect('AG8', tabIndex: 4),
  'AG4': RetiredZikrRedirect('AG5', tabIndex: 1),

  /// Third through Sixth forms of the Ziyarat of Imam Ali, plus AK14 (Imam
  /// Zayn al-Abidin's visitation, from Farhat al-Ghari), now AK5's tabs. AK14
  /// is AK5's last tab, "Imam Zayn al-Abidin's Visit", split out of the
  /// Seventh Ziyarat's tab.
  'AK9': RetiredZikrRedirect('AK5', tabIndex: 1),
  'AK10': RetiredZikrRedirect('AK5', tabIndex: 2),
  'AK11': RetiredZikrRedirect('AK5', tabIndex: 3),
  'AK12': RetiredZikrRedirect('AK5', tabIndex: 4),
  'AK14': RetiredZikrRedirect('AK5', tabIndex: 6),

  /// AK8 ("Second Ziyarat; Ziyarat Aminullah") repeated G2's text, and AK13
  /// ("Seventh Ziyarat") AK5's seventh. Both are aliases in zikr.json now
  /// ("AK8|G2", "AK13|AK5"); these open an old favorite of the bare uid.
  'AK8': RetiredZikrRedirect('G2'),
  'AK13': RetiredZikrRedirect('AK5', tabs: [5]),

  /// The Masjid al-Kufah column/station acts, now AI3's tabs. AI8 (the
  /// third column / seat of Imam Zayn al-Abidin) runs on into AI3's next
  /// tab, "Acts in the Courtyard".
  'AI6': RetiredZikrRedirect('AI3', tabIndex: 1),
  'AI7': RetiredZikrRedirect('AI3', tabIndex: 2),
  'AI8': RetiredZikrRedirect('AI3', tabIndex: 3),
  'AI9': RetiredZikrRedirect('AI3', tabIndex: 5),

  /// AL13 ("Another form of Ziyarah (1)" at the Sardab) is AL11's second
  /// ziyarah tab.
  'AL13': RetiredZikrRedirect('AL11', tabIndex: 0),

  /// AH6/AH8 (two "Another Ziyarah of Imam al-Jawad" forms, from Ibn
  /// Tawus's al-Mazar and al-Saduq's al-Faqih) are AH5's third and fourth
  /// tabs.
  'AH6': RetiredZikrRedirect('AH5', tabIndex: 1),
  'AH8': RetiredZikrRedirect('AH5', tabIndex: 2),

  /// Friday salawat (Misbah al-Mutahajjid, from Imam al-'Askari) upon
  /// Imams al-Jawad, al-Hadi and al-'Askari - already the salawat sections
  /// of their own shrine entries.
  'E137': RetiredZikrRedirect('AH7'),
  'E138': RetiredZikrRedirect('AL5', tabIndex: 0),
  'E139': RetiredZikrRedirect('AL6', tabIndex: 1),

  /// The Thursday-night (Shab-e-Jumu'ah) rites of Mafatih al-Jinan used to be
  /// fifteen separate uids, P2-P16 - one numbered item each ("First:",
  /// "Second:", ... "Twelfth:", plus Imam al-Mahdi's prayer). They now live
  /// as one tabbed entry, P1, rebuilt on 2026-10-03 from duas.org's copy of
  /// the al-islam.org Mafatih text (see scripts/RESTORING_MISSING_ZIKRS.md).
  /// P13 and P15 had been restored standalone and are folded in too (their
  /// slugs are P1's slugAliases). P6 used to point at F15, but its history
  /// also carried items Third-Fifth; P14 was byte-identical to P15.
  /// P12 ("Tenth", eating a pomegranate) is a single prose line, so it sits
  /// in the "Prayers and Other Acts of the Night" tab rather than a tab of
  /// its own.
  'P2': RetiredZikrRedirect('P1'),
  'P3': RetiredZikrRedirect('P1'),
  'P4': RetiredZikrRedirect('P1'),
  'P5': RetiredZikrRedirect('P1', tabIndex: 0),
  'P6': RetiredZikrRedirect('P1', tabIndex: 1),
  'P7': RetiredZikrRedirect('P1', tabIndex: 2),
  'P8': RetiredZikrRedirect('P1', tabIndex: 3),
  'P9': RetiredZikrRedirect('P1', tabIndex: 4),
  'P10': RetiredZikrRedirect('P1', tabIndex: 5),
  'P11': RetiredZikrRedirect('P1', tabIndex: 6),
  'P12': RetiredZikrRedirect('P1', tabIndex: 1),
  'P13': RetiredZikrRedirect('P1', tabIndex: 7),
  'P14': RetiredZikrRedirect('P1', tabIndex: 8),
  'P15': RetiredZikrRedirect('P1', tabIndex: 8),
  'P16': RetiredZikrRedirect('P1', tabIndex: 9),

  /// AC16 only reported Imam al-Hadi's (a.s.) birth on 15 Dhul Hijjah, with
  /// nothing to recite or do (docs/ZIKR_STRUCTURE.md rule 6).
  'AC16': RetiredZikrRedirect('AC5'),

  /// AB4 only recounted Imam al-Jawad's (a.s.) martyrdom on the last day of
  /// Dhul Qa'dah, with nothing to recite or do (rule 6).
  'AB4': RetiredZikrRedirect('AB1'),

  /// R5 only narrated the siege of Imam Husayn (a.s.) on 9 Muharram (Tasua),
  /// with nothing to recite or do (rule 6).
  'R5': RetiredZikrRedirect('R6'),

  /// R15 carried Ziyarat Ashura Ghair Maroofa (the lesser-known second form of
  /// ziyarat on the day of Ashura) in the old paragraph mode, with its Arabic
  /// run together in a few long lines - G83 is the same ziyarat line by line.
  /// The 'R15|G83' alias keeps it listed under Muharram.
  'R15': RetiredZikrRedirect('G83'),

  /// AC19 (Namaz on the Day of Ghadir) repeated AC18's tabs 2-6 almost word for
  /// word; AC18 carries the full aamal of the day.
  'AC19': RetiredZikrRedirect('AC18', tabIndex: 0),

  /// I30 (Dedication to the Dead) had no Arabic and nothing to recite of its
  /// own; its narrations on gifting deeds to the dead are now in F9's (Namaz-e-
  /// Wahshat) merits.
  'I30': RetiredZikrRedirect('F9'),

  /// I106 (Istikhara on Behalf of Others) was a scholarly discussion with
  /// nothing to recite; it is now in I33's (Istikhara) merits.
  'I106': RetiredZikrRedirect('I33'),

  /// B4 was the last of the etiquettes of ziyarat (giving way at crowded tombs,
  /// women's ziyarah); it is now part of B3's 'Ziyarah Prayer & Conduct' tab
  /// and merits.
  'B4': RetiredZikrRedirect('B3', tabIndex: 2),

  /// I108 (Prohibition on Shaving Beard) was a ruling, not a zikr; trimming the
  /// mustache is in J6's 'Ghusl & Grooming' tab.
  'I108': RetiredZikrRedirect('J6', tabIndex: 0),

  /// F58 (Imam al-Taqi's evil-averting dua) is now the third tab of F57, Duas
  /// of the Imams (a.s.) to Ward Off Evil.
  'F58': RetiredZikrRedirect('F57', tabIndex: 1),

  /// F59 (Imam al-Sadiq's evil-averting dua) is now the first tab of F57, Duas
  /// of the Imams (a.s.) to Ward Off Evil.
  'F59': RetiredZikrRedirect('F57'),

  /// G8 and G9 were short salutations to Imam al-Reza and Imam al-Zaman,
  /// recited in mosques but not narrated from an Imam, and already G76's
  /// (Ziyarat after Namaz) tabs word for word. G8's second salutation ("Ya
  /// Mu'in al-Du'afa...") went with it. Their slugs are G76's slugAliases.
  'G8': RetiredZikrRedirect('G76', tabIndex: 0),
  'G9': RetiredZikrRedirect('G76', tabIndex: 1),

  /// V1 (13th-15th Jumada al-Awwal) only said to visit Lady Fatimah (s.a.) on
  /// those days, with nothing of its own to recite (rule 6). G52 carries her
  /// ziyarat and now shows on all three days; the note is in its merits, and
  /// the 15th's history in G64's.
  'V1': RetiredZikrRedirect('G52'),

  /// I13 only held narrations on reciting Ayat al-Kursi after every prayer,
  /// with nothing of its own to recite (rule 6); they are now A4's merits.
  'I13': RetiredZikrRedirect('A4'),

  /// I3 (Cleansing the Teeth) was one step, brushing with a miswak before wudu;
  /// it is now the first step of I4 (The Ritual Ablution), its reward in I4's
  /// merits.
  'I3': RetiredZikrRedirect('I4'),

  /// I8 (Etiquettes of Taqibaat) was Allamah al-Majlisi's introduction to
  /// taqibaat, with nothing to recite; it is now in D1's (General Taqibaat)
  /// merits.
  'I8': RetiredZikrRedirect('D1'),

  /// X9 (Ziyarah of Imam Husayn on the 1st of Rajab) was never restored: G74
  /// is the same rite. All four of X9's Arabic blocks are in G74 letter for
  /// letter (the Imam's ziyarat in its first tab, Ali al-Akbar's two in its
  /// second, the martyrs' in its third), G74 has no Arabic X9 lacks, and its
  /// merits carry X9's narrations and its 1st/15th of Rajab and 15th of
  /// Sha'ban.
  'X9': RetiredZikrRedirect('G74'),

  /// Ziyarat of Lady Masuma (s.a.) of Qom: the same ziyarat as G78, whose
  /// transliteration, translation and tasbih lines were brought into G78.
  'AE15': RetiredZikrRedirect('G78'),

  /// Ziyarat of Salman al-Farsi: the first ten lines of AJ2's ziyarat.
  'G63': RetiredZikrRedirect('AJ2'),

  /// AM2 (Visitation to the Special Deputies of Imam al-Mahdi) was Mafatih
  /// al-Jinan's prose introduction to the deputies' ziyarat, with nothing to
  /// recite; it is now in the merits of AM3, the ziyarat itself.
  'AM2': RetiredZikrRedirect('AM3'),

  /// AE16 (Short Biography of Abd al-Azim al-Hasani) was Mafatih al-Jinan's
  /// account of his life and the merits of visiting him, with nothing to
  /// recite; it is now in the merits of AE17, his ziyarat.
  'AE16': RetiredZikrRedirect('AE17'),

  /// Uhud, restored as one entry: AQ4 (the ziyarat of the martyrs of Uhud)
  /// is AQ2's second tab, and AQ3 (the merits of visiting Hamzah and the
  /// martyrs, prose only) is AQ2's merits.
  'AQ3': RetiredZikrRedirect('AQ2'),
  'AQ4': RetiredZikrRedirect('AQ2', tabIndex: 0),

  /// Al-Baqi is one tabbed entry, AP8 (the four Imams' ziyarat first): these
  /// three were never restored on their own. Their historic text, checked
  /// against duas.org's ziaratbaqi page, is AP8's tabs.
  'AP9': RetiredZikrRedirect('AP8', tabIndex: 0), // farewell to the Imams
  'AP11': RetiredZikrRedirect(
    'AP8',
    tabIndex: 1,
  ), // Ibrahim, son of the Prophet
  'AQ1': RetiredZikrRedirect('AP8', tabIndex: 2), // Fatimah bint Asad
  /// The farewell to the Holy Prophet (s.a.w.a.) is the second tab of his
  /// ziyarat in Madinah, AP2.
  'AP13': RetiredZikrRedirect('AP2', tabIndex: 0),

  /// Imam al-Reza (a.s.), Mashhad: Mafatih's chapter was one uid per page
  /// (AE3-AE8). AE3 is now the whole chapter as one tabbed entry - permission
  /// to enter (main part), the first ziyarat (tab 0), the dua after its
  /// prayer (1), al-Jawadiyya (2), Ibn Qulawayh's and al-Mufid's forms (3),
  /// the farewell (4) - so the other five open their own tab of it.
  'AE4': RetiredZikrRedirect('AE3', tabIndex: 1),
  'AE5': RetiredZikrRedirect('AE3', tabIndex: 2),
  'AE6': RetiredZikrRedirect('AE3', tabIndex: 3),
  'AE7': RetiredZikrRedirect('AE3', tabIndex: 3),
  'AE8': RetiredZikrRedirect('AE3', tabIndex: 4),

  /// AI17 (Zayd and Sa'sa'ah) was Mafatih al-Jinan's prose on Masjid
  /// Sa'sa'ah, beside Masjid Zayd in Kufa, with nothing to recite; AI16's
  /// merits carry it word for word.
  'AI17': RetiredZikrRedirect('AI16'),

  /// AK18 (The Holy Prophet and Imam Ali) was Mafatih al-Jinan's prose on
  /// why Imam Ali (a.s.) is visited on the Prophet's days, with nothing to
  /// recite; it is in the merits of AK17, the birthday ziyarat.
  'AK18': RetiredZikrRedirect('AK17'),

  /// AK1 (Merits of Visiting the Tomb of Imam Ali) was Mafatih al-Jinan's
  /// prose on the reward of the ziyarat, with nothing to recite; it is in
  /// the merits of AK4, the rites on the way to the shrine.
  'AK1': RetiredZikrRedirect('AK4'),

  /// Kufa: AI13 and AI14 were Mafatih al-Jinan's full ziyarats of Muslim ibn
  /// Aqil and Hani ibn Urwah, while G60 and G61 had shipped cut down. G60 and
  /// G61 now carry the full texts, checked against duas.org and
  /// mafatih.duas.co.
  'AI13': RetiredZikrRedirect('G60'),
  'AI14': RetiredZikrRedirect('G61'),

  /// Mada'in: AJ1 (Merits of Visiting the Tomb of Salman) and AJ4 (Visiting
  /// the Tomb of Hudhayfah al-Yamani) were Mafatih al-Jinan's prose, with
  /// nothing to recite - Salman's merits, and Hudhayfah's life, his will to
  /// his son and the mosque of al-Mada'in. Both are in the merits of AJ2,
  /// Salman's ziyarat, whose slugAliases keep their slugs.
  'AJ1': RetiredZikrRedirect('AJ2'),
  'AJ4': RetiredZikrRedirect('AJ2'),

  /// Samarra: AL4 (Permission to Enter Holy Place of Imam Ali al-Naqi) was
  /// Ibn Tawus's permission to enter, which already opens AL5's first part;
  /// its introduction is AL5's merits now. AL2 (the house of the two Imams
  /// and its mosque), AL3 (which forms to recite there) and AL10 (al-Husayn,
  /// son of Imam al-Naqi) were Mafatih al-Jinan's prose, with nothing to
  /// recite, and are the merits of AL1, the shrine's combined ziyarat. AL16
  /// (Ibn Tawus's rites attached to the Sardab chapter) points to entries
  /// that are all live, and is a paragraph of AL11's merits. Their targets'
  /// slugAliases keep the old titles' slugs (but for AL3's "Other Ziyarah").
  'AL2': RetiredZikrRedirect('AL1'),
  'AL3': RetiredZikrRedirect('AL1'),
  'AL4': RetiredZikrRedirect('AL5'),
  'AL10': RetiredZikrRedirect('AL1'),
  'AL16': RetiredZikrRedirect('AL11'),

  /// Kazimayn: AH3 (Another Ziyarah of Imam al-Kazim) is al-Mufid's
  /// ziyarat, now AH2's second tab in place of a duplicate of its first.
  /// AH1 (the merits of visiting the two Imams) and AH11 (the story of Hajj
  /// Ali al-Baghdadi) were Mafatih al-Jinan's prose, with nothing to recite,
  /// and are the merits of AH9, the ziyarat common to both Imams. Their
  /// targets' slugAliases keep the old titles' slugs.
  'AH1': RetiredZikrRedirect('AH9'),
  'AH3': RetiredZikrRedirect('AH2', tabIndex: 0),
  'AH11': RetiredZikrRedirect('AH9'),

  /// Karbala: AG15 (Explanations about the additions in Ziyarah Warith) was
  /// Mafatih al-Jinan's note that the lines some books add after Ziyarat
  /// Warith's last salutation are not narrated; AG14 carried its first part
  /// already, and now its tail too. AG20 (Visiting Imam Husayn on Special
  /// Occasions) was prose - the blessed times to visit him and two
  /// narrations on visiting him from far away - with one short greeting,
  /// all now in AG1. Their targets' slugAliases keep the old titles' slugs.
  'AG15': RetiredZikrRedirect('AG14'),
  'AG20': RetiredZikrRedirect('AG1'),

  /// B5 (Asking Permission for Entering The Holy Shrines) was Shaykh
  /// al-Kaf'ami's permission to enter, Mafatih al-Jinan's first form; B6
  /// carried only the second, al-Majlisi's. B6 now has both, Kaf'ami's as
  /// its first tab, and its slugAliases keep B5's slug.
  'B5': RetiredZikrRedirect('B6'),

  /// Baghdad: AM4 (Visiting the Tomb of Shaykh al-Kulayni) was Mafatih
  /// al-Jinan's paragraph after the deputies' ziyarat, on its own page, with
  /// nothing to recite; it closes AM3's merits now, and AM3's slugAliases
  /// keep its slug.
  'AM4': RetiredZikrRedirect('AM3'),

  /// Madinah: AP1 (the merits of visiting the Holy Prophet, Lady Fatimah
  /// and the Imams of al-Baqi) and AP3 (where Lady Fatimah is visited from,
  /// and the three opinions on her burial) were Mafatih al-Jinan's prose,
  /// with nothing to recite. They are in the merits of AP2, AP4 and AP8;
  /// their targets' slugAliases keep the old titles' slugs.
  'AP1': RetiredZikrRedirect('AP2'),
  'AP3': RetiredZikrRedirect('AP4'),

  /// AP14 (Recommended deeds in the Holy city of Madinah) is the main part
  /// of AP12, Madinah's acts and its mosques (Quba, al-Fath and the others
  /// are AP12's tabs); AP12's slugAliases keep its slug.
  'AP14': RetiredZikrRedirect('AP12'),

  /// The Holy Prophet (s.a.w.a.) from a distance is one tabbed entry, AP5
  /// (al-Majlisi's ziyarat from afar first): AP6 (the Friday ziyarat of the
  /// Prophet and the Imams from afar) is its first tab, and AP7 (Imam Ali's
  /// salawat from his Friday sermon, its narrations on greeting the Prophet
  /// now AP5's merits) its second. AP5's slugAliases keep their slugs.
  'AP6': RetiredZikrRedirect('AP5', tabIndex: 0),
  'AP7': RetiredZikrRedirect('AP5', tabIndex: 1),

  /// Iran: AE14 (Visiting Lady Fatimah al-Masumah in Qum) and G28 (Visiting
  /// the Tombs of the Descendants of the Holy Imams) were Mafatih al-Jinan's
  /// prose, with nothing to recite: G28 introduces the Imams' descendants and
  /// leads into Lady Masuma, AE14 is her shrine and merits. Both are G78's
  /// merits now. AE18 (the shrine of Hamzah, son of Imam al-Kazim, in Rey)
  /// was prose too - visit him with Abd al-Azim's ziyarat - and closes AE17's
  /// merits. Their targets' slugAliases keep the old titles' slugs.
  'AE14': RetiredZikrRedirect('G78'),
  'AE18': RetiredZikrRedirect('AE17'),
  'G28': RetiredZikrRedirect('G78'),

  /// Mashhad: AE2 (the merits of visiting Imam al-Reza), AE9 (asking for a
  /// need at his tomb, Salat Ja'far there), AE10 (his journey to Khurasan
  /// and the Golden Chain), AE11 (Shah Abbas I and the shrine), AE12 (the
  /// shrine's miracles) and AE13 (al-Jami's verses) were Mafatih al-Jinan's
  /// prose around the ziyarat, with nothing to recite. They are AE3's
  /// merits now, and its slugAliases keep their slugs.
  'AE2': RetiredZikrRedirect('AE3'),
  'AE9': RetiredZikrRedirect('AE3'),
  'AE10': RetiredZikrRedirect('AE3'),
  'AE11': RetiredZikrRedirect('AE3'),
  'AE12': RetiredZikrRedirect('AE3'),
  'AE13': RetiredZikrRedirect('AE3'),

  /// Travel: Mafatih al-Jinan opens its chapter on ziyarat with one page on
  /// the etiquette of travel, which the old corpus split in three. B1 is the
  /// whole page now, in three tabs: setting out, what to take along, and on
  /// the way. B2 (Etiquettes of Journey, the numbered etiquettes on the road)
  /// is the third tab; AE1 (Safi, Imam al-Hadi's servant, and his rings on
  /// the way to Mashhad) is the rings of the second, its story in B1's
  /// merits, and its two duas in the third. B1's slugAliases keep their slugs.
  'B2': RetiredZikrRedirect('B1', tabIndex: 1),
  'AE1': RetiredZikrRedirect('B1', tabIndex: 0),

  /// Calendar pages of Mafatih al-Jinan that only reported what happened on a
  /// day, with nothing to recite or do. S2 (the 1st of Safar: Siffin, the
  /// Imam's head brought into Damascus, Zayd ibn Ali) is in the merits of S3
  /// (3rd of Safar); S4 (the 7th: Imam al-Kazim's birth, the other date for
  /// Imam al-Hasan's martyrdom) and S8 (the last day: Imam al-Reza's
  /// martyrdom) are in S6's (28th of Safar); AC8 (7 Dhul Hijjah: Imam
  /// al-Baqir's martyrdom) is a line of AC5's, as AC9 and AC16 are; and X16
  /// (Ibn Battutah on the night of the Mab'ath in Najaf) is in X17's (that
  /// night's dua). Their targets' slugAliases keep the old titles' slugs.
  'S2': RetiredZikrRedirect('S3'),
  'S4': RetiredZikrRedirect('S6'),
  'S8': RetiredZikrRedirect('S6'),
  'AC8': RetiredZikrRedirect('AC5'),
  'X16': RetiredZikrRedirect('X17'),

  /// Taweez of the Baqiyat al-Salihat, 2026-12-22. I40 (deafness) and I47
  /// (swellings) were pointers to the last four verses of Surah al-Hashr,
  /// which I46 (warts) recites too: its first part names all three.
  'I40': RetiredZikrRedirect('I46'),
  'I47': RetiredZikrRedirect('I46'),

  /// I79 is the story of Abu al-Salt and Imam al-Reza's amulet, with no text
  /// of its own. The amulet is I78, and the story closes its merits.
  'I79': RetiredZikrRedirect('I78'),

  /// I90 is the second half of I89's page on al-Tawhid and short surahs.
  'I90': RetiredZikrRedirect('I89'),

  /// Imam Ali's narration on verses for safety, one uid per sentence: I91 is
  /// fire and drowning, I92 the unruly mount, I93 wild beasts. I95 (thieves)
  /// is the text of I62 (17:110-111); its narration is I62's merits.
  'I92': RetiredZikrRedirect('I91', tabIndex: 0),
  'I93': RetiredZikrRedirect('I91', tabIndex: 1),
  'I95': RetiredZikrRedirect('I62'),

  /// Funeral rites: Mafatih al-Jinan ends with one chapter on death, which
  /// the old corpus split page by page. I114 is the chapter now, in the order
  /// a family needs it: the last moments (I117), the shroud (I118, I120), the
  /// written testimony (I116), carrying the coffin (I121-I123), the burial
  /// (I124, I125) and the talqeen (I126). I114's slugAliases keep their slugs.
  'I117': RetiredZikrRedirect('I114'),
  'I118': RetiredZikrRedirect('I114', tabIndex: 0),
  'I120': RetiredZikrRedirect('I114', tabIndex: 0),
  'I116': RetiredZikrRedirect('I114', tabIndex: 1),
  'I121': RetiredZikrRedirect('I114', tabIndex: 2),
  'I122': RetiredZikrRedirect('I114', tabIndex: 2),
  'I123': RetiredZikrRedirect('I114', tabIndex: 2),
  'I124': RetiredZikrRedirect('I114', tabIndex: 3),
  'I125': RetiredZikrRedirect('I114', tabIndex: 3),
  'I126': RetiredZikrRedirect('I114', tabIndex: 4),

  /// I103 (the manners of aqiqah) is the second tab of I102 (its duas), and
  /// I113 (what brings forgetfulness) the end of E81's merits.
  'I103': RetiredZikrRedirect('I102', tabIndex: 0),
  'I113': RetiredZikrRedirect('E81'),
};
