import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/feedback/app_sound.dart';
import '../../../core/money.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../../orders/data/orders_repository.dart';
import '../../floor/ui/table_dialogs.dart';
import '../../orders/domain/models.dart';
import '../../payments/ui/payment_methods_screen.dart';
import '../../receipt/controllers/print_controller.dart';
import '../controllers/sale_controller.dart';
import 'pay_screen.dart';

// Laid over the sale, as the design draws it, instead of a page that hid the order behind it.
Future<({Money amount, String method})?> askPayment(
  BuildContext context,
  PosOrder order, {
  Money? due,
  List<String> methods = const ['cash', 'card'],
  bool allowSplit = false,
}) =>
    Navigator.of(context).push<({Money amount, String method})>(
      PageRouteBuilder(
        opaque: false,
        transitionDuration: const Duration(milliseconds: 160),
        reverseTransitionDuration: const Duration(milliseconds: 120),
        pageBuilder: (_, _, _) => PayScreen(
          total: order.total,
          due: due ?? Money(order.total.minor - order.amountPaid.minor),
          paid: order.amountPaid,
          orderNumber: order.orderNumber,
          typeLabel: order.orderTypeLabel,
          methods: methods,
          allowSplit: allowSplit,
        ),
        transitionsBuilder: (_, animation, _, child) => FadeTransition(opacity: animation, child: child),
      ),
    );

/// The methods this branch takes, from the server's list or the device's copy of it.
Future<List<String>> paymentMethodKeys(WidgetRef ref) async {
  try {
    final list = await ref.read(paymentMethodsProvider.future);
    final keys = [for (final method in list) '${method['key'] ?? ''}'];
    return keys.where((key) => key.isNotEmpty).isEmpty ? const ['cash', 'card'] : keys;
  } catch (_) {
    return const ['cash', 'card'];
  }
}

// Each share goes through the normal payment route, so the drawer and the money status move as usual.
Future<bool> splitPayment(BuildContext context, WidgetRef ref, PosOrder order) async {
  final parts = await showDialog<int>(context: context, builder: (_) => const SplitDialog());
  if (parts == null || !context.mounted) return false;
  final orders = OrdersRepository(ref.read(servicesProvider).api);
  for (var left = parts; left > 0; left--) {
    final fresh = await orders.get(order.id);
    final due = fresh.total.minor - fresh.amountPaid.minor;
    if (due <= 0) return true;
    if (!context.mounted) return false;
    final share = Money(left == 1 ? due : due ~/ left);
    if (!await collectPayment(context, ref, fresh, share: share)) return false;
  }
  return true;
}

/// Takes a payment on an order the server holds, prints the receipt and shows
/// what was taken. With [share] only that part of the bill is paid.
Future<bool> collectPayment(
  BuildContext context,
  WidgetRef ref,
  PosOrder order, {
  Money? share,
}) async {
  if (!ref.read(sessionProvider).can('Bill and Payment')) {
    ref.read(noticeProvider.notifier).show('لا تملك صلاحية تحصيل الدفع.', isError: true);
    return false;
  }
  final methods = await paymentMethodKeys(ref);
  if (!context.mounted) return false;
  final result = await askPayment(context, order, due: share, methods: methods, allowSplit: share == null);
  if (result == null || !context.mounted) return false;
  if (result.method == 'split') return splitPayment(context, ref, order);
  // Sent as the share itself: the server would apply extra cash to the rest of the bill.
  final amount = share != null && result.amount.minor > share.minor ? share : result.amount;
  final controller = ref.read(saleProvider.notifier);
  final ok = await controller.pay(orderId: order.id, amount: amount, method: result.method);
  AppSound.play(ok ? AppCue.success : AppCue.warn);
  if (!context.mounted) return ok;
  if (!ok) {
    ref.read(noticeProvider.notifier).show(
          ref.read(saleProvider).error ?? 'رفض السيرفر الدفعة.',
          isError: true,
        );
    return false;
  }
  // Printing starts here and is awaited by the dialog, not by the cashier: a
  // network printer that does not answer costs its socket timeout on every
  // copy, and the next sale waited with them.
  final printing = _printReceipt(ref, order.id);
  final receipt = controller.lastReceipt;
  final change = receipt?.change == null ? null : receipt!.change + (result.amount - amount);
  if (context.mounted) {
    await showDialog<void>(
      context: context,
      builder: (_) => PaymentDoneDialog(
        orderNumber: order.orderNumber,
        paymentId: receipt?.paymentId,
        paid: receipt?.paid,
        change: change,
        tableFreed: receipt?.tableFreed ?? false,
        printer: printing,
      ),
    );
  }
  return true;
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

class PaymentDoneDialog extends StatelessWidget {
  const PaymentDoneDialog({
    super.key,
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
  /// The print result, still on its way while the dialog is already up.
  final Future<String?>? printer;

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
    return PopIn(child: Dialog(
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
                'رقم الطلب',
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
                FutureBuilder<String?>(
                  future: printer,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState != ConnectionState.done) {
                      return Text('جاري طباعة الإيصال…', style: T.tiny.copyWith(color: p.t4));
                    }
                    final failure = snapshot.hasError ? 'تعذّرت الطباعة.' : snapshot.data;
                    if (failure == null || failure.isEmpty) return const SizedBox.shrink();
                    return Text(failure, style: T.tiny.copyWith(color: p.bad));
                  },
                ),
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
    ));
  }
}

// SUMMARY
// Taking payment for an order: asks for the amount and method, records it, prints the receipt and
// shows the payment-done screen with the payment number, the change and whether the table was freed.
