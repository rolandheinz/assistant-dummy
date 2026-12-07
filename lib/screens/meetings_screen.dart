// Meetings: recap of the selected meeting + past-meetings panel with
// transcription status. HTML: #meetings in the click dummy.

import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../data/sample_data.dart';
import '../theme/da_tokens.dart';
import '../widgets/da_calendar.dart';
import '../widgets/da_components.dart';
import '../widgets/da_dialogs.dart';
import '../widgets/da_shell.dart';

class MeetingsScreen extends StatefulWidget {
  const MeetingsScreen({super.key});
  @override
  State<MeetingsScreen> createState() => _MeetingsScreenState();
}

class _MeetingsScreenState extends State<MeetingsScreen> {
  String _selectedId = pastMeetings.first.id;
  bool _onlyIssues = false;

  Meeting get _selected => pastMeetings.firstWhere((m) => m.id == _selectedId);

  void _select(Meeting m) {
    setState(() => _selectedId = m.id);
    // Close the end drawer if the panel isn't docked.
    if (!DaShell.panelDocked(context)) Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    return DaShell(
      panelLabel: 'Past meetings',
      panel: _PastMeetingsPanel(
        selectedId: _selectedId,
        onlyIssues: _onlyIssues,
        onFilter: (v) => setState(() => _onlyIssues = v),
        onSelect: _select,
      ),
      body: Builder(builder: (context) {
        final compact = MediaQuery.sizeOf(context).width < DaLayout.breakpointCompact;
        final app = AppStateScope.of(context);
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(compact ? DaSpace.s4 : DaSpace.s10, DaSpace.s8, compact ? DaSpace.s4 : DaSpace.s10, DaSpace.s12),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: DaLayout.contentMaxWidth),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                DaPageHeader(
                  title: 'Meetings',
                  caption: 'Recaps and transcripts of your past meetings',
                  actions: [
                    if (!DaShell.panelDocked(context) && !compact)
                      OutlinedButton.icon(onPressed: () => DaShell.openPanel(context), icon: const Icon(Icons.calendar_today_outlined), label: const Text('Past meetings')),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final s = await showCaptureDialog(context);
                        if (s == null || !context.mounted) return;
                        if (s.type != CaptureType.upload) app.startCapture(s);
                        showDaToast(context, s.type == CaptureType.upload ? 'Uploading…' : 'K is joining the meeting');
                      },
                      icon: const Icon(Icons.radio_button_checked_rounded),
                      label: const Text('Capture meeting'),
                    ),
                  ],
                ),
                const SizedBox(height: DaSpace.s6),
                _Recap(meeting: _selected),
              ]),
            ),
          ),
        );
      }),
    );
  }
}

class _PastMeetingsPanel extends StatelessWidget {
  const _PastMeetingsPanel({required this.selectedId, required this.onlyIssues, required this.onFilter, required this.onSelect});

  final String selectedId;
  final bool onlyIssues;
  final ValueChanged<bool> onFilter;
  final ValueChanged<Meeting> onSelect;

  bool _isIssue(Meeting m) => m.status == MeetingStatus.failed || m.status == MeetingStatus.processing;

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    final list = pastMeetings.where((m) => !onlyIssues || _isIssue(m)).toList();
    final children = <Widget>[];
    String? day;
    for (final m in list) {
      if (m.dayLabel != day) {
        day = m.dayLabel;
        children.add(DaDayLabel(day));
      }
      children.add(DaMeetingTile(meeting: m, showWhere: false, selected: m.id == selectedId, onTap: () => onSelect(m)));
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(DaSpace.s6, 28, DaSpace.s6, DaSpace.s6),
      children: [
        Text('Past meetings', style: DaType.heading.copyWith(color: c.textPrimary)),
        Text('Transcription status of the last 7 days', style: DaType.caption.copyWith(color: c.textMuted)),
        const SizedBox(height: DaSpace.s3),
        Wrap(spacing: DaSpace.s2, children: [
          ChoiceChip(label: const Text('All'), selected: !onlyIssues, onSelected: (_) => onFilter(false)),
          ChoiceChip(label: const Text('Needs attention'), selected: onlyIssues, onSelected: (_) => onFilter(true)),
        ]),
        ...children,
        const SizedBox(height: DaSpace.s3),
        TextButton(onPressed: () {}, child: const Text('Show older meetings')), // TODO(backend): paging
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
    final header = Wrap(
      spacing: DaSpace.s3,
      runSpacing: DaSpace.s2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(m.title, style: DaType.title.copyWith(fontSize: 22, height: 28 / 22, color: c.textPrimary)),
        DaMeetingStatusChip(m.status),
      ],
    );
    final when = Text('${m.dayLabel}, ${hhmm(m.start)}–${hhmm(m.end)} · ${m.where}${m.people > 0 ? ' · ${m.people} people' : ''}',
        style: DaType.caption.copyWith(color: c.textMuted));

    return DaCard(
      child: switch (m.status) {
        MeetingStatus.transcribed => _Transcribed(meeting: m, header: header, when: when),
        MeetingStatus.processing => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            header, const SizedBox(height: 4), when, const SizedBox(height: DaSpace.s4),
            Row(children: [
              Expanded(child: Text('Writing the transcript and summary', style: DaType.caption.copyWith(color: c.textMuted))),
              Text('About 3 min left', style: DaType.caption.copyWith(color: c.textMuted)),
            ]),
            const SizedBox(height: 6),
            const DaProgress(0.65, semanticLabel: 'Processing, 65 percent'),
            const SizedBox(height: DaSpace.s4),
            const DaNotice(title: "You'll get a message when the recap is ready", body: 'Usually within 5 minutes after the meeting ends.'),
          ]),
        MeetingStatus.failed => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            header, const SizedBox(height: 4), when, const SizedBox(height: DaSpace.s4),
            DaNotice(title: "K couldn't join this meeting", body: m.failReason, error: true),
            const SizedBox(height: DaSpace.s4),
            Wrap(spacing: DaSpace.s2, children: [
              OutlinedButton.icon(onPressed: () {}, icon: const Icon(Icons.upload_file_outlined), label: const Text('Upload a recording')),
              TextButton(onPressed: () => showHelpDialog(context), child: const Text('What can I do?')),
            ]),
          ]),
        _ => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            header, const SizedBox(height: 4), when, const SizedBox(height: DaSpace.s4),
            const DaEmptyState(icon: Icons.mic_none_rounded, title: "K wasn't in this meeting", body: 'Send K next time, or record in-person meetings with Capture meeting.'),
          ]),
      },
    );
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
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    final m = widget.meeting;
    final items = actionItems;
    final content = switch (_tab) {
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
      1 => Column(children: [
          for (var i = 0; i < items.length; i++)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(border: i == 0 ? null : Border(top: BorderSide(color: c.borderSubtle))),
              child: Row(children: [
                Checkbox(
                  value: items[i].done,
                  semanticLabel: 'Mark done: ${items[i].title}',
                  onChanged: (v) {
                    setState(() => items[i].done = v ?? false);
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
                    ? const DaChip('Done', tone: DaChipTone.muted, icon: Icons.check_rounded)
                    : DaChip(items[i].label, tone: items[i].dueToday ? DaChipTone.filled : DaChipTone.neutral),
              ]),
            ),
        ]),
      _ => Column(children: [
          for (var i = 0; i < m.transcript.length; i++)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(border: i == 0 ? null : Border(top: BorderSide(color: c.borderSubtle))),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                SizedBox(width: 56, child: Text(m.transcript[i].time, style: DaType.caption.copyWith(fontSize: 14, color: c.textMuted, fontFeatures: const [FontFeature.tabularFigures()]))),
                Expanded(
                  child: Text.rich(TextSpan(style: DaType.caption.copyWith(fontSize: 14, height: 20 / 14, color: c.textPrimary), children: [
                    TextSpan(text: '${m.transcript[i].speaker}  ', style: const TextStyle(fontWeight: FontWeight.w600)),
                    TextSpan(text: m.transcript[i].text),
                  ])),
                ),
              ]),
            ),
        ]),
    };

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [widget.header, const SizedBox(height: 4), widget.when])),
        MenuAnchor(
          menuChildren: [
            MenuItemButton(leadingIcon: const Icon(Icons.copy_rounded, size: 18), onPressed: () => showDaToast(context, 'Recap link copied'), child: const Text('Copy recap link')),
            MenuItemButton(leadingIcon: const Icon(Icons.download_rounded, size: 18), onPressed: () {}, child: const Text('Export transcript')),
            const Divider(),
            MenuItemButton(
              leadingIcon: Icon(Icons.delete_outline_rounded, size: 18, color: c.error),
              onPressed: () async {
                final ok = await confirmDestructive(context,
                    title: 'Delete this recording?',
                    body: 'The recording, transcript and recap are removed for everyone who attended. Action items stay. This can\'t be undone.',
                    confirmLabel: 'Delete recording');
                if (ok && context.mounted) showDaToast(context, 'Recording deleted');
              },
              child: Text('Delete recording', style: TextStyle(color: c.error)),
            ),
          ],
          builder: (context, controller, _) => IconButton(
            tooltip: 'Meeting actions',
            onPressed: () => controller.isOpen ? controller.close() : controller.open(),
            icon: const Icon(Icons.more_horiz_rounded),
          ),
        ),
      ]),
      const SizedBox(height: DaSpace.s3),
      DefaultTabController(
        length: 3,
        child: TabBar(
          isScrollable: true,
          onTap: (i) => setState(() => _tab = i),
          tabs: [
            const Tab(text: 'Summary'),
            Tab(child: Row(mainAxisSize: MainAxisSize.min, children: [const Text('Action items'), const SizedBox(width: 6), DaCount(items.length)])),
            const Tab(text: 'Transcript'),
          ],
        ),
      ),
      const SizedBox(height: DaSpace.s4),
      content,
    ]);
  }
}
