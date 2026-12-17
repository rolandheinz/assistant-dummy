// Meetings: recap of the selected meeting (type badge, quality, participants,
// tags) + past-meetings panel with transcription status. HTML: #meetings in the click dummy.

import 'package:forui/forui.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';

import '../data/sample_data.dart';
import '../theme/da_tokens.dart';
import '../widgets/da_calendar.dart';
import '../widgets/da_components.dart';
import '../widgets/da_dialogs.dart';
import '../widgets/da_live_meeting.dart';
import '../widgets/da_meeting_chat.dart';
import '../widgets/da_shell.dart';

class MeetingsScreen extends StatefulWidget {
  const MeetingsScreen({super.key});
  @override
  State<MeetingsScreen> createState() => _MeetingsScreenState();
}

class _MeetingsScreenState extends State<MeetingsScreen> {
  bool _onlyIssues = false;

  void _select(Meeting m) {
    setState(() => AppStateScope.of(context).meetingId = m.id);
    // Close the end drawer if the panel isn't docked.
    if (!DaShell.panelDocked(context)) Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final meetings = app.meetings;
    // The meeting opened last (here, from Search or by capturing), else the newest.
    final m = meetings.firstWhere((m) => m.id == app.meetingId, orElse: () => meetings.first);
    return DaShell(
      panelLabel: 'Past meetings',
      panel: _PastMeetingsPanel(
        meetings: meetings,
        selectedId: m.id,
        onlyIssues: _onlyIssues,
        onFilter: (v) => setState(() => _onlyIssues = v),
        onSelect: _select,
      ),
      body: Builder(
        // Builder: the panel button looks up the DaShell above this context.
        builder: (context) {
          final canAsk = m.status == MeetingStatus.transcribed;
          return Stack(children: [
            DaPage(children: [
              DaPageHeader(
                title: 'Meetings',
                caption: 'Live transcripts, recaps and past meetings',
                actions: [?DaShell.panelButton(context)],
              ),
              const SizedBox(height: DaSpace.s6),
              _Recap(meeting: m),
              // Room for the floating Ask K button, so it never covers the end of the recap.
              if (canAsk) const SizedBox(height: 72),
            ]),
            // Ask K: bottom-right corner, opens a small chat about this meeting.
            // Key per meeting: another meeting starts a new conversation.
            if (canAsk) Positioned.fill(child: MeetingAskK(key: ValueKey(m.id), meeting: m)),
          ]);
        },
      ),
    );
  }
}

class _PastMeetingsPanel extends StatelessWidget {
  const _PastMeetingsPanel({required this.meetings, required this.selectedId, required this.onlyIssues, required this.onFilter, required this.onSelect});

  final List<Meeting> meetings;
  final String selectedId;
  final bool onlyIssues;
  final ValueChanged<bool> onFilter;
  final ValueChanged<Meeting> onSelect;

  bool _isIssue(Meeting m) => m.status == MeetingStatus.failed || m.status == MeetingStatus.processing;

  @override
  Widget build(BuildContext context) {
    final list = meetings.where((m) => !onlyIssues || _isIssue(m)).toList();
    final children = <Widget>[];
    String? day;
    for (final m in list) {
      final label = m.status == MeetingStatus.recording ? 'Now' : m.dayLabel;
      if (label != day) {
        day = label;
        children.add(DaDayLabel(day));
      }
      children.add(DaMeetingTile(meeting: m, showWhere: false, selected: m.id == selectedId, onTap: () => onSelect(m)));
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(DaSpace.s6, 28, DaSpace.s6, DaSpace.s6),
      children: [
        DaHeading('Past meetings', caption: 'Transcription status of the last 7 days'),
        const SizedBox(height: DaSpace.s3),
        DaSegmented<bool>(
          options: const [(false, 'All', null), (true, 'Needs attention', null)],
          value: onlyIssues,
          onChanged: onFilter,
        ),
        ...children,
        const SizedBox(height: DaSpace.s3),
        FButton(variant: .ghost, onPress: () {}, child: const Text('Show older meetings')), // TODO(backend): paging
      ],
    );
  }
}

class _Recap extends StatelessWidget {
  const _Recap({required this.meeting});
  final Meeting meeting;

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    final m = meeting;
    final rating = m.qualityRating;
    final header = Wrap(
      spacing: DaSpace.s3,
      runSpacing: DaSpace.s2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(m.title, style: DaType.title.copyWith(fontSize: 22, height: 28 / 22, color: c.textPrimary)),
        Wrap(spacing: 6, runSpacing: 4, children: [
          DaMeetingStatusChip(m.status),
          DaMeetingTypeChip(m.type),
          if (rating != null)
            Semantics(
              label: 'Meeting quality: $rating, ${m.qualityScore} of ${m.quality.length} criteria met',
              excludeSemantics: true,
              child: DaChip('$rating · ${m.qualityScore}/${m.quality.length}', icon: FLucideIcons.trendingUp),
            ),
        ]),
      ],
    );
    // Date line, then participants and tags: shown for every status. Live and
    // being prepared: the transcript or progress comes first, so `when` goes last.
    final live = m.status == MeetingStatus.recording;
    final capture = AppStateScope.of(context).captureOf(m.id);
    final underway = live || m.status == MeetingStatus.processing;
    Widget date(String time) => Text('${m.dayLabel}, $time · ${m.where}${m.people > 0 ? ' · ${m.people} people' : ''}',
        style: DaType.caption.copyWith(color: c.textMuted, fontFeatures: const [FontFeature.tabularFigures()]));
    final span = date('${hhmm(m.start)}–${hhmm(m.end)}');
    final when = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (!underway) span,
      const SizedBox(height: DaSpace.s4),
      _Participants(meeting: m),
      const SizedBox(height: DaSpace.s4),
      _Tags(meeting: m),
    ]);

    return DaCard(
      child: switch (m.status) {
        MeetingStatus.transcribed => _Transcribed(meeting: m, header: header, when: when),
        MeetingStatus.recording when capture != null => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            _LiveHeader(
              header: header,
              date: ListenableBuilder(listenable: capture, builder: (context, _) => date('${hhmm(m.start)} · ${LiveMeeting.clock(capture.elapsed)}')),
              onStop: () => stopCapturing(context, capture),
            ),
            const SizedBox(height: DaSpace.s4),
            const DaLabel('Live transcript'),
            const SizedBox(height: DaSpace.s2),
            DaLiveTranscript(key: ValueKey(m.id), meeting: capture),
            when,
          ]),
        MeetingStatus.processing => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            header, const SizedBox(height: 4), span, const SizedBox(height: DaSpace.s5),
            // The sample meeting stands still at 65%. TODO(backend)
            if (capture == null) const DaPreparing(0.65) else ListenableBuilder(listenable: capture, builder: (context, _) => DaPreparing(capture.progress)),
            const SizedBox(height: DaSpace.s4),
            const DaNotice(title: "You can leave this page", body: 'You’ll get a message when the recap is ready, usually within 5 minutes after the meeting ends.'),
            // What was said is already there, so it stays readable meanwhile.
            if (m.transcript.isNotEmpty) ...[
              const SizedBox(height: DaSpace.s5),
              const DaLabel('Transcript so far'),
              const SizedBox(height: DaSpace.s1),
              for (final (i, l) in m.transcript.indexed) DaTranscriptLine(l, first: i == 0),
            ],
            when,
          ]),
        MeetingStatus.failed => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            header, const SizedBox(height: 4), when, const SizedBox(height: DaSpace.s4),
            DaNotice(title: "K couldn't join this meeting", body: m.failReason, error: true),
            const SizedBox(height: DaSpace.s4),
            Wrap(spacing: DaSpace.s2, children: [
              FButton(variant: .outline, mainAxisSize: .min, onPress: () {}, prefix: const Icon(FLucideIcons.fileUp), child: const Text('Upload a recording')),
              FButton(variant: .ghost, mainAxisSize: .min, onPress: () => showHelpDialog(context), child: const Text('What can I do?')),
            ]),
          ]),
        _ => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            header, const SizedBox(height: 4), when, const SizedBox(height: DaSpace.s4),
            const DaEmptyState(icon: FLucideIcons.mic, title: "K wasn't in this meeting", body: 'Send K next time, or record in-person meetings with Capture meeting.'),
          ]),
      },
    );
  }
}

/// Title and date with Stop capturing next to them; below them on phones.
class _LiveHeader extends StatelessWidget {
  const _LiveHeader({required this.header, required this.date, required this.onStop});
  final Widget header;
  final Widget date;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final text = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [header, const SizedBox(height: 4), date]);
    final compact = DaLayout.isCompact(context);
    final stop = FButton(mainAxisSize: compact ? .max : .min, onPress: onStop, prefix: const Icon(FLucideIcons.square), child: const Text('Stop capturing'));
    if (compact) return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [text, const SizedBox(height: DaSpace.s3), stop]);
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: text), const SizedBox(width: DaSpace.s4), stop]);
  }
}

class _Transcribed extends StatefulWidget {
  const _Transcribed({required this.meeting, required this.header, required this.when});
  final Meeting meeting;
  final Widget header;
  final Widget when;
  @override
  State<_Transcribed> createState() => _TranscribedState();
}

class _TranscribedState extends State<_Transcribed> {

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    final m = widget.meeting;
    final items = m.actions;
    Widget body(int tab) => switch (tab) {
      0 => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (m.summary != null) Text(m.summary!, style: DaType.body.copyWith(color: c.textPrimary)),
          if (m.decisions.isNotEmpty) ...[
            const SizedBox(height: DaSpace.s5),
            const DaLabel('Decisions'),
            const SizedBox(height: 10),
            for (var i = 0; i < m.decisions.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(
                    width: 24, height: 24, alignment: Alignment.center,
                    decoration: BoxDecoration(color: c.bgSunken, borderRadius: DaRadius.smAll),
                    child: Text('${i + 1}', style: DaType.chip.copyWith(fontWeight: FontWeight.w600, color: c.textPrimary)),
                  ),
                  const SizedBox(width: DaSpace.s3),
                  Expanded(child: Text(m.decisions[i], style: DaType.body.copyWith(color: c.textPrimary))),
                ]),
              ),
          ],
          if (m.openQuestions.isNotEmpty) ...[
            const SizedBox(height: DaSpace.s3),
            const DaLabel('Open questions'),
            const SizedBox(height: 8),
            for (final q in m.openQuestions) Text(q, style: DaType.caption.copyWith(color: c.textMuted)),
          ],
        ]),
      1 => items.isEmpty ? Text('No action items came up in this meeting.', style: DaType.body.copyWith(color: c.textMuted)) : Column(children: [
          for (var i = 0; i < items.length; i++)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(border: i == 0 ? null : Border(top: BorderSide(color: c.borderSubtle))),
              child: Row(children: [
                FCheckbox(
                  value: items[i].done,
                  semanticsLabel: 'Mark done: ${items[i].title}',
                  onChange: (v) {
                    setState(() => items[i].done = v);
                    showDaToast(context, items[i].done ? 'Marked as done' : 'Reopened');
                  },
                ),
                const SizedBox(width: DaSpace.s2),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(items[i].title,
                        style: DaType.bodyStrong.copyWith(
                            color: items[i].done ? c.textMuted : c.textPrimary,
                            decoration: items[i].done ? TextDecoration.lineThrough : null)),
                    const SizedBox(height: 2),
                    Row(children: [
                      DaInitials(items[i].owner, size: 24),
                      const SizedBox(width: 6),
                      Text(items[i].due, style: DaType.caption.copyWith(color: c.textMuted)),
                    ]),
                  ]),
                ),
                items[i].done
                    ? const DaChip('Done', tone: DaChipTone.muted, icon: FLucideIcons.check)
                    : DaChip(items[i].label, tone: items[i].dueToday ? DaChipTone.filled : DaChipTone.neutral),
              ]),
            ),
        ]),
      3 => _Quality(meeting: m),
      _ => Column(children: [
          for (final (i, l) in m.transcript.indexed) DaTranscriptLine(l, first: i == 0),
        ]),
    };

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [widget.header, const SizedBox(height: 4), widget.when])),
        const SizedBox(width: DaSpace.s3),
        DaMoreMenu(
          tooltip: 'Meeting actions',
          groups: [
            [
              (icon: FLucideIcons.copy, label: 'Copy recap link', onPress: () => showDaToast(context, 'Recap link copied'), destructive: false),
              (icon: FLucideIcons.download, label: 'Export transcript', onPress: () {}, destructive: false),
            ],
            [
              (
                icon: FLucideIcons.trash2,
                label: 'Delete recording',
                destructive: true,
                onPress: () async {
                  final ok = await confirmDestructive(context,
                      title: 'Delete this recording?',
                      body: 'The recording, transcript and recap are removed for everyone who attended. Action items stay. This can\'t be undone.',
                      confirmLabel: 'Delete recording');
                  if (ok && context.mounted) showDaToast(context, 'Recording deleted');
                },
              ),
            ],
          ],
        ),
      ]),
      const SizedBox(height: DaSpace.s3),
      FTabs(
        scrollable: true,
        children: [
          FTabEntry(label: const Text('Summary'), child: body(0)),
          if (m.facts != null) FTabEntry(label: const Text('Quality'), child: body(3)),
          FTabEntry(
            label: Row(mainAxisSize: MainAxisSize.min, children: [const Text('Action items'), const SizedBox(width: 6), DaCount(items.length)]),
            child: body(1),
          ),
          FTabEntry(label: const Text('Transcript'), child: body(2)),
        ],
      ),
    ]);
  }
}

/// Everyone invited, with role and whether they joined.  (HTML: .people)
class _Participants extends StatelessWidget {
  const _Participants({required this.meeting});
  final Meeting meeting;

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    final people = meeting.attendees;
    if (people.isEmpty) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      DaLabel('Participants (${people.length})'),
      const SizedBox(height: DaSpace.s2),
      Wrap(spacing: DaSpace.s2, runSpacing: DaSpace.s2, children: [
        for (final a in people)
          Semantics(
            label: [a.name, ?a.role, if (a.external) 'external', if (a.attendance != Attendance.attended) a.attendance.label].join(', '),
            excludeSemantics: true,
            child: Container(
              padding: const EdgeInsets.fromLTRB(4, 4, 12, 4),
              decoration: BoxDecoration(border: Border.all(color: c.borderSubtle), borderRadius: BorderRadius.circular(DaRadius.pill)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Opacity(opacity: a.attendance == Attendance.attended ? 1 : 0.5, child: DaInitials(a.initials, size: 24)),
                const SizedBox(width: DaSpace.s2),
                Text(a.name,
                    style: DaType.caption.copyWith(
                        fontSize: 14,
                        color: a.attendance == Attendance.attended ? c.textPrimary : c.textMuted,
                        decoration: a.attendance == Attendance.declined ? TextDecoration.lineThrough : null)),
                if (a.role != null || a.attendance != Attendance.attended) ...[
                  const SizedBox(width: 6),
                  Text([?a.role, if (a.attendance != Attendance.attended) a.attendance.label].join(' · '),
                      style: DaType.caption.copyWith(color: c.textMuted)),
                ],
                if (a.external) ...[const SizedBox(width: 6), const DaChip('External', tone: DaChipTone.muted)],
              ]),
            ),
          ),
      ]),
    ]);
  }
}

/// Tags the user sets on a meeting: remove with ×, add with "Add tag"
/// (Enter adds, Esc cancels; tags used elsewhere are suggested).  (HTML: .tags)
class _Tags extends StatefulWidget {
  const _Tags({required this.meeting});
  final Meeting meeting;
  @override
  State<_Tags> createState() => _TagsState();
}

class _TagsState extends State<_Tags> {
  final _input = TextEditingController();
  final _focus = FocusNode();
  bool _adding = false;

  @override
  void didUpdateWidget(_Tags old) {
    super.didUpdateWidget(old);
    if (old.meeting.id != widget.meeting.id) _close();
  }

  @override
  void dispose() {
    _input.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _open() {
    setState(() => _adding = true);
    WidgetsBinding.instance.addPostFrameCallback((_) => _focus.requestFocus());
  }

  void _close() => setState(() {
        _adding = false;
        _input.clear();
      });

  void _add(String tag) {
    final app = AppStateScope.of(context);
    if (tag.trim().isEmpty) return _close();
    if (!app.addTag(widget.meeting, tag)) {
      showDaToast(context, 'This meeting already has that tag');
      return;
    }
    _input.clear();
    _focus.requestFocus();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    final app = AppStateScope.of(context);
    final m = widget.meeting;
    final tags = app.tagsFor(m);
    final query = _input.text.trim().toLowerCase();
    final suggestions = app.allTags
        .where((t) => !tags.any((e) => e.toLowerCase() == t.toLowerCase()) && t.toLowerCase().contains(query))
        .take(6)
        .toList();

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const DaLabel('Tags'),
      const SizedBox(height: DaSpace.s2),
      Wrap(spacing: DaSpace.s2, runSpacing: DaSpace.s2, crossAxisAlignment: WrapCrossAlignment.center, children: [
        for (final t in tags)
          Container(
            height: 28,
            padding: const EdgeInsets.only(left: 10, right: 2),
            decoration: BoxDecoration(color: c.bgSunken, borderRadius: BorderRadius.circular(DaRadius.pill)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(FLucideIcons.tag, size: 13, color: c.textMuted),
              const SizedBox(width: 5),
              Text(t, style: DaType.chip.copyWith(color: c.textPrimary)),
              const SizedBox(width: 2),
              SizedBox(
                width: 24,
                height: 24,
                child: FButton.icon(
                  variant: .ghost,
                  size: .xs,
                  semanticsLabel: 'Remove tag $t',
                  onPress: () {
                    app.removeTag(m, t);
                    showDaToast(context, 'Tag “$t” removed', actionLabel: 'Undo', onAction: () => app.addTag(m, t));
                  },
                  child: Icon(FLucideIcons.x, size: 14, color: c.textMuted),
                ),
              ),
            ]),
          ),
        if (tags.isEmpty && !_adding) Text('No tags yet', style: DaType.caption.copyWith(color: c.textMuted)),
        if (!_adding)
          FButton(variant: .ghost, size: .sm, mainAxisSize: .min, onPress: _open, prefix: const Icon(FLucideIcons.plus), child: const Text('Add tag'))
        else
          SizedBox(
            width: 220,
            child: CallbackShortcuts(
              bindings: {const SingleActivator(LogicalKeyboardKey.escape): _close},
              child: Semantics(
                label: 'New tag for ${m.title}',
                child: FTextField(
                  control: .managed(controller: _input, onChange: (_) => setState(() {})),
                  focusNode: _focus,
                  hint: 'New tag',
                  size: .sm,
                  textInputAction: TextInputAction.done,
                  onSubmit: _add,
                  onTapOutside: (_) {
                    if (_input.text.trim().isEmpty) _close();
                  },
                ),
              ),
            ),
          ),
      ]),
      if (_adding && suggestions.isNotEmpty) ...[
        const SizedBox(height: DaSpace.s2),
        Wrap(spacing: 6, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
          Text('Used before:', style: DaType.caption.copyWith(color: c.textMuted)),
          for (final t in suggestions) FButton(variant: .outline, size: .xs, mainAxisSize: .min, onPress: () => _add(t), child: Text(t)),
        ]),
      ],
    ]);
  }
}

/// How good the meeting was: each criterion met or not, and a score.  (HTML: .quality)
class _Quality extends StatelessWidget {
  const _Quality({required this.meeting});
  final Meeting meeting;

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    final checks = meeting.quality;
    final score = meeting.qualityScore;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Text('${meeting.qualityRating}', style: DaType.heading.copyWith(color: c.textPrimary)),
        const SizedBox(width: DaSpace.s2),
        Expanded(child: Text('$score of ${checks.length} criteria met', style: DaType.caption.copyWith(color: c.textMuted))),
      ]),
      const SizedBox(height: DaSpace.s2),
      DaProgress(score / checks.length, semanticLabel: 'Meeting quality, $score of ${checks.length}'),
      const SizedBox(height: DaSpace.s3),
      for (var i = 0; i < checks.length; i++)
        Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(border: i == 0 ? null : Border(top: BorderSide(color: c.borderSubtle))),
          child: Semantics(
            label: '${checks[i].label}: ${checks[i].passed ? 'yes' : 'no'}. ${checks[i].detail}',
            excludeSemantics: true,
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(checks[i].passed ? FLucideIcons.circleCheck : FLucideIcons.circleX, size: 20, color: checks[i].passed ? c.textPrimary : c.error),
              const SizedBox(width: DaSpace.s3),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(checks[i].label, style: DaType.bodyStrong.copyWith(color: c.textPrimary)),
                  Text(checks[i].detail, style: DaType.caption.copyWith(color: c.textMuted)),
                ]),
              ),
              const SizedBox(width: DaSpace.s3),
              Text(checks[i].passed ? 'Yes' : 'No', style: DaType.bodyStrong.copyWith(color: checks[i].passed ? c.textPrimary : c.error)),
            ]),
          ),
        ),
      const SizedBox(height: DaSpace.s2),
      Text('K checks the invite, the timing and the transcript. Good: 5–6, fair: 3–4, needs work: 0–2.',
          style: DaType.caption.copyWith(color: c.textMuted)),
    ]);
  }
}
