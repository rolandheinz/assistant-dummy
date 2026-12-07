// Chat with K pieces: message bubbles, typing indicator, action line, composer.
// HTML reference: "Chat with K" in the component sheet.

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../theme/da_tokens.dart';
import 'da_components.dart';

/// K's message: avatar + bubble, left.  (HTML: .msg-k)
class DaKMessage extends StatelessWidget {
  const DaKMessage({super.key, this.text, this.typing = false});
  final String? text;
  final bool typing;

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    return Align(
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const DaKAvatar(),
          const SizedBox(width: DaSpace.s3),
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: DaSpace.s4, vertical: DaSpace.s3),
              decoration: BoxDecoration(
                color: c.bgRaised,
                border: Border.all(color: c.borderSubtle),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(DaRadius.lg),
                  topRight: Radius.circular(DaRadius.lg),
                  bottomRight: Radius.circular(DaRadius.lg),
                  bottomLeft: Radius.circular(DaRadius.sm),
                ),
                boxShadow: DaShadow.level1(Theme.of(context).brightness),
              ),
              child: typing
                  ? Semantics(label: 'K is typing', child: const _TypingDots())
                  : SelectableText(text ?? '', style: DaType.body.copyWith(color: c.textPrimary)),
            ),
          ),
        ]),
      ),
    );
  }
}

/// User's message: right, sunken.  (HTML: .msg-me)
class DaUserMessage extends StatelessWidget {
  const DaUserMessage(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    return Align(
      alignment: Alignment.centerRight,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: DaSpace.s4, vertical: DaSpace.s3),
          decoration: BoxDecoration(
            color: c.bgSunken,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(DaRadius.lg),
              topRight: Radius.circular(DaRadius.lg),
              bottomLeft: Radius.circular(DaRadius.lg),
              bottomRight: Radius.circular(DaRadius.sm),
            ),
          ),
          child: Text(text, style: DaType.body.copyWith(color: c.textPrimary)),
        ),
      ),
    );
  }
}

/// Confirmation of an action K took ("K will join Q1 planning").  (HTML: .msg-act)
class DaActionLine extends StatelessWidget {
  const DaActionLine(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(left: 44),
      child: Row(children: [
        Icon(Icons.check_rounded, size: 16, color: c.textMuted),
        const SizedBox(width: 6),
        Flexible(child: Text(text, style: DaType.caption.copyWith(fontWeight: FontWeight.w500, color: c.textMuted))),
      ]),
    );
  }
}

class _TypingDots extends StatefulWidget {
  const _TypingDots();
  @override
  State<_TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<_TypingDots> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    final reduce = MediaQuery.disableAnimationsOf(context);
    return SizedBox(
      height: 22,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => Row(mainAxisSize: MainAxisSize.min, children: [
          for (var i = 0; i < 3; i++)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Opacity(
                opacity: reduce ? 0.6 : (0.35 + 0.65 * (((_c.value * 3 - i) % 3) < 1 ? 1.0 : 0.0)),
                child: Container(width: 6, height: 6, decoration: BoxDecoration(color: c.textMuted, shape: BoxShape.circle)),
              ),
            ),
        ]),
      ),
    );
  }
}

/// Composer: Enter sends, Shift+Enter adds a line.  (HTML: .composer)
class DaComposer extends StatefulWidget {
  const DaComposer({super.key, required this.onSend});
  final ValueChanged<String> onSend;

  @override
  State<DaComposer> createState() => _DaComposerState();
}

class _DaComposerState extends State<DaComposer> {
  final _controller = TextEditingController();
  final _focus = FocusNode();

  void _send() {
    final t = _controller.text.trim();
    if (t.isEmpty) return;
    widget.onSend(t);
    _controller.clear();
    _focus.requestFocus();
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      ListenableBuilder(
        listenable: _focus,
        builder: (context, child) => Container(
          padding: const EdgeInsets.all(DaSpace.s2),
          decoration: BoxDecoration(
            color: c.bgRaised,
            borderRadius: DaRadius.lgAll,
            border: Border.all(color: _focus.hasFocus ? c.focus : c.borderControl, width: _focus.hasFocus ? 2 : 1),
            boxShadow: DaShadow.level1(Theme.of(context).brightness),
          ),
          child: child,
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Expanded(
            child: CallbackShortcuts(
              bindings: {const SingleActivator(LogicalKeyboardKey.enter): _send},
              child: TextField(
                controller: _controller,
                focusNode: _focus,
                minLines: 1,
                maxLines: 6,
                textInputAction: TextInputAction.newline,
                style: DaType.body.copyWith(color: c.textPrimary),
                decoration: const InputDecoration(
                  hintText: 'Message K…',
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                  contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 9),
                ),
              ),
            ),
          ),
          const SizedBox(width: DaSpace.s2),
          IconButton.filled(
            onPressed: _send,
            tooltip: 'Send',
            icon: const Icon(Icons.send_rounded, size: 18),
            style: IconButton.styleFrom(
              backgroundColor: c.primary,
              foregroundColor: c.onPrimary,
              shape: RoundedRectangleBorder(borderRadius: DaRadius.mdAll),
              minimumSize: const Size(40, 40),
            ),
          ),
        ]),
      ),
      const SizedBox(height: 6),
      Text('K only uses your meetings and action items. Answers can be wrong, so check important details.',
          textAlign: TextAlign.center, style: DaType.caption.copyWith(color: c.textMuted)),
    ]);
  }
}

/// Suggestion chip in the chat ("What's on today?").
class DaSuggestionChip extends StatelessWidget {
  const DaSuggestionChip(this.label, {super.key, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ActionChip(label: Text(label), onPressed: onTap);
}
