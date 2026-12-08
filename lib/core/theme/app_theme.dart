import 'package:flutter/material.dart';

import 'tokens.dart';

class AppTheme {
  const AppTheme._();

  static ThemeData build(Palette palette) {
    final base = ThemeData(
      useMaterial3: true,
      brightness: palette.isDark ? Brightness.dark : Brightness.light,
      fontFamily: T.family,
      scaffoldBackgroundColor: palette.bg,
      colorScheme: ColorScheme.fromSeed(
        seedColor: Palette.accent,
        brightness: palette.isDark ? Brightness.dark : Brightness.light,
      ).copyWith(
        primary: Palette.accent,
        surface: palette.panel,
        error: palette.bad,
      ),
    );

    return base.copyWith(
      extensions: [palette],
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      hoverColor: palette.w04,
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
