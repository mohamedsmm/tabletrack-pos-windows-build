import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers.dart';
import '../../../../core/arabic_date.dart';
import '../../../../core/feedback/app_sound.dart';
import '../../../../core/sync/ui/refusals_sheet.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/ui/widgets.dart';

class SyncCounts {
  const SyncCounts({
    this.orders = 0,
    this.audit = 0,
    this.outbox = 0,
    this.refusals = const [],
    this.lastSync,
  });

  final int orders;
  final int audit;
  final int outbox;
  final List<String> refusals;
  final DateTime? lastSync;

  int get total => orders + audit + outbox;
}

final syncCountsProvider = FutureProvider.autoDispose<SyncCounts>((ref) async {
  final sync = ref.read(servicesProvider).sync;
  return SyncCounts(
    orders: await sync.pendingOrders(),
    audit: await sync.pendingAudit(),
    outbox: await sync.pendingOutbox(),
    refusals: await sync.refusals(),
    lastSync: sync.lastSyncedAt,
  );
});

/// الجهاز والمزامنة: what this till is, whether it can reach the server, and
/// what is still waiting to be uploaded. The device works offline, so this is
/// the page a manager opens when a number looks stale.
class DeviceSyncSection extends ConsumerWidget {
  const DeviceSyncSection({super.key});

  Future<void> _syncNow(WidgetRef ref) async {
    final services = ref.read(servicesProvider);
    final outcome = await services.sync.flush();
    final left = await services.sync.pendingOrders() + await services.sync.pendingOutbox();
    ref.invalidate(syncCountsProvider);
    final notice = ref.read(noticeProvider.notifier);
    if (!outcome.online) {
      notice.show('لا يوجد اتصال بالسيرفر. ستتم المزامنة تلقائيًا عند عودته.', isError: true);
    } else if (outcome.error != null) {
      notice.show('توقفت المزامنة: ${outcome.error}', isError: true);
    } else if (left > 0) {
      notice.show('تمت المزامنة جزئيًا. ما زال $left بانتظار الرفع.', isError: true);
    } else {
      notice.show('تمت المزامنة. كل شيء مرفوع إلى السيرفر.', isSuccess: true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = Palette.of(context);
    final session = ref.watch(sessionProvider);
    final counts = ref.watch(syncCountsProvider).value;
    final online = ref.watch(connectivityProvider);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CardBox(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                  child: Column(
                    children: [
                      _Row(label: 'اسم الجهاز', value: session.machineAlias ?? 'جهاز الكاشير'),
                      _Row(
                        label: 'الفرع',
                        value: '${session.restaurantName ?? ''} · ${session.branchName ?? ''}',
                      ),
                      _Row(label: 'رقم الجهاز', value: session.machinePublicId ?? '—'),
                      _Row(
                        label: 'تاريخ التفعيل',
                        value: session.activatedAt == null ? '—' : ArabicDate.fullDate(session.activatedAt!),
                        last: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                CardBox(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          ConnectionDot(online: online),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              online ? 'متصل · ${session.baseUrl ?? ''}' : 'بدون اتصال بالسيرفر',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: T.small.copyWith(color: p.t2),
                            ),
                          ),
                          PrimaryButton(
                            label: 'مزامنة الآن',
                            height: 36,
                            fontSize: 13,
                            onTap: () => _syncNow(ref),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _Row(
                        label: 'آخر مزامنة',
                        value: counts?.lastSync == null ? 'لم تتم بعد' : ArabicDate.since(counts!.lastSync!),
                      ),
                      _Row(label: 'طلبات بانتظار الرفع', value: '${counts?.orders ?? 0}'),
                      _Row(label: 'أحداث بانتظار الرفع', value: '${counts?.audit ?? 0}'),
                      _Row(
                        label: 'مدفوعات وحركات درج بانتظار الرفع',
                        value: '${counts?.outbox ?? 0}',
                        last: true,
                      ),
                      for (final refusal in counts?.refusals.take(3) ?? const <String>[])
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text('رفض السيرفر · $refusal',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: T.tiny.copyWith(color: p.bad, fontSize: 11)),
                        ),
                      if (counts?.refusals.isNotEmpty ?? false) ...[
                        const SizedBox(height: 8),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: GhostButton(
                            label: 'مراجعة المرفوض',
                            height: 36,
                            onTap: () async {
                              await showRefusals(context);
                              ref.invalidate(syncCountsProvider);
                            },
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 320,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CardBox(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('التنبيهات', style: T.label.copyWith(color: p.t1)),
                      const SizedBox(height: 4),
                      _SwitchRow(
                        label: 'صوت عند وصول طلب أونلاين',
                        value: ref.watch(soundOnlineProvider),
                        onChanged: (value) => ref.read(soundOnlineProvider.notifier).set(value),
                      ),
                      _SwitchRow(
                        label: 'صوت عند جاهزية طلب في المطبخ',
                        value: ref.watch(soundReadyProvider),
                        onChanged: (value) => ref.read(soundReadyProvider.notifier).set(value),
                      ),
                      _SwitchRow(
                        label: 'صوت الـPOS',
                        hint: 'بيب عند إضافة صنف، ونغمة عند البيع، وصوت تحذير عند الرفض.',
                        value: ref.watch(posSoundsProvider),
                        onChanged: (value) => ref.read(posSoundsProvider.notifier).set(value),
                        last: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                CardBox(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                  child: Row(
                    children: [
                      PosSwitch(
                        value: session.offlineTestMode,
                        onChanged: (value) => ref
                            .read(sessionProvider.notifier)
                            .update(session.copyWith(offlineTestMode: value)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('تجربة العمل بدون إنترنت', style: T.small.copyWith(color: p.t1)),
                            Text('لمحاكاة سلوك البرنامج عند انقطاع الاتصال.',
                                style: T.tiny.copyWith(color: p.t4, fontSize: 11)),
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
      ],
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.label,
    required this.value,
    required this.onChanged,
    this.hint,
    this.last = false,
  });

  final String label;
  final String? hint;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: last ? null : Border(bottom: BorderSide(color: p.w06)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: T.small.copyWith(color: p.t2)),
                if (hint != null)
                  Text(hint!, style: T.tiny.copyWith(color: p.t4, fontSize: 10.5)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          PosSwitch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value, this.last = false});

  final String label;
  final String value;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: BoxDecoration(
        border: last ? null : Border(bottom: BorderSide(color: p.w06)),
      ),
      child: Row(
        children: [
          Text(label, style: T.small.copyWith(color: p.t4, fontSize: 12.5)),
          const Spacer(),
          Flexible(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: T.small.copyWith(color: p.t1, fontWeight: FontWeight.w500, fontSize: 12.5),
            ),
          ),
        ],
      ),
    );
  }
}
