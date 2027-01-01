import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../constants.dart';
import '../l10n/l10n.dart';
import '../pages/about_page.dart';
import '../pages/city_picker.dart';
import '../pages/downloaded_audio_page.dart';
import '../pages/event_notifications_page.dart';
import '../pages/prayer_calendar_page.dart';
import '../pages/settings_page.dart';
import '../pages/whats_new_page.dart';
import '../pages/zikr_reminders_page.dart';
import '../services/audio_download_store.dart';
import '../services/content_request_service.dart';
import '../services/prayer_calendar_service.dart';
import '../services/rating_prompt_service.dart';
import '../services/smart_actions_service.dart';
import '../services/whats_new_service.dart';
import '../utils/data_search_filter.dart';
import '../widgets/calendar_tradition_sheet.dart';
import '../widgets/content_request_dialog.dart';
import '../widgets/language_settings.dart';
import '../widgets/outline_icon.dart';
import '../widgets/prayer_method_sheet.dart';
import '../widgets/reader_text_sheet.dart';
import '../widgets/theme_mode_picker.dart';
import '../widgets/theme_palette_picker.dart';
import '../widgets/widget_prayer_times_dialog.dart';
import 'home_menu.dart';

/// A part of the app search can open: a feature from the home menu, or one
/// setting.
class AppDestination {
  const AppDestination._({
    required this.id,
    required this.nameIn,
    required this.open,
    required this.buildIcon,
    this.isSetting = false,
    this.countsAsFeatureUse = true,
    this.keywords = const [],
  });

  AppDestination._feature(HomeMenuItem item)
    : this._(
        id: item.analyticsId,
        nameIn: ((l10n) => homeMenuDisplayLabel(item.label, l10n)),
        open: item.open,
        buildIcon: item.buildIcon,
        countsAsFeatureUse: item.countsAsFeatureUse,
        keywords: [
          item.label,
          ...?SmartActionsService.featureKeywords[item.analyticsId],
          ...?_moreFeatureKeywords[item.analyticsId],
        ],
      );

  AppDestination._setting(
    this.id,
    this.nameIn,
    OutlineGlyph glyph, {
    required this.open,
    this.keywords = const [],
  }) : isSetting = true,
       countsAsFeatureUse = true,
       buildIcon = (({required size, required color}) =>
           OutlineIcon(glyph, size: size, color: color));

  /// What analytics calls it; also unique among destinations.
  final String id;

  /// Its name in a language: search finds it by its name in any of them.
  final String Function(AppLocalizations l10n) nameIn;

  final void Function(BuildContext context) open;
  final Widget Function({required double size, required Color color}) buildIcon;

  /// Listed in Settings, which its row says.
  final bool isSetting;

  /// False for admin tools; see [HomeMenuItem.countsAsFeatureUse].
  final bool countsAsFeatureUse;

  /// Other words for it, in English letters or any script.
  final List<String> keywords;
}

/// Beside [SmartActionsService.featureKeywords]: what people type rather
/// than say.
const Map<String, List<String>> _moreFeatureKeywords = {
  'play_azan': [
    'azan sound',
    'azan alarm',
    // "Change sound of azan", as _queryWords leaves it.
    'sound azan',
    'ringtone',
    'azan notifications',
    'adhan sound',
    'notifications',
    'prayer notifications',
    'prayer alerts',
    'alarms',
    'muazzin',
    'muezzin',
  ],
  'quran': ['quraan', 'qur an', 'kuran'],
  'qibla_finder': ['kiblah', 'kaaba direction'],
  'tasbeeh_counter': ['tasbeh', 'dhikr counter', 'zikr counter'],
  'calendar_prayer_times': ['salah', 'salat', 'fajr time', 'maghrib time'],
  // [searchAppDestinations] drops "how" and "to" from what is typed, so "how
  // to pray" looks for "pray".
  'prayer_guide': [
    'pray',
    'pray namaz',
    'pray salah',
    'pray salat',
    'learn',
    'learn salah',
    'learn salat',
    'learn prayer',
    'prayer guide',
    'prayer steps',
    'step by step prayer',
    'namaz',
    'namaz guide',
    'namaz tariqa',
    'namaz ka tariqa',
    'namaz ka tarika',
    'namaz parhne ka tariqa',
    'namaz padhne ka tarika',
    'namaz ki rakat',
    'tariqa namaz',
    'tariqa e namaz',
    'k tariqa namaz',
    'ka tariqa namaz',
    'shia namaz',
    'shia nimaz',
    'shia ki namaz',
    'shia ki nimaz',
    'shianamaz',
    'shianimaz',
    'shia prayer',
    'shia salah',
    'shia salat',
    'salat',
    'salah',
    'rakat',
    'rakats',
    'rakaat',
    'many rakats',
    'many rakaat',
    'rakah',
    'rakahs',
    'raka',
    'wudu',
    'wudhu',
    'make wudu',
    'perform wudu',
    'wuzu',
    'wuzu ka tariqa',
    'ablution',
    'ruku',
    'sajdah',
    'tashahhud',
    'qunoot',
    'nimaz',
    'نماز کا طریقہ',
    'طریقہ نماز',
    'نماز سیکھنا',
    'شیعہ نماز',
    'وضو',
    'وضو کا طریقہ',
    'رکعت',
    'رکعات',
    'طرز نماز',
    'روش نماز',
    'نماز خواندن',
    'یادگیری نماز',
    'كيفية الصلاة',
    'كيف أصلي',
    'طريقة الصلاة',
    'صفة الصلاة',
    'الوضوء',
    'ركعة',
    'عدد الركعات',
    'નમાઝની રીત',
    'નમાઝનો તરીકો',
    'વુઝૂ',
    'રકાત',
    'prière',
    'prier',
    'ablutions',
  ],
  'ziyarat_guide': [
    'shrine',
    'shrines',
    'shrine map',
    'map of the shrine',
    'holy places',
    'hijaz',
    'ziyarat of hijaz',
    'pilgrimage',
    'pilgrim',
    'zawar',
    'zaireen',
    'haram',
    'karbala',
    'najaf',
    'kufa',
    'kazimayn',
    'kadhimiya',
    'samarra',
    'mashhad',
    'qom',
    'madinah',
    'medina',
    'jannat al baqi',
    'baqi',
    'damascus',
    'iraq',
    'کربلا',
    'نجف',
    'مشہد',
    'مشهد',
    'کاظمین',
    'سامرا',
    'مدینہ',
    'حرم',
    'زائر',
    'كربلاء',
    'الكاظمية',
    'سامراء',
    'المدينة المنورة',
    'કરબલા',
    'નજફ',
    'મશહદ',
    'મદીના',
    'Kerbala',
    'Nadjaf',
    'pèlerinage',
    'sanctuaire',
  ],
  'qaza_tracker': ['kazaa', 'qadha'],
  'aamaal_tracker': [
    'daily aamaal',
    'checklist',
    'habit tracker',
    'tick off',
    'routine',
    'shab e qadr',
    'laylatul qadr',
    'rajab',
    'shaban',
    'ramazan',
    'ramadan',
  ],
  'prayer_times_in_flight': ['airplane', 'plane'],
  'playlists': ['audio', 'listen'],
};

/// Everything search can open for this reader on this platform: the features
/// in home menu order, then the settings in Settings' order.
List<AppDestination> appDestinations() => [
  for (final item in visibleHomeMenuItems) AppDestination._feature(item),
  ..._settings(),
];

/// Every row of Settings but the Azan, which is a feature above, GitHub and
/// the admins' Scheduled notifications.
List<AppDestination> _settings() => [
  AppDestination._setting(
    'account',
    (l10n) => l10n.settingsBackupRow,
    OutlineGlyph.cloud,
    keywords: const [
      'account',
      'sign in',
      'signin',
      'login',
      'log in',
      'logout',
      'log out',
      'sign out',
      'delete account',
      'backup',
    ],
    open: _openSettings,
  ),
  if (appLanguageOffered())
    AppDestination._setting(
      'app_language',
      (l10n) => l10n.settingsAppLanguage,
      OutlineGlyph.globe,
      keywords: const [
        'english',
        'urdu',
        'اردو',
        'farsi',
        'persian',
        'فارسی',
        'arabic',
        'العربية',
        'gujarati',
        'ગુજરાતી',
        'french',
        'français',
      ],
      open: (context) => unawaited(pickAppLanguage(context)),
    ),
  AppDestination._setting(
    'theme',
    (l10n) => l10n.settingsTheme,
    OutlineGlyph.moon,
    keywords: const ['dark mode', 'dark theme', 'night mode', 'light mode'],
    open: (context) => unawaited(showThemeModePicker(context)),
  ),
  AppDestination._setting(
    'color',
    (l10n) => l10n.settingsColor,
    OutlineGlyph.sliders,
    keywords: const ['colour', 'app color', 'app colour'],
    open: (context) => unawaited(showThemePalettePicker(context)),
  ),
  AppDestination._setting(
    'arabic_font',
    (l10n) => l10n.settingsArabicFont,
    OutlineGlyph.lines,
    keywords: const ['font', 'scheherazade', 'qalam', 'indopak'],
    open: (context) => unawaited(showArabicFontPicker(context)),
  ),
  AppDestination._setting(
    'app_text_size',
    (l10n) => l10n.settingsAppTextSize,
    OutlineGlyph.lines,
    keywords: const ['font size', 'text size', 'bigger text', 'large text'],
    open: (context) => unawaited(showAppTextSizeSheet(context)),
  ),
  AppDestination._setting(
    'location',
    (l10n) => l10n.settingsLocation,
    OutlineGlyph.pin,
    keywords: const ['city', 'gps', 'change city'],
    open: (context) => unawaited(chooseCityFlow(context)),
  ),
  AppDestination._setting(
    'prayer_method',
    (l10n) => l10n.settingsPrayerMethod,
    OutlineGlyph.clock,
    keywords: const [
      'prayer calculation',
      'prayer method',
      'prayer time method',
      'fajr angle',
      'leva',
      'tehran',
    ],
    open: (context) => unawaited(showPrayerMethodSheet(context)),
  ),
  AppDestination._setting(
    'hijri_date',
    (l10n) => l10n.settingsAdjustHijriDate,
    OutlineGlyph.calendar,
    keywords: const ['islamic date', 'moon sighting', 'hijri adjustment'],
    open: (context) => unawaited(showHijriAdjustmentPicker(context)),
  ),
  AppDestination._setting(
    'event_dates',
    (l10n) => l10n.settingsEventDates,
    OutlineGlyph.calendar,
    open: (context) => unawaited(showCalendarTraditionSheet(context)),
  ),
  AppDestination._setting(
    'prayer_times_shown',
    (l10n) => l10n.settingsPrayerTimesShown,
    OutlineGlyph.eye,
    open: (context) => unawaited(showWidgetPrayerTimesDialog(context)),
  ),
  if (PrayerCalendarService.isSupported)
    AppDestination._setting(
      'prayer_calendar',
      (l10n) => l10n.prayerCalendarTitle,
      OutlineGlyph.calendarCheck,
      keywords: const ['google calendar', 'phone calendar'],
      open: (context) => unawaited(showPrayerCalendarPage(context)),
    ),
  if (!kIsWeb) ...[
    AppDestination._setting(
      'zikr_reminders',
      (l10n) => l10n.settingsZikrReminders,
      OutlineGlyph.clock,
      keywords: const ['dua reminder', 'notifications', 'alarms'],
      open: (context) => pushPageRoute(context, const ZikrRemindersPage()),
    ),
    AppDestination._setting(
      'event_notifications',
      (l10n) => l10n.eventNotificationsTitle,
      OutlineGlyph.calendar,
      keywords: const ['event notifications', 'event reminders'],
      open: (context) => pushPageRoute(context, const EventNotificationsPage()),
    ),
    if (shouldShowPrecisePrayerAlarmSetting(platform: defaultTargetPlatform))
      AppDestination._setting(
        'precise_alarms',
        (l10n) => l10n.settingsPrecisePrayerAlarms,
        OutlineGlyph.alarm,
        open: _openSettings,
      ),
  ],
  AppDestination._setting(
    'reader_text',
    (l10n) => l10n.readerTextSheetTitle,
    OutlineGlyph.lines,
    keywords: const [
      'transliteration',
      'translation',
      'arabic size',
      'font size',
    ],
    open: (context) =>
        unawaited(showReaderTextSheet(context, onChanged: () {})),
  ),
  if (AudioDownloadStore.isSupported)
    AppDestination._setting(
      'downloaded_recitations',
      (l10n) => l10n.settingsDownloadedRecitations,
      OutlineGlyph.download,
      keywords: const ['downloads', 'offline audio', 'offline'],
      open: (context) => pushPageRoute(context, const DownloadedAudioPage()),
    ),
  if (!kIsWeb)
    AppDestination._setting(
      'rate_app',
      (l10n) => l10n.settingsRateApp,
      OutlineGlyph.star,
      keywords: const ['review app'],
      open: (_) => unawaited(RatingPromptService.openStoreListing()),
    ),
  AppDestination._setting(
    'request_content',
    (l10n) => l10n.settingsRequestContent,
    OutlineGlyph.plus,
    keywords: const ['request dua'],
    open: (context) => unawaited(
      showContentRequestDialog(
        context,
        initialType: ContentRequestType.zikr,
        source: 'search',
      ),
    ),
  ),
  AppDestination._setting(
    'feedback',
    (l10n) => l10n.settingsFeedback,
    OutlineGlyph.mail,
    keywords: const [
      'contact',
      'contact us',
      'support',
      'suggestion',
      'report problem',
      'report bug',
    ],
    open: (context) => unawaited(sendFeedback(context)),
  ),
  if (!kIsWeb && WhatsNewService.entries().isNotEmpty)
    AppDestination._setting(
      'whats_new',
      (l10n) => l10n.whatsNewTitle,
      OutlineGlyph.info,
      keywords: const ['whats new', 'updates', 'release notes'],
      open: (context) => pushPageRoute(context, const WhatsNewPage()),
    ),
  AppDestination._setting(
    'about',
    (l10n) => l10n.settingsAboutUs,
    OutlineGlyph.info,
    keywords: const ['app version', 'privacy policy'],
    open: (context) => pushPageRoute(context, AboutPage()),
  ),
];

void _openSettings(BuildContext context) =>
    pushPageRoute(context, const SettingsPage());

/// The most [searchAppDestinations] offers: it sits above the duas, which is
/// what most searches are for.
const int maxAppDestinations = 4;

/// The features and settings [query] names, best match first.
///
/// Stricter than the zikr search, whose results it sits above: every word
/// typed has to start a word of the name (in any of the app's languages), or
/// the query has to start one of its keywords. Nothing under three letters.
List<AppDestination> searchAppDestinations(
  String query, {
  List<AppDestination>? among,
}) {
  final words = _queryWords(query);
  if (words.join().length < 3) return const [];
  final phrase = words.join(' ');

  final found = <({AppDestination destination, int rank, int index})>[];
  final all = among ?? appDestinations();
  for (final (index, destination) in all.indexed) {
    int? best;
    void offer(int rank) => best = best == null || rank < best! ? rank : best;

    for (final l10n in _languages) {
      final name = _words(destination.nameIn(l10n));
      if (name.join(' ') == phrase) {
        offer(0);
      } else if (name.join(' ').startsWith(phrase)) {
        offer(1);
      } else if (words.every((w) => name.any((n) => n.startsWith(w)))) {
        offer(3);
      }
    }
    for (final keyword in destination.keywords) {
      final name = _words(keyword);
      if (name.join(' ') == phrase) {
        offer(1);
      } else if (name.join(' ').startsWith(phrase) &&
          // "light" alone is more likely a dua than the "light mode".
          (name.length == 1 || phrase.length > name.first.length)) {
        offer(2);
      }
    }
    if (best case final rank?) {
      found.add((destination: destination, rank: rank, index: index));
    }
  }
  found.sort((a, b) => a.rank != b.rank ? a.rank - b.rank : a.index - b.index);
  return [for (final f in found.take(maxAppDestinations)) f.destination];
}

final List<AppLocalizations> _languages = [
  for (final locale in AppLocalizations.supportedLocales)
    lookupAppLocalizations(locale),
];

final RegExp _wordSplit = RegExp(r'[^\p{L}\p{M}\p{N}]+', unicode: true);

final Map<String, List<String>> _wordCache = {};

/// [text]'s words as search compares them, Arabic ones without the article.
List<String> _words(String text) => _wordCache[text] ??= _split(text);

List<String> _split(String text) => [
  for (final word in foldSearchText(text).split(_wordSplit))
    if (word.isNotEmpty)
      word.startsWith('ال') && word.length > 4 ? word.substring(2) : word,
];

/// The words of [query] that name something: "azan" of "change my azan
/// settings", and "settings" when that is all there is.
List<String> _queryWords(String query) {
  final words = [
    for (final word in _split(query))
      if (!_fillerWords.contains(word)) word,
  ];
  final naming = [
    for (final word in words)
      if (!_askingWords.contains(word)) word,
  ];
  return naming.isEmpty ? words : naming;
}

const Set<String> _fillerWords = {
  'a', 'and', 'do', 'for', 'how', 'i', 'in', 'my', 'of', 'off', 'on', 'the', //
  'to', 'up', 'you', 'your',
};

const Set<String> _askingWords = {
  'app', 'change', 'open', 'set', 'setting', 'settings', 'turn', //
};
