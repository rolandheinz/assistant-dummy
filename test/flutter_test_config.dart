// Runs before every test file. Turns orb animation off, swaps in a fake
// voice and loads the real Inter font, so layout tests
// (overflow checks) measure text the way users see it. Without this, Flutter
// tests use a placeholder font where every glyph is 1 em wide, and buttons
// that fit on screen look ~40% too wide.

import 'dart:async';
import 'dart:io';

import 'package:digital_assistant/orb/k_orb.dart';
import 'package:digital_assistant/voice/k_voice.dart';
import 'package:flutter/services.dart';

import 'fake_voice.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  final inter = FontLoader('Inter');
  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    final bytes = File('assets/fonts/Inter-$weight.ttf').readAsBytesSync();
    inter.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await inter.load();
  // Orbs paint one still frame: an endless animation never lets
  // pumpAndSettle finish. And no speech plugins in tests.
  KOrb.animationsEnabled = false;
  KVoice.instance = FakeVoice();
  await testMain();
}
