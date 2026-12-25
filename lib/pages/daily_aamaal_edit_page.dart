import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

import '../constants.dart';
import '../data/uid_title_data.dart';
import '../l10n/l10n.dart';
import '../models/daily_aamaal.dart';
import '../services/analytics_service.dart';
import '../services/daily_aamaal_store.dart';
import '../services/zikr_translations.dart';
import '../theme/shia_colors.dart';
import '../utils/aamaal_labels.dart';
import '../utils/lunar_date_matcher.dart';
import '../utils/zikr_occasions.dart';
import '../utils/zikr_reminder_labels.dart';
import '../widgets/app_toast.dart';
import '../widgets/choice_sheet.dart';
import '../widgets/outline_icon.dart';
import '../widgets/page_chrome.dart';
import 'zikr_picker_page.dart';

const Set<int> _everyDay = {1, 2, 3, 4, 5, 6, 7};

/// The recitations offered by name, by uid: the best known of the daily and
/// weekly ones.
const List<String> _suggestedZikrs = [
  'E18', // Dua Ahad
  'G4', // Ziyarat Ashura
  'G6', // Ziyarat Warith
  'E31', // Dua Kumayl, Thursday
  'E34', // Dua Nudba, Friday
];

const List<String> _suggestedBuiltIns = [
  aamaalNightPrayer,
  aamaalSadaqah,
  aamaalFridayGhusl,
];

/// The days [uid] is recited on, from its `day` patterns: Kumayl starts out
/// on Thursdays, anything without a weekday of its own on every day.
Set<int> _weekdaysOf(String uid) {
  final day = (itemMetadata[uid] as Map?)?['day'];
  final days = reminderWeekdaysFor(lunarPatternsFrom(day));
  return days.length == 7 ? const {} : days;
}

AamaalItem _itemForZikr(String uid, String title) => AamaalItem(
  id: aamaalIdForZikr(uid),
  name: title,
  weekdays: _weekdaysOf(uid.split('|').last),
);

/// Changing what is on the checklist: add, remove, put in order, and choose
/// the days something is for. Every change is kept as it is made.
class DailyAamaalEditPage extends StatefulWidget {
  const DailyAamaalEditPage({super.key});

  @override
  State<DailyAamaalEditPage> createState() => _DailyAamaalEditPageState();
}

class _DailyAamaalEditPageState extends State<DailyAamaalEditPage> {
  final DailyAamaalStore _store = DailyAamaalStore.instance;

  @override
  void initState() {
    super.initState();
    unawaited(trackScreen('Daily Aamaal Edit Page'));
  }

  void _remove(AamaalItem item) {
    final l10n = context.l10n;
    final before = [for (final other in _store.state.list) other.id];
    unawaited(_store.remove(item.id));
    unawaited(
      AnalyticsService.feature(
        'daily_aamaal_item_removed',
        label: 'Daily Aamaal item removed',
      ),
    );
    showToast(
      l10n.aamaalRemoved(aamaalTitle(item, l10n)),
      actionLabel: l10n.commonUndo,
      onAction: () async {
        await _store.put(item);
        // Back to its own place rather than the end.
        await _store.reorder(before);
      },
    );
  }

  void _move(int from, int to) {
    final ids = [for (final item in _store.state.list) item.id];
    ids.insert(to, ids.removeAt(from));
    unawaited(_store.reorder(ids));
  }

  Future<void> _add() => showRevampSheet<void>(
    context,
    title: context.l10n.aamaalAdd,
    builder: (sheet) => _AddSheet(page: context),
  );

  Future<void> _editItem(AamaalItem item) => showRevampSheet<void>(
    context,
    title: aamaalTitle(item, context.l10n),
    builder: (_) => _ItemSheet(item: item),
  );

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([_store, ZikrTranslations.instance]),
      builder: (context, _) {
        final l10n = context.l10n;
        final gutter = pageGutter(context);
        final state = _store.state;
        final list = state.list;

        return LargeTitlePage(
          title: l10n.aamaalEditTitle,
          subtitle: list.isEmpty ? null : l10n.aamaalEditHint,
          slivers: [
            SliverPadding(
              padding: gutter.copyWith(bottom: 14),
              sliver: SliverToBoxAdapter(
                child: PageButton(
                  label: l10n.aamaalAdd,
                  glyph: OutlineGlyph.plus,
                  filled: true,
                  onPressed: () => unawaited(_add()),
                ),
              ),
            ),
            if (list.isNotEmpty)
              SliverPadding(
                padding: gutter.copyWith(bottom: 18),
                sliver: SliverReorderableCardList(
                  itemCount: list.length,
                  onReorder: _move,
                  itemBuilder: (context, index) => _EditRow(
                    key: ValueKey(list[index].id),
                    item: list[index],
                    index: index,
                    last: index == list.length - 1,
                    onRemove: () => _remove(list[index]),
                    onMove: (to) => _move(index, to),
                    onTap: () => unawaited(_editItem(list[index])),
                  ),
                ),
              ),
            SliverPadding(
              padding: gutter,
              sliver: SliverToBoxAdapter(
                child: CardList(
                  children: [
                    CardSwitchRow(
                      label: l10n.aamaalShowOnHome,
                      value: _store.showsOnHome,
                      onChanged: (value) =>
                          unawaited(_store.setShownOnHome(value)),
                      last: true,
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

class _EditRow extends StatelessWidget {
  const _EditRow({
    super.key,
    required this.item,
    required this.index,
    required this.last,
    required this.onRemove,
    required this.onMove,
    required this.onTap,
  });

  final AamaalItem item;
  final int index;
  final bool last;
  final VoidCallback onRemove;
  final ValueChanged<int> onMove;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    final l10n = context.l10n;
    final title = aamaalTitle(item, l10n);
    return Semantics(
      customSemanticsActions: {
        if (index > 0)
          CustomSemanticsAction(label: l10n.playlistMoveUp): () =>
              onMove(index - 1),
        if (!last)
          CustomSemanticsAction(label: l10n.playlistMoveDown): () =>
              onMove(index + 1),
      },
      child: CardListRow(
        first: index == 0,
        last: last,
        leading: RowRemoveButton(
          label: l10n.aamaalRemove(title),
          onPressed: onRemove,
        ),
        title: Text(title),
        subtitle: Text(
          item.weekdays.isEmpty
              ? l10n.occasionEveryDay
              : reminderDaysLabel(
                  item.weekdays,
                  l10n,
                  firstDayOfWeek: MaterialLocalizations.of(context)
                      .firstDayOfWeekIndex,
                ),
        ),
        trailing: ReorderableDragStartListener(
          index: index,
          child: ExcludeSemantics(
            child: SizedBox.square(
              dimension: 44,
              child: Center(
                child: OutlineIcon(
                  OutlineGlyph.dragHandle,
                  color: colors.chevron,
                ),
              ),
            ),
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}

/// What can be added: a zikr from the app, something in the reader's own
/// words, or one of a few suggestions, each a tap.
class _AddSheet extends StatelessWidget {
  const _AddSheet({required this.page});

  /// The page under the sheet, which outlives it.
  final BuildContext page;

  static Future<bool> _put(AamaalItem item) async {
    final added = await DailyAamaalStore.instance.put(item);
    if (!added) {
      showToast(L10n.current.aamaalFull);
      return false;
    }
    unawaited(
      AnalyticsService.feature(
        'daily_aamaal_item_added',
        label: 'Daily Aamaal item added',
        // Never the reader's own words.
        parameters: {'item': item.isCustom ? 'custom' : item.id},
      ),
    );
    return true;
  }

  static Future<void> _putPrayers() async {
    for (final id in aamaalPrayerIds) {
      if (!await _put(AamaalItem(id: id))) return;
    }
  }

  Future<void> _chooseZikr(BuildContext context) async {
    Navigator.of(context).pop();
    final picked = await Navigator.of(page).push<UidTitleData>(
      MaterialPageRoute(builder: (_) => const ZikrPickerPage()),
    );
    if (picked == null) return;
    await _put(_itemForZikr(picked.uid, picked.title));
  }

  Future<void> _writeOwn(BuildContext context) async {
    Navigator.of(context).pop();
    if (!page.mounted) return;
    final name = await showRevampSheet<String>(
      page,
      title: page.l10n.aamaalAddOwn,
      closeLabel: page.l10n.commonCancel,
      builder: (_) => const _NameForm(),
    );
    if (name == null) return;
    await _put(
      AamaalItem(
        id: aamaalIdForCustom(
          DateTime.now().microsecondsSinceEpoch.toRadixString(36),
        ),
        name: name,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: DailyAamaalStore.instance,
      builder: (context, _) {
        final colors = ShiaColors.of(context);
        final l10n = context.l10n;
        final onList = {
          for (final item in DailyAamaalStore.instance.state.list) item.id,
        };
        final suggestions = [
          // A default that was removed can be put back from here.
          for (final id in [...defaultAamaalIds, ..._suggestedBuiltIns])
            if (_suggestedBuiltIns.contains(id) || !onList.contains(id))
              AamaalItem(
                id: id,
                weekdays: id == aamaalFridayGhusl
                    ? const {DateTime.friday}
                    : const {},
              ),
          for (final uid in _suggestedZikrs)
            if (items[uid] case final String title) _itemForZikr(uid, title),
        ];

        final hasPrayers = aamaalPrayerIds.every(onList.contains);

        Widget trailing(OutlineGlyph glyph, Color color) => Padding(
          padding: const EdgeInsetsDirectional.only(start: 8, end: 8),
          child: OutlineIcon(glyph, size: 20, color: color, strokeWidth: 2.2),
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CardList(
              children: [
                CardListRow(
                  first: true,
                  leading: OutlineIcon(
                    OutlineGlyph.search,
                    size: 22,
                    color: colors.accent,
                  ),
                  title: Text(l10n.aamaalAddZikr),
                  onTap: () => unawaited(_chooseZikr(context)),
                ),
                CardListRow(
                  last: true,
                  leading: OutlineIcon(
                    OutlineGlyph.pencil,
                    size: 22,
                    color: colors.accent,
                  ),
                  title: Text(l10n.aamaalAddOwn),
                  onTap: () => unawaited(_writeOwn(context)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            GroupLabel(l10n.aamaalSuggestions),
            const SizedBox(height: 8),
            CardList(
              children: [
                MergeSemantics(
                  child: Semantics(
                    selected: hasPrayers,
                    child: CardListRow(
                      first: true,
                      minHeight: 48,
                      title: Text(l10n.aamaalDailyPrayers),
                      subtitle: Text(
                        joinList([
                          for (final id in aamaalPrayerIds)
                            aamaalTitle(AamaalItem(id: id), l10n),
                        ], l10n),
                      ),
                      trailing: hasPrayers
                          ? trailing(OutlineGlyph.check, colors.success)
                          : trailing(OutlineGlyph.plus, colors.accent),
                      onTap: hasPrayers
                          ? null
                          : () {
                              unawaited(HapticFeedback.selectionClick());
                              unawaited(_putPrayers());
                            },
                    ),
                  ),
                ),
                for (final (i, item) in suggestions.indexed)
                  MergeSemantics(
                    child: Semantics(
                      selected: onList.contains(item.id),
                      child: CardListRow(
                        last: i == suggestions.length - 1,
                        minHeight: 48,
                        title: Text(aamaalTitle(item, l10n)),
                        trailing: onList.contains(item.id)
                            ? trailing(OutlineGlyph.check, colors.success)
                            : trailing(OutlineGlyph.plus, colors.accent),
                        onTap: onList.contains(item.id)
                            ? null
                            : () {
                                unawaited(HapticFeedback.selectionClick());
                                unawaited(_put(item));
                              },
                      ),
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}

/// The name of something of the reader's own; pops it.
class _NameForm extends StatefulWidget {
  const _NameForm();

  @override
  State<_NameForm> createState() => _NameFormState();
}

class _NameFormState extends State<_NameForm> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _controller.text.trim();
    if (name.isNotEmpty) Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          inputFormatters: [
            LengthLimitingTextInputFormatter(aamaalMaxNameLength),
          ],
          style: ShiaText.body.copyWith(color: ShiaColors.of(context).text),
          decoration: revampFieldDecoration(
            context,
            hint: l10n.aamaalAddOwnHint,
          ),
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => _submit(),
        ),
        const SizedBox(height: 14),
        PageButton(
          label: l10n.commonAdd,
          filled: true,
          onPressed: _controller.text.trim().isEmpty ? null : _submit,
        ),
      ],
    );
  }
}

/// One item's days, and its name when the reader wrote it.
class _ItemSheet extends StatefulWidget {
  const _ItemSheet({required this.item});

  final AamaalItem item;

  @override
  State<_ItemSheet> createState() => _ItemSheetState();
}

class _ItemSheetState extends State<_ItemSheet> {
  late Set<int> _days = widget.item.weekdays.isEmpty
      ? {..._everyDay}
      : {...widget.item.weekdays};

  late final TextEditingController _name = TextEditingController(
    text: widget.item.name,
  );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  AamaalItem get _item =>
      DailyAamaalStore.instance.state.items[widget.item.id] ?? widget.item;

  void _save(AamaalItem item) => unawaited(DailyAamaalStore.instance.put(item));

  void _toggle(int day) {
    setState(() {
      if (_days.length == 7) {
        // From every day, the first tap means only this one, as on the
        // reminder form.
        _days = {day};
      } else if (!_days.remove(day)) {
        _days.add(day);
      }
      // None left is no choice at all: back to every day.
      if (_days.isEmpty) _days = {..._everyDay};
    });
    unawaited(HapticFeedback.selectionClick());
    _save(_item.copyWith(weekdays: _days));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = ShiaColors.of(context);
    final firstDay = MaterialLocalizations.of(context).firstDayOfWeekIndex;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.item.isCustom) ...[
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.sentences,
            inputFormatters: [
              LengthLimitingTextInputFormatter(aamaalMaxNameLength),
            ],
            style: ShiaText.body.copyWith(color: colors.text),
            decoration: revampFieldDecoration(
              context,
              hint: l10n.aamaalAddOwnHint,
            ),
            onChanged: (value) {
              final name = value.trim();
              if (name.isNotEmpty) _save(_item.copyWith(name: name));
            },
          ),
          const SizedBox(height: 16),
        ],
        GroupLabel(l10n.aamaalWhichDays),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final day in orderedWeekdays(_everyDay, firstDay))
              ChoicePill(
                label: shortWeekdayName(day, l10n),
                semanticsLabel: weekdayName(day % 7),
                selected: _days.contains(day),
                onTap: () => _toggle(day),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 4),
          child: Text(
            _days.length == 7
                ? l10n.occasionEveryDay
                : reminderDaysLabel(
                    _days,
                    l10n,
                    firstDayOfWeek: firstDay,
                    long: true,
                  ),
            style: ShiaText.secondary.copyWith(color: colors.textMuted),
          ),
        ),
      ],
    );
  }
}
