import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../../auth/ui/manager_approval_dialog.dart';
import '../../orders/domain/models.dart';
import '../data/refund_repository.dart';
import '../domain/models.dart';
import 'refund_view.dart';

final refundReasonsProvider = FutureProvider.autoDispose<List<RefundReason>>((ref) async {
  final services = ref.read(servicesProvider);
  return RefundRepository(services.api).reasons();
});

final returnableProvider =
    FutureProvider.autoDispose.family<List<ReturnableItem>, int>((ref, orderId) async {
  final services = ref.read(servicesProvider);
  return RefundRepository(services.api).returnableItems(orderId);
});

// Resolves true once TableTrack has recorded the refund.
Future<bool> showRefundDialog(BuildContext context, PosOrder order) async {
  final done = await showDialog<bool>(
    context: context,
    builder: (context) => _RefundDialog(order: order),
  );
  return done ?? false;
}

class _RefundDialog extends ConsumerStatefulWidget {
  const _RefundDialog({required this.order});

  final PosOrder order;

  @override
  ConsumerState<_RefundDialog> createState() => _RefundDialogState();
}

class _RefundDialogState extends ConsumerState<_RefundDialog> {
  bool _busy = false;
  String? _error;

  Future<void> _submit(RefundRequest request) async {
    final repo = RefundRepository(ref.read(servicesProvider).api);
    setState(() {
      _busy = true;
      _error = null;
    });
    String? token;
    try {
      while (true) {
        try {
          await repo.returnItems(
            orderId: widget.order.id,
            items: [
              for (final entry in request.quantities.entries)
                if (entry.value > 0) (orderItemId: entry.key, quantity: entry.value),
            ],
            reasonId: request.reasonId,
            method: request.method,
            approvalToken: token,
          );
          if (mounted) Navigator.of(context).pop(true);
          return;
        } on ApiException catch (error) {
          if (!error.needsManager || token != null || !mounted) rethrow;
          token = await askManagerApproval(
            context,
            ref,
            action: 'refund',
            title: 'مرتجع من طلب ${widget.order.displayNumber}',
            amount: request.total,
          );
          if (token == null) return;
        }
      }
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = cashierMessage(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final items = ref.watch(returnableProvider(widget.order.id));
    final reasons = ref.watch(refundReasonsProvider);
    final failure = items.error ?? reasons.error;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Dialog(
        backgroundColor: p.panel,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(R.card)),
        child: SizedBox(
          width: 440,
          height: 640,
          child: failure != null
              ? EmptyState(message: cashierMessage(failure))
              : !items.hasValue || !reasons.hasValue
                  ? const Center(child: CircularProgressIndicator())
                  : RefundPanel(
                      order: widget.order,
                      items: items.value!,
                      reasons: reasons.value!,
                      busy: _busy,
                      error: _error,
                      onSubmit: _submit,
                      onClose: () => Navigator.of(context).pop(false),
                    ),
        ),
      ),
    );
  }
}
