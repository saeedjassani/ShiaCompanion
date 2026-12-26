# Dua Shorts

Vertical videos (1080×1920; 20-45 seconds, or a whole short dua) for YouTube
Shorts, Reels and WhatsApp: a few lines of one dua over shrine photos. **Both
languages come word by word**: each Arabic word as the reciter says it, and its
plain English one word at a time with it.

```bash
node docs/promo/shorts/make.js rajab-dua stills 0,8,25
```

```bash
node docs/promo/shorts/make.js rajab-dua
```

The first writes single frames to `out/` for checking the layout; the second
makes `out/rajab-dua.mp4` (about a minute). `out/` is gitignored. Needs node
with Playwright, ffmpeg and python3; the recitation comes from the app's R2
bucket.

## Adding one

1. Pick 2-5 lines that make a complete thought, and add an entry to
   `shorts.json`. `uid` is the zikr, `audio` its file in
   `assets/zikr_audio.json`. All times are seconds in that recording.
2. Get the word times with `timing.py`, which lines the text you give it up with
   the recording. Check each line's start against the spectrogram it writes, and
   set the end of the last word by ear: a long held vowel can fool it.
3. Split the English into phrases, each with the number of the Arabic word it
   translates (from 0): `["Your door", 0], ["is open", 1]`. Its words then follow
   one another while that word is recited. Keep phrases short, one per Arabic
   word where you can. Where the two languages order words differently, wait for
   the word that completes the phrase.
4. Set `linesEnd` where the last word dies away, and each later photo's `at`,
   where it fades in: change it with a new thought, about every 8-12 seconds.
   `from` and `to` are the camera: centre x, centre y and height of the visible
   part, as fractions of the photo. `top`, `size` and `enTop` place each line;
   keep text above y 1300, where the apps draw their buttons.
5. Look at stills, build, and watch it once with sound.

## House style

- **Open on the dua's own idea** ("Your door is open"), over a shrine. It is
  also the thumbnail. No "Reciting Dua Kumayl tonight?" questions.
- **Plain English** anyone can follow: no "boons", "lamentation",
  "intercede". Capital You for Allah, small you for the Prophet and Imams.
- **No mistakes in it.** `check.py` (run by every build) fails unless the Arabic
  is the app's text, vowel marks included, and prints the app's English beside
  the Short's. Then compare each line with the Arabic itself and the
  `assets/zikr_i18n/` translations: simple must not mean different
  (لِلرَّاغِبِيْنَ is "long for You", not just "turn to You").
- **Dua Tawassul: one Ma'soom per Short**, that section from its first word to
  its last (the Prophet's opens with the Bismillah), over that Ma'soom's shrine
  and no other photo.
- End on `www.shiacompanion.app`, with the `www.`, so people see it is a website.
- Say who is addressed (`addressee`) when it is not Allah, or whom the dua is
  for, or when it is recited.
- Set `outro` when the Short has the whole dua, as Dua Faraj does: the default end
  card says "Read it in full".
- Confirm we may use the recitation on YouTube before posting.

## Photos

**Different photos in every Short, and sharp ones.** The build fails if a photo
is already in another Short, is missing from the list below, or would be enlarged
at any moment of the camera move (the first Shorts blew up small photos almost
three times). So start from one at least 2,500 px tall, best a portrait with real
sky or a dark night for the words, and look at it full size before using it. Go
beyond Najaf and Karbala: Mashhad, Kadhimayn, Samarra, Qom, Damascus, Madinah,
Makkah, Jamkaran.

**Only the shrines of the Ahlulbayt (a.s.), the Kaaba and our own mosques.** In
Madinah show the Prophet's (s.a.w.a.) Green Dome alone: never the silver dome that
stands beside or in front of it, which is in nearly every photo of the mosque, so
zoom in and check, and crop it out or use another photo. No tombs or mosques of
anyone else, such as the Umayyad Mosque in Damascus.

A shrine is free to photograph, but the photo belongs to its photographer, so use
only CC0 and CC BY ones from Wikimedia Commons. **CC BY needs the credit in the
video's description**, saying it was edited, so skip photos whose credit you would
not want there (news outlets, politicians). Leave CC BY-SA alone: it could put the
whole video under the same licence. Read a photo's own description to be sure
which shrine it shows: Bayn al-Haramayn has two. Commons throttles cloud sessions
(429): retry after the seconds it says, and take the 3840px (landscape) or 1920px
(portrait) rendition from the photo's `thumburl` instead of the original.

`sky.py` crops a photo and continues its plain sky upwards, for text above a
building that fills the frame.

| File | Commons title | By | Licence |
|---|---|---|---|
| `kadhimayn_domes.jpg` | Kadhimiya, Baghdad, Iraq - panoramio (18) | سید محمود جوادی | CC BY 3.0 |
| `najaf_clock_tower.jpg` | مناره ساعت حرم امیر المومنین علی علیه السلام - panoramio | سید محمود جوادی | CC BY 3.0 |
| `mashhad_night.jpg` | حرم امام رضا محرم 1403 | Fateme1999yaghma | CC BY 4.0 |
| `karbala_dusk.jpg` | Karbala 56001, Iraq - panoramio (25) | سید محمود جوادی | CC BY 3.0 |
| `karbala_bayn_al_haramayn_night.jpg` | Beyn-əl Hərəmeyn, Kərbəla | BlueSky Tr | CC0 |
| `karbala_hazrat_abbas.jpg` | Bab Al-Khan, Karbala 56001, Iraq - panoramio (2) | سید محمود جوادی | CC BY 3.0 |
| `karbala_hazrat_abbas_dome.jpg` | Karbala 56001, Iraq - panoramio (32) | سید محمود جوادی | CC BY 3.0 |
| `kaaba_door.jpg` | The Ka'ba, Great Mosque of Mecca, Saudi Arabia (4) | Richard Mortel | CC BY 2.0 |
| `madinah_green_dome_only.jpg` | Close-up shot of the Green Dome at The Prophet's Mosque (Al Masjid-e-Nabawi) | TheHadiRahim | CC0 |
| `kadhimayn_courtyard.jpg` | Kadhimiya, Baghdad, Iraq - panoramio (19) | سید محمود جوادی | CC BY 3.0 |
| `mashhad_courtyard.jpg` | ضامن آهو- از گوشه صحن آزادی - panoramio | سید محمود جوادی | CC BY 3.0 |
| `jamkaran.jpg` | Jamkarān, Qom, Iran - panoramio (1) | meisam hassanzadeh | CC BY 3.0 |
| `kufa_gate.jpg` | در مسجد کوفه - panoramio | سید محمود جوادی | CC BY 3.0 |
| `kufa_minaret_dome.jpg` | مناره جدید مسجد کوفه - panoramio | سید محمود جوادی | CC BY 3.0 |

`dua-kumayl` was first posted with the app's more formal English; the entry here
has the plain wording.
