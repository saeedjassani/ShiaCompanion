import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../l10n/l10n.dart';
import 'calendar_tradition.dart';

/// The Islamic calendar's events: assets/events.json, keyed "MM-DD" by
/// hijri month and day, with the app language's translation laid over it.
///
/// A language's translations live in `assets/events_i18n/<code>.json`, keyed
/// like events.json:
///
/// ```json
/// {"02-07": {"content": "...", "title": "..."}}
/// ```
///
/// `content` replaces the English `content` (the Calendar page shows it in
/// full); `title` is the day's event as one short line, for the places that
/// have room for a single line - Home's Coming up row, the calendar's
/// screen-reader labels and the home screen widgets - which otherwise cut it
/// out of the English `content` (see `widgetEventText`). A day the language
/// has not translated stays English. `color` always comes from events.json.
///
/// A day remembered on that date only in some places names them in
/// `traditions` (`CalendarTradition.storageId`s): Imam Reza's martyrdom is
/// on 17 Safar in the subcontinent's list and on the last day of Safar in
/// Iran and Iraq's. A day with no `traditions` belongs to every tradition.
/// [load] leaves out the days the reader's [calendarTradition] doesn't keep.
class CalendarEvents {
  CalendarEvents._();

  static final Map<String, Future<Map<String, dynamic>>> _cache = {};

  /// The events in [languageCode] (the app language when omitted), as
  /// [tradition] (the reader's [calendarTradition] when omitted) dates them.
  /// Loaded once per language and tradition for the life of the app: the
  /// files never change under a running build.
  static Future<Map<String, dynamic>> load({
    String? languageCode,
    CalendarTradition? tradition,
    AssetBundle? bundle,
  }) {
    final code = languageCode ?? L10n.current.localeName;
    final kept = tradition ?? calendarTradition.value;
    if (bundle != null) return _inTradition(_load(code, bundle), kept);
    return _cache['$code/${kept.storageId}'] ??= _inTradition(
      _cache[code] ??= _load(code, rootBundle),
      kept,
    );
  }

  static Future<Map<String, dynamic>> _inTradition(
    Future<Map<String, dynamic>> events,
    CalendarTradition tradition,
  ) async => inTradition(await events, tradition);

  /// [events] without the days [tradition] doesn't keep.
  @visibleForTesting
  static Map<String, dynamic> inTradition(
    Map<String, dynamic> events,
    CalendarTradition tradition,
  ) {
    if (tradition == CalendarTradition.all) return events;
    return {
      for (final entry in events.entries)
        if (entry.value is! Map ||
            tradition.shows((entry.value as Map)['traditions']))
          entry.key: entry.value,
    };
  }

  static Future<Map<String, dynamic>> _load(
    String code,
    AssetBundle bundle,
  ) async {
    Map<String, dynamic> events;
    try {
      final decoded = json.decode(
        await bundle.loadString('assets/events.json'),
      );
      if (decoded is! Map<String, dynamic>) return const {};
      events = decoded;
    } catch (e) {
      debugPrint('Unable to load calendar events: $e');
      return const {};
    }
    if (code == 'en') return events;
    Map<String, dynamic> translations;
    try {
      final decoded = json.decode(
        await bundle.loadString('assets/events_i18n/$code.json'),
      );
      if (decoded is! Map<String, dynamic>) return events;
      translations = decoded;
    } catch (_) {
      // No translation for this language: English, as before.
      return events;
    }
    return translateEvents(events, translations);
  }

  /// [events] with each day [translations] covers given its translated
  /// `content` and `title`.
  @visibleForTesting
  static Map<String, dynamic> translateEvents(
    Map<String, dynamic> events,
    Map<String, dynamic> translations,
  ) {
    return {
      for (final entry in events.entries)
        entry.key: _translated(entry.value, translations[entry.key]),
    };
  }

  static Object? _translated(Object? event, Object? translation) {
    if (event is! Map || translation is! Map) return event;
    final content = translation['content'];
    final title = translation['title'];
    if (content is! String || content.trim().isEmpty) return event;
    return <String, dynamic>{
      ...event.cast<String, dynamic>(),
      'content': content,
      if (title is String && title.trim().isNotEmpty) 'title': title.trim(),
    };
  }
}
