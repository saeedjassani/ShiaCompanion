import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../constants.dart';
import 'azaan_opt_in_service.dart';
import 'azan_playback_service.dart';
import 'event_notification_service.dart';
import 'home_screen_widget_service.dart';
import 'prayer_calendar_service.dart';
import 'zikr_reminder_service.dart';

/// Brings everything the app plans days ahead back up to date: the Azan and
/// its notifications, zikr reminders, event notifications, the phone's
/// calendar and the home screen widgets.
///
/// Each only reaches so far ahead - the Azan twelve days at most, the widgets
/// eight - so this runs at every launch, on the first return to the app on a
/// later day (a phone can keep the app alive for weeks without a launch), and
/// after an account's own prayer settings arrive.
class ScheduleRefreshService {
  const ScheduleRefreshService._();

  static Future<void> _queue = Future.value();
  static DateTime? _lastRefreshed;

  /// Runs after any refresh already under way rather than beside it: both
  /// cancel and rebuild the same notifications.
  static Future<void> refresh() {
    _lastRefreshed = DateTime.now();
    final refresh = _queue.then((_) => _refresh());
    _queue = refresh.catchError((Object _) {});
    return refresh;
  }

  /// Refreshes if the last one was on an earlier day. Before the launch's own
  /// refresh there is nothing to do: that one is still coming.
  static Future<void> refreshIfNewDay() async {
    if (!isDueAgain(_lastRefreshed, DateTime.now())) return;
    await refresh();
  }

  @visibleForTesting
  static bool isDueAgain(DateTime? last, DateTime now) =>
      last != null &&
      (last.year != now.year || last.month != now.month || last.day != now.day);

  static Future<void> _refresh() async {
    if (!kIsWeb) {
      try {
        await _refreshNotifications();
      } catch (error) {
        // The widgets, and whatever the caller does next, don't depend on it.
        debugPrint('Unable to refresh notification schedules: $error');
      }
    }
    await HomeScreenWidgetService.instance.publishAll();
  }

  static Future<void> _refreshNotifications() async {
    await initializeNotificationTimeZone();
    await ensureNotificationsPlugin();
    // Only for someone with something to be notified about: the prompt
    // follows "Turn on azan" or adding a reminder, never a bare launch
    // (setup's Azan step is where a new install is asked). Costs nothing
    // once permission is settled - neither OS re-prompts.
    await ZikrReminderService.instance.load();
    if (AzaanOptInService.isEnabled ||
        ZikrReminderService.instance.reminders.isNotEmpty) {
      await requestNotificationPermissions();
    }
    await refreshExactPrayerAlarmPermissionStatus();

    final List<PendingNotificationRequest>? pending =
        await flutterLocalNotificationsPlugin?.pendingNotificationRequests();
    for (final request in pending ?? const <PendingNotificationRequest>[]) {
      debugPrint('${request.id} ${request.title} is scheduled');
    }
    needToSchedule = shouldRefreshPrayerNotificationSchedule(pending);
    if (needToSchedule) {
      await setUpNotifications();
    } else {
      debugPrint('Azan notifications not scheduled');
      // A force-stop drops the Azan alarms while the notifications above
      // survive it, and nothing tells the app - so the stored schedule is
      // simply re-armed every time. Cheap, and harmless when nothing was
      // lost.
      await AzanPlaybackService.rearm();
    }
    // Cheap once there are no reminders, so this always runs rather than
    // trying to track whether anything changed.
    await ZikrReminderService.instance.rescheduleAll();
    // From today: what was the year's spread-out plan when the app was
    // last opened becomes every event of the weeks ahead.
    await EventNotificationService.instance.rescheduleAll();
    // Tops the prayer times in the phone's calendar up as the days go by.
    PrayerCalendarService.instance.refresh().ignore();
  }
}
