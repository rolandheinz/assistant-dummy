// K's orb as a widget.
//
// Performance rules (keep them when you change this file):
// - One Ticker per animated orb. A frame only advances the motion and
//   repaints the CustomPaint (via a Listenable); it never calls setState.
// - [fps] caps the frame rate: 60 for the big orb, 30 for tiles and headers.
//   Small avatars in message lists are static ([animate] false) and paint once.
// - RepaintBoundary isolates the orb, so its repaints don't repaint the page.
// - Tickers stop on their own when the route is hidden (TickerMode) or the
//   app is in the background.
// - Reduce motion (device setting or K's own switch) slows the orb down
//   instead of freezing it, so the state stays visible.

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'orb_motion.dart';
import 'orb_painter.dart';
import 'orb_style.dart';

class KOrb extends StatefulWidget {
  const KOrb({
    super.key,
    required this.look,
    this.palette = OrbPalette.original,
    this.mode = OrbMode.idle,
    this.energy = 0.55,
    this.calm = false,
    this.size,
    this.fps = 60,
    this.animate = true,
    this.semanticLabel,
  });

  final OrbLook look;
  final OrbPalette palette;
  final OrbMode mode;

  /// 0 (calm) … 1 (lively).
  final double energy;

  /// Slower, softer motion. The device's reduce-motion setting turns it on too.
  final bool calm;

  /// Width and height. Null fills the parent (square).
  final double? size;

  /// Frame-rate cap.
  final int fps;

  /// False paints one still frame (for small avatars in lists).
  final bool animate;

  /// Null keeps the orb out of the semantics tree (decorative).
  final String? semanticLabel;

  /// Tests turn this off: an endless animation never lets `pumpAndSettle`
  /// finish. Orbs then paint one still frame.
  static bool animationsEnabled = true;

  @override
  State<KOrb> createState() => _KOrbState();
}

class _Tick extends ChangeNotifier {
  void tick() => notifyListeners();
}

class _KOrbState extends State<KOrb> with SingleTickerProviderStateMixin {
  final _motion = OrbMotion();
  final _renderer = OrbRenderer();
  final _repaint = _Tick();
  Ticker? _ticker;
  Duration _last = Duration.zero;
  double _acc = 0;
  bool _reduceMotion = false;

  bool get _shouldRun => widget.animate && KOrb.animationsEnabled;

  @override
  void initState() {
    super.initState();
    _motion.warmUp(widget.mode, widget.energy);
    _sync();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  }

  @override
  void didUpdateWidget(KOrb old) {
    super.didUpdateWidget(old);
    if (!_shouldRun && old.mode != widget.mode) {
      // Still orbs jump to the new state.
      _motion.warmUp(widget.mode, widget.energy);
      _repaint.tick();
    }
    _sync();
  }

  void _sync() {
    if (_shouldRun && _ticker == null) {
      _last = Duration.zero;
      _ticker = createTicker(_onTick)..start();
    } else if (!_shouldRun && _ticker != null) {
      _ticker!.dispose();
      _ticker = null;
    }
  }

  void _onTick(Duration elapsed) {
    final dt = ((elapsed - _last).inMicroseconds / 1e6).clamp(0.0, 0.05);
    _last = elapsed;
    _acc += dt;
    if (_acc < 1 / widget.fps - 0.002) return;
    final step = _acc > 0.1 ? 0.1 : _acc;
    _acc = 0;
    _motion.step(step, widget.mode, widget.energy, widget.calm || _reduceMotion);
    _repaint.tick();
  }

  @override
  void dispose() {
    _ticker?.dispose();
    _repaint.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final (a, b) = widget.palette.colorsFor(widget.look);
    Widget orb = RepaintBoundary(
      child: CustomPaint(
        painter: OrbPainter(renderer: _renderer, motion: _motion, look: widget.look, a: a, b: b, repaint: _repaint),
        child: const SizedBox.expand(),
      ),
    );
    orb = widget.size == null ? AspectRatio(aspectRatio: 1, child: orb) : SizedBox.square(dimension: widget.size, child: orb);
    return widget.semanticLabel == null
        ? ExcludeSemantics(child: orb)
        : Semantics(image: true, label: widget.semanticLabel, child: ExcludeSemantics(child: orb));
  }
}
