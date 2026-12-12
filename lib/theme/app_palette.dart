import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import 'shia_colors.dart';

/// The Colour setting: the hue the whole app is drawn in.
///
/// [brown] is the revamp's own palette (docs/DESIGN_SPEC.md, "Colour
/// tokens"). Every other palette is that palette recoloured token by token
/// in OKLCH: each token keeps its perceived lightness, takes the palette's
/// hue, and has its colourfulness scaled. Lightness is what contrast
/// follows, so the spec's ratios carry over to every palette
/// (test/app_theme_test.dart checks them all).
///
/// The gold (the prayer card's one button, the current prayer's highlight)
/// is recoloured too, softer than the accent: a light mint in green, a
/// light grey in gray. Success and danger mean the same thing in every
/// palette and are left as they are.
///
/// [clear] is the exception to "recoloured": its prayer card is a white
/// card like any other, with the page's text on it and the accent for its
/// button, so nothing on the page is dark or strongly coloured.
///
/// [AppPalette.custom] is the brown recoloured to any hue at any intensity
/// the reader picks, the same way the presets are, so its contrast holds
/// too. Presets compare by identity; a custom palette by its hue and
/// intensity.
@immutable
class AppPalette {
  const AppPalette._(this.name, this._tint) : _hue = null, _intensity = null;

  static const brown = AppPalette._('brown', null);
  static const clear = AppPalette._(
    'clear',
    _Tint(
      neutralHue: 250,
      neutral: 0,
      accentHue: 250,
      accent: 0.5,
      plainCard: true,
    ),
  );
  static const gray = AppPalette._(
    'gray',
    _Tint(neutralHue: 0, neutral: 0, accentHue: 0, accent: 0),
  );
  static const green = AppPalette._(
    'green',
    _Tint(neutralHue: 150, neutral: 0.7, accentHue: 148, accent: 1.5),
  );
  static const teal = AppPalette._(
    'teal',
    _Tint(neutralHue: 195, neutral: 0.7, accentHue: 195, accent: 1.3),
  );
  static const blue = AppPalette._(
    'blue',
    _Tint(neutralHue: 266, neutral: 0.9, accentHue: 266, accent: 1.6),
  );
  static const purple = AppPalette._(
    'purple',
    _Tint(neutralHue: 305, neutral: 0.8, accentHue: 305, accent: 1.4),
  );
  static const maroon = AppPalette._(
    'maroon',
    _Tint(neutralHue: 5, neutral: 0.7, accentHue: 5, accent: 1.4),
  );

  /// The preset palettes, in the order the setting lists them.
  static const List<AppPalette> values = [
    brown,
    clear,
    gray,
    green,
    teal,
    blue,
    purple,
    maroon,
  ];

  /// [name] of every [AppPalette.custom], and the start of its stored value.
  static const String customName = 'custom';

  /// The most colourful [AppPalette.custom] (its [intensity]): a little past
  /// the most colourful preset (blue, 160).
  static const int maxIntensity = 200;

  /// The brown recoloured to [hue] (OKLCH degrees, 0-359) at [intensity]
  /// (percent of the brown's colourfulness, 0-[maxIntensity]). The page's
  /// greys take the hue at about half the accent's colourfulness, as the
  /// presets do.
  factory AppPalette.custom({required int hue, required int intensity}) {
    final h = hue % 360;
    final i = intensity.clamp(0, maxIntensity);
    final accent = i / 100;
    return AppPalette._custom(
      h,
      i,
      _Tint(
        neutralHue: h.toDouble(),
        neutral: math.min(0.9, accent * 0.55),
        accentHue: h.toDouble(),
        accent: accent,
      ),
    );
  }

  const AppPalette._custom(this._hue, this._intensity, _Tint tint)
    : name = customName,
      _tint = tint;

  /// The custom palette to start from when [from] is on screen: [from]
  /// itself when it is custom, otherwise a custom one of its hue and
  /// intensity - the brown's for brown, the accent's for the others.
  factory AppPalette.customFrom(AppPalette from) {
    if (from.isCustom) return from;
    final tint = from._tint;
    if (tint == null || tint.plainCard) {
      return AppPalette.custom(hue: brownHue, intensity: 100);
    }
    return AppPalette.custom(
      hue: tint.accentHue.round(),
      intensity: (tint.accent * 100).round(),
    );
  }

  /// The accent of `AppPalette.custom(hue: hue, intensity: intensity)` in
  /// [brightness], worked out alone and not cached: for the custom color's
  /// slider tracks, which sample many hues at once.
  static Color customAccent(int hue, int intensity, Brightness brightness) =>
      _recolour(
        ShiaColors.forBrightness(brightness).accent,
        (hue % 360).toDouble(),
        intensity.clamp(0, maxIntensity) / 100,
      );

  /// The brown accent's own hue, where a custom palette starts.
  static final int brownHue = _toOklch(ShiaColors.light.accent).$3.round();

  /// The palette's key: its preset's name, or [customName].
  final String name;
  final _Tint? _tint;
  final int? _hue;
  final int? _intensity;

  bool get isCustom => _hue != null;

  /// A custom palette's hue (OKLCH degrees); null for a preset.
  int? get hue => _hue;

  /// A custom palette's intensity (percent); null for a preset.
  int? get intensity => _intensity;

  /// What the Color setting stores: the preset's [name], or
  /// `custom:<hue>:<intensity>`.
  String get storageValue => isCustom ? '$customName:$_hue:$_intensity' : name;

  static final Map<(AppPalette, Brightness), ShiaColors> _cache = {};

  /// This palette's tokens for [brightness].
  ShiaColors colors(Brightness brightness) {
    final cached = _cache[(this, brightness)];
    if (cached != null) return cached;
    // A slider drag makes a new custom palette every frame: keep only the
    // latest custom one rather than every hue it passed through.
    if (isCustom) {
      _cache.removeWhere((key, _) => key.$1.isCustom && key.$1 != this);
    }
    final tint = _tint;
    return _cache[(this, brightness)] = tint == null
        ? ShiaColors.forBrightness(brightness)
        : tint.apply(ShiaColors.forBrightness(brightness));
  }

  /// The palette [value] (a [storageValue]) names, or null when it names
  /// none.
  static AppPalette? parse(String? value) {
    if (value == null) return null;
    for (final palette in values) {
      if (palette.name == value) return palette;
    }
    final parts = value.split(':');
    if (parts.length == 3 && parts[0] == customName) {
      final hue = int.tryParse(parts[1]);
      final intensity = int.tryParse(parts[2]);
      if (hue != null && intensity != null) {
        return AppPalette.custom(hue: hue, intensity: intensity);
      }
    }
    return null;
  }

  /// The palette's name in the setting.
  String label([AppLocalizations? l10n]) {
    final s = l10n ?? L10n.current;
    if (isCustom) return s.paletteCustom;
    return switch (name) {
      'clear' => s.paletteClear,
      'gray' => s.paletteGray,
      'green' => s.paletteGreen,
      'teal' => s.paletteTeal,
      'blue' => s.paletteBlue,
      'purple' => s.palettePurple,
      'maroon' => s.paletteMaroon,
      _ => s.paletteBrown,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppPalette &&
          isCustom &&
          other.isCustom &&
          other._hue == _hue &&
          other._intensity == _intensity);

  @override
  int get hashCode =>
      isCustom ? Object.hash(name, _hue, _intensity) : name.hashCode;

  @override
  String toString() => 'AppPalette($storageValue)';
}

/// How a palette recolours the brown one. The accent tokens (the accent,
/// the prayer card and what sits on it, the tinted notice) and the neutral
/// ones (grounds, text, lines, glass) each get a hue (OKLCH degrees) and a
/// factor for their chroma: 0 is grey, 1 as colourful as the brown. Gold
/// takes the accent's hue at a little over half its factor.
///
/// [plainCard] draws the prayer card as a surface card instead (see
/// [AppPalette.clear]).
class _Tint {
  const _Tint({
    required this.neutralHue,
    required this.neutral,
    required this.accentHue,
    required this.accent,
    this.plainCard = false,
  });

  final double neutralHue;
  final double neutral;
  final double accentHue;
  final double accent;
  final bool plainCard;

  ShiaColors apply(ShiaColors c) {
    Color n(Color color) => _recolour(color, neutralHue, neutral);
    Color a(Color color) => _recolour(color, accentHue, accent);
    final recoloured = _recoloured(c, n, a);
    if (!plainCard) return recoloured;
    final r = recoloured;
    return r.copyWith(
      prayerCard: r.surface,
      prayerCardBorder: r.line,
      onPrayerCard: r.text,
      onPrayerCardMuted: r.textMuted,
      gold: r.accent,
      onGold: r.onAccent,
      tintedNotice: r.well,
    );
  }

  ShiaColors _recoloured(
    ShiaColors c,
    Color Function(Color) n,
    Color Function(Color) a,
  ) {
    return ShiaColors(
      ground: n(c.ground),
      readerGround: n(c.readerGround),
      surface: n(c.surface),
      well: n(c.well),
      line: n(c.line),
      divider: n(c.divider),
      readerDivider: n(c.readerDivider),
      text: n(c.text),
      textMuted: n(c.textMuted),
      translation: n(c.translation),
      accent: a(c.accent),
      onAccent: n(c.onAccent),
      prayerCard: a(c.prayerCard),
      prayerCardBorder: a(c.prayerCardBorder),
      onPrayerCard: a(c.onPrayerCard),
      onPrayerCardMuted: a(c.onPrayerCardMuted),
      gold: _recolour(c.gold, accentHue, accent * 0.6),
      onGold: n(c.onGold),
      tintedNotice: a(c.tintedNotice),
      chevron: n(c.chevron),
      success: c.success,
      danger: c.danger,
      glass: n(c.glass),
      glassSolid: n(c.glassSolid),
      glassBorder: n(c.glassBorder),
      glassShadow: n(c.glassShadow),
    );
  }
}

/// [color] with its OKLCH hue set to [hue] and its chroma scaled by
/// [chroma], keeping its lightness and alpha. Chroma is pulled back until
/// the result fits in sRGB, so a vivid hue never clips to a different
/// lightness.
Color _recolour(Color color, double hue, double chroma) {
  final (l, c, _) = _toOklch(color);
  // White, black and greys stay as they are.
  if (c < 1e-4) return color;
  final target = c * chroma;
  var rgb = _fromOklch(l, target, hue);
  if (!_inGamut(rgb)) {
    var lo = 0.0, hi = target;
    for (var i = 0; i < 24; i++) {
      final mid = (lo + hi) / 2;
      if (_inGamut(_fromOklch(l, mid, hue))) {
        lo = mid;
      } else {
        hi = mid;
      }
    }
    rgb = _fromOklch(l, lo, hue);
  }
  int channel(double linear) =>
      (_toSrgb(linear.clamp(0.0, 1.0)) * 255).round().clamp(0, 255);
  return Color.fromARGB(
    (color.a * 255).round(),
    channel(rgb.$1),
    channel(rgb.$2),
    channel(rgb.$3),
  );
}

bool _inGamut((double, double, double) rgb) {
  const e = 1e-6;
  bool ok(double v) => v >= -e && v <= 1 + e;
  return ok(rgb.$1) && ok(rgb.$2) && ok(rgb.$3);
}

double _toLinear(double c) =>
    c <= 0.04045 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();

double _toSrgb(double c) => c <= 0.0031308
    ? 12.92 * c
    : 1.055 * math.pow(c, 1 / 2.4).toDouble() - 0.055;

double _cbrt(double v) =>
    v < 0 ? -math.pow(-v, 1 / 3).toDouble() : math.pow(v, 1 / 3).toDouble();

/// Björn Ottosson's OKLab, as lightness, chroma and hue (degrees).
(double, double, double) _toOklch(Color color) {
  final r = _toLinear(color.r), g = _toLinear(color.g), b = _toLinear(color.b);
  final l = _cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b);
  final m = _cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b);
  final s = _cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);
  final lightness = 0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s;
  final a = 1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s;
  final bb = 0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s;
  return (
    lightness,
    math.sqrt(a * a + bb * bb),
    (math.atan2(bb, a) * 180 / math.pi) % 360,
  );
}

/// Linear sRGB, possibly out of range, for an OKLCH colour.
(double, double, double) _fromOklch(double lightness, double c, double hue) {
  final h = hue * math.pi / 180;
  final a = c * math.cos(h), b = c * math.sin(h);
  final l = math.pow(lightness + 0.3963377774 * a + 0.2158037573 * b, 3);
  final m = math.pow(lightness - 0.1055613458 * a - 0.0638541728 * b, 3);
  final s = math.pow(lightness - 0.0894841775 * a - 1.2914855480 * b, 3);
  return (
    4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
    -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
    -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s,
  );
}
