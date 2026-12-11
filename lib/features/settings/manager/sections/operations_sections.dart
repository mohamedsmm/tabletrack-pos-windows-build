import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers.dart';
import '../../../../core/db/kv_cache.dart';
import '../../../../core/json.dart';
import '../../../../core/money.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/ui/widgets.dart';
import '../../../delivery/data/delivery_repository.dart';
import '../../data/local_catalog_settings.dart';
import '../../../printers/data/local_printers.dart';
import '../../../delivery/data/local_delivery_settings.dart';
import '../../../delivery/domain/models.dart';
import '../../../orders/domain/models.dart';
import '../../../printers/data/printers_repository.dart';
import '../../../receipt/data/local_receipt_settings.dart';
import '../../../printers/domain/models.dart';
import '../../../taxes/domain/order_pricing.dart';
import '../../../taxes/domain/models.dart';
import 'taxes_section.dart';

/// أنواع الطلبات: the list the sale screen offers. The dashboard owns it, so
/// this page reports it and the manager can see what the till will offer.
/// أنواع الطلبات من جدول الجهاز، ويُحدَّث من السيرفر لما يرد.
final orderTypesProvider = FutureProvider.autoDispose<List<OrderType>>((
  ref,
) async {
  final services = ref.read(servicesProvider);
  return LocalCatalogSettings(services.db, services.api).orderTypes();
});

/// محطات المطبخ: every KOT station and the printer its tickets go to.
final kitchensProvider =
    FutureProvider.autoDispose<
      ({List<Kitchen> kitchens, List<BranchPrinter> printers})
    >((ref) async {
      final services = ref.read(servicesProvider);
      final kitchens = await LocalCatalogSettings(services.db, services.api).kitchens();
      final printers = await LocalPrinters(services.db, services.api).printers(cached: true);
      return (kitchens: kitchens, printers: printers);
    });

final deliverySettingsProvider = FutureProvider.autoDispose<DeliverySettings?>(
  (ref) {
    final services = ref.read(servicesProvider);
    return LocalDeliverySettings(services.db, services.api).load();
  },
);

class OrderTypesSection extends ConsumerWidget {
  const OrderTypesSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final types = ref.watch(orderTypesProvider);
    final settings = ref.watch(taxSettingsProvider).value ?? TaxSettings.none;
    return types.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) =>
          EmptyState(message: 'تعذّر تحميل أنواع الطلبات: $error'),
      data: (list) => OrderTypesView(types: list, settings: settings),
    );
  }
}

class OrderTypesView extends StatelessWidget {
  const OrderTypesView({
    super.key,
    required this.types,
    this.settings = TaxSettings.none,
  });

  final List<OrderType> types;

  /// When the tax settings are in hand, each type shows whether a service
  /// charge applies to it and the side panel prices an example bill for it.
  final TaxSettings settings;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final charged = types
        .where((type) => _orderTypeCharge(settings, type.slug) != 'بدون رسوم')
        .toList();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: SingleChildScrollView(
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
                          Text(
                            'أنواع الطلبات',
                            style: T.label.copyWith(color: p.t1),
                          ),
                          const SizedBox(width: 8),
                          StatusPill(
                            label: '${types.length}',
                            tone: PillTone.neutral,
                            height: 21,
                            fontSize: 10,
                          ),
                          const Spacer(),
                          const StatusPill(
                            label: 'تُعدّل من لوحة التحكم',
                            tone: PillTone.neutral,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'هذه الأنواع تظهر على شاشة البيع، والرسوم المرتبطة بكل نوع تُحسب في الفاتورة.',
                        style: T.tiny.copyWith(color: p.t4, fontSize: 11),
                      ),
                      const SizedBox(height: 6),
                      if (types.isEmpty)
                        const EmptyState(
                          message: 'لا توجد أنواع طلبات على هذا الفرع.',
                        )
                      else
                        Column(
                          children: [
                            for (final type in types)
                              _Hairline(
                                last: type == types.last,
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.receipt_long_outlined,
                                      size: 16,
                                      color: p.t4,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        type.name,
                                        style: T.small.copyWith(color: p.t1),
                                      ),
                                    ),
                                    StatusPill(
                                      label: _orderTypeCharge(
                                        settings,
                                        type.slug,
                                      ),
                                      tone:
                                          _orderTypeCharge(
                                                settings,
                                                type.slug,
                                              ) ==
                                              'بدون رسوم'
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
                const SizedBox(height: 12),
                CardBox(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Text(
                            'الرسوم على الأنواع',
                            style: T.label.copyWith(color: p.t1),
                          ),
                          const Spacer(),
                          StatusPill(
                            label:
                                '${charged.length} من ${types.length} عليها رسوم',
                            tone: charged.isEmpty
                                ? PillTone.neutral
                                : PillTone.info,
                            height: 21,
                            fontSize: 10,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      if (settings.charges.isEmpty)
                        Text(
                          'لا توجد رسوم خدمة على هذا الفرع، فكل الأنواع تُحسب بدون رسوم.',
                          style: T.small.copyWith(color: p.t4, fontSize: 12),
                        )
                      else
                        for (final charge in settings.charges)
                          _Hairline(
                            last: charge == settings.charges.last,
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        charge.name,
                                        style: T.small.copyWith(color: p.t1),
                                      ),
                                      Text(
                                        charge.orderTypes.isEmpty
                                            ? 'كل أنواع الطلبات'
                                            : charge.orderTypes
                                                  .map(_orderTypeLabel)
                                                  .join(' · '),
                                        style: T.tiny.copyWith(
                                          color: p.t5,
                                          fontSize: 10.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Num(
                                  charge.type == 'percent'
                                      ? '${charge.value}%'
                                      : Money((charge.value * 100).round())
                                            .format(withSymbol: true),
                                  style: T.money.copyWith(
                                    fontSize: 14,
                                    color: p.t2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 320,
          child: _ExampleBillCard(settings: settings, types: types),
        ),
      ],
    );
  }
}

/// A bill of 250.00 priced twice — once for the first charged order type, once
/// for an uncharged one — with the same `priceOrder` the till uses. Labelled as
/// an example so nobody reads it as a real sale.
class _ExampleBillCard extends StatelessWidget {
  const _ExampleBillCard({required this.settings, required this.types});

  final TaxSettings settings;
  final List<OrderType> types;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    const subtotal = Money(25000);
    final chargedType = types.firstWhere(
      (type) => _orderTypeCharge(settings, type.slug) != 'بدون رسوم',
      orElse: () => const OrderType(id: 0, slug: '', name: '—'),
    );
    final plainType = types.firstWhere(
      (type) => _orderTypeCharge(settings, type.slug) == 'بدون رسوم',
      orElse: () => const OrderType(id: 0, slug: '', name: '—'),
    );
    final chargedPrice = priceOrder(
      settings,
      subtotal: subtotal,
      discount: Money.zero,
      orderType: chargedType.slug,
    );
    final plainPrice = priceOrder(
      settings,
      subtotal: subtotal,
      discount: Money.zero,
      orderType: plainType.slug,
    );
    return CardBox(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.receipt_long_outlined, size: 17, color: p.t3),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'مثال على فاتورة',
                  style: T.label.copyWith(color: p.t1),
                ),
              ),
              const StatusPill(
                label: 'مثال',
                tone: PillTone.neutral,
                height: 21,
                fontSize: 10,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'نفس الطلب 250.00 على نوعين مختلفين، بالحساب الذي يستخدمه الكاشير.',
            style: T.tiny.copyWith(color: p.t4, fontSize: 11),
          ),
          const SizedBox(height: 12),
          if (chargedType.slug.isNotEmpty) ...[
            _BillLine(
              label: '${chargedType.name} · رسوم',
              amount: chargedPrice.charges,
            ),
            _BillLine(label: 'الضريبة', amount: chargedPrice.tax),
            Row(
              children: [
                Text(
                  'إجمالي ${chargedType.name}',
                  style: T.small.copyWith(color: p.t1),
                ),
                const Spacer(),
                MoneyText(
                  chargedPrice.total,
                  style: T.money.copyWith(fontSize: 16, color: p.t1),
                  symbol: true,
                ),
              ],
            ),
            const Divider(height: 20),
          ],
          if (plainType.slug.isNotEmpty) ...[
            _BillLine(
              label: '${plainType.name} · بدون رسوم',
              amount: plainPrice.charges,
            ),
            _BillLine(label: 'الضريبة', amount: plainPrice.tax),
            Row(
              children: [
                Text(
                  'إجمالي ${plainType.name}',
                  style: T.small.copyWith(color: p.t1),
                ),
                const Spacer(),
                MoneyText(
                  plainPrice.total,
                  style: T.money.copyWith(fontSize: 16, color: p.t1),
                  symbol: true,
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: p.w04,
              borderRadius: BorderRadius.circular(R.field),
            ),
            child: Text(
              'الفرق بين النوعين هو رسوم الخدمة، وتُحسب قبل الضريبة لأن الرسوم داخلة في وعاء الضريبة.',
              style: T.tiny.copyWith(color: p.t4, fontSize: 11, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _BillLine extends StatelessWidget {
  const _BillLine({required this.label, required this.amount});

  final String label;
  final Money amount;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: T.small.copyWith(color: p.t3, fontSize: 12.5),
            ),
          ),
          MoneyText(
            amount,
            style: T.small.copyWith(fontSize: 12.5, color: p.t2),
          ),
        ],
      ),
    );
  }
}

String _orderTypeLabel(String key) => switch (key) {
  'takeaway' => 'تيك أواي',
  'dine_in' || 'dinein' => 'صالة',
  'delivery' => 'توصيل',
  'pickup' => 'استلام',
  _ => key,
};

String _orderTypeCharge(TaxSettings settings, String slug) {
  final charges = settings.charges.where(
    (charge) => charge.orderTypes.contains(slug),
  );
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
      error: (error, _) =>
          EmptyState(message: 'تعذّر تحميل محطات المطبخ: $error'),
      data: (value) =>
          KitchensView(kitchens: value.kitchens, printers: value.printers),
    );
  }
}

class KitchensView extends StatelessWidget {
  const KitchensView({
    super.key,
    required this.kitchens,
    required this.printers,
  });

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
    final unbound = kitchens
        .where((kitchen) => _printerName(kitchen.printerId) == null)
        .toList();
    final fallback = printers
        .where((printer) => printer.isDefault)
        .map((printer) => printer.name)
        .join(' · ');
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: SingleChildScrollView(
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
                          Text(
                            'محطات المطبخ',
                            style: T.label.copyWith(color: p.t1),
                          ),
                          const SizedBox(width: 8),
                          StatusPill(
                            label: '${kitchens.length}',
                            tone: PillTone.neutral,
                            height: 21,
                            fontSize: 10,
                          ),
                          const Spacer(),
                          const StatusPill(
                            label: 'تُعدّل من لوحة التحكم',
                            tone: PillTone.neutral,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'كل محطة تستلم تذاكرها على طابعة. بدون ربط، التذكرة تروح على الطابعة الافتراضية.',
                        style: T.tiny.copyWith(color: p.t4, fontSize: 11),
                      ),
                      const SizedBox(height: 6),
                      if (kitchens.isEmpty)
                        const EmptyState(
                          message: 'لا توجد محطات مطبخ على هذا الفرع.',
                        )
                      else
                        Column(
                          children: [
                            for (final kitchen in kitchens)
                              _Hairline(
                                last: kitchen == kitchens.last,
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.soup_kitchen_outlined,
                                      size: 16,
                                      color: p.t4,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        kitchen.name,
                                        style: T.small.copyWith(color: p.t1),
                                      ),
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
                                      label:
                                          _printerName(kitchen.printerId) ??
                                          'بدون طابعة',
                                      tone:
                                          _printerName(kitchen.printerId) ==
                                              null
                                          ? PillTone.warn
                                          : PillTone.good,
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
                const SizedBox(height: 12),
                CardBox(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Text(
                            'الطابعات في الفرع',
                            style: T.label.copyWith(color: p.t1),
                          ),
                          const Spacer(),
                          StatusPill(
                            label: '${printers.length}',
                            tone: PillTone.neutral,
                            height: 21,
                            fontSize: 10,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      if (printers.isEmpty)
                        const EmptyState(
                          message: 'لا توجد طابعات مسجّلة على هذا الفرع.',
                        )
                      else
                        for (final printer in printers)
                          _Hairline(
                            last: printer == printers.last,
                            child: Row(
                              children: [
                                Icon(
                                  Icons.print_outlined,
                                  size: 16,
                                  color: p.t4,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    printer.name,
                                    style: T.small.copyWith(color: p.t1),
                                  ),
                                ),
                                if (printer.isDefault)
                                  const StatusPill(
                                    label: 'افتراضية',
                                    tone: PillTone.info,
                                    height: 21,
                                    fontSize: 10,
                                  ),
                                const SizedBox(width: 6),
                                StatusPill(
                                  label: printer.isActive
                                      ? 'متصلة'
                                      : 'غير متصلة',
                                  tone: printer.isActive
                                      ? PillTone.good
                                      : PillTone.bad,
                                  height: 21,
                                  fontSize: 10,
                                ),
                              ],
                            ),
                          ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 320,
          child: CardBox(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.report_gmailerrorred_outlined,
                      size: 17,
                      color: p.t3,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'محطات بدون طابعة',
                        style: T.label.copyWith(color: p.t1),
                      ),
                    ),
                    StatusPill(
                      label: '${unbound.length}',
                      tone: unbound.isEmpty ? PillTone.good : PillTone.warn,
                      height: 21,
                      fontSize: 10,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (unbound.isEmpty)
                  Text(
                    'كل محطة مربوطة بطابعة، فمفيش تذكرة هتضيع.',
                    style: T.small.copyWith(color: p.t4, fontSize: 12),
                  )
                else ...[
                  for (final kitchen in unbound)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            margin: const EdgeInsets.only(left: 8),
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(0xFFB45309),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              kitchen.name,
                              style: T.small.copyWith(color: p.t2),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: p.w04,
                      borderRadius: BorderRadius.circular(R.field),
                    ),
                    child: Text(
                      fallback.isEmpty
                          ? 'ومفيش طابعة افتراضية محددة، فتذاكر المحطات دي مش هتتطبع خالص.'
                          : 'تذاكر المحطات دي هتتطبع على الطابعة الافتراضية: $fallback. لو الطابعة دي في مكان بعيد عن المحطة، الشيف مش هيشوف التذكرة في وقته.',
                      style: T.tiny.copyWith(
                        color: p.t4,
                        fontSize: 11,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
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
      error: (error, _) =>
          EmptyState(message: 'تعذّر تحميل إعدادات التوصيل: $error'),
      data: (value) => DeliveryFeesView(settings: value),
    );
  }
}

class DeliveryFeesView extends StatelessWidget {
  const DeliveryFeesView({super.key, required this.settings});

  final DeliverySettings? settings;

  /// The fee the till would charge at [km], by the branch's own rule: the
  /// distance tiers when it has them, otherwise the per-km rate.
  Money _feeFor(DeliverySettings value, num km) {
    if (value.tiers.isNotEmpty) {
      for (final tier in value.tiers) {
        if (km >= tier.from && km <= tier.to) return tier.fee;
      }
      return value.tiers.last.fee;
    }
    if (value.feeType == 'fixed') return value.fixedFee;
    return value.fixedFee + Money((value.perDistanceRate.minor * km).round());
  }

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
    const samples = <num>[2, 5, 9];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: SingleChildScrollView(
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
                          Text(
                            'رسوم التوصيل',
                            style: T.label.copyWith(color: p.t1),
                          ),
                          const Spacer(),
                          StatusPill(label: feeLabel, tone: PillTone.info),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'تُعدّل من لوحة التحكم، والكاشير يحصّلها كما هي.',
                        style: T.tiny.copyWith(color: p.t4, fontSize: 11),
                      ),
                      const SizedBox(height: 6),
                      _Hairline(
                        child: _Fact(
                          label: 'الرسم الثابت',
                          amount: value.fixedFee,
                        ),
                      ),
                      _Hairline(
                        child: _Fact(
                          label: 'سعر الكيلومتر',
                          amount: value.perDistanceRate,
                        ),
                      ),
                      if (value.freeOver != null)
                        _Hairline(
                          child: _Fact(
                            label: 'مجاني فوق',
                            amount: value.freeOver!,
                          ),
                        ),
                      _Hairline(
                        last: true,
                        child: Row(
                          children: [
                            Text(
                              'الوحدة',
                              style: T.small.copyWith(
                                color: p.t4,
                                fontSize: 12.5,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              value.unit,
                              style: T.small.copyWith(
                                color: p.t1,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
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
                        Row(
                          children: [
                            Text(
                              'شرائح المسافة',
                              style: T.label.copyWith(color: p.t1),
                            ),
                            const Spacer(),
                            StatusPill(
                              label: '${value.tiers.length}',
                              tone: PillTone.neutral,
                              height: 21,
                              fontSize: 10,
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        for (final tier in value.tiers)
                          _Hairline(
                            last: tier == value.tiers.last,
                            child: Row(
                              children: [
                                Text(
                                  'من ${tier.from} إلى ${tier.to} كم',
                                  style: T.small.copyWith(
                                    color: p.t3,
                                    fontSize: 12.5,
                                  ),
                                ),
                                const Spacer(),
                                MoneyText(
                                  tier.fee,
                                  style: T.small.copyWith(
                                    fontSize: 12.5,
                                    color: p.t1,
                                  ),
                                  symbol: true,
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 320,
          child: CardBox(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(Icons.route_outlined, size: 17, color: p.t3),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'الرسم على مسافات',
                        style: T.label.copyWith(color: p.t1),
                      ),
                    ),
                    const StatusPill(
                      label: 'مثال',
                      tone: PillTone.neutral,
                      height: 21,
                      fontSize: 10,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'بالحساب المخزّن على الفرع، بدون أي إضافات.',
                  style: T.tiny.copyWith(color: p.t4, fontSize: 11),
                ),
                const SizedBox(height: 10),
                for (final km in samples)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: p.w05,
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: Num(
                            '$km',
                            style: T.small.copyWith(color: p.t2, fontSize: 12),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '$km كم',
                            style: T.small.copyWith(
                              color: p.t3,
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                        MoneyText(
                          _feeFor(value, km),
                          style: T.money.copyWith(fontSize: 15, color: p.t1),
                          symbol: true,
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: p.w04,
                    borderRadius: BorderRadius.circular(R.field),
                  ),
                  child: Text(
                    value.freeOver == null
                        ? 'التوصيل مدفوع دائمًا على هذا الفرع.'
                        : 'التوصيل مجاني فوق ${value.freeOver!.format(withSymbol: true)}، والكاشير يخصم الرسم تلقائيًا عند تجاوز الإجمالي.',
                    style: T.tiny.copyWith(
                      color: p.t4,
                      fontSize: 11,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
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
        MoneyText(
          amount,
          style: T.small.copyWith(fontSize: 12.5, color: p.t1),
          symbol: true,
        ),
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

/// إعدادات الإيصال: what the printed bill shows. Read-only because the route
/// the app calls for it is a read; the dashboard owns the record.
final receiptOptionsProvider = FutureProvider.autoDispose<ReceiptOptions>((
  ref,
) {
  final services = ref.read(servicesProvider);
  return PrintersRepository(
    services.api,
    KvCache(services.db),
  ).receiptOptions();
});

/// إعدادات الإيصال من جدول الجهاز: القيمة المعروضة هي المحفوظة محليًا،
/// وما لم يُرفع بيظهر تحتها.
typedef LocalReceipt = ({ReceiptOptions options, int pending, String? error});

final localReceiptProvider = FutureProvider.autoDispose<LocalReceipt>((
  ref,
) async {
  final services = ref.read(servicesProvider);
  final local = LocalReceiptSettings(services.db, services.api);
  try {
    final options = await local.load();
    return (
      options: options,
      pending: await local.pendingCount(),
      error: await local.lastError(),
    );
  } catch (_) {
    // نسخة بلا قاعدة بيانات محلية تقرأ من السيرفر كما كان.
    final options = await PrintersRepository(
      services.api,
      KvCache(services.db),
    ).receiptOptions();
    return (options: options, pending: 0, error: null);
  }
});

class ReceiptSection extends ConsumerWidget {
  const ReceiptSection({super.key});

  Future<void> _toggle(WidgetRef ref, String key, bool value) async {
    final services = ref.read(servicesProvider);
    final local = LocalReceiptSettings(services.db, services.api);
    final notice = ref.read(noticeProvider.notifier);
    try {
      await local.save(
        showCustomer: key == 'customer' ? value : null,
        showTable: key == 'table' ? value : null,
        showPayments: key == 'payments' ? value : null,
      );
      notice.show('تم الحفظ على الجهاز.', isSuccess: true);
    } catch (error) {
      notice.show('تعذّر الحفظ: $error', isError: true);
    }
    ref.invalidate(localReceiptProvider);
    ref.invalidate(receiptOptionsProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final options = ref.watch(localReceiptProvider);
    return options.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) =>
          EmptyState(message: 'تعذّر تحميل إعدادات الإيصال: $error'),
      data: (value) => ReceiptOptionsView(
        options: value.options,
        pending: value.pending,
        syncError: value.error,
        onToggle: (key, on) => _toggle(ref, key, on),
      ),
    );
  }
}

class ReceiptOptionsView extends StatelessWidget {
  const ReceiptOptionsView({
    super.key,
    required this.options,
    this.onToggle,
    this.pending = 0,
    this.syncError,
  });

  final ReceiptOptions options;

  /// مفتاح الصف ('customer' | 'table' | 'payments') والحالة الجديدة.
  final void Function(String key, bool on)? onToggle;
  final int pending;
  final String? syncError;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final rows = <({String key, String label, String hint, bool on})>[
      (
        key: 'customer',
        label: 'اسم العميل',
        hint: 'يُطبع على الإيصال إذا كان الطلب باسم عميل',
        on: options.showCustomer,
      ),
      (
        key: 'table',
        label: 'رقم الطاولة',
        hint: 'يظهر على إيصال الصالة',
        on: options.showTable,
      ),
      (
        key: 'payments',
        label: 'طرق الدفع',
        hint: 'تفصيل المدفوع والباقي أسفل الإيصال',
        on: options.showPayments,
      ),
    ];
    // عمود واحد بعرض محدود تحت العنوان، نفس قاعدة بقية الأقسام.
    return Align(
      alignment: AlignmentDirectional.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: SingleChildScrollView(
          child: CardBox(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Text(
                      'ما يظهر على الإيصال',
                      style: T.label.copyWith(color: p.t1),
                    ),
                    const Spacer(),
                    if (pending > 0 || syncError != null)
                      StatusPill(
                        label: syncError != null
                            ? 'لم تُزامن'
                            : 'بانتظار المزامنة',
                        tone: syncError != null ? PillTone.bad : PillTone.warn,
                        dot: true,
                        height: 22,
                        fontSize: 10.5,
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  syncError != null
                      ? 'محفوظة على هذا الجهاز. رفض السيرفر: $syncError'
                      : 'الطابعة تطبع الإيصال بما هو مفعّل هنا، والحفظ على الجهاز ثم يُرفع مع المزامنة.',
                  style: T.tiny.copyWith(color: p.t4, fontSize: 11),
                ),
                const SizedBox(height: 6),
                for (final row in rows)
                  _Hairline(
                    last: row == rows.last,
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                row.label,
                                style: T.small.copyWith(color: p.t1),
                              ),
                              Text(
                                row.hint,
                                style: T.tiny.copyWith(
                                  color: p.t5,
                                  fontSize: 10.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (onToggle == null)
                          StatusPill(
                            label: row.on ? 'يظهر' : 'لا يظهر',
                            tone: row.on ? PillTone.good : PillTone.neutral,
                            height: 21,
                            fontSize: 10,
                          )
                        else
                          PosSwitch(
                            value: row.on,
                            onChanged: (value) => onToggle!(row.key, value),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
