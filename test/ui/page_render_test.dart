import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shia_companion/navigation/app_shell.dart';
import 'package:shia_companion/navigation/home_menu.dart';
import 'package:shia_companion/models/city.dart';
import 'package:shia_companion/pages/about_page.dart';
import 'package:shia_companion/pages/all_features_page.dart';
import 'package:shia_companion/pages/city_picker.dart';
import 'package:shia_companion/pages/city_prayer_times_page.dart';
import 'package:shia_companion/pages/home/coming_up_section.dart';
import 'package:shia_companion/pages/home/continue_section.dart';
import 'package:shia_companion/pages/home/hadith_card.dart';
import 'package:shia_companion/pages/home/home_header.dart';
import 'package:shia_companion/pages/home/shortcuts_section.dart';
import 'package:shia_companion/pages/list_items.dart';
import 'package:shia_companion/models/prayer_guide.dart';
import 'package:shia_companion/pages/prayer_guide/prayer_steps_page.dart';
import 'package:shia_companion/pages/prayer_guide/wudu_page.dart';
import 'package:shia_companion/constants.dart' show items;
import 'package:shia_companion/models/ziyarat_guide.dart';
import 'package:shia_companion/pages/ziyarat_guide/ziyarat_city_page.dart';
import 'package:shia_companion/pages/ziyarat_guide/ziyarat_site_page.dart';
import 'package:shia_companion/services/city_repository.dart';
import 'package:shia_companion/theme/app_theme.dart';
import 'package:shia_companion/utils/app_text_scale.dart';
import 'package:shia_companion/utils/language_provider.dart';
import 'package:shia_companion/utils/theme_mode.dart';
import 'package:shia_companion/utils/theme_palette.dart';
import 'package:shia_companion/widgets/prayer_times_widget.dart';
import 'package:shia_companion/utils/shared_preferences.dart';

import 'firebase_test_doubles.dart';

/// Renders every screen across the viewports and themes we ship to, and fails
/// on any framework error raised while laying it out.
///
/// This is the cheap half of "did the UI break". A RenderFlex overflow, a null
/// dereference during build or a bad constraint all surface here as an
/// exception, on every screen, in a few seconds and with no golden files to
/// maintain. Pixel-level regressions on the web build are covered separately by
/// the Playwright suite in test_visual/.
///
/// The screen list is [allHomeMenuItems] itself rather than a copy, so a new
/// menu entry — admin-gated ones included — is covered the day it is added and
/// cannot be forgotten here.
void main() {
  setUpAll(() async {
    // The app initialises SP before runApp; screens read SP.prefs directly and
    // it throws when unset.
    SharedPreferences.setMockInitialValues({});
    await SP.init();
    await setUpFirebaseForRenderTests();
    // What the guide's ziyarat rows look up their titles in.
    items.putIfAbsent('AK5', () => 'Ziyarat of Imam Ali (a.s.) — Najaf');
    // The real list is 2 MB; a few rows exercise the same layout.
    CityRepository.instance.seedForTesting([
      for (final (name, country) in [
        ('Baghdad', 'Iraq'),
        ('Karbala', 'Iraq'),
        ('Al Madīnah al Munawwarah ash Sharqiyah', 'Iraq'),
      ])
        City(
          name: name,
          countryCode: 'IQ',
          countryName: country,
          latitude: 33,
          longitude: 44,
          population: 1000000,
          timeZone: 'Asia/Baghdad',
        ),
    ]);
  });

  for (final screen in _screens) {
    for (final viewport in _viewports) {
      for (final brightness in Brightness.values) {
        testWidgets(
          '${screen.name} renders on ${viewport.name} in ${brightness.name} mode',
          (tester) async {
            await _pump(tester, screen, viewport, brightness);

            expect(
              tester.takeException(),
              isNull,
              reason:
                  '${screen.name} raised while rendering at ${viewport.size}',
            );
          },
        );
      }
    }
  }

  // The real Quran and Favorites tab roots inside the shell, under the
  // floating bar. Home is left out: it starts the whole app (deep links,
  // notifications, sync) and needs plugins this suite does not mock.
  testWidgets('the tab shell renders each tab at 1.5x system text', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await _pump(
      tester,
      _Screen('App shell', () => AppShell(tabs: _shellTabs())),
      _viewports.first,
      Brightness.light,
    );
    for (final label in ['Quran', 'Favorites', 'Home']) {
      await tester.tap(find.text(label).last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.takeException(), isNull, reason: label);
    }
  });

  for (final viewport in _viewports) {
    for (final brightness in Brightness.values) {
      testWidgets('the tab shell renders each tab on ${viewport.name} in '
          '${brightness.name} mode', (tester) async {
        await _pump(
          tester,
          _Screen('App shell', () => AppShell(tabs: _shellTabs())),
          viewport,
          brightness,
        );
        for (final label in ['Quran', 'Favorites', 'Home']) {
          await tester.tap(find.text(label).last);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 500));
          expect(tester.takeException(), isNull, reason: label);
        }
      });
    }
  }
}

List<AppShellTab> _shellTabs() => [
  AppShellTab(
    label: 'Home',
    icon: (color) => Icon(Icons.home_outlined, color: color),
    builder: (_) => const Scaffold(body: SizedBox.expand()),
  ),
  AppShellTab(
    label: 'Quran',
    icon: (color) => Icon(Icons.menu_book_outlined, color: color),
    builder: (_) => ItemList('A', 'Quran'),
  ),
  AppShellTab(
    label: 'Favorites',
    icon: (color) => Icon(Icons.favorite_border, color: color),
    builder: (_) => favoritesMenuItem.pageBuilder(),
  ),
];

class _Screen {
  const _Screen(this.name, this.build);

  final String name;
  final Widget Function() build;
}

class _Viewport {
  const _Viewport(this.name, this.size);

  final String name;
  final Size size;
}

/// A city and a site with every section filled, long text included.
final ZiyaratGuide _guideFixture = ZiyaratGuide.fromJson({
  'regions': [
    {
      'id': 'iraq',
      'name': 'Iraq',
      'cities': [
        {
          'id': 'najaf',
          'name': 'Najaf al-Ashraf',
          'about': 'The city of Amir al-Mu\'minin (a.s.). ' * 6,
          'tips': ['Walk to the shrine early. ' * 4, 'Carry water.'],
          'sites': [
            {
              'id': 'imam_ali_shrine',
              'name': 'Shrine of Imam Ali (a.s.)',
              'arabicName': 'العتبة العلوية المقدسة',
              'kind': 'shrine',
              'location': [31.9966, 44.3147],
              'holySiteId': 'imam_ali_najaf',
              'about': 'Read [Ziyarat Aminullah](AK5?tab=2) here. ' * 4,
              'ziyarat': [
                {'uid': 'AK5'},
                {
                  'uid': 'AK5',
                  'tab': 2,
                  'label': 'Ziyarat Aminullah',
                  'note': 'Especially on 18 Dhul Hijjah.',
                },
              ],
              'buried': [
                {
                  'id': 'allamah_hilli',
                  'name': 'Allamah al-Hilli',
                  'diedAh': 726,
                  'note':
                      'Jurist and theologian, buried in the northern '
                      'iwan of the courtyard.',
                },
                {'id': 'nuh', 'name': 'Prophet Nuh (a.s.)'},
              ],
              'tips': ['Pray two units at the head side.'],
            },
          ],
        },
      ],
    },
  ],
});

/// Menu screens that cannot be rendered in a widget test, with the reason.
///
/// Empty at the moment. Qibla Finder used to be here, when it was a host for a
/// `WebViewWidget` that asserts unless a `WebViewPlatform` is registered; it
/// now draws its own compass and renders like any other screen.
const Set<String> _unrenderableMenuScreens = <String>{};

final List<_Screen> _screens = [
  for (final item in allHomeMenuItems)
    if (!_unrenderableMenuScreens.contains(item.label))
      _Screen(item.label, item.buildPage),
  // Reachable from the app bar rather than the menu.
  _Screen('About', () => AboutPage()),
  _Screen('All features', () => const AllFeaturesPage()),
  _Screen(
    'City picker',
    () => const Scaffold(body: CityPicker(timeZone: 'Asia/Baghdad')),
  ),
  _Screen(
    'City prayer times',
    () => const CityPrayerTimesPage(
      city: City(
        name: 'Karbala',
        countryCode: 'IQ',
        countryName: 'Iraq',
        latitude: 32.62,
        longitude: 44.03,
        population: 1218732,
        timeZone: 'Asia/Baghdad',
      ),
    ),
  ),
  // Reached from the Ziyarat Guide's front page (a menu screen above).
  _Screen(
    'Ziyarat Guide city',
    () => ZiyaratCityPage(city: _guideFixture.city('najaf')!),
  ),
  _Screen(
    'Ziyarat Guide site',
    () => ZiyaratSitePage(site: _guideFixture.site('imam_ali_shrine')!),
  ),
  // Reached from Learn Namaz (a menu screen above).
  _Screen(
    'Prayer steps',
    () => const PrayerStepsPage(prayer: DailyPrayer.fajr),
  ),
  _Screen('Wudu', () => const WuduPage()),
  // Home itself starts the whole app (deep links, notifications, sync), so
  // its sections are rendered on their own, laid out as Home lays them out.
  _Screen('Home sections', () => const _HomeSections()),
];

class _HomeSections extends StatelessWidget {
  const _HomeSections();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HomeHeader(onOpenSettings: () {}),
                const SizedBox(height: 18),
                HomePrayerTimesCard(
                  footer: ComingUpRow(onOpenCalendar: (_) {}),
                ),
              ],
            ),
          ),
          const ContinueSection(topSpacing: 18),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ShortcutsSection(onOpen: (_) {}, onOpenAllFeatures: () {}),
                const SizedBox(height: 18),
                const HadithOfTheDayCard(
                  hadith:
                      "Imam Ali (a.s.) said: 'Increase your silence and "
                      "your thoughts will flourish.'\n[Ghurar al-Hikam, no. "
                      '3725]',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

const List<_Viewport> _viewports = [
  _Viewport('a phone', Size(393, 852)),
  _Viewport('a tablet', Size(834, 1194)),
  _Viewport('a desktop window', Size(1440, 900)),
];

Future<void> _pump(
  WidgetTester tester,
  _Screen screen,
  _Viewport viewport,
  Brightness brightness,
) async {
  tester.view.physicalSize = viewport.size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    // Settings reads ThemeModeProvider, ThemePaletteProvider,
    // AppTextScaleProvider and LanguageProvider from the tree, exactly as
    // main.dart supplies them.
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeModeProvider()),
        ChangeNotifierProvider(create: (_) => ThemePaletteProvider()),
        ChangeNotifierProvider(create: (_) => AppTextScaleProvider()),
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
      ],
      child: MaterialApp(
        theme: buildAppTheme(brightness),
        home: screen.build(),
      ),
    ),
  );

  // Screens kick off async loads in initState. pumpAndSettle would hang on any
  // screen with a repeating animation, so drain a bounded number of frames.
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}
