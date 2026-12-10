import '../../../core/money.dart';
import 'models.dart';

typedef OrderPrice = ({Money discount, Money charges, Money tax, Money total});

// Mirrors PosProxyController::quoteOrder / submitOrder step for step, so the till prints the
// figure the server will save: charges of this order type on the discounted total, the tax base
// with taxable charges only when the restaurant asks, each tax rounded on its own.
OrderPrice priceOrder(
  TaxSettings settings, {
  required Money subtotal,
  required Money discount,
  required String orderType,
  Money deliveryFee = Money.zero,
}) {
  final applied = discount > subtotal ? subtotal : discount;
  final discounted = subtotal - applied;
  final charges = settings.charges.where((charge) => orderType.isEmpty || charge.orderTypes.contains(orderType));

  var chargeMinor = 0.0;
  var taxableMinor = 0.0;
  for (final charge in charges) {
    final amount = charge.type == 'percent' ? discounted.minor * charge.value / 100 : charge.value * 100.0;
    chargeMinor += amount;
    if (charge.isTaxable) taxableMinor += amount;
  }
  final chargesTotal = Money(chargeMinor.round());
  final taxBase = (discounted.minor + (settings.chargesInBase ? taxableMinor : 0)).round();

  var tax = 0;
  if (settings.mode != 'item') {
    final totalPercent = settings.taxes.fold<num>(0, (sum, item) => sum + item.percent);
    for (final item in settings.taxes) {
      final amount = settings.inclusive
          ? (totalPercent > 0 ? taxBase * item.percent / (100 + totalPercent) : 0)
          : taxBase * item.percent / 100;
      tax += amount.round();
    }
  }

  final total = discounted + chargesTotal + (settings.inclusive ? Money.zero : Money(tax)) + deliveryFee;
  return (discount: applied, charges: chargesTotal, tax: Money(tax), total: total.minor < 0 ? Money.zero : total);
}

// SUMMARY
// Order price calculation shared by the sale cart and the offline hub. From the subtotal, discount,
// order type and delivery fee it returns the applied discount, the service charges, the tax and the
// total, computed by the same rules and rounding the server uses when it saves the order.
