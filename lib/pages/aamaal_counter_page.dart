import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../constants.dart';
import '../l10n/l10n.dart';
import '../models/aamaal_plan.dart';
import '../services/analytics_service.dart';
import '../services/daily_aamaal_store.dart';
import '../theme/shia_colors.dart';
import '../utils/aamaal_labels.dart';
import '../utils/shared_preferences.dart';
import '../widgets/aamaal_act_row.dart';
import '../widgets/app_toast.dart';
import '../widgets/page_chrome.dart';
import 'tasbeeh_page.dart';

/// Counts an act said many times over ("La ilaha illallah" a thousand times
/// in Rajab), over as many days as it takes: the count is kept with the
/// tracker's ticks, and reaching the number ticks it.
class AamaalCounterPage extends StatefulWidget {
  const AamaalCounterPage({
    super.key,
    required this.act,
    required this.storeKey,
  });

  final AamaalAct act;
  final String storeKey;

  @override
  State<AamaalCounterPage> createState() => _AamaalCounterPageState();
}

class _AamaalCounterPageState extends State<AamaalCounterPage> {
  final DailyAamaalStore _store = DailyAamaalStore.instance;
  int _countedThisSession = 0;

  AamaalAct get _act => widget.act;
  int get _goal => _act.times!;

  /// For counting on beads and adding them in one go; null where one tap at
  /// a time is quick enough.
  int? get _step => switch (_goal) {
    >= 500 => 100,
    >= 50 => 10,
    _ => null,
  };

  @override
  void initState() {
    super.initState();
    unawaited(trackScreen('Aamaal Counter Page'));
    // What another device counted.
    unawaited(_store.sync());
  }

  @override
  void dispose() {
    unawaited(_store.flush());
    if (_countedThisSession > 0) {
      unawaited(
        AnalyticsService.feature(
          'aamaal_tracker_counted',
          label: 'Aamaal Tracker act counted',
          parameters: {'count': _countedThisSession},
        ),
      );
    }
    super.dispose();
  }

  void _count(int by) {
    final before = _store.state.occasion(widget.storeKey).countOf(_act.id);
    unawaited(_store.countOccasion(widget.storeKey, _act, by));
    if (by < 0) return;
    _countedThisSession += by;
    // As the tasbeeh marks its targets, and to the reader's settings there:
    // every hundred, and the end.
    final after = before + by;
    final isAtGoal = before < _goal && after >= _goal;
    if (!isAtGoal && after ~/ 100 == before ~/ 100) return;
    if (SP.prefs.getBool(TasbeehPage.vibrateKey) ?? true) {
      unawaited(HapticFeedback.mediumImpact());
    }
    if (isAtGoal && (SP.prefs.getBool(TasbeehPage.beepKey) ?? true)) {
      unawaited(SystemSound.play(SystemSoundType.alert));
    }
  }

  void _addStep(int step) {
    _count(step);
    showToast(
      localizeDigits(context.l10n.aamaalCountAdded(step), context.l10n),
      actionLabel: context.l10n.commonUndo,
      onAction: () {
        _countedThisSession -= step;
        _count(-step);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    final l10n = context.l10n;
    final onRead = aamaalActOpener(context, _act);
    final label = _act.kind == AamaalActKind.custom ? null : _act.label;

    return Scaffold(
      backgroundColor: colors.ground,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: ListenableBuilder(
                listenable: _store,
                builder: (context, _) {
                  final marks = _store.state.occasion(widget.storeKey);
                  final total = marks.countOf(_act.id);
                  final today = _store.occasionCountToday(
                    widget.storeKey,
                    _act,
                  );
                  return FillOrScroll(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ToolHeader(title: l10n.tasbeehTitle),
                        const SizedBox(height: 14),
                        Text(
                          [aamaalActTitle(_act, l10n), ?label].join(' · '),
                          textAlign: TextAlign.center,
                          style: ShiaText.sectionTitle.copyWith(
                            color: colors.text,
                          ),
                        ),
                        if (_act.arabic case final arabic?) ...[
                          const SizedBox(height: 10),
                          Text(
                            arabic,
                            textAlign: TextAlign.center,
                            textDirection: TextDirection.rtl,
                            style: TextStyle(
                              fontFamily: arabicFont,
                              fontSize: 26,
                              height: 1.75,
                              color: colors.text,
                            ),
                          ),
                        ],
                        if (onRead != null)
                          Center(
                            child: PageTextAction(
                              label: l10n.aamaalCountRead,
                              onPressed: onRead,
                            ),
                          ),
                        const SizedBox(height: 8),
                        Expanded(
                          child: _CountPanel(
                            total: total,
                            goal: _goal,
                            // Only where the count runs over days.
                            today: _act.repeat == AamaalRepeat.month
                                ? today
                                : null,
                            done: marks.isDone(_act.id),
                            onTap: () => _count(1),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            SizedBox(
                              width: 80,
                              child: Semantics(
                                label: l10n.tasbeehMinusOne,
                                excludeSemantics: true,
                                button: true,
                                enabled: today > 0,
                                onTap: today > 0 ? () => _count(-1) : null,
                                child: PillButton(
                                  label: minusOneLabel,
                                  onPressed: today > 0
                                      ? () => _count(-1)
                                      : null,
                                ),
                              ),
                            ),
                            if (_step case final step?) ...[
                              const SizedBox(width: 10),
                              Expanded(
                                child: PillButton(
                                  label: localizeDigits(
                                    l10n.aamaalCountAdd(step),
                                    l10n,
                                  ),
                                  onPressed: () => _addStep(step),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The count over its number; a tap anywhere on it counts one.
class _CountPanel extends StatelessWidget {
  const _CountPanel({
    required this.total,
    required this.goal,
    required this.today,
    required this.done,
    required this.onTap,
  });

  final int total;
  final int goal;
  final int? today;
  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    final l10n = context.l10n;
    final today = this.today ?? 0;
    final progress = aamaalCountText(total, goal, today, l10n);
    return Semantics(
      button: true,
      label: l10n.tasbeehCountOne,
      value: done ? '$progress. ${l10n.aamaalAllDone}' : progress,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
          side: BorderSide(color: colors.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Column(
              children: [
                Expanded(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 150),
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              aamaalNumber(total, l10n),
                              style: TextStyle(
                                fontSize: 104,
                                height: 1,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -3,
                                color: colors.text,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              l10n.aamaalCountOf(aamaalNumber(goal, l10n)),
                              style: ShiaText.sectionTitle.copyWith(
                                fontWeight: FontWeight.w600,
                                color: colors.textMuted,
                              ),
                            ),
                            if (today > 0) ...[
                              const SizedBox(height: 4),
                              Text(
                                l10n.aamaalCountToday(
                                  aamaalNumber(today, l10n),
                                ),
                                style: ShiaText.body.copyWith(
                                  color: colors.textMuted,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    minHeight: 6,
                    value: (total / goal).clamp(0, 1).toDouble(),
                    backgroundColor: colors.readerDivider,
                    color: colors.accent,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  done ? l10n.aamaalAllDoneLine : l10n.tasbeehTapHint,
                  textAlign: TextAlign.center,
                  style: ShiaText.secondary.copyWith(
                    color: done ? colors.success : colors.textMuted,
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
