// Chat with K + calendar panel. HTML: #chat in the click dummy.
// TODO(backend): replace _scriptedReply with the chat API. Keep the action line
// (DaActionLine) for every action K performs, so nothing happens silently.

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../data/sample_data.dart';
import '../theme/da_tokens.dart';
import '../widgets/da_calendar.dart';
import '../widgets/da_chat.dart';
import '../widgets/da_components.dart';
import '../widgets/da_dialogs.dart';
import '../widgets/da_shell.dart';

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) => const DaShell(body: _ChatBody(), panel: CalendarPanel());
}

sealed class _Msg {}

class _KMsg extends _Msg {
  _KMsg(this.text);
  String? text; // null = typing
}

class _MeMsg extends _Msg {
  _MeMsg(this.text);
  final String text;
}

class _ActMsg extends _Msg {
  _ActMsg(this.text);
  final String text;
}

class _ChatBody extends StatefulWidget {
  const _ChatBody();
  @override
  State<_ChatBody> createState() => _ChatBodyState();
}

class _ChatBodyState extends State<_ChatBody> {
  final _scroll = ScrollController();
  final List<_Msg> _msgs = [_KMsg('Good afternoon, Mara. You have 3 meetings left today. 2 action items need you, and the pricing deck is due at 17:00.')];
  bool _showSuggestions = true;

  static const _suggestions = ["What's on today?", 'What do I still need to do?', 'Summarise the weekly sync', 'Join the 16:00 Q1 planning'];

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Prototype answers — same as the click dummy.
  (String, String?) _scriptedReply(String q) {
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

  void _send(String q) {
    final k = _KMsg(null);
    setState(() {
      _showSuggestions = false;
      _msgs..add(_MeMsg(q))..add(k);
    });
    _toBottom();
    Timer(const Duration(milliseconds: 700), () {
      if (!mounted) return;
      final (text, action) = _scriptedReply(q);
      setState(() {
        k.text = text;
        if (action != null) _msgs.add(_ActMsg(action));
      });
      _toBottom();
    });
  }

  void _toBottom() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) {
          _scroll.animateTo(_scroll.position.maxScrollExtent, duration: DaMotion.enter, curve: DaMotion.curve);
        }
      });

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    final compact = MediaQuery.sizeOf(context).width < DaLayout.breakpointCompact;
    final app = AppStateScope.of(context);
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
                    const DaKAvatar(),
                    const SizedBox(width: DaSpace.s3),
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Chat with K', style: DaType.heading.copyWith(color: c.textPrimary)),
                      Text('Knows your meetings and action items', style: DaType.caption.copyWith(color: c.textMuted)),
                    ]),
                  ]),
                  Wrap(spacing: DaSpace.s2, children: [
                    if (!DaShell.panelDocked(context) && !compact)
                      OutlinedButton.icon(onPressed: () => DaShell.openPanel(context), icon: const Icon(Icons.calendar_today_outlined), label: const Text('Calendar')),
                    FilledButton.icon(
                      onPressed: () async {
                        final s = await showCaptureDialog(context);
                        if (s == null || !context.mounted) return;
                        if (s.type == CaptureType.upload) {
                          showDaToast(context, 'Uploading… the recap will be ready in a few minutes');
                        } else {
                          app.startCapture(s);
                          showDaToast(context, s.type == CaptureType.inPerson ? 'Recording started' : 'K is joining the meeting');
                        }
                      },
                      icon: const Icon(Icons.radio_button_checked_rounded),
                      label: const Text('Capture meeting'),
                    ),
                  ]),
                ],
              ),
            ),
            // Messages
            Expanded(
              child: Semantics(
                liveRegion: true,
                child: ListView(
                  controller: _scroll,
                  padding: const EdgeInsets.symmetric(vertical: DaSpace.s6, horizontal: 4),
                  children: [
                    for (final m in _msgs)
                      Padding(
                        padding: const EdgeInsets.only(bottom: DaSpace.s4),
                        child: switch (m) {
                          _KMsg(:final text) => DaKMessage(text: text, typing: text == null),
                          _MeMsg(:final text) => DaUserMessage(text),
                          _ActMsg(:final text) => DaActionLine(text),
                        },
                      ),
                    if (_showSuggestions)
                      Padding(
                        padding: EdgeInsets.only(left: compact ? 0 : 44),
                        child: Wrap(spacing: DaSpace.s2, runSpacing: DaSpace.s2, children: [
                          for (final s in _suggestions) DaSuggestionChip(s, onTap: () => _send(s)),
                        ]),
                      ),
                  ],
                ),
              ),
            ),
            DaComposer(onSend: _send),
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
    final today = upcomingMeetings.where((m) => m.dayLabel == 'Today').toList();
    final tomorrow = upcomingMeetings.where((m) => m.dayLabel == 'Tomorrow').toList();
    final nowIndex = today.indexWhere((m) => m.start.isAfter(now));
    final live = app.liveCapture;

    void sendK(Meeting m) => showDaToast(context, 'K will join ${m.title}'); // TODO(backend)

    return ListView(
      padding: const EdgeInsets.fromLTRB(DaSpace.s6, 28, DaSpace.s6, DaSpace.s6),
      children: [
        const DaClockHeader(),
        if (live != null)
          DaLiveCaptureTile(
            title: live.title,
            onStop: () {
              app.stopCapture();
              showDaToast(context, 'Stopped. The recap will be ready in about 5 minutes');
            },
          ),
        const DaDayLabel('Today'),
        for (var i = 0; i < today.length; i++) ...[
          if (i == nowIndex) DaNowLine(time: now),
          DaMeetingTile(
            meeting: today[i],
            past: !today[i].end.isAfter(now),
            onTap: today[i].end.isAfter(now) ? null : () => app.goTo(Destination.meetings),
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
