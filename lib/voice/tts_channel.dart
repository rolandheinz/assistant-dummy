// Text-to-speech through the native side (macOS: AVSpeechSynthesizer in
// macos/Runner/MainFlutterWindow.swift). Other platforms without the
// channel stay silent; K's answer is still shown.
// TODO(platforms): for iOS/Android add the same channel (or use flutter_tts,
// which needs CocoaPods on Apple platforms).

import 'package:flutter/services.dart';

const _channel = MethodChannel('digital_assistant/tts');

/// Completes when the voice finished or was stopped.
Future<void> ttsSpeak(String text, {required double rate, required double pitch, required String language}) async {
  try {
    await _channel.invokeMethod<void>('speak', {'text': text, 'rate': rate, 'pitch': pitch, 'language': language});
  } on MissingPluginException {
    // No native voice on this platform.
  } on PlatformException {
    // Voice failed; the answer is still on screen.
  }
}

Future<void> ttsStop() async {
  try {
    await _channel.invokeMethod<void>('stop');
  } on MissingPluginException {
    // Nothing to stop.
  } on PlatformException {
    // Ignore.
  }
}
