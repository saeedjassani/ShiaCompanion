# Slideshow photos

The zikr slideshow's photo backgrounds, on the website only: they are for a
centre's projector or TV. They live in `web/slideshow/`, which the website
serves and no app bundles, and load only once someone opens the picker (the
small ones) or picks one.

| Id | Shows | By | Licence | Source |
|---|---|---|---|---|
| `karbala` | Shrine of Imam Husayn, Karbala, with the full moon before Arbaeen 2017 | Samerhusseini87 | CC BY-SA 4.0 | https://commons.wikimedia.org/wiki/File:%D8%AD%D8%B1%D9%85_%D8%A7%D9%84%D8%A7%D9%85%D8%A7%D9%85_%D8%A7%D9%84%D8%AD%D8%B3%D9%8A%D9%86.jpg |
| `najaf` | Shrine of Imam Ali, Najaf, in the morning | AHK AV | CC0 | https://commons.wikimedia.org/wiki/File:Ali%27s_shrine_in_the_morning.jpg |
| `abbas` | Shrine of Abbas, Karbala | Sameralhusseini1987 | CC BY-SA 4.0 | https://commons.wikimedia.org/wiki/File:%D8%A7%D9%84%D8%B9%D8%AA%D8%A8%D8%A9_%D8%A7%D9%84%D8%B9%D8%A8%D8%A7%D8%B3%D9%8A%D8%A9.jpg |
| `mashhad` | Shrine of Imam Reza, Mashhad, at night (2007) | Mohammad Hosein Tabatabaeian | CC BY-SA 3.0 | https://commons.wikimedia.org/wiki/File:Imam_Reza_shrine.jpg |
| `qom` | Tilework over an entrance, shrine of Fatima Masuma, Qom | Amir Pashaei | CC BY-SA 4.0 | https://commons.wikimedia.org/wiki/File:Fatima_Masumeh_Shrine,_Qom,_Iran.jpg |
| `mountain` | The Matterhorn at sunset | Sam Ferrara | CC0 | https://commons.wikimedia.org/wiki/File:Matterhorn_sunset_2016_(Unsplash).jpg |
| `peaks` | Snowcapped mountains from the air | Barbara Xia | CC0 | https://commons.wikimedia.org/wiki/File:Snowcapped_mountains_(Unsplash).jpg |
| `sea` | Sunset at sea, Komodo, Indonesia | Jakub Hałun | CC BY 4.0 | https://commons.wikimedia.org/wiki/File:Sunset_on_the_sea_in_Komodo_National_Park,_Indonesia,_20250826_1753_3754.jpg |
| `stars` | The Milky Way over Lake Sticada, Croatia | Šime Barešić | CC0 | https://commons.wikimedia.org/wiki/File:Milky_way_above_Lake_Sticada,_Croatia_-_Flickr_-_otrow_photography.jpg |

All are from Wikimedia Commons. Each is cut to 16:9 and scaled down; nothing
else in the files is changed. The slideshow darkens them as it draws them. The
cut versions of CC BY-SA photos stay under the same licence.

CC BY and CC BY-SA ask for a credit, so the slideshow's panel names the chosen
photo's author and licence and links to its page. Keep that line.

## Adding or replacing one

1. Pick a photo at least 2560 wide after the cut, sharp, with no watermark and
   nobody recognisable, under CC0, CC BY or CC BY-SA. Check that it shows what
   it says: read its description, and any banners in it. Calm photos work best
   behind text, and avoid ones tied to one occasion (a mourning banner).
2. Save the original as `<id>.jpg` in a folder outside the repo, add its cut to
   `PHOTOS` in `scripts/slideshow_photos.py`, and run (on a Mac)
   `python3 -I scripts/slideshow_photos.py <folder> <id>`.
3. Add it to `slideBackgrounds` in `lib/pages/zikr/slide_backgrounds.dart` with
   the `dim` the script printed (or more for a busy one: Qom's tilework has
   0.66, not 0.55), and to the table above. A landscape's name is
   a new `slideshowPhoto*` string in every `app_<code>.arb`.

`test/slide_backgrounds_test.dart` checks that the list, the files and this
table agree.
