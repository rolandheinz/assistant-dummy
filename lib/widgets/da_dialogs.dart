// Dialogs: capture meeting, golden meeting rules, help, confirm destructive.
// HTML reference: dialogs at the end of reference/digital-assistant-clickdummy.html

import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../theme/da_tokens.dart';
import 'da_components.dart';

/// Common dialog frame: title (+ subtitle), close button, body, actions bottom-right.
class DaDialog extends StatelessWidget {
  const DaDialog({super.key, required this.title, this.subtitle, required this.body, this.actions = const [], this.wide = false});

  final String title;
  final String? subtitle;
  final Widget body;
  final List<Widget> actions;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    return Dialog(
      insetPadding: const EdgeInsets.all(DaSpace.s4),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: wide ? DaLayout.dialogWideMaxWidth : DaLayout.dialogMaxWidth),
        child: Padding(
          padding: const EdgeInsets.all(DaSpace.s6),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: DaType.heading.copyWith(color: c.textPrimary)),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(subtitle!, style: DaType.caption.copyWith(color: c.textMuted)),
                  ],
                ]),
              ),
              IconButton(onPressed: () => Navigator.of(context).pop(), tooltip: 'Close', icon: const Icon(Icons.close_rounded, size: 18)),
            ]),
            const SizedBox(height: DaSpace.s4),
            Flexible(child: SingleChildScrollView(child: body)),
            if (actions.isNotEmpty) ...[
              const SizedBox(height: DaSpace.s4),
              Wrap(alignment: WrapAlignment.end, spacing: DaSpace.s2, runSpacing: DaSpace.s2, children: actions),
            ],
          ]),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Capture meeting
// ---------------------------------------------------------------------------

/// Opens the capture dialog and, if the user starts capturing, starts the
/// live capture and goes to Chat, where the Now tile shows in the calendar.
/// Used by the sidebar, Chat and Meetings.
Future<void> captureMeeting(BuildContext context) async {
  final app = AppStateScope.of(context);
  final s = await showCaptureDialog(context);
  if (s == null || !context.mounted) return;
  app.startCapture(s);
  app.goTo(Destination.chat);
  showDaToast(context, 'K is joining the meeting');
}

/// Returns a [CaptureSession] when the user starts capturing, else null.
Future<CaptureSession?> showCaptureDialog(BuildContext context) =>
    showDialog<CaptureSession>(context: context, builder: (_) => const _CaptureDialog());

class _CaptureDialog extends StatefulWidget {
  const _CaptureDialog();
  @override
  State<_CaptureDialog> createState() => _CaptureDialogState();
}

class _CaptureDialogState extends State<_CaptureDialog> {
  CaptureType _type = CaptureType.gmeet;
  final _title = TextEditingController();
  final _link = TextEditingController();
  final _password = TextEditingController();
  bool _submitted = false;
  bool _showPassword = false;

  @override
  void dispose() {
    _title.dispose();
    _link.dispose();
    _password.dispose();
    super.dispose();
  }

  String? get _titleError => _submitted && _title.text.trim().isEmpty ? 'Give the meeting a title.' : null;

  String? get _linkError {
    if (!_submitted) return null;
    final link = _link.text.trim();
    if (link.isEmpty) return 'Paste the meeting link to continue.';
    final uri = Uri.tryParse(link.startsWith('http') ? link : 'https://$link');
    if (uri == null || !uri.host.contains('.')) return 'This doesn\'t look like a link. Check it and try again.';
    if (_type == CaptureType.gmeet && uri.host != 'meet.google.com') return 'Google Meet links start with meet.google.com.';
    return null;
  }

  String? get _passwordError => _submitted && _type == CaptureType.secret && _password.text.isEmpty ? 'Enter the meeting password.' : null;

  void _start() {
    setState(() => _submitted = true);
    if (_titleError != null || _linkError != null || _passwordError != null) return;
    Navigator.of(context).pop(CaptureSession(
      _title.text.trim(),
      _type,
      link: _link.text.trim(),
      password: _type == CaptureType.secret ? _password.text : null,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    void changed(_) => _submitted ? setState(() {}) : null;
    return DaDialog(
      title: 'Capture a meeting',
      subtitle: 'K joins, records and writes the recap.',
      body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Text('Meeting type', style: DaType.fieldLabel),
        const SizedBox(height: 6),
        SegmentedButton<CaptureType>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: CaptureType.gmeet, icon: Icon(Icons.videocam_outlined), label: Text('Google Meet')),
            ButtonSegment(value: CaptureType.general, icon: Icon(Icons.link_rounded), label: Text('General')),
            ButtonSegment(value: CaptureType.secret, icon: Icon(Icons.lock_outline_rounded), label: Text('Secret')),
          ],
          selected: {_type},
          onSelectionChanged: (s) => setState(() => _type = s.first),
        ),
        const SizedBox(height: DaSpace.s2),
        Text(
          switch (_type) {
            CaptureType.gmeet => 'A Google Meet video call.',
            CaptureType.general => 'Any other video meeting, e.g. Teams or Zoom.',
            CaptureType.secret => 'A meeting that needs a password to join.',
          },
          style: DaType.caption.copyWith(color: c.textMuted),
        ),
        const SizedBox(height: DaSpace.s4),
        DaField(label: 'Title', controller: _title, hint: 'e.g. Client call', errorText: _titleError, onChanged: changed),
        const SizedBox(height: DaSpace.s4),
        DaField(
          label: 'Meeting link',
          controller: _link,
          hint: _type == CaptureType.gmeet ? 'meet.google.com/abc-defg-hij' : 'Paste the link to the meeting',
          errorText: _linkError,
          onChanged: changed,
        ),
        if (_type == CaptureType.secret) ...[
          const SizedBox(height: DaSpace.s4),
          const Text('Password', style: DaType.fieldLabel),
          const SizedBox(height: 6),
          TextField(
            controller: _password,
            obscureText: !_showPassword,
            onChanged: changed,
            style: DaType.body.copyWith(color: c.textPrimary),
            decoration: InputDecoration(
              hintText: 'The password to join the meeting',
              errorText: _passwordError,
              suffixIcon: IconButton(
                tooltip: _showPassword ? 'Hide password' : 'Show password',
                icon: Icon(_showPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 18),
                onPressed: () => setState(() => _showPassword = !_showPassword),
              ),
            ),
          ),
        ],
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        FilledButton.icon(onPressed: _start, icon: const Icon(Icons.radio_button_checked_rounded), label: const Text('Start capturing')),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Golden meeting rules
// ---------------------------------------------------------------------------

const goldenRules = [
  ('Come prepared', 'Read the agenda and pre-reads before the meeting starts.'),
  ('Start and end on time', "Respect everyone's calendar. Finished early? Give the time back."),
  ('One voice at a time', 'Let people finish. It keeps the discussion clear and the transcript accurate.'),
  ('Say decisions out loud', "If it isn't said, it can't be in the recap."),
  ('Every task gets an owner and a date', '"Someone should…" isn\'t a task. Name a person and a deadline.'),
];

Future<void> showGoldenRulesDialog(BuildContext context) => showDialog<void>(
      context: context,
      builder: (context) {
        final c = DaColors.of(context);
        return DaDialog(
          title: '5 golden meeting rules',
          subtitle: 'Better meetings, better recaps.',
          body: Column(children: [
            for (var i = 0; i < goldenRules.length; i++)
              Container(
                padding: const EdgeInsets.symmetric(vertical: DaSpace.s3),
                decoration: BoxDecoration(border: i == 0 ? null : Border(top: BorderSide(color: c.borderSubtle))),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(
                    width: 32,
                    height: 32,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: c.bgSunken, shape: BoxShape.circle),
                    child: Text('${i + 1}', style: DaType.button.copyWith(color: c.textPrimary, fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(goldenRules[i].$1, style: DaType.bodyStrong.copyWith(fontWeight: FontWeight.w600, color: c.textPrimary)),
                      const SizedBox(height: 2),
                      Text(goldenRules[i].$2, style: DaType.caption.copyWith(fontSize: 14, height: 20 / 14, color: c.textMuted)),
                    ]),
                  ),
                ]),
              ),
          ]),
          actions: [FilledButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Got it'))],
        );
      },
    );

// ---------------------------------------------------------------------------
// Help (tabs: How it works · Status · Buttons · Privacy)
// ---------------------------------------------------------------------------

Future<void> showHelpDialog(BuildContext context) =>
    showDialog<void>(context: context, builder: (_) => const _HelpDialog());

class _HelpDialog extends StatefulWidget {
  const _HelpDialog();
  @override
  State<_HelpDialog> createState() => _HelpDialogState();
}

class _HelpDialogState extends State<_HelpDialog> {
  int _tab = 0;

  Widget _legend(Widget left, String text) {
    final c = DaColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: DaSpace.s3),
      decoration: BoxDecoration(border: Border(top: BorderSide(color: c.borderSubtle))),
      child: Row(children: [
        SizedBox(width: 170, child: Align(alignment: Alignment.centerLeft, child: ExcludeSemantics(child: left))),
        const SizedBox(width: DaSpace.s4),
        Expanded(child: Text(text, style: DaType.caption.copyWith(fontSize: 14, height: 20 / 14, color: c.textMuted))),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    final steps = [
      ('Send K or capture a meeting.', 'K joins the video call as a participant called "K (notetaker)". In-person meetings are recorded on your device.'),
      ('K announces the recording.', 'A short notice appears in the meeting chat so everyone knows.'),
      ('K transcribes as people speak.', "Each line gets the speaker's name and a timestamp. Your company vocabulary helps with acronyms."),
      ('The recap arrives about 5 minutes later.', 'Summary, decisions and action items, sent to everyone who attended.'),
      ('K follows up on action items', "the day before and on the due date, until they're done."),
    ];
    final body = switch (_tab) {
      0 => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (var i = 0; i < steps.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: DaSpace.s2),
              child: Text.rich(TextSpan(style: DaType.caption.copyWith(fontSize: 14, height: 20 / 14, color: c.textPrimary), children: [
                TextSpan(text: '${i + 1}. '),
                TextSpan(text: '${steps[i].$1} ', style: const TextStyle(fontWeight: FontWeight.w600)),
                TextSpan(text: steps[i].$2),
              ])),
            ),
        ]),
      1 => Column(children: [
          _legend(const DaMeetingStatusChip(MeetingStatus.kJoins), 'K is scheduled to join this meeting.'),
          _legend(const DaMeetingStatusChip(MeetingStatus.recording), 'K is in the meeting now and recording.'),
          _legend(const DaMeetingStatusChip(MeetingStatus.processing), 'The meeting has ended. K is writing the transcript and recap.'),
          _legend(const DaMeetingStatusChip(MeetingStatus.transcribed), 'The transcript and recap are ready.'),
          _legend(const DaMeetingStatusChip(MeetingStatus.failed), 'Something went wrong, e.g. an expired link. Open the meeting to see why and what to do.'),
          _legend(const DaMeetingStatusChip(MeetingStatus.notRecorded), "K wasn't in this meeting."),
        ]),
      2 => Column(children: [
          _legend(FilledButton.icon(onPressed: () {}, icon: const Icon(Icons.radio_button_checked_rounded), label: const Text('Capture meeting')),
              'Start recording a meeting now: paste a link, record in person, or upload a file.'),
          _legend(OutlinedButton(onPressed: () {}, child: const Text('Send K')), 'K joins this meeting from your calendar when it starts.'),
          _legend(OutlinedButton.icon(onPressed: () {}, icon: const Icon(Icons.stop_rounded), label: const Text('Stop capturing')),
              'K leaves the meeting and starts writing the recap.'),
          _legend(Checkbox(value: true, onChanged: (_) {}), 'Mark one of your action items as done. K stops reminding you.'),
          _legend(const Icon(Icons.view_sidebar_outlined), 'Collapse or expand the sidebar.'),
          _legend(const Icon(Icons.more_horiz_rounded), 'More actions, e.g. copy the recap link, export the transcript, delete a recording.'),
        ]),
      _ => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (final t in [
            'Anyone in the meeting can remove K from the participant list. Recording stops immediately.',
            'Recordings and transcripts are only visible to people who attended.',
            "You can delete a recording at any time from the meeting's “…” menu.",
          ])
            Padding(padding: const EdgeInsets.only(bottom: DaSpace.s2), child: Text(t, style: DaType.caption.copyWith(fontSize: 14, height: 20 / 14, color: c.textPrimary))),
        ]),
    };
    return DaDialog(
      title: 'Help',
      wide: true,
      body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        DefaultTabController(
          length: 4,
          initialIndex: _tab,
          child: TabBar(
            isScrollable: true,
            onTap: (i) => setState(() => _tab = i),
            tabs: const [Tab(text: 'How transcription works'), Tab(text: 'Status'), Tab(text: 'Buttons'), Tab(text: 'Privacy')],
          ),
        ),
        const SizedBox(height: DaSpace.s4),
        body,
      ]),
      actions: [
        OutlinedButton(onPressed: () {}, child: const Text('Contact support')), // TODO: support link
        FilledButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Close')),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Confirm destructive action
// ---------------------------------------------------------------------------

/// Returns true if the user confirms. Name what is lost and that it can't be undone.
Future<bool> confirmDestructive(BuildContext context, {required String title, required String body, required String confirmLabel}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) {
      final c = DaColors.of(context);
      return DaDialog(
        title: title,
        body: Text(body, style: DaType.body.copyWith(color: c.textMuted)),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          OutlinedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: OutlinedButton.styleFrom(foregroundColor: c.error, side: BorderSide(color: c.error)),
            child: Text(confirmLabel),
          ),
        ],
      );
    },
  );
  return ok ?? false;
}
