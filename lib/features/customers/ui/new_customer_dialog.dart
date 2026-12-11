import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';

// Resolves true once TableTrack saved the customer. A known phone or email updates that customer instead.
Future<bool> askNewCustomer(BuildContext context) async {
  final saved = await showDialog<bool>(
    context: context,
    builder: (context) => const _NewCustomerDialog(),
  );
  return saved ?? false;
}

class _NewCustomerDialog extends ConsumerStatefulWidget {
  const _NewCustomerDialog();

  @override
  ConsumerState<_NewCustomerDialog> createState() => _NewCustomerDialogState();
}

class _NewCustomerDialogState extends ConsumerState<_NewCustomerDialog> {
  final _name = TextEditingController();
  final _code = TextEditingController(text: '20');
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _address = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    for (final controller in [_name, _code, _phone, _email, _address]) {
      controller.dispose();
    }
    super.dispose();
  }

  bool get _ready =>
      _name.text.trim().isNotEmpty && _phone.text.trim().isNotEmpty && _code.text.trim().isNotEmpty;

  Future<void> _save() async {
    if (!ref.read(sessionProvider).can('Create Customer')) {
      setState(() => _error = 'لا تملك صلاحية إضافة عميل.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(servicesProvider).api.post('/pos/customers', body: {
        'name': _name.text.trim(),
        'phone_code': _code.text.trim().replaceAll('+', ''),
        'phone': _phone.text.trim(),
        if (_email.text.trim().isNotEmpty) 'email': _email.text.trim(),
        if (_address.text.trim().isNotEmpty) 'address': _address.text.trim(),
      });
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = cashierMessage(error));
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
          width: 460,
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('عميل جديد', style: T.h2.copyWith(color: p.t1)),
              const SizedBox(height: 14),
              PosField(label: 'الاسم', controller: _name, onChanged: (_) => setState(() {})),
              const SizedBox(height: 10),
              Row(
                children: [
                  SizedBox(
                    width: 90,
                    child: PosField(
                      label: 'كود الدولة',
                      controller: _code,
                      latin: true,
                      keyboardType: TextInputType.phone,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: PosField(
                      label: 'رقم الهاتف',
                      controller: _phone,
                      latin: true,
                      keyboardType: TextInputType.phone,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              PosField(label: 'البريد الإلكتروني (اختياري)', controller: _email, latin: true),
              const SizedBox(height: 10),
              PosField(label: 'العنوان (اختياري)', controller: _address),
              if (_error != null) ...[
                const SizedBox(height: 10),
                Text(_error!, style: T.small.copyWith(color: p.bad)),
              ],
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: SoftButton(label: 'رجوع', height: 44, onTap: () => Navigator.of(context).pop(false)),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: PrimaryButton(
                      label: _busy ? 'جارٍ الحفظ…' : 'حفظ',
                      height: 44,
                      onTap: _ready && !_busy ? _save : null,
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
