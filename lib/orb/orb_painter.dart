// Draws one frame of an orb. Ported from the prototype's renderers (R.aurora,
// R.nebula, …); numbers are kept 1:1 so both look the same.
//
// Coordinates are the prototype's SVG viewBox (−200…200, centre 0,0); the
// canvas is scaled to the widget size, so blur radii scale with it.
//
// Performance:
// - Paint objects and the sphere's shaders are reused, not rebuilt per frame.
// - Soft clouds use a per-shape blur (MaskFilter), which is cheap for a few
//   shapes. Groups of many glowing lines use ONE blurred layer (saveLayer)
//   instead of one blur per line. At most 1 layer per frame.
// - The painter repaints from a Listenable, so a frame never rebuilds widgets.

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';

import 'orb_motion.dart';
import 'orb_style.dart';

const _white = Color(0xFFFFFFFF);
const _tau = math.pi * 2;
const _layerBounds = Rect.fromLTRB(-150, -150, 150, 150);

double _nz(double a, double t) => 0.5 * math.sin(a + t * 1.3) + 0.3 * math.sin(2 * a - t * 0.9 + 1.7) + 0.2 * math.sin(3 * a + t * 2.1 + 4);
double _rnd(int i, int j) => (math.sin((i + 1) * 12.9898 + j * 78.233) * 43758.5453).abs() % 1;

/// Smooth curve through [p] (Catmull-Rom as cubic Béziers).
Path _smooth(List<Offset> p, {required bool closed}) {
  final n = p.length;
  Offset at(int i) => closed ? p[(i % n + n) % n] : p[i.clamp(0, n - 1)];
  final path = Path()..moveTo(p[0].dx, p[0].dy);
  for (var i = 0; i < (closed ? n : n - 1); i++) {
    final a = at(i - 1), b = at(i), c = at(i + 1), e = at(i + 2);
    path.cubicTo(b.dx + (c.dx - a.dx) / 6, b.dy + (c.dy - a.dy) / 6, c.dx - (e.dx - b.dx) / 6, c.dy - (e.dy - b.dy) / 6, c.dx, c.dy);
  }
  if (closed) path.close();
  return path;
}

/// A wobbly closed shape: [n] points around a circle of radius [base].
Path _blob(OrbMotion s, double base, double amp, int n, double j, double rk) {
  final pts = <Offset>[];
  for (var i = 0; i < n; i++) {
    final a = i / n * _tau + s.rot * rk;
    final r = base + amp * _nz(a + j, s.ph * 1.6 + j * 1.3);
    pts.add(Offset(r * math.cos(a), r * math.sin(a)));
  }
  return _smooth(pts, closed: true);
}

// Fixed random data, as in the prototype.
final _stars = [
  for (var i = 0; i < 16; i++)
    (r: math.sqrt(_rnd(i, 1)) * 125, a: _rnd(i, 2) * _tau, f: 0.8 + _rnd(i, 3) * 2.2, p: _rnd(i, 4) * _tau, size: 0.9 + _rnd(i, 5) * 1.2),
];
final _silk = [
  for (var i = 0; i < 6; i++)
    (
      ang: i * 30 + _rnd(i, 1) * 12,
      dir: i.isOdd ? -1.0 : 1.0,
      off: (_rnd(i, 2) - 0.5) * 40,
      k: 1 + _rnd(i, 3),
      sp: 0.7 + _rnd(i, 4) * 0.8,
      p: _rnd(i, 5) * 6.28,
      useB: i.isOdd,
      op: 0.55 + _rnd(i, 6) * 0.4,
    ),
];

/// Reusable drawing state for one orb. Keep one per orb widget.
class OrbRenderer {
  final _fill = Paint();
  final _stroke = Paint()..style = PaintingStyle.stroke;
  final _layer = Paint();

  static final _masks = <double, MaskFilter>{};
  static MaskFilter _mask(double sigma) => _masks.putIfAbsent(sigma, () => MaskFilter.blur(BlurStyle.normal, sigma));
  static final _blurs = <double, ui.ImageFilter>{};
  static ui.ImageFilter _blur(double sigma) => _blurs.putIfAbsent(sigma, () => ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma));

  // "Goo": the droplets are drawn blurred into a layer whose alpha gets a
  // hard threshold, so overlapping droplets merge. (A composed blur + colour
  // filter on the layer renders wrongly on some backends.)
  static final _gooPaint = Paint()
    ..colorFilter = const ColorFilter.matrix([1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 22, -9 * 255]);

  static final _clip = Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: 149));

  Color? _shaderColor;
  late Shader _halo, _sphere;

  late Color _a, _b;

  void paint(Canvas canvas, Size size, OrbMotion s, OrbLook look, Color a, Color b) {
    _a = a;
    _b = b;
    if (_shaderColor != a) {
      _shaderColor = a;
      _halo = ui.Gradient.radial(Offset.zero, 196, [a.withValues(alpha: 0.3), a.withValues(alpha: 0)], [0.7, 1]);
      _sphere = ui.Gradient.radial(const Offset(0, -30), 180, const [Color(0xFF131A23), Color(0xFF090D12)]);
    }
    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2)
      ..scale(size.shortestSide / 400);

    // Outer glow, brighter when the level is high.
    _fill
      ..shader = _halo
      ..color = _white.withValues(alpha: (0.12 + 0.55 * s.lv).clamp(0, 1));
    canvas.drawCircle(Offset.zero, 196, _fill);
    // Dark sphere.
    _fill
      ..shader = _sphere
      ..color = _white;
    canvas.drawCircle(Offset.zero, 150, _fill);
    _fill.shader = null;

    canvas
      ..save()
      ..clipPath(_clip);
    switch (look) {
      case OrbLook.aurora:
        _aurora(canvas, s);
      case OrbLook.nebula:
        _nebula(canvas, s);
      case OrbLook.liquid:
        _liquid(canvas, s);
      case OrbLook.mercury:
        _mercury(canvas, s);
      case OrbLook.twin:
        _twin(canvas, s);
      case OrbLook.jelly:
        _jelly(canvas, s);
      case OrbLook.spectrum:
        _spectrum(canvas, s);
      case OrbLook.halo:
        _haloLook(canvas, s);
      case OrbLook.dots:
        _dots(canvas, s);
      case OrbLook.pills:
        _pills(canvas, s);
      case OrbLook.silk:
        _silkLook(canvas, s);
      case OrbLook.wave:
        _wave(canvas, s);
      case OrbLook.ripple:
        _ripple(canvas, s);
      case OrbLook.gyro:
        _gyro(canvas, s);
      case OrbLook.mochi: // Jelly in Mochi's lime and teal, as in the prototype
        _jelly(canvas, s);
    }
    canvas.restore();

    // Rim.
    _stroke
      ..color = a.withValues(alpha: 0.3)
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.butt;
    canvas
      ..drawCircle(Offset.zero, 150, _stroke)
      ..restore();
  }

  // --- primitives -----------------------------------------------------------

  void _circle(Canvas c, double x, double y, double r, Color col, {double op = 1, double? blur, bool screen = false, Shader? shader}) {
    _fill
      ..color = col.withValues(alpha: op.clamp(0, 1))
      ..maskFilter = blur == null ? null : _mask(blur)
      ..blendMode = screen ? BlendMode.screen : BlendMode.srcOver
      ..shader = shader;
    c.drawCircle(Offset(x, y), math.max(0, r), _fill);
    _fill
      ..maskFilter = null
      ..blendMode = BlendMode.srcOver
      ..shader = null;
  }

  void _fillPath(Canvas c, Path p, Color col, {double op = 1, double? blur, Shader? shader}) {
    _fill
      ..color = col.withValues(alpha: op.clamp(0, 1))
      ..maskFilter = blur == null ? null : _mask(blur)
      ..shader = shader;
    c.drawPath(p, _fill);
    _fill
      ..maskFilter = null
      ..shader = null;
  }

  void _strokePath(Canvas c, Path p, Color col, double op, double width, {bool round = false}) {
    _stroke
      ..color = col.withValues(alpha: op.clamp(0, 1))
      ..strokeWidth = width
      ..strokeCap = round ? StrokeCap.round : StrokeCap.butt
      ..strokeJoin = StrokeJoin.round;
    c.drawPath(p, _stroke);
  }

  void _line(Canvas c, double x1, double y1, double x2, double y2, Color col, double op, double width, {bool round = true}) {
    _stroke
      ..color = col.withValues(alpha: op.clamp(0, 1))
      ..strokeWidth = width
      ..strokeCap = round ? StrokeCap.round : StrokeCap.butt;
    c.drawLine(Offset(x1, y1), Offset(x2, y2), _stroke);
  }

  void _ring(Canvas c, double r, Color col, double op, double width) {
    _stroke
      ..color = col.withValues(alpha: op.clamp(0, 1))
      ..strokeWidth = width
      ..strokeCap = StrokeCap.butt;
    c.drawCircle(Offset.zero, math.max(0, r), _stroke);
  }

  void _ellipse(Canvas c, double rx, double ry, double deg, Color col, double op, double width) {
    _stroke
      ..color = col.withValues(alpha: op.clamp(0, 1))
      ..strokeWidth = width
      ..strokeCap = StrokeCap.butt;
    c
      ..save()
      ..rotate(deg * math.pi / 180)
      ..drawOval(Rect.fromCenter(center: Offset.zero, width: 2 * math.max(0.5, rx), height: 2 * math.max(0.5, ry)), _stroke)
      ..restore();
  }

  /// Draws [draw] into one blurred layer (the prototype's glow groups).
  void _glow(Canvas c, double sigma, double opacity, void Function() draw) {
    _layer
      ..imageFilter = _blur(sigma)
      ..color = _white.withValues(alpha: opacity);
    c.saveLayer(_layerBounds, _layer);
    draw();
    c.restore();
  }

  // Gradients that follow a shape's bounds (SVG objectBoundingBox).
  Shader _gloss(Rect r) => ui.Gradient.radial(
        Offset(r.left + 0.38 * r.width, r.top + 0.32 * r.height),
        0.75 * (r.width + r.height) / 2,
        [_white.withValues(alpha: 0.95), _a, _b],
        [0, 0.3, 1],
      );
  Shader _core(double radius) => ui.Gradient.radial(
        Offset(-0.2 * radius, -0.3 * radius),
        1.4 * radius,
        [_white, _a, _b],
        [0, 0.58, 1],
      );
  Shader _chrome(Rect r) => ui.Gradient.radial(
        Offset(r.left + 0.34 * r.width, r.top + 0.28 * r.height),
        0.85 * (r.width + r.height) / 2,
        [_white, const Color(0xFFD5DCE6), const Color(0xFF6B7684), const Color(0xFF1A1F26), _a],
        [0, 0.22, 0.55, 0.85, 1],
      );

  (double, double) _spoke(OrbMotion s, double a, double k) =>
      (0.5 + 0.5 * _nz(a * 2, s.ph2 * 2.2), math.pow(math.max(0, math.cos(a - s.rot * 3)), k).toDouble());

  // --- Aurora ---------------------------------------------------------------

  void _aurora(Canvas c, OrbMotion s) {
    final q0 = 18 + 55 * s.lv, sc = 0.85 + 0.35 * s.lv;
    for (final (w1, w2, p, col, r, op) in [(1.0, 1.3, 0.0, _a, 78.0, 0.9), (1.2, 0.9, 2.1, _b, 74.0, 0.85), (0.8, 1.1, 4.2, _white, 46.0, 0.35)]) {
      _circle(c, q0 * math.sin(s.ph * w1 + p + s.rot * 2), q0 * math.cos(s.ph * w2 + p * 1.3 + s.rot * 2), r * sc, col, op: op, blur: 26, screen: true);
    }
  }

  void _nebula(Canvas c, OrbMotion s) {
    final q0 = 28 + 62 * s.lv;
    for (var i = 0; i < 7; i++) {
      final w1 = 0.6 + (i % 3) * 0.35, w2 = 0.5 + (i % 4) * 0.3, p = i * 0.9;
      _circle(c, q0 * math.sin(s.ph * w1 + p + s.rot), q0 * math.cos(s.ph * w2 + p * 1.7 + s.rot), 30 + (i % 3) * 9 + 10 * s.lv, [_a, _b, _white][i % 3],
          op: i % 3 == 2 ? 0.3 : 0.75, blur: 16, screen: true);
    }
    final ro = s.rot * 0.5;
    for (final st in _stars) {
      final a = st.a + ro, tw = 0.5 + 0.5 * math.sin(s.t * st.f + st.p);
      _circle(c, st.r * math.cos(a), st.r * math.sin(a), st.size * (0.6 + 0.4 * tw), _white, op: 0.15 + 0.75 * tw * (0.4 + 0.6 * s.lv));
    }
  }

  // --- Liquid ---------------------------------------------------------------

  void _liquid(Canvas c, OrbMotion s) {
    final d = [for (var j = 0; j < 3; j++) _blob(s, 62 - j * 16 + 28 * s.lv, (5 + 24 * s.lv) * (1 - j * 0.2), 10, j.toDouble(), j.isOdd ? -1.5 : 1.5)];
    _fillPath(c, d[0], _a, op: 0.55, blur: 16);
    _fillPath(c, d[0], _white, op: 0.92, shader: _gloss(d[0].getBounds()));
    _strokePath(c, d[1], _white, 0.55, 1.2);
    _strokePath(c, d[2], _b, 0.55, 1.2);
  }

  void _mercury(Canvas c, OrbMotion s) {
    final d = _blob(s, 66 + 26 * s.lv, 5 + 22 * s.lv, 10, 0, 1);
    final hx = -26 - 6 * s.lv, hy = -32 - 6 * s.lv;
    final hl = <Offset>[];
    for (var i = 0; i < 8; i++) {
      final a = i / 8 * _tau, r = 14 + 4 * s.lv + 3 * math.sin(a * 2 + s.ph * 2);
      hl.add(Offset(hx + r * 1.4 * math.cos(a), hy + r * 0.8 * math.sin(a)));
    }
    _fillPath(c, d, _a, op: 0.35, blur: 16);
    _fillPath(c, d, _white, shader: _chrome(d.getBounds()));
    _strokePath(c, d, _a, 0.6, 1.5);
    _fillPath(c, _smooth(hl, closed: true), _white, op: 0.6);
  }

  void _twin(Canvas c, OrbMotion s) {
    final q0 = 20 + 40 * s.lv;
    final drops = <({double x, double y, double r, int i})>[];
    for (var i = 0; i < 3; i++) {
      final a = s.ph * (0.9 + i * 0.35) + i * 2.1 + s.rot;
      drops.add((x: q0 * math.cos(a), y: q0 * math.sin(a * (i == 1 ? 1.3 : 1)), r: 50 + 10 * s.lv - i * 7, i: i));
    }
    for (final d in drops) {
      _circle(c, d.x, d.y, d.r, d.i == 1 ? _b : _a, op: 0.45, blur: 26);
    }
    // Droplets merge: blur + alpha threshold in one layer.
    c.saveLayer(_layerBounds, _gooPaint);
    for (final d in drops) {
      _circle(c, d.x, d.y, d.r, [_a, _b, _white][d.i], blur: 10);
    }
    c.restore();
    for (final d in drops) {
      _circle(c, d.x - d.r * 0.35, d.y - d.r * 0.4, d.r * 0.16, _white, op: 0.45);
    }
  }

  void _jelly(Canvas c, OrbMotion s) {
    final layers = [
      for (final (j, b) in const [96.0, 76.0, 56.0, 36.0].indexed) _blob(s, b * (0.85 + 0.25 * s.lv), (4 + 18 * s.lv) * (1 - j * 0.15), 10, j * 1.7, j.isOdd ? -1 : 1),
    ];
    _fillPath(c, layers[3], _a, op: 0.6, blur: 16);
    for (var j = 0; j < 3; j++) {
      _fillPath(c, layers[j], j.isOdd ? _b : _a, op: const [0.18, 0.24, 0.32][j]);
      _strokePath(c, layers[j], _white, 0.18, 1);
    }
    _fillPath(c, layers[3], _white, shader: _gloss(layers[3].getBounds()));
  }

  // --- Spectrum -------------------------------------------------------------

  void _spectrum(Canvas c, OrbMotion s) {
    const n = 72, r0 = 38.0;
    final bars = <(double, double, double, double, Color, double)>[];
    for (var i = 0; i < n; i++) {
      final a = i / n * _tau;
      final (nv, hl) = _spoke(s, a, 8);
      final len = 3 + (1 - s.th) * (8 + 72 * s.lv) * nv + s.th * 52 * hl, co = math.cos(a), si = math.sin(a);
      bars.add((r0 * co, r0 * si, (r0 + len) * co, (r0 + len) * si, i.isOdd ? _b : _a, 0.4 + 0.6 * math.max(nv * (1 - s.th), hl * s.th)));
    }
    _circle(c, 0, 0, 40 + 40 * s.lv, _a, op: 0.3, blur: 26);
    _glow(c, 5, 0.6, () {
      for (final b in bars) {
        _line(c, b.$1, b.$2, b.$3, b.$4, b.$5, b.$6, 4, round: false);
      }
    });
    for (final b in bars) {
      _line(c, b.$1, b.$2, b.$3, b.$4, b.$5, b.$6, 2.4);
    }
    _ring(c, 30, _a, 0.5, 1);
  }

  void _haloLook(Canvas c, OrbMotion s) {
    const n = 90, ro = 140.0;
    final bars = <(double, double, double, double, Color, double)>[];
    for (var i = 0; i < n; i++) {
      final a = i / n * _tau;
      final (nv, hl) = _spoke(s, a, 8);
      final len = 4 + (1 - s.th) * (8 + 62 * s.lv) * nv + s.th * 48 * hl, co = math.cos(a), si = math.sin(a);
      bars.add((ro * co, ro * si, (ro - len) * co, (ro - len) * si, i.isOdd ? _b : _a, 0.4 + 0.6 * math.max(nv * (1 - s.th), hl * s.th)));
    }
    _circle(c, 0, 0, 22 + 26 * s.lv, _a, op: 0.55, blur: 26);
    _glow(c, 5, 1, () {
      for (final b in bars) {
        _line(c, b.$1, b.$2, b.$3, b.$4, b.$5, b.$6, 4, round: false);
      }
    });
    for (final b in bars) {
      _line(c, b.$1, b.$2, b.$3, b.$4, b.$5, b.$6, 2);
    }
    final core = 7 + 8 * s.lv;
    _circle(c, 0, 0, core, _white, shader: _gloss(Rect.fromCircle(center: Offset.zero, radius: core)));
  }

  void _dots(Canvas c, OrbMotion s) {
    const n = 32, k = 7;
    _circle(c, 0, 0, 30 + 40 * s.lv, _a, op: 0.3, blur: 26);
    for (var i = 0; i < n; i++) {
      final a = i / n * _tau + s.rot * 0.2;
      final (nv, hl) = _spoke(s, a, 6);
      final lvl = (1 - s.th) * (0.12 + 0.88 * s.lv) * nv + s.th * (0.1 + 0.9 * hl);
      final ca = math.cos(a), sa = math.sin(a);
      for (var j = 0; j < k; j++) {
        final lit = (lvl * k * 1.15 - j).clamp(0.0, 1.0), r = 34.0 + j * 14;
        _circle(c, r * ca, r * sa, 1.8 + 1.4 * lit, j >= 5 ? _b : _a, op: 0.1 + 0.9 * lit);
      }
    }
  }

  void _pills(Canvas c, OrbMotion s) {
    final bars = <(double, double, Color)>[];
    for (var i = 0; i < 13; i++) {
      final x = -120.0 + i * 20, maxH = math.sqrt(140 * 140 - x * x) - 14;
      final nv = 0.5 + 0.5 * _nz(x * 0.035, s.ph2 * 2.4 + i * 0.2);
      final center = 1 - math.pow(x / 140, 2);
      final bump = math.exp(-math.pow((x - 110 * math.sin(s.rot * 2.5)) / 28, 2));
      final lvl = (1 - s.th) * (0.04 + 0.96 * s.lv * nv * center) + s.th * (0.05 + 0.6 * bump);
      bars.add((x, math.max(0.5, maxH * lvl), x.abs() < 50 ? _a : _b));
    }
    _glow(c, 5, 1, () {
      for (final (x, h, col) in bars) {
        _line(c, x, -h, x, h, col, 0.6, 14);
      }
    });
    for (final (x, h, col) in bars) {
      _line(c, x, -h, x, h, col, 1, 10);
    }
  }

  // --- Explorations ---------------------------------------------------------

  void _silkLook(Canvas c, OrbMotion s) {
    final amp = 8 + 70 * s.lv;
    final threads = <(Path, Color, double)>[];
    for (final q in _silk) {
      final a = (q.ang + s.rot * 40 * q.dir) * math.pi / 180, co = math.cos(a), si = math.sin(a);
      final pts = <Offset>[];
      for (var x = -150.0; x <= 150; x += 20) {
        final u = x / 150, env = math.pow(math.max(0, math.cos(u * math.pi / 2)), 1.5);
        final y = env * (q.off + amp * math.sin(q.k * u * math.pi + s.ph * q.sp * 2 + q.p) * (0.7 + 0.3 * math.sin(s.ph * 0.7 + q.p)));
        pts.add(Offset(x * co - y * si, x * si + y * co));
      }
      threads.add((_smooth(pts, closed: false), q.useB ? _b : _a, q.op));
    }
    _glow(c, 5, 0.6, () {
      for (final (p, col, op) in threads) {
        _strokePath(c, p, col, op, 4);
      }
    });
    for (final (p, col, op) in threads) {
      _strokePath(c, p, col, op, 1.6, round: true);
    }
  }

  void _wave(Canvas c, OrbMotion s) {
    final amp = (4 + 62 * s.lv) * (1 - 0.45 * s.th);
    final waves = <(Path, Color, double)>[];
    for (final (f, sp, p, col, scale, op) in [(1.6, 1.0, 0.0, _a, 1.0, 0.95), (2.3, -1.3, 1.8, _b, 0.8, 0.9), (3.1, 1.7, 3.6, _white, 0.55, 0.5)]) {
      final pts = <Offset>[];
      for (var x = -150.0; x <= 150; x += 15) {
        final u = x / 150, env = math.pow(math.max(0, 1 - u * u), 2);
        pts.add(Offset(x, env * amp * scale * math.sin(f * u * math.pi + s.ph2 * sp * 3 + p)));
      }
      waves.add((_smooth(pts, closed: false), col, op));
    }
    _glow(c, 5, 0.7, () {
      for (final (p, col, op) in waves) {
        _strokePath(c, p, col, op, 5);
      }
    });
    for (final (p, col, op) in waves) {
      _strokePath(c, p, col, op, 2, round: true);
    }
  }

  void _ripple(Canvas c, OrbMotion s) {
    final core = 10 + 24 * s.lv;
    _circle(c, 0, 0, core, _b, op: 0.8, blur: 16);
    for (var i = 0; i < 6; i++) {
      final fr = (s.ph2 * 0.35 + i / 6) % 1;
      _ring(c, 16 + fr * 132, i.isOdd ? _b : _a, math.sin(fr * math.pi) * (0.25 + 0.75 * s.lv), 1.5);
    }
    _circle(c, 0, 0, core, _white, shader: _core(core));
  }

  void _gyro(Canvas c, OrbMotion s) {
    final q0 = 90 + 24 * s.lv;
    final rings = [
      for (final (i, (f, base, col, op)) in [(0.9, 0.0, _a, 0.9), (1.25, 60.0, _b, 0.85), (0.7, 120.0, _white, 0.45)].indexed)
        (rr: q0 - i * 7, tilt: math.cos(s.ph * f + i * 1.1).abs(), deg: base + s.rot * 50 * (i.isOdd ? -1 : 1), col: col, op: op),
    ];
    final core = 8 + 14 * s.lv;
    _circle(c, 0, 0, core, _a, op: 0.8, blur: 16);
    _glow(c, 5, 0.6, () {
      for (final r in rings) {
        _ellipse(c, r.rr, r.rr * r.tilt, r.deg, r.col, r.op, 5);
      }
    });
    for (final r in rings) {
      _ellipse(c, r.rr, r.rr * r.tilt, r.deg, r.col, r.op, 1.8);
    }
    _circle(c, 0, 0, core, _white, shader: _core(core));
  }
}

/// Paints an orb. Repaints when [repaint] fires (one tick of the motion);
/// a frame never rebuilds widgets.
class OrbPainter extends CustomPainter {
  OrbPainter({required this.renderer, required this.motion, required this.look, required this.a, required this.b, super.repaint});

  final OrbRenderer renderer;
  final OrbMotion motion;
  final OrbLook look;
  final Color a;
  final Color b;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    renderer.paint(canvas, size, motion, look, a, b);
  }

  @override
  bool shouldRepaint(OrbPainter old) => old.look != look || old.a != a || old.b != b || old.motion != motion;
}
