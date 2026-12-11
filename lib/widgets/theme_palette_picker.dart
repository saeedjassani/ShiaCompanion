import 'dart:async';
import 'dart:math' as math;

import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../services/analytics_service.dart';
import '../theme/app_palette.dart';
import '../theme/shia_colors.dart';
import '../utils/theme_palette.dart';
import 'choice_sheet.dart';

/// Asks which [AppPalette] to draw the app in, and applies it straight
/// away. The last row, Custom, opens [showCustomPaletteSheet].
Future<void> showThemePalettePicker(BuildContext context) async {
  final provider = context.read<ThemePaletteProvider>();
  final current = provider.palette;
  final l10n = context.l10n;

  final selected = await showChoiceSheet<AppPalette>(
    context,
    title: l10n.settingsColor,
    current: current,
    choices: [
      for (final palette in AppPalette.values)
        Choice(palette, palette.label(l10n), leading: PaletteSwatch(palette)),
      Choice(
        AppPalette.customFrom(current),
        l10n.paletteCustom,
        leading: current.isCustom
            ? PaletteSwatch(current)
            : const CustomPaletteSwatch(),
      ),
    ],
  );

  if (selected == null || !context.mounted) return;
  if (selected.isCustom) {
    await showCustomPaletteSheet(context, source: 'settings');
    return;
  }
  if (selected == current) return;
  await choosePalette(context, selected, source: 'settings');
}

/// Saves [palette] and logs the change, with where it was picked
/// ([source]: settings, setup, home_card); for the swatches in setup and on
/// Home too.
Future<void> choosePalette(
  BuildContext context,
  AppPalette palette, {
  required String source,
}) async {
  final provider = context.read<ThemePaletteProvider>();
  if (provider.palette == palette) return;
  await provider.setPalette(palette);
  _logPaletteChange(palette, source);
}

void _logPaletteChange(AppPalette palette, String source) {
  unawaited(
    AnalyticsService.feature(
      'theme_palette_changed',
      label: 'Color changed',
      parameters: {
        'theme_palette': palette.name,
        'source': source,
        if (palette.isCustom) ...{
          'hue': palette.hue!,
          'intensity': palette.intensity!,
        },
      },
    ),
  );
}

/// Lets the reader draw the app in a color of their own: a hue and an
/// intensity, each a slider, starting from the color on screen. The app
/// follows each slider as it moves and saves once it is let go; the
/// page's text keeps its contrast whatever is chosen, since a custom
/// color recolours the brown as the presets do ([AppPalette.custom]).
Future<void> showCustomPaletteSheet(
  BuildContext context, {
  required String source,
}) async {
  final provider = context.read<ThemePaletteProvider>();
  final before = provider.palette;
  await showRevampSheet<void>(
    context,
    title: context.l10n.paletteCustomTitle,
    builder: (context) => _CustomPaletteEditor(start: before),
  );
  final after = provider.palette;
  if (after != before) _logPaletteChange(after, source);
}

class _CustomPaletteEditor extends StatefulWidget {
  const _CustomPaletteEditor({required this.start});

  final AppPalette start;

  @override
  State<_CustomPaletteEditor> createState() => _CustomPaletteEditorState();
}

class _CustomPaletteEditorState extends State<_CustomPaletteEditor> {
  late int _hue;
  late int _intensity;

  @override
  void initState() {
    super.initState();
    final custom = AppPalette.customFrom(widget.start);
    _hue = custom.hue!;
    _intensity = custom.intensity!;
  }

  AppPalette get _palette =>
      AppPalette.custom(hue: _hue, intensity: _intensity);

  void _set({int? hue, int? intensity}) {
    setState(() {
      _hue = hue ?? _hue;
      _intensity = intensity ?? _intensity;
    });
    context.read<ThemePaletteProvider>().preview(_palette);
  }

  void _save() {
    final provider = context.read<ThemePaletteProvider>();
    provider.preview(_palette);
    unawaited(provider.save());
  }

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    final l10n = context.l10n;
    final brightness = Theme.of(context).brightness;
    final palette = _palette;
    final locale = Localizations.localeOf(context).toString();
    String degrees(double v) =>
        '${NumberFormat.decimalPattern(locale).format(v.round())}°';
    String percent(double v) =>
        NumberFormat.percentPattern(locale).format(v.round() / 100);

    // The hue track at a colourful intensity even while the intensity is
    // low, so it still shows which hue is where.
    final trackIntensity = math.max(_intensity, 100);
    final hueStops = [
      for (var h = 0; h <= 360; h += 30)
        AppPalette.customAccent(h, trackIntensity, brightness),
    ];
    final intensityStops = [
      for (var i = 0; i <= AppPalette.maxIntensity; i += 25)
        AppPalette.customAccent(_hue, i, brightness),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            PaletteHomePreview(colors: palette.colors(Brightness.light)),
            const SizedBox(width: 12),
            PaletteHomePreview(colors: palette.colors(Brightness.dark)),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colors.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _GradientSlider(
                label: l10n.paletteCustomHue,
                stops: hueStops,
                value: _hue.toDouble(),
                max: 359,
                format: degrees,
                onChanged: (v) => _set(hue: v.round()),
                onChangeEnd: (_) => _save(),
              ),
              const SizedBox(height: 6),
              _GradientSlider(
                label: l10n.paletteCustomIntensity,
                stops: intensityStops,
                value: _intensity.toDouble(),
                max: AppPalette.maxIntensity.toDouble(),
                format: percent,
                onChanged: (v) => _set(intensity: v.round()),
                onChangeEnd: (_) => _save(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A labelled slider whose track is a gradient through [stops], start to
/// end, under a plain round thumb.
class _GradientSlider extends StatelessWidget {
  const _GradientSlider({
    required this.label,
    required this.stops,
    required this.value,
    required this.max,
    required this.format,
    required this.onChanged,
    required this.onChangeEnd,
  });

  final String label;
  final List<Color> stops;
  final double value;
  final double max;
  final String Function(double) format;
  final ValueChanged<double> onChanged;
  final ValueChanged<double> onChangeEnd;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: ShiaText.body.copyWith(color: colors.text),
              ),
            ),
            ExcludeSemantics(
              child: Text(
                format(value),
                style: ShiaText.secondary.copyWith(color: colors.textMuted),
              ),
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 12,
            trackShape: _GradientTrackShape(stops),
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 12),
            thumbColor: Colors.white,
            overlayColor: colors.accent.withValues(alpha: 0.14),
            showValueIndicator: ShowValueIndicator.never,
          ),
          child: Slider(
            value: value,
            max: max,
            semanticFormatterCallback: format,
            onChanged: onChanged,
            onChangeEnd: onChangeEnd,
          ),
        ),
      ],
    );
  }
}

class _GradientTrackShape extends SliderTrackShape with BaseSliderTrackShape {
  const _GradientTrackShape(this.stops);

  final List<Color> stops;

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required Offset thumbCenter,
    Offset? secondaryOffset,
    bool isEnabled = false,
    bool isDiscrete = false,
    required TextDirection textDirection,
  }) {
    final rect = getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
      isEnabled: isEnabled,
      isDiscrete: isDiscrete,
    );
    final ordered = textDirection == TextDirection.rtl
        ? stops.reversed.toList()
        : stops;
    context.canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(rect.height / 2)),
      Paint()..shader = LinearGradient(colors: ordered).createShader(rect),
    );
  }
}

/// The Custom row's swatch before a custom color is chosen: a wheel of
/// hues.
class CustomPaletteSwatch extends StatelessWidget {
  const CustomPaletteSwatch({super.key, this.size = 34});

  final double size;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: ShiaColors.of(context).line),
          gradient: SweepGradient(
            colors: [
              for (var h = 0; h <= 360; h += 30)
                AppPalette.customAccent(h, 130, brightness),
            ],
          ),
        ),
      ),
    );
  }
}

/// A small drawing of Home in [colors]: the title, the prayer card with its
/// button, three shortcuts and two lines of text. Setup's theme step and
/// the custom color's sheet show these.
class PaletteHomePreview extends StatelessWidget {
  const PaletteHomePreview({super.key, required this.colors});

  final ShiaColors colors;

  @override
  Widget build(BuildContext context) {
    Widget bar(double width, double height, Color color) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(height / 2),
      ),
    );
    final faint = Color.lerp(colors.line, colors.chevron, 0.2)!;

    return ExcludeSemantics(
      child: Container(
        width: 112,
        height: 170,
        padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
        decoration: BoxDecoration(
          color: colors.ground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: colors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            bar(60, 8, colors.text),
            const SizedBox(height: 8),
            Container(
              height: 44,
              padding: const EdgeInsets.all(8),
              alignment: AlignmentDirectional.bottomEnd,
              decoration: BoxDecoration(
                color: colors.prayerCard,
                borderRadius: BorderRadius.circular(10),
              ),
              child: bar(26, 10, colors.gold),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                for (var i = 0; i < 3; i++) ...[
                  if (i > 0) const SizedBox(width: 6),
                  Expanded(
                    child: Container(
                      height: 26,
                      decoration: BoxDecoration(
                        color: colors.well,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),
            bar(80, 6, colors.accent),
            const SizedBox(height: 8),
            bar(64, 6, faint),
          ],
        ),
      ),
    );
  }
}

/// [palette] as a circle, in the brightness on screen: its page ground on
/// the start half, its prayer card on the end half.
class PaletteSwatch extends StatelessWidget {
  const PaletteSwatch(this.palette, {super.key, this.size = 34});

  final AppPalette palette;
  final double size;

  @override
  Widget build(BuildContext context) {
    final shown = palette.colors(Theme.of(context).brightness);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: ShiaColors.of(context).line),
        ),
        clipBehavior: Clip.antiAlias,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: ColoredBox(color: shown.ground)),
            Expanded(child: ColoredBox(color: shown.prayerCard)),
          ],
        ),
      ),
    );
  }
}

/// One color to pick: its [PaletteSwatch] in a 48 px target, ringed in the
/// accent while it is the one chosen. Setup's theme step and Home's color
/// card lay out a row of these.
class PaletteDot extends StatelessWidget {
  const PaletteDot({
    super.key,
    required this.palette,
    required this.selected,
    required this.onTap,
  });

  /// The tap target's side.
  static const double size = 48;

  final AppPalette palette;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    return Semantics(
      button: true,
      selected: selected,
      label: palette.label(context.l10n),
      child: Tooltip(
        message: palette.label(context.l10n),
        excludeFromSemantics: true,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Container(
            width: size,
            height: size,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? colors.accent : Colors.transparent,
                width: 2.4,
              ),
            ),
            child: palette.isCustom && !selected
                ? const CustomPaletteSwatch()
                : PaletteSwatch(palette),
          ),
        ),
      ),
    );
  }
}
