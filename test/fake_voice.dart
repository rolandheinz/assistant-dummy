// A KVoice for tests: no plugins, no audio. Tests "say" things with hear().

import 'dart:async';

import 'package:digital_assistant/voice/k_voice.dart';

class FakeVoice implements KVoice {
  bool canListen = true;
  bool listening = false;
  final spoken = <String>[];

  void Function(String, bool)? _onResult;
  void Function()? _onDone;
  void Function(String)? _onError;

  /// The user says [words]; [done] ends the sentence.
  void hear(String words, {bool done = true}) => _onResult?.call(words, done);
  void fail(String error) => _onError?.call(error);
  void silence() => _onDone?.call();

  @override
  Future<bool> initListening() async => canListen;

  @override
  Future<void> listen({
    required String language,
    required void Function(String words, bool isFinal) onResult,
    required void Function() onDone,
    required void Function(String error) onError,
  }) async {
    listening = true;
    _onResult = onResult;
    _onDone = onDone;
    _onError = onError;
  }

  @override
  Future<void> stopListening() async => listening = false;

  @override
  Future<void> cancelListening() async => listening = false;

  @override
  Future<void> speak(String text, {required KVoiceSettings settings}) async => spoken.add(text);

  @override
  Future<void> stopSpeaking() async {}
}
