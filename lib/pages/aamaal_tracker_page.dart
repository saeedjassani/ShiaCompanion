import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import '../constants.dart';
import '../l10n/l10n.dart';
import '../services/aamaal_plans_repository.dart';
import '../services/daily_aamaal_store.dart';
import '../services/zikr_translations.dart';
import '../theme/shia_colors.dart';
import '../utils/aamaal_labels.dart';
import '../utils/aamaal_occasions.dart';
import '../widgets/aamaal_plan_card.dart';
import '../widgets/aamaal_widgets.dart';
import '../widgets/khatm_row.dart';
import '../widgets/outline_icon.dart';
import '../widgets/page_chrome.dart';
import 'aamaal_calendar_page.dart';
import 'aamaal_history_page.dart';
import 'aamaal_period_page.dart';
import 'daily_aamaal_page.dart';
import 'qaza_tracker_page.dart';
import 'settings_page.dart';

/// Aamaal Tracker (docs/DESIGN_SPEC.md): tonight's or today's aamaal when it
/// is a special one, the month's daily acts, what is coming up, and the way
/// to the reader's own daily list and to Qaza.
class AamaalTrackerPage extends StatefulWidget {
  const AamaalTrackerPage({super.key});

  @override
  State<AamaalTrackerPage> createState() => _AamaalTrackerPageState();
}

class _AamaalTrackerPageState extends State<AamaalTrackerPage> {
  final DailyAamaalStore _store = DailyAamaalStore.instance;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    unawaited(trackScreen('Aamaal Tracker Page'));
    // Another device may have ticked something since.
    unawaited(_store.sync());
    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  bool get _isSignedOut =>
      Firebase.apps.isEmpty || FirebaseAuth.instance.currentUser == null;

  @override
  Widget build(BuildContext context) {
    final repository = AamaalPlansRepository.instance;
    return ListenableBuilder(
      listenable: Listenable.merge([
        _store,
        repository,
        ZikrTranslations.instance,
        zikrIndexReady,
      ]),
      builder: (context, _) {
        final l10n = context.l10n;
        final gutter = pageGutter(context);
        final plans = repository.plans;
        final now = _store.now;
        final current = currentAamaalOccasions(plans, now);
        final periods = currentAamaalPeriods(plans, now);
        final upcoming = upcomingAamaalOccasions(plans, now, limit: 4);
        final recent = recentAamaalOccasions(
          plans,
          now,
          days: 10,
        ).take(3).toList();
        final isClosedForNow = _store.isTrackerClosedForNow;
        final list = _store.state.isStarted
            ? _store.state.progressOn(_store.today, current: true)
            : null;

        Widget section(List<Widget> children) => SliverPadding(
          padding: gutter.copyWith(bottom: 20),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        );

        return LargeTitlePage(
          title: l10n.aamaalTrackerTitle,
          subtitle: l10n.aamaalTrackerSubtitle,
          slivers: [
            for (final occurrence in current)
              section([
                _PlanHeader(
                  name: occurrence.plan.name,
                  note: occurrence.plan.note,
                  isNight: occurrence.isNight,
                  progress: aamaalProgressOf(
                    occurrence.plan.acts,
                    _store.state.occasion(occurrence.key),
                  ),
                ),
                AamaalActsCard(
                  key: ValueKey(occurrence.key),
                  acts: occurrence.plan.acts,
                  storeKey: occurrence.key,
                ),
              ]),
            for (final day in periods)
              if (day.actsAt(now) case final acts when acts.isNotEmpty)
                section([
                  _PlanHeader(
                    name: day.plan.name,
                    actionLabel: l10n.aamaalWholeMonth,
                    onAction: () => unawaited(
                      pushPageRoute(
                        context,
                        AamaalPeriodPage(planId: day.plan.id),
                      ),
                    ),
                    progress: aamaalProgressOf(
                      acts,
                      _store.state.occasion(day.key),
                    ),
                  ),
                  AamaalActsCard(
                    key: ValueKey(day.key),
                    acts: acts,
                    storeKey: day.key,
                  ),
                ]),
            if (upcoming.isNotEmpty)
              section([
                GroupLabel(l10n.homeComingUpTitle),
                const SizedBox(height: 8),
                AamaalOccasionList(occurrences: upcoming),
                const SizedBox(height: 4),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: PageTextAction(
                    label: l10n.aamaalAllSpecial,
                    onPressed: () => unawaited(
                      pushPageRoute(context, const AamaalCalendarPage()),
                    ),
                  ),
                ),
              ]),
            if (recent.isNotEmpty)
              section([
                GroupLabel(l10n.aamaalJustPassed),
                const SizedBox(height: 8),
                AamaalOccasionList(occurrences: recent),
              ]),
            section([
              CardList(
                children: [
                  _LinkRow(
                    glyph: OutlineGlyph.checklist,
                    title: l10n.dailyAamaalTitle,
                    subtitle: list == null
                        ? l10n.aamaalInviteBody
                        : aamaalProgressText(list.done, list.total, l10n),
                    first: true,
                    onTap: () => unawaited(
                      pushPageRoute(context, const DailyAamaalPage()),
                    ),
                  ),
                  const KhatmRow(),
                  if (_store.state.occasions.values.any(
                    (marks) => marks.hasAnyDone,
                  ))
                    _LinkRow(
                      glyph: OutlineGlyph.history,
                      title: l10n.aamaalHistoryTitle,
                      subtitle: l10n.aamaalHistorySubtitle,
                      onTap: () => unawaited(
                        pushPageRoute(context, const AamaalHistoryPage()),
                      ),
                    ),
                  _LinkRow(
                    glyph: OutlineGlyph.calendar,
                    title: l10n.menuQazaTracker,
                    subtitle: l10n.qazaSubtitle,
                    last: true,
                    onTap: () => unawaited(
                      pushPageRoute(context, const QazaTrackerPage()),
                    ),
                  ),
                ],
              ),
            ]),
            section([
              GroupLabel(l10n.aamaalShowOnHome),
              const SizedBox(height: 8),
              CardList(
                children: [
                  CardSwitchRow(
                    label: l10n.aamaalTrackerSubtitle,
                    hint: _store.showsTrackerOnHome && isClosedForNow
                        ? l10n.aamaalHiddenForNow
                        : l10n.aamaalShowOnHomeHint,
                    value: _store.showsTrackerOnHome && !isClosedForNow,
                    onChanged: (value) =>
                        unawaited(_store.setTrackerShownOnHome(value)),
                    last: list == null,
                  ),
                  if (list != null) const DailyAamaalHomeSwitch(),
                ],
              ),
            ]),
            SliverPadding(
              padding: gutter,
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AamaalNote(l10n.aamaalRecommendedNote),
                    AamaalNote(l10n.aamaalAutoNote),
                    if (_isSignedOut)
                      AamaalNoteAction(
                        text: l10n.aamaalOnThisDevice,
                        action: l10n.aamaalBackUp,
                        onAction: () => unawaited(
                          pushPageRoute(
                            context,
                            const SettingsPage(toSignIn: true),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// What a card of acts is for, over it: the night's or month's name, and how
/// much is done.
class _PlanHeader extends StatelessWidget {
  const _PlanHeader({
    required this.name,
    required this.progress,
    this.note,
    this.isNight,
    this.actionLabel,
    this.onAction,
  });

  final String name;
  final String? note;
  final ({int done, int total}) progress;

  /// Tags it Tonight or Today; null for a month.
  final bool? isNight;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 4, bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isNight case final isNight?) ...[
            AamaalNowTag(isNight: isNight),
            const SizedBox(height: 6),
          ],
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    name,
                    style: ShiaText.sectionTitle.copyWith(color: colors.text),
                  ),
                ),
              ),
              if (actionLabel case final label?)
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 160),
                  child: PageTextAction(label: label, onPressed: onAction),
                ),
            ],
          ),
          if (note case final note?)
            Text(
              note,
              style: ShiaText.secondary.copyWith(color: colors.textMuted),
            ),
          const SizedBox(height: 2),
          Transform.translate(
            // The line has a start inset of its own.
            offset: Offset(
              Directionality.of(context) == TextDirection.rtl ? 4 : -4,
              0,
            ),
            child: AamaalProgressLine(progress: progress),
          ),
        ],
      ),
    );
  }
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({
    required this.glyph,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.first = false,
    this.last = false,
  });

  final OutlineGlyph glyph;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool first;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    return CardListRow(
      first: first,
      last: last,
      leading: OutlineIcon(glyph, size: 22, color: colors.accent),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: Padding(
        padding: const EdgeInsetsDirectional.only(start: 8, end: 8),
        child: OutlineIcon(
          OutlineGlyph.chevronRight,
          size: 16,
          color: colors.chevron,
          strokeWidth: 2.4,
        ),
      ),
      onTap: onTap,
    );
  }
}
