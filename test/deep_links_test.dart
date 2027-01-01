import 'package:flutter_test/flutter_test.dart';
import 'package:shia_companion/l10n/app_language.dart';
import 'package:shia_companion/utils/deep_links.dart';

void main() {
  test('parseDeepLinkUri supports hash-based zikr links', () {
    final target = parseDeepLinkUri(
      Uri.parse('https://shiacompanion.app/#/0/ziyarat-e-ashura'),
    );

    expect(target, isNotNull);
    expect(target?.type, 0);
    expect(target?.segments, ['ziyarat-e-ashura']);
  });

  test('parseDeepLinkUri ignores query strings inside hash routes', () {
    final target = parseDeepLinkUri(
      Uri.parse(
        'https://shiacompanion.app/#/zikr/ziyarat-e-ashura?from=share',
      ),
    );

    expect(target, isNotNull);
    expect(target?.type, 0);
    expect(target?.segments, ['ziyarat-e-ashura']);
  });

  test('parseDeepLinkUri supports clean zikr paths', () {
    final target = parseDeepLinkUri(
      Uri.parse('https://shiacompanion.app/zikr/ziyarat-e-ashura'),
    );

    expect(target, isNotNull);
    expect(target?.type, 0);
    expect(target?.segments, ['ziyarat-e-ashura']);
  });

  test('parseDeepLinkUri captures a home-widget src marker on a clean path',
      () {
    final target = parseDeepLinkUri(
      Uri.parse(
        'https://shiacompanion.app/zikr/ziyarat-e-ashura'
        '?src=home_widget_favorites',
      ),
    );

    expect(target?.segments, ['ziyarat-e-ashura']);
    expect(target?.source, 'home_widget_favorites');
  });

  test('parseDeepLinkUri captures a src marker from inside a hash route', () {
    final target = parseDeepLinkUri(
      Uri.parse(
        'https://shiacompanion.app/#/zikr/ziyarat-e-ashura'
        '?src=home_widget_recitation',
      ),
    );

    expect(target?.segments, ['ziyarat-e-ashura']);
    expect(target?.source, 'home_widget_recitation');
  });

  test('parseDeepLinkUri leaves source null for an ordinary shared link', () {
    final target = parseDeepLinkUri(
      Uri.parse('https://shiacompanion.app/zikr/ziyarat-e-ashura'),
    );

    expect(target?.source, isNull);
  });

  test('parseDeepLinkUri treats a blank src as no source at all', () {
    final target = parseDeepLinkUri(
      Uri.parse('https://shiacompanion.app/zikr/ziyarat-e-ashura?src='),
    );

    expect(target?.source, isNull);
  });

  test('parseDeepLinkUri decodes path segments exactly once', () {
    final target = parseDeepLinkUri(
      Uri.parse('https://shiacompanion.app/#/zikr/dua%25percent'),
    );

    expect(target, isNotNull);
    expect(target?.segments, ['dua%percent']);
  });

  test('buildZikrDeepLinkUrl prefers clean path URLs', () {
    final url = buildZikrDeepLinkUrl(
      uid: 'G1',
      slug: 'ziyarat-e-ashura',
    );

    expect(
      url,
      'https://shiacompanion.app/zikr/ziyarat-e-ashura',
    );
  });

  test('extractZikrLinkSegment supports internal link shapes', () {
    expect(extractZikrLinkSegment('G1'), 'G1');
    expect(
        extractZikrLinkSegment('/zikr/ziyarat-e-ashura'), 'ziyarat-e-ashura');
    expect(
      extractZikrLinkSegment(
        'https://shiacompanion.app/#/0/ziyarat-e-ashura',
      ),
      'ziyarat-e-ashura',
    );
    expect(
      extractZikrLinkSegment(
        'https://shiacompanion.app/0/ziyarat-e-ashura',
      ),
      'ziyarat-e-ashura',
    );
    expect(
      extractZikrLinkSegment(
        'https://shiacompanion.app/#/zikr/ziyarat-e-ashura?from=share',
      ),
      'ziyarat-e-ashura',
    );
    expect(
      extractZikrLinkSegment('https://example.com/zikr/dua%25percent'),
      'dua%percent',
    );
  });

  test('extractZikrLinkSegment ignores non-zikr routes and external pages', () {
    expect(extractZikrLinkSegment('/delete-account'), isNull);
    expect(extractZikrLinkSegment('https://example.com/articles/1'), isNull);
  });

  test('reserved non-zikr routes are recognized case-insensitively', () {
    expect(isReservedNonZikrRouteName('/CALLBACK'), isTrue);
    expect(isReservedNonZikrRouteName('/Delete-Account'), isTrue);
    expect(
      parseDeepLinkUri(Uri.parse('/Widget-Preview')),
      isNull,
    );
  });

  test('parseDeepLinkUri supports book-level library links', () {
    final target = parseDeepLinkUri(
      Uri.parse('https://shiacompanion.app/library/some-book'),
    );

    expect(target, isNotNull);
    expect(target?.type, libraryDeepLinkType);
    expect(target?.segments, ['some-book']);
  });

  test('parseDeepLinkUri supports chapter-level library links', () {
    final target = parseDeepLinkUri(
      Uri.parse(
        'https://shiacompanion.app/library/some-book/chapter-1',
      ),
    );

    expect(target, isNotNull);
    expect(target?.type, libraryDeepLinkType);
    expect(target?.segments, ['some-book', 'chapter-1']);
  });

  test('an /library/author/<slug> link names the author, not a book', () {
    final target = parseDeepLinkUri(
      Uri.parse('https://shiacompanion.app/library/author/murtadha-mutahhari'),
    );
    expect(target?.type, libraryDeepLinkType);
    expect(libraryAuthorSlugOf(target!), 'murtadha-mutahhari');
    expect(
      buildLibraryAuthorDeepLinkPath('murtadha-mutahhari'),
      '/library/author/murtadha-mutahhari',
    );
    // A book and a chapter link are not author links.
    expect(
      libraryAuthorSlugOf(parseDeepLinkUri(
        Uri.parse('https://shiacompanion.app/library/some-book/chapter-1'),
      )!),
      isNull,
    );
  });

  test('parseDeepLinkUri supports hash-based library links', () {
    final target = parseDeepLinkUri(
      Uri.parse('https://shiacompanion.app/#/library/some-book'),
    );

    expect(target, isNotNull);
    expect(target?.type, libraryDeepLinkType);
    expect(target?.segments, ['some-book']);
  });

  test('parseDeepLinkUri opens the Library itself at /library', () {
    final target =
        parseDeepLinkUri(Uri.parse('https://shiacompanion.app/library'));

    expect(target?.type, libraryDeepLinkType);
    expect(target?.segments, isEmpty);
    expect(parseLaunchRouteName('/library')?.type, libraryDeepLinkType);
  });

  test('parseDeepLinkUri rejects malformed library links', () {
    expect(
      parseDeepLinkUri(
        Uri.parse('https://shiacompanion.app/library/a/b/c'),
      ),
      isNull,
    );
  });

  test('buildLibraryDeepLinkPath builds book and chapter paths', () {
    expect(
      buildLibraryDeepLinkPath(bookSlug: 'some-book'),
      '/library/some-book',
    );
    expect(
      buildLibraryDeepLinkPath(
        bookSlug: 'some-book',
        chapterSlug: 'chapter-1',
      ),
      '/library/some-book/chapter-1',
    );
  });

  test('buildLibraryDeepLinkUrl builds an absolute share URL', () {
    expect(
      buildLibraryDeepLinkUrl(
        bookSlug: 'some-book',
        chapterSlug: 'chapter-1',
      ),
      'https://shiacompanion.app/library/some-book/chapter-1',
    );
  });

  test('parseDeepLinkUri opens the calendar from its widget link', () {
    final target = parseDeepLinkUri(Uri.parse(buildCalendarDeepLinkUrl()));

    expect(target?.type, calendarDeepLinkType);
    expect(target?.segments, isEmpty);
  });

  test('parseDeepLinkUri does not treat /calendar/<x> as the calendar', () {
    final target = parseDeepLinkUri(Uri.parse('/calendar/extra'));

    expect(target?.type, isNot(calendarDeepLinkType));
  });

  group('parseLaunchRouteName', () {
    // These are the names that must get a route of their own on web. Anything
    // returning null here falls through to onUnknownRoute, which mounts home,
    // removes itself, and rewrites the address bar to "/" on the way out —
    // the flicker a shared link used to show.
    test('claims zikr links so the launch URL survives start-up', () {
      final target = parseLaunchRouteName('/zikr/dua-e-ahad');

      expect(target, isNotNull);
      expect(target!.type, zikrDeepLinkType);
      expect(target.segments, ['dua-e-ahad']);
    });

    test('claims library books and chapters', () {
      final book = parseLaunchRouteName('/library/nahjul-balagha');
      expect(book, isNotNull);
      expect(book!.type, libraryDeepLinkType);
      expect(book.segments, ['nahjul-balagha']);

      final chapter = parseLaunchRouteName('/library/nahjul-balagha/sermon-1');
      expect(chapter, isNotNull);
      expect(chapter!.type, libraryDeepLinkType);
      expect(chapter.segments, ['nahjul-balagha', 'sermon-1']);
    });

    test('claims legacy root-level slugs', () {
      final target = parseLaunchRouteName('/ziyarat-e-ashura');

      expect(target, isNotNull);
      expect(target!.type, zikrDeepLinkType);
      expect(target.segments, ['ziyarat-e-ashura']);
    });

    test('leaves the home route alone', () {
      expect(parseLaunchRouteName('/'), isNull);
      expect(parseLaunchRouteName(''), isNull);
      expect(parseLaunchRouteName(null), isNull);
    });

    test('leaves reserved paths to their own routes', () {
      // These have dedicated handling in onGenerateRoute above the launch
      // check; claiming them here would shadow it.
      expect(parseLaunchRouteName('/delete-account'), isNull);
      expect(parseLaunchRouteName('/widget-preview'), isNull);
      expect(parseLaunchRouteName('/callback'), isNull);
    });

    test('claims quran links', () {
      final surah = parseLaunchRouteName('/quran/23');
      expect(surah, isNotNull);
      expect(surah!.type, quranDeepLinkType);
      expect(surah.segments, ['23']);

      final verse = parseLaunchRouteName('/quran/23/56');
      expect(verse!.type, quranDeepLinkType);
      expect(verse.segments, ['23', '56']);
    });
  });

  group('circle links', () {
    DeepLinkTarget? parse(String path) =>
        parseDeepLinkUri(Uri.parse('https://shiacompanion.app$path'));

    test('a Quran circle opens by its id', () {
      final url = buildCircleDeepLinkUrl('AbC123xyz');
      expect(url, 'https://shiacompanion.app/circle/AbC123xyz');
      for (final target in [
        parseDeepLinkUri(Uri.parse(url)),
        parseLaunchRouteName('/circle/AbC123xyz'),
      ]) {
        expect(target!.type, circleDeepLinkType);
        expect(target.segments, ['AbC123xyz']);
      }
    });

    test('a bare /circle names the list, and nothing longer is one', () {
      expect(parse('/circle')!.type, circleDeepLinkType);
      expect(parse('/circle')!.segments, isEmpty);
      expect(parse('/circle/a/b'), isNull);
    });
  });

  group('khatm links', () {
    DeepLinkTarget? parse(String path) =>
        parseDeepLinkUri(Uri.parse('https://shiacompanion.app$path'));

    test('a shared khatm opens by its id', () {
      final url = buildKhatmDeepLinkUrl('AbC123xyz');
      expect(url, 'https://shiacompanion.app/khatm/AbC123xyz');
      final target = parseDeepLinkUri(Uri.parse(url));
      expect(target!.type, khatmDeepLinkType);
      expect(target.segments, ['AbC123xyz']);
    });

    test('a bare /khatm names the list', () {
      final target = parse('/khatm');
      expect(target!.type, khatmDeepLinkType);
      expect(target.segments, isEmpty);
    });

    test('nothing longer is one, nor a zikr called khatm', () {
      expect(parse('/khatm/a/b'), isNull);
    });

    test('the browser can start on one', () {
      final target = parseLaunchRouteName('/khatm/AbC123xyz');
      expect(target!.type, khatmDeepLinkType);
      expect(target.segments, ['AbC123xyz']);
    });
  });

  group('quran links', () {
    DeepLinkTarget? parse(String path) =>
        parseDeepLinkUri(Uri.parse('https://shiacompanion.app$path'));

    test('a bare /quran names the Quran screen', () {
      final target = parse('/quran');

      expect(target, isNotNull);
      expect(target!.type, quranDeepLinkType);
      expect(target.segments, isEmpty);
    });

    test('opens a whole surah', () {
      final target = parse('/quran/23');

      expect(target!.type, quranDeepLinkType);
      expect(target.segments, ['23']);
    });

    test('opens a verse in either path form', () {
      for (final path in ['/quran/23/56', '/quran/23:56']) {
        final target = parse(path);
        expect(target, isNotNull, reason: 'failed on $path');
        expect(target!.type, quranDeepLinkType, reason: 'failed on $path');
        expect(target.segments, ['23', '56'], reason: 'failed on $path');
      }
    });

    test('normalises every single-segment separator to one shape', () {
      // "." and "-" both reach us in shared text; a reader should not have to
      // know which one the app prefers.
      for (final separator in [':', '.', '-']) {
        final target = parse('/quran/23${separator}56');
        expect(target?.segments, ['23', '56'],
            reason: 'failed on separator "$separator"');
      }
    });

    test('reads a juz', () {
      final target = parse('/quran/juz/5');

      expect(target!.type, quranDeepLinkType);
      expect(target.segments, [quranJuzSegment, '5']);
    });

    test('works through a hash route the same as a path', () {
      final target = parseDeepLinkUri(
        Uri.parse('https://shiacompanion.app/#/quran/23/56'),
      );

      expect(target!.type, quranDeepLinkType);
      expect(target.segments, ['23', '56']);
    });

    test('rejects shapes that are not verses', () {
      for (final path in [
        '/quran/al-baqarah',
        '/quran/23/56/78',
        '/quran/juz',
        '/quran/juz/five',
        '/quran/23:',
      ]) {
        expect(parse(path), isNull, reason: 'accepted $path');
      }
    });

    test('never falls through to the legacy bare-slug branch', () {
      // Without "quran" being reserved, a malformed Quran link would resolve
      // as a zikr slug and open the wrong thing rather than a not-found page.
      final target = parse('/quran/al-baqarah');
      expect(target, isNull);
    });

    test('builds the canonical path and url', () {
      expect(buildQuranDeepLinkPath(surah: 23, ayah: 56), '/quran/23/56');
      expect(buildQuranDeepLinkPath(surah: 23), '/quran/23');
      expect(buildQuranJuzDeepLinkPath(5), '/quran/juz/5');
      // The reader's uid for a juz, which has no slug, links to the juz.
      expect(buildZikrDeepLinkPath(uid: 'JUZ3'), '/quran/juz/3');
      expect(
        buildZikrDeepLinkUrl(uid: 'JUZ30'),
        'https://shiacompanion.app/quran/juz/30',
      );
      expect(buildZikrDeepLinkPath(uid: 'JUZ31'), '/0/JUZ31');
      expect(
        buildQuranDeepLinkUrl(surah: 23, ayah: 56),
        'https://shiacompanion.app/quran/23/56',
      );
    });
  });

  group('a zikr link with an ayah on it', () {
    DeepLinkTarget? parse(String path) =>
        parseDeepLinkUri(Uri.parse('https://shiacompanion.app$path'));

    test('takes the slash form someone would type', () {
      final target = parse('/zikr/3-aal-e-imraan/91');

      expect(target!.type, zikrDeepLinkType);
      expect(target.segments, ['3-aal-e-imraan', '91']);
      expect(zikrDeepLinkAyah(target), 91);
    });

    test('takes the colon form too', () {
      final target = parse('/zikr/3-aal-e-imraan:35');

      expect(target!.type, zikrDeepLinkType);
      expect(target.segments, ['3-aal-e-imraan', '35']);
      expect(zikrDeepLinkAyah(target), 35);
    });

    test('a slug with digits and hyphens survives either form', () {
      // The slug itself is full of the characters being split on, so this is
      // the case a naive split would get wrong.
      expect(parse('/zikr/3-aal-e-imraan')!.segments, ['3-aal-e-imraan']);
      expect(
          parse('/zikr/2-al-baqarah/255')!.segments, ['2-al-baqarah', '255']);
    });

    test('a plain slug still carries no ayah', () {
      final target = parse('/zikr/ziyarat-e-ashura');

      expect(target!.segments, ['ziyarat-e-ashura']);
      expect(zikrDeepLinkAyah(target), isNull);
    });

    test('rejects a trailing part that is not a number', () {
      expect(parse('/zikr/3-aal-e-imraan/notaverse'), isNull);
      expect(parse('/zikr/3-aal-e-imraan:notaverse'), isNull);
    });

    test('rejects an empty slug', () {
      expect(parse('/zikr/:35'), isNull);
    });

    test('the launch route claims it too', () {
      final target = parseLaunchRouteName('/zikr/3-aal-e-imraan/91');
      expect(target!.segments, ['3-aal-e-imraan', '91']);
    });
  });

  group('links that worked before still work', () {
    // Adding the Quran type reserved a new path prefix and added a branch to
    // the parser. These are the forms already in the wild.
    DeepLinkTarget? parse(String url) => parseDeepLinkUri(Uri.parse(url));

    test('clean zikr slugs', () {
      final target = parse('https://shia-companion.web.app/zikr/2-al-baqarah');
      expect(target!.type, zikrDeepLinkType);
      expect(target.segments, ['2-al-baqarah']);
    });

    test('numeric zikr uids', () {
      final target = parse('https://shia-companion.web.app/0/A6');
      expect(target!.type, zikrDeepLinkType);
      expect(target.segments, ['A6']);
    });

    test('legacy root-level slugs', () {
      final target = parse('https://shia-companion.web.app/2-al-baqarah');
      expect(target!.type, zikrDeepLinkType);
      expect(target.segments, ['2-al-baqarah']);
    });

    test('library books and chapters', () {
      final target =
          parse('https://shia-companion.web.app/library/some-book/chapter-1');
      expect(target!.type, libraryDeepLinkType);
      expect(target.segments, ['some-book', 'chapter-1']);
    });

    test('hash-routed links', () {
      final target =
          parse('https://shia-companion.web.app/#/zikr/ziyarat-e-ashura');
      expect(target!.type, zikrDeepLinkType);
      expect(target.segments, ['ziyarat-e-ashura']);
    });

    test('reserved paths are still not zikrs', () {
      expect(parse('https://shia-companion.web.app/delete-account'), isNull);
      expect(parse('https://shia-companion.web.app/callback'), isNull);
    });
  });

  group('link hosts', () {
    test('the custom domain, with or without www, opens in the app', () {
      expect(
        extractZikrLinkSegment('https://shiacompanion.app/zikr/dua-kumayl'),
        'dua-kumayl',
      );
      expect(
        extractZikrLinkSegment('https://www.shiacompanion.app/0/A6'),
        'A6',
      );
    });

    test('the old web.app domain still opens in the app', () {
      expect(
        extractZikrLinkSegment('https://shia-companion.web.app/0/A6'),
        'A6',
      );
    });

    test('other hosts only match the bare /zikr/<slug> shape', () {
      expect(extractZikrLinkSegment('https://example.com/0/A6'), isNull);
    });

    test('built links use the custom domain', () {
      expect(appWebOrigin, 'https://shiacompanion.app');
      expect(
        buildCalendarDeepLinkUrl(),
        startsWith('https://shiacompanion.app/'),
      );
    });
  });

  test('parseDeepLinkUri reads play links for a zikr', () {
    final target = parseDeepLinkUri(
      Uri.parse('https://shiacompanion.app/play/dua-kumayl?src=shortcut'),
    );

    expect(target?.type, playDeepLinkType);
    expect(target?.segments, ['dua-kumayl']);
    expect(target?.source, 'shortcut');
  });

  test('parseDeepLinkUri reads playlist links', () {
    final target = parseDeepLinkUri(
      Uri.parse('https://shiacompanion.app/playlist/default-thursday'),
    );

    expect(target?.type, playlistDeepLinkType);
    expect(target?.segments, ['default-thursday']);
  });

  test('parseDeepLinkUri rejects play and playlist links without one id', () {
    for (final link in [
      '/play',
      '/playlist',
      '/play/dua-kumayl/extra',
      '/playlist/a/b',
    ]) {
      expect(parseDeepLinkUri(Uri.parse(link)), isNull, reason: link);
    }
  });

  test('play and playlist links are not web launch routes', () {
    expect(parseLaunchRouteName('/play/dua-kumayl'), isNull);
    expect(parseLaunchRouteName('/playlist/default-thursday'), isNull);
  });

  test('play and playlist link builders round-trip through the parser', () {
    final play = buildPlayDeepLinkUrl(uid: 'E31', slug: 'dua-kumayl');
    expect(play, 'https://shiacompanion.app/play/dua-kumayl');
    expect(buildPlayDeepLinkPath(uid: 'E31'), '/play/E31');

    final playlist = buildPlaylistDeepLinkUrl('my list');
    expect(playlist, 'https://shiacompanion.app/playlist/my%20list');
    expect(parseDeepLinkUri(Uri.parse(playlist))?.segments, ['my list']);
  });

  group('a zikr link naming a tab', () {
    DeepLinkTarget? parse(String path) =>
        parseDeepLinkUri(Uri.parse('https://shiacompanion.app$path'));

    test('reads ?tab= as the reader numbers tabs, from 1', () {
      final target = parse('/zikr/etiquettes-of-bedtime?tab=3')!;

      expect(target.segments, ['etiquettes-of-bedtime']);
      expect(target.tab, 3);
      expect(zikrDeepLinkTab(target), 2);
    });

    test('works on every zikr link shape', () {
      expect(zikrDeepLinkTab(parse('/0/I24?tab=2')!), 1);
      expect(zikrDeepLinkTab(parse('/ziyarat-e-ashura?tab=2')!), 1);
      expect(zikrDeepLinkTab(parse('/#/zikr/dua-kumayl?tab=2&src=x')!), 1);
      expect(zikrDeepLinkTab(parse('/zikr/2-al-baqarah/255?tab=2')!), 1);
    });

    test('a malformed tab is ignored, not a broken link', () {
      for (final tab in ['0', '-1', 'two', '', '1234']) {
        final target = parse('/zikr/dua-kumayl?tab=$tab');
        expect(target, isNotNull, reason: tab);
        expect(zikrDeepLinkTab(target!), isNull, reason: tab);
      }
    });

    test('names no tab without one, and never off a zikr', () {
      expect(zikrDeepLinkTab(parse('/zikr/dua-kumayl')!), isNull);
      expect(parse('/quran/2?tab=2')!.tab, isNull);
    });

    test('the same zikr at another tab is another link', () {
      expect(parse('/zikr/dua-kumayl?tab=2')!.key,
          isNot(parse('/zikr/dua-kumayl')!.key));
    });

    test('built links name the tab only past the first', () {
      expect(buildZikrDeepLinkPath(uid: 'I24', slug: 'bedtime', tabIndex: 2),
          '/zikr/bedtime?tab=3');
      expect(buildZikrDeepLinkPath(uid: 'I24', slug: 'bedtime', tabIndex: 0),
          '/zikr/bedtime');
      expect(buildZikrDeepLinkPath(uid: 'I24', tabIndex: 1), '/0/I24?tab=2');
      expect(buildZikrDeepLinkUrl(uid: 'I24', slug: 'bedtime', tabIndex: 4),
          'https://shiacompanion.app/zikr/bedtime?tab=5');
    });

    test('a built link reads back to the same tab', () {
      final path =
          buildZikrDeepLinkPath(uid: 'I24', slug: 'bedtime', tabIndex: 3);
      expect(zikrDeepLinkTab(parse(path)!), 3);
    });

    test('links inside zikr text carry their tab', () {
      expect(zikrDeepLinkTab(extractZikrLinkTarget('/zikr/bedtime?tab=4')!), 3);
      expect(
          zikrDeepLinkTab(extractZikrLinkTarget(
              'https://shiacompanion.app/zikr/bedtime?tab=2')!),
          1);
      expect(extractZikrLinkSegment('/zikr/bedtime?tab=4'), 'bedtime');
      expect(extractZikrLinkTarget('https://example.com/articles/1'), isNull);
      expect(extractZikrLinkTarget('/quran/2/255'), isNull);
    });
  });

  group('a zikr page in another language', () {
    // scripts/generate_zikr_seo_pages.js writes /<lang>/zikr/<slug> for each
    // zikr translated into <lang>; search results lead there.
    test('opens the zikr and names the language', () {
      final target = parseLaunchRouteName('/ur/zikr/dua-kumayl');

      expect(target, isNotNull);
      expect(target!.type, zikrDeepLinkType);
      expect(target.segments, ['dua-kumayl']);
      expect(target.language, 'ur');
    });

    test('keeps the tab and ayah a link names', () {
      final tab = parseDeepLinkUri(
        Uri.parse('https://shiacompanion.app/fr/zikr/dua-kumayl?tab=2'),
      );
      expect(tab?.segments, ['dua-kumayl']);
      expect(tab?.tab, 2);
      expect(tab?.language, 'fr');

      final ayah = parseLaunchRouteName('/gu/zikr/3-aal-e-imraan/91');
      expect(ayah?.segments, ['3-aal-e-imraan', '91']);
      expect(ayah?.language, 'gu');
    });

    test('names no language on an English link', () {
      expect(parseLaunchRouteName('/zikr/dua-kumayl')?.language, isNull);
    });

    test('the language alone is no zikr', () {
      // Navigator splits /ur/zikr/<slug> into /ur and /ur/zikr on the way;
      // neither may open a zikr whose slug is "ur" or "zikr".
      expect(parseLaunchRouteName('/ur'), isNull);
      expect(parseLaunchRouteName('/ur/zikr'), isNull);
      expect(parseLaunchRouteName('/fa/quran/2'), isNull);
      expect(parseLaunchRouteName('/fa/zikr/a/1/2'), isNull);
    });

    test('a link inside zikr text keeps working', () {
      expect(
        extractZikrLinkTarget('https://shiacompanion.app/fa/zikr/dua-nudba')
            ?.segments,
        ['dua-nudba'],
      );
    });

    test('covers every zikr translation language with web pages', () {
      expect(zikrPageLanguages, {
        for (final language in appLanguages)
          // Roman Urdu has no web pages yet.
          if (language != englishLanguage && language.scriptCode == null)
            language.code,
      });
    });
  });
}
