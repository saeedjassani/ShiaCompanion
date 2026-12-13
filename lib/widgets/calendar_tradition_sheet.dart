import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../constants.dart';
import '../l10n/l10n.dart';
import '../services/analytics_service.dart';
import '../utils/calendar_tradition.dart';
import '../utils/prayer_calculation_method.dart';
import 'choice_sheet.dart';

/// [tradition]'s name, as Settings shows it.
String calendarTraditionLabel(
  AppLocalizations l10n,
  CalendarTradition tradition,
) => switch (tradition) {
  CalendarTradition.subcontinent => l10n.settingsEventDatesSubcontinent,
  CalendarTradition.iranIraq => l10n.settingsEventDatesIranIraq,
  CalendarTradition.all => l10n.settingsEventDatesAll,
};

/// Settings' Event dates: Automatic (by the prayer location's country), or
/// one tradition's dates for the events remembered on different days in
/// different places. Saves what is picked and brings the widgets and event
/// notifications up to date. Resolves to whether the choice changed.
Future<bool> showCalendarTraditionSheet(BuildContext context) async {
  final l10n = context.l10n;
  final current = calendarTraditionChoice;
  final automatic = CalendarTradition.defaultFor(prayerLocationCountry);
  // Records, not a nullable tradition: the sheet resolves to null when it is
  // dismissed.
  final picked = await showChoiceSheet<({CalendarTradition? tradition})>(
    context,
    title: l10n.settingsEventDates,
    body: l10n.settingsEventDatesBody,
    current: (tradition: current),
    choices: [
      Choice(
        (tradition: null),
        l10n.settingsPrayerMethodAutomatic,
        hint: automatic == CalendarTradition.all
            ? l10n.settingsEventDatesAutomaticNoLocation
            : l10n.settingsEventDatesAutomaticHint(
                calendarTraditionLabel(l10n, automatic),
              ),
      ),
      Choice(
        (tradition: CalendarTradition.subcontinent),
        l10n.settingsEventDatesSubcontinent,
        hint: l10n.settingsEventDatesSubcontinentHint,
      ),
      Choice((
        tradition: CalendarTradition.iranIraq,
      ), l10n.settingsEventDatesIranIraq),
      Choice(
        (tradition: CalendarTradition.all),
        l10n.settingsEventDatesAll,
        hint: l10n.settingsEventDatesAllHint,
      ),
    ],
  );
  if (picked == null || picked.tradition == current) return false;
  final changed = await setCalendarTraditionChoice(picked.tradition);
  unawaited(
    AnalyticsService.feature(
      'calendar_tradition_changed',
      label: 'Calendar tradition changed',
      parameters: {'tradition': picked.tradition?.storageId ?? 'automatic'},
    ),
  );
  // Automatic and the tradition it stands for give the same days.
  if (changed) unawaited(applyCalendarTraditionChange());
  return true;
}
