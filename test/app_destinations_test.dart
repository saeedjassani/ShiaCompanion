import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shia_companion/constants.dart';
import 'package:shia_companion/navigation/app_destinations.dart';
import 'package:shia_companion/navigation/home_menu.dart';
import 'package:shia_companion/data/whats_new_notes.dart';
import 'package:shia_companion/services/whats_new_service.dart';
import 'package:shia_companion/utils/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SP.init();
  });

  List<String> find(String query) => [
    for (final destination in searchAppDestinations(query)) destination.id,
  ];

  test('features and settings are found by name and by other words', () {
    const first = {
      'azan': 'play_azan',
      'Adhan': 'play_azan',
      'azan sound': 'play_azan',
      'change azan settings': 'play_azan',
      'qibla': 'qibla_finder',
      'kibla': 'qibla_finder',
      'tasbih': 'tasbeeh_counter',
      'quran': 'quran',
      'prayer times': 'calendar_prayer_times',
      'settings': 'preferences',
      'theme': 'theme',
      'dark mode': 'theme',
      'colour': 'color',
      'font': 'arabic_font',
      'text size': 'app_text_size',
      'location': 'location',
      'change language': 'app_language',
      'calculation method': 'prayer_method',
      'hijri date': 'hijri_date',
      'reminder': 'zikr_reminders',
      'islamic events': 'event_notifications',
      'transliteration': 'reader_text',
      'downloads': 'downloaded_recitations',
      'login': 'account',
      'feedback': 'feedback',
      'about': 'about',
    };
    for (final MapEntry(key: query, value: id) in first.entries) {
      expect(find(query), contains(id), reason: query);
    }
    for (final query in ['azan', 'qibla', 'quran', 'settings', 'theme']) {
      expect(find(query).first, first[query], reason: query);
    }
  });

  test("What's new is found with or without its apostrophe", () {
    WhatsNewService.debugCurrentBuild = whatsNewNotes.last.buildNumber;
    addTearDown(() => WhatsNewService.debugCurrentBuild = 0);
    for (final query in ["what's new", 'whats new']) {
      expect(find(query), contains('whats_new'), reason: query);
    }
  });

  test('Learn Namaz is first for the ways people ask how to pray', () {
    for (final query in [
      'how to pray',
      'How to pray namaz',
      'how do I pray',
      'learn',
      'learn to pray',
      'learn namaz',
      'shia ki nimaz',
      'shianimaz',
      'shia ki namaz',
      'namaz ka tariqa',
      'k tariqa namaz',
      'salat',
      'rakat',
      'rakaat',
      'how many rakats',
      'wudu',
      'how to do wudu',
      'نماز کا طریقہ',
      'كيفية الصلاة',
      'روش نماز',
      'નમાઝની રીત',
    ]) {
      expect(find(query), isNotEmpty, reason: query);
      expect(find(query).first, 'prayer_guide', reason: query);
    }
    // The special prayers stay first under their own name, and prayer times
    // under theirs.
    expect(find('namaz').first, 'namaz');
    expect(find('prayer times').first, 'calendar_prayer_times');
    expect(find('tahajjud'), isNot(contains('prayer_guide')));
  });

  test('found by their names in any app language', () {
    for (final query in ['اذان', 'أذان', 'الأذان', 'અઝાન']) {
      expect(find(query), contains('play_azan'), reason: query);
    }
    expect(find('قبله'), contains('qibla_finder'));
    expect(find('زبان'), contains('app_language'));
    expect(find('ترتیبات'), contains('preferences'));
    expect(find('langue'), contains('app_language'));
  });

  test('a holy city finds the Ziyarat Guide, for everyone', () {
    isUserAdmin = false;
    for (final query in ['ziyarat guide', 'karbala', 'najaf', 'shrine map',
        'کربلا', 'كربلاء', 'કરબલા']) {
      expect(find(query), contains('ziyarat_guide'), reason: query);
    }
  });

  test('searches for a zikr do not bring them up', () {
    for (final query in [
      '',
      'az',
      'the',
      'and',
      'kumayl',
      'light',
      'dua for light',
      'night',
      'prayer for parents',
      'ashura',
      'ziyarat ashura',
      'hadith kisa',
      'yasin',
      '2:255',
      'imam ali',
      'رنج',
      'کمیل',
    ]) {
      expect(find(query), isEmpty, reason: query);
    }
  });

  test('at most four, and each only once', () {
    for (final query in ['prayer', 'notifications', 'quran', 'azan', 'pra']) {
      final found = find(query);
      expect(found.length, lessThanOrEqualTo(maxAppDestinations));
      expect(found.toSet(), hasLength(found.length));
    }
    final ids = [for (final d in appDestinations()) d.id];
    expect(ids.toSet(), hasLength(ids.length));
  });

  test('offers only what this reader can open', () {
    addTearDown(() => isUserAdmin = false);
    expect(find('mistake reports'), isEmpty);
    isUserAdmin = true;
    expect(find('mistake reports'), ['mistake_reports']);
    isUserAdmin = false;
    expect(
      {
        for (final d in appDestinations())
          if (!d.isSetting) d.id,
      },
      {for (final item in visibleHomeMenuItems) item.analyticsId},
    );
  });

  test('precise alarms are an Android setting', () {
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    expect([
      for (final d in appDestinations()) d.id,
    ], isNot(contains('precise_alarms')));
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    expect([
      for (final d in appDestinations()) d.id,
    ], contains('precise_alarms'));
  });
}
