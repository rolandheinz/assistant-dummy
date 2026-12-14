// Advanced meeting search: free text plus filters. Pure Dart, no widgets, so
// the backend can replace it with a server-side search with the same inputs.

import '../widgets/da_components.dart' show MeetingStatus;
import 'sample_data.dart';

/// Time range filter, counted back from now.
enum SearchWhen {
  any('Any time', null),
  today('Today', 0),
  week('Last 7 days', 7),
  month('Last 30 days', 30);

  const SearchWhen(this.label, this.days);
  final String label;

  /// Days back from today; null = no limit.
  final int? days;
}

/// What the user searches for. Null filters mean "any".
class MeetingQuery {
  const MeetingQuery({
    this.text = '',
    this.when = SearchWhen.any,
    this.type,
    this.status,
    this.person,
    this.tag,
    this.rating,
  });

  final String text;
  final SearchWhen when;
  final CaptureType? type;
  final MeetingStatus? status;

  /// Attendee name.
  final String? person;
  final String? tag;

  /// "Good", "Fair" or "Needs work" (see [Meeting.qualityRating]).
  final String? rating;

  /// Number of filters set (not counting the text).
  int get filterCount => [when != SearchWhen.any, type != null, status != null, person != null, tag != null, rating != null].where((f) => f).length;

  bool get isEmpty => text.trim().isEmpty && filterCount == 0;

  /// Lower-case words; every word has to match somewhere in the meeting.
  List<String> get words => text.toLowerCase().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
}

/// A meeting that matched, and where the text was found.
class SearchHit {
  const SearchHit(this.meeting, {this.field, this.snippet});
  final Meeting meeting;

  /// Where the first word was found, e.g. "Transcript · Priya Nair, 03:15".
  /// Null when only filters are used or the title matched.
  final String? field;

  /// The text around the match, shortened with "…".
  final String? snippet;
}

/// Searches [meetings] (newest first). [tagsFor] returns the meeting's current
/// tags (the user's edits), see AppState.tagsFor.
List<SearchHit> searchMeetings(List<Meeting> meetings, MeetingQuery q, {required List<String> Function(Meeting) tagsFor, DateTime? now}) {
  final today = _day(now ?? DateTime.now());
  final words = q.words;
  final hits = <SearchHit>[];
  for (final m in meetings) {
    final tags = tagsFor(m);
    if (q.when.days != null && _day(m.start).isBefore(today.subtract(Duration(days: q.when.days!)))) continue;
    if (q.type != null && m.type != q.type) continue;
    if (q.status != null && m.status != q.status) continue;
    if (q.person != null && !m.attendees.any((a) => a.name == q.person)) continue;
    if (q.tag != null && !tags.any((t) => t.toLowerCase() == q.tag!.toLowerCase())) continue;
    if (q.rating != null && m.qualityRating != q.rating) continue;

    // Every searchable piece of text, labelled with where it comes from. The
    // order decides which one is shown on a tie: what was said comes before
    // tags and people (those are on the result already).
    final fields = <(String?, String)>[
      (null, m.title),
      if (m.summary != null) ('Summary', m.summary!),
      for (final d in m.decisions) ('Decision', d),
      for (final o in m.openQuestions) ('Open question', o),
      for (final l in m.transcript) ('Transcript · ${l.speaker}, ${l.time}', '${l.speaker}: ${l.text}'),
      if (m.failReason != null) ('Status', m.failReason!),
      for (final t in tags) ('Tag', t),
      for (final a in m.attendees) ('Participant', [a.name, ?a.role].join(', ')),
      (null, '${m.where} ${m.type.label}'),
    ];
    if (!words.every((w) => fields.any((f) => f.$2.toLowerCase().contains(w)))) continue;
    if (words.isEmpty) {
      hits.add(SearchHit(m));
      continue;
    }
    // Show the field where the most words match (first one wins a tie).
    (String?, String)? best;
    var bestCount = 0;
    for (final f in fields) {
      final n = words.where((w) => f.$2.toLowerCase().contains(w)).length;
      if (n > bestCount) (best, bestCount) = (f, n);
    }
    final b = best!;
    final isTitle = b.$1 == null && b.$2 == m.title;
    hits.add(SearchHit(m, field: isTitle ? null : (b.$1 ?? 'Details'), snippet: isTitle ? null : snippetAround(b.$2, words)));
  }
  hits.sort((a, b) => b.meeting.start.compareTo(a.meeting.start));
  return hits;
}

/// Up to ~[radius] characters before and after the first matching word.
String snippetAround(String text, List<String> words, {int radius = 60}) {
  final lower = text.toLowerCase();
  final at = words.map(lower.indexOf).where((i) => i >= 0).fold<int?>(null, (a, i) => a == null || i < a ? i : a) ?? 0;
  final start = (at - radius).clamp(0, text.length);
  final end = (at + radius * 2).clamp(0, text.length);
  return '${start > 0 ? '…' : ''}${text.substring(start, end).trim()}${end < text.length ? '…' : ''}';
}

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);
