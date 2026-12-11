import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/arabic_date.dart';
import '../../../core/config/app_config.dart';
import '../../../core/feedback/app_sound.dart';
import '../../../core/sync/ui/refusals_sheet.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../../printers/ui/printers_screen.dart';
import 'database_backup_card.dart';

class SyncCounts {
  const SyncCounts({this.orders = 0, this.audit = 0, this.outbox = 0, this.refusals = const [], this.lastSync});

  final int orders;
  final int audit;
  final int outbox;
  final List<String> refusals;
  final DateTime? lastSync;

  int get total => orders + audit + outbox;
}

final syncCountsProvider = FutureProvider.autoDispose<SyncCounts>((ref) async {
  final services = ref.read(servicesProvider);
  final sync = services.sync;
  return SyncCounts(
    orders: await sync.pendingOrders(),
    audit: await sync.pendingAudit(),
    outbox: await sync.pendingOutbox(),
    refusals: await sync.refusals(),
    lastSync: sync.lastSyncedAt,
  );
});

class SettingsSection {
  const SettingsSection(this.id, this.title, this.subtitle, this.icon, [this.permission]);

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final String? permission;
}

const settingsSections = [
  SettingsSection('sync', 'الجهاز والمزامنة', 'الاتصال والبيانات المحلية', Icons.sync),
  SettingsSection('printer', 'الطابعات', 'المطابخ والاتصال وطباعة تجريبية', Icons.print_outlined),
  SettingsSection('receipt', 'المطبوعات', 'الإيصالات وتذاكر المطبخ', Icons.print_outlined),
  SettingsSection('receiptSettings', 'الإيصال', 'ما يظهر على الفاتورة', Icons.receipt_long_outlined, 'Manage Settings'),
  SettingsSection('menu', 'المنيو', 'الأقسام والأصناف والأسعار', Icons.restaurant_menu, 'Update Menu Item'),
  SettingsSection('taxes', 'الضرائب والرسوم', 'الضريبة والخدمة والتوصيل', Icons.percent, 'Manage Settings'),
  SettingsSection('payments', 'طرق الدفع', 'المتاح في شاشة الدفع', Icons.credit_card),
  SettingsSection('platforms', 'ربط التطبيقات', 'تويستا وتطبيقات التوصيل', Icons.phone_iphone, 'Manage Settings'),
  SettingsSection('lan', 'أجهزة الفرع', 'الجهاز الرئيسي والأجهزة المتصلة به وإضافة جهاز جديد', Icons.lan_outlined, 'Manage Settings'),
  SettingsSection('staff', 'الموظفين والصلاحيات', 'الإضافة والتعديل والرقم السري', Icons.badge_outlined, 'Show Staff Member'),
  SettingsSection('license', 'الاشتراك', 'الترخيص والتجديد', Icons.verified_outlined, 'Manage Settings'),
];

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key, this.onOpen});

  final ValueChanged<String>? onOpen;

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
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

  String _selected = 'sync';

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    final counts = ref.watch(syncCountsProvider);
    final online = ref.watch(connectivityProvider);
    final p = Palette.of(context);
    final sections = [
      for (final section in settingsSections)
        if (section.permission == null || session.can(section.permission!)) section,
    ];

    return Row(
      children: [
        Expanded(
          child: _selected == 'printer'
              ? const PrintersScreen()
              : Panel(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('الجهاز والمزامنة', style: T.h1.copyWith(color: p.t1)),
                const SizedBox(height: 2),
                Text(
                  'البرنامج يعمل بالكامل بدون إنترنت، ويرفع كل شيء للسيرفر تلقائيًا عند عودة الاتصال.',
                  style: T.small.copyWith(color: p.t4),
                ),
                const SizedBox(height: 16),
                CardBox(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      _Row(label: 'اسم الجهاز', value: session.machineAlias ?? 'جهاز الكاشير'),
                      _Row(label: 'الفرع', value: '${session.restaurantName ?? ''} · ${session.branchName ?? ''}'),
                      _Row(label: 'رقم الجهاز', value: session.machinePublicId ?? '—'),
                      _Row(
                        label: 'تاريخ التفعيل',
                        value: session.activatedAt == null
                            ? '—'
                            : ArabicDate.fullDate(session.activatedAt!),
                        last: true,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: p.w04,
                    borderRadius: BorderRadius.circular(R.tile),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Text('التنبيهات', style: T.small.copyWith(color: p.t1)),
                      ),
                      SizedBox(
                        height: 52,
                        child: Row(
                        children: [
                          PosSwitch(
                            value: ref.watch(soundOnlineProvider),
                            onChanged: (value) =>
                                ref.read(soundOnlineProvider.notifier).set(value),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text('صوت عند وصول طلب أونلاين',
                                style: T.small.copyWith(color: p.t2)),
                          ),
                        ],
                        ),
                      ),
                      SizedBox(
                        height: 52,
                        child: Row(
                        children: [
                          PosSwitch(
                            value: ref.watch(soundReadyProvider),
                            onChanged: (value) =>
                                ref.read(soundReadyProvider.notifier).set(value),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text('صوت عند جاهزية طلب في المطبخ',
                                style: T.small.copyWith(color: p.t2)),
                          ),
                        ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: p.w04,
                    borderRadius: BorderRadius.circular(R.field),
                  ),
                  child: Row(
                    children: [
                      PosSwitch(
                        value: ref.watch(posSoundsProvider),
                        onChanged: (value) =>
                            ref.read(posSoundsProvider.notifier).set(value),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('صوت الـPOS', style: T.small.copyWith(color: p.t1)),
                            Text('بيب عند إضافة صنف، ونغمة عند إتمام البيع، وصوت تحذير عند الرفض.',
                                style: T.tiny.copyWith(color: p.t4, fontSize: 11)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const SizedBox(height: 12),
                CardBox(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      _Row(
                        label: 'الاتصال',
                        value: online ? 'متصل · ${session.baseUrl ?? ''}' : 'بدون اتصال',
                        trailing: ConnectionDot(online: online),
                      ),
                      _Row(
                        label: 'آخر مزامنة',
                        value: counts.value?.lastSync == null
                            ? 'لم تتم بعد'
                            : ArabicDate.since(counts.value!.lastSync!),
                      ),
                      _Row(label: 'طلبات بانتظار الرفع', value: '${counts.value?.orders ?? 0}'),
                      _Row(label: 'أحداث بانتظار الرفع', value: '${counts.value?.audit ?? 0}'),
                      _Row(
                        label: 'مدفوعات وحركات درج بانتظار الرفع',
                        value: '${counts.value?.outbox ?? 0}',
                        last: true,
                      ),
                    ],
                  ),
                ),
                for (final refusal in counts.value?.refusals.take(5) ?? const <String>[])
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text('رفض السيرفر · $refusal',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: T.tiny.copyWith(color: p.bad, fontSize: 11.5)),
                  ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    PrimaryButton(
                      label: 'مزامنة الآن',
                      height: 48,
                      onTap: () => _syncNow(ref),
                    ),
                    if (counts.value?.refusals.isNotEmpty ?? false) ...[
                      const SizedBox(width: 8),
                      GhostButton(
                        label: 'مراجعة المرفوض',
                        height: 48,
                        onTap: () async {
                          await showRefusals(context);
                          ref.invalidate(syncCountsProvider);
                        },
                      ),
                    ],
                    const Spacer(),
                    Text('تتم تلقائيًا كل دقيقة عند وجود اتصال',
                        style: T.tiny.copyWith(color: p.t5)),
                  ],
                ),
                if (!kIsWeb) ...[
                  const SizedBox(height: 12),
                  const DatabaseBackupCard(),
                ],
                const Spacer(),
                Row(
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
                          Text('تجربة العمل بدون إنترنت',
                              style: T.small.copyWith(color: p.t2)),
                          Text('لمحاكاة سلوك البرنامج عند انقطاع الاتصال.',
                              style: T.tiny.copyWith(color: p.t4, fontSize: 11)),
                        ],
                      ),
                    ),
                    PosSwitch(
                      value: session.themeDark,
                      onChanged: (value) =>
                          ref.read(sessionProvider.notifier).setTheme(value),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 340,
          child: Panel(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('الإعدادات', style: T.h1.copyWith(color: p.t1)),
                const SizedBox(height: 10),
                Expanded(
                  child: ListView.separated(
                    itemCount: sections.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 6),
                    itemBuilder: (context, index) {
                      final section = sections[index];
                      final active = section.id == _selected;
                      return Tappable(
                        onTap: () {
                          // Both sections draw inside this screen, so switching between them is local.
                          if (section.id == 'printer' || section.id == 'sync') {
                            setState(() => _selected = section.id);
                            return;
                          }
                          widget.onOpen?.call(section.id);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: active ? p.w05 : Colors.transparent,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: active ? Palette.accent : p.w05,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  section.icon,
                                  size: 18,
                                  color: active ? const Color(0xFF0A0A0B) : p.t3,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(section.title,
                                        style: T.label.copyWith(
                                          color: p.t1,
                                          fontSize: 13.5,
                                          fontWeight: active
                                              ? FontWeight.w600
                                              : FontWeight.w500,
                                        )),
                                    Text(section.subtitle,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: T.tiny.copyWith(
                                            color: p.t4, fontSize: 10.5)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Text('الإصدار ${AppConfig.appVersion} · بيانات الجهاز محفوظة محليًا',
                    textAlign: TextAlign.center,
                    style: T.tiny.copyWith(color: p.t5, fontSize: 10.5)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value, this.last = false, this.trailing});

  final String label;
  final String value;
  final bool last;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        border: last ? null : Border(bottom: BorderSide(color: p.w06)),
      ),
      child: Row(
        children: [
          Text(label, style: T.small.copyWith(color: p.t4)),
          const Spacer(),
          if (trailing != null) ...[trailing!, const SizedBox(width: 8)],
          Flexible(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: T.small.copyWith(color: p.t1, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
