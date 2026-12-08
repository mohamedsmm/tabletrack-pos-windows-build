import 'package:flutter/material.dart';

import '../../../core/money.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../domain/models.dart';

String _money(Money money) =>
    '${(money.minor / 100).toStringAsFixed(2)} ج.م';

String _ago(DateTime? date) {
  if (date == null) return '—';
  final days = DateTime.now().difference(date).inDays;
  if (days <= 0) return 'اليوم';
  if (days == 1) return 'أمس';
  return '$days يوم';
}

class CustomersSearch {
  const CustomersSearch({this.query = '', this.sort = 'all'});

  final String query;
  final String sort;
}

class CustomersView extends StatefulWidget {
  const CustomersView({
    super.key,
    required this.customers,
    required this.search,
    required this.onQuery,
    required this.onSort,
    required this.onRefresh,
    this.loading = false,
    this.error,
    this.onNewOrder,
    this.onNewCustomer,
  });

  final List<Customer> customers;
  final CustomersSearch search;
  final ValueChanged<String> onQuery;
  final ValueChanged<String> onSort;
  final VoidCallback onRefresh;
  final bool loading;
  final String? error;
  final ValueChanged<Customer>? onNewOrder;
  final VoidCallback? onNewCustomer;

  @override
  State<CustomersView> createState() => _CustomersViewState();
}

class _CustomersViewState extends State<CustomersView> {
  int? _selectedId;
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller.text = widget.search.query;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final rows = widget.customers;
    Customer? selected;
    if (rows.isNotEmpty) {
      selected = rows.first;
      for (final row in rows) {
        if (row.id == _selectedId) selected = row;
      }
    }
    final due = rows.fold<int>(0, (sum, row) => sum + row.due.minor);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: CardBox(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('العملاء', style: T.h2.copyWith(color: p.t1)),
                        const SizedBox(height: 2),
                        Text(
                          '${rows.length} عميل'
                          '${due > 0 ? ' · ${_money(Money(due))} آجل' : ''}',
                          style: T.tiny.copyWith(color: p.t4, fontSize: 11),
                        ),
                      ],
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Container(
                        height: 40,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: p.card,
                          borderRadius: BorderRadius.circular(R.chip),
                          border: Border.all(color: p.w06),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.search, size: 16, color: p.t4),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: _controller,
                                onChanged: widget.onQuery,
                                textAlign: TextAlign.end,
                                style: T.label.copyWith(
                                    color: p.t1, fontSize: 12.5),
                                decoration: InputDecoration(
                                  isDense: true,
                                  border: InputBorder.none,
                                  hintText: 'الاسم أو رقم الهاتف...',
                                  hintStyle: T.label.copyWith(
                                      color: p.t5, fontSize: 12.5),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    PrimaryButton(
                        label: 'عميل جديد', height: 40, onTap: widget.onNewCustomer),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _sortChip(p, 'الكل', 'all'),
                    const SizedBox(width: 6),
                    _sortChip(p, 'عليهم آجل', 'due'),
                    const SizedBox(width: 6),
                    _sortChip(p, 'الأكثر طلبًا', 'top'),
                    const Spacer(),
                    if (widget.onRefresh != null)
                      SoftButton(
                          label: 'تحديث',
                          icon: Icons.refresh,
                          height: 30,
                          onTap: widget.onRefresh),
                  ],
                ),
                const SizedBox(height: 10),
                _header(p),
                const Divider(height: 1, color: Colors.transparent),
                Expanded(
                  child: widget.loading
                      ? const Center(
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : widget.error != null
                          ? EmptyState(
                              message: widget.error!, icon: Icons.wifi_off)
                          : rows.isEmpty
                              ? const EmptyState(
                                  message: 'لا عملاء مطابقين.',
                                  icon: Icons.people_outline)
                              : SingleChildScrollView(
                                  child: Column(
                                    children: [
                                      for (final row in rows)
                                        _CustomerRow(
                                          customer: row,
                                          selected: row.id == selected?.id,
                                          onTap: () =>
                                              setState(() => _selectedId = row.id),
                                        ),
                                    ],
                                  ),
                                ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(width: 360, child: _detail(context, p, selected)),
      ],
    );
  }

  Widget _sortChip(Palette p, String label, String value) {
    final active = widget.search.sort == value;
    return GestureDetector(
      onTap: () => widget.onSort(value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: active ? p.t1 : p.card,
          borderRadius: BorderRadius.circular(R.chip),
          border: Border.all(color: active ? p.t1 : p.w06),
        ),
        child: Text(label,
            style: T.tiny.copyWith(
                color: active ? p.bg : p.t3,
                fontSize: 11,
                fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _header(Palette p) {
    TextStyle style = T.tiny.copyWith(color: p.t4, fontSize: 10.5);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
      child: Row(
        children: [
          Expanded(flex: 4, child: Text('العميل', style: style)),
          Expanded(
              child: Text('الطلبات', textAlign: TextAlign.center, style: style)),
          Expanded(
              flex: 2,
              child: Text('إجمالي الإنفاق',
                  textAlign: TextAlign.center, style: style)),
          Expanded(
              child: Text('آخر طلب', textAlign: TextAlign.center, style: style)),
          Expanded(
              child: Text('الآجل', textAlign: TextAlign.center, style: style)),
        ],
      ),
    );
  }


  Widget _detail(BuildContext context, Palette p, Customer? customer) {
    return CardBox(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: customer == null
          ? const EmptyState(
              message: 'اختر عميلًا لعرض تفاصيله.',
              icon: Icons.person_outline)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: p.w06,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(_initials(customer.name),
                          style: T.label.copyWith(color: p.t2, fontSize: 14)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(customer.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: T.h3.copyWith(color: p.t1)),
                          Text(
                            '${customer.phone}'
                            '${customer.lastOrderAt != null ? ' · آخر طلب ${_ago(customer.lastOrderAt)}' : ''}',
                            style: T.tiny.copyWith(color: p.t4, fontSize: 10.5),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                        child: _kpi(p, 'الطلبات', '${customer.ordersCount}')),
                    const SizedBox(width: 8),
                    Expanded(
                        child: _kpi(p, 'الإنفاق', _money(customer.totalSpent))),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _kpi(
                        p,
                        'متوسط الطلب',
                        customer.ordersCount == 0
                            ? '—'
                            : _money(Money(customer.totalSpent.minor ~/
                                customer.ordersCount)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE85D3D).withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(R.card),
                    border: Border.all(
                        color: const Color(0xFFE85D3D).withValues(alpha: 0.25)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Text('الآجل على العميل',
                              style: T.tiny.copyWith(
                                  color: const Color(0xFFC7401F), fontSize: 11)),
                          const Spacer(),
                          MoneyText(customer.due,
                              style: T.money.copyWith(
                                  fontSize: 17, color: const Color(0xFFC7401F)),
                              symbol: true),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _DarkButton(
                        label: 'تحصيل الآجل',
                        onTap: customer.due.minor > 0 ? () {} : null,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                SectionLabel('العناوين'),
                const SizedBox(height: 6),
                if (customer.addresses.isEmpty)
                  Text('لا عناوين محفوظة لهذا العميل.',
                      style: T.tiny.copyWith(color: p.t5, fontSize: 11.5))
                else
                  for (final address in customer.addresses)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: p.card,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: p.w06),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(address.label,
                                style: T.tiny.copyWith(
                                    color: p.t1,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700)),
                            Text(address.address,
                                style: T.tiny.copyWith(
                                    color: p.t4, fontSize: 10.5)),
                          ],
                        ),
                      ),
                    ),
                const SizedBox(height: 14),
                SectionLabel('آخر الطلبات'),
                const SizedBox(height: 6),
                Text(
                  customer.lastOrderAt == null
                      ? 'لا طلبات سابقة.'
                      : 'آخر طلب ${_ago(customer.lastOrderAt)} · ${_money(customer.totalSpent)} إجمالي الإنفاق',
                  style: T.tiny.copyWith(color: p.t5, fontSize: 11.5),
                ),
                const Spacer(),
                PrimaryButton(
                  label: 'طلب جديد لهذا العميل',
                  height: 46,
                  onTap: () => widget.onNewOrder?.call(customer),
                ),
              ],
            ),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '؟';
    if (parts.length == 1) return parts.first.characters.first;
    return '${parts.first.characters.first}${parts[1].characters.first}';
  }

  Widget _kpi(Palette p, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.w06),
      ),
      child: Column(
        children: [
          Text(label, style: T.tiny.copyWith(color: p.t4, fontSize: 10)),
          const SizedBox(height: 2),
          Num(value,
              style: T.label.copyWith(
                  color: p.t1, fontSize: 12, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _CustomerRow extends StatefulWidget {
  const _CustomerRow({
    required this.customer,
    required this.selected,
    required this.onTap,
  });

  final Customer customer;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_CustomerRow> createState() => _CustomerRowState();
}

class _CustomerRowState extends State<_CustomerRow> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final customer = widget.customer;
    final selected = widget.selected;
    final dueColor =
        customer.due.minor > 0 ? const Color(0xFFC7401F) : p.t4;
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 8),
          decoration: BoxDecoration(
            color: selected
                ? Palette.accent.withValues(alpha: 0.06)
                : _hover
                    ? p.card
                    : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
                color: selected
                    ? Palette.accent.withValues(alpha: 0.45)
                    : Colors.transparent),
          ),
          child: Row(
            children: [
              Expanded(
                flex: 4,
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: p.w06,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        customer.name.trim().isEmpty
                            ? '؟'
                            : customer.name.trim().characters.first,
                        style: T.label.copyWith(color: p.t2, fontSize: 12),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(customer.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: T.label.copyWith(
                                  color: p.t1, fontSize: 12.5)),
                          Text(customer.phone,
                              style: T.tiny.copyWith(
                                  color: p.t4, fontSize: 10)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Num('${customer.ordersCount}',
                    style: T.label.copyWith(color: p.t2, fontSize: 12)),
              ),
              Expanded(
                flex: 2,
                child: Num(_money(customer.totalSpent),
                    style: T.label.copyWith(color: p.t1, fontSize: 12)),
              ),
              Expanded(
                child: Text(_ago(customer.lastOrderAt),
                    textAlign: TextAlign.center,
                    style: T.tiny.copyWith(color: p.t3, fontSize: 11)),
              ),
              Expanded(
                child: Num(
                    customer.due.minor == 0 ? '—' : _money(customer.due),
                    style: T.label.copyWith(
                        color: dueColor,
                        fontSize: 12,
                        fontWeight:
                            customer.due.minor > 0 ? FontWeight.w700 : FontWeight.w400)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DarkButton extends StatelessWidget {
  const _DarkButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final enabled = onTap != null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: enabled ? p.t1 : p.t1.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(R.chip),
        ),
        child: Text(label,
            style: T.label.copyWith(
                color: p.bg, fontSize: 12, fontWeight: FontWeight.w700)),
      ),
    );
  }
}
