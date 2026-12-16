// K's orb, unlockable orbs, Your K → Appearance / Voice, and Talk to K.
// Run with `flutter test`. Orbs are still and the voice is a fake here
// (see flutter_test_config.dart).

import 'dart:ui' as ui;

import 'package:digital_assistant/app_state.dart';
import 'package:digital_assistant/data/acronym.dart';
import 'package:digital_assistant/main.dart';
import 'package:digital_assistant/orb/orb_challenges.dart';
import 'package:digital_assistant/orb/orb_motion.dart';
import 'package:digital_assistant/orb/orb_painter.dart';
import 'package:digital_assistant/orb/orb_style.dart';
import 'package:digital_assistant/theme/da_accent.dart';
import 'package:digital_assistant/theme/da_tokens.dart';
import 'package:digital_assistant/voice/k_talk_controller.dart';
import 'package:digital_assistant/voice/k_voice.dart';
import 'package:digital_assistant/widgets/da_chat.dart';
import 'package:digital_assistant/widgets/da_components.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_voice.dart';

Future<AppState> _freshState([Map<String, Object> prefs = const {}]) async {
  SharedPreferences.setMockInitialValues({'da.tourSeen': true, ...prefs});
  return AppState.load();
}

Future<void> _pumpApp(WidgetTester tester, AppState state, {Size size = const Size(1440, 900)}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(DigitalAssistantApp(state: state));
  await tester.pumpAndSettle();
}

Acronym _mine(int i) => Acronym(id: 'mine-$i', acronym: 'X$i', meaning: 'Meaning $i', language: 'en', context: 'Test', createdAt: DateTime(2026, 12, 1));

/// Lets K think and say its whole answer.
Future<void> _waitForAnswer(WidgetTester tester) async {
  for (var i = 0; i < 60; i++) {
    await tester.pump(const Duration(milliseconds: 250));
  }
}

void main() {
  test('the app has the 15 chosen looks in 4 families', () {
    expect(OrbLook.values.map((l) => l.name), [
      'aurora', 'nebula', // Aurora
      'liquid', 'mercury', 'twin', 'jelly', // Liquid
      'spectrum', 'halo', 'dots', 'pills', // Spectrum
      'silk', 'wave', 'ripple', 'gyro', 'mochi', // Explorations: first 4 + Mochi
    ]);
    expect(OrbFamily.explorations.looks.length, 5);
    expect(OrbLook.nebula.shortLabel, 'Nebula');
  });

  test('every look draws every state, big and small, with every palette', () async {
    for (final look in OrbLook.values) {
      for (final mode in OrbMode.values) {
        for (final palette in OrbPalette.all) {
          final m = OrbMotion()..warmUp(mode, 0.55);
          final (a, b) = palette.colorsFor(look);
          for (final size in const [24.0, 320.0]) {
            final rec = ui.PictureRecorder();
            OrbRenderer().paint(Canvas(rec), Size(size, size), m, look, a, b);
            rec.endRecording().dispose();
          }
        }
      }
    }
  });

  test('motion follows the state: thinking spins, listening flows inward', () {
    final m = OrbMotion()..warmUp(OrbMode.thinking, 0.5);
    expect(m.th, greaterThan(0.9));
    final l = OrbMotion()..warmUp(OrbMode.listening, 0.5);
    expect(l.dir, lessThan(0));
    // Reduce motion slows things down.
    final calm = OrbMotion(), normal = OrbMotion();
    for (var i = 0; i < 60; i++) {
      calm.step(0.05, OrbMode.speaking, 0.5, true);
      normal.step(0.05, OrbMode.speaking, 0.5, false);
    }
    expect(calm.ph, lessThan(normal.ph));
  });

  test('three looks are locked, with progress from the sample data', () async {
    final state = await _freshState();
    expect([for (final l in OrbLook.values) if (!state.isUnlocked(l)) l], [OrbLook.nebula, OrbLook.mercury, OrbLook.gyro]);
    expect(state.progressOf(OrbChallenge.agendaStreak), 1); // Weekly sync had one, the design review didn't
    expect(state.progressOf(OrbChallenge.goodMeetings), 2); // Weekly sync, Lindqvist kickoff
    expect(state.progressOf(OrbChallenge.wordCollector), 0); // examples don't count
    state.kLook = OrbLook.gyro;
    expect(state.kLook, OrbLook.fallback, reason: 'a locked look can’t be picked');
  });

  testWidgets('teaching K 5 acronyms unlocks Gyro, with a toast, for good', (tester) async {
    final state = await _freshState()..signIn();
    await _pumpApp(tester, state);
    state.saveAcronyms([for (var i = 0; i < 4; i++) _mine(i)]);
    await tester.pumpAndSettle();
    expect(state.isUnlocked(OrbLook.gyro), isFalse);
    state.saveAcronym(_mine(4));
    await tester.pumpAndSettle();
    expect(state.isUnlocked(OrbLook.gyro), isTrue);
    expect(find.text('New orb unlocked: Gyro'), findsOneWidget);

    await tester.tap(find.widgetWithText(FButton, 'Use it'));
    await tester.pumpAndSettle();
    expect(state.kLook, OrbLook.gyro);
    expect(state.destination, Destination.customization);

    // Deleting acronyms later doesn't lock it again, and it's saved.
    state.removeAcronym('mine-0');
    final again = await AppState.load();
    expect(again.isUnlocked(OrbLook.gyro), isTrue);
    expect(again.kLook, OrbLook.gyro);
  });

  testWidgets('Your K → Appearance: pick a style and colours; locked styles explain themselves', (tester) async {
    final state = await _freshState()
      ..signIn()
      ..goTo(Destination.customization);
    await _pumpApp(tester, state);
    expect(find.text('Orbs to unlock'), findsOneWidget);
    expect(find.text('1 of 10 meetings in a row with an agenda'), findsOneWidget);

    await tester.ensureVisible(find.text('Liquid').first);
    await tester.tap(find.text('Liquid').first);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.bySemanticsLabel(RegExp(r'^Liquid Twin\.')));
    await tester.tap(find.bySemanticsLabel(RegExp(r'^Liquid Twin\.')));
    await tester.pumpAndSettle();
    expect(state.kLook, OrbLook.twin);

    await tester.tap(find.bySemanticsLabel(RegExp(r'^Liquid Mercury, locked')));
    await tester.pumpAndSettle();
    expect(state.kLook, OrbLook.twin);
    expect(find.textContaining('Mercury unlocks when you have 3 meetings rated Good'), findsOneWidget);

    await tester.ensureVisible(find.bySemanticsLabel('Ice and indigo'));
    await tester.tap(find.bySemanticsLabel('Ice and indigo'));
    await tester.pumpAndSettle();
    expect(state.kPalette.label, 'Ice and indigo');

    await tester.ensureVisible(find.text('Lively'));
    await tester.tap(find.text('Lively'));
    await tester.pumpAndSettle();
    expect(state.kEnergy, OrbEnergy.lively.value);

    final saved = await AppState.load();
    expect((saved.kLook, saved.kPaletteIndex, saved.kEnergy), (OrbLook.twin, 5, OrbEnergy.lively.value));
  });

  test('app accent from the orb is readable for every style, colour and theme', () {
    for (final look in OrbLook.values) {
      for (final palette in OrbPalette.all) {
        final (a, b) = palette.colorsFor(look);
        final seed = DaAccent.seed(a, b);
        for (final (base, brightness) in [(DaColors.light, Brightness.light), (DaColors.dark, Brightness.dark)]) {
          final c = DaAccent.apply(base, seed, brightness);
          final what = '${look.name} / ${palette.label} / ${brightness.name}';
          expect(DaAccent.contrast(c.onPrimary, c.primary), greaterThanOrEqualTo(4.5), reason: 'label on button: $what');
          for (final s in [base.bgPage, base.bgRaised, base.bgSunken]) {
            expect(DaAccent.contrast(c.primary, s), greaterThanOrEqualTo(3), reason: 'button vs. surface: $what');
          }
          expect(c.focus, c.primary);
          expect((c.textPrimary, c.error, c.bgPage), (base.textPrimary, base.error, base.bgPage), reason: 'only the accent changes');
        }
      }
    }
  });

  test('each colour pair is offered once; Original colours only when it is new', () {
    for (final look in OrbLook.values) {
      final pairs = [for (final i in OrbPalette.choicesFor(look)) OrbPalette.all[i].colorsFor(look)];
      expect(pairs.toSet().length, pairs.length, reason: look.name);
    }
    expect(OrbPalette.sameAs(OrbLook.aurora), 2); // Violet and pink
    expect(OrbPalette.choicesFor(OrbLook.jelly).first, 0); // its own pink and violet
  });

  testWidgets('dark by default, an old System setting becomes Dark, Settings offers only Light and Dark', (tester) async {
    expect((await _freshState()).themeMode, ThemeMode.dark);
    expect((await _freshState({'flutter.da.themeMode': 'system'})).themeMode, ThemeMode.dark);
    expect((await _freshState({'flutter.da.themeMode': 'light'})).themeMode, ThemeMode.light);
    final state = await _freshState()
      ..signIn()
      ..goTo(Destination.settings);
    await _pumpApp(tester, state);
    await tester.tap(find.text('Appearance'));
    await tester.pumpAndSettle();
    expect(find.text('Dark'), findsOneWidget);
    expect(find.text('System'), findsNothing);
    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();
    expect((await AppState.load()).themeMode, ThemeMode.light);
  });

  test('app accent keeps away from the status colours', () {
    double gap(Color x, Color y) {
      final d = (HSLColor.fromColor(x).hue - HSLColor.fromColor(y).hue).abs() % 360;
      return d > 180 ? 360 - d : d;
    }

    // Spectrum's amber would look like a warning: the rose is used instead.
    expect(DaAccent.seed(const Color(0xFFFFB86B), const Color(0xFFFF7AB6)), const Color(0xFFFF7AB6));
    // Mochi's lime would turn olive: the teal is used instead.
    expect(DaAccent.seed(OrbLook.mochi.a, OrbLook.mochi.b), OrbLook.mochi.b);
    // Both close to a status colour: the hue is moved away.
    final moved = DaAccent.seed(const Color(0xFFFF4040), const Color(0xFFFFB040));
    for (final status in [DaColors.light.error, DaColors.light.warning]) {
      expect(gap(moved, status), greaterThanOrEqualTo(23.9));
    }
  });

  testWidgets('Your K: Mochi is under Explorations; the app takes K’s colour unless switched off', (tester) async {
    final state = await _freshState()
      ..signIn()
      ..goTo(Destination.customization);
    await _pumpApp(tester, state);
    Color primary() => DaColors.of(tester.element(find.text('Colours'))).primary;
    final aurora = primary();
    expect(Theme.of(tester.element(find.text('Colours'))).brightness, Brightness.dark, reason: 'dark by default');
    expect(state.kPalette.label, 'Amber and rose', reason: 'default palette');
    expect(aurora, isNot(DaColors.dark.primary), reason: 'accent follows the orb by default');
    expect(find.text('Ready-made K'), findsNothing);

    await tester.ensureVisible(find.text('Explorations').first);
    await tester.tap(find.text('Explorations').first);
    await tester.pumpAndSettle();
    final mochi = find.bySemanticsLabel(RegExp(r'^Mochi\.'));
    await tester.ensureVisible(mochi);
    await tester.tap(mochi);
    await tester.pumpAndSettle();
    // As the prototype's "Kurt Mochi": Jelly drawing, Lime and teal, energy 0.9.
    expect((state.kLook, state.kPalette.label, state.kEnergy), (OrbLook.mochi, 'Lime and teal', 0.9));
    expect(primary(), isNot(aurora), reason: 'the accent follows Mochi’s colours');
    final saved = await AppState.load();
    expect((saved.kLook, saved.kPalette.label, saved.kEnergy), (OrbLook.mochi, 'Lime and teal', 0.9));
    // Its colours are offered once, not also as "Original colours".
    expect(find.bySemanticsLabel('Original colours'), findsNothing);
    // Colours can still be changed afterwards.
    await tester.ensureVisible(find.bySemanticsLabel('Amber and rose'));
    await tester.tap(find.bySemanticsLabel('Amber and rose'));
    await tester.pumpAndSettle();
    expect((state.kLook, state.kPalette.label, primary()), (OrbLook.mochi, 'Amber and rose', aurora));

    final toggle = find.descendant(of: find.widgetWithText(DaSwitchRow, 'Use K’s colour in the app'), matching: find.byType(FSwitch));
    await tester.ensureVisible(toggle);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(state.accentFromOrb, isFalse);
    expect(primary(), DaColors.dark.primary);
    expect((await AppState.load()).accentFromOrb, isFalse);
  });

  testWidgets('Your K → Voice: settings are saved and the sample plays', (tester) async {
    final state = await _freshState()
      ..signIn()
      ..goTo(Destination.customization);
    await _pumpApp(tester, state);
    await tester.tap(find.text('Voice'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Faster'));
    await tester.tap(find.text('Lower'));
    await tester.tap(find.byType(FSwitch).first); // Read replies aloud
    await tester.pumpAndSettle();
    expect(state.voiceSettings, (readAloud: false, speed: KVoiceSpeed.faster, pitch: KVoicePitch.lower, language: 'en-GB'));

    final voice = KVoice.instance as FakeVoice..spoken.clear();
    await tester.tap(find.widgetWithText(FButton, 'Play sample'));
    await tester.pumpAndSettle();
    expect(voice.spoken.single, startsWith('Hi, I’m K.'));
    expect((await AppState.load()).voiceSettings.speed, KVoiceSpeed.faster);
  });

  group('talk controller', () {
    late FakeVoice voice;
    late KTalkController talk;
    var readAloud = true;
    setUp(() {
      voice = FakeVoice();
      readAloud = true;
      talk = KTalkController(
        reply: (q) => ('You said $q, and here is a longer answer.', 'K did something'),
        settings: () => (readAloud: readAloud, speed: KVoiceSpeed.normal, pitch: KVoicePitch.natural, language: 'en-GB'),
        voice: voice,
      );
    });
    tearDown(() => talk.dispose());

    testWidgets('listen → think → speak → idle', (tester) async {
      await talk.tapOrb();
      expect(talk.mode, OrbMode.listening);
      voice.hear('hello', done: false);
      expect(talk.you, 'hello');
      voice.hear('hello there');
      expect(talk.mode, OrbMode.thinking);
      await tester.pump(KTalkController.thinkFor);
      expect(talk.mode, OrbMode.speaking);
      expect(voice.spoken.single, 'You said hello there, and here is a longer answer.');
      await tester.pump(KTalkController.perWord * 3);
      expect(talk.kText, 'You said hello');
      await tester.pump(const Duration(seconds: 5));
      expect(talk.mode, OrbMode.idle);
      expect(talk.kText, 'You said hello there, and here is a longer answer.');
      expect(talk.action, 'K did something');
      expect(talk.exchanges.single.question, 'hello there');
    });

    testWidgets('tapping while K speaks stops it and keeps what was said', (tester) async {
      talk.send('hi');
      await tester.pump(KTalkController.thinkFor);
      await tester.pump(KTalkController.perWord * 2);
      await talk.tapOrb();
      expect(talk.mode, OrbMode.idle);
      expect(talk.kText, 'You said …');
      await tester.pump(const Duration(seconds: 5));
      expect(talk.mode, OrbMode.idle, reason: 'old timers do nothing');
    });

    testWidgets('stopping while listening sends what was heard', (tester) async {
      await talk.tapOrb();
      voice.hear('what is on', done: false);
      await talk.tapOrb();
      expect(talk.mode, OrbMode.thinking);
      expect(talk.you, 'what is on');
      await tester.pump(const Duration(seconds: 10));
    });

    testWidgets('silence, errors and no microphone are explained', (tester) async {
      await talk.tapOrb();
      voice.silence();
      expect(talk.mode, OrbMode.idle);
      expect(talk.notice, contains('didn’t catch'));
      await talk.tapOrb();
      voice.fail('not-allowed');
      expect(talk.notice, contains('microphone'));
      voice.canListen = false;
      await talk.tapOrb();
      expect(talk.mode, OrbMode.idle);
      expect(talk.micAvailable, isFalse);
      expect(talk.status, 'Type to talk to K');
    });

    testWidgets('read aloud off: nothing is spoken', (tester) async {
      readAloud = false;
      talk.send('hi');
      await tester.pump(const Duration(seconds: 6));
      expect(voice.spoken, isEmpty);
      expect(talk.mode, OrbMode.idle);
    });
  });

  for (final (name, size) in const [('desktop', Size(1440, 900)), ('phone', Size(390, 844))]) {
    testWidgets('Talk to K from Chat: the answer lands in the chat ($name)', (tester) async {
      final state = await _freshState()..signIn();
      await _pumpApp(tester, state, size: size);
      // One way in: the composer button next to Send (no second one in the header).
      expect(find.widgetWithText(FButton, 'Talk to K'), findsNothing);
      await tester.tap(find.descendant(of: find.byType(DaComposer), matching: find.bySemanticsLabel('Talk to K')));
      await tester.pumpAndSettle();
      expect(find.text('Tap the orb to talk'), findsOneWidget);

      await tester.tap(find.widgetWithText(FButton, 'What do I still need to do?'));
      await _waitForAnswer(tester);
      expect(find.textContaining('Send the revised pricing deck'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.bySemanticsLabel('Close'));
      await tester.pumpAndSettle();
      expect(find.text('Tap the orb to talk'), findsNothing);
      // Question and answer are now part of the chat.
      expect(find.descendant(of: find.byType(DaUserMessage), matching: find.text('What do I still need to do?')), findsOneWidget);
      expect(find.descendant(of: find.byType(DaKMessage), matching: find.textContaining('Send the revised pricing deck')), findsOneWidget);
    });
  }

  testWidgets('Escape closes Talk to K', (tester) async {
    final state = await _freshState()..signIn();
    await _pumpApp(tester, state);
    await tester.tap(find.descendant(of: find.byType(DaComposer), matching: find.bySemanticsLabel('Talk to K')));
    await tester.pumpAndSettle();
    expect(find.text('Tap the orb to talk'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Tap the orb to talk'), findsNothing);
  });
}
