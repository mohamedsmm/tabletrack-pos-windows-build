import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/admin_dialogs.dart';
import '../../../core/ui/widgets.dart';
import '../controllers/platform_order_flow.dart';
import '../controllers/providers.dart';
import '../domain/models.dart';
import 'platform_badge.dart';

Future<void> runPlatformStep(BuildContext context, WidgetRef ref, PlatformOrder order) async {
  final flow = ref.read(platformOrderFlowProvider);
  switch (platformNextStep(order)) {
    case PlatformStep.accept:
      final choice = await showDialog<_AcceptChoice>(context: context, builder: (_) => _AcceptDialog(order: order));
      if (!context.mounted || choice == null) return;
      if (choice.reject) return rejectPlatformOrder(context, ref, order);
      await _send(ref, () => flow.accept(order, choice.minutes), 'تم قبول الطلب وإرساله للمطبخ.');
    case PlatformStep.ready:
      await _send(ref, () => flow.ready(order), 'الطلب جاهز للاستلام.');
    case PlatformStep.deliver:
      await _deliver(context, ref, order);
    case null:
      return;
  }
}

Future<void> rejectPlatformOrder(BuildContext context, WidgetRef ref, PlatformOrder order) async {
  final reason = await showDialog<String>(context: context, builder: (_) => const _RejectDialog());
  if (reason == null) return;
  await _send(ref, () => ref.read(platformOrderFlowProvider).reject(order, reason), 'تم رفض الطلب.');
}

Future<void> _deliver(BuildContext context, WidgetRef ref, PlatformOrder order, {String? otp}) async {
  final done = await _send(
    ref,
    () => ref.read(platformOrderFlowProvider).deliver(order, otp: otp),
    'تم تسليم الطلب.',
    // Twista asks for the customer's delivery code when delivery verification is on.
    quietCode: otp == null ? 'otp' : null,
  );
  if (done != 'otp' || !context.mounted) return;
  final code = await askText(context, title: 'كود التسليم', label: 'الكود الذي وصل إلى العميل على تويستا');
  if (code == null || code.trim().isEmpty || !context.mounted) return;
  await _deliver(context, ref, order, otp: code.trim());
}

Future<String?> _send(WidgetRef ref, Future<void> Function() call, String success, {String? quietCode}) async {
  final notice = ref.read(noticeProvider.notifier);
  if (!ref.read(sessionProvider).can('Update Order')) {
    notice.show('لا تملك صلاحية تنفيذ هذا الإجراء.', isError: true);
    return null;
  }
  try {
    await call();
    notice.show(success, isSuccess: true);
    return null;
  } on ApiException catch (error) {
    if (error.code != null && error.code == quietCode) return error.code;
    notice.show(error.displayMessage, isError: true);
    return error.code;
  } finally {
    ref.invalidate(platformOrdersProvider);
  }
}

typedef _AcceptChoice = ({int minutes, bool reject});

class _AcceptDialog extends StatefulWidget {
  const _AcceptDialog({required this.order});

  final PlatformOrder order;

  @override
  State<_AcceptDialog> createState() => _AcceptDialogState();
}

class _AcceptDialogState extends State<_AcceptDialog> {
  static const _minutes = [10, 15, 20, 30];
  int _picked = 15;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final order = widget.order;
    // The server refuses to accept an order whose items are not linked to the menu.
    final blocked = order.hasUnmapped;
    return _Sheet(
      width: 560,
      children: [
        Row(
          children: [
            PlatformBadge(provider: order.provider, size: 56),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('طلب جديد من ${order.providerName}', style: T.h2.copyWith(color: p.t1)),
                  const SizedBox(height: 2),
                  Text('#${order.externalId} · ${order.customerName} · ${order.deliveryLabel}',
                      style: T.small.copyWith(color: p.t4)),
                ],
              ),
            ),
            MoneyText(order.total, style: T.h3.copyWith(color: p.t1)),
          ],
        ),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: p.card,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: p.w06),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final line in order.lines)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Text(
                    '${line.quantity}×  ${line.name}${line.extras == null ? '' : ' · ${line.extras}'}',
                    style: T.small.copyWith(color: order.unmappedItemIds.contains(line.itemId) ? p.bad : p.t1),
                  ),
                ),
              if (order.note != null) ...[
                const SizedBox(height: 4),
                Text('ملاحظة: ${order.note}', style: T.small.copyWith(color: p.t3)),
              ],
            ],
          ),
        ),
        if (blocked)
          Text('بعض الأصناف غير مربوطة بالمنيو. اربطها من «ربط التطبيقات» ثم اقبل الطلب.',
              style: T.small.copyWith(color: p.bad)),
        Text('وقت التحضير', style: T.small.copyWith(color: p.t4)),
        Row(
          children: [
            for (final (index, minutes) in _minutes.indexed) ...[
              if (index > 0) const SizedBox(width: 8),
              Expanded(child: _Choice(label: '$minutes د', active: minutes == _picked, onTap: () => setState(() => _picked = minutes))),
            ],
          ],
        ),
        Row(
          children: [
            if (order.canReject) ...[
              SizedBox(
                width: 140,
                child: GhostButton(
                  label: 'رفض',
                  height: 56,
                  onTap: () => Navigator.of(context).pop((minutes: _picked, reject: true)),
                ),
              ),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: PrimaryButton(
                label: 'قبول وإرسال للمطبخ',
                enabled: !blocked,
                onTap: () => Navigator.of(context).pop((minutes: _picked, reject: false)),
              ),
            ),
          ],
        ),
        Center(
          child: Tappable(
            onTap: () => Navigator.of(context).pop(),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Text('لاحقًا', style: T.small.copyWith(color: p.t4)),
            ),
          ),
        ),
      ],
    );
  }
}

class _RejectDialog extends StatefulWidget {
  const _RejectDialog();

  @override
  State<_RejectDialog> createState() => _RejectDialogState();
}

class _RejectDialogState extends State<_RejectDialog> {
  static const _reasons = ['صنف غير متوفر', 'المطعم مزدحم', 'المطعم مغلق الآن', 'لا يمكن تحضير الطلب'];
  String? _picked;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return _Sheet(
      width: 460,
      children: [
        Text('سبب رفض الطلب', style: T.h2.copyWith(color: p.t1)),
        Text('يُرسل السبب للمنصة، ويُبلَّغ العميل تلقائيًا.', style: T.small.copyWith(color: p.t4)),
        for (final reason in _reasons)
          _Choice(label: reason, active: reason == _picked, start: true, onTap: () => setState(() => _picked = reason)),
        Row(
          children: [
            Expanded(child: GhostButton(label: 'رجوع', height: 54, onTap: () => Navigator.of(context).pop())),
            const SizedBox(width: 10),
            Expanded(
              child: PrimaryButton(
                label: 'تأكيد الرفض',
                height: 54,
                color: p.bad,
                foreground: Colors.white,
                enabled: _picked != null,
                onTap: () => Navigator.of(context).pop(_picked),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Sheet extends StatelessWidget {
  const _Sheet({required this.width, required this.children});

  final double width;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Dialog(
      backgroundColor: p.raised,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32), side: BorderSide(color: p.w08)),
      child: SizedBox(
        width: width,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(26),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 14,
            children: children,
          ),
        ),
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({required this.label, required this.active, required this.onTap, this.start = false});

  final String label;
  final bool active;
  final VoidCallback onTap;
  final bool start;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Tappable(
      onTap: onTap,
      child: Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        alignment: start ? AlignmentDirectional.centerStart : Alignment.center,
        decoration: BoxDecoration(
          color: active ? Palette.accent.withValues(alpha: 0.14) : p.card,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: active ? Palette.accent : p.w08, width: 1.5),
        ),
        child: Text(label, style: T.label.copyWith(color: active ? p.t1 : p.t2)),
      ),
    );
  }
}

// SUMMARY
// What the cashier does to a delivery-platform order: accept it with a preparation time from the new-order window,
// mark it ready, hand it to the customer (asking for the delivery code when Twista wants one), or reject it with one
// of the listed reasons; each step reports its result and refreshes the orders.
