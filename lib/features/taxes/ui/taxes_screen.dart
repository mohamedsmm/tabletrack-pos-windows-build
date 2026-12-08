import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/admin_dialogs.dart';
import '../../../core/ui/widgets.dart';
import '../data/taxes_repository.dart';
import '../domain/models.dart';

final taxSettingsProvider = FutureProvider.autoDispose<TaxSettings>(
  (ref) => TaxesRepository(ref.read(servicesProvider).api).settings(),
);

class TaxesScreen extends ConsumerWidget {
  const TaxesScreen({super.key});

  Future<void> _run(WidgetRef ref, Future<void> Function(TaxesRepository repo) call) async {
    final notice = ref.read(noticeProvider.notifier);
    try {
      await call(TaxesRepository(ref.read(servicesProvider).api));
      notice.show('تم الحفظ.', isSuccess: true);
    } on ApiException catch (error) {
      notice.show(error.displayMessage, isError: true);
    }
    ref.invalidate(taxSettingsProvider);
  }

  Future<void> _editTax(BuildContext context, WidgetRef ref, [Tax? tax]) async {
    final result = await showDialog<(String, num)>(
      context: context,
      builder: (context) => _TaxDialog(tax: tax),
    );
    if (result == null) return;
    await _run(ref, (repo) => repo.save(id: tax?.id, name: result.$1, percent: result.$2));
  }

  Future<void> _deleteTax(BuildContext context, WidgetRef ref, Tax tax) async {
    final confirmed = await askConfirm(
      context,
      title: 'حذف ${tax.name}',
      message: 'لا يمكن حذف ضريبة مرتبطة بأصناف أو طلبات.',
    );
    if (!confirmed) return;
    await _run(ref, (repo) => repo.delete(tax.id));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = Palette.of(context);
    final settings = ref.watch(taxSettingsProvider);
    return Panel(
      child: settings.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => EmptyState(message: 'تعذّر تحميل الضرائب: $error'),
        data: (data) => ListView(
          children: [
            Text('الضرائب والرسوم', style: T.h1.copyWith(color: p.t1)),
            const SizedBox(height: 4),
            Text(
              'التغييرات تسري على الطلبات الجديدة في كل أجهزة الفرع.',
              style: T.small.copyWith(color: p.t4),
            ),
            const SizedBox(height: 16),
            CardBox(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('طريقة حساب الضريبة', style: T.small.copyWith(color: p.t2)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      SoftButton(
                        label: 'على إجمالي الطلب',
                        height: 40,
                        active: data.mode == 'order',
                        onTap: () => _run(ref, (repo) => repo.updateSettings(mode: 'order')),
                      ),
                      const SizedBox(width: 8),
                      SoftButton(
                        label: 'على كل صنف',
                        height: 40,
                        active: data.mode == 'item',
                        onTap: () => _run(ref, (repo) => repo.updateSettings(mode: 'item')),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _SwitchRow(
                    label: 'الأسعار شاملة الضريبة',
                    value: data.inclusive,
                    onChanged: (value) =>
                        _run(ref, (repo) => repo.updateSettings(inclusive: value)),
                  ),
                  _SwitchRow(
                    label: 'حساب الضريبة على رسوم الخدمة أيضًا',
                    value: data.chargesInBase,
                    onChanged: (value) =>
                        _run(ref, (repo) => repo.updateSettings(chargesInBase: value)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text('الضرائب', style: T.h3.copyWith(color: p.t1)),
                const Spacer(),
                SoftButton(
                  label: 'ضريبة جديدة',
                  icon: Icons.add,
                  height: 40,
                  onTap: () => _editTax(context, ref),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (data.taxes.isEmpty) const EmptyState(message: 'لا توجد ضرائب.'),
            for (final tax in data.taxes)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: CardBox(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  child: Row(
                    children: [
                      Expanded(child: Text(tax.name, style: T.small.copyWith(color: p.t1))),
                      Text('${tax.percent}%', style: T.small.copyWith(color: p.t3)),
                      IconButton(
                        icon: Icon(Icons.edit_outlined, size: 18, color: p.t3),
                        onPressed: () => _editTax(context, ref, tax),
                      ),
                      IconButton(
                        icon: Icon(Icons.delete_outline, size: 18, color: p.t3),
                        onPressed: () => _deleteTax(context, ref, tax),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 12),
            Text('رسوم الخدمة', style: T.h3.copyWith(color: p.t1)),
            const SizedBox(height: 8),
            if (data.charges.isEmpty) const EmptyState(message: 'لا توجد رسوم خدمة.'),
            for (final charge in data.charges)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: CardBox(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(
                    children: [
                      Expanded(child: Text(charge.name, style: T.small.copyWith(color: p.t1))),
                      Text(
                        charge.type == 'percent' ? '${charge.value}%' : '${charge.value} ج.م',
                        style: T.small.copyWith(color: p.t3),
                      ),
                    ],
                  ),
                ),
              ),
            Text(
              'رسوم الخدمة تُعدّل من لوحة التحكم.',
              style: T.tiny.copyWith(color: p.t5, fontSize: 10.5),
            ),
          ],
        ),
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({required this.label, required this.value, required this.onChanged});

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: T.small.copyWith(color: p.t2))),
          PosSwitch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _TaxDialog extends StatefulWidget {
  const _TaxDialog({this.tax});

  final Tax? tax;

  @override
  State<_TaxDialog> createState() => _TaxDialogState();
}

class _TaxDialogState extends State<_TaxDialog> {
  late final _name = TextEditingController(text: widget.tax?.name ?? '');
  late final _percent = TextEditingController(text: widget.tax?.percent.toString() ?? '');

  @override
  void dispose() {
    _name.dispose();
    _percent.dispose();
    super.dispose();
  }

  void _submit() {
    final percent = num.tryParse(_percent.text.trim().replaceAll(',', '.'));
    if (_name.text.trim().isEmpty || percent == null || percent < 0 || percent > 100) return;
    Navigator.of(context).pop((_name.text.trim(), percent));
  }

  @override
  Widget build(BuildContext context) {
    return AdminDialog(
      title: widget.tax == null ? 'ضريبة جديدة' : 'تعديل الضريبة',
      actionLabel: 'حفظ',
      onAction: _submit,
      child: Column(
        children: [
          PosField(label: 'اسم الضريبة', controller: _name, hint: 'مثال: ضريبة القيمة المضافة'),
          const SizedBox(height: 10),
          PosField(
            label: 'النسبة (من 0 إلى 100)',
            controller: _percent,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            hint: '14',
          ),
        ],
      ),
    );
  }
}

// SUMMARY
// Taxes page for managers: switches how tax is calculated, whether prices
// include it and whether it applies to service charges, and adds, edits and
// deletes taxes. Service charges are listed read-only.
