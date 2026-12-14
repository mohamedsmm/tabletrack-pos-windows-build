import '../../../core/json.dart';
import '../../../core/money.dart';
import '../../catalog/domain/models.dart';

class CartLine {
  const CartLine({
    required this.lineId,
    required this.itemId,
    required this.name,
    required this.unitPrice,
    this.quantity = 1,
    this.variationId,
    this.variationName,
    this.modifiers = const [],
    this.note,
    this.taxPercent = 0,
  });

  final String lineId;
  final int itemId;
  final String name;
  final Money unitPrice;
  final int quantity;
  final int? variationId;
  final String? variationName;
  final List<ModifierOption> modifiers;
  final String? note;
  final int taxPercent;

  Money get modifiersTotal => modifiers.fold(Money.zero, (sum, m) => sum + m.price);
  Money get lineTotal => (unitPrice + modifiersTotal) * quantity;

  String get subtitle {
    final parts = <String>[
      if (variationName != null) variationName!,
      if (modifiers.isNotEmpty) modifiers.map((m) => m.name).join('، '),
      if (note != null && note!.isNotEmpty) note!,
    ];
    return parts.join(' · ');
  }

  // Same item, size, add-ons and note: one line with a bigger quantity, as the dashboard POS does.
  bool sameOrderAs(CartLine other) =>
      itemId == other.itemId &&
      variationId == other.variationId &&
      unitPrice == other.unitPrice &&
      (note ?? '') == (other.note ?? '') &&
      ({for (final m in modifiers) m.id}..removeAll({for (final m in other.modifiers) m.id})).isEmpty &&
      modifiers.length == other.modifiers.length;

  CartLine copyWith({int? quantity, String? note}) => CartLine(
        lineId: lineId,
        itemId: itemId,
        name: name,
        unitPrice: unitPrice,
        quantity: quantity ?? this.quantity,
        variationId: variationId,
        variationName: variationName,
        modifiers: modifiers,
        note: note ?? this.note,
        taxPercent: taxPercent,
      );

  /// The shape `POST /pos/orders` expects for one item.
  Map<String, dynamic> toOrderItem() => {
        'id': itemId,
        // No price: the server owns pricing and totals for a POS order.
        'quantity': quantity,
        if (variationId != null) 'variation_id': variationId,
        if (note != null && note!.isNotEmpty) 'note': note,
        if (taxPercent > 0) 'tax_percentage': taxPercent,
        // The server takes modifier ids and prices them itself.
        if (modifiers.isNotEmpty) 'modifiers': [for (final m in modifiers) m.id],
      };

  static CartLine fromSelection(ItemSelection selection, {required String lineId}) => CartLine(
        lineId: lineId,
        itemId: selection.item.id,
        name: selection.item.name,
        unitPrice: selection.variation?.price ?? selection.item.priceFor(null),
        quantity: selection.quantity,
        variationId: selection.variation?.id,
        variationName: selection.variation?.name,
        modifiers: selection.modifiers,
        note: selection.note,
        taxPercent: selection.item.taxPercent,
      );

  Map<String, dynamic> toJson() => {
        'lineId': lineId,
        'itemId': itemId,
        'name': name,
        'unitPrice': unitPrice.minor,
        'quantity': quantity,
        'variationId': variationId,
        'variationName': variationName,
        'modifiers': [
          for (final m in modifiers) {'id': m.id, 'name': m.name, 'price': m.price.minor}
        ],
        'note': note,
        'taxPercent': taxPercent,
      };

  static CartLine fromJson(Map<String, dynamic> json) => CartLine(
        lineId: asString(json['lineId']) ?? '',
        itemId: asInt(json['itemId']) ?? 0,
        name: asString(json['name']) ?? '',
        unitPrice: Money(asInt(json['unitPrice']) ?? 0),
        quantity: asInt(json['quantity']) ?? 1,
        variationId: asInt(json['variationId']),
        variationName: asString(json['variationName']),
        modifiers: asMapList(json['modifiers'])
            .map((m) => ModifierOption(
                  id: asInt(m['id']) ?? 0,
                  name: asString(m['name']) ?? '',
                  price: Money(asInt(m['price']) ?? 0),
                ))
            .toList(),
        note: asString(json['note']),
        taxPercent: asInt(json['taxPercent']) ?? 0,
      );
}

/// The preview totals. The server's total always wins once the order is saved.
class CartTotals {
  const CartTotals({
    required this.subtotal,
    required this.discount,
    required this.service,
    required this.tax,
    required this.total,
    this.deliveryFee = Money.zero,
    this.taxIncluded = false,
  });

  final Money subtotal;
  final Money discount;
  final Money service;
  final Money tax;
  final Money total;
  final Money deliveryFee;
  final bool taxIncluded;

  static const zero = CartTotals(
    subtotal: Money.zero,
    discount: Money.zero,
    service: Money.zero,
    tax: Money.zero,
    total: Money.zero,
  );
}
