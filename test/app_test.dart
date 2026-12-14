// Smoke tests: the app starts, sign-in works, every screen builds, and the
// acronym input is parsed as documented. Run with `flutter test`.

import 'package:digital_assistant/app_state.dart';
import 'package:digital_assistant/data/acronym.dart';
import 'package:digital_assistant/data/sample_data.dart';
import 'package:digital_assistant/main.dart';
import 'package:digital_assistant/screens/acronyms_section.dart';
import 'package:digital_assistant/widgets/da_dialogs.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppState> _freshState() async {
  SharedPreferences.setMockInitialValues({});
  return AppState.load();
}

Future<void> _pumpApp(WidgetTester tester, AppState state, {Size size = const Size(1440, 900)}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(DigitalAssistantApp(state: state));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('starts on sign-in and signs in', (tester) async {
    final state = await _freshState();
    await _pumpApp(tester, state);
    expect(find.text('Use your work account.'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(state.signedIn, isTrue);
  });

  for (final (name, size) in const [('desktop', Size(1440, 900)), ('tablet', Size(820, 1180)), ('phone', Size(390, 844))]) {
    testWidgets('every screen builds on $name', (tester) async {
      final state = await _freshState()..signIn();
      await _pumpApp(tester, state, size: size);
      // Collect every layout error on every screen, with the widget that caused it.
      final errors = <String>[];
      final previous = FlutterError.onError;
      FlutterError.onError = (d) {
        final creator = d.informationCollector?.call().map((e) => e.toString()).firstWhere((l) => l.contains('Creator'), orElse: () => '') ?? '';
        errors.add('${state.destination.name}: ${d.exceptionAsString().split('\n').first}\n    $creator');
      };
      for (final d in Destination.values) {
        state.goTo(d);
        await tester.pump(const Duration(milliseconds: 500));
      }
      FlutterError.onError = previous;
      expect(errors, isEmpty, reason: errors.join('\n'));
    });
  }

  testWidgets('Acronyms page opens from the sidebar and shows the examples', (tester) async {
    final state = await _freshState()..signIn();
    await _pumpApp(tester, state);
    await tester.tap(find.text('Acronyms'));
    await tester.pumpAndSettle();
    expect(state.destination, Destination.acronyms);
    expect(find.text('Your acronyms'), findsOneWidget);
    expect(find.text('Pressemitteilung'), findsOneWidget);
  });

  testWidgets('Settings no longer has an Acronyms tab', (tester) async {
    final state = await _freshState()
      ..signIn()
      ..goTo(Destination.settings);
    await _pumpApp(tester, state);
    expect(find.widgetWithText(Tab, 'Acronyms'), findsNothing);
  });

  for (final (name, size, collapse) in const [('desktop', Size(1440, 900), false), ('collapsed sidebar', Size(1440, 900), true), ('phone drawer', Size(390, 844), false)]) {
    testWidgets('sidebar Capture meeting works ($name)', (tester) async {
      final state = await _freshState()
        ..signIn()
        ..goTo(Destination.insights);
      if (collapse) state.toggleSidebar();
      await _pumpApp(tester, state, size: size);
      if (name == 'phone drawer') {
        await tester.tap(find.byTooltip('Open navigation menu'));
        await tester.pumpAndSettle();
      }
      final button = collapse ? find.byIcon(Icons.radio_button_checked_rounded) : find.widgetWithText(OutlinedButton, 'Capture meeting');
      await tester.tap(button.first);
      await tester.pumpAndSettle();
      expect(find.text('Capture a meeting'), findsOneWidget);

      final dialog = find.byType(Dialog);
      final fields = find.descendant(of: dialog, matching: find.byType(TextField));
      await tester.enterText(fields.at(0), 'Client call');
      await tester.enterText(fields.at(1), 'meet.google.com/abc-defg-hij');
      await tester.tap(find.text('Start capturing'));
      // Not pumpAndSettle: the live "Recording" dot pulses forever.
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      expect(state.liveCapture?.title, 'Client call');
      expect(state.destination, Destination.chat);
      expect(find.text('K is joining the meeting'), findsOneWidget);
    });
  }

  testWidgets('dialogs fit on a phone', (tester) async {
    final state = await _freshState()..signIn();
    await _pumpApp(tester, state, size: const Size(390, 844));
    final context = tester.element(find.byType(Scaffold).first);

    showCaptureDialog(context);
    await tester.pumpAndSettle();
    for (final type in ['Google Meet', 'General', 'Secret']) {
      await tester.tap(find.text(type));
      await tester.pumpAndSettle();
    }
    expect(find.text('Password'), findsOneWidget);
    await tester.tap(find.text('Start capturing'));
    await tester.pumpAndSettle();
    expect(find.text('Give the meeting a title.'), findsOneWidget);
    Navigator.of(tester.element(find.text('Capture a meeting'))).pop();
    await tester.pumpAndSettle();

    showAddAcronymsDialog(context, existing: state.acronyms);
    await tester.pumpAndSettle();
    await tester.enterText(find.descendant(of: find.byType(Dialog), matching: find.byType(TextField)).first, 'KW = Kalenderwoche, NEW, OTHER');
    await tester.pumpAndSettle();
    expect(find.text('3 acronyms to add'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('first start loads example acronyms', () async {
    final state = await _freshState();
    expect(state.acronyms, hasLength(sampleAcronyms.length));
  });

  test('acronyms are saved between starts', () async {
    final state = await _freshState();
    state.removeAcronym(state.acronyms.first.id);
    final again = AppState(await SharedPreferences.getInstance());
    expect(again.acronyms, hasLength(sampleAcronyms.length - 1));
  });

  test('parses several acronyms from one field', () {
    final p = parseAcronymInput('KW = Kalenderwoche\nARR: Annual recurring revenue, GTM;  OKR  \n\n');
    expect(p.map((e) => e.acronym), ['KW', 'ARR', 'GTM', 'OKR']);
    expect(p.map((e) => e.meaning), ['Kalenderwoche', 'Annual recurring revenue', '', '']);
  });

  test('cluster key ignores case, spaces and dots', () {
    expect(Acronym.normalize(' k.w. '), Acronym.normalize('KW'));
  });
}
