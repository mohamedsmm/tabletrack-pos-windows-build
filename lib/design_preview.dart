import 'dart:convert';

// Capture harness: renders one screen inside the shell frame with sample data
// so it can be screenshotted and compared against the design.
//   ?screen=sale|pay|orders|floor|kitchen|delivery|customers|reports|refund|shift
//   ?theme=light|dark
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app/providers.dart';
import 'core/session/session.dart';
import 'features/platforms/controllers/providers.dart';
import 'features/platforms/domain/models.dart';
import 'features/platforms/ui/platform_links_screen.dart';
import 'features/platforms/ui/platform_orders_screen.dart';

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
import 'features/delivery/domain/models.dart';
import 'core/json.dart';
import 'design_preview_live.dart';
import 'features/floor/domain/models.dart';
import 'features/floor/ui/floor_view.dart';
import 'features/kitchen/domain/models.dart';
import 'features/kitchen/ui/kitchen_view.dart';
import 'features/orders/domain/filter.dart';
import 'features/orders/domain/models.dart';
import 'features/refund/domain/models.dart';
import 'features/orders/ui/orders_view.dart';
import 'features/refund/ui/refund_view.dart';
import 'features/receipt/domain/receipt_options.dart';
import 'features/receipt/ui/receipt_screen.dart';
import 'features/receipt/ui/receipt_settings_view.dart';
import 'features/sale/ui/pay_screen.dart';
import 'features/reports/domain/models.dart';
import 'features/reports/ui/reports_view.dart';
import 'features/sale/domain/cart.dart';
import 'features/sale/domain/sale_state.dart';
import 'features/sale/ui/main_view.dart';
import 'features/settings/manager/manager_overview.dart';
import 'features/staff/domain/models.dart';
import 'features/settings/manager/sections/dashboard_managed_section.dart';
import 'features/settings/manager/sections/floor_section.dart';
import 'features/settings/manager/sections/roles_section.dart';
import 'features/settings/manager/sections/simple_sections.dart';
import 'features/menu/ui/menu_proof.dart';
import 'features/settings/manager/sections/taxes_proof.dart';
import 'features/settings/manager/manager_shell.dart';
import 'features/settings/manager/sections/operations_sections.dart';
import 'features/settings/manager/sections/taxes_section.dart';
import 'features/printers/domain/models.dart';
import 'features/taxes/domain/models.dart';
import 'features/shift/domain/models.dart';
import 'features/shift/ui/shift_view.dart';

void main() {
  final params = Uri.base.queryParameters;
  final screen = params['screen'] ?? 'sale';
  final dark = params['theme'] == 'dark';
  Palette.useAccent(Palette.brand, dark: dark);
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
        'settings' || 'settings-taxes' || 'settings-orders' || 'settings-kitchens' || 'settings-delivery' || 'settings-receipt' || 'settings-profile' || 'settings-roles' || 'settings-areas' || 'settings-backup' || 'settings-exports' => 8,
        'settings-taxes-proof' || 'settings-taxes-proof-edit' => 8,
        'settings-menu-proof' || 'settings-menu-proof-edit' => 9,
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
        'platform-links' || 'platform-links-new' => ProviderScope(
            overrides: [
              platformLinksProvider.overrideWith((ref) async => [
                    if (name == 'platform-links')
                      PlatformLink.fromJson(const {'id': 1, 'provider': 'twista', 'store_name': 'مطعم الشيف', 'is_active': true}),
                  ]),
            ],
            child: const PlatformLinksScreen(),
          ),
        'platform-orders' => ProviderScope(
            overrides: [
              platformLinksProvider.overrideWith((ref) async => [
                    PlatformLink.fromJson(const {'id': 1, 'provider': 'twista', 'store_name': 'مطعم الشيف', 'is_active': true}),
                  ]),
              platformOrdersProvider.overrideWith((ref) async => _platformOrders),
              platformSelectedOrderProvider.overrideWith(_PreviewSelectedOrder.new),
              sessionProvider.overrideWith(_PreviewSession.new),
            ],
            child: const PlatformOrdersScreen(),
          ),
        'pay' => const PayScreen(
            total: Money(35000),
            due: Money(35000),
            orderNumber: '151',
            typeLabel: 'صالة',
            methods: ['cash', 'card', 'upi', 'bank_transfer', 'due'],
          ),
        'settings' => ManagerSettingsView(
            selected: 'overview',
            onSelect: (_) {},
            title: 'الرئيسية',
            subtitle: 'حالة المطعم والأجهزة',
            badges: const {
              'taxes': (label: '2', tone: PillTone.neutral),
              'payments': (label: '4', tone: PillTone.neutral),
              'printers': (label: '1 غير متصل', tone: PillTone.warn),
              'staff': (label: '12', tone: PillTone.neutral),
              'devices': (label: '2/3', tone: PillTone.neutral),
              'license': (label: 'تجربة', tone: PillTone.warn),
            },
            body: ManagerOverviewView(data: _overview, onOpen: (_) {}),
          ),
        'settings-taxes' => ManagerSettingsView(
            selected: 'taxes',
            onSelect: (_) {},
            title: 'الضرائب والرسوم',
            subtitle: 'طريقة الحساب والنسب',
            body: TaxesSectionView(
              settings: _taxSettings,
              onMode: (_) {},
              onInclusive: (_) {},
              onChargesInBase: (_) {},
              onAddTax: () {},
              onEditTax: (_) {},
              onDeleteTax: (_) {},
            ),
          ),
        'settings-menu-proof' || 'settings-menu-proof-edit' => ManagerSettingsView(
            selected: 'menu',
            onSelect: (_) {},
            title: 'المنيو',
            subtitle: 'محفوظ على الجهاز',
            body: MenuProofScreen(
              mode: name == 'settings-menu-proof-edit' ? 'edit' : 'read',
            ),
          ),
        'settings-taxes-proof' || 'settings-taxes-proof-edit' => ManagerSettingsView(
            selected: 'taxes',
            onSelect: (_) {},
            title: 'الضرائب والرسوم',
            subtitle: 'محفوظة على الجهاز',
            body: TaxesProofScreen(
              mode: name == 'settings-taxes-proof-edit' ? 'edit' : 'read',
            ),
          ),
        'settings-orders' => ManagerSettingsView(
            selected: 'orderTypes',
            onSelect: (_) {},
            title: 'أنواع الطلبات',
            subtitle: 'الأنواع المتاحة على شاشة البيع',
            body: const OrderTypesView(types: _orderTypes, settings: _taxSettings),
          ),
        'settings-kitchens' => ManagerSettingsView(
            selected: 'kitchens',
            onSelect: (_) {},
            title: 'محطات المطبخ',
            subtitle: 'المحطات وطابعاتها',
            body: const KitchensView(kitchens: _kitchens, printers: _kitchenPrinters),
          ),
        'settings-delivery' => ManagerSettingsView(
            selected: 'delivery',
            onSelect: (_) {},
            title: 'التوصيل',
            subtitle: 'الرسوم وشرائح المسافة',
            body: const DeliveryFeesView(settings: _delivery),
          ),
        'settings-exports' => ManagerSettingsView(
            selected: 'exports',
            onSelect: (_) {},
            title: 'التصدير والاستيراد',
            subtitle: 'ملفات CSV للبيانات',
            body: const DashboardManagedSection(
              title: 'التصدير والاستيراد',
              summary: 'تصدير أقسام البيانات إلى ملف CSV، واستيرادها مرة أخرى بعد مراجعتها.',
              items: [
                'التصدير يشمل الأصناف، الموظفين، العملاء والطلبات حسب القسم المختار.',
                'الاستيراد يمر بمراجعة قبل التطبيق، فلا يدخل شيء بالخطأ.',
                'الملفات تُنزّل وتُرفع من لوحة التحكم.',
              ],
            ),
          ),
        'settings-backup' => ManagerSettingsView(
            selected: 'backup',
            onSelect: (_) {},
            title: 'النسخ الاحتياطي',
            subtitle: 'نسخة من قاعدة بيانات الجهاز',
            body: BackupView(
              last: (path: r'D:\backups\tabletrack-pos-20261211-0210.sqlite', at: DateTime(2026, 12, 11, 2, 10)),
              card: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0x0F000000),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Expanded(child: Text('قاعدة بيانات الجهاز', style: T.small)),
                    SoftButton(label: 'نسخة الآن', icon: Icons.save_outlined, onTap: () {}),
                  ],
                ),
              ),
            ),
          ),
        'settings-areas' => ManagerSettingsView(
            selected: 'areas',
            onSelect: (_) {},
            title: 'الصالات والطاولات',
            subtitle: 'تقسيم الصالة وعدد الكراسي',
            body: AreasView(
              areas: const [
                Area(id: 1, name: 'الصالة الرئيسية'),
                Area(id: 2, name: 'التراس'),
                Area(id: 3, name: 'الدور الثاني'),
              ],
              tables: const [
                PosTable(id: 1, code: 'T1', areaName: 'الصالة الرئيسية', areaId: 1, seats: 4),
                PosTable(id: 2, code: 'T2', areaName: 'الصالة الرئيسية', areaId: 1, seats: 2),
                PosTable(id: 3, code: 'T3', areaName: 'التراس', areaId: 2, seats: 6),
                PosTable(id: 4, code: 'T4', areaName: 'الدور الثاني', areaId: 3, seats: 4),
              ],
              onAddArea: () {},
              onEditArea: (_) {},
              onDeleteArea: (_) {},
              onAddTable: () {},
              onEditTable: (_) {},
              onDeleteTable: (_) {},
            ),
          ),
        'settings-roles' => ManagerSettingsView(
            selected: 'roles',
            onSelect: (_) {},
            title: 'الأدوار',
            subtitle: 'أسماء الأدوار وعدد الموظفين',
            body: RolesView(
              roles: [
                StaffRole(id: 1, name: 'مدير', usersCount: 2, permissions: ['a', 'b', 'c', 'd', 'e', 'f']),
                StaffRole(id: 2, name: 'كاشير', usersCount: 7, permissions: ['a', 'b', 'c']),
                StaffRole(id: 3, name: 'ويتر', usersCount: 3),
              ],
              onAdd: () {},
              onEdit: (_) {},
              onDelete: (_) {},
            ),
          ),
        'settings-profile' => ManagerSettingsView(
            selected: 'profile',
            onSelect: (_) {},
            title: 'ملف المطعم',
            subtitle: 'بيانات هذا الفرع',
            body: RestaurantProfileView(
              name: 'مطعم الكشري',
              branchName: 'فرع السويس',
              restaurantId: '12',
              branchId: '3',
              currency: 'ج.م',
              timezone: 'Africa/Cairo',
              language: 'العربية',
              planName: 'الخطة السنوية',
              planState: 'نشطة حتى 1 مارس 2027',
              roles: const ['مدير', 'كاشير'],
              onEditName: () {},
            ),
          ),
        'settings-receipt' => ManagerSettingsView(
            selected: 'receipt',
            onSelect: (_) {},
            title: 'الإيصال',
            subtitle: 'ما يظهر على الفاتورة',
            body: const ReceiptOptionsView(options: ReceiptOptions()),
          ),
        'receipt' => const ReceiptScreen(),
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
                onActivate: () {},
          ),
        'activate' => ActivateView(
            state: const ActivationState(
              serverUrl: 'https://pos.icodet.net',
              code: '482913',
            ),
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
            selected: _orders.first,
            kots: _orderKots,
            onSelect: (_) {},
            onAccept: (_) {},
            onReject: (_) {},
            onMarkReady: (_) {},
          ),
        'floor' => FloorView(
            tables: _liveTablesEnriched,
            reservations: _liveReservations,
            order: _liveOrder,
            onlineOrder: _floorOnline,
            selected: _liveTables.firstWhere((table) => table.isRunning,
                orElse: () => _liveTables.first),
            onSelect: (_) {},
            onRefresh: () {},
          ),
        'kitchen' => KitchenView(
            tickets: _kots,
            onRefresh: () {},
            now: DateTime(2026, 12, 8, 14, 32),
          ),
        'delivery' => Row(
            children: [
              Expanded(
                  child: DeliveryView(
                      orders: _deliveryOrders,
                      executives: _couriers,
                      onRefresh: () {})),
              const SizedBox(width: 12),
              SizedBox(width: 360, child: CouriersPanel(executives: _couriers)),
            ],
          ),
        'customers' => CustomersView(
            customers: _liveCustomers,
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
        'refund' => Center(
            child: SizedBox(
              width: 440,
              height: 640,
              child: RefundPanel(
                order: _orders.first,
                items: [
                  for (final line in _orders.first.items)
                    ReturnableItem(
                      orderItemId: line.id,
                      name: line.name,
                      quantity: line.quantity,
                      returned: 0,
                      returnable: line.quantity,
                      unitRefund: line.price,
                    ),
                ],
                reasons: _refundReasons,
                onSubmit: (_) {},
                onClose: () {},
              ),
            ),
          ),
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
            onClear: () {},
            onChangeOrderLine: (_, _) {},
            onBill: () {},
            onOrderType: (_) {},
            onPax: (_) {},
            onDiscount: () {},
            onSendToKitchen: () {},
            onHold: () {},
            onPay: () {},
            onPickTable: () {},
            onPickDelivery: () {},
            onPickCustomer: () {},
            onPickWaiter: () {},
            onEditNote: () {},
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
    id: 151,
    orderNumber: '151',
    status: 'kot',
    orderStatus: 'confirmed',
    total: const Money(71250),
    amountPaid: Money.zero,
    orderTypeName: 'صالة',
    orderTypeSlug: 'dine_in',
    tableName: '4',
    customerName: 'طاولة 4',
    pax: 3,
    cashierName: 'كريم',
    source: 'pos',
    createdAt: DateTime(2026, 12, 8, 12, 48),
    itemsCount: 6,
    items: const [
      OrderLine(id: 1, name: 'مشكل مشويات', quantity: 1, price: Money(39000)),
      OrderLine(id: 2, name: 'ليمون بالنعناع', quantity: 2, price: Money(7000)),
      OrderLine(id: 3, name: 'أم علي', quantity: 3, price: Money(7500)),
    ],
  ),
  PosOrder(
    id: 152,
    orderNumber: '152',
    status: 'placed',
    orderStatus: 'placed',
    total: const Money(38640),
    amountPaid: Money.zero,
    orderTypeName: 'توصيل',
    orderTypeSlug: 'delivery',
    customerName: 'منى سعيد',
    customerPhone: '0100 123 4567',
    source: 'online',
    createdAt: DateTime(2026, 12, 8, 14, 30),
    itemsCount: 3,
    items: const [
      OrderLine(id: 4, name: 'شاورما لحمة', quantity: 2, price: Money(12000)),
      OrderLine(id: 5, name: 'بطاطس محمرة', quantity: 1, price: Money(6000)),
      OrderLine(id: 6, name: 'بيبسي', quantity: 2, price: Money(2500)),
    ],
  ),
  PosOrder(
    id: 153,
    orderNumber: '153',
    status: 'ready',
    orderStatus: 'confirmed',
    total: const Money(13100),
    amountPaid: const Money(13100),
    orderTypeName: 'استلام',
    orderTypeSlug: 'takeaway',
    customerName: 'عميل الكشك',
    source: 'pos',
    createdAt: DateTime(2026, 12, 8, 14, 31),
    itemsCount: 1,
    items: const [OrderLine(id: 7, name: 'برجر لحم', quantity: 1, price: Money(13100))],
  ),
  PosOrder(
    id: 150,
    orderNumber: '150',
    status: 'billed',
    orderStatus: 'confirmed',
    total: const Money(29800),
    amountPaid: Money.zero,
    orderTypeName: 'توصيل',
    orderTypeSlug: 'delivery',
    customerName: 'أحمد فتحي',
    source: 'platform',
    createdAt: DateTime(2026, 12, 8, 14, 6),
    itemsCount: 3,
    items: const [
      OrderLine(id: 8, name: 'شاورما فراخ', quantity: 2, price: Money(9900)),
      OrderLine(id: 9, name: 'تبولة', quantity: 1, price: Money(10000)),
    ],
  ),
  PosOrder(
    id: 149,
    orderNumber: '149',
    status: 'kot',
    orderStatus: 'confirmed',
    total: const Money(24500),
    amountPaid: const Money(24500),
    orderTypeName: 'استلام',
    orderTypeSlug: 'takeaway',
    customerName: 'ياسمين علي',
    source: 'online',
    createdAt: DateTime(2026, 12, 8, 14, 14),
    itemsCount: 3,
    items: const [
      OrderLine(id: 10, name: 'فتة شاورما', quantity: 1, price: Money(15500)),
      OrderLine(id: 11, name: 'عصير مانجو', quantity: 2, price: Money(4500)),
    ],
  ),
  PosOrder(
    id: 148,
    orderNumber: '148',
    status: 'paid',
    orderStatus: 'completed',
    total: const Money(118460),
    amountPaid: const Money(118460),
    orderTypeName: 'صالة',
    orderTypeSlug: 'dine_in',
    tableName: '7',
    customerName: 'طاولة 7',
    pax: 4,
    cashierName: 'كريم',
    source: 'pos',
    createdAt: DateTime(2026, 12, 8, 13, 51),
    itemsCount: 4,
    items: const [
      OrderLine(id: 12, name: 'كفتة مشوية', quantity: 2, price: Money(18500)),
      OrderLine(id: 13, name: 'ريش ضاني', quantity: 1, price: Money(42000)),
      OrderLine(id: 14, name: 'بسبوسة', quantity: 4, price: Money(6000)),
    ],
  ),
];

final _orderKots = [
  Kot(
    id: 1,
    number: '1',
    orderNumber: '151',
    status: 'preparing',
    items: const [
      KotItem(id: 1, name: 'مشكل مشويات', quantity: 1, status: 'cooking'),
      KotItem(id: 2, name: 'سلطة خضراء', quantity: 2, status: 'pending'),
      KotItem(id: 3, name: 'ليمون بالنعناع', quantity: 3, status: 'ready'),
    ],
    tableName: '4',
    orderTypeName: 'صالة',
    placedAt: DateTime(2026, 12, 8, 12, 51),
    ageMinutes: 12,
  ),
  Kot(
    id: 2,
    number: '2',
    orderNumber: '151',
    status: 'pending',
    items: const [KotItem(id: 4, name: 'أم علي', quantity: 1, status: 'pending')],
    tableName: '4',
    orderTypeName: 'صالة',
    placedAt: DateTime(2026, 12, 8, 13, 4),
    ageMinutes: 5,
  ),
];

final _deliveryOrders = <PosOrder>[
  PosOrder(
    id: 201,
    orderNumber: '159',
    status: 'open',
    orderStatus: 'open',
    total: const Money(31800),
    amountPaid: Money.zero,
    orderTypeName: 'توصيل',
    customerName: 'رنا فوزي',
    deliveryAddress: 'المعادي الجديدة 2.4 كم',
    deliveryStatus: 'preparing',
    source: 'كاشير',
    createdAt: DateTime(2026, 12, 8, 14, 26),
    itemsCount: 3,
  ),
  PosOrder(
    id: 202,
    orderNumber: '156',
    status: 'open',
    orderStatus: 'open',
    total: const Money(27400),
    amountPaid: const Money(27400),
    orderTypeName: 'توصيل',
    customerName: 'سلمى رضا',
    deliveryAddress: 'دجلة · 3.1 كم',
    deliveryStatus: 'preparing',
    source: 'منصة طلبات',
    createdAt: DateTime(2026, 12, 8, 14, 21),
    itemsCount: 2,
  ),
  PosOrder(
    id: 203,
    orderNumber: '161',
    status: 'open',
    orderStatus: 'open',
    total: const Money(45550),
    amountPaid: Money.zero,
    orderTypeName: 'توصيل',
    customerName: 'كريم مجدي',
    deliveryAddress: 'زهراء المعادي · 4.6 كم',
    deliveryStatus: 'ready_for_pickup',
    source: 'كاشير',
    createdAt: DateTime(2026, 12, 8, 14, 15),
    itemsCount: 4,
  ),
  PosOrder(
    id: 204,
    orderNumber: '162',
    status: 'open',
    orderStatus: 'open',
    total: const Money(18900),
    amountPaid: const Money(18900),
    orderTypeName: 'توصيل',
    customerName: 'نهى عادل',
    deliveryAddress: 'المعادي · شارع 9 · 1.2 كم',
    deliveryStatus: 'ready_for_pickup',
    source: 'أونلاين',
    createdAt: DateTime(2026, 12, 8, 14, 18),
    itemsCount: 2,
  ),
  PosOrder(
    id: 205,
    orderNumber: '150',
    status: 'open',
    orderStatus: 'open',
    total: const Money(29800),
    amountPaid: const Money(29800),
    orderTypeName: 'توصيل',
    customerName: 'أحمد فتحي',
    deliveryAddress: 'زهراء المعادي · 3.8 كم',
    deliveryStatus: 'on_the_way',
    source: 'منصة طلبات',
    createdAt: DateTime(2026, 12, 8, 14, 0),
    itemsCount: 3,
  ),
  PosOrder(
    id: 206,
    orderNumber: '160',
    status: 'open',
    orderStatus: 'open',
    total: const Money(24500),
    amountPaid: Money.zero,
    orderTypeName: 'توصيل',
    customerName: 'مروة سعيد',
    deliveryAddress: 'المعادي · شارع 77 · 2 كم',
    deliveryStatus: 'on_the_way',
    source: 'كاشير',
    createdAt: DateTime(2026, 12, 8, 14, 14),
    itemsCount: 2,
  ),
];

const _couriers = [
  DeliveryExecutive(
      id: 1,
      name: 'محمد سعيد',
      phone: '0100',
      status: 'on_delivery',
      deliveriesToday: 6,
      cashCollected: Money(0)),
  DeliveryExecutive(
      id: 2,
      name: 'إسلام حسن',
      phone: '0101',
      status: 'available',
      deliveriesToday: 5,
      cashCollected: Money(61500)),
  DeliveryExecutive(
      id: 3,
      name: 'عمرو خالد',
      phone: '0102',
      status: 'available',
      deliveriesToday: 3,
      cashCollected: Money(0)),
  DeliveryExecutive(
      id: 4,
      name: 'حسن عبده',
      phone: '0103',
      status: 'on_delivery',
      deliveriesToday: 4,
      cashCollected: Money(0)),
  DeliveryExecutive(
      id: 5,
      name: 'شريف نبيل',
      phone: '0104',
      status: 'inactive',
      deliveriesToday: 0,
      cashCollected: Money(0)),
];

final _liveTables = asMapList(jsonDecode(kLiveTablesJson))
    .map(PosTable.fromJson)
    .toList(growable: false);

final _liveReservations = asMapList(jsonDecode(kLiveReservationsJson))
    .map(Reservation.fromJson)
    .toList(growable: false);

final _liveOrders = asMapList(jsonDecode(kLiveOrdersJson))
    .map(PosOrder.fromJson)
    .toList(growable: false);

final _liveCustomers = asMapList(jsonDecode(kLiveCustomersJson))
    .map(Customer.fromJson)
    .toList(growable: false);

/// Same enrichment the floor screen does: match each running table to its open
/// order by table id and fill the amount, pax and waiter.
final _liveTablesEnriched = <PosTable>[
  for (final table in _liveTables)
    if (_orderForTable(table.id) != null)
      PosTable(
        id: table.id,
        code: table.code,
        areaName: table.areaName,
        areaId: table.areaId,
        seats: table.seats,
        state: table.state,
        lockedByName: table.lockedByName,
        orderNumber: _orderForTable(table.id)!.orderNumber,
        runningTotal: _orderForTable(table.id)!.total,
        pax: table.pax > 0 ? table.pax : _orderForTable(table.id)!.pax,
        runningMinutes: table.runningMinutes,
        waiterName: table.waiterName ?? _orderForTable(table.id)!.cashierName,
        hasKot: table.hasKot,
      )
    else
      table,
];

PosOrder? _orderForTable(int tableId) {
  PosOrder? newest;
  for (final order in _liveOrders) {
    if (order.tableId != tableId) continue;
    if (newest == null || order.id > newest.id) newest = order;
  }
  return newest;
}

final _liveOrder = _liveOrders.isEmpty ? null : _liveOrders.first;

const _refundReasons = [
  RefundReason(id: 1, reason: 'جودة الطعام'),
  RefundReason(id: 2, reason: 'صنف غير مطابق للطلب'),
  RefundReason(id: 3, reason: 'تأخير في التوصيل'),
  RefundReason(id: 4, reason: 'خطأ من الكاشير'),
  RefundReason(id: 5, reason: 'طلب العميل'),
  RefundReason(id: 6, reason: 'صنف تالف'),
];

final _floorOrder = PosOrder(
  id: 148,
  orderNumber: '148',
  status: 'open',
  orderStatus: 'open',
  total: const Money(46603),
  amountPaid: Money.zero,
  tableName: '07',
  items: const [
    OrderLine(id: 1, name: 'شاورما فراخ', quantity: 2, price: Money(9000)),
    OrderLine(id: 2, name: 'مشكل مشويات', quantity: 1, price: Money(21000)),
    OrderLine(id: 3, name: 'عصير مانجو', quantity: 2, price: Money(4500)),
  ],
);

final _floorOnline = PosOrder(
  id: 152,
  orderNumber: '152',
  status: 'placed',
  orderStatus: 'placed',
  total: const Money(38640),
  amountPaid: Money.zero,
  tableName: '9',
  customerName: 'مني',
  source: 'online',
  createdAt: DateTime(2026, 12, 8, 14, 30),
);

const _reservations = [
  Reservation(
      id: 1,
      name: 'عائلة سامي',
      tableCode: '3',
      partySize: 4,
      time: '12:30',
      status: 'وصل'),
  Reservation(
      id: 2,
      name: 'م. هشام عادل',
      tableCode: '4',
      partySize: 3,
      time: '13:30',
      status: 'مؤكد'),
  Reservation(
      id: 3,
      name: 'شركة النيل للتجارة',
      tableCode: '11',
      partySize: 8,
      time: '14:00',
      status: 'مؤكد'),
  Reservation(
      id: 4,
      name: 'سارة محمود',
      tableCode: '2',
      partySize: 2,
      time: '15:00',
      status: 'مؤكد'),
  Reservation(
      id: 5,
      name: 'د. أيمن فاروق',
      tableCode: '1',
      partySize: 2,
      time: '20:00',
      status: 'مؤكد'),
];

const _tables = [
  PosTable(
    id: 1,
    code: '1',
    areaName: 'الصالة الرئيسية',
    seats: 2,
  ),
  PosTable(
    id: 2,
    code: '2',
    areaName: 'الصالة الرئيسية',
    seats: 2,
    state: TableState.running,
    pax: 2,
    runningTotal: Money(17500),
    runningMinutes: 8,
    waiterName: 'منى',
    orderNumber: '154',
    hasKot: true,
  ),
  PosTable(
    id: 3,
    code: '3',
    areaName: 'الصالة الرئيسية',
    seats: 4,
  ),
  PosTable(
    id: 4,
    code: '4',
    areaName: 'الصالة الرئيسية',
    seats: 4,
    state: TableState.running,
    pax: 3,
    runningTotal: Money(74054),
    runningMinutes: 12,
    waiterName: 'كريم',
    orderNumber: '151',
    hasKot: true,
  ),
  PosTable(
    id: 5,
    code: '5',
    areaName: 'الصالة الرئيسية',
    seats: 6,
  ),
  PosTable(
    id: 6,
    code: '6',
    areaName: 'الصالة الرئيسية',
    seats: 4,
  ),
  PosTable(
    id: 7,
    code: '7',
    areaName: 'الصالة الرئيسية',
    seats: 6,
    state: TableState.running,
    pax: 4,
    runningTotal: Money(103400),
    runningMinutes: 41,
    waiterName: 'يوسف',
    orderNumber: '148',
    hasKot: true,
  ),
  PosTable(
    id: 8,
    code: '8',
    areaName: 'الصالة الرئيسية',
    seats: 4,
    state: TableState.running,
    pax: 2,
    runningTotal: Money(49700),
    runningMinutes: 27,
    waiterName: 'كريم',
    orderNumber: '157',
    hasKot: true,
  ),
  PosTable(
    id: 9,
    code: '9',
    areaName: 'الصالة الرئيسية',
    seats: 2,
    state: TableState.running,
    pax: 2,
    runningTotal: Money(37600),
    runningMinutes: 19,
    waiterName: 'منى',
    orderNumber: '155',
    hasKot: true,
  ),
  PosTable(
    id: 10,
    code: '10',
    areaName: 'الصالة الرئيسية',
    seats: 2,
  ),
  PosTable(
    id: 11,
    code: '11',
    areaName: 'الصالة الرئيسية',
    seats: 8,
  ),
  PosTable(
    id: 12,
    code: '12',
    areaName: 'الصالة الرئيسية',
    seats: 4,
  ),
  PosTable(
    id: 13,
    code: '20',
    areaName: 'التراس',
    seats: 4,
    state: TableState.running,
    pax: 4,
    runningTotal: Money(46000),
    runningMinutes: 15,
    waiterName: 'يوسف',
    orderNumber: '158',
    hasKot: true,
  ),
  PosTable(
    id: 14,
    code: '21',
    areaName: 'التراس',
    seats: 4,
  ),
  PosTable(
    id: 15,
    code: '22',
    areaName: 'التراس',
    seats: 4,
  ),
  PosTable(
    id: 16,
    code: '23',
    areaName: 'التراس',
    seats: 2,
  ),
  PosTable(
    id: 17,
    code: '24',
    areaName: 'التراس',
    seats: 6,
  ),
  PosTable(
    id: 18,
    code: '25',
    areaName: 'التراس',
    seats: 6,
  ),
  PosTable(
    id: 19,
    code: 'V1',
    areaName: 'VIP',
    seats: 8,
  ),
  PosTable(
    id: 20,
    code: 'V2',
    areaName: 'VIP',
    seats: 6,
  ),
];

final _kots = [
  Kot(
    id: 1,
    number: '1',
    orderNumber: '156',
    status: 'pending',
    items: const [
      KotItem(
          id: 1,
          name: 'فتة شاورما',
          quantity: 2,
          status: 'pending',
          modifiers: ['الصوص على الجنب']),
      KotItem(id: 2, name: 'حمص بالطحينة', quantity: 1, status: 'pending'),
    ],
    tableName: '4',
    orderTypeName: 'صالة',
    customerName: 'سلمى رضا',
    placeName: 'توصيل',
    placedAt: DateTime(2026, 12, 8, 14, 23),
    ageMinutes: 9,
  ),
  Kot(
    id: 2,
    number: '2',
    orderNumber: '151',
    status: 'pending',
    items: const [
      KotItem(id: 3, name: 'أم علي', quantity: 1, status: 'pending', modifiers: ['بدون مكسرات · حساسية']),
    ],
    tableName: '4',
    orderTypeName: 'صالة',
    customerName: 'كريم',
    placeName: 'صالة',
    placedAt: DateTime(2026, 12, 8, 14, 28),
    ageMinutes: 4,
  ),
  Kot(
    id: 3,
    number: '1',
    orderNumber: '153',
    status: 'pending',
    items: const [
      KotItem(id: 4, name: 'برجر لحم', quantity: 1, status: 'pending', modifiers: ['جبنة شيدر · مستوى استواء متوسط']),
      KotItem(id: 5, name: 'بطاطس محمرة', quantity: 1, status: 'pending'),
    ],
    orderTypeName: 'استلام',
    customerName: 'عميل الكشك',
    placeName: 'كشك',
    placedAt: DateTime(2026, 12, 8, 14, 31),
    ageMinutes: 1,
  ),
  Kot(
    id: 4,
    number: '1',
    orderNumber: '157',
    status: 'preparing',
    items: const [
      KotItem(id: 6, name: 'كفتة مشوية', quantity: 2, status: 'preparing', modifiers: ['سوا زيادة']),
      KotItem(id: 7, name: 'ريش ضاني', quantity: 1, status: 'pending'),
      KotItem(id: 8, name: 'أرز بالشعرية', quantity: 2, status: 'ready'),
      KotItem(id: 9, name: 'سجق إسكندراني', quantity: 1, status: 'pending'),
    ],
    tableName: '8',
    orderTypeName: 'صالة',
    customerName: 'كريم',
    placeName: 'صالة',
    placedAt: DateTime(2026, 12, 8, 14, 5),
    ageMinutes: 27,
  ),
  Kot(
    id: 5,
    number: '1',
    orderNumber: '151',
    status: 'preparing',
    items: const [
      KotItem(id: 10, name: 'مشكل مشويات', quantity: 1, status: 'preparing'),
      KotItem(id: 11, name: 'سلطة خضراء', quantity: 2, status: 'ready'),
      KotItem(id: 12, name: 'ليمون بالنعناع', quantity: 3, status: 'ready'),
    ],
    tableName: '4',
    orderTypeName: 'صالة',
    customerName: 'كريم',
    placeName: 'صالة',
    placedAt: DateTime(2026, 12, 8, 14, 20),
    ageMinutes: 12,
  ),
  Kot(
    id: 6,
    number: '1',
    orderNumber: '149',
    status: 'ready',
    items: const [
      KotItem(id: 13, name: 'شاورما لحم', quantity: 1, status: 'ready'),
      KotItem(id: 14, name: 'عصير مانجو', quantity: 2, status: 'ready', modifiers: ['وسط']),
    ],
    tableName: '1',
    orderTypeName: 'صالة',
    customerName: 'ياسين علي',
    placeName: 'صالة',
    placedAt: DateTime(2026, 12, 8, 14, 10),
    ageMinutes: 18,
  ),
  Kot(
    id: 7,
    number: '1',
    orderNumber: '158',
    status: 'ready',
    items: const [
      KotItem(id: 15, name: 'شيش طاووق', quantity: 2, status: 'ready'),
      KotItem(id: 16, name: 'بابا غنوج', quantity: 1, status: 'ready'),
      KotItem(id: 17, name: 'شاي', quantity: 4, status: 'ready'),
    ],
    tableName: '20',
    orderTypeName: 'صالة',
    customerName: 'يوسف',
    placeName: 'التراس',
    placedAt: DateTime(2026, 12, 8, 14, 17),
    ageMinutes: 15,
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


const _overview = ManagerOverviewData(
  restaurantName: 'مطعم الكشري',
  branchName: 'فرع السويس',
  packageName: 'Growth',
  trialDays: 6,
  trialEndsLabel: 'تنتهي 17 ديسمبر',
  openNow: true,
  openLabel: 'من 08:00 حتى 01:00',
  devicesUsed: 2,
  devicesLimit: 3,
  staffCount: 12,
  taxCount: 2,
  paymentCount: 4,
  printerCount: 4,
  printersOffline: 1,
  online: true,
  lastSyncLabel: 'منذ 12 ثانية',
  pendingUploads: 0,
  roles: ['المالك'],
  capabilities: ['إعدادات المطعم والضرائب والطباعة', 'المنيو والأسعار', 'الموظفون والأكواد'],
  alerts: [
    ManagerAlert(
      text: 'طابعة بار غير متصلة، وتذاكر المطبخ لن تُطبع عليها.',
      tone: PillTone.warn,
      sectionId: 'printers',
    ),
  ],
);

const _taxSettings = TaxSettings(
  mode: 'order',
  inclusive: false,
  chargesInBase: true,
  taxes: [
    Tax(id: 1, name: 'ضريبة القيمة المضافة', percent: 14),
    Tax(id: 2, name: 'ضريبة الخدمة', percent: 12),
  ],
  charges: [
    ServiceCharge(
      name: 'خدمة',
      type: 'percent',
      value: 10,
      orderTypes: ['takeaway', 'dine_in'],
      isTaxable: true,
    ),
  ],
);


const _orderTypes = [
  OrderType(id: 1, slug: 'dine_in', name: 'صالة'),
  OrderType(id: 2, slug: 'takeaway', name: 'تيك أواي'),
  OrderType(id: 3, slug: 'delivery', name: 'توصيل'),
  OrderType(id: 4, slug: 'pickup', name: 'استلام من الفرع'),
];

const _kitchenPrinters = [
  BranchPrinter(id: 1, name: 'طابعة الكاشير', isDefault: true),
  BranchPrinter(id: 2, name: 'طابعة المطبخ'),
  BranchPrinter(id: 3, name: 'طابعة المشويات'),
];

const _kitchens = [
  Kitchen(id: 1, name: 'المطبخ الرئيسي', isDefault: true, printerId: 2),
  Kitchen(id: 2, name: 'المشويات', printerId: 3),
  Kitchen(id: 3, name: 'المشروبات', printerId: null),
];

const _delivery = DeliverySettings(
  feeType: 'fixed',
  fixedFee: Money(1500),
  perDistanceRate: Money(400),
  unit: 'كم',
  freeOver: Money(25000),
  tiers: [
    (from: 0, to: 3, fee: Money(1500)),
    (from: 3, to: 6, fee: Money(2500)),
    (from: 6, to: 10, fee: Money(4000)),
  ],
);

class _PreviewSession extends SessionController {
  @override
  Session build() => Session(permissions: const ['Manage Settings', 'Show Order']);
}

class _PreviewSelectedOrder extends PlatformSelectedOrderController {
  @override
  int? build() => 2;
}

final _platformOrders = [
  for (final (id, status, type, pay, by, unmapped) in const [
    (1, 'pending', 'delivery', 'cash_on_delivery', 'platform', false),
    (2, 'confirmed', 'delivery', 'digital_payment', 'store', true),
    (3, 'processing', 'take_away', 'cash_on_delivery', null, false),
    (4, 'handover', 'delivery', 'digital_payment', 'platform', false),
    (5, 'picked_up', 'delivery', 'digital_payment', 'platform', false),
  ])
    PlatformOrder.fromJson({
      'id': id,
      'provider': 'twista',
      'external_id': '${100450 + id}',
      'status': status,
      'order_type': type,
      'payment_method': pay,
      'payment_status': pay == 'digital_payment' ? 'paid' : 'unpaid',
      'delivered_by': by,
      'total': 180 + id * 45,
      'received_at': DateTime.now().subtract(Duration(minutes: 4 + id * 6)).toIso8601String(),
      'unmapped_item_ids': unmapped ? ['77'] : <String>[],
      'details': {
        'processing_time': status == 'processing' ? 20 : null,
        'note': id == 2 ? 'بدون بصل من فضلك' : null,
        'customer': {
          'name': ['منى', 'كريم', 'سارة', 'هشام', 'نهى'][id - 1],
          'phone': by == 'store' ? '01012345678' : null,
          'address': by == 'store' ? {'text': 'مدينة نصر، شارع عباس العقاد'} : null,
        },
        'items': [
          {'item_id': 10, 'name': 'شاورما لحمة كبير', 'quantity': 2, 'price': 85},
          {'item_id': 77, 'name': 'بطاطس محمرة', 'quantity': 1, 'price': 35},
          {'item_id': 12, 'name': 'بيبسي', 'quantity': 2, 'price': 20},
        ],
      },
    }),
];
