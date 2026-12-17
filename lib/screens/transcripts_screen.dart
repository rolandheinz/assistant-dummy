// Transcript status (profile menu): where K is with every meeting of the last
// 7 days. Counts per status, a filter for what needs attention, and the next
// step per meeting: open the recap, wait for it, or try a failed one again.
// HTML: #transcripts in the click dummy.

import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../data/sample_data.dart';
import '../theme/da_tokens.dart';
import '../widgets/da_components.dart';
import '../widgets/da_shell.dart';

/// Failed meetings the user asked K to try again (prototype state, kept while
/// the app runs). TODO(backend): POST /meetings/{id}/retry.
final Set<String> _retried = {};

class TranscriptsScreen extends StatefulWidget {
  const TranscriptsScreen({super.key});
  @override
  State<TranscriptsScreen> createState() => _TranscriptsScreenState();
}

class _TranscriptsScreenState extends State<TranscriptsScreen> {
  bool _needsAttention = false;

  MeetingStatus _statusOf(Meeting m) => _retried.contains(m.id) ? MeetingStatus.processing : m.status;
  bool _isIssue(Meeting m) => const {MeetingStatus.failed, MeetingStatus.processing}.contains(_statusOf(m));

  void _retry(Meeting m) {
    setState(() => _retried.add(m.id));
    showDaToast(context, 'K is trying “${m.title}” again. The recap follows in about 5 minutes.');
  }

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    final app = AppStateScope.of(context);
    final all = app.meetings;
    final shown = _needsAttention ? all.where(_isIssue).toList() : all;
    int count(MeetingStatus s) => all.where((m) => _statusOf(m) == s).length;

    Widget stat(String label, int n, String note) => DaCard(
          padding: const EdgeInsets.all(DaSpace.s5),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            DaLabel(label),
            const SizedBox(height: 6),
            Text('$n', style: DaType.stat.copyWith(color: c.textPrimary)),
            Text(note, style: DaType.caption.copyWith(color: c.textMuted)),
          ]),
        );

    // Group by day, keeping the order (newest first).
    final days = <String, List<Meeting>>{};
    for (final m in shown) {
      (days[m.dayLabel] ??= []).add(m);
    }

    return DaShell(
      body: DaPage(maxWidth: 960, children: [
        DaPageHeader(title: 'Transcript status', caption: 'Every meeting of the last 7 days and where K is with it', actions: [
          SizedBox(
            width: 300,
            child: DaSegmented<bool>(
              options: const [(false, 'All', null), (true, 'Needs attention', null)],
              value: _needsAttention,
              onChanged: (v) => setState(() => _needsAttention = v),
            ),
          ),
        ]),
        const SizedBox(height: DaSpace.s6),
        LayoutBuilder(builder: (context, box) {
          final cols = box.maxWidth > 760 ? 4 : 2;
          final w = (box.maxWidth - DaSpace.s4 * (cols - 1)) / cols;
          return Wrap(spacing: DaSpace.s4, runSpacing: DaSpace.s4, children: [
            for (final s in [
              stat('Transcribed', count(MeetingStatus.transcribed), 'Transcript and recap ready'),
              stat('Processing', count(MeetingStatus.processing), 'Recap in about 5 minutes'),
              stat('Failed', count(MeetingStatus.failed), 'Can be tried again'),
              stat('Not recorded', count(MeetingStatus.notRecorded), 'K wasn’t in the meeting'),
            ])
              SizedBox(width: w, child: s),
          ]);
        }),
        const SizedBox(height: DaSpace.s6),
        DaCard(
          child: shown.isEmpty
              ? const DaEmptyState(icon: FLucideIcons.circleCheck, title: 'Nothing needs attention', body: 'Every meeting is transcribed or wasn’t recorded.')
              : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  for (final (i, MapEntry(key: day, value: meetings)) in days.entries.indexed) ...[
                    if (i > 0) const SizedBox(height: DaSpace.s4),
                    DaLabel(day),
                    for (final m in meetings) _Row(meeting: m, status: _statusOf(m), onRetry: () => _retry(m)),
                  ],
                ]),
        ),
      ]),
    );
  }
}

String _hm(DateTime t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

class _Row extends StatelessWidget {
  const _Row({required this.meeting, required this.status, required this.onRetry});
  final Meeting meeting;
  final MeetingStatus status;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    final app = AppStateScope.of(context);
    final m = meeting;
    final detail = switch (status) {
      MeetingStatus.processing => 'K is writing the transcript and recap. Ready in about 5 minutes.',
      MeetingStatus.recording => 'K is in this meeting now.',
      MeetingStatus.failed => m.failReason ?? 'Something went wrong.',
      MeetingStatus.notRecorded => 'K wasn’t in this meeting.',
      _ => '${m.where} · ${m.people} people',
    };
    final Widget? action = switch (status) {
      MeetingStatus.transcribed => FButton(variant: .outline, size: .sm, mainAxisSize: .min, onPress: () => app.openMeeting(m.id), child: const Text('Open recap')),
      MeetingStatus.recording => FButton(variant: .outline, size: .sm, mainAxisSize: .min, onPress: () => app.openMeeting(m.id), child: const Text('Read along')),
      MeetingStatus.failed => FButton(variant: .outline, size: .sm, mainAxisSize: .min, onPress: onRetry, prefix: const Icon(FLucideIcons.refreshCw), child: const Text('Try again')),
      _ => null,
    };
    final info = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Wrap(spacing: DaSpace.s2, runSpacing: DaSpace.s1, crossAxisAlignment: WrapCrossAlignment.center, children: [
        Text(m.title, style: DaType.bodyStrong.copyWith(fontWeight: FontWeight.w600, color: c.textPrimary)),
        DaMeetingStatusChip(status),
      ]),
      const SizedBox(height: 2),
      Text(detail, style: DaType.caption.copyWith(color: status == MeetingStatus.failed ? c.error : c.textMuted)),
    ]);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: DaSpace.s3),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: c.borderSubtle))),
      child: LayoutBuilder(
        builder: (context, box) {
          final time = SizedBox(width: 120, child: Text('${_hm(m.start)}–${status == MeetingStatus.recording ? 'now' : _hm(m.end)}', maxLines: 1, softWrap: false, style: DaType.body.copyWith(color: c.textMuted, fontFeatures: const [FontFeature.tabularFigures()])));
          if (box.maxWidth < 520) {
            return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              time,
              const SizedBox(height: DaSpace.s1),
              info,
              if (action != null) ...[const SizedBox(height: DaSpace.s2), action],
            ]);
          }
          return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            time,
            Expanded(child: info),
            if (action != null) ...[const SizedBox(width: DaSpace.s3), action],
          ]);
        },
      ),
    );
  }
}
