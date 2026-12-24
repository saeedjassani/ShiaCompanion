# Dua Shorts

Vertical videos (1080×1920; 20-30 seconds, or a whole short dua) for YouTube
Shorts, Reels and WhatsApp: a few lines of one dua over shrine photos, each
Arabic word appearing as the reciter says it, and its plain English with it.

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
2. Get the word times with `timing.py`, then **check them**: Whisper places
   words late after a pause. The first Rajab cut lost its opening word that way.
   Compare each line's start with the spectrogram, and transcribe the finished
   video line by line.
3. Split the English into phrases, each with the number of the Arabic word it
   appears with (from 0): `["Your door", 0], ["is open", 1]`. Where the two
   languages order words differently, wait for the word that completes the phrase.
4. Set `linesEnd` where the last word dies away, and each later photo's `at`,
   where it fades in. `from` and `to` are the camera: centre x, centre y and
   height of the visible part, as fractions of the photo. `top`, `size` and `enTop` place each line; keep text off the
   dome's finial and above y 1300, where the apps draw their buttons.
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
- End on `www.shiacompanion.app`, with the `www.`, so people see it is a website.
- Say who is addressed (`addressee`) when it is not Allah, or whom the dua is for.
- Set `outro` when the Short has the whole dua, as Dua Faraj does: the default end
  card says "Read it in full".
- Confirm we may use the recitation on YouTube before posting.

## Photos

Give each Short its own photos, and look beyond Najaf and Karbala: Mashhad,
Kadhimayn, Samarra, Qom, Damascus, Madinah, Makkah, Jamkaran. A shrine is free to
photograph, but the photo belongs to its photographer, so use only CC0 and CC BY
ones from Wikimedia Commons. **CC BY needs the credit in the video's
description**, saying it was edited, so skip photos
whose credit you would not want there (news outlets, politicians). Leave CC BY-SA alone: it could put the whole
video under the same licence. Read a photo's own description to be sure which
shrine it shows: Bayn al-Haramayn has two.

`sky.py` crops a photo and continues its plain sky upwards, for text above a
building that fills the frame.

| File | Commons title | By | Licence |
|---|---|---|---|
| `najaf_imam_ali_morning.jpg` | Ali's shrine in the morning | AHK AV | CC0 |
| `karbala_imam_husayn_night.jpg` | Beyn-əl Hərəmeyn, Kərbəla | BlueSky Tr | CC0 |
| `madinah_green_dome.jpg` | Exterior of Masjid al-Nabawi in 2024 | see the Commons page | CC0 |
| `karbala_hazrat_abbas.jpg` | Bab Al-Khan, Karbala 56001, Iraq - panoramio (2) | سید محمود جوادی | CC BY 3.0 |
| `mashhad_courtyard.jpg` | ضامن آهو- از گوشه صحن آزادی - panoramio | سید محمود جوادی | CC BY 3.0 |
| `karbala_hazrat_abbas_dome.jpg` | Karbala 56001, Iraq - panoramio (32) | سید محمود جوادی | CC BY 3.0 |
| `jamkaran.jpg` | Jamkarān, Qom, Iran - panoramio (1) | meisam hassanzadeh | CC BY 3.0 |
| `kaaba.jpg` | Kaaba, Never still | omar_chatriwala | CC BY 2.0 |

`dua-kumayl` was first posted with the app's more formal English; the entry here
has the plain wording.
