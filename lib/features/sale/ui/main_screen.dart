import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/money.dart';
import '../../catalog/domain/models.dart';
import '../controllers/sale_controller.dart';
import 'item_dialog.dart';
import 'main_view.dart';
import 'pay_dialog.dart';

class MainScreen extends ConsumerWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(saleProvider);
    final controller = ref.read(saleProvider.notifier);
    final session = ref.watch(sessionProvider);
    final online = ref.watch(connectivityProvider);

    return MainView(
      state: state,
      online: online,
      cashierName: session.userName ?? 'أحمد',
      onSearch: controller.setSearch,
      onCategory: controller.selectCategory,
      onAddItem: (item) => _openItem(context, ref, item),
      onIncrement: controller.increment,
      onDecrement: controller.decrement,
      onRemove: controller.removeLine,
      onOrderType: controller.setOrderType,
      onPax: controller.setPax,
      onDiscount: () => _openDiscount(context, ref),
      onSendToKitchen: () => _submit(context, ref, 'kot'),
      onHold: () => _submit(context, ref, ''),
      onPay: () => _openPay(context, ref),
      onPickTable: () => _openTablePicker(context, ref),
      onRefresh: controller.load,
    );
  }

  Future<void> _openItem(BuildContext context, WidgetRef ref, MenuItem item) async {
    if (!item.hasVariations && !item.hasModifiers) {
      ref.read(saleProvider.notifier).addSelection(ItemSelection(item: item));
      return;
    }
    final selection = await showDialog<ItemSelection>(
      context: context,
      builder: (_) => ItemDialog(item: item),
    );
    if (selection != null) {
      ref.read(saleProvider.notifier).addSelection(selection);
    }
  }

  Future<void> _openDiscount(BuildContext context, WidgetRef ref) async {
    final controller = ref.read(saleProvider.notifier);
    final state = ref.read(saleProvider);
    final value = await showDialog<Money>(
      context: context,
      builder: (_) => DiscountDialog(subtotal: state.totals.subtotal, initial: state.discount),
    );
    if (value != null) controller.setDiscount(value);
  }

  Future<void> _submit(BuildContext context, WidgetRef ref, String action) async {
    final controller = ref.read(saleProvider.notifier);
    final order = await controller.submit(action: action);
    if (!context.mounted) return;
    if (order != null) {
      ref.read(noticeProvider.notifier).show(
            'تم حفظ الطلب ${order.displayNumber}',
            isSuccess: true,
          );
      controller.clearCart();
    } else {
      final error = ref.read(saleProvider).error;
      if (error != null) {
        ref.read(noticeProvider.notifier).show(error, isError: true);
      }
    }
  }

  Future<void> _openPay(BuildContext context, WidgetRef ref) async {
    final state = ref.read(saleProvider);
    final controller = ref.read(saleProvider.notifier);
    if (state.cart.isEmpty) {
      ref.read(noticeProvider.notifier).show('السلة فاضية.', isError: true);
      return;
    }
    // An order must exist on the server before it can take a payment.
    var order = state.lastOrder;
    if (order == null || order.id == 0) {
      order = await controller.submit(action: 'bill');
      if (order == null || order.id == 0) {
        if (!context.mounted) return;
        ref.read(noticeProvider.notifier).show(
              ref.read(saleProvider).info ?? 'تعذّر حفظ الطلب قبل الدفع.',
              isError: true,
            );
        return;
      }
    }
    if (!context.mounted) return;
    final result = await showDialog<({Money amount, String method})>(
      context: context,
      builder: (_) => PayDialog(total: order!.total, paid: order.amountPaid),
    );
    if (result == null) return;
    final ok = await controller.pay(
      orderId: order.id,
      amount: result.amount,
      method: result.method,
    );
    if (!context.mounted) return;
    if (ok) {
      ref.read(noticeProvider.notifier).show('تم تسجيل الدفع.', isSuccess: true);
      controller.finishOrder();
    }
  }

  Future<void> _openTablePicker(BuildContext context, WidgetRef ref) async {
    final tables = ref.read(saleProvider).tables;
    final picked = await showDialog<dynamic>(
      context: context,
      builder: (_) => TablePicker(tables: tables),
    );
    if (picked != null) {
      ref.read(saleProvider.notifier).setTable(picked as dynamic);
    }
  }
}
