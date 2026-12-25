import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../constants.dart';
import '../data/uid_title_data.dart';
import '../data/universal_data.dart';
import '../navigation/app_destinations.dart';
import '../pages/list_items.dart';
import '../services/analytics_service.dart';
import '../services/content_request_service.dart';
import '../services/zikr_translations.dart';
import '../l10n/l10n.dart';
import '../theme/shia_colors.dart';
import '../utils/content_search.dart';
import '../utils/quran_index.dart';
import '../utils/zikr_lists.dart';
import 'choice_sheet.dart';
import 'outline_icon.dart';
import 'page_chrome.dart';
import 'app_toast.dart';
import 'zikr_list_row.dart';

/// How a [ContentRequestForm] was closed: with a request to send
/// ([ContentRequestDraft]), or by finding it in the app already
/// ([ContentRequestMatch]).
sealed class ContentRequestResult {
  const ContentRequestResult();
}

/// Something the app already has that answers what is being asked for.
class ContentRequestMatch extends ContentRequestResult {
  const ContentRequestMatch.content(
    UidTitleData this.entry, {
    this.isBook = false,
  }) : destination = null;
  const ContentRequestMatch.destination(AppDestination this.destination)
    : entry = null,
      isBook = false;

  /// The zikr, surah or book, unless this is a [destination].
  final UidTitleData? entry;
  final bool isBook;

  /// The feature or setting: people ask here for "change azan sound" too.
  final AppDestination? destination;

  void open(BuildContext context) {
    final entry = this.entry;
    if (entry == null) {
      destination!.open(context);
      return;
    }
    final item = UniversalData(entry.uid, entry.title, isBook ? 1 : 0);
    if (!isBook && isZikrGroup(entry)) {
      pushPageRoute(
        context,
        ItemList(entry.getUId().split('~')[1], item.displayTitle),
      );
    } else {
      unawaited(
        handleUniversalDataClick(context, item, source: ZikrOpenSource.search),
      );
    }
  }
}

/// The most [requestMatches] offers: enough to recognise the one meant,
/// without pushing Send off the screen.
const int maxRequestMatches = 3;

/// What the app already has under [title], for the request form to offer
/// before anything is sent. About one request in five was for a surah or a
/// famous dua that was there all along. The kind being asked for, [type],
/// comes first: "kumayl" is the dua before it is a book about it.
List<ContentRequestMatch> requestMatches(
  SearchableContent content,
  String title, {
  ContentRequestType type = ContentRequestType.zikr,
}) {
  final query = title.trim();
  // One or two letters match half the app.
  if (query.length < 3) return const [];
  bool isBook(UidTitleData entry) => content.libraryUids.contains(entry.uid);
  final found = searchContent(content.entries, content.libraryUids, query);
  final wantsBook = type == ContentRequestType.book;
  return [
    // At most one feature, so the duas - what most requests are for - show.
    for (final destination in searchAppDestinations(query).take(1))
      if (destination.id != 'request_content')
        ContentRequestMatch.destination(destination),
    for (final entry in [
      ...found.where((entry) => isBook(entry) == wantsBook),
      ...found.where((entry) => isBook(entry) != wantsBook),
    ].take(maxRequestMatches))
      ContentRequestMatch.content(entry, isBook: isBook(entry)),
  ].take(maxRequestMatches).toList();
}

/// What the reader filled in, before it is sent anywhere.
class ContentRequestDraft extends ContentRequestResult {
  const ContentRequestDraft({
    required this.type,
    required this.title,
    required this.details,
  });

  final ContentRequestType type;
  final String title;
  final String details;
}

/// Asks the reader which zikr or book they'd like added, files it with
/// [ContentRequestService], and confirms with a snackbar. [initialTitle]
/// pre-fills the name - search passes the query that found nothing.
///
/// While they type, the form offers what the app already has by that name;
/// choosing one opens it and sends nothing.
///
/// [source] is only for analytics: which entry point the request came from.
Future<void> showContentRequestDialog(
  BuildContext context, {
  ContentRequestType initialType = ContentRequestType.zikr,
  String initialTitle = '',
  required String source,
}) async {
  final content = await _loadContent();
  if (!context.mounted) return;
  final result = await showRevampSheet<ContentRequestResult>(
    context,
    title: context.l10n.settingsRequestContent,
    closeLabel: context.l10n.commonCancel,
    builder: (_) => ContentRequestForm(
      initialType: initialType,
      initialTitle: initialTitle,
      content: content,
    ),
  );
  if (result is ContentRequestMatch) {
    unawaited(
      AnalyticsService.feature(
        'content_request_matched',
        label: 'Found it while requesting it',
        parameters: {'source': source},
      ),
    );
    if (context.mounted) result.open(context);
    return;
  }
  if (result is! ContentRequestDraft) return; // Cancelled.
  final draft = result;

  unawaited(
    AnalyticsService.feature(
      'content_requested',
      label: 'Zikr or book requested',
      parameters: {'request_type': draft.type.name, 'source': source},
    ),
  );

  final submitted = await ContentRequestService.submit(
    type: draft.type,
    title: draft.title,
    details: draft.details,
  );

  showToast(
    submitted ? L10n.current.requestThanks : L10n.current.requestFailed,
  );
}

/// What the form looks through, or null when it can't be loaded: the form
/// then works without suggestions, since asking matters more.
Future<SearchableContent?> _loadContent() async {
  try {
    return await loadSearchableContent();
  } catch (error) {
    debugPrint('Request form opened without suggestions: $error');
    return null;
  }
}

/// The request form [showContentRequestDialog] opens in a sheet: zikr or
/// book, its name, and anything else that helps find it. Pops the
/// [ContentRequestDraft] on Send, or the [ContentRequestMatch] chosen from
/// what [content] already has by that name.
class ContentRequestForm extends StatefulWidget {
  const ContentRequestForm({
    super.key,
    this.initialType = ContentRequestType.zikr,
    this.initialTitle = '',
    this.content,
  });

  final ContentRequestType initialType;
  final String initialTitle;

  /// What to look through for the name typed; null offers nothing.
  final SearchableContent? content;

  @override
  State<ContentRequestForm> createState() => _ContentRequestFormState();
}

class _ContentRequestFormState extends State<ContentRequestForm> {
  late ContentRequestType _type = widget.initialType;
  late final TextEditingController _title = TextEditingController(
    text: widget.initialTitle,
  );
  final TextEditingController _details = TextEditingController();
  late List<ContentRequestMatch> _matches = _findMatches();

  @override
  void initState() {
    super.initState();
    ZikrTranslations.instance.addListener(_updateMatches);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.content == null) return;
    // So "دعاء كميل" is recognised whatever the app's language.
    unawaited(
      ZikrTranslations.instance.loadSearchTitles(
        DefaultAssetBundle.of(context),
      ),
    );
  }

  List<ContentRequestMatch> _findMatches() {
    final content = widget.content;
    return content == null
        ? const []
        : requestMatches(content, _title.text, type: _type);
  }

  void _updateMatches() => setState(() => _matches = _findMatches());

  /// Waits for a pause in the typing: looking through everything on each
  /// letter would hold up the keyboard on a slow phone.
  static const Duration _matchDelay = Duration(milliseconds: 250);
  Timer? _matchTimer;

  void _onTitleChanged(String _) {
    setState(() {}); // Send needs a title.
    _matchTimer?.cancel();
    _matchTimer = Timer(_matchDelay, _updateMatches);
  }

  @override
  void dispose() {
    _matchTimer?.cancel();
    ZikrTranslations.instance.removeListener(_updateMatches);
    _title.dispose();
    _details.dispose();
    super.dispose();
  }

  bool get _canSubmit => _title.text.trim().isNotEmpty;

  void _submit() {
    if (!_canSubmit) return;
    Navigator.of(context).pop(
      ContentRequestDraft(
        type: _type,
        title: _title.text.trim(),
        details: _details.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = ShiaColors.of(context);
    final isBook = _type == ContentRequestType.book;
    final fieldStyle = ShiaText.body.copyWith(color: colors.text);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedSwitcher<ContentRequestType>(
          segments: [
            for (final type in ContentRequestType.values)
              if (type != ContentRequestType.center)
                Segment(
                  type,
                  type == ContentRequestType.book
                      ? l10n.requestTypeBook
                      : l10n.requestTypeZikr,
                ),
          ],
          selected: _type,
          onChanged: (type) => setState(() {
            _type = type;
            _matches = _findMatches();
          }),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _title,
          autofocus: widget.initialTitle.isEmpty,
          maxLength: 200,
          textInputAction: TextInputAction.next,
          style: fieldStyle,
          onChanged: _onTitleChanged,
          decoration: revampFieldDecoration(
            context,
            label: isBook ? l10n.requestBookTitle : l10n.requestZikrName,
          ),
        ),
        const SizedBox(height: 8),
        if (_matches.isNotEmpty) ...[
          Semantics(
            // Said once when suggestions first appear under the field.
            liveRegion: true,
            child: GroupLabel(l10n.requestMatchesTitle),
          ),
          const SizedBox(height: 8),
          CardList(
            children: [
              for (final (i, match) in _matches.indexed)
                _MatchRow(
                  match: match,
                  highlight: _title.text.trim(),
                  first: i == 0,
                  last: i == _matches.length - 1,
                  onTap: () => Navigator.of(context).pop(match),
                ),
            ],
          ),
          const SizedBox(height: 16),
        ],
        TextField(
          controller: _details,
          maxLength: 1000,
          maxLines: 3,
          style: fieldStyle,
          decoration: revampFieldDecoration(
            context,
            label: isBook ? l10n.requestBookDetails : l10n.requestZikrDetails,
          ),
        ),
        const SizedBox(height: 12),
        PageButton(
          label: l10n.commonSend,
          glyph: OutlineGlyph.mail,
          filled: true,
          onPressed: _canSubmit ? _submit : null,
        ),
      ],
    );
  }
}

/// One of the form's suggestions: its title, and what kind of thing it is.
class _MatchRow extends StatelessWidget {
  const _MatchRow({
    required this.match,
    required this.highlight,
    required this.first,
    required this.last,
    required this.onTap,
  });

  final ContentRequestMatch match;
  final String highlight;
  final bool first;
  final bool last;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = ShiaColors.of(context);
    final entry = match.entry;
    final String title;
    final String kind;
    if (entry == null) {
      title = match.destination!.nameIn(l10n);
      kind = l10n.searchSourceApp;
    } else if (match.isBook) {
      title = entry.title;
      kind = entry.author ?? l10n.searchSourceLibrary;
    } else {
      title = UniversalData(entry.uid, entry.title, 0).displayTitle;
      kind = surahForUid(entry.uid) != null
          ? l10n.searchSourceQuran
          : l10n.searchSourceZikr;
    }
    return CardListRow(
      first: first,
      last: last,
      title: highlightedText(splitTrailingArabic(title).text, highlight),
      subtitle: Text(kind),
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
