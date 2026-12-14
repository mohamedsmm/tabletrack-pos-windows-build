import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/json.dart';
import '../../../core/money.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';

// Returns a one-use approval token from TableTrack, or null when the cashier backs out.
Future<String?> askManagerApproval(
  BuildContext context,
  WidgetRef ref, {
  required String action,
  required String title,
  Money? amount,
}) {
  return showDialog<String>(
    context: context,
    builder: (context) => _ManagerApprovalDialog(ref: ref, action: action, title: title, amount: amount),
  );
}

class _ManagerApprovalDialog extends StatefulWidget {
  const _ManagerApprovalDialog({required this.ref, required this.action, required this.title, this.amount});

  final WidgetRef ref;
  final String action;
  final String title;
  final Money? amount;

  @override
  State<_ManagerApprovalDialog> createState() => _ManagerApprovalDialogState();
}

class _ManagerApprovalDialogState extends State<_ManagerApprovalDialog> {
  String _pin = '';
  String? _error;
  bool _busy = false;

  Future<void> _approve() async {
    if (_pin.length < 4 || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final data = await widget.ref.read(servicesProvider).api.post('/pos/approvals', body: {
        'pin': _pin,
        'action': widget.action,
        if (widget.amount != null) 'amount': widget.amount!.toApi(),
      });
      final token = asString(asMap(data)['approval_token']);
      if (!mounted) return;
      if (token == null) {
        setState(() => _error = 'لم يُرجع السيرفر موافقة. حاول مرة أخرى.');
        return;
      }
      Navigator.of(context).pop(token);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _pin = '';
        _error = error.statusCode == 403
            ? 'الرقم السري غير صحيح، أو هذا المدير لا يملك صلاحية الموافقة.'
            : cashierMessage(error);
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Dialog(
        backgroundColor: p.card,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(R.card)),
        child: Container(
          width: 380,
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('موافقة المدير', style: T.h2.copyWith(color: p.t1)),
              const SizedBox(height: 6),
              Text(
                widget.amount == null
                    ? widget.title
                    : '${widget.title} · ${widget.amount!.format(withSymbol: true)}',
                style: T.small.copyWith(color: p.t3),
              ),
              const SizedBox(height: 4),
              Text('يُدخل المدير رقمه السري على هذا الجهاز.',
                  style: T.tiny.copyWith(color: p.t4, fontSize: 11.5)),
              const SizedBox(height: 16),
              Center(
                child: Num(
                  _pin.isEmpty ? '— — — —' : '•' * _pin.length,
                  style: T.moneyBig.copyWith(fontSize: 30, letterSpacing: 6),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(_error!, textAlign: TextAlign.center, style: T.small.copyWith(color: p.bad)),
              ],
              const SizedBox(height: 14),
              KeyPad(
                keyHeight: 56,
                onDigit: (digit) {
                  if (_pin.length < 6) setState(() => _pin += digit);
                },
                onBackspace: () {
                  if (_pin.isNotEmpty) setState(() => _pin = _pin.substring(0, _pin.length - 1));
                },
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: SoftButton(label: 'رجوع', height: 46, onTap: () => Navigator.of(context).pop()),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: PrimaryButton(
                      label: _busy ? 'جارٍ التحقق…' : 'موافقة',
                      height: 46,
                      onTap: _pin.length < 4 || _busy ? null : _approve,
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
