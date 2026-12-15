// Your K (customization; Appearance and Voice are in your_k_tabs.dart), Data Insights, Settings, Sign in. HTML: #customization,
// #insights, #preferences and #login in the click dummy.

import 'dart:async';

import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../orb/k_orb.dart';
import '../orb/orb_style.dart';
import '../theme/da_tokens.dart';
import '../widgets/da_components.dart';
import '../widgets/da_shell.dart';
import 'your_k_tabs.dart';

/// Page tabs that switch the content below (Forui [FTabs]), like the click dummy.
class _Tabs extends StatelessWidget {
  const _Tabs({required this.labels, required this.pages});
  final List<String> labels;
  final List<Widget> pages;

  @override
  Widget build(BuildContext context) => FTabs(
        scrollable: true,
        children: [
          for (final (i, l) in labels.indexed)
            FTabEntry(label: Text(l), child: Padding(padding: const EdgeInsets.only(top: DaSpace.s2), child: pages[i])),
        ],
      );
}

// ---------------------------------------------------------------------------
// Customization
// ---------------------------------------------------------------------------

class CustomizationScreen extends StatefulWidget {
  const CustomizationScreen({super.key});
  @override
  State<CustomizationScreen> createState() => _CustomizationScreenState();
}

class _CustomizationScreenState extends State<CustomizationScreen> {
  String _tone = 'Neutral';
  String _length = 'Short';
  String _language = 'Detect automatically';
  bool _autoJoin = false;
  final Map<String, bool> _sections = {'Summary': true, 'Decisions': true, 'Action items': true, 'Open questions': false, 'Full transcript': false};
  String _sendTo = 'All attendees';

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    Widget seg(List<String> opts, String v, ValueChanged<String> on) => SizedBox(
          width: 100.0 * opts.length,
          child: DaSegmented<String>(
            options: [for (final o in opts) (o, o, null)],
            value: v,
            onChanged: (o) => setState(() => on(o)),
          ),
        );

    final assistant = DaCard(
      child: Column(children: [
        DaSettingRow(first: true, title: 'Tone', description: 'How K writes in chat and recaps.', control: seg(['Formal', 'Neutral', 'Friendly'], _tone, (v) => _tone = v)),
        DaSettingRow(title: 'Summary length', control: seg(['Short', 'Detailed'], _length, (v) => _length = v)),
        DaSettingRow(
          title: 'Meeting language',
          description: 'K detects it automatically. Set a default for mixed meetings.',
          control: SizedBox(
            width: 200,
            child: FSelect<String>(
              items: const {'Detect automatically': 'Detect automatically', 'English': 'English', 'German': 'German'},
              control: .managed(initial: _language, onChange: (v) => setState(() => _language = v ?? _language)),
            ),
          ),
        ),
        DaSwitchRow(title: 'Join my meetings automatically', description: 'K joins every video meeting in your calendar.', value: _autoJoin, onChanged: (v) => setState(() => _autoJoin = v)),
        const DaSwitchRow(title: 'Announce recording in the meeting chat', description: 'Always on, so everyone knows K is recording.', value: true, locked: true),
      ]),
    );

    final recaps = DaCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        DaHeading('What goes into a recap', caption: 'K puts these sections in every recap, in this order.'),
        const SizedBox(height: DaSpace.s3),
        for (final e in _sections.entries)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: DaSpace.s2),
            child: FCheckbox(
              label: Text(e.key),
              value: e.value,
              onChange: (v) => setState(() => _sections[e.key] = v),
            ),
          ),
        const FDivider(style: .delta(padding: .value(EdgeInsets.symmetric(vertical: DaSpace.s4)))),
        Text('Send the recap to', style: DaType.bodyStrong.copyWith(fontWeight: FontWeight.w600, color: c.textPrimary)),
        const SizedBox(height: DaSpace.s2),
        for (final o in const ['All attendees', 'Only me'])
          Padding(
            padding: const EdgeInsets.symmetric(vertical: DaSpace.s2),
            child: FRadio(label: Text(o), value: _sendTo == o, onChange: (_) => setState(() => _sendTo = o)),
          ),
        const SizedBox(height: DaSpace.s3),
        Align(
          alignment: Alignment.centerRight,
          child: FButton(mainAxisSize: .min, onPress: () => showDaToast(context, 'Recap settings saved'), child: const Text('Save')),
        ),
      ]),
    );

    final vocab = DaCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Wrap(alignment: WrapAlignment.spaceBetween, spacing: DaSpace.s3, runSpacing: DaSpace.s3, children: [
          DaHeading('Company vocabulary', caption: 'Acronyms and terms K uses in every transcript. Admins approve new entries.'),
          FButton(variant: .outline, mainAxisSize: .min, onPress: () {}, prefix: const Icon(FLucideIcons.plus), child: const Text('Suggest a term')), // TODO: dialog
        ]),
        const SizedBox(height: DaSpace.s4),
        FTextField(
          hint: 'Search terms',
          prefixBuilder: (context, style, variants) => const Padding(
            padding: EdgeInsets.only(left: DaSpace.s3),
            child: Icon(FLucideIcons.search, size: 18),
          ),
        ),
        const SizedBox(height: DaSpace.s3),
        for (final (term, meaning, ctx, lang, approved) in const [
          ('ARR', 'Annual recurring revenue', 'Finance and sales', 'EN', true),
          ('KW', 'Kalenderwoche', 'Calendar week, e.g. “bis KW 48”', 'DE', true),
          ('GTM', 'Go-to-market', 'Launch planning', 'EN', false),
        ])
          Container(
            padding: const EdgeInsets.symmetric(vertical: DaSpace.s3),
            decoration: BoxDecoration(border: Border(top: BorderSide(color: c.borderSubtle))),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(width: 72, child: Text(term, style: DaType.bodyStrong.copyWith(fontWeight: FontWeight.w600, color: c.textPrimary))),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(meaning, style: DaType.body.copyWith(color: c.textPrimary)),
                  Text(ctx, style: DaType.caption.copyWith(color: c.textMuted)),
                ]),
              ),
              DaChip(lang),
              const SizedBox(width: DaSpace.s2),
              approved
                  ? const DaChip('Approved', tone: DaChipTone.muted, icon: FLucideIcons.check)
                  : const DaChip('Waiting for review', tone: DaChipTone.filled, icon: FLucideIcons.clock),
            ]),
          ),
      ]),
    );

    return DaShell(
      body: DaPage(maxWidth: 960, children: [
        const DaPageHeader(title: 'Your K', caption: 'How K looks, sounds and works for you'),
        const SizedBox(height: DaSpace.s6),
        _Tabs(
          labels: const ['Appearance', 'Voice', 'Assistant', 'Recaps', 'Vocabulary'],
          pages: [const KAppearanceTab(), const KVoiceTab(), assistant, recaps, vocab],
        ),
      ]),
    );
  }
}

// ---------------------------------------------------------------------------
// Data Insights
// ---------------------------------------------------------------------------

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key});
  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  String _range = 'Quarter';

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    final compact = DaLayout.isCompact(context);
    Widget stat(String label, String value, String note) => DaCard(
          padding: const EdgeInsets.all(DaSpace.s5),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            DaLabel(label),
            const SizedBox(height: 6),
            Text(value, style: DaType.stat.copyWith(color: c.textPrimary)),
            Text(note, style: DaType.caption.copyWith(color: c.textMuted)),
          ]),
        );
    const weeks = [2, 3, 2, 4, 3, 4, 5, 6, 4, 5, 4, 5];
    Widget hbar(String label, double v, String n) => Padding(
          padding: const EdgeInsets.symmetric(vertical: DaSpace.s2),
          child: Row(children: [
            // Label and bar share the width, so narrow cards don't overflow.
            Expanded(flex: 2, child: Text(label, overflow: TextOverflow.ellipsis, style: DaType.body.copyWith(color: c.textPrimary))),
            const SizedBox(width: DaSpace.s2),
            Expanded(flex: 3, child: DaProgress(v, semanticLabel: '$label $n')),
            SizedBox(width: 48, child: Text(n, textAlign: TextAlign.right, style: DaType.body.copyWith(color: c.textPrimary))),
          ]),
        );

    return DaShell(
      body: DaPage(maxWidth: 1240, children: [
        DaPageHeader(title: 'Data Insights', caption: 'Sample data · last 12 weeks', actions: [
          SizedBox(
            width: 280,
            child: DaSegmented<String>(
              options: const [('Month', 'Month', null), ('Quarter', 'Quarter', null), ('Year', 'Year', null)],
              value: _range,
              onChanged: (v) => setState(() => _range = v),
            ),
          ),
          FButton(variant: .outline, mainAxisSize: .min, onPress: () {}, prefix: const Icon(FLucideIcons.download), child: const Text('Export')),
        ]),
        const SizedBox(height: DaSpace.s6),
        LayoutBuilder(builder: (context, box) {
          final cols = box.maxWidth > 900 ? 4 : (box.maxWidth > 500 ? 2 : 1);
          final w = (box.maxWidth - DaSpace.s4 * (cols - 1)) / cols;
          return Wrap(spacing: DaSpace.s4, runSpacing: DaSpace.s4, children: [
            for (final s in [
              stat('Meetings captured', '46', '+8 vs last quarter'),
              stat('Hours transcribed', '38.5', 'Avg. 50 min per meeting'),
              stat('Action items done', '81%', '+6 points'),
              stat('Time to recap', '4 min', 'After the meeting ends'),
            ])
              SizedBox(width: w, child: s),
          ]);
        }),
        const SizedBox(height: DaSpace.s6),
        DaCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            DaHeading('Meetings captured per week'),
            const SizedBox(height: DaSpace.s4),
            Semantics(
              label: 'Meetings captured per week, 12 weeks, between 2 and 6',
              child: SizedBox(
                height: 200,
                child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  for (var i = 0; i < weeks.length; i++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                          // Bars share the height left after the label, so a
                          // larger text size can't push the chart out of its box.
                          Expanded(
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: FractionallySizedBox(
                                heightFactor: weeks[i] / weeks.reduce((a, b) => a > b ? a : b),
                                child: Container(
                                  constraints: const BoxConstraints(maxWidth: 28),
                                  decoration: BoxDecoration(color: c.primary, borderRadius: const BorderRadius.vertical(top: Radius.circular(4))),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text('W${38 + i}', style: DaType.label.copyWith(letterSpacing: 0, color: c.textMuted)),
                        ]),
                      ),
                    ),
                ]),
              ),
            ),
          ]),
        ),
        const SizedBox(height: DaSpace.s6),
        Builder(builder: (context) {
          final actions = DaCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            DaHeading('Action items by status'),
            hbar('Done', .81, '97'), hbar('Open', .14, '17'), hbar('Overdue', .05, '6'),
          ]));
          final transcription = DaCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            DaHeading('Transcription status'),
            hbar('Transcribed', .91, '42'), hbar('Failed', .04, '2'), hbar('Not recorded', .04, '2'),
          ]));
          // Column on phones (no Flexible in an unbounded scroll direction), Row otherwise.
          return compact
              ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [actions, const SizedBox(height: DaSpace.s6), transcription])
              : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(child: actions),
                  const SizedBox(width: DaSpace.s6),
                  Expanded(child: transcription),
                ]);
        }),
      ]),
    );
  }
}

// ---------------------------------------------------------------------------
// Settings (opened from the profile menu)
// ---------------------------------------------------------------------------

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _recapReady = true, _reminders = true, _digest = false;

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    final compact = DaLayout.isCompact(context);
    Widget dropdown(String label, String value, List<String> options) => FSelect<String>(
          label: Text(label),
          items: {for (final o in options) o: o},
          control: .managed(initial: value), // TODO: save
        );
    final fields = [
      const DaField(label: 'Display name', initialValue: 'Mara Köhler'),
      dropdown('Role', 'Product manager', const ['Product manager', 'Designer', 'Engineer', 'Other']),
      const DaField(label: 'Team', initialValue: 'Growth'),
      dropdown('App language', 'English', const ['English', 'Deutsch']),
    ];
    Widget pair(Widget a, Widget b) => compact
        ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [a, const SizedBox(height: DaSpace.s4), b])
        : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: a), const SizedBox(width: DaSpace.s5), Expanded(child: b)]);
    final profile = DaCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          const DaInitials('MK', size: 56),
          const SizedBox(width: DaSpace.s4),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Mara Köhler', style: DaType.bodyStrong.copyWith(fontWeight: FontWeight.w600, color: c.textPrimary)),
            Text('mara@company.com', style: DaType.caption.copyWith(color: c.textMuted)),
          ]),
        ]),
        const SizedBox(height: DaSpace.s5),
        pair(fields[0], fields[1]),
        const SizedBox(height: DaSpace.s4),
        pair(fields[2], fields[3]),
        const SizedBox(height: DaSpace.s4),
        const DaField(
          label: "What you're working on",
          initialValue: 'Pricing, onboarding, enterprise clients',
          helper: 'Helps K put the right things first in recaps. Only K uses this.',
        ),
        const SizedBox(height: DaSpace.s5),
        Wrap(alignment: WrapAlignment.end, spacing: DaSpace.s2, children: [
          FButton(variant: .ghost, mainAxisSize: .min, onPress: () {}, child: const Text('Cancel')),
          FButton(mainAxisSize: .min, onPress: () => showDaToast(context, 'Changes saved'), child: const Text('Save changes')),
        ]),
      ]),
    );
    final notify = DaCard(
      child: Column(children: [
        DaSwitchRow(first: true, title: 'Recap ready', description: 'When a meeting recap is available.', value: _recapReady, onChanged: (v) => setState(() => _recapReady = v)),
        DaSwitchRow(title: 'Action item reminders', description: 'The day before and on the due date.', value: _reminders, onChanged: (v) => setState(() => _reminders = v)),
        DaSwitchRow(title: 'Email digest', description: 'A short summary every morning.', value: _digest, onChanged: (v) => setState(() => _digest = v)),
      ]),
    );
    final appearance = DaCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        DaHeading('Appearance', caption: 'Dark is the default.'),
        const SizedBox(height: DaSpace.s3),
        ConstrainedBox(constraints: const BoxConstraints(maxWidth: 420), child: const AppearancePicker()),
      ]),
    );
    return DaShell(
      body: DaPage(maxWidth: 960, children: [
        const DaPageHeader(title: 'Settings'),
        const SizedBox(height: DaSpace.s6),
        _Tabs(labels: const ['Profile', 'Notifications', 'Appearance'], pages: [profile, notify, appearance]),
      ]),
    );
  }
}

// ---------------------------------------------------------------------------
// Sign in (no sidebar)
// ---------------------------------------------------------------------------

/// Sign in. K's orb (the user's own look) greets, listens while you type and
/// thinks while you're signed in; a soft glow in its colours sits behind.
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});
  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  /// Greets with Speaking, then Idle.
  OrbMode _mode = OrbMode.speaking;
  bool _typing = false;
  bool _busy = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1800), () => setState(() => _mode = _typing ? OrbMode.listening : OrbMode.idle));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _focus(bool hasFocus) {
    _typing = hasFocus;
    if (_busy) return;
    _timer?.cancel();
    setState(() => _mode = hasFocus ? OrbMode.listening : OrbMode.idle);
  }

  /// K thinks for a moment, then signs in. TODO(auth): the real sign-in call.
  void _signIn() {
    _timer?.cancel();
    setState(() {
      _busy = true;
      _mode = OrbMode.thinking;
    });
    final app = AppStateScope.of(context);
    _timer = Timer(const Duration(milliseconds: 900), app.signIn);
  }

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    final app = AppStateScope.of(context);
    final compact = DaLayout.isCompact(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final (a, b) = app.kColors;
    return Scaffold(
      body: Stack(children: [
        // Soft glow in K's colours, behind everything.
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, compact ? -0.75 : -0.6),
                  radius: compact ? 1.1 : 0.8,
                  colors: [a.withValues(alpha: dark ? 0.2 : 0.16), b.withValues(alpha: dark ? 0.08 : 0.06), b.withValues(alpha: 0)],
                  stops: const [0, 0.45, 1],
                ),
              ),
            ),
          ),
        ),
        Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(DaSpace.s6),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Center(
                  child: KOrb(
                    look: app.kLook,
                    palette: app.kPalette,
                    energy: app.kEnergy,
                    calm: app.kCalm,
                    mode: _mode,
                    size: compact ? 132 : 176,
                    semanticLabel: 'K, ${_mode.label.toLowerCase()}',
                  ),
                ),
                const SizedBox(height: DaSpace.s5),
                Text('Digital Assistant', textAlign: TextAlign.center, style: DaType.wordmark.copyWith(fontSize: 28, height: 34 / 28, letterSpacing: -0.84, color: c.textPrimary)),
                const SizedBox(height: DaSpace.s1),
                Text('Hi, I’m K. I take notes in your meetings.', textAlign: TextAlign.center, style: DaType.body.copyWith(color: c.textMuted)),
                const SizedBox(height: DaSpace.s6),
                DaCard(
                  padding: const EdgeInsets.all(28),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    DaHeading('Sign in', caption: 'Use your work account.'),
                    const SizedBox(height: DaSpace.s4),
                    Focus(onFocusChange: _focus, skipTraversal: true, canRequestFocus: false, child: const DaField(label: 'Work email', hint: 'name@company.com')),
                    const SizedBox(height: DaSpace.s4),
                    // TODO(auth): or SSO only
                    Focus(onFocusChange: _focus, skipTraversal: true, canRequestFocus: false, child: const DaField(label: 'Password', password: true)),
                    const SizedBox(height: DaSpace.s4),
                    FButton(onPress: _busy ? null : _signIn, child: Text(_busy ? 'Signing in…' : 'Sign in')),
                    const SizedBox(height: DaSpace.s2),
                    FButton(variant: .outline, onPress: _busy ? null : _signIn, child: const Text('Sign in with SSO')),
                  ]),
                ),
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}
