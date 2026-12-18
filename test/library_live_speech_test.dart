import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shia_companion/data/uid_title_data.dart';
import 'package:shia_companion/services/audio_playback_speed.dart';
import 'package:shia_companion/services/library_audio_service.dart';
import 'package:shia_companion/services/library_progress_store.dart';
import 'package:shia_companion/services/live_speaker.dart';
import 'package:shia_companion/utils/library_speech.dart';
import 'package:shia_companion/utils/markdown_block_parser.dart';
import 'package:shia_companion/utils/shared_preferences.dart';

import 'ui/firebase_test_doubles.dart';

/// Reading a book aloud on the web, where the browser's voice says each
/// stretch live: one after another, paused and resumed, moved through, and
/// at the speed chosen.
void main() {
  final audio = LibraryAudioService.instance;
  late _FakeSpeaker speaker;

  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await SP.init();
    await setUpFirebaseForRenderTests();
    speaker = _FakeSpeaker();
    LibraryAudioService.supportedForTesting = true;
    LibraryAudioService.liveForTesting = true;
    LibraryAudioService.liveSpeakerFactory = () => speaker;
    await audio.resetForTesting();
  });

  tearDown(() async {
    await audio.stop();
    await AudioPlaybackSpeed.set(AudioPlaybackSpeed.normal);
    LibraryAudioService.supportedForTesting = null;
    LibraryAudioService.liveForTesting = null;
    LibraryAudioService.liveSpeakerFactory = LiveSpeaker.platform;
  });

  const markdown =
      'First paragraph.\n\n'
      'A quote: إِنَّا لِلّٰهِ وَإِنَّا إِلَيْهِ رَاجِعُونَ\n\n'
      'Second paragraph.\n\n'
      'Third paragraph.';

  Future<void> listen({int blockIndex = 0}) async {
    await audio.start(
      bookSlug: 'a-book',
      bookTitle: 'A Book',
      chapters: [UidTitleData('one', 'Chapter One')],
      chapterIndex: 0,
      blocks: MarkdownBlockParser.parse(markdown),
      blockIndex: blockIndex,
    );
    await _settle();
  }

  test('says one stretch after another, then stops at the end', () async {
    await listen();
    expect(speaker.unlocks, 1, reason: 'unlocked from the tap itself');
    expect(audio.visible.value, isTrue);
    expect(audio.isPlaying, isTrue);
    expect(speaker.said, ['First paragraph.']);
    expect(audio.position.value?.blockIndex, 0);

    await speaker.finish();
    expect(speaker.said.last, 'A quote:');
    await speaker.finish();
    // The Arabic is passed over: the browser has no Arabic voice.
    expect(speaker.said.last, 'Second paragraph.');
    expect(audio.position.value?.blockIndex, 2);
    expect(
      LibraryProgressStore.instance.readAll().single.blockIndex,
      2,
      reason: 'listening moves the saved place',
    );

    await speaker.finish();
    expect(speaker.said.last, 'Third paragraph.');
    expect(audio.hasNext, isFalse);
    await speaker.finish();
    expect(audio.visible.value, isFalse, reason: 'the end of the book');
  });

  test('reads the Arabic to an Arabic voice where there is one', () async {
    speaker.languages = {SpeechLanguage.english, SpeechLanguage.arabic};
    await listen(blockIndex: 1);
    expect(speaker.said, ['A quote:']);
    await speaker.finish();
    expect(speaker.languagesSaid.last, SpeechLanguage.arabic);
  });

  test(
    'a pause cuts the voice short; play goes on from the last word',
    () async {
      await listen(blockIndex: 2);
      speaker.onWord!(7); // "paragraph."
      await audio.togglePlay();
      expect(audio.isPlaying, isFalse);
      expect(speaker.stops, greaterThan(0));
      expect(speaker.pending, isNull);

      await audio.togglePlay();
      await _settle();
      expect(audio.isPlaying, isTrue);
      expect(speaker.said.last, 'paragraph.');
    },
  );

  test('cut short by the browser, it pauses where it was', () async {
    await listen(blockIndex: 2);
    speaker.onWord!(7);
    await speaker.finish(SpeechOutcome.interrupted);
    expect(audio.isPlaying, isFalse);
    expect(audio.visible.value, isTrue);
    expect(audio.position.value?.blockIndex, 2);

    await audio.togglePlay();
    await _settle();
    expect(speaker.said.last, 'paragraph.');
  });

  test('a voice that fails to say anything is given up on', () async {
    await listen();
    for (var i = 0; i < 3; i++) {
      await speaker.finish(SpeechOutcome.failed);
    }
    expect(audio.isPlaying, isFalse);
    expect(speaker.pending, isNull);
  });

  test('next and previous move by a stretch', () async {
    await listen();
    await audio.next();
    await _settle();
    expect(speaker.said.last, 'A quote:');
    await audio.next();
    await _settle();
    expect(speaker.said.last, 'Second paragraph.');

    // Back over the Arabic there is no voice for.
    await audio.previous();
    await _settle();
    expect(speaker.said.last, 'A quote:');

    // Partway in, back to the start of the same stretch.
    speaker.onWord!(2);
    await audio.previous();
    await _settle();
    expect(speaker.said.last, 'A quote:');
    expect(audio.position.value?.blockIndex, 1);
  });

  test('a new speed applies to the sentence being said', () async {
    await listen();
    expect(speaker.rates.last, 1.0);
    await AudioPlaybackSpeed.set(1.5);
    await _settle();
    expect(speaker.said, ['First paragraph.', 'First paragraph.']);
    expect(speaker.rates.last, 1.5);
  });

  test('does not start without an English voice', () async {
    speaker.languages = {SpeechLanguage.arabic};
    await listen();
    expect(speaker.said, isEmpty);
    expect(audio.visible.value, isFalse);
  });

  test('voices the browser lists late are found at the next tap', () async {
    speaker.languages = {};
    await listen();
    expect(audio.visible.value, isFalse);

    speaker.languages = {SpeechLanguage.english};
    await listen();
    expect(speaker.said, ['First paragraph.']);
  });
}

Future<void> _settle() async {
  for (var i = 0; i < 10; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

class _FakeSpeaker implements LiveSpeaker {
  Set<SpeechLanguage> languages = {SpeechLanguage.english};
  final List<String> said = [];
  final List<SpeechLanguage> languagesSaid = [];
  final List<double> rates = [];
  Completer<SpeechOutcome>? pending;
  void Function(int charIndex)? onWord;
  int stops = 0;
  int unlocks = 0;

  @override
  Future<Set<SpeechLanguage>> prepare() async => languages;

  @override
  void unlock() => unlocks++;

  @override
  Future<SpeechOutcome> speak(
    String text,
    SpeechLanguage language, {
    required double rate,
    void Function(int charIndex)? onWord,
  }) {
    said.add(text);
    languagesSaid.add(language);
    rates.add(rate);
    this.onWord = onWord;
    return (pending = Completer<SpeechOutcome>()).future;
  }

  @override
  void stop() {
    stops++;
    pending = null;
  }

  /// The voice reaches the end of what it was given, or [outcome].
  Future<void> finish([SpeechOutcome outcome = SpeechOutcome.said]) async {
    final done = pending!;
    pending = null;
    done.complete(outcome);
    await _settle();
  }
}
