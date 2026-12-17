// SAMPLE DATA ONLY — mirrors the click dummy so screens look the same.
// Replace with your repositories / API. Field names are suggestions.

import '../widgets/da_components.dart';
import 'acronym.dart';

/// How the meeting is held: Google Meet, any other video meeting, or a
/// password-protected (secret) one. Also the choice in "Capture meeting".
enum CaptureType {
  gmeet('Google Meet'),
  general('General'),
  secret('Secret');

  const CaptureType(this.label);
  final String label;
}

/// Someone invited to a meeting.
class Attendee {
  const Attendee(this.name, {this.role, this.external = false, this.attendance = Attendance.attended});
  final String name;

  /// e.g. "Organiser", "Product", "Lindqvist & Co".
  final String? role;
  final bool external;
  final Attendance attendance;

  String get initials => name.split(' ').where((w) => w.isNotEmpty).take(2).map((w) => w[0]).join().toUpperCase();
}

enum Attendance {
  attended('Attended'),
  declined('Declined'),
  noShow("Didn't join"),
  invited('Invited');

  const Attendance(this.label);
  final String label;
}

/// What K knows about how a meeting went. The quality checks are derived from
/// it, see [Meeting.quality]. TODO(backend): calendar + transcript analysis.
class MeetingFacts {
  const MeetingFacts({
    required this.agenda,
    this.lateMinutes = 0,
    this.overrunMinutes = 0,
    required this.speakers,
    required this.ownersAssigned,
  });

  /// An agenda was in the invite or shared before the meeting.
  final bool agenda;
  final int lateMinutes;
  final int overrunMinutes;

  /// How many attendees spoke.
  final int speakers;

  /// Every action item has an owner and a due date.
  final bool ownersAssigned;
}

/// One quality criterion and whether the meeting met it.
typedef QualityCheck = ({String label, bool passed, String detail});

class Meeting {
  const Meeting({
    required this.id,
    required this.title,
    required this.start,
    required this.end,
    required this.where,
    required this.status,
    this.type = CaptureType.general,
    this.attendees = const [],
    this.tags = const [],
    this.facts,
    this.dayLabel = 'Today',
    this.summary,
    this.decisions = const [],
    this.openQuestions = const [],
    this.transcript = const [],
    this._actions,
    this.failReason,
  });

  final String id;
  final String title;
  final DateTime start;
  final DateTime end;
  final String where; // "Video call", "In person", …
  final MeetingStatus status;
  final CaptureType type;
  final List<Attendee> attendees;

  /// Tags the meeting starts with. The user's edits live in AppState.
  final List<String> tags;

  /// Only for meetings K was in (transcribed).
  final MeetingFacts? facts;
  final String dayLabel;
  final String? summary;
  final List<String> decisions;
  final List<String> openQuestions;
  final List<TranscriptLine> transcript;
  final String? failReason;
  final List<ActionItem>? _actions;

  /// Who does what next. The sample meetings share one list ([actionItems]).
  List<ActionItem> get actions => _actions ?? actionItems;

  int get people => attendees.length;
  bool get secret => type == CaptureType.secret;

  /// How good the meeting was, criterion by criterion. Empty without [facts].
  List<QualityCheck> get quality {
    final f = facts;
    if (f == null) return const [];
    final present = attendees.where((a) => a.attendance == Attendance.attended).length;
    return [
      (label: 'Agenda shared', passed: f.agenda, detail: f.agenda ? 'The invite had an agenda.' : 'No agenda in the invite or before the meeting.'),
      (label: 'Started on time', passed: f.lateMinutes <= 5, detail: f.lateMinutes == 0 ? 'Started on time.' : 'Started ${f.lateMinutes} min late${f.lateMinutes <= 5 ? ', within the 5 min allowed' : ''}.'),
      (label: 'Ended on time', passed: f.overrunMinutes <= 5, detail: f.overrunMinutes == 0 ? 'Ended on time.' : 'Ran ${f.overrunMinutes} min over${f.overrunMinutes <= 5 ? ', within the 5 min allowed' : ''}.'),
      (label: 'Decisions made', passed: decisions.isNotEmpty, detail: decisions.isEmpty ? 'No decisions were recorded.' : '${decisions.length} ${decisions.length == 1 ? 'decision' : 'decisions'} recorded.'),
      (label: 'Clear next steps', passed: f.ownersAssigned, detail: f.ownersAssigned ? 'Every action item has an owner and a due date.' : 'Some action items have no owner or due date.'),
      (label: 'Everyone took part', passed: present > 0 && f.speakers >= present, detail: '${f.speakers} of $present attendees spoke.'),
    ];
  }

  /// Passed checks, e.g. 5 (of 6).
  int get qualityScore => quality.where((q) => q.passed).length;

  /// "Good" (5–6 of 6), "Fair" (3–4) or "Needs work" (0–2). Null without facts.
  String? get qualityRating {
    if (facts == null) return null;
    final s = qualityScore, n = quality.length;
    if (s >= n - 1) return 'Good';
    if (s >= n / 2) return 'Fair';
    return 'Needs work';
  }
}

class TranscriptLine {
  const TranscriptLine(this.time, this.speaker, this.text);
  final String time;
  final String speaker;
  final String text;
}

class ActionItem {
  ActionItem(this.title, this.owner, this.due, {this.done = false, this.label = 'Waiting', this.dueToday = false});
  final String title;
  final String owner; // initials
  final String due;
  bool done;
  final String label;
  final bool dueToday;
}

/// One thing someone says in [sampleConversation], and what K takes from it.
typedef SampleLine = ({String speaker, String text, String? note, String? decision, String? question, (String, String, String)? action});

SampleLine _say(String speaker, String text, {String? note, String? decision, String? question, (String, String, String)? action}) =>
    (speaker: speaker, text: text, note: note, decision: decision, question: question, action: action);

/// What people say in a captured meeting (prototype, see live_meeting.dart).
final sampleConversation = <SampleLine>[
  _say('Mara Köhler', 'Thanks for joining. K is taking notes today, so let’s get going. First topic: the onboarding test.'),
  _say('Priya Nair', 'We ran it with eight new users. Six of them finished the setup in under five minutes.',
      note: 'Six of eight test users finished the new onboarding in under five minutes.'),
  _say('Priya Nair', 'The other two got stuck at the calendar step. They didn’t know why we ask for access.',
      note: 'The other two got stuck at the calendar step, because it doesn’t say why access is needed.'),
  _say('Jonas Weber', 'That’s a copy problem. One sentence above the button should fix it.'),
  _say('Mara Köhler', 'Let’s do that. Jonas, can you have the new text ready by Thursday?',
      action: ('Write the new text for the calendar step', 'JW', 'Thursday')),
  _say('Jonas Weber', 'Thursday works. I’ll send it to Priya first.'),
  _say('Tom Berger', 'On the technical side, signing in is about twice as fast since last week’s release.',
      note: 'Signing in is about twice as fast since last week’s release.'),
  _say('Mara Köhler', 'Good. Then we switch it on for all new users on Monday. Is everyone okay with that?',
      decision: 'The new onboarding goes live for all new users on Monday.'),
  _say('Tom Berger', 'Yes. I’d keep the old version for two weeks, in case we need to go back.',
      decision: 'The old version stays available for two weeks.'),
  _say('Priya Nair', 'Who tells the support team? They’ll get the first questions.'),
  _say('Mara Köhler', 'I’ll write to them tomorrow morning.',
      action: ('Tell the support team about the new onboarding', 'MK', 'Tomorrow')),
  _say('Jonas Weber', 'One open point: do we translate it into German now, or after the launch?',
      question: 'Is the onboarding translated into German before or after the launch?'),
  _say('Mara Köhler', 'Let’s look at the first numbers, then decide.'),
  _say('Priya Nair', 'I can share those on Wednesday.', action: ('Share the first onboarding numbers', 'PN', 'Wednesday')),
  _say('Mara Köhler', 'Perfect, that’s everything from my side. Thank you all.'),
];

/// Who is in that meeting.
const sampleCallAttendees = [_mara, _tom, _priya, _jonas];

DateTime _t(int dayOffset, int h, int m) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day + dayOffset, h, m);
}

const _mara = Attendee('Mara Köhler', role: 'Organiser');
const _tom = Attendee('Tom Berger', role: 'Engineering');
const _priya = Attendee('Priya Nair', role: 'Research');
const _jonas = Attendee('Jonas Weber', role: 'Design');
const _lena = Attendee('Lena Fischer', role: 'Sales');

// The sample lists are getters, not top-level finals: hot reload doesn't
// re-run top-level initialisers, so edits here would need a full restart.

/// Today's and tomorrow's calendar (right panel on Chat).
List<Meeting> get upcomingMeetings => [
  Meeting(id: 'm1', title: 'Weekly sync', start: _t(0, 9, 30), end: _t(0, 10, 15), where: 'Video call', type: CaptureType.gmeet, attendees: const [_mara, _tom, _priya, _jonas, _lena], status: MeetingStatus.transcribed),
  Meeting(id: 'm2', title: '1:1 with Jonas', start: _t(0, 11, 0), end: _t(0, 11, 30), where: 'In person', type: CaptureType.secret, attendees: const [_mara, _jonas], tags: const ['1:1'], status: MeetingStatus.processing),
  Meeting(id: 'u1', title: 'Design review', start: _t(0, 14, 0), end: _t(0, 15, 0), where: 'Video call', type: CaptureType.gmeet, attendees: const [_mara, _jonas, _tom, _priya], status: MeetingStatus.kJoins),
  Meeting(id: 'u2', title: 'Client call: Lindqvist', start: _t(0, 15, 30), end: _t(0, 16, 0), where: 'Video call · External', attendees: const [_mara, _lena, Attendee('Erik Lindqvist', role: 'Lindqvist & Co', external: true, attendance: Attendance.invited)], status: MeetingStatus.notRecorded),
  Meeting(id: 'u3', title: 'Q1 planning', start: _t(0, 16, 0), end: _t(0, 17, 0), where: 'Video call', type: CaptureType.gmeet, attendees: const [_mara, _tom, _priya, _jonas, _lena], status: MeetingStatus.notRecorded),
  Meeting(id: 'u4', title: 'Team standup', start: _t(1, 9, 0), end: _t(1, 9, 15), where: 'Video call', type: CaptureType.gmeet, attendees: const [_mara, _tom, _priya, _jonas], status: MeetingStatus.kJoins, dayLabel: 'Tomorrow'),
  Meeting(id: 'u5', title: 'Board prep', start: _t(1, 11, 0), end: _t(1, 12, 0), where: 'Video call', type: CaptureType.secret, attendees: const [_mara, _lena], status: MeetingStatus.notRecorded, dayLabel: 'Tomorrow'),
];

/// Past meetings (right panel on Meetings).
List<Meeting> get pastMeetings => [
  Meeting(
    id: 'm1', title: 'Weekly sync', start: _t(0, 9, 30), end: _t(0, 10, 15), where: 'Video call',
    type: CaptureType.gmeet,
    status: MeetingStatus.transcribed,
    attendees: const [_mara, _tom, _priya, _jonas, Attendee('Lena Fischer', role: 'Sales', attendance: Attendance.declined)],
    tags: const ['Pricing', 'Launch'],
    facts: const MeetingFacts(agenda: true, lateMinutes: 2, overrunMinutes: 0, speakers: 3, ownersAssigned: true),
    summary: 'The team agreed to launch the new pricing page on 1 January and keep the free plan. '
        'Lindqvist & Co want the revised deck before the kickoff. One onboarding copy issue is still open.',
    decisions: const ['The new pricing page goes live on 1 January.', 'The free plan stays, capped at 5 meetings a month.', 'Usability sessions happen in week 51.'],
    openQuestions: const ['Who signs off the research tool budget?'],
    transcript: const [
      TranscriptLine('00:02', 'Mara Köhler', "Let's start with pricing. Are we good for the first of January?"),
      TranscriptLine('00:41', 'Tom Berger', 'Engineering is good. The page is behind a flag, so we can switch it on any time.'),
      TranscriptLine('03:15', 'Priya Nair', 'Do we keep the free plan? Support says it brings most of our sign-ups.'),
      TranscriptLine('04:02', 'Mara Köhler', 'Yes, we keep it, capped at five meetings a month. Decision made.'),
    ],
  ),
  Meeting(id: 'm2', title: '1:1 with Jonas', start: _t(0, 11, 0), end: _t(0, 11, 30), where: 'In person', type: CaptureType.secret, attendees: const [_mara, _jonas], tags: const ['1:1'], status: MeetingStatus.processing),
  Meeting(id: 'm5', title: 'Design review: onboarding', start: _t(-3, 10, 0), end: _t(-3, 11, 0), where: 'Video call', status: MeetingStatus.transcribed, dayLabel: 'Fri 4 Dec',
      attendees: const [_jonas, _mara, _priya, Attendee('Tom Berger', role: 'Engineering', attendance: Attendance.noShow)],
      tags: const ['Onboarding', 'Design'],
      facts: const MeetingFacts(agenda: false, lateMinutes: 10, overrunMinutes: 15, speakers: 2, ownersAssigned: false),
      summary: 'Onboarding v2 is approved with two changes.', decisions: const ['Onboarding v2 ships with the shorter calendar step.']),
  Meeting(id: 'm3', title: 'Hiring sync', start: _t(-3, 15, 0), end: _t(-3, 15, 45), where: 'Video call', type: CaptureType.secret, attendees: const [_mara, _lena], tags: const ['Hiring'], status: MeetingStatus.failed, dayLabel: 'Fri 4 Dec',
      failReason: 'The meeting link had expired. Nothing was recorded.'),
  Meeting(id: 'm4', title: 'Coffee chat', start: _t(-4, 10, 0), end: _t(-4, 10, 20), where: 'In person', attendees: const [_mara, _priya], status: MeetingStatus.notRecorded, dayLabel: 'Thu 3 Dec'),
  Meeting(
    id: 'm6', title: 'Client kickoff: Lindqvist', start: _t(-4, 14, 0), end: _t(-4, 15, 0), where: 'Video call · External', dayLabel: 'Thu 3 Dec',
    status: MeetingStatus.transcribed,
    attendees: const [_mara, _lena, Attendee('Erik Lindqvist', role: 'Lindqvist & Co', external: true), Attendee('Sofia Berg', role: 'Lindqvist & Co', external: true)],
    tags: const ['Client', 'Lindqvist'],
    facts: const MeetingFacts(agenda: true, lateMinutes: 0, overrunMinutes: 10, speakers: 4, ownersAssigned: true),
    summary: 'Lindqvist & Co start with 40 seats in January. They need SSO before the rollout and a revised pricing deck.',
    decisions: const ['Pilot with 40 seats from January.', 'SSO is a must-have for the rollout.'],
    openQuestions: const ['Can we offer a discount for a two-year contract?'],
    transcript: const [
      TranscriptLine('00:05', 'Erik Lindqvist', 'We want to start small, around forty seats, in January.'),
      TranscriptLine('02:30', 'Sofia Berg', 'Single sign-on is a must for our IT team before the rollout.'),
      TranscriptLine('05:12', 'Lena Fischer', "I'll send the revised pricing deck by Friday."),
    ],
  ),
  Meeting(
    id: 'm7', title: 'Team standup', start: _t(-5, 9, 0), end: _t(-5, 9, 15), where: 'Video call', dayLabel: 'Wed 2 Dec',
    type: CaptureType.gmeet,
    status: MeetingStatus.transcribed,
    attendees: const [_mara, _tom, _priya, _jonas],
    tags: const ['Standup'],
    facts: const MeetingFacts(agenda: false, lateMinutes: 3, overrunMinutes: 0, speakers: 4, ownersAssigned: false),
    summary: 'Onboarding copy fix is blocked on design. The pricing flag is ready for testing.',
    transcript: const [
      TranscriptLine('00:10', 'Tom Berger', 'The pricing flag is in staging, ready for testing.'),
      TranscriptLine('01:02', 'Jonas Weber', 'The onboarding copy fix waits for the new illustrations.'),
    ],
  ),
];

/// Shared, mutable prototype state: ticking an item in Meetings changes K's
/// answers in Chat. So this stays a final list; edits to it need a full
/// restart (Shift+R), not just a hot reload.
final List<ActionItem> actionItems = [
  ActionItem('Send the revised pricing deck', 'MK', 'Today, 17:00', label: 'Due today', dueToday: true),
  ActionItem('Share the Q4 roadmap draft', 'MK', 'Fri 11 Dec'),
  ActionItem('Fix onboarding copy on step 2', 'JW', 'Thu 10 Dec', label: 'Not started'),
  ActionItem('Book usability sessions', 'PN', 'Done', done: true),
];

// ---------------------------------------------------------------------------
// Example acronyms (Settings → Acronyms). Shown on first start and via
// "Load examples". Note the clusters: PM, KW and ARR have several meanings.
// ---------------------------------------------------------------------------

List<Acronym> get sampleAcronyms => [
  for (final (i, (acronym, meaning, lang, ctx)) in const <(String, String, String, String)>[
    ('ARR', 'Annual recurring revenue', 'en', 'Finance and sales reporting'),
    ('ARR', 'Accounts receivable reconciliation', 'en', 'Accounting, month-end close'),
    ('KW', 'Kalenderwoche', 'de', 'Calendar week in planning, e.g. “bis KW 48”'),
    ('KW', 'Kilowatt', 'de', 'Facilities and energy reports'),
    ('PM', 'Product manager', 'en', 'Team roles and org charts'),
    ('PM', 'Project manager', 'en', 'Client projects and delivery'),
    ('PM', 'Pressemitteilung', 'de', 'Communications and PR'),
    ('GTM', 'Go-to-market', 'en', 'Launch planning'),
    ('OKR', 'Objectives and key results', 'en', 'Quarterly planning'),
    ('QBR', 'Quarterly business review', 'en', 'Enterprise clients'),
    ('MwSt', 'Mehrwertsteuer', 'de', 'Invoices and pricing'),
    ('CA', 'Chiffre d’affaires', 'fr', 'Revenue in French finance reports'),
  ].indexed)
    Acronym(
      id: 'sample-$i',
      acronym: acronym,
      meaning: meaning,
      language: lang,
      context: ctx,
      createdAt: DateTime(2026, 11, 2 + i * 2),
    ),
];
