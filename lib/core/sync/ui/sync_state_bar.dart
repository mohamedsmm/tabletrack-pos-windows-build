import 'package:flutter/material.dart';

import '../../theme/tokens.dart';
import '../../ui/widgets.dart';

/// What the bar shows. Plain values so the widget can be rendered without a
/// database behind it.
class SyncSnapshot {
  const SyncSnapshot({
    this.online = true,
    this.pending = 0,
    this.failed = 0,
    this.syncing = false,
    this.lastSyncedAt,
  });

  final bool online;
  final int pending;
  final int failed;
  final bool syncing;
  final DateTime? lastSyncedAt;

  bool get everythingUp => pending == 0 && failed == 0;
}

/// The quiet sync line: what is waiting, whether it is moving, when it last
/// landed, and a way into anything the server refused. It never blocks the
/// cashier and it never hides a failure.
class SyncStateBar extends StatelessWidget {
  const SyncStateBar({
    super.key,
    required this.snapshot,
    this.onRetry,
    this.onShowFailures,
  });

  final SyncSnapshot snapshot;
  final VoidCallback? onRetry;
  final VoidCallback? onShowFailures;

  String get _time {
    final at = snapshot.lastSyncedAt;
    if (at == null) return 'لم تتم مزامنة بعد';
    final local = at.toLocal();
    final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final minute = local.minute.toString().padLeft(2, '0');
    return 'آخر مزامنة $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final (label, color, icon) = _state(p);
    final tappable = snapshot.failed > 0;

    return GestureDetector(
      onTap: tappable ? onShowFailures : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: snapshot.failed > 0
              ? Palette.accent.withValues(alpha: 0.08)
              : p.w04,
          borderRadius: BorderRadius.circular(R.pill),
          border: Border.all(
            color: snapshot.failed > 0
                ? Palette.accent.withValues(alpha: 0.3)
                : p.w06,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 7),
            Text(
              label,
              style: T.tiny.copyWith(
                color: p.t2,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 8),
            Text(_time, style: T.tiny.copyWith(color: p.t4, fontSize: 10.5)),
            if (tappable) ...[
              const SizedBox(width: 8),
              Icon(Icons.chevron_left, size: 14, color: p.t4),
            ],
          ],
        ),
      ),
    );
  }

  (String, Color, IconData) _state(Palette p) {
    if (snapshot.failed > 0) {
      return (
        '${snapshot.failed} لم تُرفع للسيرفر',
        Palette.accent,
        Icons.error_outline,
      );
    }
    if (snapshot.syncing) {
      return ('جارٍ الرفع…', p.t3, Icons.sync);
    }
    if (snapshot.pending > 0) {
      return ('${snapshot.pending} في الانتظار', p.t3, Icons.schedule);
    }
    if (!snapshot.online) {
      return ('بدون اتصال، الشغل محفوظ على الجهاز', p.t3, Icons.cloud_off);
    }
    return ('كل البيانات مرفوعة', p.t3, Icons.cloud_done_outlined);
  }
}

/// The failures the cashier has to see: each row names the order and keeps the
/// server's own refusal text, with a retry that puts it back in the queue.
class SyncFailuresSheet extends StatelessWidget {
  const SyncFailuresSheet({
    super.key,
    required this.failures,
    required this.onRetry,
  });

  final List<({String label, String reason})> failures;
  final void Function(String label)? onRetry;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      decoration: BoxDecoration(
        color: p.panel,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(R.panel),
        ),
        border: Border.all(color: p.w06),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('لم تُرفع للسيرفر', style: T.h3.copyWith(color: p.t1)),
          const SizedBox(height: 2),
          Text(
            'كل واحدة محفوظة على الجهاز بكل تفاصيلها. راجع السبب ثم أعد المحاولة.',
            style: T.tiny.copyWith(color: p.t4, fontSize: 11),
          ),
          const SizedBox(height: 12),
          if (failures.isEmpty)
            Text('لا يوجد شيء فاشل.', style: T.small.copyWith(color: p.t4))
          else
            for (final failure in failures)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                  decoration: BoxDecoration(
                    color: p.card,
                    borderRadius: BorderRadius.circular(R.tile),
                    border: Border.all(color: p.w06),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              failure.label,
                              style: T.small.copyWith(
                                color: p.t1,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              failure.reason,
                              style: T.tiny.copyWith(
                                color: p.t3,
                                fontSize: 11,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      SoftButton(
                        label: 'إعادة المحاولة',
                        height: 40,
                        fontSize: 12,
                        onTap: () => onRetry?.call(failure.label),
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
