import 'package:flutter/material.dart';

import '../../../core/money.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';

/// Cash or card, with the change shown before it is committed.
class PayDialog extends StatefulWidget {
  const PayDialog({super.key, required this.total, this.paid = Money.zero});

  final Money total;
  final Money paid;

  @override
  State<PayDialog> createState() => _PayDialogState();
}

class _PayDialogState extends State<PayDialog> {
  late final TextEditingController _amount =
      TextEditingController(text: (widget.total - widget.paid).toApi());

  /// The amount opens with the due amount already in it. Selecting it on focus
  /// means the first digit the cashier types replaces it instead of landing in
  /// front of it (200 typed over 191.52 used to become 20091.52).
  late final FocusNode _amountFocus = FocusNode()
    ..addListener(() {
      if (!_amountFocus.hasFocus && mounted && _amount.text.isEmpty) {
        _amount.text = _due.toApi();
      }
      if (_amountFocus.hasFocus && mounted) {
        _amount.selection = TextSelection(
          baseOffset: 0,
          extentOffset: _amount.text.length,
        );
      }
    });
  String _method = 'cash';

  @override
  void initState() {
    super.initState();
    // The field opens focused with the due amount in it; selecting the whole
    // value means the first digit typed replaces it.
    WidgetsBinding.instance.addPostFrameCallback((_) => _selectAll());
  }

  /// A tap on the amount clears the prefilled due amount, so the digits the
  /// cashier types are the amount they meant. Tapping away without typing puts
  /// the due amount back.
  void _clearForTyping() {
    if (!mounted) return;
    if (_amount.text == _due.toApi()) _amount.clear();
  }

  void _selectAll() {
    if (!mounted) return;
    _amount.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _amount.text.length,
    );
  }

  @override
  void dispose() {
    _amountFocus.dispose();
    super.dispose();
  }

  Money get _value => Money.parse(_amount.text);
  Money get _due => widget.total - widget.paid;
  Money get _change => _value > _due ? _value - _due : Money.zero;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: SizedBox(
        width: 460,
        child: Panel(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('الدفع', style: T.h2.copyWith(color: p.t1)),
              const SizedBox(height: 4),
              Row(
                children: [
                  Text('المطلوب', style: T.small.copyWith(color: p.t4)),
                  const Spacer(),
                  MoneyText(_due, style: T.moneyBig.copyWith(fontSize: 26), symbol: true),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: SoftButton(
                      label: 'نقدًا',
                      height: 48,
                      active: _method == 'cash',
                      onTap: () => setState(() => _method = 'cash'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: SoftButton(
                      label: 'بطاقة',
                      height: 48,
                      active: _method == 'card',
                      onTap: () => setState(() => _method = 'card'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Listener(
                onPointerDown: (_) => _clearForTyping(),
                child: PosField(
                  label: 'المبلغ المدفوع',
                  controller: _amount,
                  focusNode: _amountFocus,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text('الباقي', style: T.small.copyWith(color: p.t4)),
                  const Spacer(),
                  MoneyText(_change, style: T.money.copyWith(fontSize: 18), symbol: true),
                ],
              ),
              const SizedBox(height: 18),
              PrimaryButton(
                label: 'تأكيد الدفع',
                height: 58,
                expand: true,
                enabled: !_value.isZero,
                onTap: () => Navigator.of(context).pop((amount: _value, method: _method)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
