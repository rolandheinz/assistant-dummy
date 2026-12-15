// Basic building blocks. HTML reference: reference/digital-assistant-components.html
// Every colour comes from DaColors; nothing is hard-coded.
//
// These Da* widgets are the app's vocabulary. Where Forui has a matching
// primitive they are thin wrappers around it (FCard, FTextField, FSwitch,
// FBadge, FAvatar, FAlert, FDeterminateProgress, toasts), styled through
// lib/theme/da_forui_theme.dart. Status chips stay custom: the design needs
// six tones (incl. dashed and a live dot) that Forui badges don't cover.

import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../orb/k_orb.dart';
import '../orb/orb_style.dart';
import '../theme/da_tokens.dart';

/// Card: raised surface, 1 px subtle border, radius 12, shadow level 1.  (HTML: .card)
/// Forui [FCard] (surface from the theme) with 24 px padding.
class DaCard extends StatelessWidget {
  const DaCard({super.key, required this.child, this.padding = const EdgeInsets.all(DaSpace.s6)});

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => FCard(child: Padding(padding: padding, child: child));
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

  /// Red tint, error colour. The "Secret" meeting badge.
  danger,

  /// Amber tint. Meeting-type badge of meetings that aren't secret.
  warning,
}

/// Status chip: 24 px pill.  (HTML: .chip + .filled/.muted/.error/.active/.dashed/.danger/.warning)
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
      DaChipTone.danger => (c.error.withValues(alpha: 0.12), c.error.withValues(alpha: 0.5), c.error),
      DaChipTone.warning => (c.warning.withValues(alpha: 0.12), c.warning.withValues(alpha: 0.5), c.warning),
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
        child: Container(height: 24, padding: padding, child: Center(widthFactor: 1, child: content)),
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
          const DaChip('Processing', tone: DaChipTone.filled, icon: FLucideIcons.clock),
        MeetingStatus.transcribed =>
          const DaChip('Transcribed', tone: DaChipTone.muted, icon: FLucideIcons.check),
        MeetingStatus.failed => const DaChip('Failed', tone: DaChipTone.error, icon: FLucideIcons.circleAlert),
        MeetingStatus.notRecorded => const DaChip('Not recorded', tone: DaChipTone.dashed),
      };
}

/// Count badge, e.g. unread meetings in the sidebar.  (HTML: .count)
class DaCount extends StatelessWidget {
  const DaCount(this.count, {super.key});
  final int count;

  @override
  Widget build(BuildContext context) => FBadge(variant: .secondary, child: Text('$count'));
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
  Widget build(BuildContext context) => FAvatar.raw(
        size: size,
        child: Text(initials,
            style: DaType.label.copyWith(fontSize: size * 0.36, letterSpacing: 0, color: DaColors.of(context).textPrimary)),
      );
}

/// K's avatar: K's orb in the look and colours the user picked (Your K →
/// Appearance). Still by default, so long message lists stay cheap; `live`
/// animates it (30 fps) and shows [mode], e.g. thinking while K answers.
class DaKAvatar extends StatelessWidget {
  const DaKAvatar({super.key, this.size = 32, this.live = false, this.mode = OrbMode.idle});
  final double size;
  final bool live;
  final OrbMode mode;

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.maybeOf(context);
    // The sphere is 3/4 of the orb's box; the outer glow may spill over.
    final orb = size * 4 / 3;
    return Semantics(
      label: 'K',
      child: SizedBox.square(
        dimension: size,
        child: OverflowBox(
          maxWidth: orb,
          maxHeight: orb,
          child: KOrb(
            look: app?.kLook ?? OrbLook.fallback,
            palette: app?.kPalette ?? OrbPalette.original,
            energy: app?.kEnergy ?? OrbEnergy.balanced.value,
            calm: app?.kCalm ?? false,
            mode: mode,
            size: orb,
            animate: live,
            fps: 30,
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Forms
// ---------------------------------------------------------------------------

/// Field with the label ABOVE the input. Optional fields say "(optional)".  (HTML: .field)
/// Forui [FTextField] (or [FTextField.password] with a show/hide toggle).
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
    this.minLines,
    this.onChanged,
    this.password = false,
    this.autofocus = false,
  });

  final String label;
  final TextEditingController? controller;
  final String? initialValue;
  final String? hint;
  final String? helper;
  final String? errorText;
  final bool optional;
  final int? maxLines;

  /// Defaults to 1 for single-line fields, 3 otherwise.
  final int? minLines;
  final ValueChanged<String>? onChanged;

  /// Obscured input with a show/hide button.
  final bool password;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    final labelWidget = Text.rich(TextSpan(text: label, style: DaType.fieldLabel.copyWith(color: c.textPrimary), children: [
      if (optional) TextSpan(text: ' (optional)', style: DaType.caption.copyWith(color: c.textMuted)),
    ]));
    final control = FTextFieldControl.managed(
      controller: controller,
      initial: controller == null && initialValue != null ? TextEditingValue(text: initialValue!) : null,
      onChange: onChanged == null ? null : (v) => onChanged!(v.text),
    );
    final description = helper == null ? null : Text(helper!);
    final error = errorText == null ? null : Text(errorText!);
    if (password) {
      return FTextField.password(
          control: control, label: labelWidget, hint: hint, description: description, error: error, autofocus: autofocus);
    }
    return FTextField(
      control: control,
      label: labelWidget,
      hint: hint,
      description: description,
      error: error,
      autofocus: autofocus,
      maxLines: maxLines,
      minLines: minLines ?? (maxLines == 1 ? 1 : 3),
    );
  }
}

/// Card or section heading (18 px semibold) with an optional muted caption.
class DaHeading extends StatelessWidget {
  const DaHeading(this.title, {super.key, this.caption});
  final String title;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    final heading = Text(title, style: DaType.heading.copyWith(color: c.textPrimary));
    if (caption == null) return heading;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      heading,
      Text(caption!, style: DaType.caption.copyWith(color: c.textMuted)),
    ]);
  }
}

/// Scrollable page frame for screens: side padding (16 px on phones, 40 px
/// otherwise), centred content up to [maxWidth].
class DaPage extends StatelessWidget {
  const DaPage({super.key, required this.children, this.maxWidth = DaLayout.contentMaxWidth});
  final List<Widget> children;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final side = DaLayout.isCompact(context) ? DaSpace.s4 : DaSpace.s10;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(side, DaSpace.s8, side, DaSpace.s12),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
        ),
      ),
    );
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
        control: FSwitch(
          semanticsLabel: title,
          value: locked ? true : value,
          onChange: onChanged,
          enabled: !locked && onChanged != null,
        ),
      );
}

/// Inline notice (info or error).  (HTML: .notice / .notice.error)
/// Forui [FAlert]: primary for info, destructive for errors (announced to
/// screen readers as a live region).
class DaNotice extends StatelessWidget {
  const DaNotice({super.key, required this.title, this.body, this.error = false});

  final String title;
  final String? body;
  final bool error;

  @override
  Widget build(BuildContext context) => FAlert(
        variant: error ? .destructive : .primary,
        liveRegion: error,
        icon: Icon(error ? FLucideIcons.circleAlert : FLucideIcons.info),
        title: Text(title),
        subtitle: body == null ? null : Text(body!),
      );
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

/// Progress bar, accent fill.  (HTML: .progress)  Forui [FDeterminateProgress].
class DaProgress extends StatelessWidget {
  const DaProgress(this.value, {super.key, this.semanticLabel});
  final double value;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => FDeterminateProgress(value: value.clamp(0, 1), semanticsLabel: semanticLabel);
}

/// The toast each toaster is showing, so a new one replaces it instead of
/// stacking. Keyed by the toaster, so nothing leaks when the app is rebuilt.
final _currentToast = Expando<FToasterEntry>('currentToast');

/// Shows a toast (Forui [showFToast], bottom right) with an optional action,
/// e.g. Undo. Needs the FToaster that main.dart puts above every screen.
void showDaToast(BuildContext context, String message, {String? actionLabel, VoidCallback? onAction, bool error = false}) {
  final c = DaColors.of(context);
  final toaster = context.findAncestorStateOfType<FToasterState>()!;
  _currentToast[toaster]?.dismiss();
  _currentToast[toaster] = showFToast(
    context: context,
    alignment: DaLayout.isCompact(context) ? .bottomCenter : .bottomEnd,
    icon: Icon(error ? FLucideIcons.circleAlert : FLucideIcons.check, color: error ? c.error : c.textPrimary),
    title: Text(message),
    duration: const Duration(seconds: 4),
    suffixBuilder: actionLabel == null
        ? null
        : (context, entry) => FButton(
              variant: .outline,
              size: .sm,
              mainAxisSize: .min,
              onPress: () {
                entry.dismiss();
                onAction?.call();
              },
              child: Text(actionLabel),
            ),
  );
}

// ---------------------------------------------------------------------------
// Buttons
// ---------------------------------------------------------------------------
//
// Use Forui's FButton directly:
//   primary (one per screen) FButton(onPress: …, mainAxisSize: .min, child: …)
//   secondary                FButton(variant: .outline, …)
//   quiet (Cancel, View all) FButton(variant: .ghost, …)
//   destructive confirm      FButton(variant: .destructive, …)
// Pass `mainAxisSize: .min` unless the button should fill its parent's width.

/// Icon-only button. Always has a tooltip, which is also its screen-reader
/// label: an icon alone isn't accessible. Forui [FButton.icon] + [FTooltip].
class DaIconButton extends StatelessWidget {
  const DaIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPress,
    this.variant = .ghost,
    this.selected = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPress;

  /// `.ghost` (default) in toolbars, `.outline` when it stands alone.
  final FButtonVariant variant;
  final bool selected;

  @override
  Widget build(BuildContext context) => FTooltip(
        tipBuilder: (context, _) => Text(tooltip),
        child: FButton.icon(
          variant: variant,
          selected: selected,
          semanticsLabel: tooltip,
          onPress: onPress,
          child: Icon(icon),
        ),
      );
}

/// One entry of a [DaMoreMenu].
typedef DaMenuEntry = ({IconData? icon, String label, VoidCallback onPress, bool destructive});

/// "…" button that opens a menu of secondary actions (copy link, export,
/// edit, delete). Forui [FPopoverMenu]. Pass groups; a divider separates them.
class DaMoreMenu extends StatelessWidget {
  const DaMoreMenu({super.key, required this.groups, this.tooltip = 'More actions', this.variant = .ghost});

  final List<List<DaMenuEntry>> groups;
  final String tooltip;
  final FButtonVariant variant;

  @override
  Widget build(BuildContext context) => FPopoverMenu(
        menuAnchor: Alignment.topRight,
        childAnchor: Alignment.bottomRight,
        menuBuilder: (context, controller, _) => [
          for (final group in groups)
            FItemGroup(children: [
              for (final e in group)
                FItem(
                  variant: e.destructive ? .destructive : .primary,
                  prefix: e.icon == null ? null : Icon(e.icon),
                  title: Text(e.label),
                  onPress: () {
                    controller.hide();
                    e.onPress();
                  },
                ),
            ]),
        ],
        builder: (context, controller, _) =>
            DaIconButton(icon: FLucideIcons.ellipsis, tooltip: tooltip, variant: variant, onPress: controller.toggle),
      );
}

/// Segmented control: pick one of 2–4 options (sunken track, raised
/// selection). Forui [FTabs] without content panels.
class DaSegmented<T> extends StatelessWidget {
  const DaSegmented({super.key, required this.options, required this.value, required this.onChanged});

  /// Value, label and optional icon of each segment.
  final List<(T, String, IconData?)> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => FTabs(
        control: .lifted(
          index: options.indexWhere((o) => o.$1 == value).clamp(0, options.length - 1),
          onChange: (i) => onChanged(options[i].$1),
        ),
        children: [
          for (final (_, label, icon) in options)
            FTabEntry(
              label: Row(mainAxisSize: MainAxisSize.min, children: [
                if (icon != null) ...[Icon(icon, size: 16), const SizedBox(width: 6)],
                Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
              ]),
              child: const SizedBox.shrink(),
            ),
        ],
      );
}
