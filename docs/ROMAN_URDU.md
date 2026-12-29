# Roman Urdu spelling guide

The owner approved this style on 2026-12-26. Dua Kumayl
(`assets/zikr_i18n/ur_Latn/E31.json`) is the model to follow for a dua and
`lib/l10n/app_ur_Latn.arb` for app text.

Roman Urdu (`ur_Latn`) is the app's existing Urdu written in English letters.
It is a respelling, not a new translation:

- Keep the Urdu's words and their order. Never simplify, explain or swap a
  word for an easier one.
- If the Urdu looks wrong, fix the Urdu first, then respell it.
- Write what a reader would type in a message: plain English letters only,
  no accents or dots, and no apostrophe for ain and hamza. The one exception is
  a word that would otherwise read as another: sa'at (hour), not saat (seven).

## Words that look the same in Urdu script

Urdu script writes these pairs alike, so choose by meaning every time. A wrong
choice changes the sentence.

| Urdu | Roman | Meaning |
| --- | --- | --- |
| میں | **main** / **mein** | I / in |
| تو | **tu** / **to** | you / then |
| پر | **par** / **pur** | on, but / full |
| کیا | **kiya** / **kya** | did / what, whether |
| اس | **is** / **us** | this / that |
| ان | **in** / **un** | these / those |
| کہ, کے, کی | **ke**, **ke**, **ki** | that / of / of |
| علم | **ilm** / **alam** | knowledge / standard |

Two Urdu words that differ in script would come out alike, so they are kept
apart: روضہ (shrine) is **rauza**, روزہ (fast) is **roza**. Saturday is
**Saneechar**, since *Hafta* also means "week" ("Har Hafta" is "every week").

## Vowels

| Sound | Write | Examples |
| --- | --- | --- |
| آ at the start | aa | aag, aaqa, aasman |
| long a in a one-syllable word ending in a consonant | aa | naam, paas, raat, zaat |
| the same words with an ending, and plurals in -aat | aa | kaamon, saamne, raatein, baaton, jaanta, halaat |
| the last syllable of an Arabic noun, where it is long and stressed | aa | ahkaam, aamaal, anjaam, arkaan |
| long a elsewhere | a | mera, gunah, azab, sawal |
| long i before a final consonant | ee | cheez, azeem, taufeeq |
| long i at the end | i | meri, teri, bhi |
| long u before a final consonant | oo | noor, door, qabool, huzoor |
| verb ending وں | oon | hoon, karoon, jaoon |
| future گا, گے, گی | joined | karoonga, rahega, hogi |
| plural ending وں | on | gunahon, bandon |
| plural ending یں | ein | nematein, balaein |
| ai / au | ai / au | hai, taufeeq, tauheed |

## Consonants

| Urdu | Write |
| --- | --- |
| ق | q (qabool, haq), never k |
| خ and کھ | kh |
| غ and گھ | gh |
| چ / چھ | ch / chh (chhupana) |
| ز ذ ض ظ | z |
| س ص ث | s |
| ت ط ٹ | t |
| د ڈ | d |
| ر ڑ | r |
| و | w (wasta, woh), v is not used |
| ع and ء | not written (ilm, amal, dua, maaf) |
| ں | n (main, nahin) |

## Common words

ae (O), hai, hain, hoon, tha, nahin, na, aur, ya, jo, jis, jin, yeh, woh, kyunke,
jabke, taake, ke liye, ke zariye, mujhe, mujh, tujhe, tujh, apna, sab, har,
bohat, zyada, kuch, siwa, saamne, taraf, tarah, Allah, Khuda, Rab, Mabood,
Maula, Aaqa, rehmat, maghfirat, bakhshish, mehrban, azab, gunah, dua, namaz.

## Joining words

- Izafat is `-e-`: ahl-e-tauheed, izhar-e-ajz.
- و between two nouns is `-o-`: fazl-o-karam, afw-o-bakhshish.
- Separate words the Urdu runs together: جسکے is "jis ke", اسکی is "us ki".

## Names, titles and honorifics

- Names, prayers, months and dua titles use the app's English spelling:
  Husayn, Fatimah, Zuhr, Ramazan, Dua Kumayl, Ziyarat Ashura.
- Honorifics are the English ones: (a.s.), (s.a.w.a.), (s.a.), (a.t.f.s.).

## Capitals, punctuation and digits

- Start each line with a capital letter. Inside a line, capitalise only names
  and words addressing or naming God (Allah, Khuda, Rab, Mabood, Maula, Aaqa).
  Pronouns stay small: tu, tera.
- Use `,` `?` `!` and `.` where the Urdu has `،` `؟` `!` `۔`.
- Digits are 0-9.

## App text

- English words the Urdu borrows keep their English spelling: download,
  playlist, bookmark, notification, widget, tap.
- App text uses the everyday word people say, not the formal Urdu one. Duas
  always follow the Urdu.

| English | Write | Not |
| --- | --- | --- |
| Settings | Settings | Tarteebat |
| Search | Search | Talash |
| Save changes | Changes save karein | Tabdeeliyan mehfooz karein |
| Choose my city | Apna shehar chunein | Apna shehar muntakhab karein |
| Location needed | Location chahiye | Location darkar hai |
| Correction | Correction | Tasheeh |
| Finding your location | Aap ki location maloom ki ja rahi hai | Aap ka maqam maloom kiya ja raha hai |

## Drafting a batch

`scripts/zikr_i18n/roman_urdu.py` lines the Roman up with the Urdu word by
word, so a skipped, added or wrong word shows up. For each entry:

1. **Word lists.** Two lists settle spellings before you start, and win over
   your own habits: `roman_urdu.py words --lexicon` (every word of the
   shipped zikrs, in lower case; `a | b` depends on meaning) and
   `scripts/zikr_i18n/roman_urdu_words.tsv` (frequent words of the Quran and
   the next duas that nothing shipped yet spells). If they differ, what has
   shipped wins. `lib/l10n/app_ur_Latn.arb` has more words that
   `--lexicon` does not read.
2. **Source.** `roman_urdu.py dump G1`, or `dump A6:0-99` for part of a long
   one, prints `<segment>TAB<Urdu>` lines; `m0`, `m1`... are the paragraphs
   of the merits note.
3. **Respell** each line into `G1.tsv` (or `A6_0.tsv`, `A6_100.tsv`...) as
   `<segment>TAB<Roman>`. Do it by reading, not with a word-replacement
   script: main/mein, tu/to, par/pur, kya/kiya, is/us, in/un and use/ise need
   the sentence.
4. **Check** with `roman_urdu.py check G1.tsv`. Fix errors, and read every
   "look" line; names, honorifics and Arabic phrases are often fine. A
   clean check is not a proofread: it can't see a wrong main/mein, is/us,
   in/un, tu/to or kya/kiya, so reread for those.
5. **Build** with `roman_urdu.py build *.tsv`, then `check <uid>` for lines
   missing between the parts, then `roman_urdu.py words`
   across everything: a spelling used once or twice against dozens is a slip,
   unless its meaning differs.
6. **Independent review** by an agent that did not draft it, reading Urdu and
   Roman side by side. Then `zikr_i18n.py check` and
   `flutter test test/zikr_translations_test.dart`.

If the Urdu is wrong, fix `ur/<uid>.json` too and say so in the PR.

More rules that came up:

- Words the Urdu runs together are separate: کردیا "kar diya", ہوگیا "ho
  gaya", ہوجائے "ho jaye", کرسکتے "kar sakte".
- Write the izafat where it is said but not marked: راہ خدا "raah-e-Khuda",
  روز قیامت "roz-e-qiyamat", اہل کتاب "ahl-e-kitab".
- انہی **unhi** / **inhi**, اسی **usi** / **isi**, اسے **use** / **ise**, as
  with us/is; یہی **yehi**, وہی **wohi**.
- (ص) is (s.a.w.a.); (ع) is (a.s.), or (s.a.) for Lady Fatimah and Lady Zainab.
  علیہ السلام written out in full is (a.s.) too.
- غائب (absent) is **ghaaib**, apart from غیب (the unseen), **ghaib**.
- The Quran's Basmala, عظیم اور دائمی رحمتوں والے خدا کے نام سے, is always
  "Azeem aur daimi rehmaton wale Khuda ke naam se".
- The letters that open surahs are spelled as read: الۤمۤ "Alif Laam Meem",
  الۤرۤ "Alif Laam Raa", حمۤ "Haa Meem", یٰسۤ "Ya-Sin", طٰہٰ "Ta-Ha",
  کۤہٰیٰعۤصۤ "Kaaf Haa Yaa Ain Saad", الۤمۤصۤ "Alif Laam Meem Saad", الۤمۤرۤ
  "Alif Laam Meem Raa", طٰسۤ "Taa Seen", طٰسۤمۤ "Taa Seen Meem", عۤسۤقۤ "Ain Seen
  Qaaf", صۤ "Saad", قۤ "Qaaf", نۤ "Noon".
- A masculine noun in ہ before ke/ki/ka/ko/se/mein/par is written as it is
  said: راستہ پر "raaste par", بندہ کو "bande ko". Inside an izafat it stays:
  "ahl-e-khana ko".
- نکالنا (take out) is **nikaal-**, نکلنا (come out) **nikal-**; مارا (struck)
  is **maara**. دار (abode) is **daar**: daar-e-aakhirat.
- Settled spellings: humein, hum, saara, baahar, pohanch-, pukaar-, jabke,
  beniyaz, zimma dar, Bani Israel, Taurat, Rab-ul-aalameen. "khuda" is
  small only for false gods, paighambar is small, Rasool is capital for the
  Prophet.
- More of them: Ahl al-Bayt (اہل بیت), Aimmah and Aimmah-e-masoomeen, Nabi for
  the Prophet himself (nabi for any other), Rooh al-Qudus, Koh-e-Toor,
  Aan-Hazrat, jaye panah, qarar gah, bilakhir, behosh.
- A verb in وں is **-oon** (پاؤں "I find" is paoon); paon is feet. The suffix
  باز is **-baz** (paakbazon, dhoke bazon); baazuon is arms. آلام (sufferings)
  is aalaam, عالم (world) aalam, عالموں **aalamon** (worlds, as in "aalamon ka
  Rab") or **aalimon** (scholars); سیر (sated) is ser, سیر (journey) sair;
  دھوئیں (wash) is dhoein, دھوئیں (smoke) dhuein.
- مبعث is Mab'ath, یکم yakum, ضریح zarih, مٹھاس mithas, حامیوں haamiyon, دوحہ (tree)
  dauha, میل کچیل mail kuchail, مندمل mundamil.
- Vocative plurals keep no nasal, in the Urdu too: اے حجتو "ae hujjato", اے اماموں
  is a slip for اے امامو "ae Imamo".
