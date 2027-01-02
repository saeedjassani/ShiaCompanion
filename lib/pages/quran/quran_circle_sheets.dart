import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../l10n/l10n.dart';
import '../../models/quran_circle.dart';
import '../../services/analytics_service.dart';
import '../../services/quran_circle_remote.dart';
import '../../services/quran_circle_service.dart';
import '../../theme/shia_colors.dart';
import '../../utils/deep_links.dart';
import '../../utils/quran_index.dart';
import '../../widgets/app_toast.dart';
import '../../widgets/choice_sheet.dart';
import '../../widgets/outline_icon.dart';
import '../../widgets/page_chrome.dart';
import 'quran_circle_bar.dart';
import 'quran_circle_page.dart' show changeQuranCircle;
import 'recitation_track_sheet.dart' show describeRecitationPosition;
import 'verse_position_picker.dart';

/// The message that carries [circle]'s link.
String quranCircleMessage(QuranCircle circle, AppLocalizations l10n) => [
  circle.name,
  '',
  l10n.quranCircleShareInvite,
  buildCircleDeepLinkUrl(circle.id),
].join('\n');

void shareQuranCircle(QuranCircle circle, AppLocalizations l10n) {
  unawaited(
    AnalyticsService.feature(
      'quran_circle_link_shared',
      label: 'Quran Circle link shared',
    ),
  );
  unawaited(
    SharePlus.instance.share(
      ShareParams(text: quranCircleMessage(circle, l10n)),
    ),
  );
}

Future<VerseKey?> _pickVerse(BuildContext context, QuranCirclePlace from) =>
    showVersePositionPicker(
      context,
      initial: from.verse,
      browseByJuz: from.byJuz,
      describe: (verse) => describeRecitationPosition(verse, byJuz: from.byJuz),
      confirmVerb: context.l10n.trackStartAt,
    );

/// Asks the reciter where to go on from, and takes the circle there.
Future<void> pickQuranCirclePlace(
  BuildContext context,
  QuranCircleSession session,
) async {
  final from = session.place;
  if (from == null) return;
  final verse = await _pickVerse(context, from);
  if (verse != null) session.moveTo(verse);
}

/// Asks for a new circle's name, the reader's own and where to begin, and
/// starts it. Resolves to the circle, or null when closed.
Future<QuranCircle?> showQuranCircleForm(BuildContext context) {
  return showRevampSheet<QuranCircle>(
    context,
    title: context.l10n.quranCircleStart,
    closeLabel: context.l10n.commonCancel,
    builder: (_) => const _CircleForm(),
  );
}

class _CircleForm extends StatefulWidget {
  const _CircleForm();

  @override
  State<_CircleForm> createState() => _CircleFormState();
}

class _CircleFormState extends State<_CircleForm> {
  final _name = TextEditingController();
  final _myName = TextEditingController(
    text: QuranCircleService.instance.lastName,
  );
  QuranCirclePlace _place = const QuranCirclePlace(VerseKey(1, 1), byJuz: true);
  bool _nameMissing = false;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _myName.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    FocusScope.of(context).unfocus();
    final verse = await _pickVerse(context, _place);
    if (verse != null && mounted) setState(() => _place = _place.at(verse));
  }

  Future<void> _submit() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _nameMissing = true);
      return;
    }
    final l10n = context.l10n;
    setState(() => _busy = true);
    try {
      final joined = await QuranCircleService.instance.start(
        name: name,
        myName: _myName.text.trim(),
        place: _place,
      );
      unawaited(
        AnalyticsService.feature(
          'quran_circle_started',
          label: 'Quran Circle started',
          parameters: {'by': _place.byJuz ? 'juz' : 'surah'},
        ),
      );
      if (mounted) closeSheet(context, joined.circle);
    } on QuranCircleException {
      if (!mounted) return;
      setState(() => _busy = false);
      showToast(l10n.commonNetworkError);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = ShiaColors.of(context);
    final fieldStyle = ShiaText.body.copyWith(color: colors.text);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 6),
        TextField(
          controller: _name,
          autofocus: true,
          maxLength: quranCircleNameMax,
          textInputAction: TextInputAction.next,
          textCapitalization: TextCapitalization.sentences,
          style: fieldStyle,
          onChanged: (_) {
            if (_nameMissing) setState(() => _nameMissing = false);
          },
          decoration: revampFieldDecoration(
            context,
            label: l10n.trackName,
            hint: l10n.quranCircleNameHint,
            error: _nameMissing ? l10n.quranCircleNameMissing : null,
          ).copyWith(counterText: ''),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _myName,
          maxLength: quranCirclePersonNameMax,
          textInputAction: TextInputAction.done,
          textCapitalization: TextCapitalization.words,
          style: fieldStyle,
          decoration: revampFieldDecoration(
            context,
            label: l10n.quranCircleYourName,
            helper: l10n.sharedKhatmNameHelp,
          ).copyWith(counterText: ''),
        ),
        const SizedBox(height: 14),
        SegmentedSwitcher<bool>(
          segments: [
            Segment(true, l10n.quranCircleByJuz),
            Segment(false, l10n.quranCircleBySurah),
          ],
          selected: _place.byJuz,
          onChanged: (byJuz) => setState(
            () => _place = QuranCirclePlace(_place.verse, byJuz: byJuz),
          ),
        ),
        const SizedBox(height: 10),
        CardList(
          children: [
            CardListRow(
              first: true,
              last: true,
              title: Text(l10n.quranCircleBeginAt),
              subtitle: Text(
                describeRecitationPosition(_place.verse, byJuz: _place.byJuz),
              ),
              trailing: Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: OutlineIcon(
                  OutlineGlyph.chevronRight,
                  size: 16,
                  color: colors.chevron,
                  strokeWidth: 2.4,
                ),
              ),
              onTap: _pick,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          l10n.quranCircleSoundNote,
          style: ShiaText.caption.copyWith(color: colors.textMuted),
        ),
        const SizedBox(height: 14),
        PageButton(
          label: l10n.quranCircleStart,
          filled: true,
          busy: _busy,
          onPressed: _submit,
        ),
      ],
    );
  }
}

/// Who is in the circle, the link to invite others, and what the reader can
/// do in it: add a name, pass the turn, stop. [inviting] when it has just
/// been started. [onGoTo] asks the reciter for another verse, and [onPass]
/// who recites next.
Future<void> showQuranCirclePeople(
  BuildContext context, {
  required QuranCircleSession session,
  required VoidCallback onGoTo,
  required VoidCallback onPass,
  bool inviting = false,
}) {
  return showRevampSheet<void>(
    context,
    title: session.circle?.name ?? context.l10n.quranCircleTitle,
    closeLabel: context.l10n.commonClose,
    builder: (_) => _PeopleSheet(
      session: session,
      inviting: inviting,
      onGoTo: onGoTo,
      onPass: onPass,
    ),
  );
}

/// What [person] goes by in the circle: their name, or "Guest 2".
String _personLabel(
  QuranCircleSession session,
  String person,
  AppLocalizations l10n,
) {
  final guest = session.guestNumber(person);
  return guest == null
      ? session.people[person] ?? ''
      : l10n.quranCircleGuestNumber(guest);
}

/// [_personLabel], with "(you)" for the reader.
String _personTitle(
  QuranCircleSession session,
  String person,
  AppLocalizations l10n,
) {
  final label = _personLabel(session, person, l10n);
  return person == session.me ? l10n.quranCircleYouNamed(label) : label;
}

/// Asks who recites next, and passes them the turn: whoever comes after the
/// reciter in one tap, or anyone else here.
Future<void> showPassQuranCircleTurn(
  BuildContext context, {
  required QuranCircleSession session,
}) {
  return showRevampSheet<void>(
    context,
    title: context.l10n.quranCirclePassTitle,
    closeLabel: context.l10n.commonCancel,
    builder: (_) => _PassSheet(session: session),
  );
}

class _PassSheet extends StatefulWidget {
  const _PassSheet({required this.session});

  final QuranCircleSession session;

  @override
  State<_PassSheet> createState() => _PassSheetState();
}

class _PassSheetState extends State<_PassSheet> {
  QuranCircleSession get _session => widget.session;

  /// The first one offered, kept while the sheet is open: someone arriving
  /// must not change whose button it is under the reader's finger.
  String? _next;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _session
      ..holdPeople()
      ..addListener(_closeIfTurnLost);
  }

  @override
  void dispose() {
    _session
      ..removeListener(_closeIfTurnLost)
      ..releasePeople();
    super.dispose();
  }

  /// The host has taken the turn back meanwhile: it is no longer this
  /// reader's to pass.
  void _closeIfTurnLost() {
    if (!_busy && mounted && !_session.isMyTurn && !_session.isHost) {
      closeSheet(context);
    }
  }

  Future<void> _pass(String person) async {
    if (_busy) return;
    setState(() => _busy = true);
    final l10n = context.l10n;
    final said = l10n.quranCircleReciting(_personLabel(_session, person, l10n));
    unawaited(
      AnalyticsService.feature(
        'quran_circle_turn_passed',
        label: 'Quran Circle turn passed on',
      ),
    );
    final passed = await changeQuranCircle(l10n, () => _session.passTo(person));
    if (mounted) {
      passed ? closeSheet(context) : setState(() => _busy = false);
    }
    if (passed) showToast(said);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _session,
      builder: (context, _) {
        final circle = _session.circle;
        if (circle == null) return const SizedBox.shrink();
        final l10n = context.l10n;
        final muted = ShiaText.secondary.copyWith(
          color: ShiaColors.of(context).textMuted,
        );
        final people = _session.nextReciters;
        if (people.isEmpty) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 6),
              Text(l10n.quranCircleNobodyElse, style: muted),
              const SizedBox(height: 14),
              PageButton(
                label: l10n.sharedKhatmShareLink,
                glyph: OutlineGlyph.share,
                filled: true,
                onPressed: () => shareQuranCircle(circle, l10n),
              ),
            ],
          );
        }
        if (!people.contains(_next)) _next = people.first;
        final next = _next!;
        final others = people.where((person) => person != next).toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 6),
            PageButton(
              label: l10n.quranCircleGiveTurnTo(
                _personTitle(_session, next, l10n),
              ),
              filled: true,
              busy: _busy,
              onPressed: () => _pass(next),
            ),
            if (others.isNotEmpty) ...[
              const SizedBox(height: 18),
              Text(l10n.quranCircleSomeoneElse, style: muted),
              const SizedBox(height: 8),
              CardList(
                children: [
                  for (final (i, person) in others.indexed)
                    CardListRow(
                      first: i == 0,
                      last: i == others.length - 1,
                      title: Text(_personTitle(_session, person, l10n)),
                      subtitle: person == circle.host
                          ? Text(l10n.quranCircleHost)
                          : null,
                      trailing: Padding(
                        padding: const EdgeInsetsDirectional.only(end: 8),
                        child: OutlineIcon(
                          OutlineGlyph.chevronRight,
                          size: 16,
                          color: ShiaColors.of(context).chevron,
                          strokeWidth: 2.4,
                        ),
                      ),
                      onTap: _busy ? null : () => _pass(person),
                    ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}

class _PeopleSheet extends StatefulWidget {
  const _PeopleSheet({
    required this.session,
    required this.inviting,
    required this.onGoTo,
    required this.onPass,
  });

  final QuranCircleSession session;
  final bool inviting;
  final VoidCallback onGoTo;
  final VoidCallback onPass;

  @override
  State<_PeopleSheet> createState() => _PeopleSheetState();
}

class _PeopleSheetState extends State<_PeopleSheet> {
  QuranCircleSession get _session => widget.session;

  @override
  void initState() {
    super.initState();
    _session.holdPeople();
  }

  @override
  void dispose() {
    _session.releasePeople();
    super.dispose();
  }

  bool _busy = false;

  Future<void> _change(Future<void> Function() change) async {
    if (_busy) return;
    _busy = true;
    final l10n = context.l10n;
    final changed = await changeQuranCircle(l10n, change);
    _busy = false;
    if (changed && mounted) closeSheet(context);
  }

  Future<void> _editName() => showRevampSheet<void>(
    context,
    title: _session.myName.isEmpty
        ? context.l10n.quranCircleAddName
        : context.l10n.quranCircleChangeName,
    closeLabel: context.l10n.commonCancel,
    builder: (_) => _NameForm(session: _session),
  );

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _session,
      builder: (context, _) {
        final circle = _session.circle;
        if (circle == null) return const SizedBox.shrink();
        final l10n = context.l10n;
        final colors = ShiaColors.of(context);
        final me = _session.me;
        final canPass = _session.isHost || _session.isMyTurn;
        final others = _session.people.entries
            .where((person) => person.key != me)
            .toList();
        final named = others.where((person) => person.value.isNotEmpty).toList()
          ..sort((a, b) => a.value.compareTo(b.value));
        final guests = others.length - named.length;

        String? role(String person) {
          final roles = [
            if (person == circle.host) l10n.quranCircleHost,
            if (person == circle.reciter) l10n.quranCircleReciter,
          ];
          return roles.isEmpty ? null : roles.join(' · ');
        }

        final myRole = me == null ? null : role(me);
        // Known before the list of people is, which a guest's number needs.
        final myLabel = _session.myName.isNotEmpty || me == null
            ? _session.myName
            : _personLabel(_session, me, l10n);
        final hasGuests = guests > 0;
        const gap = SizedBox(height: 10);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              [
                quranCircleStatusLabel(_session, l10n),
                l10n.quranCircleHere(_session.count),
              ].join(' · '),
              style: ShiaText.secondary.copyWith(color: colors.textMuted),
            ),
            const SizedBox(height: 14),
            PageButton(
              label: l10n.sharedKhatmShareLink,
              glyph: OutlineGlyph.share,
              filled: widget.inviting,
              onPressed: () => shareQuranCircle(circle, l10n),
            ),
            const SizedBox(height: 16),
            CardList(
              children: [
                CardListRow(
                  first: true,
                  last: named.isEmpty && !hasGuests,
                  title: Text(
                    // A guest's number, for the reciter to know them by.
                    myLabel.isEmpty
                        ? l10n.quranCircleYou
                        : l10n.quranCircleYouNamed(myLabel),
                  ),
                  subtitle: myRole == null ? null : Text(myRole),
                  trailing: _RowAction(
                    label: _session.myName.isEmpty
                        ? l10n.quranCircleAddName
                        : l10n.commonEdit,
                    semanticsLabel: _session.myName.isEmpty
                        ? null
                        : l10n.quranCircleChangeName,
                    onPressed: _editName,
                  ),
                ),
                for (final (i, person) in named.indexed)
                  CardListRow(
                    last: i == named.length - 1 && !hasGuests,
                    title: Text(person.value),
                    subtitle: switch (role(person.key)) {
                      final role? => Text(role),
                      null => null,
                    },
                  ),
                if (hasGuests)
                  CardListRow(
                    last: true,
                    title: Text(l10n.quranCircleGuests(guests)),
                  ),
              ],
            ),
            if (canPass) ...[
              const SizedBox(height: 16),
              PageButton(
                label: l10n.quranCircleGiveTurn,
                glyph: OutlineGlyph.reciter,
                onPressed: () {
                  Navigator.of(context).pop();
                  widget.onPass();
                },
              ),
            ],
            if (_session.isHost && !_session.isMyTurn) ...[
              const SizedBox(height: 16),
              PageButton(
                label: l10n.quranCircleTakeTurn,
                glyph: OutlineGlyph.undo,
                onPressed: () => _change(_session.takeTurn),
              ),
            ],
            if (_session.setsVerse) ...[
              const SizedBox(height: 16),
              PageButton(
                label: l10n.quranCircleGoTo,
                glyph: OutlineGlyph.search,
                onPressed: () {
                  Navigator.of(context).pop();
                  widget.onGoTo();
                },
              ),
              gap,
              _session.isHost
                  ? PageButton(
                      label: l10n.quranCircleStop,
                      glyph: OutlineGlyph.pause,
                      onPressed: () =>
                          _change(() => _session.setReciting(false)),
                    )
                  : PageButton(
                      label: l10n.quranCircleHandBack,
                      glyph: OutlineGlyph.undo,
                      onPressed: () => _change(_session.handBack),
                    ),
            ],
          ],
        );
      },
    );
  }
}

/// A row's own action, which leaves the name most of the row.
class _RowAction extends StatelessWidget {
  const _RowAction({
    required this.label,
    required this.onPressed,
    this.semanticsLabel,
  });

  final String label;
  final String? semanticsLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Container(
    constraints: BoxConstraints(
      maxWidth: MediaQuery.sizeOf(context).width * 0.4,
    ),
    padding: const EdgeInsetsDirectional.only(start: 8, end: 6),
    child: PageTextAction(
      label: label,
      semanticsLabel: semanticsLabel,
      onPressed: onPressed,
    ),
  );
}

class _NameForm extends StatefulWidget {
  const _NameForm({required this.session});

  final QuranCircleSession session;

  @override
  State<_NameForm> createState() => _NameFormState();
}

class _NameFormState extends State<_NameForm> {
  late final _name = TextEditingController(
    text: widget.session.myName.isEmpty
        ? QuranCircleService.instance.lastName
        : widget.session.myName,
  );
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _busy = true);
    final changed = await changeQuranCircle(
      context.l10n,
      () => widget.session.setMyName(_name.text.trim()),
    );
    if (!mounted) return;
    changed ? closeSheet(context) : setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 6),
        TextField(
          controller: _name,
          autofocus: true,
          maxLength: quranCirclePersonNameMax,
          textInputAction: TextInputAction.done,
          textCapitalization: TextCapitalization.words,
          style: ShiaText.body.copyWith(color: ShiaColors.of(context).text),
          onSubmitted: (_) => _submit(),
          decoration: revampFieldDecoration(
            context,
            label: l10n.quranCircleYourName,
            helper: l10n.sharedKhatmNameHelp,
          ).copyWith(counterText: ''),
        ),
        const SizedBox(height: 14),
        PageButton(
          label: l10n.commonSave,
          filled: true,
          busy: _busy,
          onPressed: _submit,
        ),
      ],
    );
  }
}
