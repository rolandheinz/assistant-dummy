// Text-to-speech in the browser: the Web Speech API (speechSynthesis), no
// plugin needed. Works in Chrome, Edge, Safari and Firefox.

import 'dart:async';
import 'dart:js_interop';

@JS('speechSynthesis')
external _Synth? get _synth;

extension type _Synth._(JSObject _) implements JSObject {
  external void speak(_Utterance u);
  external void cancel();
}

@JS('SpeechSynthesisUtterance')
extension type _Utterance._(JSObject _) implements JSObject {
  external factory _Utterance(String text);
  external set rate(double v);
  external set pitch(double v);
  external set lang(String v);
  external set onend(JSFunction? f);
  external set onerror(JSFunction? f);
}

Completer<void>? _pending;

void _finish() {
  _pending?.complete();
  _pending = null;
}

/// Completes when the voice finished or was stopped.
Future<void> ttsSpeak(String text, {required double rate, required double pitch, required String language}) {
  final synth = _synth;
  if (synth == null) return Future.value();
  ttsStop();
  final done = _pending = Completer<void>();
  final u = _Utterance(text)
    ..rate = rate // 1 = normal
    ..pitch = pitch
    ..lang = language;
  void end(JSAny? _) {
    if (identical(_pending, done)) _finish();
  }

  u
    ..onend = end.toJS
    ..onerror = end.toJS;
  synth.speak(u);
  return done.future;
}

Future<void> ttsStop() async {
  _synth?.cancel();
  _finish();
}
