// "Ask K" on a meeting: a floating button in the bottom-right corner of the
// meeting details that opens a small chat window about that one meeting.
// HTML: .askk-fab / #askk-win in the click dummy.
//
// Usage: put [MeetingAskK] in a Stack over the meeting details, filling it
// (Positioned.fill). It only takes up the button and the open window, so the
// page below stays clickable.

import 'package:flutter/services.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../data/sample_data.dart';
import '../theme/da_tokens.dart';
import 'da_calendar.dart';
import 'da_chat.dart';
import 'da_components.dart';

/// Floating "Ask K" button + chat window for [meeting]. Give it a key per
/// meeting: another meeting starts a new conversation.
class MeetingAskK extends StatefulWidget {
  const MeetingAskK({super.key, required this.meeting});
  final Meeting meeting;

  @override
  State<MeetingAskK> createState() => _MeetingAskKState();
}

class _MeetingAskKState extends State<MeetingAskK> with SingleTickerProviderStateMixin {
  late final _anim = AnimationController(vsync: this, duration: DaMotion.enter, reverseDuration: DaMotion.exit);
  final _buttonFocus = FocusNode();
  bool _open = false;

  /// The window is built on first open (so its field can take focus then),
  /// and kept afterwards, so closing and reopening keeps the conversation.
  bool _built = false;

  @override
  void dispose() {
    _anim.dispose();
    _buttonFocus.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() {
      _open = !_open;
      _built = true;
    });
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (_open) {
      reduce ? _anim.value = 1 : _anim.forward();
    } else {
      reduce ? _anim.value = 0 : _anim.reverse();
      _buttonFocus.requestFocus(); // keyboard users land back on the button
    }
  }

  @override
  Widget build(BuildContext context) {
    final compact = DaLayout.isCompact(context);
    final margin = compact ? DaSpace.s4 : DaSpace.s6;
    final shadow = DaShadow.float(Theme.of(context).brightness);

    return LayoutBuilder(builder: (context, box) {
      // Small window; on phones nearly the full width.
      final width = (box.maxWidth - 2 * margin).clamp(0.0, 380.0);
      final height = (box.maxHeight - 2 * margin - 56).clamp(0.0, 520.0);

      final window = AnimatedBuilder(
        animation: _anim,
        builder: (context, child) => Offstage(
          // Closed: kept in the tree, so the conversation survives closing
          // and reopening, but hidden from focus and screen readers.
          offstage: _anim.isDismissed,
          child: ExcludeFocus(
            excluding: !_open,
            child: FadeTransition(
              opacity: _anim,
              child: ScaleTransition(
                alignment: Alignment.bottomRight,
                scale: Tween(begin: 0.92, end: 1.0).animate(CurvedAnimation(parent: _anim, curve: DaMotion.curve)),
                child: child,
              ),
            ),
          ),
        ),
        child: CallbackShortcuts(
          bindings: {const SingleActivator(LogicalKeyboardKey.escape): _toggle},
          child: SizedBox(
            width: width,
            height: height,
            child: _MeetingChatWindow(meeting: widget.meeting, onClose: _toggle, shadow: shadow),
          ),
        ),
      );

      final button = DecoratedBox(
        decoration: BoxDecoration(borderRadius: DaRadius.mdAll, boxShadow: shadow),
        child: FButton(
          focusNode: _buttonFocus,
          mainAxisSize: .min,
          semanticsLabel: _open ? 'Close the chat about ${widget.meeting.title}' : 'Ask K about ${widget.meeting.title}',
          onPress: _toggle,
          prefix: Icon(_open ? FLucideIcons.x : FLucideIcons.messageSquare),
          child: Text(_open ? 'Close' : 'Ask K'),
        ),
      );

      return Padding(
        padding: EdgeInsets.all(margin),
        child: Align(
          alignment: Alignment.bottomRight,
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: [
            if (_built) ...[window, const SizedBox(height: DaSpace.s3)],
            button,
          ]),
        ),
      );
    });
  }
}

class _MeetingChatWindow extends StatelessWidget {
  const _MeetingChatWindow({required this.meeting, required this.onClose, required this.shadow});
  final Meeting meeting;
  final VoidCallback onClose;
  final List<BoxShadow> shadow;

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    return Semantics(
      container: true,
      label: 'Chat about ${meeting.title}',
      child: Container(
        decoration: BoxDecoration(
          color: c.bgPage,
          borderRadius: DaRadius.xlAll,
          border: Border.all(color: c.borderSubtle),
          boxShadow: shadow,
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          // Header: K, which meeting, close.
          Container(
            padding: const EdgeInsets.fromLTRB(DaSpace.s4, DaSpace.s3, DaSpace.s2, DaSpace.s3),
            decoration: BoxDecoration(color: c.bgRaised, border: Border(bottom: BorderSide(color: c.borderSubtle))),
            child: Row(children: [
              const DaKAvatar(),
              const SizedBox(width: DaSpace.s3),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Ask K', style: DaType.bodyStrong.copyWith(fontWeight: FontWeight.w600, color: c.textPrimary)),
                  Text('About ${meeting.title} · ${meeting.dayLabel}, ${hhmm(meeting.start)}–${hhmm(meeting.end)}',
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: DaType.caption.copyWith(color: c.textMuted)),
                ]),
              ),
              DaIconButton(icon: FLucideIcons.x, tooltip: 'Close chat', onPress: onClose),
            ]),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(DaSpace.s3, 0, DaSpace.s3, DaSpace.s3),
              child: DaConversation(
                greeting: 'Ask me anything about ${meeting.title}. I answer only from its recap and transcript.',
                suggestions: const ['Summarise this meeting', 'What was decided?', 'What are the action items?', 'Any open questions?'],
                reply: (q) => (meetingReply(meeting, q), null),
                composerHint: 'Ask about this meeting…',
                composerNote: null,
                padding: const EdgeInsets.symmetric(vertical: DaSpace.s4, horizontal: 2),
                autofocus: true,
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

/// Prototype answer about one meeting, built only from its recap, the action
/// items and the transcript. Replace with the chat API (meeting-scoped).
String meetingReply(Meeting m, String question) {
  final t = question.toLowerCase();
  String list(List<String> xs) => [for (var i = 0; i < xs.length; i++) '${i + 1}. ${xs[i]}'].join('\n');

  if (RegExp(r'summar|recap|overview|happen').hasMatch(t)) {
    return m.summary ?? 'There is no summary for ${m.title} yet.';
  }
  if (RegExp(r'decid|decision|agree').hasMatch(t)) {
    return m.decisions.isEmpty ? 'No decisions were recorded in ${m.title}.' : 'Decisions in ${m.title}:\n${list(m.decisions)}';
  }
  if (RegExp(r'action|task|todo|to-do|owner|follow').hasMatch(t)) {
    final open = m.actions.where((a) => !a.done).toList();
    if (m.actions.isEmpty) return 'No action items were recorded in ${m.title}.';
    if (open.isEmpty) return 'All action items from ${m.title} are done.';
    return 'Open action items from ${m.title}:\n${list([for (final a in open) '${a.title} (${a.owner}, ${a.due})'])}';
  }
  if (RegExp(r'question|open|unclear|unresolved').hasMatch(t)) {
    return m.openQuestions.isEmpty ? 'No open questions were recorded.' : 'Still open:\n${list(m.openQuestions)}';
  }
  // Otherwise: quote the transcript lines that mention the question's words.
  final words = RegExp(r'[a-zäöüß]{4,}').allMatches(t).map((w) => w.group(0)!).where((w) => !const {'what', 'when', 'where', 'which', 'about', 'there', 'this', 'that', 'with', 'does', 'said', 'meeting'}.contains(w));
  final hits = m.transcript.where((l) => words.any((w) => l.text.toLowerCase().contains(w) || l.speaker.toLowerCase().contains(w))).take(2).toList();
  if (hits.isNotEmpty) {
    return 'From the transcript:\n${hits.map((l) => '${l.time} ${l.speaker}: “${l.text}”').join('\n')}';
  }
  return "I couldn't find that in ${m.title}. Try asking about the summary, decisions, action items or open questions.";
}
