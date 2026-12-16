// Draws the tour above the whole app: dims the page, cuts a spotlight around
// the current target and shows K's card next to it.
// Steps: tour_steps.dart. State (current step, seen or not): AppState.
//
// While the tour runs, the app behind it takes no clicks, focus or screen
// reader focus. Keys: Enter / → next, ← back, Esc skip.

import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../orb/k_orb.dart';
import '../orb/orb_style.dart';
import '../screens/your_k_tabs.dart';
import '../theme/da_tokens.dart';
import '../widgets/da_components.dart';
import 'tour_steps.dart';

/// Wraps the app (in MaterialApp.builder) and shows the tour when
/// [AppState.tourStep] is set.
class TourHost extends StatelessWidget {
  const TourHost({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final step = AppStateScope.of(context).tourStep;
    return Stack(fit: StackFit.expand, children: [
      ExcludeFocus(excluding: step != null, child: child),
      // Its own Overlay: the tour sits above the Navigator's, and tooltips need one.
      if (step != null) BlockSemantics(child: Overlay.wrap(child: _Tour(step: step))),
    ]);
  }
}

class _Tour extends StatefulWidget {
  const _Tour({required this.step});
  final int step;

  @override
  State<_Tour> createState() => _TourState();
}

class _TourState extends State<_Tour> with SingleTickerProviderStateMixin {
  // After a step or size change the target may still move (page change, phone
  // drawer, sidebar), so its position is followed for a moment.
  late final _follow = AnimationController(vsync: this, duration: const Duration(milliseconds: 600))..addListener(_measure);
  final _next = FocusNode(debugLabel: 'tour next');
  Rect? _target;

  TourStep get _step => tourSteps[widget.step];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    MediaQuery.sizeOf(context); // follow again when the window changes
    _follow.forward(from: 0);
    _focusNext();
  }

  @override
  void didUpdateWidget(_Tour old) {
    super.didUpdateWidget(old);
    if (old.step == widget.step) return;
    _follow.forward(from: 0);
    _focusNext();
  }

  void _focusNext() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _next.requestFocus();
      });

  void _measure() {
    final spot = _step.spot;
    final rect = spot == null ? null : TourTarget.rectOf(spot);
    // Keep the last spot while the next page is being built.
    if (spot != null && rect == null && !_follow.isCompleted) return;
    if (rect != _target) setState(() => _target = rect);
  }

  @override
  void dispose() {
    _follow.dispose();
    _next.dispose();
    super.dispose();
  }

  void _go(int step) {
    final app = AppStateScope.of(context);
    if (step < 0) return;
    if (step >= tourSteps.length) return app.endTour();
    app.showTourStep(step, page: DaLayout.isCompact(context) ? Destination.chat : tourSteps[step].destination);
  }

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    final screen = MediaQuery.sizeOf(context);
    final reduce = MediaQuery.disableAnimationsOf(context);
    final centred = _step.spot == null;
    final hole = centred ? null : _target?.inflate(6).intersect((Offset.zero & screen).deflate(4));
    final scrim = Colors.black.withValues(alpha: 0.62);

    return Material(
      type: MaterialType.transparency,
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.escape): () => AppStateScope.of(context).endTour(),
          const SingleActivator(LogicalKeyboardKey.arrowRight): () => _go(widget.step + 1),
          const SingleActivator(LogicalKeyboardKey.arrowLeft): () => _go(widget.step - 1),
        },
        child: FocusScope(
          debugLabel: 'tour',
          child: Stack(fit: StackFit.expand, children: [
            // Takes every click, so nothing behind the tour reacts.
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _next.requestFocus,
              child: hole == null
                  ? ColoredBox(color: scrim)
                  : TweenAnimationBuilder<Rect?>(
                      tween: RectTween(begin: hole.inflate(32), end: hole),
                      duration: reduce ? Duration.zero : const Duration(milliseconds: 260),
                      curve: DaMotion.curve,
                      builder: (context, r, _) => CustomPaint(painter: _Spotlight(r ?? hole, scrim, c.primary)),
                    ),
            ),
            SafeArea(
              child: CustomSingleChildLayout(
                delegate: _CardPosition(hole, MediaQuery.paddingOf(context).topLeft),
                child: TweenAnimationBuilder<double>(
                  key: ValueKey(widget.step),
                  tween: Tween(begin: 0, end: 1),
                  duration: reduce ? Duration.zero : const Duration(milliseconds: 240),
                  curve: DaMotion.curve,
                  builder: (context, t, child) =>
                      Opacity(opacity: t, child: Transform.translate(offset: Offset(0, 8 * (1 - t)), child: child)),
                  child: _card(context, centred),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _card(BuildContext context, bool centred) {
    final app = AppStateScope.of(context);
    final c = DaColors.of(context);
    final i = widget.step;
    final first = i == 0;
    final last = i == tourSteps.length - 1;
    final stops = tourSteps.length - 2; // without welcome and finish

    final title = Text(_step.title, textAlign: centred ? TextAlign.center : null, style: (centred ? DaType.title : DaType.heading).copyWith(color: c.textPrimary));
    final body = Text(_step.body, textAlign: centred ? TextAlign.center : null, style: DaType.body.copyWith(color: c.textMuted));
    final next = FButton(
      focusNode: _next,
      mainAxisSize: .min,
      onPress: () => _go(i + 1),
      child: Text(first ? 'Show me around' : (last ? 'Start' : 'Next')),
    );
    final skip = FButton(variant: .ghost, mainAxisSize: .min, onPress: app.endTour, child: Text(first ? 'Not now' : 'Skip tour'));

    return Semantics(
      container: true,
      explicitChildNodes: true,
      scopesRoute: true,
      namesRoute: true,
      label: first || last ? _step.title : 'Tour, step $i of $stops: ${_step.title}',
      child: Container(
        width: centred ? 420 : _CardPosition.cardWidth,
        decoration: BoxDecoration(
          color: c.bgRaised,
          borderRadius: DaRadius.xlAll,
          border: Border.all(color: c.borderSubtle),
          boxShadow: DaShadow.float(Theme.of(context).brightness),
        ),
        // Small windows and large text sizes scroll instead of overflowing;
        // a stop's buttons stay in view.
        child: centred
            ? SingleChildScrollView(
                padding: const EdgeInsets.all(DaSpace.s8),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  KOrb(look: app.kLook, palette: app.kPalette, energy: app.kEnergy, calm: app.kCalm, mode: OrbMode.speaking, size: 160),
                  const SizedBox(height: DaSpace.s4),
                  title,
                  const SizedBox(height: DaSpace.s2),
                  body,
                  const SizedBox(height: DaSpace.s6),
                  Wrap(alignment: WrapAlignment.center, spacing: DaSpace.s2, runSpacing: DaSpace.s2, children: [if (first) skip, next]),
                ]),
              )
            : Padding(
                padding: const EdgeInsets.all(DaSpace.s5),
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Flexible(
                    child: SingleChildScrollView(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        Row(children: [
                          const ExcludeSemantics(child: DaKAvatar(size: 36, live: true, mode: OrbMode.speaking)),
                          const SizedBox(width: DaSpace.s3),
                          Expanded(child: title),
                        ]),
                        const SizedBox(height: DaSpace.s3),
                        body,
                        if (_step.pickColour) ...[
                          const SizedBox(height: DaSpace.s3),
                          Wrap(spacing: DaSpace.s1, runSpacing: DaSpace.s1, children: [
                            for (final p in OrbPalette.choicesFor(app.kLook))
                              KPaletteSwatch(palette: OrbPalette.all[p], look: app.kLook, selected: p == app.kPaletteIndex, onPress: () => app.kPaletteIndex = p),
                          ]),
                        ],
                      ]),
                    ),
                  ),
                  const SizedBox(height: DaSpace.s4),
                  DaProgress(i / stops, semanticLabel: 'Step $i of $stops'),
                  const SizedBox(height: DaSpace.s3),
                  Wrap(alignment: WrapAlignment.spaceBetween, spacing: DaSpace.s2, runSpacing: DaSpace.s2, children: [
                    skip,
                    Row(mainAxisSize: MainAxisSize.min, children: [
                      FButton(variant: .outline, mainAxisSize: .min, onPress: () => _go(i - 1), child: const Text('Back')),
                      const SizedBox(width: DaSpace.s2),
                      next,
                    ]),
                  ]),
                ]),
              ),
      ),
    );
  }
}

/// Dims everything except [hole] and rings it in the accent colour.
class _Spotlight extends CustomPainter {
  const _Spotlight(this.hole, this.scrim, this.ring);
  final Rect hole;
  final Color scrim;
  final Color ring;

  @override
  void paint(Canvas canvas, Size size) {
    final r = RRect.fromRectAndRadius(hole, const Radius.circular(DaRadius.lg));
    canvas
      ..drawPath(Path()..fillType = PathFillType.evenOdd..addRect(Offset.zero & size)..addRRect(r), Paint()..color = scrim)
      ..drawRRect(r, Paint()..style = PaintingStyle.stroke..strokeWidth = 2..color = ring);
  }

  @override
  bool shouldRepaint(_Spotlight old) => old.hole != hole || old.scrim != scrim || old.ring != ring;
}

/// Puts the card next to the target: right, left, above or below, wherever it
/// fits. Without a target it's centred.
class _CardPosition extends SingleChildLayoutDelegate {
  const _CardPosition(this.target, this.origin);
  final Rect? target;

  /// The safe area's offset: [target] is in screen coordinates.
  final Offset origin;

  static const cardWidth = 360.0;
  static const _gap = 14.0;
  static const _margin = 16.0;

  bool _fitsRight(Rect t, Size size) => t.right + _gap + cardWidth + _margin <= size.width;
  bool _fitsLeft(Rect t) => t.left - _gap - cardWidth >= _margin;
  double _above(Rect t) => t.top - _gap - _margin;
  double _below(Rect t, Size size) => size.height - t.bottom - _gap - _margin;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final free = constraints.loosen().deflate(const EdgeInsets.all(_margin));
    final size = constraints.biggest;
    final t = target?.shift(-origin);
    if (t == null || _fitsRight(t, size) || _fitsLeft(t)) return free;
    // Above or below: no taller than the bigger gap, so it never covers the target.
    return free.copyWith(maxHeight: math.max(_above(t), _below(t, size)).clamp(0, free.maxHeight));
  }

  @override
  Offset getPositionForChild(Size size, Size child) {
    final t = target?.shift(-origin);
    if (t == null) return Offset((size.width - child.width) / 2, (size.height - child.height) / 2);
    final y = (t.height > child.height ? t.center.dy - child.height / 2 : t.top).clamp(_margin, size.height - child.height - _margin);
    if (_fitsRight(t, size)) return Offset(t.right + _gap, y);
    if (_fitsLeft(t)) return Offset(t.left - _gap - child.width, y);
    final x = (t.center.dx - child.width / 2).clamp(_margin, size.width - child.width - _margin);
    return Offset(x, child.height <= _above(t) ? t.top - _gap - child.height : t.bottom + _gap);
  }

  @override
  bool shouldRelayout(_CardPosition old) => old.target != target || old.origin != origin;
}
