// Live meeting: the transcript while people speak, stopping, the progress bar
// while K prepares the meeting information, and the recap.

import 'package:digital_assistant/app_state.dart';
import 'package:digital_assistant/data/live_meeting.dart';
import 'package:digital_assistant/data/sample_data.dart';
import 'package:digital_assistant/main.dart';
import 'package:digital_assistant/widgets/da_components.dart';
import 'package:digital_assistant/widgets/da_live_meeting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

CaptureSession _session([String title = 'Client call']) => CaptureSession(title, CaptureType.gmeet, link: 'meet.google.com/abc');

Future<(AppState, LiveMeeting)> _capture(WidgetTester tester, {Size size = const Size(1440, 900)}) async {
  SharedPreferences.setMockInitialValues({'da.tourSeen': true});
  final state = (await AppState.load())..signIn();
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(DigitalAssistantApp(state: state));
  await tester.pumpAndSettle();
  final live = state.startCapture(_session());
  state.openMeeting(live.id);
  await tester.pump();
  return (state, live);
}

/// Time passes in small steps, so timers and frames run as in the app.
Future<void> _wait(WidgetTester tester, Duration d) async {
  for (var t = Duration.zero; t < d; t += const Duration(milliseconds: 200)) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

/// Ends the capture, its timers and the live dot.
Future<void> _end(WidgetTester tester, AppState state) async {
  expect(tester.takeException(), isNull);
  state.signOut();
  await _wait(tester, const Duration(seconds: 6)); // toasts
}

void main() {
  for (final (name, size) in const [('desktop', Size(1440, 900)), ('tablet', Size(820, 1180)), ('phone', Size(390, 844)), ('small phone', Size(360, 640))]) {
    testWidgets('live transcript → stop → progress bar → recap ($name)', (tester) async {
      final (state, live) = await _capture(tester, size: size);
      expect(find.text('What people say appears here.'), findsOneWidget);
      expect(find.text('Recording'), findsWidgets);

      // The words appear while they are being said.
      await _wait(tester, const Duration(seconds: 3));
      expect(live.speaker, 'Mara Köhler');
      expect(find.text('Mara Köhler is speaking'), findsOneWidget);
      final early = live.lines.single.text;
      await _wait(tester, const Duration(seconds: 1));
      expect(live.lines.first.text.length, greaterThan(early.length));
      await _wait(tester, const Duration(seconds: 14));
      expect(live.lines.length, greaterThan(2));
      expect(tester.takeException(), isNull);

      // Stopping: the transcript stays, the progress bar runs through the steps.
      await tester.ensureVisible(find.text('Stop capturing'));
      await tester.tap(find.text('Stop capturing'));
      await tester.pump();
      expect(state.liveCapture, isNull);
      expect(find.byType(DaLiveTranscript), findsNothing);
      expect(find.text('K is preparing the meeting information'), findsOneWidget);
      expect(find.text('TRANSCRIPT SO FAR'), findsOneWidget);
      final said = live.lines.length;
      await _wait(tester, const Duration(seconds: 5));
      expect(live.progress, inExclusiveRange(0.3, 0.6));
      expect(tester.widget<DaProgress>(find.byType(DaProgress)).value, live.progress);
      expect(live.step, PrepareStep.summary);
      expect(live.lines.length, said, reason: 'nothing is written down after stopping');

      await _wait(tester, const Duration(seconds: 8));
      expect(live.phase, LivePhase.ready);
      expect(find.text('K is preparing the meeting information'), findsNothing);
      expect(find.textContaining('Six of eight test users'), findsOneWidget);
      // The user is looking at it, so no extra message.
      expect(find.textContaining('is ready'), findsNothing);
      await _end(tester, state);
    });
  }

  testWidgets('Resume takes back a stop', (tester) async {
    final (state, live) = await _capture(tester);
    await _wait(tester, const Duration(seconds: 4));
    await tester.tap(find.text('Stop capturing'));
    await _wait(tester, const Duration(seconds: 1));
    final before = live.lines.last.text;
    await tester.tap(find.text('Resume'));
    await _wait(tester, const Duration(seconds: 2));
    expect(state.liveCapture, live);
    expect(live.lines.first.text.length, greaterThan(before.length));
    expect(find.byType(DaLiveTranscript), findsOneWidget);
    await _end(tester, state);
  });

  testWidgets('elsewhere: the calendar tile shows it, and a toast says when the recap is ready', (tester) async {
    final (state, live) = await _capture(tester);
    state.goTo(Destination.chat);
    await _wait(tester, const Duration(seconds: 4));
    expect(find.textContaining('Mara: '), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Open the live transcript of Client call'));
    await tester.pump();
    expect(state.destination, Destination.meetings);
    state.goTo(Destination.chat);
    await tester.pump();

    await tester.tap(find.text('Stop capturing'));
    await _wait(tester, const Duration(seconds: 2));
    expect(find.text('Finishing the transcript'), findsOneWidget);
    await _wait(tester, const Duration(seconds: 11));
    expect(find.text('The recap of “Client call” is ready'), findsOneWidget);
    await tester.tap(find.text('Open recap'));
    await _wait(tester, const Duration(seconds: 1));
    expect(state.destination, Destination.meetings);
    expect(state.meetingId, live.id);
    await _end(tester, state);
  });

  testWidgets('scrolling up pauses following; Jump to latest resumes it', (tester) async {
    final (state, live) = await _capture(tester);
    await _wait(tester, const Duration(seconds: 60));
    expect(live.lines.length, greaterThan(10));
    final list = find.descendant(of: find.byType(DaLiveTranscript), matching: find.byType(Scrollable));
    ScrollPosition pos() => tester.state<ScrollableState>(list.first).position;
    expect(pos().extentAfter, lessThan(1));
    await tester.drag(list.first, const Offset(0, 200));
    await _wait(tester, const Duration(seconds: 2));
    expect(pos().extentAfter, greaterThan(100));
    await tester.tap(find.text('Jump to latest'));
    await _wait(tester, const Duration(seconds: 1));
    expect(pos().extentAfter, lessThan(1));
    expect(find.text('Jump to latest'), findsNothing);
    await _end(tester, state);
  });

  testWidgets('K is in one meeting at a time', (tester) async {
    final (state, live) = await _capture(tester);
    await tester.tap(find.widgetWithText(FButton, 'Capture meeting'));
    await _wait(tester, const Duration(seconds: 1));
    expect(find.text('Capture a meeting'), findsNothing);
    expect(find.textContaining('K is still in “Client call”'), findsOneWidget);
    expect(state.captures, [live]);
    await _end(tester, state);
  });

  testWidgets('the recap holds only what was said; stopping at once is fine', (tester) async {
    final live = LiveMeeting(_session());
    expect(live.meeting.status, MeetingStatus.recording);
    live.stop();
    expect(live.meeting.status, MeetingStatus.processing);
    await tester.pump(const Duration(seconds: 13));
    final empty = live.meeting;
    expect(empty.status, MeetingStatus.transcribed);
    expect(empty.summary, contains('nothing to summarise'));
    expect(empty.actions, isEmpty);
    expect(empty.qualityRating, isNull);
    live.dispose();

    final full = LiveMeeting(_session());
    await tester.pump(const Duration(minutes: 3));
    full.stop();
    await tester.pump(const Duration(seconds: 13));
    expect(full.meeting.transcript, hasLength(sampleConversation.length));
    expect(full.meeting.decisions, hasLength(2));
    expect(full.meeting.actions, hasLength(3));
    full.meeting.actions.first.done = true;
    expect(full.meeting.actions.first.done, isTrue, reason: 'ticking an item sticks');
    full.dispose();
  });

  test('clock', () {
    expect(LiveMeeting.clock(const Duration(seconds: 65)), '01:05');
    expect(LiveMeeting.clock(const Duration(hours: 1, minutes: 2, seconds: 3)), '1:02:03');
  });
}
