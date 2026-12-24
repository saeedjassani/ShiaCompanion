"""python3 -I scripts/islamic_centers/tests/test_build_directory.py"""

import base64
import datetime as dt
import os
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
import build_directory as b  # noqa: E402

ID = 'c_abc123@group.calendar.google.com'


def place(name, at=(29.76, -95.37), **extra):
    return {'keys': ['osm:n' + name], 'name': name, 'names': {name},
            'country': 'US', 'town': '', 'region': '', 'at': at,
            'address': '', 'website': '', 'calendar': '',
            'denomination': '', 'kind': 'place_of_worship', **extra}


class FakeFetcher:
    def __init__(self, pages):
        self.pages = pages

    def allowed(self, url):
        return True

    def get(self, url, limit=0):
        return ((200, url, self.pages[url]) if url in self.pages
                else (404, url, ''))


class FindCalendars(unittest.TestCase):
    def found(self, page):
        return b.find_calendars(page, 'https://www.iec.org/events')

    def test_google_embed(self):
        self.assertEqual(self.found(
            '<iframe src="https://calendar.google.com/calendar/embed?'
            'height=600&amp;src=c_abc123%40group.calendar.google.com&amp;'
            'src=en.usa%23holiday%40group.v.calendar.google.com">'), [ID])

    def test_google_embed_with_base64_src(self):
        src = base64.b64encode(ID.encode()).decode().rstrip('=')
        self.assertEqual(self.found(
            f'"https://calendar.google.com/calendar/embed?src={src}"'), [ID])

    def test_google_share_links(self):
        cid = base64.b64encode(ID.encode()).decode().rstrip('=')
        for link in (f'https://calendar.google.com/calendar/u/0?cid={cid}',
                     f'https://calendar.google.com/calendar/u/0/r?cid={cid}',
                     'https://calendar.google.com/calendar/r?cid='
                     'c_abc123%40group.calendar.google.com'):
            self.assertEqual(self.found(f'<a href="{link}">'), [ID], link)

    def test_google_feed(self):
        self.assertEqual(self.found(
            'https://calendar.google.com/calendar/ical/c_abc123%40group.'
            'calendar.google.com/public/basic.ics'), [ID])

    def test_webcal_and_ics(self):
        self.assertEqual(self.found(
            '<a href="webcal://iec.org/feed">x</a>'
            '<a href="https://iec.org/programs.ics">y</a>'),
            ['https://iec.org/feed', 'https://iec.org/programs.ics'])

    def test_the_events_calendar(self):
        self.assertEqual(
            self.found('<link id="tribe-events-css" href="/x.css">'),
            ['https://www.iec.org/?post_type=tribe_events&ical=1'
             '&eventDisplay=list'])

    def test_all_in_one_calendar_loses_its_category(self):
        self.assertEqual(self.found(
            'webcal://iec.org/?controller=ai1ec_exporter_controller&#038;'
            'action=export_events&#038;ai1ec_cat_ids=38'),
            ['https://iec.org/?controller=ai1ec_exporter_controller&'
             'action=export_events'])

    def test_nothing(self):
        self.assertEqual(self.found(
            'https://[site] https://calendar.google.com/calendar/u/0/r '
            '<a href="https://iec.org/event/eid/x.ics">'), [])


class EventLinks(unittest.TestCase):
    def test_same_site_calendar_first(self):
        self.assertEqual(b.event_links(
            '<a href="/about">About</a><a href="/whats/new">Our Events</a>'
            '<a href="/calendar/">Dates</a><a href="/flyer-events.pdf">E</a>'
            '<a href="https://eventbrite.com/x">Events</a>'
            '<a href="https://[bad/events">Events</a>', 'https://iec.org/'),
            ['https://iec.org/calendar/', 'https://iec.org/whats/new'])


class ReadFeed(unittest.TestCase):
    today = dt.date(2026, 12, 24)

    def read(self, *events):
        return b.read_feed('BEGIN:VCALENDAR\r\n' + ''.join(
            f'BEGIN:VEVENT\r\n{e}\r\nEND:VEVENT\r\n' for e in events) +
            'END:VCALENDAR', self.today)

    def test_upcoming_past_and_far(self):
        self.assertEqual(self.read('DTSTART:20261225T010000Z',
                                   'DTSTART;VALUE=DATE:20270601'), (1, True))
        self.assertEqual(self.read('DTSTART:20261201T010000Z'), (0, True))
        self.assertEqual(self.read('DTSTART:20240101T010000Z'), (0, False))

    def test_repeating(self):
        old = 'DTSTART:20200102T010000Z\r\nRRULE:FREQ=WEEKLY'
        self.assertEqual(self.read(old), (1, True))
        self.assertEqual(self.read(old + ';UNTIL=20210101T000000Z'),
                         (0, False))
        self.assertEqual(self.read(old + ';COUNT=5'), (0, False))
        self.assertEqual(self.read(old.replace('WEEKLY', 'YEARLY')),
                         (0, False))

    def test_cancelled_and_timezone_rules_do_not_count(self):
        self.assertEqual(
            self.read('DTSTART:20261225T010000Z\r\nSTATUS:CANCELLED'),
            (0, False))
        self.assertEqual(b.read_feed(
            'BEGIN:VCALENDAR\r\nBEGIN:STANDARD\r\nDTSTART:20261101T020000\r\n'
            'END:STANDARD\r\nEND:VCALENDAR', self.today), (0, False))


class LookForCalendar(unittest.TestCase):
    today = dt.date(2026, 12, 24)

    def look(self, pages):
        p = place('x', website='https://iec.org')
        b.look_for_calendar(p, FakeFetcher(pages), self.today)
        return p['calendar_status'], p['calendar']

    def test_statuses(self):
        site = {'https://iec.org': f'<iframe src="https://calendar.google.com'
                f'/calendar/embed?src={ID}">'}
        feed = b.google_feed(ID)
        live = ('BEGIN:VCALENDAR\nBEGIN:VEVENT\nDTSTART:20261225T010000Z\n'
                'END:VEVENT\nEND:VCALENDAR')
        self.assertEqual(self.look({}), ('site down', ''))
        self.assertEqual(self.look({'https://iec.org': 'hello'}), ('none', ''))
        self.assertEqual(self.look(site), ('private', ''))
        self.assertEqual(self.look({**site, feed: live}), ('ok', ID))
        self.assertEqual(self.look(
            {**site, feed: live.replace('20261225', '20200101')}),
            ('stale', ''))
        self.assertEqual(self.look(
            {**site, feed: live + '\nBEGIN:VEVENT\nDTSTART:20261225\n'
             'RRULE:FREQ=DAILY;UNTIL=never\nEND:VEVENT'}), ('error', ''))


class KeepUnreachable(unittest.TestCase):
    def test_an_outage_keeps_the_calendar_and_a_dead_one_goes(self):
        def after(status):
            p = {**place('x'), 'id': 'x', 'calendar_status': status}
            b.keep_unreachable([p], [{'id': 'x', 'calendar': ID}])
            return p['calendar'], p['calendar_status']
        self.assertEqual(after('site down'), (ID, 'kept'))
        self.assertEqual(after('error'), (ID, 'kept'))
        self.assertEqual(after('stale'), ('', 'stale'))
        self.assertEqual(after('private'), ('', 'private'))


class Fetching(unittest.TestCase):
    def test_a_failure_is_retried_and_not_cached(self):
        answers = [(0, 'u', 'timeout'), (503, 'u', ''), (200, 'u', 'hi')]
        with tempfile.TemporaryDirectory() as cache:
            old, b.CACHE = b.CACHE, cache
            sleep, b.time.sleep = b.time.sleep, lambda _: None
            try:
                f = b.Fetcher(False)
                f._fetch = lambda url, limit: answers.pop(0)
                self.assertEqual(f.get('u')[0], 503)
                self.assertEqual(f.get('u')[0], 200)
                self.assertEqual(f.get('u'), (200, 'u', 'hi'))  # cached
            finally:
                b.CACHE, b.time.sleep = old, sleep


class Merging(unittest.TestCase):
    def test_same_name_within_300_m(self):
        near = place('Imam Ali Center', (29.7618, -95.37))
        far = place('Imam Ali Center', (29.79, -95.37))
        merged = b.merge([place('imam ali center'), near, far])
        self.assertEqual(len(merged), 2)

    def test_same_website(self):
        a = place('IEC', website='https://www.iec.org/')
        c = place('Islamic Education Center', (29.78, -95.37),
                  website='http://iec.org/about')
        self.assertEqual(len(b.merge([a, c])), 1)
        a['website'] = c['website'] = 'https://facebook.com/x'
        self.assertEqual(len(b.merge([a, c])), 2)

    def test_seed_wins_and_gains_the_osm_key(self):
        seed = place('Masjid-e-Ali', kind='seed', keys=['seed:x'],
                     website='https://m.org', address='47 Cedar Grove Ln')
        osm = place('Masjid e Ali', address='47 Cedar', website='')
        merged = b.merge([osm, seed])
        self.assertEqual(len(merged), 1)
        self.assertEqual(merged[0]['address'], '47 Cedar Grove Ln')
        self.assertEqual(len(merged[0]['keys']), 2)

    def test_one_address_under_two_names(self):
        seed = place('SIIJLA Huseini Imambara', kind='seed',
                     address='7925 Serapis Ave, Pico Rivera, CA')
        near = (29.79, -95.37)  # 3 km: a rough geocode
        same = place('Shia Ithnaasheri Islamic Center', at=near,
                     address='7925 S. Serapis Avenue, Pico Rivera')
        other = place('Al Noor Hall', at=near, address='792 Serapis Ave')
        self.assertEqual([p['name'] for p in b.merge([same, other, seed])],
                         ['SIIJLA Huseini Imambara', 'Al Noor Hall'])

    def test_two_seeds_at_one_address_stay_apart(self):
        address = '10 Main St, Houston'
        self.assertEqual(len(b.merge([
            place('Al Hasnain Center', kind='seed', address=address),
            place('Zahra Community', kind='seed', address=address)])), 2)

    def test_a_far_place_with_a_seeds_website_loses_it(self):
        seed = place('NY', (40.7, -73.8), kind='seed',
                     website='https://al-khoei.org')
        london = place('London', (51.5, -0.2),
                       website='https://www.al-khoei.org/')
        b.drop_borrowed_websites([seed, london])
        self.assertEqual(london['website'], '')
        self.assertTrue(seed['website'])


class Ids(unittest.TestCase):
    def test_the_apps_rule(self):
        self.assertEqual(b.new_id('Islamic Center of Houston!', []),
                         'islamic-center-of-houston')
        self.assertEqual(b.new_id('Dallas Center', ['dallas-center',
                                                    'dallas-center-2']),
                         'dallas-center-3')
        self.assertEqual(b.new_id('مرکز', []), 'center')

    def test_seeds_without_a_website_keep_their_own_ids(self):
        row = {'region': '', 'country': 'US', 'lat': '1', 'lng': '1',
               'address': '', 'website': '', 'calendar': ''}
        omaha, denver = (
            {**row, 'name': 'Al-Zahra Islamic Center', 'city': city}
            for city in ('Omaha', 'Denver'))
        known = b.assign_ids([b.from_seed(omaha), b.from_seed(denver)], {})
        again = [b.from_seed(denver), b.from_seed(omaha)]
        b.assign_ids(again, known)
        self.assertEqual([p['id'] for p in again],
                         ['al-zahra-islamic-center-2',
                          'al-zahra-islamic-center'])

    def test_kept_when_renamed(self):
        known = b.assign_ids([place('Old name', keys=['osm:n1'])], {})
        renamed = place('New name', keys=['osm:n9', 'osm:n1'])
        b.assign_ids([renamed, place('Old name', keys=['osm:n2'])], known)
        self.assertEqual(renamed['id'], 'old-name')
        self.assertEqual(known['osm:n2'], 'old-name-2')


class Classify(unittest.TestCase):
    def check(self, verdict, name, **extra):
        self.assertEqual(b.classify(place(name, **extra)), verdict, name)

    def test_verdicts(self):
        self.check('confirmed', 'Imambargah Zainabia')
        self.check('confirmed', 'Ahl-al-Bait-Kulturgemeinde')
        self.check('confirmed', 'Belal-Moschee', denomination='shia',
                   website='https://belal-moschee.de')
        self.check('tagged', 'Masjid Rahman', denomination='shia')
        self.check('unconfirmed', 'Fatima Masjid')
        self.check('other', 'Ismaili Jamatkhana', denomination='shia')
        self.check('drop', 'Hussaini Masjid', denomination='sunni')
        self.check('drop', 'Mevlana Camii', denomination='shia',
                   website='http://www.mevlana-ditib.de/')
        self.check('drop', "Masjid Ahlul Qur'aan Wa Sunnah")
        self.check('drop', 'Masjid Ahlul Quran Wal Hadeeth')


if __name__ == '__main__':
    unittest.main()
