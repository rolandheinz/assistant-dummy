// Digital Assistant · Neutral design tokens.
// Source of truth for colours, type, spacing, radius, elevation and motion.
// Mirrors design-tokens.json and the CSS variables in reference/overview.html.
//
// Rule of thumb: the UI is black, white and greys. The only hues are `error`
// (also the "Secret" meeting badge) and `warning` (amber meeting-type badge).
// Status is never shown by colour alone: always an icon and/or a word.
//
// ACCENT SLOT
// `primary`, `onPrimary` and `focus` carry ALL interactive colour (primary
// button, checked controls, switch on, selected nav icon, progress, charts,
// focus ring). By default they take K's orb colour (da_accent.dart, Your K →
// "Use K's colour in the app"); switched off they're black / white as below.
// For a fixed brand colour, pass `withAccent` in main.dart. Never use a hex
// value in a widget.

import 'package:material_ui/material_ui.dart';

/// Colour tokens for one theme (light or dark).
/// Read them in widgets with `DaColors.of(context)`.
@immutable
class DaColors extends ThemeExtension<DaColors> {
  const DaColors({
    required this.bgPage,
    required this.bgRaised,
    required this.bgSunken,
    required this.textPrimary,
    required this.textMuted,
    required this.textDisabled,
    required this.borderSubtle,
    required this.borderControl,
    required this.primary,
    required this.onPrimary,
    required this.error,
    required this.warning,
    required this.focus,
    required this.scrim,
  });

  /// App background behind cards and panels.
  final Color bgPage;

  /// Cards, sidebars, panels, sheets, inputs.
  final Color bgRaised;

  /// Hover and selected rows, filled chips, segmented-control track.
  final Color bgSunken;

  /// Body text, headings, icons.
  final Color textPrimary;

  /// Secondary text, captions, labels, inactive nav items.
  final Color textMuted;

  /// Disabled text and icons.
  final Color textDisabled;

  /// Dividers and card outlines. Decorative only.
  final Color borderSubtle;

  /// Outlines of inputs, secondary buttons, checkboxes, switch track (off).
  final Color borderControl;

  /// ACCENT SLOT. Primary buttons, checked checkboxes, switch (on), active tab,
  /// active chip, K avatar, progress, charts.
  final Color primary;

  /// Text and icons on `primary`.
  final Color onPrimary;

  /// Errors, validation, "Blocked", the "Secret" meeting badge.
  final Color error;

  /// Amber. Meeting-type badge for meetings that aren't secret.
  final Color warning;

  /// ACCENT SLOT. Keyboard focus ring (2 px).
  final Color focus;

  /// Modal barrier behind dialogs and sheets.
  final Color scrim;

  static const light = DaColors(
    bgPage: Color(0xFFF7F7F7),
    bgRaised: Color(0xFFFFFFFF),
    bgSunken: Color(0xFFF0F0F0),
    textPrimary: Color(0xFF171717),
    textMuted: Color(0xFF5F5F5F),
    textDisabled: Color(0xFFA3A3A3),
    borderSubtle: Color(0xFFE5E5E5),
    borderControl: Color(0xFF8C8C8C),
    primary: Color(0xFF171717),
    onPrimary: Color(0xFFFFFFFF),
    error: Color(0xFFB3261E),
    warning: Color(0xFF8F5500),
    focus: Color(0xFF171717),
    scrim: Color(0x66141414),
  );

  /// Dark (v2.1): dark grey, not near-black; softer text (~13:1); lighter
  /// surfaces for depth; desaturated red. Easier on the eyes.
  static const dark = DaColors(
    bgPage: Color(0xFF1E1E20),
    bgRaised: Color(0xFF27272A),
    bgSunken: Color(0xFF313134),
    textPrimary: Color(0xFFE4E4E7),
    textMuted: Color(0xFFA1A1A8),
    textDisabled: Color(0xFF6E6E74),
    borderSubtle: Color(0xFF3A3A3E),
    borderControl: Color(0xFF77777E),
    primary: Color(0xFFE4E4E7),
    onPrimary: Color(0xFF1E1E20),
    error: Color(0xFFF2948C),
    warning: Color(0xFFF2C46D),
    focus: Color(0xFFE4E4E7),
    scrim: Color(0x8C000000),
  );

  /// Returns a copy with a brand accent. Example for later:
  ///   DaColors.light.withAccent(const Color(0xFF1F5FBF), Colors.white)
  /// Check contrast: accent vs. background >= 3:1, onAccent vs. accent >= 4.5:1.
  DaColors withAccent(Color accent, Color onAccent) =>
      copyWith(primary: accent, onPrimary: onAccent, focus: accent);

  static DaColors of(BuildContext context) =>
      Theme.of(context).extension<DaColors>()!;

  @override
  DaColors copyWith({
    Color? bgPage,
    Color? bgRaised,
    Color? bgSunken,
    Color? textPrimary,
    Color? textMuted,
    Color? textDisabled,
    Color? borderSubtle,
    Color? borderControl,
    Color? primary,
    Color? onPrimary,
    Color? error,
    Color? warning,
    Color? focus,
    Color? scrim,
  }) {
    return DaColors(
      bgPage: bgPage ?? this.bgPage,
      bgRaised: bgRaised ?? this.bgRaised,
      bgSunken: bgSunken ?? this.bgSunken,
      textPrimary: textPrimary ?? this.textPrimary,
      textMuted: textMuted ?? this.textMuted,
      textDisabled: textDisabled ?? this.textDisabled,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      borderControl: borderControl ?? this.borderControl,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      error: error ?? this.error,
      warning: warning ?? this.warning,
      focus: focus ?? this.focus,
      scrim: scrim ?? this.scrim,
    );
  }

  // Value equality: the Forui theme (DaForuiScope) and Material's theme
  // animation only rebuild when a colour really changes, e.g. a new accent.
  List<Color> get _all => [bgPage, bgRaised, bgSunken, textPrimary, textMuted, textDisabled, borderSubtle, borderControl, primary, onPrimary, error, warning, focus, scrim];

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! DaColors) return false;
    final a = _all, b = other._all;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  DaColors lerp(ThemeExtension<DaColors>? other, double t) {
    if (other is! DaColors) return this;
    return DaColors(
      bgPage: Color.lerp(bgPage, other.bgPage, t)!,
      bgRaised: Color.lerp(bgRaised, other.bgRaised, t)!,
      bgSunken: Color.lerp(bgSunken, other.bgSunken, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      textDisabled: Color.lerp(textDisabled, other.textDisabled, t)!,
      borderSubtle: Color.lerp(borderSubtle, other.borderSubtle, t)!,
      borderControl: Color.lerp(borderControl, other.borderControl, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      error: Color.lerp(error, other.error, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      focus: Color.lerp(focus, other.focus, t)!,
      scrim: Color.lerp(scrim, other.scrim, t)!,
    );
  }
}

/// Spacing scale (logical pixels). Use these, not ad-hoc numbers.
abstract final class DaSpace {
  static const double s1 = 4; // icon to label
  static const double s2 = 8; // inside chips, between stacked lines
  static const double s3 = 12; // between buttons, list row gaps
  static const double s4 = 16; // compact card padding, grid gaps
  static const double s5 = 20; // stat card padding
  static const double s6 = 24; // card padding, gaps between cards
  static const double s8 = 32; // page padding (top), section spacing
  static const double s10 = 40; // page padding (sides, desktop)
  static const double s12 = 48; // between major sections
}

/// Corner radii.
abstract final class DaRadius {
  static const double sm = 6; // checkbox, small tags, segmented items
  static const double md = 8; // buttons, inputs, nav items, menus
  static const double lg = 12; // cards, toasts
  static const double xl = 16; // dialogs, sheets
  static const double pill = 999; // chips, switch, avatars

  static BorderRadius get smAll => BorderRadius.circular(sm);
  static BorderRadius get mdAll => BorderRadius.circular(md);
  static BorderRadius get lgAll => BorderRadius.circular(lg);
  static BorderRadius get xlAll => BorderRadius.circular(xl);
}

/// Shadows. Light, short and soft. No coloured or hard offset shadows.
abstract final class DaShadow {
  static List<BoxShadow> level1(Brightness b) => [
        BoxShadow(
          color: Colors.black.withValues(alpha: b == Brightness.dark ? 0.30 : 0.06),
          offset: const Offset(0, 1),
          blurRadius: 2,
        ),
      ];

  static List<BoxShadow> level2(Brightness b) => [
        BoxShadow(
          color: Colors.black.withValues(alpha: b == Brightness.dark ? 0.30 : 0.08),
          offset: const Offset(0, 4),
          blurRadius: 12,
        ),
      ];

  /// Toasts, menus, dialogs.
  static List<BoxShadow> float(Brightness b) => [
        BoxShadow(
          color: Colors.black.withValues(alpha: b == Brightness.dark ? 0.45 : 0.14),
          offset: const Offset(0, 12),
          blurRadius: 32,
        ),
      ];
}

/// Motion. Short fades and slides, no bounce.
abstract final class DaMotion {
  static const Duration tap = Duration(milliseconds: 100);
  static const Duration enter = Duration(milliseconds: 180);
  static const Duration exit = Duration(milliseconds: 140);
  static const Curve curve = Cubic(0.2, 0, 0, 1);
}

/// Type scale. Font: Inter (bundle it, see README). One family for everything,
/// including the "Digital Assistant" wordmark.
abstract final class DaType {
  static const String family = 'Inter';

  /// "Digital Assistant" wordmark, sidebar size. Hero: 40 px, letterSpacing -1.4.
  /// Always primary text colour, never the accent.
  static const TextStyle wordmark = TextStyle(
      fontFamily: family, fontSize: 20, height: 26 / 20, fontWeight: FontWeight.w700, letterSpacing: -0.5);

  /// Large clock at the top of the calendar panel.
  static const TextStyle clock = TextStyle(
      fontFamily: family, fontSize: 40, height: 44 / 40, fontWeight: FontWeight.w700, letterSpacing: -1.2,
      fontFeatures: [FontFeature.tabularFigures()]);
  static const TextStyle title = TextStyle(
      fontFamily: family, fontSize: 26, height: 32 / 26, fontWeight: FontWeight.w700, letterSpacing: -0.52);
  static const TextStyle stat = TextStyle(
      fontFamily: family, fontSize: 28, height: 34 / 28, fontWeight: FontWeight.w700, letterSpacing: -0.56,
      fontFeatures: [FontFeature.tabularFigures()]);
  static const TextStyle heading = TextStyle(
      fontFamily: family, fontSize: 18, height: 26 / 18, fontWeight: FontWeight.w600, letterSpacing: -0.18);
  static const TextStyle bodyLg = TextStyle(
      fontFamily: family, fontSize: 17, height: 26 / 17, fontWeight: FontWeight.w400);
  static const TextStyle body = TextStyle(
      fontFamily: family, fontSize: 15, height: 22 / 15, fontWeight: FontWeight.w400);
  static const TextStyle bodyStrong = TextStyle(
      fontFamily: family, fontSize: 15, height: 22 / 15, fontWeight: FontWeight.w500);
  static const TextStyle button = TextStyle(
      fontFamily: family, fontSize: 14, height: 20 / 14, fontWeight: FontWeight.w600);
  static const TextStyle fieldLabel = TextStyle(
      fontFamily: family, fontSize: 14, height: 20 / 14, fontWeight: FontWeight.w600);
  static const TextStyle caption = TextStyle(
      fontFamily: family, fontSize: 13, height: 18 / 13, fontWeight: FontWeight.w400);
  static const TextStyle chip = TextStyle(
      fontFamily: family, fontSize: 12, height: 16 / 12, fontWeight: FontWeight.w500);

  /// Overlines and table headers. Render the string in UPPERCASE yourself.
  static const TextStyle label = TextStyle(
      fontFamily: family, fontSize: 11, height: 16 / 11, fontWeight: FontWeight.w600, letterSpacing: 0.66);
}

/// Fixed layout sizes for the shell.
abstract final class DaLayout {
  static const double sidebarWidth = 240;
  static const double sidebarCollapsedWidth = 72;
  static const double sidePanelWidth = 340; // calendar / past meetings
  static const double contentMaxWidth = 1040;
  static const double chatMaxWidth = 880;
  static const double dialogMaxWidth = 480;
  static const double dialogWideMaxWidth = 680;

  // Control heights (buttons, fields, nav items) come from Forui's size theme:
  // desktop sizes with a mouse, touch sizes (44 px rule) on phones and tablets.
  // See DaForuiTheme and DaTheme.isTouch. design-tokens.json lists the values
  // the HTML reference uses.

  /// Below this width the right panel becomes an end drawer.
  static const double breakpointPanel = 1180;

  /// Below this width the sidebar becomes a drawer and layouts stack.
  static const double breakpointCompact = 760;

  /// True below [breakpointCompact] (phones): sidebar in a drawer, one column.
  static bool isCompact(BuildContext context) => MediaQuery.sizeOf(context).width < breakpointCompact;
}
