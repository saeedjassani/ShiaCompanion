import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../constants.dart';
import '../services/analytics_service.dart';
import '../services/azan_playback_service.dart';
import '../services/islamic_center_service.dart';
import '../pages/admin/content_requests_page.dart';
import '../pages/admin/manage_admins_page.dart';
import '../pages/admin/mistake_reports_page.dart';
import '../pages/admin/usage_dashboard_page.dart';
import '../pages/admin/center_directory_admin_page.dart';
import '../pages/calendar_page.dart';
import '../pages/centers/center_programs_page.dart';
import '../pages/aamaal_tracker_page.dart';
import '../pages/favorites_page.dart';
import '../pages/flights_page.dart';
import '../pages/library_page.dart';
import '../pages/playlists_page.dart';
import '../pages/list_items.dart';
import '../pages/my_stats_page.dart';
import '../pages/news_page.dart';
import '../pages/prayer_counter_page.dart';
import '../pages/prayer_guide/prayer_guide_page.dart';
import '../pages/prayer_notifications_page.dart';
import '../pages/qaza_tracker_page.dart';
import '../pages/qibla_finder.dart';
import '../pages/quran/quran_circles_page.dart';
import '../pages/quran/quran_page.dart';
import '../pages/quran/shared_khatms_page.dart';
import '../pages/settings_page.dart';
import '../pages/tasbeeh_page.dart';
import '../pages/ziyarat_guide/ziyarat_guide_page.dart';
import '../pages/todays_recitation_page.dart';
import '../widgets/home_glyph.dart';
import '../widgets/outline_icon.dart';
import '../l10n/l10n.dart';

typedef HomeMenuPageBuilder = Widget Function();

bool get supportsPrayerCounterOnCurrentPlatform =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

class HomeMenuItem {
  const HomeMenuItem({
    required this.label,
    required this.analyticsId,
    required this.icon,
    required this.pageBuilder,
    this.action,
    this.glyphType,
    this.outlineGlyph,
    String? shortLabel,
    this.countsAsFeatureUse = true,
  }) : _shortLabel = shortLabel;

  final String label;

  final String? _shortLabel;

  /// What a Home shortcut and the All features grid call this item, on one
  /// line where a quarter of a phone's width has no room for [label]:
  /// "Calendar", not "Calendar & Prayer Times".
  String get shortLabel => _shortLabel ?? label;

  /// The key this feature's counter is recorded under (`home_menu_<id>`).
  ///
  /// Spelled out rather than derived from [label], so a label can be reworded
  /// (Preferences -> Settings, say) without forking the counter. Every id was
  /// set to what the old label-derived getter produced, so history carries
  /// over; keep it unchanged when the label changes.
  final String analyticsId;
  final IconData icon;
  final HomeGlyphType? glyphType;

  /// The line icon drawn for items with no [HomeGlyph] of their own.
  final OutlineGlyph? outlineGlyph;
  final HomeMenuPageBuilder pageBuilder;

  /// Builds the item's icon: its [HomeGlyph] when it has one, else its
  /// [OutlineGlyph] (drawn a little smaller, as line icons sit in the
  /// mockups), else the Material [icon].
  Widget buildIcon({required double size, required Color color}) {
    if (glyphType != null) {
      return HomeGlyph(type: glyphType!, size: size, color: color);
    }
    if (outlineGlyph != null) {
      return OutlineIcon(outlineGlyph!, size: size * 26 / 30, color: color);
    }
    return Icon(icon, size: size, color: color);
  }

  /// False for admin tools. The usage dashboard would otherwise appear in the
  /// feature ranking it exists to display, and every visit to check the numbers
  /// would change them.
  final bool countsAsFeatureUse;

  /// Runs in place of opening [pageBuilder]'s page, for a tile that does one
  /// thing (Play Azan) rather than lead to a screen.
  final Future<void> Function()? action;

  /// Opens the feature: runs its [action], or pushes its page.
  void open(BuildContext context) {
    final action = this.action;
    if (action == null) {
      pushPageRoute(context, buildPage());
      return;
    }
    recordOpen();
    unawaited(action());
  }

  Widget buildPage() {
    recordOpen();
    return pageBuilder();
  }

  /// [label] as shown, in the app language. [label] itself stays English:
  /// it identifies the item (analytics, lookups by name).
  String get displayLabel => homeMenuDisplayLabel(label);

  /// [shortLabel] as shown, in the app language.
  String get displayShortLabel => homeMenuDisplayLabel(shortLabel);

  /// Counts one opening of this feature. Every home menu feature is opened
  /// through [buildPage] or a tab of the app shell, so one hook ranks Qibla,
  /// Tasbeeh, Qaza, Calendar and the rest against each other without each
  /// page needing its own event.
  void recordOpen() {
    if (!countsAsFeatureUse) return;
    AnalyticsService.feature(
      'home_menu_$analyticsId',
      label: label,
      parameters: {'menu_item': label},
    );
  }
}

final HomeMenuItem calendarMenuItem = HomeMenuItem(
  label: 'Calendar & Prayer Times',
  analyticsId: 'calendar_prayer_times',
  shortLabel: 'Calendar',
  outlineGlyph: OutlineGlyph.calendar,
  icon: Icons.calendar_month_rounded,
  pageBuilder: () => const CalendarPage(),
);

/// Today's Recitations: where Home's Today section's See all leads. Not
/// in All features or the shortcuts, since Home already shows it.
final HomeMenuItem todaysRecitationsMenuItem = HomeMenuItem(
  label: "Today's Recitations",
  analyticsId: 'today_s_recitations',
  glyphType: HomeGlyphType.todaysRecitations,
  icon: Icons.auto_stories_rounded,
  pageBuilder: () => TodaysRecitationPage(),
);

final List<HomeMenuItem> homeMenuItems = List.unmodifiable([
  favoritesMenuItem,
  todaysRecitationsMenuItem,
  HomeMenuItem(
    label: 'Taqeebat e Namaz',
    shortLabel: 'Taqibaat',
    analyticsId: 'taqeebat_e_namaz',
    glyphType: HomeGlyphType.taqeebat,
    icon: Icons.bookmarks_rounded,
    pageBuilder: () => ItemList("D", L10n.current.menuTaqeebat),
  ),
  HomeMenuItem(
    label: 'Namaz',
    analyticsId: 'namaz',
    glyphType: HomeGlyphType.namaz,
    icon: Icons.wb_twilight_rounded,
    pageBuilder: () => ItemList("F", L10n.current.menuNamaz),
  ),
  HomeMenuItem(
    label: 'Learn Namaz',
    analyticsId: 'prayer_guide',
    glyphType: HomeGlyphType.prayerGuide,
    icon: Icons.school_rounded,
    pageBuilder: () => const PrayerGuidePage(),
  ),
  HomeMenuItem(
    label: 'Duas',
    analyticsId: 'duas',
    glyphType: HomeGlyphType.duas,
    icon: Icons.front_hand_rounded,
    pageBuilder: () => ItemList("E", L10n.current.menuDuas),
  ),
  HomeMenuItem(
    label: 'Ziyarats',
    analyticsId: 'ziyarats',
    glyphType: HomeGlyphType.ziyaraat,
    icon: Icons.mosque_rounded,
    pageBuilder: () => ItemList("G", L10n.current.menuZiyarats),
  ),
  surahsMenuItem,
  HomeMenuItem(
    label: 'Aamaal',
    analyticsId: 'aamaal',
    glyphType: HomeGlyphType.aamaal,
    icon: Icons.light_mode_rounded,
    pageBuilder: () => ItemList("C", L10n.current.menuAamaal),
  ),
  calendarMenuItem,
  HomeMenuItem(
    label: 'Library',
    analyticsId: 'library',
    glyphType: HomeGlyphType.library,
    icon: Icons.local_library_rounded,
    pageBuilder: () => LibraryPage(),
  ),
  HomeMenuItem(
    label: 'Munajaat',
    analyticsId: 'munajaat',
    glyphType: HomeGlyphType.munajaat,
    icon: Icons.nights_stay_rounded,
    pageBuilder: () => ItemList("H", L10n.current.menuMunajaat),
  ),
  HomeMenuItem(
    label: 'Baaqeyaat As Saalehaat',
    shortLabel: 'Baqiyat',
    analyticsId: 'baaqeyaat_as_saalehaat',
    glyphType: HomeGlyphType.baqeyaat,
    icon: Icons.history_edu_rounded,
    pageBuilder: () => ItemList("I", L10n.current.menuBaaqeyaat),
  ),
  playlistsMenuItem,
  sharedKhatmMenuItem,
  quranCircleMenuItem,
  aamaalTrackerMenuItem,
  myStatsMenuItem,
  HomeMenuItem(
    label: 'Qibla Finder',
    analyticsId: 'qibla_finder',
    shortLabel: 'Qibla',
    outlineGlyph: OutlineGlyph.compass,
    icon: Icons.explore_rounded,
    pageBuilder: () => const QiblaFinder(),
  ),
  HomeMenuItem(
    label: 'Tasbeeh Counter',
    analyticsId: 'tasbeeh_counter',
    shortLabel: 'Tasbeeh',
    glyphType: HomeGlyphType.tasbeeh,
    icon: Icons.adjust_rounded,
    pageBuilder: () => const TasbeehPage(),
  ),
  HomeMenuItem(
    label: 'Qaza Tracker',
    shortLabel: 'Qaza',
    analyticsId: 'qaza_tracker',
    outlineGlyph: OutlineGlyph.calendarCheck,
    icon: Icons.event_repeat_rounded,
    pageBuilder: () => const QazaTrackerPage(),
  ),
  if (supportsPrayerCounterOnCurrentPlatform)
    HomeMenuItem(
      label: 'Rakaat Counter',
      analyticsId: 'rakaat_counter',
      glyphType: HomeGlyphType.rakaat,
      icon: Icons.touch_app_rounded,
      pageBuilder: () => const PrayerCounterPage(),
    ),
  HomeMenuItem(
    label: 'Prayer Times in Flight',
    shortLabel: 'Flight Prayers',
    analyticsId: 'prayer_times_in_flight',
    outlineGlyph: OutlineGlyph.plane,
    icon: Icons.flight_takeoff_rounded,
    pageBuilder: () => const FlightsPage(),
  ),
  HomeMenuItem(
    label: 'News',
    analyticsId: 'news',
    outlineGlyph: OutlineGlyph.globe,
    icon: Icons.newspaper_rounded,
    pageBuilder: () => const NewsPage(),
  ),
  // The Azan settings, with a button that plays it. The tile only played it
  // until 2026-12, while readers asked how to change its sound; the id is
  // from then, so its counter and saved shortcuts carry on. On the web,
  // where no Azan can go off at prayer time, it still just plays.
  if (kIsWeb)
    HomeMenuItem(
      label: 'Play Azan',
      analyticsId: 'play_azan',
      outlineGlyph: OutlineGlyph.speaker,
      icon: Icons.volume_up_rounded,
      pageBuilder: () => const SizedBox.shrink(),
      // The pinned banner in the app shell shows it playing, with Stop.
      action: () => AzanPlaybackService.playNow(
        prayerName: L10n.current.azanPrayerFallback,
      ),
    )
  else
    HomeMenuItem(
      label: 'Azan',
      analyticsId: 'play_azan',
      outlineGlyph: OutlineGlyph.speaker,
      icon: Icons.volume_up_rounded,
      pageBuilder: () => const PrayerNotificationsPage(),
    ),
  settingsMenuItem,
]);

final HomeMenuItem favoritesMenuItem = HomeMenuItem(
  label: 'Favorites',
  analyticsId: 'favorites',
  icon: Icons.favorite_rounded,
  pageBuilder: () => FavoritesPage(),
);

final HomeMenuItem surahsMenuItem = HomeMenuItem(
  label: 'Surahs',
  analyticsId: 'surahs',
  glyphType: HomeGlyphType.surahs,
  icon: Icons.menu_book_rounded,
  pageBuilder: () => ItemList("A", L10n.current.menuSurahs),
);

/// Also what the profile button on Home opens. Was "Preferences"; the id
/// keeps that name so its counter carries on.
final HomeMenuItem settingsMenuItem = HomeMenuItem(
  label: 'Settings',
  analyticsId: 'preferences',
  icon: Icons.settings_rounded,
  outlineGlyph: OutlineGlyph.sliders,
  pageBuilder: () => const SettingsPage(),
);

/// The Quran screen (ayah browsing, juz reading, saved verses, resume). It
/// takes the place of 'Surahs' in [visibleHomeMenuItems]; 'Surahs' stays in
/// [homeMenuItems] so the lookups by its label keep working.
final HomeMenuItem quranMenuItem = HomeMenuItem(
  label: 'Quran',
  analyticsId: 'quran',
  glyphType: HomeGlyphType.surahs,
  icon: Icons.menu_book_rounded,
  pageBuilder: () => const QuranPage(),
);

/// Audio playlists. Also offered from every zikr's audio player.
final HomeMenuItem playlistsMenuItem = HomeMenuItem(
  label: 'Playlists',
  analyticsId: 'playlists',
  outlineGlyph: OutlineGlyph.playlist,
  icon: Icons.playlist_play_rounded,
  pageBuilder: () => const PlaylistsPage(),
);

/// Khatms read by several people, a juz each (docs/SHARED_KHATM.md).
final HomeMenuItem sharedKhatmMenuItem = HomeMenuItem(
  label: 'Khatm Together',
  analyticsId: 'shared_khatm',
  outlineGlyph: OutlineGlyph.people,
  icon: Icons.groups_rounded,
  pageBuilder: () => const SharedKhatmsPage(),
);

/// One person recites, and everyone's page follows (docs/QURAN_CIRCLE.md).
final HomeMenuItem quranCircleMenuItem = HomeMenuItem(
  label: 'Quran Circle',
  analyticsId: 'quran_circle',
  outlineGlyph: OutlineGlyph.reciter,
  icon: Icons.record_voice_over_rounded,
  pageBuilder: () => const QuranCirclesPage(),
);

/// The aamaal of special nights, days and months to tick off, and the way to
/// the reader's own daily list.
final HomeMenuItem aamaalTrackerMenuItem = HomeMenuItem(
  label: 'Aamaal Tracker',
  analyticsId: 'aamaal_tracker',
  outlineGlyph: OutlineGlyph.checklist,
  icon: Icons.checklist_rounded,
  pageBuilder: () => const AamaalTrackerPage(),
);

/// Personal stats and community totals.
final HomeMenuItem myStatsMenuItem = HomeMenuItem(
  label: 'My Stats',
  analyticsId: 'my_stats',
  outlineGlyph: OutlineGlyph.stats,
  icon: Icons.insights_rounded,
  pageBuilder: () => const MyStatsPage(),
);

/// The Ziyarat Guide (docs/ZIYARAT_GUIDE.md). Admin-only while its content
/// and translations are reviewed: [visibleHomeMenuItems] adds it for an
/// admin, after Ziyarats. To ship it, move it into [homeMenuItems] there.
final HomeMenuItem ziyaratGuideMenuItem = HomeMenuItem(
  label: 'Ziyarat Guide',
  analyticsId: 'ziyarat_guide',
  glyphType: HomeGlyphType.ziyaraat,
  icon: Icons.place_rounded,
  pageBuilder: () => const ZiyaratGuidePage(),
);

/// The programmes of the reader's Islamic centre (docs/ISLAMIC_CENTERS.md).
/// Admin-only while it is checked on devices: [visibleHomeMenuItems] adds
/// it after Calendar while [centerProgramsEnabled]. To ship it, move it
/// into [homeMenuItems] there and drop the gate.
final HomeMenuItem centerProgramsMenuItem = HomeMenuItem(
  label: 'Center Programs',
  shortLabel: 'Programs',
  analyticsId: 'center_programs',
  outlineGlyph: OutlineGlyph.pin,
  icon: Icons.mosque_rounded,
  pageBuilder: () => const CenterProgramsPage(),
);

/// Menu entries only an admin sees, added on top of the regular grid rather
/// than replacing anything in it. Kept out of [homeMenuItems] so the grid
/// every user gets stays a compile-time constant, and so admin state — which
/// arrives after the session refresh, not at startup — is read at build time.
final List<HomeMenuItem> adminHomeMenuItems = List.unmodifiable([
  HomeMenuItem(
    label: 'Usage',
    analyticsId: 'usage',
    icon: Icons.query_stats_rounded,
    pageBuilder: () => const UsageDashboardPage(),
    countsAsFeatureUse: false,
  ),
  HomeMenuItem(
    label: 'Mistake Reports',
    analyticsId: 'mistake_reports',
    icon: Icons.flag_outlined,
    pageBuilder: () => const MistakeReportsPage(),
    countsAsFeatureUse: false,
  ),
  HomeMenuItem(
    label: 'Content Requests',
    analyticsId: 'content_requests',
    icon: Icons.playlist_add_rounded,
    pageBuilder: () => const ContentRequestsPage(),
    countsAsFeatureUse: false,
  ),
  HomeMenuItem(
    label: 'Centers Directory',
    analyticsId: 'centers_directory',
    icon: Icons.mosque_outlined,
    pageBuilder: () => const CenterDirectoryAdminPage(),
    countsAsFeatureUse: false,
  ),
]);

/// Adding and removing admins, for a super admin only: [visibleHomeMenuItems]
/// adds it after the other admin tools.
final HomeMenuItem manageAdminsMenuItem = HomeMenuItem(
  label: 'Manage Admins',
  analyticsId: 'manage_admins',
  icon: Icons.admin_panel_settings_rounded,
  pageBuilder: () => const ManageAdminsPage(),
  countsAsFeatureUse: false,
);

/// Every menu screen there is, dark-launched and admin-gated ones included,
/// so the render test covers a new entry the same day it is added — even one
/// like Quran that never appears in [visibleHomeMenuItems] side by side with
/// the item it replaces there.
final List<HomeMenuItem> allHomeMenuItems = List.unmodifiable([
  ...homeMenuItems,
  quranMenuItem,
  ziyaratGuideMenuItem,
  centerProgramsMenuItem,
  ...adminHomeMenuItems,
  manageAdminsMenuItem,
]);

/// What the home grid shows right now, which depends on who is signed in:
/// 'Surahs' replaced by the Quran screen, plus admin-only tools appended
/// after for an admin, and Manage Admins after those for a super admin.
List<HomeMenuItem> get visibleHomeMenuItems {
  return List.unmodifiable([
    for (final item in homeMenuItems) ...[
      if (item.label == 'Surahs') quranMenuItem else item,
      if (item.label == 'Ziyarats' && isUserAdmin) ziyaratGuideMenuItem,
      if (item == calendarMenuItem && centerProgramsEnabled)
        centerProgramsMenuItem,
    ],
    if (isUserAdmin) ...adminHomeMenuItems,
    if (isUserAdmin && isUserSuperAdmin) manageAdminsMenuItem,
  ]);
}

/// What the Quran tab holds.
HomeMenuItem get quranTabMenuItem => quranMenuItem;

/// The All features page: everything in [visibleHomeMenuItems], in the same
/// order, except what has a tab of its own, and Today's Recitations, which
/// Home shows as its Today section.
List<HomeMenuItem> get allFeaturesMenuItems => List.unmodifiable([
  for (final item in visibleHomeMenuItems)
    if (item != favoritesMenuItem &&
        item != surahsMenuItem &&
        item != quranMenuItem &&
        item != todaysRecitationsMenuItem)
      item,
]);

/// What can be one of Home's shortcuts: All features less Settings, which
/// already has the profile button on Home.
List<HomeMenuItem> get shortcutCandidateMenuItems => List.unmodifiable([
  for (final item in allFeaturesMenuItems)
    if (item != settingsMenuItem) item,
]);

/// The shortcuts [ids] name, in order, skipping any this build or this user
/// cannot open (an Android-only tool on web, an admin tool after sign-out).
List<HomeMenuItem> homeShortcutMenuItems(Iterable<String> ids) {
  final byId = {
    for (final item in shortcutCandidateMenuItems) item.analyticsId: item,
  };
  return List.unmodifiable([
    for (final id in ids)
      if (byId[id] case final item?) item,
  ]);
}

/// Every feature that can be a shortcut: the ones [ids] name first, in
/// their order, then the rest in All features order.
List<HomeMenuItem> allShortcutMenuItems(Iterable<String> ids) {
  final picked = homeShortcutMenuItems(ids);
  return List.unmodifiable([
    ...picked,
    for (final item in shortcutCandidateMenuItems)
      if (!picked.contains(item)) item,
  ]);
}

HomeMenuItem? getHomeMenuItem(String label) {
  for (final item in homeMenuItems) {
    if (item.label == label) return item;
  }
  return null;
}

Widget getPage(String label) {
  return getHomeMenuItem(label)?.buildPage() ?? Container();
}

final List<String> zikr = List.unmodifiable(
  homeMenuItems.map((item) => item.label),
);

final List<IconData> zikrIcons = List.unmodifiable(
  homeMenuItems.map((item) => item.icon),
);

/// [label], one of the home menu's English item labels (or a short label,
/// see [HomeMenuItem.shortLabel]), in the app language.
/// Labels the menu does not know (admin tools) are shown as they are.
/// [l10n] asks for another language than the app's.
String homeMenuDisplayLabel(String label, [AppLocalizations? l10n]) {
  final strings = l10n ?? L10n.current;
  return switch (label) {
    'Calendar & Prayer Times' => strings.menuCalendarPrayerTimes,
    'Calendar' => strings.menuCalendar,
    'Favorites' => strings.menuFavorites,
    'Today\'s Recitations' => strings.menuTodaysRecitations,
    'Taqeebat e Namaz' => strings.menuTaqeebat,
    'Namaz' => strings.menuNamaz,
    'Learn Namaz' => strings.menuPrayerGuide,
    'Duas' => strings.menuDuas,
    'Ziyarats' => strings.menuZiyarats,
    'Ziyarat Guide' => strings.menuZiyaratGuide,
    'Surahs' => strings.menuSurahs,
    'Aamaal' => strings.menuAamaal,
    'Library' => strings.menuLibrary,
    'Munajaat' => strings.menuMunajaat,
    'Baaqeyaat As Saalehaat' => strings.menuBaaqeyaat,
    'Qibla Finder' => strings.menuQiblaFinder,
    'Qibla' => strings.menuQiblaShort,
    'Tasbeeh Counter' => strings.menuTasbeehCounter,
    'Tasbeeh' => strings.menuTasbeehShort,
    'Taqibaat' => strings.menuTaqeebatShort,
    'Baqiyat' => strings.menuBaaqeyaatShort,
    'Qaza' => strings.menuQazaShort,
    'Flight Prayers' => strings.menuFlightShort,
    'Qaza Tracker' => strings.menuQazaTracker,
    'Rakaat Counter' => strings.menuRakaatCounter,
    'Prayer Times in Flight' => strings.menuPrayerTimesInFlight,
    'Preferences' => strings.menuPreferences,
    'Settings' => strings.actionSettings,
    'Quran' => strings.menuQuran,
    'Playlists' => strings.menuPlaylists,
    'Aamaal Tracker' => strings.aamaalTrackerTitle,
    'Khatm Together' => strings.sharedKhatmTitle,
    'Quran Circle' => strings.quranCircleTitle,
    'My Stats' => strings.menuMyStats,
    'News' => strings.menuNews,
    'Azan' => strings.azanTitle,
    'Play Azan' => strings.menuPlayAzan,
    'Center Programs' => strings.menuCenterPrograms,
    'Programs' => strings.menuCenterProgramsShort,
    _ => label,
  };
}
