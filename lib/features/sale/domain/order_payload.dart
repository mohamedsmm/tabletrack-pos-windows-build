import 'sale_state.dart';

/// The exact body `POST /pos/orders` expects, built from the live sale state.
///
/// It lives here rather than inside the controller so the same serializer can
/// be executed outside the app, instead of a copy of it being written by hand
/// when the contract with the server needs to be confirmed.
Map<String, dynamic> buildOrderPayload(
  SaleState state, {
  required String uuid,
  required String action,
  String? approvalToken,
}) {
  final totals = state.totals;
  final type = state.orderType;
  return {
    'uuid': uuid,
    'items': [for (final line in state.cart) line.toOrderItem()],
    // The server requires the branch order type on create, and the sync route
    // runs the same check, so it goes out as the slug it validates
    // (`dine_in` / `delivery` / `pickup`) rather than the display name.
    if (type != null) ...{
      'order_type': type.slug.isEmpty ? type.name : type.slug,
      'order_type_id': type.id,
    },
    if (state.needsTable && state.table != null) 'table_id': state.table!.id,
    if (state.needsTable) 'pax': state.pax,
    if (state.needsTable && state.waiter != null) 'waiter_id': state.waiter!.id,
    if (state.orderNote.isNotEmpty) 'order_note': state.orderNote,
    if (state.customer != null)
      'customer': {
        'name': state.customer!.name,
        'phone': state.customer!.phone,
        if (state.customer!.email != null) 'email': state.customer!.email,
      },
    if (state.isDelivery) ...{
      'delivery_address': state.deliveryAddress,
      'delivery_fee': state.deliveryFee.toApi(),
      if (state.driver != null) 'delivery_executive_id': state.driver!.id,
    },
    if (state.discountPercent > 0) ...{
      'discount_type': 'percentage',
      'discount_value': state.discountPercent,
      'discount_amount': totals.discount.toApi(),
    } else if (!state.discount.isZero) ...{
      'discount_type': 'fixed',
      'discount_value': state.discount.toApi(),
      'discount_amount': state.discount.toApi(),
    },
    if (approvalToken != null) 'approval_token': approvalToken,
    'actions': action.isEmpty ? <String>[] : [action],
    'placed_via': 'pos',
    'totals_preview': {
      'subtotal': totals.subtotal.toApi(),
      'service': totals.service.toApi(),
      'tax': totals.tax.toApi(),
      'delivery_fee': totals.deliveryFee.toApi(),
      'total': totals.total.toApi(),
    },
  };
}
