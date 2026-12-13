import 'package:flutter/foundation.dart';

import 'prayer_calculation_method.dart';
import 'shared_preferences.dart';

/// Whose dates the Islamic calendar's events follow where communities
/// remember an event on different days - Imam Reza's martyrdom, Imam
/// Hadi's birth and a few others (assets/events.json marks those days
/// with `traditions`; see `CalendarEvents`).
///
/// A day with no `traditions` is shown in every tradition.
enum CalendarTradition {
  /// India, Pakistan and Bangladesh.
  subcontinent('subcontinent'),

  /// Iran and Iraq: the dates of Iran's official calendar and of the
  /// shrines.
  iranIraq('iran_iraq'),

  /// Every date any tradition gives: what the calendar showed before there
  /// was a choice.
  all('all');

  const CalendarTradition(this.storageId);

  /// What the preference stores, and what events.json's `traditions` name.
  /// Never rename one: it is on readers' phones and in the asset.
  final String storageId;

  /// The tradition chosen in Settings, or null for Automatic (nothing saved,
  /// or a value this version doesn't know).
  static CalendarTradition? fromStorageId(String? id) {
    for (final tradition in CalendarTradition.values) {
      if (tradition.storageId == id) return tradition;
    }
    return null;
  }

  /// What Automatic uses where the prayer location is in [countryCode]
  /// (ISO 3166 alpha-2, as the city list has it). With no country known yet,
  /// every date, as before there was a choice.
  static CalendarTradition defaultFor(String? countryCode) =>
      switch (countryCode) {
        'IN' || 'PK' || 'BD' => CalendarTradition.subcontinent,
        null || '' => CalendarTradition.all,
        _ => CalendarTradition.iranIraq,
      };

  /// Whether an events.json day whose `traditions` is [traditions] is shown
  /// in this tradition.
  bool shows(Object? traditions) {
    if (this == CalendarTradition.all || traditions is! List) return true;
    return traditions.contains(storageId);
  }
}

/// The tradition chosen in Settings; absent for Automatic.
const String calendarTraditionKey = 'calendar_tradition';

CalendarTradition? _choice;

/// The tradition in effect: the one chosen in Settings, or Automatic's for
/// the prayer location. Listeners (the Calendar page, Home's Coming up)
/// reload their events on a change.
final ValueNotifier<CalendarTradition> calendarTradition = ValueNotifier(
  CalendarTradition.all,
);

/// The tradition chosen in Settings, or null for Automatic.
CalendarTradition? get calendarTraditionChoice => _choice;

/// Works the tradition in effect out again, after the choice or the prayer
/// location's country changed. Returns whether it changed; republishing the
/// widgets and rescheduling event notifications is the caller's.
bool updateCalendarTradition() {
  final before = calendarTradition.value;
  calendarTradition.value =
      _choice ?? CalendarTradition.defaultFor(prayerLocationCountry);
  return calendarTradition.value != before;
}

/// Reads the saved choice; call once preferences are loaded and the prayer
/// location's country restored.
void restoreCalendarTradition() {
  if (SP.isInitialized) {
    _choice = CalendarTradition.fromStorageId(
      SP.prefs.getString(calendarTraditionKey),
    );
  }
  updateCalendarTradition();
}

/// Saves [tradition] as the reader's choice, or Automatic when null.
/// Returns whether the tradition in effect changed.
Future<bool> setCalendarTraditionChoice(CalendarTradition? tradition) async {
  _choice = tradition;
  if (SP.isInitialized) {
    if (tradition == null) {
      await SP.prefs.remove(calendarTraditionKey);
    } else {
      await SP.prefs.setString(calendarTraditionKey, tradition.storageId);
    }
  }
  return updateCalendarTradition();
}

@visibleForTesting
void resetCalendarTraditionForTest() {
  _choice = null;
  calendarTradition.value = CalendarTradition.all;
}
