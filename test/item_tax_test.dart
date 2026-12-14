import 'package:flutter_test/flutter_test.dart';
import 'package:tabletrack_pos/core/money.dart';
import 'package:tabletrack_pos/features/taxes/domain/models.dart';
import 'package:tabletrack_pos/features/taxes/domain/order_pricing.dart';

void main() {
  final lines = <PricedLine>[
    (amount: Money.parse('200'), quantity: 2, taxPercent: 14),
    (amount: Money.parse('50'), quantity: 1, taxPercent: 0),
  ];

  test('item tax mode taxes each line by its own rate, before the order discount', () {
    const settings = TaxSettings(mode: 'item', inclusive: false, chargesInBase: false, taxes: [], charges: []);
    final price = priceOrder(settings, subtotal: Money.parse('250'), discount: Money.parse('25'), orderType: 'dine_in', lines: lines);
    expect(price.tax, Money.parse('28'));
    expect(price.total, Money.parse('253'));
  });

  test('taxable charges are taxed at the lines overall rate', () {
    const settings = TaxSettings(
      mode: 'item',
      inclusive: false,
      chargesInBase: false,
      taxes: [],
      charges: [ServiceCharge(name: 'خدمة', type: 'percent', value: 10, orderTypes: ['dine_in'])],
    );
    final price = priceOrder(settings, subtotal: Money.parse('250'), discount: Money.parse('25'), orderType: 'dine_in', lines: lines);
    expect(price.tax, Money.parse('30.52'));
    expect(price.total, Money.parse('278.02'));
  });

  test('inclusive item tax is taken out of the price, not added', () {
    const settings = TaxSettings(mode: 'item', inclusive: true, chargesInBase: false, taxes: [], charges: []);
    final price = priceOrder(
      settings,
      subtotal: Money.parse('114'),
      discount: Money.zero,
      orderType: 'pickup',
      lines: [(amount: Money.parse('114'), quantity: 1, taxPercent: 14)],
    );
    expect(price.tax, Money.parse('14'));
    expect(price.total, Money.parse('114'));
  });
}

// SUMMARY
// Checks the till's item tax mode pricing against figures worked out by the dashboard's own rule:
// per-line tax before the order discount, charge tax at the overall rate, and inclusive prices.
