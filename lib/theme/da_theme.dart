// Digital Assistant · Material ThemeData, light and dark.
//
// Controls (buttons, fields, switches, tabs, dialogs, menus, toasts, tooltips)
// are Forui widgets, themed in da_forui_theme.dart from the same tokens. This
// Material theme only styles what is still Material: the app frame (Scaffold,
// AppBar, Drawer), text defaults, dividers, scrollbars and the acronym table,
// and it carries DaColors as a ThemeExtension.
//
// Usage:
//   MaterialApp(theme: DaTheme.light(), darkTheme: DaTheme.dark(), themeMode: …)

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'da_tokens.dart';

abstract final class DaTheme {
  /// Pass custom colours (e.g. `DaColors.light.withAccent(...)`) to add a brand accent later.
  static ThemeData light([DaColors colors = DaColors.light]) => _build(Brightness.light, colors);
  static ThemeData dark([DaColors colors = DaColors.dark]) => _build(Brightness.dark, colors);

  /// True on phones and tablets: controls grow to 44 px (UX touch-target rule).
  static bool get isTouch =>
      defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS;

  static ThemeData _build(Brightness b, DaColors c) {
    final scheme = ColorScheme(
      brightness: b,
      primary: c.primary,
      onPrimary: c.onPrimary,
      secondary: c.primary,
      onSecondary: c.onPrimary,
      error: c.error,
      onError: b == Brightness.light ? Colors.white : const Color(0xFF1E1E20),
      surface: c.bgRaised,
      onSurface: c.textPrimary,
      onSurfaceVariant: c.textMuted,
      surfaceContainerLowest: c.bgRaised,
      surfaceContainerLow: c.bgPage,
      surfaceContainer: c.bgSunken,
      surfaceContainerHigh: c.bgSunken,
      surfaceContainerHighest: c.bgSunken,
      outline: c.borderControl,
      outlineVariant: c.borderSubtle,
      scrim: c.scrim,
      shadow: Colors.black,
      // No tinting: Material 3 would otherwise wash surfaces with primary.
      surfaceTint: Colors.transparent,
    );

    final text = TextTheme(
      displaySmall: DaType.stat,
      headlineSmall: DaType.title,
      titleLarge: DaType.title,
      titleMedium: DaType.heading,
      titleSmall: DaType.bodyStrong,
      bodyLarge: DaType.bodyLg,
      bodyMedium: DaType.body,
      bodySmall: DaType.caption,
      labelLarge: DaType.button,
      labelMedium: DaType.chip,
      labelSmall: DaType.label,
    ).apply(bodyColor: c.textPrimary, displayColor: c.textPrimary);

    return ThemeData(
      useMaterial3: true,
      brightness: b,
      colorScheme: scheme,
      fontFamily: DaType.family,
      textTheme: text,
      scaffoldBackgroundColor: c.bgPage,
      canvasColor: c.bgPage,
      dividerColor: c.borderSubtle,
      splashFactory: NoSplash.splashFactory, // calm, no ink ripples
      hoverColor: c.bgSunken,
      focusColor: c.textPrimary.withValues(alpha: 0.08),
      visualDensity: VisualDensity.standard,
      extensions: [c],

      dividerTheme: DividerThemeData(color: c.borderSubtle, thickness: 1, space: 1),

      drawerTheme: DrawerThemeData(backgroundColor: c.bgRaised, surfaceTintColor: Colors.transparent, shape: const RoundedRectangleBorder()),

      appBarTheme: AppBarTheme(
        backgroundColor: c.bgPage,
        foregroundColor: c.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: DaType.heading.copyWith(color: c.textPrimary),
      ),

      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.bgRaised,
        surfaceTintColor: Colors.transparent,
        modalBarrierColor: c.scrim,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(DaRadius.xl))),
        showDragHandle: true,
        dragHandleColor: c.borderControl,
      ),

      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStatePropertyAll(c.borderControl),
        radius: const Radius.circular(DaRadius.pill),
        thickness: const WidgetStatePropertyAll(6),
      ),

    );
  }
}
