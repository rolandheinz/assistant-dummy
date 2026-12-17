// Dialogs: capture meeting, golden meeting rules, help, confirm destructive.
// HTML reference: dialogs at the end of reference/digital-assistant-clickdummy.html

import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../theme/da_tokens.dart';
import 'da_components.dart';

/// Opens a dialog with Forui's route (fade + scale, blurred barrier). [builder]
/// returns a [DaDialog].
Future<T?> showDaDialog<T>(BuildContext context, WidgetBuilder builder) => showFDialog<T>(
      context: context,
      builder: (context, _, animation) => _DialogAnimation(animation: animation, child: builder(context)),
    );

/// Passes the route animation from [showDaDialog] down to [DaDialog].
class _DialogAnimation extends InheritedWidget {
  const _DialogAnimation({required this.animation, required super.child});
  final Animation<double> animation;

  @override
  bool updateShouldNotify(_DialogAnimation old) => animation != old.animation;
}

/// Common dialog frame: title (+ subtitle), close button, body, actions
/// bottom-right. Forui [FDialog]; open it with [showDaDialog].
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
    return FDialog(
      animation: context.dependOnInheritedWidgetOfExactType<_DialogAnimation>()?.animation,
      semanticsLabel: title,
      constraints: BoxConstraints(maxWidth: wide ? DaLayout.dialogWideMaxWidth : DaLayout.dialogMaxWidth),
      builder: (context, _) => Padding(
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
              DaIconButton(icon: FLucideIcons.x, tooltip: 'Close', onPress: () => Navigator.of(context).pop()),
            ]),
            const SizedBox(height: DaSpace.s4),
            Flexible(child: SingleChildScrollView(child: body)),
            if (actions.isNotEmpty) ...[
              const SizedBox(height: DaSpace.s4),
              Wrap(alignment: WrapAlignment.end, spacing: DaSpace.s2, runSpacing: DaSpace.s2, children: actions),
            ],
          ]),
        ),
    );
  }
}

// ---------------------------------------------------------------------------
// Capture meeting
// ---------------------------------------------------------------------------

/// Opens the capture dialog and, if the user starts capturing, starts the
/// live capture and opens its live transcript on Meetings. K can only be in one
/// meeting at a time: while it is in one, this says so. Used by the sidebar.
Future<void> captureMeeting(BuildContext context) async {
  final app = AppStateScope.of(context);
  if (app.liveCapture case final live?) {
    return showDaToast(context, 'K is still in “${live.title}”. Stop that capture first.', actionLabel: 'Open', onAction: () => app.openMeeting(live.id));
  }
  final s = await showCaptureDialog(context);
  if (s == null || !context.mounted) return;
  app.openMeeting(app.startCapture(s).id);
  showDaToast(context, 'K is joining the meeting');
}

/// Returns a [CaptureSession] when the user starts capturing, else null.
Future<CaptureSession?> showCaptureDialog(BuildContext context) =>
    showDaDialog<CaptureSession>(context, (_) => const _CaptureDialog());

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
    final compact = DaLayout.isCompact(context);
    return DaDialog(
      title: 'Capture a meeting',
      subtitle: 'K joins, records and writes the recap.',
      body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Text('Meeting type', style: DaType.fieldLabel),
        const SizedBox(height: 6),
        // Segmented control: Forui tabs, each with its one-line explanation.
        FTabs(
          control: .lifted(index: _type.index, onChange: (i) => setState(() => _type = CaptureType.values[i])),
          children: [
            for (final (type, icon, label, help) in const [
              (CaptureType.gmeet, FLucideIcons.video, 'Google Meet', 'A Google Meet video call.'),
              (CaptureType.general, FLucideIcons.link, 'General', 'Any other video meeting, e.g. Teams or Zoom.'),
              (CaptureType.secret, FLucideIcons.lock, 'Secret', 'A meeting that needs a password to join.'),
            ])
              FTabEntry(
                // Phones: text only, so the three labels fit.
                label: Row(mainAxisSize: MainAxisSize.min, children: [
                  if (!compact) ...[Icon(icon, size: 16), const SizedBox(width: 6)],
                  Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
                ]),
                child: SizedBox(width: double.infinity, child: Text(help, key: ValueKey(type), style: DaType.caption.copyWith(color: c.textMuted))),
              ),
          ],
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
          DaField(
            label: 'Password',
            password: true,
            controller: _password,
            hint: 'The password to join the meeting',
            errorText: _passwordError,
            onChanged: changed,
          ),
        ],
      ]),
      actions: [
        FButton(variant: .ghost, mainAxisSize: .min, onPress: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        FButton(
          mainAxisSize: .min,
          onPress: _start,
          prefix: const Icon(FLucideIcons.circleDot),
          child: const Text('Start capturing'),
        ),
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

Future<void> showGoldenRulesDialog(BuildContext context) => showDaDialog<void>(
      context,
      (context) {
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
          actions: [FButton(mainAxisSize: .min, onPress: () => Navigator.of(context).pop(), child: const Text('Got it'))],
        );
      },
    );

// ---------------------------------------------------------------------------
// Help (tabs: How it works · Status · Buttons · Privacy)
// ---------------------------------------------------------------------------

Future<void> showHelpDialog(BuildContext context) =>
    showDaDialog<void>(context, (_) => const _HelpDialog());

class _HelpDialog extends StatefulWidget {
  const _HelpDialog();
  @override
  State<_HelpDialog> createState() => _HelpDialogState();
}

class _HelpDialogState extends State<_HelpDialog> {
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
      ('K transcribes as people speak.', "Open the meeting to read along live. Each line gets the speaker's name and a timestamp, and your company vocabulary helps with acronyms."),
      ('The recap arrives about 5 minutes later.', 'Summary, decisions and action items, sent to everyone who attended.'),
      ('K follows up on action items', "the day before and on the due date, until they're done."),
    ];
    final tabs = <(String, Widget)>[
      ('How transcription works', Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (var i = 0; i < steps.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: DaSpace.s2),
              child: Text.rich(TextSpan(style: DaType.caption.copyWith(fontSize: 14, height: 20 / 14, color: c.textPrimary), children: [
                TextSpan(text: '${i + 1}. '),
                TextSpan(text: '${steps[i].$1} ', style: const TextStyle(fontWeight: FontWeight.w600)),
                TextSpan(text: steps[i].$2),
              ])),
            ),
        ])),
      ('Status', Column(children: [
          _legend(const DaMeetingStatusChip(MeetingStatus.kJoins), 'K is scheduled to join this meeting.'),
          _legend(const DaMeetingStatusChip(MeetingStatus.recording), 'K is in the meeting now. Open it to read along live.'),
          _legend(const DaMeetingStatusChip(MeetingStatus.processing), 'The meeting has ended. K is writing the transcript and recap.'),
          _legend(const DaMeetingStatusChip(MeetingStatus.transcribed), 'The transcript and recap are ready.'),
          _legend(const DaMeetingStatusChip(MeetingStatus.failed), 'Something went wrong, e.g. an expired link. Open the meeting to see why and what to do.'),
          _legend(const DaMeetingStatusChip(MeetingStatus.notRecorded), "K wasn't in this meeting."),
        ])),
      ('Buttons', Column(children: [
          _legend(FButton(variant: .outline, mainAxisSize: .min, onPress: () {}, prefix: const Icon(FLucideIcons.circleDot), child: const Text('Capture meeting')),
              'In the sidebar, on every screen. Start recording a meeting now: Google Meet, any other video meeting, or one with a password.'),
          _legend(FButton(variant: .outline, mainAxisSize: .min, onPress: () {}, child: const Text('Send K')), 'K joins this meeting from your calendar when it starts.'),
          _legend(FButton(variant: .outline, mainAxisSize: .min, onPress: () {}, prefix: const Icon(FLucideIcons.square), child: const Text('Stop capturing')),
              'K leaves the meeting and prepares the recap. A progress bar shows how far it is. Stopped by mistake? Press Resume.'),
          _legend(const FCheckbox(value: true), 'Mark one of your action items as done. K stops reminding you.'),
          _legend(const Icon(FLucideIcons.panelLeft), 'Collapse or expand the sidebar.'),
          _legend(const Icon(FLucideIcons.ellipsis), 'More actions, e.g. copy the recap link, export the transcript, delete a recording.'),
        ])),
      ('Privacy', Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (final t in [
            'Anyone in the meeting can remove K from the participant list. Recording stops immediately.',
            'Recordings and transcripts are only visible to people who attended.',
            "You can delete a recording at any time from the meeting's “…” menu.",
          ])
            Padding(padding: const EdgeInsets.only(bottom: DaSpace.s2), child: Text(t, style: DaType.caption.copyWith(fontSize: 14, height: 20 / 14, color: c.textPrimary))),
        ])),
    ];
    return DaDialog(
      title: 'Help',
      wide: true,
      body: FTabs(
        scrollable: true,
        children: [for (final (label, body) in tabs) FTabEntry(label: Text(label), child: body)],
      ),
      actions: [
        FButton(
          variant: .outline,
          mainAxisSize: .min,
          onPress: () {
            final app = AppStateScope.of(context);
            Navigator.of(context).pop();
            app.startTour();
          },
          child: const Text('Take the tour'),
        ),
        FButton(variant: .outline, mainAxisSize: .min, onPress: () {}, child: const Text('Contact support')), // TODO: support link
        FButton(mainAxisSize: .min, onPress: () => Navigator.of(context).pop(), child: const Text('Close')),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Legal (profile menu)
// ---------------------------------------------------------------------------

/// Imprint, privacy, terms and the AI notice, plus the open-source licences
/// (Flutter collects those automatically).
/// TODO(legal): replace the placeholder texts with the approved ones.
Future<void> showLegalDialog(BuildContext context) =>
    showDaDialog<void>(context, (_) => const _LegalDialog());

class _LegalDialog extends StatelessWidget {
  const _LegalDialog();

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    Widget section(List<(String, String)> parts) => SizedBox(
          width: double.infinity,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (final (title, body) in parts)
            Padding(
              padding: const EdgeInsets.only(bottom: DaSpace.s4),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: DaType.bodyStrong.copyWith(fontWeight: FontWeight.w600, color: c.textPrimary)),
                const SizedBox(height: 2),
                Text(body, style: DaType.caption.copyWith(fontSize: 14, height: 20 / 14, color: c.textMuted)),
              ]),
            ),
          ]),
        );
    final tabs = <(String, Widget)>[
      ('Imprint', section(const [
        ('Provider', '[Company name, legal form]\n[Street and number], [Postcode] [City], [Country]'),
        ('Contact', '[Email address] · [Phone number]'),
        ('Represented by', '[Managing directors]'),
        ('Register', '[Commercial register, number] · VAT ID [number]'),
      ])),
      ('Privacy', section(const [
        ('What K processes', 'Meeting audio, transcripts, recaps, action items and the acronyms in your Dictionary. Only for meetings K was sent to or you captured.'),
        ('Who can see it', 'Recordings and transcripts are only visible to people who attended. Admins can’t read them.'),
        ('How long it’s kept', '[Retention period, e.g. 12 months]. You can delete a recording at any time from the meeting’s “…” menu.'),
        ('Your rights', 'Access, correction, deletion and objection: contact [data protection officer, email].'),
      ])),
      ('Terms', section(const [
        ('Terms of use', '[Link or text of the terms of use, approved by the legal team.]'),
        ('Acceptable use', 'Tell people that K is recording. Anyone in a meeting can remove K, and recording stops immediately.'),
      ])),
      ('AI notice', section(const [
        ('K is an AI assistant', 'Transcripts, recaps and answers are generated automatically and can be wrong. Check important details.'),
        ('Your data and the model', '[Which AI provider is used and whether data is used for training. To be confirmed by the legal team.]'),
      ])),
    ];
    return DaDialog(
      title: 'Legal',
      subtitle: 'Placeholder texts: to be replaced with the approved versions.',
      wide: true,
      body: FTabs(
        scrollable: true,
        children: [for (final (label, body) in tabs) FTabEntry(label: Text(label), child: body)],
      ),
      actions: [
        FButton(
          variant: .outline,
          mainAxisSize: .min,
          onPress: () => showLicensePage(context: context, applicationName: 'Digital Assistant'),
          child: const Text('Open-source licences'),
        ),
        FButton(mainAxisSize: .min, onPress: () => Navigator.of(context).pop(), child: const Text('Close')),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Confirm destructive action
// ---------------------------------------------------------------------------

/// Returns true if the user confirms. Name what is lost and that it can't be undone.
Future<bool> confirmDestructive(BuildContext context, {required String title, required String body, required String confirmLabel}) async {
  final ok = await showDaDialog<bool>(
    context,
    (context) {
      final c = DaColors.of(context);
      return DaDialog(
        title: title,
        body: Text(body, style: DaType.body.copyWith(color: c.textMuted)),
        actions: [
          FButton(variant: .ghost, mainAxisSize: .min, onPress: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          FButton(variant: .destructive, mainAxisSize: .min, onPress: () => Navigator.of(context).pop(true), child: Text(confirmLabel)),
        ],
      );
    },
  );
  return ok ?? false;
}
