import 'package:flutter/material.dart';

/// Colour tokens lifted from the design files (`--bg`, `--panel`, `--card`, ...).
/// The two themes are the design's own `.th-light` / `.th-dark` blocks, value for
/// value, so a screen built from these tokens matches the HTML.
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

  /// The design's single accent, `accent ?? '#FF6B3D'`.
  static const Color accent = Color(0xFFFF6B3D);
  static const Color accentSoft = Color(0xFFFF8A65);
  static const Color accentLight = Color(0xFFFFB199);

  static const Palette light = Palette(
    isDark: false,
    bg: Color(0xFFECEDF1),
    panel: Color(0xFFFFFFFF),
    card: Color(0xFFF7F7F9),
    raised: Color(0xFFFFFFFF),
    sunken: Color(0xFFF4F4F6),
    off: Color(0xFFE4E4E7),
    t1: Color(0xFF18181B),
    t2: Color(0xFF27272A),
    t3: Color(0xFF3F3F46),
    t4: Color(0xFF63636D),
    t5: Color(0xFF8A8A94),
    inv: Color(0xFF18181B),
    invText: Color(0xFFFFFFFF),
    invBox: Color(0x24FFFFFF),
    invSoft: Color(0xFFA1A1AA),
    good: Color(0xFF15803D),
    bad: Color(0xFFB91C1C),
    av1: Color(0xFFE4E4E7),
    av2: Color(0xFFD4D4D8),
    w03: Color(0x06181B1B),
    w04: Color(0x09181B1B),
    w05: Color(0x0B181B1B),
    w06: Color(0x12181B1B),
    w07: Color(0x12181B1B),
    w08: Color(0x17181B1B),
    w10: Color(0x1A181B1B),
    w12: Color(0x24181B1B),
    w14: Color(0x29181B1B),
    w25: Color(0x47181B1B),
    scrim: Color(0x52181B1B),
    shadow: Color(0x2E181B1B),
  );

  static const Palette dark = Palette(
    isDark: true,
    bg: Color(0xFF0A0A0B),
    panel: Color(0xFF141416),
    card: Color(0xFF1B1B1F),
    raised: Color(0xFF18181B),
    sunken: Color(0xFF111113),
    off: Color(0xFF27272A),
    t1: Color(0xFFF4F4F5),
    t2: Color(0xFFE4E4E7),
    t3: Color(0xFFD4D4D8),
    t4: Color(0xFFA1A1AA),
    t5: Color(0xFF71717A),
    inv: Color(0xFFF4F4F5),
    invText: Color(0xFF0A0A0B),
    invBox: Color(0xFF0A0A0B),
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

/// The restaurant's own accent, which every accent surface derives from at
/// runtime: the brand colour it sets in its settings, or the program's
/// [Palette.accent] when it has not set one. The neutral surfaces stay the
/// program's tokens, so only the accent follows the brand.
class BrandAccent extends ThemeExtension<BrandAccent> {
  const BrandAccent(this.accent);

  final Color accent;

  /// The program default, for a widget built outside a themed tree.
  static const BrandAccent fallback = BrandAccent(Palette.accent);

  static BrandAccent of(BuildContext context) =>
      Theme.of(context).extension<BrandAccent>() ?? fallback;

  @override
  BrandAccent copyWith({Color? accent}) => BrandAccent(accent ?? this.accent);

  @override
  BrandAccent lerp(ThemeExtension<BrandAccent>? other, double t) {
    if (other is! BrandAccent) return this;
    return BrandAccent(Color.lerp(accent, other.accent, t) ?? accent);
  }
}

/// A restaurant's stored accent as a colour: `#D24400`, `D24400` or `#F60`.
/// Anything else is no accent at all, so the caller keeps the program default
/// rather than showing a colour the restaurant never chose.
Color? accentFromHex(String? raw) {
  var text = (raw ?? '').trim().replaceAll('#', '').replaceAll('0x', '');
  if (text.length == 3) {
    text = text.split('').map((char) => '$char$char').join();
  }
  if (text.length != 6) return null;
  final value = int.tryParse(text, radix: 16);
  if (value == null) return null;
  return Color(0xFF000000 | value);
}

/// Radii and spacing used across the design (panels 28, cards 20-24, controls 16-20).
class R {
  static const double panel = 28;
  static const double card = 24;
  static const double tile = 20;
  static const double field = 18;
  static const double chip = 14;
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

/// Typography from the design: Readex Pro, tabular numerals for money and clocks.
class T {
  static const String family = 'Readex Pro';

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
    fontWeight: FontWeight.w600,
    height: 1.25,
  );
  static const TextStyle h2 = TextStyle(
    fontFamily: family,
    fontSize: 22,
    fontWeight: FontWeight.w600,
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
