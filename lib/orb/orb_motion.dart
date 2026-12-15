// The orb's motion: a handful of numbers that ease towards the targets of
// the current state. Pure Dart, no widgets, so it's cheap and testable.
// Ported 1:1 from the prototype's `newState` / `step`.

import 'dart:math' as math;

import 'orb_style.dart';

class OrbMotion {
  /// Time in seconds.
  double t = 0;

  /// Phases that drive shape changes. [ph2] runs backwards while listening,
  /// so motion flows inward.
  double ph = 0, ph2 = 0;

  /// Rotation.
  double rot = 0;

  /// Current speed, spin, "thinking" blend (0–1) and direction (−1…1).
  double sp = 1, spin = 0.2, th = 0, dir = 1;

  /// Level (0–1): how much the orb "speaks". Drives size and amplitude.
  double lv = 0.3;

  // Targets per state: level, speed, spin, thinking, direction.
  static const _targets = <OrbMode, List<double>>{
    OrbMode.idle: [0.12, 0.3, 0.05, 0, 1],
    OrbMode.listening: [0.4, 0.7, 0.12, 0, -1],
    OrbMode.thinking: [0.35, 2, 1, 1, 1],
    OrbMode.speaking: [0.55, 1.2, 0.2, 0, 1],
  };

  /// Advances by [dt] seconds. [energy] (0–1) scales speed and amplitude;
  /// [calm] slows everything down (reduce motion).
  void step(double dt, OrbMode mode, double energy, bool calm) {
    final en = energy.clamp(0.0, 1.0);
    final sm = (0.55 + 0.9 * en) * (calm ? 0.3 : 1);
    final am = (0.7 + 0.6 * en) * (calm ? 0.35 : 1);
    final tt = _targets[mode]!;
    final k = 1 - math.exp(-dt * 3), kf = 1 - math.exp(-dt * 10);
    t += dt;
    sp += (tt[1] * sm - sp) * k;
    spin += (tt[2] * sm - spin) * k;
    th += (tt[3] - th) * k;
    dir += (tt[4] - dir) * k;
    // A made-up voice signal, so speaking and listening look alive without
    // audio. TODO(voice): feed the real microphone / speech level here.
    var v = tt[0];
    switch (mode) {
      case OrbMode.speaking:
        v = 0.2 + 0.8 * (0.85 * math.pow((math.sin(t * 5.3) * math.sin(t * 2.1 + 1)).abs(), 0.7) + 0.15 * math.sin(t * 11.7).abs());
      case OrbMode.listening:
        v = 0.3 + 0.35 * math.pow((math.sin(t * 3.1) * math.sin(t * 0.7 + 0.5)).abs(), 0.8);
      case OrbMode.idle:
        v = 0.12 + 0.05 * math.sin(t * 1.1);
      case OrbMode.thinking:
        break;
    }
    v = (tt[0] + (v - tt[0]) * am).clamp(0.0, 1.0);
    lv += (v - lv) * (mode == OrbMode.speaking || mode == OrbMode.listening ? kf : k);
    ph += dt * sp;
    ph2 += dt * sp * dir;
    rot += dt * spin;
  }

  /// Settles into [mode] (1.5 s), so a new orb doesn't start from nothing.
  void warmUp(OrbMode mode, double energy) {
    for (var i = 0; i < 30; i++) {
      step(0.05, mode, energy, false);
    }
  }
}
