import 'package:flutter/material.dart';

import '../../../core/arabic_date.dart';
import '../../../core/money.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../../orders/domain/models.dart';

/// The order as a working sheet: what was ordered on one side, and on the other
/// the state the server says it is in, the only actions that state allows, the
/// kitchen tickets, and the account.
///
/// Every button comes from `money_allowed_next` / `service_allowed_next`. This
/// file never decides a transition and never computes money: totals are
/// `cart.summary`, and the paid amount is the server's.
class OrderDetailView extends StatelessWidget {
  const OrderDetailView({
    super.key,
    required this.order,
    this.onServiceAction,
    this.onMoneyAction,
    this.onPay,
    this.onSendKot,
    this.onCancel,
    this.busy = false,
    this.note,
    this.noteIsError = false,
    this.offline = false,
  });

  final PosOrder order;
  final void Function(String action)? onServiceAction;
  final void Function(String action)? onMoneyAction;
  final VoidCallback? onPay;
  final VoidCallback? onSendKot;

  /// Shown only while the server still allows it (`money_allowed_next`).
  final VoidCallback? onCancel;
  final bool busy;
  final String? note;
  final bool noteIsError;
  final bool offline;

  /// The common dine-in path, in order. The stepper only draws when the
  /// server's own status sits on it, so it never shows a made-up position.
  static const _servicePath = <String>[
    'placed',
    'confirmed',
    'preparing',
    'food_ready',
    'served',
    'completed',
  ];

  static const _serviceLabels = <String, String>{
    'preparing': 'ابدأ التحضير',
    'food_ready': 'الطلب جاهز',
    'ready_for_pickup': 'جاهز للاستلام',
    'picked_up': 'تم الاستلام',
    'out_for_delivery': 'خرج للتوصيل',
    'reached_destination': 'وصل',
    'served': 'تم التقديم',
    'delivered': 'تم التوصيل',
    'completed': 'إغلاق الطلب',
  };

  static const _moneyLabels = <String, String>{
    'billed': 'إصدار الفاتورة',
    'payment_due': 'تحصيل عند الاستلام',
  };

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: _items(p)),
        const SizedBox(width: 12),
        SizedBox(width: 402, child: _panel(p)),
      ],
    );
  }

  Widget _chip(Palette p, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(R.pill),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: T.tiny.copyWith(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _tile(Palette p, String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: BorderRadius.circular(R.tile),
          border: Border.all(color: p.w06),
        ),
        child: Column(
          children: [
            Text(label, style: T.tiny.copyWith(color: p.t4, fontSize: 10)),
            const SizedBox(height: 3),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: T.small.copyWith(
                color: p.t1,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _panel(Palette p) {
    final moneyActions = [
      for (final action in order.moneyAllowedNext)
        if (_moneyLabels.containsKey(action)) action,
    ];
    final serviceActions = [
      if (onServiceAction != null)
        for (final action in order.serviceAllowedNext)
          if (_serviceLabels.containsKey(action)) action,
    ];
    final canCancel = onServiceAction != null &&
        (order.serviceAllowedNext.contains('cancelled') ||
            order.serviceAllowedNext.contains('canceled'));
    final primary = serviceActions.isEmpty ? null : serviceActions.first;
    final rest = serviceActions.skip(1).toList();
    final moneyStatusColor = switch (order.moneyStatus) {
      'paid' => const Color(0xFF1F7A50),
      'canceled' || 'cancelled' => const Color(0xFFC7401F),
      'payment_due' || 'partially_paid' => Palette.accent,
      _ => p.t3,
    };
    final serviceIndex = _servicePath.indexOf(order.serviceStatus);

    return CardBox(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    order.displayNumber,
                    style: T.h1.copyWith(color: p.t1, fontSize: 26),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${order.orderTypeName ?? 'طلب'}'
                    '${order.cashierName == null ? '' : ' · ${order.cashierName}'}'
                    '${order.createdAt == null ? '' : ' · ${_clock(order.createdAt!)}'}',
                    style: T.tiny.copyWith(color: p.t4, fontSize: 11),
                  ),
                ],
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _chip(p, order.moneyStatusLabel, moneyStatusColor),
                  const SizedBox(height: 5),
                  _chip(p, order.serviceStatusLabel, Palette.accent),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              // A dash in a slot reads as missing data. Without a table the
              // slot carries the order type instead.
              if (order.tableName != null) ...[
                _tile(p, 'الطاولة', order.tableName!),
                const SizedBox(width: 8),
              ] else ...[
                _tile(p, 'نوع الطلب', order.orderTypeName ?? 'طلب'),
                const SizedBox(width: 8),
              ],
              _tile(p, 'الأفراد', '${order.pax}'),
              const SizedBox(width: 8),
              _tile(p, 'الأصناف', '${order.items.length}'),
            ],
          ),
          if (serviceIndex >= 0) ...[
            const SizedBox(height: 12),
            _stepper(p, serviceIndex),
          ],
          const SizedBox(height: 12),
          if (primary != null)
            PrimaryButton(
              label: busy ? 'جارٍ التنفيذ…' : _serviceLabels[primary]!,
              height: 50,
              fontSize: 14,
              color: Palette.accent,
              foreground: const Color(0xFF0A0A0B),
              onTap: busy ? null : () => onServiceAction?.call(primary),
            ),
          if (rest.isNotEmpty) ...[
            const SizedBox(height: 8),
            // Secondary steps stay small: one loud action, the rest compact.
            Wrap(
              spacing: 6,
              runSpacing: 6,
              alignment: WrapAlignment.end,
              children: [
                for (final action in rest.take(2))
                  SizedBox(
                    width: 128,
                    child: SoftButton(
                      label: _serviceLabels[action]!,
                      height: 40,
                      fontSize: 11.5,
                      onTap: busy ? null : () => onServiceAction?.call(action),
                    ),
                  ),
              ],
            ),
          ],
          if (canCancel) ...[
            const SizedBox(height: 6),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: GhostButton(
                label: 'إلغاء الطلب',
                height: 40,
                onTap: busy
                    ? null
                    : () => onServiceAction?.call(
                        order.serviceAllowedNext.contains('cancelled')
                            ? 'cancelled'
                            : 'canceled',
                      ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          SectionLabel('تذاكر المطبخ'),
          const SizedBox(height: 6),
          if (order.kotIds.isEmpty)
            Text(
              'لا تذاكر بعد.',
              style: T.tiny.copyWith(color: p.t4, fontSize: 11),
            )
          else
            for (final id in order.kotIds)
              Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: p.card,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: p.w06),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.soup_kitchen_outlined, size: 14, color: p.t4),
                      const SizedBox(width: 7),
                      Text(
                        'تذكرة #$id',
                        style: T.small.copyWith(
                          color: p.t2,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'في المطبخ',
                        style: T.tiny.copyWith(
                          color: Palette.accent,
                          fontSize: 10.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          if (onSendKot != null && order.kotIds.isEmpty) ...[
            const SizedBox(height: 4),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: SoftButton(
                label: 'إرسال إلى المطبخ',
                height: 44,
                fontSize: 12.5,
                onTap: busy ? null : onSendKot,
              ),
            ),
          ],
          const Spacer(),
          _account(p, moneyActions, hasServiceAction: primary != null),
        ],
      ),
    );
  }

  /// How far along the service path the order is, as one bar and one label.
  /// A dot row reads backwards in RTL, so the bar carries the progress instead.
  Widget _stepper(Palette p, int index) {
    final ratio = (index + 1) / _servicePath.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, box) => Stack(
            children: [
              Container(
                height: 5,
                width: box.maxWidth,
                decoration: BoxDecoration(
                  color: p.w06,
                  borderRadius: BorderRadius.circular(R.pill),
                ),
              ),
              Container(
                height: 5,
                width: box.maxWidth * ratio,
                decoration: BoxDecoration(
                  color: Palette.accent,
                  borderRadius: BorderRadius.circular(R.pill),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Text(
              'الخطوة ${index + 1} من ${_servicePath.length}',
              style: T.tiny.copyWith(color: p.t4, fontSize: 10),
            ),
            const Spacer(),
            Text(
              order.serviceStatusLabel,
              style: T.tiny.copyWith(
                color: Palette.accent,
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _account(
    Palette p,
    List<String> moneyActions, {
    required bool hasServiceAction,
  }) {
    final rows = <(String, Money?)>[
      ('المجموع', order.subTotal),
      if ((order.discount?.minor ?? 0) > 0) ('الخصم', order.discount),
      if ((order.taxTotal?.minor ?? 0) > 0) ('الضريبة', order.taxTotal),
      if ((order.chargesTotal?.minor ?? 0) > 0) ('الخدمة', order.chargesTotal),
      if ((order.deliveryFee?.minor ?? 0) > 0) ('التوصيل', order.deliveryFee),
    ];

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(R.card),
        border: Border.all(color: p.w06),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final row in rows)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  Text(
                    row.$1,
                    style: T.tiny.copyWith(color: p.t4, fontSize: 11),
                  ),
                  const Spacer(),
                  MoneyText(
                    row.$2 ?? Money.zero,
                    symbol: true,
                    style: T.tiny.copyWith(color: p.t3, fontSize: 11.5),
                  ),
                ],
              ),
            ),
          Container(height: 1, color: p.w06),
          const SizedBox(height: 6),
          Row(
            children: [
              Text(
                'الإجمالي',
                style: T.small.copyWith(
                  color: p.t1,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              // One currency across the app: the figures are formatted here,
              // never taken from a per-endpoint display label.
              MoneyText(
                order.grandTotal ?? order.total,
                symbol: true,
                style: T.money.copyWith(color: p.t1, fontSize: 20),
              ),
            ],
          ),
          if ((order.amountPaid.minor) > 0) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                Text(
                  'المدفوع',
                  style: T.tiny.copyWith(color: p.t4, fontSize: 11),
                ),
                const Spacer(),
                MoneyText(
                  order.amountPaid,
                  symbol: true,
                  style: T.tiny.copyWith(
                    color: const Color(0xFF1F7A50),
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ],
          if (onPay != null) ...[
            const SizedBox(height: 8),
            // One accent action per screen: the service step above owns it, so
            // money is a quiet button unless nothing else is actionable.
            SoftButton(
              expand: true,
              active: !hasServiceAction,
              label: busy
                  ? 'جارٍ التنفيذ…'
                  : (moneyActions.isEmpty
                        ? 'تحصيل'
                        : _moneyLabels[moneyActions.first]!),
              height: 48,
              fontSize: 13.5,
              onTap: busy
                  ? null
                  : () {
                      if (moneyActions.isEmpty) {
                        onPay?.call();
                      } else if (moneyActions.first == 'billed') {
                        onMoneyAction?.call('billed');
                      } else {
                        onPay?.call();
                      }
                    },
            ),
          ],
          if (onCancel != null && order.canMoney('canceled')) ...[
            const SizedBox(height: 6),
            SoftButton(
              expand: true,
              label: 'إلغاء الطلب',
              height: 42,
              fontSize: 12.5,
              onTap: busy ? null : onCancel,
            ),
          ],
          if (note != null) ...[
            const SizedBox(height: 8),
            Text(
              note!,
              style: T.tiny.copyWith(
                color: noteIsError ? const Color(0xFFC7401F) : p.t3,
                fontSize: 11,
                height: 1.4,
              ),
            ),
          ],
          if (offline) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(Icons.cloud_off, size: 13, color: p.t4),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'محفوظ على الجهاز، وسيُرفع عند عودة الاتصال.',
                    style: T.tiny.copyWith(color: p.t4, fontSize: 10.5),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _items(Palette p) {
    return CardBox(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text('أصناف الطلب', style: T.h3.copyWith(color: p.t1)),
              const SizedBox(width: 8),
              Text(
                '${order.items.length} صنف',
                style: T.tiny.copyWith(color: p.t4, fontSize: 10.5),
              ),
              const Spacer(),
              if (order.tableName != null)
                Text(
                  'طاولة ${order.tableName}',
                  style: T.tiny.copyWith(color: p.t4, fontSize: 11),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: order.items.isEmpty
                ? const EmptyState(
                    message: 'لا أصناف في الطلب.',
                    icon: Icons.receipt_long_outlined,
                  )
                : ListView.separated(
                    padding: EdgeInsets.zero,
                    itemCount: order.items.length,
                    separatorBuilder: (context, index) =>
                        Container(height: 1, color: p.w04),
                    itemBuilder: (context, index) {
                      final line = order.items[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        child: Row(
                          children: [
                            Container(
                              width: 26,
                              height: 26,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: p.w04,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '${line.quantity}',
                                style: T.tiny.copyWith(
                                  color: p.t2,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    line.name,
                                    style: T.small.copyWith(
                                      color: p.t1,
                                      fontSize: 13,
                                    ),
                                  ),
                                  if (line.variationName != null ||
                                      line.modifiers.isNotEmpty)
                                    Text(
                                      [
                                        if (line.variationName != null)
                                          line.variationName!,
                                        ...line.modifiers,
                                      ].join(' · '),
                                      style: T.tiny.copyWith(
                                        color: p.t4,
                                        fontSize: 10.5,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Text(
                              line.price.format(),
                              style: T.tiny.copyWith(color: p.t4, fontSize: 11),
                            ),
                            const SizedBox(width: 14),
                            SizedBox(
                              width: 78,
                              child: Align(
                                alignment: AlignmentDirectional.centerEnd,
                                child: MoneyText(
                                  line.total,
                                  symbol: true,
                                  style: T.small.copyWith(
                                    color: p.t1,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  static String _clock(DateTime value) {
    final local = value.toLocal();
    final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final minute = local.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}

/// The date line the sheet uses above the order number.
String orderDayLabel(DateTime at) => ArabicDate.longDate(at.toLocal());
