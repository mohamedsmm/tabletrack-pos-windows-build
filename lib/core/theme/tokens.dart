import 'package:flutter/material.dart';

class Palette extends ThemeExtension<Palette> {
  const Palette({
    required this.isDark,
    required this.bg,
    required this.panel,
    required this.card,
    required this.raised,
    required this.sunken,
    required this.off,
    required this.t1,
    required this.t2,
    required this.t3,
    required this.t4,
    required this.t5,
    required this.inv,
    required this.invText,
    required this.invBox,
    required this.invSoft,
    required this.good,
    required this.bad,
    required this.av1,
    required this.av2,
    required this.w03,
    required this.w04,
    required this.w05,
    required this.w06,
    required this.w07,
    required this.w08,
    required this.w10,
    required this.w12,
    required this.w14,
    required this.w25,
    required this.scrim,
    required this.shadow,
  });

  final bool isDark;
  final Color bg;
  final Color panel;
  final Color card;
  final Color raised;
  final Color sunken;
  final Color off;
  final Color t1;
  final Color t2;
  final Color t3;
  final Color t4;
  final Color t5;
  final Color inv;
  final Color invText;
  final Color invBox;
  final Color invSoft;
  final Color good;
  final Color bad;
  final Color av1;
  final Color av2;
  final Color w03;
  final Color w04;
  final Color w05;
  final Color w06;
  final Color w07;
  final Color w08;
  final Color w10;
  final Color w12;
  final Color w14;
  final Color w25;
  final Color scrim;
  final Color shadow;

  // Ink and warm paper neutrals taken from hyv.me's stylesheet (--ink, --canvas, --muted).
  static const Color brand = Color(0xFF11110F);
  static const Color paper = Color(0xFFF4EFE5);
  // The site's honey (--timing): the accent that reads as iCodet's own.
  static const Color amber = Color(0xFFC69218);

  // The colours a restaurant can pick for its till; the first is iCodet's own.
  static const brandChoices = <Color>[
    brand,
    Color(0xFF087E8B),
    Color(0xFF2563EB),
    Color(0xFF7C3AED),
    Color(0xFFDB2777),
    Color(0xFFDC2626),
    Color(0xFFEA580C),
    Color(0xFFCA8A04),
    Color(0xFF16A34A),
  ];

  // Set from the device's choice before the app builds; every screen reads it from here.
  static Color accent = brand;
  static Color onAccent = Colors.white;

  static void useAccent(Color color, {bool dark = false}) {
    // Ink disappears on the dark theme, so there it turns to paper.
    accent = dark && color.computeLuminance() < 0.02 ? paper : color;
    color = accent;
    // Whichever of white or ink reads better on the pick; yellow and green get ink.
    const ink = brand;
    final light = color.computeLuminance();
    final onWhite = 1.05 / (light + 0.05);
    final onInk = (light + 0.05) / (ink.computeLuminance() + 0.05);
    onAccent = onInk > onWhite ? ink : Colors.white;
  }

  static const Palette light = Palette(
    isDark: false,
    bg: Color(0xFFF4EFE5),
    panel: Color(0xFFFFFAF0),
    card: Color(0xFFFAF6EE),
    raised: Color(0xFFFFFFFF),
    sunken: Color(0xFFF1ECE2),
    off: Color(0xFFE9E2D5),
    t1: Color(0xFF11110F),
    t2: Color(0xFF33322E),
    t3: Color(0xFF55534E),
    t4: Color(0xFF86837C),
    t5: Color(0xFFB4B0A8),
    inv: Color(0xFF11110F),
    invText: Color(0xFFFFFFFF),
    invBox: Color(0x24FFFFFF),
    invSoft: Color(0xFFD7CBB8),
    good: Color(0xFF0F6B46),
    bad: Color(0xFFB73D32),
    av1: Color(0xFFEFEAE2),
    av2: Color(0xFFD7CBB8),
    w03: Color(0x0611110F),
    w04: Color(0x0911110F),
    w05: Color(0x0B11110F),
    w06: Color(0x1211110F),
    w07: Color(0x1411110F),
    w08: Color(0x1711110F),
    w10: Color(0x1A11110F),
    w12: Color(0x2411110F),
    w14: Color(0x2911110F),
    w25: Color(0x4711110F),
    scrim: Color(0x6611110F),
    shadow: Color(0x2E11110F),
  );

  static const Palette dark = Palette(
    isDark: true,
    bg: Color(0xFF0E0E0D),
    panel: Color(0xFF161614),
    card: Color(0xFF1D1C1A),
    raised: Color(0xFF1A1917),
    sunken: Color(0xFF121210),
    off: Color(0xFF292825),
    t1: Color(0xFFF4EFE5),
    t2: Color(0xFFE9E2D5),
    t3: Color(0xFFD7CBB8),
    t4: Color(0xFFA7A39B),
    t5: Color(0xFF77736B),
    inv: Color(0xFFF4EFE5),
    invText: Color(0xFF11110F),
    invBox: Color(0xFF11110F),
    invSoft: Color(0xFF52525B),
    good: Color(0xFF4ADE80),
    bad: Color(0xFFFCA5A5),
    av1: Color(0xFF3B3B42),
    av2: Color(0xFF26262B),
    w03: Color(0x08FFFFFF),
    w04: Color(0x0AFFFFFF),
    w05: Color(0x0DFFFFFF),
    w06: Color(0x0FFFFFFF),
    w07: Color(0x12FFFFFF),
    w08: Color(0x14FFFFFF),
    w10: Color(0x1AFFFFFF),
    w12: Color(0x1FFFFFFF),
    w14: Color(0x24FFFFFF),
    w25: Color(0x40FFFFFF),
    scrim: Color(0x9E000000),
    shadow: Color(0x80000000),
  );

  static Palette of(BuildContext context) =>
      Theme.of(context).extension<Palette>() ?? Palette.light;

  @override
  Palette copyWith({bool? isDark}) => this;

  @override
  Palette lerp(ThemeExtension<Palette>? other, double t) => this;
}

/// Radii and spacing used across the design (panels 28, cards 20-24, controls 16-20).
class Motion {
  // hyv.me's button spring: a short overshoot on release.
  static const Curve spring = Cubic(0.3, 1.4, 0.5, 1);
  static const Curve settle = Cubic(0.2, 0.85, 0.25, 1);

  // The device's "calm motion" choice: no press bounce and near-instant page changes.
  static bool calm = false;

  static Duration of(int milliseconds) => Duration(milliseconds: calm ? 0 : milliseconds);
}

class R {
  static const double panel = 28;
  static const double card = 24;
  static const double tile = 20;
  static const double field = 14;
  static const double chip = 12;
  static const double pill = 999;
}

class G {
  static const double xs = 4;
  static const double s = 8;
  static const double m = 12;
  static const double l = 16;
  static const double xl = 22;
  static const double xxl = 28;
  static const double xxxl = 36;
}

/// Typography from the site: Satoshi for Latin, Noto Sans Arabic for Arabic,
/// tabular numerals for money and clocks.
class T {
  static const String family = 'Satoshi';

  /// Everything Arabic falls through to this one: Satoshi has no Arabic glyphs,
  /// so a mixed string still reads as one product instead of two.
  static const String arabicFamily = 'Noto Sans Arabic';

  /// The fallback chain, in the order text resolves.
  static const List<String> fallback = [arabicFamily];

  static const TextStyle clock = TextStyle(
    fontFamily: family,
    fontSize: 76,
    fontWeight: FontWeight.w300,
    letterSpacing: -3,
    height: 1,
  );
  static const TextStyle h1 = TextStyle(
    fontFamily: family,
    fontSize: 26,
    fontWeight: FontWeight.w700,
    height: 1.25,
  );
  static const TextStyle h2 = TextStyle(
    fontFamily: family,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    height: 1.25,
  );
  static const TextStyle h3 = TextStyle(
    fontFamily: family,
    fontSize: 18,
    fontWeight: FontWeight.w500,
    height: 1.3,
  );
  static const TextStyle body = TextStyle(
    fontFamily: family,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.45,
  );
  static const TextStyle small = TextStyle(
    fontFamily: family,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 1.4,
  );
  static const TextStyle tiny = TextStyle(
    fontFamily: family,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.35,
  );
  static const TextStyle label = TextStyle(
    fontFamily: family,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 1.3,
  );
  static const TextStyle money = TextStyle(
    fontFamily: family,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    fontFeatures: [FontFeature.tabularFigures()],
  );
  static const TextStyle moneyBig = TextStyle(
    fontFamily: family,
    fontSize: 34,
    fontWeight: FontWeight.w600,
    letterSpacing: -1,
    fontFeatures: [FontFeature.tabularFigures()],
  );
  static const TextStyle button = TextStyle(
    fontFamily: family,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.2,
  );
}

/// The design's `.num` class: tabular figures, left-to-right isolated run.
TextStyle numStyle(TextStyle base) => base.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );

// SUMMARY
// The till's look in one place: warm paper and ink colours for the light and dark themes, the
// accent a restaurant picks, corner radii, spacing, text styles and the spring used for motion.
