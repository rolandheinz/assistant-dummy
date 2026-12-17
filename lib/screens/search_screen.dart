// Search: advanced search over past meetings (sidebar → Search).
// Free text across titles, recaps, decisions, transcripts, people and tags,
// plus filters. A result opens the meeting on Meetings. HTML: #search.

import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../data/meeting_search.dart';
import '../theme/da_tokens.dart';
import '../widgets/da_calendar.dart';
import '../widgets/da_components.dart';
import '../widgets/da_shell.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) => const DaShell(
        body: DaPage(maxWidth: 960, children: [
          DaPageHeader(title: 'Search meetings', caption: 'Find past meetings by what was said, who was there, tags, type, status and quality'),
          SizedBox(height: DaSpace.s6),
          MeetingSearch(),
        ]),
      );
}

const _statusLabels = {
  MeetingStatus.transcribed: 'Transcribed',
  MeetingStatus.processing: 'Processing',
  MeetingStatus.failed: 'Failed',
  MeetingStatus.notRecorded: 'Not recorded',
};

const _ratings = ['Good', 'Fair', 'Needs work'];

/// Search field, filters and results.
class MeetingSearch extends StatefulWidget {
  const MeetingSearch({super.key});
  @override
  State<MeetingSearch> createState() => _MeetingSearchState();
}

class _MeetingSearchState extends State<MeetingSearch> {
  final _text = TextEditingController();
  MeetingQuery _q = const MeetingQuery();

  /// Bumped by "Clear all" so the selects rebuild with "Any".
  int _reset = 0;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _set(MeetingQuery q) => setState(() => _q = q);

  MeetingQuery _with({String? text, SearchWhen? when, Object? type = _keep, Object? status = _keep, Object? person = _keep, Object? tag = _keep, Object? rating = _keep}) => MeetingQuery(
        text: text ?? _q.text,
        when: when ?? _q.when,
        type: type == _keep ? _q.type : type as CaptureType?,
        status: status == _keep ? _q.status : status as MeetingStatus?,
        person: person == _keep ? _q.person : person as String?,
        tag: tag == _keep ? _q.tag : tag as String?,
        rating: rating == _keep ? _q.rating : rating as String?,
      );

  void _clear() => setState(() {
        _text.clear();
        _q = const MeetingQuery();
        _reset++;
      });

  /// A filter: label above, "Any …" first. Values are strings; '' = any.
  Widget _select(String label, Map<String, String> items, String value, ValueChanged<String> onChange) => FSelect<String>(
        key: ValueKey('$label-$_reset'),
        label: Text(label),
        items: items,
        control: .managed(initial: value, onChange: (v) => onChange(v ?? '')),
      );

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    final app = AppStateScope.of(context);
    final meetings = app.meetings.where((m) => m.status != MeetingStatus.recording).toList(); // past ones only
    final people = {for (final m in meetings) for (final a in m.attendees) a.name}.toList()..sort();
    final tags = app.allTags;
    final hits = searchMeetings(meetings, _q, tagsFor: app.tagsFor);

    final filters = <Widget>[
      _select('When', {for (final w in SearchWhen.values) w.label: w.name}, _q.when.name, (v) => _set(_with(when: SearchWhen.values.byName(v)))),
      _select('Type', {'Any type': '', for (final t in CaptureType.values) t.label: t.name}, _q.type?.name ?? '',
          (v) => _set(_with(type: v.isEmpty ? null : CaptureType.values.byName(v)))),
      _select('Status', {'Any status': '', for (final e in _statusLabels.entries) e.value: e.key.name}, _q.status?.name ?? '',
          (v) => _set(_with(status: v.isEmpty ? null : MeetingStatus.values.byName(v)))),
      _select('Participant', {'Anyone': '', for (final p in people) p: p}, _q.person ?? '', (v) => _set(_with(person: v.isEmpty ? null : v))),
      _select('Tag', {'Any tag': '', for (final t in tags) t: t}, _q.tag ?? '', (v) => _set(_with(tag: v.isEmpty ? null : v))),
      _select('Quality', {'Any quality': '', for (final r in _ratings) r: r}, _q.rating ?? '', (v) => _set(_with(rating: v.isEmpty ? null : v))),
    ];

    final form = DaCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        FTextField(
          control: .managed(controller: _text, onChange: (v) => _set(_with(text: v.text))),
          autofocus: true,
          hint: 'Search meetings, e.g. pricing or Priya',
          prefixBuilder: (context, style, variants) => const Padding(
            padding: EdgeInsets.only(left: DaSpace.s3),
            child: Icon(FLucideIcons.search, size: 18),
          ),
          clearable: (v) => v.text.isNotEmpty,
        ),
        const SizedBox(height: 6),
        Text('Looks in titles, recaps, decisions, transcripts, people and tags. Every word has to match.', style: DaType.caption.copyWith(color: c.textMuted)),
        const SizedBox(height: DaSpace.s4),
        LayoutBuilder(builder: (context, box) {
          final cols = box.maxWidth >= 640 ? 3 : 2;
          const gap = DaSpace.s3;
          final w = (box.maxWidth - gap * (cols - 1)) / cols;
          return Wrap(spacing: gap, runSpacing: gap, children: [for (final f in filters) SizedBox(width: w, child: f)]);
        }),
        if (!_q.isEmpty) ...[
          const SizedBox(height: DaSpace.s3),
          Align(
            alignment: Alignment.centerLeft,
            child: FButton(variant: .ghost, size: .sm, mainAxisSize: .min, onPress: _clear, prefix: const Icon(FLucideIcons.x), child: const Text('Clear search and filters')),
          ),
        ],
      ]),
    );

    final count = hits.length == 1 ? '1 meeting' : '${hits.length} meetings';
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      form,
      const SizedBox(height: DaSpace.s6),
      Semantics(
        liveRegion: true,
        child: Text(_q.isEmpty ? 'All past meetings · $count' : count, style: DaType.caption.copyWith(color: c.textMuted)),
      ),
      const SizedBox(height: DaSpace.s2),
      if (hits.isEmpty)
        DaEmptyState(
          icon: FLucideIcons.searchX,
          title: 'No meetings found',
          body: 'Try other words or fewer filters.',
          action: FButton(variant: .outline, mainAxisSize: .min, onPress: _clear, child: const Text('Clear search and filters')),
        )
      else
        DaCard(
          padding: const EdgeInsets.symmetric(horizontal: DaSpace.s2, vertical: DaSpace.s2),
          child: Column(children: [
            for (final (i, h) in hits.indexed) ...[
              if (i > 0) const FDivider(style: .delta(padding: .value(EdgeInsets.symmetric(horizontal: DaSpace.s3)))),
              _Result(hit: h, words: _q.words, tags: app.tagsFor(h.meeting), onOpen: () => app.openMeeting(h.meeting.id)),
            ],
          ]),
        ),
    ]);
  }
}

const _keep = Object();

/// One search result. Opens the meeting on Meetings.  (HTML: .hit)
class _Result extends StatelessWidget {
  const _Result({required this.hit, required this.words, required this.tags, required this.onOpen});
  final SearchHit hit;
  final List<String> words;
  final List<String> tags;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    final m = hit.meeting;
    final rating = m.qualityRating;
    final content = Padding(
      padding: const EdgeInsets.all(DaSpace.s3),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text.rich(highlight(m.title, words, DaType.bodyStrong.copyWith(color: c.textPrimary), c)),
            const SizedBox(height: 2),
            Text('${m.dayLabel}, ${hhmm(m.start)}–${hhmm(m.end)} · ${m.where}${m.people > 0 ? ' · ${m.people} people' : ''}',
                style: DaType.caption.copyWith(color: c.textMuted)),
            const SizedBox(height: DaSpace.s2),
            Wrap(spacing: 6, runSpacing: 4, children: [
              DaMeetingStatusChip(m.status),
              DaMeetingTypeChip(m.type),
              if (rating != null) DaChip('$rating · ${m.qualityScore}/${m.quality.length}', icon: FLucideIcons.trendingUp),
              for (final t in tags) DaChip(t, tone: DaChipTone.filled, icon: FLucideIcons.tag),
            ]),
            if (hit.snippet != null) ...[
              const SizedBox(height: DaSpace.s2),
              Text(hit.field!, style: DaType.caption.copyWith(fontSize: 12, color: c.textMuted)),
              Text.rich(highlight(hit.snippet!, words, DaType.caption.copyWith(fontSize: 14, height: 20 / 14, color: c.textPrimary), c)),
            ],
          ]),
        ),
        const SizedBox(width: DaSpace.s2),
        Padding(padding: const EdgeInsets.only(top: 2), child: Icon(FLucideIcons.chevronRight, color: c.textMuted)),
      ]),
    );
    return FTappable(
      semanticsLabel: 'Open ${m.title}, ${m.dayLabel} ${hhmm(m.start)}',
      onPress: onOpen,
      builder: (context, variants, _) => AnimatedContainer(
        duration: DaMotion.tap,
        decoration: BoxDecoration(
          color: variants.contains(FTappableVariant.hovered) || variants.contains(FTappableVariant.pressed) ? c.bgSunken : Colors.transparent,
          borderRadius: DaRadius.mdAll,
        ),
        child: content,
      ),
    );
  }
}

/// [text] with every occurrence of [words] in semibold on a sunken background.
TextSpan highlight(String text, List<String> words, TextStyle style, DaColors c) {
  if (words.isEmpty) return TextSpan(text: text, style: style);
  final pattern = RegExp(words.map(RegExp.escape).join('|'), caseSensitive: false);
  final spans = <TextSpan>[];
  var last = 0;
  for (final match in pattern.allMatches(text)) {
    if (match.start > last) spans.add(TextSpan(text: text.substring(last, match.start)));
    spans.add(TextSpan(text: match.group(0), style: TextStyle(fontWeight: FontWeight.w600, backgroundColor: c.bgSunken)));
    last = match.end;
  }
  if (last < text.length) spans.add(TextSpan(text: text.substring(last)));
  return TextSpan(style: style, children: spans);
}
