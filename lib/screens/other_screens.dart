// Customization, Data Insights, Settings, Sign in. HTML: #customization,
// #insights, #preferences and #login in the click dummy.

import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../theme/da_tokens.dart';
import '../widgets/da_components.dart';
import '../widgets/da_shell.dart';
import 'acronyms_section.dart';

/// Scrollable page frame used by the simple screens.
class _Page extends StatelessWidget {
  const _Page({required this.children, this.maxWidth = DaLayout.contentMaxWidth});
  final List<Widget> children;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < DaLayout.breakpointCompact;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(compact ? DaSpace.s4 : DaSpace.s10, DaSpace.s8, compact ? DaSpace.s4 : DaSpace.s10, DaSpace.s12),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
        ),
      ),
    );
  }
}

/// Tabs that switch content below (no swipe), like the click dummy.
class _Tabs extends StatefulWidget {
  const _Tabs({required this.labels, required this.pages});
  final List<String> labels;
  final List<Widget> pages;
  @override
  State<_Tabs> createState() => _TabsState();
}

class _TabsState extends State<_Tabs> {
  int _i = 0;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        DefaultTabController(
          length: widget.labels.length,
          child: TabBar(isScrollable: true, onTap: (i) => setState(() => _i = i), tabs: [for (final l in widget.labels) Tab(text: l)]),
        ),
        const SizedBox(height: DaSpace.s6),
        widget.pages[_i],
      ]);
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
    Widget seg(List<String> opts, String v, ValueChanged<String> on) => SegmentedButton<String>(
          showSelectedIcon: false,
          segments: [for (final o in opts) ButtonSegment(value: o, label: Text(o))],
          selected: {v},
          onSelectionChanged: (s) => setState(() => on(s.first)),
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
            child: DropdownButtonFormField<String>(
              isExpanded: true,
              initialValue: _language,
              items: const [
                DropdownMenuItem(value: 'Detect automatically', child: Text('Detect automatically')),
                DropdownMenuItem(value: 'English', child: Text('English')),
                DropdownMenuItem(value: 'German', child: Text('German')),
              ],
              onChanged: (v) => setState(() => _language = v ?? _language),
            ),
          ),
        ),
        DaSwitchRow(title: 'Join my meetings automatically', description: 'K joins every video meeting in your calendar.', value: _autoJoin, onChanged: (v) => setState(() => _autoJoin = v)),
        const DaSwitchRow(title: 'Announce recording in the meeting chat', description: 'Always on, so everyone knows K is recording.', value: true, locked: true),
      ]),
    );

    final recaps = DaCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('What goes into a recap', style: DaType.heading.copyWith(color: c.textPrimary)),
        Text('K puts these sections in every recap, in this order.', style: DaType.caption.copyWith(color: c.textMuted)),
        const SizedBox(height: DaSpace.s3),
        for (final e in _sections.entries)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: e.value,
            title: Text(e.key),
            onChanged: (v) => setState(() => _sections[e.key] = v ?? false),
          ),
        const Divider(height: DaSpace.s8),
        Text('Send the recap to', style: DaType.bodyStrong.copyWith(fontWeight: FontWeight.w600, color: c.textPrimary)),
        RadioGroup<String>(
          groupValue: _sendTo,
          onChanged: (v) => setState(() => _sendTo = v ?? _sendTo),
          child: const Column(children: [
            RadioListTile<String>(contentPadding: EdgeInsets.zero, value: 'All attendees', title: Text('All attendees')),
            RadioListTile<String>(contentPadding: EdgeInsets.zero, value: 'Only me', title: Text('Only me')),
          ]),
        ),
        const SizedBox(height: DaSpace.s3),
        Align(alignment: Alignment.centerRight, child: FilledButton(onPressed: () => showDaToast(context, 'Recap settings saved'), child: const Text('Save'))),
      ]),
    );

    final vocab = DaCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Wrap(alignment: WrapAlignment.spaceBetween, spacing: DaSpace.s3, runSpacing: DaSpace.s3, children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Text('Company vocabulary', style: DaType.heading.copyWith(color: c.textPrimary)),
            Text('Acronyms and terms K uses in every transcript. Admins approve new entries.', style: DaType.caption.copyWith(color: c.textMuted)),
          ]),
          OutlinedButton.icon(onPressed: () {}, icon: const Icon(Icons.add_rounded), label: const Text('Suggest a term')), // TODO: dialog
        ]),
        const SizedBox(height: DaSpace.s4),
        const TextField(decoration: InputDecoration(hintText: 'Search terms', prefixIcon: Icon(Icons.search_rounded, size: 18))),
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
                  ? const DaChip('Approved', tone: DaChipTone.muted, icon: Icons.check_rounded)
                  : const DaChip('Waiting for review', tone: DaChipTone.filled, icon: Icons.schedule_rounded),
            ]),
          ),
      ]),
    );

    return DaShell(
      body: _Page(maxWidth: 960, children: [
        const DaPageHeader(title: 'Customization', caption: 'How K works for you'),
        const SizedBox(height: DaSpace.s6),
        _Tabs(labels: const ['Assistant', 'Recaps', 'Vocabulary'], pages: [assistant, recaps, vocab]),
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
    final compact = MediaQuery.sizeOf(context).width < DaLayout.breakpointCompact;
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
            Expanded(flex: 3, child: DaProgress(v, height: 8, semanticLabel: '$label $n')),
            SizedBox(width: 48, child: Text(n, textAlign: TextAlign.right, style: DaType.body.copyWith(color: c.textPrimary))),
          ]),
        );

    return DaShell(
      body: _Page(maxWidth: 1240, children: [
        DaPageHeader(title: 'Data Insights', caption: 'Sample data · last 12 weeks', actions: [
          SegmentedButton<String>(
            showSelectedIcon: false,
            segments: const [ButtonSegment(value: 'Month', label: Text('Month')), ButtonSegment(value: 'Quarter', label: Text('Quarter')), ButtonSegment(value: 'Year', label: Text('Year'))],
            selected: {_range},
            onSelectionChanged: (s) => setState(() => _range = s.first),
          ),
          OutlinedButton.icon(onPressed: () {}, icon: const Icon(Icons.download_rounded), label: const Text('Export')),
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
            Text('Meetings captured per week', style: DaType.heading.copyWith(color: c.textPrimary)),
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
            Text('Action items by status', style: DaType.heading.copyWith(color: c.textPrimary)),
            hbar('Done', .81, '97'), hbar('Open', .14, '17'), hbar('Overdue', .05, '6'),
          ]));
          final transcription = DaCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Transcription status', style: DaType.heading.copyWith(color: c.textPrimary)),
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
    final compact = MediaQuery.sizeOf(context).width < DaLayout.breakpointCompact;
    Widget dropdown(String label, String value, List<String> options) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: DaType.fieldLabel.copyWith(color: c.textPrimary)),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            isExpanded: true,
            initialValue: value,
            items: [for (final o in options) DropdownMenuItem(value: o, child: Text(o))],
            onChanged: (_) {}, // TODO: save
          ),
        ]);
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
          TextButton(onPressed: () {}, child: const Text('Cancel')),
          FilledButton(onPressed: () => showDaToast(context, 'Changes saved'), child: const Text('Save changes')),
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
        Text('Appearance', style: DaType.heading.copyWith(color: c.textPrimary)),
        Text("System follows your computer's light or dark setting.", style: DaType.caption.copyWith(color: c.textMuted)),
        const SizedBox(height: DaSpace.s3),
        ConstrainedBox(constraints: const BoxConstraints(maxWidth: 420), child: const AppearancePicker()),
      ]),
    );
    return DaShell(
      body: _Page(maxWidth: 960, children: [
        const DaPageHeader(title: 'Settings'),
        const SizedBox(height: DaSpace.s6),
        _Tabs(labels: const ['Profile', 'Notifications', 'Appearance'], pages: [profile, notify, appearance]),
      ]),
    );
  }
}

// ---------------------------------------------------------------------------
// Acronyms (own page in the sidebar)
// ---------------------------------------------------------------------------

class AcronymsScreen extends StatelessWidget {
  const AcronymsScreen({super.key});

  @override
  Widget build(BuildContext context) => const DaShell(
        body: _Page(maxWidth: 960, children: [
          DaPageHeader(title: 'Acronyms', caption: 'Teach K what your acronyms mean, so transcripts and recaps get them right'),
          SizedBox(height: DaSpace.s6),
          AcronymsSection(),
        ]),
      );
}

// ---------------------------------------------------------------------------
// Sign in (no sidebar)
// ---------------------------------------------------------------------------

class SignInScreen extends StatelessWidget {
  const SignInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    final app = AppStateScope.of(context);
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(DaSpace.s6),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text('Digital Assistant', style: DaType.wordmark.copyWith(fontSize: 28, height: 34 / 28, letterSpacing: -0.84, color: c.textPrimary)),
              const SizedBox(height: DaSpace.s5),
              DaCard(
                padding: const EdgeInsets.all(28),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Text('Sign in', style: DaType.heading.copyWith(color: c.textPrimary)),
                  Text('Use your work account.', style: DaType.caption.copyWith(color: c.textMuted)),
                  const SizedBox(height: DaSpace.s4),
                  const DaField(label: 'Work email', hint: 'name@company.com'),
                  const SizedBox(height: DaSpace.s4),
                  // TODO(auth): real password field with obscureText, or SSO only.
                  const DaField(label: 'Password'),
                  const SizedBox(height: DaSpace.s4),
                  FilledButton(onPressed: app.signIn, child: const Text('Sign in')),
                  const SizedBox(height: DaSpace.s2),
                  OutlinedButton(onPressed: app.signIn, child: const Text('Sign in with SSO')),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
