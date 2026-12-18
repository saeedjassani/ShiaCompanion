import '../utils/library_speech.dart';
import 'live_speaker_stub.dart'
    if (dart.library.js_interop) 'live_speaker_web.dart'
    as impl;

/// Says text aloud as it goes, with no file in between: the browser's
/// voice, which can speak but cannot write what it says to a file.
///
/// An interface so tests can stand in for the browser.
abstract class LiveSpeaker {
  /// The browser's voice, or null where there is none.
  static LiveSpeaker? platform() => impl.createLiveSpeaker();

  /// Gets the voices ready and reports which languages they can read.
  Future<Set<SpeechLanguage>> prepare();

  /// Called straight from the tap that starts reading, before anything is
  /// awaited: Safari speaks only once a tap has let it.
  void unlock();

  /// Says [text] in [language] at [rate] (1 is normal), and tells how that
  /// went; never completes for speech cut short by [stop]. [onWord] is told
  /// where each word starts, where the voice reports it.
  Future<SpeechOutcome> speak(
    String text,
    SpeechLanguage language, {
    required double rate,
    void Function(int charIndex)? onWord,
  });

  /// Cuts short whatever is being said.
  void stop();
}

/// How saying a stretch of text went.
enum SpeechOutcome {
  /// Said to the end.
  said,

  /// The voice could not say it.
  failed,

  /// Cut short by something other than the app: the browser, when the tab
  /// goes to the background on a phone, or another page speaking.
  interrupted,
}
