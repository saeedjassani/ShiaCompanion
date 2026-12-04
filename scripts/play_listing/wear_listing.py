"""Updates the Play listing for the Wear OS app: the full description in each
language, and the Wear OS screenshots.

Play rejected Wear OS builds 100146 and 100147 because the listing's full
description named neither the tile nor the complications, and its Wear OS
screenshots were cropped. This puts docs/STORE_LISTING.md's "Google Play"
full descriptions (each with a Wear OS line naming both) and five fresh
square screenshots (StoreScreenshotTest) on the listing.

Run by .github/workflows/play-wear-listing.yml, which holds the Play
credentials. By hand:

    GOOGLE_PLAY_SERVICE_ACCOUNT_CREDENTIALS="$(cat key.json)" \\
      python3 -I scripts/play_listing/wear_listing.py \\
        --screenshots android/wear/app/build/outputs/store-screenshots [--commit]

Without --commit it is a dry run: it opens a Play edit, prints each
language's current and new description as a diff and the Wear OS
screenshots each language has now, then deletes the edit. Nothing changes.

With --commit it makes the changes and commits the edit with
changesNotSentForReview=true, so nothing goes to review: press "Send for
review" on Play Console's Publishing overview when ready. It never touches a
track, a release, the title, the short description or the phone screenshots.

Safety rules:
- Only languages already on the Play listing are touched.
- A description is replaced only when the current one is the new one minus
  its Wear OS line (or already equal). Any other difference is printed and
  that language is left alone - someone edited it in Play Console, and
  docs/STORE_LISTING.md should catch up first.
- en-US's Wear OS screenshots are replaced. Another language's are replaced
  (with the same English images) only if it has a set of its own; otherwise
  it keeps falling back to en-US.

Needs google-auth and requests (pip install google-auth requests).
"""
import argparse
import difflib
import json
import os
import pathlib
import re
import struct
import sys

from google.auth.transport.requests import AuthorizedSession
from google.oauth2 import service_account

ROOT = pathlib.Path(__file__).resolve().parents[2]
DOC = ROOT / 'docs' / 'STORE_LISTING.md'
sys.path.insert(0, str(ROOT / 'scripts' / 'store_screenshots'))
from check_listing import fields  # noqa: E402  (the doc's own field parser)

PACKAGE = 'com.developer110.shiacompanion'
API = f'https://androidpublisher.googleapis.com/androidpublisher/v3/applications/{PACKAGE}'
UPLOAD = f'https://androidpublisher.googleapis.com/upload/androidpublisher/v3/applications/{PACKAGE}'
SCOPE = 'https://www.googleapis.com/auth/androidpublisher'
IMAGE_TYPE = 'wearScreenshots'
PRIMARY = 'en-US'

# StoreScreenshotTest's files, in the order the listing shows them.
SCREENSHOTS = ['1_home.png', '2_home_prayer_times.png', '3_calendar.png',
               '4_calendar_upcoming.png', '5_tasbeeh.png']
SIZE = (908, 908)

# The line every language's Play description adds for the watch app.
WEAR_MARKER = 'Wear OS'

# Listings with no full description in docs/STORE_LISTING.md: their Wear OS
# line is added after the description's last bullet. The French follows the
# watch app's own French strings (android/wear/.../values-fr/strings.xml).
EXTRA_WEAR_LINES = {
    'fr-FR': '• Application Wear OS : horaires de prière, calendrier hégirien et compteur '
             'de tasbih sur votre montre, une tuile (Tile) des horaires de prière, et des '
             'complications de cadran pour la prochaine prière, la date hégirienne et le '
             'compte du tasbih',
}


def with_wear_line(current, line):
    """current with line added after its last bullet, or None if it has no bullet."""
    if WEAR_MARKER in current:
        return current
    parts = current.replace('\r\n', '\n').split('\n')
    bullets = [i for i, part in enumerate(parts) if part.lstrip().startswith('•')]
    if not bullets:
        return None
    parts.insert(bullets[-1] + 1, line)
    return '\n'.join(parts)
FULL_DESCRIPTION_LIMIT = 4000


def play_locales(text):
    """{'English': 'en-US', 'Arabic': 'ar', ...} from "Which languages go where"."""
    table = text.split('## Which languages go where', 1)[1].split('\n## ', 1)[0]
    locales = {}
    for row in table.splitlines():
        cells = [c.strip() for c in row.strip().strip('|').split('|')]
        if len(cells) == 3 and cells[0] not in ('Language', '---'):
            code = re.sub(r'[*`]', '', cells[2]).split()[0]  # 'en-US (primary)'
            if re.fullmatch(r'[a-z]{2,3}(-[A-Z]{2})?', code):
                locales[cells[0]] = code
    return locales


def new_descriptions():
    """{play locale: full description} from docs/STORE_LISTING.md."""
    text = DOC.read_text(encoding='utf-8')
    locales = play_locales(text)
    out = {}
    for lang, store, name, value in fields(text):
        if store == 'Google Play' and name == 'Full description':
            language = lang.split(' - ')[0].strip()
            out[locales[language]] = value
    missing = set(locales.values()) - set(out)
    if missing:
        sys.exit(f'No Google Play full description in {DOC.name} for: {sorted(missing)}')
    return out


def lines(text):
    """Comparable lines: Play may hand text back with <br>s or CRLFs."""
    text = re.sub(r'<br\s*/?>', '\n', text or '', flags=re.I).replace('\r\n', '\n')
    return [re.sub(r'[ \t]+', ' ', line).strip() for line in text.split('\n')
            if line.strip()]


def compare(current, new):
    """'same', 'wear-line-only', or 'other' - and the unified diff."""
    old_lines, new_lines = lines(current), lines(new)
    diff = list(difflib.unified_diff(old_lines, new_lines, 'current', 'new', lineterm='', n=1))
    if old_lines == new_lines:
        return 'same', diff
    ops = [op for op in difflib.SequenceMatcher(a=old_lines, b=new_lines).get_opcodes()
           if op[0] != 'equal']
    if len(ops) == 1:
        tag, i1, i2, j1, j2 = ops[0]
        if tag == 'insert' and j2 - j1 == 1 and WEAR_MARKER in new_lines[j1]:
            return 'wear-line-only', diff
    return 'other', diff


def check_png(path):
    with open(path, 'rb') as f:
        head = f.read(24)
    if head[:8] != b'\x89PNG\r\n\x1a\n':
        sys.exit(f'{path} is not a PNG')
    size = struct.unpack('>II', head[16:24])
    if size != SIZE:
        sys.exit(f'{path} is {size[0]}x{size[1]}, expected {SIZE[0]}x{SIZE[1]}')


class Edit:
    """One Play edit: a draft of the listing that only goes live on commit."""

    def __init__(self, session):
        self.s = session
        self.id = self._call('POST', f'{API}/edits', json={})['id']

    def _call(self, method, url, **kwargs):
        r = self.s.request(method, url, timeout=120, **kwargs)
        if r.status_code >= 400:
            raise RuntimeError(f'{method} {url.replace(API, "")} -> {r.status_code}: {r.text}')
        return r.json() if r.content else {}

    def url(self, path=''):
        return f'{API}/edits/{self.id}{path}'

    def listings(self):
        return {l['language']: l for l in self._call('GET', self.url('/listings')).get('listings', [])}

    def patch_description(self, language, text):
        self._call('PATCH', self.url(f'/listings/{language}'), json={'fullDescription': text})

    def images(self, language):
        return self._call('GET', self.url(f'/listings/{language}/{IMAGE_TYPE}')).get('images', [])

    def delete_images(self, language):
        self._call('DELETE', self.url(f'/listings/{language}/{IMAGE_TYPE}'))

    def upload_image(self, language, path):
        return self._call(
            'POST', f'{UPLOAD}/edits/{self.id}/listings/{language}/{IMAGE_TYPE}',
            params={'uploadType': 'media'}, data=path.read_bytes(),
            headers={'Content-Type': 'image/png'})['image']

    def validate(self):
        # Needs the same flag as commit, or Play answers 400 "Changes cannot be
        # sent for review automatically".
        self._call('POST', self.url(':validate'), params={'changesNotSentForReview': 'true'})

    def commit(self):
        # changesNotSentForReview: Play has rejected a Wear OS build, so it
        # refuses to send changes for review from the API anyway, and the
        # owner sends them from Play Console once everything is in order.
        return self._call('POST', self.url(':commit'), params={'changesNotSentForReview': 'true'})

    def delete(self):
        self._call('DELETE', self.url())


def main():
    parser = argparse.ArgumentParser(description=__doc__.split('\n\n')[0])
    parser.add_argument('--screenshots', required=True, type=pathlib.Path,
                        help="StoreScreenshotTest's output directory")
    parser.add_argument('--commit', action='store_true',
                        help='make the changes and commit them (default: dry run)')
    args = parser.parse_args()

    shots = [args.screenshots / name for name in SCREENSHOTS]
    for shot in shots:
        if not shot.is_file():
            sys.exit(f'Missing screenshot {shot}: run StoreScreenshotTest first.')
        check_png(shot)

    descriptions = new_descriptions()
    for code, text in descriptions.items():
        if len(text) > FULL_DESCRIPTION_LIMIT:
            sys.exit(f'{code} full description is {len(text)} chars, over {FULL_DESCRIPTION_LIMIT}.')

    info = json.loads(os.environ['GOOGLE_PLAY_SERVICE_ACCOUNT_CREDENTIALS'])
    creds = service_account.Credentials.from_service_account_info(info, scopes=[SCOPE])
    edit = Edit(AuthorizedSession(creds))
    print(f'Opened edit {edit.id} ({"commit" if args.commit else "dry run"}).')
    committed = False
    try:
        listings = edit.listings()
        print(f'Play listing languages: {", ".join(sorted(listings))}')
        for code, line in EXTRA_WEAR_LINES.items():
            if code in listings and code not in descriptions:
                added = with_wear_line(listings[code].get('fullDescription', ''), line)
                if added is None:
                    print(f'{code}: no bullet to add the Wear OS line after, left alone.')
                elif len(added) <= FULL_DESCRIPTION_LIMIT:
                    descriptions[code] = added
        extra = sorted(set(listings) - set(descriptions))
        if extra:
            print(f'Not in docs/STORE_LISTING.md, left alone: {", ".join(extra)}')

        print('\n== Full description ==')
        to_write, skipped = {}, []
        for code, new in descriptions.items():
            if code not in listings:
                print(f'\n-- {code}: not on the Play listing, skipped.')
                continue
            verdict, diff = compare(listings[code].get('fullDescription', ''), new)
            print(f'\n-- {code}: {verdict} ({len(new)} chars)')
            print('\n'.join(diff) if diff else '   (no difference)')
            if verdict == 'wear-line-only':
                to_write[code] = new
            elif verdict == 'other':
                skipped.append(code)
                print(f'   !! {code} differs beyond the Wear OS line: left alone.')

        print(f'\n== {IMAGE_TYPE} ==')
        replace = []
        for code in sorted(listings):
            images = edit.images(code)
            print(f'-- {code}: {len(images)} image(s)')
            for image in images:
                print(f'   {image.get("id")}  sha256={image.get("sha256", "?")}  {image.get("url", "")}')
            if code == PRIMARY or images:
                replace.append(code)
        print(f'Wear OS screenshots to replace: {", ".join(replace)} '
              f'with {", ".join(SCREENSHOTS)}')

        print('\n== Summary ==')
        print(f'Descriptions to write: {", ".join(to_write) or "none"}')
        print(f'Descriptions left alone (differ beyond the Wear OS line): {", ".join(skipped) or "none"}')
        if skipped:
            print(f'::warning::Description left alone, it differs beyond the Wear OS line: '
                  f'{", ".join(skipped)}')

        if not args.commit:
            print('\nDry run: deleting the edit, nothing changed.')
            return

        for code, text in to_write.items():
            edit.patch_description(code, text)
            print(f'Wrote {code} full description.')
        for code in replace:
            edit.delete_images(code)
            for shot in shots:
                image = edit.upload_image(code, shot)
                print(f'Uploaded {shot.name} to {code}: {image.get("id")}')
            after = edit.images(code)
            if len(after) != len(shots):
                raise RuntimeError(f'{code} has {len(after)} Wear OS screenshots after upload, '
                                   f'expected {len(shots)}')
        edit.validate()
        result = edit.commit()
        committed = True
        print(f'Committed edit {result.get("id", edit.id)} with changesNotSentForReview=true. '
              'Nothing was sent for review.')
    finally:
        if not committed:
            try:
                edit.delete()
            except RuntimeError as e:
                print(f'(Could not delete edit {edit.id}: {e})')


if __name__ == '__main__':
    main()
