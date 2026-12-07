// Digital Assistant · Neutral ThemeData (Material 3), light and dark.
// Usage:
//   MaterialApp(
//     theme: DaTheme.light(),
//     darkTheme: DaTheme.dark(),
//     themeMode: ThemeMode.system,
//   )
//
// Requires Flutter 3.35 or newer (CardThemeData, DialogThemeData,
// TabBarThemeData, WidgetStateProperty, Color.withValues,
// DropdownButtonFormField.initialValue).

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
    final controlH = isTouch ? DaLayout.controlHeightTouch : DaLayout.controlHeight;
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

    const pad = EdgeInsets.symmetric(horizontal: DaSpace.s4);
    final shapeMd = RoundedRectangleBorder(borderRadius: DaRadius.mdAll);

    WidgetStateProperty<Color?> overlay(Color base) =>
        WidgetStateProperty.resolveWith((s) {
          if (s.contains(WidgetState.pressed)) return base.withValues(alpha: 0.12);
          if (s.contains(WidgetState.hovered)) return base.withValues(alpha: 0.06);
          if (s.contains(WidgetState.focused)) return base.withValues(alpha: 0.08);
          return null;
        });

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

      // Primary action: black (white in dark). One per screen.
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          minimumSize: WidgetStatePropertyAll(Size(64, controlH)),
          padding: const WidgetStatePropertyAll(pad),
          shape: WidgetStatePropertyAll(shapeMd),
          textStyle: const WidgetStatePropertyAll(DaType.button),
          elevation: const WidgetStatePropertyAll(0),
          backgroundColor: WidgetStateProperty.resolveWith((s) =>
              s.contains(WidgetState.disabled) ? c.primary.withValues(alpha: 0.4) : c.primary),
          foregroundColor: WidgetStatePropertyAll(c.onPrimary),
          overlayColor: overlay(c.onPrimary),
          iconSize: const WidgetStatePropertyAll(18),
        ),
      ),

      // Secondary action: white with a grey outline.
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          minimumSize: WidgetStatePropertyAll(Size(64, controlH)),
          padding: const WidgetStatePropertyAll(pad),
          shape: WidgetStatePropertyAll(shapeMd),
          textStyle: const WidgetStatePropertyAll(DaType.button),
          backgroundColor: WidgetStatePropertyAll(c.bgRaised),
          foregroundColor: WidgetStateProperty.resolveWith((s) =>
              s.contains(WidgetState.disabled) ? c.textDisabled : c.textPrimary),
          side: WidgetStatePropertyAll(BorderSide(color: c.borderControl)),
          overlayColor: overlay(c.textPrimary),
          iconSize: const WidgetStatePropertyAll(18),
        ),
      ),

      // Quiet action (Cancel, View all): text only, muted.
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          minimumSize: WidgetStatePropertyAll(Size(48, controlH)),
          padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: DaSpace.s3)),
          shape: WidgetStatePropertyAll(shapeMd),
          textStyle: const WidgetStatePropertyAll(DaType.button),
          foregroundColor: WidgetStateProperty.resolveWith((s) =>
              s.contains(WidgetState.hovered) ? c.textPrimary : c.textMuted),
          overlayColor: overlay(c.textPrimary),
        ),
      ),

      // ElevatedButton is not part of the system; mapped to the secondary look.
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ButtonStyle(
          minimumSize: WidgetStatePropertyAll(Size(64, controlH)),
          padding: const WidgetStatePropertyAll(pad),
          shape: WidgetStatePropertyAll(shapeMd),
          textStyle: const WidgetStatePropertyAll(DaType.button),
          elevation: const WidgetStatePropertyAll(0),
          backgroundColor: WidgetStatePropertyAll(c.bgRaised),
          foregroundColor: WidgetStatePropertyAll(c.textPrimary),
          side: WidgetStatePropertyAll(BorderSide(color: c.borderControl)),
        ),
      ),

      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStatePropertyAll(c.textPrimary),
          shape: WidgetStatePropertyAll(shapeMd),
          overlayColor: overlay(c.textPrimary),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.bgRaised,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: DaSpace.s3, vertical: 11),
        hintStyle: DaType.body.copyWith(color: c.textMuted),
        helperStyle: DaType.caption.copyWith(color: c.textMuted),
        errorStyle: DaType.caption.copyWith(color: c.error, fontWeight: FontWeight.w500),
        labelStyle: DaType.fieldLabel.copyWith(color: c.textPrimary),
        floatingLabelBehavior: FloatingLabelBehavior.never, // labels sit above fields (see DaField)
        border: OutlineInputBorder(borderRadius: DaRadius.mdAll, borderSide: BorderSide(color: c.borderControl)),
        enabledBorder: OutlineInputBorder(borderRadius: DaRadius.mdAll, borderSide: BorderSide(color: c.borderControl)),
        focusedBorder: OutlineInputBorder(borderRadius: DaRadius.mdAll, borderSide: BorderSide(color: c.focus, width: 2)),
        errorBorder: OutlineInputBorder(borderRadius: DaRadius.mdAll, borderSide: BorderSide(color: c.error)),
        focusedErrorBorder: OutlineInputBorder(borderRadius: DaRadius.mdAll, borderSide: BorderSide(color: c.error, width: 2)),
        disabledBorder: OutlineInputBorder(borderRadius: DaRadius.mdAll, borderSide: BorderSide(color: c.borderSubtle)),
      ),

      cardTheme: CardThemeData(
        color: c.bgRaised,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: DaRadius.lgAll, side: BorderSide(color: c.borderSubtle)),
      ),

      dividerTheme: DividerThemeData(color: c.borderSubtle, thickness: 1, space: 1),

      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: DaRadius.smAll),
        side: WidgetStateBorderSide.resolveWith((s) => s.contains(WidgetState.selected)
            ? BorderSide(color: c.primary, width: 1.5)
            : BorderSide(color: c.borderControl, width: 1.5)),
        fillColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.primary : Colors.transparent),
        checkColor: WidgetStatePropertyAll(c.onPrimary),
        overlayColor: overlay(c.textPrimary),
        splashRadius: 16,
      ),

      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.primary : c.borderControl),
      ),

      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.onPrimary : Colors.white),
        trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.primary : c.borderControl),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),

      // Segmented control: sunken track, selected segment raised (as in the HTML .seg).
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          visualDensity: VisualDensity.compact,
          textStyle: const WidgetStatePropertyAll(TextStyle(fontFamily: DaType.family, fontSize: 13, fontWeight: FontWeight.w500)),
          shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: DaRadius.mdAll)),
          side: WidgetStatePropertyAll(BorderSide(color: c.bgSunken, width: 3)),
          backgroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.bgRaised : c.bgSunken),
          foregroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.textPrimary : c.textMuted),
          iconColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.textPrimary : c.textMuted),
          overlayColor: overlay(c.textPrimary),
        ),
      ),

      tabBarTheme: TabBarThemeData(
        labelColor: c.textPrimary,
        unselectedLabelColor: c.textMuted,
        labelStyle: DaType.button,
        unselectedLabelStyle: DaType.button.copyWith(fontWeight: FontWeight.w500),
        indicatorSize: TabBarIndicatorSize.label,
        indicator: UnderlineTabIndicator(borderSide: BorderSide(color: c.primary, width: 2)),
        dividerColor: c.borderSubtle,
        dividerHeight: 1,
        tabAlignment: TabAlignment.start,
        labelPadding: const EdgeInsets.only(right: DaSpace.s6),
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      ),

      chipTheme: ChipThemeData(
        backgroundColor: c.bgRaised,
        selectedColor: c.primary,
        disabledColor: c.bgSunken,
        labelStyle: DaType.chip.copyWith(color: c.textPrimary),
        secondaryLabelStyle: DaType.chip.copyWith(color: c.onPrimary),
        side: BorderSide(color: c.borderSubtle),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: DaSpace.s2),
        labelPadding: const EdgeInsets.symmetric(horizontal: 2),
        checkmarkColor: c.onPrimary,
        showCheckmark: false,
      ),

      listTileTheme: ListTileThemeData(
        iconColor: c.textMuted,
        textColor: c.textPrimary,
        selectedColor: c.textPrimary,
        selectedTileColor: c.bgSunken,
        shape: RoundedRectangleBorder(borderRadius: DaRadius.mdAll),
        titleTextStyle: DaType.bodyStrong.copyWith(color: c.textPrimary),
        subtitleTextStyle: DaType.caption.copyWith(color: c.textMuted),
        dense: true,
        minVerticalPadding: DaSpace.s2,
      ),

      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: c.bgRaised,
        indicatorColor: c.bgSunken,
        selectedIconTheme: IconThemeData(color: c.textPrimary, size: 20),
        unselectedIconTheme: IconThemeData(color: c.textMuted, size: 20),
        selectedLabelTextStyle: DaType.bodyStrong.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600),
        unselectedLabelTextStyle: DaType.bodyStrong.copyWith(color: c.textMuted),
      ),

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.bgRaised,
        indicatorColor: c.bgSunken,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith((s) => DaType.chip.copyWith(
            color: s.contains(WidgetState.selected) ? c.textPrimary : c.textMuted)),
        iconTheme: WidgetStateProperty.resolveWith((s) =>
            IconThemeData(color: s.contains(WidgetState.selected) ? c.textPrimary : c.textMuted)),
      ),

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

      dialogTheme: DialogThemeData(
        backgroundColor: c.bgRaised,
        surfaceTintColor: Colors.transparent,
        elevation: 8,
        shadowColor: Colors.black.withValues(alpha: 0.3),
        shape: RoundedRectangleBorder(borderRadius: DaRadius.xlAll, side: BorderSide(color: c.borderSubtle)),
        titleTextStyle: DaType.heading.copyWith(color: c.textPrimary),
        contentTextStyle: DaType.body.copyWith(color: c.textPrimary),
        barrierColor: c.scrim,
      ),

      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.bgRaised,
        surfaceTintColor: Colors.transparent,
        modalBarrierColor: c.scrim,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(DaRadius.xl))),
        showDragHandle: true,
        dragHandleColor: c.borderControl,
      ),

      // Toasts: white card with a soft shadow, not the dark Material snackbar.
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.bgRaised,
        contentTextStyle: DaType.body.copyWith(color: c.textPrimary),
        actionTextColor: c.textPrimary,
        elevation: 6,
        width: 420,
        shape: RoundedRectangleBorder(borderRadius: DaRadius.lgAll, side: BorderSide(color: c.borderSubtle)),
      ),

      popupMenuTheme: PopupMenuThemeData(
        color: c.bgRaised,
        surfaceTintColor: Colors.transparent,
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: DaRadius.mdAll, side: BorderSide(color: c.borderSubtle)),
        textStyle: DaType.body.copyWith(color: c.textPrimary),
      ),

      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(color: c.primary, borderRadius: DaRadius.smAll),
        textStyle: DaType.caption.copyWith(color: c.onPrimary),
        waitDuration: const Duration(milliseconds: 400),
      ),

      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: c.primary,
        linearTrackColor: c.bgSunken,
        circularTrackColor: c.bgSunken,
      ),

      badgeTheme: BadgeThemeData(
        backgroundColor: c.bgSunken,
        textColor: c.textPrimary,
        textStyle: DaType.label,
      ),

      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStatePropertyAll(c.borderControl),
        radius: const Radius.circular(DaRadius.pill),
        thickness: const WidgetStatePropertyAll(6),
      ),

    );
  }
}
