// Chat pieces: message bubbles, typing indicator, action line, composer.
// HTML reference: "Chat with K" in the component sheet.

import 'dart:async';

import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../orb/orb_style.dart';
import '../theme/da_tokens.dart';
import '../tour/tour_steps.dart';
import 'da_components.dart';
import 'k_talk_view.dart';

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
        Icon(FLucideIcons.check, size: 16, color: c.textMuted),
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
  const DaComposer({
    super.key,
    required this.onSend,
    this.hint = 'Message K…',
    this.note = 'K only uses your meetings and action items. Answers can be wrong, so check important details.',
    this.autofocus = false,
    this.onTalk,
  });
  final ValueChanged<String> onSend;
  final String hint;

  /// Shows a Talk to K button next to Send. Null hides it.
  final VoidCallback? onTalk;

  /// Small print below the field. Null hides it.
  final String? note;
  final bool autofocus;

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
      // Enter sends, Shift+Enter adds a line.
      CallbackShortcuts(
        bindings: {const SingleActivator(LogicalKeyboardKey.enter): _send},
        child: FTextField(
          control: .managed(controller: _controller),
          focusNode: _focus,
          hint: widget.hint,
          autofocus: widget.autofocus,
          minLines: 1,
          maxLines: 6,
          keyboardType: TextInputType.multiline,
          textInputAction: TextInputAction.newline,
          suffixBuilder: (context, style, variants) => Padding(
            padding: const EdgeInsets.all(DaSpace.s1),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              if (widget.onTalk case final onTalk?) DaIconButton(icon: FLucideIcons.audioLines, tooltip: 'Talk to K', onPress: onTalk),
              DaIconButton(icon: FLucideIcons.send, tooltip: 'Send', variant: .primary, onPress: _send),
            ]),
          ),
        ),
      ),
      if (widget.note case final note?) ...[
        const SizedBox(height: 6),
        Text(note, textAlign: TextAlign.center, style: DaType.caption.copyWith(color: c.textMuted)),
      ],
    ]);
  }
}

/// Suggestion chip in the chat ("What's on today?").
class DaSuggestionChip extends StatelessWidget {
  const DaSuggestionChip(this.label, {super.key, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) =>
      FButton(variant: .outline, size: .sm, mainAxisSize: .min, onPress: onTap, child: Text(label));
}

/// K's reply to a question: the answer, and optionally an action K took
/// (shown as a [DaActionLine], so nothing happens silently).
typedef DaReply = (String text, String? action);

/// A conversation with K: messages, typing indicator, suggestion chips and
/// the composer. Used by the Chat page and the meeting chat window; the
/// caller supplies the greeting, suggestions and how K replies.
/// TODO(backend): [reply] becomes the chat API call.
class DaConversation extends StatefulWidget {
  const DaConversation({
    super.key,
    required this.greeting,
    required this.suggestions,
    required this.reply,
    this.composerHint = 'Message K…',
    this.composerNote = 'K only uses your meetings and action items. Answers can be wrong, so check important details.',
    this.padding = const EdgeInsets.symmetric(vertical: DaSpace.s6, horizontal: 4),
    this.autofocus = false,
    this.talk = false,
    this.kMode,
  });

  final String greeting;
  final List<String> suggestions;
  final DaReply Function(String question) reply;
  final String composerHint;
  final String? composerNote;
  final EdgeInsets padding;
  final bool autofocus;

  /// Adds the Talk to K button to the composer; what was said is added to this chat.
  final bool talk;

  /// Gets K's state (thinking while K answers, then speaking), e.g. for an
  /// orb in the header.
  final ValueNotifier<OrbMode>? kMode;

  @override
  State<DaConversation> createState() => DaConversationState();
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

/// Public so a screen can open Talk to K from its own button:
/// `GlobalKey<DaConversationState>().currentState?.openTalk()`.
class DaConversationState extends State<DaConversation> {
  final _scroll = ScrollController();
  late final List<_Msg> _msgs = [_KMsg(widget.greeting)];
  bool _showSuggestions = true;
  Timer? _typing;
  Timer? _speaking;

  @override
  void dispose() {
    _typing?.cancel();
    _speaking?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  void _send(String q) {
    final k = _KMsg(null);
    setState(() {
      _showSuggestions = false;
      _msgs..add(_MeMsg(q))..add(k);
    });
    _toBottom();
    _speaking?.cancel();
    widget.kMode?.value = OrbMode.thinking;
    _typing = Timer(const Duration(milliseconds: 700), () {
      if (!mounted) return;
      final (text, action) = widget.reply(q);
      setState(() {
        k.text = text;
        if (action != null) _msgs.add(_ActMsg(action));
      });
      _toBottom();
      widget.kMode?.value = OrbMode.speaking;
      _speaking = Timer(const Duration(milliseconds: 1600), () => widget.kMode?.value = OrbMode.idle);
    });
  }

  /// Opens Talk to K and adds what was said to this chat.
  Future<void> openTalk() async {
    final exchanges = await showKTalk(context, reply: widget.reply, suggestions: widget.suggestions);
    if (!mounted || exchanges.isEmpty) return;
    setState(() {
      _showSuggestions = false;
      for (final e in exchanges) {
        final (text, action) = e.answer;
        _msgs
          ..add(_MeMsg(e.question))
          ..add(_KMsg(text));
        if (action != null) _msgs.add(_ActMsg(action));
      }
    });
    _toBottom();
  }

  void _toBottom() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) {
          _scroll.animateTo(_scroll.position.maxScrollExtent, duration: DaMotion.enter, curve: DaMotion.curve);
        }
      });

  @override
  Widget build(BuildContext context) {
    final narrow = DaLayout.isCompact(context);
    final composer = DaComposer(
      onSend: _send,
      hint: widget.composerHint,
      note: widget.composerNote,
      autofocus: widget.autofocus,
      onTalk: widget.talk ? openTalk : null,
    );
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Expanded(
        child: Semantics(
          liveRegion: true,
          child: ListView(
            controller: _scroll,
            padding: widget.padding,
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
                  padding: EdgeInsets.only(left: narrow ? 0 : 44),
                  child: Wrap(spacing: DaSpace.s2, runSpacing: DaSpace.s2, children: [
                    for (final s in widget.suggestions) DaSuggestionChip(s, onTap: () => _send(s)),
                  ]),
                ),
            ],
          ),
        ),
      ),
      widget.talk ? TourTarget(spot: TourSpot.composer, child: composer) : composer,
    ]);
  }
}
