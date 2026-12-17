// Chat + calendar panel. HTML: #chat in the click dummy.
// TODO(backend): replace _scriptedReply with the chat API. Keep the action line
// (DaActionLine) for every action K performs, so nothing happens silently.

import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../data/sample_data.dart';
import '../orb/orb_style.dart';
import '../theme/da_tokens.dart';
import '../widgets/da_calendar.dart';
import '../widgets/da_chat.dart';
import '../widgets/da_components.dart';
import '../widgets/da_live_meeting.dart';
import '../widgets/da_shell.dart';

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) => const DaShell(body: _ChatBody(), panel: CalendarPanel());
}

/// Suggestions K offers in Chat and in Talk to K.
const kChatSuggestions = ["What's on today?", 'What do I still need to do?', 'Summarise the weekly sync', 'Join the 16:00 Q1 planning'];

/// Prototype answers, same as the click dummy. Also used by Talk to K.
DaReply kChatReply(String q) {
  final t = q.toLowerCase();
  if (RegExp(r'join|send k|16:00|q1').hasMatch(t)) {
    return ('Done. I’ll join Q1 planning at 16:00 and post a recording notice in the meeting chat.', 'K will join Q1 planning');
  }
  if (RegExp(r'today|schedule|calendar|meeting').hasMatch(t)) {
    return ('You have 3 meetings left today:\n14:00 Design review (K joins)\n15:30 Client call: Lindqvist\n16:00 Q1 planning\nShould I join the client call too?', null);
  }
  if (RegExp(r'summar|weekly sync|recap').hasMatch(t)) {
    return ('Weekly sync, today 09:30:\nThe pricing page goes live on 1 January and the free plan stays. Lindqvist want the revised deck before the kickoff. 4 action items, 1 already done.', null);
  }
  if (RegExp(r'\bdo\b|task|action|todo').hasMatch(t)) {
    return ('Two things need you:\n1. Send the revised pricing deck, due today at 17:00\n2. Share the Q4 roadmap draft, due Friday', null);
  }
  return ('I can only answer from your meetings and action items. Try “What’s on today?” or “What do I still need to do?”', null);
}

class _ChatBody extends StatefulWidget {
  const _ChatBody();

  @override
  State<_ChatBody> createState() => _ChatBodyState();
}

class _ChatBodyState extends State<_ChatBody> {
  /// K's state for the header orb: thinking while K answers, then speaking.
  final _kMode = ValueNotifier(OrbMode.idle);

  @override
  void dispose() {
    _kMode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    final compact = DaLayout.isCompact(context);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: DaLayout.chatMaxWidth),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: compact ? DaSpace.s4 : DaSpace.s10, vertical: compact ? DaSpace.s4 : DaSpace.s6),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            // Header
            Container(
              padding: const EdgeInsets.only(bottom: DaSpace.s4),
              decoration: BoxDecoration(border: Border(bottom: BorderSide(color: c.borderSubtle))),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: DaSpace.s3,
                runSpacing: DaSpace.s3,
                children: [
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    ValueListenableBuilder(
                      valueListenable: _kMode,
                      builder: (context, mode, _) => DaKAvatar(size: 40, live: true, mode: mode),
                    ),
                    const SizedBox(width: DaSpace.s3),
                    Flexible(
                      child: DaHeading('Chat', caption: 'Knows your meetings and action items'),
                    ),
                  ]),
                  ?DaShell.panelButton(context),
                ],
              ),
            ),
            Expanded(
              child: DaConversation(
                greeting: 'Good afternoon, Mara. You have 3 meetings left today. 2 action items need you, and the pricing deck is due at 17:00.',
                suggestions: kChatSuggestions,
                reply: kChatReply,
                talk: true,
                kMode: _kMode,
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Right panel: clock on top, today's meetings with a moving "now" line, tomorrow below.
class CalendarPanel extends StatelessWidget {
  const CalendarPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final now = DateTime.now();
    // Captured meetings: on top while live or being prepared, then in the list.
    final open = app.captures.where((m) => m.phase != LivePhase.ready);
    final today = [
      ...upcomingMeetings.where((m) => m.dayLabel == 'Today'),
      for (final m in app.captures) if (m.phase == LivePhase.ready) m.meeting,
    ]..sort((a, b) => a.start.compareTo(b.start));
    final tomorrow = upcomingMeetings.where((m) => m.dayLabel == 'Tomorrow').toList();
    final nowIndex = today.indexWhere((m) => m.start.isAfter(now));

    void sendK(Meeting m) => showDaToast(context, 'K will join ${m.title}'); // TODO(backend)

    return ListView(
      padding: const EdgeInsets.fromLTRB(DaSpace.s6, 28, DaSpace.s6, DaSpace.s6),
      children: [
        const DaClockHeader(),
        for (final m in open) DaLiveCaptureTile(key: ValueKey(m.id), meeting: m, onOpen: () => app.openMeeting(m.id), onStop: () => stopCapturing(context, m)),
        const DaDayLabel('Today'),
        for (var i = 0; i < today.length; i++) ...[
          if (i == nowIndex) DaNowLine(time: now),
          DaMeetingTile(
            meeting: today[i],
            past: !today[i].end.isAfter(now),
            onTap: today[i].end.isAfter(now) ? null : () => app.openMeeting(today[i].id),
            onSendK: () => sendK(today[i]),
          ),
        ],
        if (nowIndex == -1) DaNowLine(time: now),
        const DaDayLabel('Tomorrow'),
        for (final m in tomorrow) DaMeetingTile(meeting: m, onSendK: () => sendK(m)),
      ],
    );
  }
}
