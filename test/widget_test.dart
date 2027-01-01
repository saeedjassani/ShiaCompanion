import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shia_companion/constants.dart';
import 'package:shia_companion/navigation/home_menu.dart';
import 'package:shia_companion/services/home_shortcuts_store.dart';

void main() {
  test('home menu labels and icons come from the same definitions', () {
    final labels = homeMenuItems.map((item) => item.label).toList();
    final icons = homeMenuItems.map((item) => item.icon).toList();

    expect(labels.toSet(), hasLength(labels.length));
    expect(
      icons.toSet(),
      hasLength(icons.length),
      reason: 'Home menu icons must not be repeated; duplicate icons found.',
    );
    expect(zikr, equals(labels));
    expect(zikrIcons, equals(icons));
  });

  test('all home menu items build valid icons or custom glyphs', () {
    for (final item in homeMenuItems) {
      final iconWidget = item.buildIcon(size: 24, color: Colors.white);
      expect(iconWidget, isNotNull, reason: item.label);
    }
  });

  test('all home menu labels resolve to a concrete page', () {
    for (final item in homeMenuItems) {
      expect(getPage(item.label), isNot(isA<Container>()), reason: item.label);
    }

    expect(getHomeMenuItem('Munajaat')?.label, 'Munajaat');
    expect(getHomeMenuItem('Munajaats'), isNull);
    expect(getPage('Munajaat'), isNot(isA<Container>()));
  });

  test('every menu item keeps the analytics id its label used to derive', () {
    // Counters are keyed home_menu_<analyticsId>. These are the ids the old
    // label-derived getter produced; a relabelled item must keep its id, or
    // its history forks under a new key.
    expect(
      {for (final item in allHomeMenuItems) item.label: item.analyticsId},
      {
        'Favorites': 'favorites',
        "Today's Recitations": 'today_s_recitations',
        'Taqeebat e Namaz': 'taqeebat_e_namaz',
        'Namaz': 'namaz',
        'Learn Namaz': 'prayer_guide',
        'Duas': 'duas',
        'Ziyarats': 'ziyarats',
        'Surahs': 'surahs',
        'Aamaal': 'aamaal',
        'Calendar & Prayer Times': 'calendar_prayer_times',
        'Library': 'library',
        'Munajaat': 'munajaat',
        'Baaqeyaat As Saalehaat': 'baaqeyaat_as_saalehaat',
        'Playlists': 'playlists',
        'Qibla Finder': 'qibla_finder',
        'Tasbeeh Counter': 'tasbeeh_counter',
        'Qaza Tracker': 'qaza_tracker',
        // Android and iOS only.
        if (supportsPrayerCounterOnCurrentPlatform)
          'Rakaat Counter': 'rakaat_counter',
        'Prayer Times in Flight': 'prayer_times_in_flight',
        'News': 'news',
        // Relabelled from Play Azan; the id stays.
        'Azan': 'play_azan',
        // Relabelled from Preferences; the id stays.
        'Settings': 'preferences',
        'Quran': 'quran',
        'Ziyarat Guide': 'ziyarat_guide',
        'Center Programs': 'center_programs',
        'Usage': 'usage',
        'My Stats': 'my_stats',
        'Aamaal Tracker': 'aamaal_tracker',
        'Khatm Together': 'shared_khatm',
        'Quran Circle': 'quran_circle',
        'Mistake Reports': 'mistake_reports',
        'Content Requests': 'content_requests',
        'Manage Admins': 'manage_admins',
        'Centers Directory': 'centers_directory',
      },
    );
  });

  group('tabs', () {
    tearDown(() => isUserAdmin = false);

    test('All features leaves out what has a tab of its own', () {
      for (final admin in [false, true]) {
        isUserAdmin = admin;
        final features = allFeaturesMenuItems;
        expect(features, isNot(contains(favoritesMenuItem)));
        expect(features, isNot(contains(surahsMenuItem)));
        expect(features, isNot(contains(quranMenuItem)));
        expect(features, contains(settingsMenuItem));
        expect(features, contains(calendarMenuItem));
      }
    });

    test('Settings can be reached from Home but is not a shortcut', () {
      expect(shortcutCandidateMenuItems, isNot(contains(settingsMenuItem)));
      expect(homeShortcutMenuItems(['preferences']), isEmpty);
    });

    test('shortcuts resolve in order and skip what cannot be opened', () {
      final items = homeShortcutMenuItems([
        'qibla_finder',
        'not_a_feature',
        'duas',
        'usage',
      ]);
      expect(items.map((item) => item.analyticsId), ['qibla_finder', 'duas']);
    });

    test('every feature follows the picks, each once', () {
      final items = allShortcutMenuItems(['qibla_finder', 'not_a_feature']);
      expect(items.first.analyticsId, 'qibla_finder');
      expect(items.toSet(), shortcutCandidateMenuItems.toSet());
      expect(items, hasLength(shortcutCandidateMenuItems.length));
    });

    test('Today\'s Recitations is no shortcut: Home shows it as Today', () {
      expect(
        shortcutCandidateMenuItems,
        isNot(contains(todaysRecitationsMenuItem)),
      );
      expect(allFeaturesMenuItems, isNot(contains(todaysRecitationsMenuItem)));
      expect(
        homeShortcutMenuItems(['today_s_recitations', 'duas'])
            .map((item) => item.analyticsId),
        ['duas'],
      );
    });

    test('every wide default shortcut is a real feature', () {
      expect(
        homeShortcutMenuItems(HomeShortcutsStore.wideDefaultIds)
            .map((item) => item.analyticsId),
        HomeShortcutsStore.wideDefaultIds,
      );
    });

    test('every default shortcut is a real feature', () {
      expect(
        homeShortcutMenuItems(HomeShortcutsStore.defaultIds)
            .map((item) => item.analyticsId),
        HomeShortcutsStore.defaultIds,
      );
      expect(
        homeShortcutMenuItems(HomeShortcutsStore.defaultIds)
            .map((item) => item.shortLabel),
        [
          'Duas',
          'Ziyarats',
          'Taqibaat',
          'Namaz',
          'Calendar',
          'Tasbeeh',
          'Qibla',
        ],
      );
    });

    test('everyone sees the Ziyarat Guide once, after Ziyarats', () {
      for (final admin in [true, false]) {
        isUserAdmin = admin;
        final shown = visibleHomeMenuItems.map((item) => item.label).toList();
        expect(shown.indexOf('Ziyarat Guide'), shown.indexOf('Ziyarats') + 1);
        expect(shown.where((label) => label == 'Ziyarat Guide'), hasLength(1));
      }
    });

    test('only a super admin sees Manage Admins, after the admin tools', () {
      addTearDown(() => isUserSuperAdmin = false);
      isUserAdmin = true;
      expect(visibleHomeMenuItems, isNot(contains(manageAdminsMenuItem)));
      isUserSuperAdmin = true;
      expect(visibleHomeMenuItems.last, same(manageAdminsMenuItem));
      expect(homeShortcutMenuItems(['manage_admins']), [manageAdminsMenuItem]);
      isUserSuperAdmin = false;
      expect(homeShortcutMenuItems(['manage_admins']), isEmpty);
    });

    test('everyone gets the Quran screen in place of Surahs', () {
      for (final admin in [false, true]) {
        isUserAdmin = admin;
        expect(quranTabMenuItem, same(quranMenuItem));
        expect(visibleHomeMenuItems, contains(quranMenuItem));
        expect(visibleHomeMenuItems, isNot(contains(surahsMenuItem)));
      }
    });
  });

  test('prayer time object exposes the expected prayer names', () {
    expect(getPrayerTimeObject().getTimeNames(), [
      'Fajr',
      'Sunrise',
      'Zuhr',
      'Asr',
      'Sunset',
      'Maghrib',
      'Isha',
    ]);
  });
}
