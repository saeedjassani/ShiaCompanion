import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../constants.dart' show arabicFont, trackScreen;
import '../../l10n/app_language.dart';
import '../../l10n/l10n.dart';
import '../../services/analytics_service.dart';
import '../../services/zikr_translations.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_theme.dart';
import '../../theme/shia_colors.dart';
import '../../utils/external_launch.dart';
import '../../utils/font_preferences.dart';
import '../../utils/full_screen.dart';
import '../../utils/shared_preferences.dart';
import '../../utils/theme_palette.dart';
import '../../utils/urdu_font.dart';
import '../../utils/zikr_wakelock.dart';
import '../../widgets/app_toast.dart';
import '../../widgets/glass_surface.dart';
import '../../widgets/now_playing_capsule.dart';
import '../../widgets/outline_icon.dart';
import '../../widgets/page_chrome.dart';
import '../../widgets/reader_text_sheet.dart'
    show ArabicFontCard, TextStepButton;
import 'slide_backgrounds.dart';
import 'zikr_content_parser.dart';
import 'zikr_slides.dart';

/// Preference keys of the slideshow's own settings. They stay on the device:
/// the laptop at a centre's projector is set up for its congregation, not for
/// whoever is signed in.
const String slideshowLinesKey = 'slideshow_lines';
const String slideshowDarkKey = 'slideshow_dark';
const String slideshowTextScaleKey = 'slideshow_text_scale';
const String slideshowFontKey = 'slideshow_font';
const String slideshowBackgroundKey = 'slideshow_background';
const String _slideshowHintKey = 'slideshow_hint_shown';

const double minSlideshowTextScale = 0.6;
const double maxSlideshowTextScale = 1.6;

/// Loads a zikr's translation into one language, numbered over the parts the
/// slideshow shows.
typedef SlideTranslationLoader = Future<ZikrDocumentTranslation?> Function(
  AppLanguage language,
);

/// Loads the zikr as an Arabic font draws it; null when that font's Quran
/// text cannot be read.
typedef SlideScriptLoader = Future<SlideScript?> Function(String font);

/// A zikr one segment at a time, filling the screen: for a projector or a TV
/// in front of a congregation, or for reciting without scrolling.
///
/// Each slide shows the Arabic, its transliteration and any number of
/// translations together, as chosen in the panel, and sizes its text to fill
/// the screen. Tap, swipe, the arrow keys and a presenter's remote move on.
class ZikrSlideshowPage extends StatefulWidget {
  ZikrSlideshowPage({
    super.key,
    required this.uid,
    required this.title,
    required this.script,
    required this.loadScript,
    required this.languages,
    required this.defaultLines,
    required this.loadTranslation,
    List<SlideBackground>? backgrounds,
    this.initialTab = 0,
    this.initialLine,
    this.onMoved,
  }) : backgrounds = backgrounds ?? (kIsWeb ? slideBackgrounds : const []);

  final String uid;
  final String title;

  /// The text as the reader shows it, in the reader's own [arabicFont].
  final SlideScript script;
  final SlideScriptLoader loadScript;

  /// The languages besides English it can be shown in.
  final List<AppLanguage> languages;

  /// The lines shown until someone chooses their own - see [shownSlideLines].
  final List<String> defaultLines;
  final SlideTranslationLoader loadTranslation;

  /// The photos offered behind the text: on the web, where a centre puts it
  /// on its big screen. Empty leaves only light and dark.
  final List<SlideBackground> backgrounds;

  /// Where the reader is: the part, and the line at the top of it (null for
  /// its beginning).
  final int initialTab;
  final int? initialLine;

  /// Told each slide moved to, so the reader can be left at the same place.
  final ValueChanged<ZikrSlide>? onMoved;

  @override
  State<ZikrSlideshowPage> createState() => _ZikrSlideshowPageState();
}

class _ZikrSlideshowPageState extends State<ZikrSlideshowPage> {
  static const Duration _chromeStays = Duration(seconds: 3);

  /// The share of the width, on the side reading comes from, where a tap goes
  /// back rather than on.
  static const double _backZone = 0.28;

  final FocusNode _focusNode = FocusNode(debugLabel: 'ZikrSlideshow');

  /// The font the Arabic is in: the reader's until another is chosen here.
  String _font = arabicFont;
  late SlideScript _script = widget.script;
  late List<ZikrSlide> _allSlides = _slidesOf(_script);

  static List<ZikrSlide> _slidesOf(SlideScript script) =>
      buildZikrSlides(script.tabContents, names: script.names);

  late final List<String> _offered = [
    if (_allSlides.any((s) => s.kind == ZikrSlideKind.verse) ||
        widget.languages.any((l) => l.code == arabicLanguageCode))
      arabicSlideLine,
    if (_allSlides.any((s) => s.transliteration != null))
      transliterationSlideLine,
    englishLanguageCode,
    for (final language in widget.languages)
      if (language.code != arabicLanguageCode) language.code,
  ];

  /// What was chosen last, languages this zikr lacks included, so opening
  /// one without Persian does not forget the Persian.
  List<String>? _chosen;
  late List<String> _lines;
  double _textScale = 1;
  SlideBackground? _background;

  /// Null follows the app's own theme.
  bool? _dark;

  final Map<String, ZikrDocumentTranslation> _translations = {};
  final Set<String> _loaded = {};

  /// The slides on show and the lines they show, once loaded.
  List<ZikrSlide>? _slides;
  List<String> _shownLines = const [];
  PageController _pages = PageController();
  final ValueNotifier<int> _index = ValueNotifier(0);

  /// Where the last key press or tap is headed, so pressing faster than the
  /// slides move still counts every press.
  int _target = 0;
  int _moves = 0;
  bool _moving = false;

  /// Each built slide's own scrolling, for one too long to fit.
  final Map<int, ScrollController> _overflows = {};

  bool _panelOpen = false;
  final ValueNotifier<bool> _chromeShown = ValueNotifier(true);
  Timer? _chromeTimer;

  /// With a finger there is no moving the pointer to bring the controls back,
  /// so they fade rather than go.
  bool _touch =
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;

  @override
  void initState() {
    super.initState();
    if (SP.isInitialized) {
      _chosen = SP.prefs.getStringList(slideshowLinesKey);
      _dark = SP.prefs.getBool(slideshowDarkKey);
      _textScale = (SP.prefs.getDouble(slideshowTextScaleKey) ?? 1).clamp(
        minSlideshowTextScale,
        maxSlideshowTextScale,
      );
      final font = SP.prefs.getString(slideshowFontKey);
      if (FontPreferences.validFonts.contains(font)) _font = font!;
      final background = SP.prefs.getString(slideshowBackgroundKey);
      _background = widget.backgrounds
          .where((photo) => photo.id == background)
          .firstOrNull;
    }
    _lines = orderedSlideLines(
      shownSlideLines(
        chosen: _chosen,
        offered: _offered,
        fallback: widget.defaultLines,
      ),
    );
    syncZikrWakelockPreference(owner: this, isActive: true, forceAwake: true);
    unawaited(trackScreen('Zikr Slideshow'));
    unawaited(
      AnalyticsService.feature(
        'zikr_slideshow_started',
        label: 'Slideshow started',
        parameters: {'zikr_uid': widget.uid, 'languages': _lines.join('_')},
      ),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      NowPlayingCapsule.hiddenByPage.value = true;
      _showHintOnce();
    });
    unawaited(_applyLines());
    _showChrome();
  }

  @override
  void dispose() {
    FullScreen.exit();
    syncZikrWakelockPreference(owner: this, isActive: false);
    // Not from here directly: what listens to it sits outside this page and
    // cannot be rebuilt while the tree is being torn down.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => NowPlayingCapsule.hiddenByPage.value = false,
    );
    _chromeTimer?.cancel();
    _focusNode.dispose();
    _pages.dispose();
    _index.dispose();
    _chromeShown.dispose();
    super.dispose();
  }

  void _showHintOnce() {
    if (!SP.isInitialized || SP.prefs.getBool(_slideshowHintKey) == true) {
      return;
    }
    unawaited(SP.prefs.setBool(_slideshowHintKey, true));
    showToast(context.l10n.slideshowMoveHint);
  }

  // What is on the slides ---------------------------------------------------

  /// Loads what [_lines] needs, then shows it, staying on the same verse.
  Future<void> _applyLines() async {
    final lines = _lines;
    final font = _font;
    final (script, _) = await (_scriptIn(font), _loadLanguages(lines)).wait;
    if (!mounted || !identical(lines, _lines) || font != _font) return;
    if (script != null && !identical(script, _script)) {
      _script = script;
      _allSlides = _slidesOf(script);
    }

    final visible = visibleZikrSlides(_allSlides, lines, _translations);
    final before = _slides;
    final int index;
    if (before == null || before.isEmpty) {
      index = zikrSlideIndexAt(
        visible.slides,
        widget.initialTab,
        widget.initialLine,
      );
    } else {
      final current = before[_index.value];
      final same = visible.slides.indexWhere(current.isSamePlaceAs);
      index = same >= 0
          ? same
          : zikrSlideIndexAt(
              visible.slides,
              current.tabIndex,
              current.lineIndex,
            );
    }
    setState(() {
      _slides = visible.slides;
      _shownLines = visible.lines;
      if (before == null || index != _index.value) {
        final old = _pages;
        WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
        _pages = PageController(initialPage: index);
        _moves++;
        _moving = false;
      }
      _target = index;
      _index.value = index;
    });
  }

  final Map<String, SlideScript> _scripts = {};

  Future<SlideScript?> _scriptIn(String font) async {
    if (font == arabicFont) return widget.script;
    final loaded = _scripts[font] ?? await widget.loadScript(font);
    if (loaded != null) _scripts[font] = loaded;
    return loaded;
  }

  Future<void> _loadLanguages(List<String> lines) => Future.wait([
    // The Arabic of an instruction is a translation like any other.
    for (final code in lines)
      if (widget.languages.any((language) => language.code == code))
        _load(appLanguageFor(code)!),
  ]);

  Future<void> _load(AppLanguage language) async {
    if (_loaded.contains(language.code)) return;
    final (translation, _) = await (
      widget.loadTranslation(language),
      // Ready before the text is measured to fit in it.
      language.code == 'ur' ? UrduFont.ensureLoaded() : Future<void>.value(),
    ).wait;
    _loaded.add(language.code);
    if (translation != null) _translations[language.code] = translation;
  }

  void _toggleLine(String line) {
    final showing = _lines.contains(line);
    // Something has to be on the slide.
    if (showing && _lines.length == 1) return;
    final chosen = [
      ...?_chosen?.where((l) => !_offered.contains(l)),
      for (final l in _lines)
        if (l != line) l,
      if (!showing) line,
    ];
    _chosen = chosen;
    if (SP.isInitialized) {
      unawaited(SP.prefs.setStringList(slideshowLinesKey, chosen));
    }
    setState(() {
      _lines = orderedSlideLines(chosen.where(_offered.contains));
    });
    unawaited(_applyLines());
  }

  void _stepText(int direction) {
    final next = ((_textScale + 0.1 * direction) * 10).round() / 10;
    if (next < minSlideshowTextScale || next > maxSlideshowTextScale) return;
    setState(() => _textScale = next);
    if (SP.isInitialized) {
      unawaited(SP.prefs.setDouble(slideshowTextScaleKey, next));
    }
  }

  /// Plain light or dark, with no photo.
  void _setDark(bool dark) {
    setState(() {
      _dark = dark;
      _background = null;
    });
    if (SP.isInitialized) {
      unawaited(SP.prefs.setBool(slideshowDarkKey, dark));
      unawaited(SP.prefs.remove(slideshowBackgroundKey));
    }
  }

  void _setBackground(SlideBackground background) {
    setState(() => _background = background);
    if (SP.isInitialized) {
      unawaited(SP.prefs.setString(slideshowBackgroundKey, background.id));
    }
  }

  void _setFont(String font) {
    if (font == _font) return;
    setState(() => _font = font);
    if (SP.isInitialized) {
      unawaited(SP.prefs.setString(slideshowFontKey, font));
    }
    unawaited(_applyLines());
  }

  // Moving ------------------------------------------------------------------

  /// One step on or back. A slide too long for the screen is read to its end
  /// before the next one.
  void _step(int delta) {
    final slides = _slides;
    if (slides == null || slides.isEmpty) return;
    if (!_moving && _scrollWithin(delta)) return;
    _moveTo(_target + delta);
  }

  bool _scrollWithin(int delta) {
    final scroll = _overflows[_index.value];
    if (scroll == null || !scroll.hasClients) return false;
    final position = scroll.position;
    final left = delta > 0 ? position.extentAfter : position.extentBefore;
    if (left < 1) return false;
    final target = (position.pixels + delta * position.viewportDimension * 0.8)
        .clamp(position.minScrollExtent, position.maxScrollExtent);
    if (MediaQuery.disableAnimationsOf(context)) {
      scroll.jumpTo(target);
    } else {
      unawaited(
        scroll.animateTo(
          target,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
        ),
      );
    }
    return true;
  }

  void _moveTo(int index, {bool animate = true}) {
    final slides = _slides;
    if (slides == null || !_pages.hasClients) return;
    final target = index.clamp(0, slides.length - 1);
    if (target == _target && !_moving && target == _index.value) return;
    _target = target;
    final move = ++_moves;
    if (!animate || MediaQuery.disableAnimationsOf(context)) {
      _moving = false;
      _pages.jumpToPage(target);
      return;
    }
    _moving = true;
    unawaited(
      _pages
          .animateToPage(
            target,
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
          )
          .whenComplete(() {
            if (!mounted || move != _moves) return;
            _moving = false;
            // A swipe may have taken over part-way.
            _target = _index.value;
          }),
    );
  }

  void _handlePageChanged(int index) {
    _index.value = index;
    if (!_moving) _target = index;
    final slides = _slides;
    if (slides != null && index < slides.length) {
      widget.onMoved?.call(slides[index]);
    }
  }

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final keyboard = HardwareKeyboard.instance;
    if (keyboard.isControlPressed ||
        keyboard.isMetaPressed ||
        keyboard.isAltPressed) {
      return KeyEventResult.ignored;
    }
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.escape) {
      // Otherwise the app's own Esc leaves the page.
      if (!_panelOpen) return KeyEventResult.ignored;
      _setPanel(false);
    } else if (key == LogicalKeyboardKey.space ||
        key == LogicalKeyboardKey.enter) {
      // Theirs, while Tab has put one of the controls in focus.
      if (!node.hasPrimaryFocus) return KeyEventResult.ignored;
      _step(1);
    } else if (key == LogicalKeyboardKey.arrowDown ||
        key == LogicalKeyboardKey.pageDown ||
        key ==
            (rtl
                ? LogicalKeyboardKey.arrowLeft
                : LogicalKeyboardKey.arrowRight)) {
      _step(1);
    } else if (key == LogicalKeyboardKey.arrowUp ||
        key == LogicalKeyboardKey.pageUp ||
        key ==
            (rtl
                ? LogicalKeyboardKey.arrowRight
                : LogicalKeyboardKey.arrowLeft)) {
      _step(-1);
    } else if (key == LogicalKeyboardKey.home) {
      _moveTo(0, animate: false);
    } else if (key == LogicalKeyboardKey.end) {
      _moveTo((_slides?.length ?? 1) - 1, animate: false);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  void _handleTap(TapUpDetails details) {
    if (_panelOpen) {
      _setPanel(false);
      return;
    }
    final width = MediaQuery.sizeOf(context).width;
    final fromStart = Directionality.of(context) == TextDirection.rtl
        ? width - details.globalPosition.dx
        : details.globalPosition.dx;
    _step(fromStart < width * _backZone ? -1 : 1);
  }

  // The controls ------------------------------------------------------------

  void _showChrome() {
    _chromeShown.value = true;
    _chromeTimer?.cancel();
    _chromeTimer = Timer(_chromeStays, () {
      if (mounted && !_panelOpen) _chromeShown.value = false;
    });
  }

  void _handlePointer(PointerDeviceKind kind) {
    final touch = kind != PointerDeviceKind.mouse;
    if (touch != _touch) setState(() => _touch = touch);
  }

  void _setPanel(bool open) {
    setState(() => _panelOpen = open);
    _showChrome();
    if (!open) _focusNode.requestFocus();
  }

  /// The app's theme, in the brightness chosen for the slides. A photo is
  /// dimmed for light text, a shade lighter than the dark theme's own.
  ThemeData _resolveTheme(BuildContext context) {
    final photo = _background != null;
    final theme = _resolvePlainTheme(context, dark: photo ? true : _dark);
    if (!photo) return theme;
    final colors = theme.extension<ShiaColors>() ?? ShiaColors.dark;
    return theme.copyWith(
      extensions: [
        colors.copyWith(
          text: Colors.white,
          translation: slidePhotoTranslation,
          textMuted: slidePhotoMuted,
        ),
      ],
    );
  }

  (AppPalette, bool)? _themeFor;
  late ThemeData _theme;

  ThemeData _resolvePlainTheme(BuildContext context, {required bool? dark}) {
    final ambient = Theme.of(context);
    dark ??= ambient.brightness == Brightness.dark;
    if (dark == (ambient.brightness == Brightness.dark)) return ambient;
    final palette =
        context.watch<ThemePaletteProvider?>()?.palette ?? AppPalette.brown;
    if (_themeFor != (palette, dark)) {
      _themeFor = (palette, dark);
      final style = ambient.textTheme.bodyLarge;
      final urduFirst = style?.fontFamily == UrduFont.family;
      _theme = buildAppTheme(
        dark ? Brightness.dark : Brightness.light,
        palette: palette,
        fontFamily:
            urduFirst ||
                (style?.fontFamilyFallback?.contains(UrduFont.family) ?? false)
            ? UrduFont.family
            : null,
        systemFontFirst: !urduFirst,
      );
    }
    return _theme;
  }

  String _lineName(String line) => line == transliterationSlideLine
      ? context.l10n.readerTransliteration
      : appLanguageFor(line)?.nativeName ?? line;

  @override
  Widget build(BuildContext context) {
    final theme = _resolveTheme(context);
    return PopScope(
      canPop: !_panelOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _panelOpen) _setPanel(false);
      },
      child: Theme(
        data: theme,
        child: Builder(builder: _buildPage),
      ),
    );
  }

  Widget _buildPage(BuildContext context) {
    final colors = ShiaColors.of(context);
    final slides = _slides;
    return Focus(
      focusNode: _focusNode,
      autofocus: true,
      onKeyEvent: _handleKey,
      child: Scaffold(
        backgroundColor: colors.readerGround,
        body: Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (event) => _handlePointer(event.kind),
          child: ValueListenableBuilder<bool>(
            valueListenable: _chromeShown,
            builder: (context, shown, child) => MouseRegion(
              cursor: shown || _touch
                  ? MouseCursor.defer
                  : SystemMouseCursors.none,
              onHover: (event) {
                _handlePointer(event.kind);
                _showChrome();
              },
              child: child,
            ),
            child: Stack(
              children: [
                if (_background case final photo?)
                  Positioned.fill(
                    key: const ValueKey('photo'),
                    child: SlidePhoto(photo),
                  ),
                // Keyed, so that a photo coming or going behind the slides
                // does not start them over from where the slideshow opened.
                Positioned.fill(
                  key: const ValueKey('slides'),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    excludeFromSemantics: true,
                    onTapUp: _handleTap,
                    child: slides == null
                        ? const SizedBox.expand()
                        : PageView.builder(
                            key: ObjectKey(_pages),
                            controller: _pages,
                            onPageChanged: _handlePageChanged,
                            itemCount: slides.length,
                            itemBuilder: (context, index) => ZikrSlideView(
                              text: slides[index].textFor(
                                _shownLines,
                                _translations,
                              )!,
                              kind: slides[index].kind,
                              partNumber: slides[index].tabIndex + 1,
                              arabicFontFamily: _script.arabicFontFamily,
                              textScale: _textScale,
                              onPhoto: _background != null,
                              onScroller: (scroller) {
                                if (scroller == null) {
                                  _overflows.remove(index);
                                } else {
                                  _overflows[index] = scroller;
                                }
                              },
                            ),
                          ),
                  ),
                ),
                if (slides != null) ...[
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    child: _fading(_buildTopBar(context, slides)),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: _fading(_buildMover(context, slides)),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: _buildPlace(context, slides),
                  ),
                ],
                if (_panelOpen) _buildPanel(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// [child], fading a few seconds after the pointer was last moved: out of
  /// sight with a mouse, faint under a finger. Always there for a screen
  /// reader.
  Widget _fading(Widget child) => ValueListenableBuilder<bool>(
    valueListenable: _chromeShown,
    builder: (context, shown, child) {
      final visible =
          shown || _panelOpen || MediaQuery.accessibleNavigationOf(context);
      return IgnorePointer(
        // Out of sight, a click is on the slide.
        ignoring: !visible && !_touch,
        child: AnimatedOpacity(
          opacity: visible
              ? 1
              : _touch
              ? 0.4
              : 0,
          alwaysIncludeSemantics: true,
          duration: const Duration(milliseconds: 250),
          child: child,
        ),
      );
    },
    child: Listener(onPointerDown: (_) => _showChrome(), child: child),
  );

  String _placeOf(int index, List<ZikrSlide> slides) =>
      localizeDigits('${index + 1} / ${slides.length}', context.l10n);

  /// How far along it is, left standing once the controls have gone: in the
  /// middle with a mouse, and where the faded controls show it under a finger.
  Widget _buildPlace(BuildContext context, List<ZikrSlide> slides) {
    final colors = ShiaColors.of(context);
    // Readable from where the text is.
    final size = (MediaQuery.sizeOf(context).height * 0.024).clamp(16.0, 32.0);
    return IgnorePointer(
      child: ExcludeSemantics(
        child: ValueListenableBuilder<bool>(
          valueListenable: _chromeShown,
          builder: (context, shown, child) {
            final controls =
                shown ||
                _panelOpen ||
                MediaQuery.accessibleNavigationOf(context);
            return AnimatedOpacity(
              key: const ValueKey('slide-place'),
              opacity: controls ? 0 : 1,
              duration: const Duration(milliseconds: 250),
              child: child,
            );
          },
          child: Padding(
            padding: _chromePadding(context).copyWith(top: 0),
            child: Center(
              heightFactor: 1,
              child: Container(
                constraints: const BoxConstraints(maxWidth: _moverWidth),
                height: _moverHeight,
                alignment: _touch
                    ? AlignmentDirectional.centerEnd
                    : Alignment.center,
                padding: _touch
                    ? const EdgeInsetsDirectional.only(end: _moverArrowWidth)
                    : null,
                child: ValueListenableBuilder<int>(
                  valueListenable: _index,
                  builder: (context, index, _) => Text(
                    _placeOf(index, slides),
                    textDirection: TextDirection.ltr,
                    textScaler: MediaQuery.textScalerOf(context)
                        .clamp(maxScaleFactor: 1.2),
                    style: _placeStyle(colors).copyWith(
                      fontSize: _touch ? null : size,
                      height: _touch ? null : 1.3,
                      shadows: _background == null
                          ? null
                          : slidePhotoShadows(size),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static const double _moverWidth = 440;
  static const double _moverHeight = 52;

  /// The next arrow and the gap after it.
  static const double _moverArrowWidth = 52;

  static TextStyle _placeStyle(ShiaColors colors) => ShiaText.caption.copyWith(
    fontWeight: FontWeight.w600,
    color: colors.textMuted,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  EdgeInsets _chromePadding(BuildContext context) {
    final safe = MediaQuery.paddingOf(context);
    return EdgeInsets.fromLTRB(
      math.max(12, safe.left),
      safe.top + 8,
      math.max(12, safe.right),
      safe.bottom + 10,
    );
  }

  Widget _buildTopBar(BuildContext context, List<ZikrSlide> slides) {
    final colors = ShiaColors.of(context);
    final l10n = context.l10n;
    final parts = _script.tabContents.length;
    final size = MediaQuery.sizeOf(context);
    final large = size.width >= 600 && size.height >= 500;
    return Padding(
      padding: _chromePadding(context).copyWith(bottom: 0),
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.2,
        child: Row(
          children: [
            RoundIconButton(
              label: l10n.commonClose,
              icon: OutlineIcon(
                OutlineGlyph.close,
                size: 20,
                color: colors.accent,
                strokeWidth: 2,
              ),
              onPressed: () => Navigator.of(context).maybePop(),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ShiaText.sectionTitle.copyWith(
                      fontSize: large ? 26 : 18,
                      height: large ? 32 / 26 : 23 / 18,
                      color: colors.text,
                      shadows: _background == null
                          ? null
                          : slidePhotoShadows(18),
                    ),
                  ),
                  if (parts > 1)
                    ValueListenableBuilder<int>(
                      valueListenable: _index,
                      builder: (context, index, _) => Text(
                        l10n.readerPartOf(slides[index].tabIndex + 1, parts),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: (large ? ShiaText.secondary : ShiaText.caption)
                            .copyWith(
                              color: colors.textMuted,
                              shadows: _background == null
                                  ? null
                                  : slidePhotoShadows(15),
                            ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.sizeOf(context).width * 0.45,
              ),
              child: _buildLanguagesButton(context),
            ),
            if (FullScreen.canToggle) ...[
              const SizedBox(width: 8),
              ValueListenableBuilder<bool>(
                valueListenable: FullScreen.active,
                builder: (context, full, _) => RoundIconButton(
                  label: full
                      ? l10n.slideshowExitFullScreen
                      : l10n.slideshowFullScreen,
                  icon: OutlineIcon(
                    full ? OutlineGlyph.collapse : OutlineGlyph.expand,
                    size: 20,
                    color: colors.accent,
                  ),
                  onPressed: full ? FullScreen.exit : FullScreen.enter,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Says which languages are on screen, and opens the panel to change them.
  Widget _buildLanguagesButton(BuildContext context) {
    final colors = ShiaColors.of(context);
    final names = [
      for (final line in _lines)
        if (line != transliterationSlideLine) _lineName(line),
      if (_lines.contains(transliterationSlideLine))
        _lineName(transliterationSlideLine),
    ].join(' · ');
    final label = context.l10n.slideshowOptions;
    return Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: Semantics(
        button: true,
        expanded: _panelOpen,
        label: label,
        value: names,
        excludeSemantics: true,
        onTap: () => _setPanel(!_panelOpen),
        child: Material(
          color: colors.surface,
          shape: StadiumBorder(side: BorderSide(color: colors.line)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => _setPanel(!_panelOpen),
            child: SizedBox(
              height: 44,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(start: 12, end: 14),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    OutlineIcon(
                      OutlineGlyph.globe,
                      size: 20,
                      color: colors.accent,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        names,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: ShiaText.secondary.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colors.text,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Back, on, and a slider to reach any slide.
  Widget _buildMover(BuildContext context, List<ZikrSlide> slides) {
    final colors = ShiaColors.of(context);
    final l10n = context.l10n;
    final last = slides.length - 1;
    Widget arrow(OutlineGlyph glyph, String label, VoidCallback? onPressed) =>
        IconButton(
          tooltip: label,
          onPressed: onPressed,
          icon: OutlineIcon(
            glyph,
            size: 22,
            color: onPressed == null
                ? colors.accent.withValues(alpha: 0.38)
                : colors.accent,
            strokeWidth: 2.2,
          ),
        );
    return Padding(
      padding: _chromePadding(context).copyWith(top: 0),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _moverWidth),
          child: GlassSurface(
            borderRadius: BorderRadius.circular(26),
            child: Material(
              type: MaterialType.transparency,
              child: SizedBox(
                height: _moverHeight,
                child: ValueListenableBuilder<int>(
                  valueListenable: _index,
                  builder: (context, index, _) {
                    return Row(
                      children: [
                        const SizedBox(width: 4),
                        arrow(
                          OutlineGlyph.chevronLeft,
                          l10n.commonPrevious,
                          index > 0 ? () => _step(-1) : null,
                        ),
                        Expanded(
                          child: last == 0
                              ? const SizedBox()
                              : SliderTheme(
                                  data: SliderTheme.of(context).copyWith(
                                    trackHeight: 3,
                                    activeTrackColor: colors.accent,
                                    inactiveTrackColor: colors.divider,
                                    thumbColor: colors.accent,
                                    overlayColor: colors.accent.withValues(
                                      alpha: 0.12,
                                    ),
                                    thumbShape: const RoundSliderThumbShape(
                                      enabledThumbRadius: 6,
                                    ),
                                    overlayShape: const RoundSliderOverlayShape(
                                      overlayRadius: 14,
                                    ),
                                  ),
                                  child: Slider(
                                    max: last.toDouble(),
                                    value: index.toDouble(),
                                    semanticFormatterCallback: (value) =>
                                        _placeOf(value.round(), slides),
                                    onChanged: (value) {
                                      _showChrome();
                                      _moveTo(value.round(), animate: false);
                                    },
                                  ),
                                ),
                        ),
                        Text(
                          _placeOf(index, slides),
                          textDirection: TextDirection.ltr,
                          textScaler: MediaQuery.textScalerOf(context)
                              .clamp(maxScaleFactor: 1.2),
                          style: _placeStyle(colors),
                        ),
                        arrow(
                          OutlineGlyph.chevronRight,
                          l10n.commonNext,
                          index < last ? () => _step(1) : null,
                        ),
                        const SizedBox(width: 4),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The slideshow's settings, under the button that opens them rather than
  /// in a dialog, so the slide behind follows every change in full view.
  Widget _buildPanel(BuildContext context) {
    final colors = ShiaColors.of(context);
    final l10n = context.l10n;
    final padding = _chromePadding(context);
    final size = MediaQuery.sizeOf(context);
    final top = padding.top + 44 + 8;
    final photos = widget.backgrounds.isNotEmpty;
    return PositionedDirectional(
      top: top,
      end: Directionality.of(context) == TextDirection.rtl
          ? padding.left
          : padding.right,
      width: math.min(400, size.width - padding.horizontal),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: math.max(120, size.height - top - padding.bottom),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: colors.glassShadow,
                blurRadius: 28,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Material(
            color: colors.ground,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: colors.line),
            ),
            clipBehavior: Clip.antiAlias,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  GroupLabel(l10n.slideshowShowOnSlide, upperCase: false),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final line in _offered)
                        ChoicePill(
                          key: ValueKey('slide-line-$line'),
                          label: _lineName(line),
                          selected: _lines.contains(line),
                          onTap: () => _toggleLine(line),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      for (final (i, font)
                          in FontPreferences.validFonts.indexed) ...[
                        if (i > 0) const SizedBox(width: 8),
                        Expanded(
                          child: ArabicFontCard(
                            key: ValueKey('slide-font-$font'),
                            font: font,
                            selected: font == _font,
                            onTap: () => _setFont(font),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 16),
                  CardList(
                    children: [
                      _TextSizeRow(
                        onSmaller: _textScale > minSlideshowTextScale
                            ? () => _stepText(-1)
                            : null,
                        onBigger: _textScale < maxSlideshowTextScale
                            ? () => _stepText(1)
                            : null,
                        last: photos,
                      ),
                      if (!photos)
                        CardSwitchRow(
                          label: l10n.slideshowDark,
                          value:
                              Theme.of(context).brightness == Brightness.dark,
                          onChanged: _setDark,
                          last: true,
                        ),
                    ],
                  ),
                  if (photos) ...[
                    const SizedBox(height: 16),
                    GroupLabel(l10n.slideshowBackground, upperCase: false),
                    const SizedBox(height: 10),
                    _buildBackgrounds(context),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Light, dark, then the photos, and whose the chosen photo is.
  Widget _buildBackgrounds(BuildContext context) {
    final l10n = context.l10n;
    final colors = ShiaColors.of(context);
    final photo = _background;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GridView.count(
          crossAxisCount: 4,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 1.6,
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (final (label, isDark) in [
              (l10n.themeLight, false),
              (l10n.themeDark, true),
            ])
              SlideBackgroundTile(
                key: ValueKey('slide-background-${isDark ? 'dark' : 'light'}'),
                label: label,
                color:
                    (isDark ? ShiaColors.dark : ShiaColors.light).readerGround,
                selected: photo == null && dark == isDark,
                onTap: () => _setDark(isDark),
              ),
            for (final option in widget.backgrounds)
              SlideBackgroundTile(
                key: ValueKey('slide-background-${option.id}'),
                label: option.label(l10n),
                image: option.thumbnail,
                selected: identical(photo, option),
                onTap: () => _setBackground(option),
              ),
          ],
        ),
        if (photo != null) ...[
          const SizedBox(height: 8),
          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => unawaited(launchExternalUri(photo.source)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              child: Text(
                '${photo.label(l10n)} · '
                '${l10n.slideshowPhotoCredit(photo.author, photo.license)}',
                style: ShiaText.caption.copyWith(color: colors.textMuted),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// "Text size   A−  A+".
class _TextSizeRow extends StatelessWidget {
  const _TextSizeRow({
    required this.onSmaller,
    required this.onBigger,
    required this.last,
  });

  final bool last;

  final VoidCallback? onSmaller;
  final VoidCallback? onBigger;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    final l10n = context.l10n;
    return Container(
      constraints: const BoxConstraints(minHeight: 54),
      padding: const EdgeInsetsDirectional.fromSTEB(14, 4, 10, 4),
      decoration: BoxDecoration(
        border: last ? null : Border(bottom: BorderSide(color: colors.divider)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              l10n.slideshowTextSize,
              style: ShiaText.body.copyWith(color: colors.text),
            ),
          ),
          TextStepButton(
            text: '${l10n.textSizeLetter}−',
            fontSize: 14,
            label: l10n.setupTextSmaller,
            onPressed: onSmaller,
          ),
          const SizedBox(width: 4),
          TextStepButton(
            text: '${l10n.textSizeLetter}+',
            fontSize: 17,
            label: l10n.setupTextBigger,
            onPressed: onBigger,
          ),
        ],
      ),
    );
  }
}

/// The text of one slide, as large as the screen takes.
///
/// Every slide starts from the same size for the screen, so a zikr does not
/// swell and shrink from verse to verse; a longer one is set smaller until it
/// fits. Past the smallest size worth reading it scrolls instead.
class ZikrSlideView extends StatefulWidget {
  const ZikrSlideView({
    super.key,
    required this.text,
    required this.kind,
    required this.partNumber,
    required this.arabicFontFamily,
    this.textScale = 1,
    this.onPhoto = false,
    this.onScroller,
  });

  final ZikrSlideText text;
  final ZikrSlideKind kind;

  /// Names a part whose own label is in none of the languages on screen.
  final int partNumber;
  final String arabicFontFamily;
  final double textScale;

  /// Whether it is over a photo, and needs lifting off it.
  final bool onPhoto;

  /// Given the slide's scrolling while it is built, and null once it is gone.
  final ValueChanged<ScrollController?>? onScroller;

  /// The Arabic's size on a screen of [size] before any fitting.
  static double arabicSizeFor(Size size) =>
      (0.066 * math.sqrt(size.width * size.height)).clamp(28.0, 120.0);

  static const double smallestArabic = 22;
  static const double smallestTranslation = 14;

  @override
  State<ZikrSlideView> createState() => _ZikrSlideViewState();
}

class _ZikrSlideViewState extends State<ZikrSlideView> {
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    widget.onScroller?.call(_scroll);
    // On the web a script's font can arrive after its text was measured.
    PaintingBinding.instance.systemFonts.addListener(_refit);
  }

  @override
  void dispose() {
    PaintingBinding.instance.systemFonts.removeListener(_refit);
    widget.onScroller?.call(null);
    _scroll.dispose();
    super.dispose();
  }

  void _refit() {
    if (mounted) setState(() {});
  }

  TextStyle _translationStyle(ThemeData theme, AppLanguage language) {
    final urdu = language.code == 'ur';
    // The theme's own font may be the Urdu one, which would set Persian in
    // Nastaliq; and may not be, which would leave Urdu out of it.
    final base = urdu
        ? _fontOf(theme.brightness, UrduFont.family)
        : _fontOf(theme.brightness, null);
    return base.copyWith(
      // Arabic-script letters are drawn smaller than Latin at one size.
      fontSize: language.isRtl ? 1.12 : 1,
      height: urdu ? 1.75 : 1.4,
    );
  }

  static final Map<(Brightness, String?), TextStyle> _fonts = {};

  static TextStyle _fontOf(Brightness brightness, String? family) =>
      _fonts[(
        brightness,
        family,
      )] ??= buildAppTheme(brightness, fontFamily: family).textTheme.bodyLarge!
          .copyWith(
            inherit: false,
            letterSpacing: 0,
            fontWeight: FontWeight.w400,
          );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = ShiaColors.of(context);
    final l10n = context.l10n;
    final safe = MediaQuery.paddingOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final short = size.height < 500;
        final padding = EdgeInsets.fromLTRB(
          safe.left + math.max(20, size.width * 0.06),
          // Clear of the controls, which never cover the text.
          safe.top + (short ? 58 : 72),
          safe.right + math.max(20, size.width * 0.06),
          safe.bottom + (short ? 66 : 82),
        );
        final room = padding.deflateSize(size);

        final arabicSize = ZikrSlideView.arabicSizeFor(size) * widget.textScale;
        final translationSize = arabicSize * 0.54;
        final isVerse = widget.kind == ZikrSlideKind.verse;
        final isNote = widget.kind == ZikrSlideKind.note;
        final emphasis = isVerse || isNote ? 1.0 : 1.35;
        final latin = _fontOf(theme.brightness, null);

        _SlideLine latinLine(String text, double size, TextStyle style) =>
            _SlideLine(text, style.copyWith(fontSize: size), TextDirection.ltr);

        final text = widget.text;
        final headingStyle = latin.copyWith(
          fontWeight: FontWeight.w700,
          color: colors.accent,
          height: 1.3,
          fontFamilyFallback: [...?latin.fontFamilyFallback, 'Qalam'],
        );
        final lines = <_SlideLine>[
          if (text.name case final name?)
            latinLine(name, translationSize * 1.6, headingStyle),
          if (text.arabic case final arabic?)
            _SlideLine(
              ZikrContentParser.formatArabicText(
                arabic,
                font: widget.arabicFontFamily,
              ),
              latin.copyWith(
                fontFamily: widget.arabicFontFamily,
                fontFamilyFallback: const ['Qalam'],
                fontSize: arabicSize,
                height: 1.65,
                color: isVerse ? colors.text : colors.accent,
              ),
              TextDirection.rtl,
            ),
          if (text.transliteration case final spelled?)
            latinLine(
              spelled.toUpperCase(),
              translationSize * 0.82,
              latin.copyWith(
                fontWeight: FontWeight.w600,
                color: colors.textMuted,
                height: 1.4,
              ),
            ),
          if (text.isEmpty)
            _SlideLine(
              l10n.zikrPartNumber(widget.partNumber),
              headingStyle.copyWith(
                fontFamily: theme.textTheme.bodyLarge?.fontFamily,
                fontSize: translationSize * emphasis,
              ),
              Directionality.of(context),
            ),
        ];
        final translations = <_SlideLine>[
          for (final ZikrSlideTranslation(:language, :text)
              in text.translations)
            () {
              final style = _translationStyle(theme, language);
              return _SlideLine(
                text,
                style.copyWith(
                  fontSize: translationSize * style.fontSize! * emphasis,
                  fontWeight: isVerse || isNote ? null : FontWeight.w700,
                  color: isVerse || isNote ? colors.translation : colors.accent,
                ),
                language.textDirection,
              );
            }(),
        ];

        final layout = _SlideLayout(
          lines: [...lines, ...translations],
          onPhoto: widget.onPhoto,
          width: room.width,
          gap: arabicSize * 0.42,
        );
        final smallest = math.min(
          1.0,
          math.max(
            ZikrSlideView.smallestArabic / arabicSize,
            ZikrSlideView.smallestTranslation / translationSize,
          ),
        );
        final scale = layout.scaleToFit(room.height, smallest);

        return SingleChildScrollView(
          controller: _scroll,
          padding: padding,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: math.max(0, room.height),
              minWidth: math.max(0, room.width),
            ),
            child: Center(child: layout.build(scale)),
          ),
        );
      },
    );
  }
}

/// One text of a slide, at the size it has before fitting.
class _SlideLine {
  const _SlideLine(this.text, this.style, this.direction);

  final String text;
  final TextStyle style;
  final TextDirection direction;

  TextStyle _at(double scale) =>
      style.copyWith(fontSize: style.fontSize! * scale);

  double heightAt(double scale, double width) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: _at(scale)),
      textAlign: TextAlign.center,
      textDirection: direction,
    )..layout(maxWidth: math.max(0, width));
    final height = painter.height;
    painter.dispose();
    return height;
  }

  Widget build(double scale, {required bool onPhoto}) => Text(
    text,
    style: onPhoto
        ? _at(scale)
              .copyWith(shadows: slidePhotoShadows(style.fontSize! * scale))
        : _at(scale),
    textAlign: TextAlign.center,
    textDirection: direction,
    // The slide is sized to the screen; the slideshow has its own text size.
    textScaler: TextScaler.noScaling,
  );
}

/// The texts of a slide one below another, across its whole width: side by
/// side, translations come out no larger and are harder to follow.
class _SlideLayout {
  const _SlideLayout({
    required this.lines,
    required this.width,
    required this.gap,
    required this.onPhoto,
  });

  final List<_SlideLine> lines;
  final bool onPhoto;
  final double width;

  /// Between texts, before fitting.
  final double gap;

  double _heightAt(double scale) =>
      lines.fold(0.0, (sum, line) => sum + line.heightAt(scale, width)) +
      gap * scale * math.max(0, lines.length - 1);

  /// The largest scale up to 1 that fits [height], and no less than
  /// [smallest].
  double scaleToFit(double height, double smallest) {
    if (smallest >= 1 || _heightAt(1) <= height) return 1;
    if (_heightAt(smallest) > height) return smallest;
    var low = smallest;
    var high = 1.0;
    while (high - low > 0.01) {
      final middle = (low + high) / 2;
      if (_heightAt(middle) <= height) {
        low = middle;
      } else {
        high = middle;
      }
    }
    return low;
  }

  Widget build(double scale) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: gap * scale,
    children: [for (final line in lines) line.build(scale, onPhoto: onPhoto)],
  );
}
