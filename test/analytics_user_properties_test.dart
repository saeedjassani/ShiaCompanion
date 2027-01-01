import 'package:firebase_analytics_platform_interface/firebase_analytics_platform_interface.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shia_companion/constants.dart';
import 'package:shia_companion/services/analytics_service.dart';
import 'package:shia_companion/services/analytics_user_properties.dart';
import 'package:shia_companion/services/event_notification_service.dart';
import 'package:shia_companion/services/zikr_reminder_service.dart';
import 'package:shia_companion/utils/shared_preferences.dart';
import 'package:shia_companion/widgets/zikr_auto_scroll.dart';
import 'package:shia_companion/widgets/zikr_reading_preferences.dart';

import 'ui/firebase_test_doubles.dart';

/// Writes down what reaches GA4, in the order it does.
class _RecordingAnalytics extends FirebaseAnalyticsPlatform {
  final List<String> calls = [];
  final List<Map<String, Object?>> events = [];

  @override
  FirebaseAnalyticsPlatform delegateFor({
    required FirebaseApp app,
    Map<String, dynamic>? webOptions,
  }) => this;

  @override
  Future<void> setAnalyticsCollectionEnabled(bool enabled) async =>
      calls.add('collection=$enabled');

  @override
  Future<void> setUserProperty({
    required String name,
    required String? value,
    AnalyticsCallOptions? callOptions,
  }) async => calls.add('$name=$value');

  @override
  Future<void> logEvent({
    required String name,
    Map<String, Object?>? parameters,
    AnalyticsCallOptions? callOptions,
  }) async {
    calls.add('event:$name');
    events.add({...?parameters});
  }
}

Future<void> _prefs(Map<String, Object> values) async {
  SharedPreferences.setMockInitialValues(values);
  await SP.init();
  AnalyticsUserProperties.resetForTest();
}

void main() {
  final analytics = _RecordingAnalytics();

  setUpAll(() async {
    await setUpFirebaseForRenderTests();
    FirebaseAnalyticsPlatform.instance = analytics;
  });

  setUp(() async {
    await _prefs({});
    analytics.calls.clear();
    analytics.events.clear();
    AnalyticsService.sendEventsInTest = true;
  });

  tearDown(() => AnalyticsService.sendEventsInTest = false);

  // Tests run in debug mode, as a developer's build does.
  test('a debug build sends GA4 nothing', () async {
    AnalyticsService.sendEventsInTest = false;
    await AnalyticsService.screen('Home Page');
    await AnalyticsService.feature('feature_x');
    await pumpEventQueue();
    expect(analytics.calls, isEmpty);
  });

  test('a debug build turns off what the SDK logs by itself', () async {
    await AnalyticsService.applyCollectionSetting();
    expect(analytics.calls, ['collection=false']);
  });

  test('a new install reports the defaults', () {
    expect(AnalyticsUserProperties.current(), {
      'show_translation': 'on',
      'show_transliteration': 'off',
      'translation_language': 'en',
      'app_language': 'en',
      'arabic_font': 'Qalam',
      'arabic_text_size': '32',
      'app_text_size': '100',
      'focus_mode': 'off',
      'azan': 'off',
      'azan_prayers': '0',
      'azan_sound': 'none',
      'prayer_method': 'automatic',
      'hijri_dates': 'automatic',
      'theme_mode': 'system',
      'signed_in': 'no',
    });
  });

  test('reports what has been chosen', () async {
    await _prefs({
      'showTranslation': false,
      'showTransliteration': true,
      'app_language': 'ur',
      'translation_language': 'fa',
      'app_text_scale': 1.2,
      'hijri_automatic': false,
      'adjust_hijri_date': -1,
      'prayer_calculation_method': 'iraq_shrines',
      'themeMode': 'dark',
      'fajr_notification': true,
      'maghrib_notification': true,
      'isha_notification': false,
      'azaan_preference': 'takbir',
    });
    AnalyticsUserProperties.setPermissions(
      notifications: false,
      exactAlarms: true,
    );
    final properties = AnalyticsUserProperties.current();
    expect(properties['show_translation'], 'off');
    expect(properties['show_transliteration'], 'on');
    expect(properties['app_language'], 'ur');
    expect(properties['translation_language'], 'fa');
    expect(properties['app_text_size'], '120');
    expect(properties['hijri_dates'], 'adjusted_-1');
    expect(properties['theme_mode'], 'dark');
    expect(properties['azan'], 'on');
    expect(properties['azan_prayers'], '2');
    expect(properties['azan_sound'], 'takbir');
    expect(properties['prayer_method'], 'iraq_shrines');
    expect(properties['notifications_allowed'], 'no');
    expect(properties['exact_alarms_allowed'], 'yes');
  });

  test('prayers with different sounds are "mixed"', () async {
    await _prefs({
      'fajr_notification': true,
      'maghrib_notification': true,
      soundPreferenceKeyForPrayer('Fajr'): 'silent',
      soundPreferenceKeyForPrayer('Maghrib'): 'takbir',
    });
    expect(AnalyticsUserProperties.current()['azan_sound'], 'mixed');
  });

  test('stays inside what GA4 accepts', () {
    AnalyticsUserProperties.setPermissions(
      notifications: true,
      exactAlarms: true,
    );
    final properties = AnalyticsUserProperties.current();
    expect(properties.length, lessThanOrEqualTo(25));
    for (final MapEntry(:key, :value) in properties.entries) {
      expect(key, matches(RegExp(r'^[a-z][a-z0-9_]{0,23}$')));
      expect(key, isNot(matches(RegExp('^(firebase_|google_|ga_)'))));
      expect(value.length, inInclusiveRange(1, 36), reason: key);
    }
  });

  test('a changed setting reaches GA4 before the event after it', () async {
    await AnalyticsService.feature('first');
    // Everything once, then the event.
    expect(analytics.calls.last, 'event:feature_use');
    expect(analytics.calls, contains('show_transliteration=off'));

    analytics.calls.clear();
    await AnalyticsService.feature('second');
    expect(analytics.calls, ['event:feature_use'], reason: 'nothing changed');

    analytics.calls.clear();
    await SP.prefs.setBool(ReadingSwitch.transliteration.key, true);
    await AnalyticsService.feature('third');
    expect(analytics.calls, ['show_transliteration=on', 'event:feature_use']);
  });

  test('a search says whether it found anything', () async {
    await AnalyticsService.search('dua xyz', results: 0);
    await AnalyticsService.search('kumayl', results: 7);
    expect(analytics.events.map((event) => event['result_count']), [
      '0',
      '6-20',
    ]);
    expect(analytics.events.first['search_term'], 'dua xyz');
    expect(AnalyticsService.resultCountRange(5), '1-5');
    expect(AnalyticsService.resultCountRange(21), '21+');
  });

  test('the counter reports the zikr, and how far it was counted', () async {
    await AnalyticsService.zikrCounterShown('E157|A4');
    await AnalyticsService.zikrCounterUsed('E157|A4', count: 34);
    expect(analytics.events, [
      {'feature': 'zikr_counter_shown', 'zikr_uid': 'A4'},
      {'feature': 'zikr_counter_used', 'zikr_uid': 'A4', 'counted': '33-99'},
    ]);
    expect(
      [1, 2, 3, 9, 10, 32, 33, 99, 100].map(AnalyticsService.countedRange),
      ['1-2', '1-2', '3-9', '3-9', '10-32', '10-32', '33-99', '33-99', '100+'],
    );
  });

  test(
    'auto-scroll reports the zikr and the control that started it',
    () async {
      final autoScroll = ZikrAutoScrollController();
      addTearDown(autoScroll.dispose);
      autoScroll.start(zikrUid: 'A40', source: 'tools');
      await pumpEventQueue();
      expect(analytics.events.single, {
        'feature': 'zikr_auto_scroll_started',
        'speed': '4',
        'zikr_uid': 'A40',
        'source': 'tools',
      });
    },
  );

  test('favorites are counted in ranges', () {
    expect([0, 1, 5, 6, 20, 21].map(AnalyticsUserProperties.favoritesRange), [
      '0',
      '1-5',
      '1-5',
      '6-20',
      '6-20',
      '21+',
    ]);
  });

  test('a tapped notification is told apart by what it was for', () {
    NotificationResponse tap({int? id, String? payload}) =>
        NotificationResponse(
          notificationResponseType:
              NotificationResponseType.selectedNotification,
          id: id,
          payload: payload,
        );
    expect(notificationKind(tap(id: 100)), 'prayer');
    // The "open the app to keep the Azan going" reminder.
    expect(notificationKind(tap(id: 786)), 'other');
    expect(
      notificationKind(
        tap(id: 5, payload: '${ZikrReminderService.payloadPrefix}abc'),
      ),
      'zikr_reminder',
    );
    expect(
      notificationKind(
        tap(
          id: 6,
          payload: '${EventNotificationService.payloadPrefix}2027-1-5',
        ),
      ),
      'event',
    );
  });
}
