import 'package:cloud_firestore_platform_interface/cloud_firestore_platform_interface.dart';
import 'package:firebase_auth_platform_interface/firebase_auth_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shia_companion/models/quran_listening.dart';
import 'package:shia_companion/services/prayer_preferences_sync_service.dart';
import 'package:shia_companion/services/preferences_sync_service.dart';
import 'package:shia_companion/utils/shared_preferences.dart';

import 'helpers/fake_account.dart';
import 'ui/firebase_test_doubles.dart';

/// Offline, a write's future never completes. Start-up waits for the synced
/// preferences before it arms azan, so pulling them must not wait for one.
Future<void> main() async {
  final auth = FakeAuth();
  final firestore = FakeFirestore();
  await setUpFirebaseForRenderTests();
  FirebaseAuthPlatform.instance = auth;
  FirebaseFirestorePlatform.instance = firestore;

  const limit = Duration(seconds: 2);

  setUp(() async {
    firestore.reset();
    SharedPreferences.setMockInitialValues({});
    await SP.init();
    auth.userId = 'a';
    firestore.holdWrites();
  });
  tearDown(firestore.releaseWrites);

  test('sharing a choice made before it synced is not waited for', () async {
    await SP.prefs.setString(
      QuranListenReciter.prefKey,
      QuranListenReciter.values.last.code,
    );
    firestore.docs['users/a/settings/preferences'] = {'arabicFontSize': 31};
    await PreferencesSyncService.instance.pullOrSeed().timeout(limit);
    expect(
      firestore.docs['users/a/settings/preferences']!['quranReciter'],
      QuranListenReciter.values.last.code,
    );
  });

  test('nor is seeding an account that has none', () async {
    await PreferencesSyncService.instance.pullOrSeed().timeout(limit);
    await PrayerPreferencesSyncService.instance.pullOrSeed().timeout(limit);
    expect(
      firestore.docs.keys,
      unorderedEquals([
        'users/a/settings/preferences',
        'users/a/settings/prayerPreferences',
      ]),
    );
  });
}
