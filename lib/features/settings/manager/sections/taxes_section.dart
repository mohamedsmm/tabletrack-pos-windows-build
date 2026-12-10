import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers.dart';
import '../../../../core/api/api_exception.dart';
import '../../../../core/money.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/ui/admin_dialogs.dart';
import '../../../../core/ui/widgets.dart';
import '../../../taxes/data/taxes_repository.dart';
import '../../../taxes/domain/models.dart';
import '../../../taxes/domain/order_pricing.dart';

final taxSettingsProvider = FutureProvider.autoDispose<TaxSettings>(
  (ref) => TaxesRepository(ref.read(servicesProvider).api).settings(),
);

/// الضرائب والرسوم: the one section that shows what the whole hub is for. Every
/// control writes through TaxesRepository and the preview recomputes with the
/// same `priceOrder` the cart uses, so what the manager sees is what the till
/// will charge.
class TaxesSection extends ConsumerWidget {
  const TaxesSection({super.key});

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

  Future<void> _edit(BuildContext context, WidgetRef ref, [Tax? tax]) async {
    final result = await showDialog<(String, num)>(
      context: context,
      builder: (context) => _TaxDialog(tax: tax),
    );
    if (result == null) return;
    await _run(ref, (repo) => repo.save(id: tax?.id, name: result.$1, percent: result.$2));
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, Tax tax) async {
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
    final settings = ref.watch(taxSettingsProvider);
    return settings.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => EmptyState(message: 'تعذّر تحميل الضرائب: $error'),
      data: (data) => TaxesSectionView(
        settings: data,
        onMode: (mode) => _run(ref, (repo) => repo.updateSettings(mode: mode)),
        onInclusive: (value) => _run(ref, (repo) => repo.updateSettings(inclusive: value)),
        onChargesInBase: (value) => _run(ref, (repo) => repo.updateSettings(chargesInBase: value)),
        onAddTax: () => _edit(context, ref),
        onEditTax: (tax) => _edit(context, ref, tax),
        onDeleteTax: (tax) => _delete(context, ref, tax),
      ),
    );
  }
}

class TaxesSectionView extends StatelessWidget {
  const TaxesSectionView({
    super.key,
    required this.settings,
    required this.onMode,
    required this.onInclusive,
    required this.onChargesInBase,
    required this.onAddTax,
    required this.onEditTax,
    required this.onDeleteTax,
  });

  final TaxSettings settings;
  final ValueChanged<String> onMode;
  final ValueChanged<bool> onInclusive;
  final ValueChanged<bool> onChargesInBase;
  final VoidCallback onAddTax;
  final ValueChanged<Tax> onEditTax;
  final ValueChanged<Tax> onDeleteTax;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final main = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _ModeCard(
                  settings: settings,
                  onMode: onMode,
                  onInclusive: onInclusive,
                  onChargesInBase: onChargesInBase,
                ),
                const SizedBox(height: 12),
                CardBox(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Text('الضرائب', style: T.label.copyWith(color: p.t1)),
                          const SizedBox(width: 8),
                          StatusPill(label: '${settings.taxes.length}', tone: PillTone.neutral, height: 22, fontSize: 10.5),
                          const Spacer(),
                          SoftButton(
                            label: 'ضريبة جديدة',
                            icon: Icons.add,
                            height: 36,
                            fontSize: 13,
                            onTap: onAddTax,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      if (settings.taxes.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: EmptyState(message: 'لا توجد ضرائب. أضف ضريبة لتُحسب على الطلبات.'),
                        ),
                      for (final tax in settings.taxes)
                        _HairlineRow(
                          last: tax == settings.taxes.last,
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(tax.name, style: T.small.copyWith(color: p.t1)),
                              ),
                              Num('${tax.percent}%', style: T.money.copyWith(fontSize: 15, color: p.t2)),
                              const SizedBox(width: 6),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                icon: Icon(Icons.edit_outlined, size: 17, color: p.t3),
                                onPressed: () => onEditTax(tax),
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                icon: Icon(Icons.delete_outline, size: 17, color: p.t3),
                                onPressed: () => onDeleteTax(tax),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                CardBox(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Text('رسوم الخدمة', style: T.label.copyWith(color: p.t1)),
                          const SizedBox(width: 8),
                          StatusPill(
                            label: 'تُعدّل من لوحة التحكم',
                            tone: PillTone.neutral,
                            height: 22,
                            fontSize: 10.5,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      if (settings.charges.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Text('لا توجد رسوم خدمة على هذا الفرع.',
                              style: T.small.copyWith(color: p.t4)),
                        ),
                      for (final charge in settings.charges)
                        _HairlineRow(
                          last: charge == settings.charges.last,
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(charge.name, style: T.small.copyWith(color: p.t1)),
                                    const SizedBox(height: 2),
                                    Text(
                                      charge.orderTypes.isEmpty
                                          ? 'كل أنواع الطلبات'
                                          : 'على: ${charge.orderTypes.map(_orderTypeLabel).join(' · ')}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: T.tiny.copyWith(color: p.t5, fontSize: 10.5),
                                    ),
                                  ],
                                ),
                              ),
                              if (charge.isTaxable)
                                const StatusPill(label: 'تدخل في الضريبة', tone: PillTone.info, height: 21, fontSize: 10),
                              const SizedBox(width: 6),
                              Num(
                                charge.type == 'percent'
                                    ? '${charge.value}%'
                                    : Money((charge.value * 100).round()).format(withSymbol: true),
                                style: T.money.copyWith(fontSize: 15, color: p.t2),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            );
    return LayoutBuilder(
      builder: (context, constraints) {
        final preview = _PreviewCard(settings: settings);
        if (constraints.maxWidth < 700) {
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [main, const SizedBox(height: 12), preview],
            ),
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: SingleChildScrollView(child: main)),
            const SizedBox(width: 12),
            SizedBox(width: 320, child: preview),
          ],
        );
      },
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.settings,
    required this.onMode,
    required this.onInclusive,
    required this.onChargesInBase,
  });

  final TaxSettings settings;
  final ValueChanged<String> onMode;
  final ValueChanged<bool> onInclusive;
  final ValueChanged<bool> onChargesInBase;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return CardBox(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('طريقة حساب الضريبة', style: T.label.copyWith(color: p.t1)),
          const SizedBox(height: 2),
          Text('تسري على الطلبات الجديدة في كل أجهزة الفرع.',
              style: T.tiny.copyWith(color: p.t4, fontSize: 11)),
          const SizedBox(height: 10),
          Row(
            children: [
              SoftButton(
                label: 'على إجمالي الطلب',
                height: 36,
                fontSize: 13,
                active: settings.mode == 'order',
                onTap: () => onMode('order'),
              ),
              const SizedBox(width: 8),
              SoftButton(
                label: 'على كل صنف',
                height: 36,
                fontSize: 13,
                active: settings.mode == 'item',
                onTap: () => onMode('item'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          _HairlineRow(
            child: Row(
              children: [
                Expanded(
                  child: Text('الأسعار شاملة الضريبة', style: T.small.copyWith(color: p.t2)),
                ),
                PosSwitch(value: settings.inclusive, onChanged: onInclusive),
              ],
            ),
          ),
          _HairlineRow(
            last: true,
            child: Row(
              children: [
                Expanded(
                  child: Text('حساب الضريبة على رسوم الخدمة أيضًا',
                      style: T.small.copyWith(color: p.t2)),
                ),
                PosSwitch(value: settings.chargesInBase, onChanged: onChargesInBase),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Order-type keys arrive from the server in English; the manager reads Arabic.
String _orderTypeLabel(String key) => switch (key) {
      'takeaway' => 'تيك أواي',
      'dine_in' || 'dinein' => 'صالة',
      'delivery' => 'توصيل',
      'pickup' => 'استلام',
      _ => key,
    };

class _PreviewCard extends StatelessWidget {
  const _PreviewCard({required this.settings});

  final TaxSettings settings;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    const subtotal = Money(25000);
    final orderType = settings.charges.isEmpty || settings.charges.first.orderTypes.isEmpty
        ? ''
        : settings.charges.first.orderTypes.first;
    final price = priceOrder(
      settings,
      subtotal: subtotal,
      discount: Money.zero,
      orderType: orderType,
    );
    return CardBox(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.receipt_long_outlined, size: 17, color: p.t3),
              const SizedBox(width: 6),
              Text('معاينة على فاتورة', style: T.label.copyWith(color: p.t1)),
              const Spacer(),
              const StatusPill(label: 'مثال', tone: PillTone.neutral, height: 22, fontSize: 10.5),
            ],
          ),
          const SizedBox(height: 12),
          _PreviewLine(label: 'الإجمالي قبل الضريبة', amount: subtotal),
          if (price.charges > Money.zero)
            _PreviewLine(label: 'رسوم الخدمة', amount: price.charges),
          if (price.tax > Money.zero)
            _PreviewLine(
              label: settings.inclusive ? 'الضريبة (داخل السعر)' : 'الضريبة',
              amount: price.tax,
            ),
          const Divider(height: 18),
          Row(
            children: [
              Text('الإجمالي', style: T.label.copyWith(color: p.t1)),
              const Spacer(),
              MoneyText(price.total, style: T.money.copyWith(fontSize: 20, color: p.t1), symbol: true),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: p.w04,
              borderRadius: BorderRadius.circular(R.field),
            ),
            child: Text(
              settings.mode == 'item'
                  ? 'الضريبة تُحسب على كل صنف على حدة، فالفاتورة قد تختلف قرشًا أو اثنين عن حساب الإجمالي.'
                  : settings.inclusive
                      ? 'الأسعار المعروضة تشمل الضريبة، والضريبة تُستخرج منها ولا تُضاف.'
                      : 'الضريبة تُضاف على الإجمالي بعد الخصم، ورسوم الخدمة تدخل في وعاء الضريبة فقط لو مفعّل.',
              style: T.tiny.copyWith(color: p.t4, fontSize: 11, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviewLine extends StatelessWidget {
  const _PreviewLine({required this.label, required this.amount});

  final String label;
  final Money amount;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Expanded(child: Text(label, style: T.small.copyWith(color: p.t3, fontSize: 12.5))),
          MoneyText(amount, style: T.small.copyWith(fontSize: 12.5, color: p.t2)),
        ],
      ),
    );
  }
}

class _HairlineRow extends StatelessWidget {
  const _HairlineRow({required this.child, this.last = false});

  final Widget child;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 8),
      decoration: BoxDecoration(
        border: last ? null : Border(bottom: BorderSide(color: p.w06)),
      ),
      child: child,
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
