// Runs before every test file. Loads the real Inter font, so layout tests
// (overflow checks) measure text the way users see it. Without this, Flutter
// tests use a placeholder font where every glyph is 1 em wide, and buttons
// that fit on screen look ~40% too wide.

import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  final inter = FontLoader('Inter');
  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    final bytes = File('assets/fonts/Inter-$weight.ttf').readAsBytesSync();
    inter.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await inter.load();
  await testMain();
}
