// Device probe for the library's read-aloud plan (not part of the app).
//
// The workflow `.github/workflows/tts-probe.yml` creates a bare Flutter app,
// drops this file in as its integration test and runs it on an Android
// emulator and an iOS Simulator. It answers whether the plan holds there:
// the platform voice can write a paragraph to an audio file
// (`FlutterTts.synthesizeToFile`), how long that takes, and whether
// just_audio - the app's player - can load and play the file.
//
// Every finding is printed as one `TTSPROBE {json}` line; the test fails
// only if the probe itself crashes, so one bad step doesn't hide the rest.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:integration_test/integration_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';

const _short =
    'Imam Ali, peace be upon him, said: Knowledge is better '
    'than wealth.';

const _medium =
    'The Arab nationalist message seems simple and consistent. '
    'The Arabs from the Gulf to the Atlantic are one people united by the '
    'ties of blood, history, language, and interests. They ought to be '
    'united in one political entity which is socially and culturally '
    'modern and progressive.';

final _long = List.filled(4, _medium).join(' ');

const _arabic =
    'بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ، الْحَمْدُ لِلَّهِ رَبِّ '
    'الْعَالَمِينَ';

final _reports = <Map<String, Object?>>[];

void report(String step, Map<String, Object?> data) {
  final entry = {'step': step, ...data};
  _reports.add(entry);
  // ignore: avoid_print
  print('TTSPROBE ${jsonEncode(entry)}');
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // Also handed to `flutter drive`, which writes it to
  // build/integration_response_data.json, in case the device's log is lost.
  tearDownAll(() => binding.reportData = {'probe': _reports});

  testWidgets('tts probe', (tester) async {
    final tts = FlutterTts();
    final platform = Platform.isIOS ? 'ios' : 'android';
    report('start', {
      'platform': platform,
      'os': Platform.operatingSystemVersion,
    });

    if (Platform.isAndroid) {
      report('engines', {
        'engines': await _safe(() => tts.getEngines),
        'default': await _safe(() => tts.getDefaultEngine),
      });
    }

    final voices = await _safe(() => tts.getVoices);
    final list = voices is List ? voices : const [];
    String locale(Object? v) =>
        v is Map ? '${v['locale'] ?? ''}'.toLowerCase() : '';
    final english = list.where((v) => locale(v).startsWith('en')).toList();
    final arabic = list.where((v) => locale(v).startsWith('ar')).toList();
    report('voices', {
      'total': list.length,
      'english': english.length,
      'arabic': arabic.length,
      'english_sample': english.take(12).toList(),
      'arabic_sample': arabic.take(6).toList(),
    });

    await _safe(() => tts.awaitSynthCompletion(true));
    if (Platform.isIOS) {
      // The plugin otherwise deactivates the shared audio session after each
      // utterance, which would interrupt the player mid-chapter.
      await _safe(() => tts.autoStopSharedSession(false));
    }
    await _safe(() => tts.setLanguage('en-US'));

    final dir = await getTemporaryDirectory();
    final player = AudioPlayer();

    Future<void> synth(String name, String text, String ext) async {
      final path = '${dir.path}/probe_$name.$ext';
      final file = File(path);
      if (file.existsSync()) file.deleteSync();
      final watch = Stopwatch()..start();
      Object? result;
      var how = 'await';
      try {
        result = await tts
            .synthesizeToFile(text, path, true)
            .timeout(const Duration(seconds: 45));
      } on TimeoutException {
        how = 'timeout';
      } catch (e) {
        how = 'error';
        result = '$e';
      }
      final synthMs = watch.elapsedMilliseconds;
      // A file may still be growing after the call returns (iOS writes
      // buffers as they arrive): wait for its size to settle.
      var size = file.existsSync() ? file.lengthSync() : -1;
      for (var i = 0; i < 20 && size >= 0; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 250));
        final next = file.lengthSync();
        if (next == size) break;
        size = next;
      }
      final header = size > 12
          ? String.fromCharCodes(
              file.openSync().readSync(12).where((b) => b >= 32 && b < 127),
            )
          : '';

      Duration? duration;
      var played = false;
      String? playError;
      if (size > 0) {
        try {
          duration = await player
              .setFilePath(path)
              .timeout(const Duration(seconds: 15));
          await player.setVolume(0);
          unawaited(player.play());
          await Future<void>.delayed(const Duration(milliseconds: 1500));
          played = player.position > Duration.zero;
          await player.stop();
        } catch (e) {
          playError = '$e';
        }
      }
      report('synth', {
        'name': name,
        'ext': ext,
        'chars': text.length,
        'result': result,
        'completed': how,
        'synth_ms': synthMs,
        'bytes': size,
        'header': header,
        'audio_ms': duration?.inMilliseconds,
        'realtime_factor': duration == null || synthMs == 0
            ? null
            : (duration.inMilliseconds / synthMs).toStringAsFixed(1),
        'just_audio_played': played,
        'play_error': playError,
      });
    }

    // The first call also pays for binding the engine: run the short one
    // twice to see cold and warm.
    await synth('short_cold', _short, 'wav');
    await synth('short_warm', _short, 'wav');
    await synth('medium', _medium, 'wav');
    await synth('long', _long, 'wav');
    if (Platform.isIOS) await synth('short_caf', _short, 'caf');

    // Speed, as the app would set it.
    await _safe(() => tts.setSpeechRate(Platform.isIOS ? 0.6 : 0.75));
    await synth('medium_rate', _medium, 'wav');
    await _safe(() => tts.setSpeechRate(Platform.isIOS ? 0.5 : 0.5));

    // Arabic, with an Arabic voice if the device has one.
    final hasArabic =
        await _safe(() => tts.isLanguageAvailable('ar-SA')) == true ||
        arabic.isNotEmpty;
    report('arabic_available', {'available': hasArabic});
    if (hasArabic) {
      await _safe(
        () => tts.setLanguage(
          arabic.isNotEmpty ? '${(arabic.first as Map)['locale']}' : 'ar-SA',
        ),
      );
      await synth('arabic', _arabic, 'wav');
    }

    await player.dispose();
    report('done', {});
  }, timeout: const Timeout(Duration(minutes: 10)));
}

Future<Object?> _safe(Future<Object?> Function() call) async {
  try {
    return await call().timeout(const Duration(seconds: 20));
  } catch (e) {
    return 'error: $e';
  }
}
