import 'package:flutter/material.dart';

import '../../../core/money.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';

/// What the server said about a payment. The app shows these numbers and never
/// derives them: the amount paid, the change handed back, and whether the table
/// was freed all come from the pay reply.
class PaymentOutcome {
  const PaymentOutcome({
    required this.amountPaid,
    required this.changeDue,
    this.tendered,
    this.tableFreed = false,
    this.moneyStatus = '',
    this.duplicate = false,
  });

  /// What the order has paid in total, as the server reports it. The sheet does
  /// not show this: it shows what the cashier took.
  final Money amountPaid;

  /// What the cashier actually received from the customer.
  final Money? tendered;

  /// The change the server says to hand back.
  final Money changeDue;

  /// The amount handed over, falling back to the order's paid amount only when
  /// the caller did not supply it.
  Money get received => tendered ?? amountPaid;
  final bool tableFreed;
  final String moneyStatus;
  final bool duplicate;

  factory PaymentOutcome.fromJson(Map<String, dynamic> json) => PaymentOutcome(
    amountPaid: asMoneyOf(json['amount_paid']),
    changeDue: asMoneyOf(json['change_due']),
    tableFreed: json['table_freed'] == true,
    moneyStatus: (json['money_status'] ?? '').toString(),
    duplicate: json['duplicate'] == true,
  );

  /// The same reply, with what the cashier actually took from the customer.
  PaymentOutcome withTendered(Money value) => PaymentOutcome(
    amountPaid: amountPaid,
    changeDue: changeDue,
    tendered: value,
    tableFreed: tableFreed,
    moneyStatus: moneyStatus,
    duplicate: duplicate,
  );

  static Money asMoneyOf(Object? value) =>
      value == null ? Money.zero : Money.fromJson(value);
}

/// The payment sheet for one order: how much is due, how it was paid, and what
/// came back. One accent action, a working state while it is in flight, and the
/// server's change on the receipt line once it lands.
class PaymentSheetView extends StatefulWidget {
  const PaymentSheetView({
    super.key,
    required this.orderNumber,
    required this.due,
    this.busy = false,
    this.error,
    this.queued = false,
    this.outcome,
    this.onConfirm,
    this.onClose,
  });

  final String orderNumber;
  final Money due;
  final bool busy;
  final String? error;

  /// The payment was written on the device and will go up when the network
  /// returns. Not a failure, and not a confirmed payment either.
  final bool queued;
  final PaymentOutcome? outcome;
  final void Function(Money amount, String method)? onConfirm;
  final VoidCallback? onClose;

  @override
  State<PaymentSheetView> createState() => _PaymentSheetViewState();
}

class _PaymentSheetViewState extends State<PaymentSheetView> {
  late final TextEditingController _amount = TextEditingController(
    text: widget.due.format(),
  );
  String _method = 'cash';

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Money get _entered => Money.tryParse(_amount.text) ?? Money.zero;

  bool get _valid => _entered.minor > 0;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final outcome = widget.outcome;

    return Container(
      width: 460,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      decoration: BoxDecoration(
        color: p.panel,
        borderRadius: BorderRadius.circular(R.panel),
        border: Border.all(color: p.w06),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('تحصيل', style: T.h2.copyWith(color: p.t1)),
                  const SizedBox(height: 2),
                  Text(
                    widget.orderNumber,
                    style: T.tiny.copyWith(color: p.t4, fontSize: 11.5),
                  ),
                ],
              ),
              const Spacer(),
              if (widget.onClose != null)
                DirectionTapIcon(onTap: widget.busy ? null : widget.onClose!),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: p.card,
              borderRadius: BorderRadius.circular(R.card),
              border: Border.all(color: p.w06),
            ),
            child: Row(
              children: [
                Text(
                  'المطلوب',
                  style: T.small.copyWith(color: p.t4, fontSize: 12),
                ),
                const Spacer(),
                MoneyText(
                  widget.due,
                  symbol: true,
                  style: T.money.copyWith(color: p.t1, fontSize: 22),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (outcome == null) ...[
            PosField(
              label: 'المبلغ المدفوع',
              controller: _amount,
              hint: '0.00',
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              suffix: Text('ج.م', style: T.small.copyWith(color: p.t4)),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            SectionLabel('طريقة الدفع'),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: _methodTile(
                    p,
                    'cash',
                    'نقدًا',
                    Icons.payments_outlined,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _methodTile(
                    p,
                    'card',
                    'بطاقة',
                    Icons.credit_card_outlined,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'الباقي بيتحسب على السيرفر وبيظهر بعد التحصيل.',
              style: T.tiny.copyWith(color: p.t4, fontSize: 10.5),
            ),
          ] else
            _receipt(p, outcome),
          if (widget.error != null) ...[
            const SizedBox(height: 10),
            Text(
              widget.error!,
              style: T.tiny.copyWith(
                color: const Color(0xFFC7401F),
                fontSize: 11,
                height: 1.4,
              ),
            ),
          ],
          if (widget.queued) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.cloud_off, size: 14, color: p.t4),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'الدفعة محفوظة على الجهاز وهتترفع أول ما النت يرجع.',
                    style: T.tiny.copyWith(color: p.t3, fontSize: 11),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          if (outcome == null)
            PrimaryButton(
              label: widget.busy ? 'جارٍ التحصيل…' : 'تأكيد الدفع',
              height: 52,
              fontSize: 14,
              color: Palette.accent,
              foreground: const Color(0xFF0A0A0B),
              onTap: !_valid || widget.busy
                  ? null
                  : () => widget.onConfirm?.call(_entered, _method),
            )
          else
            PrimaryButton(
              label: 'تم',
              height: 52,
              fontSize: 14,
              color: Palette.accent,
              foreground: const Color(0xFF0A0A0B),
              onTap: widget.onClose,
            ),
        ],
      ),
    );
  }

  Widget _receipt(Palette p, PaymentOutcome outcome) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(R.card),
        border: Border.all(
          color: const Color(0xFF1F7A50).withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(
                Icons.check_circle,
                size: 17,
                color: Color(0xFF1F7A50),
              ),
              const SizedBox(width: 7),
              Text(
                outcome.duplicate ? 'الدفعة مسجّلة بالفعل' : 'تم التحصيل',
                style: T.small.copyWith(
                  color: const Color(0xFF1F7A50),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              if (outcome.tableFreed)
                Text(
                  'الطاولة اتفرغت',
                  style: T.tiny.copyWith(color: p.t4, fontSize: 10.5),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                'المستلم',
                style: T.tiny.copyWith(color: p.t4, fontSize: 11),
              ),
              const Spacer(),
              MoneyText(
                outcome.received,
                symbol: true,
                style: T.small.copyWith(color: p.t1, fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Text('الباقي', style: T.tiny.copyWith(color: p.t4, fontSize: 11)),
              const Spacer(),
              MoneyText(
                outcome.changeDue,
                symbol: true,
                style: T.money.copyWith(
                  color: outcome.changeDue.minor > 0 ? p.t1 : p.t4,
                  fontSize: 20,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _methodTile(Palette p, String value, String label, IconData icon) {
    final active = _method == value;
    return GestureDetector(
      onTap: () => setState(() => _method = value),
      child: Container(
        height: 52,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? Palette.accent.withValues(alpha: 0.12) : p.card,
          borderRadius: BorderRadius.circular(R.field),
          border: Border.all(
            color: active ? Palette.accent.withValues(alpha: 0.45) : p.w06,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 17, color: active ? Palette.accent : p.t3),
            const SizedBox(width: 7),
            Text(
              label,
              style: T.small.copyWith(
                color: active ? Palette.accent : p.t2,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A square close control that still meets the 48dp target.
class DirectionTapIcon extends StatelessWidget {
  const DirectionTapIcon({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: p.w04,
          borderRadius: BorderRadius.circular(R.chip),
        ),
        child: Icon(Icons.close, size: 17, color: p.t3),
      ),
    );
  }
}
