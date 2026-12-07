// Basic building blocks. HTML reference: reference/digital-assistant-components.html
// Every colour comes from DaColors; nothing is hard-coded.

import 'package:material_ui/material_ui.dart';

import '../theme/da_tokens.dart';

/// Card: raised surface, 1 px subtle border, radius 12, shadow level 1.  (HTML: .card)
class DaCard extends StatelessWidget {
  const DaCard({super.key, required this.child, this.padding = const EdgeInsets.all(DaSpace.s6)});

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: c.bgRaised,
        borderRadius: DaRadius.lgAll,
        border: Border.all(color: c.borderSubtle),
        boxShadow: DaShadow.level1(Theme.of(context).brightness),
      ),
      child: child,
    );
  }
}

/// Uppercase overline / table header / day label.  (HTML: .t-label)
class DaLabel extends StatelessWidget {
  const DaLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text.toUpperCase(), style: DaType.label.copyWith(color: DaColors.of(context).textMuted));
}

/// Page header: title, optional caption, optional actions on the right.  (HTML: .head)
class DaPageHeader extends StatelessWidget {
  const DaPageHeader({super.key, required this.title, this.caption, this.actions = const []});

  final String title;
  final String? caption;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.end,
      spacing: DaSpace.s4,
      runSpacing: DaSpace.s3,
      children: [
        Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Text(title, style: DaType.title.copyWith(color: c.textPrimary)),
          if (caption != null) ...[
            const SizedBox(height: 4),
            Text(caption!, style: DaType.caption.copyWith(color: c.textMuted)),
          ],
        ]),
        if (actions.isNotEmpty)
          Wrap(spacing: DaSpace.s2, runSpacing: DaSpace.s2, children: actions),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Chips
// ---------------------------------------------------------------------------

enum DaChipTone {
  /// Outline, primary text ("Waiting", "Not started", "EN").
  neutral,

  /// Sunken fill ("Processing", "Due today", "Waiting for review").
  filled,

  /// Outline, muted text ("Transcribed", "Done", "Approved").
  muted,

  /// Error colour outline and text. Always with an icon ("Failed", "Blocked").
  error,

  /// Accent fill ("K joins", selected filter).
  active,

  /// Dashed outline, muted ("Not recorded").
  dashed,
}

/// Status chip: 24 px pill.  (HTML: .chip + .filled/.muted/.error/.active/.dashed)
class DaChip extends StatelessWidget {
  const DaChip(this.label, {super.key, this.tone = DaChipTone.neutral, this.icon, this.liveDot = false});

  final String label;
  final DaChipTone tone;
  final IconData? icon;

  /// Pulsing red dot for "Recording".
  final bool liveDot;

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    final (Color bg, Color border, Color fg) = switch (tone) {
      DaChipTone.neutral => (c.bgRaised, c.borderSubtle, c.textPrimary),
      DaChipTone.filled => (c.bgSunken, c.bgSunken, c.textPrimary),
      DaChipTone.muted => (c.bgRaised, c.borderSubtle, c.textMuted),
      DaChipTone.error => (Colors.transparent, c.error, c.error),
      DaChipTone.active => (c.primary, c.primary, c.onPrimary),
      DaChipTone.dashed => (Colors.transparent, c.borderControl, c.textMuted),
    };
    final content = Row(mainAxisSize: MainAxisSize.min, children: [
      if (liveDot) ...[const _LiveDot(), const SizedBox(width: 6)],
      if (icon != null) ...[Icon(icon, size: 14, color: fg), const SizedBox(width: 5)],
      Text(label, style: DaType.chip.copyWith(color: fg)),
    ]);
    final padding = EdgeInsets.only(left: (icon != null || liveDot) ? 8 : 10, right: 10);
    if (tone == DaChipTone.dashed) {
      return CustomPaint(
        painter: _DashedPillPainter(border),
        child: Container(height: 24, padding: padding, alignment: Alignment.center, child: content),
      );
    }
    return Container(
      height: 24,
      padding: padding,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(DaRadius.pill),
        border: Border.all(color: border),
      ),
      child: content,
    );
  }
}

class _LiveDot extends StatefulWidget {
  const _LiveDot();
  @override
  State<_LiveDot> createState() => _LiveDotState();
}

class _LiveDotState extends State<_LiveDot> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Respect "reduce motion".
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: 1, end: 0.35).animate(_c),
      child: Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(color: DaColors.of(context).error, shape: BoxShape.circle),
      ),
    );
  }
}

class _DashedPillPainter extends CustomPainter {
  _DashedPillPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(size.height / 2)).deflate(0.5);
    final path = Path()..addRRect(rrect);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final metric in path.computeMetrics()) {
      double d = 0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + 3), paint);
        d += 6;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedPillPainter old) => old.color != color;
}

/// Meeting status. One set, used everywhere: calendar, past meetings, recap, help.
enum MeetingStatus { kJoins, recording, processing, transcribed, failed, notRecorded }

/// Chip for a [MeetingStatus]. Label + icon are fixed so they stay consistent.
class DaMeetingStatusChip extends StatelessWidget {
  const DaMeetingStatusChip(this.status, {super.key});
  final MeetingStatus status;

  @override
  Widget build(BuildContext context) => switch (status) {
        MeetingStatus.kJoins => const DaChip('K joins', tone: DaChipTone.active),
        MeetingStatus.recording => const DaChip('Recording', liveDot: true),
        MeetingStatus.processing =>
          const DaChip('Processing', tone: DaChipTone.filled, icon: Icons.schedule_rounded),
        MeetingStatus.transcribed =>
          const DaChip('Transcribed', tone: DaChipTone.muted, icon: Icons.check_rounded),
        MeetingStatus.failed => const DaChip('Failed', tone: DaChipTone.error, icon: Icons.error_outline_rounded),
        MeetingStatus.notRecorded => const DaChip('Not recorded', tone: DaChipTone.dashed),
      };
}

/// Count badge, e.g. unread meetings in the sidebar.  (HTML: .count)
class DaCount extends StatelessWidget {
  const DaCount(this.count, {super.key});
  final int count;

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
      decoration: BoxDecoration(
        color: c.bgSunken,
        borderRadius: BorderRadius.circular(DaRadius.pill),
        border: Border.all(color: c.borderSubtle),
      ),
      child: Text('$count', style: DaType.label.copyWith(letterSpacing: 0, color: c.textPrimary)),
    );
  }
}

// ---------------------------------------------------------------------------
// Avatars
// ---------------------------------------------------------------------------

/// Initials avatar: 24 / 32 / 56 px.  (HTML: .initials)
class DaInitials extends StatelessWidget {
  const DaInitials(this.initials, {super.key, this.size = 32});
  final String initials;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: c.bgSunken, shape: BoxShape.circle, border: Border.all(color: c.borderSubtle)),
      child: Text(initials, style: DaType.label.copyWith(fontSize: size * 0.36, letterSpacing: 0, color: c.textPrimary)),
    );
  }
}

/// K's avatar. Uses the accent slot.  (HTML: .initials.k)
class DaKAvatar extends StatelessWidget {
  const DaKAvatar({super.key, this.size = 32});
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    return Semantics(
      label: 'K',
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: c.primary, shape: BoxShape.circle),
        child: Text('K', style: DaType.label.copyWith(fontSize: size * 0.38, letterSpacing: 0, color: c.onPrimary)),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Forms
// ---------------------------------------------------------------------------

/// Field with the label ABOVE the input. Optional fields say "(optional)".  (HTML: .field)
class DaField extends StatelessWidget {
  const DaField({
    super.key,
    required this.label,
    this.controller,
    this.initialValue,
    this.hint,
    this.helper,
    this.errorText,
    this.optional = false,
    this.maxLines = 1,
    this.onChanged,
  });

  final String label;
  final TextEditingController? controller;
  final String? initialValue;
  final String? hint;
  final String? helper;
  final String? errorText;
  final bool optional;
  final int? maxLines;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text.rich(TextSpan(text: label, style: DaType.fieldLabel.copyWith(color: c.textPrimary), children: [
        if (optional) TextSpan(text: ' (optional)', style: DaType.caption.copyWith(color: c.textMuted)),
      ])),
      const SizedBox(height: 6),
      TextFormField(
        controller: controller,
        initialValue: controller == null ? initialValue : null,
        onChanged: onChanged,
        maxLines: maxLines,
        minLines: maxLines == 1 ? 1 : 3,
        style: DaType.body.copyWith(color: c.textPrimary),
        decoration: InputDecoration(hintText: hint, helperText: helper, errorText: errorText, errorMaxLines: 3),
      ),
    ]);
  }
}

/// Setting row: title + description left, control right, top divider.  (HTML: .setting)
class DaSettingRow extends StatelessWidget {
  const DaSettingRow({super.key, required this.title, this.description, required this.control, this.first = false});

  final String title;
  final String? description;
  final Widget control;
  final bool first;

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    final text = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: DaType.bodyStrong.copyWith(fontWeight: FontWeight.w600, color: c.textPrimary)),
      if (description != null) Text(description!, style: DaType.caption.copyWith(color: c.textMuted)),
    ]);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(border: first ? null : Border(top: BorderSide(color: c.borderSubtle))),
      // Narrow (phones): control goes below the text and scrolls sideways if
      // it's still too wide, instead of overflowing.
      child: LayoutBuilder(
        builder: (context, constraints) => constraints.maxWidth < 520
            ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                text,
                const SizedBox(height: DaSpace.s3),
                Align(alignment: Alignment.centerLeft, child: SingleChildScrollView(scrollDirection: Axis.horizontal, child: control)),
              ])
            : Row(children: [
                Expanded(child: text),
                const SizedBox(width: DaSpace.s4),
                control,
              ]),
      ),
    );
  }
}

/// Switch inside a setting row. `locked: true` shows it on and disabled
/// (e.g. "Announce recording" must always be on).
class DaSwitchRow extends StatelessWidget {
  const DaSwitchRow({
    super.key,
    required this.title,
    this.description,
    required this.value,
    this.onChanged,
    this.locked = false,
    this.first = false,
  });

  final String title;
  final String? description;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final bool locked;
  final bool first;

  @override
  Widget build(BuildContext context) => DaSettingRow(
        title: title,
        description: description,
        first: first,
        control: Semantics(
          label: title,
          child: Switch(value: locked ? true : value, onChanged: locked ? null : onChanged),
        ),
      );
}

/// Inline notice (info or error).  (HTML: .notice / .notice.error)
class DaNotice extends StatelessWidget {
  const DaNotice({super.key, required this.title, this.body, this.error = false});

  final String title;
  final String? body;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    final fg = error ? c.error : c.textPrimary;
    return Semantics(
      liveRegion: error,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: DaSpace.s4, vertical: DaSpace.s3),
        decoration: BoxDecoration(
          color: error ? Colors.transparent : c.bgSunken,
          borderRadius: DaRadius.mdAll,
          border: error ? Border.all(color: c.error) : null,
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(error ? Icons.error_outline_rounded : Icons.info_outline_rounded, size: 18, color: fg),
          const SizedBox(width: DaSpace.s3),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: DaType.bodyStrong.copyWith(fontWeight: FontWeight.w600, color: fg)),
              if (body != null) ...[
                const SizedBox(height: 2),
                Text(body!, style: DaType.caption.copyWith(fontSize: 14, height: 20 / 14, color: error ? c.textPrimary : c.textMuted)),
              ],
            ]),
          ),
        ]),
      ),
    );
  }
}

/// Empty state with icon, title, text and optional action.  (HTML: .empty)
class DaEmptyState extends StatelessWidget {
  const DaEmptyState({super.key, required this.icon, required this.title, this.body, this.action});

  final IconData icon;
  final String title;
  final String? body;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: DaSpace.s6, vertical: DaSpace.s12),
      decoration: BoxDecoration(borderRadius: DaRadius.lgAll, border: Border.all(color: c.borderControl)),
      child: Column(children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(color: c.bgSunken, shape: BoxShape.circle),
          child: Icon(icon, size: 22, color: c.textMuted),
        ),
        const SizedBox(height: DaSpace.s2),
        Text(title, style: DaType.bodyStrong.copyWith(fontWeight: FontWeight.w600, color: c.textPrimary), textAlign: TextAlign.center),
        if (body != null) ...[
          const SizedBox(height: 4),
          Text(body!, style: DaType.caption.copyWith(color: c.textMuted), textAlign: TextAlign.center),
        ],
        if (action != null) ...[const SizedBox(height: DaSpace.s3), action!],
      ]),
    );
  }
}

/// Progress bar: 6 px, accent fill.  (HTML: .progress)
class DaProgress extends StatelessWidget {
  const DaProgress(this.value, {super.key, this.height = 6, this.semanticLabel});
  final double value;
  final double height;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(height / 2),
        child: LinearProgressIndicator(value: value, minHeight: height, semanticsLabel: semanticLabel),
      );
}

/// Shows a toast (floating snackbar, styled by the theme) with an optional action.
void showDaToast(BuildContext context, String message, {String? actionLabel, VoidCallback? onAction, bool error = false}) {
  final c = DaColors.of(context);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Row(children: [
        Icon(error ? Icons.error_outline_rounded : Icons.check_rounded, size: 18, color: error ? c.error : c.textPrimary),
        const SizedBox(width: DaSpace.s3),
        Expanded(child: Text(message)),
      ]),
      action: actionLabel == null ? null : SnackBarAction(label: actionLabel, onPressed: onAction ?? () {}),
      duration: const Duration(seconds: 4),
    ));
}
