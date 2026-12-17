// Live meeting: what people say as they say it, and, after the user stops,
// how far K is with the recap.  HTML: .live-box / .prep in the click dummy.

import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../data/live_meeting.dart';
import '../data/sample_data.dart';
import '../orb/orb_style.dart';
import '../theme/da_tokens.dart';
import 'da_components.dart';

/// Stops K in [meeting]. A tap by mistake would lose the rest of the meeting,
/// so the toast offers Resume.
void stopCapturing(BuildContext context, LiveMeeting meeting) {
  final app = AppStateScope.of(context);
  meeting.stop();
  showDaToast(context, 'Stopped. K is preparing the recap', actionLabel: 'Resume', onAction: () => app.resumeCapture(meeting));
}

/// One line of a transcript: time, speaker, text.  (HTML: .line)
class DaTranscriptLine extends StatelessWidget {
  const DaTranscriptLine(this.line, {super.key, this.first = false, this.speaking = false, this.inset = 0});
  final TranscriptLine line;
  final bool first;

  /// Still being said: the row is highlighted.
  final bool speaking;

  /// Space left and right of the row, for the highlight.
  final double inset;

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    final base = DaType.caption.copyWith(fontSize: 14, height: 20 / 14, color: c.textPrimary);
    return Container(
      padding: EdgeInsets.symmetric(vertical: 10, horizontal: inset),
      decoration: BoxDecoration(
        color: speaking ? c.bgSunken : null,
        border: first ? null : Border(top: BorderSide(color: c.borderSubtle)),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(width: 56, child: Text(line.time, style: base.copyWith(color: c.textMuted, fontFeatures: const [FontFeature.tabularFigures()]))),
        Expanded(
          child: Text.rich(TextSpan(style: base, children: [
            TextSpan(text: '${line.speaker}  ', style: const TextStyle(fontWeight: FontWeight.w600)),
            TextSpan(text: line.text),
          ])),
        ),
      ]),
    );
  }
}

/// The live transcript. Follows the conversation; scrolling up pauses that
/// until "Jump to latest" (or scrolling back down).
class DaLiveTranscript extends StatefulWidget {
  const DaLiveTranscript({super.key, required this.meeting});
  final LiveMeeting meeting;

  @override
  State<DaLiveTranscript> createState() => _DaLiveTranscriptState();
}

class _DaLiveTranscriptState extends State<DaLiveTranscript> {
  final _scroll = ScrollController();
  bool _follow = true;

  @override
  void initState() {
    super.initState();
    widget.meeting.addListener(_toEnd);
    _toEnd();
  }

  @override
  void didUpdateWidget(DaLiveTranscript old) {
    super.didUpdateWidget(old);
    if (old.meeting == widget.meeting) return;
    old.meeting.removeListener(_toEnd);
    widget.meeting.addListener(_toEnd);
    _follow = true;
    _toEnd();
  }

  @override
  void dispose() {
    widget.meeting.removeListener(_toEnd);
    _scroll.dispose();
    super.dispose();
  }

  void _toEnd() {
    if (!_follow) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_follow && _scroll.hasClients) _scroll.jumpTo(_scroll.position.maxScrollExtent);
    });
  }

  bool _onScroll(ScrollUpdateNotification n) {
    final follow = n.metrics.extentAfter < 24;
    if (follow != _follow) setState(() => _follow = follow);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    final live = widget.meeting;
    return Container(
      // Most of the window, so a conversation fits; the page still scrolls.
      height: (MediaQuery.sizeOf(context).height - 360).clamp(260.0, 560.0),
      decoration: BoxDecoration(borderRadius: DaRadius.lgAll),
      foregroundDecoration: BoxDecoration(border: Border.all(color: c.borderSubtle), borderRadius: DaRadius.lgAll),
      clipBehavior: Clip.antiAlias,
      child: ListenableBuilder(
        listenable: live,
        builder: (context, _) {
          final lines = live.lines;
          final speaker = live.speaker;
          final last = live.lastFinished;
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Expanded(
              child: lines.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(DaSpace.s4),
                        child: Text('What people say appears here.', textAlign: TextAlign.center, style: DaType.caption.copyWith(color: c.textMuted)),
                      ),
                    )
                  : Stack(children: [
                      NotificationListener<ScrollUpdateNotification>(
                        onNotification: _onScroll,
                        child: Scrollbar(
                          controller: _scroll,
                          child: ListView.builder(
                            controller: _scroll,
                            primary: false,
                            padding: const EdgeInsets.all(DaSpace.s1),
                            itemCount: lines.length,
                            itemBuilder: (context, i) => DaTranscriptLine(lines[i], first: i == 0, inset: DaSpace.s3, speaking: speaker != null && i == lines.length - 1),
                          ),
                        ),
                      ),
                      if (!_follow)
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: DaSpace.s3,
                          child: Center(
                            child: DecoratedBox(
                              decoration: BoxDecoration(color: c.bgRaised, borderRadius: DaRadius.mdAll, boxShadow: DaShadow.float(Theme.of(context).brightness)),
                              child: FButton(
                                variant: .outline,
                                size: .sm,
                                mainAxisSize: .min,
                                onPress: () {
                                  setState(() => _follow = true);
                                  _toEnd();
                                },
                                prefix: const Icon(FLucideIcons.arrowDown),
                                child: const Text('Jump to latest'),
                              ),
                            ),
                          ),
                        ),
                    ]),
            ),
            // Who is speaking. Screen readers hear each finished line instead.
            Container(
              padding: const EdgeInsets.symmetric(horizontal: DaSpace.s4, vertical: 10),
              decoration: BoxDecoration(color: c.bgRaised, border: Border(top: BorderSide(color: c.borderSubtle))),
              child: Semantics(
                liveRegion: true,
                label: last == null ? 'K is listening' : '${last.speaker}: ${last.text}',
                excludeSemantics: true,
                child: Row(children: [
                  const DaKAvatar(size: 24, live: true, mode: OrbMode.listening),
                  const SizedBox(width: DaSpace.s3),
                  Expanded(
                    child: Text(speaker == null ? 'K is listening' : '$speaker is speaking',
                        maxLines: 1, overflow: TextOverflow.ellipsis, style: DaType.caption.copyWith(color: c.textMuted)),
                  ),
                ]),
              ),
            ),
          ]);
        },
      ),
    );
  }
}

/// "Preparing the meeting information": the bar, what K is doing now and what
/// is done.  (HTML: .prep)
class DaPreparing extends StatelessWidget {
  const DaPreparing(this.progress, {super.key});
  final double progress;

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    final now = PrepareStep.at(progress);
    final percent = (progress * 100).round();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        const DaKAvatar(size: 32, live: true, mode: OrbMode.thinking),
        const SizedBox(width: DaSpace.s3),
        Expanded(child: Text('K is preparing the meeting information', style: DaType.bodyStrong.copyWith(color: c.textPrimary))),
        const SizedBox(width: DaSpace.s3),
        Text('$percent%', style: DaType.bodyStrong.copyWith(color: c.textPrimary, fontFeatures: const [FontFeature.tabularFigures()])),
      ]),
      const SizedBox(height: DaSpace.s3),
      DaProgress(progress, semanticLabel: 'Preparing the meeting information, $percent percent'),
      const SizedBox(height: DaSpace.s3),
      // The step is announced when it changes, not every percent.
      Semantics(liveRegion: true, label: now.label, child: const SizedBox(width: 1, height: 1)),
      for (final s in PrepareStep.values)
        Semantics(
          label: '${s.label}: ${s.index < now.index ? 'done' : s == now ? 'in progress' : 'waiting'}',
          excludeSemantics: true,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(children: [
              Icon(
                s.index < now.index ? FLucideIcons.circleCheck : s == now ? FLucideIcons.circleDot : FLucideIcons.circle,
                size: 18,
                color: s.index <= now.index ? c.textPrimary : c.textMuted,
              ),
              const SizedBox(width: DaSpace.s3),
              Expanded(
                child: Text(s.label,
                    style: (s == now ? DaType.bodyStrong : DaType.body).copyWith(color: s.index <= now.index ? c.textPrimary : c.textMuted)),
              ),
            ]),
          ),
        ),
    ]);
  }
}
