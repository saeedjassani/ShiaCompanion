import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:geolocator/geolocator.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shia_companion/data/universal_data.dart';
import 'package:shia_companion/models/azaan_option.dart';
import 'package:shia_companion/services/analytics_service.dart';
import 'package:shia_companion/services/analytics_user_properties.dart';
import 'package:shia_companion/services/azan_playback_service.dart';
import 'package:shia_companion/services/city_repository.dart';
import 'package:shia_companion/services/home_screen_widget_service.dart';
import 'package:http/http.dart' as http;
import 'package:date_format/date_format.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:shia_companion/pages/zikr/zikr_page.dart';
import 'package:shia_companion/services/zikr_reminder_service.dart';
import 'package:shia_companion/services/event_notification_service.dart';
import 'package:shia_companion/services/prayer_calendar_service.dart';
import 'package:shia_companion/pages/calendar_page.dart';

import 'data/live_streaming_data.dart';
import 'data/retired_zikr_redirects.dart';
import 'data/uid_title_data.dart';
import 'pages/chapter_list_page.dart';

import 'pages/video_player.dart';
import 'utils/geo_utils.dart';
import 'utils/hijri_date.dart';
import 'utils/shared_preferences.dart';

import 'package:shia_companion/utils/timezone_database.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:shia_companion/utils/prayer_time_entries.dart';
import 'package:shia_companion/utils/widget_prayer_time_selection.dart'
    show calendarDayFrom;
import 'package:shia_companion/utils/prayer_times.dart';
import 'package:shia_companion/utils/calendar_tradition.dart';
import 'package:shia_companion/utils/prayer_calculation_method.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

import 'l10n/l10n.dart';

export 'utils/slug_registry.dart';

double screenWidth = 0;
double screenHeight = 0;

User? user;

/// Whether the signed-in user holds the admin claim, as something to listen
/// to. The claim is read a few seconds into start-up (SessionRefreshService),
/// after Home is already up, and nothing waits for it: what it changes
/// listens to this instead - the tab shell's Quran tab, Home's Shortcuts and
/// All features (the admin tools) - and updates when the claim lands.
final ValueNotifier<bool> adminState = ValueNotifier(false);

bool get isUserAdmin => adminState.value;
set isUserAdmin(bool value) => adminState.value = value;

/// Whether the signed-in user holds the super admin claim, which opens
/// Manage Admins (adding and removing admins). Read alongside [adminState],
/// and set before it, so a rebuild on the admin claim sees both.
final ValueNotifier<bool> superAdminState = ValueNotifier(false);

bool get isUserSuperAdmin => superAdminState.value;
set isUserSuperAdmin(bool value) => superAdminState.value = value;

/// Fires when either claim changes. What lists the admin tools listens to
/// this rather than [adminState] alone: an admin made super admin keeps
/// `admin`, so only [superAdminState] changes, and Manage Admins must still
/// appear.
final Listenable adminClaimsState = Listenable.merge([
  adminState,
  superAdminState,
]);

final String appName = "Shia Companion";
final Color appColor = Colors.brown;
const IconData tasbeehCounterIcon = Icons.adjust_rounded;

/// The manual moon-sighting correction, in days, chosen in Settings (the
/// `adjust_hijri_date` preference). Only in effect while [hijriAutomatic] is
/// off - read [hijriOffsetInEffect] to place a date.
int hijriDate = 0;

/// Whether the Hijri months start when the new crescent can be seen at the
/// reader's location (the `hijri_automatic` preference) rather than on the
/// Umm al-Qura calendar moved by [hijriDate]. See [applyHijriSighting].
bool hijriAutomatic = false;

/// What `hijri_automatic` defaults to: on, unless the reader already moved
/// the date by hand before Automatic existed - that was a deliberate choice,
/// so it stays until they pick Automatic themselves.
bool defaultHijriAutomatic(int? savedOffset) => (savedOffset ?? 0) == 0;

/// The days to move the Hijri date by: [hijriDate] in manual mode, none in
/// Automatic, where the month starts already follow the moon.
int get hijriOffsetInEffect => hijriAutomatic ? 0 : hijriDate;

final HijriMonthStartsCache _hijriMonthStarts = HijriMonthStartsCache();

/// Counts every Hijri date in the months that [hijriAutomatic] and the
/// location call for: predicted from the crescent at [lat], [long] in
/// Automatic, or Umm al-Qura's with no location to predict from or in
/// manual mode. Call after either changes.
void applyHijriSighting() {
  final latitude = lat, longitude = long;
  useHijriMonthStarts(
    hijriAutomatic && latitude != null && longitude != null
        ? _hijriMonthStarts.forPlace(
            latitude: latitude,
            longitude: longitude,
            now: DateTime.now(),
          )
        : const {},
  );
}

double arabicFontSize = 32.0;
double englishFontSize = 16.0;

String? city;
double? lat, long;
bool needToSchedule = true;
String arabicFont = "Qalam";
bool canScheduleExactPrayerNotifications = false;
bool _notificationTimeZoneInitialized = false;

FlutterLocalNotificationsPlugin? flutterLocalNotificationsPlugin;
TextStyle smallText = TextStyle(fontSize: 14);
TextStyle boldText = TextStyle(fontWeight: FontWeight.bold);
String appVersion = '1.0';

/// Transliteration is off until the reader turns it on; an install from
/// before that keeps it on (see [FirstRunSetup.resolveOnLaunch]).
bool showTranslation = true, showTransliteration = false;

/// Whether, in [isArabicOnlyReadingView](in zikr_content_viewer.dart) - both
/// English aids switched off - consecutive Arabic verses flow together as one
/// prose paragraph instead of staying as separate centered lines. Off by
/// default: it changes how the Arabic itself is laid out, not just what sits
/// alongside it, so it stays an opt-in rather than kicking in the moment a
/// reader turns off translation and transliteration.
bool showArabicAsParagraph = false;

const String azaanPreferenceKey = 'azaan_preference';
const String azaanCustomFilePathKey = 'azaan_custom_file_path';
const String _azaanCustomNotificationUriKey = 'azaan_custom_notification_uri';
const String _azaanCustomNotificationSourcePathKey =
    'azaan_custom_notification_source_path';
const String _androidPrayerChannelMigrationKey =
    'android_prayer_notification_channel_migration';
const int _androidPrayerChannelMigrationVersion = 3;
const String _androidPrayerChannelVersion = 'v3';

/// Why the most recent [initializeLocation] gave up, so callers can say
/// something more useful than "failed". Cleared on every success.
enum LocationFailure {
  serviceDisabled,
  permissionDenied,
  permissionDeniedForever,
  timeout,
  unknown,
}

LocationFailure? lastLocationFailure;

/// When the position behind the current [lat] / [long] was actually measured.
///
/// Not the same as when we fetched it: [initializeLocation] falls back to
/// `getLastKnownPosition`, which can be hours or days old. Treating that as a
/// fresh reading would let a caller believe it has an up-to-date fix.
DateTime? lastLocationFixAt;

bool shouldShowPrecisePrayerAlarmSetting({
  required TargetPlatform platform,
  bool isWeb = kIsWeb,
}) {
  return !isWeb && platform == TargetPlatform.android;
}

String defaultAzaanPreferenceId() {
  if (!kIsWeb && Platform.isIOS) return AzaanOptions.takbir.id;
  return AzaanOptions.azaan.id;
}

bool isAzaanOptionAvailableOnCurrentPlatform(AzaanOption option) {
  if (!kIsWeb && Platform.isIOS) {
    // Custom audio has never actually worked on iOS: UNNotificationSound only
    // resolves names inside the app bundle or Library/Sounds, the picked file
    // was copied to Documents instead, and _iosPrayerNotificationDetails never
    // passed it along anyway — so every "custom" prayer silently played the
    // system default while Settings claimed otherwise. Android-only until
    // there is transcoding to back it up.
    if (option.isCustom) return false;
  }
  return true;
}

List<AzaanOption> getAvailableAzaanOptions() {
  return AzaanOptions.all
      .where(isAzaanOptionAvailableOnCurrentPlatform)
      .toList(growable: false);
}

AzaanOption resolveAzaanOptionForCurrentPlatform(String? azaanId) {
  final fallback =
      AzaanOptions.getById(defaultAzaanPreferenceId()) ?? AzaanOptions.takbir;
  final azaan = azaanId != null ? AzaanOptions.getById(azaanId) : null;

  if (azaan == null || !isAzaanOptionAvailableOnCurrentPlatform(azaan)) {
    return fallback;
  }

  return azaan;
}

String resolveAzaanPreferenceIdForCurrentPlatform(String? azaanId) {
  return resolveAzaanOptionForCurrentPlatform(azaanId).id;
}

const String prayerNotificationScheduleFingerprintKey =
    'prayer_notification_schedule_fingerprint';

Future<void> initializeNotificationTimeZone() async {
  if (kIsWeb) return;

  if (!_notificationTimeZoneInitialized) {
    ensureTimeZoneDatabaseInitialized();
    _notificationTimeZoneInitialized = true;
  }

  try {
    final localTimezone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(localTimezone.identifier));
  } catch (e) {
    debugPrint('Unable to resolve local timezone, using ${tz.local.name}: $e');
  }
}

String _scheduleDateKey(DateTime dateTime) =>
    dateTime.toIso8601String().substring(0, 10);

/// How far the device must move, in degrees, before the notification schedule
/// is worth rebuilding. Roughly 1 km, which shifts any prayer time by under two
/// seconds.
const double locationChangeThreshold = 0.01;

const String _scheduleAnchorLatKey = 'prayer_schedule_anchor_lat';
const String _scheduleAnchorLongKey = 'prayer_schedule_anchor_long';

/// Whether we have moved far enough from the position the current notification
/// schedule was built for to be worth rebuilding it.
///
/// Both callers — the check inside [initializeLocation] and
/// [shouldRefreshPrayerNotificationSchedule] — go through here, against the
/// same stored anchor, so they cannot disagree. Comparing against the anchor
/// rather than against the previous reading is what stops jitter accumulating:
/// a device wobbling either side of a boundary stays within the threshold of
/// the anchor and never triggers a rebuild.
bool hasPrayerScheduleLocationMoved() {
  if (lat == null || long == null) return false;
  if (!SP.isInitialized) return true;

  final anchorLat = SP.prefs.getDouble(_scheduleAnchorLatKey);
  final anchorLong = SP.prefs.getDouble(_scheduleAnchorLongKey);
  if (anchorLat == null || anchorLong == null) return true;

  return (anchorLat - lat!).abs() > locationChangeThreshold ||
      (anchorLong - long!).abs() > locationChangeThreshold;
}

List<String> getPrayerNotificationPrayerNames() {
  return [...getPrayerTimeObject().getTimeNames(), 'Midnight'];
}

String buildPrayerNotificationScheduleFingerprint({DateTime? scheduleDate}) {
  final prayerNames = getPrayerNotificationPrayerNames();
  final enabledPrayerKeys = prayerNames
      .map((prayerName) {
        final key = notificationPreferenceKeyForPrayer(prayerName);
        final soundKey = soundPreferenceKeyForPrayer(prayerName);
        final soundId = SP.prefs.getString(soundKey) ?? '';
        // The file a custom prayer points at is part of what the schedule was
        // built from: swapping the file without swapping the option would
        // otherwise leave the old sound scheduled.
        final customPath = soundId == 'custom'
            ? (SP.prefs.getString(customAudioPathKeyForPrayer(prayerName)) ??
                  '')
            : '';
        return '$key:${SP.prefs.getBool(key) == true ? 1 : 0}:$soundId:$customPath';
      })
      .join(',');
  final azaanId = resolveAzaanPreferenceIdForCurrentPlatform(
    SP.prefs.getString(azaanPreferenceKey),
  );
  final customAudioPath = azaanId == 'custom'
      ? SP.prefs.getString(azaanCustomFilePathKey)
      : null;

  // Raw coordinates are deliberately absent: they are tracked by the schedule
  // anchor via hasPrayerScheduleLocationMoved(), which applies a distance
  // threshold. Any rounding of raw coordinates into this string would flip on
  // GPS jitter and force a full reschedule on the next app open.
  // Bumped to v10 when the Takbir Only iOS sound was renamed (see
  // AzaanOptions.takbir): the sound name is fixed at schedule time, so
  // already-scheduled notifications have to be rebuilt. v11: Android's Azan
  // moved from android_alarm_manager_plus to native alarms, which an
  // existing install only gets by rebuilding its schedule.
  return [
    'v11',
    'date:${_scheduleDateKey(scheduleDate ?? DateTime.now())}',
    'tz:${tz.local.name}',
    'azaan:$azaanId',
    'custom:${customAudioPath ?? ''}',
    // Whether the Azan plays by itself decides each notification's sound
    // (see _androidPrayerNotificationDetails), so granting or losing exact
    // alarms has to rebuild the schedule.
    'autoplay:${azanPlaysAutomatically() ? 1 : 0}',
    'prayers:$enabledPrayerKeys',
    'times:${_scheduledPrayerMinutes(scheduleDate ?? DateTime.now())}',
  ].join('|');
}

/// Every minute the schedule would fire at, as the prayer times card and the
/// widgets show them.
///
/// A move under [locationChangeThreshold] shifts a prayer by a couple of
/// seconds, which is harmless until it straddles a rounding boundary: the card
/// then shows 7:02 while a notification scheduled from the anchor still says
/// and fires at 7:03. Carrying the minutes themselves means the schedule is
/// rebuilt exactly when a shown minute changes, and never otherwise.
String _scheduledPrayerMinutes(DateTime scheduleDate) {
  if (lat == null || long == null) return '';
  final prayers = getPrayerTimeObject();
  final days = prayerNotificationScheduleDays(
    enabledPrayerNotificationCount(getPrayerNotificationPrayerNames()),
  );
  return [
    for (var day = 0; day < days; day++)
      for (final entry in buildPrayerNotificationEntriesForDay(
        prayerTime: prayers,
        date: calendarDayFrom(scheduleDate, day),
        latitude: lat!,
        longitude: long!,
      ))
        formatDate(entry.dateTime, [HH, nn]),
  ].join(',');
}

bool _hasFreshScheduleReminder(List<PendingNotificationRequest>? pending) {
  if (pending == null) return false;

  for (final request in pending) {
    if (request.id != 786 || request.payload == null) continue;

    final reminderDate =
        DateTime.tryParse(request.payload!) ??
        DateTime.fromMillisecondsSinceEpoch(
          int.tryParse(request.payload!) ?? 0,
        );
    if (reminderDate.difference(DateTime.now()).inDays > 2) {
      return true;
    }
  }

  return false;
}

bool shouldRefreshPrayerNotificationSchedule(
  List<PendingNotificationRequest>? pending,
) {
  if (!SP.isInitialized) return true;

  final expectedFingerprint = buildPrayerNotificationScheduleFingerprint();
  final storedFingerprint = SP.prefs.getString(
    prayerNotificationScheduleFingerprintKey,
  );
  if (storedFingerprint != expectedFingerprint) {
    return true;
  }

  if (lat == null || long == null) return false;

  if (hasPrayerScheduleLocationMoved()) return true;

  final prayerNames = getPrayerNotificationPrayerNames();
  if (!areAnyPrayerNotificationsEnabled(prayerNames)) return false;

  return !_hasFreshScheduleReminder(pending);
}

PrayerTime? prayerTime;

/// The one [PrayerTime] every prayer time is computed with, set to the
/// reader's [prayerCalculationMethod].
PrayerTime getPrayerTimeObject() {
  final existing = prayerTime;
  if (existing != null) {
    // Cheap, and it means a method changed in Settings needs no reset here.
    existing.setCalcMethod(prayerCalculationMethod.value.idIn(existing));
    return existing;
  }

  final created = PrayerTime();
  created.setCalcMethod(prayerCalculationMethod.value.idIn(created));
  created.setAsrJuristic(created.getHanafi());
  created.setAdjustHighLats(created.getAngleBased());
  prayerTime = created;
  return created;
}

class PrayerNotificationScheduleEntry {
  const PrayerNotificationScheduleEntry({
    required this.name,
    required this.dateTime,
  });

  final String name;
  final DateTime dateTime;
}

List<PrayerNotificationScheduleEntry> buildPrayerNotificationEntriesForDay({
  required PrayerTime prayerTime,
  required DateTime date,
  required double latitude,
  required double longitude,
}) {
  final originalFormat = prayerTime.getTimeFormat();
  try {
    prayerTime.setTimeFormat(prayerTime.getTime24());
    final names = prayerTime.getTimeNames();
    final times = prayerTime.getPrayerTimes(
      date,
      latitude,
      longitude,
      prayerTimeZoneFor(date),
    );
    final entries = <PrayerNotificationScheduleEntry>[];
    for (var index = 0; index < names.length; index++) {
      final dateTime = prayerDateTimeAt(date, times, index);
      if (dateTime == null) continue;
      entries.add(
        PrayerNotificationScheduleEntry(name: names[index], dateTime: dateTime),
      );
    }
    final midnight = shiaMidnightForDate(
      prayerTime: prayerTime,
      date: date,
      latitude: latitude,
      longitude: longitude,
    );
    if (midnight != null) {
      entries.add(
        PrayerNotificationScheduleEntry(name: 'Midnight', dateTime: midnight),
      );
    }
    return entries;
  } finally {
    prayerTime.setTimeFormat(originalFormat);
  }
}

/// The slot in [prayerNotificationIds] of the day before the schedule starts.
const int _carriedOverDaySlot = 12;

/// Every prayer notification to schedule from [now], [days] days of them,
/// each under the id [prayerNameForNotificationId] reads back.
///
/// Includes what is left of the day before: Shia midnight often falls after
/// 00:00, so a schedule rebuilt between the two would otherwise cancel that
/// night's Midnight notification and never put it back.
List<({int id, PrayerNotificationScheduleEntry entry})>
upcomingPrayerNotifications({
  required PrayerTime prayerTime,
  required DateTime now,
  required int days,
  required double latitude,
  required double longitude,
}) => [
  for (var day = -1; day < days; day++)
    for (final (index, entry) in buildPrayerNotificationEntriesForDay(
      prayerTime: prayerTime,
      // By calendar day: 24-hour steps skip or repeat a date when the clocks
      // change.
      date: calendarDayFrom(now, day),
      latitude: latitude,
      longitude: longitude,
    ).indexed)
      if (entry.dateTime.isAfter(now))
        (
          id: 100 * (index + 1) + (day < 0 ? _carriedOverDaySlot : day),
          entry: entry,
        ),
];

Map items = {};
Map<String, double> itemOrder = {};
Map<String, dynamic> itemMetadata = {};

/// Alias key (`"<uid>|<targetUid>"`) -> the tabs of its target it shows, for
/// an alias that stands for only part of its target: its `assets/zikr.json`
/// entry's `"tabs"`, numbered as the reader numbers them, from 1 (and as a
/// `?tab=` link names them). An alias missing here shows all of its target.
/// See [shownZikrTabs].
Map<String, List<int>> itemTabs = {};
// Flips to true once `items`/`itemOrder`/`itemMetadata`/`itemTabs` reflect a completed
// load attempt (success or failure) from assets/zikr.json, so UI that reads
// those maps (e.g. TodaysRecitationPage) can wait for them instead of
// racing a still-empty index on a slow first launch.
final ValueNotifier<bool> zikrIndexReady = ValueNotifier<bool>(false);
final RouteObserver<PageRoute> routeObserver = RouteObserver<PageRoute>();
final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

/// Restores what decides which day it is and when its night begins - the
/// Hijri adjustment and the stored location - so what the first frame draws
/// (Home's header and Today) already has them.
void restoreDayPreferences() {
  final savedOffset = SP.prefs.getInt('adjust_hijri_date');
  hijriDate = savedOffset ?? hijriDate;
  hijriAutomatic =
      SP.prefs.getBool('hijri_automatic') ?? defaultHijriAutomatic(savedOffset);
  city = SP.prefs.getString('city');
  lat = SP.prefs.getDouble('lat');
  long = SP.prefs.getDouble('long');
  restorePrayerCalculationMethod();
  restoreCalendarTradition();
  applyHijriSighting();
}

double getItemOrderValue(String uid) {
  final custom = itemOrder[uid];
  if (custom != null) return custom;
  final left = uid.split("|").first;
  final digits = left
      .replaceAll(RegExp("[A-Z].*~"), "")
      .replaceAll(RegExp("[A-Z]"), "");
  return double.tryParse(digits) ?? 999999.0;
}

Future<void> handleUniversalDataClick(
  BuildContext context,
  UniversalData itemData, {
  String source = ZikrOpenSource.unknown,
}) async {
  Widget? routeToPush;
  String contentType = 'universal';
  switch (itemData.type) {
    case 0:
      contentType = 'zikr';
      UidTitleData uidTitleData = UidTitleData(itemData.uid, itemData.title);
      routeToPush = ZikrPage(uidTitleData, source: source);
      break;
    case 1:
      contentType = 'library';
      routeToPush = ChapterListPage(itemData.uid, itemData.title);
      break;
    case 2:
      contentType = 'live-streaming';
      routeToPush = VideoPlayer(
        LiveStreamingData(itemData.uid, itemData.title),
      );
      break;
    default:
  }
  if (contentType == 'library') {
    unawaited(
      AnalyticsService.libraryView(
        bookUid: itemData.uid,
        bookTitle: itemData.title,
      ),
    );
  } else if (contentType == 'live-streaming') {
    unawaited(
      AnalyticsService.streamView(title: itemData.title, link: itemData.uid),
    );
  }
  // Zikr is not logged here: ZikrPage logs its own view so the count is the
  // same whether the tap came from a list, the home grid, a shared link or a
  // link inside another zikr.
  if (routeToPush != null) {
    await pushPageRoute(context, routeToPush);
  }
}

/// Whether the phone already lets the app read its location, without ever
/// asking: an automatic refresh may fetch only then, since the permission
/// prompt follows an explicit tap (docs/DESIGN_SPEC.md, "First-run setup").
Future<bool> hasLocationPermission() async {
  try {
    final status = await Geolocator.checkPermission();
    return status == LocationPermission.whileInUse ||
        status == LocationPermission.always;
  } catch (e) {
    debugPrint('Could not read the location permission: $e');
    return false;
  }
}

Future<bool> initializeLocation({
  bool force = false,
  BuildContext? context,
}) async {
  // If we are not forcing a refresh and we already have lat/long, just return.
  if (!force && lat != null && long != null) {
    return true;
  }

  try {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      debugPrint("Location service is disabled");
      lastLocationFailure = LocationFailure.serviceDisabled;
      if (context != null && !kIsWeb) {
        _showLocationServiceDialog(context);
      }
      return false;
    }

    var permissionStatus = await Geolocator.checkPermission();
    // Only an explicit tap - one that passes context - may ask. An automatic
    // refresh (launch, resume, opening Qibla) never prompts: someone who
    // skipped the location step in setup has said no for now.
    if (permissionStatus == LocationPermission.denied && context != null) {
      permissionStatus = await Geolocator.requestPermission();
      unawaited(
        AnalyticsService.permissionResult('location', switch (permissionStatus) {
          LocationPermission.whileInUse ||
          LocationPermission.always => 'granted',
          LocationPermission.deniedForever => 'denied_forever',
          _ => 'denied',
        }),
      );
    }

    if (permissionStatus == LocationPermission.denied ||
        permissionStatus == LocationPermission.deniedForever ||
        permissionStatus == LocationPermission.unableToDetermine) {
      debugPrint("Location permission not granted: $permissionStatus");
      lastLocationFailure = permissionStatus == LocationPermission.deniedForever
          ? LocationFailure.permissionDeniedForever
          : LocationFailure.permissionDenied;
      if (context != null && !kIsWeb) {
        _showPermissionDeniedDialog(context, permissionStatus);
      }
      return false;
    }

    if (permissionStatus == LocationPermission.whileInUse ||
        permissionStatus == LocationPermission.always) {
      // Permission granted; fall through to fetch position.
    }

    // Use a time limit so we don't hang indefinitely on a cold/failing fetch,
    // and keep a last-known fix as a fallback when a fresh one can't be obtained.
    // getLastKnownPosition is unsupported on web, so skip it there.
    final Position? lastKnownPosition = kIsWeb
        ? null
        : await Geolocator.getLastKnownPosition();

    Position currentLocation;
    try {
      // Medium accuracy is a network/wifi fix rather than a GPS lock: it
      // returns in about a second instead of tens of seconds, and costs a
      // fraction of the battery. The precision it gives up is irrelevant here —
      // a few hundred metres moves any prayer time by well under a second.
      currentLocation = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 10),
        ),
      );
    } on TimeoutException catch (e) {
      if (lastKnownPosition != null) {
        debugPrint("Location request timed out; using last known position.");
        currentLocation = lastKnownPosition;
      } else {
        debugPrint("Location request timed out: $e");
        lastLocationFailure = LocationFailure.timeout;
        if (context != null && !kIsWeb) {
          _showLocationTimeoutDialog(context);
        }
        return false;
      }
    } catch (e) {
      if (lastKnownPosition != null) {
        debugPrint("Location fetch failed; using last known position: $e");
        currentLocation = lastKnownPosition;
      } else {
        debugPrint("Location fetch failed: $e");
        lastLocationFailure = LocationFailure.unknown;
        if (context != null && !kIsWeb) {
          _showLocationErrorDialog(context, e);
        }
        return false;
      }
    }
    lastLocationFailure = null;
    // A device clock ahead of ours would otherwise make a fix look permanently
    // fresh, so never accept a measurement timestamp from the future.
    final nowForFix = DateTime.now();
    final fixedAt = currentLocation.timestamp;
    lastLocationFixAt = fixedAt.isAfter(nowForFix) ? nowForFix : fixedAt;
    lat = currentLocation.latitude;
    long = currentLocation.longitude;
    applyHijriSighting();
    final locationChanged = hasPrayerScheduleLocationMoved();
    // Automatic's method goes by the country, which a move can change. The
    // city list it is read from is worth not holding the fix up for.
    if (locationChanged || !hasPrayerLocationCountry) {
      unawaited(refreshPrayerLocationCountry());
    }
    if (locationChanged) {
      needToSchedule = true;
    }
    await SP.prefs.setDouble("lat", lat!);
    await SP.prefs.setDouble("long", long!);

    await refreshLocationLabel();
    if (locationChanged && flutterLocalNotificationsPlugin != null && !kIsWeb) {
      await setUpNotifications();
      // Prayer-relative zikr reminders (e.g. "30 min after Maghrib") shift
      // with location exactly like Azan times do.
      await ZikrReminderService.instance.rescheduleAll();
      // So can the day an event falls on, in Automatic: the month starts
      // follow the crescent where the reader is.
      await EventNotificationService.instance.rescheduleAll();
    }
    // The prayer times in the phone's calendar move with the location too.
    if (locationChanged) unawaited(PrayerCalendarService.instance.refresh());
    return true;
  } catch (e) {
    debugPrint(e.toString());
    lastLocationFailure = LocationFailure.unknown;
    if (context != null && !kIsWeb) {
      _showLocationErrorDialog(context, e);
    }
    return false;
  }
}

/// The language the stored place name is written in. Absent for names
/// stored before names followed the app language, which were English.
const String cityLanguagePrefsKey = 'city_language';

/// The language the stored place name is in (see [cityLanguagePrefsKey]).
String get cityLabelLanguage =>
    SP.prefs.getString(cityLanguagePrefsKey) ?? 'en';

/// Renames the location [label], in the app language, without moving it:
/// a chosen city named again after the language changes.
Future<void> renameLocation(String label) async {
  if (city != label) needToSchedule = true;
  city = label;
  if (SP.isInitialized) {
    await SP.prefs.setString("city", label);
    await SP.prefs.setString(cityLanguagePrefsKey, L10n.current.localeName);
  }
}

/// Where the stored place name was given for: the fix it was geocoded for,
/// or the chosen city. Lets an offline fix tell whether that name still
/// fits (see [_nameFromCityList]). Absent for names stored before it was
/// recorded.
const String cityLabelLatKey = 'city_label_lat';
const String cityLabelLongKey = 'city_label_long';

/// How far a fix may be from where its stored name was given and still keep
/// it when the geocoder can't be reached: a geocoded name for this same spot
/// says more than the nearest big city of the bundled list.
const double cityLabelReuseRadiusKm = 10;

/// Stores [label] as the place name for [latitude], [longitude], in
/// [language]. Returns whether [city] changed.
Future<bool> _storeLocationLabel(
  String label, {
  required double latitude,
  required double longitude,
  required String language,
}) async {
  final changed = city != label;
  if (changed) {
    needToSchedule = true;
    city = label;
  }
  if (SP.isInitialized) {
    if (changed) await SP.prefs.setString("city", label);
    await SP.prefs.setString(cityLanguagePrefsKey, language);
    await SP.prefs.setDouble(cityLabelLatKey, latitude);
    await SP.prefs.setDouble(cityLabelLongKey, longitude);
  }
  return changed;
}

/// Names the current [lat], [long] by reverse-geocoding them, in the app
/// language: "کربلا" for an Urdu reader, "Karbala" for an English one.
/// Returns whether [city] changed.
///
/// The city label is cosmetic: prayer times are already correct regardless
/// of what the geocoder says. So every failure leaves the previous label in
/// place rather than degrading it — never coordinates, never a dialog. The
/// one exception is a geocoder that can't be reached at all: then the
/// nearest city of the bundled list names the fix, if the stored name is
/// for somewhere else (see [_nameFromCityList]).
Future<bool> refreshLocationLabel() async {
  final latitude = lat;
  final longitude = long;
  if (latitude == null || longitude == null) return false;
  final language = L10n.current.localeName;
  final http.Response response;
  try {
    response = await http
        .get(
          Uri.parse(
            "https://api.bigdatacloud.net/data/reverse-geocode-client?latitude=$latitude&longitude=$longitude&localityLanguage=$language",
          ),
        )
        // Bounded like every other network read on the startup path:
        // without it a stalled connection held up everything awaiting
        // this location refresh indefinitely.
        .timeout(const Duration(seconds: 8));
  } catch (e) {
    debugPrint("Could not reach the geocoder: $e");
    return _nameFromCityList(latitude, longitude, language);
  }
  if (response.statusCode != 200) {
    debugPrint("Geocode returned status ${response.statusCode}");
    return _nameFromCityList(latitude, longitude, language);
  }
  try {
    // The reader moved on while this was in flight; its answer is for a
    // place, or a language, no longer wanted.
    if (lat != latitude ||
        long != longitude ||
        L10n.current.localeName != language) {
      return false;
    }
    // Decoded as UTF-8 whatever the headers say: http falls back to Latin-1
    // without a charset, which would garble every name outside English.
    final data = jsonDecode(utf8.decode(response.bodyBytes));
    final resolvedCity = _geocodeLocality(data, language);
    final resolvedLabel =
        _validateGeocodeResult(data, resolvedCity) ??
        _validateGeocodeResult(data, _geocodeFallbackLabel(data));
    if (resolvedLabel == null) {
      debugPrint(
        "Geocode did not resolve a usable label ('$resolvedCity'); keeping ${city ?? 'no label'}.",
      );
      return false;
    }
    return await _storeLocationLabel(
      resolvedLabel,
      latitude: latitude,
      longitude: longitude,
      language: language,
    );
  } catch (e) {
    debugPrint("Error getting city: $e");
    return false;
  }
}

/// Names [latitude], [longitude] after the nearest city of the bundled list
/// ([CityRepository.nearest]), in [language], for a fix taken while the
/// geocoder can't be reached: without it the card went on showing the last
/// place's name, or "Your location" on a first run. Returns whether [city]
/// changed.
///
/// Only when the stored name doesn't fit: none yet, given for a place more
/// than [cityLabelReuseRadiusKm] away (or nobody knows where), or in another
/// language. A fitting one is a geocoded name for this spot, which says more
/// than the list's nearest big city. The next refresh made online asks the
/// geocoder again.
Future<bool> _nameFromCityList(
  double latitude,
  double longitude,
  String language,
) async {
  if (city != null && SP.isInitialized && cityLabelLanguage == language) {
    final labelLat = SP.prefs.getDouble(cityLabelLatKey);
    final labelLong = SP.prefs.getDouble(cityLabelLongKey);
    if (labelLat != null &&
        labelLong != null &&
        greatCircleDistanceKm(
              GeoPoint(labelLat, labelLong),
              GeoPoint(latitude, longitude),
            ) <=
            cityLabelReuseRadiusKm) {
      return false;
    }
  }
  try {
    final cities = CityRepository.instance;
    await cities.load();
    // The reader moved on while the list was loading.
    if (lat != latitude ||
        long != longitude ||
        L10n.current.localeName != language) {
      return false;
    }
    final nearest = cities.nearest(latitude, longitude);
    if (nearest == null) {
      debugPrint("No listed city near the fix; keeping ${city ?? 'no label'}.");
      return false;
    }
    return await _storeLocationLabel(
      nearest.name,
      latitude: latitude,
      longitude: longitude,
      language: language,
    );
  } catch (e) {
    debugPrint("Could not name the fix from the city list: $e");
    return false;
  }
}

/// The town a geocode response names, in [language] where it has it.
///
/// The geocoder falls back to English, field by field, where it has no name
/// in the language asked for, so a Gujarati reader in Karachi gets "Lyari
/// Town" as the locality but "કરાચી" as the city: outside English, the city
/// in the reader's own script beats a locality in Latin letters. Its names
/// come from Wikipedia titles, so a trailing "(city)" disambiguator ("سورت
/// (شہر)") is dropped too.
String? _geocodeLocality(Map<String, dynamic> data, String language) {
  String? field(String key) {
    final value = (data[key] ?? '').toString().trim();
    if (value.isEmpty) return null;
    final bare = value.replaceFirst(RegExp(r'\s*\([^()]*\)$'), '');
    return bare.isEmpty ? value : bare;
  }

  final locality = field('locality');
  final town = field('city');
  if (language != 'en' &&
      locality != null &&
      town != null &&
      _latinLetter.hasMatch(locality) &&
      !_latinLetter.hasMatch(town)) {
    return town;
  }
  return locality ?? town ?? field('principalSubdivision');
}

final RegExp _latinLetter = RegExp('[A-Za-z]');

/// Makes [latitude], [longitude] the prayer-times location, named [label],
/// with the same consequences a GPS fix has in [initializeLocation]: stored,
/// and the notification schedule and prayer-relative reminders rebuilt if the
/// place moved. Used for a city the reader chose by name.
Future<void> applyChosenPrayerLocation({
  required double latitude,
  required double longitude,
  required String label,
  String? countryCode,
}) async {
  lat = latitude;
  long = longitude;
  applyHijriSighting();
  lastLocationFailure = null;
  lastLocationFixAt = DateTime.now();
  final methodChanged = await setPrayerLocationCountry(
    countryCode ?? await countryForPrayerLocation(latitude, longitude),
  );
  if (updateCalendarTradition()) unawaited(applyCalendarTraditionChange());
  final locationChanged = hasPrayerScheduleLocationMoved() || methodChanged;
  if (locationChanged || city != label) needToSchedule = true;
  city = label;
  if (SP.isInitialized) {
    await SP.prefs.setDouble("lat", latitude);
    await SP.prefs.setDouble("long", longitude);
    await SP.prefs.setString("city", label);
    await SP.prefs.setString(cityLanguagePrefsKey, L10n.current.localeName);
    await SP.prefs.setDouble(cityLabelLatKey, latitude);
    await SP.prefs.setDouble(cityLabelLongKey, longitude);
  }
  if (locationChanged && flutterLocalNotificationsPlugin != null && !kIsWeb) {
    await setUpNotifications();
    await ZikrReminderService.instance.rescheduleAll();
    await EventNotificationService.instance.rescheduleAll();
  }
  if (locationChanged) unawaited(PrayerCalendarService.instance.refresh());
}

/// Reschedules what fires at a prayer time - the azan, and the reminders
/// and events tied to a prayer - and the times in the phone's calendar,
/// after the reader picks another
/// [prayerCalculationMethod]. Republishing the widgets is the caller's.
Future<void> reschedulePrayerTimeNotifications() async {
  // The prayer times in the phone's calendar are not notifications, but
  // move with the method all the same.
  unawaited(PrayerCalendarService.instance.refresh());
  if (flutterLocalNotificationsPlugin == null || kIsWeb) return;
  // The schedule's fingerprint carries every minute it fires at, so it would
  // be rebuilt at the next app open anyway; this does it now.
  await setUpNotifications();
  await ZikrReminderService.instance.rescheduleAll();
  await EventNotificationService.instance.rescheduleAll();
}

/// Brings the widgets and event notifications up to date after the
/// [calendarTradition] in effect changed: some events now fall on other days.
/// The Calendar page and Home's Coming up listen to it themselves.
Future<void> applyCalendarTraditionChange() async {
  try {
    await HomeScreenWidgetService.instance.publishCalendar();
  } catch (e) {
    debugPrint('Calendar tradition changed, but publishing it failed: $e');
  }
  if (flutterLocalNotificationsPlugin == null || kIsWeb) return;
  await EventNotificationService.instance.rescheduleAll();
}

/// How far from the nearest city of the bundled list a location may be
/// and still count as in its country, for Automatic's prayer method. The
/// list has only cities of 100,000+ people, so this is wider than the
/// distance a place is named by.
const double prayerCountryMaxDistanceKm = 300;

/// The country ([City.countryCode]) [latitude], [longitude] is in, as far
/// as the nearest big city tells; empty when none is near or the list
/// can't be read.
Future<String> countryForPrayerLocation(
  double latitude,
  double longitude,
) async {
  try {
    await CityRepository.instance.load();
    return CityRepository.instance
            .nearest(
              latitude,
              longitude,
              maxDistanceKm: prayerCountryMaxDistanceKm,
            )
            ?.countryCode ??
        '';
  } catch (e) {
    debugPrint('Could not tell the prayer location\'s country: $e');
    return '';
  }
}

/// Works out the country of the stored location for Automatic's prayer
/// method. If that changes the method, the times are rescheduled and
/// republished; with [announce] (an existing reader on the first launch
/// after the update), Home's prayer card also says so once.
Future<void> refreshPrayerLocationCountry({bool announce = false}) async {
  final latitude = lat, longitude = long;
  if (latitude == null || longitude == null) return;
  final changed = await setPrayerLocationCountry(
    await countryForPrayerLocation(latitude, longitude),
  );
  if (updateCalendarTradition()) unawaited(applyCalendarTraditionChange());
  if (!changed) return;
  if (announce && prayerCalculationMethodChoice == null) {
    await notePrayerMethodChangedOnUpdate();
  }
  try {
    await HomeScreenWidgetService.instance.publishAll();
  } catch (e) {
    debugPrint('Prayer method changed, but publishing it failed: $e');
  }
  await reschedulePrayerTimeNotifications();
}

/// A location stored before Automatic's prayer method existed has no
/// country yet: works it out, once.
Future<void> resolvePrayerLocationCountryOnLaunch({
  required bool freshInstall,
}) async {
  if (hasPrayerLocationCountry) return;
  await refreshPrayerLocationCountry(announce: !freshInstall);
}

/// Sanity-checks a reverse-geocode label before we show it.
///
/// The city name is display-only — prayer times are computed from lat/long, so
/// this guards a label, not a calculation, and it stays deliberately loose. A
/// two-letter `countryCode` means the coordinates landed in a real country,
/// which is what rules out the ocean fixes emulators produce at (0, 0). Nothing
/// more is required: demanding a populated `localityInfo.administrative` tree
/// on top of that rejected perfectly good names in city-states and small
/// territories, where the admin hierarchy is sparse.
String? _validateGeocodeResult(
  Map<String, dynamic> data,
  String? resolvedCity,
) {
  if (resolvedCity == null || resolvedCity.trim().isEmpty) return null;

  final trimmed = resolvedCity.trim();

  final countryCode = (data['countryCode'] ?? '')
      .toString()
      .trim()
      .toUpperCase();
  if (countryCode.length != 2) return null;

  if (RegExp(
    r'^\d+\.?\d*\s*[ns]\s*\d+\.?\d*\s*[ew]$',
    caseSensitive: false,
  ).hasMatch(trimmed)) {
    return null;
  }

  return trimmed;
}

/// Best readable label available from a geocode response when the primary
/// locality can't be used. Widens from the city outwards and gives up rather
/// than inventing something: returning null keeps whatever label we already
/// had, because a stale city name reads better than raw coordinates — and this
/// string is published to the home screen widget and watch complication.
String? _geocodeFallbackLabel(Map<String, dynamic> data) {
  for (final key in const [
    'locality',
    'city',
    'principalSubdivision',
    'countryName',
  ]) {
    final candidate = (data[key] ?? '').toString().trim();
    if (candidate.isNotEmpty) return candidate;
  }
  return null;
}

void _showLocationServiceDialog(BuildContext context) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        title: Text(L10n.current.locationServicesDisabledTitle),
        content: Text(L10n.current.locationServicesDisabledBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(L10n.current.commonCancel),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              await Geolocator.openLocationSettings();
            },
            child: Text(L10n.current.commonOpenSettings),
          ),
        ],
      );
    },
  );
}

void _showPermissionDeniedDialog(
  BuildContext context,
  LocationPermission status,
) {
  String message;
  if (status == LocationPermission.deniedForever) {
    message = L10n.current.locationPermissionDeniedForever;
  } else if (status == LocationPermission.unableToDetermine) {
    message = L10n.current.locationPermissionUnknown;
  } else {
    message = L10n.current.locationPermissionNeeded;
  }

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        title: Text(L10n.current.locationPermissionTitle),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(L10n.current.commonCancel),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              Geolocator.openAppSettings();
            },
            child: Text(L10n.current.commonOpenSettings),
          ),
        ],
      );
    },
  );
}

void _showLocationTimeoutDialog(BuildContext context) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        title: Text(L10n.current.locationTimeoutTitle),
        content: Text(L10n.current.locationTimeoutBody),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(MaterialLocalizations.of(dialogContext).okButtonLabel),
          ),
        ],
      );
    },
  );
}

void _showLocationErrorDialog(BuildContext context, dynamic error) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        title: Text(L10n.current.locationErrorTitle),
        content: Text(L10n.current.locationErrorBody(error.toString())),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(L10n.current.commonCancel),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              await Geolocator.openLocationSettings();
            },
            child: Text(L10n.current.commonOpenSettings),
          ),
        ],
      );
    },
  );
}

bool areAnyPrayerNotificationsEnabled(List<String> prayerNames) {
  return enabledPrayerNotificationCount(prayerNames) > 0;
}

/// Which of [prayerNames] currently raise a notification.
///
/// The shared source for anything that needs to say *which* prayers are on —
/// [enabledPrayerNotificationCount] included — so a subtitle listing them by
/// name and a count summing them can never disagree.
List<String> enabledPrayerNotificationNames(List<String> prayerNames) {
  if (!SP.isInitialized) return const [];
  return prayerNames
      .where(
        (prayerName) =>
            SP.prefs.getBool(notificationPreferenceKeyForPrayer(prayerName)) ==
            true,
      )
      .toList(growable: false);
}

int enabledPrayerNotificationCount(List<String> prayerNames) =>
    enabledPrayerNotificationNames(prayerNames).length;

int prayerNotificationScheduleDays(int enabledPrayerCount) {
  const defaultScheduleDays = 12;
  if (!Platform.isIOS || enabledPrayerCount <= 0) return defaultScheduleDays;

  // iOS keeps only the soonest 64 pending notifications and drops the rest.
  // Reserve one slot for the reminder, and the Islamic events' while they
  // are on - their notifications fire later than these, so they would be the
  // ones dropped.
  // Zikr reminders take slots too, and are the soonest of all.
  final maxIosPrayerNotifications =
      63 -
      EventNotificationService.iosReservedSlots -
      ZikrReminderService.iosReservedSlots;
  final iosDays = maxIosPrayerNotifications ~/ enabledPrayerCount;
  return iosDays.clamp(1, defaultScheduleDays).toInt();
}

Iterable<int> prayerNotificationIds({
  int days = _carriedOverDaySlot + 1,
  int prayerCount = 8,
}) sync* {
  for (int dayOffset = 0; dayOffset < days; dayOffset++) {
    for (int prayerIndex = 0; prayerIndex < prayerCount; prayerIndex++) {
      yield (100 * (prayerIndex + 1)) + dayOffset;
    }
  }
}

Future<void> cancelPrayerNotifications({bool includeReminder = true}) async {
  final plugin = flutterLocalNotificationsPlugin;
  if (plugin == null) return;

  final notificationIds = prayerNotificationIds().toList();
  if (includeReminder) {
    notificationIds.add(786);
  }

  await Future.wait(notificationIds.map((id) => plugin.cancel(id: id)));
  // Also the android_alarm_manager_plus alarms an older version armed under
  // these same ids, so an Azan can't play from both.
  await AzanPlaybackService.clearSchedule(legacyIds: notificationIds);
}

Future<void> setUpNotifications() async {
  debugPrint("Scheduling Azan Notifications");

  final plugin = flutterLocalNotificationsPlugin;
  if (plugin == null) return;
  await initializeNotificationTimeZone();
  await refreshLegacyAndroidPrayerNotificationChannelsIfNeeded();

  final prayerNames = getPrayerNotificationPrayerNames();
  final enabledPrayerCount = enabledPrayerNotificationCount(prayerNames);
  final scheduleDays = prayerNotificationScheduleDays(enabledPrayerCount);
  final scheduleFingerprint = buildPrayerNotificationScheduleFingerprint();

  await cancelPrayerNotifications();

  if (lat == null || long == null) {
    debugPrint("Skipping Azan notifications: location unavailable");
    await SP.prefs.remove(prayerNotificationScheduleFingerprintKey);
    await SP.prefs.remove(_scheduleAnchorLatKey);
    await SP.prefs.remove(_scheduleAnchorLongKey);
    return;
  }

  if (enabledPrayerCount == 0) {
    debugPrint("Skipping Azan notifications: all prayers disabled");
    await _storePrayerScheduleAnchor(scheduleFingerprint);
    return;
  }

  // Every route to an enabled prayer passes through here — the first-run
  // opt-in, the Settings switch, and a bell tapped on the prayer times card by
  // someone who declined at first run. Asking here means none of them can
  // schedule notifications the OS will silently drop. It costs nothing when
  // permission is already settled: neither platform re-prompts.
  await requestNotificationPermissions();

  DateTime now = DateTime.now();
  PrayerTime prayers = getPrayerTimeObject();
  final List<Future<AzanAlarm?>> schedulingTasks = [];
  for (final (:id, :entry) in upcomingPrayerNotifications(
    prayerTime: prayers,
    now: now,
    days: scheduleDays,
    latitude: lat!,
    longitude: long!,
  )) {
    schedulingTasks.add(
      schedulePrayerTimeNotification(
        id,
        entry.dateTime,
        entry.name,
        azaanId: getAzaanOptionForPrayer(entry.name).id,
      ),
    );
  }
  final azanAlarms = await Future.wait(schedulingTasks);
  // In one go, after every notification is in place: the native schedule is
  // replaced whole, so no alarm from an older schedule can outlive it. If it
  // can't be, the schedule isn't recorded as built, so the next launch
  // tries again rather than leaving the Azan silent.
  var azanScheduled = true;
  try {
    await AzanPlaybackService.replaceSchedule(azanAlarms.nonNulls.toList());
  } catch (e) {
    debugPrint('Could not schedule the Azan: $e');
    azanScheduled = false;
  }
  AndroidNotificationDetails androidPlatformChannelSpecifics =
      AndroidNotificationDetails(
        "general",
        L10n.current.notificationChannelGeneral,
      );
  DarwinNotificationDetails iOSPlatformChannelSpecifics =
      DarwinNotificationDetails();
  NotificationDetails platformChannelSpecifics = NotificationDetails(
    android: androidPlatformChannelSpecifics,
    iOS: iOSPlatformChannelSpecifics,
  );
  await plugin.zonedSchedule(
    id: 786,
    title: L10n.current.notificationReopenAppTitle,
    body: L10n.current.notificationReopenAppBody(scheduleDays),
    scheduledDate: tz.TZDateTime.now(tz.local)
        .add(Duration(days: scheduleDays - 1)),
    notificationDetails: platformChannelSpecifics,
    androidScheduleMode: AndroidScheduleMode.inexact,
    payload: now.add(Duration(days: scheduleDays - 1)).toIso8601String(),
  );
  if (azanScheduled) await _storePrayerScheduleAnchor(scheduleFingerprint);
}

/// Records what this schedule was built from: the fingerprint, and the position
/// that future moves are measured against.
Future<void> _storePrayerScheduleAnchor(String scheduleFingerprint) async {
  await SP.prefs.setString(
    prayerNotificationScheduleFingerprintKey,
    scheduleFingerprint,
  );
  if (lat != null && long != null) {
    await SP.prefs.setDouble(_scheduleAnchorLatKey, lat!);
    await SP.prefs.setDouble(_scheduleAnchorLongKey, long!);
  }
}

String _androidPrayerChannelId(AzaanOption azaan) {
  switch (azaan.id) {
    case 'takbir':
      return 'prayer_takbir_$_androidPrayerChannelVersion';
    case 'system_default':
      return 'prayer_system_default_$_androidPrayerChannelVersion';
    case 'silent':
      return 'prayer_silent_$_androidPrayerChannelVersion';
    case 'custom':
      // No longer keyed by the file (there is no longer a channel sound to
      // key at all - see _androidPrayerNotificationDetails), so every custom
      // choice shares this one channel instead of minting a new one per file.
      return 'prayer_custom_$_androidPrayerChannelVersion';
    case 'azaan':
    default:
      return 'prayer_full_azaan_$_androidPrayerChannelVersion';
  }
}

Future<void> refreshLegacyAndroidPrayerNotificationChannelsIfNeeded() async {
  if (!Platform.isAndroid || !SP.isInitialized) return;

  final previousMigration =
      SP.prefs.getInt(_androidPrayerChannelMigrationKey) ?? 0;
  if (previousMigration >= _androidPrayerChannelMigrationVersion) return;

  final androidImplementation = flutterLocalNotificationsPlugin
      ?.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();
  if (androidImplementation == null) return;

  final legacyChannelIds = <String>{
    'prayerTimes',
    'prayer_full_azaan_v1',
    'prayer_takbir_v1',
    'prayer_system_default_v1',
    // v2 -> v3: Full Azan's channel stopped carrying its own sound (the
    // audio now comes from AzanPlaybackService instead), which Android would
    // otherwise keep playing from the old channel's cached settings forever.
    'prayer_full_azaan_v2',
    'prayer_takbir_v2',
    'prayer_system_default_v2',
  };

  try {
    final channels = await androidImplementation.getNotificationChannels();
    for (final channel in channels ?? const <AndroidNotificationChannel>[]) {
      // Sweeps every per-file custom channel, current version included: a
      // device that already ran the build where Custom Audio still minted
      // one channel per file (before it shared the one fixed
      // prayer_custom_v3 channel below) would otherwise keep an orphaned
      // channel behind for each file it ever picked.
      if (channel.id.startsWith('prayer_custom_') &&
          channel.id != _androidPrayerChannelId(AzaanOptions.custom)) {
        legacyChannelIds.add(channel.id);
      }
    }

    for (final channelId in legacyChannelIds) {
      await androidImplementation.deleteNotificationChannel(
        channelId: channelId,
      );
    }

    await SP.prefs.setInt(
      _androidPrayerChannelMigrationKey,
      _androidPrayerChannelMigrationVersion,
    );
  } catch (e) {
    debugPrint('Unable to refresh Android prayer notification channels: $e');
  }
}

String _androidPrayerChannelName(AzaanOption azaan) {
  switch (azaan.id) {
    case 'takbir':
      return L10n.current.notificationChannelTakbir;
    case 'system_default':
      return L10n.current.notificationChannelSystemDefault;
    case 'silent':
      return L10n.current.notificationChannelSilent;
    case 'custom':
      return L10n.current.notificationChannelCustom;
    case 'azaan':
    default:
      return L10n.current.notificationChannelFullAzan;
  }
}

Future<AndroidNotificationDetails> _androidPrayerNotificationDetails(
  AzaanOption azaan, {
  String? prayerName,
}) async {
  if (azaan.id == 'silent') {
    return AndroidNotificationDetails(
      _androidPrayerChannelId(azaan),
      _androidPrayerChannelName(azaan),
      channelDescription: L10n.current.notificationChannelSilentDescription,
      importance: Importance.high,
      priority: Priority.high,
      playSound: false,
      enableVibration: false,
    );
  }

  // Full Azan and Custom Audio both get no channel sound of their own:
  // AzanPlaybackService plays the real file as app-controlled audio instead
  // (see schedulePrayerTimeNotification), so a notification-channel sound
  // here would just be a second, competing copy racing it - and the whole
  // reason for that separate player is that a channel sound cannot outlast a
  // phone unlock or another app's ping the way real playback can.
  //
  // That player can only start on its own from an exact alarm, though (see
  // azanPlaysAutomatically). Without one, these notifications fall back to
  // what iOS does: the Takbir clip as the notification's sound, and the full
  // recording once the reader taps it.
  azaan = androidNotificationSoundOption(
    azaan,
    playsAutomatically: azanPlaysAutomatically(),
  );
  final playsViaAzanPlaybackService = azanUsesPlaybackService(azaan);

  AndroidNotificationSound? sound;
  final androidFile = azaan.androidFile;
  if (!playsViaAzanPlaybackService && androidFile != null) {
    sound = RawResourceAndroidNotificationSound(androidFile);
  }

  return AndroidNotificationDetails(
    _androidPrayerChannelId(azaan),
    _androidPrayerChannelName(azaan),
    channelDescription: L10n.current.notificationChannelDescription,
    importance: Importance.max,
    priority: Priority.high,
    sound: playsViaAzanPlaybackService ? null : sound,
    playSound: !playsViaAzanPlaybackService,
    enableVibration: true,
  );
}

DarwinNotificationDetails _iosPrayerNotificationDetails(AzaanOption azaan) {
  if (azaan.id == 'silent') {
    return const DarwinNotificationDetails(presentSound: false);
  }
  if (azaan.id == 'system_default' || azaan.id == 'custom') {
    return DarwinNotificationDetails();
  }

  // Full Azan runs well past the ~30 seconds Apple allows a notification
  // sound to play before it silently falls back to the default system tone
  // (see handlePrayerNotificationResponse) - so on iOS its notification
  // always carries the Takbir Only clip instead, the same one that option
  // plays, rather than a sound of its own. The full recording still plays in
  // full once the user taps in; this is only about what they hear the
  // instant the notification itself arrives.
  return DarwinNotificationDetails(sound: AzaanOptions.takbir.iosFile);
}

Future<NotificationDetails> prayerNotificationDetails(
  AzaanOption azaan, {
  String? prayerName,
}) async {
  return NotificationDetails(
    android: Platform.isAndroid
        ? await _androidPrayerNotificationDetails(azaan, prayerName: prayerName)
        : null,
    iOS: Platform.isIOS ? _iosPrayerNotificationDetails(azaan) : null,
  );
}

/// The text under a prayer notification's title.
///
/// On iOS the Full Azan notification only carries the short Takbir clip (see
/// _iosPrayerNotificationDetails) and the full recording starts from a tap on
/// it, so the banner has to say so - nothing else on it does.
/// "05:12 AM : Fajr", in the app language: the time as intl writes it there
/// and the prayer's translated name.
String prayerNotificationTitle(DateTime dateTime, String prayerName) =>
    '${DateFormat('hh:mm a').format(dateTime)} : '
    '${localizedPrayerName(prayerName)}';

String prayerNotificationBody(
  String prayerName,
  AzaanOption azaan, {
  bool? isIOS,
  bool? playsAutomatically,
}) {
  final body = L10n.current.notificationPrayerTime(
    localizedPrayerName(prayerName).toLowerCase(),
  );
  final onIOS = isIOS ?? (!kIsWeb && Platform.isIOS);
  final autoplays = playsAutomatically ?? (!onIOS && azanPlaysAutomatically());
  if (autoplays || !azanUsesPlaybackService(azaan)) return body;
  return azaan.id == AzaanOptions.custom.id
      ? L10n.current.notificationTapToPlayCustom(body)
      : L10n.current.notificationTapToPlayAzan(body);
}

/// Whether [azaan] is played by AzanPlaybackService rather than as the
/// notification's own sound.
bool azanUsesPlaybackService(AzaanOption azaan) =>
    azaan.id == AzaanOptions.azaan.id || azaan.id == AzaanOptions.custom.id;

/// The option whose sound an Android prayer notification for [azaan] should
/// carry: Full Azan and Custom Audio fall back to the Takbir clip when they
/// can't start by themselves (see [azanPlaysAutomatically]), rather than
/// leaving a notification that was only ever meant to be silent alongside
/// the real player.
AzaanOption androidNotificationSoundOption(
  AzaanOption azaan, {
  required bool playsAutomatically,
}) => azanUsesPlaybackService(azaan) && !playsAutomatically
    ? AzaanOptions.takbir
    : azaan;

/// Whether Full Azan / Custom Audio can start by itself at prayer time.
///
/// Only on Android, and only with exact alarms: from an inexact alarm,
/// Android 12+ refuses to start the playback's foreground service - and
/// throws doing it, in the background. Everywhere else the full recording
/// starts from a tap on the notification (handlePrayerNotificationResponse).
bool azanPlaysAutomatically() =>
    !kIsWeb && Platform.isAndroid && canScheduleExactPrayerNotifications;

/// Schedules one prayer's notification, and returns the Azan alarm that
/// should play with it, if any - setUpNotifications hands those to Android
/// all at once.
Future<AzanAlarm?> schedulePrayerTimeNotification(
  int id,
  DateTime dateTime,
  String prayerName, {
  String? azaanId,
}) async {
  if (dateTime.difference(DateTime.now()).isNegative) return null;
  if (SP.prefs.getBool(notificationPreferenceKeyForPrayer(prayerName)) ==
      true) {
    final azaan = azaanId != null
        ? resolveAzaanOptionForCurrentPlatform(azaanId)
        : getSelectedAzaan();

    final platformChannelSpecifics = await prayerNotificationDetails(
      azaan,
      prayerName: prayerName,
    );

    await flutterLocalNotificationsPlugin?.zonedSchedule(
      id: id,
      scheduledDate: tz.TZDateTime.from(dateTime, tz.local),
      notificationDetails: platformChannelSpecifics,
      androidScheduleMode: canScheduleExactPrayerNotifications
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
      title: prayerNotificationTitle(dateTime, prayerName),
      body: prayerNotificationBody(prayerName, azaan),
      payload: dateTime.toIso8601String(),
    );

    // Android with exact alarms only: the notification above is then silent
    // for Full Azan and Custom Audio (see _androidPrayerNotificationDetails),
    // so this alarm is what actually plays them, as real app-controlled audio
    // that survives being backgrounded rather than a notification sound any
    // other ping can cut off. Everywhere else - iOS, which has no background
    // trigger, and Android without exact alarms (see azanPlaysAutomatically)
    // - the notification carries the Takbir clip and full playback starts
    // from a tap on it instead (see handlePrayerNotificationResponse); Custom
    // Audio isn't offered on iOS at all (see
    // isAzaanOptionAvailableOnCurrentPlatform).
    if (azanUsesPlaybackService(azaan) && azanPlaysAutomatically()) {
      return AzanAlarm(
        id: id,
        fireTime: dateTime,
        prayerName: prayerName,
        customFilePath: azaan.id == AzaanOptions.custom.id
            ? _customAudioPathForPlayback(prayerName)
            : null,
      );
    }
    return null;
  }
  await flutterLocalNotificationsPlugin?.cancel(id: id);
  return null;
}

/// The custom audio file a Full-Azan-or-Custom-Audio notification should
/// play through AzanPlaybackService, mirroring the same "own file, or follow
/// the app default" resolution [getCustomAudioFilePathForPrayer] already
/// does. Null (nothing recorded to play) is handled by AzanPlaybackService
/// itself, the same way a missing custom file has always degraded here.
String? _customAudioPathForPlayback(String? prayerName) {
  return prayerName != null
      ? getCustomAudioFilePathForPrayer(prayerName)
      : getCustomAudioFilePath();
}

/// Which prayer a scheduled prayer-time notification's id was built for -
/// the inverse of the `(100 * (prayerIndex + 1)) + dayOffset` scheme
/// [setUpNotifications] assigns ids with. Used to work out, when a
/// notification is tapped, which prayer (and so which Azan preference) it
/// was for.
String? prayerNameForNotificationId(int id) {
  final dayOffset = id % 100;
  // The reminder notification (id 786) and the test notification (id 999)
  // both sit inside the same (100 * (prayerIndex + 1)) + dayOffset range as
  // real prayer ids and would otherwise decode to whichever prayer happens
  // to occupy that slot. Real schedules never run a month out, so a
  // generously-bounded dayOffset is enough to tell them apart without
  // hardcoding those two ids specifically.
  if (dayOffset >= 31) return null;

  final prayerNames = getPrayerNotificationPrayerNames();
  final prayerIndex = (id ~/ 100) - 1;
  if (prayerIndex < 0 || prayerIndex >= prayerNames.length) return null;
  return prayerNames[prayerIndex];
}

/// Whether a tapped notification was a zikr reminder rather than a prayer
/// notification - the one kind that needs the zikr index loaded first.
bool isZikrReminderNotificationResponse(NotificationResponse response) =>
    response.payload?.startsWith(ZikrReminderService.payloadPrefix) ?? false;

/// Which of the app's notifications [response] was, for analytics.
@visibleForTesting
String notificationKind(NotificationResponse response) {
  if (isZikrReminderNotificationResponse(response)) return 'zikr_reminder';
  if (EventNotificationService.eventDateOfPayload(response.payload) != null) {
    return 'event';
  }
  final id = response.id;
  return id != null && prayerNameForNotificationId(id) != null
      ? 'prayer'
      : 'other';
}

/// Starts the full Azan when a tapped notification was for a prayer whose
/// chosen sound is Full Azan or Custom Audio.
///
/// This is iOS's only trigger for full-length Full-Azan playback: the
/// platform has no background alarm equivalent to Android's, so its
/// notification sound stays capped at the ~30 seconds Apple allows, and this
/// is what plays the rest once the user actually opens it (Custom Audio
/// isn't offered on iOS at all). On Android it doubles as a way to replay an
/// Azan that already finished.
///
/// Shared by the foreground callback and
/// [handlePrayerNotificationResponseBackground] - flutter_local_notifications
/// invokes whichever one matches where the tap arrived.
Future<void> handlePrayerNotificationResponse(
  NotificationResponse response,
) async {
  // The same tap can arrive twice: from the plugin's callback and from the
  // check Home runs on every resume (see handleNotificationThatOpenedApp).
  // Once is enough - and a later resume must not replay an Azan the reader
  // has already stopped.
  if (!markNotificationTapHandled(response)) return;
  // A no-op in the background isolate, which has no Firebase.
  unawaited(AnalyticsService.notificationOpened(notificationKind(response)));
  if (isZikrReminderNotificationResponse(response)) {
    await _openZikrReminderNotification(
      response.payload!.substring(ZikrReminderService.payloadPrefix.length),
    );
    return;
  }
  final eventDate = EventNotificationService.eventDateOfPayload(
    response.payload,
  );
  if (eventDate != null) {
    // The Calendar on the event's day, with its events shown in full. No
    // navigator from the background isolate: the launch path in Home picks
    // the tap up again once the app is up.
    final navigator = appNavigatorKey.currentState;
    if (navigator == null) return;
    navigator.popUntil((route) => route.isFirst);
    pushRootPageRoute(CalendarPage(initialDate: eventDate));
    return;
  }

  final id = response.id;
  if (id == null) return;
  final prayerName = prayerNameForNotificationId(id);
  if (prayerName == null) return;

  // Tapping a prayer notification while the app is already running (the
  // common case: backgrounded, not terminated) resumes it on whatever
  // screen it was left on, not the home page - and the Full Azan banner
  // and stop control only live on the home page's Scaffold (see
  // AzanPlayingBanner). Without this, a reader who tapped the notification
  // to silence the Azan had to manually navigate back to home first. A
  // terminated-app launch already lands on home for free, so this is a
  // no-op there. No-op too from the background isolate
  // (handlePrayerNotificationResponseBackground) - there is no navigator
  // attached to appNavigatorKey outside the main isolate.
  appNavigatorKey.currentState?.popUntil((route) => route.isFirst);

  final azaan = getAzaanOptionForPrayer(prayerName);
  if (azaan.id != AzaanOptions.azaan.id && azaan.id != AzaanOptions.custom.id) {
    return;
  }
  await AzanPlaybackService.playNow(
    prayerName: prayerName,
    customFilePath: azaan.id == AzaanOptions.custom.id
        ? _customAudioPathForPlayback(prayerName)
        : null,
  );
}

/// Notification taps this isolate has acted on, by id and payload: a prayer
/// notification's payload is its own date and time, a reminder's its id.
final Set<String> _handledNotificationTaps = {};

/// Records [response] as acted on, and says whether it is the first time.
@visibleForTesting
bool markNotificationTapHandled(NotificationResponse response) {
  if (response.id == null) return true;
  return _handledNotificationTaps.add(
    '${response.id}|${response.payload}|${response.actionId}',
  );
}

/// Acts on the notification tap that opened the app, when it was never
/// passed on to Dart.
///
/// Android: MainActivity reuses the Flutter engine audio_service keeps alive
/// (AudioServiceActivity), so once Back has closed the screen the app itself
/// can keep running without one. A notification tap then opens a new screen
/// on that same running app: Home's start-up, which reads the tap that
/// launched the app, ran long ago, and flutter_local_notifications passes a
/// tap that opens a screen to neither of its callbacks - so the Azan never
/// started, and a zikr reminder never opened its zikr.
///
/// iOS: the plugin keeps a tap that arrives before initialize() for the
/// launch details only - including one that reaches it just after Home's
/// first read.
///
/// Home calls this as start-up begins, again once the plugin is up, and on
/// every resume; a tap already acted on is skipped.
Future<void> handleNotificationThatOpenedApp() async {
  if (kIsWeb || !(Platform.isAndroid || Platform.isIOS)) return;
  final NotificationAppLaunchDetails? details;
  try {
    details = await FlutterLocalNotificationsPlugin()
        .getNotificationAppLaunchDetails();
  } catch (e) {
    debugPrint('Could not read the notification that opened the app: $e');
    return;
  }
  final response = details?.notificationResponse;
  if (details?.didNotificationLaunchApp != true || response == null) return;
  await handlePrayerNotificationResponse(response);
}

/// Opens what a tapped zikr reminder notification was for: the linked zikr
/// itself when it was created by picking one from the library, or just the
/// app's home page for a free-text reminder with nothing to open directly.
///
/// Meant only for the main isolate (a foreground tap, or the
/// launched-from-terminated path in home_page.dart that runs once the app is
/// up, both after `SP.init()`) - [appNavigatorKey] has no navigator attached
/// from the background isolate [handlePrayerNotificationResponseBackground]
/// can run in, and that isolate never called `SP.init()` either, so this
/// bails out on the same `SP.isInitialized` guard the rest of this file uses
/// rather than crashing on the unguarded `SP.prefs` read underneath.
Future<void> _openZikrReminderNotification(String reminderId) async {
  if (!SP.isInitialized) return;
  final reminder = await ZikrReminderService.instance.byId(reminderId);
  if (reminder == null) return;

  final zikrUid = reminder.zikrUid;
  // A zikr folded into another since goes by the title of the one that
  // replaced it, which is what the reader opens for it.
  final title = zikrUid == null
      ? null
      : items[zikrUid] ?? items[retiredZikrRedirects[zikrUid]?.targetUid];
  if (zikrUid != null && title is String && title.isNotEmpty) {
    pushRootPageRoute(
      ZikrPage(UidTitleData(zikrUid, title), source: ZikrOpenSource.reminder),
    );
    return;
  }

  // The home page is already the navigator's root route - just surface it
  // rather than pushing the reminders list on top of it.
  appNavigatorKey.currentState?.popUntil((route) => route.isFirst);
}

/// Background-isolate counterpart of [handlePrayerNotificationResponse], for
/// a tap that arrives while the app process isn't already running.
/// flutter_local_notifications requires this to be a distinct top-level
/// function carrying this pragma.
@pragma('vm:entry-point')
void handlePrayerNotificationResponseBackground(NotificationResponse response) {
  handlePrayerNotificationResponse(response);
}

/// Which azaan a preview should actually play.
///
/// [azaanId] is always the sound the caller is trying to preview and wins
/// whenever it is given - the sound picker passes one for every concrete
/// option, including when previewing a per-prayer sound that differs from
/// what that prayer is actually configured to play. [prayerName] alone (no
/// azaanId) is what a real prayer notification's own preview - one with
/// nothing explicit chosen - resolves through instead. Putting prayerName
/// first used to mean every preview in the per-prayer picker ignored the
/// tapped option and played whatever that prayer was already set to - e.g.
/// tapping "preview" on System Default would play a Full Azan the prayer
/// happened to have saved.
AzaanOption azaanOptionForPreview({String? azaanId, String? prayerName}) {
  if (azaanId != null) return resolveAzaanOptionForCurrentPlatform(azaanId);
  if (prayerName != null) return getAzaanOptionForPrayer(prayerName);
  return getSelectedAzaan();
}

/// Plays a sample of a prayer sound, in the app.
///
/// [prayerName] makes it preview what that prayer will actually sound like —
/// its own override, or the default it is following. Without it the test could
/// only ever play the global sound, which is the one thing a user who has just
/// set a per-prayer sound is not trying to check.
///
/// Takbir, Full Azan and Custom Audio play straight through
/// AzanPlaybackService rather than as a test notification's sound. That used
/// to be scheduled two seconds out, and on Android without exact alarms an
/// inexact two-second alarm can arrive minutes late - so tapping Preview on
/// Takbir Only played nothing. Only System Default, whose sound is whatever
/// the device plays for a notification, still posts one.
Future<void> previewPrayerSound(
  FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin, {
  String? azaanId,
  String? prayerName,
}) async {
  final azaan = azaanOptionForPreview(azaanId: azaanId, prayerName: prayerName);
  final playbackName = prayerName ?? 'Prayer';

  switch (azaan.id) {
    case 'silent':
      return;
    case 'takbir':
      await AzanPlaybackService.playTakbir(prayerName: playbackName);
      return;
    case 'azaan':
    case 'custom':
      await AzanPlaybackService.playNow(
        prayerName: playbackName,
        customFilePath: azaan.id == AzaanOptions.custom.id
            ? _customAudioPathForPlayback(prayerName)
            : null,
      );
      return;
  }

  await flutterLocalNotificationsPlugin.show(
    id: 999,
    title: L10n.current.notificationTestTitle,
    body: L10n.current.notificationTestBody,
    notificationDetails: await prayerNotificationDetails(
      azaan,
      prayerName: prayerName,
    ),
  );
}

/// The one spelling every per-prayer preference key is built from.
///
/// Zuhr and Dhuhr are the same prayer under two names, and the stored key has
/// always been the Dhuhr one. Centralised so the three key builders below
/// cannot drift apart.
String _normalizedPrayerKeyName(String prayerName) {
  final normalizedName = prayerName.trim().toLowerCase();
  if (normalizedName == 'dhuhr' || normalizedName == 'zuhr') return 'dhuhr';
  return normalizedName;
}

String notificationPreferenceKeyForPrayer(String prayerName) {
  return '${_normalizedPrayerKeyName(prayerName)}_notification';
}

String soundPreferenceKeyForPrayer(String prayerName) {
  return '${_normalizedPrayerKeyName(prayerName)}_notification_sound';
}

/// Where one prayer's own custom audio file is recorded.
///
/// Custom audio used to be global-only — a single file and a single pointer to
/// it — so a per-prayer "custom" choice had nothing of its own to name and was
/// made to fall back to the app default. Each prayer now owns a path.
String customAudioPathKeyForPrayer(String prayerName) {
  return '${_normalizedPrayerKeyName(prayerName)}_notification_sound_custom_path';
}

/// Returns the effective azaan option for a specific prayer time.
/// Defaults to global [getSelectedAzaan()] if not set or if set to 'app_default'.
AzaanOption getAzaanOptionForPrayer(String prayerName) {
  if (!SP.isInitialized) return getSelectedAzaan();
  final key = soundPreferenceKeyForPrayer(prayerName);
  final soundId = SP.prefs.getString(key);
  if (soundId == null || soundId.isEmpty || soundId == 'app_default') {
    return getSelectedAzaan();
  }
  final resolved = resolveAzaanOptionForCurrentPlatform(soundId);
  // A per-prayer custom choice is honoured only while a file is still recorded
  // for it. With nothing to point at there is no sound to play, so fall back
  // to the app default rather than scheduling a silent notification.
  if (resolved.isCustom) {
    final path = getCustomAudioFilePathForPrayer(prayerName);
    if (path == null || path.isEmpty) return getSelectedAzaan();
  }
  return resolved;
}

/// The custom audio file a given prayer should actually play, if any.
///
/// A prayer following the app default inherits whatever the global preference
/// points at; a prayer that chose custom for itself uses its own file.
String? getCustomAudioFilePathForPrayer(String prayerName) {
  if (!SP.isInitialized) return null;
  final soundId = SP.prefs.getString(soundPreferenceKeyForPrayer(prayerName));
  if (soundId == null || soundId.isEmpty || soundId == 'app_default') {
    return getCustomAudioFilePath();
  }
  if (soundId != 'custom') return null;

  final path = SP.prefs.getString(customAudioPathKeyForPrayer(prayerName));
  return (path == null || path.isEmpty) ? null : path;
}

/// Records the custom audio file for one prayer.
Future<void> saveCustomAudioFilePathForPrayer(
  String prayerName,
  String filePath,
) async {
  if (!SP.isInitialized) return;
  await SP.prefs.setString(customAudioPathKeyForPrayer(prayerName), filePath);
}

/// Returns true if this specific prayer has a custom sound chosen,
/// rather than following the app's global notification sound.
bool hasCustomAzaanPreferenceForPrayer(String prayerName) {
  if (!SP.isInitialized) return false;
  final key = soundPreferenceKeyForPrayer(prayerName);
  final soundId = SP.prefs.getString(key);
  return soundId != null && soundId.isNotEmpty && soundId != 'app_default';
}

/// Saves the sound preference for a specific prayer time.
/// Pass 'app_default' to reset to following the global setting.
Future<void> saveAzaanPreferenceForPrayer(
  String prayerName,
  String soundId,
) async {
  if (!SP.isInitialized) return;
  final key = soundPreferenceKeyForPrayer(prayerName);
  if (soundId == 'app_default') {
    await SP.prefs.remove(key);
  } else {
    await SP.prefs.setString(key, soundId);
  }
}

Future<FlutterLocalNotificationsPlugin>? _notificationsPluginSetup;

/// Creates and initializes [flutterLocalNotificationsPlugin], once: Home's
/// start-up and first-run setup's Azan step (which runs before Home) both
/// need it. Null on the web.
///
/// Asks for no permission: on iOS the plugin would otherwise put the
/// notification prompt up the moment it starts. [requestNotificationPermissions]
/// asks, and only for someone who has turned on azan or a reminder.
Future<FlutterLocalNotificationsPlugin?> ensureNotificationsPlugin() async {
  if (kIsWeb) return null;
  return _notificationsPluginSetup ??=
      () async {
        final plugin = FlutterLocalNotificationsPlugin();
        await plugin.initialize(
          settings: const InitializationSettings(
            android: AndroidInitializationSettings('ic_notification'),
            iOS: DarwinInitializationSettings(
              requestAlertPermission: false,
              requestBadgePermission: false,
              requestSoundPermission: false,
            ),
          ),
          onDidReceiveNotificationResponse: handlePrayerNotificationResponse,
          onDidReceiveBackgroundNotificationResponse:
              handlePrayerNotificationResponseBackground,
        );
        flutterLocalNotificationsPlugin = plugin;
        return plugin;
      }()
      // A failed start is tried again by the next caller, not remembered.
      .catchError((Object error) {
        _notificationsPluginSetup = null;
        throw error;
      });
}

/// Asks the OS for permission to post notifications.
///
/// Only for someone with something to be notified about - azan or a zikr
/// reminder - so never on a bare launch: see [AzaanOptInService]. Setup's
/// Azan step and the Settings switch come through here when azan is turned
/// on, as do [setUpNotifications] and the reminders' rescheduling.
Future<void> requestNotificationPermissions() async {
  if (flutterLocalNotificationsPlugin == null) return;

  final iosImplementation = flutterLocalNotificationsPlugin
      ?.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin
      >();
  final iosAllowed = await iosImplementation?.requestPermissions(
    alert: true,
    badge: true,
    sound: true,
  );

  final androidImplementation = flutterLocalNotificationsPlugin
      ?.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();
  final androidAllowed = await androidImplementation
      ?.requestNotificationsPermission();

  final allowed = iosAllowed ?? androidAllowed;
  if (allowed == null) return;
  AnalyticsUserProperties.setPermissions(notifications: allowed);
  unawaited(
    AnalyticsService.permissionResult(
      'notifications',
      allowed ? 'granted' : 'denied',
    ),
  );
}

Future<bool> requestExactPrayerAlarmPermissionIfNeeded() async {
  final androidImplementation = flutterLocalNotificationsPlugin
      ?.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();
  if (androidImplementation == null) {
    return canScheduleExactPrayerNotifications;
  }

  canScheduleExactPrayerNotifications =
      await androidImplementation.canScheduleExactNotifications() ?? false;
  if (canScheduleExactPrayerNotifications) {
    return true;
  }

  canScheduleExactPrayerNotifications =
      await androidImplementation.requestExactAlarmsPermission() ?? false;
  AnalyticsUserProperties.setPermissions(
    exactAlarms: canScheduleExactPrayerNotifications,
  );
  unawaited(
    AnalyticsService.permissionResult(
      'exact_alarms',
      canScheduleExactPrayerNotifications ? 'granted' : 'denied',
    ),
  );
  return canScheduleExactPrayerNotifications;
}

Future<bool> refreshExactPrayerAlarmPermissionStatus() async {
  final androidImplementation = flutterLocalNotificationsPlugin
      ?.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();
  if (androidImplementation == null) {
    return canScheduleExactPrayerNotifications;
  }

  canScheduleExactPrayerNotifications =
      await androidImplementation.canScheduleExactNotifications() ?? false;
  return canScheduleExactPrayerNotifications;
}

/// Get the currently selected azaan option
AzaanOption getSelectedAzaan() {
  if (!SP.isInitialized) return resolveAzaanOptionForCurrentPlatform(null);

  return resolveAzaanOptionForCurrentPlatform(
    SP.prefs.getString(azaanPreferenceKey),
  );
}

/// Get custom audio file path (if user selected custom)
String? getCustomAudioFilePath() {
  if (!SP.isInitialized) return null;

  final azaanId = SP.prefs.getString(azaanPreferenceKey);
  if (azaanId == 'custom') {
    return SP.prefs.getString(azaanCustomFilePathKey);
  }
  return null;
}

/// Save the user's azaan preference
Future<void> saveAzaanPreference(String azaanId) async {
  await SP.prefs.setString(
    azaanPreferenceKey,
    resolveAzaanPreferenceIdForCurrentPlatform(azaanId),
  );
  unawaited(
    AnalyticsService.feature(
      'azaan_selected',
      label: 'Azaan changed',
      // The name GA4 has registered as a custom dimension.
      parameters: {'azaan': azaanId},
    ),
  );
}

/// Copies a just-picked custom audio file somewhere it will last, and returns
/// the copy's path.
///
/// file_picker hands back a copy in the app's cache directory, which Android
/// is free to clear whenever storage runs low - and a prayer notification for
/// Custom Audio is deliberately silent, relying on that file to make any
/// sound at all. [scope] is the prayer name, or 'default' for the app-wide
/// choice; each scope keeps only its latest file.
///
/// The copy keeps the picked file's own name, since that is what Settings
/// shows, inside a fresh timestamped folder so the path still changes with
/// every pick - which is what [saveCustomAudioFilePath] keys its cached
/// notification sound on.
Future<String> keepCustomAudioFile(File picked, {required String scope}) async {
  final scopeDir = Directory(
    '${(await getApplicationSupportDirectory()).path}/custom_azan/'
    '${scope.replaceAll(RegExp(r'[^A-Za-z0-9]'), '_')}',
  );
  final pickDir = Directory(
    '${scopeDir.path}/${DateTime.now().millisecondsSinceEpoch}',
  );
  await pickDir.create(recursive: true);
  final kept = await picked.copy(
    '${pickDir.path}/${picked.path.split('/').last}',
  );

  await for (final entity in scopeDir.list()) {
    if (entity.path != pickDir.path) {
      await entity.delete(recursive: true);
    }
  }
  return kept.path;
}

/// Save custom audio file path
Future<void> saveCustomAudioFilePath(String filePath) async {
  final previousPath = SP.prefs.getString(azaanCustomFilePathKey);
  await SP.prefs.setString(azaanCustomFilePathKey, filePath);
  if (previousPath != filePath) {
    await SP.prefs.remove(_azaanCustomNotificationUriKey);
    await SP.prefs.remove(_azaanCustomNotificationSourcePathKey);
  }
}

AppBar getAppBar() {
  return AppBar(title: Text(appName));
}

Future<void> trackScreen(String screenName, {bool deferOnWeb = false}) {
  // Screens call this unawaited from initState, so the missing-Firebase guard
  // and the swallowed failures both live in AnalyticsService — no app, no
  // analytics, rather than an unhandled async error taking the screen down.
  return AnalyticsService.screen(screenName, deferOnWeb: deferOnWeb);
}

// Platform-aware route push that supports back navigation
Future<T?> pushPageRoute<T>(BuildContext context, Widget page) {
  return Navigator.push<T>(context, _pageRouteFor(page));
}

/// Swaps the current route for [page] instead of stacking it, so stepping
/// through a sequence (surah to surah, juz to juz) does not leave a back stack
/// as long as the reading.
Future<T?> replacePageRoute<T>(BuildContext context, Widget page) {
  return Navigator.pushReplacement<T, Object?>(context, _pageRouteFor(page));
}

Future<T?>? pushRootPageRoute<T>(Widget page) {
  final navigator = appNavigatorKey.currentState;
  if (navigator == null) return null;
  return navigator.push<T>(_pageRouteFor(page));
}

PageRoute<T> _pageRouteFor<T>(Widget page) {
  return kIsWeb
      ? MaterialPageRoute<T>(builder: (context) => page)
      : CupertinoPageRoute<T>(builder: (context) => page);
}
