import 'dart:async';

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/scheduler.dart';
import 'package:just_audio/just_audio.dart';

import '../constants.dart' show appNavigatorKey, items;
import '../data/uid_title_data.dart';
import '../l10n/l10n.dart';
import '../models/quran_listening.dart';
import '../models/zikr_audio_track.dart';
import '../pages/chapter_page.dart';
import '../pages/playlists_page.dart';
import '../pages/quran/quran_navigation.dart';
import '../pages/zikr/zikr_page.dart';
import '../services/analytics_service.dart';
import '../services/audio_playback_speed.dart';
import '../services/library_audio_service.dart';
import '../services/playlist_audio_service.dart';
import '../services/preferences_sync_service.dart';
import '../services/zikr_audio_index.dart';
import '../theme/shia_colors.dart';
import '../utils/quran_index.dart';
import 'choice_sheet.dart';
import 'glass_surface.dart';
import 'outline_icon.dart';
import 'page_chrome.dart';
import 'quran_reciter_sheet.dart';

/// "3:12", "1:02:45".
String formatPlaybackTime(Duration d) {
  final hours = d.inHours;
  final minutes = d.inMinutes.remainder(60);
  final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  return localizeDigits(
    hours > 0
        ? '$hours:${minutes.toString().padLeft(2, '0')}:$seconds'
        : '$minutes:$seconds',
  );
}

/// Marks a control that floats at the bottom of a page - the tab bar, a
/// find field, the reader's tools, a docked bar - so the [NowPlayingCapsule]
/// can sit just above it rather than on top of it.
///
/// Only the current route's controls count: the tab bar stays mounted under
/// a pushed page, but is not on screen.
class FloatingBottomSlot extends StatefulWidget {
  const FloatingBottomSlot({
    super.key,
    required this.child,
    this.extent,
    this.enabled = true,
  });

  final Widget child;

  /// How far the control reaches up from the bottom of the screen. Null
  /// measures [child], for a bar docked at the very bottom.
  final double? extent;

  /// False while the control is out of frame (the reader's tools hidden).
  final bool enabled;

  /// The highest extent of every control on the current page, 0 for none.
  static final ValueNotifier<double> reserved = ValueNotifier(0);

  static final Map<State<FloatingBottomSlot>, double> _extents = {};
  static bool _publishScheduled = false;

  // Never straight from build or dispose: the capsule listening to
  // [reserved] sits elsewhere in the tree, and may not be marked dirty then.
  static void _publish() {
    if (_publishScheduled) return;
    _publishScheduled = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _publishScheduled = false;
      reserved.value = _extents.values.fold(0.0, math.max);
    });
    SchedulerBinding.instance.ensureVisualUpdate();
  }

  @override
  State<FloatingBottomSlot> createState() => _FloatingBottomSlotState();
}

class _FloatingBottomSlotState extends State<FloatingBottomSlot> {
  void _report() {
    if (!mounted) return;
    final current = ModalRoute.isCurrentOf(context) ?? true;
    double? extent;
    if (current && widget.enabled) {
      extent = widget.extent;
      if (extent == null) {
        final box = context.findRenderObject() as RenderBox?;
        extent = box != null && box.hasSize ? box.size.height : null;
      }
    }
    final before = FloatingBottomSlot._extents[this];
    if (extent == null) {
      FloatingBottomSlot._extents.remove(this);
    } else {
      FloatingBottomSlot._extents[this] = extent;
    }
    if (before != extent) FloatingBottomSlot._publish();
  }

  @override
  Widget build(BuildContext context) {
    // Rebuilds this slot when its route stops or starts being on top.
    ModalRoute.isCurrentOf(context);
    SchedulerBinding.instance.addPostFrameCallback((_) => _report());
    return widget.child;
  }

  @override
  void dispose() {
    if (FloatingBottomSlot._extents.remove(this) != null) {
      FloatingBottomSlot._publish();
    }
    super.dispose();
  }
}

/// Tells the [NowPlayingCapsule] when a sheet, dialog or menu is open over
/// the page, so it gets out of the way rather than covering its buttons.
/// Registered in the app's `navigatorObservers`.
final NowPlayingRouteObserver nowPlayingRouteObserver =
    NowPlayingRouteObserver();

class NowPlayingRouteObserver extends NavigatorObserver {
  final List<Route<dynamic>> _routes = [];

  /// Whether the route on top is a sheet, dialog or menu.
  final ValueNotifier<bool> popupOnTop = ValueNotifier(false);

  void _changed() {
    final popup = _routes.isNotEmpty && _routes.last is PopupRoute;
    // A route can be pushed while the tree is building; the capsule above
    // the navigator can't be rebuilt then.
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback(
        (_) => popupOnTop.value = popup,
      );
    } else {
      popupOnTop.value = popup;
    }
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _routes.add(route);
    _changed();
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _routes.remove(route);
    _changed();
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _routes.remove(route);
    _changed();
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    final at = oldRoute == null ? -1 : _routes.indexOf(oldRoute);
    if (at >= 0) _routes.removeAt(at);
    if (newRoute != null) {
      _routes.insert(at >= 0 ? at : _routes.length, newRoute);
    }
    _changed();
  }
}

/// The playing playlist, floating as a glass capsule over every page until
/// it is stopped - the way the Azan's controls do (`AzanPlayingBanner`).
/// Mounted once above the navigator, in `MaterialApp.builder`.
///
/// It sits just above the page's own floating control ([FloatingBottomSlot])
/// and steps aside while the keyboard, a sheet or a dialog is up. A tap on
/// the title opens the rest of the controls: the seek bar, previous, repeat
/// and the way back to the playlist.
class NowPlayingCapsule extends StatefulWidget {
  const NowPlayingCapsule({super.key});

  /// The collapsed capsule's height.
  static const double height = 64;

  /// The gap between the capsule and the control below it.
  static const double gap = 10;

  /// What a page adds below its last row while the capsule is up, so the
  /// row can scroll clear of it.
  static const double contentClearance = height + gap;

  /// Set by a page that has the whole screen to itself (the zikr slideshow),
  /// so the capsule never covers what is being shown to a room. The audio
  /// carries on, and the capsule is back once the page is left.
  static final ValueNotifier<bool> hiddenByPage = ValueNotifier(false);

  /// What [top] depends on, for widgets that keep clear of the capsule.
  static Listenable get layout => Listenable.merge([
    hiddenByPage,
    PlaylistAudioService.instance.visible,
    LibraryAudioService.instance.visible,
    FloatingBottomSlot.reserved,
    nowPlayingRouteObserver.popupOnTop,
  ]);

  static bool _shown(BuildContext context) =>
      (PlaylistAudioService.instance.visible.value ||
          LibraryAudioService.instance.visible.value) &&
      !nowPlayingRouteObserver.popupOnTop.value &&
      !hiddenByPage.value &&
      MediaQuery.viewInsetsOf(context).bottom == 0;

  static double _bottom(BuildContext context) {
    final reserved = FloatingBottomSlot.reserved.value;
    return reserved > 0 ? reserved + gap : floatingBottomOffset(context);
  }

  /// How far the collapsed capsule reaches up from the bottom of the
  /// screen, or 0 while it is hidden: where a toast or the Azan's controls
  /// go to stay clear of it. Listen to [layout] to follow it.
  static double top(BuildContext context) =>
      _shown(context) ? _bottom(context) + height : 0;

  @override
  State<NowPlayingCapsule> createState() => _NowPlayingCapsuleState();
}

class _NowPlayingCapsuleState extends State<NowPlayingCapsule> {
  // An Overlay of its own: this sits above the navigator, so without one
  // there would be nowhere to show a tooltip or the seek bar's thumb.
  late final OverlayEntry _entry = OverlayEntry(builder: _buildEntry);
  bool _expanded = false;

  @override
  void initState() {
    super.initState();
    PlaylistAudioService.instance.visible.addListener(_collapseWhenGone);
    LibraryAudioService.instance.visible.addListener(_collapseWhenGone);
  }

  @override
  void dispose() {
    PlaylistAudioService.instance.visible.removeListener(_collapseWhenGone);
    LibraryAudioService.instance.visible.removeListener(_collapseWhenGone);
    super.dispose();
  }

  void _collapseWhenGone() {
    if (!PlaylistAudioService.instance.visible.value &&
        !LibraryAudioService.instance.visible.value &&
        _expanded) {
      _expanded = false;
      _entry.markNeedsBuild();
    }
  }

  void _toggleExpanded() {
    _expanded = !_expanded;
    _entry.markNeedsBuild();
  }

  Future<void> _openPlaylist() async {
    final audio = PlaylistAudioService.instance;
    final id = audio.playlist?.id;
    final navigator = appNavigatorKey.currentState;
    if (id == null || navigator == null) return;
    _expanded = false;
    _entry.markNeedsBuild();
    // A dua started on its own (a play link, Siri) has no playlist page.
    final zikrUid = audio.singleZikrUid;
    // Nor do verses started from the reader: they open where they are.
    final verse = audio.current?.verse;
    if (zikrUid != null && verse != null) {
      final context = navigator.context;
      if (context.mounted) {
        await openQuranVerse(context, verse, source: ZikrOpenSource.playlist);
      }
      return;
    }
    await navigator.push(
      MaterialPageRoute(
        builder: (_) => zikrUid == null
            ? PlaylistDetailPage(playlistId: id)
            : ZikrPage(
                UidTitleData(zikrUid, items[zikrUid]?.toString() ?? zikrUid),
                source: ZikrOpenSource.playlist,
              ),
      ),
    );
  }

  /// The book being read aloud, open at the paragraph being read.
  Future<void> _openBook() async {
    final audio = LibraryAudioService.instance;
    final at = audio.position.value;
    final navigator = appNavigatorKey.currentState;
    if (at == null || navigator == null) return;
    final chapters = audio.chapters;
    if (at.chapterIndex < 0 || at.chapterIndex >= chapters.length) return;
    _expanded = false;
    _entry.markNeedsBuild();
    final chapter = chapters[at.chapterIndex];
    await navigator.push(
      MaterialPageRoute(
        builder: (_) => ChapterPage(
          '${at.bookSlug}/${chapter.uid}',
          chapter.title,
          bookTitle: audio.bookTitle,
          bookSlug: at.bookSlug,
          chapters: chapters,
          chapterIndex: at.chapterIndex,
          initialBlockIndex: at.blockIndex,
        ),
      ),
    );
  }

  /// The surah's own recording, when a surah is being recited verse by
  /// verse from its page and it has one to switch to.
  static ZikrAudioTrack? _recordingToSwitchTo(PlaylistAudioService audio) {
    final surah = audio.recitedSurah;
    final uid = surah == null ? null : uidForSurah(surah);
    if (uid == null) return null;
    final tracks = ZikrAudioIndex.instance.tracksFor(uid);
    return tracks.isEmpty ? null : tracks.first;
  }

  /// Who recites the surah playing, chosen from the reciter's name: picking
  /// the surah's recording stops the verses and opens the recording in the
  /// surah's player, on its page.
  Future<void> _chooseReciter() async {
    final audio = PlaylistAudioService.instance;
    final surah = audio.recitedSurah;
    final recording = _recordingToSwitchTo(audio);
    final navigator = appNavigatorKey.currentState;
    if (surah == null || recording == null || navigator == null) return;
    final picked = await showQuranReciterSheet(
      navigator.context,
      recording: recording,
      current: QuranListenReciter.verses,
    );
    if (picked == null) return;
    unawaited(PreferencesSyncService.instance.setQuranReciter(picked));
    if (picked != QuranListenReciter.recording || audio.recitedSurah != surah) {
      return;
    }
    await audio.stop();
    // The surah's page takes the request up at once when it is the one
    // showing; otherwise it is opened, and takes it up as it opens.
    quranRecordingRequest.value = surah;
    if (quranRecordingRequest.value != surah) return;
    final context = navigator.context;
    if (context.mounted) {
      await openQuranVerse(
        context,
        VerseKey(surah, 1),
        source: ZikrOpenSource.playlist,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(child: Overlay(initialEntries: [_entry]));
  }

  Widget _buildEntry(BuildContext context) {
    final audio = PlaylistAudioService.instance;
    final book = LibraryAudioService.instance;
    return ListenableBuilder(
      listenable: Listenable.merge([audio, book, NowPlayingCapsule.layout]),
      builder: (context, _) {
        final player = audio.player;
        final current = audio.current;
        final bookPlayer = book.player;
        final reading = book.visible.value && bookPlayer != null;
        final shown =
            NowPlayingCapsule._shown(context) &&
            (reading || (player != null && current != null));
        final reduceMotion = MediaQuery.disableAnimationsOf(context);
        final duration = reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 240);

        return Stack(
          children: [
            AnimatedPositioned(
              duration: duration,
              curve: Curves.easeOutCubic,
              left: 0,
              right: 0,
              bottom: NowPlayingCapsule._bottom(context),
              child: Padding(
                padding: pageGutter(context),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: floatingControlWidth,
                    ),
                    child: AnimatedSwitcher(
                      duration: duration,
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween(
                            begin: const Offset(0, 0.4),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      ),
                      child: shown && reading
                          ? _BookCapsuleBody(
                              key: const ValueKey('now-reading'),
                              audio: book,
                              player: bookPlayer,
                              expanded: _expanded,
                              onToggleExpanded: _toggleExpanded,
                              onOpenBook: _openBook,
                            )
                          : shown
                          ? _CapsuleBody(
                              key: const ValueKey('now-playing'),
                              audio: audio,
                              player: player!,
                              current: current!,
                              expanded: _expanded,
                              onToggleExpanded: _toggleExpanded,
                              onOpenPlaylist: _openPlaylist,
                              onChooseReciter:
                                  _recordingToSwitchTo(audio) == null
                                  ? null
                                  : () => unawaited(_chooseReciter()),
                            )
                          : const SizedBox(
                              key: ValueKey('hidden'),
                              width: double.infinity,
                            ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _CapsuleBody extends StatelessWidget {
  const _CapsuleBody({
    super.key,
    required this.audio,
    required this.player,
    required this.current,
    required this.expanded,
    required this.onToggleExpanded,
    required this.onOpenPlaylist,
    this.onChooseReciter,
  });

  final PlaylistAudioService audio;
  final AudioPlayer player;
  final PlaylistQueueEntry current;
  final bool expanded;
  final VoidCallback onToggleExpanded;
  final VoidCallback onOpenPlaylist;

  /// Opens the choice of who recites, from the reciter's name - a surah
  /// recited verse by verse from its page. Null otherwise.
  final VoidCallback? onChooseReciter;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    final l10n = context.l10n;
    final caption = ShiaText.caption.copyWith(color: colors.textMuted);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    final summary = Semantics(
      button: true,
      expanded: expanded,
      onTapHint: expanded
          ? l10n.playlistHideControls
          : l10n.playlistShowControls,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onToggleExpanded,
        onVerticalDragEnd: (details) {
          final velocity = details.primaryVelocity ?? 0;
          if (velocity < -200 && !expanded) onToggleExpanded();
          if (velocity > 200 && expanded) onToggleExpanded();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                current.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: ShiaText.secondary.copyWith(
                  color: colors.text,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (onChooseReciter case final choose?)
                _ReciterName(
                  name: current.track.artist,
                  style: caption,
                  onTap: choose,
                )
              else
                Text(
                  // A verse names its surah already; under it goes who
                  // recites, or the playlist it is part of.
                  current.verse != null
                      ? audio.singleZikrUid != null
                            ? current.track.artist
                            : audio.playlist?.displayName ?? ''
                      : l10n.playlistNowPlayingPosition(
                          audio.playlist?.displayName ?? '',
                          audio.zikrPosition ?? 1,
                          audio.zikrCount,
                        ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: caption,
                ),
            ],
          ),
        ),
      ),
    );

    final row = SizedBox(
      height: NowPlayingCapsule.height,
      child: Row(
        children: [
          const SizedBox(width: 8),
          _RingPlayButton(audio: audio, player: player),
          const SizedBox(width: 10),
          Expanded(child: summary),
          IconButton(
            icon: Icon(Icons.skip_next_rounded, color: colors.accent),
            tooltip: l10n.commonNext,
            onPressed: player.hasNext ? audio.next : null,
          ),
          IconButton(
            icon: OutlineIcon(
              OutlineGlyph.close,
              size: 20,
              color: colors.textMuted,
              strokeWidth: 2,
            ),
            tooltip: l10n.commonStop,
            onPressed: audio.stop,
          ),
          const SizedBox(width: 4),
        ],
      ),
    );

    final more = Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 8, 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _SeekBar(audio: audio, player: player),
          Row(
            children: [
              if (audio.canRepeat)
                IconButton(
                  icon: OutlineIcon(
                    OutlineGlyph.repeat,
                    size: 22,
                    color: audio.isRepeating ? colors.accent : colors.chevron,
                  ),
                  tooltip: audio.isRepeating
                      ? l10n.playlistRepeatOn
                      : l10n.playlistRepeat,
                  isSelected: audio.isRepeating,
                  onPressed: audio.toggleRepeat,
                ),
              IconButton(
                icon: Icon(Icons.skip_previous_rounded, color: colors.accent),
                tooltip: l10n.commonPrevious,
                onPressed: audio.previous,
              ),
              const _SpeedButton(),
              const Spacer(),
              TextButton.icon(
                onPressed: onOpenPlaylist,
                icon: OutlineIcon(
                  OutlineGlyph.playlist,
                  size: 18,
                  color: colors.accent,
                ),
                label: Text(
                  audio.singleZikrUid == null
                      ? l10n.playlistOpenPlaylist
                      : l10n.playlistOpenText,
                  style: ShiaText.caption.copyWith(
                    color: colors.accent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Material(
        type: MaterialType.transparency,
        child: GlassSurface(
          borderRadius: BorderRadius.circular(NowPlayingCapsule.height / 2),
          // A fixed-height row can only take so much: past 1.5x, the title
          // and its caption would no longer fit.
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.5,
            child: AnimatedSize(
              duration: reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              alignment: Alignment.bottomCenter,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [row, if (expanded) more],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Who recites, under the surah's name, opening the choice of reciter - as
/// the recording's name does in the zikr player.
class _ReciterName extends StatelessWidget {
  const _ReciterName({
    required this.name,
    required this.style,
    required this.onTap,
  });

  final String name;
  final TextStyle style;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    return Semantics(
      button: true,
      label: '${context.l10n.quranChooseReciter}: $name',
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: style.copyWith(
                  color: colors.accent,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 2),
            OutlineIcon(
              OutlineGlyph.chevronDown,
              size: 12,
              color: colors.accent,
              strokeWidth: 2.2,
            ),
          ],
        ),
      ),
    );
  }
}

/// Play / pause, ringed by how far the recording has got.
class _RingPlayButton extends StatelessWidget {
  const _RingPlayButton({required this.audio, required this.player});

  final PlaylistAudioService audio;
  final AudioPlayer player;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    final l10n = context.l10n;
    return StreamBuilder<PlayerState>(
      stream: player.playerStateStream,
      initialData: player.playerState,
      builder: (context, snapshot) {
        final state = snapshot.data;
        final loading =
            state?.processingState == ProcessingState.loading ||
            state?.processingState == ProcessingState.buffering;
        final playing = state?.playing ?? false;
        return Tooltip(
          message: playing ? l10n.commonPause : l10n.commonPlay,
          excludeFromSemantics: true,
          child: Semantics(
            button: true,
            label: playing ? l10n.commonPause : l10n.commonPlay,
            excludeSemantics: true,
            onTap: audio.togglePlay,
            child: SizedBox.square(
              dimension: 48,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(
                    child: StreamBuilder<Duration>(
                      stream: player.positionStream,
                      builder: (context, snapshot) {
                        final total = player.duration?.inMilliseconds ?? 0;
                        final position = snapshot.data?.inMilliseconds ?? 0;
                        return CircularProgressIndicator(
                          value: loading
                              ? null
                              : total <= 0
                              ? 0
                              : (position / total).clamp(0.0, 1.0),
                          strokeWidth: 2.5,
                          color: colors.accent,
                          backgroundColor: colors.accent.withValues(
                            alpha: 0.16,
                          ),
                        );
                      },
                    ),
                  ),
                  Material(
                    color: colors.accent,
                    shape: const CircleBorder(),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: audio.togglePlay,
                      child: SizedBox.square(
                        dimension: 38,
                        child: Center(
                          child: OutlineIcon(
                            playing ? OutlineGlyph.pause : OutlineGlyph.play,
                            size: 18,
                            color: colors.onAccent,
                            strokeWidth: 2.2,
                            filled: !playing,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The expanded capsule's seek bar, between the elapsed and total time.
class _SeekBar extends StatefulWidget {
  const _SeekBar({required this.audio, required this.player});

  final PlaylistAudioService audio;
  final AudioPlayer player;

  @override
  State<_SeekBar> createState() => _SeekBarState();
}

class _SeekBarState extends State<_SeekBar> {
  /// Where the thumb is being dragged, so it doesn't jump back to the
  /// playing position until the seek lands.
  double? _dragValue;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    final caption = ShiaText.caption.copyWith(color: colors.textMuted);
    final player = widget.player;
    return StreamBuilder<Duration>(
      stream: player.positionStream,
      builder: (context, snapshot) {
        final duration = player.duration ?? Duration.zero;
        final position = snapshot.data ?? Duration.zero;
        final total = duration.inMilliseconds.toDouble();
        final value =
            _dragValue ??
            (total <= 0
                ? 0.0
                : position.inMilliseconds.clamp(0, total.toInt()).toDouble());
        return Row(
          children: [
            Text(
              formatPlaybackTime(Duration(milliseconds: value.round())),
              style: caption,
            ),
            Expanded(
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 3,
                  thumbShape: const RoundSliderThumbShape(
                    enabledThumbRadius: 6,
                  ),
                  overlayShape: const RoundSliderOverlayShape(
                    overlayRadius: 14,
                  ),
                  activeTrackColor: colors.accent,
                  inactiveTrackColor: colors.accent.withValues(alpha: 0.16),
                  thumbColor: colors.accent,
                ),
                child: Slider(
                  max: total <= 0 ? 1 : total,
                  value: total <= 0 ? 0 : value.clamp(0, total),
                  // The time, not a bare percentage, for a screen reader.
                  semanticFormatterCallback: (value) =>
                      formatPlaybackTime(Duration(milliseconds: value.round())),
                  onChanged: total <= 0
                      ? null
                      : (value) => setState(() => _dragValue = value),
                  onChangeEnd: total <= 0
                      ? null
                      : (value) async {
                          await widget.audio.seek(
                            Duration(milliseconds: value.round()),
                          );
                          if (mounted) setState(() => _dragValue = null);
                        },
                ),
              ),
            ),
            Text(formatPlaybackTime(duration), style: caption),
            const SizedBox(width: 8),
          ],
        );
      },
    );
  }
}

/// The playing speed ("1×"), which opens the speed picker. Shared with the
/// zikr page's player ([AudioPlaybackSpeed]).
class _SpeedButton extends StatelessWidget {
  const _SpeedButton();

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    final l10n = context.l10n;
    return ValueListenableBuilder<double>(
      valueListenable: AudioPlaybackSpeed.current,
      builder: (context, speed, _) {
        final text = AudioPlaybackSpeed.label(speed, l10n);
        final changed = speed != AudioPlaybackSpeed.normal;
        return Tooltip(
          message: l10n.audioPlaybackSpeed,
          excludeFromSemantics: true,
          child: Semantics(
            button: true,
            label: '${l10n.audioPlaybackSpeed}: $text',
            excludeSemantics: true,
            onTap: () => AudioPlaybackSpeed.pick(context),
            child: TextButton(
              onPressed: () => AudioPlaybackSpeed.pick(context),
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 48),
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              child: Text(
                text,
                style: ShiaText.caption.copyWith(
                  color: changed ? colors.accent : colors.textMuted,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The capsule while a library book is read aloud: the chapter and book,
/// play and pause ringed by how far through the chapter the voice is, and
/// the next paragraph. Expanded: the paragraph before, speed, the sleep
/// timer and the way back to the page.
class _BookCapsuleBody extends StatelessWidget {
  const _BookCapsuleBody({
    super.key,
    required this.audio,
    required this.player,
    required this.expanded,
    required this.onToggleExpanded,
    required this.onOpenBook,
  });

  final LibraryAudioService audio;
  final AudioPlayer player;
  final bool expanded;
  final VoidCallback onToggleExpanded;
  final VoidCallback onOpenBook;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    final l10n = context.l10n;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    final summary = Semantics(
      button: true,
      expanded: expanded,
      onTapHint: expanded
          ? l10n.playlistHideControls
          : l10n.playlistShowControls,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onToggleExpanded,
        onVerticalDragEnd: (details) {
          final velocity = details.primaryVelocity ?? 0;
          if (velocity < -200 && !expanded) onToggleExpanded();
          if (velocity > 200 && expanded) onToggleExpanded();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                audio.chapterTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: ShiaText.secondary.copyWith(
                  color: colors.text,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                audio.bookTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: ShiaText.caption.copyWith(color: colors.textMuted),
              ),
            ],
          ),
        ),
      ),
    );

    final row = SizedBox(
      height: NowPlayingCapsule.height,
      child: Row(
        children: [
          const SizedBox(width: 8),
          _BookPlayButton(audio: audio, player: player),
          const SizedBox(width: 10),
          Expanded(child: summary),
          IconButton(
            icon: Icon(Icons.skip_next_rounded, color: colors.accent),
            tooltip: l10n.libraryListenNextParagraph,
            onPressed: player.hasNext ? audio.next : null,
          ),
          IconButton(
            icon: OutlineIcon(
              OutlineGlyph.close,
              size: 20,
              color: colors.textMuted,
              strokeWidth: 2,
            ),
            tooltip: l10n.commonStop,
            onPressed: audio.stop,
          ),
          const SizedBox(width: 4),
        ],
      ),
    );

    final more = Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 6),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.skip_previous_rounded, color: colors.accent),
            tooltip: l10n.libraryListenPreviousParagraph,
            onPressed: audio.previous,
          ),
          const _SpeedButton(),
          _SleepTimerButton(audio: audio),
          const Spacer(),
          TextButton.icon(
            onPressed: onOpenBook,
            icon: OutlineIcon(
              OutlineGlyph.lines,
              size: 18,
              color: colors.accent,
            ),
            label: Text(
              l10n.libraryListenOpenBook,
              style: ShiaText.caption.copyWith(
                color: colors.accent,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );

    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Material(
        type: MaterialType.transparency,
        child: GlassSurface(
          borderRadius: BorderRadius.circular(NowPlayingCapsule.height / 2),
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.5,
            child: AnimatedSize(
              duration: reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              alignment: Alignment.bottomCenter,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [row, if (expanded) more],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Play / pause, ringed by how far through the chapter the voice is.
class _BookPlayButton extends StatelessWidget {
  const _BookPlayButton({required this.audio, required this.player});

  final LibraryAudioService audio;
  final AudioPlayer player;

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    final l10n = context.l10n;
    return StreamBuilder<PlayerState>(
      stream: player.playerStateStream,
      initialData: player.playerState,
      builder: (context, snapshot) {
        final state = snapshot.data;
        final loading =
            state?.processingState == ProcessingState.loading ||
            state?.processingState == ProcessingState.buffering;
        final playing = state?.playing ?? false;
        return Tooltip(
          message: playing ? l10n.commonPause : l10n.commonPlay,
          excludeFromSemantics: true,
          child: Semantics(
            button: true,
            label: playing ? l10n.commonPause : l10n.commonPlay,
            excludeSemantics: true,
            onTap: audio.togglePlay,
            child: SizedBox.square(
              dimension: 48,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(
                    child: StreamBuilder<Duration>(
                      stream: player.positionStream,
                      builder: (context, snapshot) {
                        final chapter = audio.chapterProgress;
                        final total = player.duration?.inMilliseconds ?? 0;
                        final position = snapshot.data?.inMilliseconds ?? 0;
                        final within = total <= 0
                            ? 0.0
                            : (position / total).clamp(0.0, 1.0);
                        return CircularProgressIndicator(
                          value: loading
                              ? null
                              : chapter == null
                              ? 0
                              : (chapter.start + chapter.span * within).clamp(
                                  0.0,
                                  1.0,
                                ),
                          strokeWidth: 2.5,
                          color: colors.accent,
                          backgroundColor: colors.accent.withValues(
                            alpha: 0.16,
                          ),
                        );
                      },
                    ),
                  ),
                  Material(
                    color: colors.accent,
                    shape: const CircleBorder(),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: audio.togglePlay,
                      child: SizedBox.square(
                        dimension: 38,
                        child: Center(
                          child: OutlineIcon(
                            playing ? OutlineGlyph.pause : OutlineGlyph.play,
                            size: 18,
                            color: colors.onAccent,
                            strokeWidth: 2.2,
                            filled: !playing,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The sleep timer: a moon, with the minutes left while one is running.
class _SleepTimerButton extends StatelessWidget {
  const _SleepTimerButton({required this.audio});

  final LibraryAudioService audio;

  static const int _endOfChapter = -1;

  Future<void> _pick(BuildContext context) async {
    final l10n = context.l10n;
    final timer = audio.sleepTimer.value;
    final current = timer == null
        ? 0
        : timer.endOfChapter
        ? _endOfChapter
        : timer.duration!.inMinutes;
    // The capsule sits above the app's navigator; the sheet opens in it.
    final sheetContext = appNavigatorKey.currentContext ?? context;
    final picked = await showChoiceSheet<int>(
      sheetContext,
      title: l10n.librarySleepTimer,
      current: current,
      choices: [
        for (final minutes in LibrarySleepTimer.minuteChoices)
          Choice(
            minutes,
            minutes == 0
                ? l10n.librarySleepTimerOff
                : l10n.durationMinutes(minutes),
          ),
        Choice(_endOfChapter, l10n.librarySleepTimerEndOfChapter),
      ],
    );
    if (picked == null) return;
    audio.setSleepTimer(
      minutes: picked == _endOfChapter ? 0 : picked,
      endOfChapter: picked == _endOfChapter,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = ShiaColors.of(context);
    final l10n = context.l10n;
    return ValueListenableBuilder<LibrarySleepTimer?>(
      valueListenable: audio.sleepTimer,
      builder: (context, timer, _) {
        // Ticks while a timer runs, so the minutes left stay true.
        return StreamBuilder<void>(
          stream: timer?.endsAt == null
              ? null
              : Stream<void>.periodic(const Duration(seconds: 15)),
          builder: (context, _) {
            final endsAt = timer?.endsAt;
            final left = endsAt == null
                ? null
                : (endsAt.difference(DateTime.now()).inSeconds / 60).ceil();
            final label = timer == null
                ? l10n.librarySleepTimer
                : timer.endOfChapter
                ? l10n.librarySleepTimerEndOfChapter
                : l10n.durationMinutes(math.max(1, left ?? 1));
            final icon = OutlineIcon(
              OutlineGlyph.moon,
              size: 20,
              color: timer == null ? colors.chevron : colors.accent,
              strokeWidth: 2,
            );
            return Tooltip(
              message: l10n.librarySleepTimer,
              excludeFromSemantics: true,
              child: Semantics(
                button: true,
                label: timer == null
                    ? l10n.librarySleepTimer
                    : '${l10n.librarySleepTimer}: $label',
                excludeSemantics: true,
                onTap: () => unawaited(_pick(context)),
                child: timer == null
                    ? IconButton(
                        icon: icon,
                        onPressed: () => unawaited(_pick(context)),
                      )
                    : TextButton.icon(
                        onPressed: () => unawaited(_pick(context)),
                        icon: icon,
                        style: TextButton.styleFrom(
                          minimumSize: const Size(48, 48),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                        label: Text(
                          label,
                          style: ShiaText.caption.copyWith(
                            color: colors.accent,
                            fontWeight: FontWeight.w700,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
              ),
            );
          },
        );
      },
    );
  }
}
