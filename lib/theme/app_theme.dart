import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'app_palette.dart';
import 'shia_colors.dart';

/// The app's light or dark [ThemeData], built from [palette]'s
/// [ShiaColors].
///
/// [fontFamily], when given, is the font for all text that doesn't name its
/// own (Arabic does): the Urdu font while the app shows Urdu. With
/// [systemFontFirst] it draws only the letters the system font lacks: under
/// English menus its space, less than half as wide as theirs, would run the
/// words together.
///
/// The [ColorScheme] is spelled out role by role rather than generated with
/// `ColorScheme.fromSeed`: a brown seed gives every surface a pink cast,
/// which is exactly what the revamp moves away from. Every widget that
/// already reads `colorScheme.primary`, `onSurfaceVariant` and so on picks up
/// the new palette without changes.
ThemeData buildAppTheme(
  Brightness brightness, {
  String? fontFamily,
  bool systemFontFirst = false,
  AppPalette palette = AppPalette.brown,
}) {
  final c = palette.colors(brightness);
  final scheme = _colorScheme(brightness, palette);
  var fontFamilyFallback = kIsWeb
      ? const ['Roboto', 'Scheherazade']
      : fontFamily == null
      ? null
      : [_systemFontFamily];
  if (fontFamily != null && systemFontFirst) {
    fontFamilyFallback = [fontFamily, if (kIsWeb) 'Scheherazade'];
    fontFamily = kIsWeb ? 'Roboto' : _systemFontFamily;
  }
  // For the component styles below, which don't come from the text theme.
  TextStyle withFont(TextStyle style) => fontFamily == null
      ? style
      : style.copyWith(
          fontFamily: fontFamily,
          fontFamilyFallback: fontFamilyFallback,
        );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    // No fallback on Android and iOS: Arabic-script letters the system font
    // lacks (Urdu, Persian and Arabic app text) come from the system's own
    // Arabic font. The engine never offers a bundled font for a missing
    // letter (AssetFontManager::onMatchFamilyStyleCharacter returns nothing),
    // so menus can't land on Qalam. A bundled fallback would do harm: Flutter
    // only falls back to the system font when none of a style's families can
    // be found, and the theme's own family isn't always one it can (Android's
    // font list calls Roboto "sans-serif"). The fallback is then the only font
    // a style has, and Scheherazade, which has Latin letters, drew all English
    // text serif.
    //
    // The web engine finds fallback fonts its own way, so there Scheherazade
    // draws Arabic script, behind Roboto (the engine's own default) so that
    // it never gets the Latin.
    //
    // A [fontFamily] (the Urdu font) holds Arabic-script letters alone, and
    // being found it stops the engine falling back to the system font for
    // the rest: on Android a Latin letter would go to whichever of the
    // system's fallback fonts has it first. So the system font is named
    // after it, under the name each platform knows it by.
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    colorScheme: scheme,
    scaffoldBackgroundColor: c.ground,
    canvasColor: c.ground,
    dividerColor: c.divider,
    extensions: <ThemeExtension<dynamic>>[c],
    appBarTheme: AppBarTheme(
      backgroundColor: c.ground,
      foregroundColor: c.text,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      iconTheme: IconThemeData(color: c.accent),
      actionsIconTheme: IconThemeData(color: c.accent),
      titleTextStyle: withFont(ShiaText.cardTitle.copyWith(color: c.text)),
      systemOverlayStyle: systemOverlayStyleFor(brightness, ground: c.ground),
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: c.accent,
      unselectedLabelColor: c.textMuted,
      indicatorColor: c.accent,
      dividerColor: Colors.transparent,
    ),
    cardTheme: CardThemeData(
      color: c.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: c.line),
      ),
    ),
    dividerTheme: DividerThemeData(color: c.divider, thickness: 1),
    listTileTheme: ListTileThemeData(iconColor: c.accent),
    // The revamp's dialog (RevampDialog): the ground, 24 px corners, the
    // section title and muted body text, so the simple confirmations still
    // built as an AlertDialog read the same.
    dialogTheme: DialogThemeData(
      backgroundColor: c.ground,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      titleTextStyle: withFont(ShiaText.sectionTitle.copyWith(color: c.text)),
      contentTextStyle: withFont(ShiaText.body.copyWith(color: c.textMuted)),
    ),
    timePickerTheme: TimePickerThemeData(
      dayPeriodColor: WidgetStateColor.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? c.accent
            : Colors.transparent,
      ),
      dayPeriodTextColor: WidgetStateColor.resolveWith(
        (states) =>
            states.contains(WidgetState.selected) ? c.onAccent : c.textMuted,
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.surface,
      modalBackgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      dragHandleColor: c.chevron,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: c.surface,
      surfaceTintColor: Colors.transparent,
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: c.accent,
      foregroundColor: c.onAccent,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: c.accent,
      linearTrackColor: c.well,
    ),
  );
}

/// The system UI font's family name, as Flutter resolves it: iOS and macOS
/// register the San Francisco text face as `CupertinoSystemText` (what
/// Flutter's own Cupertino typography asks for), and Android's font list
/// names Roboto `sans-serif`.
String get _systemFontFamily => switch (defaultTargetPlatform) {
  TargetPlatform.iOS || TargetPlatform.macOS => 'CupertinoSystemText',
  _ => 'sans-serif',
};

/// Status and navigation bar styling over the ground: transparent status bar
/// with icons that read on it, and a navigation bar in the [ground] colour.
SystemUiOverlayStyle systemOverlayStyleFor(
  Brightness brightness, {
  required Color ground,
}) {
  final isDark = brightness == Brightness.dark;
  final iconBrightness = isDark ? Brightness.light : Brightness.dark;
  return SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: iconBrightness,
    // iOS names the status bar by its background, not its icons.
    statusBarBrightness: brightness,
    systemNavigationBarColor: ground,
    systemNavigationBarDividerColor: Colors.transparent,
    systemNavigationBarIconBrightness: iconBrightness,
  );
}

ColorScheme _colorScheme(Brightness brightness, AppPalette palette) {
  final c = palette.colors(brightness);
  final isDark = brightness == Brightness.dark;
  return ColorScheme(
    brightness: brightness,
    primary: c.accent,
    onPrimary: c.onAccent,
    primaryContainer: c.tintedNotice,
    onPrimaryContainer: c.text,
    // One hue: secondary is the accent too, so nothing in the app picks up
    // a second, unplanned hue.
    secondary: c.accent,
    onSecondary: c.onAccent,
    secondaryContainer: c.tintedNotice,
    onSecondaryContainer: c.text,
    // And one gold, where it reads (dark); on the light ground gold is too
    // faint for the calendar's text, so the accent stands in.
    tertiary: isDark ? c.gold : c.accent,
    onTertiary: isDark ? c.onGold : c.onAccent,
    tertiaryContainer: c.well,
    onTertiaryContainer: c.text,
    error: c.danger,
    onError: isDark ? const Color(0xFF601410) : Colors.white,
    errorContainer: isDark ? const Color(0xFF8C1D18) : const Color(0xFFF9DEDC),
    onErrorContainer: isDark
        ? const Color(0xFFF9DEDC)
        : const Color(0xFF410E0B),
    surface: c.ground,
    onSurface: c.text,
    onSurfaceVariant: c.textMuted,
    // Halfway between the well and the line: #EDE5DA in brown.
    surfaceDim: isDark ? c.ground : Color.lerp(c.well, c.line, 0.5)!,
    surfaceBright: isDark ? c.line : c.surface,
    surfaceContainerLowest: isDark ? c.ground : c.surface,
    surfaceContainerLow: c.surface,
    surfaceContainer: c.surface,
    surfaceContainerHigh: isDark ? c.well : c.surface,
    surfaceContainerHighest: c.well,
    outline: c.chevron,
    outlineVariant: c.line,
    shadow: Colors.black,
    scrim: Colors.black,
    inverseSurface: c.text,
    onInverseSurface: c.ground,
    inversePrimary: palette
        .colors(isDark ? Brightness.light : Brightness.dark)
        .accent,
    // No elevation tint anywhere: it is what turned surfaces pink.
    surfaceTint: Colors.transparent,
  );
}
