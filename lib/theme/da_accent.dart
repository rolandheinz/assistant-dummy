// The app accent, taken from K's orb (Your K → Appearance → "Use K's colour
// in the app"). Fills the ACCENT SLOT of DaColors: primary, onPrimary, focus.
//
// UX rules this follows:
// - Accessible, always. Orb colours are bright pastels made for a dark
//   sphere; as button fills they'd fail contrast. So the hue is kept and the
//   tone is adjusted per theme until WCAG AA holds:
//     light: white text on the accent >= 4.5:1, accent vs. page, cards and
//            sunken surfaces >= 3:1 (buttons, switches and the focus ring
//            stay visible);
//     dark:  dark text on the accent >= 4.5:1, accent vs. surfaces >= 3:1.
// - Status colours keep their meaning. If the orb's main colour is close to
//   red (error, Secret) or amber (warning, meeting type), the orb's second
//   colour is used; if both are close, the hue is moved away.
// - Yellows (lime, lemon) turn olive when darkened enough for white text,
//   which reads as muddy, not as K's colour. The orb's second colour is
//   preferred then (Mochi: teal buttons rather than olive).
// - Only interactive things take the accent (primary buttons, checked
//   controls, progress, selection, focus). Text, surfaces and the wordmark
//   stay neutral, so the UI stays calm whatever colour is picked.
// - The user decides: the switch turns it off (black and white, as before).

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'da_tokens.dart';

abstract final class DaAccent {
  /// How close (in degrees of hue) a colour may get to a status colour.
  static const _minHueGap = 24.0;

  static double _contrast(Color a, Color b) {
    final la = a.computeLuminance(), lb = b.computeLuminance();
    return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
  }

  static double _hueGap(double a, double b) {
    final d = (a - b).abs() % 360;
    return math.min(d, 360 - d);
  }

  static List<double> get _statusHues => [
        HSLColor.fromColor(DaColors.light.error).hue,
        HSLColor.fromColor(DaColors.light.warning).hue,
      ];

  static bool _nearStatus(Color c) {
    final hsl = HSLColor.fromColor(c);
    // Greys have no real hue.
    if (hsl.saturation < 0.15) return false;
    return _statusHues.any((h) => _hueGap(hsl.hue, h) < _minHueGap);
  }

  /// Yellow-ish hues that go olive as an accent.
  static bool _muddy(Color c) {
    final hsl = HSLColor.fromColor(c);
    return hsl.saturation >= 0.15 && hsl.hue >= 50 && hsl.hue <= 100;
  }

  /// The orb colour the accent is based on: [a], or [b] if [a] looks like a
  /// status colour or goes muddy, or [a] moved away from the status hue.
  static Color seed(Color a, Color b) {
    bool good(Color c) => !_nearStatus(c) && !_muddy(c);
    if (good(a)) return a;
    if (good(b)) return b;
    if (!_nearStatus(a)) return a;
    if (!_nearStatus(b)) return b;
    var hsl = HSLColor.fromColor(a);
    for (final h in _statusHues) {
      if (_hueGap(hsl.hue, h) < _minHueGap) {
        final away = ((hsl.hue - h + 540) % 360 - 180) >= 0 ? 1 : -1;
        hsl = hsl.withHue((h + away * _minHueGap + 360) % 360);
      }
    }
    return hsl.toColor();
  }

  /// [base] with an accent derived from [seed] for this theme.
  static DaColors apply(DaColors base, Color seed, Brightness brightness) {
    final hsl = HSLColor.fromColor(seed);
    final surfaces = [base.bgPage, base.bgRaised, base.bgSunken];
    bool visible(Color c) => surfaces.every((s) => _contrast(c, s) >= 3);

    if (brightness == Brightness.light) {
      const on = Color(0xFFFFFFFF);
      // Calm the saturation a little: full-strength hues shout as fills.
      final h = hsl.withSaturation(math.min(hsl.saturation, 0.8));
      var l = math.min(h.lightness, 0.55);
      var c = h.withLightness(l).toColor();
      while (l > 0.05 && !(_contrast(on, c) >= 4.5 && visible(c))) {
        l -= 0.01;
        c = h.withLightness(l).toColor();
      }
      return base.withAccent(c, on);
    }

    final on = base.bgPage;
    final h = hsl.withSaturation(math.min(hsl.saturation, 0.85));
    // Not so light that it reads as white; light enough for dark text.
    var l = hsl.lightness.clamp(0.6, 0.8);
    var c = h.withLightness(l).toColor();
    while (l < 0.95 && !(_contrast(on, c) >= 4.5 && visible(c))) {
      l += 0.01;
      c = h.withLightness(l).toColor();
    }
    return base.withAccent(c, on);
  }

  /// Contrast of [a] against [b] (1–21), for tests and docs.
  static double contrast(Color a, Color b) => _contrast(a, b);
}
