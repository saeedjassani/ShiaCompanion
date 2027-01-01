import 'package:flutter_test/flutter_test.dart';
import 'package:shia_companion/pages/news_page.dart';
import 'package:webfeed_revised/domain/rss_feed.dart';

void main() {
  test('every story has its date, whatever hour it was published', () {
    const times = {
      'Thu, 31 Dec 2026 20:40:00 GMT': '2026-12-31T20:40:00.000Z',
      'Fri, 1 Jan 2027 00:15:00 GMT': '2027-01-01T00:15:00.000Z',
      'Fri, 01 Jan 2027 03:05:00 +0330': '2026-12-31T23:35:00.000Z',
      'Fri, 01 Jan 2027 09:05:00 GMT': '2027-01-01T09:05:00.000Z',
    };
    final feed = RssFeed.parse(
      withIsoNewsDates(
        '<rss version="2.0"><channel><title>News</title>'
        '${times.keys.map((t) => '<item><title>a</title><pubDate>$t</pubDate></item>').join()}'
        '</channel></rss>',
      ),
    );
    expect([
      for (final item in feed.items!) item.pubDate?.toUtc().toIso8601String(),
    ], times.values);
  });
}
