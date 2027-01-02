import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../l10n/hijri_l10n.dart' show civilDayMonth;
import '../../l10n/l10n.dart';
import '../../models/shared_khatm.dart';
import '../../services/analytics_service.dart';
import '../../services/shared_khatm_remote.dart';
import '../../services/shared_khatm_service.dart';
import '../../theme/shia_colors.dart';
import '../../utils/quran_index.dart';
import '../../widgets/app_toast.dart';
import '../../widgets/choice_sheet.dart';
import '../../widgets/outline_icon.dart';
import '../../widgets/page_chrome.dart';

/// "4, 11, 19-22", in the app language's digits.
String juzListLabel(Iterable<int> juz, AppLocalizations l10n) => [
  for (final (from, to) in juzRuns(juz))
    localizeDigits(
      // Two in a row read better apart: "4, 5".
      from == to
          ? '$from'
          : to == from + 1
          ? '$from${l10n.listSeparator}$to'
          : '$from–$to',
      l10n,
    ),
].join(l10n.listSeparator);

/// "Al-Baqarah 142 → Al-Baqarah 252", as the Quran screen's juz list has it.
String juzRangeLabel(int juz, AppLocalizations l10n) {
  String verse(VerseKey verse) => l10n.quranSurahAyah(
    surahInfoFor(verse.surah)?.displayName ??
        l10n.quranSurahNumber(verse.surah),
    verse.ayah ?? 1,
  );
  final bounds = allJuz()[juz - 1];
  return '${verse(bounds.start)} → ${verse(bounds.end)}';
}

/// Says why a change to a shared khatm did not happen.
void showSharedKhatmFailure(
  SharedKhatmException error,
  AppLocalizations l10n, {
  int? juz,
}) {
  final takenBy = error.takenBy;
  showToast(switch (error.failure) {
    SharedKhatmFailure.taken when takenBy != null && juz != null =>
      l10n.sharedKhatmTakenFirst(takenBy, juz),
    SharedKhatmFailure.taken ||
    SharedKhatmFailure.changed => l10n.sharedKhatmChanged,
    SharedKhatmFailure.gone => l10n.sharedKhatmGoneTitle,
    SharedKhatmFailure.failed => l10n.commonNetworkError,
  });
}

/// How far a khatm has got: what has been read in the accent, what is being
/// read in a lighter one.
class SharedKhatmBar extends StatelessWidget {
  const SharedKhatmBar({super.key, required this.khatm, this.height = 8});

  final SharedKhatm khatm;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    Widget part(int count, Color color) => count == 0
        ? const SizedBox.shrink()
        : Expanded(
            flex: count,
            child: ColoredBox(color: color),
          );
    // The words beside it say the same.
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(height / 2),
        child: SizedBox(
          height: height,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              part(khatm.doneCount, colors.accent),
              part(khatm.readingCount, colors.accent.withValues(alpha: 0.35)),
              part(sharedKhatmJuzCount - khatm.parts.length, colors.divider),
            ],
          ),
        ),
      ),
    );
  }
}

/// Asks for a new shared khatm's name and what goes with it, and starts it;
/// with [editing], changes that one's instead. Resolves to the khatm started
/// (or edited), or null when closed.
Future<SharedKhatm?> showSharedKhatmForm(
  BuildContext context, {
  SharedKhatm? editing,
}) {
  return showRevampSheet<SharedKhatm>(
    context,
    title: editing == null
        ? context.l10n.sharedKhatmStart
        : context.l10n.sharedKhatmEditTitle,
    closeLabel: context.l10n.commonCancel,
    builder: (_) => _KhatmForm(editing: editing),
  );
}

class _KhatmForm extends StatefulWidget {
  const _KhatmForm({this.editing});

  final SharedKhatm? editing;

  @override
  State<_KhatmForm> createState() => _KhatmFormState();
}

class _KhatmFormState extends State<_KhatmForm> {
  late final _name = TextEditingController(text: widget.editing?.name);
  late final _dedication = TextEditingController(
    text: widget.editing?.dedication,
  );
  late DateTime? _finishBy = widget.editing?.finishBy;
  bool _nameMissing = false;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _dedication.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    FocusScope.of(context).unfocus();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final current = _finishBy;
    final picked = await showDatePicker(
      context: context,
      // A khatm being edited may have passed its day.
      firstDate: current != null && current.isBefore(today) ? current : today,
      initialDate: current ?? DateTime(now.year, now.month, now.day + 30),
      lastDate: DateTime(now.year + 2, now.month, now.day),
      helpText: context.l10n.sharedKhatmDateLabel,
    );
    if (picked == null || !mounted) return;
    setState(() => _finishBy = picked);
  }

  Future<void> _submit() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _nameMissing = true);
      return;
    }
    final l10n = context.l10n;
    final navigator = Navigator.of(context);
    final service = SharedKhatmService.instance;
    final details = SharedKhatmDetails(
      name: name,
      dedication: _dedication.text.trim(),
      finishBy: _finishBy,
    );
    setState(() => _busy = true);
    try {
      final editing = widget.editing;
      final SharedKhatm khatm;
      if (editing == null) {
        khatm = await service.start(details);
        unawaited(
          AnalyticsService.feature(
            'shared_khatm_started',
            label: 'Khatm Together started',
          ),
        );
      } else {
        await service.edit(editing.id, details);
        khatm = editing;
      }
      if (mounted) navigator.pop(khatm);
    } on SharedKhatmException catch (error) {
      if (!mounted) return;
      setState(() => _busy = false);
      showSharedKhatmFailure(error, l10n);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = ShiaColors.of(context);
    final fieldStyle = ShiaText.body.copyWith(color: colors.text);
    final finishBy = _finishBy;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 6),
        // First, as most are read for someone who has died.
        TextField(
          controller: _dedication,
          autofocus: widget.editing == null,
          maxLength: sharedKhatmDedicationMax,
          textInputAction: TextInputAction.next,
          textCapitalization: TextCapitalization.words,
          style: fieldStyle,
          decoration: revampFieldDecoration(
            context,
            label: l10n.sharedKhatmDedicationLabel,
          ).copyWith(counterText: ''),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _name,
          maxLength: sharedKhatmNameMax,
          textInputAction: TextInputAction.done,
          textCapitalization: TextCapitalization.sentences,
          style: fieldStyle,
          onChanged: (_) {
            if (_nameMissing) setState(() => _nameMissing = false);
          },
          decoration: revampFieldDecoration(
            context,
            label: l10n.trackName,
            hint: l10n.sharedKhatmNameHint,
            error: _nameMissing ? l10n.trackNameRequired : null,
          ).copyWith(counterText: ''),
        ),
        const SizedBox(height: 14),
        CardList(
          children: [
            CardListRow(
              first: true,
              last: true,
              leading: OutlineIcon(
                OutlineGlyph.calendar,
                size: 22,
                color: colors.accent,
              ),
              title: Text(l10n.sharedKhatmDateLabel),
              subtitle: Text(
                finishBy == null
                    ? l10n.sharedKhatmNoDate
                    : civilDayMonth(finishBy, l10n, true),
              ),
              trailing: finishBy == null
                  ? null
                  : IconButton(
                      tooltip: l10n.sharedKhatmClearDate,
                      onPressed: () => setState(() => _finishBy = null),
                      icon: OutlineIcon(
                        OutlineGlyph.close,
                        size: 18,
                        color: colors.textMuted,
                      ),
                    ),
              onTap: _pickDate,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          l10n.sharedKhatmPrivacy,
          style: ShiaText.caption.copyWith(color: colors.textMuted),
        ),
        const SizedBox(height: 14),
        PageButton(
          label: widget.editing == null
              ? l10n.trackCreate
              : l10n.commonSaveChanges,
          filled: true,
          busy: _busy,
          onPressed: _submit,
        ),
      ],
    );
  }
}

/// Asks who will read [juz] of [khatmId] and puts them down for it. Resolves
/// to true once the juz is theirs.
Future<bool> showTakeJuzSheet(
  BuildContext context, {
  required String khatmId,
  required int juz,
}) async {
  final taken = await showRevampSheet<bool>(
    context,
    title: context.l10n.quranJuzNumber(juz),
    closeLabel: context.l10n.commonCancel,
    builder: (_) => _TakeJuzForm(khatmId: khatmId, juz: juz),
  );
  return taken ?? false;
}

class _TakeJuzForm extends StatefulWidget {
  const _TakeJuzForm({required this.khatmId, required this.juz});

  final String khatmId;
  final int juz;

  @override
  State<_TakeJuzForm> createState() => _TakeJuzFormState();
}

class _TakeJuzFormState extends State<_TakeJuzForm> {
  final _mine = TextEditingController(
    text: SharedKhatmService.instance.readerName,
  );
  final _theirs = TextEditingController();
  bool _forSomeoneElse = false;
  bool _nameMissing = false;
  bool _busy = false;

  TextEditingController get _name => _forSomeoneElse ? _theirs : _mine;

  @override
  void dispose() {
    _mine.dispose();
    _theirs.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _nameMissing = true);
      return;
    }
    final l10n = context.l10n;
    final navigator = Navigator.of(context);
    setState(() => _busy = true);
    try {
      await SharedKhatmService.instance.take(
        widget.khatmId,
        widget.juz,
        name: name,
        forSomeoneElse: _forSomeoneElse,
      );
      unawaited(
        AnalyticsService.feature(
          'shared_khatm_juz_taken',
          label: 'Khatm Together juz taken',
          parameters: {'for': _forSomeoneElse ? 'someone_else' : 'self'},
        ),
      );
      if (mounted) navigator.pop(true);
    } on SharedKhatmException catch (error) {
      if (!mounted) return;
      showSharedKhatmFailure(error, l10n, juz: widget.juz);
      if (error.failure == SharedKhatmFailure.failed) {
        setState(() => _busy = false);
      } else {
        navigator.pop(false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = ShiaColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          juzRangeLabel(widget.juz, l10n),
          style: ShiaText.secondary.copyWith(color: colors.textMuted),
        ),
        const SizedBox(height: 14),
        SegmentedSwitcher<bool>(
          segments: [
            Segment(false, l10n.sharedKhatmForMe),
            Segment(true, l10n.sharedKhatmForOther),
          ],
          selected: _forSomeoneElse,
          onChanged: (value) => setState(() {
            _forSomeoneElse = value;
            _nameMissing = false;
          }),
        ),
        const SizedBox(height: 16),
        TextField(
          key: ValueKey(_forSomeoneElse),
          controller: _name,
          autofocus: _name.text.isEmpty,
          maxLength: sharedKhatmReaderNameMax,
          textInputAction: TextInputAction.done,
          textCapitalization: TextCapitalization.words,
          style: ShiaText.body.copyWith(color: colors.text),
          onChanged: (_) {
            if (_nameMissing) setState(() => _nameMissing = false);
          },
          onSubmitted: (_) => _submit(),
          decoration: revampFieldDecoration(
            context,
            label: _forSomeoneElse
                ? l10n.sharedKhatmTheirName
                : l10n.sharedKhatmYourName,
            helper: l10n.sharedKhatmNameHelp,
            error: _nameMissing ? l10n.sharedKhatmNameMissing : null,
          ).copyWith(counterText: ''),
        ),
        const SizedBox(height: 14),
        PageButton(
          label: _forSomeoneElse
              ? l10n.sharedKhatmGive
              : l10n.sharedKhatmTake(widget.juz),
          filled: true,
          busy: _busy,
          onPressed: _submit,
        ),
      ],
    );
  }
}

/// What someone chose for a juz that is taken.
enum TakenJuzAction { read, markRead, markUnread, free }

/// A juz somebody has: who, and what can be done about it. Anyone can mark
/// it read, for a reader without a phone or on another one.
Future<TakenJuzAction?> showTakenJuzSheet(
  BuildContext context, {
  required int juz,
  required SharedKhatmPart part,
  required bool isMine,
}) {
  final l10n = context.l10n;
  return showRevampSheet<TakenJuzAction>(
    context,
    title: l10n.quranJuzNumber(juz),
    // Not the usual Done, which here would read as the juz being done.
    closeLabel: l10n.commonClose,
    builder: (context) {
      final colors = ShiaColors.of(context);
      void choose(TakenJuzAction action) => Navigator.of(context).pop(action);
      const gap = SizedBox(height: 10);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            part.done
                ? l10n.sharedKhatmDoneBy(part.name)
                : l10n.sharedKhatmReadingBy(part.name),
            style: ShiaText.body.copyWith(color: colors.text),
          ),
          const SizedBox(height: 2),
          Text(
            juzRangeLabel(juz, l10n),
            style: ShiaText.secondary.copyWith(color: colors.textMuted),
          ),
          const SizedBox(height: 16),
          if (isMine && !part.done) ...[
            PageButton(
              label: l10n.quranStartReading,
              filled: true,
              onPressed: () => choose(TakenJuzAction.read),
            ),
            gap,
          ],
          PageButton(
            label: part.done
                ? l10n.sharedKhatmMarkUnread
                : l10n.sharedKhatmMarkRead,
            glyph: part.done ? OutlineGlyph.undo : OutlineGlyph.check,
            onPressed: () => choose(
              part.done ? TakenJuzAction.markUnread : TakenJuzAction.markRead,
            ),
          ),
          gap,
          PageButton(
            label: isMine ? l10n.sharedKhatmGiveBack : l10n.sharedKhatmFree,
            danger: true,
            onPressed: () => choose(TakenJuzAction.free),
          ),
        ],
      );
    },
  );
}
