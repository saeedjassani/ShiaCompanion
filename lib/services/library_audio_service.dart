import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:path_provider/path_provider.dart';

import '../constants.dart' show englishFontSize;
import '../data/uid_title_data.dart';
import '../l10n/l10n.dart';
import '../utils/library_speech.dart';
import '../utils/markdown_block.dart';
import '../utils/markdown_block_parser.dart';
import '../widgets/app_toast.dart';
import 'analytics_service.dart';
import 'audio_playback_speed.dart';
import 'exclusive_audio.dart';
import 'library_progress_store.dart';
import 'library_service.dart';
import 'live_speaker.dart';

/// Writes one stretch of text to an audio file with the device's own voice.
/// An interface so tests can stand in for the platform's speech engine.
abstract class SpeechSynthesizer {
  /// Gets the engine ready and reports which languages it can read.
  Future<Set<SpeechLanguage>> prepare();

  /// Writes [text], read in [language], to [path]. False if it could not.
  Future<bool> synthesize(String text, SpeechLanguage language, String path);

  /// The file type the engine writes that the player can play: AVPlayer
  /// will not open the WAV files iOS writes, but plays the same audio as
  /// CAF (checked on the iOS Simulator, 2026-12-18).
  String get fileExtension;
}

/// The platform voice, through flutter_tts.
class DeviceSpeechSynthesizer implements SpeechSynthesizer {
  final FlutterTts _tts = FlutterTts();
  final Map<SpeechLanguage, Map<String, String>?> _voices = {};
  SpeechLanguage? _current;

  static const Map<SpeechLanguage, String> _codes = {
    SpeechLanguage.english: 'en-US',
    SpeechLanguage.arabic: 'ar',
    SpeechLanguage.persian: 'fa',
  };

  @override
  String get fileExtension => Platform.isIOS ? 'caf' : 'wav';

  @override
  Future<Set<SpeechLanguage>> prepare() async {
    await _tts.awaitSynthCompletion(true);
    if (Platform.isIOS) {
      // Otherwise the plugin deactivates the shared audio session after each
      // paragraph it writes - pausing the one being played.
      await _tts.autoStopSharedSession(false);
    }
    final voices = await _tts.getVoices;
    final list = voices is List ? voices.whereType<Map>().toList() : <Map>[];
    final available = <SpeechLanguage>{};
    for (final language in SpeechLanguage.values) {
      final code = _codes[language]!.split('-').first;
      final matching = list.where(
        (v) => '${v['locale']}'.toLowerCase().startsWith(code),
      );
      if (matching.isNotEmpty) {
        available.add(language);
        _voices[language] = _bestVoice(matching.toList());
      } else if (!Platform.isIOS &&
          await _tts.isLanguageAvailable(_codes[language]!) == true) {
        available.add(language);
      }
    }
    return available;
  }

  /// On iOS, the best installed voice: a Premium or Enhanced one if the
  /// reader has downloaded it, never one of the novelty voices ("Bubbles",
  /// "Bad News") listed beside the real ones. Elsewhere the engine's own
  /// default for the language is already its best.
  static Map<String, String>? _bestVoice(List<Map> voices) {
    if (!Platform.isIOS) return null;
    int rank(Map v) {
      final id = '${v['identifier']}';
      if (id.contains('speech.synthesis.voice') || id.contains('eloquence')) {
        return -1;
      }
      final quality = '${v['quality']}';
      final locale = '${v['locale']}';
      return (quality == 'premium'
              ? 30
              : quality == 'enhanced'
              ? 20
              : 10) +
          (locale == 'en-US' || locale == 'ar-SA' ? 2 : 0) +
          (locale == 'en-GB' ? 1 : 0);
    }

    final usable = voices.where((v) => rank(v) >= 0).toList()
      ..sort((a, b) => rank(b) - rank(a));
    if (usable.isEmpty) return null;
    final best = usable.first;
    return {'name': '${best['name']}', 'locale': '${best['locale']}'};
  }

  @override
  Future<bool> synthesize(
    String text,
    SpeechLanguage language,
    String path,
  ) async {
    try {
      if (_current != language) {
        final voice = _voices[language];
        if (voice != null) {
          await _tts.setVoice(voice);
        } else {
          await _tts.setLanguage(_codes[language]!);
        }
        _current = language;
      }
      final result = await _tts
          .synthesizeToFile(text, path, true)
          .timeout(const Duration(seconds: 30));
      return result == 1 && File(path).existsSync();
    } catch (error) {
      debugPrint('Library speech not written: $error');
      return false;
    }
  }
}

/// How long until reading aloud pauses by itself.
@immutable
class LibrarySleepTimer {
  const LibrarySleepTimer.after(Duration this.duration, this.endsAt)
    : endOfChapter = false;
  const LibrarySleepTimer.endOfChapter()
    : duration = null,
      endsAt = null,
      endOfChapter = true;

  final Duration? duration;
  final DateTime? endsAt;
  final bool endOfChapter;

  /// What the sleep-timer sheet offers, in minutes; 0 is off.
  static const List<int> minuteChoices = [0, 15, 30, 45, 60];
}

/// One paragraph (or part of one) queued in the player.
class _Queued {
  _Queued({
    required this.id,
    required this.path,
    required this.chapterIndex,
    required this.chapterTitle,
    required this.segmentIndex,
    required this.segmentCount,
    required this.blockIndex,
    required this.blockCount,
  });

  final String id;
  final String path;
  final int chapterIndex;
  final String chapterTitle;
  final int segmentIndex;
  final int segmentCount;
  final int blockIndex;
  final int blockCount;
}

/// Reads a library book aloud, as an audiobook.
///
/// On a phone, the device's own voice writes each paragraph to a short audio
/// file a few paragraphs ahead of the one playing, and the files play in the
/// app's one background player - so the lock screen, the notification,
/// headphone buttons, the shared speed ([AudioPlaybackSpeed]) and the
/// now-playing capsule all work as they do for recitations, and a recitation
/// starting stops the book ([ExclusiveAudio]).
///
/// A browser's voice can only speak, not write a file, so on the web each
/// sentence is said live ([LiveSpeaker]) and the next follows when it ends:
/// no lock screen, but the same capsule, speed, sleep timer and highlight.
///
/// Either way it reads on into the next chapter, and saves the reader's
/// place in [LibraryProgressStore] as it goes, so reading and listening keep
/// one position.
class LibraryAudioService extends ChangeNotifier {
  LibraryAudioService._();

  static final LibraryAudioService instance = LibraryAudioService._();

  /// Android and iOS, whose voices write to a file, and browsers with a
  /// voice of their own.
  static bool get isSupported =>
      supportedForTesting ??
      (kIsWeb ? _browserCanSpeak : (Platform.isAndroid || Platform.isIOS));

  static final bool _browserCanSpeak = kIsWeb && LiveSpeaker.platform() != null;

  /// Stands in for the platform check in widget tests.
  @visibleForTesting
  static bool? supportedForTesting;

  /// Swapped for a fake in tests.
  @visibleForTesting
  static SpeechSynthesizer Function() synthesizerFactory =
      DeviceSpeechSynthesizer.new;

  /// Whether books are said live rather than written to files: on the web.
  /// Tests set it to drive the live path.
  @visibleForTesting
  static bool? liveForTesting;

  /// Swapped for a fake in tests.
  @visibleForTesting
  static LiveSpeaker? Function() liveSpeakerFactory = LiveSpeaker.platform;

  static bool get _usesLiveSpeech => liveForTesting ?? kIsWeb;

  /// How long a stretch the browser's voice is given at once: about a
  /// sentence, short enough for Chrome's online voices (which stop after
  /// some fifteen seconds of one utterance) and for a pause, which starts
  /// the sentence again where the voice reports no words, to lose little.
  static const int _liveMaxChars = 200;

  /// Paragraphs written ahead of the one playing. The voice writes about
  /// thirty times faster than it speaks, so a few is plenty, and a short
  /// lead keeps the files on disk few.
  static const int _ahead = 4;

  /// Played paragraphs kept, so going back a few still works; older ones
  /// are taken out of the player and their files deleted.
  static const int _behind = 4;

  SpeechSynthesizer? _synth;
  LiveSpeaker? _speaker;
  Future<Set<SpeechLanguage>>? _languages;
  Set<SpeechLanguage> _readable = const {};

  AudioPlayer? _player;
  VoidCallback? _stopFollowingSpeed;
  final List<StreamSubscription<dynamic>> _subscriptions = [];
  Directory? _dir;

  /// Bumped by every start and stop, so work for an earlier session that is
  /// still in flight knows to drop what it made.
  int _session = 0;
  int _nextId = 0;
  final Map<String, _Queued> _queued = {};

  String? _bookSlug;
  String? _bookTitle;
  List<UidTitleData> _chapters = const [];

  // What is being written next: a chapter's segments and the next one due.
  int _planChapter = -1;
  List<SpeechSegment> _planSegments = const [];
  int _planBlockCount = 0;
  int _planNext = 0;
  bool _planEnded = false;
  bool _writing = false;

  /// The player ran out of paragraphs before the next was written.
  bool _starved = false;

  _Queued? _current;
  Timer? _sleepTimer;

  // Said live (on the web): the segment of the plan being said, where in it
  // to go on from, and whether it is being said or paused.
  bool _liveActive = false;
  bool _livePlaying = false;
  int _liveIndex = 0;
  int _liveOffset = 0;
  int _liveFailures = 0;

  /// Bumped whenever what is being said live changes, so the end of speech
  /// already cut short is not taken for the end of what replaced it.
  int _utterance = 0;

  /// Whether a book is loaded - playing or paused - and so whether the
  /// capsule is up for it.
  final ValueNotifier<bool> visible = ValueNotifier(false);

  /// The paragraph being read, for the reader to mark and keep in view.
  final ValueNotifier<LibraryListeningPosition?> position = ValueNotifier(null);

  final ValueNotifier<LibrarySleepTimer?> sleepTimer = ValueNotifier(null);

  /// How far through the paragraph being read the voice is, 0 to 1, for
  /// the capsule's ring.
  final ValueNotifier<double> paragraphProgress = ValueNotifier(0);

  /// Whether a book is loaded, playing or paused.
  bool get isActive => _player != null || _liveActive;
  String? get bookSlug => _bookSlug;
  String get bookTitle => _bookTitle ?? '';
  List<UidTitleData> get chapters => _chapters;
  String get chapterTitle => _current?.chapterTitle ?? '';

  /// How far through its chapter the paragraph playing begins, and the
  /// share of the chapter it takes up, for the capsule's ring.
  ({double start, double span})? get chapterProgress {
    final current = _current;
    if (current == null || current.segmentCount == 0) return null;
    return (
      start: current.segmentIndex / current.segmentCount,
      span: 1 / current.segmentCount,
    );
  }

  bool get isPlaying => _liveActive ? _livePlaying : _player?.playing ?? false;

  /// Waiting for the next paragraph to be ready.
  bool get isLoading {
    if (_liveActive) return false;
    final state = _player?.processingState;
    return state == ProcessingState.loading ||
        state == ProcessingState.buffering;
  }

  bool get hasNext {
    if (_liveActive) {
      return _liveIndex < _planSegments.length - 1 ||
          _planChapter < _chapters.length - 1;
    }
    return _player?.hasNext ?? false;
  }

  @override
  void notifyListeners() {
    visible.value = isActive && _bookSlug != null;
    final current = _current;
    final slug = _bookSlug;
    position.value = current == null || slug == null
        ? null
        : LibraryListeningPosition(
            bookSlug: slug,
            chapterIndex: current.chapterIndex,
            blockIndex: current.blockIndex,
          );
    super.notifyListeners();
  }

  /// Starts the device's voice, so the first paragraph isn't held up by it
  /// loading: on iOS that first load takes seconds.
  void warmUp() {
    if (!isSupported) return;
    final Future<Set<SpeechLanguage>> Function() prepare;
    if (_usesLiveSpeech) {
      final speaker = _speaker ??= liveSpeakerFactory();
      if (speaker == null) return;
      prepare = speaker.prepare;
    } else {
      prepare = (_synth ??= synthesizerFactory()).prepare;
    }
    _languages ??= prepare()
        .then((languages) {
          _readable = languages;
          // No voices yet (a browser can be slow to list them): asked
          // again at the next tap rather than given up on for good.
          if (languages.isEmpty) _languages = null;
          return languages;
        })
        .catchError((Object error) {
          debugPrint('Library speech engine not ready: $error');
          _languages = null; // Try again next time.
          return <SpeechLanguage>{};
        });
  }

  /// Reads [chapters] aloud from [blockIndex] of chapter [chapterIndex],
  /// whose [blocks] the reader has already parsed (or null to load them).
  Future<bool> start({
    required String bookSlug,
    required String bookTitle,
    required List<UidTitleData> chapters,
    required int chapterIndex,
    List<MarkdownBlock>? blocks,
    int blockIndex = 0,
  }) async {
    if (!isSupported || chapterIndex < 0 || chapterIndex >= chapters.length) {
      return false;
    }
    final live = _usesLiveSpeech;
    // Before anything is awaited, while the tap still counts as one.
    if (live) (_speaker ??= liveSpeakerFactory())?.unlock();
    await ExclusiveAudio.claim(this, _release);
    await _teardown();
    final session = ++_session;

    warmUp();
    _bookSlug = bookSlug;
    _bookTitle = bookTitle;
    _chapters = List.unmodifiable(chapters);

    AudioPlayer? player;
    if (live) {
      _liveActive = true;
      AudioPlaybackSpeed.current.addListener(_onLiveSpeed);
      _stopFollowingSpeed = () =>
          AudioPlaybackSpeed.current.removeListener(_onLiveSpeed);
      notifyListeners();
    } else {
      final temp = await getTemporaryDirectory();
      final root = Directory('${temp.path}/library_audio');
      // Files from a session the app was closed in the middle of.
      if (await root.exists()) await root.delete(recursive: true);
      _dir = await Directory('${root.path}/$session').create(recursive: true);

      player = AudioPlayer();
      _player = player;
      _stopFollowingSpeed = AudioPlaybackSpeed.follow(player);
      final playing = player;
      _subscriptions
        ..add(playing.playerStateStream.listen(_onPlayerState))
        ..add(playing.currentIndexStream.listen(_onIndex))
        ..add(
          playing.positionStream.listen((position) {
            final total = playing.duration?.inMilliseconds ?? 0;
            paragraphProgress.value = total <= 0
                ? 0
                : (position.inMilliseconds / total).clamp(0.0, 1.0);
          }),
        );
    }

    try {
      final parsed =
          blocks ??
          MarkdownBlockParser.parse(
            await LibraryService.loadChapterMarkdown(
              '$bookSlug/${chapters[chapterIndex].uid}',
            ),
          );
      if (session != _session) return false;
      _plan(chapterIndex, parsed, fromBlock: blockIndex);
    } on LibraryLoadException catch (error) {
      showToast(error.message);
      await stop();
      return false;
    }

    if (player == null) {
      final languages = await (_languages ?? Future.value(<SpeechLanguage>{}));
      if (session != _session) return false;
      if (!languages.contains(SpeechLanguage.english)) {
        showToast(L10n.current.libraryListenUnavailable);
        await stop();
        return false;
      }
      _liveIndex = _planNext;
      _livePlaying = true;
      unawaited(_sayCurrent(session));
    } else {
      // The first paragraph, then play; the rest are written as it plays.
      final first = await _writeNext(session);
      if (session != _session) return false;
      if (first == null) {
        showToast(L10n.current.libraryListenUnavailable);
        await stop();
        return false;
      }
      await player.setAudioSources([_sourceFor(first)]);
      _setCurrent(first);
      unawaited(player.play());
      unawaited(_writeAhead(session));
    }
    unawaited(
      AnalyticsService.feature(
        'library_listen_started',
        label: 'Library listen started',
        parameters: {
          'book_uid': bookSlug,
          'chapter_uid': chapters[chapterIndex].uid,
        },
      ),
    );
    return true;
  }

  void _plan(
    int chapterIndex,
    List<MarkdownBlock> blocks, {
    int fromBlock = 0,
  }) {
    _planChapter = chapterIndex;
    _planSegments = speechSegmentsFor(
      blocks,
      maxChars: _liveActive ? _liveMaxChars : 600,
    );
    _planBlockCount = blocks.length;
    _planNext = _planSegments.indexWhere((s) => s.blockIndex >= fromBlock);
    if (_planNext < 0) _planNext = _planSegments.length;
    _planEnded = false;
  }

  /// Writes the next paragraph the device can read, moving into the next
  /// chapter at the end of this one. Null at the end of the book, or when
  /// nothing can be written.
  Future<_Queued?> _writeNext(int session) async {
    final synth = _synth;
    final dir = _dir;
    if (synth == null || dir == null) return null;
    final languages = await (_languages ?? Future.value(<SpeechLanguage>{}));
    // The books are English: with no English voice there is nothing to read.
    if (!languages.contains(SpeechLanguage.english)) return null;
    var failures = 0;
    while (session == _session) {
      if (_planNext >= _planSegments.length) {
        if (!await _planNextChapter(session)) return null;
        continue;
      }
      final index = _planNext++;
      final segment = _planSegments[index];
      // An Arabic quote with no Arabic voice to read it is passed over; the
      // reader still sees it highlighted with its paragraph.
      if (!languages.contains(segment.language)) continue;
      final id = 'library:$session:${_nextId++}';
      final path = '${dir.path}/$_nextId.${synth.fileExtension}';
      final ok = await synth.synthesize(segment.text, segment.language, path);
      if (session != _session) return null;
      if (!ok) {
        // One paragraph the engine chokes on is skipped; an engine that
        // writes nothing at all is given up on.
        if (++failures >= 3) return null;
        continue;
      }
      final chapter = _chapters[_planChapter];
      final queued = _Queued(
        id: id,
        path: path,
        chapterIndex: _planChapter,
        chapterTitle: chapter.title,
        segmentIndex: index,
        segmentCount: _planSegments.length,
        blockIndex: segment.blockIndex,
        blockCount: _planBlockCount,
      );
      _queued[id] = queued;
      return queued;
    }
    return null;
  }

  Future<bool> _planNextChapter(int session) async {
    final next = _planChapter + 1;
    final bookSlug = _bookSlug;
    if (bookSlug == null || next >= _chapters.length) {
      _planEnded = true;
      return false;
    }
    try {
      final markdown = await LibraryService.loadChapterMarkdown(
        '$bookSlug/${_chapters[next].uid}',
      );
      if (session != _session) return false;
      _plan(next, MarkdownBlockParser.parse(markdown));
      return true;
    } on LibraryLoadException catch (error) {
      if (session == _session) showToast(error.message);
      _planEnded = true;
      return false;
    }
  }

  /// Keeps [_ahead] paragraphs written past the one playing.
  Future<void> _writeAhead(int session) async {
    if (_writing) return;
    _writing = true;
    try {
      while (session == _session && !_planEnded) {
        final player = _player;
        if (player == null) return;
        final index = player.currentIndex ?? 0;
        if (player.sequence.length - 1 - index >= _ahead) return;
        final next = await _writeNext(session);
        if (session != _session || next == null) return;
        await player.addAudioSource(_sourceFor(next));
        if (_starved) {
          _starved = false;
          await player.seek(Duration.zero, index: player.sequence.length - 1);
          await player.play();
        }
      }
    } finally {
      _writing = false;
      if (session == _session && _planEnded) _finishIfDone();
    }
  }

  AudioSource _sourceFor(_Queued queued) => AudioSource.file(
    queued.path,
    tag: MediaItem(
      id: queued.id,
      title: queued.chapterTitle,
      album: bookTitle,
      artist: bookTitle,
    ),
  );

  _Queued? _queuedAt(int? index) {
    final player = _player;
    if (player == null || index == null) return null;
    final sequence = player.sequence;
    if (index < 0 || index >= sequence.length) return null;
    final tag = sequence[index].tag;
    return tag is MediaItem ? _queued[tag.id] : null;
  }

  void _onIndex(int? index) {
    final queued = _queuedAt(index);
    if (queued == null) return;
    final previous = _current;
    _setCurrent(queued);
    if (previous != null &&
        previous.chapterIndex != queued.chapterIndex &&
        sleepTimer.value?.endOfChapter == true) {
      // The chapter the reader asked to finish is done.
      unawaited(_player?.pause());
      _cancelSleepTimer();
    }
    unawaited(_writeAhead(_session));
    unawaited(_prune(index!));
  }

  void _setCurrent(_Queued queued) {
    final previous = _current;
    _current = queued;
    if (previous == null ||
        previous.chapterIndex != queued.chapterIndex ||
        previous.blockIndex != queued.blockIndex) {
      _saveProgress(queued);
    }
    notifyListeners();
  }

  // --- Said live --------------------------------------------------------------

  _Queued _liveQueued() => _Queued(
    id: '',
    path: '',
    chapterIndex: _planChapter,
    chapterTitle: _chapters[_planChapter].title,
    segmentIndex: _liveIndex,
    segmentCount: _planSegments.length,
    blockIndex: _planSegments[_liveIndex].blockIndex,
    blockCount: _planBlockCount,
  );

  /// Says the segment due, then the ones after it, on into the next chapter,
  /// until paused, moved or stopped - each of which starts this afresh.
  Future<void> _sayCurrent(int session) async {
    final speaker = _speaker;
    if (speaker == null) return;
    final token = ++_utterance;
    bool moved() => token != _utterance || session != _session;
    final languages = await (_languages ?? Future.value(<SpeechLanguage>{}));
    while (!moved() && _livePlaying) {
      if (_liveIndex >= _planSegments.length) {
        if (!await _planNextChapter(session)) {
          // The end of the book.
          if (!moved()) await stop();
          return;
        }
        if (session != _session) return;
        _liveIndex = _planNext;
        _liveOffset = 0;
        if (_planSegments.isEmpty) continue;
        if (sleepTimer.value?.endOfChapter == true) {
          // The chapter the reader asked to finish is done.
          _cancelSleepTimer();
          _livePlaying = false;
        }
        _setCurrent(_liveQueued());
        continue;
      }
      final segment = _planSegments[_liveIndex];
      _setCurrent(_liveQueued());
      // An Arabic quote with no Arabic voice to read it is passed over.
      if (!languages.contains(segment.language)) {
        _advanceLive();
        continue;
      }
      final offset = _liveOffset.clamp(0, segment.text.length);
      final outcome = await speaker.speak(
        segment.text.substring(offset),
        segment.language,
        rate: AudioPlaybackSpeed.current.value,
        onWord: (index) {
          if (moved()) return;
          _liveOffset = offset + index;
          paragraphProgress.value = _liveOffset / segment.text.length;
        },
      );
      if (moved()) return;
      if (outcome == SpeechOutcome.interrupted) {
        // The browser cut it short (a phone's browser does when the tab goes
        // to the background): paused here, to go on from where it was.
        _livePlaying = false;
        notifyListeners();
        return;
      }
      if (outcome == SpeechOutcome.said) {
        _liveFailures = 0;
      } else if (++_liveFailures >= 3) {
        // A voice that says nothing at all is given up on.
        _livePlaying = false;
        showToast(L10n.current.libraryListenUnavailable);
        notifyListeners();
        return;
      }
      _advanceLive();
    }
  }

  void _advanceLive() {
    _liveIndex++;
    _liveOffset = 0;
    paragraphProgress.value = 0;
  }

  /// Cuts short what is being said, for a pause or a move.
  void _hushLive() {
    _utterance++;
    _speaker?.stop();
  }

  /// A new speed applies at once: the sentence goes on at it from the last
  /// word the voice reported.
  void _onLiveSpeed() {
    if (_liveActive && _livePlaying) unawaited(_sayCurrent(_session));
  }

  /// Shows the segment due while paused, or says it while playing.
  void _goLive() {
    if (_livePlaying) {
      unawaited(_sayCurrent(_session));
    } else if (_liveIndex < _planSegments.length) {
      _setCurrent(_liveQueued());
    } else {
      notifyListeners();
    }
  }

  void _onPlayerState(PlayerState state) {
    if (state.processingState == ProcessingState.completed) {
      if (_planEnded && !_writing) {
        _finishIfDone();
      } else {
        // Caught up with the voice: play on as soon as the next is written.
        _starved = true;
        unawaited(_writeAhead(_session));
      }
    }
    notifyListeners();
  }

  /// At the end of the book, once the last paragraph has played.
  void _finishIfDone() {
    final player = _player;
    if (player == null) return;
    if (player.processingState == ProcessingState.completed) {
      unawaited(stop());
    }
  }

  /// Takes paragraphs long played out of the player, and their files off
  /// the device: a chapter's audio runs to tens of megabytes.
  Future<void> _prune(int index) async {
    final player = _player;
    if (player == null || index <= _behind * 2) return;
    final drop = index - _behind;
    final gone = [for (var i = 0; i < drop; i++) _queuedAt(i)];
    await player.removeAudioSourceRange(0, drop);
    for (final queued in gone) {
      if (queued == null) continue;
      _queued.remove(queued.id);
      try {
        await File(queued.path).delete();
      } catch (_) {}
    }
  }

  /// Keeps the reader's place in step with the voice. A page count is only
  /// known while the reader has the chapter open (it saves its own then);
  /// otherwise the place in the previous save for this chapter is moved
  /// along in proportion, or left without a page.
  void _saveProgress(_Queued queued) {
    final bookSlug = _bookSlug;
    if (bookSlug == null) return;
    final chapter = _chapters[queued.chapterIndex];
    final previous = LibraryProgressStore.instance
        .readAll()
        .where((p) => p.bookSlug == bookSlug && p.chapterSlug == chapter.uid)
        .firstOrNull;
    final pageCount = previous?.hasPage == true ? previous!.pageCount : 1;
    final pageIndex = previous?.hasPage == true && queued.blockCount > 1
        ? (queued.blockIndex / (queued.blockCount - 1) * (pageCount - 1))
              .round()
              .clamp(0, pageCount - 1)
        : -1;
    unawaited(
      LibraryProgressStore.instance.save(
        LibraryProgress(
          bookSlug: bookSlug,
          bookTitle: bookTitle,
          chapterSlug: chapter.uid,
          chapterTitle: chapter.title,
          chapterIndex: queued.chapterIndex,
          pageIndex: pageIndex,
          pageCount: pageCount,
          blockIndex: queued.blockIndex,
          fontSize: previous?.fontSize ?? englishFontSize,
          updatedAt: DateTime.now(),
        ),
      ),
    );
  }

  // --- Controls -------------------------------------------------------------

  Future<void> togglePlay() async {
    if (_liveActive) {
      _livePlaying = !_livePlaying;
      if (!_livePlaying) _hushLive();
      _liveFailures = 0;
      _goLive();
      return;
    }
    final player = _player;
    if (player == null) return;
    if (player.playing) {
      await player.pause();
    } else {
      await player.play();
    }
  }

  /// Pauses, if playing.
  Future<void> _pause() async {
    if (_liveActive) {
      if (_livePlaying) await togglePlay();
      return;
    }
    await _player?.pause();
  }

  /// The next paragraph.
  Future<void> next() async {
    if (_liveActive) {
      if (!hasNext) return;
      _hushLive();
      _advanceLive();
      _goLive();
      return;
    }
    final player = _player;
    if (player == null || !player.hasNext) return;
    await player.seekToNext();
  }

  /// Back to the start of this paragraph, or to the one before when this
  /// one has barely begun - as a music player's back button works.
  Future<void> previous() async {
    if (_liveActive) {
      _hushLive();
      if (_liveOffset == 0) {
        // Back past any quote there is no voice for.
        var index = _liveIndex - 1;
        while (index > 0 &&
            index < _planSegments.length &&
            !_readable.contains(_planSegments[index].language)) {
          index--;
        }
        _liveIndex = _planSegments.isEmpty
            ? 0
            : index.clamp(0, _planSegments.length - 1);
      }
      _liveOffset = 0;
      paragraphProgress.value = 0;
      _goLive();
      return;
    }
    final player = _player;
    if (player == null) return;
    if (player.position > const Duration(seconds: 3) || !player.hasPrevious) {
      await player.seek(Duration.zero);
      return;
    }
    await player.seekToPrevious();
  }

  /// Pauses after [minutes] (0 turns the timer off), or at the end of the
  /// chapter when [endOfChapter].
  void setSleepTimer({int minutes = 0, bool endOfChapter = false}) {
    _cancelSleepTimer();
    if (endOfChapter) {
      sleepTimer.value = const LibrarySleepTimer.endOfChapter();
    } else if (minutes > 0) {
      final duration = Duration(minutes: minutes);
      sleepTimer.value = LibrarySleepTimer.after(
        duration,
        DateTime.now().add(duration),
      );
      _sleepTimer = Timer(duration, () {
        unawaited(_pause());
        _cancelSleepTimer();
      });
    }
    unawaited(
      AnalyticsService.feature(
        'library_sleep_timer',
        label: 'Library sleep timer',
        parameters: {'minutes': endOfChapter ? 'chapter' : '$minutes'},
      ),
    );
  }

  void _cancelSleepTimer() {
    _sleepTimer?.cancel();
    _sleepTimer = null;
    sleepTimer.value = null;
  }

  Future<void> stop() async {
    ExclusiveAudio.relinquish(this);
    await _release();
  }

  /// Forgets the voice and the languages it found, so a test's fake engine
  /// is picked up.
  @visibleForTesting
  Future<void> resetForTesting() async {
    await stop();
    _synth = null;
    _speaker = null;
    _languages = null;
    _readable = const {};
  }

  /// Also called by [ExclusiveAudio] when a recitation takes over.
  Future<void> _release() async {
    await _teardown();
    _bookSlug = null;
    _bookTitle = null;
    _chapters = const [];
    notifyListeners();
  }

  Future<void> _teardown() async {
    _session++;
    _hushLive();
    _liveActive = false;
    _livePlaying = false;
    _liveIndex = 0;
    _liveOffset = 0;
    _liveFailures = 0;
    paragraphProgress.value = 0;
    _cancelSleepTimer();
    _stopFollowingSpeed?.call();
    _stopFollowingSpeed = null;
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    _subscriptions.clear();
    final player = _player;
    _player = null;
    _current = null;
    _queued.clear();
    _starved = false;
    _planEnded = false;
    _planSegments = const [];
    await player?.dispose();
    final dir = _dir;
    _dir = null;
    try {
      if (dir != null && await dir.exists()) await dir.delete(recursive: true);
    } catch (_) {}
  }
}

/// Where in a book the voice is.
@immutable
class LibraryListeningPosition {
  const LibraryListeningPosition({
    required this.bookSlug,
    required this.chapterIndex,
    required this.blockIndex,
  });

  final String bookSlug;
  final int chapterIndex;
  final int blockIndex;

  @override
  bool operator ==(Object other) =>
      other is LibraryListeningPosition &&
      other.bookSlug == bookSlug &&
      other.chapterIndex == chapterIndex &&
      other.blockIndex == blockIndex;

  @override
  int get hashCode => Object.hash(bookSlug, chapterIndex, blockIndex);
}
