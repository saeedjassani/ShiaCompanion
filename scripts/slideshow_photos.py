#!/usr/bin/env python3
"""Makes the slideshow's background photos (macOS: it uses sips).

For each photo in PHOTOS it cuts ORIGINALS/<id>.jpg to 16:9, writes
web/slideshow/<id>.jpg (up to 3840 wide, never enlarged) and <id>-small.jpg for the picker, and prints the
`dim` to give it in lib/pages/zikr/slide_backgrounds.dart.

`dim` is the least darkening that keeps the slideshow's smallest print
4.5:1 (WCAG AA) on the brightest 2% of the photo.

Usage: python3 -I scripts/slideshow_photos.py ORIGINALS [id...]

ORIGINALS holds the files named in docs/SLIDESHOW_PHOTOS.md, as downloaded.
"""

import struct
import subprocess
import sys
import tempfile
from pathlib import Path

OUT = Path("web/slideshow")

# id: left, top and width of the 16:9 cut, in the original's pixels.
PHOTOS = {
    "karbala": (872, 317, 3840),
    "najaf": (400, 0, 2624),
    "abbas": (750, 0, 6960),
    "mashhad": (0, 100, 3543),
    "qom": (0, 297, 3840),
    "mountain": (0, 150, 3840),
    "peaks": (0, 330, 4176),
    "sea": (0, 200, 5092),
    "stars": (465, 0, 7256),
}

# slidePhotoMuted and slidePhotoDim in slide_backgrounds.dart.
TEXT = (0xE6, 0xDA, 0xCB)
DIM = (0x0E, 0x0B, 0x08)
CONTRAST = 4.5
# Any less and a busy photo competes with the text, however dark it is.
LEAST_DIM = 0.55

MOST_BYTES = 1_800_000
SIZES = [(3840, 72), (3840, 60), (3840, 50), (2880, 60), (2560, 60), (2560, 45)]


def sips(*args):
    subprocess.run(["sips", *map(str, args)], check=True, capture_output=True)


def jpeg(source, target, width, quality):
    sips(
        "-s", "format", "jpeg", "-s", "formatOptions", quality,
        "-z", width * 9 // 16, width, source, "--out", target,
    )


def linear(value):
    value /= 255
    return value / 12.92 if value <= 0.04045 else ((value + 0.055) / 1.055) ** 2.4


LINEAR = [linear(value) for value in range(256)]


def luminance(rgb):
    r, g, b = (LINEAR[round(value)] for value in rgb)
    return 0.2126 * r + 0.7152 * g + 0.0722 * b


def pixels(bmp):
    """The pixels of an uncompressed 24- or 32-bit BMP."""
    data = bmp.read_bytes()
    start = struct.unpack_from("<I", data, 10)[0]
    width, height = struct.unpack_from("<ii", data, 18)
    size = struct.unpack_from("<H", data, 28)[0] // 8
    stride = (width * size + 3) // 4 * 4
    for y in range(abs(height)):
        for x in range(width):
            b, g, r = data[start + y * stride + x * size :][:3]
            yield r, g, b


def dim_for(photo, work):
    bmp = work / "small.bmp"
    # Fine enough to keep the white lines of tilework, not single stars.
    sips("-s", "format", "bmp", "-z", 540, 960, photo, "--out", bmp)
    brightest = sorted(pixels(bmp), key=luminance)
    worst = brightest[int(len(brightest) * 0.98)]
    text = luminance(TEXT) + 0.05
    for percent in range(int(LEAST_DIM * 100), 100):
        dim = percent / 100
        ground = [p * (1 - dim) + d * dim for p, d in zip(worst, DIM)]
        if text / (luminance(ground) + 0.05) >= CONTRAST:
            return dim
    raise ValueError(photo)


def main(argv):
    if not argv:
        sys.exit(__doc__)
    originals = Path(argv[0])
    OUT.mkdir(parents=True, exist_ok=True)
    for name in argv[1:] or PHOTOS:
        left, top, width = PHOTOS[name]
        height = width * 9 // 16
        with tempfile.TemporaryDirectory() as folder:
            work = Path(folder)
            cut = work / "cut.png"
            sips(
                "-s", "format", "png", "-c", height, width,
                "--cropOffset", top, left, originals / f"{name}.jpg", "--out", cut,
            )
            photo = OUT / f"{name}.jpg"
            # Finely patterned photos (tilework) get smaller until they load
            # quickly; behind the dimming it does not show.
            for wide, quality in SIZES:
                wide = min(wide, width)
                jpeg(cut, photo, wide, quality)
                if photo.stat().st_size <= MOST_BYTES:
                    break
            jpeg(cut, OUT / f"{name}-small.jpg", 240, 75)
            kilobytes = photo.stat().st_size // 1024
            print(f"{name}: dim {dim_for(cut, work):.2f}, {wide} wide at quality {quality}, {kilobytes} KB")


if __name__ == "__main__":
    main(sys.argv[1:])
