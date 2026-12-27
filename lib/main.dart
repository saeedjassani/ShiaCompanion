import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:material_ui/material_ui.dart';

import 'widgets/azan_playing_banner.dart';
import 'widgets/now_playing_capsule.dart';

import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:provider/provider.dart';
import 'package:shia_companion/firebase_options.dart';
import 'package:shia_companion/pages/deep_link_launch_page.dart';
import 'package:shia_companion/pages/delete_account_page.dart';
import 'package:shia_companion/pages/home/color_card.dart';
import 'package:shia_companion/pages/setup/first_run_setup_page.dart';
import 'package:shia_companion/services/audio_download_store.dart';
import 'package:shia_companion/services/account_service.dart';
import 'package:shia_companion/services/analytics_service.dart';
import 'package:shia_companion/services/azan_playback_service.dart';
import 'package:shia_companion/services/first_run_setup.dart';
import 'package:shia_companion/services/whats_new_service.dart';
import 'package:shia_companion/services/session_refresh_service.dart';
import 'package:shia_companion/utils/app_text_scale.dart';
import 'package:shia_companion/utils/language_provider.dart';
import 'package:shia_companion/utils/theme_mode.dart';
import 'package:shia_companion/utils/theme_palette.dart';
import 'package:shia_companion/utils/urdu_font.dart';
import 'package:shia_companion/theme/app_palette.dart';
import 'package:shia_companion/theme/app_theme.dart';
import 'package:flutter/foundation.dart' show kDebugMode, kIsWeb;
import 'package:flutter/services.dart' show BrowserContextMenu;
import 'package:shia_companion/utils/crash_reporting.dart';
import 'package:shia_companion/utils/network_utils.dart';
import 'package:shia_companion/utils/old_android_certificates.dart';
import 'package:shia_companion/utils/shared_preferences.dart';
import 'package:shia_companion/utils/webview_registry.dart'
    if (dart.library.js_interop) 'package:shia_companion/utils/webview_registry_web.dart';

import 'constants.dart';
import 'l10n/l10n.dart';
import 'l10n/roman_urdu.dart';
import 'navigation/app_shell.dart';
import 'navigation/keyboard_shortcuts.dart';
import 'pages/widget_preview_page.dart';
import 'services/smart_actions_service.dart';
import 'utils/deep_links.dart';
import 'widgets/app_toast.dart';
import 'widgets/audio_download_button.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // A local asset read, started first so it runs alongside the plugin and
  // Firebase start-up below: by the first frame Home's Today has it.
  final zikrIndex = SessionRefreshService.loadItemsFromAssets();

  if (kIsWeb) {
    usePathUrlStrategy();
    // Flutter Web defers to the browser's own right-click menu by default
    // and suppresses its own SelectableRegion/SelectionArea toolbar entirely
    // - so ZikrPage's custom contextMenuBuilder (Suggest a correction,
    // alongside Copy and Select All) never has a chance to render until this
    // runs.
    // Selecting text itself still worked without it; only the menu that
    // acts on a selection was missing.
    await BrowserContextMenu.disableContextMenu();
  }

  // Must run before any AudioPlayer is constructed - it swaps in the handler
  // that keeps zikr audio playing, with a notification, once the app is
  // backgrounded or the screen locks.
  //
  // The channel name is a fixed category label, shown by Android next to the
  // app name in the notification's small header line - it can never be the
  // playing zikr's title, since the channel exists before any zikr is ever
  // opened. That title comes from the MediaItem each track carries instead
  // (see ZikrAudioPlayer), which is what the notification's own title reads.
  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.developer110.shia_companion.audio',
    androidNotificationChannelName: 'Recitation playback',
    // Keep the service in the foreground while paused. Letting it drop out
    // on pause (the default) left Android free to kill it once the app was
    // backgrounded, taking the notification - and the playlist - with it, so
    // a paused recitation could never be resumed from the lock screen.
    // Ongoing must be off for this: audio_service only allows an ongoing
    // notification when the service stops being foreground on pause. The
    // notification's own stop button still dismisses it.
    androidStopForegroundOnPause: false,
  );

  // Hears the native Azan player start and stop (an alarm, its notification),
  // so it and the recitation player never play over each other. No-op off
  // Android.
  AzanPlaybackService.initialize();

  final FirebaseApp app = await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  debugPrint('Firebase initialized: ${app.name}');
  unawaited(AnalyticsService.applyCollectionSetting());

  // Turn off Firestore's LRU cache garbage collection. Its periodic pass
  // (every few minutes for as long as the process lives, which with the
  // `audio` background mode can be hours) hard-asserts and aborts the whole
  // app when its LevelDB commit fails - TestFlight build 120 crashed exactly
  // there (LocalStore::CollectGarbage -> LevelDbTransaction::Commit) four
  // hours after launch. The cache only ever holds this user's handful of
  // small `users/{uid}/...` docs, so it never comes close to needing eviction.
  // Must be set before anything touches FirebaseFirestore.instance: the
  // native instance only reads these settings when it's first created, and
  // persistenceEnabled has to be non-null for cacheSizeBytes to be applied.
  if (!kIsWeb) {
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: true,
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    );
  }

  // Set up Crashlytics for native platforms
  if (!kIsWeb) {
    FlutterError.onError = (FlutterErrorDetails details) {
      // See isKnownSelectionGeometryNullCheckError: an open Flutter framework
      // bug, not something app code caused or can fully prevent, so it's
      // downgraded to non-fatal rather than taking the app down.
      if (isKnownSelectionGeometryNullCheckError(details)) {
        FirebaseCrashlytics.instance.recordFlutterError(details, fatal: false);
        return;
      }
      FirebaseCrashlytics.instance.recordFlutterFatalError(details);
    };
  }

  // Setup WebView for web platform
  registerWebViewWebImplementation();

  // Before anything goes over the network from Dart.
  trustMissingRootCertificates();

  await NetworkUtils().initialize();

  // A finished offline download says so wherever the reader has got to.
  AudioDownloadStore.instance.results.listen(showAudioDownloadResult);

  // Decided before the first frame, so a fresh install opens straight on
  // setup rather than on Home with setup sliding over it.
  await SP.init();
  final urduFont = LanguageProvider.savedLanguagesUseUrduFont()
      ? UrduFont.ensureLoaded()
      : null;
  restoreDayPreferences();
  final showFirstRunSetup = await FirstRunSetup.resolveOnLaunch();
  if (FirstRunSetup.freshInstallThisLaunch) {
    await AccountService.signOutLeftoverFromEarlierInstall();
    // Setup's theme step offers the colors; Home's card is for updates.
    await HomeColorCard.markDismissed();
  }
  // A location stored before Automatic's prayer method: find its country.
  unawaited(
    resolvePrayerLocationCountryOnLaunch(
      freshInstall: FirstRunSetup.freshInstallThisLaunch,
    ),
  );
  await WhatsNewService.resolveOnLaunch(
    freshInstall: FirstRunSetup.freshInstallThisLaunch,
  );
  await zikrIndex;
  // A local asset, so on a device it is quick enough to wait for, and Urdu
  // doesn't open in the system font and then change. The web downloads it,
  // so there the first frame doesn't wait.
  if (urduFont != null && !kIsWeb) await urduFont;

  // Siri and the Shortcuts app on iOS: an intent that launched the app is
  // waiting to hear Dart can take it.
  unawaited(SmartActionsService.instance.start());

  runApp(MyApp(showFirstRunSetup: showFirstRunSetup));
}

enum _AppLaunchDestination { home, deleteAccount, widgetPreview }

_AppLaunchDestination _resolveLaunchDestination(Uri uri) {
  final segments = uri.pathSegments
      .where((segment) => segment.trim().isNotEmpty)
      .toList();
  if (segments.length == 1 && segments.first == 'delete-account') {
    return _AppLaunchDestination.deleteAccount;
  }
  if (kDebugMode &&
      segments.length == 1 &&
      segments.first == 'widget-preview') {
    return _AppLaunchDestination.widgetPreview;
  }
  return _AppLaunchDestination.home;
}

// Built once each: MyApp rebuilds on every frame of a text size slider drag.
final Map<(Brightness, AppPalette, bool), ThemeData> _themes = {};

/// The theme for [brightness] in [palette], in the Urdu font while the app
/// shows Urdu ([LanguageProvider.usesUrduFont]).
ThemeData _themeFor(Brightness brightness, AppPalette palette, bool urdu) {
  // A custom color's sliders make a new palette every frame of a drag: keep
  // the themes of the latest only.
  if (palette.isCustom) {
    _themes.removeWhere((key, _) => key.$2.isCustom && key.$2 != palette);
  }
  return _themes[(brightness, palette, urdu)] ??= buildAppTheme(
    brightness,
    palette: palette,
    fontFamily: urdu ? UrduFont.family : null,
  );
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key, this.showFirstRunSetup = false}) : super(key: key);

  /// Open on first-run setup, then on the tabs (see FirstRunGate).
  final bool showFirstRunSetup;

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    Widget buildHomePage() =>
        FirstRunGate(showSetup: showFirstRunSetup, child: const AppShell());

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => ThemeModeProvider()),
        ChangeNotifierProvider(create: (context) => ThemePaletteProvider()),
        ChangeNotifierProvider(create: (context) => AppTextScaleProvider()),
        ChangeNotifierProvider(create: (context) => LanguageProvider()),
      ],
      child:
          Consumer4<
            ThemeModeProvider,
            ThemePaletteProvider,
            AppTextScaleProvider,
            LanguageProvider
          >(
            builder:
                (
                  context,
                  themeModeProvider,
                  paletteProvider,
                  textScaleProvider,
                  languageProvider,
                  _,
                ) {
                  final palette = paletteProvider.palette;
                  final urdu = languageProvider.usesUrduFont;
                  return MaterialApp(
                    navigatorKey: appNavigatorKey,
                    title: appName,
                    // Always explicit, rather than left to Flutter's own resolution, so
                    // the language the UI is in is the one LanguageProvider reports
                    // (and L10n.current serves outside the widget tree).
                    locale: languageProvider.locale,
                    supportedLocales: AppLocalizations.supportedLocales,
                    localizationsDelegates: const [
                      AppLocalizations.delegate,
                      // Before Flutter's own, which would show it in Urdu.
                      ...romanUrduFlutterDelegates,
                      // Cupertino, Material and widgets, from package:material_ui.
                      ...GlobalMaterialLocalizations.delegates,
                      // After Material's, whose first load resets intl's date symbols.
                      IntlSymbolsDelegate(),
                    ],
                    // The in-app Text size setting, layered over the system's own
                    // text scale for every route, dialog and sheet under the navigator.
                    builder: (context, child) => BackOnEscape(
                      // flutter_markdown_plus (the reader) and fl_chart still read
                      // package:flutter/material.dart's Theme, a different class from
                      // material_ui's since Flutter 3.47. The bridge mirrors the app's
                      // colours and text styles into it - without it they'd get the
                      // light fallback theme even in dark mode. Drop it once they move
                      // to material_ui.
                      // ignore: deprecated_member_use
                      child: MaterialUiCompatibilityBridge(
                        child: textScaleProvider.apply(
                          context,
                          // The Azan's controls and a playing playlist float over every
                          // page until they are stopped.
                          Stack(
                            children: [
                              Positioned.fill(child: child ?? const SizedBox()),
                              const NowPlayingCapsule(),
                              const AzanPlayingBanner(),
                            ],
                          ),
                        ),
                      ),
                    ),
                    theme: _themeFor(Brightness.light, palette, urdu),
                    darkTheme: _themeFor(Brightness.dark, palette, urdu),
                    themeMode: themeModeProvider.themeMode,
                    home: switch (_resolveLaunchDestination(Uri.base)) {
                      _AppLaunchDestination.deleteAccount =>
                        const DeleteAccountPage(),
                      _AppLaunchDestination.widgetPreview =>
                        const WidgetPreviewPage(),
                      _AppLaunchDestination.home => buildHomePage(),
                    },
                    onGenerateRoute: (settings) {
                      if (settings.name == '/delete-account') {
                        return MaterialPageRoute(
                          builder: (_) => const DeleteAccountPage(),
                          settings: settings,
                        );
                      }
                      if (kDebugMode && settings.name == '/widget-preview') {
                        return MaterialPageRoute(
                          builder: (_) => const WidgetPreviewPage(),
                          settings: settings,
                        );
                      }
                      if (isReservedNonZikrRouteName(settings.name)) {
                        return _ignoredPlatformRoute(
                          settings,
                          fallbackBuilder: (_) => buildHomePage(),
                        );
                      }
                      // Web only: give a shared link a route of its own so the launch URL
                      // survives start-up. Without this the name falls through to
                      // onUnknownRoute, which mounts home and then removes itself,
                      // rewriting the address bar to "/" on the way out. Native builds
                      // report "/" here and receive their links through app_links, so
                      // this never runs for them.
                      if (kIsWeb) {
                        final launchRoute = _launchDeepLinkRoute(settings);
                        if (launchRoute != null) {
                          return launchRoute;
                        }
                      }
                      return null;
                    },
                    onUnknownRoute: (settings) {
                      return _ignoredPlatformRoute(
                        settings,
                        fallbackBuilder: (_) => buildHomePage(),
                      );
                    },
                    navigatorObservers: [
                      // No FirebaseAnalyticsObserver: routes here are pushed without
                      // names, so it logged blank screens on mobile and double-counted
                      // every screen that also calls trackScreen. AnalyticsService.screen
                      // is the single source of screen views, on every platform.
                      routeObserver,
                      toastRouteObserver,
                      nowPlayingRouteObserver,
                    ],
                  );
                },
          ),
    );
  }
}

/// Builds the route for a link the web app booted into, or null when the name
/// is not a deep link.
///
/// Navigator splits an initial route like /zikr/<slug> into "/", "/zikr" and
/// "/zikr/<slug>", generating what it can and discarding the rest, so home
/// stays underneath and back still reaches it. A library chapter link yields
/// the chapter over its chapter list the same way.
Route<void>? _launchDeepLinkRoute(RouteSettings settings) {
  final target = parseLaunchRouteName(settings.name);
  if (target == null) return null;

  webLaunchDeepLinkHandled = true;
  return MaterialPageRoute<void>(
    builder: (_) => DeepLinkLaunchPage(target: target),
    settings: settings,
  );
}

Route<void> _ignoredPlatformRoute(
  RouteSettings settings, {
  required WidgetBuilder fallbackBuilder,
}) {
  return PageRouteBuilder<void>(
    settings: settings,
    opaque: false,
    transitionDuration: Duration.zero,
    reverseTransitionDuration: Duration.zero,
    pageBuilder: (context, _, __) =>
        _IgnoredPlatformRoutePage(fallbackBuilder: fallbackBuilder),
  );
}

class _IgnoredPlatformRoutePage extends StatefulWidget {
  const _IgnoredPlatformRoutePage({required this.fallbackBuilder});

  final WidgetBuilder fallbackBuilder;

  @override
  State<_IgnoredPlatformRoutePage> createState() =>
      _IgnoredPlatformRoutePageState();
}

class _IgnoredPlatformRoutePageState extends State<_IgnoredPlatformRoutePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final navigator = Navigator.of(context);
      final route = ModalRoute.of(context);
      if (route != null && navigator.canPop()) {
        navigator.removeRoute(route);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!Navigator.of(context).canPop()) {
      return widget.fallbackBuilder(context);
    }

    return const IgnorePointer(child: SizedBox.expand());
  }
}
