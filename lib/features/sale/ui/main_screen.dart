import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/money.dart';
import '../../../core/feedback/app_sound.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../../approvals/ui/owner_approval_dialog.dart';
import '../../auth/ui/manager_approval_dialog.dart';
import '../../catalog/domain/models.dart';
import '../../customers/ui/customer_picker_dialog.dart';
import '../../staff/data/staff_repository.dart';
import '../../staff/domain/models.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/db/kv_cache.dart';
import '../../orders/domain/models.dart';
import '../../receipt/controllers/print_controller.dart';
import '../controllers/sale_controller.dart';
import 'delivery_dialog.dart';
import 'item_dialog.dart';
import 'main_view.dart';
import 'pay_dialog.dart';
import 'payment_flow.dart';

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
      onClear: controller.emptyCart,
      onChangeOrderLine: (line, quantity) => _changeOrderLine(ref, line, quantity),
      onBill: () => _printBill(ref),
      onOrderType: (type) => _chooseOrderType(context, ref, type),
      onPax: controller.setPax,
      onDiscount: () => _openDiscount(context, ref),
      onSendToKitchen: () => _submit(context, ref, 'kot'),
      onHold: () => _submit(context, ref, ''),
      onPay: () => _openPay(context, ref),
      onPickTable: () => _openTablePicker(context, ref),
      onPickDelivery: () => _openDelivery(context, ref),
      onPickCustomer: () => _openCustomer(context, ref),
      onPickWaiter: () => _openWaiter(context, ref),
      onEditNote: () => _openNote(context, ref),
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

  Future<void> _openCustomer(BuildContext context, WidgetRef ref) async {
    final choice = await pickCustomer(context, current: ref.read(saleProvider).customer);
    if (choice != null) ref.read(saleProvider.notifier).setCustomer(choice.customer);
  }

  Future<void> _openWaiter(BuildContext context, WidgetRef ref) async {
    final services = ref.read(servicesProvider);
    final List<StaffMember> waiters;
    try {
      waiters = await StaffRepository(services.api).orderWaiters(KvCache(services.db));
    } on ApiException catch (error) {
      ref.read(noticeProvider.notifier).show(cashierMessage(error), isError: true);
      return;
    }
    if (!context.mounted) return;
    final choice = await showDialog<({StaffMember? waiter})>(
      context: context,
      builder: (_) => WaiterPicker(waiters: waiters, current: ref.read(saleProvider).waiter),
    );
    if (choice != null) ref.read(saleProvider.notifier).setWaiter(choice.waiter);
  }

  Future<void> _openNote(BuildContext context, WidgetRef ref) async {
    final note = await showDialog<String>(
      context: context,
      builder: (_) => OrderNoteDialog(initial: ref.read(saleProvider).orderNote),
    );
    if (note != null) ref.read(saleProvider.notifier).setOrderNote(note);
  }

  Future<void> _openDiscount(BuildContext context, WidgetRef ref) async {
    if (!ref.read(sessionProvider).can('Add Discount on POS')) {
      ref.read(noticeProvider.notifier).show('لا تملك صلاحية إضافة خصم.', isError: true);
      return;
    }
    final controller = ref.read(saleProvider.notifier);
    final state = ref.read(saleProvider);
    final value = await showDialog<DiscountChoice>(
      context: context,
      builder: (_) => DiscountDialog(subtotal: state.totals.subtotal, initial: state.discount, initialPercent: state.discountPercent),
    );
    if (value != null) controller.setDiscount(value.amount, percent: value.percent);
  }

  Future<void> _printKitchen(WidgetRef ref, PosOrder order, List<OrderLine> lines) async {
    final notice = ref.read(noticeProvider.notifier);
    notice.show('أُرسل الطلب ${order.displayNumber} إلى المطبخ، جارٍ طباعة التذكرة…');
    final failure = await ref.read(printControllerProvider).kitchenTickets(order, lines);
    notice.show(
      failure == null
          ? 'أُرسل الطلب ${order.displayNumber} إلى المطبخ وطُبعت التذكرة.'
          : 'أُرسل الطلب ${order.displayNumber} إلى المطبخ، لكن: $failure',
      isSuccess: failure == null,
      isError: failure != null,
    );
  }

  Future<void> _submit(BuildContext context, WidgetRef ref, String action) async {
    final controller = ref.read(saleProvider.notifier);
    final lines = controller.cartLines();
    final order = await _submitApproved(context, ref, action);
    if (!context.mounted) return;
    if (order != null) {
      AppSound.play(AppCue.success);
      if (action == 'kot') {
        unawaited(_printKitchen(ref, order, lines));
        unawaited(ref.read(printControllerProvider).pickupSlip(order));
      } else {
        ref.read(noticeProvider.notifier).show('عُلّق الطلب ${order.displayNumber}، وتجده في الطلبات.', isSuccess: true);
      }
      // An open table stays on screen with its new lines, ready for the bill or more items.
      if (ref.read(saleProvider).appendTo != null) {
        controller.emptyCart();
      } else {
        controller.clearCart();
      }
    } else {
      final error = ref.read(saleProvider).error;
      if (error != null) {
        AppSound.play(AppCue.warn);
        ref.read(noticeProvider.notifier).show(error, isError: true);
      }
    }
  }

  // A discount over the branch limit comes back needing an approval: ask the owner in the app
  // first, then fall back to a manager's PIN for a till with no owner in reach, and send the
  // order once more with the token either way.
  Future<PosOrder?> _submitApproved(BuildContext context, WidgetRef ref, String action) async {
    final controller = ref.read(saleProvider.notifier);
    final order = await controller.submit(action: action);
    if (order != null || !context.mounted) return order;

    final sale = ref.read(saleProvider);
    if (sale.approvalRequired) {
      final outcome = await showOwnerApprovalDialog(
        context,
        action: 'discount',
        amount: double.parse(sale.totals.discount.toApi()),
      );
      if (!context.mounted) return null;
      final ownerToken = outcome?.token;
      if (ownerToken != null) {
        return controller.submit(action: action, approvalToken: ownerToken);
      }
    }

    if (!controller.needsManager) return null;
    final token = await askManagerApproval(
      context,
      ref,
      action: 'discount',
      title: 'خصم على الطلب',
      amount: ref.read(saleProvider).totals.discount,
    );
    if (token == null) return null;
    return controller.submit(action: action, approvalToken: token);
  }

  Future<void> _openPay(BuildContext context, WidgetRef ref) async {
    final state = ref.read(saleProvider);
    final controller = ref.read(saleProvider.notifier);
    final open = state.appendTo;
    if (state.cart.isEmpty) {
      if (open == null) {
        ref.read(noticeProvider.notifier).show('السلة فارغة.', isError: true);
        return;
      }
      if (await collectPayment(context, ref, open)) controller.finishOrder();
      return;
    }
    // An order must be saved, on the server or on this device, before it can
    // take a payment. New lines for an open table always go onto it first.
    var order = state.lastOrder;
    if (order == null || open != null || (order.id == 0 && !order.isOffline)) {
      final lines = controller.cartLines();
      order = await _submitApproved(context, ref, 'bill');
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
    if (order.isOffline) {
      final result = await askPayment(context, order);
      if (result == null || !context.mounted) return;
      await _finishOfflinePayment(context, ref, order, result.amount, result.method);
      return;
    }
    if (await collectPayment(context, ref, order)) controller.finishOrder();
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
    if (paid == null) {
      // The payment did not reach the device's queue. Saying so is the whole
      // point: the cashier used to get a silent return and no receipt.
      if (context.mounted) {
        final sale = ref.read(saleProvider);
        ref.read(noticeProvider.notifier).show(
          sale.error ?? 'تعذّر تسجيل الدفعة على الجهاز.',
          isError: true,
        );
      }
      return;
    }
    // Started, not awaited: the receipt prints while the cashier reads the total.
    final printer = ref.read(printControllerProvider).customerReceipt(paid);
    final receipt = controller.lastReceipt;
    if (context.mounted) {
      await showDialog<void>(
        context: context,
        builder: (_) => PaymentDoneDialog(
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

  Future<void> _changeOrderLine(WidgetRef ref, OrderLine line, int quantity) async {
    await ref.read(saleProvider.notifier).changeOrderLine(line, quantity);
    final error = ref.read(saleProvider).error;
    if (error != null) ref.read(noticeProvider.notifier).show(error, isError: true);
  }

  Future<void> _printBill(WidgetRef ref) async {
    final notice = ref.read(noticeProvider.notifier);
    if (ref.read(saleProvider).cart.isNotEmpty) {
      notice.show('أرسل الأصناف الجديدة إلى المطبخ أولًا، ثم اطبع الحساب.', isError: true);
      return;
    }
    notice.show('جارٍ إغلاق الحساب وطباعته…');
    final order = await ref.read(saleProvider.notifier).closeBill();
    if (order == null) {
      notice.show(ref.read(saleProvider).error ?? 'تعذّر إغلاق الحساب.', isError: true);
      return;
    }
    final failure = await ref.read(printControllerProvider).customerReceipt(order);
    notice.show(failure ?? 'تمت طباعة الحساب.', isError: failure != null, isSuccess: failure == null);
  }

  // The dashboard asks for these as soon as the type is picked, not when the order is sent.
  Future<void> _chooseOrderType(BuildContext context, WidgetRef ref, OrderType type) async {
    final controller = ref.read(saleProvider.notifier);
    controller.setOrderType(type);
    final state = ref.read(saleProvider);
    if (type.isDineIn && state.table == null && state.appendTo == null) {
      await _openTablePicker(context, ref);
    } else if (type.isDelivery && state.driver == null) {
      await _openDelivery(context, ref);
    }
  }

  Future<void> _openDelivery(BuildContext context, WidgetRef ref) async {
    final details = await askDeliveryDetails(context, ref.read(saleProvider));
    if (details == null) return;
    ref.read(saleProvider.notifier).setDelivery(details.customer, details.address, details.driver, details.fee);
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
