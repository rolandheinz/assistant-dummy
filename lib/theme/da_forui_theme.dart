// Digital Assistant · Forui theme, built from the same tokens as DaTheme.
//
// Forui (https://forui.dev) widgets read an FThemeData, not Material's
// ThemeData. This file is the only bridge between the two: it maps DaColors,
// DaType and DaRadius onto Forui, so a token change in da_tokens.dart restyles
// Forui and Material widgets together. Never style a Forui widget with a hex
// value; change the token or the mapping here.
//
// Usage (see main.dart):
//   MaterialApp(builder: (context, child) => DaForuiScope(child: child!))

import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import 'da_theme.dart';
import 'da_tokens.dart';

/// Provides the Forui theme ([FTheme]) for everything below it, matching the
/// current Material theme (light or dark). Put it in MaterialApp.builder.
///
/// Building an FThemeData inherits ~50 widget styles (a few ms), so it's
/// built only when the colours, brightness or platform change. The cached
/// theme lives in State, not in a static, and is dropped on hot reload
/// ([State.reassemble]), so edits to this file show up without a restart.
class DaForuiScope extends StatefulWidget {
  const DaForuiScope({super.key, required this.child});
  final Widget child;

  @override
  State<DaForuiScope> createState() => _DaForuiScopeState();
}

class _DaForuiScopeState extends State<DaForuiScope> {
  (DaColors, Brightness, bool)? _key;
  FThemeData? _data;

  @override
  void reassemble() {
    super.reassemble();
    _data = null; // hot reload: rebuild from the (possibly edited) mapping
  }

  @override
  Widget build(BuildContext context) {
    final key = (DaColors.of(context), Theme.of(context).brightness, DaTheme.isTouch);
    if (_data == null || key != _key) {
      _key = key;
      _data = DaForuiTheme.build(key.$1, key.$2, touch: key.$3);
    }
    return FTheme(data: _data!, child: widget.child);
  }
}

abstract final class DaForuiTheme {
  /// Builds the Forui theme from the tokens. Prefer [DaForuiScope], which
  /// builds it only when needed.
  static FThemeData build(DaColors c, Brightness b, {required bool touch}) => _build(c, b, touch);

  /// Radii in Forui's scale. Buttons, fields, menus, tabs, toasts and nav items
  /// use `md`, cards `lg`, checkboxes `xs2`, tooltips `sm`.
  /// A getter, not a static final: hot reload doesn't re-run static initialisers.
  static FBorderRadius get radius => FBorderRadius(
    xs2: BorderRadius.circular(4),
    xs: DaRadius.smAll, // 6
    sm: DaRadius.smAll, // 6: tooltips, small tags
    md: DaRadius.mdAll, // 8: buttons, inputs, menus, nav items
    lg: DaRadius.lgAll, // 12: cards, toasts
    xl: DaRadius.xlAll, // 16: dialogs, sheets
    pill: BorderRadius.circular(DaRadius.pill),
  );

  static FThemeData _build(DaColors c, Brightness b, bool touch) {
    final dark = b == Brightness.dark;
    final onError = dark ? c.bgPage : Colors.white;

    // Surfaces and decorative lines.
    final colors = FColors(
      brightness: b,
      systemOverlayStyle: dark ? .light : .dark,
      barrier: c.scrim,
      background: c.bgRaised, // surface that controls, popovers and dialogs sit on
      foreground: c.textPrimary,
      primary: c.primary, // ACCENT SLOT
      primaryForeground: c.onPrimary,
      secondary: c.bgSunken,
      secondaryForeground: c.textPrimary,
      muted: c.bgSunken,
      mutedForeground: c.textMuted,
      destructive: c.error,
      destructiveForeground: onError,
      error: c.error,
      errorForeground: onError,
      card: c.bgRaised,
      border: c.borderSubtle, // cards, dividers, menus: decorative only
    );

    // Interactive controls (inputs, selects, checkboxes, outline buttons) get
    // the stronger `borderControl` outline: 3:1 contrast for UI components.
    final controls = colors.copyWith(border: c.borderControl);

    final face = FTypeface.inherit(colors: colors, touch: touch, fontFamily: DaType.family);
    final typography = FTypography(display: face, body: face);
    final controlTypography = FTypography(
      display: FTypeface.inherit(colors: controls, touch: touch, fontFamily: DaType.family),
      body: FTypeface.inherit(colors: controls, touch: touch, fontFamily: DaType.family),
    );

    FStyle styleFor(FColors colors, FTypography typography) => FStyle(
          formFieldStyle: .inherit(colors: colors, typography: typography, touch: touch),
          focusedOutlineStyle: FFocusedOutlineStyle(color: c.focus, borderRadius: radius.md),
          sizes: FSizes.inherit(touch: touch),
          iconStyle: IconThemeData(color: colors.foreground, size: 18),
          tappableStyle: FTappableStyle(),
          borderRadius: radius,
          shadow: DaShadow.level1(b),
        );
    final style = styleFor(colors, typography);
    final controlStyle = styleFor(controls, controlTypography);

    const haptics = FHapticFeedback();
    return FThemeData(
      debugLabel: 'Digital Assistant ${dark ? 'Dark' : 'Light'} ${touch ? 'Touch' : 'Desktop'}',
      colors: colors,
      touch: touch,
      typography: typography,
      style: style,
      hapticFeedback: haptics,
      buttonStyles: FButtonStyles.inherit(colors: controls, typography: controlTypography, style: controlStyle, touch: touch),
      textFieldStyles: FTextFieldSizeStyles.inherit(colors: controls, typography: controlTypography, style: controlStyle, touch: touch),
      selectStyle: FSelectStyle.inherit(
          colors: controls, icons: const FIcons.lucide(), typography: controlTypography, style: controlStyle, touch: touch),
      checkboxStyle: FCheckboxStyle.inherit(colors: controls, icons: const FIcons.lucide(), style: controlStyle, touch: touch),
      // Cards: radius 12, subtle border, shadow level 1 (HTML: .card).
      cardStyle: FCardStyle.inherit(colors: colors, typography: typography, style: style, touch: touch).copyWith(
        decoration: .boxDelta(
          color: c.bgRaised,
          borderRadius: DaRadius.lgAll,
          border: Border.all(color: c.borderSubtle),
          boxShadow: DaShadow.level1(b),
        ),
      ),
      // Dialogs: radius 16 and a 16 px margin on phones (HTML: .dialog).
      dialogStyle: FDialogStyle.inherit(colors: colors, typography: typography, style: style, hapticFeedback: haptics, touch: touch)
          .copyWith(
        decoration: .boxDelta(
          color: c.bgRaised,
          borderRadius: DaRadius.xlAll,
          border: Border.all(color: c.borderSubtle),
          boxShadow: DaShadow.float(b),
        ),
        insetPadding: const .value(EdgeInsets.all(DaSpace.s4)),
      ),
    );
  }
}
