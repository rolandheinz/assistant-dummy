// SAMPLE DATA ONLY — mirrors the click dummy so screens look the same.
// Replace with your repositories / API. Field names are suggestions.

import '../widgets/da_components.dart';
import 'acronym.dart';

class Meeting {
  const Meeting({
    required this.id,
    required this.title,
    required this.start,
    required this.end,
    required this.where,
    required this.status,
    this.people = 0,
    this.dayLabel = 'Today',
    this.summary,
    this.decisions = const [],
    this.openQuestions = const [],
    this.transcript = const [],
    this.failReason,
  });

  final String id;
  final String title;
  final DateTime start;
  final DateTime end;
  final String where; // "Video call", "In person", …
  final MeetingStatus status;
  final int people;
  final String dayLabel;
  final String? summary;
  final List<String> decisions;
  final List<String> openQuestions;
  final List<TranscriptLine> transcript;
  final String? failReason;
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

DateTime _t(int dayOffset, int h, int m) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day + dayOffset, h, m);
}

// The sample lists are getters, not top-level finals: hot reload doesn't
// re-run top-level initialisers, so edits here would need a full restart.

/// Today's and tomorrow's calendar (right panel on Chat).
List<Meeting> get upcomingMeetings => [
  Meeting(id: 'm1', title: 'Weekly sync', start: _t(0, 9, 30), end: _t(0, 10, 15), where: 'Video call', people: 5, status: MeetingStatus.transcribed),
  Meeting(id: 'm2', title: '1:1 with Jonas', start: _t(0, 11, 0), end: _t(0, 11, 30), where: 'In person', people: 2, status: MeetingStatus.processing),
  Meeting(id: 'u1', title: 'Design review', start: _t(0, 14, 0), end: _t(0, 15, 0), where: 'Video call', people: 4, status: MeetingStatus.kJoins),
  Meeting(id: 'u2', title: 'Client call: Lindqvist', start: _t(0, 15, 30), end: _t(0, 16, 0), where: 'Video call · External', status: MeetingStatus.notRecorded),
  Meeting(id: 'u3', title: 'Q1 planning', start: _t(0, 16, 0), end: _t(0, 17, 0), where: 'Video call', people: 8, status: MeetingStatus.notRecorded),
  Meeting(id: 'u4', title: 'Team standup', start: _t(1, 9, 0), end: _t(1, 9, 15), where: 'Video call', status: MeetingStatus.kJoins, dayLabel: 'Tomorrow'),
  Meeting(id: 'u5', title: 'Board prep', start: _t(1, 11, 0), end: _t(1, 12, 0), where: 'Video call', status: MeetingStatus.notRecorded, dayLabel: 'Tomorrow'),
];

/// Past meetings (right panel on Meetings).
List<Meeting> get pastMeetings => [
  Meeting(
    id: 'm1', title: 'Weekly sync', start: _t(0, 9, 30), end: _t(0, 10, 15), where: 'Video call', people: 5,
    status: MeetingStatus.transcribed,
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
  Meeting(id: 'm2', title: '1:1 with Jonas', start: _t(0, 11, 0), end: _t(0, 11, 30), where: 'In person', people: 2, status: MeetingStatus.processing),
  Meeting(id: 'm5', title: 'Design review: onboarding', start: _t(-3, 10, 0), end: _t(-3, 11, 0), where: 'Video call', people: 4, status: MeetingStatus.transcribed, dayLabel: 'Fri 4 Dec',
      summary: 'Onboarding v2 is approved with two changes.', decisions: const ['Onboarding v2 ships with the shorter calendar step.']),
  Meeting(id: 'm3', title: 'Hiring sync', start: _t(-3, 15, 0), end: _t(-3, 15, 45), where: 'Video call', status: MeetingStatus.failed, dayLabel: 'Fri 4 Dec',
      failReason: 'The meeting link had expired. Nothing was recorded.'),
  Meeting(id: 'm4', title: 'Coffee chat', start: _t(-4, 10, 0), end: _t(-4, 10, 20), where: 'In person', status: MeetingStatus.notRecorded, dayLabel: 'Thu 3 Dec'),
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
