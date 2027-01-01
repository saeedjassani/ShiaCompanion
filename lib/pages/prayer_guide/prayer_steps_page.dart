import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../constants.dart';
import '../../l10n/l10n.dart';
import '../../models/prayer_guide.dart';
import '../../services/analytics_service.dart';
import '../../services/zikr_translations.dart';
import '../../theme/shia_colors.dart';
import '../../utils/zikr_wakelock.dart';
import '../../widgets/choice_sheet.dart';
import '../../widgets/outline_icon.dart';
import '../../widgets/page_chrome.dart';
import '../../widgets/prayer_posture_photo.dart';
import '../../widgets/reader_text_sheet.dart';
import '../../widgets/reader_top_bar.dart';
import '../../widgets/zikr_reading_preferences.dart';
import '../ziyarat_guide/ziyarat_guide_widgets.dart';
import 'prayer_guide_widgets.dart';

/// One daily prayer from intention to salam, a step to a page: what to do,
/// what to say, and always which rakaat it is.
class PrayerStepsPage extends StatefulWidget {
  const PrayerStepsPage({
    super.key,
    required this.prayer,
    this.initialStep = 0,
    this.content,
  });

  final DailyPrayer prayer;
  final int initialStep;

  /// Injected by tests; otherwise loaded from the bundle.
  final PrayerGuideContent? content;

  @override
  State<PrayerStepsPage> createState() => _PrayerStepsPageState();
}

class _PrayerStepsPageState extends State<PrayerStepsPage> {
  late final List<PrayerStep> _steps = prayerSteps(widget.prayer);
  late final PageController _pages = PageController(
    initialPage: widget.initialStep,
  );
  late final ValueNotifier<double> _progress = ValueNotifier(
    (widget.initialStep + 1) / _steps.length,
  );
  late int _index = widget.initialStep;
  Future<PrayerGuideContent>? _content;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    trackScreen('Prayer Guide Steps');
    syncZikrWakelockPreference(owner: this, isActive: true);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _content ??= _load();
  }

  Future<PrayerGuideContent> _load() => widget.content != null
      ? Future.value(widget.content)
      : PrayerGuideContent.load(DefaultAssetBundle.of(context));

  @override
  void dispose() {
    syncZikrWakelockPreference(owner: this, isActive: false);
    _pages.dispose();
    _progress.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() => _index = index);
    _progress.value = (index + 1) / _steps.length;
    if (index == _steps.length - 1 && !_completed) {
      _completed = true;
      AnalyticsService.feature(
        'prayer_guide_completed',
        label: 'Learn Namaz: a prayer followed to the end',
        parameters: {'prayer': widget.prayer.name},
      );
    }
  }

  /// Slides to a neighbouring step; a jump from the list, or a reader who
  /// asked for less motion, goes straight there.
  void _goTo(int index) {
    if ((index - _index).abs() > 1 || MediaQuery.disableAnimationsOf(context)) {
      _pages.jumpToPage(index);
    } else {
      _pages.animateToPage(
        index,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> _openTextSheet() => showReaderTextSheet(
    context,
    onChanged: () {
      if (!mounted) return;
      // A new Arabic font has its own Quran text.
      setState(() {
        _content = _load();
      });
    },
  );

  Future<void> _showTransliteration() async {
    await ReadingSwitch.transliteration.save(true);
    if (mounted) setState(() {});
  }

  Future<void> _openStepList(PrayerGuideContent content) async {
    final chosen = await showAdaptiveSheet<int>(
      context,
      showDragHandle: true,
      builder: (context) =>
          _StepList(steps: _steps, current: _index, content: content),
    );
    if (chosen != null && mounted) _goTo(chosen);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = ShiaColors.of(context);
    return Scaffold(
      backgroundColor: colors.readerGround,
      body: FutureBuilder<PrayerGuideContent>(
        future: _content,
        builder: (context, snapshot) {
          final content = snapshot.data;
          final step = _steps[_index];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: MediaQuery.paddingOf(context).top),
              ReaderTopBar(
                title: prayerNameIn(l10n, widget.prayer),
                subtitle: Text(l10n.setupStepOf(_index + 1, _steps.length)),
                progress: _progress,
                trailing: RoundIconButton(
                  label: l10n.readerTextSheetTitle,
                  icon: OutlineIcon(
                    OutlineGlyph.sliders,
                    size: 20,
                    color: colors.accent,
                  ),
                  onPressed: () => unawaited(_openTextSheet()),
                ),
              ),
              _RakaatBand(
                step: step,
                title: content?.guide.text('step.${step.kind.name}.title'),
                stepNumber: _index + 1,
                stepCount: _steps.length,
                onAllSteps: content == null
                    ? null
                    : () => unawaited(_openStepList(content)),
              ),
              Expanded(
                child: snapshot.hasError
                    ? SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: PrayerGuideLoadError(
                          onRetry: () => setState(() {
                            _content = _load();
                          }),
                        ),
                      )
                    : content == null
                    ? const Center(child: CircularProgressIndicator())
                    : PageView.builder(
                        controller: _pages,
                        onPageChanged: _onPageChanged,
                        itemCount: _steps.length,
                        itemBuilder: (context, i) => PrayerStepView(
                          key: ValueKey(i),
                          step: _steps[i],
                          last: i == _steps.length - 1,
                          content: content,
                          onShowTransliteration: _showTransliteration,
                        ),
                      ),
              ),
              if (content != null)
                _StepButtons(
                  onPrevious: _index == 0 ? null : () => _goTo(_index - 1),
                  onNext: _index == _steps.length - 1
                      ? null
                      : () => _goTo(_index + 1),
                  onDone: () => Navigator.of(context).maybePop(),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// "Rakaat 2 of 4" with a mark for each rakaat, and the way to every step.
class _RakaatBand extends StatelessWidget {
  const _RakaatBand({
    required this.step,
    required this.title,
    required this.stepNumber,
    required this.stepCount,
    required this.onAllSteps,
  });

  final PrayerStep step;
  final String? title;
  final int stepNumber;
  final int stepCount;
  final VoidCallback? onAllSteps;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = ShiaColors.of(context);
    final total = step.prayer.rakaats;
    final rakaat = l10n.prayerGuideRakaatOf(step.rakaat, total);
    return Container(
      padding: const EdgeInsetsDirectional.only(start: 16, end: 6),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.readerDivider)),
      ),
      // The button goes under the rakaat where the two do not fit side by
      // side: a small phone with large text.
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            // Read out as a whole each time the step changes.
            child: Semantics(
              container: true,
              liveRegion: true,
              label: [
                ?title,
                l10n.setupStepOf(stepNumber, stepCount),
                rakaat,
              ].join('. '),
              excludeSemantics: true,
              child: Wrap(
                spacing: 10,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    rakaat,
                    style: ShiaText.secondary.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colors.text,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 1; i <= total; i++)
                        Container(
                          width: 16,
                          height: 5,
                          margin: const EdgeInsetsDirectional.only(end: 4),
                          decoration: BoxDecoration(
                            color: i <= step.rakaat
                                ? colors.accent
                                : colors.chevron.withValues(alpha: 0.4),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          TextButton.icon(
            onPressed: onAllSteps,
            style: TextButton.styleFrom(
              minimumSize: const Size(44, 48),
              foregroundColor: colors.accent,
            ),
            icon: OutlineIcon(
              OutlineGlyph.lines,
              size: 18,
              color: colors.accent,
            ),
            label: Text(l10n.prayerGuideAllSteps),
          ),
        ],
      ),
    );
  }
}

/// One step, scrolling on its own.
class PrayerStepView extends StatelessWidget {
  const PrayerStepView({
    super.key,
    required this.step,
    required this.content,
    this.last = false,
    this.onShowTransliteration,
  });

  final PrayerStep step;
  final PrayerGuideContent content;
  final bool last;
  final VoidCallback? onShowTransliteration;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = ShiaColors.of(context);
    final guide = content.guide;
    final prayer = prayerNameIn(l10n, step.prayer);
    final id = 'step.${step.kind.name}';
    final body = ShiaText.body.copyWith(height: 1.45, color: colors.text);
    final voice = switch (step.voice) {
      PrayerVoice.aloud => l10n.prayerGuideVoiceAloud(prayer),
      PrayerVoice.quiet => l10n.prayerGuideVoiceQuiet,
      PrayerVoice.aloudRecommended => l10n.prayerGuideVoiceAloudRecommended,
      null => null,
    };
    final notes = guide.list('$id.note');

    return ListView(
      padding: pageGutter(context).copyWith(top: 12, bottom: 28),
      children: [
        Center(child: PrayerPosturePhoto(posture: step.posture)),
        const SizedBox(height: 14),
        Wrap(
          spacing: 10,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Semantics(
              header: true,
              child: Text(
                guide.text('$id.title'),
                style: ShiaText.sectionTitle.copyWith(color: colors.text),
              ),
            ),
            if (step.kind.recommended) const RecommendedTag(),
          ],
        ),
        const SizedBox(height: 6),
        Text(guide.text(step.textKey, prayer: prayer), style: body),
        if (voice != null) ...[
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: OutlineIcon(
                  OutlineGlyph.speaker,
                  size: 18,
                  color: colors.textMuted,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  voice,
                  style: ShiaText.secondary.copyWith(
                    height: 1.4,
                    color: colors.textMuted,
                  ),
                ),
              ),
            ],
          ),
        ],
        for (final recitation in step.recitations) ...[
          const SizedBox(height: 12),
          RecitationCard(recitation: recitation, content: content),
        ],
        // Off by default, and what a reader new to Arabic needs most.
        if (step.recitations.isNotEmpty &&
            ZikrTranslations.instance.showsTransliteration &&
            !showTransliteration &&
            onShowTransliteration != null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: onShowTransliteration,
              style: TextButton.styleFrom(
                minimumSize: const Size(44, 48),
                foregroundColor: colors.accent,
              ),
              child: Text(l10n.prayerGuideShowTransliteration),
            ),
          ),
        if (notes.isNotEmpty) ...[
          const SizedBox(height: 20),
          GroupLabel(l10n.prayerGuideGoodToKnow),
          const SizedBox(height: 8),
          GuideTextCard(bullets: notes, source: ZikrOpenSource.prayerGuide),
        ],
        if (last) ...[
          const SizedBox(height: 20),
          GroupLabel(l10n.prayerGuideAfter),
          const SizedBox(height: 8),
          CardList(
            children: [
              PrayerGuideZikrRow(
                uid: PrayerGuideZikr.tasbih,
                title: l10n.tasbeehModeZahra,
                initialTab: PrayerGuideZikr.tasbihTab,
                first: true,
              ),
              PrayerGuideZikrRow(
                uid: PrayerGuideZikr.taqibaatOf(step.prayer),
                last: true,
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _StepButtons extends StatelessWidget {
  const _StepButtons({
    required this.onPrevious,
    required this.onNext,
    required this.onDone,
  });

  final VoidCallback? onPrevious;

  /// Null on the last step, where the button is Done.
  final VoidCallback? onNext;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = ShiaColors.of(context);
    return Container(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.readerDivider)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: pageGutter(context).copyWith(top: 10, bottom: 10),
          // The buttons are of a fixed height and half the width each: past
          // this, "Previous" no longer fits a small phone.
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.3,
            child: Row(
              children: [
                Expanded(
                  child: PillButton(
                    label: l10n.commonPrevious,
                    onPressed: onPrevious,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: PillButton(
                    label: onNext == null ? l10n.commonDone : l10n.commonNext,
                    onPressed: onNext ?? onDone,
                    filled: true,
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

/// Every step of the prayer under its rakaat; tapping one goes to it.
class _StepList extends StatelessWidget {
  const _StepList({
    required this.steps,
    required this.current,
    required this.content,
  });

  final List<PrayerStep> steps;
  final int current;
  final PrayerGuideContent content;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = ShiaColors.of(context);
    final total = steps.first.prayer.rakaats;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.prayerGuideAllSteps,
                style: ShiaText.sectionTitle.copyWith(color: colors.text),
              ),
            ),
            for (var rakaat = 1; rakaat <= total; rakaat++) ...[
              const SizedBox(height: 18),
              GroupLabel(l10n.prayerGuideRakaatOf(rakaat, total)),
              const SizedBox(height: 8),
              CardList(children: _rowsOf(context, rakaat)),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _rowsOf(BuildContext context, int rakaat) {
    final colors = ShiaColors.of(context);
    final inRakaat = [
      for (var i = 0; i < steps.length; i++)
        if (steps[i].rakaat == rakaat) i,
    ];
    return [
      for (final i in inRakaat)
        Semantics(
          selected: i == current,
          child: CardListRow(
            first: i == inRakaat.first,
            last: i == inRakaat.last,
            leading: Text(
              localizeDigits('${i + 1}'),
              style: ShiaText.secondary.copyWith(
                fontWeight: FontWeight.w600,
                color: colors.textMuted,
              ),
            ),
            title: Text(content.guide.text('step.${steps[i].kind.name}.title')),
            titleStyle: i == current
                ? ShiaText.cardTitle.copyWith(color: colors.accent)
                : null,
            trailing: i == current
                ? OutlineIcon(
                    OutlineGlyph.check,
                    size: 18,
                    color: colors.accent,
                  )
                : null,
            onTap: () => Navigator.of(context).pop(i),
          ),
        ),
    ];
  }
}
