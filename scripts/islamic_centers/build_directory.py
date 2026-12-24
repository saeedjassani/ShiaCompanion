#!/usr/bin/env python3
"""Builds the Islamic centers directory (docs/ISLAMIC_CENTERS.md).

    python3 -I scripts/islamic_centers/build_directory.py            # all steps
    python3 -I scripts/islamic_centers/build_directory.py --refresh  # refetch

1. Places tagged as Shia mosques on OpenStreetMap, worldwide, and places
   whose name suggests one in NAME_COUNTRIES (Overpass API), plus the
   centers in seeds.tsv, which OpenStreetMap lacks or has no website for.
2. Duplicates are merged and each center gets a stable id (ids.json).
3. Each website is read for a calendar the app can follow, and the
   calendar is fetched to see that it works.
4. Writes directory.json (what upload.js uploads) and REPORT.md (what a
   person reviews first). Nothing is uploaded from here.

Answers are kept under cache/ (gitignored); --refresh fetches them again.
decisions.tsv holds the reviewer's yes / no on single places. Standard
library only. Location data (c) OpenStreetMap contributors, ODbL.
"""

import argparse
import base64
import concurrent.futures
import datetime as dt
import hashlib
import html
import json
import math
import os
import re
import ssl
import sys
import threading
import time
import urllib.error
import urllib.parse
import urllib.request
import urllib.robotparser
from collections import Counter, defaultdict

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
CACHE = os.path.join(HERE, 'cache')
USER_AGENT = ('Mozilla/5.0 (compatible; islamic-centers-directory-script/1.0)')

OVERPASS = 'https://overpass-api.de/api/interpreter'
NAME_COUNTRIES = ['US', 'CA', 'GB', 'AU', 'TZ', 'KE', 'LB', 'IQ', 'PK', 'IN']
SHIA_QUERY = (
    '[out:json][timeout:180];nwr["denomination"~"^(shia|shiite|shi.a|jafari|'
    'jaafari|twelver|ithna.*|shia_.*)$"]["religion"="muslim"];out center tags;')
NAME_REGEX = (
    'imam ?-?(bar|bargah)|imambar|h[uo]ss?ai?ni?y|hussain|husayn|husain|'
    'hussein|jamaa?t|ksimc|ithna|jaa?fari|mahdi|ahl.?ul|ahl al|zahra|zainab|'
    'zaynab|khoei|fatim|islamic education cent|abbas|imam ali|'
    'حسین|حسين|امام ?بارگاہ')

# Countries where nearly every neighbourhood mosque is Shia. Only the ones
# with a working calendar are listed: thousands of others would push the
# directory past Firestore's 1 MB document limit, every phone downloads it,
# and the few with a website are mostly shrines and unrelated offices.
DENSE_COUNTRIES = {'IR', 'IQ', 'AZ', 'BH', 'LB'}

# Other traditions that OpenStreetMap also tags denomination=shia.
OTHER_TRADITION = re.compile(
    r'ismaili|jama?a?t[ -]?khana|aga khan|bohra|burhani|saifee|najmi masjid|'
    r'mohammedi|houstonjamaat|alevi|cem ?evi|cemevi|alawi+te|druze', re.I)
# Sunni bodies and mosque names that OpenStreetMap mistags as Shia.
MISTAGGED = re.compile(
    r"ditib|mevlana|igmg|mill[iî] ?g[oö]r[uü][sş]|bakwata|(ulu|merkez) cami|"
    r"ashab-?[iı] kehf|ahl[ -]?[eiu]*l?[ -]?hadi?th|ahlul qur|madani markaz|"
    r"shadhu?li|umar al|tablee?gh", re.I)
# Tagged Shia, but not places people go to for programs.
NOT_A_CENTER = re.compile(
    r'school|academy|college|cemetery|graveyard|clinic|polyclinic|'
    r'مدرسه|مدرسة|دبستان|دبیرستان|هنرستان|آموزشگاه|ثانوية|مقبرة|آرامستان|مزار',
    re.I)
# Names only a Shia center has. Any other name match stays unconfirmed, and
# so does a place that is tagged Shia with neither such a name nor a website.
SURE_NAME = re.compile(
    r"imam ?-?bar(a|g)|imambar|ithna|\bshi['’]?a\b|ksimc|ksij|hussaini?y|"
    r"husaini?y|khoei|ahl[- ]?(?:[aeiu]l?)?[- ]?(?:bayt|bait|beyt|beit)|jaa?fari|"
    r"imam ali|imam mahdi|امام ?بارگاہ|حسينية|حسینیه", re.I)
OTHER_DENOMINATION = re.compile(
    r'sunni|hanafi|barelvi|deobandi|salafi|ahmadi|ibadi|ismaili|alevi|wahh', re.I)

# Hosts many unrelated places share: no evidence two entries are one.
SHARED_HOSTS = {
    'facebook.com', 'instagram.com', 'blogfa.com', 'eitaa.com', 'wixsite.com',
    'linktr.ee', 'google.com', 'sites.google.com', 'the.ismaili', 'youtube.com',
    'mosques.muslimsinbritain.org', 'emamzadegan.ir', 'wordpress.com',
}

WINDOW_DAYS = 60
RECENT_DAYS = 120
MAX_DOC_BYTES = 900_000


# --- Fetching --------------------------------------------------------------

class Fetcher:
    """Cached GETs, at most two a second to any one host."""

    def __init__(self, refresh):
        self.refresh = refresh
        self.context = ssl.create_default_context()
        self.lock = threading.Lock()
        self.next_slot = defaultdict(float)
        self.robots = {}
        self.down = set()  # hosts that failed twice in this run

    def _wait(self, host):
        with self.lock:
            slot = max(time.monotonic(), self.next_slot[host])
            self.next_slot[host] = slot + 0.5
        time.sleep(max(0, slot - time.monotonic()))

    def get(self, url, limit=3_000_000):
        """(status, final url, text); status 0 when nothing answered."""
        key = hashlib.sha256(url.encode()).hexdigest()[:32]
        path = os.path.join(CACHE, 'web', key + '.json')
        if not self.refresh and os.path.exists(path):
            with open(path, encoding='utf-8') as f:
                return tuple(json.load(f))
        host = urllib.parse.urlsplit(url).netloc
        if host in self.down:
            return 0, url, 'down'
        result = self._fetch(url, limit)
        if result[0] == 0 or result[0] == 429 or result[0] >= 500:
            # Often a passing fault. Tried once more, and never cached: one
            # bad minute would otherwise hide a center's calendar for good.
            time.sleep(3)
            result = self._fetch(url, limit)
            if result[0] == 0 or result[0] == 429 or result[0] >= 500:
                if result[0] == 0:
                    self.down.add(host)
                return result
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, 'w', encoding='utf-8') as f:
            json.dump(result, f)
        return result

    def _fetch(self, url, limit):
        self._wait(urllib.parse.urlsplit(url).netloc)
        try:
            request = urllib.request.Request(
                url, headers={'User-Agent': USER_AGENT})
            with urllib.request.urlopen(
                    request, timeout=12, context=self.context) as r:
                return (r.status, r.geturl(),
                        r.read(limit).decode('utf-8', 'replace'))
        except urllib.error.HTTPError as e:
            return e.code, url, ''
        except Exception as e:  # DNS, TLS, timeouts, bad addresses
            return 0, url, type(e).__name__

    def allowed(self, url):
        parts = urllib.parse.urlsplit(url)
        origin = f'{parts.scheme}://{parts.netloc}'
        with self.lock:
            parser = self.robots.get(origin)
        if parser is None:
            status, _, text = self.get(origin + '/robots.txt', 200_000)
            parser = urllib.robotparser.RobotFileParser()
            parser.parse(text.splitlines() if status == 200 else [])
            with self.lock:
                self.robots[origin] = parser
        return parser.can_fetch(USER_AGENT, url)


def overpass(name, query, refresh):
    path = os.path.join(CACHE, 'osm', name + '.json')
    if refresh or not os.path.exists(path):
        body = urllib.parse.urlencode({'data': query}).encode()
        wait = 10
        for attempt in range(6):
            try:
                request = urllib.request.Request(
                    OVERPASS, body, {'User-Agent': USER_AGENT})
                with urllib.request.urlopen(request, timeout=200) as r:
                    data = json.load(r)
                if 'error' in data.get('remark', ''):
                    raise ValueError(data['remark'])
                break
            except Exception as e:
                if attempt == 5:
                    raise SystemExit(f'Overpass, {name}: {e}')
                print(f'  Overpass, {name}: {e}; trying again in {wait}s')
                time.sleep(wait)
                wait *= 2
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, 'w', encoding='utf-8') as f:
            json.dump(data, f)
        time.sleep(3)
    with open(path, encoding='utf-8') as f:
        return json.load(f)['elements']


# --- Places ----------------------------------------------------------------

def distance_km(a, b):
    la1, lo1, la2, lo2 = map(math.radians, (*a, *b))
    h = (math.sin((la2 - la1) / 2) ** 2 +
         math.cos(la1) * math.cos(la2) * math.sin((lo2 - lo1) / 2) ** 2)
    return 12742 * math.asin(math.sqrt(h))


class Cities:
    """The app's own city list, to place a center that has no address."""

    def __init__(self):
        self.countries, self.cells = {}, defaultdict(list)
        with open(os.path.join(ROOT, 'assets/cities.tsv'),
                  encoding='utf-8') as f:
            for line in f:
                p = line.rstrip('\n').split('\t')
                if p[0] == 'C':
                    self.countries[p[1]] = p[2]
                elif p[0] == 'P':
                    at = (float(p[5]), float(p[6]))
                    self.cells[int(at[0] // 5), int(at[1] // 5)].append(
                        (at, p[1], p[3]))

    def nearest(self, at):
        cell = int(at[0] // 5), int(at[1] // 5)
        near = [c for i in (-1, 0, 1) for j in (-1, 0, 1)
                for c in self.cells.get((cell[0] + i, cell[1] + j), ())]
        if not near:
            return None, '', float('inf')
        best = min(near, key=lambda c: distance_km(at, c[0]))
        return best[2], best[1], distance_km(at, best[0])


def clean_website(value):
    value = (value or '').split(';')[0].strip()
    if not value or '@' in value:
        return ''
    if '://' not in value:
        value = 'https://' + value
    return value if urllib.parse.urlsplit(value).netloc else ''


def website_host(url):
    host = urllib.parse.urlsplit(url).netloc.lower().split(':')[0]
    return host[4:] if host.startswith('www.') else host


def from_osm(element, cities, country=None):
    tags = element.get('tags', {})
    name = (tags.get('name:en') or tags.get('name') or '').strip()
    at = element.get('center') or element
    if not name or 'lat' not in at:
        return None
    here = (round(at['lat'], 5), round(at['lon'], 5))
    near_country, near_city, km = cities.nearest(here)
    code = country or tags.get('addr:country', '').upper()
    if code not in cities.countries:
        code = near_country or ''
    town = tags.get('addr:city') or (near_city if km <= 30 else '')
    street = ' '.join(filter(None, (tags.get('addr:housenumber'),
                                    tags.get('addr:street'))))
    region = tags.get('addr:state', '')
    address = ', '.join(filter(None, (
        street, tags.get('addr:city') if street else '',
        ' '.join(filter(None, (region, tags.get('addr:postcode'))))
        if street else '')))
    return {
        'keys': [f"osm:{element['type'][0]}{element['id']}"],
        'name': name, 'names': {name, tags.get('name', name)},
        'country': code, 'town': town, 'region': region,
        'at': here, 'address': address,
        'website': clean_website(tags.get('website') or
                                 tags.get('contact:website') or
                                 tags.get('url')),
        'calendar': '',
        'denomination': tags.get('denomination', ''),
        'kind': tags.get('amenity') or tags.get('building') or '',
    }


def classify(place):
    """confirmed, tagged (Shia by its tag alone), unconfirmed (by its name
    alone), other (another tradition) or drop."""
    text = ' '.join(place['names']) + ' ' + place['website']
    if OTHER_TRADITION.search(text):
        return 'other'
    denomination = place['denomination']
    if OTHER_DENOMINATION.search(denomination):
        return 'drop'
    if place['kind'] in ('school', 'grave_yard', 'college', 'university',
                         'kindergarten', 'clinic', 'hospital'):
        return 'drop'
    if NOT_A_CENTER.search(' '.join(place['names'])):
        return 'drop'
    if MISTAGGED.search(text):
        return 'drop'
    if (SURE_NAME.search(' '.join(place['names'])) or
            (denomination and place['website'])):
        return 'confirmed'
    return 'tagged' if denomination else 'unconfirmed'


def read_tsv(name):
    path = os.path.join(HERE, name)
    if not os.path.exists(path):
        return []
    with open(path, encoding='utf-8') as f:
        rows = [line.rstrip('\n').split('\t') for line in f
                if line.strip() and not line.startswith('#')]
    return [dict(zip(rows[0], row + [''] * len(rows[0]))) for row in rows[1:]]


def from_seed(row):
    at = ((float(row['lat']), float(row['lng'])) if row['lat'] else None)
    return {
        'keys': ['seed:' + name_key(f"{row['name']} {row['city']}")],
        'name': row['name'], 'names': {row['name']},
        'country': row['country'], 'town': row['city'],
        'region': row['region'], 'at': at, 'address': row['address'],
        'website': clean_website(row['website']),
        'calendar': row['calendar'], 'denomination': 'shia', 'kind': 'seed',
    }


def name_key(name):
    return re.sub(r'[\W_]+', ' ', name.lower()).strip()


def door(address):
    """House number and the first word of the street: "7925 serapis"."""
    found = re.match(r'(\d[\d-]*)\s+(?:(?:[NSEW]|North|South|East|West)\.?\s+)?'
                     r'(\w+)', address, re.I)
    return f'{found[1]} {found[2].lower()}' if found else ''


def same_place(a, b):
    if not a['at'] or not b['at']:
        return False
    km = distance_km(a['at'], b['at'])
    # One street address under two names ("SIIJLA Huseini Imambara", "Shia
    # Ithnaasheri Islamic Center"); 5 km allows for a rough geocode.
    if (km <= 5 and (a['kind'] == 'seed') != (b['kind'] == 'seed') and
            door(a['address']) and door(a['address']) == door(b['address'])):
        return True
    names_a = {name_key(n) for n in a['names']} - {''}
    names_b = {name_key(n) for n in b['names']} - {''}
    if km <= 0.3 and names_a & names_b:
        return True
    hosts = website_host(a['website']), website_host(b['website'])
    if hosts[0] and hosts[0] == hosts[1] and km <= 5 and not any(
            hosts[0] == h or hosts[0].endswith('.' + h) for h in SHARED_HOSTS):
        return True
    # One building mapped twice (as a point and an outline) under names that
    # mostly agree; the same goes for a seed geocoded to its street.
    limit = 0.3 if 'seed' in (a['kind'], b['kind']) else 0.06
    if km <= limit:
        words_a = set(' '.join(names_a).split())
        words_b = set(' '.join(names_b).split())
        return (len(words_a & words_b) >=
                0.5 * max(1, min(len(words_a), len(words_b))))
    return False


def merge(places):
    """Joins duplicates; a seed's fields win, then the fuller entry's."""
    places = sorted(places, key=lambda p: (
        p['kind'] != 'seed', not p['website'], not p['address'], p['keys']))
    cells, merged = defaultdict(list), []
    for place in places:
        found = None
        if place['at']:
            ci, cj = (math.floor(v / 0.1) for v in place['at'])
            for i in (-1, 0, 1):
                for j in (-1, 0, 1):
                    for other in cells[ci + i, cj + j]:
                        if found is None and same_place(other, place):
                            found = other
        if found is None:
            merged.append(place)
            if place['at']:
                cells[ci, cj].append(place)
            continue
        found['keys'] += [k for k in place['keys'] if k not in found['keys']]
        found['names'] |= place['names']
        for field in ('website', 'address', 'town', 'region', 'calendar',
                      'denomination'):
            found[field] = found[field] or place[field]
    return merged


def drop_borrowed_websites(places):
    """A place far from the seed whose website it names has the wrong tag:
    London's Khoei centre links New York's, and would show its calendar."""
    seeds = {website_host(p['website']): p for p in places
             if p['kind'] == 'seed' and p['website']}
    for place in places:
        seed = seeds.get(website_host(place['website']))
        if (seed and place is not seed and place['kind'] != 'seed' and
                place['at'] and seed['at'] and
                distance_km(place['at'], seed['at']) > 50):
            place['website'] = ''


def new_id(name, taken):
    """IslamicCenterService.newDirectoryId's rule."""
    base = re.sub(r'^-+|-+$', '', re.sub(r'[^a-z0-9]+', '-', name.lower()))
    base = (base or 'center')[:40]
    candidate, n = base, 2
    while candidate in taken:
        candidate = f'{base}-{n}'
        n += 1
    return candidate


def assign_ids(places, known):
    """Gives each place its earlier id, found by any of its keys."""
    taken = set(known.values())
    used = set()
    for place in places:
        keys = place['keys'] + (
            ['web:' + website_host(place['website'])] if place['website'] and
            website_host(place['website']) not in SHARED_HOSTS else [])
        earlier = next((known[k] for k in keys
                        if k in known and known[k] not in used), None)
        place['id'] = earlier or new_id(place['name'], taken | used)
        used.add(place['id'])
        for key in keys:
            known.setdefault(key, place['id'])
    return known


# --- Calendars -------------------------------------------------------------

ID_PATTERN = re.compile(r'^[^\s@/]+@[^\s@/]+\.[^\s@/]+$')


def google_feed(calendar_id):
    return ('https://calendar.google.com/calendar/ical/' +
            urllib.parse.quote(calendar_id, safe='') + '/public/basic.ics')


def decode_cid(value):
    if ID_PATTERN.match(value):
        return value
    padded = value.replace('-', '+').replace('_', '/')
    padded += '=' * (-len(padded) % 4)
    try:
        text = base64.b64decode(padded, validate=True).decode('utf-8').strip()
    except ValueError:
        return ''
    return text if ID_PATTERN.match(text) else ''


def find_calendars(page, base):
    """Calendar values in a page's HTML, as the app's calendarFeedUrl takes
    them: a Google calendar's ID, or an iCalendar address."""
    text = html.unescape(html.unescape(page)).replace('\\/', '/')
    found = []

    def add(value):
        # Google's own public holiday calendars, embedded beside a center's.
        if value and 'holiday@' not in value and value not in found:
            found.append(value)

    for query in re.findall(
            r'(?:calendar|www)\.google\.com/calendar/(?:u/\d+/|b/\d+/)?'
            r'(?:embed|r|render|u/\d+)?/?\?([^"\'<>\s]+)', text):
        params = urllib.parse.parse_qs(query)
        for src in params.get('src', []):
            add(src if ID_PATTERN.match(src) else decode_cid(src))
        for cid in params.get('cid', []):
            add(decode_cid(cid))
    for value in re.findall(r'google\.com/calendar/ical/([^/"\'<>\s]+)/public',
                            text):
        add(urllib.parse.unquote(value))
    for link in re.findall(
            r'(?:webcals?|https?)://[^"\'<>\s\\]+', text):
        try:
            parts = urllib.parse.urlsplit(link)
        except ValueError:  # a half-written link: "https://[site]"
            continue
        if 'google.com' in parts.netloc:
            continue
        if 'ai1ec_exporter' not in link and (
                parts.scheme.startswith('webcal') or
                parts.path.endswith('.ics')):
            add(re.sub(r'^webcals?:', 'https:', link))
        elif 'ai1ec_exporter' in link:
            # All-in-One Event Calendar: the whole feed, not one category.
            add(re.sub(r'^webcals?:', 'https:',
                       re.sub(r'&ai1ec_\w+_ids=[^&]*', '', link)))
    # WordPress's The Events Calendar serves the whole calendar as a feed.
    if 'tribe-events' in text or 'tribe_events' in text:
        origin = '{0.scheme}://{0.netloc}'.format(urllib.parse.urlsplit(base))
        add(origin + '/?post_type=tribe_events&ical=1&eventDisplay=list')
    # A single event's "add to calendar" file is not the center's calendar.
    return [v for v in found
            if not re.search(r'/event/[^?]+|outlook\.live\.com/owa', v)]


EVENT_LINK = re.compile(
    r'event|calendar|program|schedule|majlis|majalis|timetable|whats-on', re.I)


def event_links(page, base):
    """Same-site pages likely to hold a calendar, best guesses first."""
    host, out = website_host(base), []
    for href, label in re.findall(
            r'<a\b[^>]*?href=["\']([^"\'#]+)["\'][^>]*>(.*?)</a>', page,
            re.S | re.I):
        try:
            url = urllib.parse.urljoin(base, html.unescape(href).strip())
            urllib.parse.urlsplit(url)
        except ValueError:
            continue
        label = re.sub(r'<[^>]+>', ' ', label)
        path = urllib.parse.urlsplit(url).path
        if (url.startswith('http') and website_host(url) == host and
                not re.search(r'\.(pdf|jpe?g|png|ics)$', path, re.I) and
                (EVENT_LINK.search(path) or EVENT_LINK.search(label))):
            out.append(url)
    out = list(dict.fromkeys(out))
    out.sort(key=lambda u: (not re.search('calendar', u, re.I),
                            urllib.parse.urlsplit(u).path.count('/'), len(u)))
    return out[:3]


def read_feed(text, today):
    """(events in the next WINDOW_DAYS, whether it is still kept up).

    Repeating events count once, when their rule still runs: near enough to
    tell a live calendar from an abandoned one. The app expands them fully.
    """
    soon = today + dt.timedelta(days=WINDOW_DAYS)
    recent = today - dt.timedelta(days=RECENT_DAYS)
    upcoming, alive = 0, False
    text = re.sub(r'\r?\n[ \t]', '', text)
    for event in re.findall(r'BEGIN:VEVENT(.*?)END:VEVENT', text, re.S):
        start = re.search(r'^DTSTART[^:\r\n]*:(\d{8})', event, re.M)
        if not start or re.search(r'^STATUS:CANCELLED', event, re.M):
            continue
        try:
            day = dt.datetime.strptime(start[1], '%Y%m%d').date()
        except ValueError:
            continue
        last = day
        rule = re.search(r'^RRULE:(.*)$', event, re.M)
        if rule:
            parts = dict(p.split('=', 1) for p in rule[1].strip().split(';')
                         if '=' in p)
            days = {'DAILY': 1, 'WEEKLY': 7, 'MONTHLY': 31,
                    'YEARLY': 366}.get(parts.get('FREQ'), 1)
            days *= int(parts.get('INTERVAL', 1))
            if 'UNTIL' in parts:
                last = dt.datetime.strptime(parts['UNTIL'][:8],
                                            '%Y%m%d').date()
            elif 'COUNT' in parts:
                last = day + dt.timedelta(
                    days=min(days * int(parts['COUNT']), 36500))
            else:
                last = dt.date.max
            if parts.get('FREQ') == 'YEARLY' and day < recent:
                continue  # an anniversary says nothing about upkeep
        if day <= soon and last >= today:
            upcoming += 1
        if last >= recent:
            alive = True
    return upcoming, alive


def check_calendar(value, fetcher, today):
    """(status, upcoming): ok, stale, private or error."""
    url = google_feed(value) if ID_PATTERN.match(value) else value
    if url == value and not fetcher.allowed(url):
        return 'error', 0
    status, _, text = fetcher.get(url, 12_000_000)
    if not text.lstrip('\ufeff \r\n').startswith('BEGIN:VCALENDAR'):
        google = 'calendar.google.com' in url
        return ('private' if google and status in (403, 404) else 'error'), 0
    try:
        upcoming, alive = read_feed(text, today)
    except (ValueError, OverflowError):  # a rule or date that isn't one
        return 'error', 0
    return ('ok' if upcoming or alive else 'stale'), upcoming


def look_for_calendar(place, fetcher, today):
    """Sets calendar, calendar_status and upcoming on [place]."""
    candidates = [place['calendar']] if place['calendar'] else []
    site_up = None
    if not candidates and place['website']:
        site = place['website']
        if not fetcher.allowed(site):
            place.update(calendar_status='robots', upcoming=0)
            return
        status, final, page = fetcher.get(site)
        site_up = status == 200
        if site_up:
            pages = [(final, page)]
            links = event_links(page, final) or [
                urllib.parse.urljoin(final, p)
                for p in ('/events/', '/calendar/')]
            for link in links:
                if fetcher.allowed(link):
                    code, where, text = fetcher.get(link)
                    if code == 200:
                        pages.append((where, text))
            for where, text in pages:
                for value in find_calendars(text, where):
                    if value not in candidates:
                        candidates.append(value)
    results = []
    for value in candidates[:6]:
        status, upcoming = check_calendar(value, fetcher, today)
        results.append((status == 'ok', upcoming, status, value))
    place['calendar'] = ''
    place['upcoming'] = 0
    if results:
        good, upcoming, status, value = max(results, key=lambda r: r[:2])
        place['calendar_status'], place['upcoming'] = status, upcoming
        if good:
            place['calendar'] = value
        place['calendar_tried'] = value
    else:
        place['calendar_status'] = 'site down' if site_up is False else 'none'


def keep_unreachable(listed, previous):
    """A site or feed that did not answer today keeps the calendar it had:
    an outage during a rerun must not take a center's programs away."""
    before = {c['id']: c['calendar'] for c in previous if c['calendar']}
    for place in listed:
        if (not place['calendar'] and place['id'] in before and
                place['calendar_status'] in ('site down', 'error')):
            place['calendar'] = before[place['id']]
            place['calendar_status'] = 'kept'


# --- Output ----------------------------------------------------------------

def to_center(place, cities):
    """IslamicCenter.toJson's shape."""
    country = cities.countries.get(place['country'], '')
    where = place['region'] if place['country'] in ('US', 'CA') else country
    city = ', '.join(filter(None, (place['town'], where or country)))
    out = {'id': place['id'], 'name': place['name'],
           'calendar': place['calendar'], 'city': city}
    if place['at']:
        out['lat'], out['lng'] = place['at']
    out['address'] = place['address']
    out['website'] = place['website']
    return {k: v for k, v in out.items() if v != '' or k == 'calendar'}


def report(listed, tagged, unconfirmed, others, left_out, size, cities, today):
    name = lambda c: cities.countries.get(c, c or 'Unknown')
    cell = lambda s: str(s).replace('|', '/')
    osm = lambda p: next(
        (f"[map](https://www.openstreetmap.org/"
         f"{dict(n='node', w='way', r='relation')[k[4]]}/{k[5:]})"
         for k in p['keys'] if k.startswith('osm:')), '')
    status = Counter(p['calendar_status'] for p in listed)
    working = sorted((p for p in listed if p['calendar']),
                     key=lambda p: (name(p['country']), p['name']))
    lines = [
        '# Islamic centers directory: review', '',
        f'Built {today} by `build_directory.py`. Nothing here has been '
        'uploaded. To drop or accept a place, add its key to '
        '`decisions.tsv` and run the script again.', '',
        f'- **{len(listed)} centers to list**, {size / 1024:.0f} KB of the '
        "1 MB a Firestore document can hold",
        f'- **{len(working)} with a working calendar**, so people can '
        'follow them',
        f"- {sum(bool(p['website']) for p in listed)} with a website",
        f'- {len(tagged)} tagged Shia, with nothing else to say so, '
        'not listed',
        f'- {len(unconfirmed)} name matches to confirm, not listed',
        f'- {len(others)} of another tradition (Ismaili, Bohra, Alevi), '
        'not listed',
        f'- {sum(left_out.values())} mosques without a calendar left out in ' +
        ', '.join(f'{name(c)} ({n})' for c, n in left_out.most_common()),
        '', '## Working calendars', '',
        '| Center | City | Events, next 60 days | Calendar |',
        '| --- | --- | --- | --- |',
        *(f"| {cell(p['name'])} | {cell(to_center(p, cities)['city'])} | "
          f"{'not reached, kept' if p['calendar_status'] == 'kept' else p['upcoming']}"
          f" | `{cell(p['calendar'])}` |" for p in working),
        '', '## Calendars that did not work', '',
        'Private: the center has to make its Google calendar public. Stale: '
        f'nothing in the last {RECENT_DAYS} days or ahead.', '',
        '| Center | City | Problem | Calendar | Website |',
        '| --- | --- | --- | --- | --- |',
        *(f"| {cell(p['name'])} | {cell(to_center(p, cities)['city'])} | "
          f"{p['calendar_status']} | `{cell(p['calendar_tried'])}` | "
          f"{p['website']} |" for p in listed
          if p.get('calendar_tried') and not p['calendar']),
        '', '## By country', '',
        '| Country | Listed | With a website | With a calendar |',
        '| --- | --- | --- | --- |']
    by_country = defaultdict(list)
    for p in listed:
        by_country[p['country']].append(p)
    for code, group in sorted(by_country.items(), key=lambda g: -len(g[1])):
        lines.append(f"| {name(code)} | {len(group)} | "
                     f"{sum(bool(p['website']) for p in group)} | "
                     f"{sum(bool(p['calendar']) for p in group)} |")
    lines += ['', 'What the search for calendars found: ' + ', '.join(
        f'{s} {n}' for s, n in status.most_common()) + '.']
    for title, note, group in (
            ('Tagged Shia only', 'OpenStreetMap says Shia, but the name does '
             'not and there is no website. Some are mistakes. Listed only '
             'once `decisions.tsv` says yes.', tagged),
            ('To confirm', 'Tagged Muslim, with a name that may be Shia. '
             'Many are Sunni. Listed only once `decisions.tsv` says yes.',
             unconfirmed),
            ('Another tradition', 'Tagged Shia on OpenStreetMap, left out '
             'because the name says Ismaili, Bohra or Alevi.', others)):
        lines += ['', f'## {title}', '', note, '',
                  '| Name | City | Website | Key | |',
                  '| --- | --- | --- | --- | --- |']
        for p in sorted(group, key=lambda p: (name(p['country']), p['name'])):
            place = ', '.join(filter(None, (p['town'], name(p['country']))))
            lines.append(f"| {cell(p['name'])} | {cell(place)} | "
                         f"{p['website']} | `{p['keys'][0]}` | {osm(p)} |")
    return '\n'.join(lines) + '\n'


def write_json(name, value):
    with open(os.path.join(HERE, name), 'w', encoding='utf-8') as f:
        json.dump(value, f, ensure_ascii=False, indent=1, sort_keys=False)
        f.write('\n')


def main():
    parser = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    parser.add_argument('--refresh', action='store_true',
                        help='fetch everything again rather than use cache/')
    args = parser.parse_args()
    today = dt.date.today()
    cities = Cities()

    places = [from_osm(e, cities)
              for e in overpass('shia', SHIA_QUERY, args.refresh)]
    for code in NAME_COUNTRIES:
        query = (f'[out:json][timeout:180];area["ISO3166-1"="{code}"]'
                 '[admin_level=2]->.a;nwr["religion"="muslim"]["name"~"'
                 f'{NAME_REGEX}",i](area.a);out center tags;')
        places += [from_osm(e, cities, code)
                   for e in overpass('names_' + code, query, args.refresh)]
    by_key = {}
    for place in filter(None, places):  # the name queries repeat some
        by_key[place['keys'][0]] = place

    decisions = {row['key']: row['decision']
                 for row in read_tsv('decisions.tsv')}
    groups = defaultdict(list)
    for place in by_key.values():
        verdict = {'yes': 'confirmed', 'no': 'drop'}.get(
            decisions.get(place['keys'][0])) or classify(place)
        groups[verdict].append(place)
    confirmed = merge([from_seed(r) for r in read_tsv('seeds.tsv')] +
                      groups['confirmed'])
    drop_borrowed_websites(confirmed)
    seeds = [p for p in confirmed if p['kind'] == 'seed']
    unconfirmed, tagged = (
        [p for p in merge(groups[g])
         if not any(same_place(p, s) for s in seeds)]
        for g in ('unconfirmed', 'tagged'))

    fetcher = Fetcher(args.refresh)
    with concurrent.futures.ThreadPoolExecutor(32) as pool:
        list(pool.map(lambda p: look_for_calendar(p, fetcher, today),
                      confirmed))
    dense = lambda p: p['country'] in DENSE_COUNTRIES
    listed = [p for p in confirmed if p['calendar'] or not dense(p)]
    left_out = Counter(p['country'] for p in confirmed + tagged
                       if dense(p) and not p['calendar'])
    tagged = [p for p in tagged if not dense(p)]

    ids_path = os.path.join(HERE, 'ids.json')
    known = {}
    if os.path.exists(ids_path):
        with open(ids_path, encoding='utf-8') as f:
            known = json.load(f)
    assign_ids(listed, known)


    directory = os.path.join(HERE, 'directory.json')
    if os.path.exists(directory):
        with open(directory, encoding='utf-8') as f:
            keep_unreachable(listed, json.load(f))
    listed.sort(key=lambda p: p['id'])
    centers = [to_center(p, cities) for p in listed]
    size = len(json.dumps(centers, ensure_ascii=False,
                          separators=(',', ':')).encode())
    if size > MAX_DOC_BYTES:
        print(f'WARNING: {size} bytes will not fit in one document')
    write_json('directory.json', centers)
    write_json('ids.json', dict(sorted(known.items())))
    with open(os.path.join(HERE, 'REPORT.md'), 'w', encoding='utf-8') as f:
        f.write(report(listed, tagged, unconfirmed, groups['other'], left_out, size,
                       cities, today))
    print(f'{len(listed)} centers ({size // 1024} KB), '
          f"{sum(bool(p['calendar']) for p in listed)} with calendars, "
          f'{len(unconfirmed)} to confirm. See REPORT.md.')


if __name__ == '__main__':
    sys.exit(main())
