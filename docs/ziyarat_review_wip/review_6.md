# Review slice 6: Translations (docs/ZIYARAT_GUIDE_REVIEW.md, "## Translations")

Local copy of the Urdu Mafatih (mafatih.duas.co, 146 pages: all ziyarat sections, Kufa/Sahla mosques, weekly aamal, Masoomeen namaz) scraped to text for counting.

### Translations
- FIXED  | Urdu Jamkaran tahiyyat label | Urdu Mafatih writes «نماز تحیت مسجد» 3 times (Sahla, Madina mosques, Mada'in) to «تحیۃ المسجد» once; the guide's tips (5) and the Persian label already do. Guide label `site.jamkaran_mosque.ziyarat.0.label` and F41 0, 1 and AI15 49 now say «نماز تحیت مسجد».
- CLOSED | Session 9, Gujarati | Re-read in this pass: AH2's two labels and 16 instruction lines and the Kazimayn guide keys (`site.kazimayn_shrine.*`, `plan.kazimayn_haram.*`) are correct, idiomatic and in the corpus's wording (રોઝા, પઢો, ઝિયારતની બે રકાત, સૈયદ ઇબ્ને તાઉસ / શૈખ મુફીદ મુજબ); the one open point, ઇમામ/ઈમામ, is settled below.
- FIXED  | Session 11, Urdu and Persian: the soil | Urdu now says خاک شفا: the Urdu Mafatih's chapter is «خاک شفا کے فوائد» (خاک شفا 11 times, تربت never), and in Urdu تربت mostly means the grave (as G11 102 and Y7 17 use it). Changed: AG21 labels/lines 0, 1, 10, 11, 12, 18, 21, 22, 26 and its merits' link to I11, B1 34's link text, R1 10's gloss, and the index titles of I11 and AG21. Persian keeps تربت, the standard Persian word (Ansarian's Mafatih: «آداب تربت امام حسین»). Left alone: Urdu I7 16 (تربت = a prayer tablet), G11 102 and Y7 17 (= grave).
- FIXED  | Session 11, Arabic «برواية الشيخ الكفعمي» | Now «إذن الدخول كما أورده الشيخ الكفعمي» and «… كما أورده العلامة المجلسي» (both compilers recorded the form; matches ur «سے منقول», fa «به نقل», gu «નકલ થયેલ»): ar B6 0, 24 and guide `site.sardab_al_ghayba.ziyarat.0.label`, `plan.samarra_haram.sardab.ziyarat.0.label`.
- CLOSED | Session 11, Arabic «تربة قبره (تربة الشفاء)» | The note sits on Imam Husayn's shrine, so «تربة قبره» is unambiguous; «تربة الشفاء» is the Arabic sources' own name and parallels ur/fa «(خاک شفا)»; «التربة الحسينية» would add nothing.
- CLOSED | Session 11, B6.13 | Keep: the (ع) inside the quoted name tells the reader to add the salutation, as the English line does; all four languages agree.
