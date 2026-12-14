import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/arabic_date.dart';
import '../../../core/money.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../../catalog/domain/models.dart';
import '../../floor/domain/models.dart';
import '../../orders/domain/models.dart';
import '../../staff/domain/models.dart';
import '../domain/sale_state.dart';
import '../domain/cart.dart';

class MainView extends StatelessWidget {
  const MainView({
    super.key,
    required this.state,
    required this.onSearch,
    required this.onCategory,
    required this.onAddItem,
    required this.onIncrement,
    required this.onDecrement,
    required this.onClear,
    required this.onChangeOrderLine,
    required this.onBill,
    required this.onOrderType,
    required this.onPax,
    required this.onDiscount,
    required this.onSendToKitchen,
    required this.onHold,
    required this.onPay,
    required this.onPickTable,
    required this.onPickDelivery,
    required this.onPickCustomer,
    required this.onPickWaiter,
    required this.onEditNote,
    required this.onRefresh,
    this.online = true,
    this.cashierName = '',
    this.now,
  });

  final SaleState state;
  final ValueChanged<String> onSearch;
  final ValueChanged<int?> onCategory;
  final ValueChanged<MenuItem> onAddItem;
  final ValueChanged<String> onIncrement;
  final ValueChanged<String> onDecrement;
  final VoidCallback onClear;
  final void Function(OrderLine line, int quantity) onChangeOrderLine;
  final VoidCallback onBill;
  final ValueChanged<OrderType> onOrderType;
  final ValueChanged<int> onPax;
  final VoidCallback onDiscount;
  final VoidCallback onSendToKitchen;
  final VoidCallback onHold;
  final VoidCallback onPay;
  final VoidCallback onPickTable;
  final VoidCallback onPickDelivery;
  final VoidCallback onPickCustomer;
  final VoidCallback onPickWaiter;
  final VoidCallback onEditNote;
  final VoidCallback onRefresh;
  final bool online;
  final String cashierName;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final date = now ?? DateTime.now();
    final canPay = state.cart.isNotEmpty && !state.submitting;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.f9): () {
          if (canPay) onPay();
        },
        const SingleActivator(LogicalKeyboardKey.f8): () {
          if (canPay) onSendToKitchen();
        },
      },
      child: Focus(
        autofocus: true,
        child: Row(
          children: [
            SizedBox(width: 360, child: _cartPanel(context, p)),
            const SizedBox(width: 12),
            Expanded(child: _itemsPanel(context, p, date)),
          ],
        ),
      ),
    );
  }

  Widget _cartPanel(BuildContext context, Palette p) {
    final totals = state.totals;
    return Panel(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('الطلب الحالي', style: T.h2.copyWith(color: p.t1)),
                    const SizedBox(height: 2),
                    Text(
                      '${state.orderType?.arabicName ?? 'صالة'}${state.table != null ? ' · ${state.table!.code}' : ''}${state.appendTo != null ? ' · إضافة على الطلب #${state.appendTo!.orderNumber}' : state.lastOrder != null ? ' · #${state.lastOrder!.orderNumber} طلب' : ''}',
                      style: T.small.copyWith(color: p.t4),
                    ),
                  ],
                ),
              ),
              if (state.cart.isNotEmpty) _ClearCartButton(onClear: onClear),
            ],
          ),
          const SizedBox(height: 14),
          _OrderTypeTabs(
            types: state.orderTypes.isEmpty
                ? const [
                    OrderType(id: 0, slug: 'dine_in', name: 'صالة'),
                    OrderType(id: 0, slug: 'pickup', name: 'تيك أواي'),
                    OrderType(id: 0, slug: 'delivery', name: 'توصيل'),
                  ]
                : ([...state.orderTypes]..sort((a, b) => a.sortRank.compareTo(b.sortRank))),
            selected: state.orderType,
            onPick: onOrderType,
          ),
          const SizedBox(height: 12),
          // A delivery or pickup order has no table to sit at, so the table and
          // its area are not shown at all instead of showing a dash.
          Row(
            children: [
              if (state.needsTable) ...[
                Expanded(
                  child: _InfoTile(
                    label: 'الطاولة',
                    value: state.table == null ? '—' : '${state.table!.code} · ${state.table!.areaName ?? 'الرئيسية'}',
                    onTap: onPickTable,
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: _InfoTile(
                  label: 'العميل',
                  value: state.customer?.name ?? '—',
                  onTap: state.isDelivery ? onPickDelivery : onPickCustomer,
                ),
              ),
              const SizedBox(width: 8),
              if (state.isDelivery) ...[
                Expanded(
                  child: _InfoTile(
                    label: 'عامل التوصيل',
                    value: state.driver?.name ?? '—',
                    onTap: onPickDelivery,
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: _InfoTile(
                  label: 'الأفراد',
                  value: '${state.pax}',
                  onTap: () => onPax(state.pax % 12 + 1),
                ),
              ),
              if (state.needsTable) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: _InfoTile(
                    label: 'الويتر',
                    value: state.waiter?.name ?? '—',
                    onTap: onPickWaiter,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Tappable(
            onTap: onEditNote,
            child: Row(
              children: [
                Icon(Icons.sticky_note_2_outlined, size: 16, color: state.orderNote.isEmpty ? p.t4 : Palette.accent),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    state.orderNote.isEmpty ? 'إضافة ملاحظة على الطلب' : state.orderNote,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: T.small.copyWith(color: state.orderNote.isEmpty ? p.t4 : p.t1),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (state.appendTo case final open? when open.items.isNotEmpty) ...[
            _OpenOrderLines(order: open, busy: state.submitting, onChange: onChangeOrderLine),
            const SizedBox(height: 10),
          ],
          Expanded(
            child: state.cart.isEmpty
                ? EmptyState(
                    message: state.appendTo == null
                        ? 'السلة فارغة. اختر صنفًا من القائمة.'
                        : 'أضف أصنافًا جديدة للطلب من القائمة.',
                  )
                : _CartList(
                    cart: state.cart,
                    onIncrement: onIncrement,
                    onDecrement: onDecrement,
                  ),
          ),
          const SizedBox(height: 10),
          CardBox(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              children: [
                _TotalRow(label: 'المجموع', value: totals.subtotal),
                if (!totals.discount.isZero)
                  _TotalRow(
                    label: 'الخصم',
                    value: -totals.discount,
                    color: p.bad,
                  ),
                // A zero line reads as a missing setting, so it is not shown when the branch charges nothing.
                if (!totals.service.isZero) _TotalRow(label: 'رسوم الخدمة', value: totals.service),
                if (!totals.tax.isZero)
                  _TotalRow(
                    label: totals.taxIncluded ? 'منها ضريبة القيمة المضافة' : 'ضريبة القيمة المضافة',
                    value: totals.tax,
                  ),
                if (!totals.deliveryFee.isZero) _TotalRow(label: 'رسوم التوصيل', value: totals.deliveryFee),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Divider(height: 1),
                ),
                Row(
                  children: [
                    Text('الإجمالي', style: T.label.copyWith(color: p.t1)),
                    const Spacer(),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: ScaleTransition(
                          scale: Tween(begin: 0.92, end: 1.0).animate(animation),
                          child: child,
                        ),
                      ),
                      child: MoneyText(
                        totals.total,
                        key: ValueKey(totals.total.minor),
                        style: T.moneyBig.copyWith(fontSize: 26),
                        symbol: true,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: state.appendTo == null
                    ? SoftButton(
                        label: 'تعليق',
                        icon: Icons.pause_circle_outline,
                        height: 46,
                        onTap: state.submitting || state.cart.isEmpty ? null : onHold,
                      )
                    : SoftButton(
                        label: 'الحساب',
                        icon: Icons.receipt_long_outlined,
                        height: 46,
                        onTap: state.submitting ? null : onBill,
                      ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: SoftButton(
                  label: state.submitting ? 'جارٍ الإرسال…' : 'إلى المطبخ',
                  icon: Icons.soup_kitchen_outlined,
                  height: 46,
                  onTap: state.submitting || state.cart.isEmpty ? null : onSendToKitchen,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: SoftButton(
                  label: 'خصم',
                  icon: Icons.percent,
                  height: 46,
                  onTap: onDiscount,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Tooltip(
            message: 'اختصار الدفع: F9 · إلى المطبخ: F8',
            waitDuration: const Duration(milliseconds: 600),
            child: PrimaryButton(
              label: state.submitting
                  ? 'جارٍ الحفظ…'
                  : state.cart.isNotEmpty
                      ? 'الدفع · ${totals.total.format()} ج.م'
                      : state.appendTo != null
                          ? 'الدفع · ${state.appendTo!.balance.format()} ج.م'
                          : 'الدفع',
              iconTrailing: Icons.arrow_forward,
              height: 62,
              expand: true,
              enabled: (state.cart.isNotEmpty || state.appendTo != null) && !state.submitting,
              onTap: onPay,
            ),
          ),
        ],
      ),
    );
  }

  /// Morning before noon, evening after it.
  String _greeting(DateTime at) => at.hour < 12 ? 'صباح الخير' : 'مساء الخير';

  Widget _itemsPanel(BuildContext context, Palette p, DateTime date) {
    return Panel(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(cashierName.isEmpty ? _greeting(date) : '${_greeting(date)} $cashierName',
                        style: T.h1.copyWith(color: p.t1)),
                    const SizedBox(height: 2),
                    Text(ArabicDate.longDate(date),
                        style: T.small.copyWith(color: p.t4)),
                  ],
                ),
              ),
              SizedBox(
                width: 300,
                child: SearchBox(
                  hint: 'ابحث عن صنف…',
                  height: 44,
                  onChanged: onSearch,
                ),
              ),
              const SizedBox(width: 10),
              StatusPill(
                label: online ? 'متصل' : 'بدون اتصال',
                tone: online ? PillTone.good : PillTone.bad,
                dot: true,
                height: 30,
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _CategoryChip(
                  label: 'الكل',
                  count: state.items.length,
                  selected: state.categoryId == null,
                  onTap: () => onCategory(null),
                ),
                for (final category in state.categories)
                  _CategoryChip(
                    label: category.name,
                    count: category.itemCount,
                    selected: state.categoryId == category.id,
                    onTap: () => onCategory(category.id),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: state.loading && state.items.isEmpty
                ? const MenuSkeleton()
                : state.items.isEmpty && state.error != null
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            EmptyState(message: state.error!),
                            const SizedBox(height: 10),
                            SoftButton(
                              label: 'إعادة تحميل المنيو',
                              icon: Icons.refresh,
                              height: 40,
                              onTap: onRefresh,
                            ),
                          ],
                        ),
                      )
                : state.visibleItems.isEmpty
                    ? const EmptyState(message: 'لا توجد أصناف مطابقة.')
                    : GridView.builder(
                        padding: EdgeInsets.zero,
                        // Cards keep their size; a wider window shows more of them.
                        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 200,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          childAspectRatio: 0.92,
                        ),
                        itemCount: state.visibleItems.length,
                        itemBuilder: (context, index) {
                          final item = state.visibleItems[index];
                          final quantity = state.cart
                              .where((line) => line.itemId == item.id)
                              .fold<int>(0, (sum, line) => sum + line.quantity);
                          return _ItemCard(
                            item: item,
                            quantity: quantity,
                            onTap: () => onAddItem(item),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

/// What a tap on the card will do, in the design's own words.
String _hint(MenuItem item) {
  final sizes = item.hasVariations;
  final extras = item.hasModifiers;
  if (sizes && extras) return 'أحجام وإضافات';
  if (sizes) return 'أحجام متاحة';
  if (extras) return 'إضافات متاحة';
  return '';
}

class _ItemCard extends StatelessWidget {
  const _ItemCard({
    required this.item,
    required this.onTap,
    this.quantity = 0,
  });

  final MenuItem item;
  final VoidCallback onTap;
  final int quantity;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final tint = Avatar.tintFor(item.name);
    return Tappable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: BorderRadius.circular(R.card),
          border: Border.all(
            color: quantity > 0 ? Palette.accent : p.w06,
            width: quantity > 0 ? 1.6 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: tileTint(context, item.name),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: item.imageUrl == null
                      ? Icon(
                          _iconFor(item.name),
                          size: 26,
                          color: Palette.accent,
                        )
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.network(
                            item.imageUrl!,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: double.infinity,
                            frameBuilder: (context, child, frame, synchronous) => AnimatedOpacity(
                              opacity: synchronous || frame != null ? 1 : 0,
                              duration: const Duration(milliseconds: 250),
                              child: child,
                            ),
                            errorBuilder: (context, error, stack) => Icon(
                              _iconFor(item.name),
                              size: 26,
                              color: Palette.accent,
                            ),
                          ),
                        ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              item.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: T.label.copyWith(color: p.t1, fontSize: 14),
            ),
            const SizedBox(height: 2),
            // Tells the cashier what a tap will do: a plain add, or a sheet.
            if (_hint(item).isNotEmpty)
              Text(
                _hint(item),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: T.tiny.copyWith(color: p.t4, fontSize: 11.5),
              ),
            const SizedBox(height: 6),
            Row(
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Num(
                      item.priceFor(null).format().replaceAll('.00', ''),
                      style: T.money.copyWith(fontSize: 14),
                    ),
                    const SizedBox(width: 4),
                    Text('ج.م',
                        style: T.tiny.copyWith(color: p.t4, fontSize: 9.5)),
                  ],
                ),
                const Spacer(),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  transitionBuilder: (child, animation) => ScaleTransition(
                    scale: CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
                    child: child,
                  ),
                  child: Container(
                    key: ValueKey(quantity),
                    width: 26,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: quantity > 0 ? Palette.accent : p.w06,
                      shape: BoxShape.circle,
                    ),
                    child: quantity > 0
                        ? Num('×$quantity',
                            style: T.tiny.copyWith(
                                color: Palette.onAccent,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700))
                        : Icon(Icons.add, size: 16, color: p.t2),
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

class _ClearCartButton extends StatefulWidget {
  const _ClearCartButton({required this.onClear});

  final VoidCallback onClear;

  @override
  State<_ClearCartButton> createState() => _ClearCartButtonState();
}

// A second tap within a few seconds confirms, so a stray click never wipes a long order.
class _ClearCartButtonState extends State<_ClearCartButton> {
  Timer? _armed;

  @override
  void dispose() {
    _armed?.cancel();
    super.dispose();
  }

  void _tap() {
    if (_armed != null) {
      _armed!.cancel();
      setState(() => _armed = null);
      widget.onClear();
      return;
    }
    setState(() => _armed = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _armed = null);
    }));
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final armed = _armed != null;
    return Tappable(
      onTap: _tap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 34,
        padding: EdgeInsets.symmetric(horizontal: armed ? 10 : 8),
        decoration: BoxDecoration(
          color: armed ? p.bad.withValues(alpha: 0.15) : p.card,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.delete_outline, size: 18, color: armed ? p.bad : p.t4),
            if (armed) ...[
              const SizedBox(width: 4),
              Text('اضغط مرة أخرى للمسح', style: T.tiny.copyWith(color: p.bad, fontSize: 11)),
            ],
          ],
        ),
      ),
    );
  }
}

class _OpenOrderLines extends StatelessWidget {
  const _OpenOrderLines({required this.order, required this.busy, required this.onChange});

  final PosOrder order;
  final bool busy;
  final void Function(OrderLine line, int quantity) onChange;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: p.w04,
        borderRadius: BorderRadius.circular(R.tile),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text('على الطلب #${order.orderNumber}', style: T.label.copyWith(color: p.t1, fontSize: 13)),
              const Spacer(),
              MoneyText(order.total, style: T.money.copyWith(fontSize: 13)),
            ],
          ),
          const SizedBox(height: 6),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 170),
            child: ListView(
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              children: [
                for (final line in order.items)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(line.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: T.small.copyWith(color: p.t2, fontSize: 13)),
                        ),
                        _QtyButton(icon: Icons.add, onTap: busy ? null : () => onChange(line, line.quantity + 1)),
                        SizedBox(
                          width: 26,
                          child: Center(child: Num('${line.quantity}', style: T.label.copyWith(color: p.t1, fontSize: 13))),
                        ),
                        _QtyButton(icon: Icons.remove, onTap: busy ? null : () => onChange(line, line.quantity - 1)),
                        const SizedBox(width: 6),
                        _QtyButton(icon: Icons.delete_outline, onTap: busy ? null : () => onChange(line, 0)),
                      ],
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

class _CartList extends StatefulWidget {
  const _CartList({
    required this.cart,
    required this.onIncrement,
    required this.onDecrement,
  });

  final List<CartLine> cart;
  final ValueChanged<String> onIncrement;
  final ValueChanged<String> onDecrement;

  @override
  State<_CartList> createState() => _CartListState();
}

class _CartListState extends State<_CartList> {
  final _scroll = ScrollController();

  @override
  void didUpdateWidget(_CartList old) {
    super.didUpdateWidget(old);
    // A new line lands at the bottom; bring it into view.
    if (widget.cart.length > old.cart.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_scroll.hasClients) return;
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
        );
      });
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      controller: _scroll,
      padding: EdgeInsets.zero,
      itemCount: widget.cart.length,
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final line = widget.cart[index];
        return TweenAnimationBuilder<double>(
          key: ValueKey(line.lineId),
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          builder: (context, value, child) => Opacity(
            opacity: value,
            child: Transform.translate(offset: Offset(0, 10 * (1 - value)), child: child),
          ),
          child: _CartRow(
            line: line,
            onIncrement: () => widget.onIncrement(line.lineId),
            onDecrement: () => widget.onDecrement(line.lineId),
          ),
        );
      },
    );
  }
}

class _CartRow extends StatelessWidget {
  const _CartRow({
    required this.line,
    required this.onIncrement,
    required this.onDecrement,
  });

  final CartLine line;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          margin: const EdgeInsets.only(left: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: tileTint(context, line.name),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(_iconFor(line.name), size: 16, color: Palette.accent),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(line.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: T.label.copyWith(color: p.t1, fontSize: 14.5)),
              if (line.subtitle.isNotEmpty)
                Text(line.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: T.tiny.copyWith(color: p.t4, fontSize: 11.5)),
              const SizedBox(height: 2),
              MoneyText(line.unitPrice,
                  style: T.tiny.copyWith(color: p.t4, fontSize: 11.5)),
            ],
          ),
        ),
        Row(
          children: [
            _QtyButton(icon: Icons.add, onTap: onIncrement),
            SizedBox(
              width: 30,
              child: Center(
                child: Num('${line.quantity}',
                    style: T.label.copyWith(color: p.t1, fontSize: 14)),
              ),
            ),
            _QtyButton(icon: Icons.remove, onTap: onDecrement),
          ],
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 74,
          child: Align(
            alignment: Alignment.centerLeft,
            child: MoneyText(
              line.lineTotal,
              style: T.money.copyWith(fontSize: 14),
            ),
          ),
        ),
      ],
    );
  }
}

class _QtyButton extends StatelessWidget {
  const _QtyButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Tappable(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: p.w05,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Icon(icon, size: 15, color: p.t2),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({required this.label, required this.value, this.onTap});

  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Tappable(
      onTap: onTap,
      child: Container(
        height: 62,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: p.w06),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(label, style: T.tiny.copyWith(color: p.t4, fontSize: 11)),
            const SizedBox(height: 2),
            Text(value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: T.label.copyWith(color: p.t1, fontSize: 13.5)),
          ],
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.count,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: Tappable(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF121214) : p.panel,
            borderRadius: BorderRadius.circular(R.chip),
            border: Border.all(color: selected ? const Color(0xFF121214) : p.w08),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 20,
                height: 20,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: tileTint(context, label),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Icon(
                  _iconFor(label),
                  size: 13,
                  color: Palette.accent,
                ),
              ),
              const SizedBox(width: 6),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: T.label.copyWith(
                      fontSize: 12,
                      color: selected ? Colors.white : p.t2,
                    ),
                  ),
                  if (count != null && count! > 0)
                    Text(
                      '$count صنف',
                      style: T.tiny.copyWith(
                        fontSize: 10,
                        color: selected ? Colors.white70 : p.t5,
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

class _TotalRow extends StatelessWidget {
  const _TotalRow({required this.label, required this.value, this.color});

  final String label;
  final Money value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Text(label, style: T.small.copyWith(color: p.t4, fontSize: 12.5)),
          const Spacer(),
          MoneyText(
            value,
            style: T.small.copyWith(color: color ?? p.t3, fontSize: 12.5),
          ),
        ],
      ),
    );
  }
}

typedef DiscountChoice = ({Money amount, int percent});

class DiscountDialog extends StatefulWidget {
  const DiscountDialog({required this.subtotal, required this.initial, required this.initialPercent});

  final Money subtotal;
  final Money initial;
  final int initialPercent;

  @override
  State<DiscountDialog> createState() => DiscountDialogState();
}

class DiscountDialogState extends State<DiscountDialog> {
  late bool _byPercent = widget.initialPercent > 0;
  late final TextEditingController _controller = TextEditingController(text: _initialText);

  String get _initialText => _byPercent
      ? (widget.initialPercent > 0 ? '${widget.initialPercent}' : '')
      : (widget.initial.isZero ? '' : widget.initial.toApi());

  /// Same rule as the payment amount: a tap clears the value the dialog opened
  /// with, so a typed amount replaces it instead of landing in front of it.
  late final FocusNode _discountFocus = FocusNode()
    ..addListener(() {
      if (!_discountFocus.hasFocus && mounted && _controller.text.isEmpty) {
        _controller.text = _initialText;
      }
    });

  void _clearForTyping() {
    if (_controller.text == _initialText) _controller.clear();
  }

  void _switchTo(bool byPercent) {
    if (byPercent == _byPercent) return;
    setState(() {
      _byPercent = byPercent;
      _controller.clear();
    });
  }

  int get _percent => (int.tryParse(_controller.text.trim()) ?? 0).clamp(0, 100);

  DiscountChoice get _choice =>
      _byPercent ? (amount: Money.zero, percent: _percent) : (amount: Money.parse(_controller.text), percent: 0);

  @override
  void dispose() {
    _discountFocus.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: SizedBox(
        width: 420,
        child: Panel(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('خصم على الطلب', style: T.h2.copyWith(color: p.t1)),
              const SizedBox(height: 6),
              Text('المجموع قبل الخصم ${widget.subtotal.format()} ج.م',
                  style: T.small.copyWith(color: p.t4)),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _modeButton('مبلغ (ج.م)', selected: !_byPercent, onTap: () => _switchTo(false))),
                  const SizedBox(width: 8),
                  Expanded(child: _modeButton('نسبة (%)', selected: _byPercent, onTap: () => _switchTo(true))),
                ],
              ),
              const SizedBox(height: 12),
              Listener(
                onPointerDown: (_) => _clearForTyping(),
                child: PosField(
                  label: _byPercent ? 'نسبة الخصم (%)' : 'قيمة الخصم (ج.م)',
                  controller: _controller,
                  focusNode: _discountFocus,
                  autofocus: true,
                  keyboardType: TextInputType.number,
                  inputFormatters: _byPercent ? const [DigitsOnly()] : null,
                  onChanged: (_) => setState(() {}),
                ),
              ),
              if (_byPercent && _percent > 0) ...[
                const SizedBox(height: 8),
                Text('قيمة الخصم ${widget.subtotal.percent(_percent * 100).format()} ج.م',
                    style: T.small.copyWith(color: p.t3)),
              ],
              const SizedBox(height: 18),
              PrimaryButton(
                label: 'تطبيق',
                expand: true,
                onTap: () => Navigator.of(context).pop(_choice),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _modeButton(String label, {required bool selected, required VoidCallback onTap}) => selected
      ? PrimaryButton(label: label, height: 40, expand: true, onTap: onTap)
      : SoftButton(label: label, height: 40, onTap: onTap);
}

// Null when closed; a choice with no waiter takes the waiter off the order.
class WaiterPicker extends StatelessWidget {
  const WaiterPicker({super.key, required this.waiters, this.current});

  final List<StaffMember> waiters;
  final StaffMember? current;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: SizedBox(
        width: 420,
        child: Panel(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('الويتر', style: T.h2.copyWith(color: p.t1)),
              const SizedBox(height: 12),
              if (waiters.isEmpty)
                const EmptyState(message: 'لا يوجد ويتر في هذا الفرع.', icon: Icons.person_off_outlined)
              else
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 360),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: waiters.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 6),
                    itemBuilder: (context, index) {
                      final waiter = waiters[index];
                      final chosen = waiter.id == current?.id;
                      return chosen
                          ? PrimaryButton(label: waiter.name, height: 46, expand: true, onTap: () => Navigator.of(context).pop((waiter: waiter)))
                          : SoftButton(label: waiter.name, height: 46, onTap: () => Navigator.of(context).pop((waiter: waiter)));
                    },
                  ),
                ),
              if (current != null) ...[
                const SizedBox(height: 10),
                GhostButton(label: 'بدون ويتر', onTap: () => Navigator.of(context).pop((waiter: null))),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class OrderNoteDialog extends StatefulWidget {
  const OrderNoteDialog({super.key, required this.initial});

  final String initial;

  @override
  State<OrderNoteDialog> createState() => _OrderNoteDialogState();
}

class _OrderNoteDialogState extends State<OrderNoteDialog> {
  late final TextEditingController _note = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: SizedBox(
        width: 420,
        child: Panel(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('ملاحظة على الطلب', style: T.h2.copyWith(color: p.t1)),
              const SizedBox(height: 12),
              PosField(label: 'الملاحظة', controller: _note, autofocus: true),
              const SizedBox(height: 18),
              PrimaryButton(label: 'حفظ', expand: true, onTap: () => Navigator.of(context).pop(_note.text)),
            ],
          ),
        ),
      ),
    );
  }
}

class TablePicker extends StatefulWidget {
  const TablePicker({super.key, required this.tables});

  final List<PosTable> tables;

  @override
  State<TablePicker> createState() => _TablePickerState();
}

class _TablePickerState extends State<TablePicker> {
  String? _blocked;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final free = widget.tables.where((t) => t.isFree).length;
    return PopIn(child: Dialog(
      // The app's dialogTheme supplies the shape and drops the shadow frame.
      insetPadding: const EdgeInsets.all(16),
      child: SizedBox(
        width: 620,
        height: 460,
        child: Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Text('اختر الطاولة', style: T.h2.copyWith(color: p.t1)),
                  const Spacer(),
                  Text(
                    '$free فارغة من ${widget.tables.length}',
                    style: T.tiny.copyWith(color: p.t4, fontSize: 11),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (_blocked != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: Palette.accent.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(R.tile),
                      border: Border.all(
                        color: Palette.accent.withValues(alpha: 0.30),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.block,
                          size: 15,
                          color: Palette.accent,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _blocked!,
                            style: T.tiny.copyWith(
                              color: p.t1,
                              fontSize: 11.5,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              Expanded(
                child: widget.tables.isEmpty
                    ? const EmptyState(
                        message: 'تظهر الطاولات بعد تحميل بيانات الفرع.',
                      )
                    : GridView.count(
                        crossAxisCount: 5,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                        children: [
                          for (final table in widget.tables)
                            _TableCell(
                              table: table,
                              onTap: () {
                                if (!table.isFree) {
                                  setState(
                                    () => _blocked =
                                        'الطاولة ${table.label} مشغولة'
                                        '${table.lockedByName == null ? '' : ' (${table.lockedByName})'}'
                                        ' — اختر طاولة فارغة.',
                                  );
                                  return;
                                }
                                Navigator.of(context).pop(table);
                              },
                            ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    ));
  }
}

/// One table in the picker: a free table is tappable, a taken one says so and
/// keeps the cashier from picking it by mistake.
class _TableCell extends StatelessWidget {
  const _TableCell({required this.table, required this.onTap});

  final PosTable table;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    if (table.isFree) {
      // A free table reads as a choice: white card, real edge, dark number.
      return Tappable(
        onTap: onTap,
        child: Container(
          height: 64,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: p.card,
            borderRadius: BorderRadius.circular(R.card),
            border: Border.all(color: p.w06),
          ),
          child: Text(
            table.code,
            style: T.small.copyWith(
              color: p.t1,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      );
    }
    return Tappable(
      onTap: onTap,
      child: Opacity(
        opacity: 0.55,
        child: Container(
        height: 64,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: p.w04,
          borderRadius: BorderRadius.circular(R.card),
          border: Border.all(color: p.w06),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              table.code,
              style: T.small.copyWith(
                color: p.t4,
                fontWeight: FontWeight.w700,
                decoration: TextDecoration.lineThrough,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              table.isRunning ? 'عليها طلب' : 'مشغولة',
              style: T.tiny.copyWith(color: p.t4, fontSize: 10),
            ),
          ],
        ),
        ),
      ),
    );
  }
}

IconData _iconFor(String name) {
  if (name.contains('مشوي') || name.contains('مشويات') || name.contains('كباب')) {
    return Icons.outdoor_grill;
  }
  if (name.contains('شرب') || name.contains('عصير') || name.contains('كولا')) {
    return Icons.local_drink;
  }
  if (name.contains('حلو') || name.contains('بسبوسة') || name.contains('أم علي')) {
    return Icons.cake;
  }
  if (name.contains('عرض') || name.contains('عروض')) return Icons.local_offer;
  if (name.contains('سلط')) return Icons.eco;
  if (name.contains('ساندوتش') || name.contains('شاورما')) return Icons.lunch_dining;
  if (name.contains('وجب') || name.contains('فراخ') || name.contains('لحم')) {
    return Icons.restaurant;
  }
  if (name.contains('الكل')) return Icons.grid_view_rounded;
  return Icons.fastfood;
}


/// Placeholder cards while the catalogue arrives, so the till never shows an
/// empty white panel. It only breathes between two opacities; no motion the
/// design does not define.
class MenuSkeleton extends StatefulWidget {
  const MenuSkeleton({super.key});

  @override
  State<MenuSkeleton> createState() => _MenuSkeletonState();
}

class _MenuSkeletonState extends State<MenuSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return FadeTransition(
      opacity: Tween<double>(begin: 0.45, end: 0.9).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
      ),
      child: GridView.count(
        crossAxisCount: 4,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 0.86,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          for (var i = 0; i < 8; i++)
            Container(
              decoration: BoxDecoration(
                color: p.w04,
                borderRadius: BorderRadius.circular(R.tile),
                border: Border.all(color: p.w08),
              ),
            ),
        ],
      ),
    );
  }
}

class _OrderTypeTabs extends StatelessWidget {
  const _OrderTypeTabs({required this.types, required this.selected, required this.onPick});

  final List<OrderType> types;
  final OrderType? selected;
  final ValueChanged<OrderType> onPick;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(color: p.w05, borderRadius: BorderRadius.circular(18)),
      child: Row(
        children: [
          for (final (index, type) in types.indexed) ...[
            if (index > 0) const SizedBox(width: 4),
            Expanded(child: _tab(p, type)),
          ],
        ],
      ),
    );
  }

  Widget _tab(Palette p, OrderType type) {
    final active = selected != null &&
        (type.id != 0 ? selected!.id == type.id : selected!.slug == type.slug);
    final color = active ? Palette.onAccent : p.t4;
    return Tappable(
      onTap: () => onPick(type),
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          color: active ? Palette.accent : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              type.isDelivery
                  ? Icons.delivery_dining
                  : type.isTakeAway
                      ? Icons.shopping_bag_outlined
                      : Icons.restaurant,
              size: 17,
              color: color,
            ),
            const SizedBox(width: 7),
            Flexible(
              child: Text(
                type.arabicName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: T.label.copyWith(color: color, fontSize: 14, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

