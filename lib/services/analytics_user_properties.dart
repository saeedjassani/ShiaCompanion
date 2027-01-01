import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../constants.dart';
import '../utils/app_text_scale.dart';
import '../utils/language_provider.dart';
import '../utils/prayer_calculation_method.dart';
import '../utils/shared_preferences.dart';
import '../utils/theme_mode.dart';
import '../widgets/zikr_reading_preferences.dart';
import 'azaan_opt_in_service.dart';
import 'favorites_manager.dart';

/// What each setting is *currently* set to, as GA4 user properties.
///
/// A `*_changed` or `*_toggled` event says someone moved a setting; it says
/// nothing about the many who never did, or did so long ago. These answer
/// "how many people have transliteration on", and because GA4 stamps them on
/// every event, "how many zikrs are read with it on" too.
///
/// [AnalyticsService] calls [sync] before each GA4 event, so no setting has
/// to report itself: whatever changed since the last event is sent first.
///
/// Each name must be registered in GA4 as a **User**-scoped custom dimension
/// (docs/analytics.md, "GA4 setup"). GA4 allows 25 per property, names of up
/// to 24 characters and values of up to 36.
class AnalyticsUserProperties {
  const AnalyticsUserProperties._();

  /// What this session has sent. Firebase remembers properties between
  /// launches, but not for us to read, so each launch sends them all once.
  static final Map<String, String> _sent = <String, String>{};

  /// Null until [refreshPermissions] has read them.
  static bool? _notificationsAllowed;
  static bool? _exactAlarmsAllowed;

  @visibleForTesting
  static void resetForTest() {
    _sent.clear();
    _notificationsAllowed = null;
    _exactAlarmsAllowed = null;
  }

  /// Takes an answer the OS has just given; null leaves what was known.
  static void setPermissions({bool? notifications, bool? exactAlarms}) {
    _notificationsAllowed = notifications ?? _notificationsAllowed;
    _exactAlarmsAllowed = exactAlarms ?? _exactAlarmsAllowed;
  }

  /// Sends the properties that changed since the last call.
  static Future<void> sync() async {
    final changed = takeChanged();
    if (changed.isEmpty) return;
    // Handed over together rather than one after another, so an event logged
    // meanwhile can't overtake the later ones.
    await Future.wait([
      for (final MapEntry(:key, :value) in changed.entries)
        FirebaseAnalytics.instance.setUserProperty(name: key, value: value),
    ]);
  }

  /// [current]'s entries that differ from what was last taken, marked as
  /// taken.
  @visibleForTesting
  static Map<String, String> takeChanged() {
    final changed = {
      for (final MapEntry(:key, :value) in current().entries)
        if (_sent[key] != value) key: value,
    };
    _sent.addAll(changed);
    return changed;
  }

  /// Every property as the settings stand. Empty before preferences load: a
  /// default sent then would claim a choice nobody has made.
  @visibleForTesting
  static Map<String, String> current() {
    if (!SP.isInitialized) return const {};
    final prefs = SP.prefs;
    final hijriOffset = prefs.getInt('adjust_hijri_date');
    final arabicSize = prefs.getDouble('ara_font_size') ?? arabicFontSize;
    final appScale = AppTextScaleProvider.normalize(
      prefs.getDouble(AppTextScaleProvider.prefsKey) ??
          AppTextScaleProvider.defaultScale,
    );
    final notifications = _notificationsAllowed;
    final exactAlarms = _exactAlarmsAllowed;

    return {
      // Reading
      'show_translation': _onOff(ReadingSwitch.translation.value),
      'show_transliteration': _onOff(ReadingSwitch.transliteration.value),
      'translation_language': LanguageProvider.savedTranslationLanguageCode,
      'app_language': LanguageProvider.savedAppLanguageCode,
      'arabic_font': prefs.getString('arabic_font') ?? arabicFont,
      'arabic_text_size': '${arabicSize.round()}',
      // Percent, in ASCII digits: AppTextScaleProvider.label follows the
      // app language.
      'app_text_size': '${(appScale * 100).round()}',
      'focus_mode': _onOff(ReadingSwitch.focusMode.value),
      // Prayer
      if (!kIsWeb) ..._azan(),
      'prayer_method':
          PrayerCalculationMethod.fromStorageId(
            prefs.getString(prayerCalculationMethodKey),
          )?.storageId ??
          'automatic',
      'hijri_dates':
          prefs.getBool('hijri_automatic') ?? defaultHijriAutomatic(hijriOffset)
          ? 'automatic'
          : 'adjusted_${hijriOffset ?? 0}',
      // General
      'theme_mode': ThemeModeProvider.readStored().name,
      if (Firebase.apps.isNotEmpty &&
          FavoritesManager.instance.hasLoadedFavorites)
        'favorites_count': favoritesRange(
          FavoritesManager.instance.favorites.length,
        ),
      if (Firebase.apps.isNotEmpty)
        'signed_in': FirebaseAuth.instance.currentUser == null ? 'no' : 'yes',
      if (notifications != null)
        'notifications_allowed': notifications ? 'yes' : 'no',
      if (exactAlarms != null)
        'exact_alarms_allowed': exactAlarms ? 'yes' : 'no',
    };
  }

  /// A range, so that one more favorite is rarely a new value to send.
  @visibleForTesting
  static String favoritesRange(int count) => switch (count) {
    <= 0 => '0',
    <= 5 => '1-5',
    <= 20 => '6-20',
    _ => '21+',
  };

  static Map<String, String> _azan() {
    final prayers = [
      for (final key in AzaanOptInService.allPrayerKeys)
        if (SP.prefs.getBool(key) == true) key.replaceAll('_notification', ''),
    ];
    final sounds = {
      for (final prayer in prayers) getAzaanOptionForPrayer(prayer).id,
    };
    return {
      'azan': _onOff(prayers.isNotEmpty),
      'azan_prayers': '${prayers.length}',
      'azan_sound': switch (sounds.length) {
        0 => 'none',
        1 => sounds.single,
        _ => 'mixed',
      },
    };
  }

  static String _onOff(bool value) => value ? 'on' : 'off';

  /// Reads what the OS currently allows. It can change behind the app's back
  /// in the phone's settings, so Home calls this at start-up and on resume.
  ///
  /// Only reads: it asks for nothing and starts nothing, not even the
  /// plugin, whose start-up decides when a launching tap arrives (see
  /// ensureNotificationsPlugin).
  static Future<void> refreshPermissions() async {
    if (kIsWeb) return;
    try {
      final plugin = FlutterLocalNotificationsPlugin();
      if (defaultTargetPlatform == TargetPlatform.android) {
        final android = plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        _notificationsAllowed =
            await android?.areNotificationsEnabled() ?? _notificationsAllowed;
        _exactAlarmsAllowed =
            await android?.canScheduleExactNotifications() ??
            _exactAlarmsAllowed;
      } else if (defaultTargetPlatform == TargetPlatform.iOS) {
        final options = await plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >()
            ?.checkPermissions();
        _notificationsAllowed = options?.isEnabled ?? _notificationsAllowed;
      }
    } catch (e) {
      debugPrint('Could not read the permissions for analytics: $e');
    }
  }
}
