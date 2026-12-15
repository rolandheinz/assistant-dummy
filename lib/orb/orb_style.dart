// K's orb: the looks, colour palettes and the four states.
// Ported from the orb prototype (reference/k-orb-prototype.html, "LOOKS",
// "FAMILIES" and "PALS"). 12 of its 21 looks are in the app.

import 'dart:ui' show Color;

/// What K is doing. Every look shows the same four states, so a state always
/// means the same thing, whatever the user picked. (Prototype: "Four states,
/// one grammar".)
enum OrbMode {
  idle('Idle'),
  listening('Listening'),
  thinking('Thinking'),
  speaking('Speaking');

  const OrbMode(this.label);
  final String label;
}

enum OrbFamily {
  aurora('Aurora'),
  liquid('Liquid'),
  spectrum('Spectrum'),
  explorations('Explorations');

  const OrbFamily(this.label);
  final String label;

  List<OrbLook> get looks => [for (final l in OrbLook.values) if (l.family == this) l];
}

/// One orb design. [a] and [b] are its original colours; a palette can
/// replace them.
enum OrbLook {
  aurora('Aurora', OrbFamily.aurora, Color(0xFFA78BFA), Color(0xFFFF7AB6), 'Three soft colour clouds drifting and blending.'),
  nebula('Aurora Nebula', OrbFamily.aurora, Color(0xFF8FA2FF), Color(0xFFFF8FD1), 'Smaller clouds with twinkling stars.'),
  liquid('Liquid', OrbFamily.liquid, Color(0xFF6EF2C0), Color(0xFF5CC8FF), 'A glossy blob wrapped in moving outlines.'),
  mercury('Liquid Mercury', OrbFamily.liquid, Color(0xFFDDE7FF), Color(0xFF6C8CFF), 'A chrome blob with a living highlight.'),
  twin('Liquid Twin', OrbFamily.liquid, Color(0xFF6EF2C0), Color(0xFF5CC8FF), 'Three droplets that merge and split.'),
  jelly('Liquid Jelly', OrbFamily.liquid, Color(0xFFFF8FD1), Color(0xFFA78BFA), 'See-through layers around a bright centre.'),
  spectrum('Spectrum', OrbFamily.spectrum, Color(0xFFFFB86B), Color(0xFFFF7AB6), 'A radial level meter around the centre.'),
  halo('Spectrum Halo', OrbFamily.spectrum, Color(0xFFFFB86B), Color(0xFFFF7AB6), 'Bars reaching inward from the rim.'),
  dots('Spectrum Dots', OrbFamily.spectrum, Color(0xFF6EF2C0), Color(0xFF5CC8FF), 'An LED-style dot meter.'),
  pills('Spectrum Pills', OrbFamily.spectrum, Color(0xFF7CF3FF), Color(0xFFA78BFA), 'Rounded equaliser bars that rest as dots.'),
  silk('Silk', OrbFamily.explorations, Color(0xFF7CF3FF), Color(0xFFA78BFA), 'Six soft threads anchored to the shell.'),
  wave('Wave', OrbFamily.explorations, Color(0xFF7CF3FF), Color(0xFFA78BFA), 'Three overlapping sound waves.'),
  ripple('Ripple', OrbFamily.explorations, Color(0xFFDDE7FF), Color(0xFF6C8CFF), 'Rings flow out to speak and in to listen.'),
  gyro('Gyro', OrbFamily.explorations, Color(0xFFFFB86B), Color(0xFFFF7AB6), 'Tumbling rings around a glowing core.'),
  // The prototype's "Kurt Mochi" preset: the Jelly drawing in Lime and teal,
  // energy 0.9 (reference/k-orb-prototype.html, PRESETS).
  mochi('Mochi', OrbFamily.explorations, Color(0xFFD4FF6B), Color(0xFF2EE6C5), 'Soft, friendly and bouncy.');

  const OrbLook(this.label, this.family, this.a, this.b, this.description);
  final String label;
  final OrbFamily family;
  final Color a;
  final Color b;
  final String description;

  /// Name inside its family: "Nebula" instead of "Aurora Nebula".
  String get shortLabel {
    final prefix = '${family.label} ';
    return label.startsWith(prefix) ? label.substring(prefix.length) : label;
  }

  /// Mochi is Jelly with its own colours and motion: picking it also picks
  /// its colours (Lime and teal) and energy 0.9, as in the prototype. Both can
  /// be changed afterwards. Its tile always shows its own colours.
  bool get bringsOwnStyle => this == mochi;

  /// Motion energy that comes with the look when it's picked.
  double? get energy => this == mochi ? 0.9 : null;

  static const OrbLook fallback = OrbLook.aurora;
}

/// A colour pair for the orb. Index 0 ([OrbPalette.original]) keeps the
/// look's own colours. Curated so contrast stays readable on the dark sphere.
class OrbPalette {
  const OrbPalette(this.label, [this.a, this.b]);
  final String label;
  final Color? a;
  final Color? b;

  static const original = OrbPalette('Original colours');

  static const all = [
    original,
    OrbPalette('Cyan and violet', Color(0xFF7CF3FF), Color(0xFFA78BFA)),
    OrbPalette('Violet and pink', Color(0xFFA78BFA), Color(0xFFFF7AB6)),
    OrbPalette('Mint and sky', Color(0xFF6EF2C0), Color(0xFF5CC8FF)),
    OrbPalette('Amber and rose', Color(0xFFFFB86B), Color(0xFFFF7AB6)),
    OrbPalette('Ice and indigo', Color(0xFFDDE7FF), Color(0xFF6C8CFF)),
    OrbPalette('Lime and teal', Color(0xFFD4FF6B), Color(0xFF2EE6C5)),
  ];

  /// Index of Amber and rose, the default for new users: the app accent
  /// comes out rose (the amber is skipped, it would read as a warning).
  static const defaultIndex = 4;

  /// The two colours [look] is drawn with.
  (Color, Color) colorsFor(OrbLook look) => (a ?? look.a, b ?? look.b);

  /// The named palette with exactly [look]'s own colours (e.g. Aurora →
  /// Violet and pink), or 0 if its colours are its own.
  static int sameAs(OrbLook look) {
    for (var i = 1; i < all.length; i++) {
      if (all[i].a == look.a && all[i].b == look.b) return i;
    }
    return 0;
  }

  /// The swatches to offer for [look]: every colour pair once. "Original
  /// colours" only shows when it isn't one of the named palettes.
  static List<int> choicesFor(OrbLook look) => [if (sameAs(look) == 0) 0, for (var i = 1; i < all.length; i++) i];
}

/// How lively the orb moves. Stored as 0–1 ("energy" in the prototype).
enum OrbEnergy {
  calm('Calm', 0.25),
  balanced('Balanced', 0.55),
  lively('Lively', 0.85);

  const OrbEnergy(this.label, this.value);
  final String label;
  final double value;

  static OrbEnergy nearest(double v) =>
      values.reduce((best, e) => (e.value - v).abs() < (best.value - v).abs() ? e : best);
}
