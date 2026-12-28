// The framework's own Material and Cupertino strings are deprecated, but
// `LegacyMaterialBridge` still needs them in Roman Urdu.
// ignore_for_file: deprecated_member_use

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/cupertino.dart' as legacy show CupertinoLocalizations;
import 'package:flutter/material.dart' as legacy show MaterialLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' as legacy
    show GlobalCupertinoLocalizations, GlobalMaterialLocalizations;
import 'package:intl/date_symbol_data_custom.dart';
import 'package:intl/date_symbol_data_local.dart' as intl_dates;
import 'package:intl/date_symbols.dart';
import 'package:intl/date_time_patterns.dart';
import 'package:intl/number_symbols.dart';
import 'package:intl/number_symbols_data.dart';
import 'package:material_ui/material_ui.dart';

/// The code of Roman Urdu: Urdu in Latin letters, `ur` with the script
/// subtag that tells it from Urdu proper. Named as [Locale.toString] and
/// gen-l10n (`app_ur_Latn.arb`) write it.
const String romanUrduLanguageCode = 'ur_Latn';

bool _isRomanUrdu(Locale locale) => locale.toString() == romanUrduLanguageCode;

/// Flutter's own strings (date pickers, tooltips, "Paste") for Roman Urdu,
/// which are English's. Flutter has none for `ur_Latn` and would settle for
/// `ur`: Urdu script and, through [WidgetsLocalizations.textDirection], the
/// whole app laid out right to left.
///
/// Goes before `GlobalMaterialLocalizations.delegates`: the first delegate of
/// a type that supports the locale is the one used.
const List<LocalizationsDelegate<dynamic>> romanUrduFlutterDelegates = [
  _EnglishForRomanUrdu<MaterialLocalizations>(
    GlobalMaterialLocalizations.delegate,
  ),
  _EnglishForRomanUrdu<CupertinoLocalizations>(
    GlobalCupertinoLocalizations.delegate,
  ),
  _EnglishForRomanUrdu<WidgetsLocalizations>(
    GlobalWidgetsLocalizations.delegate,
  ),
];

/// The same for the `package:flutter/material.dart` classes that
/// `LegacyMaterialBridge` provides, which are not material_ui's.
const List<LocalizationsDelegate<dynamic>> romanUrduLegacyDelegates = [
  _EnglishForRomanUrdu<legacy.MaterialLocalizations>(
    legacy.GlobalMaterialLocalizations.delegate,
  ),
  _EnglishForRomanUrdu<legacy.CupertinoLocalizations>(
    legacy.GlobalCupertinoLocalizations.delegate,
  ),
  _EnglishForRomanUrdu<WidgetsLocalizations>(
    GlobalWidgetsLocalizations.delegate,
  ),
];

class _EnglishForRomanUrdu<T> extends LocalizationsDelegate<T> {
  const _EnglishForRomanUrdu(this._delegate);

  final LocalizationsDelegate<T> _delegate;

  @override
  bool isSupported(Locale locale) => _isRomanUrdu(locale);

  @override
  Future<T> load(Locale locale) => _delegate.load(const Locale('en'));

  @override
  bool shouldReload(_EnglishForRomanUrdu<T> old) => false;
}

/// Gives intl dates and numbers for Roman Urdu, which it would otherwise
/// write as Urdu: English months, as its readers write them, the Urdu days
/// of the week, and 0-9.
void registerRomanUrduFormats({required String am, required String pm}) {
  // A no-op once intl has its data; without it the custom entry below would
  // become the only locale intl knows. Synchronous despite its future.
  intl_dates.initializeDateFormatting();
  const weekdays = [
    'Itwar', 'Peer', 'Mangal', 'Budh', 'Jumerat', 'Juma', 'Saneechar', //
  ];
  const shortWeekdays = ['Itw', 'Peer', 'Man', 'Budh', 'Jumr', 'Juma', 'Haf'];
  const narrowWeekdays = ['I', 'P', 'M', 'B', 'J', 'J', 'H'];
  const months = [
    'January', 'February', 'March', 'April', 'May', 'June', //
    'July', 'August', 'September', 'October', 'November', 'December',
  ];
  const shortMonths = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  const narrowMonths = [
    'J', 'F', 'M', 'A', 'M', 'J', 'J', 'A', 'S', 'O', 'N', 'D', //
  ];
  initializeDateFormattingCustom(
    locale: romanUrduLanguageCode,
    // India's English patterns: day before month, a 12-hour clock.
    patterns: dateTimePatternMap()['en_IN'],
    symbols: DateSymbols(
      NAME: romanUrduLanguageCode,
      ERAS: const ['BC', 'AD'],
      ERANAMES: const ['Before Christ', 'Anno Domini'],
      NARROWMONTHS: narrowMonths,
      STANDALONENARROWMONTHS: narrowMonths,
      MONTHS: months,
      STANDALONEMONTHS: months,
      SHORTMONTHS: shortMonths,
      STANDALONESHORTMONTHS: shortMonths,
      WEEKDAYS: weekdays,
      STANDALONEWEEKDAYS: weekdays,
      SHORTWEEKDAYS: shortWeekdays,
      STANDALONESHORTWEEKDAYS: shortWeekdays,
      NARROWWEEKDAYS: narrowWeekdays,
      STANDALONENARROWWEEKDAYS: narrowWeekdays,
      SHORTQUARTERS: const ['Q1', 'Q2', 'Q3', 'Q4'],
      QUARTERS: const ['Q1', 'Q2', 'Q3', 'Q4'],
      AMPMS: [am, pm],
      DATEFORMATS: const ['EEEE, d MMMM y', 'd MMMM y', 'd MMM y', 'dd/MM/yy'],
      TIMEFORMATS: const ['h:mm:ss a zzzz', 'h:mm:ss a z', 'h:mm:ss a', 'h:mm a'],
      DATETIMEFORMATS: const ['{1}, {0}', '{1}, {0}', '{1}, {0}', '{1}, {0}'],
      // As Urdu's: weeks start on Sunday (0 is Monday to intl).
      FIRSTDAYOFWEEK: 6,
      WEEKENDRANGE: const [5, 6],
      FIRSTWEEKCUTOFFDAY: 5,
    ),
  );
  numberFormatSymbols[romanUrduLanguageCode] ??=
      numberFormatSymbols['en'] as NumberSymbols;
}
