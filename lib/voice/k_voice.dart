// Talking with K: speech-to-text (the user speaks) and text-to-speech (K
// answers out loud). Everything goes through [KVoice], so the UI never talks
// to a plugin directly and tests can swap in a fake.
//
// [DeviceVoice] uses the device's own engines:
// - speech_to_text: Web Speech API in Chrome, Edge and Safari; Apple Speech on
//   macOS/iOS; Google on Android. Needs microphone permission (macOS: see
//   Info.plist and the entitlements; iOS/Android: add the same keys).
// - Speech output without a plugin: the browser's speechSynthesis on the web
//   (tts_web.dart), AVSpeechSynthesizer on macOS through a small method
//   channel (tts_channel.dart + macos/Runner/MainFlutterWindow.swift). So the
//   macOS build needs no CocoaPods.
// Where speech input isn't available (e.g. Firefox), K says so and the user
// types instead.
// TODO(backend): for better quality, stream audio to a server-side STT/TTS
// and keep this interface.

import 'dart:async';

import 'package:speech_to_text/speech_to_text.dart';

import 'tts_channel.dart' if (dart.library.js_interop) 'tts_web.dart';

/// How fast K speaks.
enum KVoiceSpeed {
  slower('Slower', 0.85),
  normal('Normal', 1),
  faster('Faster', 1.2);

  const KVoiceSpeed(this.label, this.rate);
  final String label;

  /// 1 = the voice's normal speed.
  final double rate;
}

/// How high K's voice is.
enum KVoicePitch {
  lower('Lower', 0.85),
  natural('Natural', 1),
  higher('Higher', 1.2);

  const KVoicePitch(this.label, this.pitch);
  final String label;
  final double pitch;
}

/// Languages K listens and speaks in. BCP-47 tag → label.
const kVoiceLanguages = <String, String>{
  'en-GB': 'English (UK)',
  'en-US': 'English (US)',
  'de-DE': 'German',
};

/// The user's voice settings (Your K → Voice).
typedef KVoiceSettings = ({bool readAloud, KVoiceSpeed speed, KVoicePitch pitch, String language});

abstract class KVoice {
  /// The voice the app uses. Tests replace it with a fake.
  static KVoice instance = DeviceVoice();

  /// Asks for the microphone and checks speech input works. False if the
  /// platform or browser can't do it, or the user said no.
  Future<bool> initListening();

  /// Starts listening. [onResult] gets the words so far ([isFinal] when the
  /// user stopped talking), [onDone] when listening ended, [onError] with the
  /// engine's error code.
  Future<void> listen({
    required String language,
    required void Function(String words, bool isFinal) onResult,
    required void Function() onDone,
    required void Function(String error) onError,
  });

  /// Stops and keeps what was heard so far.
  Future<void> stopListening();

  /// Stops and drops what was heard.
  Future<void> cancelListening();

  /// Says [text]. Completes when K finished speaking or was stopped.
  Future<void> speak(String text, {required KVoiceSettings settings});

  Future<void> stopSpeaking();
}

class DeviceVoice implements KVoice {
  final _stt = SpeechToText();
  bool _sttReady = false;
  Map<String, String>? _locales; // normalised tag → engine locale id

  void Function(String)? _onStatus;
  void Function(String)? _onError;

  @override
  Future<bool> initListening() async {
    if (_sttReady) return true;
    try {
      _sttReady = await _stt.initialize(
        onStatus: (s) => _onStatus?.call(s),
        onError: (e) => _onError?.call(e.errorMsg),
      );
      if (_sttReady) {
        _locales = {for (final l in await _stt.locales()) _norm(l.localeId): l.localeId};
      }
    } catch (_) {
      _sttReady = false; // MissingPluginException etc.
    }
    return _sttReady;
  }

  static String _norm(String id) => id.replaceAll('_', '-').toLowerCase();

  @override
  Future<void> listen({
    required String language,
    required void Function(String words, bool isFinal) onResult,
    required void Function() onDone,
    required void Function(String error) onError,
  }) async {
    _onError = onError;
    _onStatus = (s) {
      if (s == SpeechToText.doneStatus || s == SpeechToText.notListeningStatus) onDone();
    };
    try {
      await _stt.listen(
        onResult: (r) => onResult(r.recognizedWords, r.finalResult),
        listenOptions: SpeechListenOptions(
          partialResults: true,
          cancelOnError: true,
          listenFor: const Duration(seconds: 30),
          pauseFor: const Duration(seconds: 3),
          // Null = the device's default language.
          localeId: _locales?[_norm(language)],
        ),
      );
    } catch (e) {
      onError('$e');
    }
  }

  @override
  Future<void> stopListening() async {
    if (_sttReady) await _stt.stop();
  }

  @override
  Future<void> cancelListening() async {
    if (_sttReady) await _stt.cancel();
  }

  @override
  Future<void> speak(String text, {required KVoiceSettings settings}) async {
    await ttsSpeak(text, rate: settings.speed.rate, pitch: settings.pitch.pitch, language: settings.language);
  }

  @override
  Future<void> stopSpeaking() => ttsStop();
}
