import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/kv_cache.dart';
import '../../../app/providers.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/money.dart';
import '../../orders/data/orders_repository.dart';
import '../../orders/domain/models.dart';
import '../../receipt/controllers/print_controller.dart';
import '../data/order_actions.dart';
import 'order_detail_view.dart';
import 'payment_sheet_view.dart';
import '../../orders/ui/cancel_order_dialog.dart';

/// One order, loaded from the server by id, with the two actions the contract
/// covers: paying and sending a kitchen ticket. Service-status steps wait for
/// the server route, so they are not wired to a guessed path.
class OrderDetailScreen extends ConsumerStatefulWidget {
  const OrderDetailScreen({super.key, required this.orderId, this.onClose});

  final int orderId;
  final VoidCallback? onClose;

  @override
  ConsumerState<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends ConsumerState<OrderDetailScreen> {
  PosOrder? _order;
  bool _loading = true;
  bool _busy = false;
  String? _error;
  String? _note;
  bool _noteIsError = false;
  PaymentOutcome? _outcome;
  bool _queued = false;
  StreamSubscription<String>? _cacheChanges;

  OrdersRepository get _repo {
    final services = ref.read(servicesProvider);
    return OrdersRepository(services.api, KvCache(services.db), services.sync);
  }

  @override
  void initState() {
    super.initState();
    _load();
    // The screen opened on the saved order; the server's newer copy replaces it.
    _cacheChanges = KvCache.changes.stream.listen((key) {
      if (key.startsWith('/pos/orders/${widget.orderId}?') && !_busy) _load();
    });
  }

  @override
  void dispose() {
    _cacheChanges?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final order = await _repo.get(widget.orderId);
      if (!mounted) return;
      setState(() {
        _order = order;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = cashierMessage(error);
        _loading = false;
      });
    }
  }

  Future<void> _pay(Money amount, String method) async {
    final order = _order;
    if (order == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final result = await OrderActions(ref.read(servicesProvider).sync)
        .pay(orderId: order.id, amount: amount, method: method);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _queued = result.state == WriteState.queued;
      _error = result.state == WriteState.failed ? result.reason : null;
      if (result.response != null) {
        _outcome = PaymentOutcome.fromJson(result.response!)
            .withTendered(amount);
      }
    });
    if (result.state == WriteState.sent) await _load();
  }

  /// A service step, sent as the server's own word. A refusal carries the
  /// allowed list, which is shown as it came rather than recomputed here.
  Future<void> _service(String action) async {
    var order = _order;
    if (order == null) return;
    // A delivered or finished order with money still owed leaves the shift unable to close.
    if ((action == 'delivered' || action == 'completed') && order.balance.minor > 0) {
      await _openPayment(order);
      order = _order;
      if (order == null || !mounted) return;
      if (order.balance.minor > 0) {
        setState(() {
          _note = 'حصّل قيمة الطلب أولًا، ثم أكمل حالته.';
          _noteIsError = true;
        });
        return;
      }
    }
    setState(() {
      _busy = true;
      _note = null;
    });
    try {
      final queued = await _repo.updateServiceStatus(order.id, action);
      if (!queued) await _load();
      if (mounted) {
        setState(() {
          _busy = false;
          _note = queued ? 'لا يوجد اتصال: حُفظ التغيير على الجهاز ويُرسل تلقائيًا عند عودة الاتصال.' : 'تم تحديث حالة الطلب.';
          _noteIsError = false;
        });
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _noteIsError = true;
        _note = _refusalText(error);
      });
    }
  }

  String _refusalText(Object error) {
    final failure = error is ApiException ? error : null;
    final allowed = failure?.details?['allowed'];
    final message = failure?.message ?? '$error';
    if (allowed is Map) {
      final service = (allowed['service'] as List?)?.join('، ');
      final money = (allowed['money'] as List?)?.join('، ');
      return '$message\nالمسموح الآن: ${[if (service != null && service.isNotEmpty) 'خدمة: $service', if (money != null && money.isNotEmpty) 'فلوس: $money'].join(' · ')}';
    }
    return message;
  }

  /// Cancelling is its own route, never a status write, and the cashier is
  /// told up front that money already taken does not come back by itself.
  Future<void> _cancel() async {
    final order = _order;
    if (order == null) return;
    final reason = await askCancelReason(context, order);
    if (reason == null || !mounted) return;
    setState(() {
      _busy = true;
      _note = null;
    });
    try {
      final queued = await _repo.cancel(order.id, reason: reason);
      if (!queued) await _load();
      if (!mounted) return;
      setState(() {
        _busy = false;
        _note = queued ? 'لا يوجد اتصال: حُفظ التغيير على الجهاز ويُرسل تلقائيًا عند عودة الاتصال.' : 'تم إلغاء الطلب.';
        _noteIsError = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _noteIsError = true;
        _note = cashierMessage(error);
      });
    }
  }

  Future<void> _kot() async {
    final order = _order;
    if (order == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final result = await OrderActions(ref.read(servicesProvider).sync)
        .kot(orderId: order.id);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _note = result.state == WriteState.queued
          ? 'التذكرة محفوظة على الجهاز وستُرسل عند عودة الاتصال.'
          : 'تم إرسال التذكرة للمطبخ.';
      _noteIsError = result.state == WriteState.failed;
      if (result.state == WriteState.failed) _note = result.reason;
    });
    if (result.state == WriteState.failed) return;
    if (result.state == WriteState.sent) await _load();
    // The server ticket alone never reaches a kitchen printer; this till prints it.
    final printed = _order ?? order;
    final failure = await ref.read(printControllerProvider).kitchenTickets(printed, printed.items);
    if (!mounted) return;
    setState(() {
      _note = failure == null ? '${_note ?? ''} وطُبعت التذكرة.' : '${_note ?? ''} لكن: $failure';
      _noteIsError = failure != null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final order = _order;
    final session = ref.watch(sessionProvider);
    final canPay = session.can('Bill and Payment');
    final canUpdate = session.can('Update Order');
    if (_loading) {
      return const Center(child: CircularProgressIndicator(strokeWidth: 2));
    }
    if (order == null) {
      return Center(
        child: Text(
          _error ?? 'تعذّر تحميل الطلب.',
          textDirection: TextDirection.rtl,
        ),
      );
    }
    return Stack(
      children: [
        OrderDetailView(
          order: order,
          busy: _busy,
          note: _note,
          noteIsError: _noteIsError,
          offline: _queued,
          onPay: canPay ? () => _openPayment(order) : null,
          onSendKot: session.can('Create Order') ? _kot : null,
          onMoneyAction: canPay ? (_) => _openPayment(order) : null,
          // Service transitions need the server route; until it is confirmed
          // the buttons report that instead of calling a guessed path.
          onServiceAction: canUpdate ? _service : null,
          onCancel: canUpdate ? _cancel : null,
        ),
        if (_outcome != null)
          Positioned.fill(
            child: ColoredBox(
              color: Colors.black.withValues(alpha: 0.25),
              child: Center(
                child: PaymentSheetView(
                  orderNumber: order.displayNumber,
                  due: order.balance,
                  outcome: _outcome,
                  onClose: () => setState(() => _outcome = null),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _openPayment(PosOrder order) async {
    final amount = await showDialog<(Money, String)>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: PaymentSheetView(
          orderNumber: order.displayNumber,
          due: order.balance,
          onClose: () => Navigator.of(context).pop(),
          onConfirm: (amount, method) =>
              Navigator.of(context).pop((amount, method)),
        ),
      ),
    );
    if (amount != null) await _pay(amount.$1, amount.$2);
  }
}
