// Calendar panel pieces: clock header, day label, meeting tile, now line.
// HTML reference: "Calendar panel" in the component sheet.

import 'dart:async';

import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../data/live_meeting.dart';
import '../data/sample_data.dart';
import '../theme/da_tokens.dart';
import 'da_components.dart';

String hhmm(DateTime t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

const _weekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
const _months = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
String longDate(DateTime d) => '${_weekdays[d.weekday - 1]}, ${d.day} ${_months[d.month - 1]} ${d.year}';

/// Live clock + date. Updates every 30 s.  (HTML: .clock)
class DaClockHeader extends StatefulWidget {
  const DaClockHeader({super.key});
  @override
  State<DaClockHeader> createState() => _DaClockHeaderState();
}

class _DaClockHeaderState extends State<DaClockHeader> {
  late Timer _timer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) => setState(() => _now = DateTime.now()));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    return Container(
      padding: const EdgeInsets.only(bottom: DaSpace.s4),
      margin: const EdgeInsets.only(bottom: DaSpace.s2),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: c.borderSubtle))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(hhmm(_now), style: DaType.clock.copyWith(color: c.textPrimary)),
        Text(longDate(_now), style: DaType.caption.copyWith(fontSize: 14, color: c.textMuted)),
      ]),
    );
  }
}

/// Day label ("TODAY", "TOMORROW", "FRI 4 DEC").  (HTML: .day)
class DaDayLabel extends StatelessWidget {
  const DaDayLabel(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) =>
      Padding(padding: const EdgeInsets.only(top: 14, bottom: 2), child: DaLabel(text));
}

/// "Now" line between meetings.  (HTML: .now)
class DaNowLine extends StatelessWidget {
  const DaNowLine({super.key, required this.time});
  final DateTime time;
  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    return Semantics(
      label: 'Now, ${hhmm(time)}',
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(children: [
          Text(hhmm(time), style: DaType.label.copyWith(letterSpacing: 0, color: c.textPrimary)),
          const SizedBox(width: DaSpace.s2),
          Expanded(child: Container(height: 1, color: c.textPrimary)),
        ]),
      ),
    );
  }
}

/// Meeting type badge: "Secret" in red with a lock, any other type in amber.
/// The word always says the type, so it never relies on colour alone.
class DaMeetingTypeChip extends StatelessWidget {
  const DaMeetingTypeChip(this.type, {super.key});
  final CaptureType type;

  @override
  Widget build(BuildContext context) => switch (type) {
        CaptureType.secret => DaChip(type.label, tone: DaChipTone.danger, icon: FLucideIcons.lock),
        CaptureType.gmeet => DaChip(type.label, tone: DaChipTone.warning, icon: FLucideIcons.video),
        CaptureType.general => DaChip(type.label, tone: DaChipTone.warning, icon: FLucideIcons.link),
      };
}

/// A meeting in the calendar or past-meetings list.  (HTML: .ev)
/// - [past]: greyed time and title
/// - [selected]: sunken background (the recap that's open)
/// - status chip, or a "Send K" button for meetings K isn't joining yet, plus
///   the meeting type badge (Secret in red, others in amber)
class DaMeetingTile extends StatelessWidget {
  const DaMeetingTile({
    super.key,
    required this.meeting,
    this.past = false,
    this.selected = false,
    this.showWhere = true,
    this.onTap,
    this.onSendK,
  });

  final Meeting meeting;
  final bool past;
  final bool selected;
  final bool showWhere;
  final VoidCallback? onTap;
  final VoidCallback? onSendK;

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    final titleColor = past ? c.textMuted : c.textPrimary;
    final status = meeting.status == MeetingStatus.notRecorded && onSendK != null
        ? FButton(variant: .outline, size: .sm, mainAxisSize: .min, onPress: onSendK, child: const Text('Send K'))
        : DaMeetingStatusChip(meeting.status);
    final tile = Padding(
      padding: const EdgeInsets.symmetric(horizontal: DaSpace.s2, vertical: 10),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(
          width: 48,
          child: Text(hhmm(meeting.start),
              style: DaType.bodyStrong.copyWith(fontSize: 14, color: titleColor, fontFeatures: const [FontFeature.tabularFigures()])),
        ),
        const SizedBox(width: DaSpace.s3),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(meeting.title, style: DaType.bodyStrong.copyWith(color: titleColor)),
            if (showWhere)
              Text(meeting.people > 0 ? '${meeting.where} · ${meeting.people} people' : meeting.where,
                  style: DaType.caption.copyWith(color: c.textMuted)),
            const SizedBox(height: 4),
            Wrap(spacing: 6, runSpacing: 4, children: [status, DaMeetingTypeChip(meeting.type)]),
          ]),
        ),
      ]),
    );
    Widget surface(bool highlighted) => AnimatedContainer(
          duration: DaMotion.tap,
          decoration: BoxDecoration(color: highlighted ? c.bgSunken : Colors.transparent, borderRadius: DaRadius.mdAll),
          child: tile,
        );
    if (onTap == null) return surface(selected);
    return FTappable(
      selected: selected,
      onPress: onTap,
      builder: (context, variants, _) =>
          surface(selected || variants.contains(FTappableVariant.hovered) || variants.contains(FTappableVariant.pressed)),
    );
  }
}

/// The captured meeting at the top of the calendar. While K is in it: what is
/// being said and Stop capturing; after that, the progress of the recap. Tap it
/// to open the meeting.  (HTML: .ev.live)
class DaLiveCaptureTile extends StatelessWidget {
  const DaLiveCaptureTile({super.key, required this.meeting, required this.onOpen, required this.onStop});
  final LiveMeeting meeting;
  final VoidCallback onOpen;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    final caption = DaType.caption.copyWith(color: c.textMuted);
    return Padding(
      padding: const EdgeInsets.only(bottom: DaSpace.s2),
      child: ListenableBuilder(
        listenable: meeting,
        builder: (context, _) {
          final live = meeting.phase == LivePhase.live;
          final line = meeting.lines.lastOrNull;
          // The time column's width, so the text lines up with the list below.
          const indent = 48 + DaSpace.s3;
          return Container(
            decoration: BoxDecoration(color: c.bgSunken, borderRadius: DaRadius.mdAll),
            padding: const EdgeInsets.symmetric(horizontal: DaSpace.s2, vertical: 10),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              FTappable(
                semanticsLabel: live ? 'Open the live transcript of ${meeting.title}' : 'Open ${meeting.title}, K is preparing the recap',
                excludeSemantics: true,
                onPress: onOpen,
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SizedBox(width: 48, child: Text(live ? 'Now' : hhmm(meeting.startedAt), style: DaType.bodyStrong.copyWith(fontSize: 14, color: c.textPrimary))),
                  const SizedBox(width: DaSpace.s3),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(meeting.title, style: DaType.bodyStrong.copyWith(color: c.textPrimary)),
                      const SizedBox(height: 4),
                      DaMeetingStatusChip(live ? MeetingStatus.recording : MeetingStatus.processing),
                      const SizedBox(height: DaSpace.s2),
                      if (live)
                        // Always two lines high, so the list below doesn't jump.
                        SizedBox(
                          height: 2 * caption.fontSize! * caption.height! + 2,
                          child: Text(line == null ? 'K is listening' : '${line.speaker.split(' ').first}: ${_tail(line.text)}', maxLines: 2, overflow: TextOverflow.ellipsis, style: caption),
                        )
                      else ...[
                        DaProgress(meeting.progress, semanticLabel: 'Preparing the recap'),
                        const SizedBox(height: 6),
                        Text(meeting.step.label, style: caption),
                      ],
                    ]),
                  ),
                  const SizedBox(width: DaSpace.s1),
                  Icon(FLucideIcons.chevronRight, size: 18, color: c.textMuted),
                ]),
              ),
              if (live) ...[
                const SizedBox(height: DaSpace.s2),
                Padding(
                  padding: const EdgeInsets.only(left: indent),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FButton(variant: .outline, size: .sm, mainAxisSize: .min, onPress: onStop, prefix: const Icon(FLucideIcons.square), child: const Text('Stop capturing')),
                  ),
                ),
              ],
            ]),
          );
        },
      ),
    );
  }

  /// The last words, so the newest are always visible.
  static String _tail(String text) {
    const keep = 46;
    if (text.length <= keep) return text;
    final cut = text.indexOf(' ', text.length - keep);
    return '…${text.substring(cut < 0 ? text.length - keep : cut + 1)}';
  }
}
