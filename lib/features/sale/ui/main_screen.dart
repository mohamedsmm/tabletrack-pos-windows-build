import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/money.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/feedback/app_sound.dart';
import '../../../core/ui/widgets.dart';
import '../../catalog/domain/models.dart';
import '../../orders/data/orders_repository.dart';
import '../../orders/domain/models.dart';
import '../../receipt/controllers/print_controller.dart';
import '../controllers/sale_controller.dart';
import 'item_dialog.dart';
import 'main_view.dart';
import 'pay_dialog.dart';
import 'pay_screen.dart';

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
      cashierName: session.userName ?? '',
      onSearch: controller.setSearch,
      onCategory: controller.selectCategory,
      onAddItem: (item) => _openItem(context, ref, item),
      onIncrement: (line) {
        AppSound.play(AppCue.tap);
        controller.increment(line);
      },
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
      AppSound.play(AppCue.tap);
      ref.read(saleProvider.notifier).addSelection(ItemSelection(item: item));
      return;
    }
    final selection = await showDialog<ItemSelection>(
      context: context,
      builder: (_) => ItemDialog(item: item),
    );
    if (selection != null) {
      AppSound.play(AppCue.tap);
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

  Future<void> _printKitchen(WidgetRef ref, PosOrder order, List<OrderLine> lines) async {
    final failure = await ref.read(printControllerProvider).kitchenTickets(order, lines);
    if (failure != null) ref.read(noticeProvider.notifier).show(failure, isError: true);
  }

  Future<void> _submit(BuildContext context, WidgetRef ref, String action) async {
    final controller = ref.read(saleProvider.notifier);
    final lines = controller.cartLines();
    final order = await controller.submit(action: action);
    if (!context.mounted) return;
    if (order != null) {
      AppSound.play(AppCue.success);
      ref.read(noticeProvider.notifier).show(
            'تم حفظ الطلب ${order.displayNumber}',
            isSuccess: true,
          );
      if (action == 'kot') unawaited(_printKitchen(ref, order, lines));
      controller.clearCart();
    } else {
      final error = ref.read(saleProvider).error;
      if (error != null) {
        AppSound.play(AppCue.warn);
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
    // An order must be saved, on the server or on this device, before it can
    // take a payment.
    var order = state.lastOrder;
    if (order == null || (order.id == 0 && !order.isOffline)) {
      final lines = controller.cartLines();
      order = await controller.submit(action: 'bill');
      if (order != null) unawaited(_printKitchen(ref, order, lines));
      if (order == null || (order.id == 0 && !order.isOffline)) {
        if (!context.mounted) return;
        // The server's own reason beats a generic line: the cashier needs to
        // know what is blocking the order, not that something did.
        final sale = ref.read(saleProvider);
        ref.read(noticeProvider.notifier).show(
              sale.error ?? sale.info ?? 'تعذّر حفظ الطلب قبل الدفع.',
              isError: true,
            );
        return;
      }
    }
    if (!context.mounted) return;
    final result = await Navigator.of(context).push<({Money amount, String method})>(
      MaterialPageRoute(
        builder: (_) => PayScreen(
          total: order!.total,
          due: Money(order!.total.minor - order.amountPaid.minor),
          paid: order.amountPaid,
          orderNumber: order.orderNumber,
          typeLabel: order.orderTypeLabel,
        ),
        fullscreenDialog: true,
      ),
    );
    if (result == null || !context.mounted) return;
    if (order.isOffline) {
      await _finishOfflinePayment(context, ref, order, result.amount, result.method);
      return;
    }
    final ok = await controller.pay(
      orderId: order.id,
      amount: result.amount,
      method: result.method,
    );
    AppSound.play(ok ? AppCue.success : AppCue.warn);
    if (!context.mounted) return;
    if (ok) {
      final printer = await _printReceipt(ref, order!.id);
      final paymentId = await OrdersRepository(
        ref.read(servicesProvider).api,
      ).paymentId(order!.id);
      final receipt = controller.lastReceipt;
      if (context.mounted) {
        await showDialog<void>(
          context: context,
          builder: (_) => _PaymentDone(
            orderNumber: order!.orderNumber,
            paymentId: paymentId,
            paid: receipt?.paid,
            change: receipt?.change,
            tableFreed: receipt?.tableFreed ?? false,
            printer: printer,
          ),
        );
      }
      controller.finishOrder();
    }
  }

  /// No server yet: the payment waits on the device with its order, and the
  /// receipt is printed from the cart that was just sold.
  Future<void> _finishOfflinePayment(
    BuildContext context,
    WidgetRef ref,
    PosOrder order,
    Money amount,
    String method,
  ) async {
    final controller = ref.read(saleProvider.notifier);
    final paid = await controller.payOffline(order: order, amount: amount, method: method);
    if (paid == null) return;
    final printer = await ref.read(printControllerProvider).customerReceipt(paid);
    final receipt = controller.lastReceipt;
    if (context.mounted) {
      await showDialog<void>(
        context: context,
        builder: (_) => _PaymentDone(
          orderNumber: paid.orderNumber,
          paymentId: null,
          paid: receipt?.paid,
          change: receipt?.change,
          tableFreed: false,
          printer: printer,
        ),
      );
    }
    controller.finishOrder();
  }

  /// The receipt is printed from the order as the server now holds it, so the
  /// paid amount and the balance on paper match what was just taken.
  Future<String?> _printReceipt(WidgetRef ref, int orderId) async {
    final services = ref.read(servicesProvider);
    PosOrder paid;
    try {
      paid = await OrdersRepository(services.api).get(orderId);
    } catch (error) {
      return 'تم الدفع، لكن تعذّر قراءة الطلب لطباعة الفاتورة.';
    }
    return ref.read(printControllerProvider).customerReceipt(paid);
  }

  Future<void> _openTablePicker(BuildContext context, WidgetRef ref) async {
    if (ref.read(saleProvider).tables.isEmpty) {
      await ref.read(saleProvider.notifier).refreshTables();
    }
    if (!context.mounted) return;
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


/// What the cashier reads back to the customer: what was taken, what goes back,
/// the order number and whether the table is free again, all from the server's
/// own payment reply. The printer's state is a line under the numbers, never a
/// replacement for them.
class _PaymentDone extends StatelessWidget {
  const _PaymentDone({
    required this.orderNumber,
    required this.paymentId,
    required this.paid,
    required this.change,
    required this.tableFreed,
    this.printer,
  });

  final String orderNumber;
  final int? paymentId;
  final Money? paid;
  final Money? change;
  final bool tableFreed;
  final String? printer;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    Widget row(String label, Widget value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Text(label, style: T.small.copyWith(color: p.t4)),
          const Spacer(),
          value,
        ],
      ),
    );
    Widget money(Money? value) => value == null
        ? Text('بانتظار السيرفر', style: T.small.copyWith(color: p.t4))
        : MoneyText(value, style: T.money, symbol: true);
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: SizedBox(
        width: 400,
        child: Panel(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('تم التحصيل', style: T.h2.copyWith(color: p.t1)),
              const SizedBox(height: 10),
              row(
                'رقم الأوردر',
                Text(orderNumber, style: T.money.copyWith(color: p.t1)),
              ),
              if (paymentId != null)
                row(
                  'رقم العملية',
                  Text('$paymentId', style: T.money.copyWith(color: p.t1)),
                ),
              row('المدفوع', money(paid)),
              row('الباقي', money(change)),
              if (tableFreed)
                row('الطاولة', Text('اتحررت', style: T.small.copyWith(color: p.good))),
              if (printer != null) ...[
                const SizedBox(height: 10),
                Text(printer!, style: T.tiny.copyWith(color: p.bad)),
              ],
              const SizedBox(height: 16),
              PrimaryButton(
                label: 'تم',
                height: 52,
                expand: true,
                onTap: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
