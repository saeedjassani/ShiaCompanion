# Dua Shorts

Vertical videos (20-30 seconds, or a whole short dua) (1080×1920) for YouTube Shorts, Reels and
WhatsApp: a few lines of one dua over shrine photos, each Arabic word appearing
as the reciter says it, with plain English under it.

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
3. Set `linesEnd` where the last word dies away and `swapAt` where the second
   photo fades in. `top`, `size` and `enTop` place each line; keep text off the
   dome's finial and above y 1300, where the apps draw their buttons.
4. Look at stills, build, and watch it once with sound.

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

From Wikimedia Commons, all CC0 (no credit needed). Read a photo's own
description to be sure which shrine it shows: Bayn al-Haramayn has two.

| File | Commons title | By |
|---|---|---|
| `najaf_imam_ali_morning.jpg` | Ali's shrine in the morning | AHK AV |
| `karbala_imam_husayn_night.jpg` | Beyn-əl Hərəmeyn, Kərbəla | BlueSky Tr |
| `madinah_green_dome.jpg` | Exterior of Masjid al-Nabawi in 2024 | see the Commons page |

`dua-kumayl` was first posted with the app's more formal English; the entry here
has the plain wording.
