import 'package:flutter_test/flutter_test.dart';
import 'package:tabletrack_pos/core/money.dart';
import 'package:tabletrack_pos/features/sale/domain/cart.dart';
import 'package:tabletrack_pos/features/sale/domain/order_payload.dart';
import 'package:tabletrack_pos/features/sale/domain/sale_state.dart';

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

  test('a percentage discount goes out as a percentage, with the order note', () {
    final state = SaleState(cart: [line('a').copyWith(quantity: 2)], discountPercent: 10, orderNote: 'بدون بصل');
    final body = buildOrderPayload(state, uuid: 'u', action: '');
    expect(state.totals.discount, Money.parse('12'));
    expect(body['discount_type'], 'percentage');
    expect(body['discount_value'], 10);
    expect(body['order_note'], 'بدون بصل');
  });
}

// SUMMARY
// Checks which cart lines the till merges into one quantity and which stay separate lines, and
// that a percentage discount and the order note reach the order the till sends.
