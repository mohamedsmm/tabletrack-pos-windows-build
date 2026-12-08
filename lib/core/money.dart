/// Money in minor units (piastres). Never a double: every amount in the app is
/// an integer number of piastres, and only the presentation layer divides by 100.
class Money implements Comparable<Money> {
  const Money(this.minor);

  final int minor;

  static const Money zero = Money(0);

  static Money fromJson(Object? value) {
    if (value == null) return zero;
    if (value is int) return Money(value * 100);
    if (value is double) return Money((value * 100).round());
    return parse(value.toString());
  }

  /// Parses "1234.56", "1234", "-12.5", "1,234.50" without touching a double.
  static Money parse(String raw) {
    var text = raw.trim().replaceAll(',', '').replaceAll('\u066B', '.');
    if (text.isEmpty) return zero;
    var negative = false;
    if (text.startsWith('-')) {
      negative = true;
      text = text.substring(1);
    } else if (text.startsWith('+')) {
      text = text.substring(1);
    }
    final parts = text.split('.');
    final whole = int.tryParse(parts.first.isEmpty ? '0' : parts.first) ?? 0;
    var fraction = parts.length > 1 ? parts[1] : '';
    if (fraction.length > 2) fraction = fraction.substring(0, 2);
    fraction = fraction.padRight(2, '0');
    final value = whole * 100 + (int.tryParse(fraction) ?? 0);
    return Money(negative ? -value : value);
  }

  static Money? tryParse(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    return parse(raw);
  }

  /// The string the API expects: "1234.56".
  String toApi() {
    final abs = minor.abs();
    final whole = abs ~/ 100;
    final fraction = (abs % 100).toString().padLeft(2, '0');
    return '${minor < 0 ? '-' : ''}$whole.$fraction';
  }

  double get asDouble => minor / 100;

  Money operator +(Money other) => Money(minor + other.minor);
  Money operator -(Money other) => Money(minor - other.minor);
  Money operator *(int quantity) => Money(minor * quantity);
  Money operator -() => Money(-minor);
  bool operator >(Money other) => minor > other.minor;
  bool operator <(Money other) => minor < other.minor;
  bool operator >=(Money other) => minor >= other.minor;
  bool operator <=(Money other) => minor <= other.minor;

  bool get isZero => minor == 0;
  bool get isNegative => minor < 0;
  Money get abs => Money(minor.abs());

  /// Integer percentage of this amount, rounded half up. Used for tax and the
  /// discount limit so no float ever decides a price.
  Money percent(int basisPoints) =>
      Money((minor * basisPoints + 5000) ~/ 10000);

  /// Split [total] across [parts] without losing a piastre.
  static List<Money> split(Money total, int parts) {
    if (parts <= 0) return const [];
    final base = total.minor ~/ parts;
    var remainder = total.minor - base * parts;
    return List.generate(parts, (i) {
      final extra = remainder > 0 ? 1 : 0;
      if (remainder > 0) remainder--;
      return Money(base + extra);
    });
  }

  String format({bool grouping = true, bool withSymbol = false}) {
    final abs = minor.abs();
    var whole = (abs ~/ 100).toString();
    if (grouping) {
      final buffer = StringBuffer();
      for (var i = 0; i < whole.length; i++) {
        if (i > 0 && (whole.length - i) % 3 == 0) buffer.write(',');
        buffer.write(whole[i]);
      }
      whole = buffer.toString();
    }
    final fraction = (abs % 100).toString().padLeft(2, '0');
    final text = '$whole.$fraction';
    return minor < 0 ? '-$text' : text;
  }

  @override
  int compareTo(Money other) => minor.compareTo(other.minor);

  @override
  bool operator ==(Object other) => other is Money && other.minor == minor;

  @override
  int get hashCode => minor.hashCode;

  @override
  String toString() => format();
}
