// Smoke tests: the app starts, sign-in works, every screen builds, and the
// acronym input is parsed as documented. Run with `flutter test`.

import 'package:digital_assistant/app_state.dart';
import 'package:digital_assistant/data/acronym.dart';
import 'package:digital_assistant/data/meeting_search.dart';
import 'package:digital_assistant/data/sample_data.dart';
import 'package:digital_assistant/main.dart';
import 'package:digital_assistant/orb/k_orb.dart';
import 'package:digital_assistant/orb/orb_style.dart';
import 'package:digital_assistant/data/company_users.dart';
import 'package:digital_assistant/screens/dictionary_screen.dart';
import 'package:digital_assistant/theme/da_tokens.dart';
import 'package:digital_assistant/widgets/da_chat.dart';
import 'package:digital_assistant/widgets/da_dialogs.dart';
import 'package:digital_assistant/widgets/da_meeting_chat.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A fresh start. The tour runs after the first sign-in only if [tour] is set.
Future<AppState> _freshState({bool tour = false}) async {
  SharedPreferences.setMockInitialValues({'da.tourSeen': !tour});
  return AppState.load();
}

/// Opens the profile menu (sidebar, bottom) and taps [item].
Future<void> _fromProfileMenu(WidgetTester tester, String item) async {
  await tester.tap(find.text('Mara Köhler').first);
  await tester.pumpAndSettle();
  await tester.tap(find.text(item));
  await tester.pumpAndSettle();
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

    // K's orb on the sign-in page: greets, listens while you type, thinks while signing in.
    KOrb orb() => tester.widget<KOrb>(find.byType(KOrb));
    expect(orb().mode, OrbMode.speaking);
    await tester.pump(const Duration(seconds: 2));
    expect(orb().mode, OrbMode.idle);
    await tester.tap(find.byType(TextField).first);
    await tester.pump();
    expect(orb().mode, OrbMode.listening);

    await tester.tap(find.widgetWithText(FButton, 'Sign in'));
    await tester.pump();
    expect(orb().mode, OrbMode.thinking);
    expect(find.text('Signing in…'), findsOneWidget);
    expect(state.signedIn, isFalse);
    await tester.pump(const Duration(seconds: 1));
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

  testWidgets('Dictionary page opens from the sidebar and shows the examples', (tester) async {
    final state = await _freshState()..signIn();
    await _pumpApp(tester, state);
    expect(find.text('Acronyms'), findsNothing, reason: 'renamed to Dictionary');
    await tester.tap(find.text('Dictionary'));
    await tester.pumpAndSettle();
    expect(state.destination, Destination.dictionary);
    expect(find.text('Your acronyms'), findsOneWidget);
    expect(find.text('Pressemitteilung'), findsOneWidget);
  });

  testWidgets('Capture meeting appears once per screen (in the sidebar)', (tester) async {
    final state = await _freshState()..signIn();
    await _pumpApp(tester, state);
    for (final d in Destination.values) {
      state.goTo(d);
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Capture meeting'), findsOneWidget, reason: 'screen $d');
    }
  });

  for (final (name, size) in const [('desktop', Size(1440, 900)), ('phone', Size(390, 844))]) {
    testWidgets('the Digital Assistant wordmark goes to Chat ($name)', (tester) async {
      final state = await _freshState()
        ..signIn()
        ..goTo(Destination.dictionary);
      await _pumpApp(tester, state, size: size);
      await tester.tap(find.text('Digital Assistant').first); // sidebar, or the app bar on phones
      await tester.pumpAndSettle();
      expect(state.destination, Destination.chat);
    });
  }

  testWidgets('sidebar order: Chat, Meetings, Dictionary, Data Insights, Your K (last); Search is in the profile menu', (tester) async {
    final state = await _freshState()..signIn();
    await _pumpApp(tester, state);
    final labels = ['Chat', 'Meetings', 'Dictionary', 'Data Insights', 'Your K'];
    final ys = [for (final l in labels) tester.getTopLeft(find.text(l).first).dy];
    expect(ys, orderedEquals([...ys]..sort()), reason: 'expected order: ${labels.join(', ')}');
    expect(find.text('Search meetings'), findsNothing);

    await tester.tap(find.text('Mara Köhler').first);
    await tester.pumpAndSettle();
    final menu = ['Search meetings', 'Transcript status', 'Settings', 'User management', 'Golden meeting rules', 'Help', 'Legal', 'Sign out'];
    final my = [for (final l in menu) tester.getTopLeft(find.text(l)).dy];
    expect(my, orderedEquals([...my]..sort()), reason: 'expected menu order: ${menu.join(', ')}');
  });

  testWidgets('Transcript status: counts, needs attention, open a recap, try a failed one again', (tester) async {
    final state = await _freshState()..signIn();
    await _pumpApp(tester, state);
    await _fromProfileMenu(tester, 'Transcript status');
    expect(state.destination, Destination.transcripts);
    expect(find.text('Hiring sync'), findsOneWidget);
    expect(find.text('The meeting link had expired. Nothing was recorded.'), findsOneWidget);

    await tester.tap(find.text('Needs attention'));
    await tester.pumpAndSettle();
    expect(find.text('Weekly sync'), findsNothing);
    expect(find.text('1:1 with Jonas'), findsOneWidget);

    await tester.tap(find.widgetWithText(FButton, 'Try again'));
    await tester.pumpAndSettle();
    expect(find.textContaining('K is trying “Hiring sync” again'), findsOneWidget);
    expect(find.widgetWithText(FButton, 'Try again'), findsNothing);

    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FButton, 'Open recap').first);
    await tester.pumpAndSettle();
    expect((state.destination, state.meetingId), (Destination.meetings, 'm1'));
  });

  testWidgets('User management: invite, change a role, remove; your own row is fixed', (tester) async {
    final state = await _freshState()..signIn();
    await _pumpApp(tester, state);
    await _fromProfileMenu(tester, 'User management');
    expect(state.destination, Destination.users);
    expect(find.text('6 of 10 seats used · 2 admins'), findsOneWidget);

    await tester.tap(find.widgetWithText(FButton, 'Invite people'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'ana@company.com, not-an-email');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FButton, 'Send 2 invites'));
    await tester.pumpAndSettle();
    expect(find.text('“not-an-email” isn’t an email address.'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'ana@company.com\nben@company.com');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FButton, 'Send 2 invites'));
    await tester.pumpAndSettle();
    expect(find.text('2 invites sent'), findsOneWidget);
    expect(find.text('ana@company.com'), findsOneWidget);
    expect(find.text('8 of 10 seats used · 2 admins'), findsOneWidget);

    // Remove Tom (confirm first).
    await tester.tap(find.bySemanticsLabel('Actions for Tom Berger'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove from company'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FButton, 'Remove'));
    await tester.pumpAndSettle();
    expect(companyUsers.any((u) => u.name == 'Tom Berger'), isFalse);

    // Your own row: no actions, role can't change.
    expect(find.bySemanticsLabel('Actions for Mara Köhler'), findsNothing);
    expect(find.bySemanticsLabel('Role of Mara Köhler'), findsNothing);
  });

  testWidgets('Legal opens from the profile menu, with the open-source licences', (tester) async {
    final state = await _freshState()..signIn();
    await _pumpApp(tester, state);
    await _fromProfileMenu(tester, 'Legal');
    expect(find.text('Imprint'), findsOneWidget);
    expect(find.text('AI notice'), findsOneWidget);
    expect(find.widgetWithText(FButton, 'Open-source licences'), findsOneWidget);
  });

  testWidgets('Ask K opens a small chat window about the meeting, on the Meetings page', (tester) async {
    final state = await _freshState()
      ..signIn()
      ..goTo(Destination.meetings);
    await _pumpApp(tester, state);
    // Bottom-right corner of the meeting details.
    final button = find.widgetWithText(FButton, 'Ask K');
    final corner = tester.getBottomRight(button);
    expect(corner.dx, greaterThan(1440 - DaLayout.sidePanelWidth - 80));
    expect(corner.dy, greaterThan(900 - 80));

    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(state.destination, Destination.meetings, reason: 'stays on the meeting');
    expect(find.textContaining('Ask me anything about Weekly sync'), findsOneWidget);

    await tester.tap(find.text('What was decided?'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    // K's answer in the window (the recap behind it says the same).
    final answer = find.descendant(of: find.byType(DaKMessage), matching: find.textContaining('The free plan stays'));
    expect(answer, findsOneWidget);

    // Close and reopen: the conversation is still there.
    await tester.tap(find.bySemanticsLabel('Close chat'));
    await tester.pumpAndSettle();
    expect(answer, findsNothing);
    await tester.tap(find.widgetWithText(FButton, 'Ask K'));
    await tester.pumpAndSettle();
    expect(answer, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Ask K window fits on a phone', (tester) async {
    final state = await _freshState()
      ..signIn()
      ..goTo(Destination.meetings);
    await _pumpApp(tester, state, size: const Size(390, 844));
    await tester.tap(find.widgetWithText(FButton, 'Ask K'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Any open questions?'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.descendant(of: find.byType(DaKMessage), matching: find.textContaining('research tool budget')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Ask K only shows for meetings with a transcript', (tester) async {
    final state = await _freshState()
      ..signIn()
      ..goTo(Destination.meetings);
    await _pumpApp(tester, state);
    expect(find.widgetWithText(FButton, 'Ask K'), findsOneWidget); // Weekly sync, transcribed
    await tester.tap(find.text('Hiring sync')); // failed
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FButton, 'Ask K'), findsNothing);
  });

  test('meeting answers come from that meeting only', () {
    final m = pastMeetings.firstWhere((m) => m.id == 'm1');
    expect(meetingReply(m, 'Summarise this meeting'), m.summary);
    expect(meetingReply(m, 'Any open questions?'), contains('research tool budget'));
    expect(meetingReply(m, 'What did Priya say about the free plan?'), contains('Priya Nair'));
    expect(meetingReply(m, 'What about the weather?'), contains("couldn't find that"));
  });

  testWidgets('recap shows type badge, quality, participants and tags', (tester) async {
    final state = await _freshState()
      ..signIn()
      ..goTo(Destination.meetings);
    await _pumpApp(tester, state);
    final recap = find.byType(FCard);
    // Weekly sync: Google Meet (amber), 5 of 6 criteria, 5 people, 2 tags.
    expect(find.descendant(of: recap, matching: find.text('Google Meet')), findsOneWidget);
    expect(find.descendant(of: recap, matching: find.text('Good · 5/6')), findsOneWidget);
    expect(find.text('PARTICIPANTS (5)'), findsOneWidget);
    expect(find.descendant(of: recap, matching: find.text('Pricing')), findsOneWidget);

    await tester.tap(find.descendant(of: find.byType(FTabs), matching: find.text('Quality')));
    await tester.pumpAndSettle();
    expect(find.text('Agenda shared'), findsOneWidget);
    expect(find.text('3 of 4 attendees spoke.'), findsOneWidget);

    // Secret meetings get the red badge, in the list and in the recap.
    expect(find.text('Secret'), findsNWidgets(2)); // 1:1 with Jonas, Hiring sync (panel)
    await tester.tap(find.text('Hiring sync'));
    await tester.pumpAndSettle();
    expect(find.descendant(of: recap, matching: find.text('Secret')), findsOneWidget);
    expect(find.descendant(of: find.byType(FTabs), matching: find.text('Quality')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tags can be added and removed, and are saved', (tester) async {
    final state = await _freshState()
      ..signIn()
      ..goTo(Destination.meetings);
    await _pumpApp(tester, state);
    final m = pastMeetings.first;
    await tester.tap(find.widgetWithText(FButton, 'Add tag'));
    await tester.pumpAndSettle();
    await tester.enterText(find.descendant(of: find.byType(FCard), matching: find.byType(TextField)), 'Q1');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(state.tagsFor(m), ['Pricing', 'Launch', 'Q1']);
    expect(state.addTag(m, 'q1'), isFalse); // no duplicates, any case

    await tester.tap(find.bySemanticsLabel('Remove tag Pricing'));
    await tester.pumpAndSettle();
    expect(state.tagsFor(m), ['Launch', 'Q1']);
    final again = AppState(await SharedPreferences.getInstance());
    expect(again.tagsFor(m), ['Launch', 'Q1']);
  });

  test('meeting search: words, filters and where it matched', () {
    List<String> ids(MeetingQuery q) => [for (final h in searchMeetings(pastMeetings, q, tagsFor: (m) => m.tags)) h.meeting.id];
    expect(ids(const MeetingQuery()), hasLength(pastMeetings.length));
    // Every word has to match, in any field, any case.
    expect(ids(const MeetingQuery(text: 'FREE plan')), ['m1']);
    expect(ids(const MeetingQuery(text: 'pricing')), containsAll(['m1', 'm6', 'm7']));
    expect(ids(const MeetingQuery(text: 'pricing', type: CaptureType.gmeet)), unorderedEquals(['m1', 'm7']));
    expect(ids(const MeetingQuery(person: 'Erik Lindqvist')), ['m6']);
    expect(ids(const MeetingQuery(tag: 'hiring')), ['m3']);
    expect(ids(const MeetingQuery(type: CaptureType.secret)), unorderedEquals(['m2', 'm3']));
    expect(ids(const MeetingQuery(rating: 'Needs work')), ['m5']);
    expect(ids(const MeetingQuery(when: SearchWhen.today)), unorderedEquals(['m1', 'm2']));
    expect(ids(const MeetingQuery(text: 'nothing like this')), isEmpty);
    // Shows where it matched.
    final hit = searchMeetings(pastMeetings, const MeetingQuery(text: 'single sign-on'), tagsFor: (m) => m.tags).single;
    expect(hit.field, 'Transcript · Sofia Berg, 02:30');
    expect(hit.snippet, contains('Single sign-on'));
    expect(searchMeetings(pastMeetings, const MeetingQuery(text: 'weekly'), tagsFor: (m) => m.tags).single.field, isNull); // title
  });

  testWidgets('Search page: find a meeting and open it on Meetings', (tester) async {
    final state = await _freshState()..signIn();
    await _pumpApp(tester, state);
    await _fromProfileMenu(tester, 'Search meetings');
    expect(state.destination, Destination.search);
    expect(find.text('All past meetings · ${pastMeetings.length} meetings'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'single sign-on');
    await tester.pumpAndSettle();
    expect(find.text('1 meeting'), findsOneWidget);
    expect(find.text('Transcript · Sofia Berg, 02:30'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel(RegExp('^Open Client kickoff')));
    await tester.pumpAndSettle();
    expect(state.destination, Destination.meetings);
    expect(find.descendant(of: find.byType(FCard), matching: find.text('Client kickoff: Lindqvist')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Search page: no results offers to clear', (tester) async {
    final state = await _freshState()
      ..signIn()
      ..goTo(Destination.search);
    await _pumpApp(tester, state, size: const Size(390, 844));
    await tester.enterText(find.byType(TextField).first, 'zebra');
    await tester.pumpAndSettle();
    expect(find.text('No meetings found'), findsOneWidget);
    final clear = find.widgetWithText(FButton, 'Clear search and filters').last;
    await tester.ensureVisible(clear);
    await tester.pumpAndSettle();
    await tester.tap(clear);
    await tester.pumpAndSettle();
    expect(find.text('All past meetings · ${pastMeetings.length} meetings'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('meeting quality: criteria and rating', () {
    final good = pastMeetings.firstWhere((m) => m.id == 'm1');
    final poor = pastMeetings.firstWhere((m) => m.id == 'm5');
    expect(good.quality.map((q) => q.label), ['Agenda shared', 'Started on time', 'Ended on time', 'Decisions made', 'Clear next steps', 'Everyone took part']);
    expect((good.qualityScore, good.qualityRating), (5, 'Good'));
    expect((poor.qualityScore, poor.qualityRating), (1, 'Needs work'));
    expect(pastMeetings.firstWhere((m) => m.id == 'm3').qualityRating, isNull); // failed: no facts
  });

  testWidgets('Settings no longer has an Acronyms tab', (tester) async {
    final state = await _freshState()
      ..signIn()
      ..goTo(Destination.settings);
    await _pumpApp(tester, state);
    expect(find.descendant(of: find.byType(FTabs), matching: find.text('Acronyms')), findsNothing);
  });

  for (final (name, size, collapse) in const [('desktop', Size(1440, 900), false), ('collapsed sidebar', Size(1440, 900), true), ('phone drawer', Size(390, 844), false)]) {
    testWidgets('sidebar Capture meeting works ($name)', (tester) async {
      final state = await _freshState()
        ..signIn()
        ..goTo(Destination.insights);
      if (collapse) state.toggleSidebar();
      await _pumpApp(tester, state, size: size);
      if (name == 'phone drawer') {
        await tester.tap(find.bySemanticsLabel('Open menu'));
        await tester.pumpAndSettle();
      }
      final button = collapse ? find.byIcon(FLucideIcons.circleDot) : find.widgetWithText(FButton, 'Capture meeting');
      await tester.tap(button.first);
      await tester.pumpAndSettle();
      expect(find.text('Capture a meeting'), findsOneWidget);

      final dialog = find.byType(FDialog);
      final fields = find.descendant(of: dialog, matching: find.byType(TextField));
      await tester.enterText(fields.at(0), 'Client call');
      await tester.enterText(fields.at(1), 'meet.google.com/abc-defg-hij');
      await tester.tap(find.text('Start capturing'));
      // Not pumpAndSettle: the live "Recording" dot pulses forever.
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      expect(state.liveCapture?.title, 'Client call');
      expect(state.destination, Destination.meetings);
      expect(find.text('K is joining the meeting'), findsOneWidget);
      expect(find.text('LIVE TRANSCRIPT'), findsOneWidget);
      state.signOut(); // ends the capture and its timers
      await tester.pumpAndSettle();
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
    await tester.enterText(find.descendant(of: find.byType(FDialog), matching: find.byType(TextField)).first, 'KW = Kalenderwoche, NEW, OTHER');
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

  test('parses Acronym / Meaning / Language / Context per line', () {
    final p = parseAcronymInput('KW / Kalenderwoche / German / Planning, e.g. KW 48\n'
        'P/L | Profit and loss | en\n'
        'CA\tChiffre d’affaires\tFrançais\tFinance\n'
        'XY / Something / Klingon');
    expect(p.map((e) => e.acronym), ['KW', 'P/L', 'CA', 'XY']);
    expect(p.map((e) => e.meaning), ['Kalenderwoche', 'Profit and loss', 'Chiffre d’affaires', 'Something']);
    expect(p.map((e) => e.language), ['de', 'en', 'fr', null]);
    expect(p.map((e) => e.context), ['Planning, e.g. KW 48', null, 'Finance', null]);
    expect(p.last.unknownLanguage, 'Klingon');
  });

  testWidgets('add dialog takes language and context per line', (tester) async {
    final state = await _freshState()
      ..signIn()
      ..goTo(Destination.dictionary);
    await _pumpApp(tester, state);
    final context = tester.element(find.text('Your acronyms'));
    final result = showAddAcronymsDialog(context, existing: state.acronyms);
    await tester.pumpAndSettle();
    final field = find.descendant(of: find.byType(FDialog), matching: find.byType(TextField)).first;
    await tester.enterText(field, 'SLA / Service level agreement / English / Support contracts\nBAföG / Bundesausbildungsförderungsgesetz / de');
    await tester.pumpAndSettle();
    expect(find.text('2 acronyms to add'), findsOneWidget);
    await tester.tap(find.widgetWithText(FButton, 'Add 2 acronyms'));
    await tester.pumpAndSettle();
    // The second line has no context and the default is empty.
    expect(find.text('Say where these acronyms are used, so K can tell meanings apart.'), findsOneWidget);
    await tester.enterText(find.descendant(of: find.byType(FDialog), matching: find.byType(TextField)).last, 'Student finance');
    await tester.tap(find.widgetWithText(FButton, 'Add 2 acronyms'));
    await tester.pumpAndSettle();
    final added = (await result)!.added;
    expect([for (final a in added) (a.acronym, a.language, a.context)],
        [('SLA', 'en', 'Support contracts'), ('BAföG', 'de', 'Student finance')]);
  });

  test('cluster key ignores case, spaces and dots', () {
    expect(Acronym.normalize(' k.w. '), Acronym.normalize('KW'));
  });
}
