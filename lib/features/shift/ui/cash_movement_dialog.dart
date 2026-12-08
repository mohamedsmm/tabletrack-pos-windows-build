import 'package:flutter/material.dart';

import '../../../core/money.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';

enum CashMovementKind { cashIn, cashOut, safeDrop }

class CashMovementRequest {
  const CashMovementRequest(this.kind, this.amount, this.reason);

  final CashMovementKind kind;
  final Money amount;
  final String reason;
}

Future<CashMovementRequest?> askCashMovement(BuildContext context) {
  return showDialog<CashMovementRequest>(
    context: context,
    builder: (context) => const _CashMovementDialog(),
  );
}

class _CashMovementDialog extends StatefulWidget {
  const _CashMovementDialog();

  @override
  State<_CashMovementDialog> createState() => _CashMovementDialogState();
}

class _CashMovementDialogState extends State<_CashMovementDialog> {
  final _amount = TextEditingController();
  final _reason = TextEditingController();
  CashMovementKind _kind = CashMovementKind.cashIn;

  static const _labels = {
    CashMovementKind.cashIn: 'إيداع في الدرج',
    CashMovementKind.cashOut: 'سحب من الدرج',
    CashMovementKind.safeDrop: 'توريد للخزنة',
  };

  @override
  void dispose() {
    _amount.dispose();
    _reason.dispose();
    super.dispose();
  }

  Money? get _value {
    final value = Money.tryParse(_amount.text);
    return value == null || value <= Money.zero ? null : value;
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final value = _value;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Dialog(
        backgroundColor: p.card,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(R.card)),
        child: Container(
          width: 430,
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('حركة نقدية', style: T.h2.copyWith(color: p.t1)),
              const SizedBox(height: 14),
              Row(
                children: [
                  for (final kind in CashMovementKind.values) ...[
                    Expanded(
                      child: SoftButton(
                        label: _labels[kind]!,
                        height: 42,
                        fontSize: 12,
                        active: _kind == kind,
                        onTap: () => setState(() => _kind = kind),
                      ),
                    ),
                    if (kind != CashMovementKind.values.last) const SizedBox(width: 6),
                  ],
                ],
              ),
              const SizedBox(height: 14),
              PosField(
                label: 'المبلغ',
                controller: _amount,
                hint: '0.00',
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 10),
              PosField(label: 'السبب', controller: _reason, hint: 'مثال: شراء ثلج'),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: SoftButton(label: 'رجوع', height: 44, onTap: () => Navigator.of(context).pop()),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: PrimaryButton(
                      label: 'تسجيل',
                      height: 44,
                      onTap: value == null
                          ? null
                          : () => Navigator.of(context)
                              .pop(CashMovementRequest(_kind, value, _reason.text.trim())),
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
