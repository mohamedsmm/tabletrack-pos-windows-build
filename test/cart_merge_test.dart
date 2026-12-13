import 'package:flutter_test/flutter_test.dart';
import 'package:tabletrack_pos/core/money.dart';
import 'package:tabletrack_pos/features/sale/domain/cart.dart';

void main() {
  CartLine line(String id, {int? variation, String? note}) =>
      CartLine(lineId: id, itemId: 7, name: 'شاورما', unitPrice: Money.parse('60'), variationId: variation, note: note);

  test('the same item added again is the same order line', () {
    expect(line('a').sameOrderAs(line('b')), isTrue);
  });

  test('another size or note stays its own line', () {
    expect(line('a').sameOrderAs(line('b', variation: 2)), isFalse);
    expect(line('a').sameOrderAs(line('b', note: 'بدون ثوم')), isFalse);
  });
}

// SUMMARY
// Checks which cart lines the till merges into one quantity and which stay separate lines.
