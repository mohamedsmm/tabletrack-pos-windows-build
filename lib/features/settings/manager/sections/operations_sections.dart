import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers.dart';
import '../../../../core/db/kv_cache.dart';
import '../../../../core/json.dart';
import '../../../../core/money.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/ui/widgets.dart';
import '../../../delivery/data/delivery_repository.dart';
import '../../../delivery/domain/models.dart';
import '../../../orders/domain/models.dart';
import '../../../printers/data/printers_repository.dart';
import '../../../printers/domain/models.dart';
import '../../../taxes/domain/models.dart';
import 'taxes_section.dart';

/// أنواع الطلبات: the list the sale screen offers. The dashboard owns it, so
/// this page reports it and the manager can see what the till will offer.
final orderTypesProvider = FutureProvider.autoDispose<List<OrderType>>((ref) async {
  final api = ref.read(servicesProvider).api;
  return asMapList(await api.get('/pos/order-types', withMachine: true))
      .map(OrderType.fromJson)
      .toList();
});

/// محطات المطبخ: every KOT station and the printer its tickets go to.
final kitchensProvider = FutureProvider.autoDispose<({List<Kitchen> kitchens, List<BranchPrinter> printers})>(
  (ref) async {
    final services = ref.read(servicesProvider);
    final repo = PrintersRepository(services.api, KvCache(services.db));
    final kitchens = await repo.kitchens();
    final printers = await repo.printers(cached: true);
    return (kitchens: kitchens, printers: printers);
  },
);

final deliverySettingsProvider = FutureProvider.autoDispose<DeliverySettings?>(
  (ref) => DeliveryRepository(
    ref.read(servicesProvider).api,
    KvCache(ref.read(servicesProvider).db),
  ).settings(),
);

class OrderTypesSection extends ConsumerWidget {
  const OrderTypesSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final types = ref.watch(orderTypesProvider);
    final settings = ref.watch(taxSettingsProvider).value ?? TaxSettings.none;
    return types.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => EmptyState(message: 'تعذّر تحميل أنواع الطلبات: $error'),
      data: (list) => OrderTypesView(types: list, settings: settings),
    );
  }
}

class OrderTypesView extends StatelessWidget {
  const OrderTypesView({super.key, required this.types, this.settings = TaxSettings.none});

  final List<OrderType> types;

  /// When the tax settings are in hand, each type shows whether a service
  /// charge applies to it — the reason a manager opens this page.
  final TaxSettings settings;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return SingleChildScrollView(
      child: CardBox(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text('أنواع الطلبات', style: T.label.copyWith(color: p.t1)),
                const Spacer(),
                const StatusPill(label: 'تُعدّل من لوحة التحكم', tone: PillTone.neutral),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'هذه الأنواع تظهر على شاشة البيع، والرسوم المرتبطة بكل نوع تُحسب في الفاتورة.',
              style: T.tiny.copyWith(color: p.t4, fontSize: 11),
            ),
            const SizedBox(height: 6),
            if (types.isEmpty)
              const EmptyState(message: 'لا توجد أنواع طلبات على هذا الفرع.')
            else
              Column(
                children: [
                  for (final type in types)
                    _Hairline(
                      last: type == types.last,
                      child: Row(
                        children: [
                          Icon(Icons.receipt_long_outlined, size: 16, color: p.t4),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(type.name, style: T.small.copyWith(color: p.t1)),
                          ),
                          StatusPill(
                            label: _orderTypeCharge(settings, type.slug),
                            tone: _orderTypeCharge(settings, type.slug) == 'بدون رسوم'
                                ? PillTone.neutral
                                : PillTone.info,
                            height: 21,
                            fontSize: 10,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

String _orderTypeCharge(TaxSettings settings, String slug) {
  final charges = settings.charges.where((charge) => charge.orderTypes.contains(slug));
  if (charges.isEmpty) return 'بدون رسوم';
  return charges.map((charge) => charge.name).join(' · ');
}

class KitchensSection extends ConsumerWidget {
  const KitchensSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(kitchensProvider);
    return data.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => EmptyState(message: 'تعذّر تحميل محطات المطبخ: $error'),
      data: (value) => KitchensView(kitchens: value.kitchens, printers: value.printers),
    );
  }
}

class KitchensView extends StatelessWidget {
  const KitchensView({super.key, required this.kitchens, required this.printers});

  final List<Kitchen> kitchens;
  final List<BranchPrinter> printers;

  String? _printerName(int? id) {
    if (id == null) return null;
    for (final printer in printers) {
      if (printer.id == id) return printer.name;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return SingleChildScrollView(
      child: CardBox(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text('محطات المطبخ', style: T.label.copyWith(color: p.t1)),
                const Spacer(),
                const StatusPill(label: 'تُعدّل من لوحة التحكم', tone: PillTone.neutral),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'كل محطة تستلم تذاكرها على طابعة. بدون ربط، التذكرة تروح على الطابعة الافتراضية.',
              style: T.tiny.copyWith(color: p.t4, fontSize: 11),
            ),
            const SizedBox(height: 6),
            if (kitchens.isEmpty)
              const EmptyState(message: 'لا توجد محطات مطبخ على هذا الفرع.')
            else
              Column(
                children: [
                  for (final kitchen in kitchens)
                    _Hairline(
                      last: kitchen == kitchens.last,
                      child: Row(
                        children: [
                          Icon(Icons.soup_kitchen_outlined, size: 16, color: p.t4),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(kitchen.name, style: T.small.copyWith(color: p.t1)),
                          ),
                          if (kitchen.isDefault)
                            const StatusPill(
                              label: 'افتراضية',
                              tone: PillTone.info,
                              height: 21,
                              fontSize: 10,
                            ),
                          const SizedBox(width: 6),
                          StatusPill(
                            label: _printerName(kitchen.printerId) ?? 'بدون طابعة',
                            tone: _printerName(kitchen.printerId) == null ? PillTone.warn : PillTone.good,
                            height: 21,
                            fontSize: 10,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class DeliverySection extends ConsumerWidget {
  const DeliverySection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(deliverySettingsProvider);
    return settings.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => EmptyState(message: 'تعذّر تحميل إعدادات التوصيل: $error'),
      data: (value) => DeliveryFeesView(settings: value),
    );
  }
}

class DeliveryFeesView extends StatelessWidget {
  const DeliveryFeesView({super.key, required this.settings});

  final DeliverySettings? settings;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final value = settings;
    if (value == null) {
      return const EmptyState(message: 'التوصيل غير مفعّل على هذا الفرع.');
    }
    final feeLabel = switch (value.feeType) {
      'fixed' => 'رسم ثابت',
      'per_km' || 'distance' => 'حسب المسافة',
      'tier' || 'tiers' => 'شرائح مسافة',
      _ => value.feeType,
    };
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardBox(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Text('رسوم التوصيل', style: T.label.copyWith(color: p.t1)),
                    const Spacer(),
                    StatusPill(label: feeLabel, tone: PillTone.info),
                  ],
                ),
                const SizedBox(height: 4),
                Text('تُعدّل من لوحة التحكم، والكاشير يحصّلها كما هي.',
                    style: T.tiny.copyWith(color: p.t4, fontSize: 11)),
                const SizedBox(height: 6),
                _Hairline(child: _Fact(label: 'الرسم الثابت', amount: value.fixedFee)),
                _Hairline(child: _Fact(label: 'سعر الكيلومتر', amount: value.perDistanceRate)),
                if (value.freeOver != null)
                  _Hairline(child: _Fact(label: 'مجاني فوق', amount: value.freeOver!)),
                _Hairline(
                  last: true,
                  child: Row(
                    children: [
                      Text('الوحدة', style: T.small.copyWith(color: p.t4, fontSize: 12.5)),
                      const Spacer(),
                      Text(value.unit,
                          style: T.small.copyWith(color: p.t1, fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (value.tiers.isNotEmpty) ...[
            const SizedBox(height: 12),
            CardBox(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('شرائح المسافة', style: T.label.copyWith(color: p.t1)),
                  const SizedBox(height: 6),
                  for (final tier in value.tiers)
                    _Hairline(
                      last: tier == value.tiers.last,
                      child: Row(
                        children: [
                          Text('من ${tier.from} إلى ${tier.to} كم',
                              style: T.small.copyWith(color: p.t3, fontSize: 12.5)),
                          const Spacer(),
                          MoneyText(tier.fee,
                              style: T.small.copyWith(fontSize: 12.5, color: p.t1), symbol: true),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.amount});

  final String label;
  final Money amount;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Row(
      children: [
        Text(label, style: T.small.copyWith(color: p.t4, fontSize: 12.5)),
        const Spacer(),
        MoneyText(amount, style: T.small.copyWith(fontSize: 12.5, color: p.t1), symbol: true),
      ],
    );
  }
}

class _Hairline extends StatelessWidget {
  const _Hairline({required this.child, this.last = false});

  final Widget child;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: BoxDecoration(
        border: last ? null : Border(bottom: BorderSide(color: p.w06)),
      ),
      child: child,
    );
  }
}
