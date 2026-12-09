import 'package:flutter/material.dart';

import 'tokens.dart';

class AppTheme {
  const AppTheme._();

  static ThemeData build(Palette palette, {Color accent = Palette.accent}) {
    final base = ThemeData(
      useMaterial3: true,
      brightness: palette.isDark ? Brightness.dark : Brightness.light,
      fontFamily: T.family,
      scaffoldBackgroundColor: palette.bg,
      colorScheme: ColorScheme.fromSeed(
        seedColor: Palette.accent,
        brightness: palette.isDark ? Brightness.dark : Brightness.light,
      ).copyWith(
        primary: accent,
        surface: palette.panel,
        error: palette.bad,
      ),
    );

    return base.copyWith(
      extensions: [palette, BrandAccent(accent)],
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      hoverColor: palette.w04,
      // One dialog shape for the whole app: no Material shadow frame (the
      // panels inside draw their own edge) and the design system's corners.
      bottomSheetTheme: const BottomSheetThemeData(
        elevation: 0,
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
      ),
      dialogTheme: DialogThemeData(
        elevation: 0,
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(R.panel),
        ),
      ),
      textTheme: base.textTheme.apply(
        fontFamily: T.family,
        bodyColor: palette.t1,
        displayColor: palette.t1,
      ),
      dividerColor: palette.w06,
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: palette.inv,
          borderRadius: BorderRadius.circular(10),
        ),
        textStyle: T.small.copyWith(color: palette.invText),
      ),
      scrollbarTheme: ScrollbarThemeData(
        thickness: const WidgetStatePropertyAll(6),
        radius: const Radius.circular(3),
        thumbColor: WidgetStatePropertyAll(palette.w12),
      ),
    );
  }
}
