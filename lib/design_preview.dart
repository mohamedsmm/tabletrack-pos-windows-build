// Capture harness: renders one screen inside the shell frame with sample data
// so it can be screenshotted and compared against the design.
//   ?screen=sale|orders|floor|kitchen|delivery|customers|reports|refund|shift
//   ?theme=light|dark
import 'package:flutter/material.dart';

import 'core/money.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/tokens.dart';
import 'core/ui/widgets.dart';
import 'features/catalog/domain/models.dart';
import 'features/activation/domain/activation_state.dart';
import 'features/activation/ui/activate_view.dart';
import 'features/auth/domain/lock_state.dart';
import 'features/auth/domain/models.dart';
import 'features/auth/ui/lock_view.dart';
import 'features/customers/domain/models.dart';
import 'features/customers/ui/customers_view.dart';
import 'features/delivery/ui/delivery_view.dart';
import 'features/floor/domain/models.dart';
import 'features/floor/ui/floor_view.dart';
import 'features/kitchen/domain/models.dart';
import 'features/kitchen/ui/kitchen_view.dart';
import 'features/orders/domain/filter.dart';
import 'features/orders/domain/models.dart';
import 'features/orders/ui/orders_view.dart';
import 'features/refund/ui/refund_view.dart';
import 'features/reports/domain/models.dart';
import 'features/reports/ui/reports_view.dart';
import 'features/sale/domain/cart.dart';
import 'features/sale/domain/sale_state.dart';
import 'features/sale/ui/main_view.dart';
import 'features/shift/domain/models.dart';
import 'features/shift/ui/shift_view.dart';

void main() {
  final params = Uri.base.queryParameters;
  final screen = params['screen'] ?? 'sale';
  final dark = params['theme'] == 'dark';
  runApp(_PreviewApp(screen: screen, dark: dark));
}

class _PreviewApp extends StatelessWidget {
  const _PreviewApp({required this.screen, required this.dark});

  final String screen;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(dark ? Palette.dark : Palette.light),
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                SideRail(
                  items: const [
                    (icon: Icons.point_of_sale_outlined, label: 'البيع'),
                    (icon: Icons.table_restaurant_outlined, label: 'الصالة'),
                    (icon: Icons.receipt_outlined, label: 'الطلبات'),
                    (icon: Icons.kitchen_outlined, label: 'المطبخ'),
                    (icon: Icons.delivery_dining_outlined, label: 'التوصيل'),
                    (icon: Icons.people_outline, label: 'العملاء'),
                    (icon: Icons.bar_chart, label: 'التقارير'),
                    (icon: Icons.savings_outlined, label: 'الوردية'),
                    (icon: Icons.tune, label: 'الإعدادات'),
                  ],
                  currentIndex: _index(screen),
                  onSelect: (_) {},
                  userInitial: 'أ',
                  userName: 'أحمد',
                  dark: dark,
                  onThemeToggle: () {},
                  onLock: () {},
                ),
                const SizedBox(width: 8),
                Expanded(child: _screen(screen)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  int _index(String name) => switch (name) {
        'floor' => 1,
        'orders' => 2,
        'kitchen' => 3,
        'delivery' => 4,
        'customers' => 5,
        'reports' => 6,
        'shift' => 7,
        _ => 0,
      };

  Widget _screen(String name) => switch (name) {
        'lock' => LockView(
            state: const LockScreenState(
              users: [
                PinUser(id: 1, name: 'أحمد', role: 'كاشير'),
                PinUser(id: 2, name: 'منى', role: 'مدير'),
                PinUser(id: 3, name: 'كريم', role: 'ويتر'),
              ],
              restaurantName: 'مطعم الكشري',
              branchName: 'فرع السويس',
              deviceName: 'كاشير 1',
              lastSyncLabel: 'منذ دقيقة',
            ),
            onSelect: (_) {},
            onDeselect: () {},
            onDigit: (_) {},
            onBackspace: () {},
            onClear: () {},
            onSubmit: () async => true,
            onAmount: (_) {},
            onOpenShift: () async => true,
            onPasswordLogin: ({required String email, required String password}) async => true,
            onRefreshUsers: () {},
          ),
        'activate' => ActivateView(
            state: const ActivationState(
              serverUrl: 'https://pos.icodet.net',
              code: '482913',
            ),
            onServerChanged: (_) {},
            onCodeChanged: (_) {},
            onActivate: () async => true,
          ),
        'orders' => OrdersView(
            orders: _orders,
            filter: const OrdersFilter(),
            onStatus: (_) {},
            onSearch: (_) {},
            onRefresh: () {},
            now: DateTime(2026, 12, 8, 14, 32),
          ),
        'floor' => FloorView(tables: _tables, onRefresh: () {}),
        'kitchen' => KitchenView(
            tickets: _kots,
            onRefresh: () {},
            now: DateTime(2026, 12, 8, 14, 32),
          ),
        'delivery' => DeliveryView(orders: _deliveryOrders, onRefresh: () {}),
        'customers' => CustomersView(
            customers: _customers,
            search: const CustomersSearch(),
            onQuery: (_) {},
            onSort: (_) {},
            onRefresh: () {},
          ),
        'reports' => ReportsView(
            report: _report,
            period: const ReportPeriod('today', 'اليوم'),
            onPeriod: (_) {},
            onRefresh: () {},
          ),
        'refund' => RefundListView(orders: _orders, onRefresh: () {}),
        'shift' => ShiftView(movements: _movements, session: _session, onRefresh: () {}),
        _ => MainView(
            state: _saleState,
            cashierName: 'أحمد',
            now: DateTime(2026, 12, 8, 14, 32),
            onSearch: (_) {},
            onCategory: (_) {},
            onAddItem: (_) {},
            onIncrement: (_) {},
            onDecrement: (_) {},
            onRemove: (_) {},
            onOrderType: (_) {},
            onPax: (_) {},
            onDiscount: () {},
            onSendToKitchen: () {},
            onHold: () {},
            onPay: () {},
            onPickTable: () {},
            onRefresh: () {},
          ),
      };
}

// ---------------------------------------------------------------- sample data

const _categories = [
  ItemCategory(id: 2, name: 'المشويات', itemCount: 6),
  ItemCategory(id: 3, name: 'المشروبات', itemCount: 8),
  ItemCategory(id: 4, name: 'الحلويات', itemCount: 4),
  ItemCategory(id: 5, name: 'العروض', itemCount: 2),
];

const _items = [
  MenuItem(id: 1, name: 'مشوي مشكل', prices: {0: Money(18500)}, categoryId: 2),
  MenuItem(id: 2, name: 'كباب لحم', prices: {0: Money(14000)}, categoryId: 2),
  MenuItem(id: 3, name: 'شيش طاووق', prices: {0: Money(12000)}, categoryId: 2),
  MenuItem(id: 4, name: 'حمام محشي', prices: {0: Money(16000)}, categoryId: 2),
  MenuItem(id: 5, name: 'عصير مانجو', prices: {0: Money(4500)}, categoryId: 3),
  MenuItem(id: 6, name: 'كولا', prices: {0: Money(2000)}, categoryId: 3),
  MenuItem(id: 7, name: 'أم علي', prices: {0: Money(7500)}, categoryId: 4),
  MenuItem(id: 8, name: 'بسبوسة', prices: {0: Money(6000)}, categoryId: 4),
  MenuItem(id: 9, name: 'عرض العائلة', prices: {0: Money(42000)}, categoryId: 5),
];

const _types = [
  OrderType(id: 1, slug: 'dine_in', name: 'صالة'),
  OrderType(id: 2, slug: 'takeaway', name: 'تيك أواي'),
  OrderType(id: 3, slug: 'delivery', name: 'توصيل'),
];

const _cart = [
  CartLine(lineId: 'l1', itemId: 1, name: 'مشوي مشكل', unitPrice: Money(18500), quantity: 1),
  CartLine(lineId: 'l2', itemId: 5, name: 'عصير مانجو', unitPrice: Money(4500), quantity: 2),
  CartLine(lineId: 'l3', itemId: 7, name: 'أم علي', unitPrice: Money(7500), quantity: 1),
];

const _saleState = SaleState(
  categories: _categories,
  items: _items,
  orderTypes: _types,
  orderType: OrderType(id: 1, slug: 'dine_in', name: 'صالة'),
  cart: _cart,
  pax: 2,
);

final _orders = [
  PosOrder(
    id: 148,
    orderNumber: '148',
    status: 'open',
    orderStatus: 'running',
    total: const Money(46603),
    amountPaid: Money.zero,
    orderTypeName: 'صالة',
    tableName: '07',
    createdAt: DateTime(2026, 12, 8, 14, 10),
    itemsCount: 4,
  ),
  PosOrder(
    id: 147,
    orderNumber: '147',
    status: 'paid',
    orderStatus: 'completed',
    total: const Money(23000),
    amountPaid: const Money(23000),
    orderTypeName: 'تيك أواي',
    customerName: 'نهى عادل',
    createdAt: DateTime(2026, 12, 8, 13, 48),
    itemsCount: 2,
  ),
  PosOrder(
    id: 146,
    orderNumber: '146',
    status: 'paid',
    orderStatus: 'completed',
    total: const Money(13100),
    amountPaid: const Money(13100),
    orderTypeName: 'توصيل',
    customerName: 'كريم مجدي',
    createdAt: DateTime(2026, 12, 8, 13, 21),
    itemsCount: 3,
  ),
];

final _deliveryOrders = _orders.where((o) => o.orderTypeName == 'توصيل').toList();

const _tables = [
  PosTable(
    id: 1,
    code: '07',
    areaName: 'الصالة الرئيسية',
    seats: 4,
    state: TableState.running,
    pax: 4,
    runningTotal: Money(46603),
    runningMinutes: 34,
    waiterName: 'أحمد',
    orderNumber: '148',
    hasKot: true,
  ),
  PosTable(id: 2, code: '08', areaName: 'الصالة الرئيسية', seats: 2),
  PosTable(
    id: 3,
    code: '09',
    areaName: 'الصالة الرئيسية',
    seats: 6,
    state: TableState.lockedByOther,
    lockedByName: 'منى',
  ),
  PosTable(
    id: 4,
    code: '10',
    areaName: 'الصالة الرئيسية',
    seats: 4,
    state: TableState.lockedByMe,
    lockedByName: 'أحمد',
  ),
  PosTable(id: 5, code: '11', areaName: 'الصالة الرئيسية', seats: 4),
  PosTable(id: 6, code: '12', areaName: 'الصالة الرئيسية', seats: 2),
];

final _kots = [
  Kot(
    id: 1,
    number: 'K-91',
    orderNumber: '148',
    status: 'pending',
    items: const [
      KotItem(id: 1, name: 'مشوي مشكل', quantity: 1, status: 'pending'),
      KotItem(id: 2, name: 'عصير مانجو', quantity: 2, status: 'pending'),
    ],
    tableName: '07',
    orderTypeName: 'صالة',
    placedAt: DateTime(2026, 12, 8, 14, 12),
    ageMinutes: 20,
  ),
  Kot(
    id: 2,
    number: 'K-92',
    orderNumber: '149',
    status: 'preparing',
    items: const [KotItem(id: 3, name: 'كباب لحم', quantity: 2, status: 'preparing')],
    orderTypeName: 'تيك أواي',
    placedAt: DateTime(2026, 12, 8, 14, 22),
    ageMinutes: 10,
  ),
];

const _customers = [
  Customer(
    id: 1,
    name: 'نهى عادل',
    phone: '0100 123 4567',
    ordersCount: 14,
    totalSpent: Money(482000),
    due: Money(0),
    lastOrderAt: null,
  ),
  Customer(
    id: 2,
    name: 'كريم مجدي',
    phone: '0111 987 6543',
    ordersCount: 6,
    totalSpent: Money(174500),
    due: Money(12000),
    lastOrderAt: null,
  ),
];

const _kpis = ReportKpis(
  netSales: Money(4826000),
  grossSales: Money(5010000),
  refunds: Money(184000),
  tax: Money(592000),
  orders: 96,
  averageOrder: Money(50271),
  canceledOrders: 3,
  canceledValue: Money(64000),
);

final _report = SalesReport(
  kpis: _kpis,
  previous: _kpis,
  points: const [
    ChartPoint(label: '12م', sales: Money(320000), orders: 6),
    ChartPoint(label: '1م', sales: Money(410000), orders: 8),
    ChartPoint(label: '2م', sales: Money(520000), orders: 9),
    ChartPoint(label: '3م', sales: Money(610000), orders: 11),
    ChartPoint(label: '4م', sales: Money(480000), orders: 8),
    ChartPoint(label: '5م', sales: Money(560000), orders: 10),
  ],
  paymentMethods: const [
    BreakdownRow(label: 'نقدي', amount: Money(2760000), count: 52, share: 57),
    BreakdownRow(label: 'فيزا', amount: Money(1580000), count: 31, share: 33),
    BreakdownRow(label: 'محفظة', amount: Money(486000), count: 13, share: 10),
  ],
  orderTypes: const [
    BreakdownRow(label: 'صالة', amount: Money(2410000), count: 44, share: 50),
    BreakdownRow(label: 'تيك أواي', amount: Money(1450000), count: 29, share: 30),
    BreakdownRow(label: 'توصيل', amount: Money(966000), count: 23, share: 20),
  ],
  topItems: const [
    TopItem(name: 'مشوي مشكل', quantity: 38, sales: Money(703000), share: 15),
    TopItem(name: 'شيش طاووق', quantity: 44, sales: Money(528000), share: 11),
  ],
  periodLabel: 'اليوم',
  branchLabel: 'فرع السويس',
);

final _session = CashSession(
  id: 1,
  openingBalance: const Money(50000),
  cashSales: const Money(2760000),
  cardSales: const Money(1580000),
  walletSales: const Money(486000),
  deliveryAppSales: const Money(966000),
  creditSales: Money.zero,
  refunds: const Money(184000),
  cashIn: const Money(200000),
  cashOut: const Money(60000),
  ordersCount: 96,
  openedAt: DateTime(2026, 12, 8, 8, 0),
  openedByName: 'أحمد',
  deviceName: 'كاشير 1',
  status: 'open',
);

final _movements = [
  CashMovement(
    id: 1,
    kind: 'in',
    amount: const Money(200000),
    reason: 'إيداع للدرج',
    userName: 'أحمد',
    at: DateTime(2026, 12, 8, 10, 15),
  ),
  CashMovement(
    id: 2,
    kind: 'out',
    amount: const Money(60000),
    reason: 'مشتريات خضر',
    userName: 'منى',
    at: DateTime(2026, 12, 8, 12, 40),
  ),
];
