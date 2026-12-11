import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/config/app_config.dart';
import '../core/diag/trace.dart';
import '../core/feedback/alerts_watcher.dart';
import '../core/theme/tokens.dart';
import '../core/sync/ui/sync_toast.dart';
import '../core/ui/widgets.dart';
import '../features/customers/ui/customers_screen.dart';
import '../features/delivery/ui/delivery_screen.dart';
import '../features/devices/ui/devices_screen.dart';
import '../features/floor/ui/floor_screen.dart';
import '../features/kitchen/ui/kitchen_screen.dart';
import '../features/license/ui/license_screen.dart';
import '../features/menu/ui/menu_editor_screen.dart';
import '../features/orders/controllers/providers.dart';
import '../features/orders/ui/orders_screen.dart';
import '../features/payments/ui/payment_methods_screen.dart';
import '../features/platforms/controllers/providers.dart';
import '../features/platforms/ui/platform_links_screen.dart';
import '../features/platforms/ui/platform_orders_screen.dart';
import '../features/receipt/ui/receipt_screen.dart';
import '../features/reports/ui/reports_screen.dart';
import '../features/sale/ui/main_screen.dart';
import '../features/settings/ui/settings_screen.dart';
import '../features/shift/ui/shift_screen.dart';
import '../features/staff/ui/staff_screen.dart';
import '../features/taxes/ui/taxes_screen.dart';
import 'providers.dart';

enum PosPage {
  sale,
  floor,
  orders,
  kitchen,
  delivery,
  platformOrders,
  platformLinks,
  customers,
  reports,
  shift,
  settings,
  receipt,
  staff,
  license,
  menu,
  taxes,
  payments,
  lan,
}

/// The till shell: the navigation rail, the page, the offline banner and the
/// background sync that keeps the outbox moving.
class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key, this.initialPage = PosPage.sale});

  final PosPage initialPage;

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  late PosPage _page = widget.initialPage;
  Timer? _syncTimer;
  Timer? _lockTimer;

  // The last field is the dashboard permission that opens the page; null is open to every signed-in user.
  static const _rail = <(PosPage, IconData, String, String?)>[
    (PosPage.sale, Icons.point_of_sale_outlined, 'البيع', null),
    (PosPage.floor, Icons.table_restaurant_outlined, 'الصالة', null),
    (PosPage.orders, Icons.receipt_outlined, 'الطلبات', null),
    (PosPage.kitchen, Icons.kitchen_outlined, 'المطبخ', 'Manage KOT'),
    (PosPage.delivery, Icons.delivery_dining_outlined, 'التوصيل', 'Show Delivery Executive'),
    (PosPage.platformOrders, Icons.phone_iphone, 'التطبيقات', 'Show Order'),
    (PosPage.customers, Icons.people_outline, 'العملاء', 'Show Customer'),
    (PosPage.reports, Icons.bar_chart, 'التقارير', 'Show Reports'),
    (PosPage.shift, Icons.savings_outlined, 'الوردية', 'Open Cash Register'),
    (PosPage.settings, Icons.tune, 'الإعدادات', null),
  ];

  @override
  void initState() {
    super.initState();
    _syncTimer = Timer.periodic(AppConfig.liveRefresh, (_) {
      _sync();
      _refresh(_page);
      // Kept fresh off its page too: it is what rings for a new online order.
      ref.invalidate(ordersProvider);
      if (ref.read(sessionProvider).can('Show Order')) ref.invalidate(platformOrdersProvider);
    });
    _resetLockTimer();
    Future.microtask(_sync);
    Future.microtask(_warmUp);
  }

  // Loaded right after sign-in, so the busy pages open on data instead of a spinner.
  void _warmUp() {
    final session = ref.read(sessionProvider);
    ref.read(ordersProvider);
    ref.read(orderCountersProvider);
    ref.read(tablesProvider);
    ref.read(openTableOrdersProvider);
    if (session.can('Manage KOT')) ref.read(kitchenProvider);
    if (session.can('Show Delivery Executive')) ref.read(deliveryOrdersProvider);
    if (session.can('Show Order')) ref.read(platformOrdersProvider);
  }

  // The page keeps showing what it has while the new answer loads behind it.
  void _refresh(PosPage page) {
    switch (page) {
      case PosPage.floor:
        ref.invalidate(tablesProvider);
        ref.invalidate(reservationsProvider);
        ref.invalidate(openTableOrdersProvider);
        ref.invalidate(floorOnlineOrderProvider);
      case PosPage.orders:
        ref.invalidate(ordersProvider);
        ref.invalidate(orderCountersProvider);
      case PosPage.kitchen:
        ref.invalidate(kitchenProvider);
      case PosPage.delivery:
        ref.invalidate(deliveryOrdersProvider);
        ref.invalidate(deliveryExecutivesProvider);
      case PosPage.platformOrders:
        ref.invalidate(platformLinksProvider);
      case PosPage.customers:
        ref.invalidate(customersProvider);
      case PosPage.reports:
        ref.invalidate(salesReportProvider);
      case PosPage.shift:
        ref.invalidate(shiftProvider);
      default:
        break;
    }
  }

  Future<void> _sync() async {
    // No local outbox in the browser: there is no local database to drain.
    if (kIsWeb) return;
    final services = ref.read(servicesProvider);
    try {
      // A local database that never opens must not take the shell down with it.
      final result = await services.sync
          .flush()
          .timeout(const Duration(seconds: 10));
      if (!mounted) return;
      ref.read(connectivityProvider.notifier).report(online: result.online);
      if (result.didAnything) {
        ref.invalidate(ordersProvider);
      }
    } catch (error) {
      trace('sync flush failed: $error');
    }
  }

  void _resetLockTimer() {
    _lockTimer?.cancel();
    final minutes = ref.read(sessionProvider).autoLockMinutes;
    _lockTimer = Timer(Duration(minutes: minutes), () {
      ref.read(sessionProvider.notifier).signOut();
    });
  }

  @override
  void dispose() {
    _syncTimer?.cancel();
    _lockTimer?.cancel();
    super.dispose();
  }

  // The dashboard's force-open setting: these roles take no order until a drawer is open.
  bool _mustOpenShift(PosPage page) {
    if (page != PosPage.sale && page != PosPage.floor && page != PosPage.orders) return false;
    if (!(ref.watch(registerRulesProvider).value?.forceOpen ?? false)) return false;
    final shift = ref.watch(shiftProvider).value;
    return shift != null && shift.session == null;
  }

  Widget _pageWidget(PosPage page) {
    if (_mustOpenShift(page)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              'افتح الوردية أولًا، فإعدادات المطعم تتطلب فتح الدرج قبل تسجيل أي طلب.',
              style: T.h3.copyWith(color: Palette.of(context).t1),
            ),
          ),
          const Expanded(child: ShiftScreen()),
        ],
      );
    }
    switch (page) {
      case PosPage.sale:
        return const MainScreen();
      case PosPage.floor:
        return FloorScreen(onOpenSale: () => setState(() => _page = PosPage.sale));
      case PosPage.orders:
        return OrdersScreen(onOpenSale: () => setState(() => _page = PosPage.sale));
      case PosPage.kitchen:
        return const KitchenScreen();
      case PosPage.delivery:
        return const DeliveryScreen();
      case PosPage.platformOrders:
        return PlatformOrdersScreen(onOpenLinks: () => setState(() => _page = PosPage.platformLinks));
      case PosPage.platformLinks:
        return const PlatformLinksScreen();
      case PosPage.customers:
        return const CustomersScreen();
      case PosPage.reports:
        return const ReportsScreen();
      case PosPage.shift:
        return const ShiftScreen();
      case PosPage.receipt:
        return const ReceiptScreen();
      case PosPage.staff:
        return const StaffScreen();
      case PosPage.license:
        return const LicenseScreen();
      case PosPage.menu:
        return const MenuEditorScreen();
      case PosPage.taxes:
        return const TaxesScreen();
      case PosPage.payments:
        return const PaymentMethodsScreen();
      case PosPage.lan:
        return const DevicesScreen();
      case PosPage.settings:
        return SettingsScreen(
          onOpen: (id) => setState(() {
            _page = switch (id) {
              'receipt' || 'receiptSettings' => PosPage.receipt,
              'staff' => PosPage.staff,
              'license' => PosPage.license,
              'menu' => PosPage.menu,
              'taxes' => PosPage.taxes,
              'payments' => PosPage.payments,
              'lan' => PosPage.lan,
              'platforms' => PosPage.platformLinks,
              'sync' => PosPage.settings,
              _ => PosPage.settings,
            };
          }),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    watchOnlineOrders(ref);
    watchPlatformOrders(ref);
    final p = Palette.of(context);
    final session = ref.watch(sessionProvider);
    final online = ref.watch(connectivityProvider);
    final notice = ref.watch(noticeProvider);
    final rail = [
      for (final item in _rail)
        if (item.$4 == null || session.can(item.$4!)) item,
    ];

    return GestureDetector(
      onTap: _resetLockTimer,
      onPanDown: (_) => _resetLockTimer(),
      child: Scaffold(
        backgroundColor: p.bg,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                SideRail(
                  items: [
                    for (final item in rail) (icon: item.$2, label: item.$3),
                  ],
                  currentIndex: rail.indexWhere((item) => item.$1 == _page),
                  onSelect: (index) {
                    setState(() => _page = rail[index].$1);
                    _refresh(_page);
                  },
                  userInitial: (session.userName ?? '؟').substring(0, 1),
                  userName: session.userName,
                  dark: session.themeDark,
                  onThemeToggle: () => ref
                      .read(sessionProvider.notifier)
                      .setTheme(!session.themeDark),
                  onLock: () => ref.read(sessionProvider.notifier).signOut(),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    children: [
                      Expanded(
                        child: Stack(
                          // The notice is allowed to overflow the menu column so
                          // it can span the whole window at the very bottom.
                          clipBehavior: Clip.none,
                          children: [
                            Positioned.fill(
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 220),
                                switchInCurve: Curves.easeOutCubic,
                                switchOutCurve: Curves.easeInCubic,
                                // Pages fill the slot, as they did before the switcher wrapped them.
                                layoutBuilder: (current, previous) => Stack(
                                  fit: StackFit.expand,
                                  children: [...previous, ?current],
                                ),
                                transitionBuilder: (child, animation) => FadeTransition(
                                  opacity: animation,
                                  child: SlideTransition(
                                    position: Tween(begin: const Offset(0, 0.015), end: Offset.zero)
                                        .animate(animation),
                                    child: child,
                                  ),
                                ),
                                child: KeyedSubtree(key: ValueKey(_page), child: _pageWidget(_page)),
                              ),
                            ),
                            // The settings page shows the sync state itself, and the toast covered its menu.
                            if (_page != PosPage.settings) const SyncToast(),
                      if (notice != null)
                        Positioned(
                          bottom: 12,
                          // rail width + gap + outer padding, and the outer
                          // padding on the other side: full window width.
                          left: -92,
                          right: -12,
                          child: Center(
                            child: Container(
                              margin: const EdgeInsets.only(top: 6),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: notice.isError
                                    ? p.bad
                                    : notice.isSuccess
                                    ? p.good
                                    : p.inv,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                notice.message,
                                style: T.small.copyWith(
                                  color: notice.isError || notice.isSuccess
                                      ? Colors.white
                                      : p.invText,
                                ),
                              ),
                            ),
                          ),
                        ),
                      if (!online)
                        Positioned(
                          bottom: 6,
                          left: 0,
                          right: 0,
                          child: Center(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFB45309),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.cloud_off,
                                    size: 15,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'بدون اتصال · الطلبات تُحفظ على الجهاز وتُرفع تلقائيًا',
                                    style: T.tiny.copyWith(
                                      color: Colors.white,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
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
      ),
    );
  }
}
