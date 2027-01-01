import 'dart:async';

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:material_ui/material_ui.dart';

import '../constants.dart';
import '../l10n/app_language.dart';
import '../l10n/l10n.dart';
import '../theme/shia_colors.dart';
import '../utils/font_preferences.dart';
import '../services/analytics_service.dart';
import '../services/content_request_service.dart';
import '../services/zikr_translations.dart';
import 'app_toast.dart';
import 'language_settings.dart';
import 'outline_icon.dart';
import 'choice_sheet.dart';
import 'page_chrome.dart';
import 'responsive_content.dart';
import 'zikr_reading_preferences.dart';

/// Opens the reader's one sheet of reading settings (docs/DESIGN_SPEC.md,
/// "Reading" → Text; mockup R2-Reader-text): the Arabic font as cards with a
/// live sample, Arabic and English size, then the switches.
///
/// [onChanged] runs after every change, so the text behind the sheet
/// follows along. Setting a reminder is the reader top bar's bell, not a
/// row here.
///
/// [onStartAutoScroll] adds the Auto-scroll row - only from the reader
/// itself, since there is no text to scroll from Settings.
///
/// [onStartSlideshow] adds the Slideshow row, likewise.
///
/// [untranslated] holds the zikr open behind the sheet when nothing of it has
/// been translated into the reader's translation language, which can change
/// here: the Translation switch then gives way to a row saying so, with a
/// button to ask for it.
Future<void> showReaderTextSheet(
  BuildContext context, {
  required VoidCallback onChanged,
  VoidCallback? onStartAutoScroll,
  VoidCallback? onStartSlideshow,
  ValueListenable<UntranslatedZikr?>? untranslated,
}) {
  final colors = ShiaColors.of(context);
  final sheet = ReaderTextSheet(
    onChanged: onChanged,
    onStartAutoScroll: onStartAutoScroll,
    onStartSlideshow: onStartSlideshow,
    untranslated: untranslated,
  );
  // On a desktop, a panel down the side rather than a dialog in the middle:
  // the reading column stays in view, following each change.
  if (ScreenClass.of(context).isDesktop) {
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.black.withValues(alpha: 0.12),
      transitionDuration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 220),
      pageBuilder: (context, _, __) => SafeArea(
        child: Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: DecoratedBox(
              // The glass surfaces' shadow (docs/DESIGN_SPEC.md, colour
              // tokens), so the panel lifts off the page without a scrim.
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: ShiaColors.of(context).glassShadow,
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
                child: SizedBox(
                  width: 400,
                  height: double.infinity,
                  child: SheetPresentation(inDialog: true, child: sheet),
                ),
              ),
            ),
          ),
        ),
      ),
      transitionBuilder: (context, animation, _, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        final from = Directionality.of(context) == TextDirection.rtl
            ? const Offset(-0.08, 0)
            : const Offset(0.08, 0);
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween(begin: from, end: Offset.zero).animate(curved),
            child: child,
          ),
        );
      },
    );
  }
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: colors.ground,
    constraints: const BoxConstraints(maxWidth: 640),
    builder: (context) => sheet,
  );
}

/// A zikr with no translation in the reader's translation language - see
/// [showReaderTextSheet].
@immutable
class UntranslatedZikr {
  const UntranslatedZikr({required this.uid, required this.englishTitle});

  /// The uid whose content file is read (an alias's target).
  final String uid;

  /// Its English title, which is what the request is filed under.
  final String englishTitle;
}

class ReaderTextSheet extends StatefulWidget {
  const ReaderTextSheet({
    super.key,
    required this.onChanged,
    this.onStartAutoScroll,
    this.onStartSlideshow,
    this.untranslated,
  });

  final VoidCallback onChanged;

  /// Closes the sheet and starts the text scrolling. Null hides the row.
  final VoidCallback? onStartAutoScroll;

  /// Closes the sheet and starts the slideshow. Null hides the row.
  final VoidCallback? onStartSlideshow;

  /// See [showReaderTextSheet].
  final ValueListenable<UntranslatedZikr?>? untranslated;

  @override
  State<ReaderTextSheet> createState() => _ReaderTextSheetState();
}

class _ReaderTextSheetState extends State<ReaderTextSheet> {
  @override
  void initState() {
    super.initState();
    widget.untranslated?.addListener(_rebuild);
  }

  @override
  void didUpdateWidget(ReaderTextSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    oldWidget.untranslated?.removeListener(_rebuild);
    widget.untranslated?.addListener(_rebuild);
  }

  @override
  void dispose() {
    widget.untranslated?.removeListener(_rebuild);
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  void _changed() {
    widget.onChanged();
    if (mounted) setState(() {});
  }

  /// Closes the sheet, then runs [start] in the same tap: what it opens goes
  /// on top of the page, and a browser only goes full screen straight from
  /// one.
  void _closeAnd(VoidCallback start) {
    Navigator.of(context).pop();
    start();
  }

  Future<void> _toggle(ReadingSwitch setting, bool value) async {
    await setting.save(value);
    // Turning either English aid back on leaves nothing for the paragraph
    // flow to show, so the reader falls back to lines on its own; the
    // switch below just shows as unavailable again.
    _changed();
  }

  void _stepArabic(int direction) {
    final next = (arabicFontSize + 2 * direction)
        .clamp(minArabicFontSize, maxArabicFontSize)
        .toDouble();
    if (next == arabicFontSize) return;
    setArabicFontSizePref(next);
    commitArabicFontSize();
    _changed();
  }

  void _stepEnglish(int direction) {
    final next = (englishFontSize + direction)
        .clamp(minEnglishFontSize, maxEnglishFontSize)
        .toDouble();
    if (next == englishFontSize) return;
    setEnglishFontSizePref(next);
    commitEnglishFontSize();
    _changed();
  }

  Future<void> _chooseFont(String font) async {
    if (font == arabicFont) return;
    await saveArabicFontChoice(font);
    _changed();
  }

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    final l10n = context.l10n;
    final paragraphAvailable = arabicParagraphAvailable();
    final showLanguage = translationLanguageOffered(context);
    final translations = ZikrTranslations.instance;
    // Only outside English and Arabic: English is the corpus itself, and
    // Arabic has no translation to miss.
    final untranslated = translations.isEnglish || translations.isArabic
        ? null
        : widget.untranslated?.value;

    final inPanel = SheetPresentation.inDialogOf(context);

    return SingleChildScrollView(
      padding: inPanel
          ? const EdgeInsetsDirectional.fromSTEB(20, 14, 16, 20)
          : EdgeInsets.fromLTRB(
              16,
              8,
              16,
              16 + MediaQuery.paddingOf(context).bottom,
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!inPanel) ...[const SheetDragHandle(), const SizedBox(height: 6)],
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.readerTextSheetTitle,
                    style: ShiaText.sectionTitle.copyWith(color: colors.text),
                  ),
                ),
              ),
              PageTextAction(
                label: l10n.commonDone,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (final (i, font) in FontPreferences.validFonts.indexed) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: ArabicFontCard(
                    font: font,
                    selected: font == arabicFont,
                    onTap: () => _chooseFont(font),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          CardList(
            children: [
              _SizeRow(
                label: l10n.readerArabicSize,
                value: arabicFontSize,
                smallerLabel: l10n.readerArabicSmaller,
                biggerLabel: l10n.readerArabicBigger,
                onSmaller: arabicFontSize > minArabicFontSize
                    ? () => _stepArabic(-1)
                    : null,
                onBigger: arabicFontSize < maxArabicFontSize
                    ? () => _stepArabic(1)
                    : null,
                last: ZikrTranslations.instance.isArabic,
              ),
              // Read in Arabic there are no translation lines to size.
              if (!ZikrTranslations.instance.isArabic)
                _SizeRow(
                  label: translations.language == englishLanguage
                      ? l10n.readerEnglishSize
                      : l10n.readerTranslationSize,
                  value: englishFontSize,
                  smallerLabel: l10n.readerEnglishSmaller,
                  biggerLabel: l10n.readerEnglishBigger,
                  onSmaller: englishFontSize > minEnglishFontSize
                      ? () => _stepEnglish(-1)
                      : null,
                  onBigger: englishFontSize < maxEnglishFontSize
                      ? () => _stepEnglish(1)
                      : null,
                  last: true,
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
            child: Text(
              l10n.readingFineTune,
              style: ShiaText.caption.copyWith(color: colors.textMuted),
            ),
          ),
          if (widget.onStartAutoScroll != null ||
              widget.onStartSlideshow != null) ...[
            const SizedBox(height: 12),
            CardList(
              children: [
                if (widget.onStartSlideshow case final start?)
                  _StartRow(
                    label: l10n.slideshowTitle,
                    hint: l10n.slideshowHint,
                    last: widget.onStartAutoScroll == null,
                    onStart: () => _closeAnd(start),
                  ),
                if (widget.onStartAutoScroll case final start?)
                  _StartRow(
                    label: l10n.readerAutoScroll,
                    hint: l10n.readerAutoScrollHint,
                    last: true,
                    onStart: () => _closeAnd(start),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          CardList(
            children: [
              // Transliteration is only ever shown with English and French -
              // see transliterationShown - so there is nothing to switch
              // otherwise.
              if (ZikrTranslations.instance.showsTransliteration)
                CardSwitchRow(
                  label: l10n.readerTransliteration,
                  value: ReadingSwitch.transliteration.value,
                  onChanged: (v) => _toggle(ReadingSwitch.transliteration, v),
                ),
              // Read in Arabic there is no translation to switch. A zikr
              // nobody has translated yet says so rather than offering a
              // switch that would do nothing; the stored setting is left as
              // it is for the zikrs that do have one. In French such a zikr
              // reads in English, which can be switched as before.
              if (untranslated == null
                  ? !translations.isArabic
                  : translations.language.readsEnglishWhereUntranslated)
                CardSwitchRow(
                  label: l10n.readerTranslation,
                  value: ReadingSwitch.translation.value,
                  onChanged: (v) => _toggle(ReadingSwitch.translation, v),
                ),
              if (untranslated != null)
                _TranslationUnavailableRow(zikr: untranslated),
              CardSwitchRow(
                label: l10n.readerArabicParagraph,
                hint: ZikrTranslations.instance.showsTransliteration
                    ? l10n.readerArabicParagraphHint
                    : l10n.readerArabicParagraphHintTranslation,
                value:
                    paragraphAvailable && ReadingSwitch.arabicParagraph.value,
                onChanged: paragraphAvailable
                    ? (v) => _toggle(ReadingSwitch.arabicParagraph, v)
                    : null,
              ),
              CardSwitchRow(
                label: l10n.readerKeepScreenOn,
                value: ReadingSwitch.keepScreenOn.value,
                onChanged: (v) => _toggle(ReadingSwitch.keepScreenOn, v),
              ),
              CardSwitchRow(
                label: l10n.readerFocusMode,
                hint: l10n.readerFocusModeHint,
                value: ReadingSwitch.focusMode.value,
                onChanged: (v) => _toggle(ReadingSwitch.focusMode, v),
              ),
              CardSwitchRow(
                label: l10n.readerShareAsImage,
                value: ReadingSwitch.shareAsImage.value,
                onChanged: (v) => _toggle(ReadingSwitch.shareAsImage, v),
                last: true,
              ),
            ],
          ),
          if (showLanguage) ...[
            const SizedBox(height: 12),
            const CardList(
              children: [TranslationLanguageTile(first: true, last: true)],
            ),
          ],
        ],
      ),
    );
  }
}

/// "Auto-scroll  [Start]", "Slideshow  [Start]": an action rather than a
/// switch - it runs for this reading only, until it is closed.
class _StartRow extends StatelessWidget {
  const _StartRow({
    required this.label,
    required this.hint,
    required this.onStart,
    this.last = false,
  });

  final String label;
  final String hint;
  final VoidCallback onStart;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    final l10n = context.l10n;
    return MergeSemantics(
      child: InkWell(
        onTap: onStart,
        child: Container(
          constraints: const BoxConstraints(minHeight: 54),
          padding: const EdgeInsetsDirectional.fromSTEB(14, 6, 10, 6),
          decoration: BoxDecoration(
            border: last
                ? null
                : Border(bottom: BorderSide(color: colors.divider)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: ShiaText.body.copyWith(color: colors.text),
                    ),
                    Text(
                      hint,
                      style: ShiaText.caption.copyWith(color: colors.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              PillButton(
                label: l10n.readerAutoScrollStart,
                glyph: OutlineGlyph.play,
                filled: true,
                height: 40,
                onPressed: onStart,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Translation - not yet available in Urdu  [Request]", in place of the
/// Translation switch for a zikr with nothing translated into the reader's
/// language. The button files a request once; after that it reads
/// "Requested".
class _TranslationUnavailableRow extends StatefulWidget {
  const _TranslationUnavailableRow({required this.zikr});

  final UntranslatedZikr zikr;

  @override
  State<_TranslationUnavailableRow> createState() =>
      _TranslationUnavailableRowState();
}

class _TranslationUnavailableRowState
    extends State<_TranslationUnavailableRow> {
  bool _sending = false;

  Future<void> _request() async {
    final language = ZikrTranslations.instance.language;
    setState(() => _sending = true);
    unawaited(
      AnalyticsService.feature(
        'zikr_translation_requested',
        label: 'Zikr translation requested',
        parameters: {'uid': widget.zikr.uid, 'language': language.code},
      ),
    );
    final submitted = await TranslationRequests.request(
      uid: widget.zikr.uid,
      englishTitle: widget.zikr.englishTitle,
      language: language,
    );
    showToast(
      submitted ? L10n.current.requestThanks : L10n.current.requestFailed,
    );
    if (mounted) setState(() => _sending = false);
  }

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    final l10n = context.l10n;
    final language = ZikrTranslations.instance.language;
    final requested = TranslationRequests.wasRequested(
      widget.zikr.uid,
      language.code,
    );
    return MergeSemantics(
      child: Container(
        constraints: const BoxConstraints(minHeight: 54),
        padding: const EdgeInsetsDirectional.fromSTEB(14, 6, 10, 6),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: colors.divider)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.readerTranslation,
                    style: ShiaText.body.copyWith(color: colors.textMuted),
                  ),
                  Text(
                    l10n.readerTranslationUnavailable(language.nativeName),
                    style: ShiaText.caption.copyWith(color: colors.textMuted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            PillButton(
              label: requested
                  ? l10n.readerTranslationRequested
                  : l10n.readerTranslationRequest,
              height: 40,
              onPressed: requested || _sending ? null : _request,
            ),
          ],
        ),
      ),
    );
  }
}

/// One Arabic font to choose, with a sample in it; the chosen one outlined
/// in the accent.
class ArabicFontCard extends StatelessWidget {
  const ArabicFontCard({
    super.key,
    required this.font,
    required this.selected,
    required this.onTap,
  });

  final String font;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: selected
          ? BorderSide(color: colors.accent, width: 2)
          : BorderSide(color: colors.line),
    );
    return Semantics(
      button: true,
      selected: selected,
      label: context.l10n.readerArabicFontLabel(font),
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: colors.surface,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  font,
                  style: ShiaText.caption.copyWith(
                    fontSize: 14,
                    height: 18 / 14,
                    fontWeight: FontWeight.w700,
                    color: colors.text,
                  ),
                ),
                Text(
                  'بِسْمِ اللّٰهِ',
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  maxLines: 1,
                  style: TextStyle(
                    fontFamily: font,
                    fontSize: 22,
                    height: 1.8,
                    color: colors.text,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "Arabic size   A−  32  A+".
class _SizeRow extends StatelessWidget {
  const _SizeRow({
    required this.label,
    required this.value,
    required this.smallerLabel,
    required this.biggerLabel,
    required this.onSmaller,
    required this.onBigger,
    this.last = false,
  });

  final String label;
  final double value;
  final String smallerLabel;
  final String biggerLabel;
  final VoidCallback? onSmaller;
  final VoidCallback? onBigger;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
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
              label,
              style: ShiaText.body.copyWith(color: colors.text),
            ),
          ),
          TextStepButton(
            text: '${context.l10n.textSizeLetter}−',
            fontSize: 14,
            label: smallerLabel,
            onPressed: onSmaller,
          ),
          SizedBox(
            width: 36,
            child: Text(
              localizeDigits('${value.toInt()}', context.l10n),
              textAlign: TextAlign.center,
              style: ShiaText.secondary.copyWith(color: colors.textMuted),
            ),
          ),
          TextStepButton(
            text: '${context.l10n.textSizeLetter}+',
            fontSize: 17,
            label: biggerLabel,
            onPressed: onBigger,
          ),
        ],
      ),
    );
  }
}

/// The "A−" or "A+" of a text size row.
class TextStepButton extends StatelessWidget {
  const TextStepButton({
    super.key,
    required this.text,
    required this.fontSize,
    required this.label,
    required this.onPressed,
  });

  final String text;
  final double fontSize;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    final enabled = onPressed != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      onTap: onPressed,
      child: Tooltip(
        message: label,
        excludeFromSemantics: true,
        child: SizedBox(
          width: 48,
          height: 44,
          child: Center(
            child: Material(
              color: colors.surface,
              shape: StadiumBorder(side: BorderSide(color: colors.line)),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onPressed,
                child: SizedBox(
                  width: 46,
                  height: 36,
                  child: Center(
                    child: Text(
                      text,
                      textScaler: TextScaler.noScaling,
                      style: TextStyle(
                        fontSize: fontSize,
                        fontWeight: FontWeight.w700,
                        color: enabled
                            ? colors.text
                            : colors.text.withValues(alpha: 0.38),
                      ),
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
}
