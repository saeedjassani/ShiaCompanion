import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio_platform_interface/just_audio_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shia_companion/models/quran_listening.dart';
import 'package:shia_companion/models/zikr_playlist.dart';
import 'package:shia_companion/services/playlist_audio_service.dart';
import 'package:shia_companion/services/quran_listening_store.dart';
import 'package:shia_companion/utils/network_utils.dart';
import 'package:shia_companion/utils/quran_index.dart';
import 'package:shia_companion/utils/shared_preferences.dart';

/// just_audio's native side: plays nothing, but reports state the way the
/// real one does, including going idle with an error code on a track it
/// cannot open.
class _FakeAudio extends JustAudioPlatform {
  /// Queue positions that cannot be opened.
  Set<int> broken = {};
  _FakePlayer? player;

  @override
  Future<AudioPlayerPlatform> init(InitRequest request) async =>
      player = _FakePlayer(request.id, this);

  @override
  Future<DisposePlayerResponse> disposePlayer(
    DisposePlayerRequest request,
  ) async => DisposePlayerResponse();

  @override
  Future<DisposeAllPlayersResponse> disposeAllPlayers(
    DisposeAllPlayersRequest request,
  ) async => DisposeAllPlayersResponse();
}

class _FakePlayer extends AudioPlayerPlatform {
  _FakePlayer(super.id, this.audio);

  final _FakeAudio audio;
  final _events = StreamController<PlaybackEventMessage>.broadcast();
  int index = 0;
  bool playing = false;

  @override
  Stream<PlaybackEventMessage> get playbackEventMessageStream => _events.stream;

  @override
  Stream<PlayerDataMessage> get playerDataMessageStream =>
      const Stream<PlayerDataMessage>.empty();

  void emit(ProcessingStateMessage state, {int? errorCode}) => _events.add(
    PlaybackEventMessage(
      processingState: state,
      updateTime: DateTime.now(),
      updatePosition: Duration.zero,
      bufferedPosition: Duration.zero,
      duration: const Duration(minutes: 1),
      icyMetadata: null,
      currentIndex: index,
      androidAudioSessionId: null,
      errorCode: errorCode,
      errorMessage: errorCode == null ? null : 'cannot open $index',
    ),
  );

  /// Moves on to track [next], as at the end of the one before it.
  void moveTo(int next) {
    index = next;
    if (audio.broken.contains(next)) {
      emit(ProcessingStateMessage.idle, errorCode: 0);
    } else {
      emit(ProcessingStateMessage.ready);
    }
  }

  @override
  Future<LoadResponse> load(LoadRequest request) async {
    emit(ProcessingStateMessage.loading);
    moveTo(request.initialIndex ?? 0);
    if (audio.broken.contains(index)) {
      throw PlatformException(code: '0', message: 'cannot open $index');
    }
    return LoadResponse(duration: const Duration(minutes: 1));
  }

  @override
  Future<PlayResponse> play(PlayRequest request) async {
    playing = true;
    return PlayResponse();
  }

  @override
  Future<PauseResponse> pause(PauseRequest request) async {
    playing = false;
    return PauseResponse();
  }

  @override
  Future<SeekResponse> seek(SeekRequest request) async {
    moveTo(request.index ?? index);
    return SeekResponse();
  }

  @override
  Future<SetVolumeResponse> setVolume(SetVolumeRequest request) async =>
      SetVolumeResponse();
  @override
  Future<SetSpeedResponse> setSpeed(SetSpeedRequest request) async =>
      SetSpeedResponse();
  @override
  Future<SetPitchResponse> setPitch(SetPitchRequest request) async =>
      SetPitchResponse();
  @override
  Future<SetSkipSilenceResponse> setSkipSilence(
    SetSkipSilenceRequest request,
  ) async => SetSkipSilenceResponse();
  @override
  Future<SetLoopModeResponse> setLoopMode(SetLoopModeRequest request) async =>
      SetLoopModeResponse();
  @override
  Future<SetShuffleModeResponse> setShuffleMode(
    SetShuffleModeRequest request,
  ) async => SetShuffleModeResponse();
  @override
  Future<SetAndroidAudioAttributesResponse> setAndroidAudioAttributes(
    SetAndroidAudioAttributesRequest request,
  ) async => SetAndroidAudioAttributesResponse();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final service = PlaylistAudioService.instance;
  final listening = QuranListeningStore.instance;
  late _FakeAudio audio;

  Future<void> settle([int milliseconds = 60]) =>
      Future<void>.delayed(Duration(milliseconds: milliseconds));

  Future<void> setOnline(bool online) async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('dev.fluttercommunity.plus/connectivity'),
          (_) async => [online ? 'wifi' : 'none'],
        );
    await NetworkUtils().initialize();
  }

  setUp(() async {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final support = Directory.systemTemp.createTempSync('playlist_test');
    addTearDown(() => support.deleteSync(recursive: true));
    messenger
      ..setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'),
        (_) async => support.path,
      )
      ..setMockMethodCallHandler(
        const MethodChannel('com.ryanheise.audio_session'),
        (_) async => null,
      )
      ..setMockMethodCallHandler(
        const MethodChannel('dev.fluttercommunity.plus/connectivity_status'),
        (_) async => null,
      );
    SharedPreferences.setMockInitialValues({});
    await SP.init();
    listening.resetForTest();
    await setOnline(true);
    JustAudioPlatform.instance = audio = _FakeAudio();
  });

  tearDown(service.stop);

  /// Al-Baqarah from its first verse, recited from its own page.
  Future<void> playSurah() async {
    final result = await service.playVerses(
      from: const VerseKey(2, 1),
      to: const VerseKey(2, 40),
      title: 'Al-Baqarah',
    );
    expect(result, PlaylistStartResult.started);
    await settle();
  }

  Future<void> playDaily() async {
    final result = await service.play(
      ZikrPlaylist(
        id: 'daily',
        name: 'Daily',
        zikrUids: const [quranDailyUid],
        updatedAt: DateTime.utc(2026),
      ),
    );
    expect(result, PlaylistStartResult.started);
    await settle();
  }

  test('a broken recording costs that one track', () async {
    audio.broken = {1};
    await playSurah();
    audio.player!.moveTo(1);
    await settle();

    expect(service.currentIndex, 2);
    expect(service.isPlaying, isTrue);
  });

  test('pauses once several in a row are broken', () async {
    audio.broken = {for (var i = 1; i < 40; i++) i};
    await playSurah();
    audio.player!.moveTo(1);
    await settle(300);

    expect(service.isActive, isTrue);
    expect(service.isPlaying, isFalse);
    expect(service.currentIndex, 1 + PlaylistAudioService.maxSkips);

    // Playing on works again once the recordings do.
    audio.broken = {};
    await service.togglePlay();
    await settle();
    expect(service.isPlaying, isTrue);
  });

  test('pauses rather than skips when the connection is gone', () async {
    await playSurah();
    audio.broken = {for (var i = 1; i < 40; i++) i};
    await setOnline(false);
    audio.player!.moveTo(1);
    await settle();

    expect(service.currentIndex, 1);
    expect(service.isPlaying, isFalse);
  });

  test('a day-by-day verse that fails is not marked listened', () async {
    await playDaily();
    audio.broken = {3, 4, 5};
    audio.player!
      ..moveTo(1)
      ..moveTo(2);
    await settle();
    audio.player!.moveTo(3);
    await settle();

    expect(service.isPlaying, isFalse);
    expect(listening.state.next, 4, reason: 'the verse that failed is next');
  });

  test('only sound counts as listening', () async {
    await playDaily();
    audio.player!.emit(ProcessingStateMessage.buffering);
    await settle(1200);
    audio.player!.emit(ProcessingStateMessage.ready);
    await settle();
    await service.togglePlay();
    expect(listening.state.secondsToday, 0, reason: 'only buffered');

    await service.togglePlay();
    await settle(1100);
    await service.togglePlay();
    await settle();
    expect(listening.state.secondsToday, 1);
  });
}
