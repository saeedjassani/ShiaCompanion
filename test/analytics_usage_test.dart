import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:shia_companion/pages/admin/usage_dashboard_page.dart';
import 'package:shia_companion/services/app_shortcuts_service.dart';
import 'package:shia_companion/services/analytics_service.dart';

import 'ui/firebase_test_doubles.dart';

void main() {
  group('AnalyticsService.feature account_deleted', () {
    // The dashboard's "Delete Account Page" screen count only tracks the
    // page being opened — Google Play's public /delete-account link gets
    // visited by bots and the curious, not just people who actually delete.
    // A real deletion additionally logs this feature event, which lands
    // under "Features used" instead.
    setUpAll(() async {
      await setUpFirebaseForRenderTests();
    });

    test(
        'the key delete_account_page.dart tracks matches what '
        'database.rules.json accepts for the feature metric bucket', () {
      const key = 'account_deleted';
      expect(AnalyticsService.safeKey(key), key);
      expect(RegExp(r'^[A-Za-z0-9_~-]{1,60}$').hasMatch(key), isTrue);
    });

    test('completes without throwing once an account is actually deleted',
        () async {
      await expectLater(
        AnalyticsService.feature('account_deleted', label: 'Account deleted'),
        completes,
      );
    });
  });

  group('new feature_use keys match what database.rules.json accepts', () {
    final newKeys = [
      'account_signed_in',
      'library_shared',
      'zikr_keep_awake_toggled',
      'zikr_focus_mode_toggled',
      'zikr_share_as_image_toggled',
      'zikr_show_transliteration_toggled',
      'zikr_show_translation_toggled',
      // The combined key a home-widget tap actually lands under (see
      // AnalyticsService.zikrView) — the raw ZikrOpenSource ids never pass
      // through safeKey / the rules on their own.
      'zikr_source_${ZikrOpenSource.homeWidgetFavorites}',
      'zikr_source_${ZikrOpenSource.homeWidgetRecitation}',
      'favorite_removed',
      'favorite_reordered',
      'library_offline_saved',
      'library_offline_removed',
      'qibla_target_changed',
      'dark_mode_toggled',
      'theme_mode_changed',
      'home_shortcuts_changed',
      'city_chosen',
      'device_location_chosen',
      'city_times_viewed',
      'city_nudge_answered',
      'home_menu_all_features',
      'zikr_source_${ZikrOpenSource.homeContinue}',
      'feedback_email_opened',
      'first_run_setup',
      'notification_opened',
      'zikr_source_${ZikrOpenSource.appShortcut}',
      for (final shortcut in AppShortcut.values) 'app_shortcut_${shortcut.id}',
    ];

    for (final key in newKeys) {
      test(key, () {
        expect(AnalyticsService.safeKey(key), key);
        expect(RegExp(r'^[A-Za-z0-9_~-]{1,60}$').hasMatch(key), isTrue);
      });
    }
  });

  group('AnalyticsService.dayKey', () {
    tearDown(() => Intl.defaultLocale = null);

    test('is in ASCII digits whatever the app language', () async {
      // The rule the write has to pass, from the file that is deployed.
      final rules = File('database.rules.json').readAsStringSync();
      expect(json.decode(rules), isA<Map>());
      expect(rules, contains(r'$day.matches(/^[0-9]{4}-[0-9]{2}-[0-9]{2}$/)'));

      await initializeDateFormatting();
      for (final locale in [null, 'ar_EG', 'fa', 'ur', 'gu', 'fr']) {
        Intl.defaultLocale = locale;
        expect(
          AnalyticsService.dayKey(DateTime(2026, 3, 7, 23, 59)),
          '2026-03-07',
          reason: '$locale',
        );
      }
    });
  });

  test('local and preview web builds are not readers', () {
    for (final host in [
      'localhost',
      '127.0.0.1',
      'shia-companion--pr12-abc-1x2y3z.web.app',
      'shia-companion--staging-1x2y3z.web.app',
      'shia-companion-web.example.workers.dev',
    ]) {
      expect(AnalyticsService.isDeveloperHost(host), isTrue, reason: host);
    }
    for (final host in ['shiacompanion.app', 'shia-companion.web.app', '']) {
      expect(AnalyticsService.isDeveloperHost(host), isFalse, reason: host);
    }
  });

  group('AnalyticsService.safeKey', () {
    test('leaves a zikr uid untouched, case and tilde included', () {
      expect(AnalyticsService.safeKey('L4~2'), 'L4~2');
      expect(AnalyticsService.safeKey('G1'), 'G1');
    });

    test('replaces characters the database rejects in a key', () {
      expect(
        AnalyticsService.safeKey('https://youtube.com/watch?v=abc'),
        'https-youtube-com-watch-v-abc',
      );
      expect(AnalyticsService.safeKey('Rakaat Counter Page'),
          'Rakaat-Counter-Page');
    });

    test('collapses runs of separators and trims the edges', () {
      expect(AnalyticsService.safeKey('  a...b  '), 'a-b');
      expect(AnalyticsService.safeKey('///lead///'), 'lead');
    });

    test('caps the length so a key cannot grow without bound', () {
      final key = AnalyticsService.safeKey('a' * 200);
      expect(key, isNotNull);
      expect(key!.length, 60);
    });

    test('returns null when nothing usable survives', () {
      expect(AnalyticsService.safeKey('...'), isNull);
      expect(AnalyticsService.safeKey('   '), isNull);
    });
  });

  group('parseUsageTotals', () {
    test('reads counts stored as int, as they arrive on Android/iOS', () {
      final counts = parseUsageTotals({
        'screen': {'Home-Page': 12},
      });
      expect(counts['screen']?['Home-Page'], 12);
    });

    test('reads counts stored as double, as they arrive on web', () {
      // JS has no integer type, so the web plugin's JS-interop conversion
      // hands every RTDB number back as a double. A dashboard that only
      // recognised `int` would silently drop every row here.
      final counts = parseUsageTotals({
        'screen': {'Home-Page': 12.0},
      });
      expect(counts['screen']?['Home-Page'], 12);
    });

    test('ignores a value that is neither, without throwing', () {
      final counts = parseUsageTotals({
        'screen': {'Home-Page': 'not a count'},
      });
      expect(counts['screen']?['Home-Page'], isNull);
    });

    test('returns an empty map for a null or malformed snapshot', () {
      expect(parseUsageTotals(null), isEmpty);
      expect(parseUsageTotals('not a map'), isEmpty);
    });
  });

  group('zikr sources and automatic events', () {
    test('parseUsageTotals takes zikr_source_* out of the feature metric', () {
      // One per zikr open, so left among the features each open counted
      // twice - and three times with the Home tap that led to it.
      final counts = parseUsageTotals({
        'feature': {
          'zikr_source_favorites': 5,
          'zikr_source_list': 7,
          'home_menu_favorites': 5,
        },
      });
      expect(counts['feature'], {'home_menu_favorites': 5});
      expect(counts[zikrSourceMetric],
          {'zikr_source_favorites': 5, 'zikr_source_list': 7});
    });

    test('drops what the app does on its own', () {
      final counts = parseUsageTotals({
        'feature': {
          'first_run_setup': 3,
          'rating_positive_action': 9,
          'quran_legacy_bookmark_retired': 1,
          'recitation_tracker_updated': 40,
          'search': 2,
        },
      });
      expect(counts['feature'], {'search': 2});
    });

    test('parseUsageDays keeps zikr sources out of the trends', () {
      final result = parseUsageDays({
        '2026-10-19': {
          'zikr': {'G1': 2},
          'feature': {'zikr_source_list': 2, 'search': 1},
        },
      }, [
        '2026-10-19'
      ]);
      expect(result.trend['2026-10-19'], 3);
      expect(result.metricTrend['feature']?['2026-10-19'], 1);
      expect(result.metricTrend.containsKey(zikrSourceMetric), isFalse);
      expect(result.counts[zikrSourceMetric], {'zikr_source_list': 2});
    });

    test('previousTotalsFrom no longer counts a zikr open as a feature use',
        () {
      final totals = previousTotalsFrom(parseUsageTotals({
        'zikr': {'G1': 4},
        'feature': {'zikr_source_list': 4, 'search': 1},
      }));
      expect(totals.zikrOpens, 4);
      expect(totals.featureUses, 1);
    });
  });

  group('parseUsageDays', () {
    test('sums double counts into both the metric bucket and the trend', () {
      final result = parseUsageDays({
        '2026-08-23': {
          'screen': {'Home-Page': 3.0},
        },
        '2026-08-24': {
          'screen': {'Home-Page': 5.0},
        },
      }, [
        '2026-08-23',
        '2026-08-24'
      ]);

      expect(result.counts['screen']?['Home-Page'], 8);
      expect(result.trend['2026-08-23'], 3);
      expect(result.trend['2026-08-24'], 5);
    });

    test('drops a day outside the requested range', () {
      final result = parseUsageDays({
        '2026-01-01': {
          'screen': {'Home-Page': 99.0},
        },
      }, [
        '2026-08-23'
      ]);

      expect(result.counts, isEmpty);
      expect(result.trend['2026-08-23'], 0);
    });

    test('also tracks each metric\'s own day-by-day trend', () {
      final result = parseUsageDays({
        '2026-08-23': {
          'screen': {'Home-Page': 3},
          'zikr': {'G1': 2},
        },
        '2026-08-24': {
          'screen': {'Home-Page': 5},
        },
      }, [
        '2026-08-23',
        '2026-08-24',
      ]);

      expect(result.metricTrend['screen'], {'2026-08-23': 3, '2026-08-24': 5});
      // zikr had no events on the 24th, so that day is still present as zero
      // rather than missing — every series shares the same day axis.
      expect(result.metricTrend['zikr'], {'2026-08-23': 2, '2026-08-24': 0});
      // A metric that never appears in the range gets no entry at all.
      expect(result.metricTrend.containsKey('feature'), isFalse);
    });
  });

  group('splitZikrCompletions', () {
    test('folds a completion count into the zikr it belongs to', () {
      final rows = splitZikrCompletions(const [
        UsageRow(key: 'G1', label: 'Dua Kumayl', count: 40),
        UsageRow(key: 'G1~done', label: 'Dua Kumayl (completed)', count: 12),
      ]);

      expect(rows.length, 1);
      expect(rows.single.key, 'G1');
      expect(rows.single.count, 40);
      expect(rows.single.label, 'Dua Kumayl');
      expect(rows.single.note, '12 finished · 30%');
    });

    test('leaves a zikr nobody finished with a plain label', () {
      final rows = splitZikrCompletions(const [
        UsageRow(key: 'G2', label: 'Ziyarat Ashura', count: 9),
      ]);

      expect(rows.single.label, 'Ziyarat Ashura');
      expect(rows.single.note, isNull);
    });

    test('never lets a completion row compete for a place in the ranking', () {
      final rows = splitZikrCompletions(const [
        UsageRow(key: 'G1~done', label: 'Dua Kumayl (completed)', count: 99),
        UsageRow(key: 'G2', label: 'Ziyarat Ashura', count: 5),
      ]);

      expect(rows.map((row) => row.key), ['G2']);
    });

    test('drops recitation plays so the ranking is opens only', () {
      final rows = splitZikrCompletions(const [
        UsageRow(key: 'G1~playlist', label: 'Dua Kumayl', count: 50),
        UsageRow(key: 'G3~audio', label: 'Dua Tawassul', count: 40),
        UsageRow(key: 'G2', label: 'Ziyarat Ashura', count: 5),
      ]);

      expect(rows.map((row) => row.key), ['G2']);
    });
  });

  group('zikrPlayRows', () {
    test('keeps only playlist plays, keyed by bare uid, in rank order', () {
      final rows = zikrPlayRows(const [
        UsageRow(key: 'G1~playlist', label: 'Dua Kumayl', count: 50),
        UsageRow(key: 'G2', label: 'Ziyarat Ashura', count: 20),
        UsageRow(key: 'G2~done', label: 'Ziyarat Ashura (completed)', count: 9),
        UsageRow(key: 'G2~playlist', label: 'Ziyarat Ashura', count: 3),
      ]);

      expect(rows.map((row) => row.key), ['G1', 'G2']);
      expect(rows.map((row) => row.count), [50, 3]);
      expect(rows.map((row) => row.note), [null, null]);
    });

    test('adds plays on the zikr page to its playlist plays', () {
      final rows = zikrPlayRows(const [
        UsageRow(key: 'G2~playlist', label: 'Ziyarat Ashura', count: 30),
        UsageRow(key: 'G1~audio', label: 'Dua Kumayl', count: 25),
        UsageRow(key: 'G1~playlist', label: 'Dua Kumayl', count: 10),
        UsageRow(key: 'G1', label: 'Dua Kumayl', count: 90),
      ]);

      expect(rows.map((row) => row.key), ['G1', 'G2']);
      expect(rows.map((row) => row.count), [35, 30]);
      expect(rows.first.note, '10 in playlists · 25 on its page');
      expect(rows.last.note, isNull);
    });

    test('previous counts are keyed the same way and exclude opens', () {
      expect(
        zikrPlayPreviousByKey(const {
          'zikr': {'G1': 4, 'G1~playlist': 7, 'G1~audio': 5, 'G1~done': 2},
        }),
        {'G1': 12},
      );
      expect(
        zikrPreviousByKey(const {
          'zikr': {'G1': 4, 'G1~playlist': 7, 'G1~audio': 5, 'G1~done': 2},
        }),
        {'G1': 4},
      );
    });
  });

  group('zikrPreviousByKey', () {
    test('drops completion counters and keeps only opens', () {
      final byKey = zikrPreviousByKey({
        'zikr': {'G1': 10, 'G1~done': 3, 'G2': 5},
      });

      expect(byKey, {'G1': 10, 'G2': 5});
    });

    test('returns an empty map when there is no previous zikr data', () {
      expect(zikrPreviousByKey(null), isEmpty);
      expect(zikrPreviousByKey(const {}), isEmpty);
      expect(
          zikrPreviousByKey(const {
            'screen': {'Home-Page': 4}
          }),
          isEmpty);
    });
  });

  group('groupPreviousTotals', () {
    test('sums the previous period\'s counts by feature group', () {
      final totals = groupPreviousTotals({
        'home_menu_qibla': 20,
        'home_menu_tasbeeh': 5,
        'search': 8,
      });

      // home_menu_* and search share findingContent — see featureGroupFor.
      expect(totals[FeatureGroup.findingContent], 33);
      expect(totals.containsKey(FeatureGroup.prayerAndWorship), isFalse);
    });

    test('returns an empty map when there is no previous period', () {
      expect(groupPreviousTotals(null), isEmpty);
    });
  });

  group('featureGroupFor', () {
    test('groups every feature_use key the app currently records', () {
      const expected = {
        // Reading the content — the fixed keys.
        'zikr_counter_shown': FeatureGroup.readingContent,
        'zikr_audio_opened': FeatureGroup.readingContent,
        'zikr_audio_play': FeatureGroup.readingContent,
        'zikr_audio_download': FeatureGroup.readingContent,
        'zikr_playlist_play': FeatureGroup.readingContent,
        'zikr_playlist_track_play': FeatureGroup.readingContent,
        'zikr_bookmark_saved': FeatureGroup.readingContent,
        'zikr_bookmark_removed': FeatureGroup.readingContent,
        'zikr_bookmark_moved': FeatureGroup.readingContent,
        'zikr_shared': FeatureGroup.readingContent,
        'zikr_keep_awake_toggled': FeatureGroup.readingContent,
        'zikr_focus_mode_toggled': FeatureGroup.readingContent,
        'zikr_share_as_image_toggled': FeatureGroup.readingContent,
        'zikr_show_transliteration_toggled': FeatureGroup.readingContent,
        'zikr_show_translation_toggled': FeatureGroup.readingContent,
        'arabic_font_size_changed': FeatureGroup.readingContent,
        'english_font_size_changed': FeatureGroup.readingContent,
        'arabic_font_changed': FeatureGroup.readingContent,
        'library_shared': FeatureGroup.readingContent,
        'library_offline_saved': FeatureGroup.readingContent,
        'library_offline_removed': FeatureGroup.readingContent,
        'zikr_show_arabic_as_paragraph_toggled': FeatureGroup.readingContent,
        // Zikr reminders and the Quran recitation tracker — ongoing
        // engagement with content someone is already reading.
        'zikr_reminder_added': FeatureGroup.readingContent,
        'zikr_reminder_edited': FeatureGroup.readingContent,
        'zikr_reminder_deleted': FeatureGroup.readingContent,
        'zikr_reminder_entry_point_opened': FeatureGroup.readingContent,
        'quran_verse_saved': FeatureGroup.readingContent,
        'quran_verse_unsaved': FeatureGroup.readingContent,
        'quran_note_added': FeatureGroup.readingContent,
        'quran_note_edited': FeatureGroup.readingContent,
        'quran_note_deleted': FeatureGroup.readingContent,
        'recitation_track_added': FeatureGroup.readingContent,
        'recitation_entry_removed': FeatureGroup.readingContent,
        'recitation_track_settings_changed': FeatureGroup.readingContent,
        'quran_tracking_hint_dismissed': FeatureGroup.readingContent,
        'quran_khatm_toast_continued': FeatureGroup.readingContent,
        'quran_surah_step': FeatureGroup.readingContent,
        'quran_juz_step': FeatureGroup.readingContent,
        'quran_khatm_dua': FeatureGroup.readingContent,
        'zikr_auto_scroll_started': FeatureGroup.readingContent,
        'zikr_slideshow_started': FeatureGroup.readingContent,
        // Finding content — home menu taps (the dynamic home_menu_* family)
        // and search. zikr_source_* is not a feature group at all; see
        // parseUsageTotals.
        'home_menu_qibla': FeatureGroup.findingContent,
        'home_menu_tasbeeh': FeatureGroup.findingContent,
        'search': FeatureGroup.findingContent,
        'zikr_text_opened': FeatureGroup.readingContent,
        'search_opened': FeatureGroup.findingContent,
        'quran_listen_and_follow': FeatureGroup.findingContent,
        'quran_listen_and_follow_chosen': FeatureGroup.findingContent,
        // Prayer & worship tools
        'azaan_selected': FeatureGroup.prayerAndWorship,
        'azaan_notifications_toggled': FeatureGroup.prayerAndWorship,
        'azaan_opt_in': FeatureGroup.prayerAndWorship,
        'notification_opened': FeatureGroup.prayerAndWorship,
        'prayer_sound_set': FeatureGroup.prayerAndWorship,
        'rakaat_prayer_completed': FeatureGroup.prayerAndWorship,
        'prayer_times_selection_changed': FeatureGroup.prayerAndWorship,
        'city_chosen': FeatureGroup.prayerAndWorship,
        'device_location_chosen': FeatureGroup.prayerAndWorship,
        'city_times_viewed': FeatureGroup.prayerAndWorship,
        'city_nudge_answered': FeatureGroup.prayerAndWorship,
        'qibla_target_changed': FeatureGroup.prayerAndWorship,
        'qaza_updated': FeatureGroup.prayerAndWorship,
        'tasbeeh_session': FeatureGroup.prayerAndWorship,
        'flight_added': FeatureGroup.prayerAndWorship,
        'flight_edited': FeatureGroup.prayerAndWorship,
        'city_prompt_dismissed': FeatureGroup.prayerAndWorship,
        'location_status_action': FeatureGroup.prayerAndWorship,
        'prayer_notifications_master_toggled': FeatureGroup.prayerAndWorship,
        'prayer_notifications_sheet_saved': FeatureGroup.prayerAndWorship,
        // Personalization & account
        'account_deleted': FeatureGroup.personalizationAndAccount,
        'account_signed_in': FeatureGroup.personalizationAndAccount,
        'favorite_added': FeatureGroup.personalizationAndAccount,
        'favorite_removed': FeatureGroup.personalizationAndAccount,
        'favorite_reordered': FeatureGroup.personalizationAndAccount,
        'dark_mode_toggled': FeatureGroup.personalizationAndAccount,
        'theme_mode_changed': FeatureGroup.personalizationAndAccount,
        'home_shortcuts_changed': FeatureGroup.personalizationAndAccount,
        'home_menu_all_features': FeatureGroup.findingContent,
        'app_text_scale_changed': FeatureGroup.personalizationAndAccount,
        'app_language_changed': FeatureGroup.personalizationAndAccount,
        'translation_language_changed': FeatureGroup.personalizationAndAccount,
        // Feedback & ratings
        'rating_prompt': FeatureGroup.feedbackAndRatings,
        'rating_prompt_feedback': FeatureGroup.feedbackAndRatings,
        'rate_us_settings': FeatureGroup.feedbackAndRatings,
        'feedback_email_opened': FeatureGroup.feedbackAndRatings,
        'github_settings': FeatureGroup.feedbackAndRatings,
        'home_get_app': FeatureGroup.feedbackAndRatings,
        'zikr_mistake_reported': FeatureGroup.feedbackAndRatings,
        'content_requested': FeatureGroup.feedbackAndRatings,
        'zikr_translation_requested': FeatureGroup.feedbackAndRatings,
        'mistake_report_resolved': FeatureGroup.feedbackAndRatings,
        'mistake_report_reopened': FeatureGroup.feedbackAndRatings,
        'content_request_resolved': FeatureGroup.feedbackAndRatings,
        'content_request_reopened': FeatureGroup.feedbackAndRatings,
      };

      expected.forEach((key, group) {
        expect(featureGroupFor(key), group, reason: key);
      });
    });

    test('falls back to Other instead of dropping an unclassified key', () {
      // The safety net: a future feature() call nobody has sorted into a
      // group yet must still show up on the dashboard.
      expect(
        featureGroupFor('brand_new_feature_nobody_classified_yet'),
        FeatureGroup.other,
      );
    });
  });

  group('groupFeatureRows', () {
    test('keeps rank order within a group and omits empty groups', () {
      final rows = const [
        UsageRow(key: 'home_menu_qibla', label: 'Qibla', count: 50),
        UsageRow(key: 'search', label: 'Search', count: 40),
        UsageRow(key: 'home_menu_tasbeeh', label: 'Tasbeeh', count: 10),
      ];

      final grouped = groupFeatureRows(rows);

      // home_menu_* and search are both wayfinding, so they share
      // findingContent — rank order within the group survives the merge.
      expect(
        grouped[FeatureGroup.findingContent]?.map((row) => row.key).toList(),
        ['home_menu_qibla', 'search', 'home_menu_tasbeeh'],
      );
      expect(grouped.containsKey(FeatureGroup.prayerAndWorship), isFalse);
    });
  });

  group('previousTotalsFrom', () {
    test('sums opens, drops completions and plays, and counts distinct zikrs',
        () {
      final totals = previousTotalsFrom({
        'zikr': {
          'G1': 10,
          'G1~done': 3,
          'G1~playlist': 8,
          'G1~audio': 6,
          'G2': 5,
        },
        'feature': {'search': 4, 'zikr_shared': 2},
      });

      expect(totals.zikrOpens, 15);
      expect(totals.distinctZikrs, 2);
      expect(totals.featureUses, 6);
    });

    test('returns zeros for an empty counts map', () {
      final totals = previousTotalsFrom(const {});
      expect(totals.zikrOpens, 0);
      expect(totals.distinctZikrs, 0);
      expect(totals.featureUses, 0);
    });
  });

  group('periodDelta', () {
    test('reports a percentage increase', () {
      final delta = periodDelta(120, 100);
      expect(delta?.label, '+20%');
      expect(delta?.direction, DeltaDirection.up);
    });

    test('reports a percentage decrease', () {
      final delta = periodDelta(80, 100);
      expect(delta?.label, '-20%');
      expect(delta?.direction, DeltaDirection.down);
    });

    test('labels a previously-zero metric New instead of dividing by zero', () {
      final delta = periodDelta(5, 0);
      expect(delta?.label, 'New');
      expect(delta?.direction, DeltaDirection.isNew);
    });

    test('returns null when neither period has anything to report', () {
      expect(periodDelta(0, 0), isNull);
    });

    test('rounds a sub-percent change to flat rather than +0%/-0%', () {
      final delta = periodDelta(1001, 1000);
      expect(delta?.label, '±0%');
      expect(delta?.direction, DeltaDirection.flat);
    });
  });
}
