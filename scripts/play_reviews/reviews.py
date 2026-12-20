"""Reads Google Play reviews of Shia Companion and replies to them.

    python3 -I scripts/play_reviews/reviews.py list [--unanswered] [--json]
    python3 -I scripts/play_reviews/reviews.py reply <reviewId> "Reply text"

Credentials: the Play service account's JSON key, from
GOOGLE_PLAY_SERVICE_ACCOUNT_CREDENTIALS (its contents, as CI passes it) or
the file scripts/playServiceAccount.json (gitignored). In Play Console, under
Users and permissions, the account needs "Reply to reviews" for this app.

What the API gives:
- `list` returns only reviews created or edited in the last 7 days, and
  only those with text. Older ones are in Play Console's monthly review
  export (a Cloud Storage bucket), not here.
- A reply is public and the reviewer is notified. Play caps it at 350
  characters. Replying again replaces the earlier reply.
- Quota: about 200 reads an hour and 2,000 replies a day.

Needs google-auth and requests (pip install google-auth requests).
"""
import argparse
import datetime
import json
import os
import pathlib
import sys

from google.auth.transport.requests import AuthorizedSession
from google.oauth2 import service_account

ROOT = pathlib.Path(__file__).resolve().parents[2]
KEY_FILE = ROOT / 'scripts' / 'playServiceAccount.json'
ENV_VAR = 'GOOGLE_PLAY_SERVICE_ACCOUNT_CREDENTIALS'
PACKAGE = 'com.developer110.shiacompanion'
API = f'https://androidpublisher.googleapis.com/androidpublisher/v3/applications/{PACKAGE}/reviews'
SCOPE = 'https://www.googleapis.com/auth/androidpublisher'
MAX_REPLY = 350


def session():
    raw = os.environ.get(ENV_VAR)
    if raw:
        info = json.loads(raw)
    elif KEY_FILE.exists():
        info = json.loads(KEY_FILE.read_text())
    else:
        sys.exit(f'No credentials: set {ENV_VAR} or put the key at {KEY_FILE}')
    creds = service_account.Credentials.from_service_account_info(info, scopes=[SCOPE])
    return AuthorizedSession(creds)


def check(response):
    if not response.ok:
        sys.exit(f'{response.status_code} {response.reason}: {response.text}')
    return response.json() if response.text else {}


def fetch_all(s):
    reviews, token = [], None
    while True:
        params = {'maxResults': 100}
        if token:
            params['token'] = token
        data = check(s.get(API, params=params))
        reviews += data.get('reviews', [])
        token = data.get('tokenPagination', {}).get('nextPageToken')
        if not token:
            return reviews


def when(stamp):
    if not stamp:
        return ''
    t = datetime.datetime.fromtimestamp(int(stamp.get('seconds', 0)), datetime.timezone.utc)
    return t.strftime('%Y-%m-%d %H:%M UTC')


def summary(review):
    """One review as a flat dict: the user's latest comment and our reply."""
    user, dev = {}, None
    for c in review.get('comments', []):
        if 'userComment' in c:
            user = c['userComment']
        if 'developerComment' in c:
            dev = c['developerComment']
    return {
        'reviewId': review['reviewId'],
        'author': review.get('authorName', ''),
        'stars': user.get('starRating'),
        'language': user.get('reviewerLanguage', ''),
        'date': when(user.get('lastModified')),
        'appVersion': user.get('appVersionName', ''),
        'device': user.get('deviceMetadata', {}).get('productName') or user.get('device', ''),
        'android': user.get('androidOsVersion', ''),
        'text': user.get('text', '').strip(),
        'reply': dev.get('text', '').strip() if dev else None,
        'replyDate': when(dev.get('lastModified')) if dev else '',
    }


def cmd_list(args):
    rows = [summary(r) for r in fetch_all(session())]
    if args.unanswered:
        rows = [r for r in rows if r['reply'] is None]
    if args.json:
        json.dump(rows, sys.stdout, ensure_ascii=False, indent=2)
        print()
        return
    for r in rows:
        stars = '★' * (r['stars'] or 0) + '☆' * (5 - (r['stars'] or 0))
        meta = ', '.join(x for x in [r['language'], f"v{r['appVersion']}" if r['appVersion'] else '',
                                     r['device'], f"Android {r['android']}" if r['android'] else ''] if x)
        print(f"{stars}  {r['date']}  {r['author']}  ({meta})")
        print(f"  id: {r['reviewId']}")
        print('  ' + r['text'].replace('\n', '\n  '))
        if r['reply'] is not None:
            print(f"  ↳ reply ({r['replyDate']}): " + r['reply'].replace('\n', '\n    '))
        print()
    print(f'{len(rows)} review(s)' + (' without a reply' if args.unanswered else ''))


def cmd_reply(args):
    text = args.text.strip()
    if not text:
        sys.exit('Empty reply')
    if len(text) > MAX_REPLY:
        sys.exit(f'Reply is {len(text)} characters; Play allows {MAX_REPLY}')
    data = check(session().post(f'{API}/{args.review_id}:reply', json={'replyText': text}))
    result = data.get('result', {})
    print(f"Replied to {args.review_id} at {when(result.get('lastEdited'))}:")
    print(result.get('replyText', text))


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = p.add_subparsers(dest='command', required=True)
    lp = sub.add_parser('list', help="list the last 7 days' reviews")
    lp.add_argument('--unanswered', action='store_true', help='only reviews with no reply yet')
    lp.add_argument('--json', action='store_true', help='print JSON instead of text')
    lp.set_defaults(func=cmd_list)
    rp = sub.add_parser('reply', help='post (or replace) the reply to one review')
    rp.add_argument('review_id')
    rp.add_argument('text')
    rp.set_defaults(func=cmd_reply)
    args = p.parse_args()
    args.func(args)


if __name__ == '__main__':
    main()
