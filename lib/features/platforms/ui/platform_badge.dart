import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';

class PlatformBadge extends StatelessWidget {
  const PlatformBadge({super.key, required this.provider, this.size = 52});

  final String provider;
  final double size;

  // A platform's official logo file goes in assets/platforms/ and replaces its letter badge.
  static const _letters = {
    'talabat': ('ط', Color(0xFFFF5A00)),
    'mrsool': ('م', Color(0xFF00A859)),
    'jahez': ('ج', Color(0xFFE31E24)),
  };

  @override
  Widget build(BuildContext context) {
    final letter = _letters[provider];
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.28),
      child: SizedBox(
        width: size,
        height: size,
        child: letter == null
            ? Image.asset('assets/platforms/$provider.png', fit: BoxFit.cover)
            : ColoredBox(
                color: letter.$2,
                child: Center(
                  child: Text(
                    letter.$1,
                    style: T.h2.copyWith(color: Colors.white, fontWeight: FontWeight.w700, fontSize: size * 0.42),
                  ),
                ),
              ),
      ),
    );
  }
}

// SUMMARY
// A delivery platform's logo as a rounded square: the logo file for platforms that have one, otherwise the platform's
// first letter on its brand colour.
