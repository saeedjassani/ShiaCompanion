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
