import 'package:flutter/material.dart';

import '../../../core/money.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../domain/models.dart';

/// Asks the cashier to confirm a cancel. Returns the reason text (possibly
/// empty) when confirmed, or null when the cashier backs out.
Future<String?> askCancelReason(BuildContext context, PosOrder order) {
  return showDialog<String>(
    context: context,
    builder: (context) => _CancelOrderDialog(order: order),
  );
}

class _CancelOrderDialog extends StatefulWidget {
  const _CancelOrderDialog({required this.order});

  final PosOrder order;

  @override
  State<_CancelOrderDialog> createState() => _CancelOrderDialogState();
}

class _CancelOrderDialogState extends State<_CancelOrderDialog> {
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final paid = widget.order.amountPaid;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Dialog(
        backgroundColor: p.card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(R.card),
        ),
        child: Container(
          width: 430,
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('إلغاء الطلب', style: T.h2.copyWith(color: p.t1)),
              const SizedBox(height: 8),
              Text(
                'سيُلغى الطلب ${widget.order.displayNumber} نهائيًا.',
                style: T.body.copyWith(color: p.t2),
              ),
              if (paid > Money.zero) ...[
                const SizedBox(height: 10),
                Text(
                  'على الطلب مبلغ مدفوع ${paid.format(withSymbol: true)}. الإلغاء لا يُرجع المبلغ، استخدم «مرتجع» لإرجاعه.',
                  style: T.small.copyWith(
                    color: const Color(0xFFC7401F),
                    height: 1.4,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              PosField(
                label: 'سبب الإلغاء (اختياري)',
                controller: _reason,
                hint: 'مثال: العميل غيّر رأيه',
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: SoftButton(
                      label: 'رجوع',
                      height: 44,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: SoftButton(
                      label: 'تأكيد الإلغاء',
                      height: 44,
                      active: true,
                      onTap: () => Navigator.of(context).pop(_reason.text),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
