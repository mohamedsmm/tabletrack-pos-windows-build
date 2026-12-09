import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/db/kv_cache.dart';
import '../../../core/money.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../../order/ui/order_detail_screen.dart';
import '../../receipt/controllers/print_controller.dart';
import '../data/shift_repository.dart';
import '../domain/models.dart';
import 'cash_movement_dialog.dart';
import 'pending_approvals_bar.dart';
import 'shift_instrument_view.dart';

class ShiftData {
  const ShiftData({
    this.session,
    this.movements = const [],
    this.denominations = const [],
  });

  final CashSession? session;
  final List<CashMovement> movements;
  final List<Denomination> denominations;
}

final shiftProvider = FutureProvider<ShiftData>((ref) async {
  final services = ref.read(servicesProvider);
  final repo = ShiftRepository(
    services.api,
    services.sync,
    KvCache(services.db),
  );
  final session = await repo.activeSession();
  if (session == null) {
    return ShiftData(denominations: await repo.denominations());
  }
  return ShiftData(
    session: session,
    movements: await repo.movements(session.id),
    denominations: await repo.denominations(),
  );
});

final shiftRepositoryProvider = Provider<ShiftRepository>((ref) {
  final services = ref.read(servicesProvider);
  return ShiftRepository(services.api, services.sync, KvCache(services.db));
});

final registerRulesProvider = FutureProvider<RegisterRules>((ref) async {
  final userId = ref.watch(sessionProvider.select((session) => session.userId));
  return ref.read(shiftRepositoryProvider).rules(userId);
});

class ShiftScreen extends ConsumerStatefulWidget {
  const ShiftScreen({super.key});

  @override
  ConsumerState<ShiftScreen> createState() => _ShiftScreenState();
}

class _ShiftScreenState extends ConsumerState<ShiftScreen> {
  final Map<int, int> _counts = {};

  /// True while a call is in flight, so a button cannot be pressed twice into
  /// two shifts or two closes.
  bool _busy = false;
  String? _error;

  Money get _counted => _counts.entries.fold(
    Money.zero,
    (sum, entry) => sum + Money(entry.key) * entry.value,
  );

  Future<void> _movement() async {
    final request = await askCashMovement(
      context,
      drawerCash: ref.read(shiftProvider).value?.session?.expectedCash,
    );
    if (request == null || !mounted) return;
    final services = ref.read(servicesProvider);
    final repo = ShiftRepository(services.api, services.sync, KvCache(services.db));
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await switch (request.kind) {
        CashMovementKind.cashIn => repo.cashIn(request.amount, request.reason),
        CashMovementKind.cashOut => repo.cashOut(request.amount, request.reason),
        CashMovementKind.safeDrop => repo.safeDrop(request.amount, request.reason),
      };
      ref.invalidate(shiftProvider);
      if (mounted) ref.read(noticeProvider.notifier).show('تم تسجيل الحركة.', isSuccess: true);
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = cashierMessage(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _open(Money openingFloat) async {
    final services = ref.read(servicesProvider);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ShiftRepository(
        services.api,
        services.sync,
        KvCache(services.db),
      ).open(openingBalance: openingFloat);
      ref.invalidate(shiftProvider);
    } on ApiException catch (error) {
      // The server already holds an open shift for this cashier: show it instead of a refusal.
      if (error.statusCode == 409) {
        ref.invalidate(shiftProvider);
        return;
      }
      if (mounted) setState(() => _error = cashierMessage(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _showOrder(int orderId) async {
    await showDialog<void>(
      context: context,
      builder: (dialog) => Dialog(
        child: SizedBox(
          width: 720,
          height: 640,
          child: OrderDetailScreen(orderId: orderId, onClose: () => Navigator.of(dialog).pop()),
        ),
      ),
    );
    ref.invalidate(shiftProvider);
  }

  /// A close refusal names the orders still open, so the cashier can settle
  /// them instead of reading a generic failure.
  String _closeError(ApiException error) {
    final orders = error.details?['open_orders'];
    if (orders is List && orders.isNotEmpty) {
      final numbers = <String>[
        for (final order in orders)
          if (order is Map) '#${order['number'] ?? order['id']}',
      ];
      final count = orders.length;
      final label = count == 1 ? 'طلب واحد غير مدفوع' : '$count طلبات غير مدفوعة';
      final list = numbers.isEmpty ? '' : ' (${numbers.join('، ')})';
      return 'يوجد $label في هذه الوردية$list. حصّل قيمتها أو ألغِها من شاشة الطلبات، ثم أغلق الوردية.';
    }
    return error.displayMessage;
  }

  Future<void> _close(Money countedCash, Map<int, int> counts) async {
    final session = ref.read(shiftProvider).value?.session;
    if (session == null) return;
    final services = ref.read(servicesProvider);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final closed = await ShiftRepository(
        services.api,
        services.sync,
        KvCache(services.db),
      ).close(session: session, countedCash: countedCash, counts: counts);
      ref.invalidate(shiftProvider);
      ref.invalidate(pendingApprovalsProvider);
      if (closed?.awaitsApproval ?? false) {
        ref.read(noticeProvider.notifier).show('أُغلقت الوردية وهي الآن بانتظار موافقة المدير.', isSuccess: true);
      }
      final failure = await ref.read(printControllerProvider).shiftReport(session, countedCash);
      if (failure != null) ref.read(noticeProvider.notifier).show(failure, isError: true);
      // A closed drawer ends the cashier's turn: the till goes back to the PIN screen for the next one.
      await ref.read(sessionProvider.notifier).signOut();
    } on ApiException catch (error) {
      ref.invalidate(shiftProvider);
      if (mounted) setState(() => _error = _closeError(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _xReport() async {
    final session = ref.read(shiftProvider).value?.session;
    if (session == null) return;
    final failure = await ref.read(printControllerProvider).shiftReport(session);
    if (!mounted) return;
    final notice = ref.read(noticeProvider.notifier);
    failure == null ? notice.show('تمت طباعة تقرير X.', isSuccess: true) : notice.show(failure, isError: true);
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(shiftProvider);
    final session = data.value?.session;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PendingApprovalsBar(),
        if (session?.openOrders case final openOrders? when openOrders.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  openOrders.length == 1
                      ? 'طلب غير محصّل يجب إنهاؤه قبل إغلاق الوردية:'
                      : '${openOrders.length} طلبات غير محصّلة يجب إنهاؤها قبل إغلاق الوردية:',
                  style: T.small.copyWith(color: Palette.accent, fontWeight: FontWeight.w600),
                ),
                for (final order in openOrders)
                  SoftButton(
                    label: 'افتح الطلب #${order.number}',
                    icon: Icons.receipt_long_outlined,
                    height: 40,
                    onTap: () => _showOrder(order.id),
                  ),
              ],
            ),
          ),
        Expanded(
          child: ShiftInstrumentView(
            session: session,
            movements: data.value?.movements ?? const [],
            denominations: data.value?.denominations ?? const [],
            loading: _busy || (data.isLoading && !data.hasValue),
            error:
                _error ?? (data.hasError ? cashierMessage(data.error) : null),
            onRefresh: () => ref.invalidate(shiftProvider),
            onOpen: _open,
            onClose: _close,
            onMovement: _movement,
            onXReport: session != null && session.id > 0 ? _xReport : null,
          ),
        ),
      ],
    );
  }
}

// SUMMARY
// Shift page: opens, closes and moves cash in the cashier's drawer, prints the X report, and when a
// close is refused for unpaid orders it lists them so each can be opened and settled from here.
