// "Talk to K": full-screen voice conversation with K's orb.
// Opened from the Chat composer ("Talk to K", next to Send).
// Logic lives in voice/k_talk_controller.dart; this file is only the view.
// HTML reference: the Talk tab of reference/k-orb-prototype.html.

import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../orb/k_orb.dart';
import '../orb/orb_style.dart';
import '../theme/da_tokens.dart';
import '../voice/k_talk_controller.dart';
import 'da_chat.dart';
import 'da_components.dart';

/// Opens Talk to K. Returns what was asked and answered, so the chat can add
/// it to its history.
Future<List<KExchange>> showKTalk(BuildContext context, {required KAnswer Function(String) reply, List<String> suggestions = const []}) async {
  final reduce = MediaQuery.disableAnimationsOf(context);
  final result = await Navigator.of(context).push<List<KExchange>>(PageRouteBuilder(
    pageBuilder: (context, _, _) => KTalkView(reply: reply, suggestions: suggestions),
    transitionDuration: reduce ? Duration.zero : DaMotion.enter,
    reverseTransitionDuration: reduce ? Duration.zero : DaMotion.exit,
    transitionsBuilder: (context, animation, _, child) => FadeTransition(opacity: animation, child: child),
  ));
  return result ?? const [];
}

class KTalkView extends StatefulWidget {
  const KTalkView({super.key, required this.reply, this.suggestions = const []});
  final KAnswer Function(String) reply;
  final List<String> suggestions;

  @override
  State<KTalkView> createState() => _KTalkViewState();
}

class _KTalkViewState extends State<KTalkView> {
  late final KTalkController _talk = KTalkController(
    reply: widget.reply,
    // Read on every answer, so Your K changes apply right away.
    settings: () => context.getInheritedWidgetOfExactType<AppStateScope>()!.notifier!.voiceSettings,
  );
  final _text = TextEditingController();

  @override
  void dispose() {
    _talk.dispose();
    _text.dispose();
    super.dispose();
  }

  void _close() => Navigator.of(context).pop(List<KExchange>.of(_talk.exchanges));

  void _send() {
    if (_text.text.trim().isEmpty) return;
    _talk.send(_text.text);
    _text.clear();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final c = DaColors.of(context);
    final screen = MediaQuery.sizeOf(context);
    final orbSize = math.min(320.0, math.min(screen.height * 0.36, screen.width * 0.72));
    final readAloud = app.voiceSettings.readAloud;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: CallbackShortcuts(
        bindings: {const SingleActivator(LogicalKeyboardKey.escape): _close},
        // Holds focus, so Esc works before anything is focused.
        child: Focus(
          autofocus: true,
            child: Scaffold(
            backgroundColor: c.bgPage,
            body: SafeArea(
              child: ListenableBuilder(
                listenable: _talk,
                builder: (context, _) {
                  final busy = _talk.mode != OrbMode.idle;
                  return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    // Top bar
                    Padding(
                      padding: const EdgeInsets.fromLTRB(DaSpace.s4, DaSpace.s3, DaSpace.s3, 0),
                      child: Row(children: [
                        Expanded(child: Text('Talk to K', style: DaType.heading.copyWith(color: c.textPrimary))),
                        DaIconButton(
                          icon: readAloud ? FLucideIcons.volume2 : FLucideIcons.volumeX,
                          tooltip: readAloud ? 'Replies are read aloud. Turn off' : 'Replies are silent. Read them aloud',
                          onPress: () => app.readAloud = !readAloud,
                        ),
                        DaIconButton(icon: FLucideIcons.x, tooltip: 'Close', onPress: _close),
                      ]),
                    ),
                    // Orb, status and the conversation
                    Expanded(
                      child: LayoutBuilder(
                        // The orb keeps its place while the answer grows below it
                        // ("fixed footprint": nothing shifts).
                        builder: (context, box) => SingleChildScrollView(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(minHeight: box.maxHeight),
                            child: Align(
                              alignment: Alignment.topCenter,
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 560),
                                child: Padding(
                                  padding: EdgeInsets.fromLTRB(DaSpace.s4, math.max(DaSpace.s4, (box.maxHeight - orbSize - 260) / 2), DaSpace.s4, DaSpace.s4),
                                  child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                                    Center(
                                      child: FTappable(
                                        semanticsLabel: busy ? 'Stop' : 'Talk to K',
                                        onPress: _talk.tapOrb,
                                        child: KOrb(
                                          look: app.kLook,
                                          palette: app.kPalette,
                                          energy: app.kEnergy,
                                          calm: app.kCalm,
                                          mode: _talk.mode,
                                          size: orbSize,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: DaSpace.s3),
                                    // Screen readers hear each state, then K's whole answer once
                                    // it's complete (not word by word).
                                    Semantics(
                                      liveRegion: true,
                                      label: !busy && _talk.kText.isNotEmpty ? 'K: ${_talk.kText}' : _talk.status,
                                      child: ExcludeSemantics(
                                        child: Text(_talk.status, textAlign: TextAlign.center, style: DaType.body.copyWith(fontWeight: FontWeight.w500, color: c.textMuted)),
                                      ),
                                    ),
                                    const SizedBox(height: DaSpace.s5),
                                    _Conversation(talk: _talk),
                                    if (_talk.notice case final notice?) ...[
                                      const SizedBox(height: DaSpace.s3),
                                      DaNotice(title: notice, error: true),
                                    ],
                                  ]),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Suggestions and typing
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 560),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(DaSpace.s4, 0, DaSpace.s4, DaSpace.s4),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                            if (!busy && widget.suggestions.isNotEmpty) ...[
                              Wrap(spacing: DaSpace.s2, runSpacing: DaSpace.s2, children: [
                                for (final s in widget.suggestions) DaSuggestionChip(s, onTap: () => _talk.send(s)),
                              ]),
                              const SizedBox(height: DaSpace.s3),
                            ],
                            Row(children: [
                              Expanded(
                                child: Semantics(
                                  label: 'Message K',
                                  child: FTextField(
                                    control: .managed(controller: _text),
                                    hint: 'Or type to K…',
                                    textInputAction: TextInputAction.send,
                                    onSubmit: (_) => _send(),
                                    suffixBuilder: (context, style, variants) => Padding(
                                      padding: const EdgeInsets.all(DaSpace.s1),
                                      child: DaIconButton(icon: FLucideIcons.send, tooltip: 'Send', onPress: _send),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: DaSpace.s2),
                              DaIconButton(
                                icon: busy ? FLucideIcons.square : FLucideIcons.mic,
                                tooltip: busy ? 'Stop' : 'Talk to K',
                                variant: .primary,
                                onPress: _talk.tapOrb,
                              ),
                            ]),
                            const SizedBox(height: 6),
                            Text('K is an AI assistant. Answers can be wrong, so check important details.',
                                textAlign: TextAlign.center, style: DaType.caption.copyWith(color: c.textMuted)),
                          ]),
                        ),
                      ),
                    ),
                  ]);
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// What you said (small, muted) and K's answer (large), as in the prototype.
class _Conversation extends StatelessWidget {
  const _Conversation({required this.talk});
  final KTalkController talk;

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    final you = talk.mode == OrbMode.listening && talk.you.isEmpty ? '…' : talk.you;
    final k = talk.kText;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 120),
      child: Column(mainAxisAlignment: MainAxisAlignment.end, crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (you.isNotEmpty)
          Text.rich(
            TextSpan(children: [
              TextSpan(text: 'You · ', style: TextStyle(fontWeight: FontWeight.w600, color: c.textMuted)),
              TextSpan(text: you),
            ]),
            style: DaType.bodyLg.copyWith(color: c.textMuted),
          ),
        if (k.isNotEmpty) ...[
          const SizedBox(height: DaSpace.s2),
          ExcludeSemantics(child: Text(k, style: DaType.title.copyWith(fontSize: 22, height: 30 / 22, fontWeight: FontWeight.w500, letterSpacing: -0.2, color: c.textPrimary))),
        ],
        if (talk.mode == OrbMode.idle && talk.action != null) ...[
          const SizedBox(height: DaSpace.s3),
          DaActionLine(talk.action!),
        ],
      ]),
    );
  }
}
