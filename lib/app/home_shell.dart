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
import '../features/einvoice/ui/einvoice_screen.dart';
import '../features/floor/ui/floor_screen.dart';
import '../features/kitchen/ui/kitchen_screen.dart';
import '../features/license/ui/license_screen.dart';
import '../features/orders/controllers/providers.dart';
import '../features/orders/ui/orders_screen.dart';
import '../features/receipt/ui/receipt_screen.dart';
import '../features/reports/ui/reports_screen.dart';
import '../features/sale/ui/main_screen.dart';
import '../features/settings/ui/settings_screen.dart';
import '../features/shift/ui/shift_screen.dart';
import '../features/staff/ui/staff_screen.dart';
import 'providers.dart';

enum PosPage {
  sale,
  floor,
  orders,
  kitchen,
  delivery,
  customers,
  reports,
  shift,
  settings,
  receipt,
  devices,
  staff,
  einvoice,
  license,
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

  static const _rail = <(PosPage, IconData, String)>[
    (PosPage.sale, Icons.point_of_sale_outlined, 'البيع'),
    (PosPage.floor, Icons.table_restaurant_outlined, 'الصالة'),
    (PosPage.orders, Icons.receipt_outlined, 'الطلبات'),
    (PosPage.kitchen, Icons.kitchen_outlined, 'المطبخ'),
    (PosPage.delivery, Icons.delivery_dining_outlined, 'التوصيل'),
    (PosPage.customers, Icons.people_outline, 'العملاء'),
    (PosPage.reports, Icons.bar_chart, 'التقارير'),
    (PosPage.shift, Icons.savings_outlined, 'الوردية'),
    (PosPage.settings, Icons.tune, 'الإعدادات'),
  ];

  @override
  void initState() {
    super.initState();
    _syncTimer = Timer.periodic(AppConfig.liveRefresh, (_) => _sync());
    _resetLockTimer();
    Future.microtask(_sync);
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

  Widget _pageWidget(PosPage page) {
    switch (page) {
      case PosPage.sale:
        return const MainScreen();
      case PosPage.floor:
        return const FloorScreen();
      case PosPage.orders:
        return const OrdersScreen();
      case PosPage.kitchen:
        return const KitchenScreen();
      case PosPage.delivery:
        return const DeliveryScreen();
      case PosPage.customers:
        return const CustomersScreen();
      case PosPage.reports:
        return const ReportsScreen();
      case PosPage.shift:
        return const ShiftScreen();
      case PosPage.receipt:
        return const ReceiptScreen();
      case PosPage.devices:
        return const DevicesScreen();
      case PosPage.staff:
        return const StaffScreen();
      case PosPage.einvoice:
        return const EInvoiceScreen();
      case PosPage.license:
        return const LicenseScreen();
      case PosPage.settings:
        return SettingsScreen(
          onOpen: (id) => setState(() {
            _page = switch (id) {
              'receipt' || 'receiptSettings' => PosPage.receipt,
              'devices' => PosPage.devices,
              'staff' => PosPage.staff,
              'einvoice' => PosPage.einvoice,
              'license' => PosPage.license,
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
    final p = Palette.of(context);
    final session = ref.watch(sessionProvider);
    final online = ref.watch(connectivityProvider);
    final notice = ref.watch(noticeProvider);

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
                    for (final item in _rail) (icon: item.$2, label: item.$3),
                  ],
                  currentIndex: _rail.indexWhere((item) => item.$1 == _page),
                  onSelect: (index) => setState(() => _page = _rail[index].$1),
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
                            Positioned.fill(child: _pageWidget(_page)),
                            // The sync line reports as a toast: it stays only while
                            // something is waiting or was refused.
                            const SyncToast(),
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
