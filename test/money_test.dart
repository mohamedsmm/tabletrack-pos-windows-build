import 'package:flutter_test/flutter_test.dart';
import 'package:tabletrack_pos/core/money.dart';

void main() {
  group('Money parsing', () {
    test('parses plain and grouped amounts without a double', () {
      expect(Money.parse('1234.56'), const Money(123456));
      expect(Money.parse('1,234.50'), const Money(123450));
      expect(Money.parse('12'), const Money(1200));
      expect(Money.parse('-12.5'), const Money(-1250));
      expect(Money.parse('0.07'), const Money(7));
    });

    test('truncates beyond two decimals instead of rounding a float', () {
      expect(Money.parse('10.999'), const Money(1099));
    });

    test('fromJson treats an int as whole pounds and a double as pounds', () {
      expect(Money.fromJson(15), const Money(1500));
      expect(Money.fromJson(15.5), const Money(1550));
      expect(Money.fromJson(null), Money.zero);
    });

    test('toApi always writes two decimals', () {
      expect(const Money(123456).toApi(), '1234.56');
      expect(const Money(5).toApi(), '0.05');
      expect(const Money(-1250).toApi(), '-12.50');
    });
  });

  group('Money arithmetic', () {
    test('percent rounds half up in integer piastres', () {
      // 14% of 446.88 is 62.5632 -> 62.56
      expect(const Money(44688).percent(1400), const Money(6256));
      // 12% of 350.00 is exactly 42.00
      expect(const Money(35000).percent(1200), const Money(4200));
    });

    test('split never loses or invents a piastre', () {
      final parts = Money.split(const Money(1000), 3);
      expect(parts.map((m) => m.minor).reduce((a, b) => a + b), 1000);
      expect(parts.first.minor - parts.last.minor, lessThanOrEqualTo(1));
    });

    test('adding a percent to a total keeps integers', () {
      const subtotal = Money(35000);
      final service = subtotal.percent(1200);
      final tax = subtotal.percent(1400);
      expect(subtotal + service + tax, const Money(44100));
    });
  });

  group('Money formatting', () {
    test('groups thousands and keeps two decimals', () {
      expect(const Money(4826000).format(), '48,260.00');
      expect(const Money(44688).format(), '446.88');
      expect(const Money(-1250).format(), '-12.50');
      expect(const Money(44688).format(grouping: false), '446.88');
    });
  });
}
