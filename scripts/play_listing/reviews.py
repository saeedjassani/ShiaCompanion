"""Reads Google Play reviews and posts replies to them.

Run by .github/workflows/play-reviews.yml, which holds the Play credentials.
By hand:

    GOOGLE_PLAY_SERVICE_ACCOUNT_CREDENTIALS="$(cat key.json)" \\
      python3 -I scripts/play_listing/reviews.py fetch --out reviews.json

    GOOGLE_PLAY_SERVICE_ACCOUNT_CREDENTIALS="$(cat key.json)" \\
      python3 -I scripts/play_listing/reviews.py reply --replies replies.json [--commit]

fetch writes every review Play's API returns - those with written text,
created or edited in the last seven days (the API gives nothing older; Play
Console's monthly review exports do) - to a JSON list, newest first, and
prints them. Each review's text is in English (Play's translation) with the
reviewer's own words in `original` where they differ.

reply reads a JSON list of replies:

    [{"reviewId": "...", "text": "Thank you ...", "seen": 1765000000}]

`seen` (optional) is the review's `lastModified` when the reply was drafted:
if the reviewer has edited the review since, the reply is skipped, since it
may no longer fit. A review that already has a developer reply is skipped
unless the entry says "replace": true (Play keeps one reply per review; a
new one overwrites it). Without --commit it is a dry run: it checks every
reply and prints what it would post, and posts nothing.

Play's limit for a reply is 350 characters.

The service account needs the "Reply to reviews" permission for this app in
Play Console -> Users and permissions (reading reviews needs only access to
the app). Needs google-auth and requests (pip install google-auth requests).
"""
import argparse
import datetime
import json
import os
import sys

from google.auth.transport.requests import AuthorizedSession
from google.oauth2 import service_account

PACKAGE = 'com.developer110.shiacompanion'
API = f'https://androidpublisher.googleapis.com/androidpublisher/v3/applications/{PACKAGE}'
SCOPE = 'https://www.googleapis.com/auth/androidpublisher'
MAX_REPLY = 350
PERMISSION_HINT = ('The service account needs the "Reply to reviews" permission for this app '
                   'in Play Console -> Users and permissions.')


def session():
    raw = os.environ.get('GOOGLE_PLAY_SERVICE_ACCOUNT_CREDENTIALS', '')
    if not raw:
        sys.exit('GOOGLE_PLAY_SERVICE_ACCOUNT_CREDENTIALS is not set.')
    creds = service_account.Credentials.from_service_account_info(json.loads(raw), scopes=[SCOPE])
    return AuthorizedSession(creds)


def call(s, method, url, **kwargs):
    r = s.request(method, url, timeout=60, **kwargs)
    if r.status_code >= 400:
        hint = f'\n{PERMISSION_HINT}' if r.status_code in (401, 403) else ''
        raise SystemExit(f'{method} {url} -> {r.status_code}\n{r.text}{hint}')
    return r.json() if r.content else {}


def seconds(stamp):
    return int((stamp or {}).get('seconds', 0))


def iso(sec):
    if not sec:
        return None
    return datetime.datetime.fromtimestamp(sec, datetime.timezone.utc).strftime('%Y-%m-%d %H:%M UTC')


def flatten(review):
    """One review as the flat record fetch writes."""
    user, dev = {}, None
    for c in review.get('comments', []):
        if 'userComment' in c:
            user = c['userComment']
        if 'developerComment' in c:
            dev = c['developerComment']
    text = (user.get('text') or '').strip()
    original = (user.get('originalText') or '').strip()
    rec = {
        'reviewId': review['reviewId'],
        'author': review.get('authorName') or '',
        'stars': user.get('starRating'),
        'language': user.get('reviewerLanguage'),
        'text': text,
        'lastModified': seconds(user.get('lastModified')),
        'lastModifiedAt': iso(seconds(user.get('lastModified'))),
        'appVersion': user.get('appVersionName'),
        'appVersionCode': user.get('appVersionCode'),
        'androidSdk': user.get('androidOsVersion'),
        'thumbsUp': user.get('thumbsUpCount', 0),
        'reply': None,
    }
    if original and original != text:
        rec['original'] = original
    if dev:
        rec['reply'] = {'text': dev.get('text', ''),
                        'at': iso(seconds(dev.get('lastModified')))}
    return rec


def list_reviews(s):
    out, token = [], None
    while True:
        params = {'maxResults': 100, 'translationLanguage': 'en'}
        if token:
            params['token'] = token
        page = call(s, 'GET', f'{API}/reviews', params=params)
        out += [flatten(r) for r in page.get('reviews', [])]
        token = (page.get('tokenPagination') or {}).get('nextPageToken')
        if not token:
            break
    out.sort(key=lambda r: r['lastModified'], reverse=True)
    return out


def show(rec):
    stars = '*' * (rec['stars'] or 0)
    print(f"== {rec['reviewId']}")
    print(f"   {stars:<5} {rec['author']} | {rec['language']} | {rec['lastModifiedAt']} "
          f"| app {rec['appVersion']} | SDK {rec['androidSdk']}")
    print(f"   {rec['text']}")
    if rec.get('original'):
        print(f"   [original] {rec['original']}")
    if rec['reply']:
        print(f"   [replied {rec['reply']['at']}] {rec['reply']['text']}")
    print()


def fetch(args):
    reviews = list_reviews(session())
    with open(args.out, 'w', encoding='utf-8') as f:
        json.dump(reviews, f, ensure_ascii=False, indent=1)
    unanswered = sum(1 for r in reviews if not r['reply'])
    for r in reviews:
        show(r)
    print(f'== Summary ==\n{len(reviews)} reviews from the last seven days, '
          f'{unanswered} without a reply. Written to {args.out}.')


def load_replies(path):
    with open(path, encoding='utf-8') as f:
        raw = f.read().strip()
    items = json.loads(raw) if raw else []
    if not isinstance(items, list):
        sys.exit('Replies must be a JSON list of {"reviewId", "text"} objects.')
    problems = []
    for i, item in enumerate(items):
        if not isinstance(item, dict) or not item.get('reviewId') or not isinstance(item.get('text'), str):
            problems.append(f'entry {i}: needs "reviewId" and "text"')
            continue
        item['text'] = item['text'].strip()
        if not item['text']:
            problems.append(f"{item['reviewId']}: empty reply")
        elif len(item['text']) > MAX_REPLY:
            problems.append(f"{item['reviewId']}: {len(item['text'])} characters, Play allows {MAX_REPLY}")
    ids = [i.get('reviewId') for i in items if isinstance(i, dict)]
    problems += [f'{d}: listed twice' for d in sorted({d for d in ids if ids.count(d) > 1})]
    if problems:
        sys.exit('Fix the replies first, nothing was posted:\n  ' + '\n  '.join(problems))
    return items


def reply(args):
    items = load_replies(args.replies)
    s = session()
    posted, skipped = [], []
    for item in items:
        rid = item['reviewId']
        rec = flatten(call(s, 'GET', f'{API}/reviews/{rid}', params={'translationLanguage': 'en'}))
        show(rec)
        if item.get('seen') and int(item['seen']) != rec['lastModified']:
            skipped.append(f'{rid}: edited by the reviewer since the reply was drafted '
                           f'(now {rec["lastModifiedAt"]})')
            continue
        if rec['reply'] and not item.get('replace'):
            skipped.append(f'{rid}: already has a reply (add "replace": true to overwrite it)')
            continue
        print(f"   -> {'posting' if args.commit else 'would post'}: {item['text']}\n")
        if args.commit:
            call(s, 'POST', f'{API}/reviews/{rid}:reply', json={'replyText': item['text']})
        posted.append(rid)
    print('== Summary ==')
    verb = 'Posted' if args.commit else 'Dry run, would post'
    print(f'{verb} {len(posted)} of {len(items)} replies.')
    for line in skipped:
        print(f'Skipped {line}')


def main():
    p = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    sub = p.add_subparsers(dest='cmd', required=True)
    f = sub.add_parser('fetch', help='list the last seven days of reviews')
    f.add_argument('--out', default='reviews.json')
    r = sub.add_parser('reply', help='post replies from a JSON list')
    r.add_argument('--replies', required=True)
    r.add_argument('--commit', action='store_true', help='post them (default: dry run)')
    args = p.parse_args()
    fetch(args) if args.cmd == 'fetch' else reply(args)


if __name__ == '__main__':
    main()
