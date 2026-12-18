import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter/foundation.dart';
import 'package:web/web.dart' as web;

import '../utils/library_speech.dart';
import 'live_speaker.dart';

LiveSpeaker? createLiveSpeaker() =>
    web.window.has('speechSynthesis') ? _BrowserSpeaker() : null;

/// The browser's voice, through the Web Speech API's `speechSynthesis`.
///
/// Each stretch of text gets an utterance of its own, so the end of one
/// cut short is never taken for the end of the next.
class _BrowserSpeaker implements LiveSpeaker {
  web.SpeechSynthesis get _synth => web.window.speechSynthesis;

  final Map<SpeechLanguage, web.SpeechSynthesisVoice> _voices = {};

  /// Held while it is spoken: Chrome forgets an utterance nothing in the
  /// page refers to, and its end never comes.
  web.SpeechSynthesisUtterance? _utterance;
  Timer? _keepAlive;
  Timer? _watchdog;

  static const Map<SpeechLanguage, String> _codes = {
    SpeechLanguage.english: 'en',
    SpeechLanguage.arabic: 'ar',
    SpeechLanguage.persian: 'fa',
  };

  @override
  Future<Set<SpeechLanguage>> prepare() async {
    // Chrome lists its voices a moment after it is first asked for them,
    // and longer on Linux, where it starts a speech service first.
    var voices = _synth.getVoices().toDart;
    for (var waited = 0; voices.isEmpty && waited < 6000; waited += 250) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      voices = _synth.getVoices().toDart;
    }
    for (final language in SpeechLanguage.values) {
      final code = _codes[language]!;
      final best = _best(
        voices.where((v) => v.lang.toLowerCase().startsWith(code)).toList(),
      );
      if (best != null) _voices[language] = best;
    }
    return _voices.keys.toSet();
  }

  /// The best voice of a language: Edge's "Natural" voices, then Google's,
  /// then a Premium or Enhanced voice Safari has downloaded; never one of
  /// Safari's novelty voices ("Bubbles", "Bad News").
  static web.SpeechSynthesisVoice? _best(List<web.SpeechSynthesisVoice> all) {
    int rank(web.SpeechSynthesisVoice v) {
      final uri = v.voiceURI;
      if (uri.contains('speech.synthesis.voice') || uri.contains('eloquence')) {
        return -1;
      }
      final name = v.name;
      return (name.contains('Natural')
              ? 40
              : name.contains('Google')
              ? 30
              : name.contains('Premium')
              ? 25
              : name.contains('Enhanced')
              ? 20
              : 10) +
          (v.lang == 'en-US' || v.lang == 'ar-SA' ? 2 : 0) +
          (v.lang == 'en-GB' ? 1 : 0) +
          (v.default_ ? 1 : 0);
    }

    final usable = all.where((v) => rank(v) >= 0).toList()
      ..sort((a, b) => rank(b) - rank(a));
    return usable.firstOrNull;
  }

  /// Safari, which speaks only once a tap has let it. Chrome and Firefox
  /// need no unlocking, and an empty utterance can stall Chrome's queue.
  static bool get _isSafari {
    final agent = web.window.navigator.userAgent;
    return agent.contains('Safari') &&
        !agent.contains('Chrome') &&
        !agent.contains('Chromium') &&
        !agent.contains('Android');
  }

  @override
  void unlock() {
    if (!_isSafari) return;
    try {
      _synth.speak(web.SpeechSynthesisUtterance(' ')..volume = 0);
    } catch (error) {
      debugPrint('Browser speech not unlocked: $error');
    }
  }

  @override
  Future<SpeechOutcome> speak(
    String text,
    SpeechLanguage language, {
    required double rate,
    void Function(int charIndex)? onWord,
  }) {
    stop();
    final done = Completer<SpeechOutcome>();
    final utterance = web.SpeechSynthesisUtterance(text);
    final voice = _voices[language];
    if (voice != null) {
      utterance.voice = voice;
      utterance.lang = voice.lang;
    }
    utterance.rate = rate;

    void finish(SpeechOutcome outcome) {
      if (!identical(_utterance, utterance)) return;
      _utterance = null;
      _keepAlive?.cancel();
      _watchdog?.cancel();
      if (!done.isCompleted) done.complete(outcome);
    }

    utterance.onend = ((web.Event _) => finish(SpeechOutcome.said)).toJS;
    // Speech cut short by [stop] is no longer [_utterance], so whatever it
    // reports is passed over; anything else cut it short.
    utterance.onerror = ((web.SpeechSynthesisErrorEvent event) {
      if (event.error == 'interrupted' || event.error == 'canceled') {
        finish(SpeechOutcome.interrupted);
        return;
      }
      debugPrint('Browser speech failed: ${event.error}');
      finish(SpeechOutcome.failed);
    }).toJS;
    if (onWord != null) {
      utterance.onboundary = ((web.SpeechSynthesisEvent event) {
        if (event.name == 'word' && identical(_utterance, utterance)) {
          onWord(event.charIndex);
        }
      }).toJS;
    }

    _utterance = utterance;
    try {
      _synth.speak(utterance);
    } catch (error) {
      debugPrint('Browser speech not started: $error');
      finish(SpeechOutcome.failed);
      return done.future;
    }

    // Chrome's online voices fall silent after about fifteen seconds of one
    // utterance, without an end; a pause and resume keeps them going.
    if (voice != null && !voice.localService) {
      _keepAlive = Timer.periodic(const Duration(seconds: 10), (_) {
        if (_synth.speaking && !_synth.paused) {
          _synth.pause();
          _synth.resume();
        }
      });
    }
    // An end that never comes (it happens in Chrome) would stall the book:
    // well past the time the text takes to say, it is taken as said.
    final expected = text.length / 14 / rate.clamp(0.25, 4);
    _watchdog = Timer(
      Duration(seconds: (expected * 2.5).ceil() + 8),
      () => finish(SpeechOutcome.said),
    );
    return done.future;
  }

  @override
  void stop() {
    final had = _utterance != null;
    _utterance = null;
    _keepAlive?.cancel();
    _watchdog?.cancel();
    if (had || _synth.speaking || _synth.pending) _synth.cancel();
  }
}
