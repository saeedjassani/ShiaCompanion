import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../constants.dart';
import '../data/universal_data.dart';
import '../l10n/hijri_l10n.dart';
import '../l10n/l10n.dart';
import '../models/daily_aamaal.dart';
import '../services/analytics_service.dart';
import '../services/daily_aamaal_store.dart';
import '../services/zikr_translations.dart';
import '../theme/shia_colors.dart';
import '../utils/aamaal_day.dart';
import '../utils/aamaal_labels.dart';
import '../utils/zikr_reminder_labels.dart';
import '../widgets/aamaal_tick.dart';
import '../widgets/outline_icon.dart';
import '../widgets/page_chrome.dart';
import 'daily_aamaal_edit_page.dart';
import 'quran/quran_page.dart';
import 'settings_page.dart';
import 'tasbeeh_page.dart';
import 'todays_recitation_page.dart';

/// The zikr the night prayer opens: Namaz-e-Shab.
const String _nightPrayerUid = 'F2';

/// Daily Aamaal (docs/DESIGN_SPEC.md, "Daily Aamaal"): the week as rings,
/// then the picked day's checklist. A circle ticks its line; a line that
/// leads somewhere (a dua, the Quran, the tasbeeh) opens it, and any other
/// ticks from anywhere on the row.
///
/// Deliberately no streak and nothing in red: worship missed, or not due,
/// is not a game lost.
class DailyAamaalPage extends StatefulWidget {
  const DailyAamaalPage({super.key});

  @override
  State<DailyAamaalPage> createState() => _DailyAamaalPageState();
}

class _DailyAamaalPageState extends State<DailyAamaalPage> {
  final DailyAamaalStore _store = DailyAamaalStore.instance;

  /// The day on show; null for today, which it then follows past Fajr.
  DateTime? _picked;

  /// Which seven days the rings show: 0 ends today, 1 the week before.
  int _weeksBack = 0;

  static const int _maxWeeksBack = aamaalRetentionDays ~/ 7;

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    unawaited(trackScreen('Daily Aamaal Page'));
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

  void _edit() =>
      unawaited(pushPageRoute(context, const DailyAamaalEditPage()));

  void _toggle(AamaalItem item, DateTime day, bool done) {
    unawaited(HapticFeedback.selectionClick());
    unawaited(_store.setDone(item.id, day, !done));
  }

  /// What a line opens, or null for one that only ticks.
  VoidCallback? _opener(AamaalItem item, AppLocalizations l10n) {
    void openZikr(String uid) => unawaited(
      handleUniversalDataClick(
        context,
        UniversalData(uid, '${items[uid]}', 0),
        source: ZikrOpenSource.dailyAamaal,
      ),
    );
    void push(Widget page) => unawaited(pushPageRoute(context, page));

    final uid = item.id == aamaalNightPrayer ? _nightPrayerUid : item.zikrUid;
    if (uid != null) {
      return items[uid] is String ? () => openZikr(uid) : null;
    }
    return switch (item.id) {
      aamaalTasbih => () => push(const TasbeehPage()),
      aamaalQuran => () => push(const QuranPage()),
      aamaalDua => () => push(const TodaysRecitationPage()),
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        _store,
        ZikrTranslations.instance,
        zikrIndexReady,
      ]),
      builder: (context, _) {
        final l10n = context.l10n;
        final gutter = pageGutter(context);
        final state = _store.state;

        if (!state.isStarted) {
          return LargeTitlePage(
            title: l10n.dailyAamaalTitle,
            slivers: [
              SliverPadding(
                padding: gutter,
                sliver: SliverToBoxAdapter(
                  child: EmptyStateCard(
                    glyph: OutlineGlyph.checklist,
                    title: l10n.aamaalInviteTitle,
                    body: l10n.aamaalInviteBody,
                    actionLabel: l10n.aamaalInviteStart,
                    onAction: () => unawaited(_store.start()),
                  ),
                ),
              ),
            ],
          );
        }

        final now = _store.now;
        final today = _store.today;
        final day = _picked ?? today;
        final isToday = day == today;
        final list = state.itemsOn(day);
        final progress = state.progressOn(day, current: isToday);
        // Past midnight the day before is still open; say so, or its date
        // at the top looks like a mistake.
        final untilFajr = isToday && now.day != today.day;

        return LargeTitlePage(
          title: l10n.dailyAamaalTitle,
          subtitle: civilDayMonth(day, l10n, true),
          actions: [
            PageTextAction(
              label: l10n.commonEdit,
              semanticsLabel: l10n.aamaalEditTitle,
              onPressed: _edit,
            ),
          ],
          slivers: [
            SliverPadding(
              padding: gutter.copyWith(bottom: 14),
              sliver: SliverToBoxAdapter(
                child: _WeekCard(
                  state: state,
                  today: today,
                  picked: day,
                  weeksBack: _weeksBack,
                  onPick: (date) =>
                      setState(() => _picked = date == today ? null : date),
                  onEarlier: _weeksBack >= _maxWeeksBack
                      ? null
                      : () => setState(() => _weeksBack++),
                  onLater: _weeksBack == 0
                      ? null
                      : () => setState(() => _weeksBack--),
                ),
              ),
            ),
            if (list.isEmpty)
              SliverPadding(
                padding: gutter,
                sliver: SliverToBoxAdapter(
                  child: EmptyStateCard(
                    glyph: OutlineGlyph.checklist,
                    title: l10n.aamaalEmptyTitle,
                    body: l10n.aamaalEmptyBody,
                    actionLabel: l10n.aamaalEditTitle,
                    onAction: _edit,
                  ),
                ),
              )
            else ...[
              SliverPadding(
                padding: gutter.copyWith(bottom: 8),
                sliver: SliverToBoxAdapter(
                  child: _ProgressLine(progress: progress),
                ),
              ),
              SliverPadding(
                padding: gutter,
                sliver: SliverToBoxAdapter(
                  child: _DayList(
                    items: list,
                    day: state.day(day),
                    times: isToday ? aamaalPrayerTimesOn(day) : const {},
                    now: now,
                    onToggle: (item, done) => _toggle(item, day, done),
                    openerFor: (item) => _opener(item, l10n),
                  ),
                ),
              ),
            ],
            SliverPadding(
              padding: gutter.copyWith(top: 14),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (untilFajr) _Note(l10n.aamaalUntilFajr),
                    if (state.prayersHidden)
                      _NoteAction(
                        text: l10n.aamaalPrayersAreHidden,
                        action: l10n.aamaalShowPrayers,
                        onAction: () =>
                            unawaited(_store.setPrayersHidden(false)),
                      ),
                    if (list.isNotEmpty) _Note(l10n.aamaalAutoNote),
                    if (_isSignedOut)
                      _NoteAction(
                        text: l10n.aamaalOnThisDevice,
                        action: l10n.aamaalBackUp,
                        onAction: () => unawaited(
                          pushPageRoute(context, const SettingsPage()),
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

/// Seven days as rings, today last, with arrows to the weeks before.
class _WeekCard extends StatelessWidget {
  const _WeekCard({
    required this.state,
    required this.today,
    required this.picked,
    required this.weeksBack,
    required this.onPick,
    required this.onEarlier,
    required this.onLater,
  });

  final DailyAamaal state;
  final DateTime today;
  final DateTime picked;
  final int weeksBack;
  final ValueChanged<DateTime> onPick;
  final VoidCallback? onEarlier;
  final VoidCallback? onLater;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    final l10n = context.l10n;
    final days = [
      for (var i = 6; i >= 0; i--)
        DateTime(today.year, today.month, today.day - weeksBack * 7 - i),
    ];

    Widget arrow(OutlineGlyph glyph, String label, VoidCallback? onTap) =>
        IconButton(
          tooltip: label,
          onPressed: onTap,
          icon: OutlineIcon(
            glyph,
            size: 20,
            color: onTap == null ? colors.line : colors.accent,
            strokeWidth: 2.2,
          ),
        );

    return CardList(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
          child: Row(
            children: [
              arrow(
                OutlineGlyph.chevronLeft,
                l10n.aamaalEarlierDays,
                onEarlier,
              ),
              Expanded(
                child: Text(
                  weeksBack == 0
                      ? l10n.aamaalLastSevenDays
                      : '${civilDayMonth(days.first, l10n)} – '
                            '${civilDayMonth(days.last, l10n)}',
                  textAlign: TextAlign.center,
                  style: ShiaText.secondary.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.text,
                  ),
                ),
              ),
              arrow(OutlineGlyph.chevronRight, l10n.aamaalLaterDays, onLater),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(6, 0, 6, 10),
          child: Row(
            children: [
              for (final date in days)
                Expanded(
                  child: _DayButton(
                    date: date,
                    isToday: date == today,
                    selected: date == picked,
                    progress: state.progressOn(date, current: date == today),
                    started: state.day(date).marks.isNotEmpty,
                    onTap: () => onPick(date),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DayButton extends StatelessWidget {
  const _DayButton({
    required this.date,
    required this.isToday,
    required this.selected,
    required this.progress,
    required this.started,
    required this.onTap,
  });

  final DateTime date;
  final bool isToday;
  final bool selected;
  final ({int done, int total}) progress;

  /// Whether anything was ticked that day at all.
  final bool started;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    final l10n = context.l10n;
    final name = isToday ? l10n.commonToday : civilDayMonth(date, l10n, true);
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: started
          ? l10n.aamaalDaySemantics(
              name,
              l10n.aamaalProgress(progress.done, progress.total),
            )
          : name,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: selected ? colors.selectedTint : null,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    shortWeekdayName(date.weekday, l10n),
                    style: ShiaText.caption.copyWith(
                      fontWeight: isToday ? FontWeight.w700 : FontWeight.w400,
                      color: isToday ? colors.accent : colors.textMuted,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              AamaalDayRing(
                day: date.day,
                progress: progress.total == 0
                    ? 0
                    : progress.done / progress.total,
                size: 36,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "3 of 8 done", or the day's dua once it all is.
class _ProgressLine extends StatelessWidget {
  const _ProgressLine({required this.progress});

  final ({int done, int total}) progress;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    final l10n = context.l10n;
    final allDone = progress.done == progress.total;
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 4),
      child: Semantics(
        liveRegion: true,
        child: Text(
          allDone
              ? l10n.aamaalAllDoneLine
              : l10n.aamaalProgress(progress.done, progress.total),
          style: ShiaText.secondary.copyWith(
            fontWeight: FontWeight.w600,
            color: allDone ? colors.success : colors.textMuted,
          ),
        ),
      ),
    );
  }
}

class _DayList extends StatelessWidget {
  const _DayList({
    required this.items,
    required this.day,
    required this.times,
    required this.now,
    required this.onToggle,
    required this.openerFor,
  });

  final List<AamaalItem> items;
  final AamaalDay day;

  /// Today's prayer times; empty for another day.
  final Map<String, DateTime> times;
  final DateTime now;
  final void Function(AamaalItem item, bool done) onToggle;
  final VoidCallback? Function(AamaalItem item) openerFor;

  @override
  Widget build(BuildContext context) {
    return CardList(
      children: [
        for (final (i, item) in items.indexed)
          _Row(
            key: ValueKey(item.id),
            item: item,
            done: day.isDone(item.id),
            open: aamaalIsOpen(item.id, times, now),
            time: times[item.id],
            onToggle: () => onToggle(item, day.isDone(item.id)),
            onOpen: openerFor(item),
            first: i == 0,
            last: i == items.length - 1,
          ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    super.key,
    required this.item,
    required this.done,
    required this.open,
    required this.time,
    required this.onToggle,
    required this.onOpen,
    required this.first,
    required this.last,
  });

  final AamaalItem item;
  final bool done;
  final bool open;
  final DateTime? time;
  final VoidCallback onToggle;
  final VoidCallback? onOpen;
  final bool first;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    final l10n = context.l10n;
    final title = aamaalTitle(item, l10n);
    final time = this.time;
    final onOpen = this.onOpen;

    Widget tick = SizedBox.square(
      dimension: 48,
      child: Center(
        child: AamaalTick(done: done, faint: !open),
      ),
    );
    if (onOpen != null) {
      // Two things to do on this row, so the circle is a button of its own.
      tick = Semantics(
        container: true,
        checked: done,
        label: title,
        excludeSemantics: true,
        onTap: onToggle,
        child: InkResponse(onTap: onToggle, radius: 24, child: tick),
      );
    }

    final row = CardListRow(
      first: first,
      last: last,
      leading: Transform.translate(
        // The circle's 48 px target reaches the card's edge; the circle
        // itself lines up with other lists' icons.
        offset: Offset(
          Directionality.of(context) == TextDirection.rtl ? 8 : -8,
          0,
        ),
        child: tick,
      ),
      title: Text(title),
      subtitle: item.id == aamaalDua ? Text(l10n.aamaalItemDuaHint) : null,
      trailing: time != null
          ? Padding(
              padding: const EdgeInsetsDirectional.only(start: 8, end: 8),
              child: Text(
                clockLabel(time.hour, time.minute),
                style: ShiaText.secondary.copyWith(
                  color: colors.textMuted,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            )
          : onOpen != null
          ? Padding(
              padding: const EdgeInsetsDirectional.only(start: 8, end: 8),
              child: OutlineIcon(
                OutlineGlyph.chevronRight,
                size: 16,
                color: colors.chevron,
                strokeWidth: 2.4,
              ),
            )
          : null,
      onTap: onOpen ?? onToggle,
    );
    return onOpen == null
        ? MergeSemantics(
            child: Semantics(checked: done, child: row),
          )
        : row;
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
      child: Text(
        text,
        style: ShiaText.caption.copyWith(
          color: ShiaColors.of(context).textMuted,
        ),
      ),
    );
  }
}

/// A note with something to do about it.
class _NoteAction extends StatelessWidget {
  const _NoteAction({
    required this.text,
    required this.action,
    required this.onAction,
  });

  final String text;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: ShiaText.caption.copyWith(
                color: ShiaColors.of(context).textMuted,
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Large text wraps the action rather than squeezing the note out.
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 140),
            child: PageTextAction(label: action, onPressed: onAction),
          ),
        ],
      ),
    );
  }
}
