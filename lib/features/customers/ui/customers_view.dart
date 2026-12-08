import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/json.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../domain/models.dart';

class CustomersView extends StatelessWidget {
  const CustomersView({
    super.key,
    required this.customers,
    required this.search,
    required this.onQuery,
    required this.onSort,
    required this.onRefresh,
    this.loading = false,
    this.error,
  });

  final List<Customer> customers;
  final CustomersSearch search;
  final ValueChanged<String> onQuery;
  final ValueChanged<String> onSort;
  final VoidCallback onRefresh;
  final bool loading;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Panel(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('العملاء', style: T.h1.copyWith(color: p.t1)),
                  const SizedBox(height: 2),
                  Text('${customers.length} عميل',
                      style: T.small.copyWith(color: p.t4)),
                ],
              ),
              const Spacer(),
              SizedBox(
                width: 300,
                child: SearchBox(
                  hint: 'الاسم أو رقم الهاتف…',
                  height: 44,
                  onChanged: onQuery,
                ),
              ),
              const SizedBox(width: 8),
              PrimaryButton(label: 'عميل جديد', height: 44, onTap: () {}),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final entry in const [
                ('all', 'الكل'),
                ('top', 'الأكثر طلبًا'),
                ('due', 'عليهم آجل'),
              ])
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: SoftButton(
                    label: entry.$2,
                    height: 38,
                    fontSize: 13,
                    active: search.sort == entry.$1,
                    onTap: () => onSort(entry.$1),
                  ),
                ),
            ],
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(error!, style: T.small.copyWith(color: p.bad)),
            ),
          const SizedBox(height: 10),
          Expanded(
            child: loading && customers.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : customers.isEmpty
                    ? const EmptyState(message: 'لا يوجد عملاء مطابقون.')
                    : Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Row(
                              children: [
                                Text('العميل', style: T.tiny.copyWith(color: p.t4)),
                                const Spacer(),
                                SizedBox(
                                    width: 90,
                                    child: Text('الطلبات',
                                        textAlign: TextAlign.center,
                                        style: T.tiny.copyWith(color: p.t4))),
                                SizedBox(
                                    width: 110,
                                    child: Text('إجمالي الإنفاق',
                                        textAlign: TextAlign.center,
                                        style: T.tiny.copyWith(color: p.t4))),
                                SizedBox(
                                    width: 90,
                                    child: Text('الآجل',
                                        textAlign: TextAlign.center,
                                        style: T.tiny.copyWith(color: p.t4))),
                              ],
                            ),
                          ),
                          const SizedBox(height: 6),
                          Expanded(
                            child: ListView.separated(
                              itemCount: customers.length,
                              separatorBuilder: (context, index) => const Divider(height: 1),
                              itemBuilder: (context, index) {
                                final customer = customers[index];
                                return Padding(
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                  child: Row(
                                    children: [
                                      Avatar(initial: customer.initial, size: 36),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(customer.name,
                                                style: T.small.copyWith(color: p.t1)),
                                            Text(customer.phone,
                                                style: T.tiny.copyWith(
                                                    color: p.t4, fontSize: 11)),
                                          ],
                                        ),
                                      ),
                                      SizedBox(
                                        width: 90,
                                        child: Num('${customer.ordersCount}',
                                            style: T.small.copyWith(color: p.t2)),
                                      ),
                                      SizedBox(
                                        width: 110,
                                        child: MoneyText(customer.totalSpent,
                                            style: T.small.copyWith(color: p.t2)),
                                      ),
                                      SizedBox(
                                        width: 90,
                                        child: customer.due.isZero
                                            ? Text('—',
                                                style: T.small.copyWith(color: p.t5))
                                            : MoneyText(customer.due,
                                                style: T.small.copyWith(color: p.bad)),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
          ),
        ],
      ),
    );
  }
}

class CustomerPanel extends StatelessWidget {
  const CustomerPanel({super.key, this.customer});

  final Customer? customer;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final current = customer;
    return Panel(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: current == null
          ? const EmptyState(message: 'اختر عميلًا.')
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Avatar(initial: current.initial, size: 52),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(current.name, style: T.h2.copyWith(color: p.t1)),
                          Text('${current.phone} · عميل من 2026',
                              style: T.tiny.copyWith(color: p.t4)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _Stat(label: 'الطلبات', value: '${current.ordersCount}'),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _Stat(
                        label: 'الإنفاق',
                        value: current.totalSpent.format(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _Stat(
                        label: 'متوسط الطلب',
                        value: current.ordersCount == 0
                            ? '0'
                            : (current.totalSpent.minor ~/ current.ordersCount / 100)
                                .toStringAsFixed(2),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (!current.due.isZero)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: p.bad.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Text('مبلغ آجل على العميل',
                            style: T.small.copyWith(color: p.bad)),
                        const Spacer(),
                        MoneyText(current.due,
                            style: T.money.copyWith(color: p.bad), symbol: true),
                      ],
                    ),
                  ),
                const SizedBox(height: 12),
                SectionLabel('العناوين'),
                const SizedBox(height: 6),
                for (final address in current.addresses)
                  CardBox(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(address.label, style: T.small.copyWith(color: p.t1)),
                              Text(address.address,
                                  style: T.tiny.copyWith(color: p.t4, fontSize: 11)),
                            ],
                          ),
                        ),
                        if (address.isDefault)
                          const StatusPill(label: 'افتراضي', tone: PillTone.neutral),
                      ],
                    ),
                  ),
                const Spacer(),
                PrimaryButton(
                  label: 'طلب جديد لهذا العميل',
                  height: 56,
                  expand: true,
                  onTap: () {},
                ),
              ],
            ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.w06),
      ),
      child: Column(
        children: [
          Text(label, style: T.tiny.copyWith(color: p.t4, fontSize: 11)),
          const SizedBox(height: 2),
          Num(value, style: T.label.copyWith(color: p.t1, fontSize: 13)),
        ],
      ),
    );
  }
}

class CustomersSearch {
  const CustomersSearch({this.query = '', this.sort = 'all'});

  final String query;
  final String sort;
}
