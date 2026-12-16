// The product tour: runs after the first sign-in, points at real UI on every
// screen size, can be skipped, and starts again from Help.

import 'package:digital_assistant/app_state.dart';
import 'package:digital_assistant/main.dart';
import 'package:digital_assistant/orb/orb_style.dart';
import 'package:digital_assistant/tour/tour_steps.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppState> _pump(WidgetTester tester, {Size size = const Size(1440, 900), bool seen = false}) async {
  SharedPreferences.setMockInitialValues({'da.tourSeen': seen});
  final state = await AppState.load();
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  state.signIn();
  await tester.pumpWidget(DigitalAssistantApp(state: state));
  await tester.pumpAndSettle();
  return state;
}

Future<void> _press(WidgetTester tester, String label) async {
  await tester.tap(find.widgetWithText(FButton, label));
  await tester.pumpAndSettle();
}

void main() {
  for (final (name, size) in const [('desktop', Size(1440, 900)), ('tablet', Size(820, 1180)), ('phone', Size(390, 844)), ('small phone', Size(360, 640))]) {
    testWidgets('walks through every stop on $name', (tester) async {
      final state = await _pump(tester, size: size);
      expect(find.text(tourSteps.first.title), findsOneWidget);
      await _press(tester, 'Show me around');

      for (var i = 1; i < tourSteps.length - 1; i++) {
        final step = tourSteps[i];
        expect(state.tourStep, i);
        final target = TourTarget.rectOf(step.spot!);
        expect(target, isNotNull, reason: '"${step.title}" has no target');
        final screen = Offset.zero & size;
        expect(screen.contains(target!.center), isTrue, reason: '"${step.title}" points off screen: $target');
        // The card is on screen and doesn't cover what it points at.
        final next = tester.getRect(find.widgetWithText(FButton, 'Next'));
        final title = tester.getRect(find.text(step.title).last);
        expect(screen.contains(next.bottomRight) && screen.contains(title.topLeft), isTrue, reason: step.title);
        expect(target.overlaps(title.expandToInclude(next)), isFalse, reason: '"${step.title}" covers its target');
        if (size.width >= 760) expect(state.destination, step.destination);
        await _press(tester, 'Next');
      }

      expect(find.text(tourSteps.last.title), findsOneWidget);
      await _press(tester, 'Start');
      expect((state.tourStep, state.destination), (null, Destination.chat));
      expect(tester.state<ScaffoldState>(find.byType(Scaffold).first).isDrawerOpen, isFalse);
      expect((await AppState.load()..signIn()).tourStep, isNull, reason: 'it only starts by itself once');
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('skip ends it; Help starts it again', (tester) async {
    final state = await _pump(tester);
    await _press(tester, 'Not now');
    expect(state.tourStep, isNull);

    await tester.tap(find.text('Mara Köhler').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Help'));
    await tester.pumpAndSettle();
    await _press(tester, 'Take the tour');
    expect(state.tourStep, 0);
    expect(find.text('How transcription works'), findsNothing, reason: 'the dialog closes');
  });

  testWidgets('people who have seen it go straight to Chat', (tester) async {
    expect((await _pump(tester, seen: true)).tourStep, isNull);
  });

  testWidgets('keyboard: Enter and arrows move, Tab stays in the card, Esc skips', (tester) async {
    final state = await _pump(tester);
    Future<void> key(LogicalKeyboardKey k) async {
      await tester.sendKeyEvent(k);
      await tester.pumpAndSettle();
    }

    await key(LogicalKeyboardKey.enter);
    expect(state.tourStep, 1);
    await key(LogicalKeyboardKey.arrowRight);
    expect(state.tourStep, 2);
    await key(LogicalKeyboardKey.arrowLeft);
    expect(state.tourStep, 1);
    for (var i = 0; i < 5; i++) {
      await key(LogicalKeyboardKey.tab);
      expect(find.ancestor(of: find.byElementPredicate((e) => e == primaryFocus!.context), matching: find.byType(DigitalAssistantApp)), findsOneWidget);
      expect(primaryFocus!.ancestors.any((n) => n.debugLabel == 'tour'), isTrue, reason: 'focus left the tour');
    }
    await key(LogicalKeyboardKey.escape);
    expect(state.tourStep, isNull);
  });

  testWidgets('the app behind takes no clicks; the colour step changes K', (tester) async {
    final state = await _pump(tester);
    await _press(tester, 'Show me around');
    await tester.tap(find.text('Dictionary'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect((state.tourStep, state.destination), (1, Destination.chat));

    state.showTourStep(tourSteps.indexWhere((s) => s.pickColour), page: Destination.customization);
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Mint and sky').last);
    await tester.pumpAndSettle();
    expect(state.kPalette.label, 'Mint and sky');
    expect(OrbPalette.all[state.kPaletteIndex], state.kPalette);
  });
}
