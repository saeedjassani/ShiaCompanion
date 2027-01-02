import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../constants.dart';
import '../../data/uid_title_data.dart';
import '../../l10n/l10n.dart';
import '../../models/quran_circle.dart';
import '../../services/analytics_service.dart';
import '../../services/playlist_audio_service.dart';
import '../../services/quran_circle_remote.dart';
import '../../services/quran_circle_service.dart';
import '../../theme/shia_colors.dart';
import '../../utils/deep_links.dart';
import '../../utils/quran_index.dart';
import '../../utils/quran_portion.dart';
import '../../utils/web_route_sync.dart';
import '../../widgets/app_toast.dart';
import '../../widgets/outline_icon.dart';
import '../../widgets/page_chrome.dart';
import '../zikr/zikr_page.dart';
import 'quran_circle_bar.dart';
import 'quran_circle_reading.dart';
import 'quran_circle_sheets.dart';
import 'quran_circles_page.dart';

/// One Quran circle: the reader, on the verse being recited, with the
/// circle's bar. What `/circle/<id>` opens.
///
/// The reader shows one surah or juz at a time; as the circle moves on to
/// another, this page swaps it for the next.
class QuranCirclePage extends StatefulWidget {
  const QuranCirclePage({
    super.key,
    required this.circleId,
    this.justStarted = false,
  });

  final String circleId;

  /// Opened straight from the form that started it: inviting people is what
  /// comes next.
  final bool justStarted;

  @override
  State<QuranCirclePage> createState() => _QuranCirclePageState();
}

/// The surah or juz on screen.
typedef _Shown = ({QuranCirclePlace place, QuranPortion? portion});

class _QuranCirclePageState extends State<QuranCirclePage>
    with WebRoutePathSync<QuranCirclePage> {
  late final QuranCircleSession _session;
  late final QuranCircleReading _reading;
  final _returnToVerse = _Signal();
  _Shown? _shown;

  /// The juz being put together, so that it is not asked for twice.
  QuranCirclePlace? _loading;
  bool _wasSettingVerse = false;
  late final AppLifecycleListener _lifecycle;
  bool _hasOpened = false;

  @override
  String get webRoutePath => buildCircleDeepLinkPath(widget.circleId);

  @override
  void initState() {
    super.initState();
    unawaited(trackScreen('Quran Circle Page'));
    final audio = PlaylistAudioService.instance;
    if (audio.isPlaying) unawaited(audio.togglePlay());
    _session = QuranCircleService.instance.open(widget.circleId)
      ..addListener(_handleSession);
    _lifecycle = AppLifecycleListener(onResume: _session.checkConnection);
    _reading = QuranCircleReading(
      session: _session,
      returnToVerse: _returnToVerse,
      buildBar: (context, {required onText}) => QuranCircleBar(
        session: _session,
        onText: onText,
        onPeople: _openPeople,
        onPlace: _handlePlaceTap,
        onStep: _step,
      ),
      topAction: QuranCirclePassButton(session: _session, onPressed: _openPass),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _session
      ..removeListener(_handleSession)
      ..dispose();
    _returnToVerse.dispose();
    super.dispose();
  }

  void _handleSession() {
    if (!mounted) return;
    if (!_hasOpened && _session.circle != null) {
      _hasOpened = true;
      unawaited(
        AnalyticsService.feature(
          'quran_circle_opened',
          label: 'Quran Circle opened',
          parameters: {'as': _session.isHost ? 'host' : 'guest'},
        ),
      );
      if (widget.justStarted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _openPeople();
        });
      }
    }
    final setsVerse = _session.setsVerse;
    if (setsVerse && !_wasSettingVerse && !widget.justStarted) {
      showToast(context.l10n.quranCircleYourTurnToast);
    }
    _wasSettingVerse = setsVerse;
    unawaited(_showPlace());
    setState(() {});
  }

  /// The juz the circle is at could not be put together.
  bool _placeFailed = false;

  /// Opens the surah or juz the circle is at, unless it is on screen.
  Future<void> _showPlace() async {
    final place = _session.place;
    if (place == null) return;
    if (_shown?.place.sharesPageWith(place) ?? false) {
      _loading = null;
      return;
    }
    if (_loading?.sharesPageWith(place) ?? false) return;
    _loading = place;
    QuranPortion? portion;
    if (place.byJuz) {
      try {
        portion = await loadJuzPortion(
          place.juz,
          DefaultAssetBundle.of(context),
        );
      } catch (error) {
        debugPrint('Quran circle: no juz ${place.juz} ($error)');
      }
    }
    // The circle may have gone on, or back, while the juz was put together.
    if (!mounted || _loading != place) return;
    _loading = null;
    if (place.byJuz && (portion == null || portion.isEmpty)) {
      setState(() => _placeFailed = true);
      return;
    }
    // It may have moved on within the juz, which is where to open it.
    final now = _session.place ?? place;
    setState(() {
      _placeFailed = false;
      _shown = (place: now, portion: portion);
    });
  }

  /// The next verse, or the one before, brought into view.
  void _step({required bool forward}) {
    forward ? _session.next() : _session.previous();
    _returnToVerse.fire();
  }

  /// A tap on the verse's name: for the reciter, somewhere else to go on
  /// from; for everyone else, the way back to it.
  Future<void> _handlePlaceTap() async {
    if (!_session.setsVerse) {
      _returnToVerse.fire();
      return;
    }
    await pickQuranCirclePlace(context, _session);
    _returnToVerse.fire();
  }

  void _openPeople() {
    unawaited(
      showQuranCirclePeople(
        context,
        session: _session,
        inviting: widget.justStarted,
        onGoTo: _handlePlaceTap,
        onPass: _openPass,
      ),
    );
  }

  void _openPass() =>
      unawaited(showPassQuranCircleTurn(context, session: _session));

  /// Back, for whoever is reciting: everyone's page stops with theirs, so it
  /// asks first.
  Future<void> _confirmLeave() async {
    final l10n = context.l10n;
    final navigator = Navigator.of(context);
    final isHost = _session.isHost;
    final leaves = await showRevampDialog<bool>(
      context,
      title: isHost ? l10n.quranCircleStopTitle : l10n.quranCircleLeaveTitle,
      body: isHost ? l10n.quranCircleStopBody : l10n.quranCircleLeaveBody,
      answers: [
        DialogAnswer(
          true,
          isHost ? l10n.quranCircleStop : l10n.quranCircleLeave,
          primary: true,
        ),
        DialogAnswer(false, l10n.commonCancel),
      ],
    );
    // The session tells the others as it closes with the page.
    if (leaves == true && mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final shown = _shown;
    if (_session.isGone || _session.isUnreachable) {
      return _buildWithoutCircle(context);
    }
    if (shown == null && _placeFailed) return _buildWithoutCircle(context);
    if (shown == null) {
      return Scaffold(
        backgroundColor: ShiaColors.of(context).readerGround,
        appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    return PopScope(
      canPop: !_session.setsVerse,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_confirmLeave());
      },
      child: _buildReader(shown),
    );
  }

  Widget _buildReader(_Shown shown) {
    final place = shown.place;
    final portion = shown.portion;
    final surah = surahInfoFor(place.surah)!;
    return KeyedSubtree(
      // Another surah or juz is another page, with nothing kept of the last.
      key: ValueKey(
        portion == null ? 'surah ${place.surah}' : 'juz ${place.juz}',
      ),
      child: ZikrPage(
        portion == null
            ? UidTitleData(
                surah.uid,
                items[surah.uid]?.toString() ?? surah.fullTitle,
              )
            : UidTitleData(quranJuzUid(place.juz), portion.title),
        source: ZikrOpenSource.quranCircle,
        portion: portion,
        initialVerse: place.verse,
        circle: _reading,
      ),
    );
  }

  Widget _buildWithoutCircle(BuildContext context) {
    final l10n = context.l10n;
    return LargeTitlePage(
      title: l10n.quranCircleTitle,
      slivers: [
        SliverPadding(
          padding: pageGutter(context).copyWith(top: 4, bottom: 32),
          sliver: SliverToBoxAdapter(
            child: _session.isGone
                ? EmptyStateCard(
                    glyph: OutlineGlyph.link,
                    title: l10n.quranCircleGoneTitle,
                    body: l10n.quranCircleGoneBody,
                    actionLabel: l10n.quranCircleTitle,
                    onAction: () =>
                        replacePageRoute(context, const QuranCirclesPage()),
                  )
                : EmptyStateCard(
                    glyph: OutlineGlyph.cloud,
                    title: l10n.commonNetworkError,
                    actionLabel: l10n.commonTryAgain,
                    onAction: _placeFailed && !_session.isUnreachable
                        ? () {
                            setState(() => _placeFailed = false);
                            unawaited(_showPlace());
                          }
                        : _session.retry,
                  ),
          ),
        ),
      ],
    );
  }
}

class _Signal extends ChangeNotifier {
  void fire() => notifyListeners();
}

/// Runs [change] on a circle, and says so if it fails.
Future<bool> changeQuranCircle(
  AppLocalizations l10n,
  Future<void> Function() change,
) async {
  try {
    await change();
    return true;
  } on QuranCircleException {
    showToast(l10n.commonNetworkError);
    return false;
  }
}
